# Native Interface

The UI library for Native. It's all in `init.luau`.

```lua
local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/Hosvile/NativeInterface/main/init.luau"))()

local Window = Library.new():CreateWindow({ BrandText = "Native", Parent = game:GetService("CoreGui") })
local Tab = Window:CreateTab({ Text = "Main", IsSelected = true })
local Page = Tab:CreateSection():CreateSectionOption({ Text = "Player", IsSelected = true })
local Card = Page:CreateLabel({ Header = "Movement" })

Card:CreateToggle({
	Text = "Fast walk",
	StateKey = "FastWalk",
	Callback = function(on)
		print(on)
	end,
})
```

Fields and methods are in [DOCS.md](DOCS.md), changes in [CHANGELOG.md](CHANGELOG.md). `test.luau` has an example of almost everything.

## Good to know

- Pass `Parent`, or the menu goes in PlayerGui
- Rows go in a Label, not a Section
- Give rows a `StateKey`. Without one they save under `Text`, and same names share a save
- Auto save is off until the player turns it on
- Any `LockReason` locks the row
- Prices go in `Suffixes`, not in the option name
- Don't change a picker item's `Id`, saved picks use it
- X only hides the window, use `OnCloseClick` to change that
- `AutoExecute` needs `queue_on_teleport`, and only covers teleports

Changed something? Update the docs and changelog in the same PR please.
