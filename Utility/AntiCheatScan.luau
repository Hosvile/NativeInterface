--!nocheck
-- Finds likely anticheats in the current game by reading every client script's bytecode. Read-only: runs, hooks and changes nothing.
--
--   local AntiCheatScan = loadstring(game:HttpGet("https://raw.githubusercontent.com/Hosvile/NativeInterface/main/Utility/AntiCheatScan.luau"))()
--
--   -- Stop your script in games with an anticheat:
--   local Stop, Reason = AntiCheatScan:ShouldStop({ Strictness = "Confirmed" })
--   if Stop then
--       return -- show Reason in your own interface: games can read warn and print
--   end
--
--   -- Or look at everything it found:
--   local Report = AntiCheatScan:Scan()
--   for _, Finding in Report.Findings do ... end
--
-- AntiCheatScan:ShouldStop(Options) scans and returns Report.ShouldStop, Report.StopReason, Report. It stops nothing by itself.
-- AntiCheatScan:Scan(Options) returns Report.
-- Both wait for the game to load, then yield for up to about 2.5 seconds. They error if the executor has no getscriptbytecode.
-- false means nothing was found: an anticheat that runs on the server cannot be seen from here.
--
-- Options, all optional:
--   Strictness  "Confirmed" (default): stop for Dangerous and Anticheat findings.
--               "Any": also stop for Weak findings and for remotes named like an anticheat's. Many games without an anticheat have those.
--   Print       how many results to print. Default 0, because games can read the console through LogService.
--   File        file name in the executor's workspace to write Report.Text to. Default: no file.
--
-- Report:
--   Findings       array, most dangerous first:
--     Level        "Dangerous" (obfuscated or encrypted code, whatever it is for), "Anticheat" (readable code),
--                  "Weak" (small checks, mentions of an anticheat, or kept next to one) or "Info" (only uses debug, getfenv or setfenv)
--     Script, Path, Size, Copies, Active, Score
--     Reasons      array of strings
--     Obfuscation  array of strings
--   Dangerous, Anticheat, Weak   how many findings have that level
--   ShouldStop     boolean, by Strictness
--   StopReason     string for the user, or nil
--   Scripts, Scanned, Unreadable, Seconds
--   Skipped        scripts not read and services not searched because the time ran out. Above 0, finding nothing does not mean the game is clean.
--   Unparsed       scripts whose code was not checked: Skipped plus those in an unknown format
--   Remotes        paths of remotes named like an anticheat's
--   RandomRemotes  how many remotes have random hex names
--   Text           all of it as readable text

local ANTICHEAT_SCORE = 4
local SPECIFIC_POINTS = 3 -- a script is only flagged if one signal alone is worth this much
local OBFUSCATED_SCORE = 3
local PACKED_WORDS = 900 -- instructions a one-line script needs before it counts as packed
local FRAME_BUDGET = 0.1 -- long on purpose: a wait costs slow devices a whole frame, and nothing else of the script runs yet
local TIME_LIMIT = 2 -- seconds until the scan stops reading scripts, which leaves room for the last script and the report

-- Constants matched exactly, with the points each adds to the anticheat score.
-- 1 or 2 points: ordinary games use it too. 3 or more: specific to anticheats.
local CONSTANTS = {
	Kick = 1,
	ScriptContext = 1, LogService = 1, MessageOut = 1, GetLogHistory = 2, PreloadAsync = 1,
	gcinfo = 2, newproxy = 1, __namecall = 2, ["The metatable is locked"] = 2,
	GetMemoryUsageMbForTag = 2, GetDebugId = 1, FindService = 1, GetAssetFetchStatus = 1, Idled = 1, NetworkClient = 1,
	VirtualInputManager = 1, VirtualUser = 1, UGCValidationService = 3, DataModelPatchService = 3, WebSocketService = 1,
	HttpGet = 3, HttpPost = 3, -- DataModel methods only executors can call
	slnaf = 3, -- debug.info with every option: a call stack or closure fingerprint
}
-- Executor-only globals: an ordinary game script has no reason to name them.
for _, name in {
	"hookfunction", "hookmetamethod", "getgenv", "getrawmetatable", "getnamecallmethod", "newcclosure",
	"islclosure", "iscclosure", "checkcaller", "getgc", "getconnections", "firetouchinterest", "fireclickdetector",
	"fireproximityprompt", "identifyexecutor", "getexecutorname", "setreadonly", "getscriptbytecode", "KRNL_LOADED",
} do
	CONSTANTS[name] = 3
end

-- Lua patterns matched anywhere in the lowercased string table.
local KEYWORDS = {
	["anti[%s_%-]?cheat"] = 4, ["anti[%s_%-]?exploit"] = 4, ["exploit"] = 2, ["tamper"] = 3, ["speed[%s_%-]?hack"] = 3,
	["noclip"] = 2, ["inject"] = 1, ["executor detected"] = 3, ["isexecutor"] = 3, ["detected"] = 1, ["integrity[%s_]?check"] = 3,
	["hookfunction"] = 3, ["hook detected"] = 3, ["getcustomasset"] = 3, ["envleak"] = 3,
	["is abnormal"] = 2, ["mismatch"] = 1, ["thread identity"] = 3, ["blocked function"] = 3, ["environment check"] = 3,
	-- Movement validation.
	["character[%s_]?integrity"] = 3, ["last[%s_]?violation"] = 3, ["violation[%s_]?reason"] = 3, ["mark[%s_]?suspicious"] = 3,
	["%f[%a]ac[%s_]detect"] = 3, ["decoy[%s_]?script"] = 3,
}

