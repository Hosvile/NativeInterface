--[=[
	NATIVE MUSIC - the player and synced lyrics behind the menu's Music page.

	init.luau downloads this file the first time the Music page is opened (Library.CreateMusic) and calls
	Start(Kit). Nothing here runs in a script that never opens the page.

	Songs    Native/Interface/Music/*.mp3|ogg|wav, added by the player.
	         Searching the list also finds free ones on Audius and in the Internet Archive's music collections
	         (net labels, live concerts, Jamendo), and saves them there. A link to a song file works too, and with
	         CreateWindow's MusicToken (Apify, see Core.ReadActor) or MusicServer (MusicServer.py, next to this
	         file) a YouTube or Spotify link.
	Lyrics   <song name>.lrc next to the song. When there is none, LRCLIB is asked once and the answer is saved
	         as that file, with a time on every word when LRCLIB has them.
	Memory   library.json, same folder: title, artist, cover and timing of every song that was played.
	         A song's own tags are only read when it plays. Reading them means loading the whole file, which a
	         big folder on a low-memory PC does not survive.

	Everything drawn lives under CoreGui. A SurfaceGui whose Adornee is a part in CoreGui renders in the 3D world
	as usual, so nothing is ever put in workspace.
]=]

--------------------------------------------------------------------------------------------------------------
-- Text formats. No Roblox API in here, so tests can run it on its own.
--------------------------------------------------------------------------------------------------------------

local Core = {}

local Trim = function(text)
	return (string.gsub(string.gsub(text, "^%s+", ""), "%s+$", ""))
end

local Noise = { "official", "video", "audio", "lyric", "visuali", "music", "hd", "hq", "4k", "mv" }

-- "01. Artist - Title (Official Video)" -> title, artist (nil when the name has none)
Core.SplitName = function(name)
	name = string.gsub(name, "_", " ")
	name = string.gsub(name, "^%d%d?%s*[%.%-]%s+", "")
	name = string.gsub(name, "%s*[%(%[]([^%)%]]*)[%)%]]", function(inside)
		inside = string.lower(inside)

		for _, word in Noise do
			if string.find(inside, "%f[%w]" .. word) then
				return ""
			end
		end

		return nil
	end)

	local Artist, Title = string.match(name, "^(.-)%s+%-%s+(.+)$")

	if Artist and Trim(Artist) ~= "" then
		return Trim(Title), Trim(Artist)
	end

	return Trim(name), nil
end

local Utf16 = function(bytes, bigEndian)
	local Out = {}
	local Index = 1

	while Index + 1 <= #bytes do
		local A, B = string.byte(bytes, Index, Index + 1)
		local Code = bigEndian and A * 256 + B or B * 256 + A

		Index += 2

		if Code >= 0xD800 and Code < 0xDC00 and Index + 1 <= #bytes then
			local C, D = string.byte(bytes, Index, Index + 1)
			local Low = bigEndian and C * 256 + D or D * 256 + C

			if Low >= 0xDC00 and Low < 0xE000 then
				Index += 2
				Code = 0x10000 + (Code - 0xD800) * 0x400 + (Low - 0xDC00)
			end
		end

		if Code == 0 then
			break
		end

		if Code < 0xD800 or Code >= 0xE000 then
			Out[#Out + 1] = utf8.char(Code)
		end
	end

	return table.concat(Out)
end

local DecodeText = function(encoding, bytes)
	if encoding == 1 then
		local Mark = string.sub(bytes, 1, 2)

		if Mark == "\254\255" then
			return Utf16(string.sub(bytes, 3), true)
		end

		return Utf16(Mark == "\255\254" and string.sub(bytes, 3) or bytes, false)
	elseif encoding == 2 then
		return Utf16(bytes, true)
	end

	bytes = string.match(bytes, "^[^%z]*")

	if encoding == 3 or utf8.len(bytes) then
		return bytes
	end

	return (string.gsub(bytes, "[\128-\255]", function(char)
		return utf8.char(string.byte(char))
	end))
end

-- Moves a number or a Vector3 to its goal without overshoot, at any frame rate. Returns the value and its speed.
Core.Settle = function(value, speed, goal, rate, delta)
	local Off = value - goal
	local Pull = (speed + Off * rate) * delta
	local Fade = math.exp(-rate * delta)

	return goal + (Off + Pull) * Fade, (speed - Pull * rate) * Fade
end

-- "mp3", "ogg" or "wav" from the first bytes, nil for anything else, such as an error page
Core.Kind = function(data)
	local First, Second = string.byte(data, 1, 2)
	local Head = string.sub(data, 1, 4)

	if Head == "OggS" then
		return "ogg"
	elseif Head == "RIFF" then
		return "wav"
	elseif string.sub(data, 1, 3) == "ID3" or First == 255 and Second ~= nil and Second >= 224 then
		return "mp3"
	end

	return nil
end

-- Plain letters only: it becomes a file name and an asset address. The list shows the real title. The id keeps two
-- songs with one name apart.
local FileName = function(artist, title, id)
	local Name = string.gsub(string.gsub(artist .. " - " .. title, "[^%w %-]", ""), "%s+", " ")

	Name = string.gsub(string.sub(Name, 1, 80), "^[%s%-]+", "")

	return Trim(Name .. " (" .. id .. ")")
end

-- a short id for a song that has none
local Mark = function(text)
	local Sum = 5381

	for index = 1, #text do
		Sum = (Sum * 33 + string.byte(text, index)) % 4294967296
	end

	return string.format("%08x", Sum)
end

-- "174.08", "06:21" or "1:02:03" -> seconds
local Seconds = function(text)
	local Sum = 0

	for part in string.gmatch(tostring(text or ""), "[%d%.]+") do
		Sum = Sum * 60 + (tonumber(part) or 0)
	end

	return Sum
end

-- a text field of the Internet Archive: it can be a list
local First = function(value)
	value = type(value) == "table" and value[1] or value

	return type(value) == "string" and Trim(value) ~= "" and Trim(value) or nil
end

-- Words for the Internet Archive's search, without the signs that mean something in it.
Core.Words = function(text)
	return Trim((string.gsub(string.lower(text), "[^%w\128-\255]+", " ")))
end

-- An Internet Archive search answer -> albums
Core.ReadAlbums = function(answer)
	local Albums = {}
	local Response = type(answer) == "table" and answer.response

	for _, entry in type(Response) == "table" and type(Response.docs) == "table" and Response.docs or {} do
		local Id = type(entry) == "table" and entry.identifier

		if type(Id) == "string" and string.find(Id, "^[%w%._%-]+$") then
			Albums[#Albums + 1] = { Id = Id, Title = First(entry.title) or Id, Artist = First(entry.creator) }
		end
	end

	return Albums
end

-- The files of an Internet Archive album -> its songs, up to 30 MB each
Core.ReadAlbum = function(answer, album)
	local Files = type(answer) == "table" and type(answer.result) == "table" and answer.result or {}
	local Tracks, HasBest = {}, false

	-- albums can hold every song in several qualities
	for _, file in Files do
		HasBest = HasBest or type(file) == "table" and file.format == "VBR MP3"
	end

	for _, file in Files do
		local Name = type(file) == "table" and type(file.name) == "string" and file.name or ""
		local Size = tonumber(type(file) == "table" and file.size) or 0

		if string.find(string.lower(Name), "%.mp3$") and Size > 0 and Size <= 30000000 and (not HasBest or file.format == "VBR MP3") then
			local Artist = First(file.artist) or First(file.creator) or album.Artist or "Unknown artist"
			local Title = First(file.title) or string.match(Name, "([^/]+)%.%w+$") or Name

			Tracks[#Tracks + 1] = {
				Site = "The Internet Archive",
				Url = "https://archive.org/download/" .. album.Id .. "/" .. string.gsub(Name, "[^%w%-%._~/]", function(letter)
					return string.format("%%%02X", string.byte(letter))
				end),
				Title = Title,
				Artist = Artist,
				Length = Seconds(file.length),
				Cover = "https://archive.org/services/img/" .. album.Id,
				File = FileName(Artist, Title, Mark(album.Id .. "/" .. Name)),
			}
		end
	end

	return Tracks
end

-- A YouTube video or a Spotify track -> the converter's path for it, and its id
local ReadRoute = function(text)
	local Host, Path = string.match(string.gsub(text, "^https?://", ""), "^([^/%s]+)/(%S+)$")

	if not Host then
		return nil
	end

	Host = string.gsub(string.gsub(string.lower(Host), "^www%.", ""), "^mu?s?i?c?%.", "")

	if Host == "open.spotify.com" then
		local Id = string.match(Path, "^track/(%w+)") or string.match(Path, "^intl%-%a+/track/(%w+)")

		return Id and #Id == 22 and "/spotify/" .. Id or nil, Id
	end

	local Id = Host == "youtu.be" and string.match(Path, "^[%w_%-]+")
		or Host == "youtube.com" and (string.match(Path, "^watch%?v=([%w_%-]+)") or string.match(Path, "^watch%?.*&v=([%w_%-]+)") or string.match(Path, "^shorts/([%w_%-]+)"))

	return Id and #Id == 11 and "/youtube/" .. Id or nil, Id
end

-- A link to a song -> the song, or nil when the text is no link. One with a Route needs the converter.
Core.ReadLink = function(text)
	local Route, Id = ReadRoute(text)

	if Route then
		local Site = string.find(Route, "^/spotify") and "Spotify" or "YouTube"

		return { Site = Site, Route = Route, IsLink = true, Title = Site .. " song", Length = 0, File = FileName("", Site, Id) }
	end

	if not string.find(text, "^https?://[^/%s]+/%S+$") then
		return nil
	end

	local Name = string.match(string.gsub(text, "[%?#].*$", ""), "([^/]+)/*$") or "Song"

	Name = string.gsub(Name, "%%(%x%x)", function(code)
		return string.char(tonumber(code, 16))
	end)
	Name = string.gsub(Name, "%.%w%w%w%w?$", "")

	if not utf8.len(Name) then
		Name = "Song"
	end

	local Title, Artist = Core.SplitName(Name)

	return {
		Site = string.match(text, "^https?://([^/]+)"),
		Url = text,
		IsLink = true,
		Title = Title,
		Artist = Artist,
		Length = 0,
		File = FileName(Artist or "", Title, Mark(text)),
	}
end

-- A path from ReadRoute -> the Apify actor that makes its MP3, and its input
Core.ReadActor = function(route)
	local Site, Id = string.match(route, "^/(%a+)/(.+)$")

	if Site == "spotify" then
		return "easyapi~spotify-music-mp3-downloader", { links = { "https://open.spotify.com/track/" .. Id } }
	end

	return "johnvc~youtube-download-api",
		{ videoUrls = { "https://www.youtube.com/watch?v=" .. Id }, format = "audio", audioFormat = "mp3", audioQuality = "high", maxMinutes = 10 }
end

-- The answer of either actor -> { Url, Title, Artist?, Cover? }, or nil and why
Core.ReadConverted = function(rows)
	local Row = type(rows) == "table" and rows[1]

	if type(Row) ~= "table" then
		return nil
	end

	if type(Row.fileUrl) == "string" then
		local Title, Artist = Core.SplitName(First(Row.title) or "YouTube song")
		local Channel = First(Row.channelName)

		return {
			Url = Row.fileUrl,
			Title = Title,
			Artist = Artist or Channel and string.gsub(Channel, " %- Topic$", "") or nil,
			Cover = type(Row.videoId) == "string" and "https://i.ytimg.com/vi/" .. Row.videoId .. "/mqdefault.jpg" or nil,
		}
	end

	local Result = type(Row.result) == "table" and Row.result or {}

	for _, media in type(Result.medias) == "table" and Result.medias or {} do
		if type(media) == "table" and media.extension == "mp3" and type(media.url) == "string" then
			return { Url = media.url, Title = First(Result.title) or "Spotify song", Artist = First(Result.author), Cover = First(Result.thumbnail) }
		end
	end

	return nil, First(Row.errorMessage)
end

-- Why Apify refused to start -> what the player is told. own: the key is the player's, not the script's
Core.ConverterTrouble = function(message, own)
	-- "Monthly usage hard limit exceeded", "... you will exceed your remaining usage"
	if not string.find(string.lower(message), "usage", 1, true) then
		return "Converter: " .. message
	end

	return own and "Your Apify key hit its monthly limit. Raise it at apify.com."
		or "Converter limit reached. Set up your own free Apify key in the options below."
end

-- The data in the page of Spotify's embedded player -> title, artist and cover
Core.ReadSpotify = function(data)
	for _, key in { "props", "pageProps", "state", "data", "entity" } do
		data = type(data) == "table" and data[key] or nil
	end

	if type(data) ~= "table" then
		return nil
	end

	local Artist = type(data.artists) == "table" and data.artists[1]
	local Look = data.visualIdentity
	local Image = type(Look) == "table" and type(Look.image) == "table" and Look.image[1]

	return First(data.name), type(Artist) == "table" and First(Artist.name) or nil, type(Image) == "table" and First(Image.url) or nil
end

-- An Audius search answer -> the songs anyone may download, up to 10 minutes (about 25 MB).
Core.ReadTracks = function(answer)
	local Tracks = {}

	for _, entry in type(answer) == "table" and type(answer.data) == "table" and answer.data or {} do
		local Open = entry.is_downloadable == true
			and entry.is_download_gated ~= true
			and entry.is_stream_gated ~= true
			and type(entry.access) == "table"
			and entry.access.download == true

		if
			Open
			and type(entry.id) == "string"
			and string.find(entry.id, "^%w+$")
			and type(entry.title) == "string"
			and type(entry.user) == "table"
			and type(entry.user.name) == "string"
			and type(entry.duration) == "number"
			and entry.duration <= 600
		then
			local Title, Artist = Trim(entry.title), Trim(entry.user.name)
			local Cover = type(entry.artwork) == "table" and entry.artwork["150x150"]

			Tracks[#Tracks + 1] = {
				Site = "Audius",
				-- /stream is an MP3. /download is whatever the artist uploaded, often a WAV of 100 MB.
				Url = "https://api.audius.co/v1/tracks/" .. entry.id .. "/stream",
				Title = Title,
				Artist = Artist,
				Length = entry.duration,
				Cover = type(Cover) == "string" and string.find(Cover, "^https://") and Cover or nil,
				File = FileName(Artist, Title, entry.id),
			}
		end
	end

	return Tracks
end

-- Title, artist and cover from an ID3v2.3 or 2.4 tag. Returns {} when the file has none.
Core.ReadTags = function(data)
	local Tags = {}

	if string.sub(data, 1, 3) ~= "ID3" or #data < 10 then
		return Tags
	end

	local Version, _, Flags = string.byte(data, 4, 6)

	if Version ~= 3 and Version ~= 4 then
		return Tags
	end

	local Size = function(at, synchsafe)
		local A, B, C, D = string.byte(data, at, at + 3)
		local Base = synchsafe and 128 or 256

		return ((A * Base + B) * Base + C) * Base + D
	end

	local Last = math.min(#data, 10 + Size(7, true))
	local At = 11

	if bit32.band(Flags, 0x40) ~= 0 and At + 3 <= Last then
		At += Version == 4 and Size(At, true) or Size(At, false) + 4
	end

	while At + 10 <= Last do
		local Id = string.sub(data, At, At + 3)

		if not string.match(Id, "^[%u%d]+$") then
			break
		end

		local Length = Size(At + 4, Version == 4)
		local From = At + 10
		local To = From + Length - 1

		if Length < 1 or To > Last then
			break
		end

		if Id == "TIT2" or Id == "TPE1" then
			local Text = Trim(DecodeText(string.byte(data, From), string.sub(data, From + 1, To)))

			if Text ~= "" then
				Tags[Id == "TIT2" and "Title" or "Artist"] = Text
			end
		elseif Id == "APIC" and not Tags.Cover then
			-- found by its own first bytes: that skips the description, whose length depends on the encoding
			local Png = string.find(data, "\137PNG\r\n\26\n", From, true)
			local Jpeg = string.find(data, "\255\216\255", From, true)

			if Png and Png <= To then
				Tags.Cover, Tags.CoverType = string.sub(data, Png, To), "png"
			elseif Jpeg and Jpeg <= To then
				Tags.Cover, Tags.CoverType = string.sub(data, Jpeg, To), "jpg"
			end
		end

		At = To + 1
	end

	return Tags
end

local Seconds = function(minutes, rest)
	return tonumber(minutes) * 60 + tonumber(rest)
end

-- Splits text into words. Chinese and Japanese have no spaces, so there every character is one.
local SplitWords = function(text)
	local Words = {}

	for Chunk in string.gmatch(text, "%S+") do
		local Plain = ""

		if utf8.len(Chunk) then
			for _, code in utf8.codes(Chunk) do
				if code >= 0x2E80 and code < 0xAC00 or code >= 0xF900 and code < 0xFB00 then
					if Plain ~= "" then
						Words[#Words + 1] = { Text = Plain }
						Plain = ""
					end

					Words[#Words + 1] = { Text = utf8.char(code) }
				else
					Plain ..= utf8.char(code)
				end
			end
		else
			Plain = Chunk
		end

		if Plain ~= "" then
			Words[#Words + 1] = { Text = Plain }
		end

		Words[#Words].Space = true
	end

	return Words
end

-- Sorts the lines, and gives each an End and a time for every word that has none.
Core.Finish = function(lines)
	for index, line in lines do
		line.Order = index
	end

	table.sort(lines, function(a, b)
		if a.Time == b.Time then
			return a.Order < b.Order
		end

		return a.Time < b.Time
	end)

	for index, line in lines do
		local Next = lines[index + 1]

		line.End = Next and Next.Time or line.Time + 6

		if line.Words then
			continue
		end

		line.Words = SplitWords(line.Text)

		local Total = 0

		for _, word in line.Words do
			Total += utf8.len(word.Text) or #word.Text
			Total += 1
		end

		-- people sing about 13 characters a second, and lines often end in a pause
		local Span = math.min((line.End - line.Time) * 0.8, Total / 13)
		local Passed = 0

		for _, word in line.Words do
			word.Time = line.Time + Span * Passed / Total
			Passed += (utf8.len(word.Text) or #word.Text) + 1
		end
	end

	return lines
end

-- LRC, with several times on one line, [offset:], and <mm:ss.xx> before each word.
Core.ReadLrc = function(text)
	local Lines = {}
	local Shift = (tonumber(string.match(text, "%[offset:%s*([%+%-]?%d+)")) or 0) / 1000

	for Row in string.gmatch(text, "[^\r\n]+") do
		local Times = {}

		while true do
			local Minutes, Rest, After = string.match(Row, "^%s*%[(%d+):(%d+%.?%d*)%](.*)$")

			if not Minutes then
				break
			end

			Times[#Times + 1] = Seconds(Minutes, Rest) - Shift
			Row = After
		end

		for _, time in Times do
			local Words = nil

			-- word times only fit the first time of a line that repeats
			if #Times == 1 and string.find(Row, "<%d+:%d") then
				Words = {}

				for Minutes, Rest, Word in string.gmatch(Row, "<(%d+):(%d+%.?%d*)>([^<]*)") do
					if Trim(Word) ~= "" then
						Words[#Words + 1] = {
							Text = Trim(Word),
							Time = Seconds(Minutes, Rest) - Shift,
							Space = string.find(Word, "%s$") ~= nil,
						}
					end
				end
			end

			Lines[#Lines + 1] = {
				Time = time,
				Text = Trim((string.gsub(Row, "<%d+:%d+%.?%d*>", ""))),
				Words = Words and #Words > 0 and Words or nil,
			}
		end
	end

	return Core.Finish(Lines)
end

local Unquote = function(text)
	text = Trim(text)

	local First = string.sub(text, 1, 1)

	if First == '"' then
		if #text < 2 or string.sub(text, -1) ~= '"' then
			return nil
		end

		local Bad = false
		local Plain = string.gsub(string.sub(text, 2, -2), "\\(.)", function(char)
			if char == '"' or char == "\\" or char == "/" then
				return char
			end

			Bad = true

			return ""
		end)

		return not Bad and Plain or nil
	elseif First == "'" then
		if #text < 2 or string.sub(text, -1) ~= "'" then
			return nil
		end

		return (string.gsub(string.sub(text, 2, -2), "''", "'"))
	elseif First == "|" or First == ">" then
		return nil
	end

	return text
end

-- LRCLIB's lyricsfile (YAML with a time on every word). Only the shape LRCLIB writes: returns nil for anything
-- else, and the caller uses the plain synced lyrics.
Core.ReadLyricsFile = function(text)
	local Lines = {}
	local Line, Word, InLines = nil, nil, false

	for Row in string.gmatch(text, "[^\r\n]+") do
		if string.match(Row, "^lines:") then
			InLines = true
			continue
		elseif string.match(Row, "^%a") then
			InLines = false
		end

		if not InLines then
			continue
		end

		local LineText = string.match(Row, "^%- text: ?(.*)$")
		local WordText = string.match(Row, "^  %- text: ?(.*)$")
		local Start = string.match(Row, "start_ms: (%d+)%s*$")

		if LineText then
			local Plain = Unquote(LineText)

			if not Plain then
				return nil
			end

			Line, Word = { Text = Trim(Plain), Words = {} }, nil
			Lines[#Lines + 1] = Line
		elseif WordText and Line then
			local Plain = Unquote(WordText)

			if not Plain then
				return nil
			end

			Word = { Text = Trim(Plain), Space = string.find(Plain, "%s$") ~= nil }
			Line.Words[#Line.Words + 1] = Word
		elseif Start and Line then
			(Word or Line).Time = tonumber(Start) / 1000
		elseif not string.match(Row, "^%s+end_ms:") and not string.match(Row, "^%s+words:") then
			return nil
		end
	end

	for _, line in Lines do
		if not line.Time then
			return nil
		end

		for index = #line.Words, 1, -1 do
			if not line.Words[index].Time then
				return nil
			end

			if line.Words[index].Text == "" then
				table.remove(line.Words, index)
			end
		end

		if #line.Words == 0 then
			line.Words = nil
		end
	end

	return #Lines > 0 and Core.Finish(Lines) or nil
end

local Stamp = function(time)
	local Hundredths = math.max(0, math.round(time * 100))

	return string.format("%02d:%02d.%02d", Hundredths // 6000, Hundredths // 100 % 60, Hundredths % 100)
end

Core.WriteLrc = function(lines, title, artist)
	local Out = { "[ti:" .. title .. "]", "[ar:" .. (artist or "") .. "]" }

	for _, line in lines do
		local Row = "[" .. Stamp(line.Time) .. "]"

		for _, word in line.Words do
			Row ..= "<" .. Stamp(word.Time) .. ">" .. word.Text .. (word.Space and " " or "")
		end

		Out[#Out + 1] = Row
	end

	return table.concat(Out, "\n") .. "\n"
end

-- the last line that has started, 0 before the first
Core.LineAt = function(lines, time)
	local Low, High = 0, #lines

	while Low < High do
		local Middle = (Low + High + 1) // 2

		if lines[Middle].Time <= time then
			Low = Middle
		else
			High = Middle - 1
		end
	end

	return Low
end

-- The two points of a gradient around a place on it, 0 to 1, and how far it is from the first to the second.
Core.Between = function(points, at)
	for index = 2, #points do
		local From, To = points[index - 1], points[index]

		if at <= To.Time or index == #points then
			return From, To, math.clamp((at - From.Time) / math.max(To.Time - From.Time, 0.0001), 0, 1)
		end
	end

	return points[1], points[1], 0
end

-- An AudioAnalyzer's spectrum (even steps up to 24 kHz) as bars from low notes to high ones, each 0 to 1. top is the
-- loudest bar of late in decibels: bars are measured against it, so quiet songs move as much as loud ones.
Core.Bands = function(spectrum, count, top)
	local Bands = {}

	-- 40 Hz to 10 kHz on the mel scale, which is how far apart notes sound. Even octaves would give a quarter of the
	-- bars to the lowest few steps of the spectrum.
	local Hertz = function(share)
		return 700 * (10 ^ ((61 + 3012 * share) / 2595) - 1)
	end

	for index = 1, count do
		local Low = Hertz((index - 1) / count)
		local From = Low / 24000 * #spectrum + 1
		local To = Hertz(index / count) / 24000 * #spectrum + 1
		local First = math.floor(From)
		local Value = 0

		if To - From < 1 then
			local Before, After = spectrum[First] or 0, spectrum[First + 1] or 0

			Value = Before + (After - Before) * (From - First)
		else
			for step = First, math.ceil(To) - 1 do
				Value = math.max(Value, spectrum[step] or 0)
			end
		end

		-- music gets quieter towards the high notes, about 4 dB an octave
		Bands[index] = 20 * math.log10(math.max(Value, 0.0000001)) + 4 * math.log(Low / 40, 2)
		top = math.max(top, Bands[index])
	end

	for index, loud in Bands do
		Bands[index] = math.clamp(1 + (loud - top) / 40, 0, 1) ^ 1.6 -- peaks stand out more
	end

	return Bands, top
end

--------------------------------------------------------------------------------------------------------------
-- The player. Kit is the part of init.luau it draws with, see Library.CreateMusic.
--------------------------------------------------------------------------------------------------------------

local Start = function(Kit)
	local HttpService = game:GetService("HttpService")
	local Players = game:GetService("Players")
	local RunService = game:GetService("RunService")
	local TextService = game:GetService("TextService")
	local UserInputService = game:GetService("UserInputService")

	local New, Corner, Stroke, Line, Quiet = Kit.New, Kit.Corner, Kit.Stroke, Kit.Line, Kit.Quiet
	local Tween, EaseFast, EaseSmooth = Kit.SmoothTween, Kit.EaseFast, Kit.EaseSmooth
	local Accent, Theme, Save = Kit.AccentColor, Kit.Theme, Kit.Save
	local White, Black = Color3.new(1, 1, 1), Color3.new(0, 0, 0)

	local Folder = "Native/Interface/Music"
	local CoverFolder = Folder .. "/Covers"
	local MemoryPath = Folder .. "/library.json"
	local Kinds = { mp3 = true, ogg = true, wav = true }

	-- one player at a time, also when another script brings its own copy of the menu
	local Genv = getgenv()

	if type(Genv.__NativeMusicStop) == "function" then
		pcall(Genv.__NativeMusicStop)
	end

	local Root = New("Folder", { Name = "NativeMusic" }, game:GetService("CoreGui"))
	local Links = {}
	local Painters = {}
	local Memory = {}
	local Songs = {}
	local Lines = {}
	local Song, Sound = nil, nil
	local Ready = false -- the sound plays. Not IsLoaded: some executors never set it
	local Ticket = 0 -- raised by every song change, so late answers for the last song are dropped
	local Clock, Shown = 0, 0
	local Closed = false
	local LyricStatus = "Pick a song."
	local Ui = {}

	local Setting = function(key, default)
		local Value = Save:Get(key)

		if type(Value) ~= type(default) then
			return default
		end

		return Value
	end

	local Link = function(connection)
		Links[#Links + 1] = connection
	end

	local Painter = function(paint)
		Painters[#Painters + 1] = paint
		paint()
	end

	local Memo = function(song)
		local Entry = Memory[song.Name]

		if type(Entry) ~= "table" then
			Entry = {}
			Memory[song.Name] = Entry
		end

		return Entry
	end

	-- The player's own Apify key goes before the script's. It has its own file and is not a settings.json key:
	-- live sync uploads those.
	local KeyPath = Folder .. "/apify-key.txt"
	local OwnKey = ""

	pcall(function()
		OwnKey = isfile(KeyPath) and Trim(readfile(KeyPath)) or ""
	end)

	local Token = function()
		return OwnKey ~= "" and OwnKey or Kit.MusicToken
	end

	local WriteMemory = function()
		pcall(function()
			writefile(MemoryPath, HttpService:JSONEncode({ Songs = Memory }))
		end)
	end

	pcall(function()
		for _, path in { "Native", "Native/Interface", Folder, CoverFolder } do
			if not isfolder(path) then
				makefolder(path)
			end
		end
	end)

	pcall(function()
		if isfile(MemoryPath) then
			local Saved = HttpService:JSONDecode(readfile(MemoryPath))

			Memory = type(Saved.Songs) == "table" and Saved.Songs or {}
		end
	end)

	----------------------------------------------------------------------------------------------------------
	-- Colors and glow, for the lyrics and the visualizer
	----------------------------------------------------------------------------------------------------------

	-- Live: values of a slider that is being dragged. Points: the gradient's, nil when it is off.
	local Look = { Live = {}, Points = nil, Glow = 0, Stamp = 0 }

	Look.Spectrum = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 176, 58)),
		ColorSequenceKeypoint.new(0.17, Color3.fromRGB(255, 92, 48)),
		ColorSequenceKeypoint.new(0.33, Color3.fromRGB(255, 45, 110)),
		ColorSequenceKeypoint.new(0.47, Color3.fromRGB(205, 60, 225)),
		ColorSequenceKeypoint.new(0.6, Color3.fromRGB(112, 80, 255)),
		ColorSequenceKeypoint.new(0.78, Color3.fromRGB(40, 185, 255)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(62, 238, 180)),
	})

	Look.Get = function(key, default)
		local Live = Look.Live[key]

		return Live == nil and Setting(key, default) or Live
	end

	Look.Hue = function(degrees)
		return Color3.fromHSV(degrees % 360 / 360, 0.8, 1)
	end

	-- the color at a place on the gradient, 0 to 1
	Look.At = function(at)
		if not Look.Points then
			return Accent()
		end

		local From, To, Share = Core.Between(Look.Points, at)

		return From.Value:Lerp(To.Value, Share)
	end

	-- a part of the gradient, for one word of a line
	Look.Slice = function(from, to)
		local Points = {}

		for step = 0, 3 do
			Points[step + 1] = ColorSequenceKeypoint.new(step / 3, Look.At(from + (to - from) * step / 3))
		end

		return ColorSequence.new(Points)
	end

	Look.Refresh = function()
		local Mode = Look.Get("MusicGradient", "Off")
		local Colors = nil

		if Mode == "Theme" then
			Colors = Kit.AccentGradient()
		elseif Mode == "Spectrum" then
			Colors = Look.Spectrum
		elseif Mode == "Custom" then
			Colors = ColorSequence.new(Look.Hue(Look.Get("MusicColorA", 325)), Look.Hue(Look.Get("MusicColorB", 245)))
		end

		Look.Points = Colors and Colors.Keypoints
		Look.Glow = Look.Get("MusicGlow", 10) / 100
		Look.Stamp += 1
	end

	Painter(Look.Refresh)

	-- Sound.Volume: the volume bar, 0 to 1, times the boost. 10 is the most Roblox takes.
	local Volume = function(bar)
		return (bar or Setting("MusicVolume", 51) / 100) * Look.Get("MusicBoost", 100) / 100
	end

	----------------------------------------------------------------------------------------------------------
	-- 3D lyrics. Each line gets a spot in the view, tilted a little, and moves with the camera for the Follow Time. Then
	-- it stays there in the world: walk around it, or read it from behind. The next line gets another spot and pushes it
	-- up, so the last lines are a stack over the newest one that fades with age.
	----------------------------------------------------------------------------------------------------------

	local World = { Boards = {}, Spot = 0 }
	local LyricFont = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.ExtraBold, Enum.FontStyle.Normal)
	local LyricSize = 92
	local PixelsPerStud = 30
	local Depth = 5 -- copies behind each other that make the letters thick
	local MaxRow = 640
	local Margin = 60 -- room for a word to pop past its place
	local Halo = { 4, 9, 15, 22 } -- glow: a wider and wider outline on each layer behind the lit one
	local Faded = { 0.5, 0.26, 0.11 } -- how much is left of a line after 1, 2 and 3 newer ones. The next one takes the rest
	local Shrunk = { 0.5, 0.36, 0.28 } -- and its size
	local FadeTime = 8 -- seconds until an old line is gone, however few come after it
	local WordSizes = {}

	-- where a line appears: part of the view sideways and up, then yaw and roll in degrees. The older lines go above.
	local Spots = {
		{ -0.13, 0.15, -20, 10 },
		{ 0.14, 0.13, 20, -7 },
		{ -0.06, 0.19, -12, -6 },
		{ 0.12, 0.17, 16, 9 },
		{ -0.15, 0.12, -24, 6 },
	}

	local WordWidth = function(text)
		local Known = WordSizes[text]

		if Known then
			return Known
		end

		local Ok, Bounds = pcall(function()
			return TextService:GetTextBoundsAsync(New("GetTextBoundsParams", {
				Font = LyricFont,
				Size = LyricSize,
				Text = text,
				Width = 100000,
			}))
		end)

		Known = Ok and Bounds.X or (utf8.len(text) or #text) * LyricSize * 0.55
		WordSizes[text] = Known

		return Known
	end

	-- Places the words of a line on its canvas. It waits for text measurements, so it runs when lyrics load.
	local LayOut = function(line)
		local Gap, RowHeight = LyricSize * 0.27, LyricSize * 1.08
		local Rows, Row = {}, { Width = 0 }
		local Pen = 0

		for _, word in line.Words do
			word.Width = WordWidth(word.Text)

			if Row[1] and Pen + word.Width > MaxRow then
				Rows[#Rows + 1] = Row
				Row, Pen = { Width = 0 }, 0
			end

			Row[#Row + 1] = word
			word.X = Pen + word.Width / 2
			Row.Width = Pen + word.Width
			Pen = Row.Width + (word.Space and Gap or 0)
		end

		if Row[1] then
			Rows[#Rows + 1] = Row
		end

		local Widest = 0

		for _, row in Rows do
			Widest = math.max(Widest, row.Width)
		end

		line.Width = Widest + Margin * 2
		line.Height = #Rows * RowHeight + Margin * 2

		for index, row in Rows do
			for number = 1, #row do
				local word = row[number]

				word.X += Margin + (Widest - row.Width) / 2
				word.Y = Margin + (index - 0.5) * RowHeight
			end
		end
	end

	local Root3D = New("Folder", { Name = "World" }, Root)

	local MakePlate = function()
		return New("Part", {
			Anchored = true,
			CanCollide = false,
			CanQuery = false,
			CanTouch = false,
			CastShadow = false,
			Transparency = 1,
		}, Root3D)
	end

	local MakeSide = function(part, face, width, height)
		local Gui = New("SurfaceGui", {
			Adornee = part,
			CanvasSize = Vector2.new(width, height),
			Enabled = false,
			Face = face,
			LightInfluence = 0,
			ResetOnSpawn = false,
			SizingMode = Enum.SurfaceGuiSizingMode.FixedSize,
			ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		}, Root3D)

		Gui.Active = false

		return Gui
	end

	-- How far the way to a spot is clear, 0 to 1. Zones and other unseen parts do not count.
	local ClearShare = function(from, to)
		local Params = RaycastParams.new()
		local Skip = { Players.LocalPlayer.Character }

		Params.FilterType = Enum.RaycastFilterType.Exclude
		Params.IgnoreWater = true

		for _ = 1, 8 do
			Params.FilterDescendantsInstances = Skip

			local Hit = workspace:Raycast(from, to - from, Params)

			if not Hit then
				return 1
			end

			if Hit.Instance:IsA("Terrain") or Hit.Instance.Transparency < 0.8 then
				return Hit.Distance / (to - from).Magnitude
			end

			Skip[#Skip + 1] = Hit.Instance
		end

		return 1
	end

	-- the player's own view, also while the camera lock shows another one
	local PlayerView = function()
		return World.View or workspace.CurrentCamera.CFrame
	end

	-- How far a board has to move right and up to be whole on the screen, and whether it is small enough for that.
	local Overhang = function(view, frame, width, height)
		local Camera = workspace.CurrentCamera
		local Tall = math.tan(math.rad(Camera.FieldOfView) / 2) * 0.94
		local Wide = Tall * Camera.ViewportSize.X / Camera.ViewportSize.Y
		local Left, Right, Down, Up = -math.huge, math.huge, -math.huge, math.huge

		for _, corner in { { -0.5, -0.5 }, { 0.5, -0.5 }, { -0.5, 0.5 }, { 0.5, 0.5 } } do
			local At = view:PointToObjectSpace((frame * CFrame.new(corner[1] * width, corner[2] * height, 0)).Position)
			local Ahead = math.max(-At.Z, 0.1)

			Left, Right = math.max(Left, -Ahead * Wide - At.X), math.min(Right, Ahead * Wide - At.X)
			Down, Up = math.max(Down, -Ahead * Tall - At.Y), math.min(Up, Ahead * Tall - At.Y)
		end

		local Fits = Left <= Right and Down <= Up

		return Left <= Right and math.clamp(0, Left, Right) or (Left + Right) / 2,
			Down <= Up and math.clamp(0, Down, Up) or (Down + Up) / 2,
			Fits
	end

	-- Where a board goes in the player's view, whole on the screen, and the studs one canvas pixel takes there.
	-- With above, a tall one goes lower: that many times its height should fit over it, for the older lines.
	local PickSpot = function(spot, width, height, above)
		local Camera = workspace.CurrentCamera
		local View = PlayerView()
		local Shown = World.Shown or View
		local Eye = View.Position
		local Character = Players.LocalPlayer.Character
		local Body = Character and Character:FindFirstChild("HumanoidRootPart")
		local Behind = Body and (Body.Position - Eye).Magnitude or 0
		local Reach = math.clamp(Behind, 0, 40) + 17
		local ViewHeight = 2 * Reach * math.tan(math.rad(Camera.FieldOfView) / 2)
		local ViewWidth = ViewHeight * math.min(Camera.ViewportSize.X / Camera.ViewportSize.Y, 1.8)
		local Unit, Frame

		-- The camera lock can show another view than the player's own. Turn towards it until the board is in it, and
		-- use that view itself when turning is not enough. Not from far off: the camera has to come back to the player.
		local Turns = (Shown.Position - Eye).Magnitude < 1.5 * Reach and 11 or 10

		for turn = 0, Turns do
			local From = turn > 10 and Shown or View:Lerp(CFrame.new(Eye) * Shown.Rotation, turn / 10)
			local Pitch = math.asin(math.clamp(From.LookVector.Y, -1, 1))
			-- looking down at your feet should not put the text at your feet
			local Rise = math.clamp((math.clamp(Pitch, -0.08, 0.5) - Pitch) * Reach, -0.1 * ViewHeight, 0.1 * ViewHeight)
			local High = spot[2] * ViewHeight + Rise

			Unit = Reach / 22 / PixelsPerStud * Setting("MusicSize", 100) / 100

			if above then
				High = math.min(High, math.max(0.1 * ViewHeight, ViewHeight / 2 - (0.5 + above) * (height - Margin * 2) * Unit))
			end

			local Middle = From * CFrame.new(spot[1] * ViewWidth, High, -Reach)

			Frame = CFrame.lookAt(Middle.Position, From.Position) * CFrame.Angles(0, math.rad(spot[3]), math.rad(spot[4]))

			for _ = 1, 12 do
				local X, Y, Fits = Overhang(From, Frame, width * Unit, height * Unit)

				Frame += From.RightVector * X + From.UpVector * Y

				if Fits then
					break
				end

				Unit *= 0.85
			end

			local X, Y = Overhang(Shown, Frame, width * Unit, height * Unit)

			if math.abs(X) + math.abs(Y) < 0.01 then
				break
			end
		end

		return View:ToObjectSpace(Frame), Unit
	end

	-- Where a board belongs. World.Step draws it there, or swaying around it. size: the studs one canvas pixel takes
	local Move = function(board, frame, size)
		board.Frame, board.Size = frame, size
	end

	local Draw = function(board, frame, size)
		board.DrawnFrame, board.DrawnSize = frame, size

		for layer, plate in board.Plates do
			plate.Part.Size = Vector3.new(board.Width * size, board.Height * size, 0.001)
			plate.Part.CFrame = frame * CFrame.new(0, 0, (layer - 1) * 0.1 * size * PixelsPerStud)
		end
	end

	-- Puts a board where it belongs in the player's view right now, in front of any wall and the ground.
	local Place = function(board)
		local View = PlayerView()
		local Eye = View.Position
		local Frame, Unit = View * board.InView, board.Unit
		local Share = 1

		for _, side in { -0.5, 0, 0.5 } do
			-- the middle, and the foot of the text with room to sway: the ground is in the way there first
			for _, down in { 0, board.Height / 2 - Margin + 30 } do
				Share = math.min(Share, ClearShare(Eye, (Frame * CFrame.new(side * board.Width * Unit, -down * Unit, 0)).Position))
			end
		end

		if Share < 1 then
			-- closer and smaller by the same share: it looks as big, in front of what was in the way
			Share = math.max(Share * 0.92, 0.25)
			Unit *= Share
			Frame = CFrame.new(Eye:Lerp(Frame.Position, Share)) * Frame.Rotation
		end

		board.Reach = (Frame.Position - Eye).Magnitude
		Move(board, Frame, Unit)

		-- where the camera lock looks at it from: nearly straight, so the letters keep their depth
		local Side = (Frame * CFrame.new(0.14 * board.Reach, 0, -0.8 * board.Reach)).Position - Frame.Position

		board.Eye = Eye
		board.Seat = Side * math.max(0.3, ClearShare(Frame.Position, Frame.Position + Side) * 0.95)
	end

	local DropBoard = function(board)
		for _, plate in board.Plates do
			plate.Front:Destroy()
			plate.Back:Destroy()
			plate.Part:Destroy()
		end
	end

	World.Clear = function()
		for _, board in World.Boards do
			DropBoard(board)
		end

		table.clear(World.Boards)
	end

	-- lets go of what is up: it fades where it hangs
	World.Release = function()
		for _, board in World.Boards do
			board.Old = board.Old or os.clock()
		end
	end

	-- makes room for a new line: every line that is up gets one older
	World.Push = function()
		local Rank = 0

		World.Release()

		for index = #World.Boards, 1, -1 do
			local Board = World.Boards[index]

			if Board.Line then
				Rank += 1
				Board.Rank, Board.Offset = Rank, nil
			end
		end
	end

	-- Moves the older lines to their places above the newest one. They go with it while it follows the camera.
	World.Stack = function(delta)
		local Newest = World.Boards[#World.Boards]

		if not Newest or not Newest.Line or Newest.Old then
			return
		end

		local Top = (Newest.Height / 2 - Margin) * Newest.Size

		for index = #World.Boards - 1, 1, -1 do
			local Board = World.Boards[index]

			if not Board.Rank then
				continue
			end

			local Size = Newest.Size * (Shrunk[Board.Rank] or Shrunk[#Shrunk])
			local Tall = (Board.Height - Margin * 2) * Size
			-- the way back stays within the room that Place leaves in front of a wall
			local Goal = CFrame.new(0, Top + 14 * Size + Tall / 2, 0.025 * Board.Rank * Newest.Reach)
			local Dim = Board.Rank <= Look.Get("MusicStack", 3) and Faded[Board.Rank] or 0
			local Share = 1 - math.exp(-9 * delta)

			Top += 14 * Size + Tall

			if not Board.Offset then
				Board.Offset = Newest.Frame:ToObjectSpace(Board.Frame)

				-- the player went away from it: it comes up from right under its place
				if Board.Offset.Position.Magnitude > Newest.Reach then
					Board.Offset = Goal * CFrame.new(0, -Tall, 0)
				end
			end

			if (Board.Offset.Position - Goal.Position).Magnitude < 0.01 then
				Share = 1
			end

			Board.Offset = Board.Offset:Lerp(Goal, Share)
			Board.Dim += (Dim - Board.Dim) * Share
			Board.Lag += (Board.Rank * 0.4 - Board.Lag) * Share

			local Frame = Newest.Frame * Board.Offset

			if Frame ~= Board.Frame then
				Move(Board, Frame, Board.Size + (Size - Board.Size) * Share)
			end
		end
	end

	World.ShowLine = function(line)
		if not line.Width or #line.Words == 0 then
			World.Release()
			return
		end

		World.Push()
		World.Spot = World.Spot % #Spots + 1

		local Above = 0

		for rank = 1, Look.Get("MusicStack", 3) do
			Above += Shrunk[rank] or 0
		end

		local InView, Unit = PickSpot(Spots[World.Spot], line.Width, line.Height, Above)
		local Board = {
			Line = line,
			InView = InView,
			Unit = Unit,
			Width = line.Width,
			Height = line.Height,
			Made = os.clock(),
			Dim = 1,
			Lag = 0, -- an older line sways a little after the one under it
			Plates = {},
			Labels = {},
			Seen = {},
		}

		for Layer = 1, Depth do
			local Part = MakePlate()
			local Plate = {
				Part = Part,
				Front = MakeSide(Part, Enum.NormalId.Front, line.Width, line.Height),
				Back = MakeSide(Part, Enum.NormalId.Back, line.Width, line.Height),
			}

			Board.Plates[Layer] = Plate

			-- the game's exposure turns plain white gray
			if Layer == 1 then
				Plate.Front.Brightness = 1.5
			elseif Layer == Depth then
				Plate.Back.Brightness = 1.5
			end

			for index, word in line.Words do
				local Inner = line.Width - Margin * 2
				local Middle = (word.X - Margin) / Inner
				local Half = word.Width / 2 / Inner
				local Colors = Look.Slice(Middle - Half, Middle + Half)

				Board.Labels[index] = Board.Labels[index] or {}

				for side, gui in { Plate.Front, Plate.Back } do
					-- layers behind the lit face, each a little lower: a drop shadow from any angle
					local Under = side == 1 and Layer - 1 or Depth - Layer
					local Label = New("TextLabel", {
						AnchorPoint = Vector2.new(0.5, 0.5),
						BackgroundTransparency = 1,
						FontFace = LyricFont,
						Position = UDim2.fromOffset(word.X + Under * 1.6, word.Y + Under * 1.6),
						Size = UDim2.fromOffset(word.Width + 8, LyricSize * 1.3),
						Text = word.Text,
						TextSize = LyricSize,
						TextWrapped = false,
						Visible = false,
					}, gui)

					local Glow = nil

					if Under == 0 and Look.Points then
						New("UIGradient", { Color = Colors }, Label)
					elseif Under > 0 and Look.Glow > 0 then
						Glow = New("UIStroke", { Color = White, Thickness = Halo[Under], Transparency = 1 }, Label)
						New("UIGradient", { Color = Colors }, Glow)
					end

					table.insert(Board.Labels[index], {
						Label = Label,
						Front = side == 1,
						X = word.X + Under * 1.6,
						Y = word.Y + Under * 1.6,
						Scale = New("UIScale", {}, Label),
						Lit = Under == 0,
						Color = Look.Points and (Under == 0 and White or Look.At(Middle):Lerp(Black, 0.72)),
						Glow = Glow,
					})
				end
			end
		end

		Place(Board)
		World.Boards[#World.Boards + 1] = Board
	end

	-- the song's name, when it starts: a thin card in the accent
	World.ShowTitle = function(title, artist)
		local Width = math.clamp(math.max(WordWidth(title) * 0.62, 520) + 120, 640, 1300)
		local Height = 250
		local InView, Unit = PickSpot({ 0.17, 0.04, 20, 5 }, Width, Height)
		local Part = MakePlate()
		local Board = {
			InView = InView,
			Unit = Unit,
			Width = Width,
			Height = Height,
			Made = os.clock(),
			Plates = {},
			Fades = {},
		}

		Board.Plates[1] = {
			Part = Part,
			Front = MakeSide(Part, Enum.NormalId.Front, Width, Height),
			Back = MakeSide(Part, Enum.NormalId.Back, Width, Height),
		}

		for _, gui in { Board.Plates[1].Front, Board.Plates[1].Back } do
			local Text = function(text, y, height, size, color, clear)
				local Label = New("TextLabel", {
					AnchorPoint = Vector2.new(0.5, 0),
					BackgroundTransparency = 1,
					FontFace = LyricFont,
					Position = UDim2.new(0.5, 0, 0, y),
					Size = UDim2.new(1, -40, 0, height),
					Text = text,
					TextColor3 = color,
					TextSize = size,
					TextTransparency = 1,
					TextTruncate = Enum.TextTruncate.AtEnd,
				}, gui)

				Board.Fades[#Board.Fades + 1] = { Label, "TextTransparency", clear }

				return Label
			end

			for _, y in { 18, Height - 18 } do
				local Rule = New("Frame", {
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundColor3 = Accent():Lerp(White, 0.35),
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					Position = UDim2.new(0.5, 0, 0, y),
					Size = UDim2.new(1, 0, 0, 4),
				}, gui)

				New("UIGradient", {
					Transparency = NumberSequence.new({
						NumberSequenceKeypoint.new(0, 1),
						NumberSequenceKeypoint.new(0.3, 0),
						NumberSequenceKeypoint.new(0.7, 0),
						NumberSequenceKeypoint.new(1, 1),
					}),
				}, Rule)
				Board.Fades[#Board.Fades + 1] = { Rule, "BackgroundTransparency", 0 }
			end

			Text("NOW PLAYING", 36, 34, 28, White, 0.35)
			Text(title, 72, 84, 64, Accent():Lerp(White, 0.45), 0)
			Text(artist or "", 162, 46, 38, White, 0.2)
		end

		Place(Board)
		World.Boards[#World.Boards + 1] = Board
	end

	local BackOut = function(x)
		local y = x - 1

		return 1 + 2.7 * y * y * y + 1.7 * y * y
	end

	-- The camera lock: glides from line to line. Only the camera's CFrame is written, after the game has set it, and
	-- the game gets its own back before it moves the camera again (see Return). So its type and subject stay as they
	-- are, and letting go leads back to where the player looks.
	local Lock = { Share = 0 }

	Lock.Return = function()
		if Lock.Own then
			workspace.CurrentCamera.CFrame = Lock.Own
			Lock.Own = nil
		end
	end

	Lock.Step = function(delta, playing)
		local Camera = workspace.CurrentCamera
		local View = PlayerView()
		local Board = nil

		for _, board in World.Boards do
			Board = board.Line and not board.Old and board or Board
		end

		-- shift lock and first person: the mouse turns the view, and the character faces where the camera looks
		local Aiming = UserInputService.MouseBehavior == Enum.MouseBehavior.LockCenter
		local On = Board ~= nil and playing and not Aiming and Setting("MusicCameraLock", false)

		if Camera.CameraType == Enum.CameraType.Scriptable then
			Lock.Share = 0 -- a cutscene
			On = false
		end

		Lock.Share = math.clamp(Lock.Share + (On and delta or -delta) / (Aiming and 0.2 or 0.8), 0, 1)

		if Lock.Share == 0 then
			Lock.Eye = nil
			World.Shown = nil
			return
		end

		if not Lock.Eye then
			Lock.Eye, Lock.EyeSpeed = View.Position, Vector3.zero
			Lock.Aim, Lock.AimSpeed = View.Position + View.LookVector * 20, Vector3.zero
			Lock.Up, Lock.UpSpeed = View.UpVector, Vector3.zero
		end

		if On then
			local Near = 1.05 - 0.1 * math.min(1, (os.clock() - Board.Made) / 5) -- a slow push in

			local Walked = View.Position - Board.Eye

			-- it goes along with a walking player, but not so far that it passes the text
			Walked *= math.min(1, 0.6 * Board.Reach / math.max(Walked.Magnitude, 0.01))
			Lock.ToEye = Board.Frame.Position + Board.Seat * Near + Walked
			Lock.ToAim = Board.Frame.Position
			Lock.ToUp = Vector3.yAxis:Lerp(Board.Frame.UpVector, 0.7)
		end

		Lock.Eye, Lock.EyeSpeed = Core.Settle(Lock.Eye, Lock.EyeSpeed, Lock.ToEye, 5.5, delta)
		Lock.Aim, Lock.AimSpeed = Core.Settle(Lock.Aim, Lock.AimSpeed, Lock.ToAim, 6.5, delta)
		Lock.Up, Lock.UpSpeed = Core.Settle(Lock.Up, Lock.UpSpeed, Lock.ToUp, 5.5, delta)
		Lock.Own = View

		local Share = Lock.Share * Lock.Share * (3 - 2 * Lock.Share)

		World.Shown = View:Lerp(CFrame.lookAt(Lock.Eye, Lock.Aim, Lock.Up), Share)
		Camera.CFrame = World.Shown
	end

	World.Loud, World.Beat = 0, 0

	-- a hit is the song getting louder than it was a moment ago, 0 to 1
	World.Listen = function(delta)
		local Now = Sound and Sound.IsPlaying and Sound.PlaybackLoudness or 0
		local Hit = World.Loud > 1 and math.clamp(Now / World.Loud - 1, 0, 1) or 0

		World.Loud += (Now - World.Loud) * (1 - math.exp(-2 * delta))
		World.Beat = math.max(Hit, World.Beat * math.exp(-7 * delta))
	end

	-- moves one word of a line away from its place, in pixels and degrees
	local Nudge = function(board, number, y, tilt)
		for _, copy in board.Labels[number] do
			if copy.Front == board.InFront then
				copy.Label.Position = UDim2.fromOffset(copy.X, copy.Y + y)
				copy.Label.Rotation = tilt
			end
		end
	end

	-- Draws every board for this moment of the song. Words follow the song's time, so a seek redraws them.
	World.Step = function(now, delta)
		local Eye = workspace.CurrentCamera.CFrame.Position
		local Clocked = os.clock()
		local Sway = Setting("MusicSway", true)

		World.Listen(delta)

		for index = #World.Boards, 1, -1 do
			local Board = World.Boards[index]
			local Gone = Board.Old and (Clocked - Board.Old) / (Board.Line and FadeTime or 0.9) or 0

			if Board.Fades and not Board.Old and Clocked - Board.Made > 6 then
				Board.Old = Clocked
			end

			if Gone >= 1 or Board.Rank and Board.Dim < 0.01 then
				DropBoard(Board)
				table.remove(World.Boards, index)
				continue
			end

			local InFront = Board.Frame:PointToObjectSpace(Eye).Z < 0

			if Board.InFront ~= InFront then
				Board.InFront = InFront

				for _, plate in Board.Plates do
					plate.Front.Enabled = InFront
					plate.Back.Enabled = not InFront
				end
			end

			local Frame, Size = Board.Frame, Board.Size

			if Sway and Board.Line then
				local At = Clocked - Board.Lag

				Frame *= CFrame.new(0, 12 * Size * math.sin(At * 1.1), 0)
					* CFrame.Angles(math.rad(2) * math.sin(At * 0.8 + 2), math.rad(6) * math.sin(At * 0.9), math.rad(2) * math.sin(At * 1.3 + 1))
				Size *= 1 + 0.07 * World.Beat * Board.Dim
			end

			if Board.DrawnFrame ~= Frame or Board.DrawnSize ~= Size then
				Draw(Board, Frame, Size)
			end

			if Board.Fades then
				local Alpha = math.min(1, (Clocked - Board.Made) / 0.5) * (1 - Gone)

				if Board.Alpha ~= Alpha then
					Board.Alpha = Alpha

					for _, fade in Board.Fades do
						fade[1][fade[2]] = 1 - (1 - fade[3]) * Alpha
					end
				end

				continue
			end

			local Bright = Accent()
			local Edge = Bright:Lerp(Black, 0.72)
			local Left = math.round(Board.Dim * (1 - Gone) * 100) / 100 -- in steps: a slow fade is not a repaint every frame

			for number, word in Board.Line.Words do
				-- starts a touch early: the word lands on the beat instead of leaving on it
				local Age = now - word.Time + 0.06
				local In = Board.Old and Board.Seen[number] and 1 or math.clamp(Age / 0.26, 0, 1)
				local Glow = math.clamp(1 - Age / 0.9, 0, 1) * Left
				local State = In + Left * 10 + Glow * 100

				if Sway and In > 0 and not Board.Still then
					-- a word swings in from below, then rides a wave that runs along the line
					local Off = 1 - BackOut(In)

					Nudge(Board, number,
						46 * Off + 7 * math.sin(Clocked * 2.4 - number * 0.7),
						(number % 2 == 0 and 14 or -14) * Off + 1.8 * math.sin(Clocked * 2 - number * 0.9))
				elseif Board.Swayed and not Sway then
					Nudge(Board, number, 0, 0)
				end

				if In <= 0 and not Board.Seen[number] or Board.Seen[number] == State then
					continue
				end

				Board.Seen[number] = State

				local Size = 1 + 0.55 * (1 - BackOut(In))
				local Clear = 1 - math.min(1, In * 1.6) * Left

				for _, copy in Board.Labels[number] do
					copy.Label.Visible = In > 0
					copy.Label.TextColor3 = copy.Color or copy.Lit and White:Lerp(Bright, Glow * 0.55) or Edge
					copy.Label.TextTransparency = Clear
					copy.Scale.Scale = Size

					if copy.Glow then
						-- flares up as the word is sung
						copy.Glow.Transparency = 1 - (1 - Clear) * Look.Glow * (0.28 + 0.4 * Glow)
					end
				end
			end

			Board.Swayed = Sway
			Board.Still = Board.Old ~= nil -- the words of an older line rest: only the line sways
		end
	end

	----------------------------------------------------------------------------------------------------------
	-- Lyrics on the screen
	----------------------------------------------------------------------------------------------------------

	local Flat = New("ScreenGui", {
		Name = "Screen",
		DisplayOrder = 990,
		Enabled = false,
		IgnoreGuiInset = true,
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	}, Root)
	local FlatBox = New("Frame", {
		AnchorPoint = Vector2.new(0.5, 1),
		BackgroundTransparency = 1,
		Position = UDim2.fromScale(0.5, 0.8),
		Size = UDim2.new(0.8, 0, 0, 130),
	}, Flat)

	local FlatLine = function(y, height, size, clear)
		local Label = New("TextLabel", {
			BackgroundTransparency = 1,
			FontFace = LyricFont,
			Position = UDim2.fromOffset(0, y),
			Size = UDim2.new(1, 0, 0, height),
			Text = "",
			TextColor3 = White,
			TextSize = size,
			TextTransparency = clear,
			TextTruncate = Enum.TextTruncate.AtEnd,
		}, FlatBox)

		New("UIStroke", { Color = Black, Thickness = 1.5, Transparency = math.min(1, 0.35 + clear) }, Label)

		return Label
	end

	local FlatBefore = FlatLine(0, 28, 20, 0.55)
	local FlatNow = FlatLine(32, 56, 40, 0)
	local FlatAfter = FlatLine(94, 28, 20, 0.55)
	FlatNow.RichText = true
	FlatNow.TextTruncate = Enum.TextTruncate.None
	FlatNow.TextScaled = true
	New("UITextSizeConstraint", { MaxTextSize = 40 }, FlatNow)

	local FlatSung, FlatStamp = nil, nil
	local FlatColors = New("UIGradient", {}, FlatNow)
	local FlatGlow = {}

	-- an outline of text on the screen stays thin, so the glow is a row of blurred spots behind it
	for index = 1, 8 do
		local Spot = New("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), BackgroundTransparency = 1, ZIndex = 0 }, FlatBox)

		FlatGlow[index] = New("UIShadow", { BlurRadius = UDim.new(0, 24), Spread = UDim2.fromOffset(18, 18) }, Spot)
	end

	-- the label is wider than its text, so the gradient is squeezed to where the text is
	local ColorFlat = function()
		local Share = FlatNow.TextBounds.X / math.max(1, FlatNow.AbsoluteSize.X)
		local From = math.clamp(0.5 - Share / 2, 0.001, 0.49)
		local Points = { ColorSequenceKeypoint.new(0, Look.At(0)) }

		for step = 0, 8 do
			Points[#Points + 1] = ColorSequenceKeypoint.new(From + (1 - 2 * From) * step / 8, Look.At(step / 8))
		end

		Points[#Points + 1] = ColorSequenceKeypoint.new(1, Look.At(1))

		FlatColors.Color = Look.Points and ColorSequence.new(Points) or ColorSequence.new(White)

		for index, glow in FlatGlow do
			local At = (index - 0.5) / #FlatGlow

			glow.Enabled = Look.Glow > 0 and FlatNow.TextBounds.X > 0
			glow.Color = Look.At(At)
			glow.Transparency = 0.6 * (1 - Look.Glow)
			glow.Parent.Position = UDim2.new(From + (1 - 2 * From) * At, 0, 0, 60)
			glow.Parent.Size = UDim2.new((1 - 2 * From) / #FlatGlow, 0, 0, 26)
		end
	end

	local PaintFlat = function(now)
		local Current = Lines[Shown]
		local Sung = 0

		for index, word in Current and Current.Words or {} do
			if word.Time <= now + 0.06 then
				Sung = index
			end
		end

		if FlatSung == Shown * 1000 + Sung and FlatStamp == Look.Stamp then
			return
		end

		FlatStamp = Look.Stamp

		FlatSung = Shown * 1000 + Sung
		FlatBefore.Text = Lines[Shown - 1] and Lines[Shown - 1].Text or ""
		FlatAfter.Text = Lines[Shown + 1] and Lines[Shown + 1].Text or ""

		local Out, Waiting = "", false

		for index, word in Current and Current.Words or {} do
			if index > Sung and not Waiting then
				Out ..= '<font transparency="0.6">'
				Waiting = true
			end

			Out ..= string.gsub(word.Text, '[&<>"\']', { ["&"] = "&amp;", ["<"] = "&lt;", [">"] = "&gt;", ['"'] = "&quot;", ["'"] = "&apos;" })
			Out ..= word.Space and " " or ""
		end

		FlatNow.Text = Out .. (Waiting and "</font>" or "")
		ColorFlat()
	end

	----------------------------------------------------------------------------------------------------------
	-- Visualizer: neon bars over their own reflection, on the screen or tilted in the 3D world, over everything in it
	----------------------------------------------------------------------------------------------------------

	local Bars = { List = {}, Mode = "Off", Count = 0, Stamp = 0, Top = -60 }
	local BarsWidth, BarsFloor, BarsHeight = 1200, 290, 430 -- pixels. Under the floor is the reflection.

	-- The spectrum of this moment, or nil. A Sound cannot be analyzed, only an AudioPlayer: so a second one plays along
	-- that is not wired to any speaker.
	Bars.Hear = function(active)
		local Ear = Bars.Ear

		if not Ear or Ear.Of ~= Sound then
			if Ear then
				Ear.Box:Destroy()
			end

			Ear = { Of = Sound, Moved = 0, Box = New("Folder", { Name = "Spectrum" }, Root) }
			Bars.Ear = Ear
			Bars.Top = -60
			pcall(function()
				local Player = New("AudioPlayer", { Asset = Sound.SoundId }, Ear.Box)

				Ear.Analyzer = New("AudioAnalyzer", {}, Ear.Box)
				New("Wire", { SourceInstance = Player, TargetInstance = Ear.Analyzer }, Ear.Box)
				Ear.Player = Player
			end)
		end

		local Player = Ear.Player

		if not Player or not Player.IsReady then
			return nil
		end

		if Player.IsPlaying ~= active then
			if active then
				Player:Play()
			else
				Player:Stop()
			end
		end

		if active and math.abs(Player.TimePosition - Clock) > 0.12 and os.clock() - Ear.Moved > 1 then
			Ear.Moved = os.clock()
			Player.TimePosition = Clock
		end

		local Spectrum = active and Ear.Analyzer:GetSpectrum()

		return Spectrum and #Spectrum > 0 and Spectrum or nil
	end

	Bars.Paint = function()
		Bars.Stamp = Look.Stamp

		for index, bar in Bars.List do
			local Color = Look.At((index - 0.5) / #Bars.List)

			bar.Body.BackgroundColor3 = Color
			bar.Mirror.BackgroundColor3 = Color
			bar.Edge.Color = Color:Lerp(White, 0.4)
			bar.Glow.Color = Color
			bar.Glow.Enabled = Look.Glow > 0
			bar.Glow.Transparency = 0.4 * (1 - Look.Glow)
			bar.Glow.BlurRadius = UDim.new(0, 18 + 26 * Look.Glow)
			bar.Glow.Spread = UDim2.fromOffset(6 + 28 * Look.Glow, 6 + 28 * Look.Glow)
		end
	end

	Bars.Build = function(mode, count)
		if Bars.Holder then
			Bars.Holder:Destroy()
			Bars.Holder = nil
		end

		if mode == "Off" and Bars.Ear then
			Bars.Ear.Box:Destroy()
			Bars.Ear = nil
		end

		table.clear(Bars.List)
		Bars.Mode, Bars.Count = mode, count
		FlatBox.Position = UDim2.fromScale(0.5, 0.8)

		if mode == "Off" then
			return
		end

		Bars.Holder = New("Folder", { Name = "Visualizer" }, Root)

		local Canvas

		if mode == "3D" then
			Bars.Part = MakePlate()
			Bars.Part.Parent = Bars.Holder
			Bars.Gui = MakeSide(Bars.Part, Enum.NormalId.Front, BarsWidth, BarsHeight)
			Bars.Gui.AlwaysOnTop = true -- the ground would hide the reflection
			Bars.Gui.Parent = Bars.Holder
			Bars.View = workspace.CurrentCamera.CFrame.Rotation
			Canvas = Bars.Gui
		else
			Bars.Gui = New("ScreenGui", {
				DisplayOrder = 980,
				IgnoreGuiInset = true,
				ResetOnSpawn = false,
				ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
			}, Bars.Holder)
			Canvas = New("Frame", {
				AnchorPoint = Vector2.new(0.5, 1),
				BackgroundTransparency = 1,
				Size = UDim2.fromOffset(BarsWidth, BarsHeight),
			}, Bars.Gui)
			Bars.Canvas, Bars.Scale = Canvas, New("UIScale", {}, Canvas)
		end

		-- a soft shade behind the bars, or bright maps wash them out
		New("UIShadow", { BlurRadius = UDim.new(0, 90), Color = Black, Transparency = 0.6 }, New("Frame", {
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(90, 110),
			Size = UDim2.fromOffset(BarsWidth - 180, BarsHeight - 200),
			ZIndex = 0,
		}, Canvas))

		local Slot = (BarsWidth - 80) / count -- the glow needs room at the sides
		local Thick = math.max(2, math.round(Slot * 0.64))

		for index = 1, count do
			local X = 40 + (index - 0.5) * Slot
			local Body = New("Frame", {
				AnchorPoint = Vector2.new(0.5, 1),
				BorderSizePixel = 0,
				Position = UDim2.fromOffset(X, BarsFloor),
				ZIndex = 2,
			}, Canvas)
			local Mirror = New("Frame", {
				AnchorPoint = Vector2.new(0.5, 0),
				BorderSizePixel = 0,
				Position = UDim2.fromOffset(X, BarsFloor + 5),
			}, Canvas)

			New("UICorner", { CornerRadius = UDim.new(0, 2) }, Body)
			New("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(0.05, 0.6) }, Body)
			New("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(0.4, 1) }, Mirror)
			Bars.List[index] = {
				Body = Body,
				Mirror = Mirror,
				Edge = New("UIStroke", { Thickness = 1.5 }, Body),
				Glow = New("UIShadow", {}, Body),
				Thick = Thick,
				Level = 0,
			}
		end

		Bars.Paint()
	end

	Bars.Place = function(delta)
		local Camera = workspace.CurrentCamera
		local Size, Height = Look.Get("MusicVisualizerSize", 100) / 100, Look.Get("MusicVisualizerHeight", 15) / 100

		if Bars.Mode == "Screen" then
			local Scale = Camera.ViewportSize.X * 0.45 * Size / BarsWidth
			local Bottom = 1 - 0.7 * Height
			local Top = Bottom - BarsHeight * Scale / Camera.ViewportSize.Y

			Bars.Canvas.Position = UDim2.fromScale(0.5, Bottom)
			Bars.Scale.Scale = Scale
			-- the lyrics on the screen go over the bars when they would be in front of them
			FlatBox.Position = UDim2.fromScale(0.5, Bottom > 0.66 and math.clamp(Top, 0.2, 0.8) or 0.8)
			return
		end

		local View = Camera.CFrame
		local Body = Players.LocalPlayer.Character and Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
		local Reach = (Body and math.clamp((Body.Position - View.Position).Magnitude, 0, 40) or 0) + 17
		local Tall = 2 * Reach * math.tan(math.rad(Camera.FieldOfView) / 2)
		local Wide = Tall * math.min(Camera.ViewportSize.X / Camera.ViewportSize.Y, 1.8)

		-- it turns a moment after the camera does, so it looks like a thing in the world
		Bars.View = Bars.View:Lerp(View.Rotation, 1 - math.exp(-14 * delta))

		local Unit = Wide * 0.6 * Size / BarsWidth

		Bars.Part.Size = Vector3.new(BarsWidth * Unit, BarsHeight * Unit, 0.001)
		Bars.Part.CFrame = CFrame.new(View.Position) * Bars.View * CFrame.new(0, (0.6 * Height - 0.27) * Tall, -Reach) * CFrame.Angles(0, math.rad(180 + 22), 0)
	end

	Bars.Step = function(delta, loaded, active)
		local Mode = loaded and Setting("MusicVisualizer", "3D") or "Off"
		local Count = Look.Get("MusicBars", 16)

		if Mode ~= Bars.Mode or Count ~= Bars.Count then
			Bars.Build(Mode, Count)
		end

		if Mode == "Off" then
			return
		end

		if Bars.Stamp ~= Look.Stamp then
			Bars.Paint()
		end

		local Spectrum = Bars.Hear(active)
		local Levels, Highest = nil, 0

		if Spectrum then
			Levels, Bars.Top = Core.Bands(Spectrum, Count, math.max(-60, Bars.Top - 4 * delta))
		end

		for index, bar in Bars.List do
			local Goal = Levels and Levels[index] or 0

			bar.Level += (Goal - bar.Level) * (1 - math.exp((Goal > bar.Level and -30 or -9) * delta))
			Highest = math.max(Highest, bar.Level)

			local Height = math.round(4 + bar.Level * (BarsFloor - 40))

			if bar.Height ~= Height then
				bar.Height = Height
				bar.Body.Size = UDim2.fromOffset(bar.Thick, Height)
				bar.Mirror.Size = UDim2.fromOffset(bar.Thick, Height * 0.5)
			end
		end

		Bars.Gui.Enabled = active or Highest > 0.02

		if Bars.Gui.Enabled then
			Bars.Place(delta)
		end
	end

	----------------------------------------------------------------------------------------------------------
	-- Songs and lyrics
	----------------------------------------------------------------------------------------------------------

	local Display = function()
		return Setting("MusicDisplay", "3D")
	end

	local ApplyMemo = function(song)
		local Entry = Memory[song.Name]
		local Title, Artist = Core.SplitName(song.Name)

		Entry = type(Entry) == "table" and Entry or {}
		song.Title = type(Entry.Title) == "string" and Entry.Title or Title
		song.Artist = type(Entry.Artist) == "string" and Entry.Artist or Artist
		song.Offset = type(Entry.Offset) == "number" and Entry.Offset or 0
		song.Cover = nil

		if type(Entry.Cover) == "string" then
			local Path = CoverFolder .. "/" .. song.Name .. "." .. Entry.Cover

			pcall(function()
				song.Cover = isfile(Path) and getcustomasset(Path) or nil
			end)
		end
	end

	local ScanFolder = function()
		local Ok, Paths = pcall(listfiles, Folder)
		local Playing = Song and Song.Name

		table.clear(Songs)

		for _, path in Ok and Paths or {} do
			local File = string.match(path, "([^/\\]+)$")
			local Name, Kind = string.match(File or "", "^(.+)%.(%w+)$")

			if Name and Kinds[string.lower(Kind)] then
				local Entry = { Name = Name, Path = Folder .. "/" .. File }

				if Song and Playing == Name then
					Entry = Song
				else
					ApplyMemo(Entry)
				end

				Songs[#Songs + 1] = Entry
			end
		end

		table.sort(Songs, function(a, b)
			return string.lower(a.Name) < string.lower(b.Name)
		end)
	end

	local SetLyrics = function(lines, status)
		Lines = lines
		LyricStatus = status
		Shown = 0
		FlatSung = nil
		Ui.FillLyrics()
	end

	-- The body of a page, or nil, why, and what the site said. A page that is not there gives no reason.
	-- With input, it is posted as JSON.
	local Http = function(site, url, query, input)
		local Request = request or http_request or (type(syn) == "table" and syn.request)

		if type(Request) ~= "function" then
			return nil, "This executor has no request function to go online with."
		end

		local Parts = {}

		for key, value in query do
			Parts[#Parts + 1] = key .. "=" .. HttpService:UrlEncode(tostring(value))
		end

		local Headers = { ["User-Agent"] = "MusicPlayer", ["Content-Type"] = input and "application/json" or nil }

		-- the token is for Apify only: the files of the Spotify actor are on other sites
		if Token() and string.sub(url, 1, 22) == "https://api.apify.com/" then
			Headers.Authorization = "Bearer " .. Token()
		end

		local Ok, Answer = pcall(Request, {
			Url = url .. (Parts[1] and "?" .. table.concat(Parts, "&") or ""),
			Method = input and "POST" or "GET",
			Headers = Headers,
			Body = input and HttpService:JSONEncode(input) or nil,
		})

		if not Ok or type(Answer) ~= "table" then
			return nil, site .. " could not be reached."
		end

		if Answer.StatusCode ~= 200 and Answer.StatusCode ~= 201 then
			return nil, Answer.StatusCode ~= 404 and site .. " answered with an error." or nil, Answer.Body
		end

		return Answer.Body
	end

	local Decode = function(text)
		local Ok, Data = pcall(HttpService.JSONDecode, HttpService, text)

		return Ok and type(Data) == "table" and Data or nil
	end

	local Ask = function(site, url, query)
		local Body, Why = Http(site, url, query)

		if not Body then
			return nil, Why
		end

		return Decode(Body)
	end

	-- A YouTube or Spotify link through Apify: names the track, and returns its MP3 or nil and why.
	local Convert = function(track)
		local Actor, Input = Core.ReadActor(track.Route)
		-- the price is the actor's to change, so a song may cost 5 cents at most
		local Body, Why, Said = Http("The converter", "https://api.apify.com/v2/actors/" .. Actor .. "/runs", { maxTotalChargeUsd = 0.05, timeout = 240 }, Input)

		if not Body then
			local Trouble = Decode(Said or "")

			Trouble = Trouble and Trouble.error

			return nil, type(Trouble) == "table" and type(Trouble.message) == "string" and Core.ConverterTrouble(Trouble.message, OwnKey ~= "") or Why
		end

		local Answer = Decode(Body)
		local Run = Answer and Answer.data
		local Started = os.clock()

		-- a YouTube song takes over a minute, longer than some executors keep a request open: so many short ones
		while type(Run) == "table" and (Run.status == "READY" or Run.status == "RUNNING") and os.clock() - Started < 260 and not Closed do
			Answer = Decode(Http("The converter", "https://api.apify.com/v2/actor-runs/" .. Run.id, { waitForFinish = 15 }) or "")

			if Answer and type(Answer.data) == "table" then
				Run = Answer.data
			else
				task.wait(2)
			end
		end

		if type(Run) ~= "table" or Run.status ~= "SUCCEEDED" then
			return nil, "The converter could not finish this song. Try again."
		end

		Body, Why = Http("The converter", "https://api.apify.com/v2/datasets/" .. Run.defaultDatasetId .. "/items", {})

		if not Body then
			return nil, Why
		end

		local Found, Reason = Core.ReadConverted(Decode(Body))

		if not Found then
			return nil, Reason or "The converter did not find this song."
		end

		track.Title, track.Artist, track.Cover = Found.Title, Found.Artist, Found.Cover

		-- lyrics are found by the first artist, which this page has on its own
		if track.Site == "Spotify" then
			local Page = Http("Spotify", "https://open.spotify.com/embed" .. string.gsub(track.Route, "^/spotify", "/track"), {})
			local Title, Artist, Picture = Core.ReadSpotify(Decode(Page and string.match(Page, '<script id="__NEXT_DATA__"[^>]*>(.-)</script>') or ""))

			track.Title, track.Artist, track.Cover = Title or track.Title, Artist or track.Artist, Picture or track.Cover
		end

		track.IsLink = nil -- it has its name and cover now, so the file's own tags are not read

		return Http("The converter", Found.Url, {})
	end

	local HasSync = function(found)
		return type(found) == "table" and type(found.syncedLyrics) == "string" and found.syncedLyrics ~= ""
	end

	-- Returns the LRCLIB record to use, or nil and why.
	local Find = function(song, length)
		local Found, Why = nil, nil

		if song.Artist then
			Found, Why = Ask("LRCLIB", "https://lrclib.net/api/get", { track_name = song.Title, artist_name = song.Artist, duration = math.round(length) })

			if HasSync(Found) or Found and Found.instrumental == true then
				return Found
			end
		end

		if Why then
			return nil, Why
		end

		local List, ListWhy = Ask("LRCLIB", "https://lrclib.net/api/search", { q = song.Artist and song.Artist .. " " .. song.Title or song.Title })
		local Best, BestGap = nil, 4 -- a version with another length is timed differently

		for _, entry in List or {} do
			if HasSync(entry) and type(entry.duration) == "number" then
				local Gap = math.abs(entry.duration - length)

				if Gap < BestGap then
					Best, BestGap = entry, Gap
				end
			end
		end

		return Best, ListWhy
	end

	local LoadLyrics = function(song, ticket)
		local Path = Folder .. "/" .. song.Name .. ".lrc"
		local Found, Status = {}, nil

		SetLyrics({}, "Looking for lyrics.")

		if isfile(Path) then
			local Ok, Text = pcall(readfile, Path)

			Found = Ok and Core.ReadLrc(Text) or {}
			Status = #Found == 0 and "The .lrc file of this song has no timed lines." or nil
		else
			local Record, Why = Find(song, Sound.TimeLength)

			if ticket ~= Ticket then
				return
			end

			if HasSync(Record) then
				Found = type(Record.lyricsfile) == "string" and Core.ReadLyricsFile(Record.lyricsfile) or Core.ReadLrc(Record.syncedLyrics)

				if pcall(writefile, Path, Core.WriteLrc(Found, song.Title, song.Artist)) then
					Memo(song).Lyrics = true -- not the player's own file, so it goes when the song is deleted
					WriteMemory()
				end
			elseif Record then
				Status = "This song has no words."
			else
				Status = Why or "No synced lyrics found. To add them, put a .lrc file with the song's name in the Music folder."
			end
		end

		for _, line in Found do
			LayOut(line)

			if ticket ~= Ticket then
				return
			end
		end

		SetLyrics(Found, Status)
	end

	-- the song's own tags, once: they are remembered in library.json
	local LearnTags = function(song)
		local Entry = Memo(song)

		if Entry.Read then
			return
		end

		Entry.Read = true

		local Ok, Tags = pcall(function()
			return Core.ReadTags(readfile(song.Path))
		end)

		if Ok then
			Entry.Title, Entry.Artist = Tags.Title, Tags.Artist

			if Tags.Cover and #Tags.Cover < 3000000 and pcall(writefile, CoverFolder .. "/" .. song.Name .. "." .. Tags.CoverType, Tags.Cover) then
				Entry.Cover = Tags.CoverType
			end
		end

		WriteMemory()
		ApplyMemo(song)
	end

	local DropSound = function()
		Ready = false

		if Sound then
			Sound:Stop()
			Sound:Destroy()
			Sound = nil
		end
	end

	local Step -- plays the song after or before this one

	local Play = function(song)
		-- the same song again: start it over, its sound and lyrics are still here
		if song == Song and Ready then
			World.Clear()
			Clock, Shown, FlatSung = 0, 0, nil
			Sound.TimePosition = 0
			Sound:Play()

			return
		end

		Ticket += 1

		local Mine = Ticket

		DropSound()
		World.Clear()
		Song = song
		Clock = 0

		SetLyrics({}, "Loading.")
		Ui.PaintSong()

		task.spawn(function()
			local Player

			-- a load can fail once and work the next time
			for _ = 1, 3 do
				DropSound()

				local Ok, Asset = pcall(getcustomasset, song.Path)
				local Started = os.clock()

				Player = New("Sound", {
					Name = "Song",
					SoundId = Ok and Asset or "",
					Volume = Volume(),
				}, Root)
				Sound = Player

				while Mine == Ticket and not Player.IsLoaded and os.clock() - Started < (Ok and 2.5 or 0.5) do
					task.wait()
				end

				if Mine ~= Ticket then
					return
				end

				-- loaded or not: IsPlaying is true for a broken file too, but only a real song moves
				Player:Play()
				Started = os.clock()

				while Mine == Ticket and not Player.IsLoaded and Player.TimePosition == 0 and os.clock() - Started < 1 do
					task.wait()
				end

				if Mine ~= Ticket then
					return
				end

				if Player.IsLoaded or Player.TimePosition > 0 then
					Ready = true
					break
				end
			end

			if not Ready then
				DropSound()
				SetLyrics({}, "This song did not load after 3 tries. Press play to try again. If no song plays, rejoin the game.")
				Ui.PaintSong()

				return
			end

			Player.Ended:Connect(function()
				if Mine == Ticket then
					Step(1, true)
				end
			end)

			LearnTags(song)

			if Mine ~= Ticket then
				return
			end

			Ui.PaintSong()
			Ui.PaintRow(song)

			if Display() == "3D" then
				World.ShowTitle(song.Title, song.Artist)
			end

			LoadLyrics(song, Mine)
		end)
	end

	Step = function(way, ended)
		if #Songs == 0 then
			return
		end

		if ended and Setting("MusicRepeat", false) and Song then
			Play(Song)
			return
		end

		local At = Song and table.find(Songs, Song) or 0

		if Setting("MusicShuffle", false) and #Songs > 1 then
			local Pick = math.random(1, #Songs - 1)

			Play(Songs[Pick >= At and At > 0 and Pick + 1 or Pick])
			return
		end

		Play(Songs[(math.max(At, way > 0 and 0 or 1) - 1 + way) % #Songs + 1])
	end

	local Toggle = function()
		if not Song then
			Step(1)
		elseif not Sound then
			Play(Song)
		elseif Sound.IsPlaying then
			Sound:Pause()
		else
			Sound:Resume()
		end

		Ui.PaintSong()
	end

	local Seek = function(time)
		if not Ready then
			return
		end

		Clock = math.clamp(time, 0, math.max(0, Sound.TimeLength - 0.2))
		Sound.TimePosition = Clock
		Shown = 0
		World.Clear()
	end

	----------------------------------------------------------------------------------------------------------
	-- Page
	----------------------------------------------------------------------------------------------------------

	local Host = Kit.Host
	local Pad, Gap = 14, 8
	local IconCells = { play = 0, pause = 1, back = 2, next = 3, shuffle = 4, ["repeat"] = 5, volume = 6, refresh = 7 }

	local SetIcon = function(image, name)
		image.ImageRectOffset = Vector2.new(IconCells[name] * 48, 0)
	end

	local Icon = function(parent, name, size)
		local Image = New("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			Image = Kit.Icons,
			ImageRectSize = Vector2.new(48, 48),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(size, size),
		}, parent)

		Image:SetAttribute("ThemeFixed", true)
		SetIcon(Image, name)

		return Image
	end

	local Card = function(name, parent)
		local Frame = New("Frame", { Name = name, BorderSizePixel = 0 }, parent)
		local Edge = Stroke(Frame)

		Corner(Frame, UDim.new(0, 14))
		Painter(function()
			local Palette = Theme.GetPalette()
			local Glass = Theme.IsGlass()

			Frame.BackgroundColor3 = Palette.Section
			Frame.BackgroundTransparency = Theme.Transparency(Palette.SectionTransparency or 0)
			Edge.Color = Glass and White or Palette.SectionStroke
			Edge.Transparency = Glass and 0.92 or 0
		end)

		return Frame
	end

	local IconButton = function(parent, name, size, callback)
		local Button = New("TextButton", {
			Name = name,
			AutoButtonColor = false,
			BackgroundColor3 = White,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = UDim2.fromOffset(32, 32),
			Text = "",
		}, parent)

		Corner(Button, UDim.new(1, 0))
		Button.MouseEnter:Connect(function()
			Tween(Button, EaseFast, { BackgroundTransparency = 0.9 })
		end)
		Button.MouseLeave:Connect(function()
			Tween(Button, EaseFast, { BackgroundTransparency = 1 })
		end)
		Button.MouseButton1Click:Connect(callback)

		return Button, Icon(Button, name, size)
	end

	-- a round icon that starts and pauses, in the menu's gradient
	local PlayButton = function(parent, size)
		local Button = New("TextButton", {
			Name = "Play",
			AutoButtonColor = false,
			BackgroundColor3 = White,
			BorderSizePixel = 0,
			Size = UDim2.fromOffset(size, size),
			Text = "",
		}, parent)
		local Gradient = New("UIGradient", { Rotation = 20 }, Button)

		Corner(Button, UDim.new(1, 0))
		Button.MouseButton1Click:Connect(Toggle)
		Painter(function()
			Gradient.Color = Kit.AccentGradient()
		end)

		return Button, Icon(Button, "play", size * 0.46)
	end

	-- change(value, done): done is false while the knob is held
	local Bar = function(parent, change)
		local Hit = New("TextButton", {
			Name = "Bar",
			AutoButtonColor = false,
			BackgroundTransparency = 1,
			Text = "",
		}, parent)
		local Track = New("Frame", {
			AnchorPoint = Vector2.new(0, 0.5),
			BackgroundColor3 = White,
			BackgroundTransparency = 0.9,
			BorderSizePixel = 0,
			Position = UDim2.fromScale(0, 0.5),
			Size = UDim2.new(1, 0, 0, 6),
		}, Hit)
		local Fill = New("Frame", { BackgroundColor3 = White, BorderSizePixel = 0, Size = UDim2.fromScale(0, 1) }, Track)
		local Gradient = New("UIGradient", {}, Fill)
		local Knob = New("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = White,
			BorderSizePixel = 0,
			Position = UDim2.fromScale(0, 0.5),
			Size = UDim2.fromOffset(14, 14),
			ZIndex = 2,
		}, Track)
		local Self = { Frame = Hit, Track = Track, Fill = Fill, Knob = Knob, Held = false, Value = 0 }

		Knob:SetAttribute("ThemeFixed", true)
		Corner(Track, UDim.new(1, 0))
		Corner(Fill, UDim.new(1, 0))
		Corner(Knob, UDim.new(1, 0))
		Painter(function()
			Gradient.Color = Kit.AccentGradient()
		end)

		Self.Set = function(value)
			Self.Value = math.clamp(value, 0, 1)
			Fill.Size = UDim2.fromScale(Self.Value, 1)
			Knob.Position = UDim2.fromScale(Self.Value, 0.5)
		end

		local Drag = function(input, done)
			Self.Set((input.Position.X - Track.AbsolutePosition.X) / math.max(1, Track.AbsoluteSize.X))
			change(Self.Value, done)
		end

		local Press = function(input)
			return input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch
		end

		Hit.InputBegan:Connect(function(input)
			if Press(input) then
				Self.Held = true
				Drag(input, false)
			end
		end)
		Link(UserInputService.InputChanged:Connect(function(input)
			if Self.Held and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
				Drag(input, false)
			end
		end))
		Link(UserInputService.InputEnded:Connect(function(input)
			if Self.Held and Press(input) then
				Drag(input, true)
				Self.Held = false
			end
		end))

		return Self
	end

	local Scroller = function(parent)
		return New("ScrollingFrame", {
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			CanvasSize = UDim2.new(),
			ElasticBehavior = Enum.ElasticBehavior.Never,
			ScrollBarImageColor3 = White,
			ScrollBarImageTransparency = 0.8,
			ScrollBarThickness = 3,
			ScrollingDirection = Enum.ScrollingDirection.Y,
		}, parent)
	end

	local Minutes = function(time)
		time = math.max(0, math.floor(time))

		return string.format("%d:%02d", time // 60, time % 60)
	end

	local Cover = function(parent, size, radius)
		local Box = New("Frame", { Name = "Cover", BackgroundColor3 = White, BorderSizePixel = 0, Size = UDim2.fromOffset(size, size) }, parent)
		local Gradient = New("UIGradient", { Rotation = 45 }, Box)
		local Note = New("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			Image = Kit.Note,
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(0.42, 0.42),
		}, Box)
		local Picture = New("ImageLabel", {
			BackgroundTransparency = 1,
			ScaleType = Enum.ScaleType.Crop,
			Size = UDim2.fromScale(1, 1),
			ZIndex = 2,
		}, Box)

		Note:SetAttribute("ThemeFixed", true)
		Picture:SetAttribute("ThemeFixed", true)
		Corner(Box, UDim.new(0, radius))
		Corner(Picture, UDim.new(0, radius))
		Painter(function()
			Gradient.Color = Kit.AccentGradient()
		end)

		return Box, function(song)
			Picture.Image = song and song.Cover or ""
			Note.Visible = not (song and song.Cover)
		end
	end

	-- player card
	local Now = Card("Now", Host)
	local NowCover, SetCover = Cover(Now, 96, 12)
	local NowTitle = Line(Now, "Title", Kit.TitleFont, 21, 26)
	local NowArtist = Line(Now, "Artist", Kit.TextFont, 15, 20)
	local NowTime = Line(Now, "Time", Kit.TextFont, 14, 18)
	local NowLength = Line(Now, "Length", Kit.TextFont, 14, 18)
	local Controls = New("Frame", { Name = "Controls", BackgroundTransparency = 1 }, Now)

	NowCover.Position = UDim2.fromOffset(Pad, Pad)
	NowTitle.Position = UDim2.fromOffset(124, 13)
	NowTitle.Size = UDim2.new(1, -124 - Pad, 0, 26)
	NowArtist.Position = UDim2.fromOffset(124, 38)
	NowArtist.Size = UDim2.new(1, -124 - Pad, 0, 20)
	NowTime.Position = UDim2.fromOffset(124, 60)
	NowTime.Size = UDim2.fromOffset(40, 18)
	NowLength.AnchorPoint = Vector2.new(1, 0)
	NowLength.Position = UDim2.new(1, -Pad, 0, 60)
	NowLength.Size = UDim2.fromOffset(40, 18)
	NowLength.TextXAlignment = Enum.TextXAlignment.Right
	Controls.Position = UDim2.fromOffset(118, 80)
	Controls.Size = UDim2.new(1, -118 - Pad, 0, 36)
	New("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		Padding = UDim.new(0, 4),
		SortOrder = Enum.SortOrder.LayoutOrder,
		VerticalAlignment = Enum.VerticalAlignment.Center,
	}, Controls)

	local SeekBar = Bar(Now, function(value, done)
		if done and Sound then
			Seek(value * Sound.TimeLength)
		end
	end)

	SeekBar.Frame.Position = UDim2.fromOffset(166, 60)
	SeekBar.Frame.Size = UDim2.new(1, -166 - Pad - 42, 0, 18)

	local Switch = function(name, key, order)
		local Button, Image = IconButton(Controls, name, 17, function() end)

		Button.LayoutOrder = order

		local Paint = function()
			local On = Setting(key, false)

			Image.ImageColor3 = On and Accent():Lerp(White, 0.3) or White
			Image.ImageTransparency = On and 0 or 0.5
		end

		Button.MouseButton1Click:Connect(function()
			Save:Set(key, not Setting(key, false))
			Paint()
		end)
		Painter(Paint)
	end

	local BackButton = IconButton(Controls, "back", 17, function()
		Step(-1)
	end)
	local MainButton, MainIcon = PlayButton(Controls, 36)
	local NextButton = IconButton(Controls, "next", 17, function()
		Step(1)
	end)

	BackButton.LayoutOrder, MainButton.LayoutOrder, NextButton.LayoutOrder = 1, 2, 3
	Switch("shuffle", "MusicShuffle", 4)
	Switch("repeat", "MusicRepeat", 5)

	local VolumeBox = New("Frame", { BackgroundTransparency = 1, LayoutOrder = 6, Size = UDim2.fromOffset(130, 32) }, Controls)
	local VolumeIcon = Icon(VolumeBox, "volume", 17)
	local VolumeBar = Bar(VolumeBox, function(value, done)
		if Sound then
			Sound.Volume = Volume(value)
		end

		if done then
			Save:Set("MusicVolume", math.round(value * 100))
		end
	end)

	VolumeIcon.Position = UDim2.new(0, 18, 0.5, 0)
	VolumeIcon.ImageTransparency = 0.4
	VolumeBar.Frame.Position = UDim2.fromOffset(38, 0)
	VolumeBar.Frame.Size = UDim2.new(1, -46, 1, 0)
	VolumeBar.Set(Setting("MusicVolume", 51) / 100)

	-- a song from a link
	local LinkCard = Card("Link", Host)
	local LinkBox = New("TextBox", {
		Name = "Link",
		BackgroundColor3 = White,
		BackgroundTransparency = 0.94,
		BorderSizePixel = 0,
		ClearTextOnFocus = false,
		ClipsDescendants = true,
		FontFace = Kit.TextFont,
		Position = UDim2.fromOffset(10, 10),
		Size = UDim2.new(1, -126, 0, 32),
		Text = "",
		TextSize = 15,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, LinkCard)
	local LinkButton = New("TextButton", {
		Name = "Download",
		AnchorPoint = Vector2.new(1, 0),
		AutoButtonColor = false,
		BackgroundTransparency = 0.75,
		BorderSizePixel = 0,
		FontFace = Kit.TitleFont,
		Position = UDim2.new(1, -10, 0, 10),
		Size = UDim2.fromOffset(98, 32),
		Text = "Download",
		TextColor3 = White,
		TextSize = 15,
	}, LinkCard)
	local LinkEdge = Stroke(LinkButton)
	local LinkStatus = Line(LinkCard, "Status", Kit.TextFont, 13, 18)

	Corner(LinkBox)
	New("UIPadding", { PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12) }, LinkBox)
	Corner(LinkButton)
	LinkButton:SetAttribute("ThemeFixed", true)
	LinkEdge:SetAttribute("ThemeFixed", true)
	LinkStatus.Position = UDim2.fromOffset(16, 46)
	LinkStatus.Size = UDim2.new(1, -32, 0, 18)
	LinkStatus.Text = "The song is saved in your Music folder."

	-- song list
	local ListCard = Card("Songs", Host)
	local SearchBox = New("TextBox", {
		Name = "Search",
		BackgroundColor3 = White,
		BackgroundTransparency = 0.94,
		BorderSizePixel = 0,
		ClearTextOnFocus = false,
		FontFace = Kit.TextFont,
		PlaceholderText = "Search or find new songs",
		Position = UDim2.fromOffset(10, 10),
		Size = UDim2.new(1, -56, 0, 32),
		Text = "",
		TextSize = 15,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, ListCard)
	local RowList = Scroller(ListCard)
	local ListHint = New("TextLabel", {
		Name = "Hint",
		BackgroundTransparency = 1,
		FontFace = Kit.TextFont,
		Position = UDim2.fromOffset(16, 104),
		Size = UDim2.new(1, -32, 1, -120),
		Text = "No songs yet.",
		TextSize = 15,
		TextWrapped = true,
	}, ListCard)
	local ListHelp = New("TextLabel", {
		Name = "HowTo",
		BackgroundTransparency = 1,
		FontFace = Kit.TextFont,
		Position = UDim2.fromOffset(16, 48),
		Size = UDim2.new(1, -32, 0, 52),
		Text = "Add songs: put MP3, OGG or WAV files in workspace/" .. Folder .. " and press refresh. Or search above for free ones, or paste a link in the box over this list.",
		TextSize = 13,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
	}, ListCard)
	local Rows = {}

	Corner(SearchBox)
	New("UIPadding", { PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12) }, SearchBox)
	RowList.Position = UDim2.fromOffset(6, 98)
	RowList.Size = UDim2.new(1, -12, 1, -104)
	New("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder }, RowList)

	local Filter = function()
		local Query = string.lower(Trim(SearchBox.Text))

		for song, row in Rows do
			local Text = string.lower(song.Title .. " " .. (song.Artist or "") .. " " .. song.Name)

			row.Button.Visible = string.find(Text, Query, 1, true) ~= nil
		end

		ListHint.Visible = #Songs == 0 and Query == ""
	end

	Ui.PaintRow = function(song)
		local Row = Rows[song]

		if not Row then
			return
		end

		local On = Song == song

		Row.Title.Text = song.Title
		Row.Artist.Text = song.Artist or "Unknown artist"
		Row.Title.TextColor3 = On and White or Theme.GetPalette().Text
		Row.Button.BackgroundColor3 = On and Accent() or White
		Row.Button.BackgroundTransparency = On and 0.8 or 1
		Row.Edge.Color = Accent()
		Row.Edge.Transparency = On and 0.5 or 1
		Row.SetCover(song)
	end

	-- remove: adds a button that deletes, on its second press
	local MakeRow = function(order, isOn, click, remove)
		local Button = New("TextButton", {
			Name = "Song",
			AutoButtonColor = false,
			BackgroundColor3 = White,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			LayoutOrder = order,
			Size = UDim2.new(1, -4, 0, 46),
			Text = "",
		}, RowList)
		local Row = { Button = Button, Edge = Stroke(Button, 1) }

		Corner(Button)
		-- a list of plain notes, not Cover(): its painter would outlive the row
		local Box = New("ImageLabel", {
			BackgroundColor3 = White,
			BackgroundTransparency = 0.92,
			BorderSizePixel = 0,
			Position = UDim2.fromOffset(7, 6),
			ScaleType = Enum.ScaleType.Crop,
			Size = UDim2.fromOffset(34, 34),
		}, Button)
		Box:SetAttribute("ThemeFixed", true)
		Corner(Box, UDim.new(0, 8))

		local Note = New("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			Image = Kit.Note,
			ImageTransparency = 0.45,
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(16, 16),
		}, Box)
		Note:SetAttribute("ThemeFixed", true)

		Row.SetCover = function(from)
			Box.Image = from.Cover or ""
			Note.Visible = not from.Cover
		end
		Row.Title = Line(Button, "Title", Kit.TitleFont, 15, 19)
		Row.Artist = Line(Button, "Artist", Kit.TextFont, 13, 17)
		Row.Title.Position = UDim2.fromOffset(50, 5)
		Row.Title.Size = UDim2.new(1, -58, 0, 19)
		Row.Artist.Position = UDim2.fromOffset(50, 23)
		Row.Artist.Size = UDim2.new(1, -58, 0, 17)
		Quiet(Row.Artist)
		Button.MouseEnter:Connect(function()
			if not isOn() then
				Tween(Button, EaseFast, { BackgroundTransparency = 0.95 })
			end
		end)
		Button.MouseLeave:Connect(function()
			if not isOn() then
				Tween(Button, EaseFast, { BackgroundTransparency = 1 })
			end
		end)
		Button.MouseButton1Click:Connect(click)

		if not remove then
			return Row
		end

		local Bin = New("TextButton", {
			Name = "Delete",
			AnchorPoint = Vector2.new(1, 0.5),
			AutoButtonColor = false,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			FontFace = Kit.TitleFont,
			Position = UDim2.new(1, -4, 0.5, 0),
			TextColor3 = White,
		}, Button)
		local Armed = 0

		local Arm = function(on)
			Armed = on and os.clock() or 0
			Bin.Size = UDim2.fromOffset(on and 60 or 28, 34)
			Bin.Text = on and "Delete?" or "\u{D7}"
			Bin.TextSize = on and 14 or 20
			Bin.TextTransparency = on and 0 or 0.5
			Row.Title.Size = UDim2.new(1, on and -118 or -86, 0, 19)
			Row.Artist.Size = UDim2.new(1, on and -118 or -86, 0, 17)
		end

		Arm(false)
		Bin.MouseButton1Click:Connect(function()
			if Armed > 0 then
				remove()
				return
			end

			Arm(true)

			local Pressed = Armed

			task.delay(3, function()
				if Armed == Pressed and Bin.Parent then
					Arm(false)
				end
			end)
		end)

		return Row
	end

	local Pick = function(song)
		if Song == song and Sound then
			Toggle()
		else
			Play(song)
		end
	end

	local FillSongs = function()
		for _, row in Rows do
			row.Button:Destroy()
		end

		table.clear(Rows)

		for index, song in Songs do
			Rows[song] = MakeRow(index, function()
				return Song == song
			end, function()
				Pick(song)
			end, type(delfile) == "function" and function()
				Ui.Remove(song)
			end)
			Ui.PaintRow(song)
		end

		Filter()
	end

	-- Free songs under the player's own: from Audius the ones their artist lets anyone download, and albums from
	-- the Internet Archive's music collections. Its open uploads stay out: anyone can call a hit public domain there.
	local Online = { Rows = {}, Ticket = 0, Busy = false }
	local FindRow = New("TextButton", {
		Name = "Find",
		AutoButtonColor = false,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		FontFace = Kit.TitleFont,
		LayoutOrder = 100000,
		Size = UDim2.new(1, -4, 0, 44),
		Text = "",
		TextSize = 14,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		Visible = false,
	}, RowList)

	New("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 8) }, FindRow)

	local ClearOnline = function()
		local Query = Trim(SearchBox.Text)

		Online.Ticket += 1

		for _, row in Online.Rows do
			row.Button:Destroy()
		end

		table.clear(Online.Rows)
		FindRow.Visible = Query ~= ""
		FindRow.Text = 'Press Enter or here to find "' .. Query .. '" online.'
	end

	-- the player's own copy of a song that was found online
	local Owned = function(track)
		for _, song in Songs do
			if song.Name == track.File then
				return song
			end
		end

		return nil
	end

	-- tell(text) shows how it goes
	local Install = function(Track, tell)
		if Online.Busy then
			return
		end

		if Track.Route and not Token() and not Kit.MusicServer then
			tell("YouTube and Spotify links need an Apify key. Add yours in the options below.")
			return
		end

		Online.Busy = true
		tell(Track.Route and "Converting. This can take 2 minutes." or "Downloading.")

		local Body, Why, Said

		if Track.Route and Token() then
			Body, Why = Convert(Track)
		else
			Body, Why, Said = Http(Track.Route and "The converter" or Track.Site, Track.Url or Kit.MusicServer .. Track.Route, {})
		end

		-- the converter's own words, but not the error page of a proxy in front of it
		if Track.Route and type(Said) == "string" and Said ~= "" and #Said < 120 and not string.find(Said, "<", 1, true) then
			Why = Said
		end

		local Kind = Body and Core.Kind(Body)
		local Saved = not Closed and Kind and pcall(writefile, Folder .. "/" .. Track.File .. "." .. Kind, Body)

		if Track.IsLink and Body and not Kind then
			Why = "That link is not one song or a song file."
		end

		if Saved then
			local Entry = { Title = Track.Title, Artist = Track.Artist, Read = not Track.IsLink or nil }
			local Picture = Track.Cover and Http(Track.Site, Track.Cover, {})

			if Picture and string.sub(Picture, 1, 3) == "\255\216\255" and pcall(writefile, CoverFolder .. "/" .. Track.File .. ".jpg", Picture) then
				Entry.Cover = "jpg"
			end

			Memory[Track.File] = Entry

			if Track.IsLink then
				LearnTags({ Name = Track.File, Path = Folder .. "/" .. Track.File .. "." .. Kind })
			else
				WriteMemory()
			end
		end

		Online.Busy = false

		if Closed then
			return
		end

		if Saved then
			ScanFolder()
			FillSongs()
		end

		tell(Saved and "Added. Press to play." or Why or "This song could not be downloaded.")
	end

	local Press = function(row)
		local Have = Owned(row.Track)

		if Have then
			Pick(Have)
			return
		end

		Install(row.Track, function(text)
			row.Artist.Text = text
		end)
	end

	local GetLink = function()
		local Pasted = LinkBox.Text
		local Track = Core.ReadLink(Trim(Pasted))

		if not Track then
			LinkStatus.Text = "Paste a link first. It starts with https://"
			return
		end

		local Have = Owned(Track)

		if Have then
			LinkStatus.Text = "You already have " .. Have.Title .. "."
			return
		end

		if Online.Busy then
			LinkStatus.Text = "Another song is downloading. Try again when it is done."
			return
		end

		Install(Track, function(text)
			LinkStatus.Text = text
		end)

		Have = not Closed and Owned(Track)

		if Have then
			LinkStatus.Text = "Added " .. Have.Title .. "."
			LinkBox.Text = LinkBox.Text == Pasted and "" or LinkBox.Text
		end
	end

	LinkButton.MouseButton1Click:Connect(GetLink)
	LinkBox.FocusLost:Connect(function(enter)
		if enter then
			GetLink()
		end
	end)

	local AddTrack = function(track, order)
		local Row
		Row = MakeRow(100000 + order, function()
			return false
		end, function()
			Press(Row)
		end)
		Row.Track = track
		Row.Info = (track.Length > 0 and Minutes(track.Length) .. "  " or "") .. (track.Artist or track.Site)
		Row.Title.Text = track.Title
		Row.Title.TextColor3 = Theme.GetPalette().Text
		Row.Artist.Text = Row.Info
		Online.Rows[#Online.Rows + 1] = Row

		return Row
	end

	local OpenAlbum = function(album)
		ClearOnline()
		FindRow.Text = "Opening the album."

		local Mine = Online.Ticket
		local Data, Why = Ask("The Internet Archive", "https://archive.org/metadata/" .. album.Id .. "/files", {})

		if Closed or Mine ~= Online.Ticket then
			return
		end

		local Tracks = Core.ReadAlbum(Data, album)

		FindRow.Text = (#Tracks > 0 and "Songs on this album: " .. #Tracks .. ". Press one to download it" or Why or "This album has no songs to download")
			.. ", or here to go back."

		for index, track in Tracks do
			AddTrack(track, index)
		end
	end

	local FindOnline = function()
		local Query = Trim(SearchBox.Text)

		if Query == "" then
			return
		end

		ClearOnline()

		local Linked = Core.ReadLink(Query)

		if Linked then
			FindRow.Text = "Song from a link:"
			Press(AddTrack(Linked, 1))
			return
		end

		local Mine = Online.Ticket
		local Waiting, Songs_, Albums, Trouble = 2, 0, 0, nil

		FindRow.Text = "Searching."

		local Answered = function(why)
			Waiting -= 1
			Trouble = Trouble or why

			if Songs_ + Albums > 0 then
				FindRow.Text = "Free songs: " .. Songs_ .. ", albums: " .. Albums .. ". Press a song to download it, or an album to see its songs."
			elseif Waiting == 0 then
				FindRow.Text = Trouble or "Nothing free to download. Try other words."
			end
		end

		task.spawn(function()
			local Data, Why = Ask("Audius", "https://api.audius.co/v1/tracks/search", { query = Query, limit = 100, has_downloads = "true" })

			if Closed or Mine ~= Online.Ticket then
				return
			end

			for index, track in Core.ReadTracks(Data) do
				AddTrack(track, index)
				Songs_ += 1
			end

			Answered(Why)
		end)

		task.spawn(function()
			local Words = Core.Words(Query)
			local Data, Why = nil, nil

			if Words ~= "" then
				Data, Why = Ask("The Internet Archive", "https://archive.org/advancedsearch.php", {
					q = "(title:(" .. Words .. ") OR creator:(" .. Words .. ")) AND collection:(netlabels OR etree OR jamendo-albums) AND NOT collection:stream_only AND format:MP3",
					["fl%5B%5D"] = "identifier,title,creator",
					["sort%5B%5D"] = "downloads desc",
					rows = 40,
					output = "json",
				})
			end

			if Closed or Mine ~= Online.Ticket then
				return
			end

			for index, album in Core.ReadAlbums(Data) do
				local Row = MakeRow(200000 + index, function()
					return false
				end, function()
					OpenAlbum(album)
				end)

				Row.Title.Text = album.Title
				Row.Title.TextColor3 = Theme.GetPalette().Text
				Row.Artist.Text = "Album  " .. (album.Artist or "Various artists")
				Online.Rows[#Online.Rows + 1] = Row
				Albums += 1
			end

			Answered(Why)
		end)
	end

	Ui.Remove = function(song)
		if Song == song then
			Ticket += 1
			DropSound()
			World.Clear()
			Song = nil
			SetLyrics({}, "Pick a song.")
			Ui.PaintSong()
		end

		pcall(delfile, song.Path)

		if isfile(song.Path) then
			if Rows[song] then
				Rows[song].Artist.Text = "This song could not be deleted."
			end

			return
		end

		local Entry = Memo(song)

		if type(Entry.Cover) == "string" then
			pcall(delfile, CoverFolder .. "/" .. song.Name .. "." .. Entry.Cover)
		end

		if Entry.Lyrics then
			pcall(delfile, Folder .. "/" .. song.Name .. ".lrc")
		end

		Memory[song.Name] = nil
		WriteMemory()

		for _, row in Online.Rows do
			if row.Track and row.Track.File == song.Name then
				row.Artist.Text = row.Info
			end
		end

		ScanFolder()
		FillSongs()
	end

	FindRow.MouseButton1Click:Connect(FindOnline)
	SearchBox.FocusLost:Connect(function(enter)
		if enter then
			FindOnline()
		end
	end)

	local RefreshButton, RefreshIcon = IconButton(ListCard, "refresh", 16, function()
		ScanFolder()
		FillSongs()
	end)

	RefreshButton.AnchorPoint = Vector2.new(1, 0)
	RefreshButton.Position = UDim2.new(1, -10, 0, 10)
	RefreshIcon.ImageTransparency = 0.3
	SearchBox:GetPropertyChangedSignal("Text"):Connect(function()
		ClearOnline()
		Filter()
	end)

	-- lyric list
	local LyricCard = Card("Lyrics", Host)
	local LyricList = Scroller(LyricCard)
	local LyricHint = New("TextLabel", {
		Name = "Hint",
		BackgroundTransparency = 1,
		FontFace = Kit.TextFont,
		Position = UDim2.fromOffset(16, 0),
		Size = UDim2.new(1, -32, 1, 0),
		TextSize = 15,
		TextWrapped = true,
	}, LyricCard)
	local LyricRows, LyricRow = {}, 0

	LyricList.Position = UDim2.fromOffset(6, 8)
	LyricList.Size = UDim2.new(1, -12, 1, -16)
	New("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder }, LyricList)

	local PaintLyricRow = function(index)
		local Row = LyricRows[index]

		if Row then
			local On = index == LyricRow

			Tween(Row, EaseSmooth, {
				TextColor3 = On and Accent():Lerp(White, 0.4) or Color3.fromRGB(255, 240, 240),
				TextTransparency = On and 0 or 0.5,
			})
		end
	end

	Ui.FillLyrics = function()
		for _, row in LyricRows do
			row:Destroy()
		end

		table.clear(LyricRows)
		LyricRow = 0
		LyricList.CanvasPosition = Vector2.zero
		LyricHint.Text = LyricStatus or ""
		LyricHint.Visible = #Lines == 0

		for index, line in Lines do
			if line.Text == "" then
				continue
			end

			local Row = New("TextButton", {
				Name = "Line",
				AutoButtonColor = false,
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundTransparency = 1,
				FontFace = Kit.TitleFont,
				LayoutOrder = index,
				Size = UDim2.new(1, -6, 0, 26),
				Text = line.Text,
				TextColor3 = Color3.fromRGB(255, 240, 240),
				TextSize = 16,
				TextTransparency = 0.5,
				TextWrapped = true,
				TextXAlignment = Enum.TextXAlignment.Left,
			}, LyricList)

			New("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 6) }, Row)
			Row:SetAttribute("ThemeFixed", true)
			Row.MouseButton1Click:Connect(function()
				Seek(line.Time + (Song and Song.Offset or 0))
			end)
			LyricRows[index] = Row
		end
	end

	local FollowLyrics = function()
		local Last = LyricRow

		LyricRow = Shown
		PaintLyricRow(Last)
		PaintLyricRow(LyricRow)

		local Row = LyricRows[LyricRow]

		if Row and Kit.IsShown() then
			local Scale = Kit.LayoutScale(LyricList)
			local Y = LyricList.CanvasPosition.Y + (Row.AbsolutePosition.Y - LyricList.AbsolutePosition.Y)

			-- CanvasPosition is in real pixels, as AbsolutePosition is
			Tween(LyricList, EaseSmooth, {
				CanvasPosition = Vector2.new(0, math.max(0, Y - LyricList.AbsoluteSize.Y * 0.4 + 13 * Scale)),
			})
		end
	end

	-- options
	local Options = Card("Options", Host)
	local OptionLabel = function(text, y)
		local Label = Line(Options, "Label", Kit.TitleFont, 16, 32)

		Label.Position = UDim2.fromOffset(Pad, y)
		Label.Size = UDim2.new(0.42, -Pad, 0, 32)
		Label.Text = text
		Painter(function()
			Label.TextColor3 = Theme.GetPalette().Text
		end)
	end

	-- choices: { { shown text, value }, ... }
	local Choice = function(text, y, key, default, choices, changed)
		OptionLabel(text, y)

		for index, choice in choices do
			local Button = New("TextButton", {
				AutoButtonColor = false,
				BorderSizePixel = 0,
				FontFace = Kit.TitleFont,
				Position = UDim2.new(0.42 + 0.58 * (index - 1) / #choices, index > 1 and 3 or 0, 0, y + 1),
				Size = UDim2.new(0.58 / #choices, index == #choices and -Pad - 3 or -3, 0, 30),
				Text = choice[1],
				TextSize = 15,
			}, Options)
			local Edge = Stroke(Button)

			Corner(Button, UDim.new(1, 0))
			Button:SetAttribute("ThemeFixed", true)
			Edge:SetAttribute("ThemeFixed", true)
			Painter(function()
				local On = Setting(key, default) == choice[2]

				Button.BackgroundColor3 = On and Accent() or White
				Button.BackgroundTransparency = On and 0.75 or 0.95
				Button.TextColor3 = White
				Button.TextTransparency = On and 0 or 0.4
				Edge.Color = On and Accent() or White
				Edge.Transparency = On and 0.4 or 0.92
			end)
			Button.MouseButton1Click:Connect(function()
				Save:Set(key, choice[2])
				Ui.Repaint()
				changed()
			end)
		end
	end

	local Slider = function(text, y, from, to, step, show, change)
		OptionLabel(text, y)

		local Value = Line(Options, "Value", Kit.TextFont, 15, 32)
		local Rounded = function(share)
			return math.round((from + (to - from) * share) / step) * step
		end
		local Self = Bar(Options, function(share, done)
			Value.Text = show(Rounded(share))
			change(Rounded(share), done)
		end)

		Self.Frame.Position = UDim2.new(0.42, 0, 0, y)
		Self.Frame.Size = UDim2.new(0.58, -Pad - 66, 0, 32)
		Value.AnchorPoint = Vector2.new(1, 0)
		Value.Position = UDim2.new(1, -Pad, 0, y)
		Value.Size = UDim2.fromOffset(60, 32)
		Value.TextXAlignment = Enum.TextXAlignment.Right
		Quiet(Value)

		return function(value)
			Self.Set((value - from) / (to - from))
			Value.Text = show(value)
		end, Self
	end

	-- a slider that shows its change while it is dragged. redraw: the 3D line that is up is made again after it
	local LiveSlider = function(text, y, from, to, step, key, default, show, redraw)
		local Set, Self = Slider(text, y, from, to, step, show, function(value, done)
			Look.Live[key] = not done and value or nil

			if done then
				Save:Set(key, value)
			end

			if done and redraw then
				World.Clear()
				Shown = 0
			end

			Look.Refresh()
		end)

		Set(Setting(key, default))

		return Self
	end

	-- picking a color also turns the custom gradient on
	local HueSlider = function(text, y, key, default)
		local Set, Self = nil, nil
		local Paint = function(value)
			Self.Knob.BackgroundColor3 = Look.Hue(value)
		end

		Set, Self = Slider(text, y, 0, 360, 1, function(value)
			return value .. "\u{B0}"
		end, function(value, done)
			Look.Live[key] = not done and value or nil
			Look.Live.MusicGradient = not done and "Custom" or nil
			Paint(value)

			if done then
				Save:Set(key, value)
				Save:Set("MusicGradient", "Custom")
				Ui.Repaint()
				World.Clear()
				Shown = 0
			else
				Look.Refresh()
			end
		end)

		local Rainbow = {}

		for step = 0, 12 do
			Rainbow[step + 1] = ColorSequenceKeypoint.new(step / 12, Look.Hue(step * 30))
		end

		Self.Track.BackgroundTransparency = 0
		Self.Fill.Visible = false
		New("UIGradient", { Color = ColorSequence.new(Rainbow) }, Self.Track)
		New("UIStroke", { Color = White, Thickness = 2 }, Self.Knob)
		Set(Setting(key, default))
		Paint(Setting(key, default))
	end

	Choice("Lyrics", 10, "MusicDisplay", "3D", { { "3D", "3D" }, { "Screen", "Screen" }, { "Off", "Off" } }, function()
		World.Clear()
		Shown = 0
	end)

	local ShowSize = Slider("3D Text Size", 46, 50, 200, 5, function(value)
		return value .. "%"
	end, function(value, done)
		if done then
			Save:Set("MusicSize", value)
			-- the line that is up comes back in the new size
			World.Clear()
			Shown = 0
		end
	end)

	local ShowFollow = Slider("Follow Time", 82, 0, 2.5, 0.1, function(value)
		return string.format("%.1f s", value)
	end, function(value, done)
		if done then
			Save:Set("MusicFollow", value)
		end
	end)

	LiveSlider("Lyric Stack", 118, 0, 3, 1, "MusicStack", 3, tostring)
	Choice("Sway", 154, "MusicSway", true, { { "On", true }, { "Off", false } }, function() end)
	Choice("Camera Lock", 190, "MusicCameraLock", false, { { "On", true }, { "Off", false } }, function() end)

	local ShowOffset = Slider("Lyric Delay", 226, -5, 5, 0.1, function(value)
		return string.format("%+.1f s", value)
	end, function(value, done)
		if not Song then
			return
		end

		Song.Offset = value

		if done then
			Memo(Song).Offset = value
			WriteMemory()
		end
	end)

	Choice("Mini Player", 262, "MusicMini", true, { { "On", true }, { "Off", false } }, function()
		Ui.SyncMini()
	end)

	local Percent = function(value)
		return value .. "%"
	end

	Choice("Gradient", 298, "MusicGradient", "Off", {
		{ "Off", "Off" },
		{ "Theme", "Theme" },
		{ "Spectrum", "Spectrum" },
		{ "Custom", "Custom" },
	}, function()
		World.Clear()
		Shown = 0
	end)
	HueSlider("Custom Color 1", 334, "MusicColorA", 325)
	HueSlider("Custom Color 2", 370, "MusicColorB", 245)
	LiveSlider("Glow", 406, 0, 100, 5, "MusicGlow", 10, Percent, true)
	Choice("Visualizer", 442, "MusicVisualizer", "3D", { { "3D", "3D" }, { "Screen", "Screen" }, { "Off", "Off" } }, function() end)
	LiveSlider("Visualizer Size", 478, 40, 150, 5, "MusicVisualizerSize", 100, Percent)
	LiveSlider("Visualizer Height", 514, 0, 100, 5, "MusicVisualizerHeight", 15, Percent)
	LiveSlider("Visualizer Bars", 550, 16, 80, 4, "MusicBars", 16, tostring)

	Slider("Volume Boost", 586, 100, 1000, 50, Percent, function(value, done)
		Look.Live.MusicBoost = not done and value or nil

		if done then
			Save:Set("MusicBoost", value)
		end

		if Sound then
			Sound.Volume = Volume()
		end
	end)(Setting("MusicBoost", 100))

	OptionLabel("Your Apify Key", 622)

	local KeyBox = New("TextBox", {
		Name = "Key",
		BackgroundColor3 = White,
		BackgroundTransparency = 0.94,
		BorderSizePixel = 0,
		ClearTextOnFocus = false,
		ClipsDescendants = true,
		FontFace = Kit.TextFont,
		Position = UDim2.new(0.42, 0, 0, 622),
		Size = UDim2.new(0.58, -Pad, 0, 32),
		Text = "",
		TextSize = 15,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, Options)
	local KeyRemove = New("TextButton", {
		Name = "Remove",
		AnchorPoint = Vector2.new(1, 0),
		AutoButtonColor = false,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		FontFace = Kit.TitleFont,
		Position = UDim2.new(1, -Pad, 0, 622),
		Size = UDim2.fromOffset(32, 32),
		Text = "\u{D7}",
		TextColor3 = White,
		TextSize = 20,
		TextTransparency = 0.5,
		ZIndex = 2,
	}, Options)
	local KeyNote = Line(Options, "KeyNote", Kit.TextFont, 13, 34)

	Corner(KeyBox)
	New("UIPadding", { PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 32) }, KeyBox)
	KeyRemove:SetAttribute("ThemeFixed", true)
	KeyNote.Position = UDim2.fromOffset(Pad, 658)
	KeyNote.Size = UDim2.new(1, -Pad * 2, 0, 34)
	KeyNote.TextWrapped = true
	KeyNote.TextYAlignment = Enum.TextYAlignment.Top
	Painter(function()
		local Palette = Theme.GetPalette()

		KeyBox.TextColor3 = Palette.Text
		KeyBox.PlaceholderColor3 = Palette.Muted
		Quiet(KeyNote)
	end)

	-- the key itself is never shown again
	local ShowKey = function(note)
		KeyBox.Text = ""
		KeyBox.PlaceholderText = OwnKey ~= "" and "Saved, ends in " .. string.sub(OwnKey, -4) or "apify_api_..."
		KeyRemove.Visible = OwnKey ~= ""
		KeyNote.Text = note
			or OwnKey ~= "" and "YouTube and Spotify links use your key and your Apify credit."
			or "Optional, for YouTube and Spotify links on your own credit. Free at apify.com: Settings, then API & Integrations."
		LinkBox.PlaceholderText = (Token() or Kit.MusicServer) and "Paste a YouTube or Spotify link" or "Paste a link to an MP3, OGG or WAV file"
	end

	KeyBox.FocusLost:Connect(function()
		local Key = Trim(KeyBox.Text)

		if Key == "" then
			return
		end

		if not string.find(Key, "^apify_api_%w+$") then
			KeyNote.Text = "That is not an Apify key. It starts with apify_api_"
			return
		end

		OwnKey = Key
		ShowKey(not pcall(writefile, KeyPath, Key) and "This key works until you leave the game. It could not be saved." or nil)
	end)
	KeyRemove.MouseButton1Click:Connect(function()
		OwnKey = ""
		pcall(writefile, KeyPath, "") -- not every executor can delete files
		ShowKey()
	end)
	ShowKey()
	ShowSize(Setting("MusicSize", 100))
	ShowFollow(Setting("MusicFollow", 0.6))
	ShowOffset(0)

	local Arrange = function()
		local Width = Kit.LayoutOffset(Host, Host.AbsoluteSize.X)

		if Width < 1 then
			return
		end

		local Wide = Width >= 480
		local Half = Wide and (Width - Gap) / 2 or Width
		local ListHeight = 310
		local LinkHeight = 74
		local Top = 124 + Gap + LinkHeight + Gap

		Now.Size = UDim2.new(1, 0, 0, 124)
		LinkCard.Position = UDim2.fromOffset(0, 124 + Gap)
		LinkCard.Size = UDim2.new(1, 0, 0, LinkHeight)
		ListCard.Position = UDim2.fromOffset(0, Top)
		ListCard.Size = UDim2.fromOffset(Half, ListHeight)
		LyricCard.Position = UDim2.fromOffset(Wide and Half + Gap or 0, Top + (Wide and 0 or ListHeight + Gap))
		LyricCard.Size = UDim2.fromOffset(Half, ListHeight)

		local Below = Top + (ListHeight + Gap) * (Wide and 1 or 2)

		Options.Position = UDim2.fromOffset(0, Below)
		Options.Size = UDim2.new(1, 0, 0, 700)
		-- a narrow page has no room for the volume beside the buttons
		VolumeBox.Visible = Width >= 430
		Kit.SetHeight(Below + 700)
	end

	----------------------------------------------------------------------------------------------------------
	-- Mini player: shows while the menu is closed and a song is loaded. Drag it by any empty spot.
	----------------------------------------------------------------------------------------------------------

	local MiniGui = New("ScreenGui", {
		Name = "Mini",
		DisplayOrder = 995,
		Enabled = false,
		IgnoreGuiInset = true,
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	}, Root)
	local Mini = New("Frame", {
		Name = "Card",
		Active = true,
		AnchorPoint = Vector2.new(0.5, 0.5),
		BorderSizePixel = 0,
		Position = UDim2.fromScale(Setting("MusicMiniX", 0.106), Setting("MusicMiniY", 0.198)),
		Size = UDim2.fromOffset(292, 66),
	}, MiniGui)
	local MiniEdge = Stroke(Mini)
	local MiniCover, SetMiniCover = Cover(Mini, 46, 10)
	local MiniTitle = Line(Mini, "Title", Kit.TitleFont, 15, 19)
	local MiniArtist = Line(Mini, "Artist", Kit.TextFont, 13, 17)
	local MiniTrack = New("Frame", {
		BackgroundColor3 = White,
		BackgroundTransparency = 0.88,
		BorderSizePixel = 0,
		Position = UDim2.fromOffset(66, 52),
		Size = UDim2.new(1, -78, 0, 3),
	}, Mini)
	local MiniFill = New("Frame", { BackgroundColor3 = White, BorderSizePixel = 0, Size = UDim2.fromScale(0, 1) }, MiniTrack)
	local MiniGradient = New("UIGradient", {}, MiniFill)
	local MiniPlay, MiniIcon = PlayButton(Mini, 30)
	local MiniNext = IconButton(Mini, "next", 14, function()
		Step(1)
	end)

	Corner(Mini, UDim.new(0, 14))
	Corner(MiniTrack, UDim.new(1, 0))
	Corner(MiniFill, UDim.new(1, 0))
	Theme.AttachScale(Mini)
	MiniCover.Position = UDim2.fromOffset(10, 10)
	MiniTitle.Position = UDim2.fromOffset(66, 9)
	MiniTitle.Size = UDim2.new(1, -146, 0, 19)
	MiniArtist.Position = UDim2.fromOffset(66, 28)
	MiniArtist.Size = UDim2.new(1, -146, 0, 17)
	MiniPlay.Position = UDim2.new(1, -74, 0, 12)
	MiniNext.Position = UDim2.new(1, -40, 0, 11)
	Painter(function()
		local Palette = Theme.GetPalette()

		Mini.BackgroundColor3 = Palette.Popover or Palette.Chip
		Mini.BackgroundTransparency = Theme.Transparency(0.08)
		MiniEdge.Color = Theme.IsGlass() and White or Palette.SectionStroke
		MiniEdge.Transparency = Theme.IsGlass() and 0.9 or 0
		MiniTitle.TextColor3 = Palette.Text
		MiniGradient.Color = Kit.AccentGradient()
		Quiet(MiniArtist)
	end)

	local Grab = nil

	Mini.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			Grab = { At = input.Position, From = Mini.Position }
		end
	end)
	Link(UserInputService.InputChanged:Connect(function(input)
		if Grab and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local View = MiniGui.AbsoluteSize
			local Moved = input.Position - Grab.At

			Mini.Position = UDim2.fromScale(math.clamp(Grab.From.X.Scale + Moved.X / View.X, 0.03, 0.97), math.clamp(Grab.From.Y.Scale + Moved.Y / View.Y, 0.03, 0.97))
		end
	end))
	Link(UserInputService.InputEnded:Connect(function(input)
		if Grab and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
			Grab = nil
			Save:Set("MusicMiniX", Mini.Position.X.Scale)
			Save:Set("MusicMiniY", Mini.Position.Y.Scale)
		end
	end))

	Ui.SyncMini = function()
		MiniGui.Enabled = Setting("MusicMini", true) and Song ~= nil and not Kit.IsOpen()
	end

	----------------------------------------------------------------------------------------------------------

	local Marked = nil

	Ui.PaintSong = function()
		local Palette = Theme.GetPalette()

		NowTitle.Text = Song and Song.Title or "Nothing is playing"
		NowArtist.Text = Song and (Song.Artist or "Unknown artist") or "Pick a song from your folder."
		NowTitle.TextColor3 = Palette.Text
		MiniTitle.Text = NowTitle.Text
		MiniArtist.Text = NowArtist.Text
		Quiet(NowArtist)
		Quiet(NowTime)
		Quiet(NowLength)
		SetCover(Song)
		SetMiniCover(Song)
		ShowOffset(Song and Song.Offset or 0)

		local Last = Marked

		Marked = Song

		if Last then
			Ui.PaintRow(Last)
		end

		if Song then
			Ui.PaintRow(Song)
		end

		Ui.SyncMini()
	end

	Ui.Repaint = function()
		for _, paint in Painters do
			paint()
		end

		for _, song in Songs do
			Ui.PaintRow(song)
		end

		for _, row in Online.Rows do
			row.Title.TextColor3 = Theme.GetPalette().Text
		end

		PaintLyricRow(LyricRow)
		Ui.PaintSong()
	end

	Painter(function()
		local Palette = Theme.GetPalette()

		SearchBox.TextColor3 = Palette.Text
		SearchBox.PlaceholderColor3 = Palette.Muted
		LinkBox.TextColor3 = Palette.Text
		LinkBox.PlaceholderColor3 = Palette.Muted
		LinkButton.BackgroundColor3 = Accent()
		LinkEdge.Color = Accent()
		LinkEdge.Transparency = 0.4
		Quiet(LinkStatus)
		FindRow.TextColor3 = Accent():Lerp(White, 0.4)
		Quiet(ListHint)
		Quiet(ListHelp)
		Quiet(LyricHint)
	end)

	local Playing, SecondShown = nil, nil

	local Frame = function(delta)
		local Loaded = Ready
		local Active = Loaded and Sound.IsPlaying or false

		Lock.Return() -- in case no camera step ran
		World.View = workspace.CurrentCamera.CFrame

		local Switched = Playing ~= Active

		if Switched then
			Playing = Active
			SetIcon(MainIcon, Active and "pause" or "play")
			SetIcon(MiniIcon, Active and "pause" or "play")
		end

		if Loaded then
			-- TimePosition moves in uneven jumps, so a clock runs beside it and is pulled to it
			local At = Sound.TimePosition

			if Active then
				Clock += delta
			end

			local Off = At - Clock

			Clock = (not Active or math.abs(Off) > 0.2) and At or Clock + Off * math.min(1, delta * 4)
		else
			Clock = 0
		end

		local Length = Loaded and Sound.TimeLength or 0
		local Second = math.floor(Clock) + Length * 10000

		if SecondShown ~= Second then
			SecondShown = Second
			NowTime.Text = Minutes(Clock)
			NowLength.Text = Minutes(Length)
			MiniFill.Size = UDim2.fromScale(Length > 0 and math.clamp(Clock / Length, 0, 1) or 0, 1)
		end

		if not SeekBar.Held and Kit.IsShown() then
			SeekBar.Set(Length > 0 and Clock / Length or 0)
		end

		local Now_ = Clock - (Song and Song.Offset or 0)
		local At = Core.LineAt(Lines, Now_ + 0.06)
		local Mode = Display()

		-- paused: the lyrics leave the world and the screen, and the line comes back with the song
		if not Active and (Switched or At ~= Shown) then
			World.Clear()
		end

		if At ~= Shown or Switched and Active and Lines[At] then
			Shown = At

			if Mode == "3D" and Active then
				local Current = Lines[At]

				if Current then
					World.ShowLine(Current)
				else
					World.Release()
				end
			end

			FollowLyrics()
		end

		for _, board in World.Boards do
			if not board.Rank and os.clock() - board.Made < Setting("MusicFollow", 0.6) then
				Place(board)
			end
		end

		World.Stack(delta)

		Lock.Step(delta, Active)
		World.Step(Now_, delta)
		Bars.Step(delta, Loaded, Active)
		Flat.Enabled = Mode == "Screen" and Active and #Lines > 0

		if Flat.Enabled then
			PaintFlat(Now_)
		end
	end

	-- after the camera has moved, or the first frame of a line would sit where the view was
	Link(RunService.RenderStepped:Connect(Frame))
	-- right before the game's camera moves, and after its controls: walking follows the view that is shown
	RunService:BindToRenderStep("NativeMusicCamera", Enum.RenderPriority.Camera.Value - 1, Lock.Return)
	Link(Host:GetPropertyChangedSignal("AbsoluteSize"):Connect(Arrange))
	Link(Kit.Listen(Ui.Repaint))
	Link(Kit.OnOpenChanged(Ui.SyncMini))

	local Destroy = function()
		if Closed then
			return
		end

		Closed = true
		Ticket += 1

		for _, connection in Links do
			connection:Disconnect()
		end

		RunService:UnbindFromRenderStep("NativeMusicCamera")
		Lock.Return()
		DropSound()
		World.Clear()
		Root:Destroy()

		if Genv.__NativeMusicStop == Ui.Destroy then
			Genv.__NativeMusicStop = nil
		end
	end

	Ui.Destroy = Destroy
	Genv.__NativeMusicStop = Destroy

	ScanFolder()
	FillSongs()
	Ui.FillLyrics()
	Ui.PaintSong()
	Arrange()

	return Destroy
end

return { Core = Core, Start = Start }
