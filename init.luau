if not LPH_OBFUSCATED then
	if not LPH_JIT_MAX then
		LPH_JIT_MAX = function(Fn)
			return Fn
		end
	end
end

return LPH_JIT_MAX(function()
	--[=[
		NATIVE INTERFACE LIBRARY - @interface/init.luau
		================================================================

		POLICY
		------
		Update this block in the same PR as any UI behavior change. Explain every
		field, callback argument, and method as if onboarding a new employee.
		Ctrl+F: INDEX | RECIPE | METHOD | CONFIG

		Documentation should always be updated upon changes and should include every
		detail and mode and usage, as if explaining to a new employee.

		Also update: INDEX, METHOD, CONFIG, RECIPE, FAQ, CHANGELOG (below).

		This file has no requires. Chrome icons and the appearance save are in this file.
		Theme (palette, accents, settings panel) is defined in this file.
		Library.Theme is that same table for other modules.
		Appearance (theme, accent, opacity, primary, scale, Auto Save) saves to
		Native/Interface/settings.json.
		Library.BindState(store) is optional. Call it before CreateWindow only when
		a host store should also receive keybind and dropdown writes. The store
		needs GetState(name, key) and SetState(name, key, value).
		Auto Save is built into this file. It writes control values to
		Native/Interface/state.json. The menu look still uses settings.json.
		A control is stored under StateKey, then Flag, then Text.
		Read it back with control:Get() or Library.GetState(id).
		Library.SetAutoSave(false) keeps later edits until Library.SaveConfig()
		or the Settings Save button. Auto Save starts off. Library.IsAutoSaveEnabled() reads the switch.

		INDEX (Ctrl+F keyword)
		----------------------
		Destroy CleanUp SetLocked UpdateLockState SetAutoSave SaveConfig OnSettingsReset Maximize Minimize SetFullMax Updated
		AddAction RemoveAction UpdateState UpdateAllState UpdateInput
		UpdateToggleState UpdateDropdownPanelHeight UpdateOptions UpdateLayoutOrder SetSuffix
		ApplyActionRowTitleLabel ActionRowTitleSize
		UpdateAllSegments SelectMode SearchHideSuggestions SearchNavigateTo
		AttachKeybind KeybindInputAvailable
		add button toggle slider input colorpicker dropdown minidropdown mode tab section label keybind lock
		SAMPLE CreateButton CreateToggle Lock Keybind expected result
		CreateWindow CreateTab CreateSection CreateSectionOption CreateLabel
		CreateButton CreateToggle CreateSlider CreateInput CreateReadout CreateColorPicker CreateDropdown
		CreateDropdownOption CreateMiniDropdown CreateMode CreateNotification CreateSeparator CreateParagraph
		SetText SetState SetValue SetSelected SetVisible SetHeader SetDescription
		OnWindowVisibilityChanged OnSettingsClick

		TREE (Lua objects - PascalCase types, Create* methods)
		----------------------------------------------------
		Library
		  Library.new()                          → Library.Windows[]

		  Window = Library:CreateWindow(...)
		    Window.Tabs[]                        sidebar entries
		    Window.Notifications[]               toast slots (see TOAST below)

		    Tab = Window:CreateTab(...)
		      Tab.Sections[]

		      Section = Tab:CreateSection(...)
		        Section.SectionOptions[]         page sub-tabs (Fishing | Zone …)
		        (Section has no methods - container only)

		        SectionOption = Section:CreateSectionOption(...)
		          SectionOption.Labels[]

		          Label = SectionOption:CreateLabel({ Header = "Fishing" })
		            Label.Actions[]              ← Lua list of control objects (starts empty)
		            UI: one ActionLabel row      (group title + divider)

		            Toggle  = Label:CreateToggle(...)   → table.insert(Label.Actions, Toggle)
		            Button  = Label:CreateButton(...)
		            Slider  = Label:CreateSlider(...)
		            Input   = Label:CreateInput(...)
		            Readout = Label:CreateReadout(...)
		            ColorPicker = Label:CreateColorPicker(...)
		            Dropdown = Label:CreateDropdown(...)
		              Option = Dropdown:CreateDropdownOption(...)
		            MiniDropdown = Label:CreateMiniDropdown(...)
		            Mode    = Label:CreateMode(...)

		    Notification = Window:CreateNotification(...)  → Window.Notifications[] (toast)

		WHY Label vs Actions (common confusion)
		---------------------------------------
		CreateLabel does NOT turn into “Actions". It creates a Label group:
		  • SectionOption.Labels[] gains one Label object.
		  • Label.Actions[] is an empty array ready for rows you add next.
		  • On screen: ActionLabel (header text) is parented under the section’s
		    ScrollingFrame Actions Frame (shared column for all rows on that page).

		Each Label:CreateToggle (etc.) does two things:
		  1. Appends a Toggle object to Label.Actions[] (for Destroy / bookkeeping).
		  2. Parents a new ActionToggle row into the same section Actions Frame
		     (sibling rows under the group header).

		Domain code never calls Create* on Section - it passes Label into
		Interfaces { Self = Label, Index = "CreateToggle", ... } so every row
		in that file shares one group header.

		TOAST (CreateNotification)
		--------------------------
		Compact toast on the top-right Notifications layer, separate from the page scroll.
		Window:CreateNotification({ Title, Description, CallbackText, Callback, Duration })
		  → builds one Notification object; auto Window:Destroy() on that node after
		    Duration seconds (default 5) or when the user clicks the optional action button.
		CallbackText is shown only when Callback is a function.
		Not part of Tab/Section/Label tree - parallel to main menu content.

		Every node: config, References, Signals[], Threads[], ParentObject.
		Any node:Destroy() → Library.Destroy (see METHOD Destroy).

		OBJECT STATE (all nodes)
		------------------------
		Signals[]   RBXScriptConnections; cleared on Destroy
		Threads[]   task.delay tokens; cancelled on Destroy when applicable
		References  cloned Instances for this node; all Destroy() on teardown
		config      table passed to Create*; mutated at runtime for Lock/State/Value

		================================================================
		METHOD Destroy - Library (callable on ANY node)
		================================================================
		Call: node:Destroy()

		Steps:
		  1. node:CleanUp() if CleanUp exists
		  2. Recurse first child list: Actions | Labels | SectionOptions |
		     Sections | Tabs | Windows - each child CleanUp() then Destroy()
		  3. Destroy every Instance in node.References
		  4. Disconnect every entry in node.Signals
		  5. task.cancel threads in node.Threads (when coroutine status allows)
		  6. table.clear References, Signals, Threads

		Notifications call Destroy after Duration or action button click.

		================================================================
		METHOD CleanUp - runs before Destroy (by type)
		================================================================
		Window:
		  SearchTeardown flag; SearchHideSuggestions; disconnect suggest-row
		  signals; destroy SearchSuggestions frame; restore original Minimize.

		Button / Toggle / Slider / Input / Dropdown / DropdownOption / Mode:
		  label:RemoveAction(row Gui); may chain keybind CleanUp.

		Keybind (wrapped onto toggle/button):
		  KeybindUnregisterBinding(id); then previous CleanUp.

		================================================================
		METHOD SetLocked(locked, reason?) - locked actions only
		================================================================
		action:SetLocked(true | false, reasonString?)
		Sets config.Locked; optional config.LockReason; calls UpdateLockState().
		On: Toggle, Button, Slider, Input, Dropdown, CreateMode.

		================================================================
		METHOD UpdateLockState() - locked actions only
		================================================================
		action:UpdateLockState()
		Applies Interactable on row controls; shows/hides ActionLockOverlay;
		updates badge text from LockReason (default "Locked").

		================================================================
		LIBRARY STATIC
		================================================================

		METHOD Library.new()
		  Returns { Windows = {} }.

		METHOD Library.KeybindInputAvailable() → boolean
		  UserInputService.KeyboardEnabled or GamepadEnabled.
		  If false, AttachKeybind returns immediately (no chip, no hotkeys).

		METHOD Library.SetAutoSave(enabled)
		  enabled: true writes control values as they change. false keeps later
		  edits until Save. The switch is stored in settings.json.

		METHOD control:Get()
		  Live value of that row. Toggle boolean, slider number, input string,
		  color Color3, dropdown and mode the selected name (or a name-to-boolean
		  map when MultiSelect is on).

		METHOD Library.GetState(id)
		  Last stored value for that id. Same id as control:Get uses.

		METHOD Library.IsAutoSaveEnabled() → boolean
		  True when controls write on change. Missing save key means false.

		METHOD Library.SaveConfig()
		  Writes state.json now, even when Auto Save is off.
		  Also flushes a store from BindState when that store has Flush.

		METHOD Library.OnSettingsReset(callback) → disconnect
		  Settings > Reset script puts every feature control back to its Default,
		  writes state.json even when Auto Save is off, then calls each listener.
		  Listeners run before the controls change, so a host can drop held saves.
		  The host should flush its own config on a defer, after those callbacks.

		METHOD Library.AttachKeybind(id, index, object, keybindOption)
		  index: "CreateToggle" | "CreateButton"
		  keybindOption: nil/false skip; Enum.KeyCode|string default key; true = empty chip
		  States bucket "Keybinds"[id]; wraps UpdateLockState + CleanUp on object
		  CreateToggle also gets a bell left of the chip. States["Notifies"][id].
		  Bell on: turning that toggle on or off sends a toast ("Enabled" or "Disabled").

		METHOD Library.Destroy - same as METHOD Destroy (on library root or subtree)

		CREATE (return object; see CONFIG for tables):
		  CreateWindow, CreateTab, CreateSection, CreateSectionOption, CreateLabel,
		  CreateButton, CreateToggle, CreateSlider, CreateInput, CreateReadout, CreateColorPicker, CreateDropdown,
		  CreateDropdownOption, CreateMiniDropdown, CreateMode, CreateNotification

		================================================================
		WINDOW (CreateWindow return)
		================================================================

		METHOD Window:Maximize() - CanvasGroup.Visible = true
		METHOD Window:Minimize() - SearchHideSuggestions; CanvasGroup.Visible = false
		METHOD Window:Updated() - floating chip tween; toggle Maximize/Minimize
		METHOD Theme.SetFullMax(enabled, root?) - full-screen layout. Tabs move to a top row
		  at 160 by 42, search stays on that row, sections use up to three columns, and the
		  player name sits on the right. false restores the sidebar window. Saved as FullMax
		  in settings.json.
		  Same control from Settings > Layout, or the Full / Window button on the footer.
		METHOD Theme.IsFullMax() → boolean

		METHOD Window:SearchHideSuggestions()
		METHOD Window:SearchRenderSuggestions(Entries) - internal UI
		METHOD Window:SearchCollectSuggestions(Query) → Entries - internal search
		METHOD Window:SearchNavigateTo(Entry) - pick Tab/SectionOption; scroll to target

		METHOD Window:CleanUp() - search overlay teardown (see METHOD CleanUp)

		Fields: Tabs[], Notifications[], SearchSuggestPanel, SearchFilteredInstances

		CONFIG CreateWindow: Parent?, BrandText?, VersionText?, OnSettingsClick? / SettingsCallback?
		METHOD Library.OnWindowVisibilityChanged - local signal; :Fire(window, visible) from Maximize/Minimize
		METHOD Window:SetVisible(bool) - Maximize or Minimize wrapper
		METHOD search keyboard - Up/Down highlight, Enter navigate, Escape dismiss suggest panel

		Nav search: overlay on ScreenGui under search box; PreRender reposition;
		outside click / minimize / Destroy dismisses.

		================================================================
		TAB (CreateTab return)
		================================================================

		METHOD Tab:UpdateState() - sidebar style; Section visibility
		METHOD Tab:UpdateAllState(IsSelected) - set other Tabs' IsSelected; UpdateState

		CONFIG: Text, Asset? (rbxassetid from @modules/menu-icons), IsSelected?, LayoutOrder?
		Children: Sections[]

		================================================================
		SECTION (CreateSection return)
		================================================================
		No methods. Children: SectionOptions[]

		================================================================
		SECTION OPTION (CreateSectionOption return)
		================================================================

		METHOD sectionOption:UpdateState() - sub-tab chip; label visibility
		METHOD sectionOption:UpdateAllState(isSelected) - exclusive with siblings

		CONFIG: Text, IsSelected?
		Children: Labels[]

		================================================================
		LABEL (CreateLabel return)
		================================================================

		METHOD label:UpdateState() - resize Actions column for group height
		METHOD label:AddAction(instance) - track row for layout
		METHOD label:RemoveAction(instance) - untrack (CleanUp)

		CONFIG: Header?, Description?, LayoutOrder?
		Children: Actions[] (control objects)

		================================================================
		BUTTON (CreateButton return)
		================================================================

		METHOD button:Updated() - press animation
		METHOD button:CleanUp()
		METHOD button:SetLocked / UpdateLockState - if lock attached
		Optional keybind chip (AttachKeybind)

		CONFIG: Text, Callback()?, LayoutOrder?, Locked?, LockReason?

		================================================================
		TOGGLE (CreateToggle return)
		================================================================

		METHOD toggle:UpdateState() - switch UI from config.State; respects Locked
		METHOD toggle:CleanUp()
		METHOD toggle:SetLocked / UpdateLockState

		CONFIG: Text, State?, Default?, Callback(state)?, LayoutOrder?, Locked?, LockReason?
		Build: if Locked and State true → forced false + deferred Callback(false)

		================================================================
		SLIDER (CreateSlider return)
		================================================================

		METHOD slider:UpdateState() - track + numeric chip
		METHOD slider:CleanUp()
		METHOD slider:SetLocked / UpdateLockState

		CONFIG: Text, Min?, Max?, Increment?, Value?, Default?,
		        Callback(isDragging, value)?, LayoutOrder?, Locked?, LockReason?

		================================================================
		INPUT (CreateInput return)
		================================================================

		METHOD input:UpdateInput(value) - sync TextBox
		METHOD input:CleanUp()
		METHOD input:SetLocked / UpdateLockState

		CONFIG: Text, Value?, Callback?, Locked?, LockReason?, LayoutOrder?
		Locked turns the box off. A live status line uses CreateReadout instead.

		================================================================
		READOUT (CreateReadout return)
		================================================================

		METHOD readout:UpdateInput(value) - replace the status line
		METHOD readout:SetText(text) - replace the title
		METHOD readout:Get()
		METHOD readout:CleanUp()

		CONFIG: Text, Value?, Description?, LayoutOrder?
		Title on the left, wrapping status on the right. Not a text box.
		The row grows with the status. Nothing to click or edit.

		================================================================
		COLOR PICKER (CreateColorPicker return)
		================================================================

		METHOD colorPicker:UpdateState() - swatch, hex chip, popover if open
		METHOD colorPicker:SetValue(color, fireCallback?) - Color3 or {R,G,B}
		METHOD colorPicker:SetText(text)
		METHOD colorPicker:CleanUp() - closes shared window popover
		METHOD colorPicker:OpenPopover() / ClosePopover(commit?)

		CONFIG: Text, Value?, Default?, Callback(color, fromUser?)?
		        Locked?, LockReason?, LayoutOrder?
		States persist as { R, G, B } JSON. Shared floating popover per Window
		(SV square + hue strip + RGB fields). Callback on drag release.

		================================================================
		DROPDOWN (CreateDropdown return)
		================================================================

		METHOD dropdown:UpdateToggleState() - header + open state
		METHOD dropdown:UpdateDropdownPanelHeight()
		METHOD dropdown:UpdateOptions(newOptions, replace?, suffixes?) - add/remove rows.
		  Row instances are created 5 per frame the first time the dropdown is shown.
		METHOD dropdown:UpdateAllState(state) - bulk option State
		METHOD dropdown:CleanUp()
		METHOD dropdown:CreateDropdownOption(config) - alias Library.CreateDropdownOption
		METHOD dropdown:SetSelected(optionName, fireCallback?) - checks that key
		METHOD dropdown:SetLocked / UpdateLockState

		CONFIG: Text, Options?, Suffixes?, State?, Callback(optionName, state, all)?,
		        MultiSelect?, FitDropdownHeight?, MaxDropdownHeight?,
		        Locked?, LockReason?, LayoutOrder?, StateKey?

		Options is { [optionName] = boolean } only. optionName is the data name.
		It is the callback's first argument, the ConfigOptions key, the search
		identity, and the value stored as SelectedOption. Do not put prices,
		counts, or other display text in that key.

		Suffixes is { [optionName] = "C$ 400,000" }. Pass it on CreateDropdown
		with Options. The first row build paints both. No follow-up UpdateOptions.
		Non-strings and "" are skipped. Suffixes are not written into Options,
		ConfigOptions, Callback, or the state store.

		A fresh Options table passed through the interface registry is kept.
		Saved trues are copied onto matching keys. Options = States[key] still
		means "use the saved map", which is what lists filled later still do.

		UpdateOptions(newOptions, replace?, suffixes?) is only for a list that
		changes after the control exists.
		  newOptions  { [optionName] = boolean }. Non-booleans are removed.
		  replace     true destroys rows whose keys are absent from newOptions.
		  suffixes    same display map as config.Suffixes. nil leaves current
		              suffixes alone. A table with replace=true replaces the map.

		Search matches the option name and, when present, the suffix text.
		A suffix match does not change which key is toggled or saved.

		Single-select load still reapplies StateKey "SelectedOption" when that
		key exists in Options. The suffix is not part of that restore.

		================================================================
		DROPDOWN OPTION (CreateDropdownOption return)
		================================================================

		METHOD option:UpdateLayoutOrder()
		METHOD option:UpdateState() - reads and writes ConfigOptions[config.Text]
		METHOD option:SetSuffix(suffix?) - paint or clear the label beside the name
		METHOD option:CleanUp()

		CONFIG: Text, State, LayoutOrder?, Callback?, Suffix?
		        Text is the option key (same rules as Options keys above).
		        Suffix is the label beside the option name. nil or "" hides it
		        and restores the name label width. A non-empty string sits just
		        after the name. A long name or suffix truncates so both stay
		        on the row, clear of the scrollbar and Unselect All.
		        SetSuffix is what UpdateOptions calls for rows that already exist.
		        Rows built later read the same suffix from the dropdown map.

		Click callback is Callback(config.Text, state, allOptions).
		config.Text stays the data name when a suffix is visible.

		================================================================
		MINI DROPDOWN (CreateMiniDropdown return)
		================================================================

		Action row. Text is the name on the left. The chip on the right shows
		only the current choice. One selected name, or the selected names joined
		when that still fits, or "N selected", or "None". Click opens the list
		under that chip. The list is drawn on the window overlay, aligned to the
		chip, and kept on screen, so the section cannot crop it. The list is
		parented to the window like search suggestions: solid Navigation and
		SectionStroke. The menu header is the dropdown name. The open chip
		uses an accent stroke. Chosen rows use the accent fill. Theme, accent,
		and primary repaint them.
		One menu is open at a time. A click outside closes it. Single-select
		closes after a choice. MultiSelect toggles that key and stays open.

		METHOD mini:OpenMenu() / CloseMenu()
		METHOD mini:SetSelected(optionName, fireCallback?) - checks that key.
		  Single-select clears the others. MultiSelect leaves the others on.
		METHOD mini:UpdateOptions(newOptions, replace?, suffixes?) - same rules
		  as CreateDropdown. Order is kept for keys that remain.
		METHOD mini:SetText(text) - the left-side name
		METHOD mini:SetLocked / UpdateLockState
		METHOD mini:CleanUp()

		CONFIG: Text?, Options?, Order?, Suffixes?, MultiSelect?,
		        Callback(optionName, enabled, all)?, StateKey?, MaxDropdownHeight?,
		        Locked?, LockReason?, LayoutOrder?

		Options is { [optionName] = boolean }. The key is the saved name.
		Order is { "Remote", "Keypress" }. Listed keys come first. Any other
		Options keys follow, sorted. Omit Order and the rows sort by name.

		Suffixes is { [optionName] = "C$ 1,250" }. It is painted beside the name
		in the list only. The chip stays the option name. Blank and non-strings
		are skipped. Suffixes are not saved.

		StateKey, single-select: "SelectedOption" is the one name.
		StateKey, MultiSelect: "SelectedOptions" is the list of names that are on,
		in Order. An empty list means none. Missing means keep Options as passed.

		Callback(optionName, enabled, allOptions). Single-select passes enabled true.

		================================================================
		MODE (CreateMode return)
		================================================================

		METHOD mode:SelectMode(modeName) - one hot segment; Callback; skips if Locked
		METHOD mode:UpdateAllSegments() - segment visuals
		METHOD mode:CleanUp()
		METHOD mode:SetLocked / UpdateLockState

		CONFIG: Text, Options?, Default?, Modes?, Callback(mode, fromUser, opts)?,
		        Locked?, LockReason?, LayoutOrder?

		================================================================
		NOTIFICATION (CreateNotification return)
		================================================================

		METHOD notification:Updated() - button hover reset
		Auto Destroy after Duration (default 5s) or action click (Callback then Destroy)

		CONFIG: Title?, Description?, CallbackText?, Callback?, Duration?, Kind?, Accent?

		================================================================
		CONFIG quick reference (Create* tables)
		================================================================
		See sections above for each type. Shared: Locked, LockReason, LayoutOrder.
		LockReason non-empty ⇒ Locked true at build (ApplyActionLock).
		Dropdown Options values are booleans. Row decorations go in Suffixes on
		the same CreateDropdown config, never in the option key.

		================================================================
		LOCK (internal AttachActionLock - domain uses config only)
		================================================================
		Overlay on row; blocks mouse/touch; Interactable false on controls.
		Toggle locked+on at create ⇒ turned off.

		================================================================
		KEYBINDS
		================================================================
		Domain: Keybind on Interfaces table → AttachKeybind after Create*.
		Storage: States["Keybinds"]. Chip listen/bind/clear/cancel; duplicate keys evicted.
		Notify bell (CreateToggle only): left of the chip. States["Notifies"][id].
		  Bell on, then the toggle turns on -> toast titled with the row text, description "Enabled".
		Hotkeys: InputBegan when KeyCode valid; skipped if other TextBox focused.

		================================================================
		INTERFACES REGISTRY (@base/interfaces.luau)
		================================================================
		Interfaces[stateKey] = { Self=label, Index="CreateToggle", ... Keybind=... }
		Strips Self, Index, Keybind; ApplyDefaults; label[Index](label, config);
		AttachKeybind for CreateToggle | CreateButton.

		Placeholders: {{<STATE>}} {{<FEATURE>}} {{<TAB>}} {{<SECTION>}} (build codegen)

		================================================================
		RECIPE: Add a new button
		================================================================
		1. domains/.../feature.luau
		2. Interfaces[StateName] = { Self=label, Index="CreateButton", Text=..., Callback=fn }
		3. require(...) from section init after CreateLabel
		4. Optional Keybind, LockReason

		================================================================
		RECIPE: Add a new toggle + automation
		================================================================
		Interfaces[...] Index="CreateToggle", State, Default, Callback → States[key]
		States:ListenToStateChange(key, "Value", function(_,_,v) Start/Stop end)()

		================================================================
		RECIPE: Slider / input / dropdown / mode
		================================================================
		Copy sibling under domains/.../fishing/; set Index + CONFIG fields.
		Dropdown keys stay the real names. Put the price on that same config:
		  Suffixes = { ["Wicked Fang Rod"] = "C$ 400,000" }
		CreateDropdown paints the name and the price in the first row build.
		Buy and SelectedOption still use the key. Market rods, spears, totems,
		gears, baits, and crates pass GetPurchasable*Names() this way.
		The price table is not saved. Use UpdateOptions only if the list changes
		after the control already exists.

		================================================================
		RECIPE: New tab + section option + label
		================================================================
		tabs/.../init.luau CreateTab → bundle CreateSection → CreateSectionOption →
		CreateLabel → require features.

		================================================================
		RECIPE: Runtime unlock
		================================================================
		toggle:SetLocked(false)  - object from Create* or RuntimeState.Interfaces[key]

		================================================================
		RECIPE: Imperative UI (no registry)
		================================================================
		local L = require("@interface")
		local lib = L.new()
		local w = lib:CreateWindow({ BrandText = "Native" })
		local t = w:CreateTab({ Text = "A", IsSelected = true, Asset = "rbxassetid://..." })
		local s = t:CreateSection()
		local o = s:CreateSectionOption({ Text = "Page", IsSelected = true })
		local l = o:CreateLabel({ Header = "Group" })
		local tg = l:CreateToggle({ Text = "X", Default = false, Callback = function() end })
		L.AttachKeybind("MyKey", "CreateToggle", tg, Enum.KeyCode.P)

		================================================================
		SAMPLES - full files & expected behavior (Lock / Keybind / states)
		================================================================
		Ctrl+F: SAMPLE CreateButton | SAMPLE Lock matrix | SAMPLE Keybind matrix

		--- SAMPLE: CreateButton (domain / Interfaces registry) ---

		-- domains/.../my-button.luau
		local Base = require("@base")
		local Interfaces = Base.Interfaces

		return function(_Window, _Tab, _Section, _SectionOption, Label, _Context)
			Interfaces.MyActionKey = {
				Self = Label,
				Index = "CreateButton",
				Text = "Run Once",
				Callback = function()
					print("button fired")
				end,
			}
		end

		Expected:
		  • Row appears under Label group header in section Actions column.
		  • Click row → Button:Updated() animation → Callback runs (task.spawn).
		  • No States entry unless you write one inside Callback.
		  • Return value stored in RuntimeState.Interfaces.MyActionKey (Button object).

		--- SAMPLE: CreateButton + LockReason (premium gate) ---

		Interfaces.PremiumAction = {
			Self = Label,
			Index = "CreateButton",
			Text = "Auto Cast",
			LockReason = "Need premium",
			Callback = function()
				print("should not run while locked")
			end,
		}

		Expected:
		  • config.Locked = true (non-empty LockReason).
		  • Veil + badge "Need premium" on row; clicks blocked.
		  • Callback never runs from UI until SetLocked(false) or LockReason cleared + UpdateLockState.
		  • Keybind chip (if any) Interactable = false while locked.

		--- SAMPLE: CreateButton + Keybind ---

		Interfaces.MyActionKey = {
			Self = Label,
			Index = "CreateButton",
			Text = "Run Once",
			Keybind = Enum.KeyCode.G,
			Callback = function()
				print("from click or hotkey")
			end,
		}

		Expected (when Library.KeybindInputAvailable() == true):
		  • Keybind chip left of row control; default label "G" if user never rebound.
		  • Press G (or gamepad KeyCode) → same as click → Callback runs (if not Locked).
		  • Click chip → "..." listen mode → press key → saved to States["Keybinds"].MyActionKey.
		  • Backspace/Delete/Enter while listening → clear bind (chip "-"); Escape cancels listen.
		  • Two rows same key → older binding cleared (States false + chip reset).

		Expected (when KeybindInputAvailable() == false - touch-only):
		  • AttachKeybind no-op: no chip, no hotkey registration; click/touch row still works if unlocked.

		--- SAMPLE: CreateButton imperative + AttachKeybind ---

		local Library = require("@interface")
		local Label = ... -- from CreateLabel
		local Button = Label:CreateButton({
			Text = "Teleport",
			Callback = function() end,
			LockReason = "",
		})
		Library.AttachKeybind("TeleportBtn", "CreateButton", Button, Enum.KeyCode.T)

		Expected: same as registry path; id must match States Keybinds key you choose.

		--- SAMPLE: CreateToggle (domain) + States + controller ---

		local Base = require("@base")
		local States = require("@states")
		local MyController = require("@controllers/my-controller")
		local Interfaces = Base.Interfaces

		return function(_Window, _Tab, _Section, _SectionOption, Label, _Context)
			local StateName = "MyFeatureEnabled"

			Interfaces[StateName] = {
				Self = Label,
				Index = "CreateToggle",
				Text = "Auto Farm",
				State = States[StateName],
				Default = false,
				Callback = function(State)
					States[StateName] = State
				end,
			}

			States:ListenToStateChange(StateName, "Value", function(_, _, Value)
				if Value then
					MyController:Start()
				else
					MyController:Stop()
				end
			end)()
		end

		Expected:
		  • Switch reflects States[StateName]; click toggles → Callback → State persisted.
		  • ListenToStateChange drives Start/Stop (UI alone does not start feature without this).
		  • If LockReason set while State was true at build → forced off + deferred Callback(false).

		--- SAMPLE: CreateToggle + Keybind + Lock combined ---

		Interfaces[StateName] = {
			Self = Label,
			Index = "CreateToggle",
			Text = "Auto Cast",
			State = States[StateName],
			Default = false,
			Keybind = Enum.KeyCode.P,
			LockReason = "Need premium",
			Callback = function(State)
				States[StateName] = State
			end,
		}

		Expected:
		  • Row locked on load; switch off; overlay visible; hotkey does not fire Toggle Fire.
		  • After Toggle:SetLocked(false) on returned Toggle object → normal toggle + key P work.

		--- SAMPLE: CreateSlider ---

		Interfaces.MyDelay = {
			Self = Label,
			Index = "CreateSlider",
			Text = "Break Streak",
			Value = States.MyDelay,
			Default = 250,
			Min = 0,
			Max = 10000,
			Increment = 1,
			Callback = function(IsDragging, Value)
				if IsDragging then
					return
				end
				States.MyDelay = Value
			end,
		}

		Expected:
		  • Drag track → Callback(true, value) each move (usually ignored).
		  • Release drag / edit chip → Callback(false, value) → commit to States.
		  • Locked → track + chip non-interactive; overlay on row.

		--- SAMPLE: CreateDropdown with a display suffix ---

		Interfaces[DropdownKey] = {
			Self = Label,
			Index = "CreateDropdown",
			Text = "Rod Dropdown",
			Options = { ["Wicked Fang Rod"] = false },
			Suffixes = { ["Wicked Fang Rod"] = "C$ 400,000" },
		}

		Expected:
		  • One create. The row is built once, with the price just after the name.
		  • Click, Callback, and SelectedOption receive "Wicked Fang Rod", not the price.
		  • Search for the name or for "400,000" can show the row. The saved key is still the name.
		  • Suffixes is not written to States.

		--- SAMPLE: CreateMode ---

		Interfaces.FishingMode = {
			Self = Label,
			Index = "CreateMode",
			Text = "Fishing Mode",
			Options = States.FishingMode,
			Default = { Instant = true, Legit = false },
			Modes = { "Instant", "Legit" },
		}

		Expected:
		  • Two segments; one highlighted; click segment → SelectMode → Options table updated.
		  • interface-defaults sets SelectedOption on state key when Callback nil.
		  • Locked → segments ignore clicks; overlay on row.

		--- SAMPLE: CreateNotification (toast) ---

		Window:CreateNotification({
			Title = "Rod missing",
			Description = "Equip a rod first.",
			CallbackText = "OK",
			Duration = 5,
			Callback = function()
				print("ack")
			end,
		})

		Expected:
		  • Card on Notifications layer (not in page scroll).
		  • After 5s → Notification:Destroy() (Library.Destroy on that node).
		  • Click OK → Callback → Destroy. Without Callback, no action button is shown.
		  • Multiple compact toasts stack in the top-right Notifications host (max 5). A new toast slides in from the top and the older ones move down.

		--- SAMPLE: Runtime SetLocked / UpdateLockState ---

		local Toggle = RuntimeState.Interfaces.MyFeatureEnabled  -- or return of CreateToggle
		Toggle:SetLocked(true, "Maintenance")
		-- UI: overlay on, switch disabled, keybind chip disabled
		Toggle:SetLocked(false)
		-- UI: overlay off, interactable restored

		--- LOCK matrix (config at create time) ---
		| LockReason     | Locked | Result                                              |
		| nil / ""       | false  | Normal row                                          |
		| nil / ""       | true   | Locked, badge text "Locked"                         |
		| "Need premium" | (auto) | Locked true, badge shows reason, inputs blocked     |

		--- KEYBIND matrix (CreateToggle / CreateButton only) ---
		| Keybind field        | KeybindInputAvailable | Result                          |
		| omitted / nil/false  | any                   | No chip, no hotkey              |
		| Enum.KeyCode.P       | true                  | Chip + default P, hotkey active |
		| Enum.KeyCode.P       | false                 | No chip (AttachKeybind skip)   |
		| true                 | true                  | Chip "-", user must bind        |
		| "P" (string)         | true                  | Same as Enum.KeyCode.P          |
		| user cleared bind    | true                  | States Keybinds[id]=false → "-" |
		| Saved "G" in States  | true                  | Chip shows G; overrides default |

		--- KEYBIND matrix (runtime listen) ---
		| User action while listening | Result                                    |
		| Press key / gamepad button  | Bind saved, chip updates, map rebuilt     |
		| Backspace / Delete / Enter  | Bind cleared (false in States)            |
		| Escape                      | Cancel listen, keep previous bind         |
		| Click chip again            | Exit listen without change                |

		================================================================
		FAQ
		================================================================
		Q: No keybind chip? → KeybindInputAvailable false, or no Keybind, or wrong Index.
		Q: Locked on load? → LockReason or Locked in config.
		Q: State saves but feature idle? → Add ListenToStateChange or run controller in Callback.
		Q: How to tear down menu? → Window:Destroy() or Library:Destroy(); ensure CleanUp runs.
		Q: Controls reset next join? → Auto Save is off, and Save was not pressed.
		Q: Reset script? → Settings puts every feature back to its default and writes both saves. Menu colors stay.
		  Library.SetAutoSave(false) is the same switch as Settings. Library.SaveConfig() writes state.json now.
		  A row keeps an explicit State or Value you passed in. Leave those nil, and set Default, when that row should come back from state.json.
		Q: Dropdown label shows a price but buy/save uses the wrong name?
		  → The price was put in the option key. Keep the key as the catalog name
		    and pass Suffixes on the same CreateDropdown config. SelectedOption
		    and Callback stay on the key.

		CHANGELOG (one line per UI change)
		----------------------------------
		2026-12-07 - Auto Save writes each control to Native/Interface/state.json. Read it with control:Get or Library.GetState. Off keeps later edits until Save. Menu theme still uses settings.json.
		2026-12-07 - Auto Save starts off. A saved AutoSave value in settings.json still wins. A new Auto Save notice replaces the previous one.
		2026-12-07 - CreateMiniDropdown list takes the click, so the control under the open list is not clicked too.
		2026-12-07 - CreateMiniDropdown list header uses the muted text color so it does not look like a choice.
		2026-12-07 - CreateMiniDropdown list scrollbar overlays the rows instead of shifting them.
		2026-12-07 - CreateMiniDropdown chosen rows and the open chip use the accent. The list header shows the dropdown name, and the list is parented to the window like search suggestions.
		2026-12-07 - CreateMiniDropdown: name on the left, current choice on the right. Control and Section colors follow theme, accent, primary, and opacity. MultiSelect writes SelectedOptions.
		2026-12-07 - CreateMiniDropdown: compact choice chip, list opens under it, accent on the selected row. Order, Suffixes, ShowValue, StateKey.
		2026-12-06 - Lock badge draws its padlock. The core MenuButtonLocked texture was not showing next to the reason.
		2026-12-06 - CreateDropdown Suffixes is painted with the first row build. Market catalogs pass Options and Suffixes together.
		2026-12-07 - Dropdown suffix sits beside the option name. It no longer pins to the far edge, so it stays off the scrollbar and Unselect All.
		2026-12-06 - Dropdown option Suffix is display-only. The option key stays the data name. UpdateOptions suffixes is only for a later list change.
		2026-11-06 - UpdateOptions reapplies the saved single-select choice so load does not leave SelectedOption unset.
		2026-10-13 - CreateNotification: compact top-right toast layout, optional callback action, no rotating accent.
		2026-09-29 - CreateNotification: CleanUp removes from Window.Notifications (fixes max-3 infinite loop).
		2026-09-29 - Section Options: horizontal OptionScroller + auto-width chips (many sub-tabs visible).
		2026-09-29 - CreateLabel group Frame_11 uses per-label group height (until next ActionLabel), not full Actions list.
		2026-10-07 - Section LayoutBaseSizes for multi section-option tabs; label group height from row bounds; dropdown panel order + relayout on fit height.
		2026-10-07 - CreateLabel description uses TextBounds auto height (no TextScaled); header grows with wrapped copy.
		2026-10-07 - Label header content padding (top/bottom/sides) and icon aligned to title+description block.
		2026-10-07 - CreateLabel group card height includes bottom padding; fit dropdown height accounts for canvas + multi-select footer.
		2026-10-07 - Action row titles (button/toggle/slider/input/dropdown/mode): ApplyActionRowTitleLabel, 14px semibold, TextScaled off, offset width reserve (no 0.625/0.375 label split).
		2026-10-07 - CreateLabel Frame_11 header-only (no group-span overflow); action row clip; stable Actions layout order; mode strip width reserve.
		2026-10-07 - Frame_11 clamped to header content (never LabelHeaderHeight gap fallback); layout order per section option; mode segments fixed height.
		2026-10-07 - CreateLabel Frame_11 spans label block (header + rows until next ActionLabel); ActionLabel list height stays header-only.
		2026-10-07 - ActionLabelGroupGap spacer between consecutive CreateLabel groups on the same section option.
		2026-10-07 - CreateLabel group card height uses max(absolute bbox, summed row fallback) so all owned rows stay inside Frame_11.
		2026-10-07 - CreateLabel group card height from label.Actions rows; ActionLabelGroupGap after previous label max LayoutOrder; gap on previous label.
		2026-10-07 - CreateLabel inter-label gap 15px; group card bottom inset 16px.
		2026-10-07 - CreateLabel group card bottom inset 20px; reserve Actions height on last label so SectionFrame does not clip card.
		2026-10-07 - Multi-label groups: card bottom inset in enlarged ActionLabelGroupGap; last label keeps full bottom inset + Actions reserve.
		2026-10-07 - CreateLabel Frame_11 capped at GroupGapFrame top; inter-label gap back to LabelGroupBetweenGap only.
		2026-10-07 - Actions height always includes last-group card bottom reserve; Frame_11 fills to gap top between labels.
		2026-10-07 - CreateLabel inter-label gap 8px; Frame_11 stops before pre-gap list padding.
		2026-11-06 - Section and button hovers lighten the live accent instead of the old red.
		2026-10-07 - CreateLabel ActionLabelGroupGap height 2px.
		2026-10-07 - Remove ActionLabelGroupGap list item; inter-label spacing = Actions UIListLayout padding (2px); GroupBoundaryLabel caps Frame_11.
		2026-10-07 - CreateLabel Frame_11 height from label.Actions only (no gap instances, no AbsolutePosition cap); HasFollowingLabel toggles bottom inset.
		2026-10-07 - RelayoutSectionOptionLabelOrders keeps each label block contiguous (header then rows) in Actions list order.
		2026-10-07 - CreateLabel inter-label ActionLabelGroupGap 6px; relayout inserts gap between label groups.
		2026-10-07 - CreateLabel inter-label ActionLabelGroupGap 4px.
		2026-10-07 - CreateLabel group card bottom inset 12px (last) / 4px (mid); matches LabelContentPadBottom.
		2026-10-07 - CreateLabel inter-label ActionLabelGroupGap 2px (LabelGroupBetweenGap).
		2026-10-07 - CreateLabel inter-label gutter 8px (0px spacer + list padding); mid card bottom 6px.
		2026-10-07 - Navigation search TextBox: TextScaled off, 14px type; placeholder contrast lifted above body muted gray.
		2026-10-07 - CreateLabel group title line metrics use 18px row height baseline with TextBounds wrap growth.
		2026-09-29 - CreateParagraph/Separator: align with label description (42px), auto height, visible rule + padding.
		2026-09-29 - Lifecycle Destroy order; keybind hot-plug registry; SetText/SetState APIs; search keyboard nav; CreateSeparator/Paragraph; toast Kind/max 3; settings gear callback; empty Label Description layout.
		2026-09-29 - METHOD catalog rewrite; keybind gating; search on ScreenGui.
		2026-09-29 - SAMPLE section: CreateButton/Toggle/Slider/Mode/Toast + Lock/Keybind matrices.
		2026-10-20 - CreateColorPicker: floating ScreenGui popover (SV + hue + RGB); States {R,G,B}.
		2026-10-22 - CreateDropdown header toggle is inset inside the field (clears the corner) and the value text centers on that row.
		2026-12-03 - Library owns its service connections and disconnects them on root Destroy and on the next interface load. Color and keybind-guard helpers are inlined.
		2026-12-03 - Identity icons (tabs, search, settings, section headers, notifications) come from @modules/menu-icons. Brand and the minimized chip stay the Native leaf. Control glyphs unchanged.
		2026-12-05 - Single file, no requires. Chrome icons are inlined. Appearance saves to Native/Interface/settings.json. Host calls Library.BindState(store) for keybinds and dropdown choices.
		2026-12-07 - Keybound toggles: bell left of the key chip. On sends a toast when that feature is enabled. Saved in States["Notifies"].
		2026-12-07 - Keybind set no longer blocks the new key for 0.35s. Losing textbox focus no longer cancels the listen, and the pressed key is applied immediately.
		2026-12-07 - Keybind input no longer reads InputObject.Target.
		2026-12-07 - Window footer: version pill, ping, live sync, hover tip, minimize key.
		2026-12-07 - Toasts are compact cards: kind color bar, icon tile, title, one description line, close.
		2026-12-09 - Toasts are compact cards in the menu colors, about 15% larger. A new toast slides in after the stack lifts, then the older ones move down. Five stay on screen. Errors stay red and saves stay green.
		2026-12-09 - Settings has a notice corner. Notices stack out from the corner you pick.
		2026-12-10 - Settings cards sit in two columns and use the same section color and outline as the menu.
		2026-12-11 - The menu stays at its design size and scales down when the screen is too small, including landscape phones.
		2026-12-12 - The window's real size is the scaled size, and it stays inside the safe area so a landscape phone does not clip it.
		2026-12-13 - Full max fills the safe area. Tabs sit on top at 160 by 42, search stays on that row, and sections use up to three columns. Window puts the sidebar back, including tab width. Saved as FullMax.
		2026-12-13 - Settings > Reset script puts every feature back to its default, writes state.json, and runs OnSettingsReset so the host can flush its own config. Menu colors stay.
		2026-12-14 - CreateInput value stays 14px. TextScaled is off, and a long value truncates at the end instead of shrinking.
		2026-12-14 - CreateReadout is a status line: title on the left, wrapping text on the right. It is not a text box.
		2026-12-14 - Caller text is rich text: brand, version, tabs, section names, label titles and descriptions, row titles, paragraphs, readouts, option names, suffixes, mode names, lock reasons, toasts, search hits, and hover tips. Typed boxes stay plain.
		2026-12-14 - CreateLabel title width uses the card width after the menu scale, so a long header fits instead of wrapping in a short box.
	]=]

	local RunService = game:GetService("RunService")
	local UserInputService = game:GetService("UserInputService")
	local TweenService = game:GetService("TweenService")
	local TextService = game:GetService("TextService")
	local Players = game:GetService("Players")

	local MenuIcons = {
		Brand = "rbxassetid://105446948869784",
		Search = "rbxassetid://72296609649861",
		Settings = "rbxassetid://106205298246017",
		Section = "rbxassetid://114499998778667",
		Notification = "rbxassetid://84691420588185",
		Restore = "rbxassetid://105446948869784",
	}

	local StateStore = nil

	local StateGet = function(state, key)
		if not StateStore then
			return nil
		end

		return StateStore:GetState(state, key)
	end

	local StateSet = function(state, key, value)
		if not StateStore then
			return
		end

		StateStore:SetState(state, key, value)
	end

	local HttpService = cloneref(game:GetService("HttpService"))
	local SaveRoot = "Native"

	local Save = {
		Ready = false,
		Dir = "",
		Values = {},
		LastSave = "",
		ResetListeners = {},
	}

	local SaveDirty = false
	local SaveQueued = false
	local SaveListeners = {}

	local SaveKeys = {
		Theme = true,
		Accent = true,
		Opacity = true,
		Primary = true,
		Scale = true,
		AccentR = true,
		AccentG = true,
		AccentB = true,
		AutoSave = true,
		NoticeCorner = true,
		FullMax = true,
	}

	local WriteSave = function()
		if Save.Dir == "" or not SaveDirty then
			return
		end

		SaveDirty = false

		local Ok, Encoded = pcall(function()
			return HttpService:JSONEncode(Save.Values)
		end)

		if not Ok or Save.LastSave == Encoded then
			return
		end

		Save.LastSave = Encoded
		pcall(writefile, Save.Dir .. "/settings.json", Encoded)
	end

	local QueueSave = function()
		SaveDirty = true

		if SaveQueued then
			return
		end

		SaveQueued = true

		task.defer(function()
			if not SaveDirty then
				SaveQueued = false
				return
			end

			SaveQueued = false
			WriteSave()
		end)
	end

	local NotifySave = function(key, value, previous)
		for index = 1, #SaveListeners do
			SaveListeners[index](key, value, previous)
		end
	end

	local ApplySaveRecord = function(record)
		if type(record) ~= "table" then
			return
		end

		for key, value in record do
			local ValueType = type(value)

			if SaveKeys[key] and (ValueType == "string" or ValueType == "number" or ValueType == "boolean") then
				Save.Values[key] = value
			end
		end
	end

	local StripLegacyAppearance = function()
		if type(StateStore) ~= "table" or type(StateStore.States) ~= "table" then
			return
		end

		if StateStore.States.InterfaceSettings == nil then
			return
		end

		local Previous = StateStore.States.InterfaceSettings
		StateStore.States.InterfaceSettings = nil

		local Ok, Encoded = pcall(function()
			return HttpService:JSONEncode(StateStore.States)
		end)

		if not Ok then
			StateStore.States.InterfaceSettings = Previous
			return
		end

		StateStore.LastSave = Encoded

		if type(StateStore.Dir) == "string" and StateStore.Dir ~= "" then
			pcall(writefile, StateStore.Dir .. "/config.json", Encoded)
		end
	end

	local LoadRecords
	local Remember
	local Recall
	local WriteRecords
	local ControlId
	local Notice
	local AutoSaveOn = false
	local NoticeWindow = nil
	local AutoSaveNotice = nil
	local RecordsRestored = false

	Save.Init = function(self)
		if self.Ready then
			return
		end

		self.Ready = true

		if type(isfile) ~= "function" or type(isfolder) ~= "function" or type(makefolder) ~= "function" or type(readfile) ~= "function" or type(writefile) ~= "function" then
			return
		end

		local Dir = SaveRoot .. "/Interface"
		self.Dir = Dir

		if not (isfile(SaveRoot) or isfolder(SaveRoot)) then
			makefolder(SaveRoot)
		end

		if not (isfile(Dir) or isfolder(Dir)) then
			makefolder(Dir)
		end

		LoadRecords()

		local Path = Dir .. "/settings.json"
		local HadFile = isfile(Path)
		local DecodedOk = false

		if HadFile then
			local Ok, Decoded = pcall(function()
				return HttpService:JSONDecode(readfile(Path))
			end)

			DecodedOk = Ok

			if Ok then
				ApplySaveRecord(Decoded)
			end
		end

		local Seeded = HadFile and DecodedOk and next(self.Values) ~= nil

		if not Seeded and type(StateStore) == "table" then
			if not StateStore.Initialized and type(StateStore.Init) == "function" then
				StateStore:Init()
			end

			local Legacy = StateStore.States and StateStore.States.InterfaceSettings
			ApplySaveRecord(Legacy)
		end

		StripLegacyAppearance()

		local EncodedOk, Encoded = pcall(function()
			return HttpService:JSONEncode(self.Values)
		end)

		if not EncodedOk then
			return
		end

		self.LastSave = Encoded

		if not Seeded then
			pcall(writefile, Path, Encoded)
		end
	end

	Save.Get = function(self, key)
		self:Init()

		return self.Values[key]
	end

	Save.Set = function(self, key, value)
		self:Init()

		if not SaveKeys[key] then
			return
		end

		local Previous = self.Values[key]

		if type(value) ~= "table" and Previous == value then
			return
		end

		self.Values[key] = value
		QueueSave()
		NotifySave(key, value, Previous)
	end

	Save.Export = function(self)
		self:Init()

		local Copy = {}

		for key, value in self.Values do
			if SaveKeys[key] then
				Copy[key] = value
			end
		end

		return Copy
	end

	Save.Listen = function(self, callback)
		SaveListeners[#SaveListeners + 1] = callback

		return function()
			for index = 1, #SaveListeners do
				if SaveListeners[index] == callback then
					table.remove(SaveListeners, index)
					return
				end
			end
		end
	end

	local AutoSaveLoaded = false
	local AutoSaveListeners = {}

	local LoadAutoSave = function()
		if AutoSaveLoaded then
			return
		end

		AutoSaveLoaded = true

		local Saved = Save:Get("AutoSave")

		if type(Saved) == "boolean" then
			AutoSaveOn = Saved
		end
	end

	local ApplyAutoSave = function(enabled)
		if not StateStore or type(StateStore.SetAutoSave) ~= "function" then
			return
		end

		StateStore:SetAutoSave(enabled)
	end

	local NotifyAutoSave = function(enabled)
		for index = 1, #AutoSaveListeners do
			AutoSaveListeners[index](enabled)
		end
	end

	local SetAutoSave = function(enabled)
		LoadAutoSave()

		local On = enabled == true

		if AutoSaveOn == On then
			ApplyAutoSave(On)
			return
		end

		AutoSaveOn = On
		Save:Set("AutoSave", On)
		ApplyAutoSave(On)
		NotifyAutoSave(On)

		if On then
			WriteRecords()
		end

		if NoticeWindow then
			Notice("Auto Save", On and "On" or "Off")
		end
	end

	local IsAutoSaveEnabled = function()
		LoadAutoSave()

		return AutoSaveOn
	end

	local SaveFeatureConfig = function()
		LoadAutoSave()

		if RecordsDirty then
			WriteRecords(true)
		else
			Notice("Auto Save", "Already saved")
		end

		if StateStore and type(StateStore.Flush) == "function" then
			StateStore:Flush(true)
		end
	end

	local Records = {}
	local RecordsDirty = false
	local RecordsQueued = false
	local RecordsLast = ""
	local PendingNotices = {}

	local CopyRecord = function(value)
		if type(value) ~= "table" then
			return value
		end

		local Copy = {}

		for key, item in value do
			if type(key) == "string" and (type(item) == "boolean" or type(item) == "number" or type(item) == "string") then
				Copy[key] = item
			end
		end

		return Copy
	end

	local SameRecord = function(left, right)
		if left == right then
			return true
		end

		if type(left) ~= "table" or type(right) ~= "table" then
			return false
		end

		local LeftOk, LeftEncoded = pcall(function()
			return HttpService:JSONEncode(left)
		end)

		local RightOk, RightEncoded = pcall(function()
			return HttpService:JSONEncode(right)
		end)

		return LeftOk and RightOk and LeftEncoded == RightEncoded
	end

	ControlId = function(config)
		if type(config) ~= "table" then
			return nil
		end

		if type(config.StateKey) == "string" and config.StateKey ~= "" then
			return config.StateKey
		end

		if type(config.Flag) == "string" and config.Flag ~= "" then
			return config.Flag
		end

		if type(config.Text) == "string" and config.Text ~= "" then
			return config.Text
		end

		return nil
	end

	Recall = function(id)
		if type(id) ~= "string" then
			return nil
		end

		return Records[id]
	end

	Notice = function(title, description)
		local Payload = {
			Title = title,
			Description = description,
			Duration = 3,
		}

		if title == "Auto Save" then
			Payload.Kind = description == "Could not save" and "Error" or "Success"
		end

		if title == "Auto Save" then
			local Kept = {}

			for index = 1, #PendingNotices do
				local Waiting = PendingNotices[index]

				if Waiting.Title ~= "Auto Save" then
					Kept[#Kept + 1] = Waiting
				end
			end

			PendingNotices = Kept

			if AutoSaveNotice and type(AutoSaveNotice.Destroy) == "function" then
				local Previous = AutoSaveNotice
				AutoSaveNotice = nil
				pcall(function()
					Previous:Destroy()
				end)
			end
		end

		if not NoticeWindow or type(NoticeWindow.CreateNotification) ~= "function" then
			PendingNotices[#PendingNotices + 1] = Payload
			return
		end

		local Toast = NoticeWindow:CreateNotification(Payload)

		if title == "Auto Save" then
			AutoSaveNotice = Toast
		end
	end

	local FlushNotices = function()
		local Waiting = PendingNotices
		PendingNotices = {}

		for index = 1, #Waiting do
			local Payload = Waiting[index]

			if NoticeWindow and type(NoticeWindow.CreateNotification) == "function" then
				local Toast = NoticeWindow:CreateNotification(Payload)

				if Payload.Title == "Auto Save" then
					AutoSaveNotice = Toast
				end
			end
		end
	end

	WriteRecords = function(force, replace)
		if not RecordsDirty then
			return false
		end

		if force ~= true and AutoSaveOn ~= true then
			return false
		end

		if Save.Dir == "" then
			Notice("Auto Save", "Could not save")
			return false
		end

		local Path = Save.Dir .. "/state.json"

		if replace ~= true and type(isfile) == "function" and type(readfile) == "function" and isfile(Path) then
			local ReadOk, Body = pcall(readfile, Path)

			if ReadOk and type(Body) == "string" then
				local DecodedOk, Decoded = pcall(function()
					return HttpService:JSONDecode(Body)
				end)

				if DecodedOk and type(Decoded) == "table" then
					for key, value in Decoded do
						if type(key) == "string" and Records[key] == nil then
							Records[key] = value
						end
					end
				end
			end
		end

		local Ok, Encoded = pcall(function()
			return HttpService:JSONEncode(Records)
		end)

		if not Ok then
			Notice("Auto Save", "Could not save")
			return false
		end

		if Encoded == RecordsLast then
			RecordsDirty = false
			return false
		end

		local Wrote = pcall(writefile, Path, Encoded)

		if not Wrote then
			Notice("Auto Save", "Could not save")
			return false
		end

		RecordsDirty = false
		RecordsLast = Encoded

		if replace ~= true then
			Notice("Auto Save", "Saved")
		end

		return true
	end

	local QueueRecords = function()
		RecordsDirty = true

		if AutoSaveOn ~= true or RecordsQueued then
			return
		end

		RecordsQueued = true

		task.defer(function()
			if AutoSaveOn ~= true or not RecordsDirty then
				RecordsQueued = false
				return
			end

			RecordsQueued = false
			WriteRecords()
		end)
	end

	Remember = function(id, value)
		if type(id) ~= "string" or id == "" then
			return
		end

		local Stored = CopyRecord(value)

		if SameRecord(Records[id], Stored) then
			return
		end

		Records[id] = Stored
		QueueRecords()
	end

	LoadRecords = function()
		if Save.Dir == "" or type(isfile) ~= "function" or type(readfile) ~= "function" then
			return
		end

		local Path = Save.Dir .. "/state.json"

		if not isfile(Path) then
			return
		end

		local Ok, Decoded = pcall(function()
			return HttpService:JSONDecode(readfile(Path))
		end)

		if not Ok or type(Decoded) ~= "table" then
			return
		end

		for key, value in Decoded do
			if type(key) == "string" then
				Records[key] = value
			end
		end

		local EncodedOk, Encoded = pcall(function()
			return HttpService:JSONEncode(Records)
		end)

		if EncodedOk then
			RecordsLast = Encoded
		end

		RecordsRestored = next(Records) ~= nil
	end

	local ApplySavedChoice = function(config)
		local Saved = Recall(ControlId(config))

		if type(config.Options) ~= "table" or Saved == nil then
			return
		end

		if type(Saved) == "string" and config.Options[Saved] ~= nil then
			for name in config.Options do
				config.Options[name] = name == Saved
			end

			return
		end

		if config.MultiSelect ~= true or type(Saved) ~= "table" then
			return
		end

		for name in config.Options do
			config.Options[name] = Saved[name] == true
		end
	end

	local ChoiceValue = function(config, options)
		if type(options) ~= "table" then
			return nil
		end

		if config.MultiSelect == true then
			local Chosen = {}

			for name, enabled in options do
				if enabled == true and type(name) == "string" then
					Chosen[name] = true
				end
			end

			return Chosen
		end

		for name, enabled in options do
			if enabled == true and type(name) == "string" then
				return name
			end
		end

		return false
	end

	local ColorRgb = {}

	ColorRgb.ClampChannel = function(value)
		if type(value) ~= "number" then
			return 0
		end

		return math.clamp(math.round(value), 0, 255)
	end

	ColorRgb.PackRgb = function(color)
		if typeof(color) ~= "Color3" then
			return { R = 235, G = 94, B = 94 }
		end

		return {
			R = ColorRgb.ClampChannel(color.R * 255),
			G = ColorRgb.ClampChannel(color.G * 255),
			B = ColorRgb.ClampChannel(color.B * 255),
		}
	end

	ColorRgb.UnpackRgb = function(source, fallback)
		fallback = fallback or Color3.fromRGB(235, 94, 94)

		if typeof(source) == "Color3" then
			return source
		end

		if type(source) == "table" then
			local R = source.R or source.r
			local G = source.G or source.g
			local B = source.B or source.b

			if type(R) == "number" and type(G) == "number" and type(B) == "number" then
				return Color3.fromRGB(ColorRgb.ClampChannel(R), ColorRgb.ClampChannel(G), ColorRgb.ClampChannel(B))
			end
		end

		return fallback
	end

	ColorRgb.FormatHex = function(color)
		local Packed = ColorRgb.PackRgb(color)

		return string.format("#%02X%02X%02X", Packed.R, Packed.G, Packed.B)
	end

	ColorRgb.ParseHex = function(text)
		if type(text) ~= "string" then
			return nil
		end

		local Hex = text:gsub("^#", ""):gsub("%s", ""):upper()

		if #Hex ~= 6 or not Hex:match("^[%dA-F]+$") then
			return nil
		end

		local R = tonumber(Hex:sub(1, 2), 16)
		local G = tonumber(Hex:sub(3, 4), 16)
		local B = tonumber(Hex:sub(5, 6), 16)

		if not R or not G or not B then
			return nil
		end

		return Color3.fromRGB(R, G, B)
	end

	local KeybindInputGuard = {}

	KeybindInputGuard.IsSuppressed = function()
		local UntilClock = getgenv().__NativeKeybindSuppressUntil

		return type(UntilClock) == "number" and os.clock() < UntilClock
	end

	KeybindInputGuard.IsChatInputFocused = function()
		local Ok, ChatFocused = pcall(function()
			local Bar = game:GetService("TextChatService").ChatInputBarConfiguration

			return Bar and Bar.IsFocused == true
		end)

		return Ok and ChatFocused == true
	end

	local InterfaceConnections = getgenv().__NativeInterfaceConnections

	if type(InterfaceConnections) ~= "table" then
		InterfaceConnections = {}
		getgenv().__NativeInterfaceConnections = InterfaceConnections
	end

	local DisconnectInterfaceConnections = function()
		for Index = #InterfaceConnections, 1, -1 do
			local Connection = InterfaceConnections[Index]
			InterfaceConnections[Index] = nil

			if Connection and type(Connection.Disconnect) == "function" then
				pcall(Connection.Disconnect, Connection)
			end
		end
	end

	DisconnectInterfaceConnections()

	local TrackInterfaceConnection = function(Connection)
		if Connection ~= nil then
			InterfaceConnections[#InterfaceConnections + 1] = Connection
		end

		return Connection
	end
	
	local flatten = function(args, start, len)
		start = start or 1
		len = len or #args
	
		local Recurse
		Recurse = function(index)
			if index > len then
				return
			end
	
			if len - index >= 1 then
				return args[index], Recurse(index + 1)
			else
				return args[index]
			end
		end
	
		if len > 0 then
			return Recurse(start)
		end
	
		return
	end
	
	local sandboxcall = function(func, ...)
		local Results = {}
		local ResultsLen = 0
		local CallbackError
		local Finished = false

		task.defer(function(...)
			local Success, CallbackResults = xpcall(function(...)
				return table.pack(func(...))
			end, debug.traceback, ...)

			if Success then
				Results = CallbackResults
				ResultsLen = CallbackResults.n
			else
				CallbackError = CallbackResults
			end

			Finished = true
		end, ...)

		while not Finished do
			task.wait()
		end

		if CallbackError then
			error(CallbackError, 0)
		end

		return flatten(Results, 1, ResultsLen)
	end
	
	local GlobalInstances = {}
	
	local References = {
		ScreenGui = Instance.new("ScreenGui"); -- StarterGui.ScreenGui
		CanvasGroup = Instance.new("CanvasGroup"); -- StarterGui.ScreenGui.CanvasGroup
		UICorner = Instance.new("UICorner"); -- StarterGui.ScreenGui.CanvasGroup.UICorner
		UISizeConstraint = Instance.new("UISizeConstraint"); -- StarterGui.ScreenGui.CanvasGroup.UISizeConstraint
		Navigation = Instance.new("Frame"); -- StarterGui.ScreenGui.CanvasGroup.Navigation
		Brand = Instance.new("Frame"); -- StarterGui.ScreenGui.CanvasGroup.Navigation.Brand
		UIStroke = Instance.new("UIStroke"); -- StarterGui.ScreenGui.CanvasGroup.Navigation.Brand.UIStroke
		BrandText = Instance.new("TextLabel"); -- StarterGui.ScreenGui.CanvasGroup.Navigation.Brand.BrandText
		UISizeConstraint_2 = Instance.new("UISizeConstraint"); -- StarterGui.ScreenGui.CanvasGroup.Navigation.Brand.UISizeConstraint
		InputBox = Instance.new("ImageButton"); -- StarterGui.ScreenGui.CanvasGroup.Navigation.Brand.InputBox
		VersionText = Instance.new("TextLabel"); -- StarterGui.ScreenGui.CanvasGroup.Navigation.Brand.VersionText
		Search = Instance.new("Frame"); -- StarterGui.ScreenGui.CanvasGroup.Navigation.Search
		TextBoxFrame = Instance.new("Frame"); -- StarterGui.ScreenGui.CanvasGroup.Navigation.Search.TextBoxFrame
		TextBox = Instance.new("TextBox"); -- StarterGui.ScreenGui.CanvasGroup.Navigation.Search.TextBoxFrame.TextBox
		UICorner_2 = Instance.new("UICorner"); -- StarterGui.ScreenGui.CanvasGroup.Navigation.Search.TextBoxFrame.UICorner
		UIStroke_2 = Instance.new("UIStroke"); -- StarterGui.ScreenGui.CanvasGroup.Navigation.Search.TextBoxFrame.UIStroke
		ImageLabel = Instance.new("ImageLabel"); -- StarterGui.ScreenGui.CanvasGroup.Navigation.Search.TextBoxFrame.ImageLabel
		UIStroke_3 = Instance.new("UIStroke"); -- StarterGui.ScreenGui.CanvasGroup.Navigation.Search.UIStroke
		UISizeConstraint_3 = Instance.new("UISizeConstraint"); -- StarterGui.ScreenGui.CanvasGroup.Navigation.Search.UISizeConstraint
		Tabs = Instance.new("Frame"); -- StarterGui.ScreenGui.CanvasGroup.Navigation.Tabs
		ScrollingFrame = Instance.new("ScrollingFrame"); -- StarterGui.ScreenGui.CanvasGroup.Navigation.Tabs.ScrollingFrame
		Tab = Instance.new("Frame"); -- StarterGui.ScreenGui.CanvasGroup.Navigation.Tabs.ScrollingFrame.Tab
		TextLabel = Instance.new("TextLabel"); -- StarterGui.ScreenGui.CanvasGroup.Navigation.Tabs.ScrollingFrame.Tab.TextLabel
		ImageLabel_2 = Instance.new("ImageLabel"); -- StarterGui.ScreenGui.CanvasGroup.Navigation.Tabs.ScrollingFrame.Tab.ImageLabel
		ImageButton = Instance.new("ImageButton"); -- StarterGui.ScreenGui.CanvasGroup.Navigation.Tabs.ScrollingFrame.Tab.ImageButton
		Bar = Instance.new("Frame"); -- StarterGui.ScreenGui.CanvasGroup.Navigation.Tabs.ScrollingFrame.Tab.Bar
		UIListLayout = Instance.new("UIListLayout"); -- StarterGui.ScreenGui.CanvasGroup.Navigation.Tabs.ScrollingFrame.UIListLayout
		UIPadding = Instance.new("UIPadding"); -- StarterGui.ScreenGui.CanvasGroup.Navigation.Tabs.ScrollingFrame.UIPadding
		Tab1 = Instance.new("Frame"); -- StarterGui.ScreenGui.CanvasGroup.Navigation.Tabs.ScrollingFrame.Tab1
		UICorner_3 = Instance.new("UICorner"); -- StarterGui.ScreenGui.CanvasGroup.Navigation.Tabs.ScrollingFrame.Tab1.UICorner
		TextLabel_2 = Instance.new("TextLabel"); -- StarterGui.ScreenGui.CanvasGroup.Navigation.Tabs.ScrollingFrame.Tab1.TextLabel
		ImageLabel_3 = Instance.new("ImageLabel"); -- StarterGui.ScreenGui.CanvasGroup.Navigation.Tabs.ScrollingFrame.Tab1.ImageLabel
		ImageButton_2 = Instance.new("ImageButton"); -- StarterGui.ScreenGui.CanvasGroup.Navigation.Tabs.ScrollingFrame.Tab1.ImageButton
		UIStroke_4 = Instance.new("UIStroke"); -- StarterGui.ScreenGui.CanvasGroup.Navigation.Tabs.ScrollingFrame.Tab1.UIStroke
		UIStroke_5 = Instance.new("UIStroke"); -- StarterGui.ScreenGui.CanvasGroup.Navigation.Tabs.UIStroke
		UISizeConstraint_4 = Instance.new("UISizeConstraint"); -- StarterGui.ScreenGui.CanvasGroup.Navigation.Tabs.UISizeConstraint
		UIListLayout_2 = Instance.new("UIListLayout"); -- StarterGui.ScreenGui.CanvasGroup.Navigation.UIListLayout
		Menu = Instance.new("Frame"); -- StarterGui.ScreenGui.CanvasGroup.Navigation.Menu
		UIStroke_6 = Instance.new("UIStroke"); -- StarterGui.ScreenGui.CanvasGroup.Navigation.Menu.UIStroke
		UISizeConstraint_5 = Instance.new("UISizeConstraint"); -- StarterGui.ScreenGui.CanvasGroup.Navigation.Menu.UISizeConstraint
		Page = Instance.new("Frame"); -- StarterGui.ScreenGui.CanvasGroup.Page
		ScrollingFrame_2 = Instance.new("ScrollingFrame"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame
		UIListLayout_3 = Instance.new("UIListLayout"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.UIListLayout
		UIPadding_2 = Instance.new("UIPadding"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.UIPadding
		SectionFrame = Instance.new("Frame"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame
		UICorner_4 = Instance.new("UICorner"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.UICorner
		UIStroke_7 = Instance.new("UIStroke"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.UIStroke
		Options = Instance.new("Frame"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Options
		UICorner_5 = Instance.new("UICorner"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Options.UICorner
		UIListLayout_4 = Instance.new("UIListLayout"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Options.UIListLayout
		Option = Instance.new("Frame"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Options.Option
		TextButton = Instance.new("TextButton"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Options.Option.TextButton
		UICorner_6 = Instance.new("UICorner"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Options.Option.UICorner
		UIPadding_3 = Instance.new("UIPadding"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Options.UIPadding
		Option1 = Instance.new("Frame"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Options.Option1
		TextButton_2 = Instance.new("TextButton"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Options.Option1.TextButton
		TextButton_3 = Instance.new("TextButton"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Options.Option1.TextButton
		UICorner_7 = Instance.new("UICorner"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Options.Option1.UICorner
		UIStroke_8 = Instance.new("UIStroke"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Options.UIStroke
		Actions = Instance.new("Frame"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions
		ActionButton = Instance.new("Frame"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionButton
		TextLabel_3 = Instance.new("TextLabel"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionButton.TextLabel
		InputBox_2 = Instance.new("ImageButton"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionButton.InputBox
		Frame = Instance.new("Frame"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionButton.InputBox.Frame
		UICorner_8 = Instance.new("UICorner"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionButton.InputBox.Frame.UICorner
		Frame_2 = Instance.new("Frame"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionButton.InputBox.Frame.Frame
		TextLabel_4 = Instance.new("TextLabel"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionButton.InputBox.Frame.Frame.TextLabel
		Frame_3 = Instance.new("Frame"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionButton.InputBox.Frame.Frame.Frame
		UICorner_9 = Instance.new("UICorner"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionButton.InputBox.Frame.Frame.Frame.UICorner
		ImageButton_3 = Instance.new("ImageButton"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionButton.InputBox.Frame.Frame.Frame.ImageButton
		ActionMode = Instance.new("Frame"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionMode
		ActionToggle = Instance.new("Frame"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionToggle
		TextLabel_5 = Instance.new("TextLabel"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionToggle.TextLabel
		InputBox_3 = Instance.new("ImageButton"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionToggle.InputBox
		Frame_4 = Instance.new("Frame"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionToggle.InputBox.Frame
		UICorner_10 = Instance.new("UICorner"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionToggle.InputBox.Frame.UICorner
		Frame_5 = Instance.new("Frame"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionToggle.InputBox.Frame.Frame
		UICorner_11 = Instance.new("UICorner"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionToggle.InputBox.Frame.Frame.UICorner
		ImageButton_4 = Instance.new("ImageButton"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionToggle.InputBox.Frame.Frame.ImageButton
		ActionDropdown = Instance.new("Frame"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionDropdown
		TextLabel_6 = Instance.new("TextLabel"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionDropdown.TextLabel
		InputBox_4 = Instance.new("ImageButton"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionDropdown.InputBox
		TextBoxFrame_2 = Instance.new("Frame"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionDropdown.InputBox.TextBoxFrame
		UICorner_12 = Instance.new("UICorner"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionDropdown.InputBox.TextBoxFrame.UICorner
		ImageLabel_4 = Instance.new("ImageLabel"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionDropdown.InputBox.TextBoxFrame.ImageLabel
		TextBox_2 = Instance.new("TextBox"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionDropdown.InputBox.TextBoxFrame.TextBox
		ActionInput = Instance.new("Frame"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionInput
		TextLabel_7 = Instance.new("TextLabel"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionInput.TextLabel
		InputBox_5 = Instance.new("ImageButton"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionInput.InputBox
		TextBoxFrame_3 = Instance.new("Frame"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionInput.InputBox.TextBoxFrame
		UICorner_13 = Instance.new("UICorner"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionInput.InputBox.TextBoxFrame.UICorner
		ImageLabel_5 = Instance.new("ImageLabel"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionInput.InputBox.TextBoxFrame.ImageLabel
		TextBox_3 = Instance.new("TextBox"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionInput.InputBox.TextBoxFrame.TextBox
		ActionSlider = Instance.new("Frame"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionSlider
		TextLabel_8 = Instance.new("TextLabel"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionSlider.TextLabel
		InputBox_6 = Instance.new("ImageButton"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionSlider.InputBox
		BarFrame = Instance.new("Frame"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionSlider.InputBox.BarFrame
		UICorner_14 = Instance.new("UICorner"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionSlider.InputBox.BarFrame.UICorner
		UIStroke_9 = Instance.new("UIStroke"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionSlider.InputBox.BarFrame.UIStroke
		ImageLabel_6 = Instance.new("ImageLabel"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionSlider.InputBox.BarFrame.ImageLabel
		UICorner_15 = Instance.new("UICorner"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionSlider.InputBox.BarFrame.ImageLabel.UICorner
		UIStroke_10 = Instance.new("UIStroke"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionSlider.InputBox.BarFrame.ImageLabel.UIStroke
		TextLabel_9 = Instance.new("TextLabel"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionSlider.InputBox.BarFrame.TextLabel
		BarFrame_2 = Instance.new("Frame"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionSlider.InputBox.BarFrame.BarFrame
		UICorner_16 = Instance.new("UICorner"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionSlider.InputBox.BarFrame.BarFrame.UICorner
		TextBoxFrame_4 = Instance.new("Frame"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionSlider.TextBoxFrame
		UICorner_30 = Instance.new("UICorner"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionSlider.TextBoxFrame.UICorner
		TextBox_4 = Instance.new("TextBox"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionSlider.TextBoxFrame.TextBox
		ActionColorPicker = Instance.new("Frame"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionColorPicker
		TextLabel_20 = Instance.new("TextLabel"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionColorPicker.TextLabel
		InputBox_20 = Instance.new("ImageButton"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionColorPicker.InputBox
		ColorSwatchButton = Instance.new("ImageButton"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionColorPicker.ColorSwatchButton
		UICorner_31 = Instance.new("UICorner"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionColorPicker.ColorSwatchButton.UICorner
		UIStroke_20 = Instance.new("UIStroke"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionColorPicker.ColorSwatchButton.UIStroke
		TextBoxFrame_20 = Instance.new("Frame"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionColorPicker.InputBox.TextBoxFrame
		UICorner_32 = Instance.new("UICorner"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionColorPicker.InputBox.TextBoxFrame.UICorner
		UIStroke_21 = Instance.new("UIStroke"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionColorPicker.InputBox.TextBoxFrame.UIStroke
		TextBox_20 = Instance.new("TextBox"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionColorPicker.InputBox.TextBoxFrame.TextBox
		ActionToggle1 = Instance.new("Frame"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionToggle1
		TextLabel_10 = Instance.new("TextLabel"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionToggle1.TextLabel
		InputBox_7 = Instance.new("ImageButton"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionToggle1.InputBox
		Frame_6 = Instance.new("Frame"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionToggle1.InputBox.Frame
		UICorner_17 = Instance.new("UICorner"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionToggle1.InputBox.Frame.UICorner
		Frame_7 = Instance.new("Frame"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionToggle1.InputBox.Frame.Frame
		UICorner_18 = Instance.new("UICorner"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionToggle1.InputBox.Frame.Frame.UICorner
		ImageButton_5 = Instance.new("ImageButton"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionToggle1.InputBox.Frame.Frame.ImageButton
		ImageLabel_7 = Instance.new("ImageLabel"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionToggle1.InputBox.Frame.ImageLabel
		-- ActionDropdown2 = Instance.new("Frame"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionDropdown2
		ActionDropdown2 = Instance.new("CanvasGroup"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionDropdown2
		ScrollingFrame_3 = Instance.new("ScrollingFrame"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionDropdown2.ScrollingFrame
		UIListLayout_5 = Instance.new("UIListLayout"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionDropdown2.ScrollingFrame.UIListLayout
		UIPadding_4 = Instance.new("UIPadding"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionDropdown2.ScrollingFrame.UIPadding
		ActionToggle_2 = Instance.new("Frame"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionDropdown2.ScrollingFrame.ActionToggle
		TextLabel_11 = Instance.new("TextLabel"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionDropdown2.ScrollingFrame.ActionToggle.TextLabel
		InputBox_8 = Instance.new("ImageButton"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionDropdown2.ScrollingFrame.ActionToggle.InputBox
		Frame_8 = Instance.new("Frame"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionDropdown2.ScrollingFrame.ActionToggle.InputBox.Frame
		UICorner_19 = Instance.new("UICorner"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionDropdown2.ScrollingFrame.ActionToggle.InputBox.Frame.UICorner
		ImageButton_6 = Instance.new("ImageButton"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionDropdown2.ScrollingFrame.ActionToggle.InputBox.Frame.ImageButton
		UIStroke_11 = Instance.new("UIStroke"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionDropdown2.ScrollingFrame.ActionToggle.InputBox.Frame.UIStroke
		ActionToggle1_2 = Instance.new("Frame"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionDropdown2.ScrollingFrame.ActionToggle1
		TextLabel_12 = Instance.new("TextLabel"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionDropdown2.ScrollingFrame.ActionToggle1.TextLabel
		InputBox_9 = Instance.new("ImageButton"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionDropdown2.ScrollingFrame.ActionToggle1.InputBox
		Frame_9 = Instance.new("Frame"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionDropdown2.ScrollingFrame.ActionToggle1.InputBox.Frame
		UICorner_20 = Instance.new("UICorner"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionDropdown2.ScrollingFrame.ActionToggle1.InputBox.Frame.UICorner
		ImageButton_7 = Instance.new("ImageButton"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionDropdown2.ScrollingFrame.ActionToggle1.InputBox.Frame.ImageButton
		UIStroke_12 = Instance.new("UIStroke"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionDropdown2.ScrollingFrame.ActionToggle1.InputBox.Frame.UIStroke
		InputBox_10 = Instance.new("ImageButton"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionDropdown2.InputBox
		Frame_10 = Instance.new("Frame"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionDropdown2.InputBox.Frame
		UICorner_21 = Instance.new("UICorner"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionDropdown2.InputBox.Frame.UICorner
		TextLabel_13 = Instance.new("TextLabel"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionDropdown2.InputBox.Frame.TextLabel
		UISizeConstraint_6 = Instance.new("UISizeConstraint"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionDropdown2.InputBox.Frame.UISizeConstraint
		UIStroke_13 = Instance.new("UIStroke"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionDropdown2.InputBox.Frame.UIStroke
		ImageLabel_8 = Instance.new("ImageLabel"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionDropdown2.InputBox.Frame.ImageLabel
		UICorner_22 = Instance.new("UICorner"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionDropdown2.UICorner
		ActionLabel = Instance.new("Frame"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionLabel
		TextLabel_14 = Instance.new("TextLabel"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionLabel.TextLabel
		Frame_11 = Instance.new("Frame"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionLabel.Frame
		UICorner_23 = Instance.new("UICorner"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionLabel.Frame.UICorner
		UIStroke_14 = Instance.new("UIStroke"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionLabel.Frame.UIStroke
		ImageLabel_9 = Instance.new("ImageLabel"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionLabel.ImageLabel
		Separator = Instance.new("Frame"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionLabel.Separator
		TextLabel1 = Instance.new("TextLabel"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionLabel.TextLabel1
		ActionLabel1 = Instance.new("Frame"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionLabel1
		Frame_12 = Instance.new("Frame"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionLabel1.Frame
		UICorner_24 = Instance.new("UICorner"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionLabel1.Frame.UICorner
		UIStroke_15 = Instance.new("UIStroke"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionLabel1.Frame.UIStroke
		Separator_2 = Instance.new("Frame"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionLabel1.Separator
		ImageLabel_10 = Instance.new("ImageLabel"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionLabel1.ImageLabel
		TextLabel2 = Instance.new("TextLabel"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionLabel1.TextLabel2
		TextLabel1_2 = Instance.new("TextLabel"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionLabel1.TextLabel1
		UIListLayout_6 = Instance.new("UIListLayout"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.UIListLayout
		InputBox_11 = Instance.new("ImageButton"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.InputBox
		InputBox_12 = Instance.new("ImageButton"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.InputBox
		ImageLabel_11 = Instance.new("ImageLabel"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.InputBox.ImageLabel
		UIListLayout_7 = Instance.new("UIListLayout"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.UIListLayout
		Separator_3 = Instance.new("Frame"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Separator
		Modifiers = Instance.new("Frame"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Modifiers
		UIListLayout_8 = Instance.new("UIListLayout"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Modifiers.UIListLayout
		UISizeConstraint_7 = Instance.new("UISizeConstraint"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.UISizeConstraint
		UIListLayout_9 = Instance.new("UIListLayout"); -- StarterGui.ScreenGui.CanvasGroup.UIListLayout
		UIPadding_5 = Instance.new("UIPadding");
		UIPadding_6 = Instance.new("UIPadding");
		InputBox_13 = Instance.new("ImageButton");
		ImageLabel_12 = Instance.new("ImageLabel");
		FloatingMaximize = Instance.new("CanvasGroup"); -- StarterGui.ScreenGui.FloatingMaximize
		UICorner_25 = Instance.new("UICorner"); -- StarterGui.ScreenGui.FloatingMaximize.UICorner
		UISizeConstraint_8 = Instance.new("UISizeConstraint"); -- StarterGui.ScreenGui.FloatingMaximize.UISizeConstraint
		UIStroke_16 = Instance.new("UIStroke"); -- StarterGui.ScreenGui.FloatingMaximize.UIStroke
		UIGradient = Instance.new("UIGradient"); -- StarterGui.ScreenGui.FloatingMaximize.UIStroke.UIGradient
		InputBox_14 = Instance.new("ImageButton"); -- StarterGui.ScreenGui.FloatingMaximize.InputBox
		ImageLabel_13 = Instance.new("ImageLabel"); -- StarterGui.ScreenGui.FloatingMaximize.InputBox.ImageLabel
		ImageLabel_14 = Instance.new("ImageLabel"); -- StarterGui.ScreenGui.FloatingMaximize.InputBox.ImageLabel
		Notifications = Instance.new("CanvasGroup"); -- StarterGui.ScreenGui.Notifications
		Notification = Instance.new("Frame"); -- StarterGui.ScreenGui.Notifications.Notification
		Button = Instance.new("Frame"); -- StarterGui.ScreenGui.Notifications.Notification.Button
		UIGradient_2 = Instance.new("UIGradient"); -- StarterGui.ScreenGui.Notifications.Notification.UIStroke.UIGradient
		AccentStrip = Instance.new("Frame"); -- StarterGui.ScreenGui.Notifications.Notification.AccentStrip
		UIGradient_3 = Instance.new("UIGradient"); -- StarterGui.ScreenGui.Notifications.Notification.AccentStrip.UIGradient
		Title = Instance.new("TextLabel"); -- StarterGui.ScreenGui.Notifications.Notification.Title
		Description = Instance.new("TextLabel"); -- StarterGui.ScreenGui.Notifications.Notification.Description
		UIListLayout_10 = Instance.new("UIListLayout"); -- StarterGui.ScreenGui.CanvasGroup.UIListLayout
		Frame_13 = Instance.new("Frame"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionLabel1.Frame
		UIStroke_17 = Instance.new("UIStroke"); -- StarterGui.ScreenGui.FloatingMaximize.UIStroke
		UIGradient_4 = Instance.new("UIGradient"); -- StarterGui.ScreenGui.Notifications.Notification.AccentStrip.UIGradient
		UICorner_26 = Instance.new("UICorner"); -- StarterGui.ScreenGui.FloatingMaximize.UICorner
		ImageLabel_15 = Instance.new("ImageLabel"); -- StarterGui.ScreenGui.FloatingMaximize.InputBox.ImageLabel
		TextLabel_15 = Instance.new("TextLabel"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionLabel.TextLabel
		UIPadding_7 = Instance.new("UIPadding");
		UITextSizeConstraint = Instance.new("UITextSizeConstraint");
		UICorner_27 = Instance.new("UICorner"); -- StarterGui.ScreenGui.FloatingMaximize.UICorner
		UICorner_28 = Instance.new("UICorner"); -- StarterGui.ScreenGui.FloatingMaximize.InputBox.Frame.UICorner
		TextLabel_16 = Instance.new("TextLabel"); -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionLabel.TextLabel
		UIStroke_18 = Instance.new("UIStroke"); -- StarterGui.ScreenGui.FloatingMaximize.UIStroke
		UIGradient_5 = Instance.new("UIGradient"); -- StarterGui.ScreenGui.Notifications.Notification.AccentStrip.UIGradient
		UICorner_29 = Instance.new("UICorner"); -- StarterGui.ScreenGui.FloatingMaximize.InputBox.Frame.UICorner
		UIGradient_6 = Instance.new("UIGradient"); -- StarterGui.ScreenGui.Notifications.Notification.AccentStrip.UIGradient
		UIGradient_7 = Instance.new("UIGradient"); -- StarterGui.ScreenGui.Notifications.Notification.AccentStrip.UIGradient
		UIStroke_19 = Instance.new("UIStroke"); -- StarterGui.ScreenGui.FloatingMaximize.UIStroke
		ImageLabel_16 = Instance.new("ImageLabel"); -- StarterGui.ScreenGui.FloatingMaximize.InputBox.ImageLabel
	}
	
	local GetReferenceFactory = function(references)
		references = references or {}
	
		local ArrayReferences = {}
		
		return setmetatable({}, {
			__index = function(self, key)
				if typeof(key) == "number" then
					return ArrayReferences[key]
				end
	
				local reference = rawget(references, key)
	
				if reference then
					return reference
				end
	
				reference = References[key]
	
				local value = rawget(self, key)
	
				if reference then
					value = Instance.new(reference.ClassName)
	
					rawset(self, key, value)
	
					ArrayReferences[#ArrayReferences + 1] = value
				end
	
				if value then
					GlobalInstances[#GlobalInstances + 1] = value
				end
	
				return value
			end;
			__newindex = function(self, key, value)
				rawset(self, key, value)
			end;
		})
	end
	
	local IsInside = function(instance, position)
		local absolutePosition = instance.AbsolutePosition
		local absoluteSize = instance.AbsoluteSize
	
		return position.X >= absolutePosition.X and position.X <= absolutePosition.X + absoluteSize.X and position.Y >= absolutePosition.Y and position.Y <= absolutePosition.Y + absoluteSize.Y
	end

	local GetWindowFromNode = function(node)
		while node do
			if node.Tabs then
				return node
			end

			node = node.ParentObject
		end

		return nil
	end

	local PageColumnMetrics = function(pageScroll)
		local Width = 0

		if pageScroll then
			Width = pageScroll.AbsoluteSize.X
		end

		if Width < 50 or Width >= 1080 then
			return 1 / 3, -8
		end

		if Width >= 760 then
			return 0.5, -4
		end

		return 1, 0
	end

	local BindHoverDescription = function(window, root, getText)
		if not window or not root or not root:IsA("GuiObject") then
			return
		end

		if root:GetAttribute("NativeHoverBound") then
			return
		end

		root:SetAttribute("NativeHoverBound", true)

		local HoverCount = 0

		local Show = function()
			if UserInputService:GetLastInputType() == Enum.UserInputType.Touch then
				return
			end

			HoverCount += 1

			local Text = getText()

			if type(Text) ~= "string" or Text == "" then
				return
			end

			window:SetHoverTip(root, Text)
		end

		local Hide = function()
			if UserInputService:GetLastInputType() == Enum.UserInputType.Touch then
				return
			end

			HoverCount -= 1

			task.defer(function()
				if HoverCount <= 0 then
					HoverCount = 0
					window:ClearHoverTip(root)
				end
			end)
		end

		local TouchToken = 0

		local BindTarget = function(gui)
			if not gui:IsA("GuiObject") then
				return
			end

			gui.MouseEnter:Connect(Show)
			gui.MouseLeave:Connect(Hide)

			gui.InputBegan:Connect(function(input)
				if input.UserInputType ~= Enum.UserInputType.Touch then
					return
				end

				TouchToken += 1
				local Token = TouchToken

				task.delay(0.35, function()
					if Token ~= TouchToken then
						return
					end

					if input.UserInputState == Enum.UserInputState.End then
						return
					end

					local Text = getText()

					if type(Text) ~= "string" or Text == "" then
						return
					end

					window:SetHoverTip(root, Text)
				end)
			end)

			gui.InputEnded:Connect(function(input)
				if input.UserInputType ~= Enum.UserInputType.Touch then
					return
				end

				TouchToken += 1
				window:ClearHoverTip(root)
			end)
		end

		BindTarget(root)

		local Descendants = root:GetDescendants()

		for Index = 1, #Descendants do
			BindTarget(Descendants[Index])
		end

		root.DescendantAdded:Connect(function(child)
			BindTarget(child)
		end)
	end

	local BindOwnHoverDescription = function(parent, gui, itemConfig)
		if type(itemConfig) ~= "table" then
			return
		end

		if type(itemConfig.Description) ~= "string" or itemConfig.Description == "" then
			return
		end

		if typeof(gui) ~= "Instance" or not gui:IsA("GuiObject") then
			return
		end

		local Window = GetWindowFromNode(parent)

		if not Window then
			return
		end

		BindHoverDescription(Window, gui, function()
			return itemConfig.Description
		end)
	end

	local ColorPickerPopoverWidth = 268
	local ColorPickerPopoverHeight = 308
	local ColorPickerRootPadding = 14
	local ColorPickerSvSize = 180
	local ColorPickerHueWidth = 14
	local ColorPickerPanelGap = 8
	local ColorPickerFieldFill = Color3.fromRGB(58, 66, 85)
	local ColorPickerMuted = Color3.fromRGB(106, 114, 128)
	
	local HoverEvent = function(instance, callback, state)
		state = state or {}
		state.Hovering = false
	
		local Signals = {}
		
		return instance.InputChanged:Connect(function(inputObject, processed)
			if processed then
				return
			end
	
			if inputObject.UserInputState ~= Enum.UserInputState.Change then
				return
			end
	
			if inputObject.UserInputType ~= Enum.UserInputType.MouseMovement and inputObject.UserInputType ~= Enum.UserInputType.Touch then
				return
			end
	
			local Identifier = inputObject
	
			if Signals[Identifier] then
				return
			end
	
			if state.Hovering then
				return
			end
	
			state.Hovering = true
	
			callback(state.Hovering, inputObject.Position.X, inputObject.Position.Y)
			
			Signals[Identifier] = inputObject.Changed:Connect(function()
				local IsHovering = IsInside(instance, inputObject.Position)
	
				if IsHovering == state.Hovering then
					return
				end
	
				state.Hovering = IsHovering
	
				callback(state.Hovering, inputObject.Position.X, inputObject.Position.Y)
				
				Signals[Identifier]:Disconnect(); Signals[Identifier] = nil
			end)
		end), instance.InputBegan:Connect(function(inputObject, processed)
			if processed then
				return
			end
	
			if inputObject.UserInputType ~= Enum.UserInputType.MouseButton1 and inputObject.UserInputType ~= Enum.UserInputType.MouseMovement and inputObject.UserInputType ~= Enum.UserInputType.Touch then
				return
			end
	
			local Identifier = inputObject
	
			if Signals[Identifier] then
				return
			end
	
			if state.Hovering then
				return
			end
	
			state.Hovering = true
	
			callback(state.Hovering, inputObject.Position.X, inputObject.Position.Y)
	
			Signals[Identifier] = inputObject.Changed:Connect(function()
				if inputObject.UserInputType == Enum.UserInputType.MouseButton1 or inputObject.UserInputType == Enum.UserInputType.Touch then
					if inputObject.UserInputState == Enum.UserInputState.End then
						Signals[Identifier]:Disconnect(); Signals[Identifier] = nil
	
						state.Hovering = false
	
						callback(state.Hovering, inputObject.Position.X, inputObject.Position.Y)
	
						return
					end
				end
	
				local IsHovering = IsInside(instance, inputObject.Position)
	
				if IsHovering == state.Hovering then
					return
				end
	
				state.Hovering = IsHovering
	
				callback(state.Hovering, inputObject.Position.X, inputObject.Position.Y)
			end)
		end)
	end
	
	local ClickEvent = function(instance, callback, state)
		state = state or {}
	
		local LastState = Enum.UserInputState.End
	
		return instance.InputBegan:Connect(function(inputObject, processed)
			if processed then
				return
			end
	
			if inputObject.UserInputState ~= Enum.UserInputState.Begin then
				return
			end
	
			task.defer(function()
				LastState = Enum.UserInputState.Begin
			end)
	
			if inputObject.UserInputType ~= Enum.UserInputType.MouseButton1 and inputObject.UserInputType ~= Enum.UserInputType.Touch then
				return
			end
		end), instance.InputEnded:Connect(function(inputObject, processed)
			if processed then
				return
			end
	
			if inputObject.UserInputState ~= Enum.UserInputState.End then
				return
			end
	
			task.defer(function()
				LastState = Enum.UserInputState.End
			end)
	
			if inputObject.UserInputType ~= Enum.UserInputType.MouseButton1 and inputObject.UserInputType ~= Enum.UserInputType.Touch then
				return
			end
	
			if LastState ~= Enum.UserInputState.Begin then
				return
			end
	
			if not IsInside(instance, inputObject.Position) then
				return
			end
	
			callback()
		end)
	end
	
	local DragEvent = function(instance, callback, state)
		state = state or {}
	
		local Held = false
		local HeldActiveInput = nil
		local Signals = {}
	
		return instance.InputBegan:Connect(function(inputObject, processed)
			if processed then
				return
			end
	
			if inputObject.UserInputState ~= Enum.UserInputState.Begin then
				return
			end
	
			if inputObject.UserInputType ~= Enum.UserInputType.MouseButton1 and inputObject.UserInputType ~= Enum.UserInputType.Touch then
				return
			end
	
			local Identifier = inputObject
	
			if Signals[Identifier] then
				return
			end
			
			if Held then
				return
			end
	
			Held = true
	
			callback(true, inputObject.Position.X, inputObject.Position.Y)
	
			Signals[Identifier] = inputObject.Changed:Connect(function()
				if inputObject.UserInputType == Enum.UserInputType.MouseButton1 or inputObject.UserInputType == Enum.UserInputType.Touch then
					if inputObject.UserInputState == Enum.UserInputState.End then
						Signals[Identifier]:Disconnect(); Signals[Identifier] = nil
	
						Held = false
	
						callback(false, inputObject.Position.X, inputObject.Position.Y)
	
						return
					end
				end
	
				callback(true, inputObject.Position.X, inputObject.Position.Y)
			end)
		end), TrackInterfaceConnection(UserInputService.InputChanged:Connect(function(inputObject, processed)
			if inputObject.UserInputState ~= Enum.UserInputState.Change then
				return
			end
	
			if inputObject.UserInputType ~= Enum.UserInputType.MouseButton1 and inputObject.UserInputType ~= Enum.UserInputType.MouseMovement and inputObject.UserInputType ~= Enum.UserInputType.Touch then
				return
			end
	
			if not Held then
				HeldActiveInput = nil
				
				return
			end
	
			if not HeldActiveInput then
				HeldActiveInput = inputObject
			end
	
			if HeldActiveInput ~= inputObject then
				return
			end
	
			if HeldActiveInput ~= inputObject then
				return
			end
	
			callback(true, inputObject.Position.X, inputObject.Position.Y)
		end))
	end
	
	local CreateTween = function(instance)
		local OldProperties = {}
		local ActiveTween = nil
	
		local LocalTweenInfo = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	
		local Object = {}

		local function Play(properties)
			if ActiveTween then
				ActiveTween:Cancel()
				ActiveTween = nil
			end

			ActiveTween = TweenService:Create(instance, LocalTweenInfo, properties)
			ActiveTween:Play()
		end
	
		Object.TweenProperty = function(properties)
			Play(properties)
		end
	
		Object.RestoreProperty = function()
			Play(OldProperties)
		end
	
		Object.UpdateProperty = function(properties)
			for property, value in properties do
				if OldProperties[property] then
					if value then
						OldProperties[property] = instance[property]
					end
				else
					OldProperties[property] = instance[property]
				end
			end
		end
	
		Object.SetProperty = function(properties)
			for property, value in properties do
				OldProperties[property] = value
			end
		end
	
		Object.CleanProperty = function(properties)
			for property, value in OldProperties do
				OldProperties[property] = nil
			end
		end
	
		return Object
	end
	
	local SanitizeNumberInput = function(text, integerOnly)
		if text == "" then
			return text
		end
	
		local sanitized
	
		if integerOnly then
			sanitized = text:gsub("[^%-%d]", "")
		else
			sanitized = text:gsub("[^%-%d%.]", "")
		end
	
		if sanitized:sub(1, 1) == "-" then
			sanitized = "-" .. sanitized:sub(2):gsub("-", "")
		else
			sanitized = sanitized:gsub("-", "")
		end
	
		if not integerOnly then
			local DotIndex = sanitized:find(".", 1, true)
	
			if DotIndex then
				sanitized = sanitized:sub(1, DotIndex) .. sanitized:sub(DotIndex + 1):gsub("%.", "")
			end
		end
	
		return sanitized
	end
	
	local SetGuiLocked = function(instance, locked)
		if instance:IsA("TextBox") then
			instance.Interactable = not locked
	
			return
		end
	
		if instance:IsA("GuiButton") then
			instance.Interactable = not locked
	
			if instance:IsA("ImageButton") then
				instance.Active = not locked
			end
		end
	end
	
	local FadeInfo = TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	local BodyFace = Font.new("rbxasset://fonts/families/SourceSansPro.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal)
	local TitleFace = Font.new("rbxasset://fonts/families/SourceSansPro.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal)

	local Theme = {}

	local Themes = {
		Dark = {
			Window = Color3.fromRGB(12, 12, 12),
			WindowTransparency = 0.125,
			Navigation = Color3.fromRGB(33, 38, 48),
			NavigationTransparency = 0.25,
			Page = Color3.fromRGB(41, 46, 60),
			PageTransparency = 0.25,
			Section = Color3.fromRGB(30, 30, 30),
			SectionTransparency = 0.28,
			SectionStroke = Color3.fromRGB(45, 45, 45),
			Control = Color3.fromRGB(58, 66, 85),
			Chip = Color3.fromRGB(22, 24, 28),
			Text = Color3.fromRGB(243, 245, 247),
			Muted = Color3.fromRGB(154, 164, 178),
		},
		Midnight = {
			Window = Color3.fromRGB(7, 9, 16),
			WindowTransparency = 0.08,
			Navigation = Color3.fromRGB(12, 16, 30),
			NavigationTransparency = 0.12,
			Page = Color3.fromRGB(14, 20, 38),
			PageTransparency = 0.12,
			Section = Color3.fromRGB(16, 26, 48),
			SectionTransparency = 0.18,
			SectionStroke = Color3.fromRGB(36, 48, 78),
			Control = Color3.fromRGB(36, 50, 78),
			Chip = Color3.fromRGB(10, 14, 26),
			Text = Color3.fromRGB(236, 240, 248),
			Muted = Color3.fromRGB(140, 156, 186),
		},
		Graphite = {
			Window = Color3.fromRGB(24, 24, 26),
			WindowTransparency = 0.05,
			Navigation = Color3.fromRGB(36, 36, 40),
			NavigationTransparency = 0.08,
			Page = Color3.fromRGB(46, 46, 50),
			PageTransparency = 0.08,
			Section = Color3.fromRGB(40, 40, 44),
			SectionTransparency = 0.12,
			SectionStroke = Color3.fromRGB(68, 68, 74),
			Control = Color3.fromRGB(62, 62, 68),
			Chip = Color3.fromRGB(32, 32, 36),
			Text = Color3.fromRGB(245, 245, 246),
			Muted = Color3.fromRGB(168, 168, 174),
		},
	}

	local Accents = {
		Rose = Color3.fromRGB(235, 94, 94),
		Blue = Color3.fromRGB(88, 148, 255),
		Violet = Color3.fromRGB(168, 120, 255),
		Green = Color3.fromRGB(72, 196, 140),
		Amber = Color3.fromRGB(198, 152, 96),
	}

	local PrimaryHues = {
		Rose = Color3.fromRGB(186, 104, 110),
		Blue = Color3.fromRGB(98, 140, 196),
		Violet = Color3.fromRGB(142, 116, 186),
		Green = Color3.fromRGB(86, 158, 128),
		Amber = Color3.fromRGB(186, 146, 92),
	}

	local PrimaryOrder = { "Slate", "Rose", "Blue", "Violet", "Green", "Amber" }
	local SurfaceKeys = {
		Window = true,
		Navigation = true,
		Page = true,
		Section = true,
		SectionStroke = true,
		Chip = true,
		Control = true,
		Muted = true,
	}

	local AccentOrder = { "Rose", "Blue", "Violet", "Green", "Amber" }
	local ThemeOrder = { "Dark", "Midnight", "Graphite" }
	local OpacityOrder = { "Solid", "Soft", "Glass" }

	local OpacityExtra = {
		Solid = 0,
		Soft = 0.12,
		Glass = 0.28,
	}

	local ScaleMin = 0.25
	local ScaleMax = 1.5

	local Current = {
		Theme = "Dark",
		Accent = "Rose",
		Custom = nil,
		Primary = "Slate",
		Opacity = "Solid",
		Scale = 1,
		NoticeCorner = "TopRight",
		FullMax = false,
	}

	local PaletteCache = nil

	local Loaded = false
	local Listeners = {}
	local Binds = {}
	local Notes = {}
	local ScaleTargets = {}
	local ScaleListeners = {}
	local PreviousAccent = Accents.Rose

	Theme.NoticeCorners = {
		TopLeft = {
			Anchor = Vector2.new(0, 0),
			Position = UDim2.new(0, 24, 0, 24),
			Bottom = false,
		},
		TopRight = {
			Anchor = Vector2.new(1, 0),
			Position = UDim2.new(1, -24, 0, 24),
			Bottom = false,
		},
		BottomLeft = {
			Anchor = Vector2.new(0, 1),
			Position = UDim2.new(0, 24, 1, -24),
			Bottom = true,
		},
		BottomRight = {
			Anchor = Vector2.new(1, 1),
			Position = UDim2.new(1, -24, 1, -24),
			Bottom = true,
		},
	}

	local ColorsClose = function(a, b)
		if typeof(a) ~= "Color3" or typeof(b) ~= "Color3" then
			return false
		end

		return math.abs(a.R - b.R) < 0.02 and math.abs(a.G - b.G) < 0.02 and math.abs(a.B - b.B) < 0.02
	end

	local Load = function()
		if Loaded then
			return
		end

		Loaded = true

		local ThemeName = Save:Get("Theme")
		local AccentName = Save:Get("Accent")
		local OpacityName = Save:Get("Opacity")
		local PrimaryName = Save:Get("Primary")

		if Themes[ThemeName] then
			Current.Theme = ThemeName
		end

		if Accents[AccentName] or AccentName == "Custom" then
			Current.Accent = AccentName
		end

		if OpacityExtra[OpacityName] ~= nil then
			Current.Opacity = OpacityName
		end

		if PrimaryName == "Slate" or PrimaryHues[PrimaryName] then
			Current.Primary = PrimaryName
		end

		local ScalePercent = Save:Get("Scale")

		if type(ScalePercent) == "number" then
			local Percent = math.clamp(math.floor(ScalePercent + 0.5), ScaleMin * 100, ScaleMax * 100)
			Current.Scale = Percent / 100

			if Percent ~= ScalePercent then
				Save:Set("Scale", Percent)
			end
		end

		local NoticeName = Save:Get("NoticeCorner")

		if type(NoticeName) == "string" and Theme.NoticeCorners[NoticeName] then
			Current.NoticeCorner = NoticeName
		end

		Current.FullMax = Save:Get("FullMax") == true

		if Current.Accent == "Custom" then
			Current.Custom = ColorRgb.UnpackRgb({
				R = Save:Get("AccentR"),
				G = Save:Get("AccentG"),
				B = Save:Get("AccentB"),
			}, Accents.Rose)
		end

		PreviousAccent = Theme.GetAccent()
	end

	Theme.GetAccent = function()
		Load()

		if Current.Accent == "Custom" and Current.Custom then
			return Current.Custom
		end

		return Accents[Current.Accent] or Accents.Rose
	end

	local TintSurface = function(base, primary)
		local Hue = select(1, primary:ToHSV())
		local _, Saturation, Value = base:ToHSV()
		local NextSaturation = math.clamp(Saturation * 0.4 + 0.16, 0.12, 0.36)

		return Color3.fromHSV(Hue, NextSaturation, Value)
	end

	Theme.GetPalette = function()
		Load()

		if PaletteCache then
			return PaletteCache
		end

		local Base = Themes[Current.Theme] or Themes.Dark
		local Primary = PrimaryHues[Current.Primary]

		if not Primary then
			PaletteCache = Base
			return Base
		end

		local Tinted = {}

		for key, value in Base do
			if SurfaceKeys[key] and typeof(value) == "Color3" then
				Tinted[key] = TintSurface(value, Primary)
			else
				Tinted[key] = value
			end
		end

		PaletteCache = Tinted
		return Tinted
	end

	Theme.GetOpacity = function()
		Load()

		return Current.Opacity
	end

	Theme.IsFullMax = function()
		Load()

		return Current.FullMax
	end

	Theme.SetFullMax = function(enabled, root)
		Load()

		local Next = enabled and true or false

		if Current.FullMax == Next then
			return
		end

		Current.FullMax = Next
		Save:Set("FullMax", Next)

		if Theme.ApplyScale then
			Theme.ApplyScale()
		end

		Theme.Apply(root)
	end

	Theme.Transparency = function(base)
		Load()

		return math.clamp(base + (OpacityExtra[Current.Opacity] or 0), 0, 0.85)
	end

	Theme.Listen = function(callback)
		Listeners[#Listeners + 1] = callback

		return function()
			for index = 1, #Listeners do
				if Listeners[index] == callback then
					table.remove(Listeners, index)
					break
				end
			end
		end
	end

	Theme.Bind = function(instance, role)
		Load()

		Binds[#Binds + 1] = {
			Instance = instance,
			Role = role,
		}

		local Palette = Theme.GetPalette()
		local Color = Palette[role]

		if Color then
			instance.BackgroundColor3 = Color
		end

		local TransparencyKey = role .. "Transparency"

		if Palette[TransparencyKey] ~= nil then
			instance.BackgroundTransparency = Theme.Transparency(Palette[TransparencyKey])
		end
	end

	Theme.BindStroke = function(instance)
		Load()

		Binds[#Binds + 1] = {
			Instance = instance,
			Role = "SectionStroke",
			Stroke = true,
		}

		instance.Color = Theme.GetPalette().SectionStroke
	end

	Theme.Note = function(instance, tween)
		Notes[#Notes + 1] = {
			Instance = instance,
			Tween = tween,
		}
	end

	local ApplyBinds = function()
		local Palette = Theme.GetPalette()

		for index = 1, #Binds do
			local Bind = Binds[index]
			local Instance = Bind.Instance

			if not Instance or not Instance.Parent then
				continue
			end

			if Bind.Stroke then
				Instance.Color = Palette.SectionStroke
				continue
			end

			local Color = Palette[Bind.Role]

			if Color then
				Instance.BackgroundColor3 = Color
			end

			local TransparencyKey = Bind.Role .. "Transparency"

			if Palette[TransparencyKey] ~= nil then
				Instance.BackgroundTransparency = Theme.Transparency(Palette[TransparencyKey])
			end
		end
	end

	local Retint = function(root, oldColor, newColor)
		if not root or ColorsClose(oldColor, newColor) then
			return
		end

		local List = root:GetDescendants()

		for index = 1, #List do
			local Item = List[index]

			if Item:GetAttribute("ThemeFixed") then
				continue
			end

			if Item:IsA("GuiObject") and ColorsClose(Item.BackgroundColor3, oldColor) then
				Item.BackgroundColor3 = newColor
			end

			if (Item:IsA("ImageLabel") or Item:IsA("ImageButton")) and ColorsClose(Item.ImageColor3, oldColor) then
				Item.ImageColor3 = newColor
			end
		end
	end

	local SyncTweens = function(newColor)
		for index = 1, #Notes do
			local Note = Notes[index]
			local Instance = Note.Instance

			if Instance and Instance.Parent and ColorsClose(Instance.BackgroundColor3, newColor) and Note.Tween then
				Note.Tween.SetProperty({
					BackgroundColor3 = newColor,
				})
			end
		end
	end

	Theme.Apply = function(root)
		Load()

		local NextAccent = Theme.GetAccent()

		ApplyBinds()
		Retint(root, PreviousAccent, NextAccent)
		SyncTweens(NextAccent)
		PreviousAccent = NextAccent

		for index = 1, #Listeners do
			Listeners[index]()
		end
	end

	Theme.SetTheme = function(name, root)
		Load()

		if not Themes[name] then
			return
		end

		Current.Theme = name
		PaletteCache = nil
		Save:Set("Theme", name)
		Theme.Apply(root)
	end

	Theme.SetPrimary = function(name, root)
		Load()

		if name ~= "Slate" and not PrimaryHues[name] then
			return
		end

		Current.Primary = name
		PaletteCache = nil
		Save:Set("Primary", name)
		Theme.Apply(root)
	end

	do
		local Width = 968
		local Height = 568
		local Edge = 8
		local Root = nil
		local Hooked = false
		local CameraConn = nil
		local FitWindow = nil
		local GuiService = game:GetService("GuiService")

		Theme.DesignWidth = Width
		Theme.DesignHeight = Height

		local InsetPadding = function()
			local TopLeft, BottomRight = GuiService:GetGuiInset()
			local PadX = Edge * 2
			local PadY = Edge * 2

			if typeof(TopLeft) == "Vector2" then
				PadX += TopLeft.X
				PadY += TopLeft.Y
			end

			if typeof(BottomRight) == "Vector2" then
				PadX += BottomRight.X
				PadY += BottomRight.Y
			end

			return PadX, PadY
		end

		local AvailableSize = function()
			local GuiSize = nil
			local CameraSize = nil

			if Root and Root.Parent then
				local Size = Root.AbsoluteSize

				if Size.X >= 50 and Size.Y >= 50 then
					GuiSize = Size
				end
			end

			local Camera = workspace.CurrentCamera

			if Camera then
				local Size = Camera.ViewportSize

				if Size.X >= 50 and Size.Y >= 50 then
					CameraSize = Size
				end
			end

			local Box = GuiSize or CameraSize

			if not Box then
				return nil
			end

			if GuiSize and CameraSize then
				Box = Vector2.new(math.min(GuiSize.X, CameraSize.X), math.min(GuiSize.Y, CameraSize.Y))
			end

			local PadX = Edge * 2
			local PadY = Edge * 2
			local Safe = Root and Root:IsA("ScreenGui") and Root.ScreenInsets ~= Enum.ScreenInsets.None

			if not Safe then
				PadX, PadY = InsetPadding()
			end

			return Vector2.new(math.max(50, Box.X - PadX), math.max(50, Box.Y - PadY))
		end

		local Applied = function()
			local Viewport = AvailableSize()

			if not Viewport then
				return Current.Scale
			end

			local Fit = math.min(Viewport.X / Width, Viewport.Y / Height)

			return math.min(Current.Scale, Fit)
		end

		local KeepOnScreen = function(window, pixelW, pixelH)
			local Parent = window.Parent

			if not Parent then
				return
			end

			local Bounds = Parent.AbsoluteSize

			if Bounds.X < 50 or Bounds.Y < 50 then
				return
			end

			local Position = window.Position
			local Anchor = window.AnchorPoint
			local Left = Position.X.Scale * Bounds.X + Position.X.Offset - Anchor.X * pixelW
			local Top = Position.Y.Scale * Bounds.Y + Position.Y.Offset - Anchor.Y * pixelH
			local NextLeft = math.clamp(Left, 0, math.max(0, Bounds.X - pixelW))
			local NextTop = math.clamp(Top, 0, math.max(0, Bounds.Y - pixelH))

			if NextLeft == Left and NextTop == Top then
				return
			end

			window.Position = UDim2.new(
				Position.X.Scale,
				NextLeft - Position.X.Scale * Bounds.X + Anchor.X * pixelW,
				Position.Y.Scale,
				NextTop - Position.Y.Scale * Bounds.Y + Anchor.Y * pixelH
			)
		end

		local Apply
		local HookCamera

		HookCamera = function(camera)
			if CameraConn then
				CameraConn:Disconnect()
				CameraConn = nil
			end

			if not camera then
				return
			end

			CameraConn = TrackInterfaceConnection(camera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
				Apply()
			end))
		end

		local HookViewport = function()
			if Hooked then
				return
			end

			Hooked = true
			HookCamera(workspace.CurrentCamera)
			TrackInterfaceConnection(workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
				HookCamera(workspace.CurrentCamera)
				Apply()
			end))
		end

		local WasFull = false
		local CompactAnchor = Vector2.new(0.5, 0.5)
		local CompactPosition = UDim2.fromScale(0.5, 0.5)

		Apply = function()
			local Scale = Applied()
			local Full = Current.FullMax

			for index = 1, #ScaleTargets do
				local Target = ScaleTargets[index]

				if Target.Parent then
					if Full and Target.Parent.Name == "DesignHost" then
						Target.Scale = 1
					else
						Target.Scale = Scale
					end
				end
			end

			if not FitWindow or not FitWindow.Parent then
				return
			end

			local Limit = FitWindow:FindFirstChildOfClass("UISizeConstraint")

			if Full then
				if not WasFull then
					CompactAnchor = FitWindow.AnchorPoint
					CompactPosition = FitWindow.Position
					WasFull = true
				end

				if Limit then
					Limit.MaxSize = Vector2.new(8192, 8192)
				end

				local Top = Vector2.new(0, 0)
				local Bottom = Vector2.new(0, 0)
				local Gui = FitWindow.Parent

				if Gui and Gui:IsA("ScreenGui") and Gui.ScreenInsets == Enum.ScreenInsets.None then
					Top, Bottom = GuiService:GetGuiInset()
				end

				FitWindow.AnchorPoint = Vector2.new(0, 0)
				FitWindow.Position = UDim2.fromOffset(Top.X, Top.Y)
				FitWindow.Size = UDim2.new(1, -(Top.X + Bottom.X), 1, -(Top.Y + Bottom.Y))

				return
			end

			if WasFull then
				WasFull = false
				FitWindow.AnchorPoint = CompactAnchor
				FitWindow.Position = CompactPosition
			end

			if Limit then
				Limit.MaxSize = Vector2.new(2048, 2048)
			end

			local PixelW = math.max(1, math.floor(Width * Scale + 0.5))
			local PixelH = math.max(1, math.floor(Height * Scale + 0.5))

			FitWindow.Size = UDim2.fromOffset(PixelW, PixelH)
			KeepOnScreen(FitWindow, PixelW, PixelH)
		end

		Theme.ApplyScale = Apply
		Theme.AppliedScale = Applied
		Theme.HookViewport = HookViewport

		Theme.BindFitWindow = function(window)
			FitWindow = window
			Apply()
		end

		Theme.UseFitRoot = function(screenGui)
			Root = screenGui
			HookViewport()

			if screenGui then
				TrackInterfaceConnection(screenGui:GetPropertyChangedSignal("AbsoluteSize"):Connect(Apply))
			end

			Apply()
			task.defer(Apply)
			task.delay(0.25, Apply)
		end
	end

	Theme.GetScale = function()
		Load()

		return Current.Scale
	end

	Theme.SetScale = function(scale)
		Load()

		local Percent = math.clamp(math.floor(scale * 100 + 0.5), ScaleMin * 100, ScaleMax * 100)

		Current.Scale = Percent / 100
		Save:Set("Scale", Percent)
		Theme.ApplyScale()

		for index = 1, #ScaleListeners do
			ScaleListeners[index]()
		end
	end

	Theme.ListenScale = function(callback)
		ScaleListeners[#ScaleListeners + 1] = callback

		return function()
			for index = 1, #ScaleListeners do
				if ScaleListeners[index] == callback then
					table.remove(ScaleListeners, index)
					break
				end
			end
		end
	end

	Theme.AttachScale = function(gui)
		Load()

		local Scale = Instance.new("UIScale")
		Scale.Name = "InterfaceScale"
		Scale.Scale = Theme.AppliedScale()
		Scale.Parent = gui
		ScaleTargets[#ScaleTargets + 1] = Scale
		Theme.HookViewport()
	end

	Theme.GetNoticeCorner = function()
		Load()

		return Current.NoticeCorner or "TopRight"
	end

	Theme.PlaceNoticeHost = function(host)
		local Spec = Theme.NoticeCorners[Current.NoticeCorner or "TopRight"] or Theme.NoticeCorners.TopRight

		host.AnchorPoint = Spec.Anchor
		host.Position = Spec.Position
	end

	Theme.SetNoticeCorner = function(name, root)
		Load()

		if not Theme.NoticeCorners[name] then
			return
		end

		Current.NoticeCorner = name
		Save:Set("NoticeCorner", name)

		if root then
			local Host = root:FindFirstChild("Notifications")

			if Host then
				Theme.PlaceNoticeHost(Host)
			end
		end

		if Theme.ReflowNotices and Theme.NoticeWindow then
			Theme.ReflowNotices(Theme.NoticeWindow)
		end
	end

	Theme.SetOpacity = function(name, root)
		Load()

		if OpacityExtra[name] == nil then
			return
		end

		Current.Opacity = name
		Save:Set("Opacity", name)
		Theme.Apply(root)
	end

	Theme.SetAccent = function(name, root)
		Load()

		if not Accents[name] then
			return
		end

		Current.Accent = name
		Current.Custom = nil
		Save:Set("Accent", name)
		Theme.Apply(root)
	end

	Theme.SetCustomAccent = function(color, root)
		Load()

		local Packed = ColorRgb.PackRgb(color)

		Current.Accent = "Custom"
		Current.Custom = ColorRgb.UnpackRgb(Packed, Accents.Rose)
		Save:Set("Accent", "Custom")
		Save:Set("AccentR", Packed.R)
		Save:Set("AccentG", Packed.G)
		Save:Set("AccentB", Packed.B)
		Theme.Apply(root)
	end

	Theme.Mount = function(page, screenGui, window)
		Load()

		local Refresh
		local VisibleChanged = nil
		local HoverKey = nil
		local HexInvalid = false
		local Cards = {}
		local HiddenContent = {}
		local Open = false
		local RestoreOnClose = true
		local FadeToken = 0
		local ActiveTween = nil

		local Panel = Instance.new("Frame")
		Panel.Name = "Settings"
		Panel.Visible = false
		Panel.Active = true
		Panel.BorderSizePixel = 0
		Panel.BackgroundTransparency = 0
		Panel.Size = UDim2.fromScale(1, 1)
		Panel.ZIndex = 20
		Panel.Parent = page

		local Content = Instance.new("CanvasGroup")
		Content.Name = "Content"
		Content.BackgroundTransparency = 1
		Content.BorderSizePixel = 0
		Content.Size = UDim2.fromScale(1, 1)
		Content.GroupTransparency = 1
		Content.ZIndex = 21
		Content.Parent = Panel

		local Header = Instance.new("Frame")
		Header.BackgroundTransparency = 1
		Header.BorderSizePixel = 0
		Header.Position = UDim2.fromOffset(20, 18)
		Header.Size = UDim2.new(1, -40, 0, 46)
		Header.ZIndex = 9
		Header.Parent = Content

		local HeaderText = Instance.new("TextLabel")
		HeaderText.BackgroundTransparency = 1
		HeaderText.FontFace = TitleFace
		HeaderText.Text = "Settings"
		HeaderText.TextSize = 22
		HeaderText.TextXAlignment = Enum.TextXAlignment.Left
		HeaderText.Size = UDim2.new(1, -92, 0, 24)
		HeaderText.ZIndex = 9
		HeaderText.Parent = Header

		local HeaderHint = Instance.new("TextLabel")
		HeaderHint.BackgroundTransparency = 1
		HeaderHint.FontFace = BodyFace
		HeaderHint.Text = "Theme, accent, window, layout, notices, shortcuts, saving, reset, and live sync."
		HeaderHint.TextSize = 16
		HeaderHint.TextXAlignment = Enum.TextXAlignment.Left
		HeaderHint.Position = UDim2.fromOffset(0, 24)
		HeaderHint.Size = UDim2.new(1, -92, 0, 18)
		HeaderHint.ZIndex = 9
		HeaderHint.Parent = Header

		local Close = Instance.new("TextButton")
		Close.Text = "Close"
		Close.FontFace = BodyFace
		Close.TextSize = 16
		Close.AutoButtonColor = false
		Close.AnchorPoint = Vector2.new(1, 0.5)
		Close.Position = UDim2.new(1, 0, 0.5, 0)
		Close.Size = UDim2.fromOffset(76, 32)
		Close.ZIndex = 9
		Close.Parent = Header

		local CloseCorner = Instance.new("UICorner")
		CloseCorner.CornerRadius = UDim.new(0, 8)
		CloseCorner.Parent = Close

		local CloseStroke = Instance.new("UIStroke")
		CloseStroke.Thickness = 1
		CloseStroke.Parent = Close

		local Scroll = Instance.new("ScrollingFrame")
		Scroll.Active = true
		Scroll.BackgroundTransparency = 1
		Scroll.BorderSizePixel = 0
		Scroll.Position = UDim2.fromOffset(20, 78)
		Scroll.Size = UDim2.new(1, -40, 1, -98)
		Scroll.CanvasSize = UDim2.new()
		Scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
		Scroll.ScrollBarThickness = 4
		Scroll.ScrollingDirection = Enum.ScrollingDirection.Y
		Scroll.ElasticBehavior = Enum.ElasticBehavior.Never
		Scroll.ZIndex = 9
		Scroll.Parent = Content

		local ScrollList = Instance.new("UIListLayout")
		ScrollList.FillDirection = Enum.FillDirection.Vertical
		ScrollList.SortOrder = Enum.SortOrder.LayoutOrder
		ScrollList.Padding = UDim.new(0, 12)
		ScrollList.Parent = Scroll

		local ScrollPad = Instance.new("UIPadding")
		ScrollPad.PaddingBottom = UDim.new(0, 8)
		ScrollPad.PaddingRight = UDim.new(0, 4)
		ScrollPad.Parent = Scroll

		local Columns = Instance.new("Frame")
		Columns.Name = "Columns"
		Columns.BackgroundTransparency = 1
		Columns.BorderSizePixel = 0
		Columns.Size = UDim2.new(1, 0, 0, 0)
		Columns.AutomaticSize = Enum.AutomaticSize.Y
		Columns.ZIndex = 9
		Columns.Parent = Scroll

		local ColumnsLayout = Instance.new("UIListLayout")
		ColumnsLayout.FillDirection = Enum.FillDirection.Horizontal
		ColumnsLayout.HorizontalAlignment = Enum.HorizontalAlignment.Left
		ColumnsLayout.VerticalAlignment = Enum.VerticalAlignment.Top
		ColumnsLayout.SortOrder = Enum.SortOrder.LayoutOrder
		ColumnsLayout.Padding = UDim.new(0, 12)
		ColumnsLayout.Parent = Columns

		local MakeColumn = function(order)
			local Column = Instance.new("Frame")
			Column.BackgroundTransparency = 1
			Column.BorderSizePixel = 0
			Column.Size = UDim2.new(0.5, -6, 0, 0)
			Column.AutomaticSize = Enum.AutomaticSize.Y
			Column.LayoutOrder = order
			Column.ZIndex = 9
			Column.Parent = Columns

			local Layout = Instance.new("UIListLayout")
			Layout.FillDirection = Enum.FillDirection.Vertical
			Layout.SortOrder = Enum.SortOrder.LayoutOrder
			Layout.Padding = UDim.new(0, 12)
			Layout.Parent = Column

			return Column
		end

		local LeftColumn = MakeColumn(1)
		local RightColumn = MakeColumn(2)

		local Card = function(title, body, order)
			local Frame = Instance.new("Frame")
			Frame.BorderSizePixel = 0
			Frame.Size = UDim2.new(1, 0, 0, 0)
			Frame.AutomaticSize = Enum.AutomaticSize.Y
			Frame.LayoutOrder = math.ceil(order / 2)
			Frame.ZIndex = 9
			Frame.Parent = order % 2 == 1 and LeftColumn or RightColumn

			local FrameCorner = Instance.new("UICorner")
			FrameCorner.CornerRadius = UDim.new(0, 12)
			FrameCorner.Parent = Frame

			local FrameStroke = Instance.new("UIStroke")
			FrameStroke.Thickness = 1
			FrameStroke.Parent = Frame

			local Pad = Instance.new("UIPadding")
			Pad.PaddingTop = UDim.new(0, 16)
			Pad.PaddingBottom = UDim.new(0, 16)
			Pad.PaddingLeft = UDim.new(0, 16)
			Pad.PaddingRight = UDim.new(0, 16)
			Pad.Parent = Frame

			local Layout = Instance.new("UIListLayout")
			Layout.FillDirection = Enum.FillDirection.Vertical
			Layout.SortOrder = Enum.SortOrder.LayoutOrder
			Layout.Padding = UDim.new(0, 12)
			Layout.Parent = Frame

			local Title = Instance.new("TextLabel")
			Title.BackgroundTransparency = 1
			Title.FontFace = TitleFace
			Title.Text = title
			Title.TextSize = 18
			Title.TextXAlignment = Enum.TextXAlignment.Left
			Title.Size = UDim2.new(1, 0, 0, 18)
			Title.LayoutOrder = 1
			Title.ZIndex = 10
			Title.Parent = Frame

			local Body = Instance.new("TextLabel")
			Body.BackgroundTransparency = 1
			Body.FontFace = BodyFace
			Body.Text = body
			Body.TextSize = 16
			Body.TextWrapped = true
			Body.TextXAlignment = Enum.TextXAlignment.Left
			Body.TextYAlignment = Enum.TextYAlignment.Top
			Body.Size = UDim2.new(1, 0, 0, 0)
			Body.AutomaticSize = Enum.AutomaticSize.Y
			Body.LayoutOrder = 2
			Body.ZIndex = 10
			Body.Parent = Frame

			Cards[#Cards + 1] = {
				Frame = Frame,
				Title = Title,
				Body = Body,
				Stroke = FrameStroke,
			}

			return Frame
		end

		local Row = function(parent, order, height, wrap)
			local Holder = Instance.new("Frame")
			Holder.BackgroundTransparency = 1
			Holder.BorderSizePixel = 0
			Holder.LayoutOrder = order
			Holder.ZIndex = 10
			Holder.Parent = parent

			local Layout = Instance.new("UIListLayout")
			Layout.FillDirection = Enum.FillDirection.Horizontal
			Layout.HorizontalFlex = Enum.UIFlexAlignment.Fill
			Layout.SortOrder = Enum.SortOrder.LayoutOrder
			Layout.Padding = UDim.new(0, 8)
			Layout.VerticalAlignment = Enum.VerticalAlignment.Center
			Layout.Parent = Holder

			if wrap then
				Holder.AutomaticSize = Enum.AutomaticSize.Y
				Holder.Size = UDim2.new(1, 0, 0, 0)
				Layout.Wraps = true
			else
				Holder.Size = UDim2.new(1, 0, 0, height)
			end

			return Holder
		end

		local FlexFill = function(item)
			local Flex = Instance.new("UIFlexItem")
			Flex.FlexMode = Enum.UIFlexMode.Fill
			Flex.Parent = item
		end

		local HitTargets = {}

		local RegisterHit = function(gui, key)
			HitTargets[#HitTargets + 1] = {
				Gui = gui,
				Key = key,
			}
		end

		local ThemeCard = Card("Theme", "How dark the window, sidebar, and panels are.", 1)
		local PrimaryCard = Card("Primary", "Tints the window, sidebar, and tab panels.", 2)
		local AccentCard = Card("Accent", "Used by toggles, sliders, tabs, and buttons.", 3)
		local OpacityCard = Card("Window", "How much of the game shows through the menu.", 4)

		local ThemeRow = Row(ThemeCard, 3, 40, true)
		local PrimaryRow = Row(PrimaryCard, 3, 40, true)
		local AccentRow = Row(AccentCard, 3, 40, true)
		local HexRow = Row(AccentCard, 4, 40)
		local OpacityRow = Row(OpacityCard, 3, 40, true)

		local ThemeButtons = {}
		local PrimaryButtons = {}
		local AccentButtons = {}
		local OpacityButtons = {}

		local ChoiceButton = function(parent, text, order, key)
			local Button = Instance.new("TextButton")
			Button.AutoButtonColor = false
			Button.ClipsDescendants = true
			Button.FontFace = BodyFace
			Button.Text = text
			Button.TextSize = 16
			Button.Size = UDim2.fromOffset(88, 40)
			Button.LayoutOrder = order
			Button.ZIndex = 10
			Button.Parent = parent

			local ButtonCorner = Instance.new("UICorner")
			ButtonCorner.CornerRadius = UDim.new(0, 8)
			ButtonCorner.Parent = Button

			local Stroke = Instance.new("UIStroke")
			Stroke.Thickness = 1
			Stroke.Parent = Button

			FlexFill(Button)
			RegisterHit(Button, key)

			return Button, Stroke
		end

		for index = 1, #ThemeOrder do
			local Name = ThemeOrder[index]
			local Button, Stroke = ChoiceButton(ThemeRow, Name, index, "theme:" .. Name)

			ThemeButtons[Name] = {
				Button = Button,
				Stroke = Stroke,
			}

			Button.MouseButton1Click:Connect(function()
				Theme.SetTheme(Name, screenGui)
			end)
		end

		for index = 1, #PrimaryOrder do
			local Name = PrimaryOrder[index]
			local Button, Stroke = ChoiceButton(PrimaryRow, "", index, "primary:" .. Name)
			Button.Text = ""

			local Dot = Instance.new("Frame")
			Dot.Active = false
			Dot.BorderSizePixel = 0
			Dot.BackgroundColor3 = PrimaryHues[Name] or Color3.fromRGB(148, 156, 168)
			Dot.AnchorPoint = Vector2.new(0, 0.5)
			Dot.Position = UDim2.new(0, 12, 0.5, 0)
			Dot.Size = UDim2.fromOffset(16, 16)
			Dot.ZIndex = 11
			Dot:SetAttribute("ThemeFixed", true)
			Dot.Parent = Button

			local DotCorner = Instance.new("UICorner")
			DotCorner.CornerRadius = UDim.new(1, 0)
			DotCorner.Parent = Dot

			local NameLabel = Instance.new("TextLabel")
			NameLabel.BackgroundTransparency = 1
			NameLabel.FontFace = BodyFace
			NameLabel.Text = Name
			NameLabel.TextSize = 16
			NameLabel.TextTruncate = Enum.TextTruncate.AtEnd
			NameLabel.TextXAlignment = Enum.TextXAlignment.Left
			NameLabel.AnchorPoint = Vector2.new(0, 0.5)
			NameLabel.Position = UDim2.new(0, 36, 0.5, 0)
			NameLabel.Size = UDim2.new(1, -44, 1, 0)
			NameLabel.ZIndex = 11
			NameLabel.Parent = Button

			PrimaryButtons[Name] = {
				Button = Button,
				Stroke = Stroke,
				Label = NameLabel,
			}

			Button.MouseButton1Click:Connect(function()
				Theme.SetPrimary(Name, screenGui)
			end)
		end

		for index = 1, #AccentOrder do
			local Name = AccentOrder[index]
			local Button, Stroke = ChoiceButton(AccentRow, "", index, "accent:" .. Name)
			Button.Text = ""

			local Dot = Instance.new("Frame")
			Dot.Active = false
			Dot.BorderSizePixel = 0
			Dot.BackgroundColor3 = Accents[Name]
			Dot.AnchorPoint = Vector2.new(0, 0.5)
			Dot.Position = UDim2.new(0, 12, 0.5, 0)
			Dot.Size = UDim2.fromOffset(16, 16)
			Dot.ZIndex = 11
			Dot:SetAttribute("ThemeFixed", true)
			Dot.Parent = Button

			local DotCorner = Instance.new("UICorner")
			DotCorner.CornerRadius = UDim.new(1, 0)
			DotCorner.Parent = Dot

			local NameLabel = Instance.new("TextLabel")
			NameLabel.BackgroundTransparency = 1
			NameLabel.FontFace = BodyFace
			NameLabel.Text = Name
			NameLabel.TextSize = 16
			NameLabel.TextTruncate = Enum.TextTruncate.AtEnd
			NameLabel.TextXAlignment = Enum.TextXAlignment.Left
			NameLabel.AnchorPoint = Vector2.new(0, 0.5)
			NameLabel.Position = UDim2.new(0, 36, 0.5, 0)
			NameLabel.Size = UDim2.new(1, -44, 1, 0)
			NameLabel.ZIndex = 11
			NameLabel.Parent = Button

			AccentButtons[Name] = {
				Button = Button,
				Stroke = Stroke,
				Label = NameLabel,
			}

			Button.MouseButton1Click:Connect(function()
				Theme.SetAccent(Name, screenGui)
			end)
		end

		local HexBox = Instance.new("TextBox")
		HexBox.PlaceholderText = "#EB5E5E"
		HexBox.Text = ""
		HexBox.ClearTextOnFocus = false
		HexBox.FontFace = BodyFace
		HexBox.TextSize = 16
		HexBox.TextXAlignment = Enum.TextXAlignment.Left
		HexBox.Size = UDim2.new(0, 120, 1, 0)
		HexBox.LayoutOrder = 1
		HexBox.ZIndex = 10
		HexBox:SetAttribute("ThemeFixed", true)
		HexBox.Parent = HexRow

		local HexPad = Instance.new("UIPadding")
		HexPad.PaddingLeft = UDim.new(0, 12)
		HexPad.Parent = HexBox

		local HexCorner = Instance.new("UICorner")
		HexCorner.CornerRadius = UDim.new(0, 8)
		HexCorner.Parent = HexBox

		local HexStroke = Instance.new("UIStroke")
		HexStroke.Thickness = 1
		HexStroke.Parent = HexBox

		FlexFill(HexBox)

		local ApplyHex = Instance.new("TextButton")
		ApplyHex.Text = "Apply"
		ApplyHex.AutoButtonColor = false
		ApplyHex.FontFace = BodyFace
		ApplyHex.TextSize = 16
		ApplyHex.Size = UDim2.fromOffset(88, 40)
		ApplyHex.LayoutOrder = 2
		ApplyHex.ZIndex = 10
		ApplyHex.Parent = HexRow

		local ApplyCorner = Instance.new("UICorner")
		ApplyCorner.CornerRadius = UDim.new(0, 8)
		ApplyCorner.Parent = ApplyHex

		RegisterHit(ApplyHex, "apply")
		RegisterHit(Close, "close")

		for index = 1, #OpacityOrder do
			local Name = OpacityOrder[index]
			local Button, Stroke = ChoiceButton(OpacityRow, Name, index, "opacity:" .. Name)

			OpacityButtons[Name] = {
				Button = Button,
				Stroke = Stroke,
			}

			Button.MouseButton1Click:Connect(function()
				Theme.SetOpacity(Name, screenGui)
			end)
		end

		local ShortcutsCard = Card(
			"Shortcuts",
			"Show or hide the menu. Same as the floating chip. Default: Right Control.",
			5
		)

		local MenuToggleRow = Row(ShortcutsCard, 3, 44)

		local MenuToggleRowLabel = Instance.new("TextLabel")
		MenuToggleRowLabel.BackgroundTransparency = 1
		MenuToggleRowLabel.FontFace = BodyFace
		MenuToggleRowLabel.Text = "Menu toggle"
		MenuToggleRowLabel.TextSize = 16
		MenuToggleRowLabel.TextXAlignment = Enum.TextXAlignment.Left
		MenuToggleRowLabel.Size = UDim2.new(1, -56, 1, 0)
		MenuToggleRowLabel.LayoutOrder = 1
		MenuToggleRowLabel.ZIndex = 10
		MenuToggleRowLabel.Parent = MenuToggleRow
		FlexFill(MenuToggleRowLabel)

		local ScaleCard = Card("Size", "Scales the menu from 25% to 150%. 100% is the normal size. A small screen shrinks it further so the menu still fits.", 6)
		local ScaleRow = Row(ScaleCard, 3, 40)
		local ScaleEditing = false
		local ScaleDragging = false

		local ScaleTrackHolder = Instance.new("Frame")
		ScaleTrackHolder.BackgroundTransparency = 1
		ScaleTrackHolder.BorderSizePixel = 0
		ScaleTrackHolder.Size = UDim2.new(1, 0, 1, 0)
		ScaleTrackHolder.LayoutOrder = 1
		ScaleTrackHolder.ZIndex = 10
		ScaleTrackHolder.Parent = ScaleRow
		FlexFill(ScaleTrackHolder)

		local ScaleTrack = Instance.new("Frame")
		ScaleTrack.BorderSizePixel = 0
		ScaleTrack.AnchorPoint = Vector2.new(0, 0.5)
		ScaleTrack.Position = UDim2.new(0, 8, 0.5, 0)
		ScaleTrack.Size = UDim2.new(1, -16, 0, 8)
		ScaleTrack.ZIndex = 10
		ScaleTrack.Parent = ScaleTrackHolder

		local ScaleTrackCorner = Instance.new("UICorner")
		ScaleTrackCorner.CornerRadius = UDim.new(1, 0)
		ScaleTrackCorner.Parent = ScaleTrack

		local ScaleFill = Instance.new("Frame")
		ScaleFill.BorderSizePixel = 0
		ScaleFill.Size = UDim2.new(0, 0, 1, 0)
		ScaleFill.ZIndex = 11
		ScaleFill.Parent = ScaleTrack

		local ScaleFillCorner = Instance.new("UICorner")
		ScaleFillCorner.CornerRadius = UDim.new(1, 0)
		ScaleFillCorner.Parent = ScaleFill

		local ScaleKnob = Instance.new("Frame")
		ScaleKnob.BorderSizePixel = 0
		ScaleKnob.AnchorPoint = Vector2.new(0.5, 0.5)
		ScaleKnob.Position = UDim2.new(0, 0, 0.5, 0)
		ScaleKnob.Size = UDim2.fromOffset(16, 16)
		ScaleKnob.ZIndex = 12
		ScaleKnob.Parent = ScaleTrack

		local ScaleKnobCorner = Instance.new("UICorner")
		ScaleKnobCorner.CornerRadius = UDim.new(1, 0)
		ScaleKnobCorner.Parent = ScaleKnob

		local ScaleHit = Instance.new("TextButton")
		ScaleHit.Text = ""
		ScaleHit.AutoButtonColor = false
		ScaleHit.BackgroundTransparency = 1
		ScaleHit.Size = UDim2.fromScale(1, 1)
		ScaleHit.ZIndex = 13
		ScaleHit.Parent = ScaleTrackHolder

		local ScaleBox = Instance.new("TextBox")
		ScaleBox.ClearTextOnFocus = false
		ScaleBox.FontFace = BodyFace
		ScaleBox.TextSize = 16
		ScaleBox.TextXAlignment = Enum.TextXAlignment.Center
		ScaleBox.PlaceholderText = "100"
		ScaleBox.Text = "100"
		ScaleBox.Size = UDim2.fromOffset(72, 40)
		ScaleBox.LayoutOrder = 2
		ScaleBox.ZIndex = 10
		ScaleBox.Parent = ScaleRow

		local ScaleBoxCorner = Instance.new("UICorner")
		ScaleBoxCorner.CornerRadius = UDim.new(0, 8)
		ScaleBoxCorner.Parent = ScaleBox

		local ScaleBoxStroke = Instance.new("UIStroke")
		ScaleBoxStroke.Thickness = 1
		ScaleBoxStroke.Parent = ScaleBox

		local ScalePercentFromX = function(x)
			local Width = ScaleTrack.AbsoluteSize.X

			if Width <= 0 then
				return 100
			end

			local Alpha = math.clamp((x - ScaleTrack.AbsolutePosition.X) / Width, 0, 1)
			local Span = ScaleMax * 100 - ScaleMin * 100

			return math.floor(ScaleMin * 100 + Alpha * Span + 0.5)
		end

		local HidePageContent = function()
			local Children = page:GetChildren()

			for index = 1, #Children do
				local Child = Children[index]

				if Child == Panel or not Child:IsA("GuiObject") then
					continue
				end

				if HiddenContent[Child] == nil then
					HiddenContent[Child] = Child.Visible
				end

				Child.Visible = false
			end
		end

		local ShowPageContent = function()
			local Pending = HiddenContent
			HiddenContent = {}

			for child, wasVisible in Pending do
				if child.Parent then
					child.Visible = wasVisible
				end
			end
		end

		local PlayFade = function(target, token)
			if ActiveTween then
				ActiveTween:Cancel()
				ActiveTween = nil
			end

			local Tween = TweenService:Create(Content, FadeInfo, {
				GroupTransparency = target,
			})
			ActiveTween = Tween

			Tween.Completed:Connect(function(state)
				if ActiveTween == Tween then
					ActiveTween = nil
				end

				if token ~= FadeToken or state ~= Enum.PlaybackState.Completed or target ~= 1 then
					return
				end

				Panel.Visible = false
				ShowPageContent()
			end)

			Tween:Play()
		end

		local SetVisible = function(visible)
			FadeToken += 1
			local Token = FadeToken

			if visible then
				HidePageContent()
				Panel.Visible = true
				PlayFade(0, Token)
			else
				PlayFade(1, Token)
			end

			if VisibleChanged then
				VisibleChanged(visible, RestoreOnClose)
			end
		end

		local ShortcutsLabels = {
			MenuToggleRowLabel,
		}

		local NoticeCard = Card("Notices", "Where notices show up. They stack out from that corner.", 7)
		local NoticeRow = Row(NoticeCard, 3, 68)
		local NoticeButtons = {}

		local NoticeLabel = Instance.new("TextLabel")
		NoticeLabel.BackgroundTransparency = 1
		NoticeLabel.FontFace = BodyFace
		NoticeLabel.Text = "Corner"
		NoticeLabel.TextSize = 16
		NoticeLabel.TextXAlignment = Enum.TextXAlignment.Left
		NoticeLabel.Size = UDim2.new(1, -72, 1, 0)
		NoticeLabel.LayoutOrder = 1
		NoticeLabel.ZIndex = 10
		NoticeLabel.Parent = NoticeRow
		FlexFill(NoticeLabel)

		local NoticeGrid = Instance.new("Frame")
		NoticeGrid.BackgroundTransparency = 1
		NoticeGrid.BorderSizePixel = 0
		NoticeGrid.Size = UDim2.fromOffset(62, 62)
		NoticeGrid.LayoutOrder = 2
		NoticeGrid.ZIndex = 10
		NoticeGrid.Parent = NoticeRow

		local NoticeGridLayout = Instance.new("UIGridLayout")
		NoticeGridLayout.CellPadding = UDim2.fromOffset(6, 6)
		NoticeGridLayout.CellSize = UDim2.fromOffset(28, 28)
		NoticeGridLayout.FillDirectionMaxCells = 2
		NoticeGridLayout.SortOrder = Enum.SortOrder.LayoutOrder
		NoticeGridLayout.Parent = NoticeGrid

		local NoticeOrder = {
			{ Name = "TopLeft", Anchor = Vector2.new(0, 0), Position = UDim2.fromOffset(6, 6) },
			{ Name = "TopRight", Anchor = Vector2.new(1, 0), Position = UDim2.new(1, -6, 0, 6) },
			{ Name = "BottomLeft", Anchor = Vector2.new(0, 1), Position = UDim2.new(0, 6, 1, -6) },
			{ Name = "BottomRight", Anchor = Vector2.new(1, 1), Position = UDim2.new(1, -6, 1, -6) },
		}

		for index = 1, #NoticeOrder do
			local Entry = NoticeOrder[index]
			local Button = Instance.new("TextButton")
			Button.AutoButtonColor = false
			Button.Text = ""
			Button.Size = UDim2.fromOffset(28, 28)
			Button.LayoutOrder = index
			Button.ZIndex = 10
			Button.Parent = NoticeGrid

			local ButtonCorner = Instance.new("UICorner")
			ButtonCorner.CornerRadius = UDim.new(0, 8)
			ButtonCorner.Parent = Button

			local Stroke = Instance.new("UIStroke")
			Stroke.Thickness = 1
			Stroke.Parent = Button

			local Dot = Instance.new("Frame")
			Dot.Active = false
			Dot.BorderSizePixel = 0
			Dot.AnchorPoint = Entry.Anchor
			Dot.Position = Entry.Position
			Dot.Size = UDim2.fromOffset(6, 6)
			Dot.ZIndex = 11
			Dot.Parent = Button

			local DotCorner = Instance.new("UICorner")
			DotCorner.CornerRadius = UDim.new(1, 0)
			DotCorner.Parent = Dot

			NoticeButtons[Entry.Name] = {
				Button = Button,
				Stroke = Stroke,
				Dot = Dot,
			}

			RegisterHit(Button, "notice:" .. Entry.Name)

			Button.MouseButton1Click:Connect(function()
				Theme.SetNoticeCorner(Entry.Name, screenGui)
				Refresh()
			end)
		end

		LoadAutoSave()

		local SaveNoted = false

		local SaveCard = Card("Save", "Controls save as you change them. Menu colors always save. Reset puts every feature back to its default.", 8)

		local AutoRow = Row(SaveCard, 3, 40)

		local AutoLabel = Instance.new("TextLabel")
		AutoLabel.BackgroundTransparency = 1
		AutoLabel.FontFace = BodyFace
		AutoLabel.Text = "Auto Save"
		AutoLabel.TextSize = 16
		AutoLabel.TextXAlignment = Enum.TextXAlignment.Left
		AutoLabel.Size = UDim2.new(1, 0, 1, 0)
		AutoLabel.LayoutOrder = 1
		AutoLabel.ZIndex = 10
		AutoLabel.Parent = AutoRow
		FlexFill(AutoLabel)

		local AutoButton = Instance.new("TextButton")
		AutoButton.AutoButtonColor = false
		AutoButton.FontFace = BodyFace
		AutoButton.Text = "Off"
		AutoButton.TextSize = 16
		AutoButton.Size = UDim2.fromOffset(88, 40)
		AutoButton.LayoutOrder = 2
		AutoButton.ZIndex = 10
		AutoButton.Parent = AutoRow

		local AutoCorner = Instance.new("UICorner")
		AutoCorner.CornerRadius = UDim.new(0, 8)
		AutoCorner.Parent = AutoButton

		local AutoStroke = Instance.new("UIStroke")
		AutoStroke.Thickness = 1
		AutoStroke.Parent = AutoButton

		local AutoFlex = Instance.new("UIFlexItem")
		AutoFlex.FlexMode = Enum.UIFlexMode.None
		AutoFlex.Parent = AutoButton
		RegisterHit(AutoButton, "autosave")

		local SaveNowRow = Row(SaveCard, 4, 40)

		local SaveNowLabel = Instance.new("TextLabel")
		SaveNowLabel.BackgroundTransparency = 1
		SaveNowLabel.FontFace = BodyFace
		SaveNowLabel.Text = "Save now"
		SaveNowLabel.TextSize = 16
		SaveNowLabel.TextXAlignment = Enum.TextXAlignment.Left
		SaveNowLabel.Size = UDim2.new(1, 0, 1, 0)
		SaveNowLabel.LayoutOrder = 1
		SaveNowLabel.ZIndex = 10
		SaveNowLabel.Parent = SaveNowRow
		FlexFill(SaveNowLabel)

		local SaveNowButton = Instance.new("TextButton")
		SaveNowButton.AutoButtonColor = false
		SaveNowButton.FontFace = BodyFace
		SaveNowButton.Text = "Save"
		SaveNowButton.TextSize = 16
		SaveNowButton.Size = UDim2.fromOffset(88, 40)
		SaveNowButton.LayoutOrder = 2
		SaveNowButton.ZIndex = 10
		SaveNowButton.Parent = SaveNowRow

		local SaveNowCorner = Instance.new("UICorner")
		SaveNowCorner.CornerRadius = UDim.new(0, 8)
		SaveNowCorner.Parent = SaveNowButton

		local SaveNowFlex = Instance.new("UIFlexItem")
		SaveNowFlex.FlexMode = Enum.UIFlexMode.None
		SaveNowFlex.Parent = SaveNowButton
		RegisterHit(SaveNowButton, "savenow")

		local ResetNoted = false
		local ResetRow = Row(SaveCard, 5, 40)

		local ResetLabel = Instance.new("TextLabel")
		ResetLabel.BackgroundTransparency = 1
		ResetLabel.FontFace = BodyFace
		ResetLabel.Text = "Reset script"
		ResetLabel.TextSize = 16
		ResetLabel.TextXAlignment = Enum.TextXAlignment.Left
		ResetLabel.Size = UDim2.new(1, 0, 1, 0)
		ResetLabel.LayoutOrder = 1
		ResetLabel.ZIndex = 10
		ResetLabel.Parent = ResetRow
		FlexFill(ResetLabel)

		local ResetButton = Instance.new("TextButton")
		ResetButton.AutoButtonColor = false
		ResetButton.FontFace = BodyFace
		ResetButton.Text = "Reset"
		ResetButton.TextSize = 16
		ResetButton.Size = UDim2.fromOffset(88, 40)
		ResetButton.LayoutOrder = 2
		ResetButton.ZIndex = 10
		ResetButton.Parent = ResetRow

		local ResetCorner = Instance.new("UICorner")
		ResetCorner.CornerRadius = UDim.new(0, 8)
		ResetCorner.Parent = ResetButton

		local ResetFlex = Instance.new("UIFlexItem")
		ResetFlex.FlexMode = Enum.UIFlexMode.None
		ResetFlex.Parent = ResetButton
		RegisterHit(ResetButton, "resetscript")

		local SaveStatus = Instance.new("TextLabel")
		SaveStatus.BackgroundTransparency = 1
		SaveStatus.FontFace = BodyFace
		SaveStatus.Text = "Changes write as you edit them."
		SaveStatus.TextSize = 16
		SaveStatus.TextWrapped = true
		SaveStatus.TextXAlignment = Enum.TextXAlignment.Left
		SaveStatus.TextYAlignment = Enum.TextYAlignment.Top
		SaveStatus.Size = UDim2.new(1, 0, 0, 0)
		SaveStatus.AutomaticSize = Enum.AutomaticSize.Y
		SaveStatus.LayoutOrder = 6
		SaveStatus.ZIndex = 10
		SaveStatus.Parent = SaveCard

		AutoButton.MouseButton1Click:Connect(function()
			SetAutoSave(not AutoSaveOn)
		end)

		SaveNowButton.MouseButton1Click:Connect(function()
			if not StateStore or type(StateStore.Flush) ~= "function" then
				return
			end

			SaveFeatureConfig()
			SaveNoted = true
			Refresh()

			task.delay(1.2, function()
				SaveNoted = false

				if Panel.Parent then
					Refresh()
				end
			end)
		end)

		ResetButton.MouseButton1Click:Connect(function()
			if not window or type(Save.ResetWindow) ~= "function" then
				return
			end

			Save.ResetWindow(window)
			ResetNoted = true
			Refresh()

			task.delay(1.2, function()
				ResetNoted = false

				if Panel.Parent then
					Refresh()
				end
			end)
		end)

		local LiveEnabled = false
		local LiveUrlEditing = false
		local LiveEnabledChanged = nil
		local LiveUrlChanged = nil

		local LayoutCard = Card("Layout", "Window keeps the sidebar. Full uses the whole screen, with tabs across the top and up to three columns.", 10)
		local LayoutRow = Row(LayoutCard, 3, 40, true)
		local LayoutButtons = {}

		local LayoutNames = { "Window", "Full" }

		for index = 1, #LayoutNames do
			local Name = LayoutNames[index]
			local Button, Stroke = ChoiceButton(LayoutRow, Name, index, "layout:" .. Name)

			LayoutButtons[Name] = {
				Button = Button,
				Stroke = Stroke,
			}

			Button.MouseButton1Click:Connect(function()
				Theme.SetFullMax(Name == "Full", screenGui)
			end)
		end

		local LiveCard = Card("Live", "Edit these settings from the panel while you are in game. The menu updates when the panel does.", 9)
		local SyncRow = Row(LiveCard, 3, 40)

		local SyncLabel = Instance.new("TextLabel")
		SyncLabel.BackgroundTransparency = 1
		SyncLabel.FontFace = BodyFace
		SyncLabel.Text = "Live Sync"
		SyncLabel.TextSize = 16
		SyncLabel.TextXAlignment = Enum.TextXAlignment.Left
		SyncLabel.Size = UDim2.new(1, 0, 1, 0)
		SyncLabel.LayoutOrder = 1
		SyncLabel.ZIndex = 10
		SyncLabel.Parent = SyncRow
		FlexFill(SyncLabel)

		local SyncButton = Instance.new("TextButton")
		SyncButton.AutoButtonColor = false
		SyncButton.FontFace = BodyFace
		SyncButton.Text = "Off"
		SyncButton.TextSize = 16
		SyncButton.Size = UDim2.fromOffset(88, 40)
		SyncButton.LayoutOrder = 2
		SyncButton.ZIndex = 10
		SyncButton.Parent = SyncRow

		local SyncCorner = Instance.new("UICorner")
		SyncCorner.CornerRadius = UDim.new(0, 8)
		SyncCorner.Parent = SyncButton

		local SyncStroke = Instance.new("UIStroke")
		SyncStroke.Thickness = 1
		SyncStroke.Parent = SyncButton

		local SyncFlex = Instance.new("UIFlexItem")
		SyncFlex.FlexMode = Enum.UIFlexMode.None
		SyncFlex.Parent = SyncButton
		RegisterHit(SyncButton, "live")

		local UrlRow = Row(LiveCard, 4, 40)

		local UrlBox = Instance.new("TextBox")
		UrlBox.PlaceholderText = "Panel URL"
		UrlBox.Text = ""
		UrlBox.ClearTextOnFocus = false
		UrlBox.FontFace = BodyFace
		UrlBox.TextSize = 16
		UrlBox.TextXAlignment = Enum.TextXAlignment.Left
		UrlBox.Size = UDim2.new(1, 0, 1, 0)
		UrlBox.LayoutOrder = 1
		UrlBox.ZIndex = 10
		UrlBox:SetAttribute("ThemeFixed", true)
		UrlBox.Parent = UrlRow

		local UrlPad = Instance.new("UIPadding")
		UrlPad.PaddingLeft = UDim.new(0, 12)
		UrlPad.PaddingRight = UDim.new(0, 12)
		UrlPad.Parent = UrlBox

		local UrlCorner = Instance.new("UICorner")
		UrlCorner.CornerRadius = UDim.new(0, 8)
		UrlCorner.Parent = UrlBox

		local UrlStroke = Instance.new("UIStroke")
		UrlStroke.Thickness = 1
		UrlStroke.Parent = UrlBox
		FlexFill(UrlBox)

		local Status = Instance.new("TextLabel")
		Status.BackgroundTransparency = 1
		Status.FontFace = BodyFace
		Status.Text = "Live sync is off."
		Status.TextSize = 16
		Status.TextWrapped = true
		Status.TextXAlignment = Enum.TextXAlignment.Left
		Status.TextYAlignment = Enum.TextYAlignment.Top
		Status.Size = UDim2.new(1, 0, 0, 0)
		Status.AutomaticSize = Enum.AutomaticSize.Y
		Status.LayoutOrder = 5
		Status.ZIndex = 10
		Status.Parent = LiveCard

		SyncButton.MouseButton1Click:Connect(function()
			LiveEnabled = not LiveEnabled
			Refresh()

			if LiveEnabledChanged then
				LiveEnabledChanged(LiveEnabled)
			end
		end)

		UrlBox.Focused:Connect(function()
			LiveUrlEditing = true
		end)

		UrlBox.FocusLost:Connect(function()
			LiveUrlEditing = false

			if LiveUrlChanged then
				LiveUrlChanged(UrlBox.Text)
			end
		end)

		local PaintChoice = function(button, stroke, label, selected, hovered, palette, accent)
			local Well = palette.Window:Lerp(palette.Page, 0.42)
			local Fill = Well
			local TextColor = palette.Text:Lerp(palette.Muted, 0.35)

			if selected then
				Fill = accent:Lerp(Well, 0.9)
				TextColor = accent:Lerp(palette.Text, 0.5)
			elseif hovered then
				Fill = Well:Lerp(palette.Text, 0.06)
				TextColor = palette.Text
			end

			button.BackgroundColor3 = Fill
			button.BackgroundTransparency = Theme.Transparency(0.22)
			button.TextColor3 = TextColor
			stroke.Transparency = 1

			if label then
				label.TextColor3 = TextColor
			end
		end

		Refresh = function()
			local Palette = Theme.GetPalette()
			local Accent = Theme.GetAccent()

			Panel.BackgroundColor3 = Palette.Page
			Panel.BackgroundTransparency = 1
			HeaderText.TextColor3 = Palette.Text
			HeaderHint.TextColor3 = Palette.Text:Lerp(Palette.Muted, 0.45)
			Close.BackgroundTransparency = 1
			Close.TextColor3 = HoverKey == "close" and Accent or Palette.Text:Lerp(Palette.Muted, 0.35)
			CloseStroke.Transparency = 1
			HexBox.TextColor3 = Palette.Text
			HexBox.BackgroundColor3 = HexInvalid and Color3.fromRGB(92, 46, 52) or Palette.Window:Lerp(Palette.Page, 0.35)
			HexBox.BackgroundTransparency = Theme.Transparency(0.22)
			HexStroke.Transparency = 1
			ApplyHex.BackgroundColor3 = Accent
			ApplyHex.BackgroundTransparency = Theme.Transparency(HoverKey == "apply" and 0.12 or 0)
			ApplyHex.TextColor3 = Color3.fromRGB(255, 255, 255)

			for index = 1, #Cards do
				local Entry = Cards[index]
				Entry.Frame.BackgroundColor3 = Palette.Section
				Entry.Frame.BackgroundTransparency = Theme.Transparency(Palette.SectionTransparency)
				Entry.Title.TextColor3 = Palette.Text
				Entry.Body.TextColor3 = Palette.Text:Lerp(Palette.Muted, 0.45)
				Entry.Stroke.Color = Palette.SectionStroke
				Entry.Stroke.Transparency = 0
			end

			for index = 1, #ShortcutsLabels do
				ShortcutsLabels[index].TextColor3 = Palette.Text
			end

			for name, Entry in ThemeButtons do
				PaintChoice(Entry.Button, Entry.Stroke, nil, name == Current.Theme, HoverKey == "theme:" .. name, Palette, Accent)
			end

			for name, Entry in PrimaryButtons do
				PaintChoice(Entry.Button, Entry.Stroke, Entry.Label, name == Current.Primary, HoverKey == "primary:" .. name, Palette, Accent)
			end

			for name, Entry in AccentButtons do
				PaintChoice(Entry.Button, Entry.Stroke, Entry.Label, name == Current.Accent, HoverKey == "accent:" .. name, Palette, Accent)
			end

			for name, Entry in OpacityButtons do
				PaintChoice(Entry.Button, Entry.Stroke, nil, name == Current.Opacity, HoverKey == "opacity:" .. name, Palette, Accent)
			end

			for name, Entry in LayoutButtons do
				local Selected = (name == "Full") == Current.FullMax

				PaintChoice(Entry.Button, Entry.Stroke, nil, Selected, HoverKey == "layout:" .. name, Palette, Accent)
			end

			NoticeLabel.TextColor3 = Palette.Text

			for name, Entry in NoticeButtons do
				local Selected = name == Current.NoticeCorner

				PaintChoice(Entry.Button, Entry.Stroke, nil, Selected, HoverKey == "notice:" .. name, Palette, Accent)
				Entry.Dot.BackgroundColor3 = Selected and Accent or Palette.Muted
				Entry.Dot.BackgroundTransparency = Selected and 0 or 0.45

				if Selected then
					local Well = Palette.Window:Lerp(Palette.Page, 0.42)
					Entry.Button.BackgroundColor3 = Accent:Lerp(Well, 0.62)
				end
			end

			local ScaleAlpha = (Current.Scale - ScaleMin) / (ScaleMax - ScaleMin)

			ScaleTrack.BackgroundColor3 = Palette.Control
			ScaleTrack.BackgroundTransparency = Theme.Transparency(0.35)
			ScaleFill.BackgroundColor3 = Accent
			ScaleFill.Size = UDim2.new(ScaleAlpha, 0, 1, 0)
			ScaleKnob.BackgroundColor3 = Palette.Text
			ScaleKnob.Position = UDim2.new(ScaleAlpha, 0, 0.5, 0)
			ScaleBox.TextColor3 = Palette.Text
			ScaleBox.BackgroundColor3 = Palette.Window:Lerp(Palette.Page, 0.35)
			ScaleBox.BackgroundTransparency = Theme.Transparency(0.22)
			ScaleBoxStroke.Color = Palette.SectionStroke
			ScaleBoxStroke.Transparency = 0.35

			if not ScaleEditing then
				ScaleBox.Text = tostring(math.floor(Current.Scale * 100 + 0.5)) .. "%"
			end

			AutoLabel.TextColor3 = Palette.Text
			SaveNowLabel.TextColor3 = Palette.Text
			ResetLabel.TextColor3 = Palette.Text
			AutoButton.Text = AutoSaveOn and "On" or "Off"
			PaintChoice(AutoButton, AutoStroke, nil, AutoSaveOn, HoverKey == "autosave", Palette, Accent)
			SaveNowButton.BackgroundColor3 = Accent
			SaveNowButton.BackgroundTransparency = Theme.Transparency(HoverKey == "savenow" and 0.12 or 0)
			SaveNowButton.TextColor3 = Color3.fromRGB(255, 255, 255)
			ResetButton.BackgroundColor3 = Accent
			ResetButton.BackgroundTransparency = Theme.Transparency(HoverKey == "resetscript" and 0.12 or 0)
			ResetButton.TextColor3 = Color3.fromRGB(255, 255, 255)
			SaveStatus.TextColor3 = Palette.Text:Lerp(Palette.Muted, 0.45)

			if ResetNoted then
				SaveStatus.Text = "Features are back to default."
			elseif SaveNoted then
				SaveStatus.Text = "Saved."
			elseif AutoSaveOn then
				SaveStatus.Text = "Changes write as you edit them."
			else
				SaveStatus.Text = "Changes last until you leave, unless you press Save."
			end

			SyncLabel.TextColor3 = Palette.Text
			Status.TextColor3 = Palette.Text:Lerp(Palette.Muted, 0.45)
			SyncButton.Text = LiveEnabled and "On" or "Off"
			PaintChoice(SyncButton, SyncStroke, nil, LiveEnabled, HoverKey == "live", Palette, Accent)
			UrlBox.TextColor3 = Palette.Text
			UrlBox.PlaceholderColor3 = Palette.Muted
			UrlBox.BackgroundColor3 = Palette.Window:Lerp(Palette.Page, 0.35)
			UrlBox.BackgroundTransparency = Theme.Transparency(0.22)
			UrlStroke.Color = Palette.SectionStroke
			UrlStroke.Transparency = 0.35

			if Current.Accent == "Custom" and Current.Custom then
				HexBox.Text = ColorRgb.FormatHex(Current.Custom)
			end
		end

		local Contains = function(gui, x, y)
			local Origin = gui.AbsolutePosition
			local Size = gui.AbsoluteSize

			return x >= Origin.X and y >= Origin.Y and x <= Origin.X + Size.X and y <= Origin.Y + Size.Y
		end

		local SyncHover = function(x, y)
			local Next = nil

			if Panel.Visible then
				local BestArea = math.huge

				for index = 1, #HitTargets do
					local Hit = HitTargets[index]
					local Gui = Hit.Gui

					if not Gui.Visible then
						continue
					end

					if Gui:IsDescendantOf(Scroll) and not Contains(Scroll, x, y) then
						continue
					end

					if not Contains(Gui, x, y) then
						continue
					end

					local Area = Gui.AbsoluteSize.X * Gui.AbsoluteSize.Y

					if Area < BestArea then
						BestArea = Area
						Next = Hit.Key
					end
				end
			end

			if Next == HoverKey then
				return
			end

			HoverKey = Next
			Refresh()
		end

		local PointerX = nil
		local PointerY = nil

		local ResyncHover = function()
			if not PointerX then
				return
			end

			SyncHover(PointerX, PointerY)
		end

		local HoverInput = TrackInterfaceConnection(UserInputService.InputChanged:Connect(function(input)
			if input.UserInputType ~= Enum.UserInputType.MouseMovement and input.UserInputType ~= Enum.UserInputType.Touch then
				return
			end

			PointerX = input.Position.X
			PointerY = input.Position.Y
			SyncHover(PointerX, PointerY)

			if not ScaleDragging then
				return
			end

			Theme.SetScale(ScalePercentFromX(input.Position.X) / 100)
			Refresh()
		end))

		local ScaleEndInput = TrackInterfaceConnection(UserInputService.InputEnded:Connect(function(input)
			if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then
				return
			end

			ScaleDragging = false
		end))

		ScaleHit.InputBegan:Connect(function(input)
			if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then
				return
			end

			ScaleDragging = true
			Theme.SetScale(ScalePercentFromX(input.Position.X) / 100)
			Refresh()
		end)

		ScaleBox.Focused:Connect(function()
			ScaleEditing = true
			ScaleBox.Text = tostring(math.floor(Current.Scale * 100 + 0.5))
			ScaleBox.CursorPosition = #ScaleBox.Text + 1
		end)

		ScaleBox.FocusLost:Connect(function()
			ScaleEditing = false

			local Number = tonumber((ScaleBox.Text:gsub("[^%d%.]", "")))

			if Number then
				Theme.SetScale(Number / 100)
			end

			Refresh()
		end)

		Panel.Destroying:Connect(function()
			HoverInput:Disconnect()
			ScaleEndInput:Disconnect()
		end)

		Scroll:GetPropertyChangedSignal("CanvasPosition"):Connect(ResyncHover)

		Panel:GetPropertyChangedSignal("Visible"):Connect(function()
			ResyncHover()

			if not Panel.Visible then
				return
			end

			task.defer(ResyncHover)
		end)

		ApplyHex.MouseButton1Click:Connect(function()
			local Color = ColorRgb.ParseHex(HexBox.Text)

			if not Color then
				HexInvalid = true
				Refresh()
				task.delay(0.7, function()
					HexInvalid = false
					Refresh()
				end)
				return
			end

			HexInvalid = false
			Theme.SetCustomAccent(Color, screenGui)
		end)

		Close.MouseButton1Click:Connect(function()
			if not Open then
				return
			end

			Open = false
			RestoreOnClose = true
			SetVisible(false)
		end)

		local OnAutoSave = function()
			Refresh()
		end

		AutoSaveListeners[#AutoSaveListeners + 1] = OnAutoSave

		Panel.Destroying:Connect(function()
			for index = 1, #AutoSaveListeners do
				if AutoSaveListeners[index] == OnAutoSave then
					table.remove(AutoSaveListeners, index)
					return
				end
			end
		end)

		Theme.Listen(Refresh)
		Refresh()

		return {
			MenuToggleRow = MenuToggleRow,
			Toggle = function()
				Open = not Open
				RestoreOnClose = true
				SetVisible(Open)
			end,
			IsOpen = function()
				return Open
			end,
			Close = function(restore)
				if not Open then
					return
				end

				Open = false
				RestoreOnClose = restore ~= false
				SetVisible(false)
			end,
			OnVisible = function(callback)
				VisibleChanged = callback
			end,
			Live = {
				SetEnabled = function(on)
					LiveEnabled = on == true
					Refresh()
				end,
				SetUrl = function(text)
					if LiveUrlEditing then
						return
					end

					UrlBox.Text = type(text) == "string" and text or ""
				end,
				SetStatus = function(text)
					Status.Text = tostring(text or "")
				end,
				OnEnabled = function(callback)
					LiveEnabledChanged = callback
				end,
				OnUrl = function(callback)
					LiveUrlChanged = callback
				end,
			},
		}
	end

	local LayoutScale = function(gui)
		local Current = gui

		while Current do
			if Current:IsA("GuiObject") then
				local Scale = Current:FindFirstChild("InterfaceScale")

				if Scale and Scale:IsA("UIScale") and Scale.Scale > 0 then
					return Scale.Scale
				end
			end

			Current = Current.Parent
		end

		return 1
	end

	local LayoutOffset = function(gui, pixels)
		return pixels / LayoutScale(gui)
	end

	local ApplyActionLockConfig = function(config)
		local Reason = config.LockReason

		if type(Reason) == "string" and Reason ~= "" then
			config.Locked = true
		end

		config.Locked = config.Locked == true
	end

	local ActionRowTitleFont = Font.new("rbxasset://fonts/families/SourceSansPro.json", Enum.FontWeight.SemiBold, Enum.FontStyle.Normal)
	local ActionRowTitleTextSize = 14
	local ActionRowTitleLineHeight = 18
	local ActionRowTitleLeftInset = 12
	local ActionRowTitleRightInset = 12
	local ActionRowFieldControlWidth = 128
	local ActionRowButtonControlWidth = 97
	local ActionRowToggleControlWidth = 30
	local ActionRowSliderTrackGap = 8
	local ActionRowSliderMinTrack = 72
	local ActionRowSliderValueMinWidth = 36
	local ActionRowModeSegmentHeight = 28
	local ActionsListLayoutPadding = 4
	-- Inter-label gutter = ActionsListLayoutPadding + LabelGroupBetweenGap + ActionsListLayoutPadding (list items: last row, gap, next header).
	local LabelGroupBetweenGap = 0
	local LabelGroupCardBottomPaddingMid = 6
	local LabelGroupCardBottomPadding = 12

	local MaxLayoutOrderForLabel = function(labelObject)
		local MaxOrder = labelObject.LabelHeaderLayoutOrder or 0

		for ActionIndex = 1, #labelObject.Actions do
			local ActionObject = labelObject.Actions[ActionIndex]
			local Refs = ActionObject.References

			if not Refs then
				continue
			end

			for RefIndex = 1, 8 do
				local Root = Refs[RefIndex]

				if not Root then
					break
				end

				if Root:IsA("GuiObject") then
					local Order = Root.LayoutOrder or 0

					if Order > MaxOrder then
						MaxOrder = Order
					end
				end
			end
		end

		return MaxOrder
	end

	local CollectLabelActionRoots = function(labelObject, actionsHost)
		local Roots = {}
		local Seen = {}

		for ActionIndex = 1, #labelObject.Actions do
			local ActionObject = labelObject.Actions[ActionIndex]
			local Refs = ActionObject.References

			if not Refs then
				continue
			end

			for RefIndex = 1, 8 do
				local Root = Refs[RefIndex]

				if not Root then
					break
				end

				if not Root:IsA("GuiObject") or Root.Parent ~= actionsHost then
					continue
				end

				if Seen[Root] then
					continue
				end

				Seen[Root] = true
				Roots[#Roots + 1] = Root
			end
		end

		table.sort(Roots, function(Left, Right)
			return (Left.LayoutOrder or 0) < (Right.LayoutOrder or 0)
		end)

		return Roots
	end

	local RelayoutSectionOptionLabelOrders = function(sectionOption)
		local Labels = sectionOption.Labels

		if #Labels < 1 then
			return
		end

		local ActionsHost = sectionOption.References["Actions"]
		local Base = 0

		for LabelIndex = 1, #Labels do
			local HeaderOrder = Labels[LabelIndex].LabelHeaderLayoutOrder

			if not HeaderOrder then
				local Header = Labels[LabelIndex].References["ActionLabel"]

				if Header then
					HeaderOrder = Header.LayoutOrder
				end
			end

			if HeaderOrder and HeaderOrder >= 1000 then
				local OrderBase = math.floor(HeaderOrder / 1000) * 1000

				if OrderBase > Base then
					Base = OrderBase
				end
			end
		end

		local Slot = 0

		for LabelIndex = 1, #Labels do
			local Label = Labels[LabelIndex]
			local Header = Label.References["ActionLabel"]

			if not Header then
				continue
			end

			Slot += 1
			Header.LayoutOrder = Base + Slot
			Label.LabelHeaderLayoutOrder = Header.LayoutOrder

			local Roots = CollectLabelActionRoots(Label, ActionsHost)

			for RootIndex = 1, #Roots do
				Slot += 1
				Roots[RootIndex].LayoutOrder = Base + Slot
			end

			if LabelIndex < #Labels then
				local Gap = Label.GroupGapFrame

				if Gap then
					Slot += 1
					Gap.LayoutOrder = Base + Slot
				end
			end
		end

		sectionOption.NextActionsLayoutOrder = Slot
	end

	local SumActionRowsHeight = function(labelObject, actionsHost, listPadding)
		local Total = 0
		local RowCount = 0
		local Seen = {}

		for ActionIndex = 1, #labelObject.Actions do
			local ActionObject = labelObject.Actions[ActionIndex]
			local Refs = ActionObject.References

			if not Refs then
				continue
			end

			for RefIndex = 1, 8 do
				local Root = Refs[RefIndex]

				if not Root then
					break
				end

				if not Root:IsA("GuiObject") or Root.Parent ~= actionsHost then
					continue
				end

				if Seen[Root] then
					continue
				end

				Seen[Root] = true

				if Root.Visible == false then
					continue
				end

				local RowHeight = LayoutOffset(Root, Root.AbsoluteSize.Y)

				if RowHeight < 1 then
					RowHeight = Root.Size.Y.Offset
				end

				if RowHeight < 1 then
					RowHeight = ActionObject.Offset or 40
				end

				Total += RowHeight
				RowCount += 1
			end
		end

		if RowCount > 0 and listPadding > 0 then
			Total += listPadding * RowCount
		end

		return Total
	end

	local ActionRowTitleSize = function(controlReserve)
		return UDim2.new(1, -(ActionRowTitleLeftInset + controlReserve), 0, ActionRowTitleLineHeight)
	end

	local ApplyActionRowTitleLabel = function(label, text, controlReserve)
		label.FontFace = ActionRowTitleFont
		label.FontSize = Enum.FontSize.Size14
		label.Text = text
		label.RichText = true
		label.TextColor3 = Color3.fromRGB(255, 255, 255)
		label.TextScaled = false
		label.TextSize = ActionRowTitleTextSize
		label.TextWrap = false
		label.TextWrapped = false
		label.TextYAlignment = Enum.TextYAlignment.Center
		label.AnchorPoint = Vector2.new(0, 0.5)
		label.Position = UDim2.new(0, ActionRowTitleLeftInset, 0.5, 0)
		label.Size = ActionRowTitleSize(controlReserve)
	end

	local GetSectionOptionFromActionHost = function(hostObject)
		if hostObject.References and hostObject.References["ActionLabel"] then
			return hostObject.ParentObject
		end

		local LabelObject = hostObject.ParentObject

		if LabelObject and LabelObject.ParentObject then
			return LabelObject.ParentObject
		end

		return nil
	end

	local ResolveActionsLayoutOrder = function(hostObject, config, actionsFrame)
		if config.LayoutOrder then
			return config.LayoutOrder
		end

		local SectionOption = GetSectionOptionFromActionHost(hostObject)

		if SectionOption and SectionOption.AllocateActionsLayoutOrder then
			return SectionOption:AllocateActionsLayoutOrder()
		end

		local SectionObject = SectionOption and SectionOption.ParentObject

		if SectionObject and SectionObject.AllocateActionsLayoutOrder then
			return SectionObject:AllocateActionsLayoutOrder()
		end

		return #actionsFrame:GetChildren()
	end

	local LockOverlayIsDescendant = function(instance, overlay)
		if not overlay then
			return false
		end

		return instance == overlay or instance:IsDescendantOf(overlay)
	end

	local LockHostInputs = function(hostFrame, overlay, locked)
		if not hostFrame then
			return
		end

		local Descendants = hostFrame:GetDescendants()

		for index = 1, #Descendants do
			local Instance = Descendants[index]

			if LockOverlayIsDescendant(Instance, overlay) then
				continue
			end

			if Instance:IsA("TextBox") or Instance:IsA("GuiButton") then
				SetGuiLocked(Instance, locked)
			end
		end
	end

	local CreateLockOverlay = function(hostFrame, reasonText)
		local Overlay = Instance.new("Frame")
		Overlay.Name = "ActionLockOverlay"
		Overlay.Size = UDim2.fromScale(1, 1)
		Overlay.BackgroundTransparency = 1
		Overlay.BorderSizePixel = 0
		Overlay.ZIndex = 4
		Overlay.Parent = hostFrame

		local Veil = Instance.new("Frame")
		Veil.Name = "Veil"
		Veil.Size = UDim2.fromScale(1, 1)
		Veil.BackgroundColor3 = Theme.GetPalette().Control
		Veil.BackgroundTransparency = 0.78
		Veil.BorderSizePixel = 0
		Veil.ZIndex = 1
		Veil.Parent = Overlay

		local Block = Instance.new("ImageButton")
		Block.Name = "Block"
		Block.Size = UDim2.fromScale(1, 1)
		Block.BackgroundTransparency = 1
		Block.AutoButtonColor = false
		Block.ImageTransparency = 1
		Block.Selectable = false
		Block.ZIndex = 4
		Block.Parent = Overlay

		local Badge = Instance.new("Frame")
		Badge.Name = "Badge"
		Badge.AutomaticSize = Enum.AutomaticSize.XY
		Badge.AnchorPoint = Vector2.new(0.5, 0.5)
		Badge.BackgroundColor3 = Theme.GetPalette().Section
		Badge.BackgroundTransparency = 0.18
		Badge.BorderSizePixel = 0
		Badge.Position = UDim2.fromScale(0.5, 0.5)
		Badge.ZIndex = 3
		Badge.Parent = Overlay

		local BadgeCorner = Instance.new("UICorner")
		BadgeCorner.CornerRadius = UDim.new(0, 6)
		BadgeCorner.Parent = Badge

		local BadgeStroke = Instance.new("UIStroke")
		BadgeStroke.Color = Theme.GetPalette().SectionStroke
		BadgeStroke.Thickness = 1
		BadgeStroke.Transparency = 0.5
		BadgeStroke.Parent = Badge

		local ContentRow = Instance.new("Frame")
		ContentRow.AutomaticSize = Enum.AutomaticSize.XY
		ContentRow.BackgroundTransparency = 1
		ContentRow.ZIndex = 2
		ContentRow.Parent = Badge

		local Padding = Instance.new("UIPadding")
		Padding.PaddingLeft = UDim.new(0, 9)
		Padding.PaddingRight = UDim.new(0, 9)
		Padding.PaddingTop = UDim.new(0, 3)
		Padding.PaddingBottom = UDim.new(0, 3)
		Padding.Parent = ContentRow

		local Layout = Instance.new("UIListLayout")
		Layout.FillDirection = Enum.FillDirection.Horizontal
		Layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
		Layout.VerticalAlignment = Enum.VerticalAlignment.Center
		Layout.Padding = UDim.new(0, 5)
		Layout.SortOrder = Enum.SortOrder.LayoutOrder
		Layout.Parent = ContentRow

		local Icon = Instance.new("Frame")
		Icon.Name = "Lock"
		Icon.LayoutOrder = 1
		Icon.BackgroundTransparency = 1
		Icon.BorderSizePixel = 0
		Icon.Size = UDim2.fromOffset(12, 12)
		Icon.ZIndex = 4
		Icon.Parent = ContentRow

		local Shackle = Instance.new("Frame")
		Shackle.Name = "Shackle"
		Shackle.AnchorPoint = Vector2.new(0.5, 0)
		Shackle.BackgroundTransparency = 1
		Shackle.BorderSizePixel = 0
		Shackle.Position = UDim2.new(0.5, 0, 0, 0)
		Shackle.Size = UDim2.fromOffset(7, 7)
		Shackle.ZIndex = 4
		Shackle.Parent = Icon

		local ShackleCorner = Instance.new("UICorner")
		ShackleCorner.CornerRadius = UDim.new(1, 0)
		ShackleCorner.Parent = Shackle

		local ShackleStroke = Instance.new("UIStroke")
		ShackleStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		ShackleStroke.Color = Theme.GetPalette().Text
		ShackleStroke.Thickness = 1.5
		ShackleStroke.Parent = Shackle

		local Body = Instance.new("Frame")
		Body.Name = "Body"
		Body.AnchorPoint = Vector2.new(0.5, 1)
		Body.BackgroundColor3 = Theme.GetPalette().Text
		Body.BorderSizePixel = 0
		Body.Position = UDim2.new(0.5, 0, 1, 0)
		Body.Size = UDim2.fromOffset(10, 7)
		Body.ZIndex = 5
		Body.Parent = Icon

		local BodyCorner = Instance.new("UICorner")
		BodyCorner.CornerRadius = UDim.new(0, 2)
		BodyCorner.Parent = Body

		local ReasonLabel = Instance.new("TextLabel")
		ReasonLabel.Name = "Reason"
		ReasonLabel.LayoutOrder = 2
		ReasonLabel.AutomaticSize = Enum.AutomaticSize.XY
		ReasonLabel.BackgroundTransparency = 1
		ReasonLabel.FontFace = Font.new("rbxasset://fonts/families/SourceSansPro.json", Enum.FontWeight.SemiBold, Enum.FontStyle.Normal)
		ReasonLabel.Text = reasonText
		ReasonLabel.RichText = true
		ReasonLabel.TextColor3 = Theme.GetPalette().Text
		ReasonLabel.TextSize = 12
		ReasonLabel.ZIndex = 4
		ReasonLabel.Parent = ContentRow

		local ApplyLockTheme = function()
			local Palette = Theme.GetPalette()

			Veil.BackgroundColor3 = Palette.Control
			Badge.BackgroundColor3 = Palette.Section
			BadgeStroke.Color = Palette.SectionStroke
			ShackleStroke.Color = Palette.Text
			Body.BackgroundColor3 = Palette.Text
			ReasonLabel.TextColor3 = Palette.Text
		end

		local DisconnectLockTheme = Theme.Listen(ApplyLockTheme)

		Overlay.Destroying:Connect(DisconnectLockTheme)

		return Overlay, ReasonLabel
	end

	local AttachActionLock = function(object, config, titleLabel, getInteractables, hostFrame)
		ApplyActionLockConfig(config)

		local LockOverlay
		local LockReasonLabel

		local EnsureLockOverlay = function()
			if not hostFrame then
				return
			end

			local Reason = config.LockReason

			if type(Reason) ~= "string" or Reason == "" then
				Reason = "Locked"
			end

			if LockOverlay and LockOverlay.Parent then
				if LockReasonLabel then
					LockReasonLabel.Text = Reason
				end

				return
			end

			LockOverlay, LockReasonLabel = CreateLockOverlay(hostFrame, Reason)
		end

		object.UpdateLockState = function(self)
			local locked = config.Locked == true
			local instances = getInteractables()

			for index = 1, #instances do
				SetGuiLocked(instances[index], locked)
			end

			if locked and hostFrame then
				EnsureLockOverlay()
			end

			if LockOverlay then
				LockOverlay.Visible = locked
			end

			LockHostInputs(hostFrame, LockOverlay, locked)

			if titleLabel then
				titleLabel.TextTransparency = locked and 0.2 or 0
			end
		end

		object.SetLocked = function(self, locked, reason)
			config.Locked = locked == true

			if type(reason) == "string" then
				config.LockReason = reason
			end

			self:UpdateLockState()
		end

		object:UpdateLockState()

		if config.Locked and config.State == true then
			config.State = false

			if object.UpdateState then
				object:UpdateState()
			elseif object.UpdateToggleState then
				object:UpdateToggleState()
			end

			if config.Callback then
				task.defer(config.Callback, config.State)
			end
		end
	end
	
	local StartDragEvent = function(gui, inputBox, callback)
		local Start
		local ObjectPosition
	
		return DragEvent(inputBox, function(isDragging, x, y)
			if callback then
				callback(isDragging, x, y)
			end

			if not callback and Theme.IsFullMax() then
				Start = nil
				ObjectPosition = nil

				return
			end
	
			if isDragging then
				if not Start then
					Start = Vector2.new(x, y)
					ObjectPosition = gui.Position
				end
	
				local Delta = Vector2.new(x, y) - Start

				gui.Position = UDim2.new(
					ObjectPosition.X.Scale,
					ObjectPosition.X.Offset + Delta.X,
					ObjectPosition.Y.Scale,
					ObjectPosition.Y.Offset + Delta.Y
				)
			else
				Start = nil
				ObjectPosition = nil
			end
		end)
	end
	
	local CreateSignal = function()
		local Listeners = {}

		return {
			Connect = function(_self, callback)
				Listeners[#Listeners + 1] = callback

				return {
					Disconnect = function()
						for Index = 1, #Listeners do
							if Listeners[Index] == callback then
								table.remove(Listeners, Index)

								break
							end
						end
					end,
				}
			end,
			Fire = function(_self, ...)
				local Packed = table.pack(...)

				for Index = 1, #Listeners do
					task.spawn(Listeners[Index], table.unpack(Packed, 1, Packed.n))
				end
			end,
		}
	end

	local Library = {}
	Library.__index = Library
	Library.OnWindowVisibilityChanged = CreateSignal()

	local AccentColor = function()
		return Theme.GetAccent()
	end

	local AccentHover = function()
		return AccentColor():Lerp(Color3.new(1, 1, 1), 0.16)
	end

	local ControlColor = function()
		return Theme.GetPalette().Control
	end

	local TabWash = function()
		return Theme.GetPalette().Page:Lerp(Color3.new(1, 1, 1), 0.78)
	end

	Library.new = function()
		local Object = setmetatable({}, Library)
		Object.__index = Object
	
		Object.Windows = {}
	
		return Object
	end
	
	Library.CreateWindow = function(self, config)
		config = config or {}
		
		local Object = setmetatable({config = config}, self)
		Object.__index = Object
	
		table.insert(self.Windows, Object)
	
		local Parent = config.Parent or game:GetService("Players").LocalPlayer.PlayerGui
		local References = GetReferenceFactory(self.References)
	
		Object.ParentObject = self
		Object.References = References
		Object.Signals = {}
		Object.Threads = {}
		Object.NotificationsId = 1
		Object.Notifications = {}
		Object.Tabs = {}
	
		do
			References["ScreenGui"].DisplayOrder = 1000
			References["ScreenGui"].ResetOnSpawn = false
			References["ScreenGui"].ScreenInsets = Enum.ScreenInsets.None

			pcall(function()
				References["ScreenGui"].ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
			end)
			References["ScreenGui"].Enabled = true
			References["ScreenGui"].ZIndexBehavior = Enum.ZIndexBehavior.Sibling
			References["ScreenGui"].Parent = Parent -- StarterGui.ScreenGui
			Theme.UseFitRoot(References["ScreenGui"])
			do
				References["Notifications"].Active = false
				References["Notifications"].AnchorPoint = Vector2.new(1, 0)
				References["Notifications"].BackgroundColor3 = Color3.fromRGB(31.000001952052116, 35.00000171363354, 43.00000123679638)
				References["Notifications"].BackgroundTransparency = 1
				References["Notifications"].BorderColor3 = Color3.fromRGB(0, 0, 0)
				References["Notifications"].BorderSizePixel = 0
				References["Notifications"].Size = UDim2.new(0, 345, 1, -48)
				References["Notifications"].Name = "Notifications" -- CanvasGroup
				References["Notifications"].ZIndex = 2
				References["Notifications"].Parent = References["ScreenGui"] -- StarterGui.ScreenGui.Notifications
				Theme.GetNoticeCorner()
				Theme.PlaceNoticeHost(References["Notifications"])
				Theme.AttachScale(References["Notifications"])
				do
					References["UIListLayout_10"].Padding = UDim.new(0, 9)
					References["UIListLayout_10"].HorizontalAlignment = Enum.HorizontalAlignment.Center
					References["UIListLayout_10"].SortOrder = Enum.SortOrder.LayoutOrder
					References["UIListLayout_10"].VerticalAlignment = Enum.VerticalAlignment.Top
					References["UIListLayout_10"].Parent = References["Notifications"] -- StarterGui.ScreenGui.Notifications.UIListLayout
				end
				do
					References["Frame_13"].BackgroundColor3 = Color3.fromRGB(31.000000052154064, 35.00000171363354, 43.00000123679638)
					References["Frame_13"].BackgroundTransparency = 0.125
					References["Frame_13"].BorderColor3 = Color3.fromRGB(0, 0, 0)
					References["Frame_13"].BorderSizePixel = 0
					References["Frame_13"].Size = UDim2.new(1, 0, 0, 80)
					References["Frame_13"].Visible = false
					References["Frame_13"].Parent = References["Notifications"] -- StarterGui.ScreenGui.Notifications.Frame
					do
						References["UIStroke_17"].Color = Color3.fromRGB(255, 255, 255)
						References["UIStroke_17"].Transparency = 0.5
						References["UIStroke_17"].Parent = References["Frame_13"] -- StarterGui.ScreenGui.Notifications.Frame.UIStroke
						do
							References["UIGradient_4"].Color = ColorSequence.new({ColorSequenceKeypoint.new(0, Color3.new(0.5647059082984924, 0.6470588445663452, 0.7843137383460999)), ColorSequenceKeypoint.new(0.2750000059604645, Color3.new(0.1272677779197693, 0.14382249116897583, 0.17660623788833618)), ColorSequenceKeypoint.new(1, Color3.new(0.12156862765550613, 0.13725490868091583, 0.16862745583057404))})
							References["UIGradient_4"].Rotation = 75
							References["UIGradient_4"].Parent = References["UIStroke_17"] -- StarterGui.ScreenGui.Notifications.Frame.UIStroke.UIGradient
						end
					end
					do
						References["UICorner_26"].BottomLeftRadius = UDim.new(0, 4)
						References["UICorner_26"].BottomRightRadius = UDim.new(0, 4)
						References["UICorner_26"].CornerRadius = UDim.new(0, 4)
						References["UICorner_26"].TopLeftRadius = UDim.new(0, 4)
						References["UICorner_26"].TopRightRadius = UDim.new(0, 4)
						References["UICorner_26"].Parent = References["Frame_13"] -- StarterGui.ScreenGui.Notifications.Frame.UICorner
					end
					do
						References["ImageLabel_15"].ImageContent = Content.fromUri(MenuIcons.Notification)
						References["ImageLabel_15"].AnchorPoint = Vector2.new(0, 0.5)
						References["ImageLabel_15"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)
						References["ImageLabel_15"].BackgroundTransparency = 1
						References["ImageLabel_15"].BorderColor3 = Color3.fromRGB(0, 0, 0)
						References["ImageLabel_15"].BorderSizePixel = 0
						References["ImageLabel_15"].Position = UDim2.new(0, 5, 0, 20)
						References["ImageLabel_15"].Size = UDim2.new(0, 30, 0, 30)
						References["ImageLabel_15"].SizeConstraint = Enum.SizeConstraint.RelativeYY
						References["ImageLabel_15"].Parent = References["Frame_13"] -- StarterGui.ScreenGui.Notifications.Frame.ImageLabel
					end
					do
						References["TextLabel_15"].FontFace = Font.new("rbxasset://fonts/families/Sarpanch.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal)
						References["TextLabel_15"].FontSize = Enum.FontSize.Size14
						References["TextLabel_15"].LineHeight = 1.25
						References["TextLabel_15"].Text = "      dont think we found the pet, maybe its somewhere else?"
						References["TextLabel_15"].TextColor3 = Color3.fromRGB(243.00000071525574, 245.00000059604645, 247.00000047683716)
						References["TextLabel_15"].TextSize = 14
						References["TextLabel_15"].TextStrokeColor3 = Color3.fromRGB(255, 255, 255)
						References["TextLabel_15"].TextWrap = true
						References["TextLabel_15"].TextWrapped = true
						References["TextLabel_15"].TextXAlignment = Enum.TextXAlignment.Left
						References["TextLabel_15"].TextYAlignment = Enum.TextYAlignment.Top
						References["TextLabel_15"].AnchorPoint = Vector2.new(0, 0.5)
						References["TextLabel_15"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)
						References["TextLabel_15"].BackgroundTransparency = 1
						References["TextLabel_15"].BorderColor3 = Color3.fromRGB(0, 0, 0)
						References["TextLabel_15"].BorderSizePixel = 0
						References["TextLabel_15"].Position = UDim2.new(0, 15, 0.5, 0)
						References["TextLabel_15"].Size = UDim2.new(1, -32, 0.2750000059604645, 30)
						References["TextLabel_15"].Parent = References["Frame_13"] -- StarterGui.ScreenGui.Notifications.Frame.TextLabel
					end
				end
				do
					References["UIPadding_7"].PaddingBottom = UDim.new(0, 4)
					References["UIPadding_7"].PaddingLeft = UDim.new(0, 4)
					References["UIPadding_7"].PaddingRight = UDim.new(0, 4)
					References["UIPadding_7"].PaddingTop = UDim.new(0, 4)
					References["UIPadding_7"].Parent = References["Notifications"] -- StarterGui.ScreenGui.Notifications.UIPadding
				end
			end
			do
				References["CanvasGroup"].Active = true
				References["CanvasGroup"].AnchorPoint = Vector2.new(0.5, 0.5)
				References["CanvasGroup"].BackgroundColor3 = Color3.fromRGB(12.000000234693289, 12.000000234693289, 12.000000234693289)
				References["CanvasGroup"].BackgroundTransparency = 0.125
				References["CanvasGroup"].BorderColor3 = Color3.fromRGB(0, 0, 0)
				References["CanvasGroup"].BorderSizePixel = 0
				References["CanvasGroup"].Position = UDim2.new(0.5, 0, 0.5, 0)
				References["CanvasGroup"].Size = UDim2.fromOffset(Theme.DesignWidth, Theme.DesignHeight)
				References["CanvasGroup"].Parent = References["ScreenGui"] -- StarterGui.ScreenGui.CanvasGroup
				do
					References["UICorner"].Parent = References["CanvasGroup"] -- StarterGui.ScreenGui.CanvasGroup.UICorner
				end
				do
					References["UISizeConstraint"].MaxSize = Vector2.new(2048, 2048)
					References["UISizeConstraint"].Parent = References["CanvasGroup"] -- StarterGui.ScreenGui.CanvasGroup.UISizeConstraint
				end
				do
					References["Navigation"].Active = true
					References["Navigation"].BackgroundColor3 = Color3.fromRGB(33.00000183284283, 38.0000015348196, 48.000000938773155)
					References["Navigation"].BackgroundTransparency = 0.25
					References["Navigation"].BorderColor3 = Color3.fromRGB(0, 0, 0)
					References["Navigation"].BorderSizePixel = 0
					References["Navigation"].LayoutOrder = 1
					References["Navigation"].Size = UDim2.new(0, 250, 1, 0)
					References["Navigation"].Name = "Navigation" -- Frame
					References["Navigation"].Parent = References["CanvasGroup"] -- StarterGui.ScreenGui.CanvasGroup.Navigation
					do
						References["Brand"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)
						References["Brand"].BackgroundTransparency = 1
						References["Brand"].BorderColor3 = Color3.fromRGB(0, 0, 0)
						References["Brand"].BorderSizePixel = 0
						References["Brand"].LayoutOrder = 1
						References["Brand"].Size = UDim2.new(1, 0, 0, 58)
						References["Brand"].Name = "Brand" -- Frame
						References["Brand"].Parent = References["Navigation"] -- StarterGui.ScreenGui.CanvasGroup.Navigation.Brand
						do
							References["UIStroke"].BorderStrokePosition = Enum.BorderStrokePosition.Center
							References["UIStroke"].Color = Color3.fromRGB(41.00000135600567, 46.000001057982445, 60.00000022351742)
							References["UIStroke"].LineJoinMode = Enum.LineJoinMode.Miter
							References["UIStroke"].Transparency = 1
							References["UIStroke"].Parent = References["Brand"] -- StarterGui.ScreenGui.CanvasGroup.Navigation.Brand.UIStroke
						end
						do
							References["BrandText"].FontFace = Font.new("rbxasset://fonts/families/Sarpanch.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal)
							References["BrandText"].FontSize = Enum.FontSize.Size18
							References["BrandText"].Text = config.BrandText or "NATIVE"
							References["BrandText"].RichText = true
							References["BrandText"].TextColor3 = Color3.fromRGB(243.00000071525574, 245.00000059604645, 247.00000047683716)
							References["BrandText"].TextScaled = true
							References["BrandText"].TextSize = 16
							References["BrandText"].TextStrokeColor3 = Color3.fromRGB(255, 255, 255)
							References["BrandText"].TextWrap = true
							References["BrandText"].TextWrapped = true
							References["BrandText"].TextXAlignment = Enum.TextXAlignment.Left
							References["BrandText"].AnchorPoint = Vector2.new(0, 0.5)
							References["BrandText"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)
							References["BrandText"].BackgroundTransparency = 1
							References["BrandText"].BorderColor3 = Color3.fromRGB(0, 0, 0)
							References["BrandText"].BorderSizePixel = 0
							References["BrandText"].Position = UDim2.new(0, 48, 0.5, 0)
							References["BrandText"].Size = UDim2.new(1, -32, 0, 18)
							References["BrandText"].Name = "BrandText" -- TextLabel
							References["BrandText"].Parent = References["Brand"] -- StarterGui.ScreenGui.CanvasGroup.Navigation.Brand.BrandText
						end
						do
							References["UISizeConstraint_2"].MaxSize = Vector2.new(1/0, 58)
							References["UISizeConstraint_2"].MinSize = Vector2.new(0, 58)
							References["UISizeConstraint_2"].Parent = References["Brand"] -- StarterGui.ScreenGui.CanvasGroup.Navigation.Brand.UISizeConstraint
						end
						do
							References["InputBox"].ImageContent = Content.fromUri("rbxasset://textures/ui/GuiImagePlaceholder.png")
							References["InputBox"].ImageTransparency = 1
							References["InputBox"].AnchorPoint = Vector2.new(0.5, 0.5)
							References["InputBox"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)
							References["InputBox"].BackgroundTransparency = 1
							References["InputBox"].BorderColor3 = Color3.fromRGB(0, 0, 0)
							References["InputBox"].BorderSizePixel = 0
							References["InputBox"].Position = UDim2.new(0.5, 0, 0.5, 0)
							References["InputBox"].Size = UDim2.new(1, 0, 1, 0)
							References["InputBox"].Name = "InputBox" -- ImageButton
							References["InputBox"].Parent = References["Brand"] -- StarterGui.ScreenGui.CanvasGroup.Navigation.Brand.InputBox
						end
						do
							References["VersionText"].FontFace = Font.new("rbxasset://fonts/families/Sarpanch.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal)
							References["VersionText"].FontSize = Enum.FontSize.Size18
							References["VersionText"].Text = config.VersionText or "v1.0.0"
							References["VersionText"].RichText = true
							References["VersionText"].TextColor3 = Color3.fromRGB(243.00000071525574, 245.00000059604645, 247.00000047683716)
							References["VersionText"].TextScaled = true
							References["VersionText"].TextSize = 16
							References["VersionText"].TextStrokeColor3 = Color3.fromRGB(255, 255, 255)
							References["VersionText"].TextWrap = true
							References["VersionText"].TextWrapped = true
							References["VersionText"].TextXAlignment = Enum.TextXAlignment.Left
							References["VersionText"].AnchorPoint = Vector2.new(0, 0.5)
							References["VersionText"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)
							References["VersionText"].BackgroundTransparency = 1
							References["VersionText"].BorderColor3 = Color3.fromRGB(0, 0, 0)
							References["VersionText"].BorderSizePixel = 0
							References["VersionText"].Position = UDim2.new(0, 48, 0.5, 8)
							References["VersionText"].Size = UDim2.new(1, -32, 0, 12)
							References["VersionText"].Visible = false
							References["VersionText"].Name = "VersionText" -- TextLabel
							References["VersionText"].Parent = References["Brand"] -- StarterGui.ScreenGui.CanvasGroup.Navigation.Brand.VersionText
						end
						do
							References["ImageLabel_14"].ImageContent = Content.fromUri(MenuIcons.Brand)
							References["ImageLabel_14"].ImageTransparency = 0
							References["ImageLabel_14"].ImageColor3 = Color3.fromRGB(255, 255, 255)
							References["ImageLabel_14"].AnchorPoint = Vector2.new(0, 0.5)
							References["ImageLabel_14"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)
							References["ImageLabel_14"].BackgroundTransparency = 1
							References["ImageLabel_14"].BorderColor3 = Color3.fromRGB(0, 0, 0)
							References["ImageLabel_14"].BorderSizePixel = 0
							References["ImageLabel_14"].Position = UDim2.new(0, 14, 0.5, 0)
							References["ImageLabel_14"].Size = UDim2.new(0, 30, 0, 30)
							References["ImageLabel_14"].SizeConstraint = Enum.SizeConstraint.RelativeYY
							References["ImageLabel_14"].Parent = References["Brand"]
						end
					end
					do
						References["Search"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)
						References["Search"].BackgroundTransparency = 1
						References["Search"].BorderColor3 = Color3.fromRGB(0, 0, 0)
						References["Search"].BorderSizePixel = 0
						References["Search"].LayoutOrder = 2
						References["Search"].Position = UDim2.new(0, 0, 0.07666666805744171, 0)
						References["Search"].Size = UDim2.new(1, 0, 0, 58)
						References["Search"].Name = "Search" -- Frame
						References["Search"].Parent = References["Navigation"] -- StarterGui.ScreenGui.CanvasGroup.Navigation.Search
						do
							References["TextBoxFrame"].AnchorPoint = Vector2.new(0.5, 0.5)
							References["TextBoxFrame"].BackgroundColor3 = Theme.GetPalette().Chip
							Theme.Bind(References["TextBoxFrame"], "Chip")
							References["TextBoxFrame"].BackgroundTransparency = 0.5
							References["TextBoxFrame"].BorderColor3 = Color3.fromRGB(0, 0, 0)
							References["TextBoxFrame"].BorderSizePixel = 0
							References["TextBoxFrame"].LayoutOrder = 4
							References["TextBoxFrame"].Position = UDim2.new(0.5, 0, 0.5, 0)
							References["TextBoxFrame"].Size = UDim2.new(1, -32, 1, -16)
							References["TextBoxFrame"].Name = "TextBoxFrame" -- Frame
							References["TextBoxFrame"].Parent = References["Search"] -- StarterGui.ScreenGui.CanvasGroup.Navigation.Search.TextBoxFrame
							do
								References["TextBox"].MultiLine = false
								References["TextBox"].ClearTextOnFocus = false
								References["TextBox"].FontFace = Font.new("rbxasset://fonts/families/SourceSansPro.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal)
								References["TextBox"].FontSize = Enum.FontSize.Size14
								References["TextBox"].PlaceholderColor3 = Theme.GetPalette().Muted
								References["TextBox"].PlaceholderText = "Search..."
								References["TextBox"].Text = ""
								References["TextBox"].TextColor3 = Color3.fromRGB(255, 255, 255)
								References["TextBox"].TextScaled = false
								References["TextBox"].TextSize = 14
								References["TextBox"].TextWrap = false
								References["TextBox"].TextWrapped = false
								References["TextBox"].TextXAlignment = Enum.TextXAlignment.Left
								References["TextBox"].AnchorPoint = Vector2.new(0.5, 0.5)
								References["TextBox"].BackgroundColor3 = Color3.fromRGB(40.00000141561031, 40.00000141561031, 40.00000141561031)
								References["TextBox"].BackgroundTransparency = 1
								References["TextBox"].BorderColor3 = Color3.fromRGB(0, 0, 0)
								References["TextBox"].BorderSizePixel = 0
								References["TextBox"].Position = UDim2.new(0.5, -8, 0.5, 0)
								References["TextBox"].Size = UDim2.new(1, -56, 0, 18)
								References["TextBox"].Parent = References["TextBoxFrame"] -- StarterGui.ScreenGui.CanvasGroup.Navigation.Search.TextBoxFrame.TextBox
							end
							do
								References["UICorner_2"].Parent = References["TextBoxFrame"] -- StarterGui.ScreenGui.CanvasGroup.Navigation.Search.TextBoxFrame.UICorner
							end
							do
								References["UIStroke_2"].BorderStrokePosition = Enum.BorderStrokePosition.Center
								References["UIStroke_2"].Color = Theme.GetPalette().SectionStroke
								Theme.BindStroke(References["UIStroke_2"])
								References["UIStroke_2"].Thickness = 0.75
								References["UIStroke_2"].Parent = References["TextBoxFrame"] -- StarterGui.ScreenGui.CanvasGroup.Navigation.Search.TextBoxFrame.UIStroke
							end
							do
								References["ImageLabel"].ImageContent = Content.fromUri(MenuIcons.Search)
								References["ImageLabel"].ImageTransparency = 0
								References["ImageLabel"].ImageColor3 = Theme.GetPalette().Muted
								References["ImageLabel"].AnchorPoint = Vector2.new(1, 0.5)
								References["ImageLabel"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)
								References["ImageLabel"].BackgroundTransparency = 1
								References["ImageLabel"].BorderColor3 = Color3.fromRGB(0, 0, 0)
								References["ImageLabel"].BorderSizePixel = 0
								References["ImageLabel"].Position = UDim2.new(0.9599999785423279, -6, 0.5, 0)
								References["ImageLabel"].Size = UDim2.new(0.4339999854564667, 0, 0.4339999854564667, 0)
								References["ImageLabel"].SizeConstraint = Enum.SizeConstraint.RelativeYY
								References["ImageLabel"].Parent = References["TextBoxFrame"] -- StarterGui.ScreenGui.CanvasGroup.Navigation.Search.TextBoxFrame.ImageLabel
							end

							Theme.Listen(function()
								local Muted = Theme.GetPalette().Muted

								References["TextBox"].PlaceholderColor3 = Muted
								References["ImageLabel"].ImageColor3 = Muted
							end)
						end
						do
							References["UIStroke_3"].BorderStrokePosition = Enum.BorderStrokePosition.Center
							References["UIStroke_3"].Color = Color3.fromRGB(41.00000135600567, 46.000001057982445, 60.00000022351742)
							References["UIStroke_3"].LineJoinMode = Enum.LineJoinMode.Miter
							References["UIStroke_3"].Transparency = 1
							References["UIStroke_3"].Parent = References["Search"] -- StarterGui.ScreenGui.CanvasGroup.Navigation.Search.UIStroke
						end
						do
							References["UISizeConstraint_3"].MaxSize = Vector2.new(1/0, 58)
							References["UISizeConstraint_3"].MinSize = Vector2.new(0, 58)
							References["UISizeConstraint_3"].Parent = References["Search"] -- StarterGui.ScreenGui.CanvasGroup.Navigation.Search.UISizeConstraint
						end
					end
					do
						References["Tabs"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)
						References["Tabs"].BackgroundTransparency = 1
						References["Tabs"].BorderColor3 = Color3.fromRGB(0, 0, 0)
						References["Tabs"].BorderSizePixel = 0
						References["Tabs"].LayoutOrder = 3
						References["Tabs"].Position = UDim2.new(0, 0, 0.15333333611488342, 0)
						References["Tabs"].Size = UDim2.new(1, 0, 0, 492)
						References["Tabs"].Name = "Tabs" -- Frame
						References["Tabs"].Parent = References["Navigation"] -- StarterGui.ScreenGui.CanvasGroup.Navigation.Tabs
						do
							References["ScrollingFrame"].AutomaticCanvasSize = Enum.AutomaticSize.Y
							References["ScrollingFrame"].CanvasSize = UDim2.new(0, 0, 0, 0)
							References["ScrollingFrame"].ElasticBehavior = Enum.ElasticBehavior.Always
							References["ScrollingFrame"].ScrollBarThickness = 4
							References["ScrollingFrame"].ScrollingDirection = Enum.ScrollingDirection.Y
							References["ScrollingFrame"].Active = true
							References["ScrollingFrame"].AnchorPoint = Vector2.new(0.5, 0.5)
							References["ScrollingFrame"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)
							References["ScrollingFrame"].BackgroundTransparency = 1
							References["ScrollingFrame"].BorderColor3 = Color3.fromRGB(0, 0, 0)
							References["ScrollingFrame"].BorderSizePixel = 0
							References["ScrollingFrame"].Position = UDim2.new(0.5, 0, 0.5, 0)
							References["ScrollingFrame"].Size = UDim2.new(1, 0, 1, 0)
							References["ScrollingFrame"].Parent = References["Tabs"] -- StarterGui.ScreenGui.CanvasGroup.Navigation.Tabs.ScrollingFrame
							do
								References["UIListLayout"].HorizontalAlignment = Enum.HorizontalAlignment.Center
								References["UIListLayout"].Parent = References["ScrollingFrame"] -- StarterGui.ScreenGui.CanvasGroup.Navigation.Tabs.ScrollingFrame.UIListLayout
							end
							do
								References["UIPadding"].PaddingBottom = UDim.new(0, 8)
								References["UIPadding"].PaddingTop = UDim.new(0, 8)
								References["UIPadding"].Parent = References["ScrollingFrame"] -- StarterGui.ScreenGui.CanvasGroup.Navigation.Tabs.ScrollingFrame.UIPadding
							end
						end
						do
							References["UIStroke_5"].BorderStrokePosition = Enum.BorderStrokePosition.Center
							References["UIStroke_5"].Color = Color3.fromRGB(41.00000135600567, 46.000001057982445, 60.00000022351742)
							References["UIStroke_5"].LineJoinMode = Enum.LineJoinMode.Miter
							References["UIStroke_5"].Transparency = 1
							References["UIStroke_5"].Parent = References["Tabs"] -- StarterGui.ScreenGui.CanvasGroup.Navigation.Tabs.UIStroke
						end
						do
							References["UISizeConstraint_4"].MinSize = Vector2.new(0, 58)
							References["UISizeConstraint_4"].Parent = References["Tabs"] -- StarterGui.ScreenGui.CanvasGroup.Navigation.Tabs.UISizeConstraint
						end
					end
					do
						References["UIListLayout_2"].VerticalFlex = Enum.UIFlexAlignment.Fill
						References["UIListLayout_2"].SortOrder = Enum.SortOrder.LayoutOrder
						References["UIListLayout_2"].Parent = References["Navigation"] -- StarterGui.ScreenGui.CanvasGroup.Navigation.UIListLayout
					end
					do
						References["Menu"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)
						References["Menu"].BackgroundTransparency = 1
						References["Menu"].BorderColor3 = Color3.fromRGB(0, 0, 0)
						References["Menu"].BorderSizePixel = 0
						References["Menu"].LayoutOrder = 4
						References["Menu"].Position = UDim2.new(0, 0, 0.925000011920929, 0)
						References["Menu"].Size = UDim2.new(1, 0, 0, 54)
						References["Menu"].Name = "Menu" -- Frame
						References["Menu"].Parent = References["Navigation"] -- StarterGui.ScreenGui.CanvasGroup.Navigation.Menu
						do
							References["UIStroke_6"].BorderStrokePosition = Enum.BorderStrokePosition.Center
							References["UIStroke_6"].Color = Color3.fromRGB(41.00000135600567, 46.000001057982445, 60.00000022351742)
							References["UIStroke_6"].LineJoinMode = Enum.LineJoinMode.Miter
							References["UIStroke_6"].Transparency = 1
							References["UIStroke_6"].Parent = References["Menu"] -- StarterGui.ScreenGui.CanvasGroup.Navigation.Menu.UIStroke
						end
						do
							References["UISizeConstraint_5"].MaxSize = Vector2.new(1/0, 54)
							References["UISizeConstraint_5"].MinSize = Vector2.new(0, 54)
							References["UISizeConstraint_5"].Parent = References["Menu"] -- StarterGui.ScreenGui.CanvasGroup.Navigation.Menu.UISizeConstraint
						end
						do
							References["InputBox_13"].ImageContent = Content.fromUri("rbxasset://textures/ui/GuiImagePlaceholder.png")
							References["InputBox_13"].ImageTransparency = 1
							References["InputBox_13"].AutoButtonColor = false
							References["InputBox_13"].Active = true
							References["InputBox_13"].ClipsDescendants = true
							References["InputBox_13"].AnchorPoint = Vector2.new(0, 0.5)
							References["InputBox_13"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)
							References["InputBox_13"].BackgroundTransparency = 1
							References["InputBox_13"].BorderColor3 = Color3.fromRGB(0, 0, 0)
							References["InputBox_13"].BorderSizePixel = 0
							References["InputBox_13"].Position = UDim2.new(0, 16, 0.5, 0)
							References["InputBox_13"].Size = UDim2.new(1, -32, 0, 42)
							References["InputBox_13"].Name = "InputBox" -- ImageButton
							References["InputBox_13"].Parent = References["Menu"]
							do
								References["SettingsCorner"] = Instance.new("UICorner")
								References["SettingsCorner"].CornerRadius = UDim.new(0, 8)
								References["SettingsCorner"].Parent = References["InputBox_13"]

								References["SettingsBar"] = Instance.new("Frame")
								References["SettingsBar"].Active = false
								References["SettingsBar"].BorderSizePixel = 0
								References["SettingsBar"].BackgroundColor3 = AccentColor()
								References["SettingsBar"].BackgroundTransparency = 1
								References["SettingsBar"].AnchorPoint = Vector2.new(0, 0.5)
								References["SettingsBar"].Position = UDim2.new(0, 0, 0.5, 0)
								References["SettingsBar"].Size = UDim2.new(0, 2, 1, 0)
								References["SettingsBar"].ZIndex = 2
								References["SettingsBar"].Parent = References["InputBox_13"]

								References["SettingsLabel"] = Instance.new("TextLabel")
								References["SettingsLabel"].BackgroundTransparency = 1
								References["SettingsLabel"].FontFace = Font.new("rbxasset://fonts/families/SourceSansPro.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal)
								References["SettingsLabel"].Text = "Settings"
								References["SettingsLabel"].TextSize = 16
								References["SettingsLabel"].TextScaled = true
								References["SettingsLabel"].TextXAlignment = Enum.TextXAlignment.Left
								References["SettingsLabel"].TextColor3 = Color3.fromRGB(243, 245, 247)
								References["SettingsLabel"].AnchorPoint = Vector2.new(0, 0.5)
								References["SettingsLabel"].Position = UDim2.new(0, 42, 0.5, 0)
								References["SettingsLabel"].Size = UDim2.new(0.8, -16, 0, 16)
								References["SettingsLabel"].ZIndex = 2
								References["SettingsLabel"].Parent = References["InputBox_13"]

								References["ImageLabel_12"].ImageContent = Content.fromUri(MenuIcons.Settings)
								References["ImageLabel_12"].ImageTransparency = 0
								References["ImageLabel_12"].ImageColor3 = Color3.fromRGB(154, 164, 178)
								References["ImageLabel_12"].AnchorPoint = Vector2.new(0, 0.5)
								References["ImageLabel_12"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)
								References["ImageLabel_12"].BackgroundTransparency = 1
								References["ImageLabel_12"].BorderColor3 = Color3.fromRGB(0, 0, 0)
								References["ImageLabel_12"].BorderSizePixel = 0
								References["ImageLabel_12"].Position = UDim2.new(0.057, 0, 0.5, 0)
								References["ImageLabel_12"].Size = UDim2.fromOffset(22, 22)
								References["ImageLabel_12"].ZIndex = 2
								References["ImageLabel_12"].Parent = References["InputBox_13"]
							end
						end
					end
				end
				do
					References["Page"].Active = true
					References["Page"].BackgroundColor3 = Color3.fromRGB(41.00000135600567, 46.000001057982445, 60.00000022351742)
					References["Page"].BackgroundTransparency = 0.25
					References["Page"].BorderColor3 = Color3.fromRGB(0, 0, 0)
					References["Page"].BorderSizePixel = 0
					References["Page"].LayoutOrder = 2
					References["Page"].Position = UDim2.new(0.2070000022649765, 0, 0, 0)
					References["Page"].Size = UDim2.new(0.7929999828338623, 0, 1, 0)
					References["Page"].Name = "Page" -- Frame
					References["Page"].Parent = References["CanvasGroup"] -- StarterGui.ScreenGui.CanvasGroup.Page
					do
						References["ScrollingFrame_2"].AutomaticCanvasSize = Enum.AutomaticSize.Y
						References["ScrollingFrame_2"].CanvasSize = UDim2.new(0, 0, 0, 0)
						References["ScrollingFrame_2"].ElasticBehavior = Enum.ElasticBehavior.Always
						References["ScrollingFrame_2"].ScrollBarThickness = 4
						References["ScrollingFrame_2"].ScrollingDirection = Enum.ScrollingDirection.Y
						References["ScrollingFrame_2"].VerticalScrollBarInset = Enum.ScrollBarInset.Always
						References["ScrollingFrame_2"].Active = true
						References["ScrollingFrame_2"].AnchorPoint = Vector2.new(0.5, 0.5)
						References["ScrollingFrame_2"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)
						References["ScrollingFrame_2"].BackgroundTransparency = 1
						References["ScrollingFrame_2"].BorderColor3 = Color3.fromRGB(0, 0, 0)
						References["ScrollingFrame_2"].BorderSizePixel = 0
						References["ScrollingFrame_2"].Position = UDim2.new(0.5, 0, 0.5, 0)
						References["ScrollingFrame_2"].Size = UDim2.new(1, -16, 1, -16)
						References["ScrollingFrame_2"].Parent = References["Page"] -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame
						do
							References["UIListLayout_3"].HorizontalFlex = Enum.UIFlexAlignment.Fill
							References["UIListLayout_3"].Padding = UDim.new(0, 8)
							References["UIListLayout_3"].Wraps = true
							References["UIListLayout_3"].FillDirection = Enum.FillDirection.Horizontal
							References["UIListLayout_3"].SortOrder = Enum.SortOrder.LayoutOrder
							References["UIListLayout_3"].Parent = References["ScrollingFrame_2"] -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.UIListLayout
						end
						do
							References["UIPadding_2"].PaddingBottom = UDim.new(0, 8)
							References["UIPadding_2"].PaddingLeft = UDim.new(0, 8)
							References["UIPadding_2"].PaddingRight = UDim.new(0, 8)
							References["UIPadding_2"].PaddingTop = UDim.new(0, 8)
							References["UIPadding_2"].Parent = References["ScrollingFrame_2"] -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.UIPadding
						end
					end
				end
				do
					References["UIListLayout_9"].HorizontalFlex = Enum.UIFlexAlignment.Fill
					References["UIListLayout_9"].VerticalFlex = Enum.UIFlexAlignment.Fill
					References["UIListLayout_9"].FillDirection = Enum.FillDirection.Horizontal
					References["UIListLayout_9"].SortOrder = Enum.SortOrder.LayoutOrder
					References["UIListLayout_9"].VerticalAlignment = Enum.VerticalAlignment.Center
					References["UIListLayout_9"].Parent = References["CanvasGroup"] -- StarterGui.ScreenGui.CanvasGroup.UIListLayout
				end
			end
			do
				References["FloatingMaximize"].Active = true
				References["FloatingMaximize"].AnchorPoint = Vector2.new(0.5, 0.5)
				References["FloatingMaximize"].BackgroundColor3 = Color3.fromRGB(22, 24, 28)
				References["FloatingMaximize"].BackgroundTransparency = 0
				References["FloatingMaximize"].BorderColor3 = Color3.fromRGB(0, 0, 0)
				References["FloatingMaximize"].BorderSizePixel = 0
				References["FloatingMaximize"].Position = UDim2.new(0.1, 36, 0.1, 36)
				References["FloatingMaximize"].Size = UDim2.new(0, 44, 0, 44)
				References["FloatingMaximize"].Name = "FloatingMaximize" -- CanvasGroup
				References["FloatingMaximize"].Parent = References["ScreenGui"] -- StarterGui.ScreenGui.FloatingMaximize
				Theme.AttachScale(References["FloatingMaximize"])
				do
					References["UICorner_25"].CornerRadius = UDim.new(0, 12)
					References["UICorner_25"].Parent = References["FloatingMaximize"] -- StarterGui.ScreenGui.FloatingMaximize.UICorner
				end
				do
					References["UISizeConstraint_8"].MaxSize = Vector2.new(1168, 768)
					References["UISizeConstraint_8"].Parent = References["FloatingMaximize"] -- StarterGui.ScreenGui.FloatingMaximize.UISizeConstraint
				end
				do
					References["UIStroke_16"].BorderStrokePosition = Enum.BorderStrokePosition.Inner
					References["UIStroke_16"].Color = Color3.fromRGB(255, 255, 255)
					References["UIStroke_16"].Thickness = 1
					References["UIStroke_16"].Transparency = 0.82
					References["UIStroke_16"].Parent = References["FloatingMaximize"] -- StarterGui.ScreenGui.FloatingMaximize.UIStroke

					Theme.Listen(function()
						local Palette = Theme.GetPalette()

						References["FloatingMaximize"].BackgroundColor3 = Palette.Chip
						References["UIStroke_16"].Color = Palette.SectionStroke
						References["ImageLabel_13"].ImageColor3 = Palette.Text
					end)
				end
				do
					References["InputBox_14"].ImageContent = Content.fromUri("rbxasset://textures/ui/GuiImagePlaceholder.png")
					References["InputBox_14"].ImageTransparency = 1
					References["InputBox_14"].AnchorPoint = Vector2.new(0.5, 0.5)
					References["InputBox_14"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)
					References["InputBox_14"].BackgroundTransparency = 1
					References["InputBox_14"].BorderColor3 = Color3.fromRGB(0, 0, 0)
					References["InputBox_14"].BorderSizePixel = 0
					References["InputBox_14"].Position = UDim2.new(0.5, 0, 0.5, 0)
					References["InputBox_14"].Size = UDim2.new(1, 0, 1, 0)
					References["InputBox_14"].Name = "InputBox" -- ImageButton
					References["InputBox_14"].Parent = References["FloatingMaximize"] -- StarterGui.ScreenGui.FloatingMaximize.InputBox
					do
						References["ImageLabel_13"].ImageContent = Content.fromUri(MenuIcons.Restore)
						References["ImageLabel_13"].ScaleType = Enum.ScaleType.Fit
						References["ImageLabel_13"].AnchorPoint = Vector2.new(0.5, 0.5)
						References["ImageLabel_13"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)
						References["ImageLabel_13"].BackgroundTransparency = 1
						References["ImageLabel_13"].BorderColor3 = Color3.fromRGB(0, 0, 0)
						References["ImageLabel_13"].BorderSizePixel = 0
						References["ImageLabel_13"].Position = UDim2.new(0.5, 0, 0.5, 0)
						References["ImageLabel_13"].Size = UDim2.new(0, 22, 0, 22)
						References["ImageLabel_13"].Parent = References["InputBox_14"] -- StarterGui.ScreenGui.FloatingMaximize.InputBox.ImageLabel
					end
				end
			end
		end

		local StatusBarHeight = 34
		local Canvas = References["CanvasGroup"]
		local DesignHost = Instance.new("Frame")
		DesignHost.Name = "DesignHost"
		DesignHost.BackgroundTransparency = 1
		DesignHost.BorderSizePixel = 0
		DesignHost.Size = UDim2.fromOffset(Theme.DesignWidth, Theme.DesignHeight)
		DesignHost.Parent = Canvas
		Theme.AttachScale(DesignHost)
		Theme.BindFitWindow(Canvas)

		local Body = Instance.new("Frame")
		Body.Name = "Body"
		Body.BackgroundTransparency = 1
		Body.BorderSizePixel = 0
		Body.Position = UDim2.fromScale(0, 0)
		Body.Size = UDim2.fromScale(1, 1)
		Body.Parent = DesignHost

		References["Navigation"].Parent = Body
		References["Page"].Parent = Body
		References["UIListLayout_9"].Parent = Body

		local PageScroll = References["ScrollingFrame_2"]
		PageScroll.Position = UDim2.new(0.5, 0, 0.5, -StatusBarHeight / 2)
		PageScroll.Size = UDim2.new(1, -16, 1, -(16 + StatusBarHeight))

		local BodyPad = Instance.new("UIPadding")
		BodyPad.Name = "BodyPad"
		BodyPad.Parent = Body

		local TitleRow = Instance.new("Frame")
		TitleRow.Name = "TitleRow"
		TitleRow.BackgroundTransparency = 1
		TitleRow.BorderSizePixel = 0
		TitleRow.Visible = false
		TitleRow.LayoutOrder = 1
		TitleRow.Size = UDim2.new(1, 0, 0, 58)

		local TitleLayout = Instance.new("UIListLayout")
		TitleLayout.FillDirection = Enum.FillDirection.Horizontal
		TitleLayout.VerticalAlignment = Enum.VerticalAlignment.Center
		TitleLayout.SortOrder = Enum.SortOrder.LayoutOrder
		TitleLayout.Padding = UDim.new(0, 12)
		TitleLayout.Parent = TitleRow

		local TabRow = Instance.new("Frame")
		TabRow.Name = "TabRow"
		TabRow.BackgroundTransparency = 1
		TabRow.BorderSizePixel = 0
		TabRow.Visible = false
		TabRow.LayoutOrder = 2
		TabRow.Size = UDim2.new(1, 0, 0, 58)

		local TabRowLayout = Instance.new("UIListLayout")
		TabRowLayout.FillDirection = Enum.FillDirection.Horizontal
		TabRowLayout.VerticalAlignment = Enum.VerticalAlignment.Center
		TabRowLayout.SortOrder = Enum.SortOrder.LayoutOrder
		TabRowLayout.Padding = UDim.new(0, 8)
		TabRowLayout.Parent = TabRow

		local BrandFlex = Instance.new("UIFlexItem")
		BrandFlex.FlexMode = Enum.UIFlexMode.Fill

		local TabsFlex = Instance.new("UIFlexItem")
		TabsFlex.FlexMode = Enum.UIFlexMode.Fill

		local Subtitle = Instance.new("TextLabel")
		Subtitle.Name = "Subtitle"
		Subtitle.BackgroundTransparency = 1
		Subtitle.FontFace = BodyFace
		Subtitle.Text = "Fisch"
		Subtitle.TextSize = 14
		Subtitle.TextXAlignment = Enum.TextXAlignment.Left
		Subtitle.TextTruncate = Enum.TextTruncate.AtEnd
		Subtitle.AnchorPoint = Vector2.new(0, 0)
		Subtitle.Position = UDim2.fromOffset(48, 32)
		Subtitle.Size = UDim2.new(1, -64, 0, 16)
		Subtitle.Visible = false
		Subtitle.ZIndex = 2
		Subtitle.Parent = References["Brand"]

		local Profile = Instance.new("Frame")
		Profile.Name = "Profile"
		Profile.BackgroundTransparency = 1
		Profile.BorderSizePixel = 0
		Profile.LayoutOrder = 2
		Profile.Size = UDim2.fromOffset(220, 48)
		Profile.Parent = TitleRow

		local ProfileLayout = Instance.new("UIListLayout")
		ProfileLayout.FillDirection = Enum.FillDirection.Horizontal
		ProfileLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
		ProfileLayout.VerticalAlignment = Enum.VerticalAlignment.Center
		ProfileLayout.Padding = UDim.new(0, 10)
		ProfileLayout.SortOrder = Enum.SortOrder.LayoutOrder
		ProfileLayout.Parent = Profile

		local NameStack = Instance.new("Frame")
		NameStack.BackgroundTransparency = 1
		NameStack.BorderSizePixel = 0
		NameStack.LayoutOrder = 1
		NameStack.Size = UDim2.fromOffset(168, 40)
		NameStack.Parent = Profile

		local DisplayName = Instance.new("TextLabel")
		DisplayName.BackgroundTransparency = 1
		DisplayName.FontFace = TitleFace
		DisplayName.Text = ""
		DisplayName.TextSize = 16
		DisplayName.TextXAlignment = Enum.TextXAlignment.Right
		DisplayName.TextTruncate = Enum.TextTruncate.AtEnd
		DisplayName.Size = UDim2.new(1, 0, 0, 18)
		DisplayName.Parent = NameStack

		local UserName = Instance.new("TextLabel")
		UserName.BackgroundTransparency = 1
		UserName.FontFace = BodyFace
		UserName.Text = ""
		UserName.TextSize = 13
		UserName.TextXAlignment = Enum.TextXAlignment.Right
		UserName.TextTruncate = Enum.TextTruncate.AtEnd
		UserName.Position = UDim2.fromOffset(0, 20)
		UserName.Size = UDim2.new(1, 0, 0, 16)
		UserName.Parent = NameStack

		local Avatar = Instance.new("ImageLabel")
		Avatar.BackgroundTransparency = 1
		Avatar.BorderSizePixel = 0
		Avatar.LayoutOrder = 2
		Avatar.Size = UDim2.fromOffset(36, 36)
		Avatar.Parent = Profile

		local AvatarCorner = Instance.new("UICorner")
		AvatarCorner.CornerRadius = UDim.new(1, 0)
		AvatarCorner.Parent = Avatar

		task.spawn(function()
			local Player = Players.LocalPlayer

			if not Player then
				return
			end

			DisplayName.Text = Player.DisplayName
			UserName.Text = "@" .. Player.Name

			local Ok, Image = pcall(function()
				return Players:GetUserThumbnailAsync(Player.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
			end)

			if Ok and type(Image) == "string" and Avatar.Parent then
				Avatar.Image = Image
			end
		end)

		local MenuLine = Instance.new("Frame")
		MenuLine.Name = "MenuLine"
		MenuLine.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
		MenuLine.BackgroundTransparency = 0.35
		MenuLine.BorderSizePixel = 0
		MenuLine.Size = UDim2.new(1, 0, 0, 1)
		MenuLine.ZIndex = 3
		MenuLine.Parent = References["Menu"]

		local StatusBar = Instance.new("Frame")
		StatusBar.Name = "StatusBar"
		StatusBar.AnchorPoint = Vector2.new(0, 1)
		StatusBar.BackgroundColor3 = Color3.fromRGB(33, 38, 48)
		StatusBar.BackgroundTransparency = 0.25
		StatusBar.BorderSizePixel = 0
		StatusBar.Position = UDim2.fromScale(0, 1)
		StatusBar.Size = UDim2.new(1, 0, 0, StatusBarHeight)
		StatusBar.ZIndex = 5
		StatusBar.Parent = References["Page"]

		local StatusLine = Instance.new("Frame")
		StatusLine.Name = "Line"
		StatusLine.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
		StatusLine.BackgroundTransparency = 0.35
		StatusLine.BorderSizePixel = 0
		StatusLine.Size = UDim2.new(1, 0, 0, 1)
		StatusLine.Parent = StatusBar

		local TipIcon = Instance.new("Frame")
		TipIcon.Name = "TipIcon"
		TipIcon.AnchorPoint = Vector2.new(0, 0.5)
		TipIcon.BackgroundColor3 = Color3.fromRGB(154, 164, 178)
		TipIcon.BackgroundTransparency = 0.82
		TipIcon.BorderSizePixel = 0
		TipIcon.Position = UDim2.new(0, 14, 0.5, 0)
		TipIcon.Size = UDim2.fromOffset(16, 16)
		TipIcon.Parent = StatusBar

		local TipIconCorner = Instance.new("UICorner")
		TipIconCorner.CornerRadius = UDim.new(1, 0)
		TipIconCorner.Parent = TipIcon

		local TipMark = Instance.new("TextLabel")
		TipMark.BackgroundTransparency = 1
		TipMark.FontFace = TitleFace
		TipMark.Size = UDim2.fromScale(1, 1)
		TipMark.Text = "!"
		TipMark.TextColor3 = Color3.fromRGB(243, 245, 247)
		TipMark.TextSize = 12
		TipMark.Parent = TipIcon

		local TipLabel = Instance.new("TextLabel")
		TipLabel.Name = "Tip"
		TipLabel.AnchorPoint = Vector2.new(0, 0.5)
		TipLabel.BackgroundTransparency = 1
		TipLabel.FontFace = BodyFace
		TipLabel.Position = UDim2.new(0, 38, 0.5, 0)
		TipLabel.Size = UDim2.new(1, -280, 1, -8)
		TipLabel.Text = "Tip: Click any keybind box to rebind live."
		TipLabel.RichText = true
		TipLabel.TextColor3 = Color3.fromRGB(154, 164, 178)
		TipLabel.TextSize = 14
		TipLabel.TextTruncate = Enum.TextTruncate.AtEnd
		TipLabel.TextXAlignment = Enum.TextXAlignment.Left
		TipLabel.Parent = StatusBar

		local RightCluster = Instance.new("Frame")
		RightCluster.Name = "RightCluster"
		RightCluster.AnchorPoint = Vector2.new(1, 0.5)
		RightCluster.AutomaticSize = Enum.AutomaticSize.X
		RightCluster.BackgroundTransparency = 1
		RightCluster.ClipsDescendants = true
		RightCluster.Position = UDim2.new(1, -14, 0.5, 0)
		RightCluster.Size = UDim2.fromOffset(0, 22)
		RightCluster.Parent = StatusBar

		local RightLimit = Instance.new("UISizeConstraint")
		RightLimit.MaxSize = Vector2.new(280, 22)
		RightLimit.Parent = RightCluster

		local RightLayout = Instance.new("UIListLayout")
		RightLayout.FillDirection = Enum.FillDirection.Horizontal
		RightLayout.VerticalAlignment = Enum.VerticalAlignment.Center
		RightLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
		RightLayout.Padding = UDim.new(0, 12)
		RightLayout.SortOrder = Enum.SortOrder.LayoutOrder
		RightLayout.Parent = RightCluster

		local SyncPill = Instance.new("Frame")
		SyncPill.Name = "Sync"
		SyncPill.AutomaticSize = Enum.AutomaticSize.X
		SyncPill.BackgroundColor3 = Color3.fromRGB(50, 24, 28)
		SyncPill.BackgroundTransparency = 1
		SyncPill.BorderSizePixel = 0
		SyncPill.LayoutOrder = 1
		SyncPill.Size = UDim2.fromOffset(0, 22)
		SyncPill.Parent = RightCluster

		local SyncStroke = Instance.new("UIStroke")
		SyncStroke.Thickness = 1
		SyncStroke.Transparency = 1
		SyncStroke.Color = Color3.fromRGB(45, 45, 45)
		SyncStroke.Parent = SyncPill

		local SyncCorner = Instance.new("UICorner")
		SyncCorner.CornerRadius = UDim.new(0, 8)
		SyncCorner.Parent = SyncPill

		local SyncPad = Instance.new("UIPadding")
		SyncPad.PaddingLeft = UDim.new(0, 0)
		SyncPad.PaddingRight = UDim.new(0, 0)
		SyncPad.Parent = SyncPill

		local SyncLayout = Instance.new("UIListLayout")
		SyncLayout.FillDirection = Enum.FillDirection.Horizontal
		SyncLayout.VerticalAlignment = Enum.VerticalAlignment.Center
		SyncLayout.Padding = UDim.new(0, 6)
		SyncLayout.SortOrder = Enum.SortOrder.LayoutOrder
		SyncLayout.Parent = SyncPill

		local SyncDot = Instance.new("Frame")
		SyncDot.Name = "Dot"
		SyncDot.BackgroundColor3 = Color3.fromRGB(176, 112, 112)
		SyncDot.BorderSizePixel = 0
		SyncDot.LayoutOrder = 1
		SyncDot.Size = UDim2.fromOffset(6, 6)
		SyncDot.Parent = SyncPill

		local SyncDotCorner = Instance.new("UICorner")
		SyncDotCorner.CornerRadius = UDim.new(1, 0)
		SyncDotCorner.Parent = SyncDot

		local SyncLabel = Instance.new("TextLabel")
		SyncLabel.Name = "Label"
		SyncLabel.AutomaticSize = Enum.AutomaticSize.X
		SyncLabel.BackgroundTransparency = 1
		SyncLabel.FontFace = BodyFace
		SyncLabel.LayoutOrder = 2
		SyncLabel.Size = UDim2.fromOffset(0, 22)
		SyncLabel.Text = "Disconnected"
		SyncLabel.TextColor3 = Color3.fromRGB(154, 164, 178)
		SyncLabel.TextSize = 13
		SyncLabel.Parent = SyncPill

		local KeyHint = Instance.new("TextLabel")
		KeyHint.Name = "KeyHint"
		KeyHint.AutomaticSize = Enum.AutomaticSize.X
		KeyHint.BackgroundTransparency = 1
		KeyHint.FontFace = BodyFace
		KeyHint.LayoutOrder = 2
		KeyHint.Size = UDim2.fromOffset(0, 22)
		KeyHint.Text = "RightCtrl to minimize"
		KeyHint.TextColor3 = Color3.fromRGB(154, 164, 178)
		KeyHint.TextSize = 13
		KeyHint.Parent = RightCluster

		local CenterCluster = Instance.new("Frame")
		CenterCluster.Name = "Center"
		CenterCluster.AnchorPoint = Vector2.new(0.5, 0.5)
		CenterCluster.AutomaticSize = Enum.AutomaticSize.X
		CenterCluster.BackgroundTransparency = 1
		CenterCluster.BorderSizePixel = 0
		CenterCluster.Position = UDim2.fromScale(0.5, 0.5)
		CenterCluster.Size = UDim2.fromOffset(0, 22)
		CenterCluster.ZIndex = 6
		CenterCluster.Parent = StatusBar

		local CenterLayout = Instance.new("UIListLayout")
		CenterLayout.FillDirection = Enum.FillDirection.Horizontal
		CenterLayout.VerticalAlignment = Enum.VerticalAlignment.Center
		CenterLayout.Padding = UDim.new(0, 8)
		CenterLayout.SortOrder = Enum.SortOrder.LayoutOrder
		CenterLayout.Parent = CenterCluster

		local LayoutButton = Instance.new("TextButton")
		LayoutButton.Name = "Layout"
		LayoutButton.AutoButtonColor = false
		LayoutButton.FontFace = BodyFace
		LayoutButton.Text = "Full"
		LayoutButton.TextSize = 13
		LayoutButton.LayoutOrder = 0
		LayoutButton.Size = UDim2.fromOffset(64, 22)
		LayoutButton.ZIndex = 7
		LayoutButton.Parent = CenterCluster

		local LayoutCorner = Instance.new("UICorner")
		LayoutCorner.CornerRadius = UDim.new(0, 8)
		LayoutCorner.Parent = LayoutButton

		local LayoutStroke = Instance.new("UIStroke")
		LayoutStroke.Thickness = 1
		LayoutStroke.Parent = LayoutButton

		LayoutButton.MouseButton1Click:Connect(function()
			Theme.SetFullMax(not Theme.IsFullMax(), References["ScreenGui"])
		end)

		BindHoverDescription(Object, LayoutButton, function()
			if Theme.IsFullMax() then
				return "Back to the sidebar menu."
			end

			return "Use the whole screen, with tabs on top and up to three columns."
		end)

		local VersionPill = Instance.new("Frame")
		VersionPill.Name = "VersionPill"
		VersionPill.AutomaticSize = Enum.AutomaticSize.X
		VersionPill.BackgroundColor3 = Color3.fromRGB(41, 46, 60)
		VersionPill.BorderSizePixel = 0
		VersionPill.LayoutOrder = 1
		VersionPill.Size = UDim2.fromOffset(0, 22)
		VersionPill.Parent = CenterCluster

		local VersionPillCorner = Instance.new("UICorner")
		VersionPillCorner.CornerRadius = UDim.new(0, 8)
		VersionPillCorner.Parent = VersionPill

		local VersionPillStroke = Instance.new("UIStroke")
		VersionPillStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		VersionPillStroke.Thickness = 1
		VersionPillStroke.Transparency = 0.45
		VersionPillStroke.Color = Color3.fromRGB(45, 45, 45)
		VersionPillStroke.Parent = VersionPill

		local VersionPad = Instance.new("UIPadding")
		VersionPad.PaddingLeft = UDim.new(0, 8)
		VersionPad.PaddingRight = UDim.new(0, 8)
		VersionPad.Parent = VersionPill

		local VersionLayout = Instance.new("UIListLayout")
		VersionLayout.FillDirection = Enum.FillDirection.Horizontal
		VersionLayout.VerticalAlignment = Enum.VerticalAlignment.Center
		VersionLayout.Padding = UDim.new(0, 6)
		VersionLayout.SortOrder = Enum.SortOrder.LayoutOrder
		VersionLayout.Parent = VersionPill

		local VersionDot = Instance.new("Frame")
		VersionDot.Name = "Dot"
		VersionDot.BackgroundColor3 = Color3.fromRGB(74, 222, 128)
		VersionDot.BorderSizePixel = 0
		VersionDot.LayoutOrder = 1
		VersionDot.Size = UDim2.fromOffset(6, 6)
		VersionDot.Parent = VersionPill

		local VersionDotCorner = Instance.new("UICorner")
		VersionDotCorner.CornerRadius = UDim.new(1, 0)
		VersionDotCorner.Parent = VersionDot

		local VersionLabel = Instance.new("TextLabel")
		VersionLabel.Name = "Version"
		VersionLabel.AutomaticSize = Enum.AutomaticSize.X
		VersionLabel.BackgroundTransparency = 1
		VersionLabel.FontFace = BodyFace
		VersionLabel.LayoutOrder = 2
		VersionLabel.Size = UDim2.fromOffset(0, 18)
		VersionLabel.Text = config.VersionText or "v1.0.0"
		VersionLabel.RichText = true
		VersionLabel.TextSize = 13
		VersionLabel.TextXAlignment = Enum.TextXAlignment.Left
		VersionLabel.TextTruncate = Enum.TextTruncate.AtEnd
		VersionLabel.TextColor3 = Color3.fromRGB(243, 245, 247)
		VersionLabel.Parent = VersionPill

		local VersionLimit = Instance.new("UISizeConstraint")
		VersionLimit.MaxSize = Vector2.new(220, 18)
		VersionLimit.Parent = VersionLabel

		local PingLabel = Instance.new("TextLabel")
		PingLabel.Name = "Ping"
		PingLabel.AutomaticSize = Enum.AutomaticSize.X
		PingLabel.BackgroundTransparency = 1
		PingLabel.FontFace = BodyFace
		PingLabel.LayoutOrder = 2
		PingLabel.Size = UDim2.fromOffset(0, 18)
		PingLabel.Text = "--"
		PingLabel.TextSize = 13
		PingLabel.TextXAlignment = Enum.TextXAlignment.Left
		PingLabel.TextColor3 = Color3.fromRGB(154, 164, 178)
		PingLabel.Parent = CenterCluster

		local FitStatus = function()
			local Width = StatusBar.AbsoluteSize.X
			local CenterWidth = CenterCluster.AbsoluteSize.X

			if CenterWidth < 1 then
				CenterWidth = 150
			end

			local Side = Width / 2 - CenterWidth / 2 - 12

			if Side < 0 then
				Side = 0
			end

			local TipWidth = Side - 38

			if TipWidth < 0 then
				TipWidth = 0
			end

			TipLabel.Size = UDim2.fromOffset(TipWidth, 18)
			RightLimit.MaxSize = Vector2.new(math.max(Side - 14, 0), 22)
		end

		StatusBar:GetPropertyChangedSignal("AbsoluteSize"):Connect(FitStatus)
		CenterCluster:GetPropertyChangedSignal("AbsoluteSize"):Connect(FitStatus)
		task.defer(FitStatus)

		local DefaultTip = "Click any keybind box to rebind live."
		local TipOwner = nil
		local TextService = game:GetService("TextService")

		local DescriptionOverlay = Instance.new("Frame")
		DescriptionOverlay.Name = "DescriptionOverlay"
		DescriptionOverlay.AutomaticSize = Enum.AutomaticSize.XY
		DescriptionOverlay.BackgroundColor3 = Color3.fromRGB(22, 24, 28)
		DescriptionOverlay.BackgroundTransparency = 0.04
		DescriptionOverlay.BorderSizePixel = 0
		DescriptionOverlay.Visible = false
		DescriptionOverlay.Active = false
		DescriptionOverlay.ZIndex = 40
		DescriptionOverlay.Parent = References["ScreenGui"]

		local OverlayCorner = Instance.new("UICorner")
		OverlayCorner.CornerRadius = UDim.new(0, 8)
		OverlayCorner.Parent = DescriptionOverlay

		local OverlayStroke = Instance.new("UIStroke")
		OverlayStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		OverlayStroke.Thickness = 1
		OverlayStroke.Transparency = 0.45
		OverlayStroke.Color = Color3.fromRGB(45, 45, 45)
		OverlayStroke.Parent = DescriptionOverlay

		local OverlayPad = Instance.new("UIPadding")
		OverlayPad.PaddingTop = UDim.new(0, 6)
		OverlayPad.PaddingBottom = UDim.new(0, 6)
		OverlayPad.PaddingLeft = UDim.new(0, 8)
		OverlayPad.PaddingRight = UDim.new(0, 8)
		OverlayPad.Parent = DescriptionOverlay

		local OverlayLabel = Instance.new("TextLabel")
		OverlayLabel.BackgroundTransparency = 1
		OverlayLabel.FontFace = BodyFace
		OverlayLabel.TextSize = 13
		OverlayLabel.RichText = true
		OverlayLabel.TextWrapped = true
		OverlayLabel.TextTruncate = Enum.TextTruncate.None
		OverlayLabel.TextXAlignment = Enum.TextXAlignment.Left
		OverlayLabel.TextYAlignment = Enum.TextYAlignment.Top
		OverlayLabel.TextColor3 = Color3.fromRGB(243, 245, 247)
		OverlayLabel.AutomaticSize = Enum.AutomaticSize.Y
		OverlayLabel.Size = UDim2.fromOffset(16, 0)
		OverlayLabel.ZIndex = 41
		OverlayLabel.Parent = DescriptionOverlay

		local PlaceOverlay = function(owner)
			if typeof(owner) ~= "Instance" or not owner:IsA("GuiObject") or not owner.Parent then
				DescriptionOverlay.Visible = false
				return
			end

			local Gui = References["ScreenGui"]
			local GuiPos = Gui.AbsolutePosition
			local HostPos = owner.AbsolutePosition
			local HostSize = owner.AbsoluteSize
			local TipSize = DescriptionOverlay.AbsoluteSize
			local Width = TipSize.X

			if Width < 1 then
				Width = OverlayLabel.AbsoluteSize.X + 16
			end

			local Height = TipSize.Y

			if Height < 1 then
				Height = OverlayLabel.AbsoluteSize.Y + 12
			end

			local X = HostPos.X + HostSize.X * 0.5 - Width * 0.5 - GuiPos.X
			local Y = HostPos.Y - Height - 8 - GuiPos.Y

			if Y < 8 then
				Y = HostPos.Y + HostSize.Y + 8 - GuiPos.Y
			end

			local MaxX = Gui.AbsoluteSize.X - Width - 8

			if X < 8 then
				X = 8
			elseif X > MaxX then
				X = math.max(8, MaxX)
			end

			local MaxY = Gui.AbsoluteSize.Y - Height - 8

			if Y > MaxY then
				Y = math.max(8, MaxY)
			end

			DescriptionOverlay.Position = UDim2.fromOffset(X, Y)
		end

		local ApplyTip = function(text)
			TipLabel.Text = "Tip: " .. text
		end

		ApplyTip(DefaultTip)

		Object.SetHoverTip = function(_, owner, text)
			if not TipLabel.Parent or type(text) ~= "string" or text == "" then
				return
			end

			TipOwner = owner
			local Clean = string.gsub(text, "\n", " ")
			ApplyTip(Clean)

			local Plain = string.gsub(Clean, "<.->", "")
			local Line = TextService:GetTextSize(Plain, 13, Enum.Font.SourceSans, Vector2.new(10000, 40))
			local Width = math.clamp(math.ceil(Line.X) + 4, 16, 280)
			OverlayLabel.Size = UDim2.fromOffset(Width, 0)
			OverlayLabel.Text = Clean
			DescriptionOverlay.Visible = true
			PlaceOverlay(owner)

			task.defer(function()
				if TipOwner ~= owner or not DescriptionOverlay.Visible then
					return
				end

				PlaceOverlay(owner)
			end)
		end

		Object.ClearHoverTip = function(_, owner)
			if not TipLabel.Parent or TipOwner ~= owner then
				return
			end

			TipOwner = nil
			DescriptionOverlay.Visible = false
			ApplyTip(DefaultTip)
		end

		Object.SetMenuKeyHint = function(_, name)
			if not KeyHint.Parent then
				return
			end

			if type(name) ~= "string" or name == "" or name == "-" then
				name = "RightCtrl"
			end

			KeyHint.Text = name .. " to minimize"
		end

		local SyncOn = Color3.fromRGB(74, 222, 128)
		local SyncOff = Color3.fromRGB(176, 112, 112)

		Object.SetSyncLink = function(_, link)
			if not SyncPill.Parent then
				return
			end

			local Connected = link == "Connected" or link == "Polling"

			SyncDot.BackgroundColor3 = Connected and SyncOn or SyncOff
			SyncLabel.Text = Connected and "Connected" or "Disconnected"
			SyncLabel.TextColor3 = Theme.GetPalette().Muted
			SyncPill.BackgroundTransparency = 1
		end

		Object:SetSyncLink("Off")

		local PaintStatus = function()
			local Palette = Theme.GetPalette()
			local Accent = Theme.GetAccent()

			StatusBar.BackgroundColor3 = Palette.Navigation
			StatusBar.BackgroundTransparency = Palette.NavigationTransparency
			StatusLine.BackgroundColor3 = Palette.SectionStroke
			MenuLine.BackgroundColor3 = Palette.SectionStroke
			VersionPill.BackgroundColor3 = Palette.Page
			VersionPill.BackgroundTransparency = 0.15
			VersionPillStroke.Color = Palette.SectionStroke
			TipIcon.BackgroundColor3 = Accent
			TipIcon.BackgroundTransparency = 0.82
			TipMark.TextColor3 = Palette.Text
			TipLabel.TextColor3 = Palette.Muted
			KeyHint.TextColor3 = Palette.Muted
			PingLabel.TextColor3 = Palette.Muted
			VersionLabel.TextColor3 = Palette.Text
			SyncPill.BackgroundTransparency = 1
			SyncStroke.Transparency = 1
			SyncLabel.TextColor3 = Palette.Muted
			LayoutButton.Text = Current.FullMax and "Window" or "Full"
			LayoutButton.TextColor3 = Palette.Text
			LayoutButton.BackgroundColor3 = Palette.Chip
			LayoutButton.BackgroundTransparency = Theme.Transparency(0.15)
			LayoutStroke.Color = Palette.SectionStroke
			LayoutStroke.Transparency = 0.35
			DisplayName.TextColor3 = Palette.Text
			UserName.TextColor3 = Palette.Muted
			Subtitle.TextColor3 = Palette.Muted
			Avatar.BackgroundColor3 = Palette.Chip
			DescriptionOverlay.BackgroundColor3 = Palette.Chip
			OverlayStroke.Color = Palette.SectionStroke
			OverlayLabel.TextColor3 = Palette.Text
		end

		PaintStatus()
		Theme.Listen(PaintStatus)

		local ChromeSnap = nil
		local ColumnBucket = nil

		local CaptureChrome = function()
			if ChromeSnap then
				return
			end

			local BrandText = References["BrandText"]
			local TabList = References["UIListLayout"]
			local TabPad = References["UIPadding"]
			local TabScroll = References["ScrollingFrame"]

			ChromeSnap = {
				BodyDirection = References["UIListLayout_9"].FillDirection,
				BodyVertical = References["UIListLayout_9"].VerticalFlex,
				BodyHorizontal = References["UIListLayout_9"].HorizontalFlex,
				NavSize = References["Navigation"].Size,
				PageSize = References["Page"].Size,
				HostSize = DesignHost.Size,
				Corner = References["UICorner"].CornerRadius,
				NavFlex = References["UIListLayout_2"].VerticalFlex,
				BrandSize = References["Brand"].Size,
				BrandParent = References["Brand"].Parent,
				BrandOrder = References["Brand"].LayoutOrder,
				BrandTextAnchor = BrandText.AnchorPoint,
				BrandTextPos = BrandText.Position,
				BrandTextSize = BrandText.Size,
				BrandTextScaled = BrandText.TextScaled,
				BrandTextTextSize = BrandText.TextSize,
				SearchSize = References["Search"].Size,
				SearchParent = References["Search"].Parent,
				SearchOrder = References["Search"].LayoutOrder,
				TabsSize = References["Tabs"].Size,
				TabsParent = References["Tabs"].Parent,
				TabsOrder = References["Tabs"].LayoutOrder,
				TabCanvas = TabScroll.AutomaticCanvasSize,
				TabScrollDir = TabScroll.ScrollingDirection,
				TabBar = TabScroll.ScrollBarThickness,
				TabDirection = TabList.FillDirection,
				TabPadding = TabList.Padding,
				TabHAlign = TabList.HorizontalAlignment,
				TabVAlign = TabList.VerticalAlignment,
				PadLeft = TabPad.PaddingLeft,
				PadRight = TabPad.PaddingRight,
				MenuSize = References["Menu"].Size,
				MenuParent = References["Menu"].Parent,
				MenuOrder = References["Menu"].LayoutOrder,
				SettingsScaled = References["SettingsLabel"].TextScaled,
				SettingsTextSize = References["SettingsLabel"].TextSize,
				SettingsPos = References["SettingsLabel"].Position,
				SettingsSize = References["SettingsLabel"].Size,
				GearPos = References["ImageLabel_12"].Position,
				GearSize = References["ImageLabel_12"].Size,
			}
		end

		local RestoreChrome = function()
			local Snap = ChromeSnap
			local BrandText = References["BrandText"]
			local TabList = References["UIListLayout"]
			local TabPad = References["UIPadding"]
			local TabScroll = References["ScrollingFrame"]

			References["UIListLayout_9"].FillDirection = Snap.BodyDirection
			References["UIListLayout_9"].VerticalFlex = Snap.BodyVertical
			References["UIListLayout_9"].HorizontalFlex = Snap.BodyHorizontal
			References["Navigation"].Size = Snap.NavSize
			References["Page"].Size = Snap.PageSize
			DesignHost.Size = Snap.HostSize
			References["UICorner"].CornerRadius = Snap.Corner
			References["UIListLayout_2"].VerticalFlex = Snap.NavFlex

			References["Brand"].Parent = Snap.BrandParent
			References["Brand"].LayoutOrder = Snap.BrandOrder
			References["Brand"].Size = Snap.BrandSize
			BrandText.AnchorPoint = Snap.BrandTextAnchor
			BrandText.Position = Snap.BrandTextPos
			BrandText.Size = Snap.BrandTextSize
			BrandText.TextScaled = Snap.BrandTextScaled
			BrandText.TextSize = Snap.BrandTextTextSize

			References["Search"].Parent = Snap.SearchParent
			References["Search"].LayoutOrder = Snap.SearchOrder
			References["Search"].Size = Snap.SearchSize

			References["Tabs"].Parent = Snap.TabsParent
			References["Tabs"].LayoutOrder = Snap.TabsOrder
			References["Tabs"].Size = Snap.TabsSize

			References["Menu"].Parent = Snap.MenuParent
			References["Menu"].LayoutOrder = Snap.MenuOrder
			References["Menu"].Size = Snap.MenuSize

			TabScroll.AutomaticCanvasSize = Snap.TabCanvas
			TabScroll.ScrollingDirection = Snap.TabScrollDir
			TabScroll.ScrollBarThickness = Snap.TabBar
			TabList.FillDirection = Snap.TabDirection
			TabList.HorizontalFlex = Enum.UIFlexAlignment.None
			TabList.VerticalFlex = Enum.UIFlexAlignment.None
			TabList.Padding = Snap.TabPadding
			TabList.HorizontalAlignment = Snap.TabHAlign
			TabList.VerticalAlignment = Snap.TabVAlign
			TabPad.PaddingLeft = Snap.PadLeft
			TabPad.PaddingRight = Snap.PadRight

			References["SettingsLabel"].TextScaled = Snap.SettingsScaled
			References["SettingsLabel"].TextSize = Snap.SettingsTextSize
			References["SettingsLabel"].Position = Snap.SettingsPos
			References["SettingsLabel"].Size = Snap.SettingsSize
			References["ImageLabel_12"].Position = Snap.GearPos
			References["ImageLabel_12"].Size = Snap.GearSize

			TitleRow.Visible = false
			TabRow.Visible = false
			TitleRow.Parent = nil
			TabRow.Parent = nil
			Subtitle.Visible = false
			BrandFlex.Parent = nil
			TabsFlex.Parent = nil
			BodyPad.PaddingTop = UDim.new(0, 0)
			BodyPad.PaddingBottom = UDim.new(0, 0)
			BodyPad.PaddingLeft = UDim.new(0, 0)
			BodyPad.PaddingRight = UDim.new(0, 0)
		end

		local ApplyFullChrome = function()
			local BrandText = References["BrandText"]

			References["UIListLayout_9"].FillDirection = Enum.FillDirection.Vertical
			References["UIListLayout_9"].VerticalFlex = Enum.UIFlexAlignment.None
			References["UIListLayout_9"].HorizontalFlex = Enum.UIFlexAlignment.Fill
			References["UIListLayout_2"].VerticalFlex = Enum.UIFlexAlignment.None

			References["Navigation"].Size = UDim2.new(1, 0, 0, 116)
			References["Navigation"].BackgroundTransparency = 1
			References["Page"].Size = UDim2.new(1, 0, 1, -116)
			References["Page"].BackgroundTransparency = 1
			DesignHost.Size = UDim2.fromScale(1, 1)
			References["UICorner"].CornerRadius = UDim.new(0, 0)

			BodyPad.PaddingTop = UDim.new(0, 12)
			BodyPad.PaddingBottom = UDim.new(0, 8)
			BodyPad.PaddingLeft = UDim.new(0, 28)
			BodyPad.PaddingRight = UDim.new(0, 28)

			TitleRow.Visible = true
			TabRow.Visible = true
			TitleRow.Parent = References["Navigation"]
			TabRow.Parent = References["Navigation"]
			BrandFlex.Parent = References["Brand"]
			TabsFlex.Parent = References["Tabs"]

			References["Brand"].Parent = TitleRow
			References["Brand"].LayoutOrder = 1
			References["Brand"].Size = UDim2.new(0, 280, 1, 0)
			BrandFlex.FlexMode = Enum.UIFlexMode.Fill
			BrandText.TextScaled = false
			BrandText.TextSize = 22
			BrandText.AnchorPoint = Vector2.new(0, 0)
			BrandText.Position = UDim2.fromOffset(48, 6)
			BrandText.Size = UDim2.new(1, -16, 0, 24)
			Subtitle.Visible = true

			References["Tabs"].Parent = TabRow
			References["Tabs"].LayoutOrder = 1
			References["Tabs"].Size = UDim2.new(0, 200, 1, 0)
			TabsFlex.FlexMode = Enum.UIFlexMode.Fill

			References["Search"].Parent = TabRow
			References["Search"].LayoutOrder = 2
			References["Search"].Size = UDim2.fromOffset(210, 58)

			References["Menu"].Parent = TabRow
			References["Menu"].LayoutOrder = 3
			References["Menu"].Size = UDim2.fromOffset(132, 54)

			local TabScroll = References["ScrollingFrame"]
			local TabList = References["UIListLayout"]
			local TabPad = References["UIPadding"]

			TabScroll.AutomaticCanvasSize = Enum.AutomaticSize.X
			TabScroll.CanvasSize = UDim2.fromOffset(0, 0)
			TabScroll.ScrollingDirection = Enum.ScrollingDirection.X
			TabScroll.ScrollBarThickness = 0
			TabList.FillDirection = Enum.FillDirection.Horizontal
			TabList.HorizontalFlex = Enum.UIFlexAlignment.None
			TabList.VerticalFlex = Enum.UIFlexAlignment.None
			TabList.Padding = UDim.new(0, 4)
			TabList.HorizontalAlignment = Enum.HorizontalAlignment.Left
			TabList.VerticalAlignment = Enum.VerticalAlignment.Center
			TabPad.PaddingLeft = UDim.new(0, 4)
			TabPad.PaddingRight = UDim.new(0, 4)

			References["SettingsLabel"].TextScaled = false
			References["SettingsLabel"].TextSize = 15
			References["SettingsLabel"].Position = UDim2.new(0, 36, 0.5, 0)
			References["SettingsLabel"].Size = UDim2.new(1, -44, 0, 16)
			References["ImageLabel_12"].Position = UDim2.new(0, 12, 0.5, 0)
			References["ImageLabel_12"].Size = UDim2.fromOffset(18, 18)
		end

		local FlowSpans = {
			ActionLabel = true,
			ActionLabelGroupGap = true,
			ActionSeparator = true,
			ActionParagraph = true,
			ActionDropdown2 = true,
		}

		local ApplySectionFlow
		ApplySectionFlow = function(section)
			if not section or not section.References then
				return
			end

			local Full = Theme.IsFullMax()
			local RowScale = 1
			local RowOffset = 0

			if Full then
				RowScale, RowOffset = PageColumnMetrics(PageScroll)
				section.ColumnScale = 1
				section.ColumnOffset = -8
			else
				section.ColumnScale = nil
				section.ColumnOffset = nil
			end

			local Limit = section.References["UISizeConstraint_7"]

			if Limit then
				Limit.MinSize = Vector2.new(Full and 0 or 400, 0)
			end

			local Frame = section.References["SectionFrame"]
			local Base = section.LayoutBaseSizes and section.LayoutBaseSizes.SectionFrame

			if Frame then
				if Full then
					Frame.Size = UDim2.new(1, -8, Frame.Size.Y.Scale, Frame.Size.Y.Offset)
					Frame.BackgroundTransparency = 1
				elseif Base then
					Frame.Size = UDim2.new(Base.X.Scale, Base.X.Offset, Frame.Size.Y.Scale, Frame.Size.Y.Offset)
				end
			end

			local SectionStroke = section.References["UIStroke_7"]

			if SectionStroke then
				SectionStroke.Transparency = Full and 1 or 0
			end

			local Layout = section.References["UIListLayout_6"]

			if Layout then
				if Full then
					Layout.FillDirection = Enum.FillDirection.Horizontal
					Layout.Wraps = true
					Layout.Padding = UDim.new(0, 8)
					Layout.HorizontalAlignment = Enum.HorizontalAlignment.Left
				else
					Layout.FillDirection = Enum.FillDirection.Vertical
					Layout.Wraps = false
					Layout.Padding = UDim.new(0, ActionsListLayoutPadding)
				end
			end

			local Actions = section.References["Actions"]

			if not Actions then
				return
			end

			if Full and not section.FlowWatch then
				section.FlowWatch = true
				section.Signals[#section.Signals + 1] = Actions.ChildAdded:Connect(function()
					section.FlowToken = (section.FlowToken or 0) + 1
					local Token = section.FlowToken

					task.defer(function()
						if section.FlowToken ~= Token or not Theme.IsFullMax() then
							return
						end

						ApplySectionFlow(section)
					end)
				end)
			end

			local Palette = Theme.GetPalette()
			local Children = Actions:GetChildren()

			for index = 1, #Children do
				local Child = Children[index]

				if not Child:IsA("GuiObject") then
					continue
				end

				if Child:GetAttribute("FlowXScale") == nil then
					Child:SetAttribute("FlowXScale", Child.Size.X.Scale)
					Child:SetAttribute("FlowXOffset", Child.Size.X.Offset)
					Child:SetAttribute("FlowTransparency", Child.BackgroundTransparency)
				end

				local Span = FlowSpans[Child.Name]
				local ScaleX = Child:GetAttribute("FlowXScale")
				local OffsetX = Child:GetAttribute("FlowXOffset")

				if Full then
					if Span then
						ScaleX = 1
						OffsetX = -4
					else
						ScaleX = RowScale
						OffsetX = RowOffset
					end
				end

				Child.Size = UDim2.new(ScaleX, OffsetX, Child.Size.Y.Scale, Child.Size.Y.Offset)

				if Span then
					continue
				end

				local Stroke = Child:FindFirstChild("FullMaxStroke")

				if Full then
					local Corner = Child:FindFirstChild("FullMaxCorner")

					if not Corner then
						Corner = Instance.new("UICorner")
						Corner.Name = "FullMaxCorner"
						Corner.CornerRadius = UDim.new(0, 8)
						Corner.Parent = Child
					end

					if not Stroke then
						Stroke = Instance.new("UIStroke")
						Stroke.Name = "FullMaxStroke"
						Stroke.Thickness = 1
						Stroke.Parent = Child
					end

					Child.BackgroundColor3 = Palette.Section
					Child.BackgroundTransparency = Theme.Transparency(Palette.SectionTransparency or 0)
					Stroke.Color = Palette.SectionStroke
					Stroke.Transparency = 0
				else
					Child.BackgroundTransparency = Child:GetAttribute("FlowTransparency")

					if Stroke then
						Stroke.Transparency = 1
					end
				end
			end

			local Options = section.SectionOptions

			if not Options then
				return
			end

			for optionIndex = 1, #Options do
				local Labels = Options[optionIndex].Labels

				if not Labels then
					continue
				end

				for labelIndex = 1, #Labels do
					local Label = Labels[labelIndex]
					local Card = Label.References and Label.References["Frame_11"]

					if Card then
						Card.Visible = not Full
					end
				end
			end
		end

		Object.ApplySectionFlow = function(_, section)
			ApplySectionFlow(section)
		end

		local RefreshColumns = function(force)
			if not DesignHost.Parent then
				return
			end

			local Scale = nil

			if Theme.IsFullMax() then
				Scale = PageColumnMetrics(PageScroll)
			end

			local Bucket = Scale or 0

			if not force and Bucket == ColumnBucket then
				return
			end

			ColumnBucket = Bucket

			for tabIndex = 1, #Object.Tabs do
				local Tab = Object.Tabs[tabIndex]

				if Tab.ApplyFullMax then
					Tab.ApplyFullMax(Theme.IsFullMax())
				end

				local Sections = Tab.Sections

				for sectionIndex = 1, #Sections do
					local Section = Sections[sectionIndex]
					ApplySectionFlow(Section)

					local Options = Section.SectionOptions

					if Options then
						for optionIndex = 1, #Options do
							local Labels = Options[optionIndex].Labels

							if Labels then
								for labelIndex = 1, #Labels do
									local Label = Labels[labelIndex]

									if Label.UpdateState then
										Label:UpdateState()
									end
								end
							end
						end
					end
				end
			end
		end

		local ApplyChrome = function()
			if not DesignHost.Parent then
				return
			end

			CaptureChrome()
			RestoreChrome()

			if Theme.IsFullMax() then
				ApplyFullChrome()
			end

			RefreshColumns(true)
			PaintStatus()
		end

		Theme.Listen(ApplyChrome)

		Object.Signals[#Object.Signals + 1] = TrackInterfaceConnection(PageScroll:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
			if Theme.IsFullMax() then
				RefreshColumns(false)
			end
		end))

		task.spawn(function()
			local MarketplaceService = game:GetService("MarketplaceService")
			local Ok, Info = pcall(MarketplaceService.GetProductInfo, MarketplaceService, game.PlaceId)

			if Ok and type(Info) == "table" and type(Info.Name) == "string" and Subtitle.Parent then
				Subtitle.Text = Info.Name
			end
		end)

		local Stats = game:GetService("Stats")

		local ReadPing = function()
			local Ok, Value = pcall(function()
				return Stats.Network.ServerStatsItem["Data Ping"]:GetValue()
			end)

			if Ok and type(Value) == "number" and Value >= 0 then
				return math.floor(Value + 0.5)
			end

			local Player = Players.LocalPlayer

			if not Player then
				return nil
			end

			local PingOk, Seconds = pcall(function()
				return Player:GetNetworkPing()
			end)

			if PingOk and type(Seconds) == "number" then
				return math.floor(Seconds * 1000 + 0.5)
			end

			return nil
		end

		Object.Threads[#Object.Threads + 1] = task.spawn(function()
			while Canvas.Parent do
				local Ping = ReadPing()

				if Ping then
					PingLabel.Text = string.format("%dms", Ping)
				end

				task.wait(1)
			end
		end)

		local HoverState = {}
		local FrameTweenObject = CreateTween(References["FloatingMaximize"])
		local DragStartedPosition = nil
		local DragEndedPosition = nil
	
		FrameTweenObject.UpdateProperty({
			BackgroundColor3 = true;
			Size = true;
		})
	
		local MouseModal = Instance.new("TextButton")
		MouseModal.Name = "MouseModal"
		MouseModal.Modal = true
		MouseModal.AutoButtonColor = false
		MouseModal.Active = false
		MouseModal.BackgroundTransparency = 1
		MouseModal.Text = ""
		MouseModal.Size = UDim2.fromOffset(0, 0)
		MouseModal.Visible = References["CanvasGroup"].Visible
		MouseModal.Parent = References["ScreenGui"]

		Object.Maximize = function(self)
			References["CanvasGroup"].Visible = true
			Library.OnWindowVisibilityChanged:Fire(Object, true)
		end
	
		Object.Minimize = function(self)
			Object:SearchHideSuggestions()
			References["CanvasGroup"].Visible = false

			if Object.SettingsPanel then
				Object.SettingsPanel.Close()
			end

			Library.OnWindowVisibilityChanged:Fire(Object, false)
		end

		Object.SetVisible = function(self, visible)
			if visible then
				Object:Maximize()
			else
				Object:Minimize()
			end
		end
		
		Object.Updated = function(self)
			HoverState.Hovering = false
			
			FrameTweenObject.SetProperty({
				BackgroundColor3 = Theme.GetPalette().Chip;
				Size = UDim2.new(0, 44, 0, 44)
			})
	
			FrameTweenObject.RestoreProperty()
	
			if not References["CanvasGroup"].Visible then
				Object:Maximize()
			else
				Object:Minimize()
			end
		end
	
		local MaximizeChipMoved = false

		local PlaceMaximizeChip = function()
			if MaximizeChipMoved or not References["FloatingMaximize"].Parent then
				return
			end

			local Window = References["CanvasGroup"]
			local Chip = References["FloatingMaximize"]
			local Parent = Chip.Parent
			local Bounds = Parent.AbsoluteSize
			local ChipW = Chip.AbsoluteSize.X
			local ChipH = Chip.AbsoluteSize.Y

			if ChipW < 1 then
				ChipW = 44
			end

			if ChipH < 1 then
				ChipH = 44
			end

			local X = Window.AbsolutePosition.X - Parent.AbsolutePosition.X + Window.AbsoluteSize.X + ChipW / 2 + 8
			local Y = Window.AbsolutePosition.Y - Parent.AbsolutePosition.Y + ChipH * 2
			local MinX = ChipW / 2 + 8
			local MinY = ChipH / 2 + 8

			Chip.Position = UDim2.fromOffset(
				math.clamp(X, MinX, math.max(MinX, Bounds.X - ChipW / 2 - 8)),
				math.clamp(Y, MinY, math.max(MinY, Bounds.Y - ChipH / 2 - 8))
			)
		end

		PlaceMaximizeChip()
		References["CanvasGroup"]:GetPropertyChangedSignal("AbsolutePosition"):Connect(PlaceMaximizeChip)
		References["CanvasGroup"]:GetPropertyChangedSignal("AbsoluteSize"):Connect(PlaceMaximizeChip)
	
		Object.SearchFilteredInstances = {}
		Object.SearchVisibleInstances = {}

		local SearchSuggestMaxRows = 7
		local SearchSuggestVisibleRows = 5
		local SearchSuggestRowHeight = function()
			return math.max(28, math.floor(42 * LayoutScale(References["TextBoxFrame"]) + 0.5))
		end

		local SearchSuggestTitleSize = function()
			return math.max(12, math.floor(14 * LayoutScale(References["TextBoxFrame"]) + 0.5))
		end

		local SearchSuggestPathSize = function()
			return math.max(10, math.floor(12 * LayoutScale(References["TextBoxFrame"]) + 0.5))
		end
		local SearchSuggestRows = {}
		local SearchCurrentEntries = {}
		local SearchSelectedIndex = 0
		local SearchTeardown = false

		Theme.Listen(function()
			local Palette = Theme.GetPalette()

			for index = 1, #SearchSuggestRows do
				local Row = SearchSuggestRows[index]

				Row.Path.TextColor3 = Palette.Muted
				Row.Title.TextColor3 = Palette.Text
			end
		end)

		local SearchApplyRowHighlight = function()
			for index = 1, #SearchSuggestRows do
				local Row = SearchSuggestRows[index]

				if not Row.Button.Visible then
					continue
				end

				Row.Button.BackgroundTransparency = index == SearchSelectedIndex and 0.82 or 1
			end
		end

		local SearchSuggestPanel = Instance.new("Frame")
		SearchSuggestPanel.Name = "SearchSuggestions"
		SearchSuggestPanel.Visible = false
		SearchSuggestPanel.Active = false
		SearchSuggestPanel.BackgroundColor3 = References["Navigation"].BackgroundColor3
		SearchSuggestPanel.BackgroundTransparency = 0
		SearchSuggestPanel.BorderSizePixel = 0
		SearchSuggestPanel.AnchorPoint = Vector2.new(0, 0)
		SearchSuggestPanel.Position = UDim2.fromOffset(0, 0)
		SearchSuggestPanel.Size = UDim2.fromOffset(0, 0)
		SearchSuggestPanel.ZIndex = 5
		SearchSuggestPanel.ClipsDescendants = true
		SearchSuggestPanel.Parent = References["ScreenGui"]
		Object.SearchSuggestPanel = SearchSuggestPanel

		local ColorPickerOverlayGui = Instance.new("ScreenGui")
		ColorPickerOverlayGui.Name = "NativeColorPickerOverlay"
		ColorPickerOverlayGui.ResetOnSpawn = false
		ColorPickerOverlayGui.DisplayOrder = 1001
		ColorPickerOverlayGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
		ColorPickerOverlayGui.IgnoreGuiInset = true
		ColorPickerOverlayGui.Enabled = true
		ColorPickerOverlayGui.Parent = Parent

		local ColorPickerModalVeil = Instance.new("Frame")
		ColorPickerModalVeil.Name = "ColorPickerVeil"
		ColorPickerModalVeil.Visible = false
		ColorPickerModalVeil.Active = true
		ColorPickerModalVeil.BackgroundTransparency = 1
		ColorPickerModalVeil.BorderSizePixel = 0
		ColorPickerModalVeil.Size = UDim2.fromScale(1, 1)
		ColorPickerModalVeil.ZIndex = 1
		ColorPickerModalVeil.Parent = ColorPickerOverlayGui

		Object.ColorPickerOverlayGui = ColorPickerOverlayGui
		Object.ColorPickerModalVeil = ColorPickerModalVeil

		local ColorPickerPopoverRoot = Instance.new("Frame")
		ColorPickerPopoverRoot.Name = "ColorPickerPopover"
		ColorPickerPopoverRoot.Visible = false
		ColorPickerPopoverRoot.Active = true
		ColorPickerPopoverRoot.BackgroundColor3 = Color3.fromRGB(31, 35, 43)
		ColorPickerPopoverRoot.BackgroundTransparency = 0
		ColorPickerPopoverRoot.BorderSizePixel = 0
		ColorPickerPopoverRoot.ClipsDescendants = true
		ColorPickerPopoverRoot.AnchorPoint = Vector2.new(1, 0)
		ColorPickerPopoverRoot.Position = UDim2.fromOffset(0, 0)
		ColorPickerPopoverRoot.Size = UDim2.fromOffset(ColorPickerPopoverWidth, ColorPickerPopoverHeight)
		ColorPickerPopoverRoot.ZIndex = 2
		ColorPickerPopoverRoot.Parent = ColorPickerOverlayGui

		local ColorPickerPopoverCorner = Instance.new("UICorner")
		ColorPickerPopoverCorner.CornerRadius = UDim.new(0, 8)
		ColorPickerPopoverCorner.Parent = ColorPickerPopoverRoot

		local ColorPickerPopoverStroke = Instance.new("UIStroke")
		ColorPickerPopoverStroke.Color = Color3.fromRGB(255, 255, 255)
		ColorPickerPopoverStroke.Transparency = 0.5
		ColorPickerPopoverStroke.Thickness = 1
		ColorPickerPopoverStroke.Parent = ColorPickerPopoverRoot

		local ColorPickerPreviewTop = ColorPickerRootPadding
		local ColorPickerPreviewHeight = 20
		local ColorPickerPickerTop = ColorPickerPreviewTop + ColorPickerPreviewHeight + 10
		local ColorPickerRgbTop = ColorPickerPickerTop + ColorPickerSvSize + 10

		local ColorPickerPreview = Instance.new("Frame")
		ColorPickerPreview.Name = "Preview"
		ColorPickerPreview.BorderSizePixel = 0
		ColorPickerPreview.Position = UDim2.fromOffset(ColorPickerRootPadding, ColorPickerPreviewTop)
		ColorPickerPreview.Size = UDim2.new(1, -ColorPickerRootPadding * 2, 0, ColorPickerPreviewHeight)
		ColorPickerPreview.ZIndex = 3
		ColorPickerPreview.Parent = ColorPickerPopoverRoot

		local ColorPickerPreviewCorner = Instance.new("UICorner")
		ColorPickerPreviewCorner.CornerRadius = UDim.new(0, 4)
		ColorPickerPreviewCorner.Parent = ColorPickerPreview

		local ColorPickerPreviewStroke = Instance.new("UIStroke")
		ColorPickerPreviewStroke.Color = Color3.fromRGB(45, 45, 45)
		ColorPickerPreviewStroke.Thickness = 0.75
		ColorPickerPreviewStroke.Parent = ColorPickerPreview

		local ColorPickerPickerRow = Instance.new("Frame")
		ColorPickerPickerRow.BackgroundTransparency = 1
		ColorPickerPickerRow.Position = UDim2.fromOffset(ColorPickerRootPadding, ColorPickerPickerTop)
		ColorPickerPickerRow.Size = UDim2.fromOffset(ColorPickerSvSize + ColorPickerPanelGap + ColorPickerHueWidth, ColorPickerSvSize)
		ColorPickerPickerRow.ZIndex = 3
		ColorPickerPickerRow.Parent = ColorPickerPopoverRoot

		local ColorPickerSvBase = Instance.new("ImageButton")
		ColorPickerSvBase.Name = "SvPlane"
		ColorPickerSvBase.AutoButtonColor = false
		ColorPickerSvBase.BorderSizePixel = 0
		ColorPickerSvBase.Size = UDim2.fromOffset(ColorPickerSvSize, ColorPickerSvSize)
		ColorPickerSvBase.ZIndex = 3
		ColorPickerSvBase.Parent = ColorPickerPickerRow

		local ColorPickerSvCorner = Instance.new("UICorner")
		ColorPickerSvCorner.CornerRadius = UDim.new(0, 6)
		ColorPickerSvCorner.Parent = ColorPickerSvBase

		local ColorPickerSvWhite = Instance.new("Frame")
		ColorPickerSvWhite.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		ColorPickerSvWhite.BorderSizePixel = 0
		ColorPickerSvWhite.Size = UDim2.fromScale(1, 1)
		ColorPickerSvWhite.Active = false
		ColorPickerSvWhite.ZIndex = 4
		ColorPickerSvWhite.Parent = ColorPickerSvBase

		local ColorPickerSvWhiteGrad = Instance.new("UIGradient")
		ColorPickerSvWhiteGrad.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(1, 1),
		})
		ColorPickerSvWhiteGrad.Parent = ColorPickerSvWhite

		local ColorPickerSvBlack = Instance.new("Frame")
		ColorPickerSvBlack.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
		ColorPickerSvBlack.BorderSizePixel = 0
		ColorPickerSvBlack.Size = UDim2.fromScale(1, 1)
		ColorPickerSvBlack.Active = false
		ColorPickerSvBlack.ZIndex = 5
		ColorPickerSvBlack.Parent = ColorPickerSvBase

		local ColorPickerSvBlackGrad = Instance.new("UIGradient")
		ColorPickerSvBlackGrad.Rotation = 90
		ColorPickerSvBlackGrad.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(1, 0),
		})
		ColorPickerSvBlackGrad.Parent = ColorPickerSvBlack

		local ColorPickerReticle = Instance.new("Frame")
		ColorPickerReticle.Name = "Reticle"
		ColorPickerReticle.AnchorPoint = Vector2.new(0.5, 0.5)
		ColorPickerReticle.BackgroundTransparency = 1
		ColorPickerReticle.Size = UDim2.fromOffset(12, 12)
		ColorPickerReticle.Active = false
		ColorPickerReticle.ZIndex = 6
		ColorPickerReticle.Parent = ColorPickerSvBase

		local ColorPickerReticleCorner = Instance.new("UICorner")
		ColorPickerReticleCorner.CornerRadius = UDim.new(1, 0)
		ColorPickerReticleCorner.Parent = ColorPickerReticle

		local ColorPickerReticleStroke = Instance.new("UIStroke")
		ColorPickerReticleStroke.Color = Color3.fromRGB(255, 255, 255)
		ColorPickerReticleStroke.Thickness = 2
		ColorPickerReticleStroke.Parent = ColorPickerReticle

		local ColorPickerHueStrip = Instance.new("ImageButton")
		ColorPickerHueStrip.Name = "HueStrip"
		ColorPickerHueStrip.AutoButtonColor = false
		ColorPickerHueStrip.AnchorPoint = Vector2.new(1, 0)
		ColorPickerHueStrip.Position = UDim2.new(1, 0, 0, 0)
		ColorPickerHueStrip.Size = UDim2.fromOffset(ColorPickerHueWidth, ColorPickerSvSize)
		ColorPickerHueStrip.BorderSizePixel = 0
		ColorPickerHueStrip.ZIndex = 3
		ColorPickerHueStrip.Parent = ColorPickerPickerRow

		local ColorPickerHueCorner = Instance.new("UICorner")
		ColorPickerHueCorner.CornerRadius = UDim.new(0, 4)
		ColorPickerHueCorner.Parent = ColorPickerHueStrip

		local ColorPickerHueGrad = Instance.new("UIGradient")
		ColorPickerHueGrad.Rotation = 90
		ColorPickerHueGrad.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 0, 0)),
			ColorSequenceKeypoint.new(0.17, Color3.fromRGB(255, 255, 0)),
			ColorSequenceKeypoint.new(0.33, Color3.fromRGB(0, 255, 0)),
			ColorSequenceKeypoint.new(0.5, Color3.fromRGB(0, 255, 255)),
			ColorSequenceKeypoint.new(0.67, Color3.fromRGB(0, 0, 255)),
			ColorSequenceKeypoint.new(0.83, Color3.fromRGB(255, 0, 255)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 0, 0)),
		})
		ColorPickerHueGrad.Parent = ColorPickerHueStrip

		local ColorPickerHueCursor = Instance.new("Frame")
		ColorPickerHueCursor.AnchorPoint = Vector2.new(0.5, 0.5)
		ColorPickerHueCursor.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		ColorPickerHueCursor.BorderSizePixel = 0
		ColorPickerHueCursor.Size = UDim2.new(1, 4, 0, 4)
		ColorPickerHueCursor.Active = false
		ColorPickerHueCursor.ZIndex = 4
		ColorPickerHueCursor.Parent = ColorPickerHueStrip

		local ColorPickerHueCursorStroke = Instance.new("UIStroke")
		ColorPickerHueCursorStroke.Color = Color3.fromRGB(45, 45, 45)
		ColorPickerHueCursorStroke.Thickness = 1
		ColorPickerHueCursorStroke.Parent = ColorPickerHueCursor

		local ColorPickerRgbRow = Instance.new("Frame")
		ColorPickerRgbRow.BackgroundTransparency = 1
		ColorPickerRgbRow.Position = UDim2.fromOffset(ColorPickerRootPadding, ColorPickerRgbTop)
		ColorPickerRgbRow.Size = UDim2.new(1, -ColorPickerRootPadding * 2, 0, 52)
		ColorPickerRgbRow.ZIndex = 3
		ColorPickerRgbRow.Parent = ColorPickerPopoverRoot

		local ColorPickerRgbLayout = Instance.new("UIListLayout")
		ColorPickerRgbLayout.FillDirection = Enum.FillDirection.Horizontal
		ColorPickerRgbLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
		ColorPickerRgbLayout.Padding = UDim.new(0, 6)
		ColorPickerRgbLayout.SortOrder = Enum.SortOrder.LayoutOrder
		ColorPickerRgbLayout.Parent = ColorPickerRgbRow

		local ColorPickerChannelBoxes = {}
		local ColorPickerChannelFields = {}
		local ColorPickerChannelLabels = { "R", "G", "B" }

		for ChannelIndex = 1, 3 do
			local ChannelWrap = Instance.new("Frame")
			ChannelWrap.BackgroundTransparency = 1
			ChannelWrap.LayoutOrder = ChannelIndex
			ChannelWrap.Size = UDim2.fromOffset(68, 52)
			ChannelWrap.Parent = ColorPickerRgbRow

			local ChannelLabel = Instance.new("TextLabel")
			ChannelLabel.BackgroundTransparency = 1
			ChannelLabel.FontFace = Font.new("rbxasset://fonts/families/SourceSansPro.json", Enum.FontWeight.SemiBold, Enum.FontStyle.Normal)
			ChannelLabel.Text = ColorPickerChannelLabels[ChannelIndex]
			ChannelLabel.TextColor3 = ColorPickerMuted
			ChannelLabel.TextSize = 12
			ChannelLabel.Size = UDim2.new(1, 0, 0, 14)
			ChannelLabel.Parent = ChannelWrap

			local ChannelField = Instance.new("Frame")
			ChannelField.BackgroundColor3 = ColorPickerFieldFill
			ChannelField.BackgroundTransparency = 0.88
			ChannelField.BorderSizePixel = 0
			ChannelField.Position = UDim2.fromOffset(0, 18)
			ChannelField.Size = UDim2.new(1, 0, 0, 22)
			ChannelField.Parent = ChannelWrap

			local ChannelCorner = Instance.new("UICorner")
			ChannelCorner.CornerRadius = UDim.new(0, 4)
			ChannelCorner.Parent = ChannelField

			local ChannelStroke = Instance.new("UIStroke")
			ChannelStroke.Color = Color3.fromRGB(45, 45, 45)
			ChannelStroke.Thickness = 0.75
			ChannelStroke.Parent = ChannelField

			local ChannelBox = Instance.new("TextBox")
			ChannelBox.ClearTextOnFocus = false
			ChannelBox.FontFace = Font.new("rbxasset://fonts/families/SourceSansPro.json", Enum.FontWeight.SemiBold, Enum.FontStyle.Normal)
			ChannelBox.Text = "0"
			ChannelBox.TextColor3 = Color3.fromRGB(255, 255, 255)
			ChannelBox.TextSize = 14
			ChannelBox.BackgroundTransparency = 1
			ChannelBox.BorderSizePixel = 0
			ChannelBox.Size = UDim2.new(1, -8, 1, 0)
			ChannelBox.Position = UDim2.fromOffset(4, 0)
			ChannelBox.Parent = ChannelField

			ColorPickerChannelBoxes[ChannelIndex] = ChannelBox
			ColorPickerChannelFields[#ColorPickerChannelFields + 1] = {
				Field = ChannelField,
				Stroke = ChannelStroke,
				Label = ChannelLabel,
			}
		end

		Theme.Listen(function()
			local Palette = Theme.GetPalette()

			ColorPickerPopoverRoot.BackgroundColor3 = Palette.Section
			ColorPickerPopoverRoot.BackgroundTransparency = Theme.Transparency(0.04)
			ColorPickerPopoverStroke.Color = Palette.SectionStroke
			ColorPickerPreviewStroke.Color = Palette.SectionStroke
			ColorPickerHueCursorStroke.Color = Palette.Text

			for index = 1, #ColorPickerChannelFields do
				local Channel = ColorPickerChannelFields[index]

				Channel.Field.BackgroundColor3 = Palette.Control
				Channel.Stroke.Color = Palette.SectionStroke
				Channel.Label.TextColor3 = Palette.Muted
				ColorPickerChannelBoxes[index].TextColor3 = Palette.Text
			end
		end)

		Object.ColorPickerPopover = {
			Root = ColorPickerPopoverRoot,
			Preview = ColorPickerPreview,
			SvBase = ColorPickerSvBase,
			Reticle = ColorPickerReticle,
			HueStrip = ColorPickerHueStrip,
			HueCursor = ColorPickerHueCursor,
			ChannelBoxes = ColorPickerChannelBoxes,
			Owner = nil,
			DragMode = nil,
			Syncing = false,
			Veil = ColorPickerModalVeil,
		}

		Object.ColorPickerPopoverRoot = ColorPickerPopoverRoot

		Object.SetColorPickerOverlayVisible = function(self, visible)
			if self.ColorPickerModalVeil then
				self.ColorPickerModalVeil.Visible = visible == true
			end
		end

		local ColorPickerRefreshPosition = function()
			local Host = Object.ColorPickerPopover
			local Owner = Host and Host.Owner

			if not Host or not Owner or not ColorPickerPopoverRoot.Visible then
				return
			end

			local Anchor = Owner.PopoverAnchor

			if not Anchor or not Anchor.Parent then
				return
			end

			local AnchorPos = Anchor.AbsolutePosition
			local AnchorSize = Anchor.AbsoluteSize
			local Viewport = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1920, 1080)
			local Gap = 6
			local PagePadding = 12
			local Page = References["Page"]
			local PageLeft = Page and Page.AbsolutePosition.X or 0
			local PageRight = Page and (Page.AbsolutePosition.X + Page.AbsoluteSize.X) or Viewport.X
			local RightEdge = AnchorPos.X + AnchorSize.X
			local OffsetY = AnchorPos.Y + AnchorSize.Y + Gap

			ColorPickerPopoverRoot.AnchorPoint = Vector2.new(1, 0)

			if OffsetY + ColorPickerPopoverHeight > Viewport.Y - Gap then
				OffsetY = AnchorPos.Y - ColorPickerPopoverHeight - Gap
			end

			OffsetY = math.clamp(OffsetY, Gap, math.max(Gap, Viewport.Y - ColorPickerPopoverHeight - Gap))

			local PopoverRight = RightEdge
			local PopoverLeft = PopoverRight - ColorPickerPopoverWidth

			if PopoverLeft < PageLeft + PagePadding then
				PopoverLeft = PageLeft + PagePadding
				PopoverRight = PopoverLeft + ColorPickerPopoverWidth
			end

			if PopoverRight > PageRight - PagePadding then
				PopoverRight = PageRight - PagePadding
				PopoverLeft = PopoverRight - ColorPickerPopoverWidth
			end

			ColorPickerPopoverRoot.Position = UDim2.fromOffset(PopoverRight, OffsetY)
		end

		Object.ColorPickerRefreshPosition = ColorPickerRefreshPosition

		local RefreshColorPickerWithWindow = function()
			if ColorPickerPopoverRoot.Visible then
				ColorPickerRefreshPosition()
			end
		end

		References["CanvasGroup"]:GetPropertyChangedSignal("AbsolutePosition"):Connect(RefreshColorPickerWithWindow)
		References["CanvasGroup"]:GetPropertyChangedSignal("AbsoluteSize"):Connect(RefreshColorPickerWithWindow)

		Object.HideColorPickerPopover = function(self)
			local Host = self.ColorPickerPopover

			if not Host or not Host.Root.Visible then
				self:SetColorPickerOverlayVisible(false)
				return
			end

			if Host.Owner then
				Host.Owner:ClosePopover(false)
				return
			end

			Host.DragMode = nil
			Host.Root.Visible = false
			self:SetColorPickerOverlayVisible(false)
		end

		local SearchSuggestCorner = Instance.new("UICorner")
		SearchSuggestCorner.CornerRadius = UDim.new(0, 6)
		SearchSuggestCorner.Parent = SearchSuggestPanel

		local SearchSuggestStroke = Instance.new("UIStroke")
		SearchSuggestStroke.Color = References["UIStroke_2"].Color
		SearchSuggestStroke.Thickness = References["UIStroke_2"].Thickness
		SearchSuggestStroke.Parent = SearchSuggestPanel

		Theme.Listen(function()
			local Palette = Theme.GetPalette()

			SearchSuggestPanel.BackgroundColor3 = Palette.Navigation
			SearchSuggestStroke.Color = Palette.SectionStroke
		end)

		local SearchSuggestList = Instance.new("ScrollingFrame")
		SearchSuggestList.Name = "List"
		SearchSuggestList.Size = UDim2.fromScale(1, 1)
		SearchSuggestList.Active = false
		SearchSuggestList.BackgroundTransparency = 1
		SearchSuggestList.BorderSizePixel = 0
		SearchSuggestList.ScrollBarThickness = 3
		SearchSuggestList.CanvasSize = UDim2.fromOffset(0, 0)
		SearchSuggestList.AutomaticCanvasSize = Enum.AutomaticSize.Y
		SearchSuggestList.Parent = SearchSuggestPanel

		local SearchSuggestLayout = Instance.new("UIListLayout")
		SearchSuggestLayout.SortOrder = Enum.SortOrder.LayoutOrder
		SearchSuggestLayout.Parent = SearchSuggestList

		local SearchConfigMatches = function(actionConfig, query, pathText)
			if query == "" then
				return false
			end

			local Needle = query:lower()

			if pathText ~= "" and pathText:lower():find(Needle, 1, true) then
				return true
			end

			for _, value in actionConfig do
				if typeof(value) == "table" then
					for _, nested in value do
						if typeof(nested) == "string" and nested:lower():find(Needle, 1, true) then
							return true
						end
					end

					continue
				end

				if typeof(value) == "string" and value:lower():find(Needle, 1, true) then
					return true
				end
			end

			return false
		end

		local SearchBuildPath = function(tab, sectionOption, label)
			local TabText = tab.config.Text or "Tab"
			local OptionText = sectionOption.config.Text or "Section"
			local HeaderText = label.config.Header or "Group"

			return TabText .. " > " .. OptionText .. " > " .. HeaderText
		end

		local SearchSuggestGap = 10

		local SearchUpdateSuggestPosition = function(rowCount)
			rowCount = rowCount or 0

			if SearchTeardown or not SearchSuggestPanel.Parent then
				return
			end

			if not References["CanvasGroup"].Visible then
				SearchSuggestPanel.Visible = false
				return
			end

			local TextBoxFrame = References["TextBoxFrame"]
			local SearchFrame = References["Search"]
			local FramePosition = TextBoxFrame.AbsolutePosition
			local FrameSize = TextBoxFrame.AbsoluteSize
			local VisibleRows = math.min(rowCount, SearchSuggestVisibleRows)
			local Height = math.max(0, VisibleRows) * SearchSuggestRowHeight() + 4
			local OffsetY = SearchFrame.AbsolutePosition.Y
				+ SearchFrame.AbsoluteSize.Y
				+ SearchSuggestGap
				+ FrameSize.Y

			SearchSuggestPanel.Position = UDim2.fromOffset(FramePosition.X, OffsetY)
			SearchSuggestPanel.Size = UDim2.fromOffset(FrameSize.X, Height)
		end

		local SearchRefreshSuggestPosition = function()
			if SearchTeardown or not SearchSuggestPanel.Visible then
				return
			end

			local VisibleCount = 0

			for index = 1, #SearchSuggestRows do
				if SearchSuggestRows[index].Button.Visible then
					VisibleCount += 1
				end
			end

			SearchUpdateSuggestPosition(VisibleCount)
		end

		Theme.ListenScale(function()
			local RowHeight = SearchSuggestRowHeight()
			local TitleSize = SearchSuggestTitleSize()
			local PathSize = SearchSuggestPathSize()

			for index = 1, #SearchSuggestRows do
				local Row = SearchSuggestRows[index]

				Row.Button.Size = UDim2.new(1, -4, 0, RowHeight)
				Row.Title.TextSize = TitleSize
				Row.Path.TextSize = PathSize
			end

			SearchRefreshSuggestPosition()

			if Object.ColorPickerRefreshPosition then
				Object:ColorPickerRefreshPosition()
			end
		end)

		local SearchPointInside = function(guiObject, point)
			if not guiObject or not guiObject.Visible then
				return false
			end

			local Position = guiObject.AbsolutePosition
			local Size = guiObject.AbsoluteSize

			return point.X >= Position.X
				and point.X <= Position.X + Size.X
				and point.Y >= Position.Y
				and point.Y <= Position.Y + Size.Y
		end

		Object.SearchHideSuggestions = function(_self)
			if SearchTeardown then
				return
			end

			SearchSuggestPanel.Visible = false
			SearchSelectedIndex = 0
			SearchCurrentEntries = {}
		end

		Object.SearchRenderSuggestions = function(self, entries)
			for index = 1, #SearchSuggestRows do
				SearchSuggestRows[index].Button.Visible = false
			end

			SearchCurrentEntries = entries
			SearchSelectedIndex = #entries > 0 and 1 or 0

			if #entries == 0 then
				SearchSuggestPanel.Visible = false
				return
			end

			SearchUpdateSuggestPosition(#entries)

			for index = 1, #entries do
				local Entry = entries[index]
				local Row = SearchSuggestRows[index]

				if not Row then
					local RowIndex = index
					local Button = Instance.new("TextButton")
					Button.AutoButtonColor = false
					Button.BackgroundColor3 = ControlColor()
					Theme.Bind(Button, "Control")
					Button.BackgroundTransparency = 1
					Button.BorderSizePixel = 0
					Button.Size = UDim2.new(1, -4, 0, SearchSuggestRowHeight())
					Button.Text = ""
					Button.Active = true
					Button.ZIndex = 2
					Button.Parent = SearchSuggestList

					local Title = Instance.new("TextLabel")
					Title.Name = "Title"
					Title.BackgroundTransparency = 1
					Title.FontFace = Font.new("rbxasset://fonts/families/SourceSansPro.json", Enum.FontWeight.SemiBold, Enum.FontStyle.Normal)
					Title.TextColor3 = Theme.GetPalette().Text
					Title.TextSize = SearchSuggestTitleSize()
					Title.RichText = true
					Title.TextXAlignment = Enum.TextXAlignment.Left
					Title.TextTruncate = Enum.TextTruncate.AtEnd
					Title.Position = UDim2.new(0, 10, 0, 8)
					Title.Size = UDim2.new(1, -20, 0, 16)
					Title.Active = false
					Title.ZIndex = 3
					Title.Parent = Button

					local Path = Instance.new("TextLabel")
					Path.Name = "Path"
					Path.BackgroundTransparency = 1
					Path.FontFace = Font.new("rbxasset://fonts/families/SourceSansPro.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal)
					Path.TextColor3 = Theme.GetPalette().Muted
					Path.TextSize = SearchSuggestPathSize()
					Path.RichText = true
					Path.TextXAlignment = Enum.TextXAlignment.Left
					Path.TextTruncate = Enum.TextTruncate.AtEnd
					Path.Position = UDim2.new(0, 10, 0, 24)
					Path.Size = UDim2.new(1, -20, 0, 14)
					Path.Active = false
					Path.ZIndex = 3
					Path.Parent = Button

					local RowSignals = {
						Button.MouseEnter:Connect(function()
							SearchSelectedIndex = RowIndex
							SearchApplyRowHighlight()
						end),
						Button.MouseLeave:Connect(function()
							SearchApplyRowHighlight()
						end),
						Button.MouseButton1Click:Connect(function()
							local RowEntry = SearchSuggestRows[RowIndex] and SearchSuggestRows[RowIndex].Entry

							if RowEntry then
								Object:SearchNavigateTo(RowEntry)
							end
						end),
					}

					Row = {
						Button = Button;
						Title = Title;
						Path = Path;
						Entry = nil;
						Signals = RowSignals;
					}

					SearchSuggestRows[index] = Row
				end

				Row.Button.Visible = true
				Row.Button.LayoutOrder = index
				Row.Title.Text = Entry.Title
				Row.Path.Text = Entry.Path
				Row.Entry = Entry
			end

			SearchSuggestPanel.Visible = true
			SearchApplyRowHighlight()
		end

		Object.SearchCollectSuggestions = function(self, query)
			local Entries = {}
			local Seen = {}

			if query == "" then
				return Entries
			end

			local TryAdd = function(entry)
				local Key = (entry.Kind or "") .. "|" .. (entry.Title or "") .. "|" .. (entry.Path or "")

				if Seen[Key] then
					return false
				end

				Seen[Key] = true
				Entries[#Entries + 1] = entry

				return #Entries >= SearchSuggestMaxRows
			end

			for tabIndex = 1, #Object.Tabs do
				local Tab = Object.Tabs[tabIndex]
				local TabText = Tab.config.Text or "Tab"
				local TabPath = "Tab"

				if SearchConfigMatches(Tab.config, query, TabText) then
					if TryAdd({
						Kind = "Tab";
						Tab = Tab;
						Title = TabText;
						Path = TabPath;
						ScrollTarget = Tab.Sections[1] and Tab.Sections[1].References["SectionFrame"];
					}) then
						return Entries
					end
				end

				for sectionIndex = 1, #Tab.Sections do
					local Section = Tab.Sections[sectionIndex]

					for optionIndex = 1, #Section.SectionOptions do
						local SectionOption = Section.SectionOptions[optionIndex]
						local OptionText = SectionOption.config.Text or "Section"
						local SectionPath = TabText .. " > Section"

						if SearchConfigMatches(SectionOption.config, query, TabText .. " " .. OptionText) then
							if TryAdd({
								Kind = "Section";
								Tab = Tab;
								Section = Section;
								SectionOption = SectionOption;
								Title = OptionText;
								Path = SectionPath;
								ScrollTarget = Section.References["SectionFrame"];
							}) then
								return Entries
							end
						end

						for labelIndex = 1, #SectionOption.Labels do
							local Label = SectionOption.Labels[labelIndex]
							local HeaderText = Label.config.Header or "Group"
							local LabelPath = TabText .. " > " .. OptionText
							local LabelConfig = {
								Text = HeaderText;
								Description = Label.config.Description;
								Header = HeaderText;
							}

							if SearchConfigMatches(LabelConfig, query, LabelPath .. " " .. HeaderText) then
								if TryAdd({
									Kind = "Label";
									Tab = Tab;
									SectionOption = SectionOption;
									Label = Label;
									Title = HeaderText;
									Path = LabelPath;
									ScrollTarget = Label.References["ActionLabel"];
								}) then
									return Entries
								end
							end

							for actionIndex = 1, #Label.Actions do
								local Action = Label.Actions[actionIndex]
								local ActionConfig = Action.config
								local Path = SearchBuildPath(Tab, SectionOption, Label)
								local Title = ActionConfig.Text or ActionConfig.Header or "Control"

								if SearchConfigMatches(ActionConfig, query, Path) then
									if TryAdd({
										Kind = "Action";
										Action = Action;
										Tab = Tab;
										SectionOption = SectionOption;
										Label = Label;
										Title = Title;
										Path = Path;
										ScrollTarget = Action.References[1];
									}) then
										return Entries
									end
								end
							end
						end
					end
				end
			end

			return Entries
		end

		Object.SearchNavigateTo = function(self, entry)
			Object:SearchHideSuggestions()
			References["TextBox"].Text = ""

			if not entry.Tab.config.IsSelected then
				entry.Tab.config.IsSelected = true
				entry.Tab:UpdateAllState(false)
				entry.Tab:UpdateState()
			end

			if entry.SectionOption and not entry.SectionOption.config.IsSelected then
				entry.SectionOption.config.IsSelected = true
				entry.SectionOption:UpdateAllState(false)
				entry.SectionOption:UpdateState()
			end

			if entry.Label and entry.Label.UpdateState then
				entry.Label:UpdateState()
			end

			if entry.Action and entry.Action.References[1] then
				entry.Action.References[1].Visible = true
			end

			local ScrollTarget = entry.ScrollTarget

			if not ScrollTarget then
				return
			end

			task.defer(function()
				RunService.Heartbeat:Wait()
				RunService.Heartbeat:Wait()

				local Scroll = References["ScrollingFrame_2"]

				if not Scroll or not ScrollTarget then
					return
				end

				local OffsetY = LayoutOffset(Scroll, ScrollTarget.AbsolutePosition.Y - Scroll.AbsolutePosition.Y) + Scroll.CanvasPosition.Y - 32

				Scroll.CanvasPosition = Vector2.new(0, math.max(0, OffsetY))
			end)
		end

		Object.Signals[#Object.Signals + 1] = UserInputService.InputBegan:Connect(function(input, processed)
			if processed or not SearchSuggestPanel.Visible then
				return
			end

			if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then
				return
			end

			local Point = Vector2.new(input.Position.X, input.Position.Y)

			if SearchPointInside(References["TextBoxFrame"], Point) or SearchPointInside(SearchSuggestPanel, Point) then
				return
			end

			Object:SearchHideSuggestions()
		end)

		Object.Signals[#Object.Signals + 1] = References["CanvasGroup"]:GetPropertyChangedSignal("Visible"):Connect(function()
			MouseModal.Visible = References["CanvasGroup"].Visible

			if not References["CanvasGroup"].Visible then
				DescriptionOverlay.Visible = false
				Object:SearchHideSuggestions()
			end
		end)

		local SearchWindowMinimize = Object.Minimize

		Object.Minimize = function(self)
			Object:SearchHideSuggestions()
			Object:HideColorPickerPopover()

			return SearchWindowMinimize(self)
		end

		Object.CleanUp = function(self)
			SearchTeardown = true
			self:SearchHideSuggestions()
			self:HideColorPickerPopover()

			for index = 1, #SearchSuggestRows do
				local Row = SearchSuggestRows[index]
				local RowSignals = Row.Signals

				if RowSignals then
					for signalIndex = 1, #RowSignals do
						RowSignals[signalIndex]:Disconnect()
					end

					Row.Signals = nil
				end
			end

			table.clear(SearchSuggestRows)

			if SearchSuggestPanel.Parent then
				SearchSuggestPanel:Destroy()
			end

			self.SearchSuggestPanel = nil

			if self.ColorPickerOverlayGui and self.ColorPickerOverlayGui.Parent then
				self.ColorPickerOverlayGui:Destroy()
			end

			self.ColorPickerOverlayGui = nil
			self.ColorPickerModalVeil = nil
			self.ColorPickerPopoverRoot = nil
			self.ColorPickerPopover = nil
			self.ColorPickerRefreshPosition = nil

			if self.Minimize ~= SearchWindowMinimize then
				self.Minimize = SearchWindowMinimize
			end
		end

		Object.Signals[#Object.Signals + 1] = RunService.PreRender:Connect(function()
			SearchRefreshSuggestPosition()
			ColorPickerRefreshPosition()
		end)

		local ColorPickerApplyPointerSv = function(position)
			local Host = Object.ColorPickerPopover
			local Owner = Host and Host.Owner

			if not Owner then
				return
			end

			local SvBase = Host.SvBase
			local Origin = SvBase.AbsolutePosition
			local Size = SvBase.AbsoluteSize

			if Size.X < 1 or Size.Y < 1 then
				return
			end

			local Saturation = math.clamp((position.X - Origin.X) / Size.X, 0, 1)
			local Value = 1 - math.clamp((position.Y - Origin.Y) / Size.Y, 0, 1)

			Owner:_SetHsv(Owner._PickerH, Saturation, Value, false)
		end

		local ColorPickerApplyPointerHue = function(position)
			local Host = Object.ColorPickerPopover
			local Owner = Host and Host.Owner

			if not Owner then
				return
			end

			local HueStrip = Host.HueStrip
			local Origin = HueStrip.AbsolutePosition
			local Size = HueStrip.AbsoluteSize

			if Size.Y < 1 then
				return
			end

			local Hue = math.clamp((position.Y - Origin.Y) / Size.Y, 0, 1)

			Owner:_SetHsv(Hue, Owner._PickerS, Owner._PickerV, false)
		end

		local ColorPickerPointerFromInput = function(input)
			return Vector2.new(input.Position.X, input.Position.Y)
		end

		Object.Signals[#Object.Signals + 1] = ColorPickerModalVeil.InputBegan:Connect(function(input)
			if not ColorPickerPopoverRoot.Visible then
				return
			end

			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				Object:HideColorPickerPopover()
			end
		end)

		Object.Signals[#Object.Signals + 1] = ColorPickerSvBase.InputBegan:Connect(function(input)
			local Host = Object.ColorPickerPopover

			if not Host or not Host.Root.Visible then
				return
			end

			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				Host.DragMode = "sv"
				ColorPickerApplyPointerSv(ColorPickerPointerFromInput(input))
			end
		end)

		Object.Signals[#Object.Signals + 1] = ColorPickerHueStrip.InputBegan:Connect(function(input)
			local Host = Object.ColorPickerPopover

			if not Host or not Host.Root.Visible then
				return
			end

			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				Host.DragMode = "hue"
				ColorPickerApplyPointerHue(ColorPickerPointerFromInput(input))
			end
		end)

		Object.Signals[#Object.Signals + 1] = UserInputService.InputBegan:Connect(function(input, processed)
			local Host = Object.ColorPickerPopover

			if not Host or not Host.Root.Visible then
				return
			end

			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				local Position = ColorPickerPointerFromInput(input)

				if IsInside(Host.SvBase, Position) then
					Host.DragMode = "sv"
					ColorPickerApplyPointerSv(Position)
					return
				end

				if IsInside(Host.HueStrip, Position) then
					Host.DragMode = "hue"
					ColorPickerApplyPointerHue(Position)
					return
				end

				if IsInside(Host.Root, Position) then
					return
				end
			end

			if processed then
				return
			end

			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				local Position = ColorPickerPointerFromInput(input)
				local Owner = Host.Owner
				local Anchor = Owner and Owner.PopoverAnchor

				if not IsInside(Host.Root, Position) and (not Anchor or not IsInside(Anchor, Position)) then
					Object:HideColorPickerPopover()
				end
			elseif input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode == Enum.KeyCode.Escape then
				Object:HideColorPickerPopover()
			end
		end)

		Object.Signals[#Object.Signals + 1] = UserInputService.InputChanged:Connect(function(input)
			local Host = Object.ColorPickerPopover

			if not Host or not Host.Root.Visible or not Host.DragMode then
				return
			end

			if input.UserInputType ~= Enum.UserInputType.MouseMovement and input.UserInputType ~= Enum.UserInputType.Touch then
				return
			end

			local Position = Vector2.new(input.Position.X, input.Position.Y)

			if Host.DragMode == "sv" then
				ColorPickerApplyPointerSv(Position)
			elseif Host.DragMode == "hue" then
				ColorPickerApplyPointerHue(Position)
			end
		end)

		Object.Signals[#Object.Signals + 1] = UserInputService.InputEnded:Connect(function(input)
			local Host = Object.ColorPickerPopover

			if not Host or not Host.Root.Visible then
				return
			end

			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				if Host.DragMode then
					Host.DragMode = nil

					if Host.Owner then
						Host.Owner:_CommitColorPicker(true)
					end
				end
			end
		end)

		for ChannelIndex = 1, 3 do
			Object.Signals[#Object.Signals + 1] = ColorPickerChannelBoxes[ChannelIndex].FocusLost:Connect(function()
				local Host = Object.ColorPickerPopover
				local Owner = Host and Host.Owner

				if not Owner or Host.Syncing then
					return
				end

				local R = tonumber(ColorPickerChannelBoxes[1].Text)
				local G = tonumber(ColorPickerChannelBoxes[2].Text)
				local B = tonumber(ColorPickerChannelBoxes[3].Text)

				if not R or not G or not B then
					Owner:UpdateState()
					return
				end

				Owner:SetValue(Color3.fromRGB(ColorRgb.ClampChannel(R), ColorRgb.ClampChannel(G), ColorRgb.ClampChannel(B)), true)
			end)
		end

		Object.Signals[#Object.Signals + 1] = UserInputService.InputBegan:Connect(function(input, processed)
			if SearchTeardown or not SearchSuggestPanel.Visible or #SearchCurrentEntries == 0 then
				return
			end

			if input.UserInputType ~= Enum.UserInputType.Keyboard then
				return
			end

			if processed and input.KeyCode ~= Enum.KeyCode.Escape then
				return
			end

			if input.KeyCode == Enum.KeyCode.Up then
				SearchSelectedIndex = SearchSelectedIndex <= 1 and #SearchCurrentEntries or SearchSelectedIndex - 1
				SearchApplyRowHighlight()
			elseif input.KeyCode == Enum.KeyCode.Down then
				SearchSelectedIndex = SearchSelectedIndex >= #SearchCurrentEntries and 1 or SearchSelectedIndex + 1
				SearchApplyRowHighlight()
			elseif input.KeyCode == Enum.KeyCode.Return then
				local Entry = SearchCurrentEntries[SearchSelectedIndex]

				if Entry then
					Object:SearchNavigateTo(Entry)
				end
			elseif input.KeyCode == Enum.KeyCode.Escape then
				Object:SearchHideSuggestions()
			end
		end)

		Object.Signals[#Object.Signals + 1] = References["TextBox"]:GetPropertyChangedSignal("ContentText"):Connect(function()
			local String = References["TextBox"].ContentText

			if String == "" then
				Object:SearchHideSuggestions()

				for i, v in Object.SearchFilteredInstances do
					if v.Object.References[1].Name:match("^ActionLabel") then
						i.Visible = v.Object.ParentObject.config.IsSelected
					elseif v.Object.References[1].Name:match("^Action") then
						i.Visible = v.Object.ParentObject.ParentObject.config.IsSelected
					elseif v.Object.References[1].Name:match("^SectionFrame") then
						i.Visible = v.Object.ParentObject.ParentObject.config.IsSelected
					else
						i.Visible = v.Visible
					end

					Object.SearchFilteredInstances[i] = nil
				end

				for i, v in Object.SearchVisibleInstances do
					Object.SearchVisibleInstances[i] = nil
				end

				return
			end

			Object:SearchRenderSuggestions(Object:SearchCollectSuggestions(String))
		end)

		for _, signal in {StartDragEvent(References["CanvasGroup"], References["InputBox"])} do
			Object.Signals[#Object.Signals + 1] = signal
		end
	
		for _, signal in {StartDragEvent(References["FloatingMaximize"], References["InputBox_14"], function(isDragging, x, y)
			if isDragging then
				if not DragStartedPosition then
					DragStartedPosition = Vector2.new(x, y)
				end

				if DragStartedPosition and (Vector2.new(x, y) - DragStartedPosition).Magnitude > 6 then
					MaximizeChipMoved = true
				end
			else
				if not DragEndedPosition then
					DragEndedPosition = Vector2.new(x, y)
				end
			end
		end)} do
			Object.Signals[#Object.Signals + 1] = signal
		end
	
		for _, signal in {HoverEvent(References["InputBox_14"], function(isHovering, x ,y)
			if isHovering then
				FrameTweenObject.TweenProperty({
					BackgroundColor3 = Theme.GetPalette().Chip:Lerp(Color3.new(1, 1, 1), 0.08);
					Size = UDim2.new(0, 46, 0, 46)
				})
			else
				FrameTweenObject.RestoreProperty()
			end
		end, HoverState)} do
			Object.Signals[#Object.Signals + 1] = signal
		end
	
		for _, signal in {ClickEvent(References["InputBox_14"], function()
			if not DragStartedPosition or not DragEndedPosition then
				return
			end
	
			local Distance = (DragStartedPosition - DragEndedPosition).Magnitude
	
			if Distance <= 12.5 then
				Object:Updated()
			end
	
			DragStartedPosition = nil
			DragEndedPosition = nil
		end)} do
			Object.Signals[#Object.Signals + 1] = signal
		end

		local SettingsCallback = config.OnSettingsClick or config.SettingsCallback
		local SettingsPanel = Theme.Mount(References["Page"], References["ScreenGui"], Object)
		Object.SettingsPanel = SettingsPanel
		NoticeWindow = Object
		FlushNotices()

		if RecordsRestored then
			Notice("Auto Save", "Restored data")
		end

		Notice("Auto Save", AutoSaveOn and "On" or "Off")

		if Library.EnsureMenuToggleKeybind then
			Library:EnsureMenuToggleKeybind(Object)

			if SettingsPanel.MenuToggleRow and Library.MountMenuToggleSettingsRow then
				Library:MountMenuToggleSettingsRow(SettingsPanel.MenuToggleRow)
			end
		end

		local SettingsOpen = false
		local SettingsHover = false
		local SettingsHoverState = {}
		local SettingsTween = CreateTween(References["InputBox_13"])

		SettingsTween.UpdateProperty({
			BackgroundColor3 = true,
			BackgroundTransparency = true,
		})

		local RememberedTab = nil
		local TabText = Color3.fromRGB(243, 245, 247)

		local DeselectTabs = function()
			RememberedTab = nil

			for index = 1, #Object.Tabs do
				local Tab = Object.Tabs[index]

				if Tab.config.IsSelected then
					RememberedTab = Tab
					Tab.config.IsSelected = false
					Tab:UpdateState()
				end
			end
		end

		local RestoreTab = function()
			local Tab = RememberedTab or Object.Tabs[1]

			if not Tab then
				return
			end

			Tab.config.IsSelected = true
			Tab:UpdateAllState(false)
			Tab:UpdateState()
		end

		local PaintSettingsButton = function()
			local Accent = Theme.GetAccent()
			local Background = TabWash()
			local Transparency = 1
			local IconColor = Color3.fromRGB(255, 255, 255)

			if SettingsOpen then
				Transparency = 0.925
				IconColor = Accent
			elseif SettingsHover then
				Background = Accent
				Transparency = 0.8
				IconColor = Accent
			end

			SettingsTween.SetProperty({
				BackgroundColor3 = Background,
				BackgroundTransparency = Transparency,
			})
			SettingsTween.RestoreProperty()

			References["ImageLabel_12"].ImageColor3 = IconColor
			References["SettingsLabel"].TextColor3 = TabText
			References["SettingsBar"].BackgroundColor3 = Accent
			References["SettingsBar"].BackgroundTransparency = SettingsOpen and 0 or 1
		end

		Theme.Bind(References["CanvasGroup"], "Window")
		Theme.Bind(References["Navigation"], "Navigation")
		Theme.Bind(References["Page"], "Page")
		Theme.Bind(References["FloatingMaximize"], "Chip")
		Theme.Note(References["InputBox_13"], SettingsTween)
		Theme.Listen(function()
			FrameTweenObject.SetProperty({
				BackgroundColor3 = Theme.GetPalette().Chip,
				Size = UDim2.fromOffset(44, 44),
			})
		end)
		Theme.Listen(PaintSettingsButton)
		Theme.Apply(References["ScreenGui"])

		SettingsPanel.OnVisible(function(visible, restore)
			SettingsOpen = visible
			SettingsHover = false
			SettingsHoverState.Hovering = false
			PaintSettingsButton()

			if visible then
				DeselectTabs()
			elseif restore ~= false then
				RestoreTab()
			end
		end)

		for _, signal in {HoverEvent(References["InputBox_13"], function(isHovering)
			SettingsHover = isHovering

			if SettingsOpen then
				return
			end

			if isHovering then
				SettingsTween.TweenProperty({
					BackgroundColor3 = Theme.GetAccent(),
					BackgroundTransparency = 0.8,
				})
				References["ImageLabel_12"].ImageColor3 = Theme.GetAccent()
				References["SettingsLabel"].TextColor3 = TabText
			else
				PaintSettingsButton()
			end
		end, SettingsHoverState)} do
			Object.Signals[#Object.Signals + 1] = signal
		end

		for _, signal in {ClickEvent(References["InputBox_13"], function()
			SettingsPanel.Toggle()

			if SettingsCallback then
				task.spawn(SettingsCallback)
			end
		end)} do
			Object.Signals[#Object.Signals + 1] = signal
		end
	
		Theme.NoticeWindow = Object

		return Object 
	end

	do
	local NoticeTweens = {}
	local NoticeReflowToken = 0
	local NoticeLimit = 5
	local NoticeGap = 9
	local NoticeAnticipate = TweenInfo.new(0.09, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	local NoticePush = TweenInfo.new(0.28, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
	local NoticeEnter = TweenInfo.new(0.32, Enum.EasingStyle.Back, Enum.EasingDirection.Out)

	local CancelNoticeMotion = function(frame)
		local tween = NoticeTweens[frame]

		if not tween then
			return
		end

		tween:Cancel()
		NoticeTweens[frame] = nil
	end

	local PlayNoticeMotion = function(frame, info, props)
		CancelNoticeMotion(frame)

		local tween = TweenService:Create(frame, info, props)
		NoticeTweens[frame] = tween
		tween.Completed:Connect(function()
			if NoticeTweens[frame] == tween then
				NoticeTweens[frame] = nil
			end
		end)
		tween:Play()
	end

	local NoticePosition = function(distance, fromBottom)
		if fromBottom then
			return UDim2.new(0, 0, 1, -distance)
		end

		return UDim2.fromOffset(0, distance)
	end

	local NoticeDistance = function(frame, fromBottom)
		if fromBottom then
			return -frame.Position.Y.Offset
		end

		return frame.Position.Y.Offset
	end

	local ReflowNotices = function(window, arriving)
		local layout = window.References and window.References["UIListLayout_10"]

		if layout and layout.Parent then
			layout.Parent = nil
		end

		NoticeReflowToken += 1
		local token = NoticeReflowToken
		local list = window.Notifications
		local y = 0
		local spec = Theme.NoticeCorners[Theme.GetNoticeCorner()]
		local fromBottom = spec and spec.Bottom or false

		for index = #list, 1, -1 do
			local entry = list[index]
			local frame = entry.References and entry.References["Notification"]

			if frame and frame.Parent then
				local height = frame.Size.Y.Offset
				local targetY = y
				y += height + NoticeGap
				local anchored = (fromBottom and frame.AnchorPoint.Y == 1) or (not fromBottom and frame.AnchorPoint.Y == 0)

				frame.AnchorPoint = fromBottom and Vector2.new(0, 1) or Vector2.new(0, 0)

				if frame == arriving then
					frame.Position = NoticePosition(targetY - height - 6, fromBottom)
					task.delay(0.09, function()
						if token ~= NoticeReflowToken or not frame.Parent then
							return
						end

						PlayNoticeMotion(frame, NoticeEnter, {
							Position = NoticePosition(targetY, fromBottom),
						})
					end)
				elseif not anchored then
					frame.Position = NoticePosition(targetY, fromBottom)
				else
					local currentY = NoticeDistance(frame, fromBottom)

					if math.abs(targetY - currentY) < 1 then
						frame.Position = NoticePosition(targetY, fromBottom)
					else
						local nudge = 8

						if targetY < currentY then
							nudge = -8
						end

						PlayNoticeMotion(frame, NoticeAnticipate, {
							Position = NoticePosition(currentY - nudge, fromBottom),
						})
						task.delay(0.09, function()
							if token ~= NoticeReflowToken or not frame.Parent then
								return
							end

							PlayNoticeMotion(frame, NoticePush, {
								Position = NoticePosition(targetY, fromBottom),
							})
						end)
					end
				end
			end
		end
	end

	Theme.ReflowNotices = ReflowNotices

	Library.CreateNotification = function(self, config)
		config = config or {}
		local HasCallback = typeof(config.Callback) == "function"
		
		local Object = setmetatable({config = config}, self)
		Object.__index = Object

		while #self.Notifications >= NoticeLimit do
			local Oldest = self.Notifications[1]

			if not Oldest then
				table.remove(self.Notifications, 1)
				break
			end

			if Oldest.Dismiss then
				Oldest:Dismiss()
			else
				Oldest:Destroy()
			end

			if self.Notifications[1] == Oldest then
				table.remove(self.Notifications, 1)
			end
		end
	
		table.insert(self.Notifications, Object)
	
		local Parent = self.References["Notifications"]
		local References = GetReferenceFactory(self.References)
		local IconTile
		local Divider
		local Close
	
		Object.ParentObject = self
		Object.References = References
		Object.Signals = {}
		Object.Threads = {}
	
		do
			References["Notification"].AutomaticSize = Enum.AutomaticSize.None
			References["Notification"].BackgroundColor3 = Color3.fromRGB(24, 27, 34)
			References["Notification"].BackgroundTransparency = 0.05
			References["Notification"].BorderColor3 = Color3.fromRGB(0, 0, 0)
			References["Notification"].BorderSizePixel = 0
			References["Notification"].ClipsDescendants = false
			References["Notification"].LayoutOrder = Object.ParentObject.NotificationsId
			if Theme.NoticeCorners[Theme.GetNoticeCorner()].Bottom then
				References["Notification"].AnchorPoint = Vector2.new(0, 1)
				References["Notification"].Position = UDim2.new(0, 0, 1, 80)
			else
				References["Notification"].AnchorPoint = Vector2.new(0, 0)
				References["Notification"].Position = UDim2.fromOffset(0, -80)
			end
			References["Notification"].Size = UDim2.new(1, 0, 0, HasCallback and 94 or 64)
			References["Notification"].Name = "Notification" -- Frame
			References["Notification"].Parent = Parent -- StarterGui.ScreenGui.Notifications.Notification
			do
				References["UICorner_27"].BottomLeftRadius = UDim.new(0, 12)
				References["UICorner_27"].BottomRightRadius = UDim.new(0, 12)
				References["UICorner_27"].CornerRadius = UDim.new(0, 12)
				References["UICorner_27"].TopLeftRadius = UDim.new(0, 12)
				References["UICorner_27"].TopRightRadius = UDim.new(0, 12)
				References["UICorner_27"].Parent = References["Notification"] -- StarterGui.ScreenGui.Notifications.Notification.UICorner
			end
			do
				References["Button"].AnchorPoint = Vector2.new(0, 0)
				References["Button"].BackgroundColor3 = Color3.fromRGB(53.000004440546036, 63.00000384449959, 80.00000283122063)
				References["Button"].BorderColor3 = Color3.fromRGB(0, 0, 0)
				References["Button"].BorderSizePixel = 0
				References["Button"].Position = UDim2.new(0, 62, 0, 46)
				References["Button"].Size = UDim2.new(1, -74, 0, 23)
				References["Button"].Visible = HasCallback
				References["Button"].Name = "Button" -- Frame
				References["Button"].Parent = References["Notification"] -- StarterGui.ScreenGui.Notifications.Notification.Button
				do
					References["UICorner_28"].BottomLeftRadius = UDim.new(0, 4)
					References["UICorner_28"].BottomRightRadius = UDim.new(0, 4)
					References["UICorner_28"].CornerRadius = UDim.new(0, 4)
					References["UICorner_28"].TopLeftRadius = UDim.new(0, 4)
					References["UICorner_28"].TopRightRadius = UDim.new(0, 4)
					References["UICorner_28"].Parent = References["Button"] -- StarterGui.ScreenGui.Notifications.Notification.Button.UICorner
				end
				do
					References["TextLabel_16"].FontFace = Font.new("rbxasset://fonts/families/SourceSansPro.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal)
					References["TextLabel_16"].FontSize = Enum.FontSize.Size14
					References["TextLabel_16"].Text = config.CallbackText or "Try again"
					References["TextLabel_16"].RichText = true
					References["TextLabel_16"].TextColor3 = Color3.fromRGB(255, 255, 255)
					References["TextLabel_16"].TextScaled = true
					References["TextLabel_16"].TextSize = 14
					References["TextLabel_16"].TextWrap = true
					References["TextLabel_16"].TextWrapped = true
					References["TextLabel_16"].AnchorPoint = Vector2.new(0.5, 0.5)
					References["TextLabel_16"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)
					References["TextLabel_16"].BackgroundTransparency = 1
					References["TextLabel_16"].BorderColor3 = Color3.fromRGB(0, 0, 0)
					References["TextLabel_16"].BorderSizePixel = 0
					References["TextLabel_16"].Position = UDim2.new(0.5, 0, 0.5, 0)
					References["TextLabel_16"].Size = UDim2.new(0, 100, 0, 16)
					References["TextLabel_16"].Parent = References["Button"] -- StarterGui.ScreenGui.Notifications.Notification.Button.TextLabel
				end
			end
			do
				References["UIStroke_18"].Color = Color3.fromRGB(255, 255, 255)
				References["UIStroke_18"].Enabled = false
				References["UIStroke_18"].Thickness = 4
				References["UIStroke_18"].Transparency = 0.44999998807907104
				References["UIStroke_18"].Parent = References["Notification"] -- StarterGui.ScreenGui.Notifications.Notification.UIStroke
				do
					References["UIGradient_5"].Color = ColorSequence.new({ColorSequenceKeypoint.new(0, Color3.new(0.2235294133424759, 0.37254902720451355, 0.8392156958580017)), ColorSequenceKeypoint.new(0.20000000298023224, Color3.new(0.2862745225429535, 0.4901960790157318, 1)), ColorSequenceKeypoint.new(0.800000011920929, Color3.new(0.2235294133424759, 0.32156863808631897, 0.6039215922355652)), ColorSequenceKeypoint.new(1, Color3.new(0.1568627506494522, 0.2666666805744171, 0.6392157077789307))})
					References["UIGradient_5"].Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0, 0), NumberSequenceKeypoint.new(0.5, 0.5, 0), NumberSequenceKeypoint.new(1, 1, 0)})
					References["UIGradient_5"].Parent = References["UIStroke_18"] -- StarterGui.ScreenGui.Notifications.Notification.UIStroke.UIGradient
				end
			end
			do
				References["AccentStrip"].AnchorPoint = Vector2.new(0, 0.5)
				References["AccentStrip"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)
				References["AccentStrip"].BorderColor3 = Color3.fromRGB(0, 0, 0)
				References["AccentStrip"].BorderSizePixel = 0
				References["AccentStrip"].Position = UDim2.new(0, 0, 0, 32)
				References["AccentStrip"].Size = UDim2.fromOffset(3, 28)
				References["AccentStrip"].Visible = false
				References["AccentStrip"].Name = "AccentStrip" -- Frame
				References["AccentStrip"].Parent = References["Notification"] -- StarterGui.ScreenGui.Notifications.Notification.AccentStrip
				do
					References["UICorner_29"].BottomLeftRadius = UDim.new(0, 14)
					References["UICorner_29"].BottomRightRadius = UDim.new(0, 14)
					References["UICorner_29"].CornerRadius = UDim.new(0, 14)
					References["UICorner_29"].TopLeftRadius = UDim.new(0, 14)
					References["UICorner_29"].TopRightRadius = UDim.new(0, 14)
					References["UICorner_29"].Parent = References["AccentStrip"] -- StarterGui.ScreenGui.Notifications.Notification.AccentStrip.UICorner
				end
				do
					References["UIGradient_6"].Color = ColorSequence.new({ColorSequenceKeypoint.new(0, Color3.new(0.2235294133424759, 0.37254902720451355, 0.8392156958580017)), ColorSequenceKeypoint.new(0.20000000298023224, Color3.new(0.2862745225429535, 0.4901960790157318, 1)), ColorSequenceKeypoint.new(0.800000011920929, Color3.new(0.2235294133424759, 0.32156863808631897, 0.6039215922355652)), ColorSequenceKeypoint.new(1, Color3.new(0.1568627506494522, 0.2666666805744171, 0.6392157077789307))})
					References["UIGradient_6"].Rotation = 90
					References["UIGradient_6"].Parent = References["AccentStrip"] -- StarterGui.ScreenGui.Notifications.Notification.AccentStrip.UIGradient
				end
				do
					References["UIStroke_19"].Color = Color3.fromRGB(255, 255, 255)
					References["UIStroke_19"].Enabled = false
					References["UIStroke_19"].Thickness = 4
					References["UIStroke_19"].Transparency = 0.44999998807907104
					References["UIStroke_19"].Parent = References["AccentStrip"] -- StarterGui.ScreenGui.Notifications.Notification.UIStroke
					do
						References["UIGradient_7"].Color = ColorSequence.new({ColorSequenceKeypoint.new(0, Color3.new(0.2235294133424759, 0.37254902720451355, 0.8392156958580017)), ColorSequenceKeypoint.new(0.20000000298023224, Color3.new(0.2862745225429535, 0.4901960790157318, 1)), ColorSequenceKeypoint.new(0.800000011920929, Color3.new(0.2235294133424759, 0.32156863808631897, 0.6039215922355652)), ColorSequenceKeypoint.new(1, Color3.new(0.1568627506494522, 0.2666666805744171, 0.6392157077789307))})
						References["UIGradient_7"].Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0, 0), NumberSequenceKeypoint.new(0.5, 0, 0), NumberSequenceKeypoint.new(1, 0, 0)})
						References["UIGradient_7"].Parent = References["UIStroke_19"] -- StarterGui.ScreenGui.Notifications.Notification.UIStroke.UIGradient
					end
				end
			end

			IconTile = Instance.new("Frame")
			IconTile.Name = "IconTile"
			IconTile.BackgroundColor3 = Color3.fromRGB(88, 148, 255)
			IconTile.BackgroundTransparency = 0.88
			IconTile.BorderSizePixel = 0
			IconTile.Position = UDim2.fromOffset(12, 9)
			IconTile.Size = UDim2.fromOffset(32, 32)
			IconTile.ZIndex = 2
			IconTile.Parent = References["Notification"]

			local IconCorner = Instance.new("UICorner")
			IconCorner.CornerRadius = UDim.new(0, 9)
			IconCorner.Parent = IconTile

			References["ImageLabel_16"].ImageContent = Content.fromUri(MenuIcons.Notification)
			References["ImageLabel_16"].BackgroundTransparency = 1
			References["ImageLabel_16"].BorderSizePixel = 0
			References["ImageLabel_16"].AnchorPoint = Vector2.new(0.5, 0.5)
			References["ImageLabel_16"].Position = UDim2.fromScale(0.5, 0.5)
			References["ImageLabel_16"].Size = UDim2.fromOffset(18, 18)
			References["ImageLabel_16"].ZIndex = 3
			References["ImageLabel_16"].Parent = IconTile

			Divider = Instance.new("Frame")
			Divider.Name = "Divider"
			Divider.AnchorPoint = Vector2.new(0, 0.5)
			Divider.BackgroundColor3 = Color3.fromRGB(154, 164, 178)
			Divider.BackgroundTransparency = 0.45
			Divider.BorderSizePixel = 0
			Divider.Position = UDim2.fromOffset(53, 25)
			Divider.Size = UDim2.fromOffset(1, 18)
			Divider.ZIndex = 2
			Divider.Parent = References["Notification"]

			Close = Instance.new("TextButton")
			Close.Name = "Close"
			Close.AutoButtonColor = false
			Close.AnchorPoint = Vector2.new(1, 0.5)
			Close.BackgroundTransparency = 1
			Close.BorderSizePixel = 0
			Close.FontFace = Font.new("rbxasset://fonts/families/SourceSansPro.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal)
			Close.Position = UDim2.new(1, -9, 0, 25)
			Close.Size = UDim2.fromOffset(18, 18)
			Close.Text = "×"
			Close.TextColor3 = Color3.fromRGB(154, 164, 178)
			Close.TextSize = 16
			Close.ZIndex = 3
			Close.Parent = References["Notification"]

			IconTile.Destroying:Connect(function()
				IconTile = nil
			end)

			Close.Destroying:Connect(function()
				Close = nil
			end)

			Divider.Destroying:Connect(function()
				Divider = nil
			end)
			do
				References["Title"].FontFace = Font.new("rbxasset://fonts/families/SourceSansPro.json", Enum.FontWeight.SemiBold, Enum.FontStyle.Normal)
				References["Title"].FontSize = Enum.FontSize.Size14
				References["Title"].RichText = true
				References["Title"].Text = config.Title or "Pet not found"
				References["Title"].TextColor3 = Color3.fromRGB(255, 255, 255)
				References["Title"].TextScaled = false
				References["Title"].TextSize = 16
				References["Title"].TextWrap = false
				References["Title"].TextWrapped = false
				References["Title"].TextXAlignment = Enum.TextXAlignment.Left
				References["Title"].TextYAlignment = Enum.TextYAlignment.Center
				References["Title"].AnchorPoint = Vector2.new(0, 0)
				References["Title"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)
				References["Title"].BackgroundTransparency = 1
				References["Title"].BorderColor3 = Color3.fromRGB(0, 0, 0)
				References["Title"].BorderSizePixel = 0
				References["Title"].TextTruncate = Enum.TextTruncate.AtEnd
				References["Title"].Position = UDim2.fromOffset(62, 8)
				References["Title"].Size = UDim2.new(1, -94, 0, 18)
				References["Title"].ZIndex = 3
				References["Title"].Name = "Title" -- TextLabel
				References["Title"].Parent = References["Notification"] -- StarterGui.ScreenGui.Notifications.Notification.Title
			end
			do
				References["Description"].FontFace = BodyFace
				References["Description"].FontSize = Enum.FontSize.Size14
				References["Description"].RichText = true
				References["Description"].Text = config.Description or "WE couldn't find that pet. Try checking another AREA!"
				References["Description"].TextColor3 = Color3.fromRGB(154, 164, 178)
				References["Description"].TextScaled = false
				References["Description"].TextSize = 14
				References["Description"].TextTruncate = Enum.TextTruncate.AtEnd
				References["Description"].TextWrap = false
				References["Description"].TextWrapped = false
				References["Description"].TextXAlignment = Enum.TextXAlignment.Left
				References["Description"].TextYAlignment = Enum.TextYAlignment.Center
				References["Description"].AnchorPoint = Vector2.new(0, 0)
				References["Description"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)
				References["Description"].BackgroundTransparency = 1
				References["Description"].BorderColor3 = Color3.fromRGB(0, 0, 0)
				References["Description"].BorderSizePixel = 0
				References["Description"].Position = UDim2.fromOffset(62, 26)
				References["Description"].Size = UDim2.new(1, -94, 0, 16)
				References["Description"].ZIndex = 3
				References["Description"].Name = "Description" -- TextLabel
				References["Description"].Parent = References["Notification"] -- StarterGui.ScreenGui.Notifications.Notification.Description
				do
					References["UITextSizeConstraint"].MaxTextSize = 14
					References["UITextSizeConstraint"].Parent = References["Description"] -- StarterGui.ScreenGui.Notifications.Notification.Description.UITextSizeConstraint
				end
			end
		end

		local NotificationKind = config.Kind or "Info"
		local AccentGradient = config.Accent

		if not AccentGradient then
			if NotificationKind == "Error" then
				AccentGradient = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.new(0.8392156958580017, 0.2235294133424759, 0.2666666805744171)),
					ColorSequenceKeypoint.new(0.5, Color3.new(0.9215686326026917, 0.2862745225429535, 0.32156863808631897)),
					ColorSequenceKeypoint.new(1, Color3.new(0.6392157077789307, 0.1568627506494522, 0.2)),
				})
			else
				AccentGradient = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.new(0.2235294133424759, 0.37254902720451355, 0.8392156958580017)),
					ColorSequenceKeypoint.new(0.20000000298023224, Color3.new(0.2862745225429535, 0.4901960790157318, 1)),
					ColorSequenceKeypoint.new(0.800000011920929, Color3.new(0.2235294133424759, 0.32156863808631897, 0.6039215922355652)),
					ColorSequenceKeypoint.new(1, Color3.new(0.1568627506494522, 0.2666666805744171, 0.6392157077789307)),
				})
			end
		end

		References["UIGradient_5"].Color = AccentGradient
		References["UIGradient_6"].Color = AccentGradient
		References["UIGradient_7"].Color = AccentGradient

		local DurationTrack = Instance.new("Frame")
		DurationTrack.Name = "Duration"
		DurationTrack.AnchorPoint = Vector2.new(0, 1)
		DurationTrack.BackgroundColor3 = Color3.fromRGB(154, 164, 178)
		DurationTrack.BackgroundTransparency = 0.72
		DurationTrack.BorderSizePixel = 0
		DurationTrack.ClipsDescendants = true
		DurationTrack.Position = UDim2.new(0, 12, 1, -8)
		DurationTrack.Size = UDim2.new(1, -24, 0, 3)
		DurationTrack.ZIndex = 3
		DurationTrack.Parent = References["Notification"]

		local DurationTrackCorner = Instance.new("UICorner")
		DurationTrackCorner.CornerRadius = UDim.new(1, 0)
		DurationTrackCorner.Parent = DurationTrack

		local DurationFill = Instance.new("Frame")
		DurationFill.Name = "Fill"
		DurationFill.BackgroundColor3 = Color3.fromRGB(96, 140, 255)
		DurationFill.BorderSizePixel = 0
		DurationFill.Size = UDim2.fromScale(1, 1)
		DurationFill.ZIndex = 3
		DurationFill.Parent = DurationTrack

		local DurationFillCorner = Instance.new("UICorner")
		DurationFillCorner.CornerRadius = UDim.new(1, 0)
		DurationFillCorner.Parent = DurationFill

		local NoticeDuration = config.Duration or 5

		if type(NoticeDuration) ~= "number" or NoticeDuration <= 0 then
			NoticeDuration = 5
		end

		local DurationTween = TweenService:Create(DurationFill, TweenInfo.new(NoticeDuration, Enum.EasingStyle.Linear), {
			Size = UDim2.new(0, 0, 1, 0),
		})

		DurationTween:Play()
	
		Object.ParentObject.NotificationsId += 1
	
		local HoverState = {}
		local FrameTweenObject = CreateTween(References["Button"])
	
		FrameTweenObject.UpdateProperty({
			BackgroundColor3 = true;
		})
	
		local ApplyNotificationTheme = function()
			local Palette = Theme.GetPalette()
			local Accent = AccentColor()
			local Strip = Accent

			if NotificationKind == "Error" then
				Strip = Color3.fromRGB(239, 68, 68)
			elseif NotificationKind == "Success" then
				Strip = Color3.fromRGB(74, 222, 128)
			end

			local CustomAccent = config.Accent

			if typeof(CustomAccent) == "ColorSequence" then
				local Keypoints = CustomAccent.Keypoints

				if Keypoints[1] then
					Strip = Keypoints[1].Value
				end
			elseif typeof(CustomAccent) == "Color3" then
				Strip = CustomAccent
			end

			References["Notification"].BackgroundColor3 = Palette.Chip
			References["Notification"].BackgroundTransparency = 0.04
			References["Title"].TextColor3 = Palette.Text
			References["Description"].TextColor3 = Palette.Muted
			References["UIStroke_18"].Enabled = true
			References["UIStroke_18"].Color = Palette.SectionStroke
			References["UIStroke_18"].Thickness = 1
			References["UIStroke_18"].Transparency = 0.45
			References["UIGradient_5"].Enabled = false
			References["UIGradient_6"].Enabled = false
			References["UIGradient_7"].Enabled = false
			References["UIStroke_19"].Enabled = false
			References["AccentStrip"].Visible = false
			References["AccentStrip"].BackgroundColor3 = Strip
			References["ImageLabel_16"].ImageColor3 = Strip

			if IconTile then
				IconTile.BackgroundColor3 = Strip
				IconTile.BackgroundTransparency = 0.88
			end

			if Divider then
				Divider.BackgroundColor3 = Palette.Muted
				Divider.BackgroundTransparency = 0.45
			end

			if Close then
				Close.TextColor3 = Palette.Muted
			end

			DurationTrack.BackgroundColor3 = Palette.Muted
			DurationTrack.BackgroundTransparency = 0.72
			DurationFill.BackgroundColor3 = Strip

			if HoverState.Hovering then
				return
			end

			FrameTweenObject.SetProperty({
				BackgroundColor3 = Accent,
			})
			References["Button"].BackgroundColor3 = Accent
		end

		ApplyNotificationTheme()

		local DisconnectNotificationTheme = Theme.Listen(ApplyNotificationTheme)

		References["Notification"].Destroying:Connect(DisconnectNotificationTheme)

		Object.Updated = function(self)
			HoverState.Hovering = false
			ApplyNotificationTheme()
			FrameTweenObject.RestoreProperty()
		end
		
		for _, signal in {HoverEvent(References["Button"], function(isHovering, x ,y)
			if isHovering then
				FrameTweenObject.SetProperty({
					BackgroundColor3 = AccentColor(),
				})

				FrameTweenObject.TweenProperty({
					BackgroundColor3 = AccentHover(),
				})
			else
				FrameTweenObject.RestoreProperty()
			end
		end, HoverState)} do
			Object.Signals[#Object.Signals + 1] = signal
		end
	
		if HasCallback then
			for _, signal in {ClickEvent(References["Button"], function()
				Object:Updated()

				task.spawn(config.Callback)

				Object:Dismiss()
			end)} do
				Object.Signals[#Object.Signals + 1] = signal
			end
		end

		Object.Dismiss = function(self)
			if self.Dismissed then
				return
			end

			self.Dismissed = true

			local WindowObject = self.ParentObject
			local List = WindowObject and WindowObject.Notifications

			if List then
				for index = 1, #List do
					if List[index] == self then
						table.remove(List, index)
						break
					end
				end
			end

			local Frame = self.References and self.References["Notification"]

			if Frame and Frame.Parent then
				local FromBottom = Frame.AnchorPoint.Y == 1
				local Distance = FromBottom and -Frame.Position.Y.Offset or Frame.Position.Y.Offset

				PlayNoticeMotion(Frame, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
					Position = NoticePosition(Distance - 14, FromBottom),
					BackgroundTransparency = 1,
				})
			end

			if WindowObject then
				ReflowNotices(WindowObject)
			end

			task.delay(0.18, function()
				if self.Destroyed then
					return
				end

				self:Destroy()
			end)
		end

		Object.Signals[#Object.Signals + 1] = Close.MouseButton1Click:Connect(function()
			Object:Dismiss()
		end)
	
		Object.Threads[#Object.Threads + 1] = task.delay(NoticeDuration, function()
			Object:Dismiss()
		end)

		Object.CleanUp = function(self)
			if self.Destroyed then
				return
			end

			self.Destroyed = true

			if DurationTween then
				DurationTween:Cancel()
				DurationTween = nil
			end

			local Frame = self.References and self.References["Notification"]

			if Frame then
				CancelNoticeMotion(Frame)
			end

			if DisconnectNotificationTheme then
				DisconnectNotificationTheme()
				DisconnectNotificationTheme = nil
			end

			local WindowObject = self.ParentObject
			local List = WindowObject and WindowObject.Notifications

			if not List then
				return
			end

			for index = 1, #List do
				if List[index] == self then
					table.remove(List, index)
					break
				end
			end
		end

		ReflowNotices(self, References["Notification"])
	
		return Object
	end
	end

	Library.CreateTab = function(self, config)
		config = config or {}
	
		local Object = setmetatable({config = config}, self)
		Object.__index = Object
	
		table.insert(self.Tabs, Object)
	
		local Parent = self.References["ScrollingFrame"]
	
		local References = GetReferenceFactory(self.References)
	
		Object.ParentObject = self
		Object.References = References
		Object.Signals = {}
		Object.Threads = {}
		Object.Sections = {}

		local FullTabSize = UDim2.new(0, 160, 0, 42)
		local SidebarSize = UDim2.new(1, -32, 0, 42)

		local function TabSizeForMode()
			if Theme.IsFullMax() then
				return FullTabSize
			end

			return SidebarSize
		end

		do
			References["Tab"].AnchorPoint = Vector2.new(0.5, 0.5)
			References["Tab"].BackgroundColor3 = TabWash()
			References["Tab"].BackgroundTransparency = 0.925000011920929
			References["Tab"].BorderColor3 = Color3.fromRGB(0, 0, 0)
			References["Tab"].BorderSizePixel = 0
			References["Tab"].Position = UDim2.new(0.5, 0, 0.5, 0)
			References["Tab"].Size = TabSizeForMode()
			References["Tab"].Name = "Tab" -- Frame
			References["Tab"].Parent = Parent -- StarterGui.ScreenGui.CanvasGroup.Navigation.Tabs.ScrollingFrame.Tab
			do
				References["TextLabel"].FontFace = Font.new("rbxasset://fonts/families/SourceSansPro.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal)
				References["TextLabel"].FontSize = Enum.FontSize.Size18
				References["TextLabel"].Text = config.Text or "Native"
				References["TextLabel"].TextColor3 = Color3.fromRGB(243.00000071525574, 245.00000059604645, 247.00000047683716)
				References["TextLabel"].TextScaled = true
				References["TextLabel"].TextSize = 16
				References["TextLabel"].RichText = true
				References["TextLabel"].TextStrokeColor3 = Color3.fromRGB(255, 255, 255)
				References["TextLabel"].TextWrap = true
				References["TextLabel"].TextWrapped = true
				References["TextLabel"].TextXAlignment = Enum.TextXAlignment.Left
				References["TextLabel"].AnchorPoint = Vector2.new(0, 0.5)
				References["TextLabel"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)
				References["TextLabel"].BackgroundTransparency = 1
				References["TextLabel"].BorderColor3 = Color3.fromRGB(0, 0, 0)
				References["TextLabel"].BorderSizePixel = 0
				References["TextLabel"].Position = UDim2.new(0, 42, 0.5, 0)
				References["TextLabel"].Size = UDim2.new(0.800000011920929, -16, 0, 16)
				References["TextLabel"].Parent = References["Tab"] -- StarterGui.ScreenGui.CanvasGroup.Navigation.Tabs.ScrollingFrame.Tab.TextLabel
			end
			do
				References["ImageLabel_2"].ImageContent = Content.fromUri(config.Asset or "rbxassetid://102270248923721")
				References["ImageLabel_2"].ImageColor3 = AccentColor()
				References["ImageLabel_2"].AnchorPoint = Vector2.new(0, 0.5)
				References["ImageLabel_2"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)
				References["ImageLabel_2"].BackgroundTransparency = 1
				References["ImageLabel_2"].BorderColor3 = Color3.fromRGB(0, 0, 0)
				References["ImageLabel_2"].BorderSizePixel = 0
				References["ImageLabel_2"].Position = UDim2.new(0.057134419679641724, 0, 0.5, 0)
				References["ImageLabel_2"].Size = UDim2.new(0, 22, 0, 22)
				References["ImageLabel_2"].SizeConstraint = Enum.SizeConstraint.RelativeYY
				References["ImageLabel_2"].Parent = References["Tab"] -- StarterGui.ScreenGui.CanvasGroup.Navigation.Tabs.ScrollingFrame.Tab.ImageLabel
			end
			do
				References["InputBox_12"].Active = true
				References["InputBox_12"].AnchorPoint = Vector2.new(0.5, 0.5)
				References["InputBox_12"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)
				References["InputBox_12"].BackgroundTransparency = 1
				References["InputBox_12"].BorderColor3 = Color3.fromRGB(0, 0, 0)
				References["InputBox_12"].BorderSizePixel = 0
				References["InputBox_12"].Position = UDim2.new(0.5, 0, 0.5, 0)
				References["InputBox_12"].Size = UDim2.new(1, 0, 1, 0)
				References["InputBox_12"].Name = "InputBox" -- ImageLabel
				References["InputBox_12"].Parent = References["Tab"] -- StarterGui.ScreenGui.CanvasGroup.Navigation.Tabs.ScrollingFrame.Tab.InputBox
			end
			do
				References["Bar"].AnchorPoint = Vector2.new(0, 0.5)
				References["Bar"].BackgroundColor3 = AccentColor()
				References["Bar"].BorderColor3 = Color3.fromRGB(0, 0, 0)
				References["Bar"].BorderSizePixel = 0
				References["Bar"].Position = UDim2.new(0, 0, 0.5, 0)
				References["Bar"].Size = UDim2.new(0, 2, 1, 0)
				References["Bar"].Name = "Bar" -- Frame
				References["Bar"].Parent = References["Tab"] -- StarterGui.ScreenGui.CanvasGroup.Navigation.Tabs.ScrollingFrame.Tab.Bar
			end
		end
		
		local HoverState = {}
	
		local TabTweenObject = CreateTween(References["Tab"])
	
		TabTweenObject.UpdateProperty({
			BackgroundColor3 = true;
			BackgroundTransparency = true;
		})
		
		Object.UpdateAllState = function(self, state)
			for _, object in self.Tabs do
				if object.config.IsSelected == state then
					continue
				end
				
				if object ~= Object then
					object.config.IsSelected = state
	
					object:UpdateState()
				end
			end
		end
	
		Object.UpdateState = function(self)
			HoverState.Hovering = false

			local Wash = TabWash()
			local Transparency = config.IsSelected and 0.925000011920929 or 1

			if config.IsSelected then
				References["ImageLabel_2"].ImageColor3 = AccentColor()
				References["Bar"].BackgroundTransparency = 0
			else
				References["ImageLabel_2"].ImageColor3 = Color3.fromRGB(255, 255, 255)
				References["Bar"].BackgroundTransparency = 1
			end

			if Theme.IsFullMax() then
				TabTweenObject.TweenProperty({
					BackgroundColor3 = Wash;
					BackgroundTransparency = Transparency;
				})
			else
				TabTweenObject.SetProperty({
					BackgroundColor3 = Wash;
					BackgroundTransparency = Transparency;
				})
				TabTweenObject.RestoreProperty()
			end
	
			for _, object in Object.Sections do
				local References = object.References
	
				References["SectionFrame"].Visible = config.IsSelected
			end
		end
	
		if config.IsSelected then
			Object:UpdateAllState(false)
		end
	
		Object:UpdateState()

		Theme.Listen(function()
			Object:UpdateState()
		end)
	
		local HoverGrow = nil

		for _, signal in {HoverEvent(References["InputBox_12"], function(isHovering, x ,y)
			if isHovering then
				local HoverProps = {
					BackgroundColor3 = AccentColor();
					BackgroundTransparency = 0.8;
				}

				if Theme.IsFullMax() then
					TabTweenObject.TweenProperty(HoverProps)
					References["Tab"].Size = FullTabSize
				else
					if not HoverGrow then
						local Hit = References["InputBox_12"]

						HoverGrow = UDim2.fromOffset(
							LayoutOffset(Hit, Hit.AbsoluteSize.X) + 4,
							LayoutOffset(Hit, Hit.AbsoluteSize.Y) + 4
						)
					end

					HoverProps.Size = HoverGrow
					TabTweenObject.TweenProperty(HoverProps)
				end
			elseif Theme.IsFullMax() then
				TabTweenObject.TweenProperty({
					BackgroundColor3 = TabWash();
					BackgroundTransparency = config.IsSelected and 0.925000011920929 or 1;
				})
				References["Tab"].Size = FullTabSize
			else
				HoverGrow = nil
				TabTweenObject.RestoreProperty()
				References["Tab"].Size = SidebarSize
			end
		end, HoverState)} do
			Object.Signals[#Object.Signals + 1] = signal
		end
	
		for _, signal in {ClickEvent(References["InputBox_12"], function()
			if self.SettingsPanel and self.SettingsPanel.IsOpen() then
				self.SettingsPanel.Close(false)
			end

			if config.IsSelected then
				Object:UpdateState()

				return
			end


			config.IsSelected = not config.IsSelected
	
			if config.IsSelected then
				Object:UpdateAllState(false)
			end
	
			Object:UpdateState()
		end)} do
			Object.Signals[#Object.Signals + 1] = signal
		end

		local CompactTab = {
			Anchor = References["Tab"].AnchorPoint,
			Size = References["Tab"].Size,
			LabelAnchor = References["TextLabel"].AnchorPoint,
			LabelScaled = References["TextLabel"].TextScaled,
			LabelWrapped = References["TextLabel"].TextWrapped,
			LabelTextSize = References["TextLabel"].TextSize,
			LabelSize = References["TextLabel"].Size,
			LabelPos = References["TextLabel"].Position,
			IconAnchor = References["ImageLabel_2"].AnchorPoint,
			IconPos = References["ImageLabel_2"].Position,
			IconSize = References["ImageLabel_2"].Size,
			IconConstraint = References["ImageLabel_2"].SizeConstraint,
			BarAnchor = References["Bar"].AnchorPoint,
			BarPos = References["Bar"].Position,
			BarSize = References["Bar"].Size,
			HitAnchor = References["InputBox_12"].AnchorPoint,
			HitPos = References["InputBox_12"].Position,
			HitSize = References["InputBox_12"].Size,
		}

		local TabContent = Instance.new("Frame")
		TabContent.Name = "TabContent"
		TabContent.BackgroundTransparency = 1
		TabContent.BorderSizePixel = 0
		TabContent.AnchorPoint = Vector2.new(0, 0.5)
		TabContent.Position = UDim2.new(0, 0, 0.5, 0)
		TabContent.Size = UDim2.new(0, 0, 1, 0)
		TabContent.AutomaticSize = Enum.AutomaticSize.X
		TabContent.ZIndex = 2

		local TabContentLayout = Instance.new("UIListLayout")
		TabContentLayout.FillDirection = Enum.FillDirection.Horizontal
		TabContentLayout.VerticalAlignment = Enum.VerticalAlignment.Center
		TabContentLayout.HorizontalAlignment = Enum.HorizontalAlignment.Left
		TabContentLayout.Padding = UDim.new(0, 8)
		TabContentLayout.SortOrder = Enum.SortOrder.LayoutOrder
		TabContentLayout.Parent = TabContent

		local TabContentPad = Instance.new("UIPadding")
		TabContentPad.PaddingLeft = UDim.new(0, 12)
		TabContentPad.PaddingRight = UDim.new(0, 12)
		TabContentPad.Parent = TabContent

		local SizeToken = 0

		local function ApplyFullTabSize()
			References["Tab"].AutomaticSize = Enum.AutomaticSize.None
			References["Tab"].Size = FullTabSize
		end

		Object.ApplyFullMax = function(enabled)
			SizeToken += 1
			local Token = SizeToken

			if not enabled then
				TabContent.Parent = nil
				References["TextLabel"].Parent = References["Tab"]
				References["ImageLabel_2"].Parent = References["Tab"]
				References["TextLabel"].AutomaticSize = Enum.AutomaticSize.None
				References["TextLabel"].AnchorPoint = CompactTab.LabelAnchor
				References["TextLabel"].TextScaled = CompactTab.LabelScaled
				References["TextLabel"].TextWrapped = CompactTab.LabelWrapped
				References["TextLabel"].TextWrap = CompactTab.LabelWrapped
				References["TextLabel"].TextSize = CompactTab.LabelTextSize
				References["TextLabel"].Size = CompactTab.LabelSize
				References["TextLabel"].Position = CompactTab.LabelPos
				References["ImageLabel_2"].AnchorPoint = CompactTab.IconAnchor
				References["ImageLabel_2"].Position = CompactTab.IconPos
				References["ImageLabel_2"].Size = CompactTab.IconSize
				References["ImageLabel_2"].SizeConstraint = CompactTab.IconConstraint
				References["Bar"].AnchorPoint = CompactTab.BarAnchor
				References["Bar"].Position = CompactTab.BarPos
				References["Bar"].Size = CompactTab.BarSize
				References["InputBox_12"].AnchorPoint = CompactTab.HitAnchor
				References["InputBox_12"].Position = CompactTab.HitPos
				References["InputBox_12"].Size = CompactTab.HitSize
				References["Tab"].AutomaticSize = Enum.AutomaticSize.None
				References["Tab"].AnchorPoint = CompactTab.Anchor
				References["Tab"].Size = SidebarSize

				task.defer(function()
					if Token ~= SizeToken or Theme.IsFullMax() then
						return
					end

					References["Tab"].Size = SidebarSize
				end)

				return
			end

			TabContent.Parent = nil

			local Width = FullTabSize.X.Offset
			local IconSize = 16
			local Pad = 10
			local Gap = 6
			local TextWidth = Width - Pad - IconSize - Gap - Pad

			ApplyFullTabSize()

			References["ImageLabel_2"].Parent = References["Tab"]
			References["ImageLabel_2"].SizeConstraint = Enum.SizeConstraint.RelativeXY
			References["ImageLabel_2"].AnchorPoint = Vector2.new(0, 0.5)
			References["ImageLabel_2"].Position = UDim2.new(0, Pad, 0.5, 0)
			References["ImageLabel_2"].Size = UDim2.fromOffset(IconSize, IconSize)
			References["ImageLabel_2"].ZIndex = 2

			References["TextLabel"].Parent = References["Tab"]
			References["TextLabel"].AutomaticSize = Enum.AutomaticSize.None
			References["TextLabel"].TextScaled = false
			References["TextLabel"].TextWrapped = false
			References["TextLabel"].TextSize = 15
			References["TextLabel"].TextYAlignment = Enum.TextYAlignment.Center
			References["TextLabel"].TextXAlignment = Enum.TextXAlignment.Left
			References["TextLabel"].AnchorPoint = Vector2.new(0, 0.5)
			References["TextLabel"].Position = UDim2.new(0, Pad + IconSize + Gap, 0.5, 0)
			References["TextLabel"].Size = UDim2.fromOffset(TextWidth, 18)
			References["TextLabel"].ZIndex = 2

			References["InputBox_12"].AnchorPoint = Vector2.new(0, 0)
			References["InputBox_12"].Position = UDim2.fromOffset(0, 0)
			References["InputBox_12"].Size = UDim2.fromScale(1, 1)

			References["Bar"].AnchorPoint = Vector2.new(0, 1)
			References["Bar"].Position = UDim2.new(0, Pad, 1, -4)
			References["Bar"].Size = UDim2.fromOffset(math.max(8, Width - Pad * 2), 2)

			local Scroll = References["Tab"].Parent
			local List = Scroll and Scroll:FindFirstChildOfClass("UIListLayout")

			if List then
				List.FillDirection = Enum.FillDirection.Horizontal
				List.HorizontalFlex = Enum.UIFlexAlignment.None
				List.VerticalFlex = Enum.UIFlexAlignment.None
				List.Wraps = false
			end

			if Scroll and Scroll:IsA("ScrollingFrame") then
				Scroll.AutomaticCanvasSize = Enum.AutomaticSize.X
				Scroll.CanvasSize = UDim2.fromOffset(0, 0)
			end

			ApplyFullTabSize()

			local function KeepFullSize()
				if Token ~= SizeToken or not Theme.IsFullMax() then
					return
				end

				ApplyFullTabSize()
			end

			task.defer(KeepFullSize)
			task.delay(0.2, KeepFullSize)
		end

		if Theme.IsFullMax() then
			Object.ApplyFullMax(true)
		end

		return Object
	end
	
	Library.CreateSection = function(self, config)
		config = config or {}
	
		local Object = setmetatable({config = config}, self)
		Object.__index = Object
	
		table.insert(self.Sections, Object)
	
		local Parent = self.References["ScrollingFrame_2"]
	
		local References = GetReferenceFactory(self.References)
	
		Object.ParentObject = self
		Object.References = References
		Object.Signals = {}
		Object.Threads = {}
		Object.SectionOptions = {}
		Object.NextActionsLayoutOrder = 0

		Object.AllocateActionsLayoutOrder = function(self)
			self.NextActionsLayoutOrder += 1

			return self.NextActionsLayoutOrder
		end
	
		do
			References["SectionFrame"].AnchorPoint = Vector2.new(0.5, 0)
			References["SectionFrame"].BackgroundColor3 = Color3.fromRGB(30.00000011175871, 30.00000011175871, 30.00000011175871)
			References["SectionFrame"].BackgroundTransparency = 0.5
			References["SectionFrame"].BorderColor3 = Color3.fromRGB(0, 0, 0)
			References["SectionFrame"].BorderSizePixel = 0
			References["SectionFrame"].ClipsDescendants = true
			References["SectionFrame"].Position = UDim2.new(0.5, 0, 0, 8)
			References["SectionFrame"].Size = UDim2.new(0.5, -4, 0, 40 + 16)
			References["SectionFrame"].Visible = self.config.IsSelected
			References["SectionFrame"].Name = "SectionFrame" -- Frame
			References["SectionFrame"].Parent = Parent -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame
			do
				References["UIPadding_5"].PaddingBottom = UDim.new(0, 0)
				References["UIPadding_5"].PaddingLeft = UDim.new(0, 0)
				References["UIPadding_5"].PaddingRight = UDim.new(0, 0)
				References["UIPadding_5"].PaddingTop = UDim.new(0, 8)
				References["UIPadding_5"].Parent = References["SectionFrame"] -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.UIPadding
			end
			do
				References["UICorner_4"].Parent = References["SectionFrame"] -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.UICorner
			end
			do
				References["UIStroke_7"].BorderStrokePosition = Enum.BorderStrokePosition.Center
				References["UIStroke_7"].Color = Color3.fromRGB(45.00000111758709, 45.00000111758709, 45.00000111758709)
				References["UIStroke_7"].Parent = References["SectionFrame"] -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.UIStroke
				Theme.Bind(References["SectionFrame"], "Section")
				Theme.BindStroke(References["UIStroke_7"])
			end
			do
				References["Options"].AnchorPoint = Vector2.new(0.5, 0)
				References["Options"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)
				References["Options"].BackgroundTransparency = 1.0099999904632568
				References["Options"].BorderColor3 = Color3.fromRGB(0, 0, 0)
				References["Options"].BorderSizePixel = 0
				References["Options"].LayoutOrder = 2
				References["Options"].Position = UDim2.new(0.5, 0, 0, 35)
				References["Options"].Size = UDim2.new(1, -16, 0, 40)
				References["Options"].Name = "Options" -- Frame
				References["Options"].Parent = References["SectionFrame"] -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Options
				do
					References["UICorner_5"].BottomLeftRadius = UDim.new(0, 4)
					References["UICorner_5"].BottomRightRadius = UDim.new(0, 4)
					References["UICorner_5"].CornerRadius = UDim.new(0, 4)
					References["UICorner_5"].TopLeftRadius = UDim.new(0, 4)
					References["UICorner_5"].TopRightRadius = UDim.new(0, 4)
					References["UICorner_5"].Parent = References["Options"] -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Options.UICorner
				end
				do
					local OptionScroller = Instance.new("ScrollingFrame")
					OptionScroller.Name = "OptionScroller"
					OptionScroller.BackgroundTransparency = 1
					OptionScroller.BorderSizePixel = 0
					OptionScroller.Size = UDim2.fromScale(1, 1)
					OptionScroller.ScrollBarThickness = 4
					OptionScroller.ScrollingDirection = Enum.ScrollingDirection.X
					OptionScroller.AutomaticCanvasSize = Enum.AutomaticSize.X
					OptionScroller.CanvasSize = UDim2.new(0, 0, 0, 0)
					OptionScroller.ClipsDescendants = true
					OptionScroller.Parent = References["Options"]

					rawset(References, "OptionScroller", OptionScroller)

					References["UIListLayout_4"].Padding = UDim.new(0, 4)
					References["UIListLayout_4"].FillDirection = Enum.FillDirection.Horizontal
					References["UIListLayout_4"].VerticalAlignment = Enum.VerticalAlignment.Center
					References["UIListLayout_4"].SortOrder = Enum.SortOrder.LayoutOrder
					References["UIListLayout_4"].Parent = OptionScroller
				end
				do
					References["UIPadding_3"].PaddingBottom = UDim.new(0, 4)
					References["UIPadding_3"].PaddingLeft = UDim.new(0, 4)
					References["UIPadding_3"].PaddingRight = UDim.new(0, 4)
					References["UIPadding_3"].PaddingTop = UDim.new(0, 4)
					References["UIPadding_3"].Parent = References["Options"] -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Options.UIPadding
				end
				do
					References["UIStroke_8"].BorderStrokePosition = Enum.BorderStrokePosition.Center
					References["UIStroke_8"].Color = Theme.GetPalette().SectionStroke
					References["UIStroke_8"].Parent = References["Options"] -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Options.UIStroke
					Theme.BindStroke(References["UIStroke_8"])
				end
			end
			do
				References["Actions"].AnchorPoint = Vector2.new(0.5, 0)
				References["Actions"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)
				References["Actions"].BackgroundTransparency = 1
				References["Actions"].BorderColor3 = Color3.fromRGB(0, 0, 0)
				References["Actions"].BorderSizePixel = 0
				References["Actions"].LayoutOrder = 3
				References["Actions"].Position = UDim2.new(0.5, 0, 0, 82)
				References["Actions"].Size = UDim2.new(1, -16, 0, 10)
				References["Actions"].Name = "Actions" -- Frame
				References["Actions"].Parent = References["SectionFrame"] -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions
				do
					References["UIListLayout_6"].ItemLineAlignment = Enum.ItemLineAlignment.Center
					References["UIListLayout_6"].Padding = UDim.new(0, ActionsListLayoutPadding)
					References["UIListLayout_6"].SortOrder = Enum.SortOrder.LayoutOrder
					References["UIListLayout_6"].Parent = References["Actions"] -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.UIListLayout
				end
			end
			do
				References["UIListLayout_7"].Padding = UDim.new(0, 2)
				References["UIListLayout_7"].Wraps = true
				References["UIListLayout_7"].FillDirection = Enum.FillDirection.Horizontal
				References["UIListLayout_7"].HorizontalAlignment = Enum.HorizontalAlignment.Center
				References["UIListLayout_7"].SortOrder = Enum.SortOrder.LayoutOrder
				References["UIListLayout_7"].Parent = References["SectionFrame"] -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.UIListLayout
			end
			do
				References["Separator_3"].AnchorPoint = Vector2.new(0.5, 0)
				References["Separator_3"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)
				References["Separator_3"].BackgroundTransparency = 0.949999988079071
				References["Separator_3"].BorderColor3 = Color3.fromRGB(0, 0, 0)
				References["Separator_3"].BorderSizePixel = 0
				References["Separator_3"].LayoutOrder = 4
				References["Separator_3"].Position = UDim2.new(0.5, 0, 0, 82)
				References["Separator_3"].Size = UDim2.new(0.925000011920929, 0, 0, 1)
				References["Separator_3"].Visible = false
				References["Separator_3"].Name = "Separator" -- Frame
				References["Separator_3"].Parent = References["SectionFrame"] -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Separator
			end
			do
				References["Modifiers"].AnchorPoint = Vector2.new(0.5, 0)
				References["Modifiers"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)
				References["Modifiers"].BackgroundTransparency = 1
				References["Modifiers"].BorderColor3 = Color3.fromRGB(0, 0, 0)
				References["Modifiers"].BorderSizePixel = 0
				References["Modifiers"].LayoutOrder = 5
				References["Modifiers"].Position = UDim2.new(0.5, 0, 0, 82)
				References["Modifiers"].Size = UDim2.new(1, -16, 0, 120)
				References["Modifiers"].Visible = false
				References["Modifiers"].Name = "Modifiers" -- Frame
				References["Modifiers"].Parent = References["SectionFrame"] -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Modifiers
				do
					References["UIListLayout_8"].Parent = References["Modifiers"] -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Modifiers.UIListLayout
				end
			end
			do
				References["UISizeConstraint_7"].MinSize = Vector2.new(400, 0)
				References["UISizeConstraint_7"].Parent = References["SectionFrame"] -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.UISizeConstraint
			end
		end

		Object.LayoutBaseSizes = {
			SectionFrame = References["SectionFrame"].Size,
			Actions = References["Actions"].Size,
		}

		local Window = self.ParentObject

		if Window and Window.ApplySectionFlow then
			Window:ApplySectionFlow(Object)
		end

		return Object
	end
	
	Library.CreateSectionOption = function(self, config) -- Extension
		config = config or {}
	
		local Object = setmetatable({config = config}, self)
		Object.__index = Object
	
		table.insert(self.SectionOptions, Object)
	
		local Parent = self.References["OptionScroller"] or self.References["Options"]
		local References = GetReferenceFactory(self.References)
		local OptionIndex = #self.SectionOptions
	
		Object.ParentObject = self
		Object.References = self.References
		Object.Signals = {}
		Object.Threads = {}
		Object.Labels = {}
		Object.Actions = {}
		Object.NextActionsLayoutOrder = 0

		Object.AllocateActionsLayoutOrder = function(optionSelf)
			optionSelf.NextActionsLayoutOrder += 1

			return OptionIndex * 1000 + optionSelf.NextActionsLayoutOrder
		end
	
		do
			References["Option"].BackgroundColor3 = AccentColor()
			References["Option"].BorderColor3 = Color3.fromRGB(0, 0, 0)
			References["Option"].BorderSizePixel = 0
			References["Option"].AutomaticSize = Enum.AutomaticSize.X
			References["Option"].LayoutOrder = config.LayoutOrder or OptionIndex
			References["Option"].Size = UDim2.new(0, 0, 1, -8)
			References["Option"].Name = "Option" -- Frame
			References["Option"].Parent = Parent -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Options.Option
			do
				local OptionPadding = Instance.new("UIPadding")
				OptionPadding.PaddingLeft = UDim.new(0, 10)
				OptionPadding.PaddingRight = UDim.new(0, 10)
				OptionPadding.Parent = References["Option"]
			end
			do
				References["TextButton"].Active = true
				References["TextButton"].FontFace = Font.new("rbxasset://fonts/families/SourceSansPro.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal)
				References["TextButton"].FontSize = Enum.FontSize.Size14
				References["TextButton"].Text = config.Text or "Farm"
				References["TextButton"].RichText = true
				References["TextButton"].TextColor3 = Color3.fromRGB(255, 255, 255)
				References["TextButton"].TextSize = 15
				References["TextButton"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)
				References["TextButton"].BackgroundTransparency = 1
				References["TextButton"].BorderColor3 = Color3.fromRGB(0, 0, 0)
				References["TextButton"].BorderSizePixel = 0
				References["TextButton"].AutomaticSize = Enum.AutomaticSize.X
				References["TextButton"].Size = UDim2.new(0, 0, 1, 0)
				References["TextButton"].ZIndex = 2
				References["TextButton"].Parent = References["Option"] -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Options.Option.TextButton
	
				References["TextButton_3"].Active = true
				References["TextButton_3"].FontFace = Font.new("rbxasset://fonts/families/SourceSansPro.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal)
				References["TextButton_3"].FontSize = Enum.FontSize.Size14
				References["TextButton_3"].Text = config.Text or "Farm"
				References["TextButton_3"].RichText = true
				References["TextButton_3"].TextColor3 = Color3.fromRGB(0, 0, 0)
				References["TextButton_3"].TextSize = 15
				References["TextButton_3"].TextTransparency = 0.5
				References["TextButton_3"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)
				References["TextButton_3"].BackgroundTransparency = 1
				References["TextButton_3"].BorderColor3 = Color3.fromRGB(0, 0, 0)
				References["TextButton_3"].BorderSizePixel = 0
				References["TextButton_3"].AutomaticSize = Enum.AutomaticSize.X
				References["TextButton_3"].Position = UDim2.new(0, -1, 0, 1)
				References["TextButton_3"].Size = UDim2.new(0, 0, 1, 0)
				References["TextButton_3"].Parent = References["Option"] -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Options.Option.TextButton
			end
			do
				References["UICorner_6"].BottomLeftRadius = UDim.new(0, 4)
				References["UICorner_6"].BottomRightRadius = UDim.new(0, 4)
				References["UICorner_6"].CornerRadius = UDim.new(0, 4)
				References["UICorner_6"].TopLeftRadius = UDim.new(0, 4)
				References["UICorner_6"].TopRightRadius = UDim.new(0, 4)
				References["UICorner_6"].Parent = References["Option"] -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Options.Option.UICorner
			end
		end
	
		local HoverState = {}
		local OptionTweenObject = CreateTween(References["Option"])
		Theme.Note(References["Option"], OptionTweenObject)
	
		OptionTweenObject.UpdateProperty({
			BackgroundColor3 = true;
			BackgroundTransparency = true;
			Size = true;
		})
		
		Object.UpdateAllState = function(self, state)
			for _, object in self.SectionOptions do
				if object.config.IsSelected == state then
					continue
				end
				
				if object ~= Object then
					object.config.IsSelected = state
	
					object:UpdateState()
				end
	
				for _, object in object.Labels do
					object:UpdateState()
				end
			end
		end
	
		Object.UpdateState = function(self)
			HoverState.Hovering = false
	
			if config.IsSelected then
				OptionTweenObject.SetProperty({
					BackgroundColor3 = AccentColor();
					BackgroundTransparency = 0;
				})
	
				OptionTweenObject.RestoreProperty()
			else
				OptionTweenObject.SetProperty({
					BackgroundColor3 = AccentColor();
					BackgroundTransparency = 1;
				})
	
				OptionTweenObject.RestoreProperty()
			end
	
			local SetActionVisible = function(actionObject, visible)
				local Root = actionObject.References[1]

				if not Root then
					return
				end

				if Object.SearchFilteredInstances[Root] ~= nil then
					return
				end

				if Object.SearchVisibleInstances[Root] ~= nil then
					Root.Visible = visible
					return
				end

				Root.Visible = visible
			end

			for labelIndex = 1, #Object.Labels do
				local LabelObject = Object.Labels[labelIndex]
				local LabelReferences = LabelObject.References

				LabelReferences["ActionLabel"].Visible = config.IsSelected

				if LabelObject.GroupGapFrame then
					LabelObject.GroupGapFrame.Visible = config.IsSelected
				end

				for actionIndex = 1, #LabelObject.Actions do
					SetActionVisible(LabelObject.Actions[actionIndex], config.IsSelected)
				end
			end

			for actionIndex = 1, #Object.Actions do
				SetActionVisible(Object.Actions[actionIndex], config.IsSelected)
			end

			if config.IsSelected then
				task.defer(function()
					if not config.IsSelected then
						return
					end

					RunService.Heartbeat:Wait()

					if not config.IsSelected then
						return
					end

					for labelIndex = 1, #Object.Labels do
						Object.Labels[labelIndex]:UpdateState()
					end
				end)
			end
		end
	
		if config.IsSelected then
			Object:UpdateAllState(false)
		end
	
		Object:UpdateState()
	
		for _, signal in {HoverEvent(References["TextButton"], function(isHovering, x ,y)
			if isHovering then
				OptionTweenObject.SetProperty({
					BackgroundColor3 = AccentColor();
					BackgroundTransparency = config.IsSelected and 0 or 1;
				})

				OptionTweenObject.TweenProperty({
					BackgroundColor3 = AccentHover();
					BackgroundTransparency = config.IsSelected and 0 or 0.8;
					Size = UDim2.new(0, 0, 1, -8);
				})
			else
				OptionTweenObject.RestoreProperty()
			end
		end, HoverState)} do
			Object.Signals[#Object.Signals + 1] = signal
		end
	
		for _, signal in {ClickEvent(References["TextButton"], function()
			if config.IsSelected then
				return
			end


			config.IsSelected = not config.IsSelected
	
			if config.IsSelected then
				Object:UpdateAllState(false)
			end
	
			Object:UpdateState()
		end)} do
			Object.Signals[#Object.Signals + 1] = signal
		end

		return Object
	end
	
	Library.CreateLabel = function(self, config)
		config = config or {}
		
		local Object = setmetatable({config = config}, self)
		Object.__index = Object
	
		table.insert(self.Labels, Object)
	
		local Parent = self.References["Actions"]
		local References = GetReferenceFactory(self.References)
	
		Object.ParentObject = self
		Object.References = References
		Object.Signals = {}
		Object.Threads = {}
		Object.Actions = {}
		Object.Offset = 40 + 28
		Object.TotalOffset = 0
		Object.HasFollowingLabel = false
		Object.GroupGapFrame = nil

		local PrevLabel

		if #self.Labels > 1 then
			PrevLabel = self.Labels[#self.Labels - 1]
			PrevLabel.HasFollowingLabel = true

			local Gap = Instance.new("Frame")
			Gap.Name = "ActionLabelGroupGap"
			Gap.BackgroundTransparency = 1
			Gap.BorderSizePixel = 0
			Gap.Size = UDim2.new(1, 0, 0, LabelGroupBetweenGap)
			Gap.Visible = self.config.IsSelected
			Gap.Parent = Parent
			PrevLabel.GroupGapFrame = Gap
		end
	
		do
			References["ActionLabel"].Visible = self.config.IsSelected
			References["ActionLabel"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)
			References["ActionLabel"].BackgroundTransparency = 1
			References["ActionLabel"].BorderColor3 = Color3.fromRGB(0, 0, 0)
			References["ActionLabel"].BorderSizePixel = 0
			References["ActionLabel"].LayoutOrder = ResolveActionsLayoutOrder(Object, config, Parent)
			Object.LabelHeaderLayoutOrder = References["ActionLabel"].LayoutOrder
			References["ActionLabel"].ClipsDescendants = false
			References["ActionLabel"].Size = UDim2.new(1, 0, 0, 68)
			References["ActionLabel"].Name = "ActionLabel" -- Frame
			References["ActionLabel"].Parent = Parent -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionLabel
			do
				References["TextLabel_14"].FontFace = Font.new("rbxasset://fonts/families/SourceSansPro.json", Enum.FontWeight.SemiBold, Enum.FontStyle.Normal)
				References["TextLabel_14"].FontSize = Enum.FontSize.Size14
				References["TextLabel_14"].Text = config.Header or "Actions"
				References["TextLabel_14"].RichText = true
				References["TextLabel_14"].TextColor3 = Color3.fromRGB(255, 255, 255)
				References["TextLabel_14"].TextScaled = false
				References["TextLabel_14"].TextSize = 14
				References["TextLabel_14"].TextWrap = true
				References["TextLabel_14"].TextWrapped = true
				References["TextLabel_14"].TextXAlignment = Enum.TextXAlignment.Left
				References["TextLabel_14"].TextYAlignment = Enum.TextYAlignment.Top
				References["TextLabel_14"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)
				References["TextLabel_14"].BackgroundTransparency = 1
				References["TextLabel_14"].BorderColor3 = Color3.fromRGB(0, 0, 0)
				References["TextLabel_14"].BorderSizePixel = 0
				References["TextLabel_14"].Position = UDim2.new(0, 42, 0, 12)
				References["TextLabel_14"].Size = UDim2.new(1, -54, 0, 18)
				References["TextLabel_14"].ZIndex = 2
				References["TextLabel_14"].Parent = References["ActionLabel"] -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionLabel.TextLabel
			end
			do
				References["Frame_11"].AnchorPoint = Vector2.new(0.5, 0)
				References["Frame_11"].BackgroundColor3 = Color3.fromRGB(41.00000135600567, 46.000001057982445, 60.00000022351742)
				References["Frame_11"].BackgroundTransparency = 0.5
				References["Frame_11"].BorderColor3 = Color3.fromRGB(0, 0, 0)
				References["Frame_11"].BorderSizePixel = 0
				References["Frame_11"].Position = UDim2.new(0.5, 0, 0, 8)
				References["Frame_11"].Size = UDim2.new(1, -2, 0, 36)
				References["Frame_11"].ZIndex = 0
				References["Frame_11"].Parent = References["ActionLabel"] -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionLabel.Frame
				do
					References["UICorner_23"].BottomLeftRadius = UDim.new(0, 4)
					References["UICorner_23"].BottomRightRadius = UDim.new(0, 4)
					References["UICorner_23"].CornerRadius = UDim.new(0, 4)
					References["UICorner_23"].TopLeftRadius = UDim.new(0, 4)
					References["UICorner_23"].TopRightRadius = UDim.new(0, 4)
					References["UICorner_23"].Parent = References["Frame_11"] -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionLabel.Frame.UICorner
				end
				do
					References["UIStroke_14"].Color = Color3.fromRGB(48.000000938773155, 54.00000058114529, 70.00000342726707)
					References["UIStroke_14"].Transparency = 0.25
					References["UIStroke_14"].Parent = References["Frame_11"] -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionLabel.Frame.UIStroke
				end
			end
			do
				References["ImageLabel_9"].ImageContent = Content.fromUri(MenuIcons.Section)
				References["ImageLabel_9"].ImageColor3 = AccentColor()
				References["ImageLabel_9"].AnchorPoint = Vector2.new(0, 0.5)
				References["ImageLabel_9"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)
				References["ImageLabel_9"].BackgroundTransparency = 1
				References["ImageLabel_9"].BorderColor3 = Color3.fromRGB(0, 0, 0)
				References["ImageLabel_9"].BorderSizePixel = 0
				References["ImageLabel_9"].Position = UDim2.new(0, 12, 0, 20)
				References["ImageLabel_9"].Size = UDim2.fromOffset(20, 20)
				References["ImageLabel_9"].ZIndex = 2
				References["ImageLabel_9"].Parent = References["ActionLabel"] -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionLabel.ImageLabel
			end
			do
				References["Separator"].AnchorPoint = Vector2.new(0.5, 1)
				References["Separator"].BackgroundColor3 = Color3.fromRGB(48.000000938773155, 54.00000058114529, 70.00000342726707)
				References["Separator"].BackgroundTransparency = 0.25
				References["Separator"].BorderColor3 = Color3.fromRGB(0, 0, 0)
				References["Separator"].BorderSizePixel = 0
				References["Separator"].LayoutOrder = 4
				References["Separator"].Position = UDim2.new(0.5, 0, 1, -4)
				References["Separator"].Size = UDim2.new(1, 0, 0, 1)
				References["Separator"].Name = "Separator" -- Frame
				References["Separator"].Parent = References["ActionLabel"] -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionLabel.Separator
			end
			do
				References["TextLabel1"].FontFace = Font.new("rbxasset://fonts/families/SourceSansPro.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal)
				References["TextLabel1"].FontSize = Enum.FontSize.Size14
				References["TextLabel1"].Text = config.Description or "Configuration on how to act"
				References["TextLabel1"].RichText = true
				References["TextLabel1"].TextColor3 = Color3.fromRGB(154.00000602006912, 164.00000542402267, 178.00000458955765)
				References["TextLabel1"].TextScaled = false
				References["TextLabel1"].TextSize = 14
				References["TextLabel1"].TextWrap = true
				References["TextLabel1"].TextWrapped = true
				References["TextLabel1"].TextXAlignment = Enum.TextXAlignment.Left
				References["TextLabel1"].TextYAlignment = Enum.TextYAlignment.Top
				References["TextLabel1"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)
				References["TextLabel1"].BackgroundTransparency = 1
				References["TextLabel1"].BorderColor3 = Color3.fromRGB(0, 0, 0)
				References["TextLabel1"].BorderSizePixel = 0
				References["TextLabel1"].Position = UDim2.new(0, 42, 0, 36)
				References["TextLabel1"].Size = UDim2.new(1, -54, 0, 14)
				References["TextLabel1"].ZIndex = 2
				References["TextLabel1"].Name = "TextLabel1" -- TextLabel
				References["TextLabel1"].Parent = References["ActionLabel"] -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionLabel.TextLabel1
			end

			local ApplyLabelTheme = function()
				local Palette = Theme.GetPalette()

				References["Frame_11"].BackgroundColor3 = Palette.Page
				References["UIStroke_14"].Color = Palette.SectionStroke
				References["Separator"].BackgroundColor3 = Palette.SectionStroke
				References["TextLabel1"].TextColor3 = Palette.Muted
			end

			ApplyLabelTheme()
			Theme.Listen(ApplyLabelTheme)
		end

		local LabelCardTop = 8
		local LabelIconInsetX = 14
		local LabelIconSize = 20
		local LabelIconTextGap = 8
		local LabelTextInsetX = LabelIconInsetX + LabelIconSize + LabelIconTextGap
		local LabelTextMarginRight = 14
		local LabelContentPadTop = 8
		local LabelContentPadBottom = 12
		local LabelTitleDescriptionGap = 4

		local LabelContentTop = LabelCardTop + LabelContentPadTop

		Object.LabelHeaderHeight = LabelContentTop + 18 + LabelContentPadBottom

		local SyncingHeader = false

		local HeaderTextWidth = function(label)
			local Host = label.Parent
			local HostWidth = 0

			if Host then
				HostWidth = LayoutOffset(label, Host.AbsoluteSize.X)
			end

			if HostWidth < 1 and Host then
				HostWidth = Host.Size.X.Offset
			end

			if HostWidth < 1 then
				HostWidth = 480
			end

			local Width = HostWidth - LabelTextInsetX - LabelTextMarginRight

			if Width < 160 then
				Width = 160
			end

			return Width
		end

		local SyncLabelHeaderLayout = function()
			if SyncingHeader then
				return
			end

			SyncingHeader = true

			local TitleLabel = References["TextLabel_14"]
			local DescLabel = References["TextLabel1"]
			local Icon = References["ImageLabel_9"]
			local Card = References["Frame_11"]
			local TextWidth = HeaderTextWidth(TitleLabel)

			Card.Position = UDim2.new(0.5, 0, 0, LabelCardTop)

			TitleLabel.AnchorPoint = Vector2.new(0, 0)
			TitleLabel.TextScaled = false
			TitleLabel.TextSize = 14
			TitleLabel.TextWrapped = true
			TitleLabel.TextYAlignment = Enum.TextYAlignment.Top
			TitleLabel.Position = UDim2.new(0, LabelTextInsetX, 0, LabelContentTop)
			TitleLabel.Size = UDim2.fromOffset(TextWidth, 18)

			local TitleHeight = LayoutOffset(TitleLabel, TitleLabel.TextBounds.Y)

			if TitleHeight < 18 then
				TitleHeight = 18
			end

			TitleLabel.Size = UDim2.fromOffset(TextWidth, TitleHeight)

			Icon.AnchorPoint = Vector2.new(0, 0.5)

			local TextBottom = LabelContentTop + TitleHeight
			local TextCenterY = (LabelContentTop + TextBottom) * 0.5

			if DescLabel.Visible then
				local DescY = LabelContentTop + TitleHeight + LabelTitleDescriptionGap

				DescLabel.Position = UDim2.new(0, LabelTextInsetX, 0, DescY)

				local TextHeight = LayoutOffset(DescLabel, DescLabel.TextBounds.Y)

				if TextHeight < 14 then
					TextHeight = 14
				end

				DescLabel.Size = UDim2.fromOffset(TextWidth, TextHeight)

				TextBottom = DescY + TextHeight
				TextCenterY = (LabelContentTop + TextBottom) * 0.5
			end

			Icon.Position = UDim2.new(0, LabelIconInsetX, 0, TextCenterY)

			local HeaderContentHeight = TextBottom + LabelContentPadBottom

			Object.LabelHeaderContentHeight = HeaderContentHeight
			References["ActionLabel"].Size = UDim2.new(1, 0, 0, HeaderContentHeight)
			Object.LabelHeaderHeight = HeaderContentHeight
			Object.Offset = DescLabel.Visible and (40 + 28) or (40 + 12)
			SyncingHeader = false
			Object:UpdateState()
		end

		local ApplyLabelDescriptionLayout = function(hasDescription)
			References["TextLabel1"].Visible = hasDescription

			if hasDescription then
				task.defer(SyncLabelHeaderLayout)
			else
				SyncLabelHeaderLayout()
			end
		end

		local DescriptionText = config.Description

		if DescriptionText == nil or DescriptionText == "" then
			ApplyLabelDescriptionLayout(false)
		else
			References["TextLabel1"].Text = DescriptionText
			ApplyLabelDescriptionLayout(true)
		end

		Object.Signals[#Object.Signals + 1] = References["TextLabel1"]:GetPropertyChangedSignal("TextBounds"):Connect(SyncLabelHeaderLayout)
		Object.Signals[#Object.Signals + 1] = References["TextLabel_14"]:GetPropertyChangedSignal("TextBounds"):Connect(SyncLabelHeaderLayout)
		Object.Signals[#Object.Signals + 1] = References["ActionLabel"]:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
			local TitleLabel = References["TextLabel_14"]
			local NextWidth = HeaderTextWidth(TitleLabel)

			if math.abs(TitleLabel.Size.X.Offset - NextWidth) < 1 then
				return
			end

			SyncLabelHeaderLayout()
		end)
	
		Object.TotalOffset = Object.Offset
	
		local ExistingActions = {}

		local SectionObject = Object.ParentObject.ParentObject
		local SectionLayoutBase = SectionObject.LayoutBaseSizes

		local BaseSizes = {
			SectionFrame = SectionLayoutBase and SectionLayoutBase.SectionFrame or SectionObject.References["SectionFrame"].Size;
			Actions = SectionLayoutBase and SectionLayoutBase.Actions or Object.ParentObject.References["Actions"].Size;
		}

		local ActionLabelFrame = References["ActionLabel"]
		local ActionsHost = Object.ParentObject.References["Actions"]

		Object.Signals[#Object.Signals + 1] = ActionsHost:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
			if References["TextLabel1"].Visible then
				task.defer(SyncLabelHeaderLayout)
			end
		end)

		Object.ComputeGroupLayoutHeight = function()
			local Layout = References["UIListLayout_6"]
			local ListPadding = Layout.Padding.Offset

			local HeaderHeight = LayoutOffset(ActionLabelFrame, ActionLabelFrame.AbsoluteSize.Y)

			if HeaderHeight < 1 then
				HeaderHeight = ActionLabelFrame.Size.Y.Offset
			end

			if HeaderHeight < 1 then
				HeaderHeight = Object.LabelHeaderHeight or (LabelContentTop + 16 + LabelContentPadBottom)
			end

			return HeaderHeight + SumActionRowsHeight(Object, ActionsHost, ListPadding)
		end
	
		local ComputeLabelGroupCardHeight = function(groupHeight)
			local HeaderContent = Object.LabelHeaderContentHeight

			if not HeaderContent or HeaderContent < 1 then
				HeaderContent = LabelContentTop + 18 + LabelContentPadBottom
			end

			local Span = math.max(groupHeight, HeaderContent)
			local BottomPad = Object.HasFollowingLabel and LabelGroupCardBottomPaddingMid or LabelGroupCardBottomPadding

			return math.max(Span - LabelCardTop + BottomPad, 36)
		end

		Object.UpdateState = function(self)
			local ListHeight = LayoutOffset(ActionsHost, References["UIListLayout_6"].AbsoluteContentSize.Y)
			local GroupHeight = Object:ComputeGroupLayoutHeight()
			local CardHeight = ComputeLabelGroupCardHeight(GroupHeight)
			local LayoutHeight = ListHeight + LabelGroupCardBottomPadding
	
			if Object.ParentObject.config.IsSelected then
				local SectionNode = Object.ParentObject.ParentObject
				local ScaleX = BaseSizes.SectionFrame.X.Scale
				local OffsetX = BaseSizes.SectionFrame.X.Offset

				if SectionNode.ColumnScale then
					ScaleX = SectionNode.ColumnScale
					OffsetX = SectionNode.ColumnOffset or -8
				end

				SectionNode.References["SectionFrame"].Size = UDim2.new(ScaleX, OffsetX, BaseSizes.SectionFrame.Y.Scale, BaseSizes.SectionFrame.Y.Offset + LayoutHeight + 20 - 14 - 4 + 2)
	
				Object.ParentObject.References["Actions"].Size = UDim2.new(BaseSizes.Actions.X.Scale, BaseSizes.Actions.X.Offset, BaseSizes.Actions.Y.Scale, BaseSizes.Actions.Y.Offset + LayoutHeight)
			end

			References["Frame_11"].Size = UDim2.new(1, -2, 0, CardHeight)
		end
	
		Object.AddAction = function(self, instance)
			ExistingActions[instance] = true

			local Window = GetWindowFromNode(self)

			if Window and typeof(instance) == "Instance" and instance:IsA("GuiObject") then
				BindHoverDescription(Window, instance, function()
					return config.Description
				end)
			end

			task.defer(function()
				RunService.Heartbeat:Wait()

				local SectionOption = self.ParentObject

				RelayoutSectionOptionLabelOrders(SectionOption)

				for LabelIndex = 1, #SectionOption.Labels do
					local Label = SectionOption.Labels[LabelIndex]

					if Label.UpdateState then
						Label:UpdateState()
					end
				end
			end)
		end
	
		Object.RemoveAction = function(self, instance)
			ExistingActions[instance] = nil

			task.defer(function()
				self:UpdateState()
			end)
		end
	
		Object.Signals[#Object.Signals + 1] = References["UIListLayout_6"]:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
			Object.TotalOffset = Object.Offset

			task.defer(function()
				Object:UpdateState()
			end)
		end)

		Object.SetHeader = function(_, text)
			config.Header = text
			References["TextLabel_14"].Text = text
			task.defer(SyncLabelHeaderLayout)
		end

		Object.SetDescription = function(_, text)
			config.Description = text

			if text == nil or text == "" then
				ApplyLabelDescriptionLayout(false)
			else
				References["TextLabel1"].Text = text
				ApplyLabelDescriptionLayout(true)
			end
		end

		task.defer(function()
			RunService.Heartbeat:Wait()
			RelayoutSectionOptionLabelOrders(Object.ParentObject)

			for LabelIndex = 1, #Object.ParentObject.Labels do
				local Label = Object.ParentObject.Labels[LabelIndex]

				if Label.UpdateState then
					Label:UpdateState()
				end
			end

			SyncLabelHeaderLayout()
		end)

		local LabelWindow = GetWindowFromNode(Object)

		if LabelWindow then
			BindHoverDescription(LabelWindow, References["ActionLabel"], function()
				return config.Description
			end)
		end

		return Object
	end
	
	Library.CreateButton = function(self, config)
		config = config or {}
		
		local Object = setmetatable({config = config}, self)
		Object.__index = Object
	
		table.insert(self.Actions, Object)
		
		local Parent = self.References["Actions"]
		local References = GetReferenceFactory(self.References)
	
		Object.ParentObject = self
		Object.References = References
		Object.Signals = {}
		Object.Threads = {}
		Object.Offset = 40
	
		do
			References["ActionButton"].Visible = self.ParentObject.config.IsSelected
			References["ActionButton"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)
			References["ActionButton"].BackgroundTransparency = 1
			References["ActionButton"].BorderColor3 = Color3.fromRGB(0, 0, 0)
			References["ActionButton"].BorderSizePixel = 0
			References["ActionButton"].LayoutOrder = ResolveActionsLayoutOrder(Object, config, Parent)
			References["ActionButton"].ClipsDescendants = true
			References["ActionButton"].Size = UDim2.new(1, 0, 0, 40)
			References["ActionButton"].ZIndex = 2
			References["ActionButton"].Name = "ActionButton" -- Frame
			References["ActionButton"].Parent = Parent -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionButton
			do
				ApplyActionRowTitleLabel(References["TextLabel_3"], config.Text or "Button", ActionRowTitleRightInset + ActionRowButtonControlWidth)
				References["TextLabel_3"].TextXAlignment = Enum.TextXAlignment.Left
				References["TextLabel_3"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)
				References["TextLabel_3"].BackgroundTransparency = 1
				References["TextLabel_3"].BorderColor3 = Color3.fromRGB(0, 0, 0)
				References["TextLabel_3"].BorderSizePixel = 0
				References["TextLabel_3"].Parent = References["ActionButton"] -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionButton.TextLabel
			end
			do
				References["InputBox_2"].Active = true
				References["InputBox_2"].Interactable = true
				References["InputBox_2"].AutoButtonColor = false
				References["InputBox_2"].ImageContent = Content.fromUri("rbxasset://textures/ui/GuiImagePlaceholder.png")
				References["InputBox_2"].ImageTransparency = 1
				References["InputBox_2"].AnchorPoint = Vector2.new(1, 0.5)
				References["InputBox_2"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)
				-- Touch hit-testing skips a GuiButton whose background is fully transparent.
				References["InputBox_2"].BackgroundTransparency = 0.999
				References["InputBox_2"].BorderColor3 = Color3.fromRGB(0, 0, 0)
				References["InputBox_2"].BorderSizePixel = 0
				References["InputBox_2"].Position = UDim2.new(1, -12, 0.5, 0)
				References["InputBox_2"].Size = UDim2.new(0, ActionRowButtonControlWidth, 1, 0)
				References["InputBox_2"].Name = "InputBox" -- ImageButton
				References["InputBox_2"].Parent = References["ActionButton"] -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionButton.InputBox
				do
					References["Frame"].Active = false
					References["Frame"].Interactable = false
					References["Frame"].AnchorPoint = Vector2.new(1, 0.5)
					References["Frame"].BackgroundColor3 = AccentColor()
					References["Frame"].BorderColor3 = Color3.fromRGB(0, 0, 0)
					References["Frame"].BorderSizePixel = 0
					References["Frame"].Position = UDim2.new(1, 0, 0.5, 0)
					References["Frame"].Size = UDim2.new(0, 97, 0.800000011920929, 0)
					References["Frame"].Parent = References["InputBox_2"] -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionButton.InputBox.Frame
					do
						References["UICorner_8"].BottomLeftRadius = UDim.new(0, 4)
						References["UICorner_8"].BottomRightRadius = UDim.new(0, 4)
						References["UICorner_8"].CornerRadius = UDim.new(0, 4)
						References["UICorner_8"].TopLeftRadius = UDim.new(0, 4)
						References["UICorner_8"].TopRightRadius = UDim.new(0, 4)
						References["UICorner_8"].Parent = References["Frame"] -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionButton.InputBox.Frame.UICorner
					end
					do
						References["Frame_2"].Active = false
						References["Frame_2"].Interactable = false
						References["Frame_2"].AnchorPoint = Vector2.new(0.5, 0.5)
						References["Frame_2"].BackgroundColor3 = AccentColor()
						References["Frame_2"].BackgroundTransparency = 1
						References["Frame_2"].BorderColor3 = Color3.fromRGB(0, 0, 0)
						References["Frame_2"].BorderSizePixel = 0
						References["Frame_2"].Position = UDim2.new(0.5, 0, 0.5, 0)
						References["Frame_2"].Size = UDim2.new(1, 0, 1, 0)
						References["Frame_2"].Parent = References["Frame"] -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionButton.InputBox.Frame.Frame
						do
							References["TextLabel_4"].Active = false
							References["TextLabel_4"].Interactable = false
							References["TextLabel_4"].FontFace = Font.new("rbxasset://fonts/families/SourceSansPro.json", Enum.FontWeight.SemiBold, Enum.FontStyle.Normal)
							References["TextLabel_4"].FontSize = Enum.FontSize.Size14
							References["TextLabel_4"].Text = "Click"
							References["TextLabel_4"].TextColor3 = Color3.fromRGB(255, 255, 255)
							References["TextLabel_4"].TextScaled = true
							References["TextLabel_4"].TextSize = 14
							References["TextLabel_4"].TextWrap = true
							References["TextLabel_4"].TextWrapped = true
							References["TextLabel_4"].AnchorPoint = Vector2.new(0.5, 0.5)
							References["TextLabel_4"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)
							References["TextLabel_4"].BackgroundTransparency = 1
							References["TextLabel_4"].BorderColor3 = Color3.fromRGB(0, 0, 0)
							References["TextLabel_4"].BorderSizePixel = 0
							References["TextLabel_4"].LayoutOrder = 2
							References["TextLabel_4"].Position = UDim2.new(0.5, 10, 0.5, 0)
							References["TextLabel_4"].Size = UDim2.new(0, 26, 0, 14)
							References["TextLabel_4"].Parent = References["Frame_2"] -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionButton.InputBox.Frame.Frame.TextLabel
						end
						do
							References["Frame_3"].Active = false
							References["Frame_3"].Interactable = false
							References["Frame_3"].AnchorPoint = Vector2.new(0.5, 0.5)
							References["Frame_3"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)
							References["Frame_3"].BackgroundTransparency = 1
							References["Frame_3"].BorderColor3 = Color3.fromRGB(0, 0, 0)
							References["Frame_3"].BorderSizePixel = 0
							References["Frame_3"].LayoutOrder = 1
							References["Frame_3"].Position = UDim2.new(0.5, -17, 0.5, 0)
							References["Frame_3"].Size = UDim2.new(1, 0, 1, 0)
							References["Frame_3"].SizeConstraint = Enum.SizeConstraint.RelativeYY
							References["Frame_3"].Parent = References["Frame_2"] -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionButton.InputBox.Frame.Frame.Frame
							do
								References["UICorner_9"].BottomLeftRadius = UDim.new(0, 4)
								References["UICorner_9"].BottomRightRadius = UDim.new(0, 4)
								References["UICorner_9"].CornerRadius = UDim.new(0, 4)
								References["UICorner_9"].TopLeftRadius = UDim.new(0, 4)
								References["UICorner_9"].TopRightRadius = UDim.new(0, 4)
								References["UICorner_9"].Parent = References["Frame_3"] -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionButton.InputBox.Frame.Frame.Frame.UICorner
							end
							do
								References["ImageButton_3"].Interactable = false
								References["ImageButton_3"].Active = false
								References["ImageButton_3"].ImageContent = Content.fromUri("rbxassetid://87591153553197")
								References["ImageButton_3"].AnchorPoint = Vector2.new(0.5, 0.5)
								References["ImageButton_3"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)
								References["ImageButton_3"].BackgroundTransparency = 1
								References["ImageButton_3"].BorderColor3 = Color3.fromRGB(0, 0, 0)
								References["ImageButton_3"].BorderSizePixel = 0
								References["ImageButton_3"].Position = UDim2.new(0.5, 0, 0.5, 0)
								References["ImageButton_3"].Size = UDim2.new(0.6000000238418579, 0, 0.6000000238418579, 0)
								References["ImageButton_3"].SizeConstraint = Enum.SizeConstraint.RelativeYY
								References["ImageButton_3"].Parent = References["Frame_3"] -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionButton.InputBox.Frame.Frame.Frame.ImageButton
							end
						end
					end
				end
			end
		end
		
		local HoverState = {}
		local FrameTweenObject = CreateTween(References["Frame"])
		Theme.Note(References["Frame"], FrameTweenObject)
	
		FrameTweenObject.UpdateProperty({
			BackgroundColor3 = true;
			Size = true;
		})
	
		Object.Updated = function(self)
			HoverState.Hovering = false
			
			FrameTweenObject.SetProperty({
				BackgroundColor3 = AccentColor();
				Size = UDim2.new(0, 97, 0.800000011920929, 0);
			})
	
			FrameTweenObject.RestoreProperty()
		end
	
		Object.CleanUp = function(self)
			self:RemoveAction(References[1])
		end
	
		for _, signal in {HoverEvent(References["InputBox_2"], function(isHovering, x ,y)
			if isHovering then
				FrameTweenObject.SetProperty({
					BackgroundColor3 = AccentColor();
				})

				FrameTweenObject.TweenProperty({
					BackgroundColor3 = AccentHover();
					Size = UDim2.new(0, 97 + 2, 0.800000011920929, 0 + 2);
				})
			else
				FrameTweenObject.RestoreProperty()
			end
		end, HoverState)} do
			Object.Signals[#Object.Signals + 1] = signal
		end
	
		for _, signal in {ClickEvent(References["InputBox_2"], function()
			if config.Locked then
				return
			end

			Object:Updated()

			task.spawn(config.Callback)
		end)} do
			Object.Signals[#Object.Signals + 1] = signal
		end
	
		AttachActionLock(Object, config, References["TextLabel_3"], function()
			return { References["InputBox_2"], References["Frame"] }
		end)

		Object.SetText = function(_, text)
			config.Text = text
			References["TextLabel_3"].Text = text
		end
	
		BindOwnHoverDescription(self, References[1], config)
		self:AddAction(References[1])
	
		return Object
	end
	
	Library.CreateToggle = function(self, config)
		config = config or {}

		if config.State == nil then
			local Saved = Recall(ControlId(config))

			if type(Saved) == "boolean" then
				config.State = Saved
			else
				config.State = config.Default
			end
		end
	
		local Object = setmetatable({config = config}, self)
		Object.__index = Object
	
		table.insert(self.Actions, Object)
	
		local Parent = self.References["Actions"]
		local References = GetReferenceFactory(self.References)
	
		Object.ParentObject = self
		Object.References = References
		Object.Signals = {}
		Object.Threads = {}
		Object.Offset = 40
	
		do
			References["ActionToggle"].Visible = self.ParentObject.config.IsSelected
			References["ActionToggle"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)
			References["ActionToggle"].BackgroundTransparency = 1
			References["ActionToggle"].BorderColor3 = Color3.fromRGB(0, 0, 0)
			References["ActionToggle"].BorderSizePixel = 0
			References["ActionToggle"].LayoutOrder = ResolveActionsLayoutOrder(Object, config, Parent)
			References["ActionToggle"].ClipsDescendants = true
			References["ActionToggle"].Size = UDim2.new(1, 0, 0, 40)
			References["ActionToggle"].ZIndex = 2
			References["ActionToggle"].Name = "ActionToggle" -- Frame
			References["ActionToggle"].Parent = Parent -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionToggle
			do
				ApplyActionRowTitleLabel(References["TextLabel_5"], config.Text or "Toggle", ActionRowTitleRightInset + ActionRowToggleControlWidth)
				References["TextLabel_5"].TextXAlignment = Enum.TextXAlignment.Left
				References["TextLabel_5"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)
				References["TextLabel_5"].BackgroundTransparency = 1
				References["TextLabel_5"].BorderColor3 = Color3.fromRGB(0, 0, 0)
				References["TextLabel_5"].BorderSizePixel = 0
				References["TextLabel_5"].Parent = References["ActionToggle"] -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionToggle.TextLabel
			end
			do
				References["InputBox_3"].Active = true
				References["InputBox_3"].ImageContent = Content.fromUri("rbxasset://textures/ui/GuiImagePlaceholder.png")
				References["InputBox_3"].ImageTransparency = 1
				References["InputBox_3"].AnchorPoint = Vector2.new(1, 0.5)
				References["InputBox_3"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)
				References["InputBox_3"].BackgroundTransparency = 1
				References["InputBox_3"].BorderColor3 = Color3.fromRGB(0, 0, 0)
				References["InputBox_3"].BorderSizePixel = 0
				References["InputBox_3"].Position = UDim2.new(1, -12, 0.5, 0)
				References["InputBox_3"].Size = UDim2.new(0.075, 0, 1, 0)
				References["InputBox_3"].Name = "InputBox" -- ImageButton
				References["InputBox_3"].Parent = References["ActionToggle"] -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionToggle.InputBox
				do
					References["Frame_4"].AnchorPoint = Vector2.new(1, 0.5)
					References["Frame_4"].BackgroundColor3 = ControlColor()
					References["Frame_4"].BorderColor3 = Color3.fromRGB(0, 0, 0)
					References["Frame_4"].BorderSizePixel = 0
					References["Frame_4"].Position = UDim2.new(1, 0, 0.5, 0)
					References["Frame_4"].Size = UDim2.new(0, 30, 1, -24)
					References["Frame_4"].Parent = References["InputBox_3"] -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionToggle.InputBox.Frame
					do
						References["UIPadding_6"].PaddingBottom = UDim.new(0, 0)
						References["UIPadding_6"].PaddingLeft = UDim.new(0, 1)
						References["UIPadding_6"].PaddingRight = UDim.new(0, 1)
						References["UIPadding_6"].PaddingTop = UDim.new(0, 0)
						References["UIPadding_6"].Parent = References["Frame_4"]
					end
					do
						References["UICorner_10"].Parent = References["Frame_4"] -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionToggle.InputBox.Frame.UICorner
					end
					do
						References["Frame_5"].Active = false
						References["Frame_5"].AnchorPoint = Vector2.new(1, 0.5)
						References["Frame_5"].AutomaticSize = Enum.AutomaticSize.XY
						References["Frame_5"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)
						References["Frame_5"].BorderColor3 = Color3.fromRGB(0, 0, 0)
						References["Frame_5"].BorderSizePixel = 0
						References["Frame_5"].Position = UDim2.new(1, 2, 0.5, 0)
						References["Frame_5"].Size = UDim2.new(0, 14, 0, 14)
						References["Frame_5"].SizeConstraint = Enum.SizeConstraint.RelativeYY
						References["Frame_5"].Parent = References["Frame_4"] -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionToggle.InputBox.Frame.Frame
						do
							References["UICorner_11"].Parent = References["Frame_5"] -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionToggle.InputBox.Frame.Frame.UICorner
						end
						do
							References["ImageButton_4"]:Destroy()

							local ToggleKnobIcon = Instance.new("ImageLabel")
							ToggleKnobIcon.Name = "KnobIcon"
							ToggleKnobIcon.Active = false
							ToggleKnobIcon.ImageContent = Content.fromUri("rbxassetid://116133320586695")
							ToggleKnobIcon.ImageColor3 = Color3.fromRGB(0, 0, 0)
							ToggleKnobIcon.AnchorPoint = Vector2.new(0.5, 0.5)
							ToggleKnobIcon.BackgroundTransparency = 1
							ToggleKnobIcon.BorderSizePixel = 0
							ToggleKnobIcon.Position = UDim2.new(0.5, 0, 0.5, 0)
							ToggleKnobIcon.Size = UDim2.new(0, 8, 0, 8)
							ToggleKnobIcon.SizeConstraint = Enum.SizeConstraint.RelativeYY
							ToggleKnobIcon.ZIndex = 2
							ToggleKnobIcon.Parent = References["Frame_5"]

							References["ToggleKnobIcon"] = ToggleKnobIcon
						end
					end
				end
			end
		end

		References["Frame_4"].Active = false
	
		local FrameTweenObject = CreateTween(References["Frame_4"])
		local Frame2TweenObject = CreateTween(References["Frame_5"])
		Theme.Note(References["Frame_4"], FrameTweenObject)
	
		FrameTweenObject.UpdateProperty({
			BackgroundColor3 = true;
			BackgroundTransparency = true;
			Size = true;
		})
	
		Object.UpdateState = function(self)
			local KnobIcon = References["ToggleKnobIcon"]

			if config.State then
				KnobIcon.ImageContent = Content.fromUri("rbxassetid://102586401053545")
	
				FrameTweenObject.SetProperty({
					BackgroundColor3 = AccentColor();
				})
	
				Frame2TweenObject.SetProperty({
					AnchorPoint = Vector2.new(1, 0.5);
					Position = UDim2.new(1, 0, 0.5, 0);
				})
	
				FrameTweenObject.RestoreProperty()
				Frame2TweenObject.RestoreProperty()
			else
				KnobIcon.ImageContent = Content.fromUri("rbxassetid://116133320586695")
	
				FrameTweenObject.SetProperty({
					BackgroundColor3 = ControlColor();
				})
	
				Frame2TweenObject.SetProperty({
					AnchorPoint = Vector2.new(0, 0.5);
					Position = UDim2.new(0, 0, 0.5, 0);
				})
	
				FrameTweenObject.RestoreProperty()
				Frame2TweenObject.RestoreProperty()
			end
		end
	
		Object.CleanUp = function(self)
			self:RemoveAction(References[1])
		end
	
		Object:UpdateState()

		Theme.Listen(function()
			Object:UpdateState()
		end)
	
		for _, signal in {ClickEvent(References["InputBox_3"], function()
			if config.Locked then
				return
			end
	
			config.State = not config.State

			Object:UpdateState()
			Remember(ControlId(config), config.State == true)

			if Object.ReportEnabled then
				Object.ReportEnabled()
			end

			task.spawn(config.Callback, config.State)
		end)} do
			Object.Signals[#Object.Signals + 1] = signal
		end
	
		AttachActionLock(Object, config, References["TextLabel_5"], function()
			return { References["InputBox_3"] }
		end, References["ActionToggle"])

		Object.SetText = function(_, text)
			config.Text = text
			References["TextLabel_5"].Text = text
		end

		Object.Get = function()
			return config.State == true
		end

		Object.SetState = function(_, state, fireCallback)
			local WasEnabled = config.State == true

			config.State = state
			Object:UpdateState()
			Remember(ControlId(config), config.State == true)

			if fireCallback == false then
				return
			end

			if (state == true) ~= WasEnabled and Object.ReportEnabled then
				Object.ReportEnabled()
			end

			if config.Callback then
				task.spawn(config.Callback, config.State)
			end
		end
	
		BindOwnHoverDescription(self, References[1], config)
		self:AddAction(References[1])
	
		return Object
	end
	
	Library.CreateSlider = function(self, config)
		config = config or {}

		if config.Min == nil then
			config.Min = 0
		end

		if config.Max == nil then
			config.Max = 100
		end

		if config.Increment == nil then
			config.Increment = 1
		end
		
		if config.Value == nil then
			local Saved = Recall(ControlId(config))

			if type(Saved) == "number" then
				config.Value = Saved
			else
				config.Value = config.Default
			end
		end

		if type(config.Value) ~= "number" then
			config.Value = config.Min
		end

		local IntegerOnly = config.Increment % 1 == 0
		local IgnoreFocusLost = false

		local ValueChipFont = Font.new("rbxasset://fonts/families/SourceSansPro.json", Enum.FontWeight.SemiBold, Enum.FontStyle.Normal)
		local ValueChipTextSize = 14

		local FormatValue = function(value)
			if IntegerOnly then
				local Rounded = math.round(value)
				local Sign = ""
				local Digits = tostring(Rounded)

				if Digits:sub(1, 1) == "-" then
					Sign = "-"
					Digits = Digits:sub(2)
				end

				local Formatted = Digits:reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", "")

			return Sign .. Formatted
		end

		local Step = config.Increment
		local Places = 0
		local Scaled = Step

		while math.abs(Scaled - math.floor(Scaled)) > 1e-8 and Places < 10 do
			Scaled = Scaled * 10
			Places += 1
		end

		if Places == 0 then
			return tostring(math.round(value))
		end

		local Factor = 10 ^ Places

		return tostring(math.round(value * Factor) / Factor)
	end
	
		local Object = setmetatable({config = config}, self)
		Object.__index = Object
	
		table.insert(self.Actions, Object)
	
		local Parent = self.References["Actions"]
		local References = GetReferenceFactory(self.References)
	
		Object.ParentObject = self
		Object.References = References
		Object.Signals = {}
		Object.Threads = {}
		Object.Offset = 40
	
		do
			References["ActionSlider"].Visible = self.ParentObject.config.IsSelected
			References["ActionSlider"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)
			References["ActionSlider"].BackgroundTransparency = 1
			References["ActionSlider"].BorderColor3 = Color3.fromRGB(0, 0, 0)
			References["ActionSlider"].BorderSizePixel = 0
			References["ActionSlider"].LayoutOrder = ResolveActionsLayoutOrder(Object, config, Parent)
			References["ActionSlider"].ClipsDescendants = true
			References["ActionSlider"].Size = UDim2.new(1, 0, 0, 40)
			References["ActionSlider"].ZIndex = 2
			References["ActionSlider"].Name = "ActionSlider" -- Frame
			References["ActionSlider"].Parent = Parent -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionSlider
			do
				ApplyActionRowTitleLabel(
					References["TextLabel_8"],
					config.Text or "Slider",
					ActionRowTitleRightInset + ActionRowSliderValueMinWidth + ActionRowSliderTrackGap + ActionRowSliderMinTrack
				)
				References["TextLabel_8"].TextXAlignment = Enum.TextXAlignment.Left
				References["TextLabel_8"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)
				References["TextLabel_8"].BackgroundTransparency = 1
				References["TextLabel_8"].BorderColor3 = Color3.fromRGB(0, 0, 0)
				References["TextLabel_8"].BorderSizePixel = 0
				References["TextLabel_8"].Parent = References["ActionSlider"] -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionSlider.TextLabel
			end
			do
				References["InputBox_6"].Active = true
				References["InputBox_6"].ImageContent = Content.fromUri("rbxasset://textures/ui/GuiImagePlaceholder.png")
				References["InputBox_6"].ImageTransparency = 1
				References["InputBox_6"].AnchorPoint = Vector2.new(1, 0.5)
				References["InputBox_6"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)
				References["InputBox_6"].BackgroundTransparency = 1
				References["InputBox_6"].BorderColor3 = Color3.fromRGB(0, 0, 0)
				References["InputBox_6"].BorderSizePixel = 0
				References["InputBox_6"].Position = UDim2.new(1, -72, 0.5, 0)
				References["InputBox_6"].Size = UDim2.new(0.5, -8, 1, 0)
				References["InputBox_6"].Name = "InputBox" -- ImageButton
				References["InputBox_6"].Parent = References["ActionSlider"] -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionSlider.InputBox
				do
					References["BarFrame"].AnchorPoint = Vector2.new(1, 0.5)
					References["BarFrame"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)
					References["BarFrame"].BackgroundTransparency = 0.8999999761581421
					References["BarFrame"].BorderColor3 = Color3.fromRGB(0, 0, 0)
					References["BarFrame"].BorderSizePixel = 0
					References["BarFrame"].LayoutOrder = 4
					References["BarFrame"].Position = UDim2.new(1, 0, 0.5, 0)
					References["BarFrame"].Size = UDim2.new(1, 0, 0, 4)
					References["BarFrame"].Name = "BarFrame" -- Frame
					References["BarFrame"].Parent = References["InputBox_6"] -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionSlider.InputBox.BarFrame
					do
						References["UICorner_14"].Parent = References["BarFrame"] -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionSlider.InputBox.BarFrame.UICorner
					end
					do
						References["UIStroke_9"].BorderStrokePosition = Enum.BorderStrokePosition.Center
						References["UIStroke_9"].Color = Color3.fromRGB(45.00000111758709, 45.00000111758709, 45.00000111758709)
						References["UIStroke_9"].Thickness = 0.75
						References["UIStroke_9"].Parent = References["BarFrame"] -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionSlider.InputBox.BarFrame.UIStroke
					end
					do
						References["ImageLabel_6"].ImageTransparency = 1
						References["ImageLabel_6"].AnchorPoint = Vector2.new(0.5, 0.5)
						References["ImageLabel_6"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)
						References["ImageLabel_6"].BorderColor3 = Color3.fromRGB(0, 0, 0)
						References["ImageLabel_6"].BorderSizePixel = 0
						References["ImageLabel_6"].Position = UDim2.new(0.5, 0, 0.5, 0)
						References["ImageLabel_6"].Size = UDim2.new(0, 13, 0, 13)
						References["ImageLabel_6"].SizeConstraint = Enum.SizeConstraint.RelativeYY
						References["ImageLabel_6"].ZIndex = 2
						References["ImageLabel_6"].Parent = References["BarFrame"] -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionSlider.InputBox.BarFrame.ImageLabel
						do
							References["UICorner_15"].BottomLeftRadius = UDim.new(1, 0)
							References["UICorner_15"].BottomRightRadius = UDim.new(1, 0)
							References["UICorner_15"].CornerRadius = UDim.new(1, 0)
							References["UICorner_15"].TopLeftRadius = UDim.new(1, 0)
							References["UICorner_15"].TopRightRadius = UDim.new(1, 0)
							References["UICorner_15"].Parent = References["ImageLabel_6"] -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionSlider.InputBox.BarFrame.ImageLabel.UICorner
						end
						do
							References["UIStroke_10"].BorderStrokePosition = Enum.BorderStrokePosition.Center
							References["UIStroke_10"].Color = Color3.fromRGB(45.00000111758709, 45.00000111758709, 45.00000111758709)
							References["UIStroke_10"].Thickness = 0.75
							References["UIStroke_10"].Parent = References["ImageLabel_6"] -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionSlider.InputBox.BarFrame.ImageLabel.UIStroke
						end
					end
					do
						References["TextLabel_9"].Visible = false
						References["TextLabel_9"].FontFace = Font.new("rbxasset://fonts/families/SourceSansPro.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal)
						References["TextLabel_9"].Text = "50/100"
						References["TextLabel_9"].TextColor3 = Color3.fromRGB(106.00000128149986, 114.0000008046627, 128.0000075697899)
						References["TextLabel_9"].TextScaled = true
						References["TextLabel_9"].TextSize = 1
						References["TextLabel_9"].TextWrap = true
						References["TextLabel_9"].TextWrapped = true
						References["TextLabel_9"].TextXAlignment = Enum.TextXAlignment.Left
						References["TextLabel_9"].AnchorPoint = Vector2.new(0, 0.5)
						References["TextLabel_9"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)
						References["TextLabel_9"].BackgroundTransparency = 1
						References["TextLabel_9"].BorderColor3 = Color3.fromRGB(0, 0, 0)
						References["TextLabel_9"].BorderSizePixel = 0
						References["TextLabel_9"].Position = UDim2.new(0, 0, 0.5, 12)
						References["TextLabel_9"].Size = UDim2.new(1, -40, 0, 14)
						References["TextLabel_9"].Parent = References["BarFrame"] -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionSlider.InputBox.BarFrame.TextLabel
					end
					do
						References["BarFrame_2"].AnchorPoint = Vector2.new(0, 0.5)
						References["BarFrame_2"].BackgroundColor3 = AccentColor()
						References["BarFrame_2"].BorderColor3 = Color3.fromRGB(0, 0, 0)
						References["BarFrame_2"].BorderSizePixel = 0
						References["BarFrame_2"].LayoutOrder = 4
						References["BarFrame_2"].Position = UDim2.new(0, 0, 0.5, 0)
						References["BarFrame_2"].Size = UDim2.new(0.5, 0, 0, 4)
						References["BarFrame_2"].Name = "BarFrame" -- Frame
						References["BarFrame_2"].Parent = References["BarFrame"] -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionSlider.InputBox.BarFrame.BarFrame
						do
							References["UICorner_16"].Parent = References["BarFrame_2"] -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionSlider.InputBox.BarFrame.BarFrame.UICorner
						end
					end
				end
			end
			do
				References["TextBoxFrame_4"].AnchorPoint = Vector2.new(1, 0.5)
				References["TextBoxFrame_4"].BackgroundColor3 = ControlColor()
				Theme.Bind(References["TextBoxFrame_4"], "Control")
				References["TextBoxFrame_4"].BackgroundTransparency = 0.88
				References["TextBoxFrame_4"].BorderColor3 = Color3.fromRGB(0, 0, 0)
				References["TextBoxFrame_4"].BorderSizePixel = 0
				References["TextBoxFrame_4"].Position = UDim2.new(1, -12, 0.5, 0)
				References["TextBoxFrame_4"].Size = UDim2.new(0, 40, 0, 22)
				References["TextBoxFrame_4"].ZIndex = 3
				References["TextBoxFrame_4"].Name = "TextBoxFrame"
				References["TextBoxFrame_4"].Parent = References["ActionSlider"]
				do
					References["UICorner_30"].CornerRadius = UDim.new(0, 4)
					References["UICorner_30"].Parent = References["TextBoxFrame_4"]
				end
				do
					local ValueStroke = Instance.new("UIStroke")
					ValueStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
					ValueStroke.Color = Theme.GetPalette().SectionStroke
					Theme.BindStroke(ValueStroke)
					ValueStroke.Thickness = 1
					ValueStroke.Transparency = 0.72
					ValueStroke.Parent = References["TextBoxFrame_4"]
				end
				do
					References["TextBox_4"].ClearTextOnFocus = false
					References["TextBox_4"].FontFace = Font.new("rbxasset://fonts/families/SourceSansPro.json", Enum.FontWeight.SemiBold, Enum.FontStyle.Normal)
					References["TextBox_4"].FontSize = Enum.FontSize.Size14
					References["TextBox_4"].PlaceholderColor3 = Theme.GetPalette().Muted
					References["TextBox_4"].PlaceholderText = ""
					References["TextBox_4"].Text = ""
					References["TextBox_4"].TextColor3 = Theme.GetPalette().Muted
					References["TextBox_4"].TextScaled = false
					References["TextBox_4"].TextSize = ValueChipTextSize
					References["TextBox_4"].TextWrapped = false
					References["TextBox_4"].TextXAlignment = Enum.TextXAlignment.Center
					References["TextBox_4"].AnchorPoint = Vector2.new(0.5, 0.5)
					References["TextBox_4"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)
					References["TextBox_4"].BackgroundTransparency = 1
					References["TextBox_4"].BorderColor3 = Color3.fromRGB(0, 0, 0)
					References["TextBox_4"].BorderSizePixel = 0
					References["TextBox_4"].Position = UDim2.new(0.5, 0, 0.5, 0)
					References["TextBox_4"].Size = UDim2.new(1, -6, 0, 16)
					References["TextBox_4"].Parent = References["TextBoxFrame_4"]

					Theme.Listen(function()
						local Muted = Theme.GetPalette().Muted

						References["TextBox_4"].PlaceholderColor3 = Muted

						if References["TextBox_4"]:IsFocused() then
							return
						end

						References["TextBox_4"].TextColor3 = Muted
					end)
				end
			end
		end
	
		local ValueMarginRight = 12
		local ValueTrackGap = 8
		local ValueChipMinWidth = 36
		local ValueChipMinTrack = 72

		local MeasureValueChipWidth = function(displayText)
			if displayText == "" then
				return ValueChipMinWidth
			end

			local Ok, Bounds = pcall(function()
				local Params = Instance.new("GetTextBoundsParams")
				Params.Text = displayText
				Params.Font = ValueChipFont
				Params.Size = ValueChipTextSize
				Params.Width = 10000

				return TextService:GetTextBoundsAsync(Params)
			end)

			if Ok and Bounds then
				return math.max(ValueChipMinWidth, math.ceil(Bounds.X) + 12)
			end

			return math.max(ValueChipMinWidth, #displayText * 7 + 14)
		end

		local UpdateValueChipLayout = function(displayText)
			local ValueFrame = References["TextBoxFrame_4"]
			local Host = References["ActionSlider"]
			local HostWidth = LayoutOffset(Host, Host.AbsoluteSize.X)

			if HostWidth < 1 then
				HostWidth = 320
			end

			local MaxChip = math.max(ValueChipMinWidth, HostWidth - ValueMarginRight - ValueTrackGap - ValueChipMinTrack)
			local ValueWidth = math.min(MeasureValueChipWidth(displayText), MaxChip)
			local Track = References["InputBox_6"]
			local TrackWidth = LayoutOffset(Track, Track.AbsoluteSize.X)

			if TrackWidth < ValueChipMinTrack then
				TrackWidth = ValueChipMinTrack
			end

			ValueFrame.Size = UDim2.new(0, ValueWidth, 0, 22)
			Track.Position = UDim2.new(1, -(ValueMarginRight + ValueWidth + ValueTrackGap), 0.5, 0)

			References["TextLabel_8"].Size = ActionRowTitleSize(
				ValueMarginRight + ValueWidth + ValueTrackGap + TrackWidth
			)
		end

		Object.UpdateState = function(self)
			local Track = References["InputBox_6"]
			local TrackBar = References["BarFrame_2"]
			local Knob = References["ImageLabel_6"]
			local TextBox = References["TextBox_4"]
			local Range = config.Max - config.Min
			local Value = config.Value

			if config.X then
				local TrackWidth = Track.AbsoluteSize.X

				if TrackWidth < 1 then
					TrackWidth = 1
				end

				local Alpha = math.clamp((config.X - Track.AbsolutePosition.X) / TrackWidth, 0, 1)

				Value = config.Min + (Alpha * Range)
			end

			if config.Increment > 0 then
				Value = config.Min + math.round((Value - config.Min) / config.Increment) * config.Increment
			end

			Value = math.clamp(Value, config.Min, config.Max)

			local Alpha = 0

			if Range ~= 0 then
				Alpha = (Value - config.Min) / Range
			end

			Knob.Position = UDim2.new(Alpha, 0, 0.5, 0)
			TrackBar.Size = UDim2.new(Alpha, 0, 0, 4)

			local DisplayText = FormatValue(Value)

			if not TextBox:IsFocused() then
				TextBox.Text = DisplayText
			end

			UpdateValueChipLayout(TextBox:IsFocused() and TextBox.Text or DisplayText)

			config.Value = Value
		end

		Object.Signals[#Object.Signals + 1] = References["TextBox_4"].Focused:Connect(function()
			References["TextBox_4"].TextColor3 = Color3.fromRGB(255, 255, 255)
		end)

		Object.CleanUp = function(self)
			self:RemoveAction(References[1])
		end
	
		Object:UpdateState()
	
		for _, signal in {DragEvent(References["InputBox_6"], function(isDragging, x, y)
			if config.Locked then
				return
			end

			if References["TextBox_4"]:IsFocused() then
				IgnoreFocusLost = true
				References["TextBox_4"]:ReleaseFocus()
				IgnoreFocusLost = false
			end

			config.X = x

			Object:UpdateState()

			if not isDragging then
				config.X = nil
				Remember(ControlId(config), config.Value)
			end

			if config.Callback then
				task.spawn(config.Callback, isDragging, config.Value)
			end
		end)} do
			Object.Signals[#Object.Signals + 1] = signal
		end

		Object.Signals[#Object.Signals + 1] = References["TextBox_4"]:GetPropertyChangedSignal("Text"):Connect(function()
			if not References["TextBox_4"]:IsFocused() then
				return
			end

			local Content = References["TextBox_4"].Text
			local Sanitized = SanitizeNumberInput(Content, IntegerOnly)

			if Sanitized == Content then
				return
			end

			local Cursor = References["TextBox_4"].CursorPosition

			References["TextBox_4"].Text = Sanitized

			if Cursor > -1 then
				References["TextBox_4"].CursorPosition = math.clamp(Cursor - (#Content - #Sanitized), 0, #Sanitized + 1)
			end

			UpdateValueChipLayout(Sanitized)
		end)

		Object.Signals[#Object.Signals + 1] = References["TextBox_4"].FocusLost:Connect(function()
			if IgnoreFocusLost then
				return
			end

			References["TextBox_4"].TextColor3 = Theme.GetPalette().Muted

			if config.Locked then
				References["TextBox_4"].Text = FormatValue(config.Value)
				return
			end

			local Number = tonumber((References["TextBox_4"].Text:gsub(",", "")))

			if not Number then
				References["TextBox_4"].Text = FormatValue(config.Value)
				return
			end

			config.X = nil
			config.Value = Number

			Object:UpdateState()
			Remember(ControlId(config), config.Value)

			if config.Callback then
				task.spawn(config.Callback, false, config.Value)
			end
		end)

		Object.Signals[#Object.Signals + 1] = References["ActionSlider"]:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
			local TextBox = References["TextBox_4"]
			local DisplayText = TextBox:IsFocused() and TextBox.Text or FormatValue(config.Value)

			UpdateValueChipLayout(DisplayText)
		end)

		AttachActionLock(Object, config, References["TextLabel_8"], function()
			return { References["InputBox_6"], References["TextBox_4"] }
		end)

		Object.SetText = function(_, text)
			config.Text = text
			References["TextLabel_8"].Text = text
		end

		Object.Get = function()
			return config.Value
		end

		Object.SetValue = function(_, value, fireCallback)
			config.X = nil
			config.Value = value
			Object:UpdateState()
			Remember(ControlId(config), config.Value)

			if fireCallback ~= false and config.Callback then
				task.spawn(config.Callback, false, config.Value)
			end
		end
	
		BindOwnHoverDescription(self, References[1], config)
		self:AddAction(References[1])
	
		return Object
	end
	
	Library.CreateInput = function(self, config)
		config = config or {}

		if config.Value == nil then
			local Saved = Recall(ControlId(config))

			if type(Saved) == "string" then
				config.Value = Saved
			else
				config.Value = config.Default
			end
		end
		
		local Object = setmetatable({config = config}, self)
		Object.__index = Object
	
		table.insert(self.Actions, Object)
	
		local Parent = self.References["Actions"]
		local References = GetReferenceFactory(self.References)
	
		Object.ParentObject = self
		Object.References = References
		Object.Signals = {}
		Object.Threads = {}
		Object.Offset = 40
	
		do
			References["ActionInput"].Visible = self.ParentObject.config.IsSelected
			References["ActionInput"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)
			References["ActionInput"].BackgroundTransparency = 1
			References["ActionInput"].BorderColor3 = Color3.fromRGB(0, 0, 0)
			References["ActionInput"].BorderSizePixel = 0
			References["ActionInput"].LayoutOrder = ResolveActionsLayoutOrder(Object, config, Parent)
			References["ActionInput"].ClipsDescendants = true
			References["ActionInput"].Size = UDim2.new(1, 0, 0, 40)
			References["ActionInput"].ZIndex = 2
			References["ActionInput"].Name = "ActionInput" -- Frame
			References["ActionInput"].Parent = Parent -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionInput
			do
				ApplyActionRowTitleLabel(
					References["TextLabel_7"],
					config.Text or "Input",
					ActionRowTitleRightInset + ActionRowFieldControlWidth
				)
				References["TextLabel_7"].TextXAlignment = Enum.TextXAlignment.Left
				References["TextLabel_7"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)
				References["TextLabel_7"].BackgroundTransparency = 1
				References["TextLabel_7"].BorderColor3 = Color3.fromRGB(0, 0, 0)
				References["TextLabel_7"].BorderSizePixel = 0
				References["TextLabel_7"].Parent = References["ActionInput"] -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionInput.TextLabel
			end
			do
				References["InputBox_5"].Active = true
				References["InputBox_5"].ImageContent = Content.fromUri("rbxasset://textures/ui/GuiImagePlaceholder.png")
				References["InputBox_5"].ImageTransparency = 1
				References["InputBox_5"].AnchorPoint = Vector2.new(1, 0.5)
				References["InputBox_5"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)
				References["InputBox_5"].BackgroundTransparency = 1
				References["InputBox_5"].BorderColor3 = Color3.fromRGB(0, 0, 0)
				References["InputBox_5"].BorderSizePixel = 0
				References["InputBox_5"].Position = UDim2.new(1, -ActionRowTitleRightInset, 0.5, 0)
				References["InputBox_5"].Size = UDim2.new(0, ActionRowFieldControlWidth, 1, 0)
				References["InputBox_5"].Name = "InputBox" -- ImageButton
				References["InputBox_5"].Parent = References["ActionInput"] -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionInput.InputBox
				do
					References["TextBoxFrame_3"].AnchorPoint = Vector2.new(1, 0.5)
					References["TextBoxFrame_3"].BackgroundColor3 = ControlColor()
					Theme.Bind(References["TextBoxFrame_3"], "Control")
					References["TextBoxFrame_3"].BackgroundTransparency = 0.6000000238418579
					References["TextBoxFrame_3"].BorderColor3 = Color3.fromRGB(0, 0, 0)
					References["TextBoxFrame_3"].BorderSizePixel = 0
					References["TextBoxFrame_3"].LayoutOrder = 4
					References["TextBoxFrame_3"].Position = UDim2.new(1, 0, 0.5, 0)
					References["TextBoxFrame_3"].Size = UDim2.new(1, 0, 1, -8)
					References["TextBoxFrame_3"].Name = "TextBoxFrame" -- Frame
					References["TextBoxFrame_3"].Parent = References["InputBox_5"] -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionInput.InputBox.TextBoxFrame
					do
						References["UICorner_13"].Parent = References["TextBoxFrame_3"] -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionInput.InputBox.TextBoxFrame.UICorner
					end
					do
						References["ImageLabel_5"].ImageContent = Content.fromUri("rbxassetid://75115213722716")
						References["ImageLabel_5"].AnchorPoint = Vector2.new(1, 0.5)
						References["ImageLabel_5"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)
						References["ImageLabel_5"].BackgroundTransparency = 1
						References["ImageLabel_5"].BorderColor3 = Color3.fromRGB(0, 0, 0)
						References["ImageLabel_5"].BorderSizePixel = 0
						References["ImageLabel_5"].Position = UDim2.new(1, -12, 0.5, 0)
						References["ImageLabel_5"].Size = UDim2.new(0.5, 0, 0.5, 0)
						References["ImageLabel_5"].SizeConstraint = Enum.SizeConstraint.RelativeYY
						References["ImageLabel_5"].Parent = References["TextBoxFrame_3"] -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionInput.InputBox.TextBoxFrame.ImageLabel
					end
					do
						References["TextBox_3"].MultiLine = false
						References["TextBox_3"].ClearTextOnFocus = false
						References["TextBox_3"].FontFace = Font.new("rbxasset://fonts/families/SourceSansPro.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal)
						References["TextBox_3"].FontSize = Enum.FontSize.Size14
						References["TextBox_3"].PlaceholderColor3 = Color3.fromRGB(106.00000128149986, 114.0000008046627, 128.0000075697899)
						References["TextBox_3"].PlaceholderText = config.PlaceholderText or "Input..."
						References["TextBox_3"].TextColor3 = Color3.fromRGB(255, 255, 255)
						References["TextBox_3"].TextScaled = false
						References["TextBox_3"].Text = config.Value or ""
						References["TextBox_3"].TextSize = 14
						References["TextBox_3"].TextWrap = false
						References["TextBox_3"].TextWrapped = false
						References["TextBox_3"].TextTruncate = Enum.TextTruncate.AtEnd
						References["TextBox_3"].TextYAlignment = Enum.TextYAlignment.Center
						References["TextBox_3"].TextXAlignment = Enum.TextXAlignment.Left
						References["TextBox_3"].AnchorPoint = Vector2.new(0, 0.5)
						References["TextBox_3"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)
						References["TextBox_3"].BackgroundTransparency = 1
						References["TextBox_3"].BorderColor3 = Color3.fromRGB(0, 0, 0)
						References["TextBox_3"].BorderSizePixel = 0
						References["TextBox_3"].Position = UDim2.new(0, 8, 0.5, 0)
						References["TextBox_3"].Size = UDim2.new(1, -40, 0, 16)
						References["TextBox_3"].Parent = References["TextBoxFrame_3"] -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionInput.InputBox.TextBoxFrame.TextBox
					end
				end
			end
		end
	
		local ProcessTextbox = function(enterPressed)
			if config.NumberOnly then
				local Content = References["TextBox_3"].ContentText
				local Sanitized = SanitizeNumberInput(Content, config.IntegerOnly)
	
				if Sanitized ~= Content then
					local Cursor = References["TextBox_3"].CursorPosition
	
					References["TextBox_3"].Text = Sanitized
	
					if Cursor > -1 then
						References["TextBox_3"].CursorPosition = math.clamp(Cursor - (#Content - #Sanitized), 0, #Sanitized + 1)
					end
				end
			end
	
			config.Value = References["TextBox_3"].ContentText
	
			local Result, CursorOffset = sandboxcall(config.Callback, config.Value, enterPressed)
	
			if typeof(Result) == "string" then
				config.Value = Result
	
				References["TextBox_3"].Text = Result
	
				if References["TextBox_3"].CursorPosition > -1 then
					References["TextBox_3"].CursorPosition = References["TextBox_3"].CursorPosition + (CursorOffset or 0)
				end
			end
		end
	
		Object.UpdateInput = function(self, value)
			References["TextBox_3"].Text = value
	
			ProcessTextbox(false)
		end
	
		Object.CleanUp = function(self)
			self:RemoveAction(References[1])
		end
	
		Object.Signals[#Object.Signals + 1] = References["TextBox_3"]:GetPropertyChangedSignal("ContentText"):Connect(function()
			if config.Value == References["TextBox_3"].ContentText then
				return
			end
	
			if References["TextBox_3"]:IsFocused() then
				ProcessTextbox(false)
			end
		end)
	
		Object.Signals[#Object.Signals + 1] = References["TextBox_3"].FocusLost:Connect(function(enterPressed, inputObject)
			ProcessTextbox(enterPressed)
			Remember(ControlId(config), config.Value)
		end)

		Object.Get = function()
			return config.Value
		end

		Object.SetValue = function(_, value, fireCallback)
			local Text = value

			if type(Text) == "number" then
				Text = tostring(Text)
			elseif type(Text) ~= "string" then
				Text = ""
			end

			config.Value = Text
			References["TextBox_3"].Text = Text
			Remember(ControlId(config), Text)

			if fireCallback == false or not config.Callback then
				return
			end

			task.spawn(config.Callback, Text, false)
		end
	
		AttachActionLock(Object, config, References["TextLabel_7"], function()
			return { References["TextBox_3"], References["InputBox_5"] }
		end)

		Object.SetText = function(_, text)
			config.Text = text
			References["TextLabel_7"].Text = text
		end
	
		BindOwnHoverDescription(self, References[1], config)
		self:AddAction(References[1])
	
		return Object
	end

	Library.CreateReadout = function(self, config)
		config = config or {}

		local Text = config.Value

		if type(Text) == "number" then
			Text = tostring(Text)
		elseif type(Text) ~= "string" then
			Text = ""
		end

		config.Value = Text

		local Object = setmetatable({ config = config }, self)
		Object.__index = Object

		table.insert(self.Actions, Object)

		local Parent = self.References["Actions"]
		local PadX = 12
		local PadY = 11
		local Gap = 16
		local Line = 18

		local Row = Instance.new("Frame")
		Row.Name = "ActionReadout"
		Row.Visible = self.ParentObject.config.IsSelected
		Row.BackgroundTransparency = 1
		Row.BorderSizePixel = 0
		Row.Active = false
		Row.LayoutOrder = ResolveActionsLayoutOrder(Object, config, Parent)
		Row.Size = UDim2.new(1, 0, 0, PadY + Line + PadY)
		Row.Parent = Parent

		local Title = Instance.new("TextLabel")
		Title.Name = "Title"
		Title.FontFace = ActionRowTitleFont
		Title.Text = config.Text or "Status"
		Title.RichText = true
		Title.TextColor3 = Color3.fromRGB(255, 255, 255)
		Title.TextSize = ActionRowTitleTextSize
		Title.TextScaled = false
		Title.TextWrapped = false
		Title.TextXAlignment = Enum.TextXAlignment.Left
		Title.TextYAlignment = Enum.TextYAlignment.Top
		Title.BackgroundTransparency = 1
		Title.BorderSizePixel = 0
		Title.Active = false
		Title.Position = UDim2.fromOffset(PadX, PadY)
		Title.Size = UDim2.fromOffset(72, Line)
		Title.Parent = Row

		local Body = Instance.new("TextLabel")
		Body.Name = "Body"
		Body.FontFace = BodyFace
		Body.Text = Text
		Body.RichText = true
		Body.TextColor3 = Color3.fromRGB(255, 255, 255)
		Body.TextSize = 14
		Body.TextScaled = false
		Body.TextWrapped = true
		Body.TextTruncate = Enum.TextTruncate.None
		Body.TextXAlignment = Enum.TextXAlignment.Left
		Body.TextYAlignment = Enum.TextYAlignment.Top
		Body.BackgroundTransparency = 1
		Body.BorderSizePixel = 0
		Body.Active = false
		Body.Position = UDim2.fromOffset(PadX + 72 + Gap, PadY)
		Body.Size = UDim2.new(1, -(PadX + 72 + Gap + PadX), 0, Line)
		Body.Parent = Row

		Object.ParentObject = self
		Object.References = { Row, Title, Body }
		Object.Signals = {}
		Object.Threads = {}
		Object.Offset = PadY + Line + PadY

		local LabelObject = self
		local Syncing = false

		local SyncReadout = function()
			if Syncing then
				return
			end

			Syncing = true

			local TitleWidth = Title.TextBounds.X

			if TitleWidth < 8 then
				TitleWidth = 8
			end

			local BodyLeft = PadX + TitleWidth + Gap

			Title.Position = UDim2.fromOffset(PadX, PadY)
			Title.Size = UDim2.fromOffset(TitleWidth, Line)
			Body.Position = UDim2.fromOffset(BodyLeft, PadY)
			Body.Size = UDim2.new(1, -(BodyLeft + PadX), 0, Line)

			local TextHeight = Body.TextBounds.Y

			if TextHeight < Line then
				TextHeight = Line
			end

			Body.Size = UDim2.new(1, -(BodyLeft + PadX), 0, TextHeight)

			local Height = PadY + TextHeight + PadY
			local Grew = Row.Size.Y.Offset ~= Height

			Row.Size = UDim2.new(1, 0, 0, Height)
			Object.Offset = Height
			Syncing = false

			if Grew and LabelObject.UpdateState then
				LabelObject:UpdateState()
			end
		end

		Object.UpdateInput = function(_, value)
			local Next = value

			if type(Next) == "number" then
				Next = tostring(Next)
			elseif type(Next) ~= "string" then
				Next = ""
			end

			if config.Value == Next then
				return
			end

			config.Value = Next
			Body.Text = Next
		end

		Object.SetText = function(_, text)
			config.Text = text
			Title.Text = text
		end

		Object.Get = function()
			return config.Value
		end

		Object.CleanUp = function()
			Object:RemoveAction(Row)
		end

		Object.Signals[#Object.Signals + 1] = Title:GetPropertyChangedSignal("TextBounds"):Connect(SyncReadout)
		Object.Signals[#Object.Signals + 1] = Body:GetPropertyChangedSignal("TextBounds"):Connect(SyncReadout)

		BindOwnHoverDescription(self, Row, config)
		self:AddAction(Row)
		task.defer(SyncReadout)

		return Object
	end

	Library.CreateColorPicker = function(self, config)
		config = config or {}

		if config.Value == nil then
			local Saved = Recall(ControlId(config))

			if type(Saved) == "table" and type(Saved.R) == "number" and type(Saved.G) == "number" and type(Saved.B) == "number" then
				config.Value = Color3.fromRGB(Saved.R, Saved.G, Saved.B)
			else
				config.Value = config.Default
			end
		end

		config.Value = ColorRgb.UnpackRgb(config.Value, ColorRgb.UnpackRgb(config.Default))

		local Object = setmetatable({ config = config }, self)
		Object.__index = Object

		table.insert(self.Actions, Object)

		local Parent = self.References["Actions"]
		local References = GetReferenceFactory(self.References)

		Object.ParentObject = self
		Object.References = References
		Object.Signals = {}
		Object.Threads = {}
		Object.Offset = 40
		Object._PickerH = 0
		Object._PickerS = 1
		Object._PickerV = 1
		Object._PopoverOpen = false
		Object.PopoverAnchor = nil

		local Window = GetWindowFromNode(self)
		local SwatchWidth = 28
		local HexFieldWidth = ActionRowFieldControlWidth - SwatchWidth - 6

		do
			References["ActionColorPicker"].Visible = self.ParentObject.config.IsSelected
			References["ActionColorPicker"].BackgroundTransparency = 1
			References["ActionColorPicker"].BorderSizePixel = 0
			References["ActionColorPicker"].LayoutOrder = ResolveActionsLayoutOrder(Object, config, Parent)
			References["ActionColorPicker"].ClipsDescendants = true
			References["ActionColorPicker"].Size = UDim2.new(1, 0, 0, 40)
			References["ActionColorPicker"].ZIndex = 2
			References["ActionColorPicker"].Name = "ActionColorPicker"
			References["ActionColorPicker"].Parent = Parent

			ApplyActionRowTitleLabel(
				References["TextLabel_20"],
				config.Text or "Color",
				ActionRowTitleRightInset + ActionRowFieldControlWidth
			)
			References["TextLabel_20"].TextXAlignment = Enum.TextXAlignment.Left
			References["TextLabel_20"].BackgroundTransparency = 1
			References["TextLabel_20"].BorderSizePixel = 0
			References["TextLabel_20"].Parent = References["ActionColorPicker"]

			References["InputBox_20"].Active = true
			References["InputBox_20"].ImageTransparency = 1
			References["InputBox_20"].AnchorPoint = Vector2.new(1, 0.5)
			References["InputBox_20"].BackgroundTransparency = 1
			References["InputBox_20"].BorderSizePixel = 0
			References["InputBox_20"].Position = UDim2.new(1, -ActionRowTitleRightInset, 0.5, 0)
			References["InputBox_20"].Size = UDim2.new(0, ActionRowFieldControlWidth, 1, 0)
			References["InputBox_20"].Parent = References["ActionColorPicker"]

			References["ColorSwatchButton"].AutoButtonColor = false
			References["ColorSwatchButton"].AnchorPoint = Vector2.new(1, 0.5)
			References["ColorSwatchButton"].Position = UDim2.new(1, -HexFieldWidth - 8, 0.5, 0)
			References["ColorSwatchButton"].Size = UDim2.fromOffset(SwatchWidth, 22)
			References["ColorSwatchButton"].BorderSizePixel = 0
			References["ColorSwatchButton"].BackgroundColor3 = config.Value
			References["ColorSwatchButton"].Parent = References["InputBox_20"]

			References["UICorner_31"].CornerRadius = UDim.new(0, 4)
			References["UICorner_31"].Parent = References["ColorSwatchButton"]

			References["UIStroke_20"].Color = Color3.fromRGB(45, 45, 45)
			References["UIStroke_20"].Thickness = 0.75
			References["UIStroke_20"].Parent = References["ColorSwatchButton"]

			Object.PopoverAnchor = References["ColorSwatchButton"]

			References["TextBoxFrame_20"].AnchorPoint = Vector2.new(1, 0.5)
			References["TextBoxFrame_20"].BackgroundColor3 = ColorPickerFieldFill
			References["TextBoxFrame_20"].BackgroundTransparency = 0.88
			References["TextBoxFrame_20"].BorderSizePixel = 0
			References["TextBoxFrame_20"].Position = UDim2.new(1, 0, 0.5, 0)
			References["TextBoxFrame_20"].Size = UDim2.fromOffset(HexFieldWidth, 22)
			References["TextBoxFrame_20"].Parent = References["InputBox_20"]

			References["UICorner_32"].CornerRadius = UDim.new(0, 4)
			References["UICorner_32"].Parent = References["TextBoxFrame_20"]

			References["UIStroke_21"].Color = Color3.fromRGB(45, 45, 45)
			References["UIStroke_21"].Thickness = 0.75
			References["UIStroke_21"].Parent = References["TextBoxFrame_20"]

			References["TextBox_20"].ClearTextOnFocus = false
			References["TextBox_20"].FontFace = Font.new("rbxasset://fonts/families/SourceSansPro.json", Enum.FontWeight.SemiBold, Enum.FontStyle.Normal)
			References["TextBox_20"].PlaceholderColor3 = ColorPickerMuted
			References["TextBox_20"].TextColor3 = Color3.fromRGB(255, 255, 255)
			References["TextBox_20"].TextSize = 13
			References["TextBox_20"].BackgroundTransparency = 1
			References["TextBox_20"].BorderSizePixel = 0
			References["TextBox_20"].Size = UDim2.new(1, -8, 1, 0)
			References["TextBox_20"].Position = UDim2.fromOffset(4, 0)
			References["TextBox_20"].Text = ColorRgb.FormatHex(config.Value)
			References["TextBox_20"].Parent = References["TextBoxFrame_20"]
		end

		Object._SyncHsvFromColor = function(self)
			local H, S, V = config.Value:ToHSV()

			self._PickerH = H
			self._PickerS = S
			self._PickerV = V
		end

		Object._ApplyPopoverVisuals = function(self)
			if not Window or not Window.ColorPickerPopover then
				return
			end

			local Host = Window.ColorPickerPopover

			Host.Syncing = true
			Host.SvBase.BackgroundColor3 = Color3.fromHSV(self._PickerH, 1, 1)
			Host.Reticle.Position = UDim2.fromScale(self._PickerS, 1 - self._PickerV)
			Host.HueCursor.Position = UDim2.new(0.5, 0, self._PickerH, 0)

			local Packed = ColorRgb.PackRgb(config.Value)

			Host.ChannelBoxes[1].Text = tostring(Packed.R)
			Host.ChannelBoxes[2].Text = tostring(Packed.G)
			Host.ChannelBoxes[3].Text = tostring(Packed.B)
			Host.Preview.BackgroundColor3 = config.Value
			Host.Syncing = false
		end

		Object._SetHsv = function(self, hue, saturation, value, fireCallback)
			self._PickerH = hue
			self._PickerS = saturation
			self._PickerV = value

			config.Value = Color3.fromHSV(hue, saturation, value)

			References["ColorSwatchButton"].BackgroundColor3 = config.Value
			References["TextBox_20"].Text = ColorRgb.FormatHex(config.Value)
			self:_ApplyPopoverVisuals()

			if fireCallback then
				self:_CommitColorPicker(true)
			end
		end

		Object._CommitColorPicker = function(self, fireCallback)
			Remember(ControlId(config), ColorRgb.PackRgb(config.Value))

			if fireCallback and config.Callback then
				task.spawn(config.Callback, config.Value, true)
			end
		end

		Object.UpdateState = function(self)
			References["ColorSwatchButton"].BackgroundColor3 = config.Value
			References["TextBox_20"].Text = ColorRgb.FormatHex(config.Value)
			self:_SyncHsvFromColor()

			if self._PopoverOpen then
				self:_ApplyPopoverVisuals()
			end
		end

		Object.ClosePopover = function(self)
			if not Window or not Window.ColorPickerPopover then
				self._PopoverOpen = false
				return
			end

			local Host = Window.ColorPickerPopover

			if Host.Owner ~= self then
				self._PopoverOpen = false
				return
			end

			Host.DragMode = nil
			Host.Owner = nil
			Host.Root.Visible = false
			Host.Root.Active = true
			if Host.Veil then
				Host.Veil.Active = true
			end
			self._PopoverOpen = false

			if Window.SetColorPickerOverlayVisible then
				Window:SetColorPickerOverlayVisible(false)
			end
		end

		Object.OpenPopover = function(self)
			if config.Locked or not Window or not Window.ColorPickerPopover then
				return
			end

			local Host = Window.ColorPickerPopover

			if Host.Owner and Host.Owner ~= self then
				Host.Owner:ClosePopover(false)
			end

			self:_SyncHsvFromColor()
			Host.Owner = self
			self._PopoverOpen = true

			if Window.SetColorPickerOverlayVisible then
				Window:SetColorPickerOverlayVisible(true)
			end

			Host.Root.Visible = true
			self:_ApplyPopoverVisuals()

			if Window.ColorPickerRefreshPosition then
				Window:ColorPickerRefreshPosition()
			end
		end

		Object.Get = function()
			return config.Value
		end

		Object.SetValue = function(self, color, fireCallback)
			config.Value = ColorRgb.UnpackRgb(color, config.Value)
			self:UpdateState()
			Remember(ControlId(config), ColorRgb.PackRgb(config.Value))

			if fireCallback ~= false and config.Callback then
				task.spawn(config.Callback, config.Value, fireCallback == true)
			end
		end

		Object.SetText = function(_, text)
			config.Text = text
			References["TextLabel_20"].Text = text
		end

		Object.CleanUp = function(self)
			self:ClosePopover(false)
			self:RemoveAction(References[1])
		end

		Object.Signals[#Object.Signals + 1] = References["ColorSwatchButton"].MouseButton1Click:Connect(function()
			if config.Locked then
				return
			end

			if Object._PopoverOpen then
				Object:ClosePopover(false)
			else
				Object:OpenPopover()
			end
		end)

		Object.Signals[#Object.Signals + 1] = References["TextBox_20"].FocusLost:Connect(function()
			if config.Locked then
				return
			end

			local Parsed = ColorRgb.ParseHex(References["TextBox_20"].Text)

			if not Parsed then
				References["TextBox_20"].Text = ColorRgb.FormatHex(config.Value)
				return
			end

			Object:SetValue(Parsed, true)
		end)

		AttachActionLock(Object, config, References["TextLabel_20"], function()
			return { References["ColorSwatchButton"], References["TextBox_20"], References["InputBox_20"] }
		end)

		local BaseUpdateLockState = Object.UpdateLockState

		Object.UpdateLockState = function(self)
			BaseUpdateLockState(self)

			if config.Locked then
				self:ClosePopover(false)
			end
		end

		Object:_SyncHsvFromColor()
		Object:UpdateState()

		BindOwnHoverDescription(self, References[1], config)
		self:AddAction(References[1])

		return Object
	end
	
	Library.CreateDropdown = function(self, config)
		config = config or {}

		if config.Options == nil then
			config.Options = config.Default
		end

		ApplySavedChoice(config)
	
		local Object = setmetatable({config = config}, self)
		Object.__index = Object
	
		table.insert(self.Actions, Object)
	
		local Parent = self.References["Actions"]
		local References = GetReferenceFactory(self.References)
	
		Object.ParentObject = self
		Object.References = References
		Object.Signals = {}
		Object.Threads = {}
		Object.DropdownOptions = {}
		Object.OptionsLookUp = {}
		Object.ConfigOptions = {}
		Object.SortedOptions = {}
		Object.OptionSuffixes = {}

		if type(config.Suffixes) == "table" then
			for Option, Suffix in config.Suffixes do
				if type(Option) == "string" and type(Suffix) == "string" and Suffix ~= "" then
					Object.OptionSuffixes[Option] = Suffix
				end
			end
		end

		Object.OptionsEnabled = 0
		Object.SearchFilteredInstances = {}
		Object.SearchVisibleInstances = {}
		Object.OptionBuildToken = 0
		Object.OptionBuildRunning = false
		Object.SaveReady = false

		local DropdownOptionsPerFrame = 5
	
		local DefaultDropdownPanelHeight = 136
		local DropdownPanelPadding = 16
		local DropdownOptionHeight = 30
		local DropdownSelectAllHeight = DropdownOptionHeight - 8
		local DropdownPanelHeight = config.MaxDropdownHeight or DefaultDropdownPanelHeight
		local LabelObject = self
		local DropdownHeaderOrder = ResolveActionsLayoutOrder(Object, config, Parent)
		local DropdownPanelOrder = config.LayoutOrder and (config.LayoutOrder + 1) or ResolveActionsLayoutOrder(Object, config, Parent)
	
		Object.Offset = 40 + DropdownPanelHeight
	
		do
			References["ActionDropdown"].Visible = self.ParentObject.config.IsSelected
			References["ActionDropdown"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)
			References["ActionDropdown"].BackgroundTransparency = 1
			References["ActionDropdown"].BorderColor3 = Color3.fromRGB(0, 0, 0)
			References["ActionDropdown"].BorderSizePixel = 0
			References["ActionDropdown"].LayoutOrder = DropdownHeaderOrder
			References["ActionDropdown"].ClipsDescendants = true
			References["ActionDropdown"].Size = UDim2.new(1, 0, 0, 40)
			References["ActionDropdown"].ZIndex = 2
			References["ActionDropdown"].Name = "ActionDropdown" -- Frame
			References["ActionDropdown"].Parent = Parent -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionDropdown
	
			References["ActionDropdown2"].Visible = self.ParentObject.config.IsSelected
			References["ActionDropdown2"].BackgroundColor3 = Theme.GetPalette().Section
			Theme.Listen(function()
				References["ActionDropdown2"].BackgroundColor3 = Theme.GetPalette().Section
			end)
			References["ActionDropdown2"].BackgroundTransparency = 0.6000000238418579
			References["ActionDropdown2"].BorderColor3 = Color3.fromRGB(0, 0, 0)
			References["ActionDropdown2"].BorderSizePixel = 0
			References["ActionDropdown2"].LayoutOrder = DropdownPanelOrder
			References["ActionDropdown2"].Size = UDim2.new(1, -24, 0, DropdownPanelHeight)
			References["ActionDropdown2"].ZIndex = 2
			References["ActionDropdown2"].Name = "ActionDropdown2" -- Frame
			References["ActionDropdown2"].Parent = Parent -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionDropdown2
			do
				ApplyActionRowTitleLabel(
					References["TextLabel_6"],
					config.Text or "Dropdown",
					ActionRowTitleRightInset + ActionRowFieldControlWidth
				)
				References["TextLabel_6"].TextXAlignment = Enum.TextXAlignment.Left
				References["TextLabel_6"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)
				References["TextLabel_6"].BackgroundTransparency = 1
				References["TextLabel_6"].BorderColor3 = Color3.fromRGB(0, 0, 0)
				References["TextLabel_6"].BorderSizePixel = 0
				References["TextLabel_6"].Parent = References["ActionDropdown"] -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionDropdown.TextLabel
			end
			do
				References["InputBox_4"].Active = true
				References["InputBox_4"].ImageContent = Content.fromUri("rbxasset://textures/ui/GuiImagePlaceholder.png")
				References["InputBox_4"].ImageTransparency = 1
				References["InputBox_4"].AnchorPoint = Vector2.new(1, 0.5)
				References["InputBox_4"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)
				References["InputBox_4"].BackgroundTransparency = 1
				References["InputBox_4"].BorderColor3 = Color3.fromRGB(0, 0, 0)
				References["InputBox_4"].BorderSizePixel = 0
				References["InputBox_4"].Position = UDim2.new(1, -ActionRowTitleRightInset, 0.5, 0)
				References["InputBox_4"].Size = UDim2.new(0, ActionRowFieldControlWidth, 1, 0)
				References["InputBox_4"].Name = "InputBox" -- ImageButton
				References["InputBox_4"].Parent = References["ActionDropdown"] -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionDropdown.InputBox
				do
					References["InputBox_3"].Active = true
					References["InputBox_3"].ImageContent = Content.fromUri("rbxasset://textures/ui/GuiImagePlaceholder.png")
					References["InputBox_3"].ImageTransparency = 1
					References["InputBox_3"].AnchorPoint = Vector2.new(0, 0.5)
					References["InputBox_3"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)
					References["InputBox_3"].BackgroundTransparency = 1
					References["InputBox_3"].BorderColor3 = Color3.fromRGB(0, 0, 0)
					References["InputBox_3"].BorderSizePixel = 0
					References["InputBox_3"].Position = UDim2.new(0, 8, 0.5, 0)
					References["InputBox_3"].Size = UDim2.fromOffset(30, 16)
					References["InputBox_3"].ZIndex = 2
					References["InputBox_3"].Name = "InputBox" -- ImageButton
					References["InputBox_3"].Parent = References["InputBox_4"] -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionToggle.InputBox
					do
						References["Frame_4"].AnchorPoint = Vector2.new(0.5, 0.5)
						References["Frame_4"].BackgroundColor3 = ControlColor()
						References["Frame_4"].BorderColor3 = Color3.fromRGB(0, 0, 0)
						References["Frame_4"].BorderSizePixel = 0
						References["Frame_4"].Position = UDim2.fromScale(0.5, 0.5)
						References["Frame_4"].Size = UDim2.fromScale(1, 1)
						References["Frame_4"].Parent = References["InputBox_3"] -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionToggle.InputBox.Frame
						do
							References["UIPadding_6"].PaddingBottom = UDim.new(0, 0)
							References["UIPadding_6"].PaddingLeft = UDim.new(0, 1)
							References["UIPadding_6"].PaddingRight = UDim.new(0, 1)
							References["UIPadding_6"].PaddingTop = UDim.new(0, 0)
							References["UIPadding_6"].Parent = References["Frame_4"]
						end
						do
							References["UICorner_10"].Parent = References["Frame_4"] -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionToggle.InputBox.Frame.UICorner
						end
						do
							References["Frame_5"].Active = false
							References["Frame_5"].AnchorPoint = Vector2.new(1, 0.5)
							References["Frame_5"].AutomaticSize = Enum.AutomaticSize.XY
							References["Frame_5"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)
							References["Frame_5"].BorderColor3 = Color3.fromRGB(0, 0, 0)
							References["Frame_5"].BorderSizePixel = 0
							References["Frame_5"].Position = UDim2.new(1, 2, 0.5, 0)
							References["Frame_5"].Size = UDim2.new(0, 14, 0, 14)
							References["Frame_5"].SizeConstraint = Enum.SizeConstraint.RelativeYY
							References["Frame_5"].Parent = References["Frame_4"] -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionToggle.InputBox.Frame.Frame
							do
								References["UICorner_11"].Parent = References["Frame_5"] -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionToggle.InputBox.Frame.Frame.UICorner
							end
							do
								References["ImageButton_4"]:Destroy()

								local ToggleKnobIcon = Instance.new("ImageLabel")
								ToggleKnobIcon.Name = "KnobIcon"
								ToggleKnobIcon.Active = false
								ToggleKnobIcon.ImageContent = Content.fromUri("rbxassetid://116133320586695")
								ToggleKnobIcon.ImageColor3 = Color3.fromRGB(0, 0, 0)
								ToggleKnobIcon.AnchorPoint = Vector2.new(0.5, 0.5)
								ToggleKnobIcon.BackgroundTransparency = 1
								ToggleKnobIcon.BorderSizePixel = 0
								ToggleKnobIcon.Position = UDim2.new(0.5, 0, 0.5, 0)
								ToggleKnobIcon.Size = UDim2.new(0, 8, 0, 8)
								ToggleKnobIcon.SizeConstraint = Enum.SizeConstraint.RelativeYY
								ToggleKnobIcon.ZIndex = 2
								ToggleKnobIcon.Parent = References["Frame_5"]

								References["ToggleKnobIcon"] = ToggleKnobIcon
							end
						end
					end
					References["Frame_4"].Active = false
				end
				do
					References["TextBoxFrame_2"].AnchorPoint = Vector2.new(1, 0.5)
					References["TextBoxFrame_2"].BackgroundColor3 = ControlColor()
					Theme.Bind(References["TextBoxFrame_2"], "Control")
					References["TextBoxFrame_2"].BackgroundTransparency = 0.6000000238418579
					References["TextBoxFrame_2"].BorderColor3 = Color3.fromRGB(0, 0, 0)
					References["TextBoxFrame_2"].BorderSizePixel = 0
					References["TextBoxFrame_2"].LayoutOrder = 4
					References["TextBoxFrame_2"].Position = UDim2.new(1, 0, 0.5, 0)
					References["TextBoxFrame_2"].Size = UDim2.new(1, 0, 1, -8)
					References["TextBoxFrame_2"].Name = "TextBoxFrame" -- Frame
					References["TextBoxFrame_2"].Parent = References["InputBox_4"] -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionDropdown.InputBox.TextBoxFrame
					do
						References["UICorner_12"].Parent = References["TextBoxFrame_2"] -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionDropdown.InputBox.TextBoxFrame.UICorner
					end
					do
						References["ImageLabel_4"].ImageContent = Content.fromUri("rbxassetid://133540704903699")
						References["ImageLabel_4"].AnchorPoint = Vector2.new(1, 0.5)
						References["ImageLabel_4"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)
						References["ImageLabel_4"].BackgroundTransparency = 1
						References["ImageLabel_4"].BorderColor3 = Color3.fromRGB(0, 0, 0)
						References["ImageLabel_4"].BorderSizePixel = 0
						References["ImageLabel_4"].Position = UDim2.new(1, -8, 0.5, 0)
						References["ImageLabel_4"].Size = UDim2.new(0.6499999761581421, 0, 0.6499999761581421, 0)
						References["ImageLabel_4"].SizeConstraint = Enum.SizeConstraint.RelativeYY
						References["ImageLabel_4"].Parent = References["TextBoxFrame_2"] -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionDropdown.InputBox.TextBoxFrame.ImageLabel
					end
					do
						References["TextBox_2"].MultiLine = false
						References["TextBox_2"].ClearTextOnFocus = false
						References["TextBox_2"].FontFace = Font.new("rbxasset://fonts/families/SourceSansPro.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal)
						References["TextBox_2"].FontSize = Enum.FontSize.Size14
						References["TextBox_2"].PlaceholderColor3 = Theme.GetPalette().Muted
						References["TextBox_2"].PlaceholderText = config.PlaceholderText or "Option"
						References["TextBox_2"].Text = ""
						References["TextBox_2"].TextColor3 = Color3.fromRGB(255, 255, 255)
						References["TextBox_2"].TextScaled = false
						References["TextBox_2"].TextSize = 14
						References["TextBox_2"].TextWrap = false
						References["TextBox_2"].TextWrapped = false
						References["TextBox_2"].TextTruncate = Enum.TextTruncate.AtEnd
						References["TextBox_2"].TextYAlignment = Enum.TextYAlignment.Center
						References["TextBox_2"].TextXAlignment = Enum.TextXAlignment.Left
						References["TextBox_2"].AnchorPoint = Vector2.new(0, 0.5)
						References["TextBox_2"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)
						References["TextBox_2"].BackgroundTransparency = 1
						References["TextBox_2"].BorderColor3 = Color3.fromRGB(0, 0, 0)
						References["TextBox_2"].BorderSizePixel = 0
						References["TextBox_2"].Position = UDim2.new(0, 48, 0.5, 0)
						References["TextBox_2"].Size = UDim2.new(1, -80, 0, 16)
						References["TextBox_2"].Parent = References["TextBoxFrame_2"] -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionDropdown.InputBox.TextBoxFrame.TextBox
					end
				end
			end
			do
				References["ScrollingFrame_3"].AutomaticCanvasSize = Enum.AutomaticSize.Y
				References["ScrollingFrame_3"].CanvasSize = UDim2.new(0, 0, 0, 0)
				References["ScrollingFrame_3"].ElasticBehavior = Enum.ElasticBehavior.Always
				References["ScrollingFrame_3"].ScrollBarThickness = 6
				References["ScrollingFrame_3"].ScrollingDirection = Enum.ScrollingDirection.Y
				References["ScrollingFrame_3"].VerticalScrollBarInset = Enum.ScrollBarInset.Always
				References["ScrollingFrame_3"].Active = true
				References["ScrollingFrame_3"].AnchorPoint = Vector2.new(0.5, 0.5)
				References["ScrollingFrame_3"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)
				References["ScrollingFrame_3"].BackgroundTransparency = 1
				References["ScrollingFrame_3"].BorderColor3 = Color3.fromRGB(0, 0, 0)
				References["ScrollingFrame_3"].BorderSizePixel = 0
				References["ScrollingFrame_3"].Position = UDim2.new(0.5, 0, 0.5, 0)
				References["ScrollingFrame_3"].Size = UDim2.new(1, -16, 1, -16)
				References["ScrollingFrame_3"].Parent = References["ActionDropdown2"] -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionDropdown2.ScrollingFrame
				do
					References["UIListLayout_5"].Wraps = true
					References["UIListLayout_5"].FillDirection = Enum.FillDirection.Horizontal
					References["UIListLayout_5"].HorizontalAlignment = Enum.HorizontalAlignment.Center
					References["UIListLayout_5"].SortOrder = Enum.SortOrder.LayoutOrder
					References["UIListLayout_5"].Parent = References["ScrollingFrame_3"] -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionDropdown2.ScrollingFrame.UIListLayout
				end
				do
					References["UIPadding_4"].Parent = References["ScrollingFrame_3"] -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionDropdown2.ScrollingFrame.UIPadding
				end
			end
			do
				References["InputBox_10"].ImageContent = Content.fromUri("rbxasset://textures/ui/GuiImagePlaceholder.png")
				References["InputBox_10"].ImageTransparency = 1
				References["InputBox_10"].AnchorPoint = Vector2.new(1, 1)
				References["InputBox_10"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)
				References["InputBox_10"].BackgroundTransparency = 1
				References["InputBox_10"].BorderColor3 = Color3.fromRGB(0, 0, 0)
				References["InputBox_10"].BorderSizePixel = 0
				References["InputBox_10"].Position = UDim2.new(1, -16, 1, -8)
				References["InputBox_10"].Size = UDim2.new(0, 100, 0, DropdownSelectAllHeight)
				References["InputBox_10"].Name = "InputBox" -- ImageButton
				References["InputBox_10"].Parent = References["ActionDropdown2"] -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionDropdown2.InputBox
				do
					References["Frame_10"].AnchorPoint = Vector2.new(0.5, 0.5)
					References["Frame_10"].BackgroundColor3 = ControlColor()
					Theme.Bind(References["Frame_10"], "Control")
					References["Frame_10"].BackgroundTransparency = 0.75
					References["Frame_10"].BorderColor3 = Color3.fromRGB(0, 0, 0)
					References["Frame_10"].BorderSizePixel = 0
					References["Frame_10"].Position = UDim2.new(0.5, 0, 0.5, 0)
					References["Frame_10"].Size = UDim2.new(1, 0, 1, 0)
					References["Frame_10"].Parent = References["InputBox_10"] -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionDropdown2.InputBox.Frame
					do
						References["UICorner_21"].BottomLeftRadius = UDim.new(0, 4)
						References["UICorner_21"].BottomRightRadius = UDim.new(0, 4)
						References["UICorner_21"].CornerRadius = UDim.new(0, 4)
						References["UICorner_21"].TopLeftRadius = UDim.new(0, 4)
						References["UICorner_21"].TopRightRadius = UDim.new(0, 4)
						References["UICorner_21"].Parent = References["Frame_10"] -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionDropdown2.InputBox.Frame.UICorner
					end
					do
						References["TextLabel_13"].FontFace = Font.new("rbxasset://fonts/families/SourceSansPro.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal)
						References["TextLabel_13"].FontSize = Enum.FontSize.Size14
						References["TextLabel_13"].Text = "Unselect All"
						References["TextLabel_13"].TextColor3 = Color3.fromRGB(255, 255, 255)
						References["TextLabel_13"].TextScaled = false
						References["TextLabel_13"].TextSize = 12
						References["TextLabel_13"].TextWrap = false
						References["TextLabel_13"].TextWrapped = false
						References["TextLabel_13"].AnchorPoint = Vector2.new(0.5, 0.5)
						References["TextLabel_13"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)
						References["TextLabel_13"].BackgroundTransparency = 1
						References["TextLabel_13"].BorderColor3 = Color3.fromRGB(0, 0, 0)
						References["TextLabel_13"].BorderSizePixel = 0
						References["TextLabel_13"].Position = UDim2.new(0.5, 8, 0.5, 0)
						References["TextLabel_13"].Size = UDim2.new(1, -20, 1, 0)
						References["TextLabel_13"].Parent = References["Frame_10"] -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionDropdown2.InputBox.Frame.TextLabel
					end
					do
						References["UISizeConstraint_6"].MaxSize = Vector2.new(100, DropdownSelectAllHeight)
						References["UISizeConstraint_6"].MinSize = Vector2.new(100, DropdownSelectAllHeight)
						References["UISizeConstraint_6"].Parent = References["Frame_10"] -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionDropdown2.InputBox.Frame.UISizeConstraint
					end
					do
						References["UIStroke_13"].Color = Theme.GetPalette().SectionStroke
						Theme.BindStroke(References["UIStroke_13"])
						References["UIStroke_13"].Thickness = 0.75
						References["UIStroke_13"].Parent = References["Frame_10"] -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionDropdown2.InputBox.Frame.UIStroke
					end
					do
						References["ImageLabel_8"].ImageContent = Content.fromUri("rbxassetid://90114693712989")
						References["ImageLabel_8"].AnchorPoint = Vector2.new(0, 0.5)
						References["ImageLabel_8"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)
						References["ImageLabel_8"].BackgroundTransparency = 1
						References["ImageLabel_8"].BorderColor3 = Color3.fromRGB(0, 0, 0)
						References["ImageLabel_8"].BorderSizePixel = 0
						References["ImageLabel_8"].Position = UDim2.new(0, 6, 0.5, 0)
						References["ImageLabel_8"].Size = UDim2.new(0.699999988079071, 0, 0.699999988079071, 0)
						References["ImageLabel_8"].SizeConstraint = Enum.SizeConstraint.RelativeYY
						References["ImageLabel_8"].Parent = References["Frame_10"] -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionDropdown2.InputBox.Frame.ImageLabel
					end
				end
			end
			do
				References["UICorner_22"].Parent = References["ActionDropdown2"] -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionDropdown2.UICorner
			end
		end
	
		Object.UpdateDropdownPanelHeight = function(self)
			if not config.FitDropdownHeight then
				return
			end
	
			local ContentY = LayoutOffset(References["ActionDropdown2"], References["UIListLayout_5"].AbsoluteContentSize.Y)
			local CanvasY = LayoutOffset(References["ScrollingFrame_3"], References["ScrollingFrame_3"].AbsoluteCanvasSize.Y)

			if CanvasY > ContentY then
				ContentY = CanvasY
			end

			local FooterHeight = 0

			if References["InputBox_10"].Visible then
				FooterHeight = DropdownSelectAllHeight + 8
			end

			local MaxHeight = config.MaxDropdownHeight or DefaultDropdownPanelHeight
			local MinHeight = DropdownOptionHeight + DropdownPanelPadding
			local RequiredHeight = ContentY + DropdownPanelPadding + FooterHeight
			local Height = math.clamp(RequiredHeight, MinHeight, MaxHeight)
	
			References["ActionDropdown2"].Size = UDim2.new(1, -24, 0, Height)
			References["ScrollingFrame_3"].ScrollingEnabled = RequiredHeight > Height
			Object.Offset = 40 + Height

			if LabelObject.UpdateState then
				LabelObject:UpdateState()
			end
		end
	
		if config.FitDropdownHeight then
			Object.Signals[#Object.Signals + 1] = References["UIListLayout_5"]:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
				Object:UpdateDropdownPanelHeight()
			end)
		end
	
		do
			local FrameTweenObject = CreateTween(References["Frame_4"])
			local Frame2TweenObject = CreateTween(References["Frame_5"])
			Theme.Note(References["Frame_4"], FrameTweenObject)
	
			FrameTweenObject.UpdateProperty({
				BackgroundColor3 = true;
				BackgroundTransparency = true;
				Size = true;
			})
	
			Object.UpdateToggleState = function(self)
				local KnobIcon = References["ToggleKnobIcon"]

				if config.State then
					References["ActionDropdown2"].GroupTransparency = 0
	
					KnobIcon.ImageContent = Content.fromUri("rbxassetid://102586401053545")
	
					FrameTweenObject.SetProperty({
						BackgroundColor3 = AccentColor();
					})
	
					Frame2TweenObject.SetProperty({
						AnchorPoint = Vector2.new(1, 0.5);
						Position = UDim2.new(1, 0, 0.5, 0);
					})
	
					FrameTweenObject.RestoreProperty()
					Frame2TweenObject.RestoreProperty()
				else
					References["ActionDropdown2"].GroupTransparency = 0.5
	
					KnobIcon.ImageContent = Content.fromUri("rbxassetid://116133320586695")
	
					FrameTweenObject.SetProperty({
						BackgroundColor3 = ControlColor();
					})
	
					Frame2TweenObject.SetProperty({
						AnchorPoint = Vector2.new(0, 0.5);
						Position = UDim2.new(0, 0, 0.5, 0);
					})
	
					FrameTweenObject.RestoreProperty()
					Frame2TweenObject.RestoreProperty()
				end
			end
	
			Object:UpdateToggleState()

			Theme.Listen(function()
				Object:UpdateToggleState()
			end)
	
			for _, signal in {ClickEvent(References["InputBox_3"], function()
				if config.Locked then
					return
				end

				config.State = not config.State
	
				Object:UpdateToggleState()
	
				task.spawn(config.Callback, "__toggle", config.State, Object.ConfigOptions)
			end)} do
				Object.Signals[#Object.Signals + 1] = signal
			end
		end
	
		local ApplyOptionSearch = function(optionObject)
			local String = References["TextBox_2"].ContentText

			if String == "" then
				return
			end

			local Root = optionObject.References[1]

			if Object.SearchFilteredInstances[Root] == nil then
				Object.SearchFilteredInstances[Root] = {
					Visible = true,
					Object = optionObject,
				}
			end

			local Text = optionObject.config.Text
			local Suffix = optionObject.config.Suffix
			local Query = string.lower(String)
			local Matched = typeof(Text) == "string" and string.find(string.lower(Text), Query, 1, true)

			if not Matched and typeof(Suffix) == "string" then
				Matched = string.find(string.lower(Suffix), Query, 1, true)
			end

			Root.Visible = Matched and true or false

			if Matched then
				Object.SearchVisibleInstances[Root] = true
			end
		end

		Object.PumpOptionInstances = function(self)
			if self.OptionBuildRunning or not References["ActionDropdown"].Visible then
				return
			end

			self.OptionBuildRunning = true
			self.OptionBuildToken += 1

			local Token = self.OptionBuildToken

			task.spawn(function()

				while self.OptionBuildToken == Token do
					if not References["ActionDropdown"].Visible then
						break
					end

					local Created = 0

					for Order = 1, #self.SortedOptions do
						if Created >= DropdownOptionsPerFrame then
							break
						end

						local StateData = self.SortedOptions[Order]

						if self.OptionsLookUp[StateData.option] ~= nil then
							continue
						end

						local State = self.ConfigOptions[StateData.option]

						if typeof(State) ~= "boolean" then
							State = StateData.state
						end

						local OptionObject = self:CreateDropdownOption({
							Text = StateData.option,
							Suffix = self.OptionSuffixes[StateData.option],
							State = State,
							LayoutOrder = Order,
							Callback = config.Callback,
						})

						self.OptionsLookUp[StateData.option] = OptionObject
						ApplyOptionSearch(OptionObject)
						Created += 1
					end

					if Created == 0 then
						break
					end

					if config.FitDropdownHeight then
						self:UpdateDropdownPanelHeight()
					end

					task.wait()
				end


				if self.OptionBuildToken == Token then
					self.OptionBuildRunning = false
				end
			end)
		end

		Object.UpdateOptions = function(self, newOptions, replace, suffixes)
			for option, state in newOptions do
				if type(state) == "boolean" then
					continue
				end

				newOptions[option] = nil
			end

			if type(suffixes) == "table" then
				if replace then
					table.clear(Object.OptionSuffixes)
				end

				for option, suffix in suffixes do
					if type(option) ~= "string" or type(suffix) ~= "string" or suffix == "" then
						continue
					end

					Object.OptionSuffixes[option] = suffix
				end
			end

			for option, object in Object.OptionsLookUp do
				if newOptions[option] == nil then
					if replace then
						Object.OptionSuffixes[option] = nil
						object:Destroy()
					end

					continue
				end

				if suffixes ~= nil and object.SetSuffix then
					object:SetSuffix(Object.OptionSuffixes[option])
				end

				if object.config.State ~= newOptions[option] then
					object.config.State = newOptions[option]

					object:UpdateState()
				end
			end

			if replace then
				for index = #Object.SortedOptions, 1, -1 do
					local OptionName = Object.SortedOptions[index].option

					if newOptions[OptionName] ~= nil then
						continue
					end

					if Object.OptionsLookUp[OptionName] ~= nil then
						continue
					end

					table.remove(Object.SortedOptions, index)
					Object.ConfigOptions[OptionName] = nil
				end
			end

			for option, state in newOptions do
				if Object.OptionsLookUp[option] == nil then
					local Listed = false

					for index = 1, #Object.SortedOptions do
						if Object.SortedOptions[index].option == option then
							Object.SortedOptions[index].state = state
							Listed = true

							break
						end
					end

					if not Listed then
						Object.SortedOptions[#Object.SortedOptions + 1] = {option = option, state = state}
					end
				end

				Object.ConfigOptions[option] = state
			end

			table.sort(Object.SortedOptions, function(a, b)
				return a.option:lower() < b.option:lower()
			end)

			for order, stateData in Object.SortedOptions do
				local Existing = Object.OptionsLookUp[stateData.option]

				if Existing == nil then
					continue
				end

				if Existing.config.LayoutOrder ~= order then
					Existing.config.LayoutOrder = order
					Existing:UpdateLayoutOrder()
				end
			end

			if Object.UpdateLockState then
				Object:UpdateLockState()
			end

			if not config.MultiSelect then
				local Selected = nil

				if type(config.StateKey) == "string" then
					Selected = StateGet(config.StateKey, "SelectedOption")
				end

				if type(Selected) ~= "string" or Selected == "" or Object.ConfigOptions[Selected] == nil then
					Selected = nil

					for option, state in Object.ConfigOptions do
						if state == true then
							Selected = option

							break
						end
					end
				end

				if type(Selected) == "string" then
					self:SetSelected(Selected, true)
				end
			end

			self:PumpOptionInstances()
		end
	
		Object.UpdateAllState = function(self, state)
			for optionName in self.ConfigOptions do
				self.ConfigOptions[optionName] = state
			end

			for index = 1, #self.SortedOptions do
				self.SortedOptions[index].state = state
			end

			for _, object in self.DropdownOptions do
				if object.config.State == state then
					continue
				end

				if object ~= self then
					object.config.State = state

					object:UpdateState()
				end
			end

			task.spawn(config.Callback, "__all", nil, Object.ConfigOptions)
		end

		Object.CleanUp = function(self)
			self.OptionBuildToken += 1
			self.OptionBuildRunning = false
			self:RemoveAction(References[1])
		end
	
		for option, state in config.Options do
			if Object.ConfigOptions[option] ~= nil then
				continue
			end
			
			Object.ConfigOptions[option] = state
	
			Object.SortedOptions[#Object.SortedOptions + 1] = {option = option, state = state}
		end
	
		table.sort(Object.SortedOptions, function(a, b)
			return a.option:lower() < b.option:lower()
		end)

		Object.Signals[#Object.Signals + 1] = References["TextBox_2"]:GetPropertyChangedSignal("ContentText"):Connect(function()
			local String = References["TextBox_2"].ContentText
	
			if String == "" then
				for i, v in Object.SearchFilteredInstances do
					i.Visible = v.Visible
	
					Object.SearchFilteredInstances[i] = nil
				end
	
				for i, v in Object.SearchVisibleInstances do
					Object.SearchVisibleInstances[i] = nil
				end
	
				if config.FitDropdownHeight then
					task.defer(function()
						Object:UpdateDropdownPanelHeight()
					end)
				end
	
				return
			end
	
			local ProcessObject = function(object)
				if Object.SearchFilteredInstances[object.References[1]] == nil then
					Object.SearchFilteredInstances[object.References[1]] = {
						Visible = object.References[1].Visible;
						Object = object;
					}
				end
				
				Object.SearchVisibleInstances[object.References[1]] = nil
	
				object.References[1].Visible = false
	
				local config = object.config
				
				local Matched = false
	
				for index, value in config do
					if typeof(value) == "table" then
						for index, value in value do
							if typeof(value) ~= "string" then
								continue
							end
	
							if value:lower():match(String:lower()) then
								Matched = true
							end
						end
	
						continue
					end
					
					if typeof(value) ~= "string" then
						continue
					end
	
					if value:lower():match(String:lower()) then
						Matched = true
					end
				end
				
				if not Matched then
					return
				end
	
				Object.SearchVisibleInstances[object.References[1]] = true
	
				object.References[1].Visible = true
	
				return true
			end
	
			for _, objectTab in Object.DropdownOptions do
				ProcessObject(objectTab)
			end
	
			if config.FitDropdownHeight then
				task.defer(function()
					Object:UpdateDropdownPanelHeight()
				end)
			end
		end)
	
		Object.Signals[#Object.Signals + 1] = References["ActionDropdown"]:GetPropertyChangedSignal("Visible"):Connect(function()
			References["ActionDropdown2"].Visible = References["ActionDropdown"].Visible

			if References["ActionDropdown"].Visible then
				Object:PumpOptionInstances()
			end

			if References["ActionDropdown2"].Visible then
				self:AddAction(References[2])
			else
				self:RemoveAction(References[2])
			end
		end)
	
		if config.MultiSelect then
			References["InputBox_10"].Visible = true
	
			for _, signal in {ClickEvent(References["InputBox_10"], function()
				if config.Locked then
					return
				end
	
				if References["TextLabel_13"].Text == "Unselect All" then
					Object:UpdateAllState(false)
	
					if Object.OptionsEnabled > 0 then
						return
					end
	
					References["TextLabel_13"].Text = "Select All"
				else
					Object:UpdateAllState(true)
	
					if Object.OptionsEnabled <= 0 then
						return
					end
	
					References["TextLabel_13"].Text = "Unselect All"
				end
			end)} do
				Object.Signals[#Object.Signals + 1] = signal
			end
		else
			References["InputBox_10"].Visible = false
		end
	
		BindOwnHoverDescription(self, References[1], config)
		self:AddAction(References[1])
		self:AddAction(References[2])
	
		if config.FitDropdownHeight then
			task.defer(function()
				Object:UpdateDropdownPanelHeight()
			end)
		end
	
		AttachActionLock(Object, config, References["TextLabel_6"], function()
			local instances = { References["InputBox_3"], References["TextBox_2"] }
	
			if References["InputBox_10"].Visible then
				instances[#instances + 1] = References["InputBox_10"]
			end
	
			for index = 1, #Object.DropdownOptions do
				local option = Object.DropdownOptions[index]
	
				instances[#instances + 1] = option.References["InputBox_8"]
			end
	
			return instances
		end)

		Object.SetText = function(_, text)
			config.Text = text
			References["TextLabel_6"].Text = text
		end

		Object.SetSelected = function(_, optionName, fireCallback)
			if Object.ConfigOptions[optionName] == nil then
				return
			end

			if not config.MultiSelect then
				Object:UpdateAllState(false)
			end

			Object.ConfigOptions[optionName] = true

			for index = 1, #Object.SortedOptions do
				if Object.SortedOptions[index].option == optionName then
					Object.SortedOptions[index].state = true

					break
				end
			end

			local Option = Object.OptionsLookUp[optionName]

			if Option then
				Option.config.State = true
				Option:UpdateState()
			end

			if fireCallback ~= false and config.Callback then
				task.spawn(config.Callback, optionName, true, Object.ConfigOptions)
			end

			if Object.SaveReady then
				Remember(ControlId(config), ChoiceValue(config, Object.ConfigOptions))
			end
		end

		Object.Get = function()
			return ChoiceValue(config, Object.ConfigOptions)
		end

		Object:PumpOptionInstances()
		Object.SaveReady = true

		return Object
	end
	
	Library.CreateDropdownOption = function(self, config)
		config = config or {}
		
		local Object = setmetatable({config = config}, self)
		Object.__index = Object
	
		table.insert(self.DropdownOptions, Object)
	
		local Parent = self.References["ScrollingFrame_3"]
		local References = GetReferenceFactory(self.References)
	
		Object.ParentObject = self
		Object.References = References
		Object.Signals = {}
		Object.Threads = {}
		Object.AddedOptionsEnabled = false
	
		do
			References["ActionToggle_2"].LayoutOrder = config.LayoutOrder or 0
			References["ActionToggle_2"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)
			References["ActionToggle_2"].BackgroundTransparency = 1
			References["ActionToggle_2"].BorderColor3 = Color3.fromRGB(0, 0, 0)
			References["ActionToggle_2"].BorderSizePixel = 0
			References["ActionToggle_2"].LayoutOrder = config.LayoutOrder or #Parent:GetChildren()
			References["ActionToggle_2"].Size = UDim2.new(1, 0, 0, 30)
			References["ActionToggle_2"].Name = "ActionToggle" -- Frame
			References["ActionToggle_2"].Parent = Parent -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionDropdown2.ScrollingFrame.ActionToggle
			do
				References["TextLabel_11"].FontFace = Font.new("rbxasset://fonts/families/SourceSansPro.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal)
				References["TextLabel_11"].FontSize = Enum.FontSize.Size14
				References["TextLabel_11"].Text = config.Text or "Option"
				References["TextLabel_11"].RichText = true
				References["TextLabel_11"].TextColor3 = Theme.GetPalette().Muted
				References["TextLabel_11"].TextScaled = true
				References["TextLabel_11"].TextSize = 14
				References["TextLabel_11"].TextWrap = true
				References["TextLabel_11"].TextWrapped = true
				References["TextLabel_11"].TextXAlignment = Enum.TextXAlignment.Left
				References["TextLabel_11"].AnchorPoint = Vector2.new(0, 0.5)
				References["TextLabel_11"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)
				References["TextLabel_11"].BackgroundTransparency = 1
				References["TextLabel_11"].BorderColor3 = Color3.fromRGB(0, 0, 0)
				References["TextLabel_11"].BorderSizePixel = 0
				References["TextLabel_11"].Position = UDim2.new(0, 28, 0.5, 0)
				References["TextLabel_11"].Size = UDim2.new(0.625, 0, 0, 16)
				References["TextLabel_11"].Parent = References["ActionToggle_2"] -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionDropdown2.ScrollingFrame.ActionToggle.TextLabel
			end
			do
				References["InputBox_8"].ImageContent = Content.fromUri("rbxasset://textures/ui/GuiImagePlaceholder.png")
				References["InputBox_8"].ImageTransparency = 1
				References["InputBox_8"].AnchorPoint = Vector2.new(0, 0.5)
				References["InputBox_8"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)
				References["InputBox_8"].BackgroundTransparency = 1
				References["InputBox_8"].BorderColor3 = Color3.fromRGB(0, 0, 0)
				References["InputBox_8"].BorderSizePixel = 0
				References["InputBox_8"].Position = UDim2.new(0, 0, 0.5, 0)
				References["InputBox_8"].Size = UDim2.new(0.5, 0, 1, 0)
				References["InputBox_8"].Name = "InputBox" -- ImageButton
				References["InputBox_8"].Parent = References["ActionToggle_2"] -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionDropdown2.ScrollingFrame.ActionToggle.InputBox
				do
					References["Frame_8"].AnchorPoint = Vector2.new(0, 0.5)
					References["Frame_8"].BackgroundColor3 = ControlColor()
					References["Frame_8"].BackgroundTransparency = 1
					References["Frame_8"].BorderColor3 = Color3.fromRGB(0, 0, 0)
					References["Frame_8"].BorderSizePixel = 0
					References["Frame_8"].Position = UDim2.new(0, 0, 0.5, 0)
					References["Frame_8"].Size = UDim2.new(1, -8, 1, -8)
					References["Frame_8"].SizeConstraint = Enum.SizeConstraint.RelativeYY
					References["Frame_8"].Parent = References["InputBox_8"] -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionDropdown2.ScrollingFrame.ActionToggle.InputBox.Frame
					do
						References["UICorner_19"].BottomLeftRadius = UDim.new(0, 2)
						References["UICorner_19"].BottomRightRadius = UDim.new(0, 2)
						References["UICorner_19"].CornerRadius = UDim.new(0, 2)
						References["UICorner_19"].TopLeftRadius = UDim.new(0, 2)
						References["UICorner_19"].TopRightRadius = UDim.new(0, 2)
						References["UICorner_19"].Parent = References["Frame_8"] -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionDropdown2.ScrollingFrame.ActionToggle.InputBox.Frame.UICorner
					end
					do
						References["ImageButton_6"].Interactable = false
						References["ImageButton_6"].Active = false
						References["ImageButton_6"].ImageContent = Content.fromUri("rbxassetid://78369572108119")
						References["ImageButton_6"].ImageColor3 = Color3.fromRGB(255, 255, 255)
						References["ImageButton_6"].ImageTransparency = 1
						References["ImageButton_6"].AnchorPoint = Vector2.new(0.5, 0.5)
						References["ImageButton_6"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)
						References["ImageButton_6"].BackgroundTransparency = 1
						References["ImageButton_6"].BorderColor3 = Color3.fromRGB(0, 0, 0)
						References["ImageButton_6"].BorderSizePixel = 0
						References["ImageButton_6"].Position = UDim2.new(0.5, 0, 0.5, 0)
						References["ImageButton_6"].Size = UDim2.new(0.699999988079071, 0, 0.699999988079071, 0)
						References["ImageButton_6"].SizeConstraint = Enum.SizeConstraint.RelativeYY
						References["ImageButton_6"].Parent = References["Frame_8"] -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionDropdown2.ScrollingFrame.ActionToggle.InputBox.Frame.ImageButton
					end
					do
						References["UIStroke_11"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border
						References["UIStroke_11"].BorderStrokePosition = Enum.BorderStrokePosition.Inner
						References["UIStroke_11"].Color = Color3.fromRGB(255, 255, 255)
						References["UIStroke_11"].Thickness = 2
						References["UIStroke_11"].Transparency = 0.8999999761581421
						References["UIStroke_11"].Parent = References["Frame_8"] -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionDropdown2.ScrollingFrame.ActionToggle.InputBox.Frame.UIStroke
					end
				end
			end
		end

		local NameLabel = References["TextLabel_11"]
		local NameSize = NameLabel.Size
		local NameLeft = 28
		local SuffixGap = 12
		local SuffixRightInset = 16
		local LayoutToken = 0
		local LastRowWidth = 0
		local SuffixLabel = Instance.new("TextLabel")

		SuffixLabel.Name = "Suffix"
		SuffixLabel.Text = ""
		SuffixLabel.RichText = true
		SuffixLabel.BackgroundTransparency = 1
		SuffixLabel.BorderSizePixel = 0
		SuffixLabel.FontFace = NameLabel.FontFace
		SuffixLabel.TextSize = 14
		SuffixLabel.TextScaled = false
		SuffixLabel.TextWrapped = false
		SuffixLabel.TextTruncate = Enum.TextTruncate.AtEnd
		SuffixLabel.TextXAlignment = Enum.TextXAlignment.Left
		SuffixLabel.TextYAlignment = Enum.TextYAlignment.Center
		SuffixLabel.TextColor3 = Theme.GetPalette().Muted
		SuffixLabel.AnchorPoint = Vector2.new(0, 0.5)
		SuffixLabel.Position = UDim2.new(0, NameLeft, 0.5, 0)
		SuffixLabel.Size = UDim2.new(0, 0, 0, 16)
		SuffixLabel.Visible = false
		SuffixLabel.ZIndex = NameLabel.ZIndex
		SuffixLabel.Parent = References["ActionToggle_2"]

		local MeasureText = function(text, rich)
			if text == "" then
				return 0
			end

			local Ok, Bounds = pcall(function()
				local Params = Instance.new("GetTextBoundsParams")

				Params.Font = NameLabel.FontFace
				Params.Size = 14
				Params.Width = 10000
				Params.Text = text
				Params.RichText = rich

				return TextService:GetTextBoundsAsync(Params)
			end)

			if Ok and Bounds then
				return math.ceil(Bounds.X) + 1
			end

			return #text * 7
		end

		local RestoreNameLabel = function()
			NameLabel.Size = NameSize
			NameLabel.TextScaled = true
			NameLabel.TextWrapped = true
			NameLabel.TextTruncate = Enum.TextTruncate.None
		end

		local LayoutSuffix = function(force)
			local Suffix = SuffixLabel.Text

			if Suffix == "" then
				LayoutToken += 1
				LastRowWidth = 0
				SuffixLabel.Visible = false
				RestoreNameLabel()
				return
			end

			local RowWidth = References["ActionToggle_2"].AbsoluteSize.X

			if RowWidth < 1 then
				SuffixLabel.Visible = false
				return
			end

			if not force and RowWidth == LastRowWidth then
				return
			end

			LayoutToken += 1

			local Token = LayoutToken
			local NameNatural = MeasureText(NameLabel.Text, true)

			if Token ~= LayoutToken then
				return
			end

			local SuffixNatural = MeasureText(Suffix, true)

			if Token ~= LayoutToken then
				return
			end

			local RightInset = SuffixRightInset

			if Object.ParentObject.config.MultiSelect then
				RightInset = 112
			end

			local Available = RowWidth - NameLeft - RightInset

			if Available < 32 then
				Available = 32
			end

			local SuffixBudget = math.min(SuffixNatural, math.floor(Available * 0.55))
			local NameBudget = Available - SuffixGap - SuffixBudget

			if NameBudget < 24 then
				NameBudget = 24
			end

			if NameNatural > 0 and NameNatural < NameBudget then
				NameBudget = NameNatural
			end

			SuffixBudget = math.min(SuffixNatural, math.max(0, Available - NameBudget - SuffixGap))
			LastRowWidth = RowWidth

			NameLabel.Size = UDim2.new(0, math.max(NameBudget, 1), 0, 16)
			NameLabel.TextScaled = false
			NameLabel.TextWrapped = false
			NameLabel.TextTruncate = Enum.TextTruncate.AtEnd

			SuffixLabel.Position = UDim2.new(0, NameLeft + NameBudget + SuffixGap, 0.5, 0)
			SuffixLabel.Size = UDim2.new(0, math.max(SuffixBudget, 1), 0, 16)
			SuffixLabel.Visible = SuffixBudget > 0
		end
		
		local FrameTweenObject = CreateTween(References["Frame_8"])
		Theme.Note(References["Frame_8"], FrameTweenObject)
	
		FrameTweenObject.UpdateProperty({
			BackgroundColor3 = true;
			BackgroundTransparency = true;
		})
	
		Object.UpdateLayoutOrder = function(self)
			References[1].LayoutOrder = config.LayoutOrder
		end

		Object.SetSuffix = function(_, suffix)
			local HasSuffix = type(suffix) == "string" and suffix ~= ""

			config.Suffix = HasSuffix and suffix or nil
			SuffixLabel.Text = HasSuffix and suffix or ""
			LastRowWidth = 0
			LayoutSuffix(true)
		end

		Object.Signals[#Object.Signals + 1] = References["ActionToggle_2"]:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
			if type(config.Suffix) ~= "string" or config.Suffix == "" then
				return
			end

			LayoutSuffix(false)
		end)

		if type(config.Suffix) == "string" and config.Suffix ~= "" then
			Object:SetSuffix(config.Suffix)
		end
	
		Object.UpdateState = function(self)
			if Object.ParentObject.ConfigOptions[config.Text] == nil then
				warn("Non-existent option?", config.Text)
	
				return
			end
	
			if config.State then
				if not Object.AddedOptionsEnabled then
					Object.AddedOptionsEnabled = true
				end
	
				Object.ParentObject.OptionsEnabled += 1
	
				Object.ParentObject.ConfigOptions[config.Text] = true
	
				References["ImageButton_6"].ImageTransparency = 0
				References["UIStroke_11"].Transparency = 1
	
				FrameTweenObject.SetProperty({
					BackgroundColor3 = AccentColor();
					BackgroundTransparency = 0;
				})
	
				FrameTweenObject.RestoreProperty()
			else
				if Object.AddedOptionsEnabled then
					Object.AddedOptionsEnabled = false
	
					Object.ParentObject.OptionsEnabled -= 1
				end
	
				Object.ParentObject.ConfigOptions[config.Text] = false
	
				References["ImageButton_6"].ImageTransparency = 1
				References["UIStroke_11"].Transparency = 0.8999999761581421
	
				FrameTweenObject.SetProperty({
					BackgroundColor3 = ControlColor();
					BackgroundTransparency = 0.5;
				})
	
				FrameTweenObject.RestoreProperty()
			end
	
			if Object.ParentObject.OptionsEnabled > 0 then
				Object.ParentObject.References["TextLabel_13"].Text = "Unselect All"
			else
				Object.ParentObject.References["TextLabel_13"].Text = "Select All"
			end

			if Object.ParentObject.SaveReady then
				Remember(ControlId(Object.ParentObject.config), ChoiceValue(Object.ParentObject.config, Object.ParentObject.ConfigOptions))
			end
		end

		Theme.Listen(function()
			local Palette = Theme.GetPalette()

			References["TextLabel_11"].TextColor3 = Palette.Muted
			SuffixLabel.TextColor3 = Palette.Muted
			Object.ParentObject.References["TextBox_2"].PlaceholderColor3 = Palette.Muted

			if config.State then
				return
			end

			References["Frame_8"].BackgroundColor3 = Palette.Control
			FrameTweenObject.SetProperty({
				BackgroundColor3 = Palette.Control,
				BackgroundTransparency = 0.5,
			})
		end)
	
		Object.CleanUp = function(self)
			config.State = false
	
			Object:UpdateState()
	
			for index, object in Object.ParentObject.DropdownOptions do
				if object ~= Object then
					continue
				end
	
				table.remove(Object.ParentObject.DropdownOptions, index)
	
				break
			end
	
			for index, stateData in Object.ParentObject.SortedOptions do
				if stateData.option ~= config.Text then
					continue
				end
	
				table.remove(Object.ParentObject.SortedOptions, index)
	
				break
			end
	
			Object.ParentObject.ConfigOptions[config.Text] = nil
			Object.ParentObject.OptionsLookUp[config.Text] = nil
	
			task.spawn(config.Callback, config.Text, nil, Object.ParentObject.ConfigOptions)
		end
		
		if not Object.ParentObject.config.MultiSelect and config.State then
			local Parent = Object.ParentObject

			for optionName, optionState in Parent.ConfigOptions do
				if optionName ~= config.Text and optionState == true then
					Parent.ConfigOptions[optionName] = false
				end
			end

			for index = 1, #Parent.SortedOptions do
				local Entry = Parent.SortedOptions[index]

				if Entry.option ~= config.Text then
					Entry.state = false
				end
			end
		end

		Object:UpdateState()

		if config.State and not Object.ParentObject.config.MultiSelect and config.Callback then
			config.Callback(config.Text, true, Object.ParentObject.ConfigOptions)
		end
	
		for _, signal in {ClickEvent(References["InputBox_8"], function()
			if Object.ParentObject.config.Locked then
				return
			end
	
			config.State = not config.State
	
			if not Object.ParentObject.config.MultiSelect and config.State then
				Object:UpdateAllState(false)
			end
			
			Object:UpdateState()
	
			task.spawn(config.Callback, config.Text, config.State, Object.ParentObject.ConfigOptions)
		end)} do
			Object.Signals[#Object.Signals + 1] = signal
		end
	
		if Object.ParentObject.UpdateLockState then
			Object.ParentObject:UpdateLockState()
		end
	
		return Object
	end
	
	Library.CreateMode = function(self, config) -- Extension
		config = config or {}

		if type(config.Options) ~= "table" then
			config.Options = config.Default
		end

		if type(config.Options) ~= "table" then
			config.Options = {}
		end

		ApplySavedChoice(config)
	
		local Object = setmetatable({ config = config }, self)
		Object.__index = Object
	
		table.insert(self.Actions, Object)
	
		local Parent = self.References["Actions"]
		local References = GetReferenceFactory(self.References)
	
		Object.ParentObject = self
		Object.References = References
		Object.Signals = {}
		Object.Threads = {}
		Object.ModeSegments = {}
		Object.Offset = 40
	
		local ModeOrder = config.Modes
	
		if not ModeOrder then
			ModeOrder = {}
	
			for optionName in config.Options do
				ModeOrder[#ModeOrder + 1] = optionName
			end
	
			table.sort(ModeOrder, function(a, b)
				return a:lower() < b:lower()
			end)
		end
	
		local TitleLabel

		do
			References["ActionMode"].Visible = self.ParentObject.config.IsSelected
			References["ActionMode"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)
			References["ActionMode"].BackgroundTransparency = 1
			References["ActionMode"].BorderColor3 = Color3.fromRGB(0, 0, 0)
			References["ActionMode"].BorderSizePixel = 0
			References["ActionMode"].LayoutOrder = ResolveActionsLayoutOrder(Object, config, Parent)
			References["ActionMode"].ClipsDescendants = true
			References["ActionMode"].Size = UDim2.new(1, 0, 0, 40)
			References["ActionMode"].ZIndex = 2
			References["ActionMode"].Name = "ActionMode"
			References["ActionMode"].Parent = Parent
	
			TitleLabel = Instance.new("TextLabel")
			TitleLabel.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
			TitleLabel.BackgroundTransparency = 1
			TitleLabel.BorderColor3 = Color3.fromRGB(0, 0, 0)
			TitleLabel.BorderSizePixel = 0
			TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
			TitleLabel.ZIndex = 1
			TitleLabel.Parent = References["ActionMode"]
	
			local ModeStrip = Instance.new("Frame")
			ModeStrip.AnchorPoint = Vector2.new(1, 0.5)
			ModeStrip.AutomaticSize = Enum.AutomaticSize.X
			ModeStrip.BackgroundTransparency = 1
			ModeStrip.BorderSizePixel = 0
			ModeStrip.Position = UDim2.new(1, -12, 0.5, 0)
			ModeStrip.Size = UDim2.new(0, 0, 0, ActionRowModeSegmentHeight)
			ModeStrip.ZIndex = 3
			ModeStrip.Parent = References["ActionMode"]
	
			local ModeLayout = Instance.new("UIListLayout")
			ModeLayout.FillDirection = Enum.FillDirection.Horizontal
			ModeLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
			ModeLayout.VerticalAlignment = Enum.VerticalAlignment.Center
			ModeLayout.Padding = UDim.new(0, 4)
			ModeLayout.SortOrder = Enum.SortOrder.LayoutOrder
			ModeLayout.Parent = ModeStrip

			local EstimateModeStripWidth = function()
				local Total = 0

				for index = 1, #ModeOrder do
					local ModeName = ModeOrder[index]
					local PlainMode = string.gsub(ModeName, "<.->", "")
					local SegmentWidth = math.clamp(#PlainMode * 7 + 20, 52, 88)

					Total += SegmentWidth

					if index < #ModeOrder then
						Total += 4
					end
				end

				return Total
			end

			local SyncModeTitleLayout = function()
				local StripWidth = LayoutOffset(ModeStrip, ModeStrip.AbsoluteSize.X)

				if StripWidth < 1 then
					StripWidth = EstimateModeStripWidth()
				end

				ApplyActionRowTitleLabel(TitleLabel, config.Text or "Mode", ActionRowTitleRightInset + StripWidth + 4)
			end

			Object.Signals[#Object.Signals + 1] = ModeStrip:GetPropertyChangedSignal("AbsoluteSize"):Connect(SyncModeTitleLayout)
			Object.Signals[#Object.Signals + 1] = ModeLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(SyncModeTitleLayout)
	
			Object.SelectMode = function(_, modeName)
				if config.Locked or config.Options[modeName] then
					return
				end
	
				for optionName in config.Options do
					config.Options[optionName] = optionName == modeName
				end
	
				Object:UpdateAllSegments()
				Remember(ControlId(config), ChoiceValue(config, config.Options))

				task.spawn(config.Callback, modeName, true, config.Options)
			end

			Object.Get = function()
				return ChoiceValue(config, config.Options)
			end
	
			Object.UpdateAllSegments = function(_)
				for index = 1, #Object.ModeSegments do
					local Segment = Object.ModeSegments[index]
					local IsSelected = config.Options[Segment.Name] == true
					local TweenObject = Segment.TweenObject
	
					if IsSelected then
						TweenObject.SetProperty({
							BackgroundColor3 = AccentColor(),
							BackgroundTransparency = 0,
						})
						Segment.Stroke.Transparency = 1
					else
						TweenObject.SetProperty({
							BackgroundColor3 = ControlColor(),
							BackgroundTransparency = 0.82,
						})
						Segment.Stroke.Transparency = 0.65
					end

					TweenObject.RestoreProperty()

					Segment.Label.TextColor3 = IsSelected and Color3.fromRGB(255, 255, 255) or Theme.GetPalette().Muted
					Segment.Stroke.Color = Theme.GetPalette().SectionStroke
				end
			end

			Theme.Listen(function()
				Object:UpdateAllSegments()
			end)
	
			for order = 1, #ModeOrder do
				local ModeName = ModeOrder[order]
				local PlainMode = string.gsub(ModeName, "<.->", "")
				local TextWidth = math.clamp(#PlainMode * 7 + 20, 52, 88)

				local SegmentButton = Instance.new("ImageButton")
				SegmentButton.AutoButtonColor = false
				SegmentButton.ImageTransparency = 1
				SegmentButton.BackgroundColor3 = ControlColor()
				SegmentButton.BackgroundTransparency = 0.82
				SegmentButton.BorderSizePixel = 0
				SegmentButton.LayoutOrder = order
				SegmentButton.Size = UDim2.new(0, TextWidth, 0, ActionRowModeSegmentHeight)
				SegmentButton.Name = ModeName
				SegmentButton.Parent = ModeStrip
	
				local SegmentCorner = Instance.new("UICorner")
				SegmentCorner.CornerRadius = UDim.new(0, 4)
				SegmentCorner.Parent = SegmentButton
	
				local SegmentStroke = Instance.new("UIStroke")
				SegmentStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
				SegmentStroke.Color = Theme.GetPalette().SectionStroke
				SegmentStroke.Thickness = 1
				SegmentStroke.Transparency = 0.65
				SegmentStroke.Parent = SegmentButton
	
				local SegmentLabel = Instance.new("TextLabel")
				SegmentLabel.FontFace = Font.new("rbxasset://fonts/families/SourceSansPro.json", Enum.FontWeight.SemiBold, Enum.FontStyle.Normal)
				SegmentLabel.FontSize = Enum.FontSize.Size14
				SegmentLabel.Text = ModeName
				SegmentLabel.RichText = true
				SegmentLabel.TextColor3 = Theme.GetPalette().Muted
				SegmentLabel.TextScaled = true
				SegmentLabel.TextSize = 14
				SegmentLabel.TextWrap = true
				SegmentLabel.TextWrapped = true
				SegmentLabel.AnchorPoint = Vector2.new(0.5, 0.5)
				SegmentLabel.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
				SegmentLabel.BackgroundTransparency = 1
				SegmentLabel.BorderColor3 = Color3.fromRGB(0, 0, 0)
				SegmentLabel.BorderSizePixel = 0
				SegmentLabel.Position = UDim2.new(0.5, 0, 0.5, 0)
				SegmentLabel.Size = UDim2.new(1, -8, 0, 14)
				SegmentLabel.Parent = SegmentButton
	
				local TweenObject = CreateTween(SegmentButton)
				Theme.Note(SegmentButton, TweenObject)
				TweenObject.UpdateProperty({
					BackgroundColor3 = true,
					BackgroundTransparency = true,
				})
	
				Object.ModeSegments[#Object.ModeSegments + 1] = {
					Name = ModeName,
					Button = SegmentButton,
					Label = SegmentLabel,
					Stroke = SegmentStroke,
					TweenObject = TweenObject,
				}
	
				for _, signal in {
					ClickEvent(SegmentButton, function()
						if config.Locked then
							return
						end
	
						Object:SelectMode(ModeName)
					end),
				} do
					Object.Signals[#Object.Signals + 1] = signal
				end
			end

			task.defer(SyncModeTitleLayout)
	
			AttachActionLock(Object, config, TitleLabel, function()
				local instances = {}
	
				for index = 1, #Object.ModeSegments do
					instances[index] = Object.ModeSegments[index].Button
				end
	
				return instances
			end)
		end
	
		Object.CleanUp = function(_)
			Object:RemoveAction(References[1])
		end
	
		Object:UpdateAllSegments()

		Object.SetText = function(_, text)
			config.Text = text
			TitleLabel.Text = text
		end
	
		BindOwnHoverDescription(self, References[1], config)
		self:AddAction(References[1])
	
		return Object
	end

	local OpenMiniDropdown = nil

	Library.CreateMiniDropdown = function(self, config)
		config = config or {}

		if config.Options == nil then
			config.Options = config.Default or {}
		end

		ApplySavedChoice(config)

		local Object = setmetatable({ config = config }, self)
		Object.__index = Object

		table.insert(self.Actions, Object)

		local Parent = self.References["Actions"]
		local LabelObject = self
		local OptionHeight = 26
		local OptionGap = 2
		local MenuPad = 8
		local MaxHeight = config.MaxDropdownHeight or (OptionHeight * 7 + OptionGap * 6 + MenuPad)

		Object.ParentObject = self
		Object.Signals = {}
		Object.Threads = {}
		Object.Rows = {}
		Object.OptionSuffixes = {}
		Object.Offset = 40

		if type(config.Suffixes) == "table" then
			for option, suffix in next, config.Suffixes do
				if type(option) == "string" and type(suffix) == "string" and suffix ~= "" then
					Object.OptionSuffixes[option] = suffix
				end
			end
		end

		if type(config.StateKey) == "string" then
			if config.MultiSelect then
				local Saved = StateGet(config.StateKey, "SelectedOptions")

				if type(Saved) == "table" then
					local Count = #Saved

					if Count > 0 or next(Saved) == nil then
						local On = {}

						for index = 1, Count do
							local Name = Saved[index]

							if type(Name) == "string" then
								On[Name] = true
							end
						end

						for option in next, config.Options do
							config.Options[option] = On[option] == true
						end
					end
				end
			else
				local Saved = StateGet(config.StateKey, "SelectedOption")

				if type(Saved) == "string" and config.Options[Saved] ~= nil then
					for option in next, config.Options do
						config.Options[option] = option == Saved
					end
				end
			end
		end

		local Row = Instance.new("Frame")
		Row.Name = "ActionMiniDropdown"
		Row.BackgroundTransparency = 1
		Row.BorderSizePixel = 0
		Row.ClipsDescendants = false
		Row.LayoutOrder = ResolveActionsLayoutOrder(Object, config, Parent)
		Row.Size = UDim2.new(1, 0, 0, 40)
		Row.Visible = self.ParentObject.config.IsSelected
		Row.ZIndex = 2
		Row.Parent = Parent

		local TitleLabel = Instance.new("TextLabel")
		TitleLabel.Name = "Title"
		TitleLabel.BackgroundTransparency = 1
		TitleLabel.BorderSizePixel = 0
		TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
		TitleLabel.TextTruncate = Enum.TextTruncate.AtEnd
		TitleLabel.ZIndex = 3
		TitleLabel.Parent = Row

		local Chip = Instance.new("TextButton")
		Chip.Name = "Chip"
		Chip.AutoButtonColor = false
		Chip.Text = ""
		Chip.AnchorPoint = Vector2.new(1, 0.5)
		Chip.BackgroundColor3 = ControlColor()
		Chip.BackgroundTransparency = 0.6
		Chip.BorderSizePixel = 0
		Chip.Position = UDim2.new(1, -ActionRowTitleRightInset, 0.5, 0)
		Chip.Size = UDim2.fromOffset(96, 28)
		Chip.ZIndex = 3
		Chip.Parent = Row

		Theme.Bind(Chip, "Control")

		local ChipCorner = Instance.new("UICorner")
		ChipCorner.CornerRadius = UDim.new(0, 6)
		ChipCorner.Parent = Chip

		local ChipStroke = Instance.new("UIStroke")
		ChipStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		ChipStroke.Color = AccentColor()
		ChipStroke.Thickness = 1.5
		ChipStroke.Transparency = 1
		ChipStroke.Parent = Chip

		local ChipLabel = Instance.new("TextLabel")
		ChipLabel.Name = "Caption"
		ChipLabel.BackgroundTransparency = 1
		ChipLabel.FontFace = Font.new("rbxasset://fonts/families/SourceSansPro.json", Enum.FontWeight.SemiBold, Enum.FontStyle.Normal)
		ChipLabel.TextSize = 14
		ChipLabel.RichText = true
		ChipLabel.TextColor3 = Theme.GetPalette().Text
		ChipLabel.TextXAlignment = Enum.TextXAlignment.Left
		ChipLabel.TextTruncate = Enum.TextTruncate.AtEnd
		ChipLabel.AnchorPoint = Vector2.new(0, 0.5)
		ChipLabel.Position = UDim2.new(0, 10, 0.5, 0)
		ChipLabel.Size = UDim2.new(1, -30, 0, 16)
		ChipLabel.ZIndex = 4
		ChipLabel.Parent = Chip

		local Glyph = Instance.new("Frame")
		Glyph.Name = "Glyph"
		Glyph.BackgroundTransparency = 1
		Glyph.BorderSizePixel = 0
		Glyph.AnchorPoint = Vector2.new(1, 0.5)
		Glyph.Position = UDim2.new(1, -8, 0.5, 0)
		Glyph.Size = UDim2.fromOffset(12, 10)
		Glyph.ZIndex = 4
		Glyph.Parent = Chip

		local Bars = {}

		for index = 1, 3 do
			local Bar = Instance.new("Frame")
			Bar.BackgroundColor3 = Theme.GetPalette().Text
			Bar.BorderSizePixel = 0
			Bar.Size = UDim2.new(1, 0, 0, 1)
			Bar.Position = UDim2.new(0, 0, 0, (index - 1) * 4)
			Bar.ZIndex = 4
			Bar.Parent = Glyph

			local BarCorner = Instance.new("UICorner")
			BarCorner.CornerRadius = UDim.new(1, 0)
			BarCorner.Parent = Bar

			Bars[index] = Bar
		end

		local Menu = Instance.new("Frame")
		Menu.Name = "Menu"
		Menu.Visible = false
		Menu.AnchorPoint = Vector2.new(1, 0)
		Menu.BackgroundColor3 = Theme.GetPalette().Navigation
		Menu.BackgroundTransparency = 0
		Menu.BorderSizePixel = 0
		Menu.ClipsDescendants = true
		Menu.Position = UDim2.fromOffset(0, 0)
		Menu.Size = UDim2.fromOffset(160, OptionHeight + MenuPad)
		Menu.ZIndex = 50
		Menu.Active = true

		local MenuHost = LabelObject
		local MenuOverlay = nil

		while MenuHost do
			if MenuHost.ColorPickerOverlayGui then
				MenuOverlay = MenuHost.ColorPickerOverlayGui
				break
			end

			MenuHost = MenuHost.ParentObject
		end

		Menu.Parent = MenuOverlay or Row

		local MenuCorner = Instance.new("UICorner")
		MenuCorner.CornerRadius = UDim.new(0, 6)
		MenuCorner.Parent = Menu

		local MenuStroke = Instance.new("UIStroke")
		MenuStroke.Color = Theme.GetPalette().SectionStroke
		MenuStroke.Thickness = 1
		MenuStroke.Parent = Menu

		local HeaderHeight = 24

		local MenuHeader = Instance.new("TextLabel")
		MenuHeader.Name = "Header"
		MenuHeader.BackgroundTransparency = 1
		MenuHeader.FontFace = ChipLabel.FontFace
		MenuHeader.Text = config.Text or "Dropdown"
		MenuHeader.RichText = true
		MenuHeader.TextSize = 13
		MenuHeader.TextColor3 = Theme.GetPalette().Muted
		MenuHeader.TextXAlignment = Enum.TextXAlignment.Left
		MenuHeader.TextTruncate = Enum.TextTruncate.AtEnd
		MenuHeader.Position = UDim2.new(0, 10, 0, 6)
		MenuHeader.Size = UDim2.new(1, -20, 0, 16)
		MenuHeader.ZIndex = 7
		MenuHeader.Parent = Menu

		local Scroll = Instance.new("ScrollingFrame")
		Scroll.Name = "Options"
		Scroll.BackgroundTransparency = 1
		Scroll.BorderSizePixel = 0
		Scroll.Position = UDim2.new(0, 0, 0, HeaderHeight)
		Scroll.Size = UDim2.new(1, 0, 1, -HeaderHeight)
		Scroll.CanvasSize = UDim2.new()
		Scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
		Scroll.ScrollBarThickness = 3
		Scroll.VerticalScrollBarInset = Enum.ScrollBarInset.None
		Scroll.ScrollBarImageColor3 = Theme.GetPalette().Muted
		Scroll.ScrollingDirection = Enum.ScrollingDirection.Y
		Scroll.Active = true
		Scroll.ZIndex = 6
		Scroll.Parent = Menu

		local ScrollPad = Instance.new("UIPadding")
		ScrollPad.PaddingTop = UDim.new(0, 4)
		ScrollPad.PaddingBottom = UDim.new(0, 4)
		ScrollPad.PaddingLeft = UDim.new(0, 4)
		ScrollPad.PaddingRight = UDim.new(0, 4)
		ScrollPad.Parent = Scroll

		local List = Instance.new("UIListLayout")
		List.Padding = UDim.new(0, OptionGap)
		List.SortOrder = Enum.SortOrder.LayoutOrder
		List.Parent = Scroll

		Object.References = { Row, Chip, Menu }

		local Inside = function(gui, x, y)
			local Position = gui.AbsolutePosition
			local Size = gui.AbsoluteSize

			return x >= Position.X and x <= Position.X + Size.X and y >= Position.Y and y <= Position.Y + Size.Y
		end

		local SuffixFor = function(name)
			local Suffix = Object.OptionSuffixes[name]

			if type(Suffix) ~= "string" or Suffix == "" then
				return nil
			end

			return Suffix
		end

		local BuildOrder = function()
			local Seen = {}
			local Names = {}

			if type(config.Order) == "table" then
				for index = 1, #config.Order do
					local Name = config.Order[index]

					if type(Name) == "string" and config.Options[Name] ~= nil and not Seen[Name] then
						Seen[Name] = true
						Names[#Names + 1] = Name
					end
				end
			end

			local Rest = {}

			for name in next, config.Options do
				if type(name) == "string" and not Seen[name] then
					Rest[#Rest + 1] = name
				end
			end

			table.sort(Rest, function(a, b)
				return a:lower() < b:lower()
			end)

			for index = 1, #Rest do
				Names[#Names + 1] = Rest[index]
			end

			return Names
		end

		local Measure = function(text)
			local Plain = string.gsub(text, "<.->", "")
			local Ok, Width = pcall(function()
				return TextService:GetTextSize(Plain, 14, Enum.Font.SourceSansSemibold, Vector2.new(2000, 20)).X
			end)

			if Ok and type(Width) == "number" then
				return Width
			end

			return #text * 7
		end

		local ChipCaption = function()
			local Names = BuildOrder()
			local Selected = {}

			for index = 1, #Names do
				local Name = Names[index]

				if config.Options[Name] == true then
					Selected[#Selected + 1] = Name
				end
			end

			local Count = #Selected

			if Count == 0 then
				return "None"
			end

			if Count == 1 then
				return Selected[1]
			end

			local Joined = table.concat(Selected, ", ")

			if #Joined <= 22 then
				return Joined
			end

			return string.format("%d selected", Count)
		end

		local SyncTitle = function()
			ApplyActionRowTitleLabel(TitleLabel, config.Text or "Dropdown", ActionRowTitleRightInset + Chip.Size.X.Offset + 8)
			TitleLabel.TextColor3 = Theme.GetPalette().Text
		end

		local PaintChip = function()
			local Caption = ChipCaption()

			ChipLabel.Text = Caption
			Chip.Size = UDim2.fromOffset(math.clamp(Measure(Caption) + 40, 96, 200), 28)
			SyncTitle()
		end

		local ApplyTheme = function()
			local Palette = Theme.GetPalette()

			local Accent = AccentColor()

			Chip.BackgroundColor3 = Palette.Control
			Chip.BackgroundTransparency = 0.6
			ChipStroke.Color = Accent
			ChipStroke.Transparency = Menu.Visible and 0 or 1
			Menu.BackgroundColor3 = Palette.Navigation
			Menu.BackgroundTransparency = 0
			MenuStroke.Color = Palette.SectionStroke
			MenuHeader.TextColor3 = Palette.Muted
			TitleLabel.TextColor3 = Palette.Text
			ChipLabel.TextColor3 = Palette.Text
			Scroll.ScrollBarImageColor3 = Palette.Muted

			for index = 1, #Bars do
				Bars[index].BackgroundColor3 = Menu.Visible and Accent or Palette.Text
			end

			for index = 1, #Object.Rows do
				local Entry = Object.Rows[index]
				local Selected = config.Options[Entry.Name] == true

				Entry.Button.BackgroundColor3 = Accent
				Entry.Button.BackgroundTransparency = Selected and 0 or 1
				Entry.NameLabel.TextColor3 = Selected and Color3.fromRGB(255, 255, 255) or Palette.Text

				if Entry.SuffixLabel then
					Entry.SuffixLabel.TextColor3 = Selected and Color3.fromRGB(255, 255, 255) or Palette.Muted
				end
			end
		end

		local FitMenu = function(names)
			local Width = Chip.Size.X.Offset

			for index = 1, #names do
				local Name = names[index]
				local Suffix = SuffixFor(Name)
				local TextWidth = Measure(Name) + 36

				if Suffix then
					TextWidth += Measure(Suffix) + 12
				end

				if TextWidth > Width then
					Width = TextWidth
				end
			end

			Width = math.clamp(Width + 16, 148, 320)

			local Count = #names
			local Content = MenuPad + Count * OptionHeight + math.max(Count - 1, 0) * OptionGap
			local ListHeight = math.min(math.max(Content, OptionHeight + MenuPad), MaxHeight)
			local Height = HeaderHeight + ListHeight

			Menu.Size = UDim2.fromOffset(Width, Height)
			Scroll.ScrollingEnabled = Content > ListHeight + 1
		end

		local ClearRows = function()
			local Children = Scroll:GetChildren()

			for index = 1, #Children do
				local Child = Children[index]

				if Child.Name == "Option" then
					Child:Destroy()
				end
			end

			table.clear(Object.Rows)
		end

		local WriteSelection = function(name, enabled)
			if type(config.StateKey) ~= "string" then
				return
			end

			if not config.MultiSelect then
				if enabled then
					StateSet(config.StateKey, "SelectedOption", name)
				end

				return
			end

			local Names = BuildOrder()
			local Selected = {}

			for index = 1, #Names do
				local Option = Names[index]

				if config.Options[Option] == true then
					Selected[#Selected + 1] = Option
				end
			end

			StateSet(config.StateKey, "SelectedOptions", Selected)
		end

		local Fire = function(name, enabled)
			WriteSelection(name, enabled)

			if config.Callback then
				task.spawn(config.Callback, name, enabled, config.Options)
			end
		end

		local FollowMenu = nil

		local StopFollow = function()
			if FollowMenu then
				FollowMenu:Disconnect()
				FollowMenu = nil
			end
		end

		local PlaceMenu = function()
			local Camera = workspace.CurrentCamera
			local Viewport = Camera and Camera.ViewportSize or Vector2.new(1280, 720)
			local Pad = 8
			local Gap = 12
			local MaxWidth = math.max(120, Viewport.X - Pad * 2)
			local Width = math.min(Menu.Size.X.Offset, MaxWidth)
			local Height = Menu.Size.Y.Offset

			if Width ~= Menu.Size.X.Offset then
				Menu.Size = UDim2.fromOffset(Width, Height)
			end

			local Origin = Menu.Parent and Menu.Parent.AbsolutePosition or Vector2.zero
			local ChipPos = Chip.AbsolutePosition - Origin
			local ChipSize = Chip.AbsoluteSize
			local Right = ChipPos.X + ChipSize.X
			local Below = ChipPos.Y + ChipSize.Y + Gap
			local Above = ChipPos.Y - Height - Gap
			local Top = Below

			if Below + Height > Viewport.Y - Pad and Above >= Pad then
				Top = Above
			end

			if Right > Viewport.X - Pad then
				Right = Viewport.X - Pad
			end

			if Right - Width < Pad then
				Right = Pad + Width
			end
			Menu.AnchorPoint = Vector2.new(1, 0)
			Menu.Position = UDim2.fromOffset(Right, Top)
		end

		Object.CloseMenu = function(self)
			Menu.Visible = false
			StopFollow()
			ApplyTheme()

			if OpenMiniDropdown == self then
				OpenMiniDropdown = nil
			end
		end

		Object.OpenMenu = function(self)
			if config.Locked then
				return
			end

			if OpenMiniDropdown and OpenMiniDropdown ~= self and OpenMiniDropdown.CloseMenu then
				OpenMiniDropdown:CloseMenu()
			end

			Menu.Visible = true
			ApplyTheme()
			PlaceMenu()
			OpenMiniDropdown = self
			StopFollow()
			FollowMenu = RunService.PreRender:Connect(function()
				if not Menu.Visible or not Chip.Parent then
					StopFollow()
					return
				end

				PlaceMenu()
			end)
		end

		Object.Rebuild = function(_)
			local Names = BuildOrder()

			ClearRows()
			PaintChip()
			FitMenu(Names)

			for index = 1, #Names do
				local Name = Names[index]
				local Suffix = SuffixFor(Name)

				local Button = Instance.new("TextButton")
				Button.Name = "Option"
				Button.AutoButtonColor = false
				Button.Active = true
				Button.Text = ""
				Button.BackgroundColor3 = ControlColor()
				Button.BackgroundTransparency = 1
				Button.BorderSizePixel = 0
				Button.LayoutOrder = index
				Button.Size = UDim2.new(1, 0, 0, OptionHeight)
				Button.ZIndex = 7
				Button.Parent = Scroll

				local Corner = Instance.new("UICorner")
				Corner.CornerRadius = UDim.new(0, 4)
				Corner.Parent = Button

				local NameLabel = Instance.new("TextLabel")
				NameLabel.BackgroundTransparency = 1
				NameLabel.FontFace = ChipLabel.FontFace
				NameLabel.Text = Name
				NameLabel.RichText = true
				NameLabel.TextSize = 14
				NameLabel.TextXAlignment = Enum.TextXAlignment.Left
				NameLabel.TextTruncate = Enum.TextTruncate.AtEnd
				NameLabel.AnchorPoint = Vector2.new(0, 0.5)
				local NameWidth = Measure(Name)
				local SuffixWidth = Suffix and Measure(Suffix) or 0
				local Inner = math.max(Menu.Size.X.Offset - 28, 48)
				local NameBudget = Inner

				if Suffix then
					NameBudget = math.max(Inner - SuffixWidth - 8, 24)
				end

				NameWidth = math.min(NameWidth, NameBudget)

				NameLabel.Position = UDim2.new(0, 8, 0.5, 0)
				NameLabel.Size = UDim2.fromOffset(NameWidth, 16)
				NameLabel.ZIndex = 8
				NameLabel.Parent = Button

				local SuffixLabel = nil

				if Suffix then
					SuffixLabel = Instance.new("TextLabel")
					SuffixLabel.Name = "Suffix"
					SuffixLabel.BackgroundTransparency = 1
					SuffixLabel.FontFace = ChipLabel.FontFace
					SuffixLabel.Text = Suffix
					SuffixLabel.RichText = true
					SuffixLabel.TextSize = 14
					SuffixLabel.TextXAlignment = Enum.TextXAlignment.Left
					SuffixLabel.TextTruncate = Enum.TextTruncate.AtEnd
					SuffixLabel.AnchorPoint = Vector2.new(0, 0.5)
					SuffixLabel.Position = UDim2.new(0, 8 + NameWidth + 8, 0.5, 0)
					SuffixLabel.Size = UDim2.fromOffset(math.min(SuffixWidth, math.max(Inner - NameWidth - 8, 24)), 16)
					SuffixLabel.ZIndex = 8
					SuffixLabel.Parent = Button
				end

				Object.Rows[#Object.Rows + 1] = {
					Name = Name,
					Button = Button,
					NameLabel = NameLabel,
					SuffixLabel = SuffixLabel,
				}

				for _, signal in { ClickEvent(Button, function()
					if config.Locked then
						return
					end

					local Enabled = true

					if config.MultiSelect then
						Enabled = config.Options[Name] ~= true
						config.Options[Name] = Enabled
						ApplyTheme()
						PaintChip()
						Remember(ControlId(config), ChoiceValue(config, config.Options))
						Fire(Name, Enabled)
						return
					end

					for option in next, config.Options do
						config.Options[option] = option == Name
					end

					ApplyTheme()
					PaintChip()
					Object:CloseMenu()
					Remember(ControlId(config), ChoiceValue(config, config.Options))
					Fire(Name, true)
				end) } do
					Object.Signals[#Object.Signals + 1] = signal
				end
			end

			PaintChip()
			ApplyTheme()
		end

		Object.SetSelected = function(_, optionName, fireCallback)
			if config.Options[optionName] == nil then
				return
			end

			if not config.MultiSelect then
				for option in next, config.Options do
					config.Options[option] = option == optionName
				end
			else
				config.Options[optionName] = true
			end

			ApplyTheme()
			PaintChip()
			Remember(ControlId(config), ChoiceValue(config, config.Options))

			if fireCallback == false then
				WriteSelection(optionName, true)
				return
			end

			Fire(optionName, true)
		end

		Object.Get = function()
			return ChoiceValue(config, config.Options)
		end

		Object.UpdateOptions = function(_, newOptions, replace, suffixes)
			if type(newOptions) ~= "table" then
				return
			end

			local Clean = {}

			for name, enabled in next, newOptions do
				if type(name) == "string" and type(enabled) == "boolean" then
					Clean[name] = enabled
				end
			end

			if replace then
				for name in next, config.Options do
					if Clean[name] == nil then
						config.Options[name] = nil
					end
				end
			end

			for name, enabled in next, Clean do
				config.Options[name] = enabled
			end

			if type(suffixes) == "table" then
				if replace then
					table.clear(Object.OptionSuffixes)
				end

				for name, suffix in next, suffixes do
					if type(name) == "string" and type(suffix) == "string" and suffix ~= "" then
						Object.OptionSuffixes[name] = suffix
					end
				end
			end

			if type(config.StateKey) == "string" then
				if config.MultiSelect then
					local Saved = StateGet(config.StateKey, "SelectedOptions")

					if type(Saved) == "table" then
						local Count = #Saved

						if Count > 0 or next(Saved) == nil then
							local On = {}

							for index = 1, Count do
								local Name = Saved[index]

								if type(Name) == "string" then
									On[Name] = true
								end
							end

							for option in next, config.Options do
								config.Options[option] = On[option] == true
							end
						end
					end
				else
					local Saved = StateGet(config.StateKey, "SelectedOption")

					if type(Saved) == "string" and config.Options[Saved] ~= nil then
						for option in next, config.Options do
							config.Options[option] = option == Saved
						end
					end
				end
			end

			Object:Rebuild()
		end

		Object.SetText = function(_, text)
			config.Text = text
			MenuHeader.Text = text or "Dropdown"
			SyncTitle()
		end

		Object.CleanUp = function()
			Object:CloseMenu()
			LabelObject:RemoveAction(Row)
		end

		for _, signal in { ClickEvent(Chip, function()
			if config.Locked then
				return
			end

			if Menu.Visible then
				Object:CloseMenu()
				return
			end

			Object:OpenMenu()
		end) } do
			Object.Signals[#Object.Signals + 1] = signal
		end

		Object.Signals[#Object.Signals + 1] = UserInputService.InputBegan:Connect(function(input)
			if not Menu.Visible then
				return
			end

			if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then
				return
			end

			local Position = input.Position

			if Inside(Chip, Position.X, Position.Y) or Inside(Menu, Position.X, Position.Y) then
				return
			end

			Object:CloseMenu()
		end)

		Object.Signals[#Object.Signals + 1] = Row:GetPropertyChangedSignal("Visible"):Connect(function()
			if not Row.Visible then
				Object:CloseMenu()
			end
		end)

		local DisconnectTheme = Theme.Listen(ApplyTheme)

		Object.Signals[#Object.Signals + 1] = Row.Destroying:Connect(function()
			DisconnectTheme()

			if OpenMiniDropdown == Object then
				OpenMiniDropdown = nil
			end

			StopFollow()

			if Menu.Parent then
				Menu:Destroy()
			end
		end)

		AttachActionLock(Object, config, nil, function()
			return { Chip }
		end, Row)

		local BaseUpdateLockState = Object.UpdateLockState

		Object.UpdateLockState = function(self)
			if BaseUpdateLockState then
				BaseUpdateLockState(self)
			end

			if config.Locked then
				self:CloseMenu()
			end
		end

		Object:Rebuild()
		BindOwnHoverDescription(LabelObject, Row, config)
		LabelObject:AddAction(Row)

		return Object
	end

	Library.CreateSeparator = function(self, config)
		config = config or {}

		local Object = setmetatable({ config = config }, self)
		Object.__index = Object

		table.insert(self.Actions, Object)

		local Parent = self.References["Actions"]
		local ParagraphInsetX = 12
		local HorizontalMargin = 12

		local Row = Instance.new("Frame")
		Row.Name = "ActionSeparator"
		Row.Visible = self.ParentObject.config.IsSelected
		Row.BackgroundTransparency = 1
		Row.BorderSizePixel = 0
		Row.LayoutOrder = ResolveActionsLayoutOrder(Object, config, Parent)
		Row.Size = UDim2.new(1, 0, 0, 17)
		Row.Parent = Parent

		local Line = Instance.new("Frame")
		Line.Name = "Line"
		Line.AnchorPoint = Vector2.new(0, 0.5)
		Line.BackgroundColor3 = Theme.GetPalette().SectionStroke
		Theme.Listen(function()
			Line.BackgroundColor3 = Theme.GetPalette().SectionStroke
		end)
		Line.BackgroundTransparency = 0.1
		Line.BorderSizePixel = 0
		Line.Position = UDim2.new(0, ParagraphInsetX, 0.5, 0)
		Line.Size = UDim2.new(1, -(ParagraphInsetX + HorizontalMargin), 0, 1)
		Line.Parent = Row

		Object.ParentObject = self
		Object.References = { Row, Line }
		Object.Signals = {}
		Object.Threads = {}
		Object.Offset = 17

		Object.CleanUp = function()
			Object:RemoveAction(Row)
		end

		BindOwnHoverDescription(self, Row, config)
		self:AddAction(Row)

		if self.UpdateState then
			task.defer(self.UpdateState, self)
		end

		return Object
	end

	Library.CreateParagraph = function(self, config)
		config = config or {}

		local Object = setmetatable({ config = config }, self)
		Object.__index = Object

		table.insert(self.Actions, Object)

		local Parent = self.References["Actions"]
		local ParagraphInsetX = 12
		local HorizontalMargin = 12
		local ParagraphPaddingTop = 2
		local ParagraphPaddingBottom = 8

		local Row = Instance.new("Frame")
		Row.Name = "ActionParagraph"
		Row.Visible = self.ParentObject.config.IsSelected
		Row.BackgroundTransparency = 1
		Row.BorderSizePixel = 0
		Row.LayoutOrder = ResolveActionsLayoutOrder(Object, config, Parent)
		Row.Size = UDim2.new(1, 0, 0, 20)
		Row.Parent = Parent

		local Body = Instance.new("TextLabel")
		Body.Name = "Body"
		Body.FontFace = Font.new("rbxasset://fonts/families/SourceSansPro.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal)
		Body.Text = config.Text or config.Description or ""
		Body.RichText = true
		Body.TextColor3 = Theme.GetPalette().Muted
		Theme.Listen(function()
			Body.TextColor3 = Theme.GetPalette().Muted
		end)
		Body.TextSize = 14
		Body.TextWrapped = true
		Body.TextXAlignment = Enum.TextXAlignment.Left
		Body.TextYAlignment = Enum.TextYAlignment.Top
		Body.BackgroundTransparency = 1
		Body.BorderSizePixel = 0
		Body.Position = UDim2.new(0, ParagraphInsetX, 0, ParagraphPaddingTop)
		Body.Size = UDim2.new(1, -(ParagraphInsetX + HorizontalMargin), 0, 14)
		Body.Parent = Row

		Object.ParentObject = self
		Object.References = { Row, Body }
		Object.Signals = {}
		Object.Threads = {}
		Object.Offset = 20

		local LabelObject = self

		local SyncParagraphLayout = function()
			local TextHeight = Body.TextBounds.Y

			if TextHeight < 1 then
				TextHeight = 14
			end

			local Height = TextHeight + ParagraphPaddingTop + ParagraphPaddingBottom

			Row.Size = UDim2.new(1, 0, 0, Height)
			Body.Size = UDim2.new(1, -(ParagraphInsetX + HorizontalMargin), 0, TextHeight)
			Object.Offset = Height

			if LabelObject.UpdateState then
				LabelObject:UpdateState()
			end
		end

		Object.SetText = function(_, text)
			config.Text = text
			Body.Text = text
			task.defer(SyncParagraphLayout)
		end

		Object.CleanUp = function()
			Object:RemoveAction(Row)
		end

		Object.Signals[#Object.Signals + 1] = Body:GetPropertyChangedSignal("TextBounds"):Connect(SyncParagraphLayout)

		BindOwnHoverDescription(self, Row, config)
		self:AddAction(Row)
		task.defer(SyncParagraphLayout)

		return Object
	end
	
	Library.Destroy = function(self)
		local CleanUp = rawget(self, "CleanUp")
	
		if CleanUp then
			self:CleanUp()
		end
	
		local ObjectTable = rawget(self, "Actions") or rawget(self, "Labels") or rawget(self, "SectionOptions") or rawget(self, "Sections") or rawget(self, "Tabs") or rawget(self, "Windows")
	
		if ObjectTable then
			for _, object in ObjectTable do
				CleanUp = rawget(object, "CleanUp")
	
				if CleanUp then
					object:CleanUp()
				end
	
				object:Destroy()
			end
	
			table.clear(ObjectTable)
		end
	
		for _, signal in self.Signals do
			signal:Disconnect()
		end

		for _, reference in self.References do
			reference:Destroy()
		end
	
		for _, thread in self.Threads do
			pcall(task.cancel, thread)
		end

		if rawget(self, "Windows") then
			DisconnectInterfaceConnections()

			if Library.KeybindForceShutdown then
				Library.KeybindForceShutdown()
			end
		elseif Library.KeybindShutdownInputWhenIdle and self.References then
			Library.KeybindShutdownInputWhenIdle()
		end

		if rawget(self, "Windows") then
			table.clear(GlobalInstances)
		end
	
		table.clear(self.References)
		table.clear(self.Signals)
		table.clear(self.Threads)
	end

	do
		local KeybindStorageState = "Keybinds"
		local NotifyStorageState = "Notifies"
		local NotifyFlags = {}

		local KeybindIdleColor = ControlColor
		local KeybindActiveColor = AccentColor

		local KeybindListeningId = nil
		local KeybindBindingsById = {}
		local KeybindBindingsByKey = {}
		local KeybindInputConnection = nil
		local KeybindDisplayUpdaters = {}
		local KeybindPendingRegistry = {}
		local KeybindHotplugConnection = nil

		local AutoCastKeybindId = "Automation:Fishing:Auto Cast"
		local MenuToggleKeybindId = "Interface:Menu:Toggle"
		local MenuToggleKeybindDefault = Enum.KeyCode.RightControl

		local KeybindMouseTokens = {
			MouseButton1 = true,
			MouseButton2 = true,
			MouseButton3 = true,
		}

		Library.MenuToggleKeybindId = MenuToggleKeybindId

		local KeybindIsCastAutomationKey = function(keyName)
			return keyName == "ButtonR2" or keyName == "ButtonL2"
		end

		local KeybindRejectCastAutomationKey = function(id, keyName)
			if id ~= AutoCastKeybindId or not keyName then
				return keyName
			end

			if KeybindIsCastAutomationKey(keyName) then
				return nil
			end

			return keyName
		end

		local KeybindSupportsKeyCodeInput = function()
			if UserInputService.KeyboardEnabled or UserInputService.GamepadEnabled then
				return true
			end

			return false
		end

		local KeybindInputHasKeyCode = function(input)
			local KeyCode = input.KeyCode

			return KeyCode ~= nil and KeyCode ~= Enum.KeyCode.Unknown
		end

		local KeybindIsMouseToken = function(name)
			return type(name) == "string" and KeybindMouseTokens[name] == true
		end

		local KeybindInputToken = function(input)
			local InputType = input.UserInputType

			if KeybindMouseTokens[InputType.Name] then
				return InputType.Name
			end

			if not KeybindInputHasKeyCode(input) then
				return nil
			end

			return input.KeyCode.Name
		end

		local KeybindIsClearKey = function(keyCode)
			return keyCode == Enum.KeyCode.Backspace
				or keyCode == Enum.KeyCode.Delete
				or keyCode == Enum.KeyCode.Return
				or keyCode == Enum.KeyCode.KeypadEnter
		end

		local KeybindKeyCodeToName = function(keyCode)
			if typeof(keyCode) ~= "EnumItem" then
				return nil
			end

			return keyCode.Name
		end

		local KeybindNameToKeyCode = function(name)
			if type(name) ~= "string" or name == "" then
				return nil
			end

			local KeyCode = Enum.KeyCode[name]

			if KeyCode then
				return KeyCode
			end

			return nil
		end

		local KeybindFormatDisplayName = function(keyName)
			if not keyName then
				return "-"
			end

			if keyName == "MouseButton1" then
				return "M1"
			end

			if keyName == "MouseButton2" then
				return "RMB"
			end

			if keyName == "MouseButton3" then
				return "M3"
			end

			if keyName == "RightControl" or keyName == "LeftControl" then
				return keyName:gsub("Control", "Ctrl")
			end

			local Display = keyName:gsub("^Left", ""):gsub("^Right", "R")

			if #Display > 6 then
				return Display:sub(1, 5)
			end

			return Display
		end

		local KeybindEnsureControlStrip = function(actionFrame, inputBox, controlWidth)
			local Strip = actionFrame:FindFirstChild("KeybindStrip")

			if not Strip then
				Strip = Instance.new("Frame")
				Strip.Name = "KeybindStrip"
				Strip.AnchorPoint = Vector2.new(1, 0.5)
				Strip.AutomaticSize = Enum.AutomaticSize.X
				Strip.BackgroundTransparency = 1
				Strip.BorderSizePixel = 0
				Strip.Position = UDim2.new(1, -12, 0.5, 0)
				Strip.Size = UDim2.new(0, 0, 1, 0)

				local Layout = Instance.new("UIListLayout")
				Layout.FillDirection = Enum.FillDirection.Horizontal
				Layout.HorizontalAlignment = Enum.HorizontalAlignment.Right
				Layout.VerticalAlignment = Enum.VerticalAlignment.Center
				Layout.Padding = UDim.new(0, 6)
				Layout.SortOrder = Enum.SortOrder.LayoutOrder
				Layout.Parent = Strip

				Strip.Parent = actionFrame
			end

			if inputBox.Parent ~= Strip then
				inputBox.Parent = Strip
				inputBox.LayoutOrder = 2
				inputBox.AnchorPoint = Vector2.new(0, 0.5)
				inputBox.Position = UDim2.new(0, 0, 0.5, 0)
				inputBox.Size = UDim2.new(0, controlWidth, 1, 0)
			end

			return Strip
		end

		local KeybindNormalizeKeyName = function(keyName)
			if keyName == nil or keyName == false then
				return nil
			end

			if type(keyName) ~= "string" then
				return nil
			end

			if keyName == "" then
				return nil
			end

			if KeybindNameToKeyCode(keyName) or KeybindIsMouseToken(keyName) then
				return keyName
			end

			return nil
		end

		local KeybindResolveDefaultKeyName = function(option)
			if option == nil or option == false or option == true then
				return nil
			end

			if typeof(option) == "EnumItem" then
				if option.EnumType == Enum.KeyCode then
					return KeybindNormalizeKeyName(KeybindKeyCodeToName(option))
				end

				if option.EnumType == Enum.UserInputType and KeybindMouseTokens[option.Name] then
					return KeybindNormalizeKeyName(option.Name)
				end
			end

			if type(option) == "string" then
				return KeybindNormalizeKeyName(option)
			end

			return nil
		end

		local KeybindIsCleared = function(raw)
			return raw == false
		end

		local KeybindResolveEffectiveKeyName = function(id, keybindOption)
			local Raw = StateGet(KeybindStorageState, id)

			if Raw == nil then
				Raw = Recall("Keybind:" .. id)
			end

			if KeybindIsCleared(Raw) then
				return nil
			end

			local Saved = KeybindRejectCastAutomationKey(id, KeybindNormalizeKeyName(Raw))

			if Saved then
				return Saved
			end

			return KeybindRejectCastAutomationKey(id, KeybindResolveDefaultKeyName(keybindOption))
		end

		local KeybindRebuildKeyMap = function()
			table.clear(KeybindBindingsByKey)

			for _, Binding in KeybindBindingsById do
				local KeyName = Binding.KeyName

				if not KeyName then
					continue
				end

				if not KeybindNameToKeyCode(KeyName) and not KeybindIsMouseToken(KeyName) then
					continue
				end

				local List = KeybindBindingsByKey[KeyName]

				if not List then
					List = {}
					KeybindBindingsByKey[KeyName] = List
				end

				List[#List + 1] = Binding
			end
		end

		local KeybindRefreshDisplays = function()
			for index = 1, #KeybindDisplayUpdaters do
				KeybindDisplayUpdaters[index]()
			end
		end

		Theme.Listen(KeybindRefreshDisplays)

		local KeybindSetKeyName = function(id, keyName)
			keyName = KeybindRejectCastAutomationKey(id, KeybindNormalizeKeyName(keyName))

			if keyName then
				for bindId, Binding in KeybindBindingsById do
					if bindId == id then
						continue
					end

					if Binding.KeyName ~= keyName then
						continue
					end

					Binding.KeyName = nil
					StateSet(KeybindStorageState, bindId, false)
					Remember("Keybind:" .. bindId, false)
				end

				StateSet(KeybindStorageState, id, keyName)
				Remember("Keybind:" .. id, keyName)
			else
				StateSet(KeybindStorageState, id, false)
				Remember("Keybind:" .. id, false)
			end

			local Binding = KeybindBindingsById[id]

			if Binding then
				Binding.KeyName = keyName
			end

			KeybindRebuildKeyMap()
			KeybindRefreshDisplays()
		end

		local KeybindSetKey = function(id, keyCode)
			KeybindSetKeyName(id, KeybindKeyCodeToName(keyCode))
		end

		local KeybindSetListening = function(id)
			KeybindListeningId = id
			KeybindRefreshDisplays()
		end

		local KeybindEnsureInput = function()
			if KeybindInputConnection then
				return
			end

			KeybindInputConnection = TrackInterfaceConnection(UserInputService.InputBegan:Connect(function(input)
				if KeybindInputGuard.IsChatInputFocused() then
					return
				end

				if UserInputService:GetFocusedTextBox() then
					return
				end

				local Token = KeybindInputToken(input)

				if not Token then
					return
				end

				if KeybindListeningId then
					local ListenId = KeybindListeningId
					local KeyCode = input.KeyCode

					KeybindSetListening(nil)

					if KeybindIsClearKey(KeyCode) then
						KeybindSetKey(ListenId, nil)
					elseif KeyCode == Enum.KeyCode.Escape then
						-- cancel
					elseif KeybindIsMouseToken(Token) then
						KeybindSetKeyName(ListenId, Token)
					elseif KeybindInputHasKeyCode(input) then
						KeybindSetKey(ListenId, KeyCode)
					end

					return
				end

				if KeybindInputGuard.IsSuppressed() and (Token == "ButtonR2" or Token == "ButtonL2") then
					return
				end

				local List = KeybindBindingsByKey[Token]

				if not List then
					return
				end

				for index = 1, #List do
					List[index].Fire()
				end
			end))
		end

		local KeybindApplyChipStyle = function(chip, label, stroke, keyName, listening)
			local Palette = Theme.GetPalette()

			stroke.Color = Palette.SectionStroke

			if listening then
				chip.BackgroundColor3 = KeybindActiveColor()
				chip.BackgroundTransparency = 0.35
				stroke.Transparency = 0.4
				label.Text = "..."
				label.TextColor3 = Color3.fromRGB(255, 255, 255)
				return
			end

			if keyName then
				chip.BackgroundColor3 = KeybindIdleColor()
				chip.BackgroundTransparency = 0.78
				stroke.Transparency = 0.55
				label.Text = KeybindFormatDisplayName(keyName)
				label.TextColor3 = Color3.fromRGB(255, 255, 255)
				return
			end

			chip.BackgroundColor3 = KeybindIdleColor()
			chip.BackgroundTransparency = 0.88
			stroke.Transparency = 0.72
			label.Text = "-"
			label.TextColor3 = Palette.Muted
		end

		local KeybindCreateChip = function(parent, layoutOrder, displayText)
			local TextWidth = math.clamp(#displayText * 7 + 16, 30, 44)

			local Chip = Instance.new("ImageButton")
			Chip.AutoButtonColor = false
			Chip.ImageTransparency = 1
			Chip.BackgroundColor3 = KeybindIdleColor()
			Chip.BackgroundTransparency = 0.88
			Chip.BorderSizePixel = 0
			Chip.LayoutOrder = layoutOrder
			Chip.Size = UDim2.new(0, TextWidth, 0.800000011920929, 0)
			Chip.Parent = parent

			local Corner = Instance.new("UICorner")
			Corner.CornerRadius = UDim.new(0, 4)
			Corner.Parent = Chip

			local Stroke = Instance.new("UIStroke")
			Stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			Stroke.Color = Theme.GetPalette().SectionStroke
			Stroke.Thickness = 1
			Stroke.Transparency = 0.72
			Stroke.Parent = Chip

			local Label = Instance.new("TextLabel")
			Label.FontFace = Font.new("rbxasset://fonts/families/SourceSansPro.json", Enum.FontWeight.SemiBold, Enum.FontStyle.Normal)
			Label.FontSize = Enum.FontSize.Size14
			Label.Text = displayText
			Label.TextColor3 = Theme.GetPalette().Muted
			Label.TextScaled = true
			Label.TextSize = 14
			Label.BackgroundTransparency = 1
			Label.BorderSizePixel = 0
			Label.AnchorPoint = Vector2.new(0.5, 0.5)
			Label.Position = UDim2.new(0.5, 0, 0.5, 0)
			Label.Size = UDim2.new(1, -8, 0, 14)
			Label.ZIndex = 2
			Label.Parent = Chip

			return Chip, Label, Stroke
		end

		local KeybindRegisterBinding = function(id, fire, keyName)
			keyName = KeybindNormalizeKeyName(keyName)

			KeybindBindingsById[id] = {
				Id = id,
				KeyName = keyName,
				Fire = fire,
			}

			if keyName then
				for bindId, Binding in KeybindBindingsById do
					if bindId == id then
						continue
					end

					if Binding.KeyName ~= keyName then
						continue
					end

					Binding.KeyName = nil
					StateSet(KeybindStorageState, bindId, false)
				end

				StateSet(KeybindStorageState, id, keyName)
			end

			KeybindRebuildKeyMap()
			KeybindEnsureInput()
		end

		local KeybindRemoveDisplayUpdater = function(updater)
			for index = #KeybindDisplayUpdaters, 1, -1 do
				if KeybindDisplayUpdaters[index] == updater then
					table.remove(KeybindDisplayUpdaters, index)
					return
				end
			end
		end

		local KeybindDisconnectHotplug = function()
			if not KeybindHotplugConnection then
				return
			end

			for Index = 1, #KeybindHotplugConnection do
				KeybindHotplugConnection[Index]:Disconnect()
			end

			KeybindHotplugConnection = nil
		end

		local KeybindShutdownInputWhenIdle = function()
			if next(KeybindBindingsById) then
				return
			end

			if KeybindInputConnection then
				KeybindInputConnection:Disconnect()
				KeybindInputConnection = nil
			end

			KeybindDisconnectHotplug()
			KeybindListeningId = nil
		end

		local KeybindForceShutdown = function()
			table.clear(KeybindBindingsById)
			table.clear(KeybindBindingsByKey)

			if KeybindInputConnection then
				KeybindInputConnection:Disconnect()
				KeybindInputConnection = nil
			end

			KeybindDisconnectHotplug()
			KeybindListeningId = nil
		end

		local KeybindUnregisterBinding = function(id)
			KeybindBindingsById[id] = nil
			KeybindRebuildKeyMap()

			if KeybindListeningId == id then
				KeybindSetListening(nil)
			end

			KeybindShutdownInputWhenIdle()
		end

		local FindNotifyWindow = function(object)
			local Current = object

			while type(Current) == "table" do
				local References = rawget(Current, "References")

				if rawget(Current, "Notifications") and type(References) == "table" and References["Notifications"] then
					return Current
				end

				Current = rawget(Current, "ParentObject")
			end
		end

		local NotifyFeatureState = function(object)
			local Config = object.config

			if not Config or Config.Locked then
				return
			end

			local Window = FindNotifyWindow(object)

			if not Window then
				return
			end

			local Name = Config.Text

			if type(Name) ~= "string" or Name == "" then
				Name = "Feature"
			end

			Window:CreateNotification({
				Title = Name,
				Description = Config.State == true and "Enabled" or "Disabled",
				Duration = 3,
			})
		end

		local NotifyApplyStyle = function(button, icon, stroke, enabled)
			local Palette = Theme.GetPalette()

			button.BackgroundColor3 = KeybindIdleColor()

			if enabled then
				button.BackgroundTransparency = 0.55
				stroke.Color = KeybindActiveColor()
				stroke.Transparency = 0.05
				icon.ImageColor3 = Color3.fromRGB(255, 255, 255)
				return
			end

			button.BackgroundTransparency = 0.88
			stroke.Color = Palette.SectionStroke
			stroke.Transparency = 0.45
			icon.ImageColor3 = Palette.Muted
		end

		local NotifyCreateButton = function(parent)
			local Button = Instance.new("ImageButton")
			Button.Name = "NotifyToggle"
			Button.AutoButtonColor = false
			Button.ImageTransparency = 1
			Button.BackgroundColor3 = KeybindIdleColor()
			Button.BackgroundTransparency = 0.88
			Button.BorderSizePixel = 0
			Button.LayoutOrder = 0
			Button.Size = UDim2.new(0, 32, 0.8, 0)
			Button.Parent = parent

			local Corner = Instance.new("UICorner")
			Corner.CornerRadius = UDim.new(0, 6)
			Corner.Parent = Button

			local Stroke = Instance.new("UIStroke")
			Stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			Stroke.Thickness = 1
			Stroke.Parent = Button

			local Icon = Instance.new("ImageLabel")
			Icon.Name = "Icon"
			Icon.Active = false
			Icon.BackgroundTransparency = 1
			Icon.BorderSizePixel = 0
			Icon.AnchorPoint = Vector2.new(0.5, 0.5)
			Icon.Position = UDim2.fromScale(0.5, 0.5)
			Icon.Size = UDim2.fromOffset(16, 16)
			Icon.ImageContent = Content.fromUri(MenuIcons.Notification)
			Icon.ZIndex = 2
			Icon.Parent = Button

			return Button, Icon, Stroke
		end

		local KeybindAttachAction = function(id, object, keybindOption, actionFrame, inputBox, controlWidth, titleLabel, fire, withNotify)
			local Config = object.config

			if not actionFrame then
				return
			end

			local KeyName = KeybindResolveEffectiveKeyName(id, keybindOption)
			local Strip = KeybindEnsureControlStrip(actionFrame, inputBox, controlWidth)
			local ChipButton, ChipLabel, ChipStroke = KeybindCreateChip(Strip, 1, KeybindFormatDisplayName(KeyName))
			local NotifyButton = nil
			local NotifyIcon = nil
			local NotifyStroke = nil

			if withNotify then
				if NotifyFlags[id] == nil then
					NotifyFlags[id] = StateGet(NotifyStorageState, id) == true
				end

				NotifyButton, NotifyIcon, NotifyStroke = NotifyCreateButton(Strip)
				NotifyApplyStyle(NotifyButton, NotifyIcon, NotifyStroke, NotifyFlags[id] == true)

				object.ReportEnabled = function()
					if NotifyFlags[id] ~= true then
						return
					end

					NotifyFeatureState(object)
				end
			end

			local SyncKeybindTitleLayout = function()
				if not titleLabel then
					return
				end

				local StripWidth = LayoutOffset(Strip, Strip.AbsoluteSize.X)

				if StripWidth < 1 then
					StripWidth = controlWidth + (withNotify and 82 or 44)
				end

				titleLabel.Size = ActionRowTitleSize(ActionRowTitleRightInset + StripWidth)
			end

			local UpdateDisplay = function()
				local BoundName = KeybindBindingsById[id] and KeybindBindingsById[id].KeyName
				local Listening = KeybindListeningId == id

				KeybindApplyChipStyle(ChipButton, ChipLabel, ChipStroke, BoundName, Listening)

				if NotifyButton then
					NotifyApplyStyle(NotifyButton, NotifyIcon, NotifyStroke, NotifyFlags[id] == true)
				end

				local DisplayName = Listening and "..." or KeybindFormatDisplayName(BoundName)
				local TextWidth = math.clamp(#DisplayName * 7 + 16, 30, 44)

				ChipButton.Size = UDim2.new(0, TextWidth, 0.800000011920929, 0)
				task.defer(SyncKeybindTitleLayout)
			end

			KeybindDisplayUpdaters[#KeybindDisplayUpdaters + 1] = UpdateDisplay

			Strip:GetPropertyChangedSignal("AbsoluteSize"):Connect(SyncKeybindTitleLayout)
			SyncKeybindTitleLayout()

			KeybindRegisterBinding(id, fire, KeyName)
			UpdateDisplay()

			ChipButton.MouseButton1Click:Connect(function()
				if Config.Locked then
					return
				end

				if KeybindListeningId == id then
					KeybindSetListening(nil)
					UpdateDisplay()
					return
				end

				KeybindSetListening(id)
				UpdateDisplay()
			end)

			if NotifyButton then
				NotifyButton.MouseButton1Click:Connect(function()
					if Config.Locked then
						return
					end

					local Enabled = NotifyFlags[id] ~= true

					NotifyFlags[id] = Enabled
					StateSet(NotifyStorageState, id, Enabled)
					UpdateDisplay()

					if Enabled and Config.State == true and object.ReportEnabled then
						object.ReportEnabled()
					end
				end)
			end

			local OriginalUpdateLock = object.UpdateLockState

			object.UpdateLockState = function(self)
				if OriginalUpdateLock then
					OriginalUpdateLock(self)
				end

				ChipButton.Interactable = not Config.Locked

				if NotifyButton then
					NotifyButton.Interactable = not Config.Locked
				end
			end

			object:UpdateLockState()

			local OriginalCleanUp = object.CleanUp

			object.CleanUp = function(self)
				KeybindRemoveDisplayUpdater(UpdateDisplay)
				KeybindUnregisterBinding(id)

				if OriginalCleanUp then
					OriginalCleanUp(self)
				end
			end
		end

		local KeybindTryAttachPending = function()
			if not KeybindSupportsKeyCodeInput() then
				return
			end

			for id, Entry in KeybindPendingRegistry do
				if KeybindBindingsById[id] then
					continue
				end

				local Object = Entry.Object
				local References = Object and Object.References

				if not References then
					continue
				end

				if Entry.Index == "CreateToggle" then
					local Config = Object.config

					KeybindAttachAction(id, Object, Entry.KeybindOption, References["ActionToggle"], References["InputBox_3"], 30, References["TextLabel_5"], function()
						if Config.Locked then
							return
						end

						Config.State = not Config.State
						Object:UpdateState()

						if Object.ReportEnabled then
							Object.ReportEnabled()
						end

						if Config.Callback then
							task.spawn(Config.Callback, Config.State)
						end
					end, true)
				elseif Entry.Index == "CreateButton" then
					local Config = Object.config

					KeybindAttachAction(id, Object, Entry.KeybindOption, References["ActionButton"], References["InputBox_2"], 97, References["TextLabel_3"], function()
						if Config.Locked then
							return
						end

						if Object.Updated then
							Object:Updated()
						end

						if Config.Callback then
							task.spawn(Config.Callback)
						end
					end)
				end
			end
		end

		local KeybindEnsureHotplugListener = function()
			if KeybindHotplugConnection then
				return
			end

			KeybindHotplugConnection = {
				TrackInterfaceConnection(UserInputService:GetPropertyChangedSignal("KeyboardEnabled"):Connect(KeybindTryAttachPending)),
				TrackInterfaceConnection(UserInputService:GetPropertyChangedSignal("GamepadEnabled"):Connect(KeybindTryAttachPending)),
			}
		end

		Library.KeybindShutdownInputWhenIdle = KeybindShutdownInputWhenIdle
		Library.KeybindForceShutdown = KeybindForceShutdown
		Library.KeybindInputAvailable = KeybindSupportsKeyCodeInput

		Library.ApplySavedKeybind = function(id, keyName)
			if type(id) ~= "string" then
				return
			end

			KeybindSetKeyName(id, keyName)
		end

		Library.ApplySavedNotify = function(id, enabled)
			if type(id) ~= "string" then
				return
			end

			NotifyFlags[id] = enabled == true
			StateSet(NotifyStorageState, id, NotifyFlags[id])
			KeybindRefreshDisplays()
		end

		Library.EnsureMenuToggleKeybind = function(_self, window)
			if not window then
				return
			end

			local Fire = function()
				if window.Updated then
					window:Updated()
				end
			end

			local KeyName = KeybindResolveEffectiveKeyName(MenuToggleKeybindId, MenuToggleKeybindDefault)
			local Binding = KeybindBindingsById[MenuToggleKeybindId]

			if Binding then
				Binding.Fire = Fire
				Binding.KeyName = KeyName
			else
				KeybindRegisterBinding(MenuToggleKeybindId, Fire, KeyName)
			end

			KeybindRebuildKeyMap()
			KeybindEnsureHotplugListener()

			if window.SetMenuKeyHint and not window.MenuHintBound then
				window.MenuHintBound = true

				local UpdateHint = function()
					local Bound = KeybindBindingsById[MenuToggleKeybindId]
					local BoundName = Bound and Bound.KeyName

					if not BoundName then
						BoundName = KeybindKeyCodeToName(MenuToggleKeybindDefault)
					end

					window:SetMenuKeyHint(KeybindFormatDisplayName(BoundName))
				end

				KeybindDisplayUpdaters[#KeybindDisplayUpdaters + 1] = UpdateHint
				UpdateHint()
			end
		end

		Library.MountMenuToggleSettingsRow = function(_self, rowParent)
			if not rowParent then
				return
			end

			local KeyName = KeybindResolveEffectiveKeyName(MenuToggleKeybindId, MenuToggleKeybindDefault)

			local ChipHost = Instance.new("Frame")
			ChipHost.BackgroundTransparency = 1
			ChipHost.BorderSizePixel = 0
			ChipHost.Size = UDim2.fromOffset(48, 40)
			ChipHost.LayoutOrder = 2
			ChipHost.ZIndex = 10
			ChipHost.Parent = rowParent

			local ChipButton, ChipLabel, ChipStroke = KeybindCreateChip(ChipHost, 1, KeybindFormatDisplayName(KeyName))
			ChipButton.AnchorPoint = Vector2.new(1, 0.5)
			ChipButton.Position = UDim2.new(1, 0, 0.5, 0)

			local UpdateDisplay = function()
				local Binding = KeybindBindingsById[MenuToggleKeybindId]
				local BoundName = Binding and Binding.KeyName
				local Listening = KeybindListeningId == MenuToggleKeybindId

				KeybindApplyChipStyle(ChipButton, ChipLabel, ChipStroke, BoundName, Listening)

				local DisplayName = Listening and "..." or KeybindFormatDisplayName(BoundName)
				local TextWidth = math.clamp(#DisplayName * 7 + 16, 30, 44)

				ChipButton.Size = UDim2.new(0, TextWidth, 0.800000011920929, 0)
			end

			KeybindDisplayUpdaters[#KeybindDisplayUpdaters + 1] = UpdateDisplay
			UpdateDisplay()

			ChipButton.MouseButton1Click:Connect(function()
				if KeybindListeningId == MenuToggleKeybindId then
					KeybindSetListening(nil)
					UpdateDisplay()
					return
				end

				KeybindSetListening(MenuToggleKeybindId)
				UpdateDisplay()
			end)
		end

		Library.AttachKeybind = function(id, index, object, keybindOption)
			if keybindOption == nil or keybindOption == false then
				return
			end

			KeybindPendingRegistry[id] = {
				Id = id,
				Index = index,
				Object = object,
				KeybindOption = keybindOption,
			}

			KeybindEnsureHotplugListener()

			if not KeybindSupportsKeyCodeInput() then
				return
			end

			KeybindTryAttachPending()
		end

		Save.ResetWindow = function(window)
			local Listeners = Save.ResetListeners

			for index = 1, #Listeners do
				pcall(Listeners[index])
			end

			local FactoryValue = function(config)
				if type(config) ~= "table" then
					return nil
				end

				if config.FactoryDefault ~= nil then
					return config.FactoryDefault
				end

				return config.Default
			end

			local ResetMode = function(action)
				local Config = action.config

				if type(Config) ~= "table" or type(Config.Options) ~= "table" then
					return
				end

				local Factory = FactoryValue(Config)
				local Selected = nil

				for name in Config.Options do
					local On = type(Factory) == "table" and Factory[name] == true

					Config.Options[name] = On

					if On and not Selected then
						Selected = name
					end
				end

				if type(action.UpdateAllSegments) == "function" then
					action:UpdateAllSegments()
				end

				Remember(ControlId(Config), ChoiceValue(Config, Config.Options))

				if Config.Callback then
					task.spawn(Config.Callback, Selected, true, Config.Options)
				end
			end

			local ResetDropdown = function(action)
				local Config = action.config

				if type(Config) ~= "table" or type(action.ConfigOptions) ~= "table" then
					return
				end

				local Factory = FactoryValue(Config)
				local Selected = nil

				if type(Factory) == "table" then
					for name, enabled in Factory do
						if enabled == true and action.ConfigOptions[name] ~= nil then
							Selected = name
							break
						end
					end
				end

				if Config.MultiSelect == true then
					if type(action.UpdateAllState) == "function" then
						action:UpdateAllState(false)
					end

					if type(Factory) == "table" then
						for name, enabled in Factory do
							if enabled == true and type(action.SetSelected) == "function" then
								action:SetSelected(name, true)
							end
						end
					end
				elseif Selected and type(action.SetSelected) == "function" then
					action:SetSelected(Selected, true)
				elseif type(action.UpdateAllState) == "function" then
					action:UpdateAllState(false)
				end

				if type(Config.FactoryState) == "boolean" then
					Config.State = Config.FactoryState

					if type(action.UpdateToggleState) == "function" then
						action:UpdateToggleState()
					end

					if Config.Callback then
						task.spawn(Config.Callback, "__toggle", Config.State, action.ConfigOptions)
					end
				end

				Remember(ControlId(Config), ChoiceValue(Config, action.ConfigOptions))
			end

			local ResetMini = function(action)
				local Config = action.config

				if type(Config) ~= "table" or type(Config.Options) ~= "table" then
					return
				end

				local Factory = FactoryValue(Config)
				local Selected = nil
				local SelectedNames = {}

				for name in Config.Options do
					local On = type(Factory) == "table" and Factory[name] == true

					Config.Options[name] = On

					if not On then
						continue
					end

					SelectedNames[#SelectedNames + 1] = name

					if not Selected then
						Selected = name
					end
				end

				if type(Config.StateKey) == "string" then
					if Config.MultiSelect == true then
						StateSet(Config.StateKey, "SelectedOptions", SelectedNames)
					else
						StateSet(Config.StateKey, "SelectedOption", Selected)
					end
				end

				if type(action.CloseMenu) == "function" then
					action:CloseMenu()
				end

				if type(action.Rebuild) == "function" then
					action:Rebuild()
				end

				Remember(ControlId(Config), ChoiceValue(Config, Config.Options))

				if Config.Callback then
					task.spawn(Config.Callback, Selected, Selected ~= nil)
				end
			end

			local ResetToggle = function(action)
				local Factory = FactoryValue(action.config)

				action:SetState(Factory == true)
			end

			local ResetSlider = function(action)
				local Config = action.config
				local Min = Config.Min or 0
				local Max = Config.Max or 100
				local Increment = Config.Increment or 1
				local Value = FactoryValue(Config)

				if type(Value) ~= "number" then
					Value = Min
				end

				if Increment > 0 then
					Value = Min + math.round((Value - Min) / Increment) * Increment
				end

				action:SetValue(math.clamp(Value, Min, Max), true)
			end

			local ResetColor = function(action)
				local Value = FactoryValue(action.config)

				if typeof(Value) ~= "Color3" then
					Value = ColorRgb.UnpackRgb(Value, Color3.fromRGB(255, 255, 255))
				end

				action:SetValue(Value, true)
			end

			local ResetInput = function(action)
				action:SetValue(FactoryValue(action.config), true)
			end

			local VisitAction = function(action)
				if type(action) ~= "table" then
					return
				end

				if type(action.SelectMode) == "function" then
					ResetMode(action)
					return
				end

				if type(action.DropdownOptions) == "table" then
					ResetDropdown(action)
					return
				end

				if type(action.SetSelected) == "function" and type(action.SetState) ~= "function" then
					ResetMini(action)
					return
				end

				if type(action.SetState) == "function" then
					ResetToggle(action)
					return
				end

				if type(action._SyncHsvFromColor) == "function" then
					ResetColor(action)
					return
				end

				local Config = action.config

				if type(action.SetValue) == "function" and type(Config) == "table" and Config.Min ~= nil then
					ResetSlider(action)
					return
				end

				if type(action.SetValue) == "function" then
					ResetInput(action)
				end
			end

			local Tabs = window and window.Tabs

			if type(Tabs) == "table" then
				for tabIndex = 1, #Tabs do
					local Sections = Tabs[tabIndex] and Tabs[tabIndex].Sections

					if type(Sections) ~= "table" then
						continue
					end

					for sectionIndex = 1, #Sections do
						local SectionOptions = Sections[sectionIndex] and Sections[sectionIndex].SectionOptions

						if type(SectionOptions) ~= "table" then
							continue
						end

						for optionIndex = 1, #SectionOptions do
							local Labels = SectionOptions[optionIndex] and SectionOptions[optionIndex].Labels

							if type(Labels) ~= "table" then
								continue
							end

							for labelIndex = 1, #Labels do
								local Actions = Labels[labelIndex] and Labels[labelIndex].Actions

								if type(Actions) ~= "table" then
									continue
								end

								for actionIndex = 1, #Actions do
									VisitAction(Actions[actionIndex])
								end
							end
						end
					end
				end
			end

			KeybindSetListening(nil)

			for id, Entry in KeybindPendingRegistry do
				if id == MenuToggleKeybindId then
					continue
				end

				KeybindSetKeyName(id, KeybindResolveDefaultKeyName(Entry.KeybindOption))
			end

			for id, enabled in NotifyFlags do
				if enabled ~= true then
					continue
				end

				NotifyFlags[id] = false
				StateSet(NotifyStorageState, id, false)
			end

			KeybindRefreshDisplays()
			RecordsDirty = true
			WriteRecords(true, true)
			Notice("Reset", "Features are back to default")
		end
	end
	
	Library.Theme = Theme
	Library.Save = Save
	Library.SetAutoSave = SetAutoSave
	Library.IsAutoSaveEnabled = IsAutoSaveEnabled
	Library.SaveConfig = SaveFeatureConfig
	Library.OnSettingsReset = function(callback)
		if type(callback) ~= "function" then
			return function() end
		end

		local Listeners = Save.ResetListeners

		Listeners[#Listeners + 1] = callback

		return function()
			for index = 1, #Listeners do
				if Listeners[index] == callback then
					table.remove(Listeners, index)
					return
				end
			end
		end
	end
	Library.GetState = function(id)
		return Recall(id)
	end
	Library.BindState = function(store)
		StateStore = store
		LoadAutoSave()
		ApplyAutoSave(AutoSaveOn)
	end

	return Library
end)()