-- The plain text each keyword ends with. Finding that is many times faster than running the pattern, and most scripts have none of it.
local KEYWORD_ENDINGS = {}
for keyword in KEYWORDS do
	KEYWORD_ENDINGS[keyword] = string.match(keyword, "[%a ]+$")
end

-- Matched in the script's own lowercased name.
local NAME_KEYWORDS = { "cheat", "exploit", "integrity", "detection", "security", "tamper", "antidecompil" }

-- Matched in lowercased remote names. Not plain "detection": hit and hover detection use it.
local REMOTE_KEYWORDS = {
	"cheat", "exploit", "tamper", "violation", "integrity", "auto[%s_]?detect", "speed[%s_]?check", "check[%s_]?walk[%s_]?speed",
	"check[%s_]?jump", "^bac$",
}

-- A module using none of these only holds data: item names, changelogs, command descriptions.
local ACTIONS = {
	"game", "workspace", "shared", "pcall", "xpcall", "Connect", "FireServer", "InvokeServer", "Kick", "warn", "debug",
	"getfenv", "coroutine",
}

-- What small checks inside ordinary scripts look at.
local MOVEMENT = { "WalkSpeed", "JumpPower", "JumpHeight", "HipHeight", "Gravity", "GetRealPhysicsFPS" }
local PROBES = { "getfenv", "gcinfo", "LogService", "ScriptContext", "GetLogHistory", "MessageOut" }

-- Every check in checkFunction except the freeze needs one of these.
local CHECK_NAMES = { "[C]", "getfenv", "Kick", "FireServer", "InvokeServer" }

-- A client that encrypts or signs its own remote traffic.
local CRYPTO = { "Encrypt", "Decrypt", "Handshake", "Verify", "Sign", "PublicKey", "SHA256", "AES", "CSPRNG" }

local DEBUG_MEMBERS = { "info", "getinfo", "traceback", "getupvalue", "getconstants", "loadmodule" }

-- Lua patterns for text that specific obfuscators leave at the start of a constant.
local SIGNATURES = {
	Luraph = { "LPH[^%w_%s]", "Luraph Script:" }, -- not LPH_: those are macros in unobfuscated source
	IronBrew = { "LOL!", "IronBrew" },
	MoonSec = { "MoonSec" },
	PSU = { "PSU|" },
	Prometheus = { "Prometheus" },
	WeAreDevs = { "wearedevs%.net" },
}

-- Primitives a string decryptor or VM needs together.
local VM_PRIMITIVES = { "byte", "char", "sub", "gsub", "concat", "unpack", "bxor", "rshift", "lshift", "getfenv", "setmetatable", "select" }

local readByte = string.byte

local function readVarint(bytecode, position)
	local value, shift = 0, 0
	repeat
		local byte = readByte(bytecode, position)
		if not byte or shift > 28 then
			return nil
		end
		value += bit32.lshift(bit32.band(byte, 127), shift)
		shift += 7
		position += 1
	until byte < 128
	return value, position
end

-- Header is: version, type version (v4+), then a varint count of length-prefixed strings.
-- Also returns the position after them.
local function readStrings(bytecode)
	local version = string.byte(bytecode, 1)
	if not version or version == 0 then
		return nil
	end
	local count, position = readVarint(bytecode, if version >= 4 then 3 else 2)
	if not count or count > #bytecode then
		return nil
	end
	local strings = table.create(count)
	for index = 1, count do
		local length, start = readByte(bytecode, position), position + 1
		if not length or length > 127 then
			length, start = readVarint(bytecode, position)
		end
		if not length or start + length - 1 > #bytecode then
			return nil
		end
		strings[index] = string.sub(bytecode, start, start + length - 1)
		position = start + length
	end
	return strings, position
end

-- Bytes each constant takes after its kind, for the kinds with a fixed size: nil, boolean, number, vectors.
local CONSTANT_SIZES = { [0] = 0, [1] = 1, [2] = 8, [7] = 16, [11] = 32 }

-- Points and reason when one function is an anticheat check by itself, from the names it uses and its instruction count.
-- 4 points flags the script, 1 only lists it: ordinary games also kick on failed loading.
-- uses[":Kick"] is a real method call and uses["script="] a real assignment: "Kick" alone can be a sled's boost setting.
local function checkFunction(uses, words, freezes)
	local function firstOf(list)
		for _, name in list do
			if uses[name] then
				return name
			end
		end
		return nil
	end
	local movement = firstOf(MOVEMENT)
	local probe = firstOf(PROBES) or (uses.debug and uses.info and "debug.info")
	local sends = uses.FireServer or uses.InvokeServer
	if freezes then
		return 4, "freezes the game in an endless loop"
	elseif uses["[C]"] and uses.s and uses.debug and uses.info then -- debug.info(2, "s"): stack trace code asks for "sln".
		return 4, "checks if an executor called it"
	elseif uses.getfenv and uses["script="] then
		return 4, "hides which script it is"
	elseif words < 200 and uses[":Kick"] and (movement or probe) then
		return 4, `kicks you over {movement or probe}`
	elseif words < 100 and uses.Kick and uses.LocalPlayer then
		return 1, "kicks you"
	elseif words < 200 and sends and uses.Text and uses.lower and (uses.match or uses.find) then
		return 1, "reads text on screen and reports to the server"
	elseif sends and (words < 200 and probe or words < 100 and movement) then
		return 1, `reports to the server next to {probe or movement}`
	end
	return nil
end

