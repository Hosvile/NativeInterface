-- Standalone UI exercise for interface/init.luau.
-- Bundle: darklua process interface/test.luau build/interface-test.luau -c ./builder/debug.json
--
-- Key       CreateKeySystem, before the window. The key is native-test. A wrong key, an empty field, the X and the
--           links can all be tried first. script_key = "native-test" above the loader skips it, as the real loader does.
-- Controls  one of each row, then Set* without rebuilding
-- Looks     row descriptions, button text, switch and solid styles, color swatches, folded card and list
-- Lists     State, suffixes, saved SelectedOption, UpdateOptions, multi-select, capped panel
-- Mini      CreateMiniDropdown. Name on the left, choice on the chip. Order, Suffixes, StateKey.
-- Picker    CreatePicker. A row that opens a card sheet: search, group tabs, Hide completed, option chips.
-- Home      CreateHome. The window gives way to tilted 3D panels, the avatar and a dock. Live cards: value, progress,
--           stats, buttons, and a chip per toggle that is on. Its two options are under Window > Visibility.
-- Grid      CreateGrid. Picture cards on the page: count, search, click a gun to open its skins, pick one to set it.
-- Gates     lock on every row, keybind chips
-- Layout    header and description, paragraph, pills that wrap and pills that scroll
-- Readout   CreateReadout is a status line. UpdateInput replaces it. It is not a text box.
-- Rich      titles, descriptions, option names, suffixes, mode names, and status lines accept rich text.
-- Window    hide, theme, transparency, acrylic, full layout, notice corner, watermark, save, reset, toasts, search, destroy
--
-- Console lines are prefixed with [interface-test].
-- Theme buttons write Native/Interface/settings.json.
-- Auto Save is inside the library. It writes Native/Interface/state.json.
-- Reset script, under Settings, puts every row back to its default, then this file's listener runs.
-- Read a row with :Get(), or Library.GetState(id).

local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/Hosvile/NativeInterface/main/init.luau"))()

if type(Library) ~= "table" then
	warn("[interface-test] Could not load the interface from GitHub")
	return
end

local BrandIcon = "rbxassetid://105446948869784"

local Log = function(...)
	print("[interface-test]", ...)
end

