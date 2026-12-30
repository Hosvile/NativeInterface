# Docs

`?` means optional.

## Library

```lua
Library.new():CreateWindow({ ... })

Library.SetAutoSave(enabled)
Library.IsAutoSaveEnabled()
Library.SaveConfig()                  -- writes state.json now, even with Auto save off
Library.GetState(id)                  -- last saved value
Library.OnSettingsReset(callback)     -- returns a disconnect function
Library.SetAcrylic(enabled)           -- the blur, GetAcrylic() reads it
Library.SetTransparency(percent)      -- 0 is solid, GetTransparency() reads it
Library.AttachKeybind(id, "CreateToggle", toggle, Enum.KeyCode.F)
Library.KeybindInputAvailable()       -- false on phones
Library.OnWindowVisibilityChanged:Connect(function(window, visible) end)
Library.BindState(store)              -- your own save system, call it before CreateWindow
Library.Version                       -- "0.1.0", Settings shows a short code of it
Library.Channel                       -- "PUBLIC", or "BETA" on our own PCs
```

## Window

```lua
CreateWindow({
	Parent?,                 -- PlayerGui by default
	BrandText?, VersionText?,
	OnCloseClick?,           -- function(window), minimizes by default
	OnSettingsClick?,        -- or SettingsCallback
	AutoExecute?,            -- your loader as a string, adds "Open again by itself" to Settings
	InlineDescriptions?,     -- false = descriptions only show on hover
	Watermark?,              -- false, or a starting corner like "BottomLeft"
	WatermarkText?,          -- "getnative.cc" by default
	WatermarkClock?,         -- "24h"
	SearchHotkey?,           -- false turns off Ctrl+K
	SearchStyle?,            -- "Inline" for a search field in the top bar
	Acrylic?,                -- false = this window never blurs, Blur is the same
	Music?,                  -- false removes the Music tab
	MusicToken?, MusicServer?,
	HoverCursor?,            -- true shows the hand cursor
	ForceCursor?,            -- false leaves the mouse icon alone
	WindowScaleAnimation?,   -- true zooms on minimize, stutters on big scripts
	PageSlide?,              -- true slides pages in, stutters too
})

window:SetVisible(visible)
window:Maximize()
window:Minimize()
window:Updated()                       -- toggles between the two
window:Destroy()
window.SetPageTitle(text)              -- tabs set it too, so call it after switching
window:SetAcrylic(enabled)             -- this window only, SetBlur is the same
window:SetWatermark(shown, corner?)
window:SetWatermarkText(text)
window:OpenSearch()
window:CloseSearch()
window:GetHoverTipOwner()

window.ScaleAnimation, window.PageSlide
window.DesignHost                      -- put popups here, they scale and move with the menu
window.Skin                            -- TopBar, Title, Mark, SettingsGradient
```

## Tabs, sections, labels

```lua
Window:CreateTab({ Text, Asset?, IsSelected? })
Tab:CreateSection({ WrapOptions? })    -- false = pills scroll sideways, no wrapping
Section:CreateSectionOption({ Text, IsSelected?, LayoutOrder? })
SectionOption:CreateLabel({ Header?, Description?, LayoutOrder?, Collapsed? })

section.OptionsExtra                   -- extra height from wrapped pills

label:SetCollapsed(collapsed)          -- label.Collapsed reads it
label:SetHeader(text)
label:SetDescription(text)
```

## Rows

Every row can have these:

```lua
Text, Description?, StateKey?, Default?, Locked?, LockReason?, LayoutOrder?

row:Get()
row:SetText(text)
row:SetDescription(text)
row:SetLocked(locked, reason?)
row:Destroy()
```

It saves under `StateKey`, then `Flag`, then `Text`. `State` and `Value` win over the save, so use `Default` for rows that should remember.

`SetSelected`, `SetValue` and `SetState` take `false` as the second argument to skip your callback.

### Button

```lua
Label:CreateButton({ ButtonText?, Callback? })    -- "Click" by default
button:SetButtonText(text)
```

### Toggle

```lua
Label:CreateToggle({ State?, Style?, Callback? }) -- function(state)
toggle:SetState(state, fireCallback?)
```

`Style = "Switch"` for a switch, `Library.ToggleStyle = "Switch"` for all of them. A locked toggle that starts on gets turned off and calls back with `false`.

### Slider

```lua
Label:CreateSlider({ Min?, Max?, Increment?, Value?, Callback? }) -- function(dragging, value)
```

Runs on every move. The last call has `dragging = false`, do the real work there.

### Input

```lua
Label:CreateInput({ Value?, PlaceholderText?, NumberOnly?, IntegerOnly?, Callback? })
input:UpdateInput(value)
```

`IntegerOnly` needs `NumberOnly` on too.

### Readout

```lua
Label:CreateReadout({ Value? })                   -- a status line, not editable
readout:UpdateInput(value)
```

### Color picker