-- Whether the code from first up to last has an instruction with this opcode, plain or as Roblox clients store it (times 227),
-- followed by a word naming this constant.
local function hasInstruction(bytecode, first, last, opcode, constant)
	local operand = string.pack("<I4", constant)
	local at = string.find(bytecode, operand, first + 4, true)
	while at and at < last do
		local found = string.byte(bytecode, at - 4)
		if (at - first) % 4 == 0 and (found == opcode or found == opcode * 227 % 256) then
			return true
		end
		at = string.find(bytecode, operand, at + 1, true)
	end
	return false
end

-- Walks every function. Returns three things. Errors on a format it does not know.
-- 1. True for code every obfuscator tends to emit: the whole script on one source line, with hardly any names in it.
--    Minified code is also on one line but still names what it uses.
--    shortcut: output wrapped over many lines is missed, compare line lengths too if one ever does that.
-- 2. The small checks found by checkFunction: reason -> { points, lines }.
-- 3. True for a script that is one function using no global at all: a data table, such as a list of every Roblox class.
local function readCode(bytecode, position, strings)
	local checks = {}
	if string.byte(bytecode, 1) < 12 then
		return false, checks
	end
	-- "while true do end" is one jump to itself: opcode 24, which Roblox clients store as 72, then an offset of -1.
	local FREEZE = "[\24\72]%z\255\255"
	-- Two plain searches first: they are many times faster than the pattern, and nearly every script has neither.
	local mayFreeze = string.find(bytecode, "\24\0\255\255", position, true) or string.find(bytecode, "\72\0\255\255", position, true)
	local freezeAt = mayFreeze and string.find(bytecode, FREEZE, position) or math.huge
	-- Without one of these names checkFunction finds nothing but a freeze, so only functions that have one are read closely.
	local marks = {} -- { how the constant is stored, next place that has those bytes }
	for _, name in CHECK_NAMES do
		local index = table.find(strings, name)
		if index then
			local stored = "\3"
			while index > 127 do
				stored ..= string.char(index % 128 + 128)
				index //= 128
			end
			table.insert(marks, { stored .. string.char(index), 0 })
		end
	end
	local function varint()
		local value = readByte(bytecode, position)
		if value and value < 128 then
			position += 1
			return value
		end
		value, position = readVarint(bytecode, position)
		return value
	end
	local function byte()
		position += 1
		return string.byte(bytecode, position - 1)
	end

	if string.byte(bytecode, 2) == 3 then
		while byte() ~= 0 do
			varint()
		end
	end
	local names, seen = 0, 0
	local lineWords, longest = {}, 0 -- instructions per source line, and the most any line has
	local functions = varint()
	local dataOnly = functions == 1
	-- The headers alone give the instruction count, which rules out most scripts as packed before any constant is read.
	local words, firstFunction = 0, position
	for _ = 1, functions do
		local size = varint()
		local nextFunction = position + size
		position += 5
		local typeSize = varint()
		position += typeSize
		words += varint()
		position = nextFunction
	end
	position = firstFunction
	local mayBePacked = words >= PACKED_WORDS
	for _ = 1, functions do
		local size = varint()
		local nextFunction = position + size
		position += 5
		local typeSize = varint()
		position += typeSize
		local code = varint()
		local codeStart = position
		position += code * 4
		local freezes = false
		while freezeAt < position do
			freezes = freezes or (freezeAt >= codeStart and (freezeAt - codeStart) % 4 == 0)
			freezeAt = string.find(bytecode, FREEZE, freezeAt + 1) or math.huge
		end
		local uses = {}
		local codeEnd = position
		local collects, more = freezes, freezeAt < math.huge
		for _, mark in marks do
			if mark[2] < codeEnd then
				mark[2] = string.find(bytecode, mark[1], codeEnd, true) or math.huge
			end
			collects = collects or mark[2] < nextFunction
			more = more or mark[2] < math.huge
		end
		mayBePacked = mayBePacked and names < words * 0.09
		if not collects and not mayBePacked and functions > 1 then
			if not more then
				break
			end
			position = nextFunction
			continue
		end
		for constant = 0, varint() - 1 do
			-- Read in place, not through byte and varint: this loop is most of the work.
			local kind, first = readByte(bytecode, position, position + 1)
			position += 1
			if kind == 3 then
				names += 1
				local index = first
				if first and first < 128 then
					position += 1
				else
					index = varint()
				end
				if not collects then
					continue
				end
				local name = strings[index] or ""
				uses[name] = true
				if name == "Kick" then
					uses[":Kick"] = hasInstruction(bytecode, codeStart, codeEnd, 20, constant) -- NAMECALL
				elseif name == "script" then
					uses["script="] = hasInstruction(bytecode, codeStart, codeEnd, 16, constant) -- SETTABLEKS
				end
			elseif kind == 4 then
				names += 1
				dataOnly = false
				position += 4
			elseif CONSTANT_SIZES[kind] then
				position += CONSTANT_SIZES[kind]
			elseif kind == 6 then
				varint()
			elseif kind == 5 or kind == 8 then
				for _ = 1, varint() do
					varint()
					position += if kind == 8 then 4 else 0
				end
			else
				error("unknown constant kind")
			end
		end
		for _ = 1, varint() do
			varint()
		end
		local defined = varint()
		local points, reason = checkFunction(uses, code, freezes)
		if points then
			checks[reason] = checks[reason] or { points = points, lines = {} }
			table.insert(checks[reason].lines, defined)
		end
		varint() -- name
		local hasLines = byte() ~= 0
		seen += code
		if hasLines and mayBePacked then
			local interval = bit32.lshift(1, byte())
			local stop = position + code -- One line delta per word, then one absolute line per interval.
			local absoluteEnd = stop + 4 * ((code - 1) // interval + 1)
			local line = string.unpack("<i4", bytecode, stop)
			if (string.find(bytecode, "%Z", stop + 4) or math.huge) >= absoluteEnd then
				while position < stop do
					local change = math.min(string.find(bytecode, "%Z", position) or stop, stop)
					local count = (lineWords[line] or 0) + change - position
					lineWords[line] = count
					if count > longest then
						longest = count
					end
					position = change
					if change < stop then
						line += byte() -- Deltas wrap at 256, which only splits a line's count.
						count = (lineWords[line] or 0) + 1
						lineWords[line] = count
						if count > longest then
							longest = count
						end
					end
				end
			end
		end
		-- Too much is already off the busiest line, even if all the rest is on it.
		mayBePacked = mayBePacked and seen - longest <= words * 0.1
		position = nextFunction
	end
	return mayBePacked and longest >= words * 0.9 and names < words * 0.09, checks, dataOnly
end

local BINARY, MANGLED = 1, 2
local textKinds = {} -- constant -> kind, true when it matters for another reason, or false. Scripts share most of their constants, so each is tested once.

-- Every name analyse looks up in present. A name missing here is never found.
local WATCHED = {}
for name in CONSTANTS do
	WATCHED[name] = true
end
for _, list in {
	ACTIONS, CRYPTO, DEBUG_MEMBERS, VM_PRIMITIVES,
	{
		"Name", "Description", "Args", "Group", "Aliases", "OnClientEvent", "OnClientInvoke", "Destroy", "LinkedSource",
		"setfenv", "__mode", "rep", "CoreGui", "wait",
	},
} do
	for _, name in list do
		WATCHED[name] = true
	end
end

-- Whether any keyword or obfuscator signature is in these constants, each with a zero byte before and after it.
local function hasKeyword(joined)
	local lowered = string.lower(joined)
	for keyword, ending in KEYWORD_ENDINGS do
		if string.find(lowered, ending, 1, true) and string.find(lowered, keyword) then
			return true
		end
	end
	for _, patterns in SIGNATURES do
		for _, pattern in patterns do
			if string.find(joined, "\0" .. string.match(pattern, "^[^%[%%]+"), 1, true) then
				return true
			end
		end
	end
	return false
end

local function textKind(text)
	if string.find(text, "[^\9-\13\32-\126]") and (not utf8.len(text) or string.find(text, "[%z\1-\8\14-\31]")) then
		return BINARY
	elseif string.find(text, "^_0x%x+$") or (#text >= 6 and string.find(text, "^[Il1_]+$") and string.find(text, "[Il]")) then
		return MANGLED
	end
	return WATCHED[text] == true or #text > 200
end

-- Marks the constants from first to last that have a keyword. Halving finds the few that do without testing each one.
local function markKeywords(list, first, last)
	if first > last or not hasKeyword("\0" .. table.concat(list, "\0", first, last) .. "\0") then
		return
	elseif first == last then
		textKinds[list[first]] = true
		return
	end
	local middle = (first + last) // 2
	markKeywords(list, first, middle)
	markKeywords(list, middle + 1, last)
end

-- Fills textKinds for the constants no earlier script had.
local function learn(strings)
	local fresh, plain = {}, {}
	for _, text in strings do
		if textKinds[text] == nil then
			textKinds[text] = false
			table.insert(fresh, text)
		end
	end
	-- One search for all of them: without unusual bytes, only a few need a closer look.
	local unusual = string.find(table.concat(fresh, " "), "[^\9-\13\32-\126]") ~= nil
	for _, text in fresh do
		local first = readByte(text)
		if unusual or WATCHED[text] or #text > 200 or first == 95 or first == 73 or first == 108 or first == 49 then -- _ I l 1
			textKinds[text] = textKind(text)
		end
		if not textKinds[text] then
			table.insert(plain, text)
		end
	end
	markKeywords(plain, 1, #plain)
end

local function analyse(strings, size, name, hidden, path, packed, remotes, checks, dataOnly)
	local present, reasons, obfuscation = {}, {}, {}
	local score, strongest, obfuscationScore = 0, 0, 0
	local binary, mangled = 0, 0
	local blob, encrypted = 0, false
	local short, notable = {}, {}
	learn(strings)

	local function add(points, reason)
		score += points
		strongest = math.max(strongest, points)
		if not table.find(reasons, reason) then
			table.insert(reasons, reason)
		end
	end

	for _, text in strings do
		local kind = textKinds[text]
		if not kind then
			continue
		end
		present[text] = true
		table.insert(notable, text)
		if kind == BINARY then
			binary += 1
		elseif kind == MANGLED then
			mangled += 1
		end
		if #text > blob and #text >= 1500 and not string.find(text, "%s") then
			blob = #text
		end
		if #text <= 200 then
			table.insert(short, text)
		elseif #text >= 5000 and not string.find(text, "[^\33-\126]") then
			-- Base85 uses 85 different characters. Base64 uses 64, JSON and animation data fewer.
			local alphabet, distinct = {}, 0
			for _, byte in { string.byte(text, 1, 3000) } do
				if not alphabet[byte] then
					alphabet[byte] = true
					distinct += 1
				end
			end
			encrypted = encrypted or distinct >= 80
		end
	end

	local acts = false
	for _, action in ACTIONS do
		acts = acts or present[action] == true
	end
	-- Cmdr command definitions describe admin and test commands.
	if present.Name and present.Description and ((present.Args and (present.Group or present.Aliases)) or (present.Group and present.Aliases)) then
		acts = false
	end
	if dataOnly then
		acts = false
	end
	if acts then
		for _, text in notable do
			if CONSTANTS[text] then
				add(CONSTANTS[text], text)
			end
		end
	end

	-- One joined buffer: each pattern is a single native search instead of one per constant.
	local joined = "\0" .. table.concat(notable, "\0") .. "\0"
	-- Long constants are left out here: encrypted blobs match short words by chance.
	local searchable = "\0" .. table.concat(short, "\0")
	local lowered = string.lower(searchable)
	for keyword, points in KEYWORDS do
		local at = acts and string.find(lowered, KEYWORD_ENDINGS[keyword], 1, true) and string.find(lowered, keyword)
		if at then
			-- Back up to the start of the constant that matched.
			while string.byte(searchable, at - 1) ~= 0 do
				at -= 1
			end
			local constant = string.match(string.sub(searchable, at, at + 59), "^%Z*")
			add(points, `"{string.gsub(constant, "[^\32-\126]", " ")}"`)
		end
	end
	local loweredName = string.lower(name)
	for _, keyword in NAME_KEYWORDS do
		if acts and string.find(loweredName, keyword, 1, true) then
			add(3, `named "{name}"`)
			break
		end
	end
	if not string.find(name, "%w") then
		add(2, "blank or symbol-only name")
	end
	if string.find(name, "%c") then
		add(2, "invisible character in its name")
	end
	if hidden then
		add(2, "parented to nil")
	end
	-- Proof enough alone: a function that is a check by itself, or a script using a remote named like an anticheat's.
	local proven = false
	for reason, check in checks or {} do
		proven = proven or check.points >= ANTICHEAT_SCORE
		add(check.points, `{reason} (line {table.concat(check.lines, ", ", 1, math.min(#check.lines, 5))})`)
	end
	if remotes and (present.FireServer or present.InvokeServer or present.OnClientEvent or present.OnClientInvoke) then
		for remote in remotes do
			if table.find(strings, remote) then
				proven = true
				add(4, `uses remote "{remote}"`)
			end
		end
	end
	local sendsLog = acts and present.GetLogHistory and present.FireServer
	if sendsLog then
		add(1, "can send your console log to the server")
	end
	if present.Destroy and present.LinkedSource and (present.getfenv or present.setfenv) then
		add(3, "wipes its own script")
	end
	if present.__mode and present.rep and (present.CoreGui or present.NetworkClient or present.gcinfo or present.wait) then
		add(3, "weak-table gc probe")
	end
	for obfuscator, patterns in SIGNATURES do
		for _, pattern in patterns do
			if string.find(joined, "\0" .. string.match(pattern, "^[^%[%%]+"), 1, true) and string.find(joined, "%z" .. pattern) then
				obfuscationScore += 3
				table.insert(obfuscation, `{obfuscator} signature`)
				break
			end
		end
	end

	local debugMembers = {}
	if present.debug then
		for _, member in DEBUG_MEMBERS do
			if present[member] then
				table.insert(debugMembers, member)
			end
		end
	end
	if #debugMembers > 0 then
		add(1, `debug ({table.concat(debugMembers, ", ")})`)
	end

	local crypto = 0
	for _, word in CRYPTO do
		if present[word] then
			crypto += 1
		end
	end
	if crypto >= 3 and (present.FireServer or present.InvokeServer) then
		add(3, `encrypted or signed remote ({crypto} crypto names)`)
	end
	if present.Kick and (present.gcinfo or present.getfenv or (present.debug and present.info)) then
		add(3, "Kick next to an environment probe")
	end

	local primitives = 0
	for _, primitive in VM_PRIMITIVES do
		if present[primitive] then
			primitives += 1
		end
	end
	if primitives >= 7 then
		obfuscationScore += 2
		table.insert(obfuscation, `{primitives} VM primitives`)
		if present.getfenv and primitives / #strings >= 0.05 then -- Small VMs. Hash libraries look alike but skip getfenv.
			obfuscationScore += 1
		end
	end
	-- Flattened VM code: huge bytecode, few constants (under 20 is a data blob). Clean code measured under 600 bytes per constant.
	if #strings >= 20 and size >= 50000 and size / #strings >= 800 then
		obfuscationScore += 2
		table.insert(obfuscation, `{size // #strings} bytes per constant`)
	end
	if binary >= 5 and binary / #strings >= 0.1 then
		obfuscationScore += 2
		table.insert(obfuscation, `{binary}/{#strings} binary strings`)
	end
	if packed then
		obfuscationScore += 3
		table.insert(obfuscation, "whole script on one line")
	end
	if mangled >= 3 then
		obfuscationScore += 3
		table.insert(obfuscation, `{mangled} mangled names`)
	end
	if blob > 0 then
		obfuscationScore += 1
		table.insert(obfuscation, `{blob} byte blob`)
	end
	if encrypted then
		obfuscationScore += 3
		table.insert(obfuscation, "encrypted payload")
	end
	if obfuscationScore >= OBFUSCATED_SCORE then
		add(3, "hides its code")
		if path and string.find(path, "^ReplicatedFirst") then
			add(2, "obfuscated in ReplicatedFirst")
		elseif path and string.find(path, "_Index.", 1, true) then
			add(2, "obfuscated copy of a public package")
		end
	elseif acts then
		-- Obfuscators add these two to everything they protect, so they only count in readable code.
		for _, global in { "getfenv", "setfenv" } do
			if present[global] then
				add(1, global)
			end
		end
	end

	return {
		score = score,
		reasons = reasons,
		obfuscationScore = obfuscationScore,
		obfuscation = obfuscation,
		getfenv = present.getfenv == true,
		setfenv = present.setfenv == true,
		debug = #debugMembers > 0,
		-- One signal alone is usually just a mention of an anticheat. Code nobody can read is always treated as one.
		anticheat = obfuscationScore >= OBFUSCATED_SCORE
			or (score >= ANTICHEAT_SCORE and strongest >= SPECIFIC_POINTS and (#reasons >= 2 or proven)),
		dangerous = obfuscationScore >= OBFUSCATED_SCORE,
		-- Naming an anticheat is not being one, but such a script often says what the real one looks for.
		small = (checks ~= nil and next(checks) ~= nil) or strongest >= ANTICHEAT_SCORE or sendsLog == true,
	}
end

do -- Self-check on hand-built bytecode.
	local function build(strings)
		local out = "\14\3" .. string.char(#strings)
		for _, text in strings do
			out ..= string.char(#text) .. text
		end
		return out
	end
	local hit = analyse(readStrings(build({ "getfenv", "Kick", "debug", "info", "Exploit found" })), 0, "Main", false)
	assert(hit.anticheat and hit.getfenv and hit.debug and not hit.setfenv and not hit.dangerous)
	assert(analyse(readStrings(build({ "LPH!00", "x" })), 0, "Main", false).dangerous)
	local clean = analyse(readStrings(build({ "script", "Parent", "info" })), 0, "Main", false)
	assert(clean.score == 0 and clean.obfuscationScore == 0 and not clean.debug)
	assert(not analyse(readStrings(build({ "Fixing Anti Cheat" })), 0, "Chat", false).anticheat)
	assert(analyse(readStrings(build({ "Kick", "gcinfo" })), 0, "", false).anticheat)
	assert(not analyse(readStrings(build({ "AntiCheat fixes", "Tampering", "Speed hack" })), 0, "Changelog", false).anticheat)
	assert(not analyse(readStrings(build({ "game", "LogService", "GetLogHistory", "MessageOut", "gcinfo" })), 0, "Logs", false).anticheat)
	-- Obfuscated code is a dangerous anticheat wherever it is.
	local protected = { "game", "LPH:abc", "getfenv", "setfenv" }
	local gameplay = analyse(protected, 0, "ClientFighter", false, "Players.Someone.PlayerScripts.ClientFighter")
	assert(gameplay.dangerous and gameplay.anticheat)
	assert(analyse(protected, 0, "Root", false, "ReplicatedFirst .Root").anticheat)
	assert(analyse(protected, 0, "net", false, "ReplicatedStorage.Packages._Index.sleitnick_net@0.1.0.net").anticheat)
	local payload = {}
	for index = 1, 5000 do
		payload[index] = string.char(33 + index * 7 % 85)
	end
	assert(analyse({ table.concat(payload) }, 5000, "_dbb7", true).anticheat)
	assert(not analyse({ string.rep('{"x":0.125,"y":[1,2]}', 300) }, 6300, "Clip", true).dangerous)
	assert(not analyse({ "DataModelPatchService", "LogService", "VirtualUser", "require" }, 0, "InstanceClasses", false).anticheat)
	assert(analyse({ "game", "CharacterIntegrity", "LastViolationReason" }, 0, "Runtime", false).anticheat)
	assert(not analyse({ "game", "Name", "Description", "Group", "Args", "Fakes a speed hack" }, 0, "testCheatRun", false).anticheat)
	assert(not analyse({ "game", "Pardon Some Anticheat Bans", "View Ban Status & Logs" }, 0, "PermissionsLibrary", false).anticheat)
	local mention = analyse({ "warn", "the anticheat kicks for this" }, 0, "LightingWatch", false)
	assert(mention.small and not mention.anticheat)
	local sender = analyse({ "game", "GetLogHistory", "FireServer" }, 0, "Performance", false)
	assert(sender.small and not sender.anticheat)
	assert(analyse({ "workspace", "Kick", "DataModelPatchService" }, 0, "api-dump", false, nil, false, nil, nil, true).score == 0)
	local remotes = { AutoDetection = true }
	assert(analyse({ "game", "AutoDetection", "FireServer" }, 0, "LC", false, nil, false, remotes).anticheat)
	assert(not analyse({ "game", "AutoDetection" }, 0, "LC", false, nil, false, remotes).anticheat)
	-- One function of 900 instructions: all on line 1, then one line each.
	local function oneFunction(delta)
		return "\14\3\0\0\1\166\35\2\0\0\1\0\0\132\7" .. string.rep("\0", 3600) .. "\0\0\1\0\1\24" .. string.rep(delta, 900) .. "\1\0\0\0\0\0"
	end
	assert(readCode(oneFunction("\0"), 4, {}) and not readCode(oneFunction("\1"), 4, {}))
	assert(select(3, readCode(oneFunction("\1"), 4, {})) == true)
	local frozen = string.gsub(oneFunction("\1"), "%z%z%z%z", "\72\0\255\255", 1)
	local _, freeze = readCode(frozen, 4, {})
	assert(next(freeze) == "freezes the game in an endless loop")
	assert(analyse({ "game" }, 0, "ItemLibrary", false, nil, false, nil, freeze).anticheat)
	assert(checkFunction({ [":Kick"] = true, WalkSpeed = true }, 21, false) == 4)
	assert(checkFunction({ Kick = true, Gravity = true }, 112, false) == nil)
	assert(checkFunction({ getfenv = true, ["script="] = true }, 16, false) == 4)
	assert(hasInstruction("\188\0\0\0\5\0\0\0", 1, 9, 20, 5) and not hasInstruction("\15\0\0\0\5\0\0\0", 1, 9, 20, 5))
	assert(checkFunction({ Kick = true, LocalPlayer = true }, 16, false) == 1)
	assert(checkFunction({ debug = true, info = true, s = true, ["[C]"] = true }, 300, false) == 4)
	assert(checkFunction({ debug = true, info = true, sln = true, ["[C]"] = true }, 300, false) == nil)
	assert(checkFunction({ [":Kick"] = true, Sound = true }, 16, false) == nil and checkFunction({ WalkSpeed = true }, 16, false) == nil)
	assert(analyse({ "x" }, 0, "Main", false, nil, true).dangerous)
	assert(readStrings("") == nil and readStrings("\0error") == nil and readStrings("\14\3\5\9ab") == nil)
end

-- Roblox's own scripts: tens of thousands of modules, each blocking for over a second in getscriptbytecode.
local CORE_CONTAINERS = { CoreGui = true, CorePackages = true, RobloxReplicatedStorage = true, ScriptContext = true }

local coreParents = {}
local function isCore(instance)
	local parent = instance.Parent
	if not parent or parent == game then
		return CORE_CONTAINERS[instance.ClassName] == true
	end
	if coreParents[parent] == nil then
		coreParents[parent] = isCore(parent)
	end
	return coreParents[parent]
end

local LEVELS = { "Info", "Weak", "Anticheat", "Dangerous" }

-- What each strictness stops for.
local STRICTNESS = {
	Confirmed = { Dangerous = true, Anticheat = true },
	Any = { Dangerous = true, Anticheat = true, Weak = true },
}

local function decide(report, strictness)
	local paths = {}
	for _, finding in report.Findings do
		if STRICTNESS[strictness][finding.Level] then
			table.insert(paths, finding.Path)
		end
	end
	if strictness == "Any" then
		table.move(report.Remotes, 1, #report.Remotes, #paths + 1, paths)
	end
	if #paths == 0 then
		return false, nil
	end
	local more = if #paths > 3 then ` and {#paths - 3} more` else ""
	return true, `{if strictness == "Any" then "Possible anticheat" else "Anticheat"} found: {table.concat(paths, ", ", 1, math.min(#paths, 3))}{more}`
end

do -- Self-check.
	local function report(level, remotes)
		return { Findings = { { Level = level, Path = "A" } }, Remotes = remotes or {} }
	end
	assert(decide(report("Dangerous"), "Confirmed") and decide(report("Anticheat"), "Confirmed"))
	assert(not decide(report("Weak"), "Confirmed") and decide(report("Weak"), "Any"))
	assert(not decide(report("Info"), "Any"))
	assert(not decide(report("Info", { "BAC" }), "Confirmed") and decide(report("Info", { "BAC" }), "Any"))
	assert(select(2, decide(report("Weak", { "B", "C", "D" }), "Any")) == "Possible anticheat found: A, B, C and 1 more")
end

local AntiCheatScan = {}

function AntiCheatScan:Scan(options)
	options = options or {}
	local strictness = options.Strictness or "Confirmed"
	assert(STRICTNESS[strictness], 'AntiCheatScan: Strictness must be "Confirmed" or "Any"')
	assert(getscriptbytecode, "AntiCheatScan needs an executor with getscriptbytecode")
	if not game:IsLoaded() then
		game.Loaded:Wait()
	end

	local startedAt = os.clock()
	local sliceStart = startedAt
	local function breathe()
		if os.clock() - sliceStart > FRAME_BUDGET then
			task.wait()
			sliceStart = os.clock()
		end
	end

	local seen, scripts = {}, {}
	local function collect(list)
		for index, instance in list do
			if index % 100 == 0 then
				breathe()
			end
			if not seen[instance] and typeof(instance) == "Instance" and instance:IsA("LuaSourceContainer") and not isCore(instance) then
				seen[instance] = true
				table.insert(scripts, instance)
			end
		end
	end
	-- Not every executor has all four lists.
	-- Most suspicious first, in case the time runs out: running and hidden scripts, then modules in use, then the rest.
	local running = if getrunningscripts then getrunningscripts() else {}
	collect(running)
	collect(if getnilinstances then getnilinstances() else {})
	-- Anticheat modules often destroy themselves after loading: only these lists still return them.
	local loaded = if getloadedmodules then getloadedmodules() else {}
	collect(loaded)
	collect(if getscripts then getscripts() else {})
	local isRunning = {}
	for _, list in { loaded, running } do
		for _, instance in list do
			isRunning[instance] = true
		end
	end

	local function isActive(instance)
		-- A script can disable and destroy itself and keep running.
		return isRunning[instance] == true or (not instance:IsA("ModuleScript") and instance.Enabled)
	end

	local remotes = {} -- name -> path, for remotes named like an anticheat's
	local randomRemotes = 0
	local skipped = 0 -- scripts not read and services not searched because the time ran out
	for _, service in game:GetChildren() do
		if isCore(service) then
			continue
		end
		-- On a very slow device this walk alone could use all the time. Half is always left for reading scripts.
		if os.clock() - startedAt > TIME_LIMIT / 2 then
			skipped += 1
			continue
		end
		local descendants = service:QueryDescendants("LuaSourceContainer, BaseRemoteEvent, RemoteFunction")
		collect(descendants)
		for index, instance in descendants do
			if index % 100 == 0 then
				breathe()
			end
			if instance:IsA("BaseRemoteEvent") or instance:IsA("RemoteFunction") then
				local name = string.lower(instance.Name)
				if #name >= 16 and not string.find(name, "[^%x%-]") then
					randomRemotes += 1
				end
				for _, keyword in REMOTE_KEYWORDS do
					if string.find(name, keyword) then
						remotes[instance.Name] = instance:GetFullName()
						break
					end
				end
			end
		end
	end

	local findings, byBytecode = {}, {}
	local scanned, unreadable, unparsed = 0, 0, 0
	for index, instance in scripts do
		if os.clock() - startedAt > TIME_LIMIT then
			skipped += #scripts - index + 1
			break
		end
		breathe()

		-- Server scripts have no bytecode on the client, so they land in unreadable.
		local ok, bytecode = pcall(getscriptbytecode, instance)
		if not ok or type(bytecode) ~= "string" or bytecode == "" then
			unreadable += 1
			continue
		end

		local known = byBytecode[bytecode]
		if known then
			scanned += 1
			known.copies += 1
			-- Prefer the copy that runs over its template in StarterPlayerScripts.
			if (isRunning[instance] and not isRunning[known.script]) or (not known.active and isActive(instance)) then
				known.active, known.script, known.path = true, instance, instance:GetFullName()
			end
			continue
		end

		local strings, position = readStrings(bytecode)
		if not strings then
			unreadable += 1
			continue
		end
		scanned += 1

		local parsed, packed, checks, dataOnly = pcall(readCode, bytecode, position, strings)
		unparsed += if parsed then 0 else 1
		local result = analyse(strings, #bytecode, instance.Name, instance.Parent == nil, instance:GetFullName(), parsed and packed, remotes, parsed and checks or nil, parsed and dataOnly)
		result.script = instance
		result.path = instance:GetFullName()
		result.size = #bytecode
		result.copies = 1
		result.active = isActive(instance)
		byBytecode[bytecode] = result
		if result.anticheat or result.getfenv or result.setfenv or result.debug or result.small then
			table.insert(findings, result)
		end
	end

	-- Unflagged scripts kept next to anticheat ones, or inside a container named after one.
	local flaggedIn, uniqueIn = {}, {}
	for _, result in byBytecode do
		local parent = result.script.Parent
		if parent then
			uniqueIn[parent] = (uniqueIn[parent] or 0) + 1
			flaggedIn[parent] = (flaggedIn[parent] or 0) + (if result.anticheat then 1 else 0)
		end
	end
	for _, result in byBytecode do
		local parent = result.script.Parent
		if parent and not result.anticheat then
			local nearby = flaggedIn[parent] >= 2 and flaggedIn[parent] / uniqueIn[parent] >= 0.2
			local location = string.lower(parent:GetFullName())
			result.related = nearby or string.find(location, "anti[%s_%-]?cheat") ~= nil or string.find(location, "%c") ~= nil
			if result.related then
				table.insert(result.reasons, "kept next to or inside an anticheat")
				if not table.find(findings, result) then
					table.insert(findings, result)
				end
			end
		end
	end

	for _, result in findings do
		result.group = if result.dangerous then 4 elseif result.anticheat then 3 elseif result.small or result.related then 2 else 1
	end
	table.sort(findings, function(left, right)
		if left.group ~= right.group then
			return left.group > right.group
		end
		if left.active ~= right.active then
			return left.active
		end
		return left.score + left.obfuscationScore > right.score + right.obfuscationScore
	end)

	local report = {
		Findings = {},
		Dangerous = 0,
		Anticheat = 0,
		Weak = 0,
		Scripts = #scripts,
		Scanned = scanned,
		Unreadable = unreadable,
		Unparsed = unparsed + skipped, -- released scripts only remember a game as clean when this is 0
		Skipped = skipped,
		Seconds = os.clock() - startedAt,
		Remotes = {},
		RandomRemotes = randomRemotes,
	}
	for _, path in remotes do
		table.insert(report.Remotes, path)
	end
	table.sort(report.Remotes)

	local entries = {}
	for index, result in findings do
		local level = LEVELS[result.group]
		if report[level] then
			report[level] += 1
		end
		report.Findings[index] = {
			Level = level,
			Script = result.script,
			Path = result.path,
			Size = result.size,
			Copies = result.copies,
			Active = result.active,
			Score = result.score + result.obfuscationScore,
			Reasons = result.reasons,
			Obfuscation = result.obfuscation,
		}
		local entry = `[{level}] {result.path} ({if result.active then "active" else "inactive"}, {result.script.ClassName}, {result.size} bytes, x{result.copies})`
		if #result.reasons > 0 then
			entry ..= `\n  anticheat {result.score}: {table.concat(result.reasons, ", ")}`
		end
		if #result.obfuscation > 0 then
			entry ..= `\n  obfuscation {result.obfuscationScore}: {table.concat(result.obfuscation, ", ")}`
		end
		entries[index] = entry
	end

	local summary = `{#scripts} scripts, {scanned} scanned, {unreadable} unreadable, {report.Dangerous} dangerous, {report.Anticheat} likely anticheat, {math.round(report.Seconds)}s`
	if unparsed > 0 then
		summary ..= `, {unparsed} with unknown code format`
	end
	if skipped > 0 then
		summary ..= `, {skipped} not read because the time ran out`
	end
	if #report.Remotes > 0 then
		-- Seen even when the anticheat itself runs on the server.
		summary ..= `\nRemotes named like an anticheat: {table.concat(report.Remotes, ", ")}`
	end
	if randomRemotes >= 10 then
		summary ..= `\n{randomRemotes} remotes have random names, which hides what they do`
	end
	report.Text = `{summary}\n\n{table.concat(entries, "\n\n")}`

	report.ShouldStop, report.StopReason = decide(report, strictness)

	if options.File then
		writefile(options.File, report.Text)
	end
	if options.Print and options.Print > 0 then
		print(`[AntiCheatScan] {summary}\n{table.concat(entries, "\n", 1, math.min(#entries, options.Print))}`)
	end
	return report
end

function AntiCheatScan:ShouldStop(options)
	local report = self:Scan(options)
	return report.ShouldStop, report.StopReason, report
end

return AntiCheatScan
