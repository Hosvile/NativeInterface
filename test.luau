-- Standalone UI exercise for interface/init.luau.
-- Bundle: darklua process interface/test.luau build/interface-test.luau -c ./builder/debug.json

local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/Hosvile/NativeInterface/refs/heads/main/init.luau"))()

local BrandIcon = "rbxassetid://105446948869784"

local Memory = {
	States = {},
}

Memory.GetState = function(self, name, key)
	local Bucket = self.States[name]

	if type(Bucket) ~= "table" then
		return nil
	end

	return Bucket[key]
end

Memory.SetState = function(self, name, key, value)
	local Bucket = self.States[name]

	if type(Bucket) ~= "table" then
		Bucket = {}
		self.States[name] = Bucket
	end

	Bucket[key] = value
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

Library.BindState(Memory)

local Root = Library.new()
local Window = Root:CreateWindow({
	BrandText = "Interface",
	VersionText = "test",
	Parent = ResolveParent(),
})

local Controls = Window:CreateTab({
	Text = "Controls",
	IsSelected = true,
	Asset = BrandIcon,
	LayoutOrder = 1,
})

local Section = Controls:CreateSection()

local Rows = Section:CreateSectionOption({
	Text = "Rows",
	IsSelected = true,
})

local Group = Rows:CreateLabel({
	Header = "Controls",
	Description = "Search: InterfaceTestToggle",
})

Group:CreateParagraph({
	Text = "Callbacks print to the console.",
})

Group:CreateSeparator({})

local DemoToggle = Group:CreateToggle({
	Text = "InterfaceTestToggle",
	State = false,
	Default = false,
	Callback = function(state)
		print("toggle", state)
	end,
})

local DemoSlider = Group:CreateSlider({
	Text = "Speed",
	Min = 0,
	Max = 100,
	Value = 25,
	Default = 25,
	Increment = 1,
	Callback = function(isDragging, value)
		if isDragging then
			return
		end

		print("slider", value)
	end,
})

Group:CreateInput({
	Text = "Name",
	Default = "Native",
	PlaceholderText = "Type a name",
	Callback = function(value, enterPressed)
		if enterPressed then
			print("input", value)
		end
	end,
})

Group:CreateColorPicker({
	Text = "Accent",
	Default = Color3.fromRGB(235, 94, 94),
	Callback = function(color)
		print("color", math.round(color.R * 255), math.round(color.G * 255), math.round(color.B * 255))
	end,
})

local DemoDropdown = Group:CreateDropdown({
	Text = "Route",
	StateKey = "InterfaceTestRoute",
	MultiSelect = false,
	FitDropdownHeight = true,
	-- Keys are the saved values. Suffixes are painted with the first row build.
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
	Default = {
		Alpha = true,
		Beta = false,
		Gamma = false,
	},
	Callback = function(option, enabled)
		print("dropdown", option, enabled)
	end,
})

Group:CreateMode({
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
	Callback = function(modeName, enabled)
		print("mode", modeName, enabled)
	end,
})

local Actions = Rows:CreateLabel({
	Header = "Runtime",
	Description = "Changes the rows above without rebuilding them.",
})

Actions:CreateButton({
	Text = "Flip toggle",
	Callback = function()
		DemoToggle:SetState(not DemoToggle.config.State, false)
	end,
})

Actions:CreateButton({
	Text = "Slider to 75",
	Callback = function()
		DemoSlider:SetValue(75, false)
	end,
})

Actions:CreateButton({
	Text = "Select Beta",
	Callback = function()
		DemoDropdown:SetSelected("Beta", false)
	end,
})

Actions:CreateButton({
	Text = "Info toast",
	Callback = function()
		Window:CreateNotification({
			Title = "Interface test",
			Description = "Info toast.",
			Kind = "Info",
			Duration = 3,
		})
	end,
})

Actions:CreateButton({
	Text = "Error toast",
	Callback = function()
		Window:CreateNotification({
			Title = "Interface test",
			Description = "Error toast.",
			Kind = "Error",
			Duration = 3,
		})
	end,
})

local Gates = Section:CreateSectionOption({
	Text = "Lock",
	IsSelected = false,
})

local GateLabel = Gates:CreateLabel({
	Header = "Lock and keybind",
	Description = "The first toggle starts locked. The second defaults to K.",
})

local LockedToggle = GateLabel:CreateToggle({
	Text = "Locked row",
	State = false,
	Default = false,
	Locked = true,
	LockReason = "Unlock to use",
	Callback = function(state)
		print("locked toggle", state)
	end,
})

GateLabel:CreateButton({
	Text = "Unlock",
	Callback = function()
		LockedToggle:SetLocked(false)
	end,
})

GateLabel:CreateButton({
	Text = "Lock again",
	Callback = function()
		LockedToggle:SetLocked(true, "Unlock to use")
	end,
})

local HotkeyToggle = GateLabel:CreateToggle({
	Text = "Hotkey row",
	State = false,
	Default = false,
	Callback = function(state)
		print("hotkey toggle", state)
	end,
})

Library.AttachKeybind("InterfaceTestHotkey", "CreateToggle", HotkeyToggle, Enum.KeyCode.K)

local WindowTab = Window:CreateTab({
	Text = "Window",
	IsSelected = false,
	Asset = BrandIcon,
	LayoutOrder = 2,
})

local WindowSection = WindowTab:CreateSection()

local WindowPage = WindowSection:CreateSectionOption({
	Text = "Visibility",
	IsSelected = true,
})

local WindowLabel = WindowPage:CreateLabel({
	Header = "Window",
	Description = "Hide and show this menu.",
})

WindowLabel:CreateButton({
	Text = "Hide",
	Callback = function()
		Window:SetVisible(false)
	end,
})

WindowLabel:CreateButton({
	Text = "Show",
	Callback = function()
		Window:SetVisible(true)
	end,
})

print("Interface test ready")

return Window