```lua
Label:CreateColorPicker({ Value?, Swatches?, Callback? }) -- function(color, fromUser)
picker:SetValue(color, fireCallback?)             -- Color3 or { R, G, B }
picker:OpenPopover()
picker:ClosePopover()
```

### Mode

```lua
Label:CreateMode({
	Modes = { "Instant", "Legit" },
	Default = { Instant = true, Legit = false },
	Options?,
	Variant?,                                 -- "Solid"
	Callback?,                                -- function(mode, fromUser, options)
})
mode:SelectMode(name)
```

### Mini dropdown

```lua
Label:CreateMiniDropdown({
	Options = { Remote = true, Keypress = false },
	Order?,                                   -- { "Remote", "Keypress" }, by name without it
	Suffixes?,                                -- { Remote = "fast" }
	MultiSelect?,
	AllText?,                                 -- shown when everything is on
	ControlWidth?, MaxDropdownHeight?,
	Callback?,                                -- function(name, enabled, all)
})
mini:SetSelected(name, fireCallback?)
mini:UpdateOptions(options, replace?, suffixes?)
mini:OpenMenu()
mini:CloseMenu()
```

### Dropdown

Opens inside the card. Has search and its own on and off box.

```lua
Label:CreateDropdown({
	Options = { ["Wicked Fang Rod"] = false },
	Suffixes?,                                -- { ["Wicked Fang Rod"] = "C$ 400,000" }
	State?,                                   -- the on and off box
	MultiSelect?, Collapsed?, Style?, PlaceholderText?,
	MaxDropdownHeight?, FitDropdownHeight?,
	Callback?,                                -- function(name, state, all), name is "__toggle" for the box
})
dropdown:SetSelected(name, fireCallback?)
dropdown:UpdateOptions(options, replace?, suffixes?)
dropdown:UpdateAllState(state)
dropdown:SetCollapsed(collapsed)                  -- not saved, IsCollapsed() reads it
dropdown:CreateDropdownOption({ Text, State, Suffix?, Callback?, LayoutOrder? })
option:SetSuffix(text)
```

The option name is what gets saved and sent to the callback, so keep prices and counts in `Suffixes`. Search finds both.

`UpdateOptions` is for lists that change later. `replace = true` removes names that aren't in the new list, and no `suffixes` keeps the old ones. Same for the mini dropdown.

### Picker

A sheet of cards over the window, for picking many things.

```lua
Label:CreatePicker({
	Items?,
	Groups?,                                  -- { { Id = "Rods", Name = "Rods" } }, in tab order
	Title?, Subtitle?,
	Noun?,                                    -- "quests" gives "Search quests"
	Value?,
	Single?, OnePerGroup?,                    -- only for cards without Options
	HideDone?, HideDoneDefault?,              -- the "Hide completed" box, false removes it
	Loading?,                                 -- text while Items is empty
	OnOpen?,
	Callback?,                                -- function(keys)
})

-- item
{
	Id = "rod:Tempest",                       -- no , or | in here
	Name = "Tempest Rod",
	Group?, Icon?, IconColor?,
	Sub?,                                     -- "Lv 120"
	Search?,                                  -- extra words for search, not shown
	Options?,                                 -- { { Id, Name, Star?, Note? } }
	Done?,                                    -- true, or { [optionId] = true }
}

picker:SetItems(items)                            -- keeps the picks, Refresh is the same
picker:UpdateItem(id, changes)                    -- Update is the same
picker:SetValue(keys, fireCallback?)              -- GetValue() reads it
picker:IsChosen(key)
picker:Open()
picker:Close()
picker:IsOpen()
picker:SetTitle(title?, subtitle?)
```

Keys are `"itemId"`, or `"itemId|optionId"` for cards with `Options`.

### Grid

Picture cards on the page. Saves nothing.

```lua
Label:CreateGrid({ Items?, Noun?, Text?, Callback? }) -- function(id, item)

{ Id, Name?, Sub?, Icon?, Active? }               -- Icon can be a GuiObject, Active adds a dot

grid:SetItems(items)                              -- use this to open a card into its own list
grid:UpdateItem(id, changes)                      -- a new Icon destroys the old one
```

### Text and lines

```lua
Label:CreateParagraph({ Text })
Label:CreateSeparator()
```

## Home

3D cards with the avatar and a dock. One per window, on its own tab. It's a normal page on small screens or with `Flat = true`.

```lua
Tab:CreateHome({ Cards, HideGameUi?, Flat? })

-- card
{
	Title?,
	Wide?,                                    -- takes the whole line
	Read = function()                         -- twice a second while Home is open, nil hides the card
		return { Title?, Value?, Sub?, Progress?, Stats? } -- Progress is 0 to 1, Stats is { { "Kills", 12 } }
	end,
	Toggles?,                                 -- true shows every toggle that's on, instead of Read
	Buttons?,                                 -- { { Text, Callback } }
}

home:Refresh()
```