local Joined = function(options)
	local Names = {}

	for name, enabled in next, options do
		if enabled then
			Names[#Names + 1] = name
		end
	end

	table.sort(Names)

	return table.concat(Names, ", ")
end

local ResolveParent = function()
	local Ok, CoreGui = pcall(function()
		return cloneref(game:GetService("CoreGui"))
	end)

	if Ok and CoreGui then
		local RobloxGui = CoreGui:FindFirstChild("RobloxGui")

		if RobloxGui then
			return RobloxGui
		end

		return CoreGui
	end

	local Players = cloneref(game:GetService("Players"))

	return Players.LocalPlayer:WaitForChild("PlayerGui")
end

-- The library draws the key screen; what a good key is, and what the links do, is decided here.
-- This check only exercises the screen: anyone can read it. A real script asks Luarmor.
local TestKey = "native-test"

local CheckKey = function(key)
	task.wait(0.5) -- a real check waits for a server

	return key == TestKey, key ~= TestKey and "That key is wrong or has expired." or nil
end

if type(Library.CreateKeySystem) ~= "function" then
	Log("library has no CreateKeySystem yet")
elseif script_key ~= TestKey then
	local Unlocked = nil
	local Gate = nil

	local CopyLink = function(name, icon, url)
		return {
			Text = name,
			Icon = icon,
			Callback = function()
				if type(setclipboard) ~= "function" then
					Gate:SetStatus("This executor cannot copy: " .. url, "Error")
					return
				end

				setclipboard(url)
				Gate:SetStatus(name .. " link copied. Open it in your browser.")
			end,
		}
	end

	Gate = Library:CreateKeySystem({
		Parent = ResolveParent(),
		BrandText = "Native",
		Description = "Interface test. The key is " .. TestKey .. ".",
		HideGameUi = true,
		Buttons = {
			CopyLink("Linkvertise", "rbxassetid://124316681458847", "https://ads.luarmor.net/get_key?for=Native_Linkvertise-OlHmNGrpKcxc"),
			CopyLink("Lootlabs", "rbxassetid://124316681458847", "https://ads.luarmor.net/get_key?for=Native_Lootlabs-hgTHxCASTxVE"),
			CopyLink("Discord", "rbxassetid://116793177414727", "https://discord.gg/QyNghGRmH3"),
		},
		Check = CheckKey,
		OnSuccess = function()
			Log("key accepted")
			Unlocked = true
		end,
		OnClose = function()
			Log("key screen closed")
			Unlocked = false
		end,
	})

	while Unlocked == nil do
		task.wait()
	end

	if not Unlocked then
		return
	end
end

local VersionText = "test"

if type(LRM_ScriptVersion) == "string" and LRM_ScriptVersion ~= "" then
	VersionText = LRM_ScriptVersion
end

local Root = Library.new()
local Window = Root:CreateWindow({
	BrandText = "Interface",
	VersionText = VersionText,
	Parent = ResolveParent(),
	OnSettingsClick = function()
		Log("settings click")
	end,
	OnCloseClick = function(window)
		Log("close click")
		window:Minimize()
	end,
})

local ThemeRoot = function()
	local References = Window.References

	if type(References) ~= "table" then
		return nil
	end

	return References["ScreenGui"]
end

local Toast = function(title, description, kind, extra)
	local Config = {
		Title = title,
		Description = description,
		Kind = kind or "Info",
		Duration = 4,
	}

	if extra then
		for key, value in next, extra do
			Config[key] = value
		end
	end

	Window:CreateNotification(Config)
end

Library.OnWindowVisibilityChanged:Connect(function(window, visible)
	if window ~= Window then
		return
	end

	Log("visible", visible)
end)

local Controls = Window:CreateTab({
	Text = "Controls",
	IsSelected = true,
	Asset = BrandIcon,
	LayoutOrder = 1,
})

local ControlsSection = Controls:CreateSection()

local Rows = ControlsSection:CreateSectionOption({
	Text = "Rows",
	IsSelected = true,
})

local Group = Rows:CreateLabel({
	Header = "Controls <font color=\"#8AB4FF\">rows</font>",
	Description = "Search: InterfaceTestToggle. <b>Titles, descriptions, names, and status lines</b> accept rich text. Callbacks print when they run. Dropdown State is the row switch. Suffixes are the prices beside the option names.",
})

local Hint = Group:CreateParagraph({
	Text = "Set* buttons below change these rows. The second argument false skips the callback.",
})

Group:CreateSeparator({})

local DemoToggle = Group:CreateToggle({
	Text = "InterfaceTestToggle",
	Default = false,
	Callback = function(state)
		Log("toggle", state)
	end,
})

local DemoSlider = Group:CreateSlider({
	Text = "Speed",
	Min = 0,
	Max = 100,
	Default = 25,
	Increment = 1,
	Callback = function(isDragging, value)
		if isDragging then
			return
		end

		Log("slider", value)
	end,
})

local FineSlider = Group:CreateSlider({
	Text = "Fine",
	Min = 0,
	Max = 1,
	Default = 0.5,
	Increment = 0.1,
	Callback = function(isDragging, value)
		if isDragging then
			return
		end

		Log("fine", value)
	end,
})

local NameInput = Group:CreateInput({
	Text = "Name",
	Default = "Native",
	PlaceholderText = "Type a name",
	Callback = function(value, enterPressed)
		if enterPressed then
			Log("input", value)
		end
	end,
})

Group:CreateInput({
	Text = "Uppercase",
	Default = "",
	PlaceholderText = "Enter uppercases",
	Callback = function(value, enterPressed)
		if not enterPressed then
			return
		end

		Log("uppercase", value)

		return string.upper(value)
	end,
})

Group:CreateInput({
	Text = "Count",
	Default = "1",
	PlaceholderText = "Integer",
	NumberOnly = true,
	IntegerOnly = true,
	Callback = function(value, enterPressed)
		if enterPressed then
			Log("count", value)
		end
	end,
})

local DemoColor = Group:CreateColorPicker({
	Text = "Accent",
	Default = Color3.fromRGB(235, 94, 94),
	Callback = function(color, fromUser)
		Log("color", math.round(color.R * 255), math.round(color.G * 255), math.round(color.B * 255), fromUser)
	end,
})

Group:CreateParagraph({
	Text = "State true turns the row switch on and shows the list. The switch callback is __toggle plus the new boolean. Save that boolean as State. Options values are only true or false. The key is the name you save as SelectedOption. Suffixes use those same keys for the text beside the name. Pass them on this same create. Do not put the price in the key. A blank or non-string suffix is skipped. Suffixes are not saved. Search can match the price, and the saved key stays the name.",
})

local DemoDropdown = Group:CreateDropdown({
	Text = "Route",
	State = true,
	StateKey = "InterfaceTestRoute",
	MultiSelect = false,
	FitDropdownHeight = true,
	Options = {
		Alpha = true,
		Beta = false,
		Gamma = false,
		["<font color=\"#7CFFB2\">Delta</font>"] = false,
	},
	Suffixes = {
		Alpha = "C$ 1,250",
		Beta = "<font color=\"#F5C16C\">C$ 40,000</font>",
		Gamma = "C$ 500,000",
	},
	Default = {
		Alpha = true,
		Beta = false,
		Gamma = false,
		["<font color=\"#7CFFB2\">Delta</font>"] = false,
	},
	Callback = function(option, enabled)
		Log("dropdown", option, enabled)
	end,
})

local DemoMode = Group:CreateMode({
	Text = "Pace",
	Options = {
		Fast = true,
		Safe = false,
	},
	Default = {
		Fast = true,
		Safe = false,
	},
	Modes = { "Fast", "Safe" },
	Callback = function(modeName, fromUser, options)
		Log("mode", modeName, fromUser, Joined(options))
	end,
})

local Status = Group:CreateReadout({
	Text = "<b>Status</b>",
	Value = "1/277 owned. <font color=\"#7CFFB2\">Up now: none.</font>",
})

local Actions = Rows:CreateLabel({
	Header = "Runtime",
	Description = "Changes the rows above without rebuilding them.",
})

Actions:CreateButton({
	Text = "Flip toggle, skip callback",
	Callback = function()
		DemoToggle:SetText("InterfaceTestToggle (renamed)")
		DemoToggle:SetState(not DemoToggle.config.State, false)
	end,
})

Actions:CreateButton({
	Text = "Flip toggle, fire callback",
	Callback = function()
		DemoToggle:SetState(not DemoToggle.config.State, true)
	end,
})

Actions:CreateButton({
	Text = "Slider to 75, skip callback",
	Callback = function()
		DemoSlider:SetText("Speed (75)")
		DemoSlider:SetValue(75, false)
	end,
})

Actions:CreateButton({
	Text = "Fine to 0.3, fire callback",
	Callback = function()
		FineSlider:SetValue(0.3, true)
	end,
})

Actions:CreateButton({
	Text = "Name to Native",
	Callback = function()
		NameInput:SetText("Name (set)")
		NameInput:UpdateInput("Native")
	end,
})

Actions:CreateButton({
	Text = "Color green, skip callback",
	Callback = function()
		DemoColor:SetText("Accent (green)")
		DemoColor:SetValue(Color3.fromRGB(100, 200, 80), false)
	end,
})

Actions:CreateButton({
	Text = "Color from table, fire callback",
	Callback = function()
		DemoColor:SetValue({ R = 40, G = 120, B = 220 }, true)
	end,
})

Actions:CreateButton({
	Text = "Open color picker",
	Callback = function()
		DemoColor:OpenPopover()
	end,
})

Actions:CreateButton({
	Text = "Close color picker",
	Callback = function()
		DemoColor:ClosePopover(false)
	end,
})

Actions:CreateButton({
	Text = "Dropdown State off, skip callback",
	Callback = function()
		DemoDropdown.config.State = false
		DemoDropdown:UpdateToggleState()
	end,
})

Actions:CreateButton({
	Text = "Dropdown State on, fire __toggle",
	Callback = function()
		DemoDropdown.config.State = true
		DemoDropdown:UpdateToggleState()
		DemoDropdown.config.Callback("__toggle", true, DemoDropdown.ConfigOptions)
	end,
})

Actions:CreateButton({
	Text = "Select Beta, skip callback",
	Callback = function()
		DemoDropdown:SetText("Route (Beta)")
		DemoDropdown:SetSelected("Beta", false)
	end,
})

Actions:CreateButton({
	Text = "Select Gamma, fire callback",
	Callback = function()
		DemoDropdown:SetSelected("Gamma", true)
	end,
})

Actions:CreateButton({
	Text = "Select Safe",
	Callback = function()
		DemoMode:SetText("Pace (Safe)")
		DemoMode:SelectMode("Safe")
	end,
})

Actions:CreateButton({
	Text = "Rewrite paragraph",
	Callback = function()
		Hint:SetText("Paragraph text replaced with SetText. The row grows with the copy.")
	end,
})

Actions:CreateButton({
	Text = "Rewrite status",
	Callback = function()
		Status:SetText("Status (set)")
		Status:UpdateInput("12/40 owned. <b>Up now:</b> Heaven's Rod.")
	end,
})

local LooksPage = ControlsSection:CreateSectionOption({
	Text = "Looks",
	IsSelected = false,
})

local Looks = LooksPage:CreateLabel({
	Header = "Looks",
	Description = "Row descriptions, button text, and the optional styles.",
})

local FaceButton
FaceButton = Looks:CreateButton({
	Text = "Button text",
	ButtonText = "Sell all",
	Description = "Each click changes the text on the button.",
	Callback = function()
		FaceButton:SetButtonText(FaceButton.config.ButtonText == "Sell all" and "Go" or "Sell all")
	end,
})

local DescribedToggle = Looks:CreateToggle({
	Text = "Described toggle",
	Default = false,
	Description = "One line under the title. This one is too long for the row, so it is cut at the end and hovering the row shows the full text.",
	Callback = function(state)
		Log("described", state)
	end,
})

Looks:CreateButton({
	Text = "Change that description",
	Callback = function()
		DescribedToggle:SetDescription("Short now.")
	end,
})

Looks:CreateButton({
	Text = "Remove that description",
	Callback = function()
		DescribedToggle:SetDescription(nil)
	end,
})

Looks:CreateToggle({
	Text = "Switch style",
	Default = true,
	Style = "Switch",
	Callback = function(state)
		Log("switch style", state)
	end,
})

Looks:CreateMode({
	Text = "Solid mode",
	Variant = "Solid",
	Options = {
		Fast = true,
		Safe = false,
	},
	Modes = { "Fast", "Safe" },
	Callback = function(modeName)
		Log("solid mode", modeName)
	end,
})

Looks:CreateColorPicker({
	Text = "Own swatches",
	Default = Color3.fromRGB(70, 170, 190),
	Swatches = { Color3.fromRGB(70, 170, 190), Color3.fromRGB(200, 60, 50), Color3.fromRGB(225, 180, 70) },
	Callback = function(color)
		Log("swatch", color:ToHex())
	end,
})

local FoldedList = Looks:CreateDropdown({
	Text = "Folded list",
	State = true,
	Collapsed = true,
	FitDropdownHeight = true,
	Options = {
		One = true,
		Two = false,
		Three = false,
	},
	Callback = function(option, enabled)
		Log("folded list", option, enabled)
	end,
})

Looks:CreateButton({
	Text = "Fold or unfold the list",
	Callback = function()
		FoldedList:SetCollapsed(not FoldedList:IsCollapsed())
	end,
})

local FoldedCard = LooksPage:CreateLabel({
	Header = "Folded card",
	Description = "Starts folded. Click the header to open it.",
	Collapsed = true,
})

FoldedCard:CreateParagraph({
	Text = "Hidden until the card opens.",
})

Looks:CreateButton({
	Text = "Fold or unfold the card",
	Callback = function()
		FoldedCard:SetCollapsed(not FoldedCard.Collapsed)
	end,
})

local Lists = Window:CreateTab({
	Text = "Lists",
	IsSelected = false,
	Asset = BrandIcon,
	LayoutOrder = 2,
})

local ListsSection = Lists:CreateSection()

local CatalogPage = ListsSection:CreateSectionOption({
	Text = "Catalog",
	IsSelected = true,
})

local Catalog = CatalogPage:CreateLabel({
	Header = "Suffix and saved choice",
	Description = "Same State and Suffixes as Route. State starts on. SelectedOption Beta is applied by UpdateOptions, not by the first paint. A later suffix table with replace true replaces the prices. nil leaves the current prices. SetSuffix changes one row that is already built.",
})

local CatalogDropdown = Catalog:CreateDropdown({
	Text = "Shop",
	State = true,
	StateKey = "InterfaceTestRoute",
	MultiSelect = false,
	FitDropdownHeight = true,
	Options = {
		Alpha = true,
		Beta = false,
		Gamma = false,
	},
	Suffixes = {
		Alpha = "C$ 1,250",
		Beta = "C$ 40,000",
		Gamma = "C$ 500,000",
	},
	Callback = function(option, enabled)
		Log("shop", option, enabled)
	end,
})

Catalog:CreateButton({
	Text = "Apply saved route",
	Callback = function()
		CatalogDropdown:UpdateOptions({
			Alpha = false,
			Beta = false,
			Gamma = false,
		}, true, {
			Alpha = "C$ 1,250",
			Beta = "C$ 40,000",
			Gamma = "C$ 500,000",
		})
	end,
})

Catalog:CreateButton({
	Text = "Add Delta",
	Callback = function()
		CatalogDropdown:UpdateOptions({
			Delta = false,
		}, false, {
			Delta = "C$ 9",
		})
	end,
})

Catalog:CreateButton({
	Text = "Replace with Alpha and Delta",
	Callback = function()
		CatalogDropdown:UpdateOptions({
			Alpha = true,
			Delta = false,
		}, true, {
			Alpha = "kept",
			Delta = "new",
		})
	end,
})

Catalog:CreateButton({
	Text = "Suffix Beta to C$ 1",
	Callback = function()
		local Beta = CatalogDropdown.OptionsLookUp.Beta

		if not Beta then
			Log("shop", "Beta row is not built yet")
			return
		end

		Beta:SetSuffix("C$ 1")
	end,
})

Catalog:CreateButton({
	Text = "Clear Beta suffix",
	Callback = function()
		local Beta = CatalogDropdown.OptionsLookUp.Beta

		if not Beta then
			Log("shop", "Beta row is not built yet")
			return
		end

		Beta:SetSuffix("")
	end,
})

local MultiPage = ListsSection:CreateSectionOption({
	Text = "Multi",
	IsSelected = false,
})

local Multi = MultiPage:CreateLabel({
	Header = "Multi-select",
	Description = "Several options can stay on. Select All lives in the panel.",
})

local MultiDropdown = Multi:CreateDropdown({
	Text = "Flags",
	State = true,
	MultiSelect = true,
	FitDropdownHeight = true,
	Options = {
		Cast = true,
		Shake = true,
		Reel = false,
		Sell = false,
	},
	Callback = function(option, enabled, options)
		Log("flags", option, enabled, Joined(options))
	end,
})

Multi:CreateButton({
	Text = "Turn on Sell",
	Callback = function()
		MultiDropdown:SetSelected("Sell", true)
	end,
})

local ScrollPage = ListsSection:CreateSectionOption({
	Text = "Scroll",
	IsSelected = false,
})

local Scroll = ScrollPage:CreateLabel({
	Header = "Capped panel",
	Description = "Fit is off. Max height is 96. Search the box for needle.",
})

Scroll:CreateDropdown({
	Text = "Fish",
	State = true,
	MultiSelect = false,
	FitDropdownHeight = false,
	MaxDropdownHeight = 96,
	Options = {
		Trout = true,
		Bass = false,
		Carp = false,
		Pike = false,
		Eel = false,
		Cod = false,
		Tuna = false,
		Marlin = false,
		Halibut = false,
		Salmon = false,
	},
	Suffixes = {
		Marlin = "needle",
	},
	Callback = function(option, enabled)
		Log("fish", option, enabled)
	end,
})

local MiniPage = ListsSection:CreateSectionOption({
	Text = "Mini",
	IsSelected = false,
})

local Mini = MiniPage:CreateLabel({
	Header = "Mini dropdown",
	Description = "CreateMiniDropdown. The paragraph under this label is the config.",
})

-- CreateMiniDropdown
-- Text is the name on the left. The chip on the right is only the current choice.
-- Options values are true or false. The key is the saved name.
-- Order lists those keys first. Other keys follow, sorted. Omit Order and the rows sort by name.
-- Suffixes use those keys and sit beside the name in the list. The chip stays the option name.
-- A blank or non-string suffix is skipped. Suffixes are not saved.
-- StateKey, one choice: SelectedOption is that name.
-- StateKey, MultiSelect: SelectedOptions is the names that are on, in Order. An empty list means none.
-- Callback(optionName, enabled, allOptions). One choice passes enabled true and closes. MultiSelect stays open.
-- MaxDropdownHeight caps the list. One list is open at a time.
-- :Get() is the selected name, or a name-to-true map when MultiSelect is on.
-- The save id is StateKey, then Flag, then Text.

Mini:CreateParagraph({
	Text = "Text is the name on the left. The chip on the right is only the current choice: one name, the names joined when they fit, a count and selected, or None. There is no row switch. Options values are only true or false. The key is the name you save. Order lists those keys first. Any other keys follow, sorted. Omit Order and the rows sort by name. Suffixes use those same keys and sit beside the name in the list. The chip stays the option name. Pass them on this same create. A blank or non-string suffix is skipped. Suffixes are not saved. StateKey on one choice writes SelectedOption. MultiSelect writes SelectedOptions, the names that are on, in Order. An empty list means none. The callback is the option name, whether it is on, and the options table. One choice passes true and then closes. MultiSelect stays open. MaxDropdownHeight caps the list. One list is open at a time. Get returns the selected name, or a name-to-true map when MultiSelect is on. The save id is StateKey, then Flag, then Text.",
})

local CastMini = Mini:CreateMiniDropdown({
	Text = "Cast",
	StateKey = "InterfaceTestMiniCast",
	Options = {
		Remote = true,
		Keypress = false,
	},
	Order = { "Remote", "Keypress" },
	Suffixes = {
		Remote = "<font color=\"#7CFFB2\">live</font>",
	},
	Callback = function(option, enabled)
		Log("mini", option, enabled)
	end,
})

Mini:CreateMiniDropdown({
	Text = "Camera",
	MaxDropdownHeight = 180,
	Options = {
		Dot = true,
		["Insta Dot"] = false,
		Backward = false,
		Random = false,
		["Random Target"] = false,
		["Nearest Target"] = false,
		["Farthest Target"] = false,
	},
	Order = { "Dot", "Insta Dot", "Backward", "Random", "Random Target", "Nearest Target", "Farthest Target" },
	Suffixes = {
		Dot = "default",
	},
	Callback = function(option, enabled)
		Log("camera", option, enabled)
	end,
})

Mini:CreateMiniDropdown({
	Text = "Targets",
	MultiSelect = true,
	StateKey = "InterfaceTestMiniTargets",
	Options = {
		Dot = true,
		["Insta Dot"] = true,
		Backward = false,
		Random = false,
	},
	Order = { "Dot", "Insta Dot", "Backward", "Random" },
	Callback = function(option, enabled, all)
		Log("targets", option, enabled, Joined(all))
	end,
})

Mini:CreateButton({
	Text = "Mini select Keypress",
	Callback = function()
		CastMini:SetSelected("Keypress", false)
	end,
})

local PickerPage = ListsSection:CreateSectionOption({
	Text = "Picker",
	IsSelected = false,
})

local PickerLabel = PickerPage:CreateLabel({
	Header = "Card picker",
	Description = "CreatePicker. Click the field to open the sheet: search, group tabs with counts, Hide completed, and option chips. OnOpen runs each time the sheet opens. Items here are demo data.",
})

local PickerGroups = {
	{ Id = "Rods", Name = "Rods" },
	{ Id = "Story", Name = "Story" },
	{ Id = "Side", Name = "Side" },
}

local PickerItems = {
	{
		Id = "rod:Alpha",
		Name = "Alpha Rod",
		Group = "Rods",
		Sub = "Lv 10 · 2 quests",
		Search = "first rod",
		Options = {
			{ Id = "Quest", Name = "Unlock" },
			{ Id = "Mastery", Name = "Mastery", Star = true, Note = "0/3" },
		},
		Done = { Quest = false, Mastery = false },
	},
	{
		Id = "rod:Beta",
		Name = "Beta Rod",
		Group = "Rods",
		Sub = "Lv 20",
		Options = {
			{ Id = "Quest", Name = "Craft" },
		},
		Done = { Quest = true },
	},
	{
		Id = "story:Gamma",
		Name = "Gamma Trail",
		Group = "Story",
		Sub = "3 steps",
		Done = false,
	},
	{
		Id = "side:Delta",
		Name = "Delta Errand",
		Group = "Side",
		Sub = "Repeats",
		Done = true,
	},
}

local Picker
Picker = PickerLabel:CreatePicker({
	Text = "Quests",
	Title = "Choose quests",
	Subtitle = "Pick as many as you like.",
	Noun = "quests",
	Groups = PickerGroups,
	Items = PickerItems,
	Default = { "rod:Alpha|Quest" },
	StateKey = "InterfaceTestPicker",
	HideDone = "Hide completed",
	HideDoneDefault = false,
	Loading = "Reading the quest list...",
	OnOpen = function()
		Log("picker opened")

		-- progress is read fresh each time the sheet opens
		Picker:UpdateItem("rod:Alpha", {
			Sub = "Lv 10 · 3 quests",
			Options = {
				{ Id = "Quest", Name = "Unlock" },
				{ Id = "Mastery", Name = "Mastery", Star = true, Note = "1/3" },
			},
			Done = { Quest = true, Mastery = false },
		})
	end,
	Callback = function(keys)
		Log("picker", table.concat(keys, ", "))
	end,
})

local SinglePicker = PickerLabel:CreatePicker({
	Text = "One story step",
	Title = "Choose one",
	Subtitle = "Picking a card replaces the pick and closes the sheet.",
	Noun = "steps",
	Groups = PickerGroups,
	Items = PickerItems,
	Single = true,
	Default = {},
	HideDone = false,
	Callback = function(keys)
		Log("single", table.concat(keys, ", "))
	end,
})

PickerLabel:CreatePicker({
	Text = "One per group",
	Title = "Choose one of each",
	Subtitle = "A new pick replaces the one from the same group.",
	Noun = "parts",
	Groups = { { Id = "Hat", Name = "Hats" }, { Id = "Cape", Name = "Capes" } },
	Items = {
		{ Id = "hat:Red", Name = "Red Hat", Group = "Hat" },
		{ Id = "hat:Blue", Name = "Blue Hat", Group = "Hat" },
		{ Id = "cape:Red", Name = "Red Cape", Group = "Cape" },
		{ Id = "cape:Blue", Name = "Blue Cape", Group = "Cape" },
	},
	OnePerGroup = true,
	Callback = function(keys)
		Log("one per group", table.concat(keys, ", "))
	end,
})

PickerLabel:CreateButton({
	Text = "Pick Gamma, skip callback",
	Callback = function()
		Picker:SetValue({ "story:Gamma" }, false)
	end,
})

PickerLabel:CreateButton({
	Text = "Pick Gamma, fire callback",
	Callback = function()
		Picker:SetValue({ "story:Gamma" }, true)
	end,
})

PickerLabel:CreateButton({
	Text = "Clear picks",
	Callback = function()
		Picker:SetValue({}, true)
	end,
})

PickerLabel:CreateButton({
	Text = "Read picks",
	Callback = function()
		Log("picks", table.concat(Picker:Get(), ", "), "Alpha quest chosen:", Picker:IsChosen("rod:Alpha|Quest"))
	end,
})

PickerLabel:CreateButton({
	Text = "Mark Beta done",
	Callback = function()
		Picker:UpdateItem("rod:Beta", { Done = true, Sub = "Lv 20 · done" })
	end,
})

PickerLabel:CreateButton({
	Text = "Short list (Rods only)",
	Callback = function()
		local Rods = {}

		for _, item in PickerItems do
			if item.Group == "Rods" then
				table.insert(Rods, item)
			end
		end

		Picker:SetItems(Rods)
	end,
})

PickerLabel:CreateButton({
	Text = "Full list",
	Callback = function()
		Picker:SetItems(PickerItems)
	end,
})

PickerLabel:CreateButton({
	Text = "Open sheet",
	Callback = function()
		Picker:Open()
	end,
})

PickerLabel:CreateButton({
	Text = "Close sheet",
	Callback = function()
		Picker:Close(false)
	end,
})

PickerLabel:CreateButton({
	Text = "Retitle sheet",
	Callback = function()
		Picker:SetTitle("Choose quests (renamed)", "Subtitle changed by SetTitle.")
	end,
})

local GridPage = ListsSection:CreateSectionOption({
	Text = "Grid",
	IsSelected = false,
})

local GridLabel = GridPage:CreateLabel({
	Header = "Weapons",
	Description = "CreateGrid. Click a gun to open its skins, then a skin to set it. Items here are demo data.",
})

if type(GridLabel.CreateGrid) == "function" then
	-- Icon can be a GuiObject: a model in a ViewportFrame, tinted like a skin would be
	local GunPicture = function(color)
		local View = Instance.new("ViewportFrame")
		View.BackgroundTransparency = 1

		for _, box in {
			{ Vector3.new(4, 0.7, 0.4), Vector3.new(0, 0, 0) },
			{ Vector3.new(0.5, 1.2, 0.35), Vector3.new(0.2, -0.8, 0) },
			{ Vector3.new(1.2, 0.9, 0.35), Vector3.new(2.2, -0.2, 0) },
		} do
			local Part = Instance.new("Part")
			Part.Size = box[1]
			Part.Position = box[2]
			Part.Color = color
			Part.Parent = View
		end

		local Camera = Instance.new("Camera")
		Camera.CFrame = CFrame.lookAt(Vector3.new(0, 1, 5), Vector3.new(0.3, -0.2, 0))
		Camera.Parent = View
		View.CurrentCamera = Camera

		return View
	end

	local SkinColors = {
		Default = Color3.fromRGB(120, 120, 128),
		["Dark Ice Glacier"] = Color3.fromRGB(70, 170, 190),
		["Red Tiger"] = Color3.fromRGB(200, 60, 50),
		["Gold"] = Color3.fromRGB(225, 180, 70),
	}

	local Guns = {}

	for _, name in { "R4-C", "F2", "KRV-12", "MP7", "SCORPION", "VECTOR .45", "M590A1", "SMG-12", "SMG-11", "P90", "MP5", "AK-12" } do
		table.insert(Guns, { Id = name, Sub = "Dark Ice Glacier", Active = true, Icon = GunPicture(SkinColors["Dark Ice Glacier"]) })
	end

	-- an image id, and no Icon at all (the first letter stands in)
	table.insert(Guns, { Id = "Image id", Sub = "Default", Icon = BrandIcon })
	table.insert(Guns, { Id = "No picture", Sub = "Default" })

	local OpenGun = nil

	local Grid
	Grid = GridLabel:CreateGrid({
		Noun = "guns",
		Items = Guns,
		Callback = function(id)
			Log("grid", OpenGun and OpenGun.Id or "guns", id)

			if not OpenGun then
				local Skins = {}

				for _, gun in Guns do
					if gun.Id == id then
						OpenGun = gun
					end
				end

				if not OpenGun then
					return
				end

				for name, color in SkinColors do
					table.insert(Skins, { Id = name, Icon = GunPicture(color), Active = OpenGun.Sub == name })
				end

				Grid:SetItems(Skins)
				return
			end

			local Gun = OpenGun

			OpenGun = nil
			Grid:SetItems(Guns)
			Grid:UpdateItem(Gun.Id, { Sub = id, Active = id ~= "Default", Icon = GunPicture(SkinColors[id]) })
		end,
	})

	GridLabel:CreateButton({
		Text = "Back to guns",
		Callback = function()
			OpenGun = nil
			Grid:SetItems(Guns)
		end,
	})

	GridLabel:CreateButton({
		Text = "200 cards",
		Callback = function()
			local Many = {}

			OpenGun = nil

			for index = 1, 200 do
				table.insert(Many, { Id = "Gun " .. index, Sub = "Default" })
			end

			Grid:SetItems(Many)
		end,
	})

	GridLabel:CreateButton({
		Text = "Empty list",
		Callback = function()
			Grid:SetItems({})
		end,
	})
else
	GridLabel:CreateParagraph({ Text = "The library on GitHub does not have CreateGrid yet." })
end

local Gates = Window:CreateTab({
	Text = "Gates",
	IsSelected = false,
	Asset = BrandIcon,
	LayoutOrder = 3,
})

local GatesSection = Gates:CreateSection()

local LockPage = GatesSection:CreateSectionOption({
	Text = "Lock",
	IsSelected = true,
})

local LockLabel = LockPage:CreateLabel({
	Header = "Locked rows",
	Description = "Search: InterfaceTestLock. A lock reason blocks the row. The first toggle was created on, then forced off. A dropdown created with State true does the same, and that callback is just false, not __toggle.",
})

local Locked = {}

local Remember = function(row, reason)
	Locked[#Locked + 1] = {
		Row = row,
		Reason = reason,
	}

	return row
end

Remember(LockLabel:CreateToggle({
	Text = "InterfaceTestLock",
	State = true,
	Default = true,
	Locked = true,
	LockReason = "Created on, forced off",
	Callback = function(state)
		Log("forced", state)
	end,
}), "Created on, forced off")

Remember(LockLabel:CreateButton({
	Text = "Locked button",
	Locked = true,
	LockReason = "Button locked",
	Callback = function()
		Log("locked button")
	end,
}), "Button locked")

Remember(LockLabel:CreateToggle({
	Text = "Locked toggle",
	State = false,
	Default = false,
	Locked = true,
	LockReason = "Toggle locked",
	Callback = function(state)
		Log("locked toggle", state)
	end,
}), "Toggle locked")

Remember(LockLabel:CreateSlider({
	Text = "Locked slider",
	Min = 0,
	Max = 10,
	Value = 4,
	Default = 4,
	Increment = 1,
	Locked = true,
	LockReason = "Slider locked",
	Callback = function() end,
}), "Slider locked")

Remember(LockLabel:CreateInput({
	Text = "Locked input",
	Default = "nope",
	Locked = true,
	LockReason = "Input locked",
	Callback = function() end,
}), "Input locked")

Remember(LockLabel:CreateColorPicker({
	Text = "Locked color",
	Default = Color3.fromRGB(235, 94, 94),
	Locked = true,
	LockReason = "Color locked",
	Callback = function() end,
}), "Color locked")

Remember(LockLabel:CreateDropdown({
	Text = "Locked list",
	State = true,
	Options = {
		One = true,
		Two = false,
	},
	Suffixes = {
		One = "shown beside the name",
	},
	Locked = true,
	LockReason = "List locked",
	Callback = function(option, enabled)
		Log("locked list", option, enabled)
	end,
}), "List locked")

local LockedMode = Remember(LockLabel:CreateMode({
	Text = "Locked pace",
	Options = {
		Fast = true,
		Safe = false,
	},
	Modes = { "Fast", "Safe" },
	Locked = true,
	LockReason = "Mode locked",
	Callback = function(modeName)
		Log("locked mode", modeName)
	end,
}), "Mode locked")

Remember(LockLabel:CreateMiniDropdown({
	Text = "Locked mini",
	Options = {
		One = true,
		Two = false,
	},
	Locked = true,
	LockReason = "Mini locked",
	Callback = function(option)
		Log("locked mini", option)
	end,
}), "Mini locked")

Remember(LockLabel:CreatePicker({
	Text = "Locked picker",
	Items = PickerItems,
	Groups = PickerGroups,
	Locked = true,
	LockReason = "Picker locked",
	Callback = function(keys)
		Log("locked picker", table.concat(keys, ", "))
	end,
}), "Picker locked")

LockLabel:CreateButton({
	Text = "Select Safe while locked",
	Callback = function()
		LockedMode:SelectMode("Safe")
		Log("select while locked returned")
	end,
})

LockLabel:CreateButton({
	Text = "Unlock all",
	Callback = function()
		for index = 1, #Locked do
			Locked[index].Row:SetLocked(false)
		end
	end,
})

LockLabel:CreateButton({
	Text = "Lock all again",
	Callback = function()
		for index = 1, #Locked do
			local Entry = Locked[index]

			Entry.Row:SetLocked(true, Entry.Reason)
		end
	end,
})

local KeyPage = GatesSection:CreateSectionOption({
	Text = "Keys",
	IsSelected = false,
})

local KeyLabel = KeyPage:CreateLabel({
	Header = "Keybinds",
	Description = "Chips need a keyboard or gamepad. Touch skips AttachKeybind. The bell beside a toggle key sends a notice when that row is turned on. Click a chip, then press a key. Escape cancels. Backspace clears.",
})

local HotkeyToggle = KeyLabel:CreateToggle({
	Text = "Default K",
	Default = false,
	Callback = function(state)
		Log("hotkey", state)
	end,
})

Library.AttachKeybind("InterfaceTestHotkey", "CreateToggle", HotkeyToggle, Enum.KeyCode.K)

local SavedToggle = KeyLabel:CreateToggle({
	Text = "Saved bind",
	State = false,
	Default = false,
	Callback = function(state)
		Log("saved bind", state)
	end,
})

Library.AttachKeybind("InterfaceTestSaved", "CreateToggle", SavedToggle, Enum.KeyCode.H)

local EmptyToggle = KeyLabel:CreateToggle({
	Text = "Empty chip",
	State = false,
	Default = false,
	Callback = function(state)
		Log("empty chip", state)
	end,
})

Library.AttachKeybind("InterfaceTestEmpty", "CreateToggle", EmptyToggle, true)

local StringButton = KeyLabel:CreateButton({
	Text = "String key G",
	Callback = function()
		Log("string key")
	end,
})

Library.AttachKeybind("InterfaceTestString", "CreateButton", StringButton, "G")

local ButtonHotkey = KeyLabel:CreateButton({
	Text = "Button key T",
	Callback = function()
		Log("button key")
	end,
})

Library.AttachKeybind("InterfaceTestButton", "CreateButton", ButtonHotkey, Enum.KeyCode.T)

local FirstDuplicate = KeyLabel:CreateToggle({
	Text = "Duplicate first",
	State = false,
	Default = false,
	Callback = function(state)
		Log("duplicate first", state)
	end,
})

local SecondDuplicate = KeyLabel:CreateToggle({
	Text = "Duplicate second",
	State = false,
	Default = false,
	Callback = function(state)
		Log("duplicate second", state)
	end,
})

Library.AttachKeybind("InterfaceTestDuplicateFirst", "CreateToggle", FirstDuplicate, Enum.KeyCode.U)
Library.AttachKeybind("InterfaceTestDuplicateSecond", "CreateToggle", SecondDuplicate, Enum.KeyCode.U)

KeyLabel:CreateButton({
	Text = "Rebind K row to L",
	Callback = function()
		Library.ApplySavedKeybind("InterfaceTestHotkey", "L")
	end,
})

KeyLabel:CreateButton({
	Text = "Print saved state",
	Callback = function()
		if type(Library.GetState) ~= "function" then
			Log("library has no GetState yet")
			return
		end

		Log("toggle", DemoToggle:Get(), Library.GetState("InterfaceTestToggle"))
		Log("speed", DemoSlider:Get(), Library.GetState("Speed"))
		Log("route", DemoDropdown:Get(), Library.GetState("InterfaceTestRoute"))
		Log("hotkey", Library.GetState("Keybind:InterfaceTestHotkey"))
		Log("saved", Library.GetState("Keybind:InterfaceTestSaved"))
		Log("empty", Library.GetState("Keybind:InterfaceTestEmpty"))
		Log("duplicate first", Library.GetState("Keybind:InterfaceTestDuplicateFirst"))
		Log("duplicate second", Library.GetState("Keybind:InterfaceTestDuplicateSecond"))
	end,
})

local Layout = Window:CreateTab({
	Text = "Layout",
	IsSelected = false,
	Asset = BrandIcon,
	LayoutOrder = 4,
})

local LeftSection = Layout:CreateSection()

local LeftPage = LeftSection:CreateSectionOption({
	Text = "Copy",
	IsSelected = true,
})

local CopyLabel = LeftPage:CreateLabel({
	Header = "With subtitle",
	Description = "Search: InterfaceTestLayout. Description sits under the header.",
})

local CopyParagraph = CopyLabel:CreateParagraph({
	Text = "Read-only paragraph. SetText replaces this line and the row height follows the text.",
})

CopyLabel:CreateSeparator({})

CopyLabel:CreateButton({
	Text = "Clear description",
	Callback = function()
		CopyLabel:SetDescription("")
	end,
})

CopyLabel:CreateButton({
	Text = "Restore header and description",
	Callback = function()
		CopyLabel:SetHeader("With subtitle (updated)")
		CopyLabel:SetDescription("Description restored via SetHeader and SetDescription.")
	end,
})

CopyLabel:CreateButton({
	Text = "Longer paragraph",
	Callback = function()
		CopyParagraph:SetText("Longer paragraph. Wrapped lines should grow the row instead of clipping the last line off the card.")
	end,
})

local RightSection = Layout:CreateSection()

local RightPage = RightSection:CreateSectionOption({
	Text = "Plain",
	IsSelected = true,
})

RightPage:CreateLabel({
	Header = "No subtitle",
	Description = "",
})

-- The first row of pills wraps onto more lines. The second keeps one line and scrolls sideways.
for _, wrap in { true, false } do
	local PillSection = Layout:CreateSection({ WrapOptions = wrap })

	for index = 1, 12 do
		PillSection:CreateSectionOption({
			Text = (wrap and "Wrap " or "Scroll ") .. index,
			IsSelected = index == 1,
		}):CreateLabel({
			Header = (wrap and "Wrapped pill " or "Scrolling pill ") .. index,
		})
	end
end

local WindowTab = Window:CreateTab({
	Text = "Window",
	IsSelected = false,
	Asset = BrandIcon,
	LayoutOrder = 5,
})

local WindowSection = WindowTab:CreateSection()

local VisibilityPage = WindowSection:CreateSectionOption({
	Text = "Visibility",
	IsSelected = true,
})

local Visibility = VisibilityPage:CreateLabel({
	Header = "Window",
	Description = "Hide leaves the restore chip. Show, maximize, and minimize all print visible.",
})

Visibility:CreateButton({
	Text = "Hide",
	Callback = function()
		Window:SetVisible(false)
	end,
})

Visibility:CreateButton({
	Text = "Show",
	Callback = function()
		Window:SetVisible(true)
	end,
})

Visibility:CreateButton({
	Text = "Minimize",
	Callback = function()
		Window:Minimize()
	end,
})

Visibility:CreateButton({
	Text = "Maximize",
	Callback = function()
		Window:Maximize()
	end,
})

Visibility:CreateButton({
	Text = "Toggle chip path",
	Callback = function()
		Window:Updated()
	end,
})

Visibility:CreateButton({
	Text = "Rename page title",
	Callback = function()
		Window.SetPageTitle("Renamed until the next tab")
	end,
})

local ThemePage = WindowSection:CreateSectionOption({
	Text = "Theme",
	IsSelected = false,
})

local ThemeLabel = ThemePage:CreateLabel({
	Header = "Appearance",
	Description = "Writes Native/Interface/settings.json. The gear button also prints settings click.",
})

ThemeLabel:CreateButton({
	Text = "Theme Native",
	Callback = function()
		Library.Theme.SetTheme("Native", ThemeRoot())
	end,
})

ThemeLabel:CreateButton({
	Text = "Theme Dark",
	Callback = function()
		Library.Theme.SetTheme("Dark", ThemeRoot())
	end,
})

ThemeLabel:CreateButton({
	Text = "Theme Midnight",
	Callback = function()
		Library.Theme.SetTheme("Midnight", ThemeRoot())
	end,
})

ThemeLabel:CreateButton({
	Text = "Theme Graphite",
	Callback = function()
		Library.Theme.SetTheme("Graphite", ThemeRoot())
	end,
})

ThemeLabel:CreateButton({
	Text = "Accent Rose",
	Callback = function()
		Library.Theme.SetAccent("Rose", ThemeRoot())
	end,
})

ThemeLabel:CreateButton({
	Text = "Accent Blue",
	Callback = function()
		Library.Theme.SetAccent("Blue", ThemeRoot())
	end,
})

ThemeLabel:CreateButton({
	Text = "Custom accent",
	Callback = function()
		Library.Theme.SetCustomAccent(Color3.fromRGB(255, 120, 40), ThemeRoot())
	end,
})

ThemeLabel:CreateButton({
	Text = "Primary Slate",
	Callback = function()
		Library.Theme.SetPrimary("Slate", ThemeRoot())
	end,
})

ThemeLabel:CreateButton({
	Text = "Primary Blue",
	Callback = function()
		Library.Theme.SetPrimary("Blue", ThemeRoot())
	end,
})

ThemeLabel:CreateButton({
	Text = "Opacity Solid",
	Callback = function()
		Library.Theme.SetOpacity("Solid", ThemeRoot())
	end,
})

ThemeLabel:CreateButton({
	Text = "Opacity Glass",
	Callback = function()
		Library.Theme.SetOpacity("Glass", ThemeRoot())
	end,
})

ThemeLabel:CreateButton({
	Text = "Scale 85%",
	Callback = function()
		Library.Theme.SetScale(0.85)
	end,
})

ThemeLabel:CreateButton({
	Text = "Scale 100%",
	Callback = function()
		Library.Theme.SetScale(1)
	end,
})

ThemeLabel:CreateButton({
	Text = "Read accent",
	Callback = function()
		local Accent = Library.Theme.GetAccent()

		Toast("Accent", string.format("%d, %d, %d", math.round(Accent.R * 255), math.round(Accent.G * 255), math.round(Accent.B * 255)))
	end,
})

local GlassLabel = ThemePage:CreateLabel({
	Header = "Glass and layout",
	Description = "The same switches as Settings, and they save the same way.",
})

for _, percent in { 0, 50, 100 } do
	GlassLabel:CreateButton({
		Text = "Transparency " .. percent .. "%",
		Callback = function()
			Library.SetTransparency(percent)
			Log("transparency", Library.GetTransparency())
		end,
	})
end

GlassLabel:CreateButton({
	Text = "Acrylic on or off",
	Callback = function()
		Library.SetAcrylic(not Library.GetAcrylic())
		Log("acrylic", Library.GetAcrylic())
	end,
})

GlassLabel:CreateToggle({
	Text = "Blur behind this window",
	State = true,
	Callback = function(state)
		Window:SetAcrylic(state)
	end,
})

GlassLabel:CreateButton({
	Text = "Full or window layout",
	Callback = function()
		Library.Theme.SetFullMax(not Library.Theme.IsFullMax(), ThemeRoot())
	end,
})

GlassLabel:CreateButton({
	Text = "Reset window size",
	Callback = function()
		Library.Theme.ResetWindowSize()
	end,
})

local Corners = { "TopLeft", "TopRight", "BottomRight", "BottomLeft" }

local NextCorner = function(current)
	return Corners[(table.find(Corners, current) or 0) % #Corners + 1]
end

GlassLabel:CreateButton({
	Text = "Next notice corner",
	Callback = function()
		local Corner = NextCorner(Library.Theme.GetNoticeCorner())

		Library.Theme.SetNoticeCorner(Corner, ThemeRoot())
		Toast("Notice corner", Corner)
	end,
})

GlassLabel:CreateButton({
	Text = "Next watermark corner",
	Callback = function()
		local _, Corner = Library.Theme.GetWatermark()

		Window:SetWatermark(NextCorner(Corner))
	end,
})

GlassLabel:CreateButton({
	Text = "Watermark on or off",
	Callback = function()
		Window:SetWatermark(not Library.Theme.GetWatermark())
	end,
})

local SavePage = WindowSection:CreateSectionOption({
	Text = "Save",
	IsSelected = false,
})

local SaveLabel = SavePage:CreateLabel({
	Header = "Auto Save",
	Description = "Same switch as Settings. Controls write Native/Interface/state.json. Menu colors stay in settings.json. Reset script puts every row back to its default. Read a row with :Get().",
})

SaveLabel:CreateButton({
	Text = "Auto Save on",
	Callback = function()
		if type(Library.SetAutoSave) ~= "function" then
			Toast("Auto Save", "Update the library on GitHub, then run this again.")
			return
		end

		Library.SetAutoSave(true)
	end,
})

SaveLabel:CreateButton({
	Text = "Auto Save off",
	Callback = function()
		if type(Library.SetAutoSave) ~= "function" then
			Toast("Auto Save", "Update the library on GitHub, then run this again.")
			return
		end

		Library.SetAutoSave(false)
	end,
})

SaveLabel:CreateButton({
	Text = "Save now",
	Callback = function()
		if type(Library.SaveConfig) ~= "function" then
			Toast("Auto Save", "Update the library on GitHub, then run this again.")
			return
		end

		Library.SaveConfig()
	end,
})

local ToastPage = WindowSection:CreateSectionOption({
	Text = "Toasts",
	IsSelected = false,
})

local ToastLabel = ToastPage:CreateLabel({
	Header = "Toasts",
	Description = "Search: InterfaceTestToast. Five stay on screen. A sixth drops the oldest. A bar under each toast shows how long it stays.",
})

ToastLabel:CreateButton({
	Text = "Info toast",
	Callback = function()
		Toast("InterfaceTestToast", "Info kind, menu accent.", "Info")
	end,
})

ToastLabel:CreateButton({
	Text = "Success toast",
	Callback = function()
		Toast("InterfaceTestToast", "Success kind, green accent.", "Success")
	end,
})

ToastLabel:CreateButton({
	Text = "Error toast",
	Callback = function()
		Toast("InterfaceTestToast", "Error kind, red accent.", "Error")
	end,
})

ToastLabel:CreateButton({
	Text = "Toast with OK",
	Callback = function()
		Toast("Needs a rod", "Press OK to dismiss.", "Info", {
			CallbackText = "OK",
			Duration = 6,
			Callback = function()
				Log("toast action")
			end,
		})
	end,
})

ToastLabel:CreateButton({
	Text = "Custom accent toast",
	Callback = function()
		Toast("Custom accent", "Green gradient passed in.", "Info", {
			Accent = ColorSequence.new(Color3.fromRGB(72, 196, 140), Color3.fromRGB(40, 120, 90)),
		})
	end,
})

ToastLabel:CreateButton({
	Text = "Stack 6",
	Callback = function()
		for index = 1, 6 do
			Toast("Stack " .. index, "Max 5 visible.", "Info", {
				Duration = 8,
			})
		end
	end,
})

local SearchPage = WindowSection:CreateSectionOption({
	Text = "Search",
	IsSelected = false,
})

local SearchLabel = SearchPage:CreateLabel({
	Header = "Search target",
	Description = "Ctrl+K or the Search field opens it. Look for InterfaceTestSearchUnique: its switch flips in the results. Up and Down move, Enter opens, Escape closes.",
})

SearchLabel:CreateToggle({
	Text = "InterfaceTestSearchUnique",
	State = false,
	Default = false,
	Callback = function(state)
		Log("search row", state)
	end,
})

SearchLabel:CreateButton({
	Text = "Open search",
	Callback = function()
		Window:OpenSearch()
	end,
})

local TeardownPage = WindowSection:CreateSectionOption({
	Text = "Teardown",
	IsSelected = false,
})

local Teardown = TeardownPage:CreateLabel({
	Header = "Destroy",
	Description = "Destroy one row, or tear the whole menu down. Run the script again after the window goes.",
})

local Disposable = Teardown:CreateButton({
	Text = "Disposable row",
	Callback = function()
		Log("disposable")
	end,
})

Teardown:CreateButton({
	Text = "Destroy disposable row",
	Callback = function()
		if not Disposable then
			Log("disposable already gone")
			return
		end

		Disposable:Destroy()
		Disposable = nil
	end,
})

Teardown:CreateButton({
	Text = "Destroy window",
	Callback = function()
		Window:Destroy()
	end,
})

if type(Window.CreateHome) == "function" then
	local Hidden = false
	local Home = nil

	local HomeLabel = VisibilityPage:CreateLabel({
		Header = "Home",
		Description = "Both apply the next time the Home tab opens.",
	})

	local HideGameUi = HomeLabel:CreateToggle({
		Text = "Hide the game's UI on Home",
		State = true, -- on every run, whatever was saved: a full-screen game menu covers the cards
		Default = true,
		Description = "Off, the game's own screens draw over the cards.",
		Callback = function(state)
			Home.config.HideGameUi = state
		end,
	})

	local FlatHome = HomeLabel:CreateToggle({
		Text = "Flat Home",
		Default = false,
		Description = "Keeps the cards on a page in the window, as a small screen does.",
		Callback = function(state)
			Home.config.Flat = state
		end,
	})

	Home = Window:CreateTab({ Text = "Home", IsSelected = false, Asset = BrandIcon, LayoutOrder = 6 }):CreateHome({
		HideGameUi = HideGameUi:Get(),
		Flat = FlatHome:Get(),
		Cards = {
			{
				Title = "Clock",
				Wide = true,
				Read = function()
					return {
						Value = os.date("%H:%M:%S"),
						Sub = "The bar fills once a minute",
						Progress = os.time() % 60 / 60,
						Stats = { { "Unix", os.time() }, { "Up", math.floor(os.clock()) } },
					}
				end,
			},
			{
				Title = "Hides and shows",
				Read = function()
					return not Hidden and { Value = "Here", Sub = "The button on the next card hides this one" } or nil
				end,
			},
			{
				Title = "Buttons",
				Read = function()
					return { Value = Hidden and "Hidden" or "Showing" }
				end,
				Buttons = {
					{
						Text = "Hide or show",
						Callback = function()
							Hidden = not Hidden
							Home:Refresh()
						end,
					},
					{
						Text = "Log",
						Callback = function()
							Log("home button")
						end,
					},
				},
			},
			{ Title = "Switched on", Wide = true, Toggles = true },
			{
				Title = "Failing card",
				Read = function()
					error("the message shows on the card", 0)
				end,
			},
		},
	})
else
	Log("library has no CreateHome yet")
end

if type(Library.OnSettingsReset) == "function" then
	Library.OnSettingsReset(function()
		Log("settings reset")

		task.defer(function()
			Log("reset toggle", DemoToggle:Get())
			Log("reset speed", DemoSlider:Get())
			Log("reset name", NameInput:Get())
			Log("reset color", DemoColor:Get())
			Log("reset route", DemoDropdown:Get())
			Log("reset pace", DemoMode:Get())
			Log("reset hotkey", Library.GetState("Keybind:InterfaceTestHotkey"))
			Toast("Reset", "Features are back to default.")
		end)
	end)
else
	Log("library has no OnSettingsReset yet")
end

Log("ready", "keybinds", Library.KeybindInputAvailable())

return Window
