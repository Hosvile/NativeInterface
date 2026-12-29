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

Changed something? Update the docs and changelog in the same PR please.