`HideGameUi` uses Roblox's own switch. If that doesn't work, or the menu is in PlayerGui, it flips `Enabled` on each gui, and the game can see that.

## Key screen

Call it before `CreateWindow`. It doesn't wait, so open the menu in `OnSuccess`.

```lua
Library:CreateKeySystem({
	Check,                                    -- function(key), return true, or false and a message
	OnSuccess?,                               -- function(key)
	OnClose?,
	Buttons?,                                 -- { { Text, Callback, Icon?, Color? } }
	Mascot?,                                  -- Nate is on by default, false hides him
	Site?, Buy?,                              -- { Text, Callback }
	Key?,                                     -- fills the box
	Parent?, HideGameUi?, Flat?,
	BrandText?, Title?, Description?, PlaceholderText?, ButtonText?, ButtonsTitle?,
})

gate:SetStatus(text, kind?)                       -- "Error" and "Success" stay, others leave after 5 seconds
gate:Close()
gate.Closed
```

Check the key on a server, anyone can skip a check inside the script.

Clicking the logo switches 3D and 2D. Small screens are always 2D.

Nate has holiday looks and they load by themselves. It picks by the date on the player's PC: Christmas all December, New Year January 1 to 6, normal Nate the rest of the year.

If you don't want them, add this before `CreateKeySystem` and `CreateWindow`:

```lua
Library.Holiday = false
```

To pick one yourself, use its name, `"Christmas"` or `"NewYear"`:

```lua
Library.Holiday = loadstring(game:HttpGet("https://raw.githubusercontent.com/Hosvile/NativeInterface/main/Utility/Holidays.luau"))("NewYear")
```

New Year only works January 1 to 6. On other days your players get the normal look for that day, even if you pick it.

New Year has mail too. It opens over the menu once a day after it loads, so players who skip the key screen get it as well.

After the mail, Nate opens Settings, makes the New Year and Hanukkah themes show up, then jumps on the Settings button and the lights come back on in New Year. New Year is only there January 1 to 6, then players get back the theme they had before. Hanukkah comes out on January 1 2027 and stays. When a theme isn't out, it doesn't show and `SetTheme` ignores it. The trick happens once a year, so if a player picks another theme it stays that way.

## Notifications

```lua
Window:CreateNotification({ Title?, Description?, Kind?, Duration?, CallbackText?, Callback?, Accent? })
```

`Kind` is `"Info"`, `"Success"` or `"Error"`. Stays 5 seconds by default, 5 at once. `Accent` is a ColorSequence.

## Keybinds

Toggles and buttons only, through `AttachKeybind`. The key can be a KeyCode, a name like `"F"`, or `true` for an empty chip.

- The player's saved key wins over yours
- One key does one thing, giving it to another row takes it from the first
- Backspace, Delete or Enter clears it, Escape cancels
- Toggles get a bell, it sends a notification when they turn on or off

## Saving

In `Native/Interface`:

- `settings.json`: looks and the Settings page, always saves
- `state.json`: rows, keybinds and bells
- `autoexecute-<GameId>.luau`: what runs after a server hop, never sent to live sync

`BindState` needs `GetState(name, key)` and `SetState(name, key, value)`. `Flush` is optional, `SaveConfig` calls it.

`OnSettingsReset` runs before the rows change, so save your own config with `task.defer`.

## Themes

```lua
local Theme = Library.Theme

Theme.SetTheme(name)               -- Native, New Year, Hanukkah, Ocean, White, Sakura, Forest, Dark, Midnight, Graphite, Volt
Theme.SetAccent(name)              -- Match, Rose, Pink, Blue, Violet, Green, Amber
Theme.SetCustomAccent(color)
Theme.SetPrimary(name)             -- Slate, Rose, Blue, Violet, Green, Amber
Theme.SetScale(scale)              -- 0.25 to 1.5
Theme.SetFullMax(enabled)          -- full screen layout, IsFullMax() reads it
Theme.SetNoticeCorner(name)        -- TopLeft, TopRight, BottomLeft, BottomRight
Theme.SetWatermark(enabled, corner?)      -- same corners, and Center
Theme.SetWatermarkParts({ Name = true, FPS = true, Ping = true, Time = true })
Theme.SetTransparency(percent, save?)     -- false doesn't save
Theme.ListenTransparency(callback)        -- returns a disconnect function

Theme.GetPalette()
Theme.GetAccent()
Theme.Ink(color)                   -- wrap white text and icons in this, or they vanish on White
Theme.OnAccent(color)              -- readable on top of the accent
Theme.Listen(callback)             -- runs when the colors change
```

`Section` in the palette is almost see-through, use `Popover` for solid cards.

`SetBlur`, `GetBlur` and `SetOpacity` are old names and still work.

## Music

On by default, `Music = false` removes it. Songs and `.lrc` files go in `Native/Interface/Music`.

YouTube and Spotify links use the library's Apify token. Pass `MusicToken` for your own, or `MusicServer` for the address of your `Utility/MusicServer.py`.
