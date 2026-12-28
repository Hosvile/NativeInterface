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

		STRUCTURE (200-local limit)
		Luau compiles a function only while it has at most 200 locals in scope at once.
		Some executors count every declared local, so the big functions keep most of
		their state in tables instead of separate locals:
		  Library body     Persist (state.json, Auto Save), Runtime (owned connections),
		                   Helpers (hover tips, input events, glows), ThemeData (Theme.*
		                   tables and state), Rows (row sizes, label layout, lock overlay).
		                   The most used helpers stay plain locals: SmoothTween, EaseFast,
		                   EaseSmooth, CreateTween, ClickEvent, HoverEvent, AccentColor, ...
		  CreateWindow     Shell, Status, Look, Chrome, Search, Picker, SettingsUi. These
		                   are made per window, so each window has its own.
		  Theme.Mount      Parts (the settings page).
		New code: put new top-level values in the matching table (Look.NewThing = ...),
		or inside a do ... end block, not as another local at the top of these functions.
		The biggest function peaks under 90 locals, so there is plenty of room.

		INDEX (Ctrl+F keyword)
		----------------------
		Destroy CleanUp SetLocked UpdateLockState SetAutoSave SaveConfig OnSettingsReset Maximize Minimize SetFullMax Updated
		AddAction RemoveAction UpdateState UpdateAllState UpdateInput
		UpdateToggleState UpdateDropdownPanelHeight UpdateOptions UpdateLayoutOrder SetSuffix
		ApplyActionRowTitleLabel ActionRowTitleSize
		UpdateAllSegments SelectMode SearchHideSuggestions SearchNavigateTo
		AttachKeybind KeybindInputAvailable
		add button toggle slider input colorpicker dropdown minidropdown mode tab section label keybind lock
		picker cards SetItems UpdateItem Open Close IsChosen DesignHost
		grid cards pictures skins thumbnails search count Active
		SAMPLE CreateButton CreateToggle Lock Keybind expected result
		CreateWindow CreateTab CreateSection CreateSectionOption CreateLabel
		CreateButton CreateToggle CreateSlider CreateInput CreateReadout CreateColorPicker CreateDropdown
		CreateDropdownOption CreateMiniDropdown CreatePicker CreateGrid CreateMode CreateNotification CreateSeparator CreateParagraph
		CreateMusic MUSIC MusicToken MusicServer player songs mp3 youtube spotify link lyrics 3D lrc LRCLIB mini player gradient glow visualizer spectrum bars
		CreateHome HOME dashboard live cards stats switched on chips Refresh 3D dock avatar HideGameUi Flat
		CreateKeySystem KEY SYSTEM key gate Check OnSuccess OnClose SetStatus Launch Linkvertise Lootlabs Discord Site Buy Mascot Nate
		SetText SetState SetValue SetSelected SetVisible SetHeader SetDescription
		SetAcrylic GetAcrylic SetBlur Acrylic Blur ACRYLIC
		OnWindowVisibilityChanged OnSettingsClick
		SETTINGS PAGE Look Window On screen Saving pages
		SetPageTitle SetCollapsed SetButtonText OnCloseClick InlineDescriptions ButtonText Collapsed Skin NATIVE SKIN

		NATIVE SKIN (2026-12-15)
		------------------------
		The default look. Nothing in the object tree or the Create* calls changed, so
		scripts written for the older look run as they are. Everything below is either
		automatic or an optional field you can leave out.

		  Window   Glass card. Theme "Native" is the default (dark wine fill at 20%
		           see-through, white hairline border, accent glow in the top-left
		           corner). Roblox cannot blur what is behind a GUI, so the world shows
		           through a little. Lower Settings > Transparency (0% is solid) for a
		           solid window.
		  Sidebar  Brand mark (gradient tile + leaf), BrandText, VersionText, tabs.
		           The selected tab is an accent-to-gold gradient pill.
		  Top bar  Page title (the selected tab's Text), then search, minimize, close.
		           Search opens as a field in the top bar and closes when it is empty
		           and loses focus. The footer status bar only shows in Full mode.
		  Pills    Section options (CreateSectionOption) are round pills. The selected
		           one is accent tinted with an accent outline. Pills that do not fit on
		           one line wrap onto the next, and the section grows to hold them.
		  Cards    Each CreateLabel is a rounded card: chevron, Header, a count badge
		           with the item count, then the rows with hairlines between them.
		           Click the header to fold or unfold the card (Label:SetCollapsed).
		  Rows     Title on the left, control on the right. A row's Description, when
		           set, is a second, quieter line under the title (see CreateWindow
		           InlineDescriptions). Hover shows the full text when the line is cut.
		  Controls Switch is a pill with a gradient when on. Slider is a gradient bar
		           with a white knob and the value on the right. Mode is a segmented
		           strip with a gradient on the chosen segment. Button is a gradient
		           pill sized to its text (ButtonText). Mini dropdown is a field with
		           the value and a chevron. Colour is the hex text plus a swatch.
		  Toasts   Glass card, gradient icon tile, gradient time bar.

		Fonts are Nunito. Palette keys added: Popover (menus, popovers, and other
		solid cards) and Faint (third level text). Section is a near-clear white wash
		for menu glass, so a solid card must not use it. Other themes fall back to
		Section and Muted when they do not define Popover or Faint.

		SETTINGS PAGE (2026-12-28)
		--------------------------
		A small menu has four pills, one page each
		A wide menu (Full, or a stretched window) shows all four at once in 2 or 3 columns
		The columns follow the real width after Size, so 150% gets fewer of them

		  Look       Themes (scroll sideways for more), Window tint (Primary), Highlight color (Accent), Your own
		             color (type a hex and press Enter), Transparency, Blur (Acrylic)
		  Window     Layout, Size, Open and close key
		  On screen  A tiny copy of the screen, drag Notices and Watermark around on it
		             A normal click moves them to the next spot
		             CreateWindow{ Watermark = false } hides the watermark parts
		  Saving     Auto save, Save now (only when Auto save is off), Reset features (asks
		             first, please press twice), Open again by itself (needs AutoExecute),
		             Run another script, Live sync (hidden until a
		             script calls Window.SettingsPanel.Live.OnEnabled or .OnUrl)

		Want to add a setting? In Theme.Mount pick a card and call
		Parts.Row(card, title, line, width), then put Parts.Check, Parts.Slider,
		Parts.Segments, Parts.Swatches or Parts.Field in the space it gives you
		Keep the words friendly and short, use "" when the title already says enough
		If it changes color, give it a Parts.OnPaint(function(palette, accent) ... end)

		ACRYLIC (2026-12-16)
		--------------------
		Acrylic blurs the 3D world behind the window, the color picker popover, open
		mini dropdown lists, and the watermark pill. Roblox cannot blur other GUI, only
		the world. It works with thin glass plates just in front of the camera and one
		near-only DepthOfFieldEffect named NativeAcrylic in the camera.

		  Switch        Settings > Acrylic (On / Off). On by default. Saved as "Acrylic"
		                in Native/Interface/settings.json. Off turns every blur off
		                right away, removes the blur plates and render step, and gives
		                the game its own depth of field back. The glass window look stays.
		  Library.SetAcrylic(enabled)   Same switch from a script, and it saves.
		                                Library:SetAcrylic(false) works too.
		  Library.GetAcrylic() → boolean
		  Theme.SetBlur(enabled, root?) / Theme.GetBlur()  The same switch (older names).
		  CreateWindow{ Acrylic = false } or { Blur = false }  This window never blurs.
		                The watermark and popups still follow the global switch.
		  Window:SetAcrylic(enabled) / Window:SetBlur(enabled)  Change it later for
		                this window only.

		Game depth of field: Roblox merges every enabled DepthOfFieldEffect into one,
		so a game effect left on next to NativeAcrylic would blur the whole scene.
		While anything is blurred, the other effects in Lighting and the camera are
		kept off, checked every frame, so a game that switches its own back on (Fisch
		does) cannot blur the screen. The moment nothing is blurred (window minimized
		and watermark off or hidden, or Acrylic Off) NativeAcrylic turns off and the
		game's effects come back.

		A surface blurs only while it, every frame above it, and its ScreenGui are
		visible. The window's blur fades with the window on minimize and restore.

		TRANSPARENCY (2026-12-16)
		-------------------------
		Settings > Transparency is a 0-100% slider (with a box to type the number) for
		how much of the game shows through the menu: 0% is a solid window, 50% (the
		default) is the glass look the menu always had, 100% is very clear. It changes
		the window glass and the panels, fields and buttons drawn on it; the glass
		themes' faint card wash stays as it is. Saved as "Transparency" in
		Native/Interface/settings.json. It is separate from Acrylic (the blur).
		  Library.SetTransparency(percent)  Same setting from a script, and it saves.
		                                    Library:SetTransparency(30) works too.
		  Library.GetTransparency() → number 0-100
		  Theme.SetTransparency(percent, save?, root?) / Theme.GetTransparency()
		                save = false previews without saving: only the window glass and
		                bound panels repaint. The next call that saves repaints all.
		  Theme.ListenTransparency(callback) → stop()  Runs on every change, previews
		                included, for custom surfaces that should follow the slider.
		  Theme.SetOpacity("Solid" | "Soft" | "Glass")  Older names, now points on the
		                slider: Solid 21%, Soft 33%, Glass 50%. Theme.GetOpacity()
		                returns the nearest of the three.


		TREE (Lua objects - PascalCase types, Create* methods)
		----------------------------------------------------
		Library
		  Library.new()                          → Library.Windows[]

		  Window = Library:CreateWindow(...)
		    Window.Tabs[]                        sidebar entries
		    Window.Notifications[]               toast slots (see TOAST below)

		    Tab = Window:CreateTab(...)
		      Tab.Sections[]

		      Home    = Tab:CreateHome({ Cards })    live cards in place of rows (see HOME)
		    Music = Window:CreateMusic()             the Music tab (see MUSIC)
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
		            Picker  = Label:CreatePicker(...)   card picker sheet (see PICKER)
		            Grid    = Label:CreateGrid(...)     picture cards on the page (see GRID)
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
		  0. Return at once if the node was already destroyed (flag __Destroyed)
		  1. node:CleanUp() if CleanUp exists
		  2. Recurse every child list the node has: Actions, Labels, SectionOptions,
		     Sections, Tabs, Windows - each child's Destroy() (which runs its CleanUp)
		  3. Disconnect every entry in node.Signals (connections, and theme
		     listeners added with ThemeListenFor)
		  4. Destroy every Instance in node.References
		  5. task.cancel threads in node.Threads (when coroutine status allows)
		  6. Root only: disconnect the connections this copy of the library made,
		     stop keybind input
		  7. table.clear References, Signals, Threads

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
		  CreateKeySystem, CreateWindow, CreateTab, CreateHome, CreateSection, CreateSectionOption, CreateLabel,
		  CreateButton, CreateToggle, CreateSlider, CreateInput, CreateReadout, CreateColorPicker, CreateDropdown,
		  CreateDropdownOption, CreateMiniDropdown, CreatePicker, CreateGrid, CreateMode, CreateNotification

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

		CONFIG CreateWindow: Parent?, BrandText?, VersionText?, OnSettingsClick? / SettingsCallback?,
		                     OnCloseClick?, InlineDescriptions?, WindowScaleAnimation?,
		                     HoverCursor?, ForceCursor?, Acrylic? / Blur?, PageSlide?, Music?,
		                     MusicToken?, MusicServer?
		  OnCloseClick(window)  The X in the top bar calls this when it is a function.
		                        Without it, X minimizes like the minimize button (the
		                        restore chip brings the window back). Nothing is destroyed.
		  InlineDescriptions    Default true. Rows created after this window show their
		                        Description as a second line under the title. false keeps
		                        the older behaviour: Description is only a hover tip.
		  WindowScaleAnimation  Default false. Minimize fades the window out while it
		                        slides 8px down, and restore fades it in while it rises
		                        10px. true brings back the zoom into and out of the
		                        restore chip. The zoom tweens a UIScale, which re-lays
		                        out every row each frame and stutters on big scripts.
		                        Read or set it later as Window.ScaleAnimation.
		  PageSlide             Default false. Switching a tab or sub-tab fades the page
		                        in. true also slides the page up 10px as before; the
		                        slide moves every tab's sections (hidden ones too) each
		                        frame and hitches on big scripts. Read or set it later
		                        as Window.PageSlide.
		  HoverCursor           Default false: the mouse keeps the arrow cursor over the
		                        menu (text boxes keep the text cursor). true lets Roblox
		                        show its hand cursor over buttons.
  ForceCursor           Default true: while the window is open and the mouse is unlocked
                        (MouseBehavior Default), the mouse icon is shown, for games that
                        hide the cursor even when unlocked. The lock itself is never
                        changed. Closing the window gives back the game's icon setting.
                        Several windows share one lease. false leaves the cursor alone.
		  Music                 Default true: the Music tab, under the script's own tabs.
		                        false leaves it out. See MUSIC.
		  MusicToken            Apify API token the Music tab downloads YouTube and Spotify links with. Default: the
		                        library's own. All players share its monthly credit. It is never shown on the page, but
		                        anyone can read it in this file or in the script's web traffic.
		  MusicServer           Instead of a token: address of your own Utility/MusicServer.py, "https://music.example.com".
		  Acrylic / Blur        Default true. false: this window never blurs the world
		                        behind it. Window:SetAcrylic(bool) changes it later.
		                        The player's Settings > Acrylic switch (Library.SetAcrylic)
		                        turns it off for every window. See ACRYLIC.
		Hover tips: a row or card tip hides when the mouse leaves it, and also when the
		  row scrolls out of view, its card folds, its page hides, or the window minimizes.
		METHOD Window:GetHoverTipOwner() - the GuiObject whose tip is showing, or nil.
		METHOD Window.SetPageTitle(text) - top bar title. Tabs call it when selected;
		  Settings sets "Settings". Call it after a tab switch to show something else.
		FIELD Window.Skin - { TopBar, Title, Mark, SettingsGradient } instances of the
		  Native chrome, for scripts that want to restyle them. May be nil on older builds.
		FIELD Window.DesignHost - the design-size Frame inside the window (scaled with the
		  menu). A sheet that should cover the window, like the CreatePicker sheet, goes
		  here so it moves, scales and minimizes with the window. nil on older builds.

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
		Shows once it has a sub-tab. An empty section takes no room.

		CONFIG: WrapOptions? - default true. Pills that do not fit on one line wrap onto
		  more lines and the section grows to hold them. false keeps the old single
		  line that scrolls sideways.
		FIELD section.OptionsExtra - extra height in px the wrapped pill lines add (0
		  when they fit on one line).

		================================================================
		HOME (CreateHome return)
		================================================================

		A screen of live cards: the match, the session, what is switched on. Call it on a
		tab of its own, usually the first one, once per window. It takes no rows and no
		sub-tabs. Reads run twice a second, and only while Home is showing.

		Home is 3D. Picking its tab swaps the window for tilted panels that float in front
		of the camera over the world and lean with the mouse: the cards in two columns
		on the right, the player's avatar and a greeting on the left, and a dock along the
		bottom with every tab, Settings and minimize. Picking another tab in the dock brings
		the window back. The menu key and the restore chip hide and show it like the window.

		The panels are the window's glass: Settings > Transparency and Acrylic change them too.

		The panels are SurfaceGuis on parts in the camera, so the game's own ScreenGuis draw
		over them. HideGameUi = true hides those while Home is open. It uses Roblox's own
		switch (the one captures use), which leaves the game's guis as they are. When the
		executor cannot call it, or the menu is in PlayerGui and would be hidden too, each
		gui's Enabled is turned off and back on instead, which a game script can see.
		Text on parts in the world, such as name tags, stays.

		On a screen too small for the panels (most phones), or with Flat = true, the cards
		are a page in the window instead: two to a line, one when it is under 480 px.

		  Home = Tab:CreateHome({ Cards = { card, ... }, HideGameUi?, Flat? })
		  Cards show in this order. The 3D columns split where their heights match best.

		Card  { Title?, Wide?, Read() | Toggles, Buttons? }
		  Title    small line at the top.
		  Wide     true takes the whole line, with a bigger Value in the accent.
		  Read     returns what to show now, or nil to hide the card. Every field is optional:
		             { Title, Value, Sub, Progress = 0-1, Stats = { { "Kills", 12 }, ... } }
		           Text is plain, not rich. An error shows on the card.
		  Toggles  true in place of Read: a chip for every toggle in the window that is on.
		           Clicking a chip turns that toggle off, as its own switch would.
		  Buttons  { { Text, Callback }, ... } along the bottom of the card.

		METHOD home:Refresh() - read every card now

		================================================================
		MUSIC (CreateMusic return)
		================================================================

		A Music tab: the player's own songs, with lyrics in time with the music, on the page and in
		the 3D world. Every window has it, unless CreateWindow gets Music = false.
		Window:CreateMusic() returns the tab, which always sits under the script's own tabs.

		Songs are the MP3, OGG and WAV files in Native/Interface/Music, one folder for every script.
		The list always says how to add them. A name typed in its search box can also be looked up on
		Audius, only songs whose artist lets anyone download them, and in the Internet Archive's music
		collections: net labels, live concerts and Jamendo albums. A press saves a song here. A pasted link
		to an MP3, OGG or WAV file is saved too, there or in the link box over the list. The cross on a song deletes it, on the second press, with
		its cover and the lyrics that were downloaded for it. A .lrc file the player added stays.
		A YouTube or Spotify link is downloaded with the library's Apify token, or with CreateWindow's
		MusicToken or MusicServer instead.
		MusicToken: an Apify token. Apify makes the MP3 and bills your account, 5 cents a song at most.
		Songs go through easyapi/spotify-music-mp3-downloader or johnvc/youtube-download-api. In the token's
		settings, allow Run on those two and access to default run storages.
		Players can add their own Apify key in the tab's options. It is used before MusicToken and MusicServer, kept in
		Native/Interface/Music/apify-key.txt, and never sent to live sync.
		MusicServer: the address of Utility/MusicServer.py, run on your own server. It answers with an MP3 that has its title, artist and cover in it. Spotify's files
		are encrypted, so it finds the same song on YouTube by artist, title and length. One song up to
		10 minutes at a time, no playlists. How to run it is at the top of that file.
		Lyrics come from <song name>.lrc in that folder. Without one, LRCLIB is asked by title, artist
		and length, and the answer is saved as that file. Title, artist and cover are read from the
		song's own tags the first time it plays, and kept in library.json.

		3D lyrics move with the camera for the Follow Time (0.6 seconds, up to 2.5), then stay in the world: walk
		around them, or read them from behind. Words appear as they are sung. A new line pushes the older ones up:
		up to three stay above it (Lyric Stack, 0 to 3), each smaller and fainter, and an old line is gone after 8 seconds. A wall or
		the ground in the way brings them closer. Everything is under CoreGui, nothing is put in workspace.
		Sway (on at first): the lines drift, the words of the newest one ride a wave, and the text pulses with the song.
		Camera Lock (off at first) glides the camera from line to line while a song plays. It only writes
		the camera's CFrame, never its type or subject, and leaves Scriptable cameras alone. It lets go while
		the mouse is locked to the middle: shift lock and first person.

		Gradient colors the lyrics and the visualizer: Theme, Spectrum (orange to teal) or Custom, two hues of the
		player's own. Glow is a halo around both. Visualizer: bars that follow the song's real spectrum, over their
		reflection, on the screen or tilted in the 3D world, and it is on at first. Gradient is not. While the visualizer is on,
		a second, silent copy of the song is loaded to read the spectrum from.

		The page and the player are Utility/Lyrics.luau in this library's repo. It is downloaded the
		first time the tab is opened, so a script whose player never opens it only pays for the tab.
		Push that file and Assets/music.png and Assets/musicicons.png together with this one. The
		page needs getcustomasset, listfiles and the other file functions, and says so without them.

		One copy plays at a time: opening the page in another script stops the first one.
		Settings are saved in settings.json: MusicDisplay ("3D", "Screen", "Off"), MusicSize (50-200), MusicCameraLock,
		MusicFollow (0-2.5 seconds), MusicStack (0-3 older lines over the newest), MusicSway,
		MusicVolume (0-100), MusicBoost (100-1000, multiplies the volume), MusicShuffle, MusicRepeat, MusicMini, MusicMiniX, MusicMiniY,
		MusicGradient ("Off", "Theme", "Spectrum", "Custom"), MusicColorA and MusicColorB (0-360), MusicGlow (0-100),
		MusicVisualizer ("3D", "Screen", "Off"), MusicVisualizerSize (40-150), MusicVisualizerHeight (0-100),
		MusicBars (16-80). The lyric
		delay is kept per song.

		================================================================
		KEY SYSTEM (CreateKeySystem return)
		================================================================

		A tilted panel that greets the player by name, or shows Description in that line. The links
		are on a smaller panel beside it, and the status line takes the place of the greeting. A
		click on the logo switches between 3D and 2D, saved as KeyFlat in settings.json. A small
		screen, or Flat = true, is always 2D, and a tall one gets the links under the form. A wrong
		key shakes the panel. A good one turns the button green and everything fades, in 1.1
		seconds. Roblox's Reduce Motion turns the shake off. It needs no window, so call it before
		CreateWindow. It follows the saved theme and Transparency, and has no blur.

		The library only draws it. The script decides what a good key is, what the links do and
		whether a key is saved. A check in a script the player can read can be skipped, so keep
		the real one on a server (Luarmor).

		  Gate = Library:CreateKeySystem({ ... })   returns at once, it does not wait
		  Check       function(key) -> boolean, message?   May wait for a server. Only true opens
		              it. message replaces the status line. An error shows there and keeps it shut.
		              key has the spaces around it removed and is never empty.
		  OnSuccess   function(key)   after the screen is gone
		  OnClose     function()      the X, gate:Close(), or a second run replacing this screen
		  Buttons     { { Text, Callback, Icon?, Color? }, ... } the links. None = no tag.
		              Color fills the icon's tile (Discord: Color3.fromRGB(88, 101, 242)). An Icon in AssetIds
		              loads with getcustomasset when the executor has it.
		  Site?       { Text, Callback } a quiet link under the brand
		  Buy?        { Text, Callback } gold text under the links, for "Buy a key?"
		  Mascot?     true puts Nate from getnative.cc on the panel's top edge. He holds up his key once the
		              field has text, dances for a good one and panics at a wrong one. He can be
		              clicked, dragged and thrown, and wears his hat in December. His picture is
		              Assets/nate.png in the repo. Without it, or without getcustomasset, he stays away.
		  Parent?, BrandText? (rich text), Title?, Description?, PlaceholderText?, ButtonText?
		  ("Launch"), ButtonsTitle? ("Get a key"), Key? (fills the field), HideGameUi?, Flat?

		METHOD gate:SetStatus(text, kind?) - the line under the field. kind "Error" | "Success"
		  stays until the next one. Without a kind it goes away after 5 seconds.
		METHOD gate:Close() - close it and call OnClose
		FIELD gate.Closed - true once it is gone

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

		METHOD label:SetCollapsed(collapsed) - true folds the card to its header, false
		  opens it. Clicking the header does the same. The chevron points up when open.
		FIELD label.Collapsed - current fold state (boolean).

		CONFIG: Header?, Description?, LayoutOrder?, Collapsed?
		  Collapsed   true builds the card folded. Default false (open).
		  The count badge beside Header is #label.Actions (every row, paragraph and
		  separator added to the card). It updates as items are added.
		Children: Actions[] (control objects)


		================================================================
		BUTTON (CreateButton return)
		================================================================

		METHOD button:Updated() - press animation
		METHOD button:CleanUp()
		METHOD button:SetLocked / UpdateLockState - if lock attached
		Optional keybind chip (AttachKeybind)

		METHOD button:SetButtonText(text) - label on the button face; nil or "" = "Click"
		METHOD button:SetDescription(text) - see Shared row field Description

		CONFIG: Text, Callback()?, LayoutOrder?, Locked?, LockReason?, ButtonText?, Description?
		  ButtonText  Label on the button face, e.g. "Sell all". Default "Click".
		              The face grows with the text up to 110 px, then cuts with "...".


		================================================================
		TOGGLE (CreateToggle return)
		================================================================

		METHOD toggle:UpdateState() - switch UI from config.State; respects Locked
		METHOD toggle:CleanUp()
		METHOD toggle:SetLocked / UpdateLockState

		CONFIG: Text, State?, Default?, Callback(state)?, LayoutOrder?, Locked?, LockReason?, Description?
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
		  Rows in a collapsed list are not built until it is opened. Other rows share a
		  budget: up to 5 a frame while the list is on screen, or a 0.25 ms slice of each
		  frame while it is not (another tab or sub-tab). A hidden list switches to the
		  faster rate when it comes on screen. The builder tracks its next unbuilt row.
		  Only rows near the viewport are parented; the canvas keeps the full list height.
		METHOD dropdown:UpdateAllState(state) - bulk option State
		METHOD dropdown:CleanUp()
		METHOD dropdown:CreateDropdownOption(config) - alias Library.CreateDropdownOption
		METHOD dropdown:SetSelected(optionName, fireCallback?) - checks that key
		METHOD dropdown:SetLocked / UpdateLockState
		METHOD dropdown:SetCollapsed(collapsed) - hide (true) or show (false) the option list
		METHOD dropdown:IsCollapsed() -> boolean

		CONFIG: Text, Options?, Suffixes?, State?, Callback(optionName, state, all)?,
		        MultiSelect?, FitDropdownHeight?, MaxDropdownHeight?,
		        Locked?, LockReason?, LayoutOrder?, StateKey?, Collapsed?, Style?

		State: the box left of the search field turns the dropdown on and off. It is
		a mini (16px) version of the CreateToggle glass checkbox (accent fill, red
		edge, soft glow, centered tick) with a 26px click area. The field around it
		matches the CreateMiniDropdown chip (light glass, 34px, 10px corners);
		Style = "Switch" (or Library.ToggleStyle = "Switch") keeps the sliding switch.
		The callback still gets ("__toggle", state, all) when it is clicked.

		Collapsed: the chevron at the right of the search field hides and shows
		the option list (the section shrinks to the header row). Collapsed = true
		starts it hidden. Clicking into the search field opens it again. The
		collapsed state is not saved; options, State and the callback are unchanged.
		Option rows are created when the list is first opened.

		Rows use the Soft list look (same as CreateMiniDropdown): the whole row
		clicks, the chosen row gets an accent wash, outline and a check on the
		right, names truncate with "...". The default panel height fits whole rows:
		4 rows (single-select) or 3 rows above the Select All footer (MultiSelect).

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
		        ControlWidth? (212), AllText? (shown when every option is on),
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

		Look: a field with the current choice on the left and a chevron on the right
		("None" is drawn quieter). The open list is a solid card. With 5 or more
		options its header is a filter box: typing hides rows whose name and suffix
		do not contain the text. The box clears when the list closes. Fewer options
		show the dropdown name instead. The chosen row is accent tinted with a check.


		================================================================
		PICKER (CreatePicker return)
		================================================================

		Action row for choosing many things from a big list with pictures: quests,
		rods, pets, skins. Text is the name on the left. The field on the right
		shows the first three picked items' icons and "N selected" ("None" when
		empty, the picked name with Single). Clicking the field opens a sheet over
		the whole window (it dims the window, it does not leave it):

		  Header   Title and Subtitle on the left, search box and close (X) on the
		           right. The search matches Name, Sub (tags removed) and Search.
		  Toolbar  Group tabs as round pills: All first, then each group in Groups
		           order, each with its live count. Empty groups hide their tab.
		           One row that never scrolls: the pills get smaller until it fits.
		  Cards    One block per group (heading + count), two cards per line. A card
		           is the icon tile, the name, then the option chips and Sub on one
		           line. A card without options has a tick box on the right.
		  Footer   "N selected" and Clear on the left; the "Hide completed" tick box
		           (HideDone = false drops it) and the gradient Done on the right.

		Picks apply as they are made (Callback runs on each change). Done, the X,
		Escape and a click on the dimmed window only close the sheet. The sheet
		lives in Window.DesignHost, so it moves, scales and minimizes with the
		window. Switching away from the row's tab closes it. Big lists build their
		cards 30 a frame while the sheet fades in.

		Item  { Id, Name, Group?, Icon?, IconColor?, Sub?, Search?, Options?, Done? }
		  Id        string, no "," or "|" (keys are saved comma free and split on "|").
		  Name      plain text (not rich text); the first letter stands in for Icon.
		  Group     a Groups Id. Unknown ids get their own tab, named by the id.
		  Icon      "rbxassetid://..." or any image id. IconColor tints the tile.
		  Sub       rich text after the chips ("Lv 120 · 3 quests").
		  Search    extra words the search matches but nobody sees.
		  Options   { { Id, Name, Star?, Note? } } chips on the card. Star draws a
		            gold star before the name; Note is quiet text after it ("1/3").
		  Done      true, or { [optionId] = true } per option. A done chip shows a
		            tick and cannot be picked; a card is done when all its options are.

		Keys (the value): "<item Id>|<option Id>" for a chip, "<item Id>" for a card
		without options, in the order they were picked. Clicking a card with options
		picks every option still to do, or drops them all when they are all picked.

		METHOD picker:SetItems(items) / Refresh(items) - swap the whole list. Picks
		  stay (keys for items that are gone are kept until the next SetValue).
		METHOD picker:UpdateItem(id, changes) / Update - merge changes (Sub, Done,
		  Options[i].Note) into one item and repaint its card without a rebuild.
		  A different number of Options rebuilds the cards.
		METHOD picker:SetValue(keys, fireCallback?) - replace the picks. false skips
		  the Callback (the saved record still updates).
		METHOD picker:Get() / GetValue() → a copy of the picked keys
		METHOD picker:IsChosen(key) → boolean
		METHOD picker:Open() / Close(instant?) / IsOpen()
		METHOD picker:SetTitle(title?, subtitle?) - the sheet header
		METHOD picker:SetText(text) - the row name
		METHOD picker:SetLocked / UpdateLockState - locked closes the sheet
		METHOD picker:CleanUp()

		CONFIG: Text?, Title?, Subtitle?, Noun?, Groups?, Items?, Value?, Default?,
		        HideDone?, HideDoneDefault?, Single?, OnePerGroup?, Loading?,
		        OnOpen()?, Callback(keys)?, StateKey?, Description?, Locked?,
		        LockReason?, LayoutOrder?
		  Title      sheet heading. Default Text.
		  Subtitle   quiet line under Title.
		  Noun       "quests" → "Search quests", "No quests match", "No quests picked".
		  Groups     { { Id = "Rods", Name = "Rods" }, ... } tab and block order.
		  Value      starting keys. Without it: the saved record (StateKey, then
		             Flag, then Text), else Default.
		  HideDone   the tick box label, default "Hide completed"; false for none.
		             HideDoneDefault = true starts with completed cards hidden.
		  Single     one pick at a time: picking a card replaces the pick and closes
		             the sheet. OnePerGroup: at most one pick per group. Both apply
		             to cards without options.
		  Loading    text while Items is empty. Default "Loading <Noun>...".
		  OnOpen     runs in its own thread each time the sheet opens (refresh the
		             items' Sub and Done there with UpdateItem).
		  Callback   gets a copy of the keys after every change.
		Saved in state.json as the key list. Settings > Reset puts Default back.

		================================================================
		GRID (CreateGrid return)
		================================================================

		Picture cards on the page itself: a gun list, skins, pets. "13 guns" on the
		left, a search box on the right, the cards below. As many cards per line as
		fit at 150 px or wider (3 in the default window, 2 when narrow, more in Full
		mode). The row grows with the list. Use CreatePicker instead when the player
		chooses many things: the grid keeps no value and saves nothing.

		Item  { Id, Name?, Sub?, Icon?, Active? }
		  Id      required, unique, a string. Passed to Callback and UpdateItem.
		  Name    plain text, default Id. Its first letter stands in for Icon.
		  Sub     quiet plain text under the name ("Dark Ice Glacier").
		  Icon    "rbxassetid://..." or any image id, or a GuiObject such as a
		          ViewportFrame with the model in it. The grid sizes it to the tile.
		  Active  true draws the accent dot and paints Sub in the accent: this one
		          has something set.

		The search matches Name and Sub. The count is the number of cards shown.

		METHOD grid:SetItems(items) - swap the whole list and clear the search. Use
		  it to open a card into its own list and to go back. A GuiObject Icon is
		  taken off its card, not destroyed, so the same item can be shown again.
		  Cards build 30 a frame.
		METHOD grid:UpdateItem(id, changes) - merge changes (Sub, Active, Icon) into
		  one item and repaint its card. A new Icon destroys the old picture.
		METHOD grid:CleanUp()

		CONFIG: Items?, Noun?, Callback(id, item)?, Text?, LayoutOrder?
		  Noun      "guns" → "13 guns", "Search guns", "No guns found". Default "items".
		  Callback  runs on each card click.
		  Text      the name menu search lists the grid under. Default Noun.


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
		Shared row field Description? (Button, Toggle, Slider, Input, ColorPicker, Mode,
		MiniDropdown, Picker): one quiet line under the row title, cut with "..." when long.
		The row grows from 58 to 74 px to fit it. Hover (or long press) shows the full
		text only when the line is cut. object:SetDescription(text) changes it later;
		nil or "" removes the line and the row shrinks back. CreateDropdown keeps
		Description as a hover tip only (its header row already holds the list switch).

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
		RECIPE: Card picker filled later
		================================================================
		local picker = l:CreatePicker({
		    Text = "Quests", Title = "Choose quests", Noun = "quests",
		    Subtitle = "Pick as many as you like.",
		    Groups = { { Id = "Rods", Name = "Rods" }, { Id = "Story", Name = "Story" } },
		    StateKey = "Quests",                       -- picks save under this id
		    Callback = function(keys) end,              -- { "rod:Tempest|Quest", "story:Ancient" }
		    OnOpen = function()                         -- refresh progress each open
		        picker:UpdateItem("rod:Tempest", { Sub = "2/5 quests", Done = { Quest = false } })
		    end,
		})
		picker:SetItems({
		    { Id = "rod:Tempest", Name = "Tempest Rod", Group = "Rods", Icon = "rbxassetid://...",
		      Options = { { Id = "Quest", Name = "Quest" }, { Id = "Mastery", Name = "Mastery", Star = true } } },
		    { Id = "story:Ancient", Name = "Ancient Isle", Group = "Story", Sub = "3 quests" },
		})
		Through the registry: Interfaces[key] = { Self = label, Index = "CreatePicker", ... }.

		================================================================
		RECIPE: Grid that opens a card into its own list
		================================================================
		local grid
		grid = l:CreateGrid({
		    Noun = "guns",
		    Items = { { Id = "MP7", Icon = "rbxassetid://...", Sub = "Dark Ice Glacier", Active = true } },
		    Callback = function(id, item) grid:SetItems(SkinsOf(id)) end,
		})
		grid:UpdateItem("MP7", { Sub = "Default", Active = false })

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
		Q: Run my script again after a server hop or rejoin? → Pass its loader as CreateWindow({ AutoExecute = "..." })
		  and players get an "Open again by itself" switch, or they can paste one in Settings > Run another script.
		  It is saved per game in Native/Interface/autoexecute-<GameId>.luau and never sent to live sync.
		  Clear the box to stop. It needs queue_on_teleport, and it only covers teleports: after closing
		  Roblox, use the executor's own autoexec folder.
		Q: Reset script? → Settings puts every feature back to its default and writes both saves. Menu colors stay.
		  Library.SetAutoSave(false) is the same switch as Settings. Library.SaveConfig() writes state.json now.
		  A row keeps an explicit State or Value you passed in. Leave those nil, and set Default, when that row should come back from state.json.
		Q: Row descriptions now show under the title. How do I get the old hover-only tips?
		  → CreateWindow({ InlineDescriptions = false, ... }). Rows built after that keep
		    Description as a hover tip only.
		Q: The X button only hides the window? → That is the default (same as minimize).
		  Pass OnCloseClick to CreateWindow to do something else, e.g. window:Destroy().
		Q: Where did the footer (version, ping, sync) go? → It shows in Full mode only.
		  The window mode uses the top bar instead.
		Q: The window is see-through? → The Native theme is glass. Lower Settings >
		  Transparency (0% is solid), or Library.SetTransparency(0) from a script.
		Q: How do I turn the blur off? → Settings > Acrylic > Off, or Library.SetAcrylic(false)
		  from the script. Both save. CreateWindow{ Acrylic = false } turns it off for one window.

		Q: Dropdown label shows a price but buy/save uses the wrong name?
		  → The price was put in the option key. Keep the key as the catalog name
		    and pass Suffixes on the same CreateDropdown config. SelectedOption
		    and Callback stay on the key.

		Q: CreatePicker keys do not match my items after an update?
		  → Keys are "<item Id>|<option Id>". Keep Ids stable between builds
		    (no counts or names that change) and they keep matching saved picks.

		CHANGELOG (one line per UI change)
		----------------------------------
		2026-12-28 - Linh: redid the Settings page
		2026-12-28 - Linh: added CreateWindow({ AutoExecute = "your loader" }), reopens the menu after a server hop
		2026-12-28 - Linh: added Ocean, White, Sakura and Forest
		2026-12-28 - Linh: added Theme.Ink(color), use it for white stuff or White theme breaks
		2026-12-28 - Linh: added the Match highlight, it follows the theme
		2026-12-28 - Linh: new key screen, click the logo to switch 3D and 2D
		2026-12-28 - Linh: Home's 3D parts are in CoreGui now, not the camera
		2026-12-28 - Linh: blur stays in place far from the map center, it used to flicker and slide
		2026-12-28 - Music: Sway, a toggle that is on at first. 3D lyrics drift, ride a wave and pulse with the song.
		2026-12-28 - Music: 3D lyrics no longer sink into the ground.
		2026-12-28 - Music: Volume Boost, a slider that makes songs up to 10 times louder.
		2026-12-28 - Music: a new 3D line pushes the older ones up instead of replacing them. Up to three stay, fade more with each new line, and are gone after 8 seconds. Lyric Stack, a slider, sets how many: 0 to 3.
		2026-12-28 - Music: a song that does not report as loaded after 2.5 seconds is played anyway. If it does not move, it is tried again, 3 times in all.
		2026-12-28 - Music: new first settings. The visualizer is on, in 3D with 16 bars, and the glow is 10%. Settings a player already saved stay.
		2026-12-28 - Music: gradient and glow for the lyrics, and a visualizer of glowing bars with a reflection that follows the song's spectrum, in 3D or on the screen. Size, height, bars and colors are in the tab's options.
		2026-12-27 - The window can be dragged off the left, right and bottom of the screen. 36 pixels stay on to drag it back by. The search, minimize and close buttons drag the window too.
		2026-12-27 - Long sessions: closed notifications and dropdown rows are let go of. The library kept every instance it ever made. Controls stop listening to the mouse once it leaves them, and CreateMiniDropdown drops the old rows' connections on each UpdateOptions.
		2026-12-25 - Music: players can add their own Apify key in the tab's options. It is used before the script's.
		2026-12-25 - Music: YouTube and Spotify links work in every script, through the library's Apify token. CreateWindow's MusicToken replaces it (see MUSIC).
		2026-12-25 - Music: a link box over the song list. With CreateWindow's MusicServer it downloads YouTube and Spotify links as MP3s, with title, artist and cover (see MUSIC).
		2026-12-25 - Music: Camera Lock lets go while shift lock or first person is on. It used to turn the character away from where the player aimed.
		2026-12-25 - Music: songs can be deleted from the list. The search also finds albums in the Internet Archive's music collections, and downloads from a pasted link.
		2026-12-25 - Music: Follow Time, a slider for how long 3D lyrics move with the camera, 0 to 2.5 seconds, 0.6 at first.
		2026-12-25 - Music: 3D lyrics move with the camera for 0.3 seconds before they stay in place. They always appear whole on the screen. Camera Lock, a new option, glides the camera from line to line.
		2026-12-25 - Music: a song that does not load is tried 3 times, and a song that repeats is no longer loaded again.
		2026-12-25 - Music: the song list always says how to add songs, and its search box finds free ones on Audius and downloads them.
		2026-12-25 - Music: a tab that plays the songs in Native/Interface/Music, with synced lyrics on the page, on the screen and in the 3D world, and a mini player while the menu is closed. Every window has it, unless CreateWindow gets Music = false (see MUSIC).
		2026-12-24 - CreateKeySystem: the Discord and link icons load with getcustomasset from the repo's Assets, or from Roblox without it.
		2026-12-24 - CreateKeySystem: a good key turns the button green while the panes slide apart and everything fades together, in 0.2 seconds. The panel used to swing edge on, which squashed it.
		2026-12-24 - CreateKeySystem: Buy is gold text with a soft light in place of a gold button. Its panes are more solid than the window, so the world does not show through the text on low graphics. A status without a kind goes away after 5 seconds.
		2026-12-24 - CreateKeySystem: the avatar is behind the panel, so a big one cannot cover text. Site, Buy and Mascot are new, all off unless the script asks.
		2026-12-24 - Home and the key screen turn toward the mouse. They turned away from it.
		2026-12-24 - CreateKeySystem is two panes of the window's glass at a slight angle, with the window's flat controls, and it swings open on a good key. Link buttons take a Color. Home's stage sits further from the camera, so its text no longer wobbles far from the map's origin.
		2026-12-24 - CreateKeySystem: a key screen on Home's 3D stage, before any window. The script supplies Check and the links. Home's stage is now Helpers.CreateStage, shared by both.
		2026-12-24 - CreateHome's 3D panels are the window's glass: no dark layer over the world, one accent glow across the cards, and the Acrylic blur behind them. Acrylic can blur behind a tilted SurfaceGui panel.
		2026-12-24 - CreateHome HideGameUi uses Roblox's own UI switch. Turning each gui's Enabled off is now only the fallback.
		2026-12-24 - CreateHome is 3D: tilted panels over a dimmed world, the avatar, a greeting and a dock of tabs, in the window's glass, glow and gradients. HideGameUi hides the game's own UI meanwhile. Flat = true, or a small screen, keeps the page in the window.
		2026-12-24 - CreateHome: a tab of live cards (value, progress, stats, buttons) and a chip for every toggle that is on.
		2026-12-23 - Settings > Auto Execute, the first card: code that runs again after a server hop or rejoin. Saved per game in its own file.
		2026-12-23 - The page and the tab list no longer overscroll on touch, which left a gap above the sections. A tab opens at its top instead of where the last tab was scrolled to. Destroying a card removes its gap too. A section with no sub-tabs takes no room, and wrapped pills have the right height as soon as their tab opens after a resize.
		2026-12-23 - CreateGrid: picture cards on the page with a count and a search box. Clicking a card runs Callback(id, item). SetItems swaps the list, UpdateItem repaints one card.
		2026-12-20 - CreatePicker: a row whose field opens a card sheet over the window (search, group tab pills with counts, hide completed, icon cards with option chips, Clear and Done). Value is the list of picked keys, saved in state.json; Settings > Reset puts Default back. Window.DesignHost is the frame it opens in.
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
		2026-12-19 - An open window shows the mouse icon while the mouse is unlocked (MouseBehavior Default), so games that hide the cursor while unlocked still show one. It never changes the lock; closing the window restores the game's icon setting. CreateWindow ForceCursor = false opts out.
		2026-12-13 - Full max fills the safe area. Tabs sit on top at 160 by 42, search stays on that row, and sections use up to three columns. Window puts the sidebar back, including tab width. Saved as FullMax.
		2026-12-13 - Settings > Reset script puts every feature back to its default, writes state.json, and runs OnSettingsReset so the host can flush its own config. Menu colors stay.
		2026-12-14 - CreateInput value stays 14px. TextScaled is off, and a long value truncates at the end instead of shrinking.
		2026-12-14 - CreateReadout is a status line: title on the left, wrapping text on the right. It is not a text box.
		2026-12-14 - Caller text is rich text: brand, version, tabs, section names, label titles and descriptions, row titles, paragraphs, readouts, option names, suffixes, mode names, lock reasons, toasts, search hits, and hover tips. Typed boxes stay plain.
		2026-12-14 - CreateLabel title width uses the card width after the menu scale, so a long header fits instead of wrapping in a short box.
		2026-12-15 - Native skin: Native theme is the default (glass window, accent glow, Nunito). Palette keys Popover and Faint. Dark, Midnight, Graphite kept.
		2026-12-15 - Window chrome: brand mark, gradient tab pills, top bar with page title, search, minimize, close. Footer shows in Full mode only.
		2026-12-15 - CreateWindow OnCloseClick(window) for the X button (default minimizes). Window.SetPageTitle(text). Window.Skin.
		2026-12-15 - Section options are round pills. CreateLabel is a card with chevron, count badge, row hairlines. Header click folds it. CreateLabel Collapsed, label:SetCollapsed.
		2026-12-15 - Rows are 58 px. Row Description shows as a second line under the title (row 74 px). CreateWindow InlineDescriptions = false keeps hover-only tips. object:SetDescription.
		2026-12-15 - Switch, slider, mode, toast tile and bar use the accent-to-gold gradient. Switch off is a faint white track.
		2026-12-15 - CreateButton is a gradient pill sized to ButtonText (default "Click"), no cursor icon. button:SetButtonText.
		2026-12-15 - CreateMiniDropdown is a field with a chevron. List rows are 40 px with a check on the chosen one. 5+ options get a filter box.
		2026-12-15 - CreateColorPicker shows the hex as quiet text and a 32 px swatch on the right. The hex is still editable.
		2026-12-15 - Key chips are 28 px tall and sit beside the switch or button instead of over it.
		2026-12-15 - Minimize and restore fade and slide instead of zooming, so big scripts do not stutter. CreateWindow WindowScaleAnimation = true keeps the zoom.
		2026-12-15 - Hover tips clear when the row scrolls away, its card folds, its page hides, or the window minimizes. Window:GetHoverTipOwner.
		2026-12-15 - Section option pills wrap onto more lines when they do not fit, so every pill can be seen and clicked. CreateSection WrapOptions = false keeps the sideways scroller.
		2026-12-16 - Library body, CreateWindow and Theme.Mount keep their state in tables (see STRUCTURE), so the file compiles on executors that count every local. CreateWindow had 201 at the color picker. No API change.
		2026-12-16 - Acrylic keeps the game's own depth of field off for every frame it blurs and gives it back as soon as nothing is blurred. A game effect switched back on (Fisch) used to merge with it and blur the whole scene, also with the window minimized.
		2026-12-16 - A blurred surface stops blurring the frame it, a parent, or its ScreenGui hides. Closed lists and a hidden watermark no longer leave the blur up for a moment.
		2026-12-16 - Settings > Acrylic (On / Off) switches every blur, saved as "Acrylic". Library.SetAcrylic / GetAcrylic, Window:SetAcrylic, CreateWindow Acrylic = false.
		2026-12-16 - Acrylic replaces plates and its effect when a game destroys them (it used to error every frame with no blur), and places the plates after every other render step so a late camera move cannot drop the blur for a frame.
		2026-12-16 - Dropdown rows build in a time slice of each frame shared by every dropdown, lists on screen first, and a new row no longer re-applies the lock state to every row before it. A big script's load dip is shallow and spread over a few seconds instead of deep (690-row test menu, uncapped: 45-52 fps for a second before, 126-176 fps for about three seconds now).
		2026-12-16 - Settings > Transparency: a 0-100% slider for how see-through the menu is (50% is the old look, 0% solid), saved as "Transparency". Library.SetTransparency / GetTransparency, Theme.SetTransparency / GetTransparency / ListenTransparency. Theme.SetOpacity names map onto it (see TRANSPARENCY).
		2026-12-16 - Settings > Acrylic Off now saves. "Acrylic" was not in the saved keys, so the switch went back to On after a rejoin.
		2026-12-17 - Turning Acrylic off immediately unbinds its render steps, removes its plates and effect, and restores game depth of field without waiting for the normal fade.
		2026-12-17 - Collapsed dropdowns wait to build their option rows until opened. The row builder resumes from its last unbuilt option instead of rescanning every built row each frame.
		2026-12-17 - Window dragging applies only the latest pointer position once per rendered frame, avoiding redundant layout work from multiple input events.
		2026-12-17 - Dropdown rows outside the viewport detach from the scrolling frame; the canvas preserves full list height.
		2026-12-16 - Tab and sub-tab switches fade the page in without sliding the whole page list, which hitched on big scripts (worst frame 12.5 ms, 7 ms without). CreateWindow PageSlide = true keeps the slide.
		2026-12-16 - Rows added to a card queue one re-layout of their sub-tab per frame instead of one each. A big script no longer has a 70-130 ms frame right after it loads.
		2026-12-16 - The cursor guard listens to each object once. Dropdown rows that scroll out of view and back used to add a listener every time.
		2026-12-15 - Dropdown rows scrolled out of view park their contents outside the window, so dragging, minimizing and reopening a big script stay smooth.
		2026-12-15 - The window blur fades with the window on minimize and reopen. The glass tilts away from the sun and moon so it no longer shows a white glint.
		2026-12-15 - Sections always take the full page width, one per row. A wide window no longer puts two side by side.
		2026-12-15 - Removing a dropdown option no longer errors on the row's check-mark table, so player lists update when someone leaves.
		2026-12-15 - Changing theme, accent, primary, opacity or blur (or leaving Full) after a grip resize keeps the window's content at the new size. It used to go back to the size from load and spill past the edge.
		2026-12-15 - Theme listeners run one by one in pcall and leave with their control on Destroy, so a removed option no longer stops every later control from recoloring.
		2026-12-15 - Settings Save and Library.SaveConfig write state.json when Auto Save is off. They used to say "Already saved" without writing.
		2026-12-15 - root:Destroy() runs to the end, and Window:Destroy() reaches every group and control, so keybinds stop with the menu. A second Destroy does nothing.
		2026-12-15 - Dropdown search matches plain text; ( [ % no longer error. Dropdowns without Options work. Single-select fires one callback per pick. Select All count no longer drifts.
		2026-12-15 - Size slider follows the mouse while it rescales the menu and saves once on release. The hex box keeps what you type. Settings put the Full layout status bar back right on close.
		2026-12-15 - Menu key pressed twice quickly reopens the menu. Dropping the window keeps it on screen. Grabbing it during the open slide no longer jitters. Minimize closes an open mini dropdown.
		2026-12-15 - Toggle hotkeys save the new state. Mouse buttons can be bound. A destroyed toggle's keybind no longer comes back.
		2026-12-15 - Clicks count when the control slides away under a still pointer (sub-tab pills during the page slide), so a quick second click is no longer dropped. A press may move 8 px and still click.
		2026-12-15 - CreateLabel Collapsed hides its rows from the start. CreateInput works without a Callback. CreateSlider accepts Min above Max and Increment 0. SetButtonText resizes the button.

	]=]

	local RunService = game:GetService("RunService")
	local UserInputService = game:GetService("UserInputService")
	local ContextActionService = game:GetService("ContextActionService")
	local TweenService = game:GetService("TweenService")
	local TextService = game:GetService("TextService")
	local Players = game:GetService("Players")

	-- Library images. When the executor has getcustomasset, each known image is downloaded once from the
	-- NativeInterface repo's Assets folder, saved under Native/Interface/Assets, and loaded with getcustomasset.
	-- Without getcustomasset (or the file functions it needs) the rbxassetid:// link is used, as before.
	local AssetIds = {
		["105446948869784"] = true,
		["72296609649861"] = true,
		["106205298246017"] = true,
		["114499998778667"] = true,
		["84691420588185"] = true,
		["8992230677"] = true,
		["102270248923721"] = true,
		["133540704903699"] = true,
		["87591153553197"] = true,
		["116133320586695"] = true,
		["102586401053545"] = true,
		["75115213722716"] = true,
		["90114693712989"] = true,
		["78369572108119"] = true,
		["75871011309830"] = true, -- Discord
		["124316681458847"] = true, -- link
		["nate"] = true, -- only in the repo, there is no Roblox copy to fall back to
		["music"] = true, -- same
		["musicicons"] = true, -- same
	}
	local AssetCache = {}
	local AssetRepo = "https://raw.githubusercontent.com/Hosvile/NativeInterface/main/Assets/"
	local AssetDir = "Native/Interface/Assets"

	local ResolveAsset = function(url)
		if type(url) ~= "string" then
			return url
		end

		local id = string.match(url, "^rbxassetid://(%w+)$")

		if not id or not AssetIds[id] then
			return url
		end

		if AssetCache[id] ~= nil then
			return AssetCache[id] or url
		end

		-- Tried once per session. A failure falls back to the rbxassetid:// link.
		AssetCache[id] = false

		if type(getcustomasset) ~= "function" or type(writefile) ~= "function" or type(isfile) ~= "function" or type(isfolder) ~= "function" or type(makefolder) ~= "function" then
			return url
		end

		local okDirs = pcall(function()
			for _, folder in ipairs({ "Native", "Native/Interface", AssetDir }) do
				if not isfolder(folder) then
					makefolder(folder)
				end
			end
		end)

		if not okDirs then
			return url
		end

		local path = AssetDir .. "/" .. id .. ".png"

		if not isfile(path) then
			local okGet, body = pcall(function()
				return game:HttpGet(AssetRepo .. id .. ".png")
			end)

			if not (okGet and type(body) == "string" and string.sub(body, 1, 4) == "\137PNG") then
				return url
			end

			pcall(writefile, path, body)
		end

		local okAsset, asset = pcall(getcustomasset, path)

		if okAsset and type(asset) == "string" and asset ~= "" then
			AssetCache[id] = asset

			return asset
		end

		return url
	end

	local MenuIcons = {
		Brand = ResolveAsset("rbxassetid://105446948869784"),
		Search = ResolveAsset("rbxassetid://72296609649861"),
		Settings = ResolveAsset("rbxassetid://106205298246017"),
		Section = ResolveAsset("rbxassetid://114499998778667"),
		Notification = ResolveAsset("rbxassetid://84691420588185"),
		Restore = ResolveAsset("rbxassetid://105446948869784"),
	}

	-- Saved state: state.json records, Auto Save, settings.json writes.
	local Persist = {}
	Persist.StateStore = nil

	Persist.StateGet = function(state, key)
		if not Persist.StateStore then
			return nil
		end

		return Persist.StateStore:GetState(state, key)
	end

	Persist.StateSet = function(state, key, value)
		if not Persist.StateStore then
			return
		end

		Persist.StateStore:SetState(state, key, value)
	end

	local HttpService = cloneref(game:GetService("HttpService"))
	Persist.SaveRoot = "Native"

	local Save = {
		Ready = false,
		Dir = "",
		Values = {},
		LastSave = "",
		ResetListeners = {},
	}

	Persist.SaveDirty = false
	Persist.SaveQueued = false
	Persist.SaveListeners = {}

	Persist.SaveKeys = {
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
		KeyFlat = true,
		Blur = true,
		Acrylic = true,
		Transparency = true,
		Watermark = true,
		WatermarkCorner = true,
		WatermarkParts = true,
		WindowW = true,
		WindowH = true,
		MusicDisplay = true,
		MusicCameraLock = true,
		MusicFollow = true,
		MusicSway = true,
		MusicStack = true,
		MusicSize = true,
		MusicVolume = true,
		MusicBoost = true,
		MusicShuffle = true,
		MusicRepeat = true,
		MusicMini = true,
		MusicMiniX = true,
		MusicMiniY = true,
		MusicGradient = true,
		MusicColorA = true,
		MusicColorB = true,
		MusicGlow = true,
		MusicVisualizer = true,
		MusicVisualizerSize = true,
		MusicVisualizerHeight = true,
		MusicBars = true,
	}

	Persist.WriteSave = function()
		if Save.Dir == "" or not Persist.SaveDirty then
			return
		end

		Persist.SaveDirty = false

		local Ok, Encoded = pcall(function()
			return HttpService:JSONEncode(Save.Values)
		end)

		if not Ok or Save.LastSave == Encoded then
			return
		end

		Save.LastSave = Encoded
		pcall(writefile, Save.Dir .. "/settings.json", Encoded)
	end

	Persist.QueueSave = function()
		Persist.SaveDirty = true

		if Persist.SaveQueued then
			return
		end

		Persist.SaveQueued = true

		task.defer(function()
			if not Persist.SaveDirty then
				Persist.SaveQueued = false
				return
			end

			Persist.SaveQueued = false
			Persist.WriteSave()
		end)
	end

	Persist.NotifySave = function(key, value, previous)
		for index = 1, #Persist.SaveListeners do
			Persist.SaveListeners[index](key, value, previous)
		end
	end

	Persist.ApplySaveRecord = function(record)
		if type(record) ~= "table" then
			return
		end

		for key, value in record do
			local ValueType = type(value)

			if Persist.SaveKeys[key] and (ValueType == "string" or ValueType == "number" or ValueType == "boolean") then
				Save.Values[key] = value
			end
		end
	end

	Persist.StripLegacyAppearance = function()
		if type(Persist.StateStore) ~= "table" or type(Persist.StateStore.States) ~= "table" then
			return
		end

		if Persist.StateStore.States.InterfaceSettings == nil then
			return
		end

		local Previous = Persist.StateStore.States.InterfaceSettings
		Persist.StateStore.States.InterfaceSettings = nil

		local Ok, Encoded = pcall(function()
			return HttpService:JSONEncode(Persist.StateStore.States)
		end)

		if not Ok then
			Persist.StateStore.States.InterfaceSettings = Previous
			return
		end

		Persist.StateStore.LastSave = Encoded

		if type(Persist.StateStore.Dir) == "string" and Persist.StateStore.Dir ~= "" then
			pcall(writefile, Persist.StateStore.Dir .. "/config.json", Encoded)
		end
	end

	Persist.LoadRecords = nil
	Persist.Remember = nil
	Persist.Recall = nil
	Persist.WriteRecords = nil
	Persist.ControlId = nil
	Persist.Notice = nil
	Persist.AutoSaveOn = false
	Persist.NoticeWindow = nil
	Persist.AutoSaveNotice = nil
	Persist.RecordsRestored = false
	-- declared up here: SaveFeatureConfig (above the Records block) reads it
	Persist.RecordsDirty = false

	Save.Init = function(self)
		if self.Ready then
			return
		end

		self.Ready = true

		if type(isfile) ~= "function" or type(isfolder) ~= "function" or type(makefolder) ~= "function" or type(readfile) ~= "function" or type(writefile) ~= "function" then
			return
		end

		local Dir = Persist.SaveRoot .. "/Interface"
		self.Dir = Dir

		if not (isfile(Persist.SaveRoot) or isfolder(Persist.SaveRoot)) then
			makefolder(Persist.SaveRoot)
		end

		if not (isfile(Dir) or isfolder(Dir)) then
			makefolder(Dir)
		end

		Persist.LoadRecords()

		local Path = Dir .. "/settings.json"
		local HadFile = isfile(Path)
		local DecodedOk = false

		if HadFile then
			local Ok, Decoded = pcall(function()
				return HttpService:JSONDecode(readfile(Path))
			end)

			DecodedOk = Ok

			if Ok then
				Persist.ApplySaveRecord(Decoded)
			end
		end

		local Seeded = HadFile and DecodedOk and next(self.Values) ~= nil

		if not Seeded and type(Persist.StateStore) == "table" then
			if not Persist.StateStore.Initialized and type(Persist.StateStore.Init) == "function" then
				Persist.StateStore:Init()
			end

			local Legacy = Persist.StateStore.States and Persist.StateStore.States.InterfaceSettings
			Persist.ApplySaveRecord(Legacy)
		end

		Persist.StripLegacyAppearance()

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

		if not Persist.SaveKeys[key] then
			return
		end

		local Previous = self.Values[key]

		if type(value) ~= "table" and Previous == value then
			return
		end

		self.Values[key] = value
		Persist.QueueSave()
		Persist.NotifySave(key, value, Previous)
	end

	Save.Export = function(self)
		self:Init()

		local Copy = {}

		for key, value in self.Values do
			if Persist.SaveKeys[key] then
				Copy[key] = value
			end
		end

		return Copy
	end

	Save.Listen = function(self, callback)
		Persist.SaveListeners[#Persist.SaveListeners + 1] = callback

		return function()
			for index = 1, #Persist.SaveListeners do
				if Persist.SaveListeners[index] == callback then
					table.remove(Persist.SaveListeners, index)
					return
				end
			end
		end
	end

	-- Settings > Auto Execute: code that runs again after a server hop or rejoin. One file per game,
	-- because every Native script shares this folder. It is not a settings.json key: live sync uploads
	-- those, and a loader line often holds a key.
	Persist.CanAutoExecute = type(queue_on_teleport or queueonteleport) == "function"

	-- Queued once per server. On arrival it queues itself again, so later hops work even when the box
	-- runs something that never loads this library. It reads the file when it runs, so clearing the box
	-- is the cancel: clear_teleport_queue would also drop what other scripts queued.
	Persist.AutoExecuteChunk = [[
local Chunk, QueueOnly = ...
local Queue = queue_on_teleport or queueonteleport

if not getgenv().__NativeAutoExecuteQueued then
	getgenv().__NativeAutoExecuteQueued = true
	Queue(string.format("local Chunk = %q loadstring(Chunk)(Chunk)", Chunk))
end

if QueueOnly then
	return
end

if not game:IsLoaded() then
	game.Loaded:Wait()
end

local Ok, Source = pcall(readfile, "Native/Interface/autoexecute-" .. game.GameId .. ".luau")

if Ok and Source ~= "" then
	assert(loadstring(Source))()
end
]]

	Persist.AutoExecutePath = function()
		return "Native/Interface/autoexecute-" .. game.GameId .. ".luau"
	end

	Persist.GetAutoExecute = function()
		local Ok, Source = pcall(readfile, Persist.AutoExecutePath())

		return Ok and Source or ""
	end

	Persist.QueueAutoExecute = function()
		if Persist.CanAutoExecute and Persist.GetAutoExecute() ~= "" then
			loadstring(Persist.AutoExecuteChunk)(Persist.AutoExecuteChunk, true)
		end
	end

	Persist.SetAutoExecute = function(source)
		pcall(writefile, Persist.AutoExecutePath(), source)
		Persist.QueueAutoExecute()
	end

	Persist.AutoSaveLoaded = false
	Persist.AutoSaveListeners = {}

	Persist.LoadAutoSave = function()
		if Persist.AutoSaveLoaded then
			return
		end

		Persist.AutoSaveLoaded = true

		local Saved = Save:Get("AutoSave")

		if type(Saved) == "boolean" then
			Persist.AutoSaveOn = Saved
		end
	end

	Persist.ApplyAutoSave = function(enabled)
		if not Persist.StateStore or type(Persist.StateStore.SetAutoSave) ~= "function" then
			return
		end

		Persist.StateStore:SetAutoSave(enabled)
	end

	Persist.NotifyAutoSave = function(enabled)
		for index = 1, #Persist.AutoSaveListeners do
			Persist.AutoSaveListeners[index](enabled)
		end
	end

	Persist.SetAutoSave = function(enabled)
		Persist.LoadAutoSave()

		local On = enabled == true

		if Persist.AutoSaveOn == On then
			Persist.ApplyAutoSave(On)
			return
		end

		Persist.AutoSaveOn = On
		Save:Set("AutoSave", On)
		Persist.ApplyAutoSave(On)
		Persist.NotifyAutoSave(On)

		if On then
			Persist.WriteRecords()
		end

		if Persist.NoticeWindow then
			Persist.Notice("Auto Save", On and "On" or "Off")
		end
	end

	Persist.IsAutoSaveEnabled = function()
		Persist.LoadAutoSave()

		return Persist.AutoSaveOn
	end

	Persist.SaveFeatureConfig = function()
		Persist.LoadAutoSave()

		if Persist.RecordsDirty then
			Persist.WriteRecords(true)
		else
			Persist.Notice("Auto Save", "Already saved")
		end

		if Persist.StateStore and type(Persist.StateStore.Flush) == "function" then
			Persist.StateStore:Flush(true)
		end
	end

	Persist.Records = {}
	Persist.RecordsQueued = false
	Persist.RecordsLast = ""
	Persist.PendingNotices = {}

	Persist.CopyRecord = function(value)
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

	Persist.SameRecord = function(left, right)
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

	Persist.ControlId = function(config)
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

	Persist.Recall = function(id)
		if type(id) ~= "string" then
			return nil
		end

		return Persist.Records[id]
	end

	Persist.Notice = function(title, description)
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

			for index = 1, #Persist.PendingNotices do
				local Waiting = Persist.PendingNotices[index]

				if Waiting.Title ~= "Auto Save" then
					Kept[#Kept + 1] = Waiting
				end
			end

			Persist.PendingNotices = Kept

			if Persist.AutoSaveNotice and type(Persist.AutoSaveNotice.Destroy) == "function" then
				local Previous = Persist.AutoSaveNotice
				Persist.AutoSaveNotice = nil
				pcall(function()
					Previous:Destroy()
				end)
			end
		end

		if not Persist.NoticeWindow or type(Persist.NoticeWindow.CreateNotification) ~= "function" then
			Persist.PendingNotices[#Persist.PendingNotices + 1] = Payload
			return
		end

		local Toast = Persist.NoticeWindow:CreateNotification(Payload)

		if title == "Auto Save" then
			Persist.AutoSaveNotice = Toast
		end
	end

	Persist.FlushNotices = function()
		local Waiting = Persist.PendingNotices
		Persist.PendingNotices = {}

		for index = 1, #Waiting do
			local Payload = Waiting[index]

			if Persist.NoticeWindow and type(Persist.NoticeWindow.CreateNotification) == "function" then
				local Toast = Persist.NoticeWindow:CreateNotification(Payload)

				if Payload.Title == "Auto Save" then
					Persist.AutoSaveNotice = Toast
				end
			end
		end
	end

	Persist.WriteRecords = function(force, replace)
		if not Persist.RecordsDirty then
			return false
		end

		if force ~= true and Persist.AutoSaveOn ~= true then
			return false
		end

		if Save.Dir == "" then
			Persist.Notice("Auto Save", "Could not save")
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
						if type(key) == "string" and Persist.Records[key] == nil then
							Persist.Records[key] = value
						end
					end
				end
			end
		end

		local Ok, Encoded = pcall(function()
			return HttpService:JSONEncode(Persist.Records)
		end)

		if not Ok then
			Persist.Notice("Auto Save", "Could not save")
			return false
		end

		if Encoded == Persist.RecordsLast then
			Persist.RecordsDirty = false
			return false
		end

		local Wrote = pcall(writefile, Path, Encoded)

		if not Wrote then
			Persist.Notice("Auto Save", "Could not save")
			return false
		end

		Persist.RecordsDirty = false
		Persist.RecordsLast = Encoded

		if replace ~= true then
			Persist.Notice("Auto Save", "Saved")
		end

		return true
	end

	Persist.QueueRecords = function()
		Persist.RecordsDirty = true

		if Persist.AutoSaveOn ~= true or Persist.RecordsQueued then
			return
		end

		Persist.RecordsQueued = true

		task.defer(function()
			if Persist.AutoSaveOn ~= true or not Persist.RecordsDirty then
				Persist.RecordsQueued = false
				return
			end

			Persist.RecordsQueued = false
			Persist.WriteRecords()
		end)
	end

	Persist.Remember = function(id, value)
		if type(id) ~= "string" or id == "" then
			return
		end

		local Stored = Persist.CopyRecord(value)

		if Persist.SameRecord(Persist.Records[id], Stored) then
			return
		end

		Persist.Records[id] = Stored
		Persist.QueueRecords()
	end

	Persist.LoadRecords = function()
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
				Persist.Records[key] = value
			end
		end

		local EncodedOk, Encoded = pcall(function()
			return HttpService:JSONEncode(Persist.Records)
		end)

		if EncodedOk then
			Persist.RecordsLast = Encoded
		end

		Persist.RecordsRestored = next(Persist.Records) ~= nil
	end

	Persist.ApplySavedChoice = function(config)
		local Saved = Persist.Recall(Persist.ControlId(config))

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

	Persist.ChoiceValue = function(config, options)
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

	Persist.ColorRgb = {}

	Persist.ColorRgb.ClampChannel = function(value)
		if type(value) ~= "number" then
			return 0
		end

		return math.clamp(math.round(value), 0, 255)
	end

	Persist.ColorRgb.PackRgb = function(color)
		if typeof(color) ~= "Color3" then
			return { R = 235, G = 94, B = 94 }
		end

		return {
			R = Persist.ColorRgb.ClampChannel(color.R * 255),
			G = Persist.ColorRgb.ClampChannel(color.G * 255),
			B = Persist.ColorRgb.ClampChannel(color.B * 255),
		}
	end

	Persist.ColorRgb.UnpackRgb = function(source, fallback)
		fallback = fallback or Color3.fromRGB(235, 94, 94)

		if typeof(source) == "Color3" then
			return source
		end

		if type(source) == "table" then
			local R = source.R or source.r
			local G = source.G or source.g
			local B = source.B or source.b

			if type(R) == "number" and type(G) == "number" and type(B) == "number" then
				return Color3.fromRGB(Persist.ColorRgb.ClampChannel(R), Persist.ColorRgb.ClampChannel(G), Persist.ColorRgb.ClampChannel(B))
			end
		end

		return fallback
	end

	Persist.ColorRgb.FormatHex = function(color)
		local Packed = Persist.ColorRgb.PackRgb(color)

		return string.format("#%02X%02X%02X", Packed.R, Packed.G, Packed.B)
	end

	Persist.ColorRgb.ParseHex = function(text)
		if type(text) ~= "string" then
			return nil
		end

		-- whitespace first, so a pasted " #EB5E5E" still loses its "#"
		local Hex = text:gsub("%s", ""):gsub("^#", ""):upper()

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

	-- Connections the library owns, sandbox helpers, keybind input guard.
	local Runtime = {}
	Runtime.KeybindInputGuard = {}

		-- getgenv is not on every executor. Fall back to _G so the library still loads.
		Runtime.SharedEnv = (type(getgenv) == "function" and getgenv()) or _G

	Runtime.KeybindInputGuard.IsSuppressed = function()
		local UntilClock = Runtime.SharedEnv.__NativeKeybindSuppressUntil

		return type(UntilClock) == "number" and os.clock() < UntilClock
	end

	Runtime.KeybindInputGuard.IsChatInputFocused = function()
		local Ok, ChatFocused = pcall(function()
			local Bar = game:GetService("TextChatService").ChatInputBarConfiguration

			return Bar and Bar.IsFocused == true
		end)

		return Ok and ChatFocused == true
	end

	Runtime.InterfaceConnections = Runtime.SharedEnv.__NativeInterfaceConnections

	if type(Runtime.InterfaceConnections) ~= "table" then
		Runtime.InterfaceConnections = {}
		Runtime.SharedEnv.__NativeInterfaceConnections = Runtime.InterfaceConnections
	end

	Runtime.DisconnectInterfaceConnections = function()
		for Index = #Runtime.InterfaceConnections, 1, -1 do
			local Connection = Runtime.InterfaceConnections[Index]
			Runtime.InterfaceConnections[Index] = nil

			if Connection and type(Connection.Disconnect) == "function" then
				pcall(Connection.Disconnect, Connection)
			end
		end
	end

	Runtime.DisconnectInterfaceConnections()

	-- Connections made by this copy of the library only. The shared list above is cleared when a new
	-- copy loads; root:Destroy() clears this one, so destroying an old root after a newer copy has
	-- loaded can't cut the newer copy's connections.
	Runtime.OwnInterfaceConnections = {}

	Runtime.DisconnectOwnInterfaceConnections = function()
		for Index = #Runtime.OwnInterfaceConnections, 1, -1 do
			local Connection = Runtime.OwnInterfaceConnections[Index]
			Runtime.OwnInterfaceConnections[Index] = nil

			if Connection and type(Connection.Disconnect) == "function" then
				pcall(Connection.Disconnect, Connection)
			end
		end
	end

	Runtime.TrackInterfaceConnection = function(Connection)
		if Connection ~= nil then
			Runtime.InterfaceConnections[#Runtime.InterfaceConnections + 1] = Connection
			Runtime.OwnInterfaceConnections[#Runtime.OwnInterfaceConnections + 1] = Connection
		end

		return Connection
	end
	
	Runtime.flatten = function(args, start, len)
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
	
	Runtime.sandboxcall = function(func, ...)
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

		return Runtime.flatten(Results, 1, ResultsLen)
	end
	
	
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
	
				return value
			end;
			__newindex = function(self, key, value)
				rawset(self, key, value)
			end;
		})
	end
	
	-- Shared helpers: hover tips, input events, tweens, glows.
	local Helpers = {}
	Helpers.IsInside = function(instance, position)
		local absolutePosition = instance.AbsolutePosition
		local absoluteSize = instance.AbsoluteSize
	
		return position.X >= absolutePosition.X and position.X <= absolutePosition.X + absoluteSize.X and position.Y >= absolutePosition.Y and position.Y <= absolutePosition.Y + absoluteSize.Y
	end

	Helpers.GetWindowFromNode = function(node)
		while node do
			if node.Tabs then
				return node
			end

			node = node.ParentObject
		end

		return nil
	end

	Helpers.PageColumnMetrics = function(pageScroll)
		local Width = 0

		if pageScroll then
			Width = pageScroll.AbsoluteSize.X / Helpers.LayoutScale(pageScroll)
		end

		if Width < 50 or Width >= 1080 then
			return 1 / 3, -8
		end

		if Width >= 760 then
			return 0.5, -4
		end

		return 1, 0
	end

	Helpers.BindHoverDescription = function(window, root, getText)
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

			-- A MouseLeave that never came (row scrolled away, page hid) leaves the count high, and the
			-- tip would then never clear on leave. Start over when this root does not own the tip.
			if window.GetHoverTipOwner and window:GetHoverTipOwner() ~= root then
				HoverCount = 0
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
		-- A part that leaves and comes back (option rows park off-screen parts) fires
		-- DescendantAdded again; bind it once.
		local BoundTargets = setmetatable({}, { __mode = "k" })

		local BindTarget = function(gui)
			if not gui:IsA("GuiObject") or BoundTargets[gui] then
				return
			end

			BoundTargets[gui] = true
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

	Helpers.BindOwnHoverDescription = function(parent, gui, itemConfig)
		if type(itemConfig) ~= "table" then
			return
		end

		if type(itemConfig.Description) ~= "string" or itemConfig.Description == "" then
			if typeof(gui) ~= "Instance" or not gui:FindFirstChild("RowDescription") then
				return
			end
		end

		if typeof(gui) ~= "Instance" or not gui:IsA("GuiObject") then
			return
		end

		local Window = Helpers.GetWindowFromNode(parent)

		if not Window then
			return
		end

		Helpers.BindHoverDescription(Window, gui, function()
			local Inline = gui:FindFirstChild("RowDescription")

			if Inline and Inline.Visible and Inline.TextFits then
				return nil
			end

			return itemConfig.Description
		end)

	end

	Helpers.ColorPickerPopoverWidth = 226
	Helpers.ColorPickerPopoverHeight = 248
	Helpers.ColorPickerRootPadding = 14
	Helpers.ColorPickerSvSize = 180
	Helpers.ColorPickerHueWidth = 14
	Helpers.ColorPickerPanelGap = 8
	Helpers.ColorPickerFieldFill = Color3.fromRGB(58, 66, 85)
	Helpers.ColorPickerMuted = Color3.fromRGB(106, 114, 128)
	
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
				local IsHovering = Helpers.IsInside(instance, inputObject.Position)
	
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
	
				local IsHovering = Helpers.IsInside(instance, inputObject.Position)
	
				if IsHovering == state.Hovering then
					return
				end
	
				state.Hovering = IsHovering
	
				callback(state.Hovering, inputObject.Position.X, inputObject.Position.Y)

				-- the mouse never sends End for a move, so without this every control the pointer ever
				-- touched kept listening to it, also after it was destroyed. Entering again reconnects.
				if not IsHovering and inputObject.UserInputType == Enum.UserInputType.MouseMovement then
					Signals[Identifier]:Disconnect(); Signals[Identifier] = nil
				end
			end)
		end)
	end
	
	-- How far (px) the pointer may travel between press and release and still count as a click,
	-- even when the control is no longer under it.
	Helpers.ClickSlop = 8

	-- A click is a press that began on the control and was released either on the control or
	-- close to where it was pressed. The release is watched globally: a control that slides away
	-- under a still pointer (a pill during the page slide after a sub-tab switch) never sees its
	-- own InputEnded, so a quick second click used to be dropped. Returns two disconnectables.
	local ClickEvent = function(instance, callback, state)
		state = state or {}

		local Pending = nil

		local DropPending = function()
			local Press = Pending
			Pending = nil

			if Press and Press.Conn then
				Press.Conn:Disconnect()
			end
		end

		local Began = instance.InputBegan:Connect(function(inputObject)
			if inputObject.UserInputState ~= Enum.UserInputState.Begin then
				return
			end

			local Type = inputObject.UserInputType

			if Type ~= Enum.UserInputType.MouseButton1 and Type ~= Enum.UserInputType.Touch then
				return
			end

			DropPending()

			local Press = {
				Start = Vector2.new(inputObject.Position.X, inputObject.Position.Y),
			}

			Pending = Press

			Press.Conn = UserInputService.InputEnded:Connect(function(endInput)
				if endInput.UserInputType ~= Type then
					return
				end

				-- each finger is its own InputObject; the mouse button is one stream
				if Type == Enum.UserInputType.Touch and endInput ~= inputObject then
					return
				end

				if Pending ~= Press then
					Press.Conn:Disconnect()
					return
				end

				DropPending()

				if not instance.Parent then
					return
				end

				local Position = Vector2.new(endInput.Position.X, endInput.Position.Y)

				if Helpers.IsInside(instance, Position) or (Position - Press.Start).Magnitude <= Helpers.ClickSlop then
					callback()
				end
			end)
		end)

		return Began, { Disconnect = DropPending }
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
		end), Runtime.TrackInterfaceConnection(UserInputService.InputChanged:Connect(function(inputObject, processed)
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
	
	Helpers.ActiveSmoothTweens = setmetatable({}, { __mode = "k" })
	local EaseFast = TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	-- Stand-in for controls made without a Callback, so task.spawn never gets nil.
	local NoCallback = function() end
	local EaseSmooth = TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
	Helpers.EaseSlow = TweenInfo.new(0.32, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
	Helpers.EaseSlider = TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

	local SmoothTween = function(instance, info, properties)
		if not instance then
			return nil
		end

		-- One running tween per property. A new tween only cancels tweens that move the same
		-- properties, so a fade and a slide on the same frame no longer cut each other off.
		local Slots = Helpers.ActiveSmoothTweens[instance]

		if not Slots then
			Slots = {}
			Helpers.ActiveSmoothTweens[instance] = Slots
		end

		local Tw = TweenService:Create(instance, info or EaseSmooth, properties)

		for property in properties do
			local Prev = Slots[property]

			if Prev and Prev ~= Tw then
				Prev:Cancel()
			end

			Slots[property] = Tw
		end

		Tw:Play()

		return Tw
	end

	local CreateTween = function(instance)
		local OldProperties = {}
		local ActiveTween = nil
	
		local LocalTweenInfo = TweenInfo.new(0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
	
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
	
	Helpers.SanitizeNumberInput = function(text, integerOnly)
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
	
	Helpers.SetGuiLocked = function(instance, locked)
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
	
	Helpers.FadeInfo = TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	local BodyFace = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.SemiBold, Enum.FontStyle.Normal)
	local TitleFace = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.ExtraBold, Enum.FontStyle.Normal)

	local Theme = {}

	-- Theme tables and state behind Theme.*.
	local ThemeData = {}
	ThemeData.Themes = {
		Native = {
			Glass = true,
			-- Linh: pls don't recolor Native, the red is the original look
			Accent = Color3.fromRGB(255, 93, 108),
			AccentEnd = Color3.fromRGB(255, 196, 107),
			Halo = true,
			Window = Color3.fromRGB(28, 24, 31),
			WindowTransparency = 0.06,
			BlurTransparency = 0.2,
			Backdrop1 = Color3.fromRGB(52, 46, 54),
			Backdrop2 = Color3.fromRGB(43, 39, 46),
			Backdrop3 = Color3.fromRGB(32, 34, 43),
			Backdrop4 = Color3.fromRGB(26, 32, 42),
			GlowAlpha = 0.5,
			GlowSecondAlpha = 0.16,
			Navigation = Color3.fromRGB(28, 24, 31),
			NavigationTransparency = 1,
			Page = Color3.fromRGB(28, 24, 31),
			PageTransparency = 1,
			Section = Color3.fromRGB(255, 255, 255),
			SectionTransparency = 0.955,
			SectionStroke = Color3.fromRGB(64, 58, 66),
			Control = Color3.fromRGB(54, 48, 56),
			Chip = Color3.fromRGB(36, 30, 36),
			Popover = Color3.fromRGB(27, 21, 27),
			Text = Color3.fromRGB(255, 245, 245),
			Muted = Color3.fromRGB(178, 166, 170),
			Faint = Color3.fromRGB(122, 112, 117),
		},
		Dark = {
			Glass = true,
			Accent = Color3.fromRGB(206, 211, 222),
			Window = Color3.fromRGB(20, 20, 23),
			WindowTransparency = 0.05,
			BlurTransparency = 0.18,
			Backdrop1 = Color3.fromRGB(44, 44, 49),
			Backdrop2 = Color3.fromRGB(35, 35, 40),
			Backdrop3 = Color3.fromRGB(27, 27, 31),
			Backdrop4 = Color3.fromRGB(21, 21, 25),
			GlowAlpha = 0.1,
			Navigation = Color3.fromRGB(20, 20, 23),
			NavigationTransparency = 1,
			Page = Color3.fromRGB(20, 20, 23),
			PageTransparency = 1,
			Section = Color3.fromRGB(255, 255, 255),
			SectionTransparency = 0.955,
			SectionStroke = Color3.fromRGB(58, 58, 64),
			Control = Color3.fromRGB(52, 52, 58),
			Chip = Color3.fromRGB(30, 30, 34),
			Popover = Color3.fromRGB(23, 23, 27),
			Text = Color3.fromRGB(243, 245, 247),
			Muted = Color3.fromRGB(160, 164, 172),
			Faint = Color3.fromRGB(112, 116, 124),
		},
		Midnight = {
			Glass = true,
			Accent = Color3.fromRGB(146, 164, 255),
			Window = Color3.fromRGB(10, 14, 26),
			WindowTransparency = 0.05,
			BlurTransparency = 0.18,
			Backdrop1 = Color3.fromRGB(36, 46, 80),
			Backdrop2 = Color3.fromRGB(25, 33, 60),
			Backdrop3 = Color3.fromRGB(16, 22, 43),
			Backdrop4 = Color3.fromRGB(10, 14, 30),
			GlowAlpha = 0.1,
			Navigation = Color3.fromRGB(10, 14, 26),
			NavigationTransparency = 1,
			Page = Color3.fromRGB(10, 14, 26),
			PageTransparency = 1,
			Section = Color3.fromRGB(255, 255, 255),
			SectionTransparency = 0.955,
			SectionStroke = Color3.fromRGB(40, 52, 84),
			Control = Color3.fromRGB(36, 50, 78),
			Chip = Color3.fromRGB(12, 16, 30),
			Popover = Color3.fromRGB(13, 18, 34),
			Text = Color3.fromRGB(236, 240, 248),
			Muted = Color3.fromRGB(140, 156, 186),
			Faint = Color3.fromRGB(96, 110, 140),
		},
		Graphite = {
			Glass = true,
			Accent = Color3.fromRGB(228, 192, 132),
			Window = Color3.fromRGB(40, 40, 44),
			WindowTransparency = 0.05,
			BlurTransparency = 0.22,
			Backdrop1 = Color3.fromRGB(76, 76, 82),
			Backdrop2 = Color3.fromRGB(63, 63, 69),
			Backdrop3 = Color3.fromRGB(51, 51, 57),
			Backdrop4 = Color3.fromRGB(43, 43, 49),
			GlowAlpha = 0.1,
			Navigation = Color3.fromRGB(40, 40, 44),
			NavigationTransparency = 1,
			Page = Color3.fromRGB(40, 40, 44),
			PageTransparency = 1,
			Section = Color3.fromRGB(255, 255, 255),
			SectionTransparency = 0.95,
			SectionStroke = Color3.fromRGB(84, 84, 90),
			Control = Color3.fromRGB(72, 72, 78),
			Chip = Color3.fromRGB(44, 44, 48),
			Popover = Color3.fromRGB(44, 44, 49),
			Text = Color3.fromRGB(245, 245, 246),
			Muted = Color3.fromRGB(176, 176, 182),
			Faint = Color3.fromRGB(126, 126, 132),
		},
		Ocean = {
			Glass = true,
			Accent = Color3.fromRGB(104, 220, 232),
			Window = Color3.fromRGB(3, 38, 80),
			WindowTransparency = 0.05,
			BlurTransparency = 0.18,
			Backdrop1 = Color3.fromRGB(0, 108, 168),
			Backdrop2 = Color3.fromRGB(0, 98, 160),
			Backdrop3 = Color3.fromRGB(2, 68, 124),
			Backdrop4 = Color3.fromRGB(3, 42, 92),
			GlowAlpha = 0.1,
			Navigation = Color3.fromRGB(3, 38, 80),
			NavigationTransparency = 1,
			Page = Color3.fromRGB(3, 38, 80),
			PageTransparency = 1,
			Section = Color3.fromRGB(255, 255, 255),
			SectionTransparency = 0.95,
			SectionStroke = Color3.fromRGB(28, 112, 168),
			Control = Color3.fromRGB(12, 88, 140),
			Chip = Color3.fromRGB(4, 48, 92),
			Popover = Color3.fromRGB(5, 52, 98),
			Text = Color3.fromRGB(238, 249, 255),
			Muted = Color3.fromRGB(168, 210, 234),
			Faint = Color3.fromRGB(116, 166, 198),
			Clear = 0.7,
		},
		White = {
			Glass = true,
			Accent = Color3.fromRGB(46, 92, 172),
			Window = Color3.fromRGB(246, 248, 252),
			WindowTransparency = 0.04,
			BlurTransparency = 0.12,
			Backdrop1 = Color3.fromRGB(255, 255, 255),
			Backdrop2 = Color3.fromRGB(250, 251, 254),
			Backdrop3 = Color3.fromRGB(243, 246, 251),
			Backdrop4 = Color3.fromRGB(233, 238, 247),
			GlowAlpha = 0.1,
			Navigation = Color3.fromRGB(246, 248, 252),
			NavigationTransparency = 1,
			Page = Color3.fromRGB(246, 248, 252),
			PageTransparency = 1,
			Section = Color3.fromRGB(28, 34, 48),
			SectionTransparency = 0.95,
			SectionStroke = Color3.fromRGB(212, 218, 229),
			Control = Color3.fromRGB(224, 229, 239),
			Chip = Color3.fromRGB(236, 240, 247),
			Popover = Color3.fromRGB(252, 253, 255),
			Text = Color3.fromRGB(28, 34, 48),
			Muted = Color3.fromRGB(88, 98, 116),
			Faint = Color3.fromRGB(124, 134, 152),
			Ink = Color3.fromRGB(28, 34, 48),
			Clear = 0.35,
		},
		Sakura = {
			Glass = true,
			Accent = Color3.fromRGB(255, 164, 194),
			Window = Color3.fromRGB(48, 26, 40),
			WindowTransparency = 0.05,
			BlurTransparency = 0.18,
			Backdrop1 = Color3.fromRGB(126, 72, 98),
			Backdrop2 = Color3.fromRGB(98, 55, 78),
			Backdrop3 = Color3.fromRGB(70, 39, 58),
			Backdrop4 = Color3.fromRGB(50, 28, 44),
			GlowAlpha = 0.1,
			Navigation = Color3.fromRGB(48, 26, 40),
			NavigationTransparency = 1,
			Page = Color3.fromRGB(48, 26, 40),
			PageTransparency = 1,
			Section = Color3.fromRGB(255, 255, 255),
			SectionTransparency = 0.95,
			SectionStroke = Color3.fromRGB(120, 74, 98),
			Control = Color3.fromRGB(98, 58, 80),
			Chip = Color3.fromRGB(56, 30, 46),
			Popover = Color3.fromRGB(58, 32, 48),
			Text = Color3.fromRGB(255, 242, 247),
			Muted = Color3.fromRGB(218, 178, 196),
			Faint = Color3.fromRGB(166, 126, 146),
		},
		Forest = {
			Glass = true,
			Accent = Color3.fromRGB(152, 212, 148),
			Window = Color3.fromRGB(14, 32, 25),
			WindowTransparency = 0.05,
			BlurTransparency = 0.18,
			Backdrop1 = Color3.fromRGB(44, 88, 68),
			Backdrop2 = Color3.fromRGB(33, 68, 53),
			Backdrop3 = Color3.fromRGB(23, 49, 39),
			Backdrop4 = Color3.fromRGB(15, 34, 28),
			GlowAlpha = 0.1,
			Navigation = Color3.fromRGB(14, 32, 25),
			NavigationTransparency = 1,
			Page = Color3.fromRGB(14, 32, 25),
			PageTransparency = 1,
			Section = Color3.fromRGB(255, 255, 255),
			SectionTransparency = 0.95,
			SectionStroke = Color3.fromRGB(52, 90, 72),
			Control = Color3.fromRGB(38, 74, 58),
			Chip = Color3.fromRGB(17, 38, 30),
			Popover = Color3.fromRGB(18, 40, 32),
			Text = Color3.fromRGB(238, 248, 242),
			Muted = Color3.fromRGB(160, 192, 174),
			Faint = Color3.fromRGB(112, 144, 126),
		},
	}

	ThemeData.Accents = {
		Rose = Color3.fromRGB(255, 93, 108),
		Pink = Color3.fromRGB(255, 122, 198),
		Blue = Color3.fromRGB(111, 139, 255),
		Violet = Color3.fromRGB(167, 123, 255),
		Green = Color3.fromRGB(54, 211, 154),
		Amber = Color3.fromRGB(255, 181, 71),
	}

	ThemeData.PrimaryHues = {
		Rose = Color3.fromRGB(186, 104, 110),
		Blue = Color3.fromRGB(98, 140, 196),
		Violet = Color3.fromRGB(142, 116, 186),
		Green = Color3.fromRGB(86, 158, 128),
		Amber = Color3.fromRGB(186, 146, 92),
	}

	ThemeData.PrimaryOrder = { "Slate", "Rose", "Blue", "Violet", "Green", "Amber" }
	ThemeData.SurfaceKeys = {
		Window = true,
		Navigation = true,
		Page = true,
		Section = true,
		SectionStroke = true,
		Chip = true,
		Control = true,
		Muted = true,
		Popover = true,
		Backdrop1 = true,
		Backdrop2 = true,
		Backdrop3 = true,
		Backdrop4 = true,
	}

	ThemeData.AccentOrder = { "Match", "Rose", "Pink", "Blue", "Violet", "Green", "Amber" }
	ThemeData.ThemeOrder = { "Native", "Ocean", "White", "Sakura", "Forest", "Dark", "Midnight", "Graphite" }
	ThemeData.OpacityOrder = { "Solid", "Soft", "Glass" }

	ThemeData.OpacityExtra = {
		Solid = 0,
		Soft = 0.12,
		Glass = 0.28,
	}

	-- Settings > Transparency (0-100, saved as "Transparency"). 50 is the glass look the menu
	-- always had. The Solid / Soft / Glass names of Theme.SetOpacity are points on the same scale.
	ThemeData.TransparencyDefault = 50
	ThemeData.OpacityPercent = {
		Solid = 21,
		Soft = 33,
		Glass = 50,
	}
	ThemeData.TransparencyListeners = {}

	-- Added to a surface's own transparency: -0.2 at 0% (the window glass is solid), 0.28 at 50%
	-- (the old Glass opacity), 0.6 at 100%.
	ThemeData.TransparencyExtra = function()
		local Alpha = math.clamp((ThemeData.Current.Transparency or ThemeData.TransparencyDefault) / 100, 0, 1)

		if Alpha <= 0.5 then
			return -0.2 + Alpha * 0.96
		end

		return 0.28 + (Alpha - 0.5) * 0.64
	end

	ThemeData.NearestOpacity = function(percent)
		local Best, Gap = "Glass", math.huge

		for index = 1, #ThemeData.OpacityOrder do
			local Name = ThemeData.OpacityOrder[index]
			local Distance = math.abs(ThemeData.OpacityPercent[Name] - percent)

			if Distance < Gap then
				Best, Gap = Name, Distance
			end
		end

		return Best
	end

	ThemeData.ScaleMin = 0.25
	ThemeData.ScaleMax = 1.5

	ThemeData.Current = {
		Theme = "Native",
		Accent = "Match",
		Custom = nil,
		Primary = "Slate",
		Opacity = "Solid",
		Transparency = 50,
		Scale = 1,
		NoticeCorner = "TopRight",
		FullMax = false,
		Blur = true,
		Watermark = true,
		WatermarkCorner = "TopRight",
	}

	ThemeData.PaletteCache = nil

	ThemeData.Loaded = false
	ThemeData.Listeners = {}
	ThemeData.Binds = {}
	ThemeData.Notes = {}
	ThemeData.ScaleTargets = {}
	ThemeData.ScaleListeners = {}
	ThemeData.PreviousAccent = ThemeData.Accents.Rose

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

	ThemeData.ColorsClose = function(a, b)
		if typeof(a) ~= "Color3" or typeof(b) ~= "Color3" then
			return false
		end

		return math.abs(a.R - b.R) < 0.02 and math.abs(a.G - b.G) < 0.02 and math.abs(a.B - b.B) < 0.02
	end

	ThemeData.Load = function()
		if ThemeData.Loaded then
			return
		end

		ThemeData.Loaded = true

		local ThemeName = Save:Get("Theme")
		local AccentName = Save:Get("Accent")
		local OpacityName = Save:Get("Opacity")
		local PrimaryName = Save:Get("Primary")

		if ThemeData.Themes[ThemeName] then
			ThemeData.Current.Theme = ThemeName
		end

		if ThemeData.Accents[AccentName] or AccentName == "Custom" or AccentName == "Match" then
			ThemeData.Current.Accent = AccentName
		end

		if ThemeData.OpacityExtra[OpacityName] ~= nil then
			ThemeData.Current.Opacity = OpacityName
		end

		if PrimaryName == "Slate" or ThemeData.PrimaryHues[PrimaryName] then
			ThemeData.Current.Primary = PrimaryName
		end

		local ScalePercent = Save:Get("Scale")

		if type(ScalePercent) == "number" then
			local Percent = math.clamp(math.floor(ScalePercent + 0.5), ThemeData.ScaleMin * 100, ThemeData.ScaleMax * 100)
			ThemeData.Current.Scale = Percent / 100

			if Percent ~= ScalePercent then
				Save:Set("Scale", Percent)
			end
		end

		local NoticeName = Save:Get("NoticeCorner")

		if type(NoticeName) == "string" and Theme.NoticeCorners[NoticeName] then
			ThemeData.Current.NoticeCorner = NoticeName
		end

		ThemeData.Current.FullMax = Save:Get("FullMax") == true

		local WatermarkSaved = Save:Get("Watermark")
		local WatermarkCornerSaved = Save:Get("WatermarkCorner")

		if type(WatermarkSaved) == "boolean" then
			ThemeData.Current.Watermark = WatermarkSaved
		end

		if type(WatermarkCornerSaved) == "string" and Theme.WatermarkCorners and Theme.WatermarkCorners[WatermarkCornerSaved] then
			ThemeData.Current.WatermarkCorner = WatermarkCornerSaved
		end

		-- How see-through the menu is comes from Settings > Transparency ("Transparency", 0-100,
		-- 50 by default: the glass look). The old "Opacity" key is not read, because builds without
		-- the slider forced Glass anyway; Theme.SetOpacity names map onto the slider. Acrylic (the
		-- world blur) is on unless the player turned it off in Settings > Acrylic. It saves as
		-- "Acrylic": the older "Blur" key is not read, because builds without the switch forced the
		-- blur on anyway.
		local TransparencySaved = Save:Get("Transparency")

		if type(TransparencySaved) == "number" and TransparencySaved == TransparencySaved then
			ThemeData.Current.Transparency = math.clamp(math.floor(TransparencySaved + 0.5), 0, 100)
		end

		ThemeData.Current.Opacity = ThemeData.NearestOpacity(ThemeData.Current.Transparency)
		ThemeData.Current.Blur = Save:Get("Acrylic") ~= false

		local WindowWSaved = Save:Get("WindowW")
		local WindowHSaved = Save:Get("WindowH")

		if type(WindowWSaved) == "number" and type(WindowHSaved) == "number" then
			ThemeData.Current.WindowW = math.max(Theme.WindowMinWidth or 640, math.floor(WindowWSaved))
			ThemeData.Current.WindowH = math.max(Theme.WindowMinHeight or 420, math.floor(WindowHSaved))
		end

		if ThemeData.Current.Accent == "Custom" then
			ThemeData.Current.Custom = Persist.ColorRgb.UnpackRgb({
				R = Save:Get("AccentR"),
				G = Save:Get("AccentG"),
				B = Save:Get("AccentB"),
			}, ThemeData.Accents.Rose)
		end

		ThemeData.PreviousAccent = Theme.GetAccent()
	end

	Theme.GetAccent = function()
		ThemeData.Load()

		if ThemeData.Current.Accent == "Custom" and ThemeData.Current.Custom then
			return ThemeData.Current.Custom
		end

		return ThemeData.Accents[ThemeData.Current.Accent] or ThemeData.Themes[ThemeData.Current.Theme].Accent
	end

	Theme.OnAccent = function(color)
		local Accent = color or Theme.GetAccent()
		local Light = Accent.R * 0.299 + Accent.G * 0.587 + Accent.B * 0.114

		return Light > 0.6 and Color3.fromRGB(24, 30, 42) or Color3.new(1, 1, 1)
	end

	ThemeData.TintSurface = function(base, primary)
		local Hue = select(1, primary:ToHSV())
		local _, Saturation, Value = base:ToHSV()
		local NextSaturation = math.clamp(Saturation * 0.4 + 0.16, 0.12, 0.36)

		return Color3.fromHSV(Hue, NextSaturation, Value)
	end

	Theme.GetPalette = function()
		ThemeData.Load()

		if ThemeData.PaletteCache then
			return ThemeData.PaletteCache
		end

		local Base = ThemeData.Themes[ThemeData.Current.Theme] or ThemeData.Themes.Dark
		local Primary = ThemeData.PrimaryHues[ThemeData.Current.Primary]

		if not Primary then
			ThemeData.PaletteCache = Base
			return Base
		end

		local Tinted = {}

		for key, value in Base do
			if ThemeData.SurfaceKeys[key] and typeof(value) == "Color3" then
				Tinted[key] = ThemeData.TintSurface(value, Primary)
			else
				Tinted[key] = value
			end
		end

		ThemeData.PaletteCache = Tinted
		return Tinted
	end

	-- Linh: wrap your white colors in this or they vanish on the White theme
	Theme.Ink = function(color)
		return Theme.GetPalette().Ink or color
	end

	Theme.GetOpacity = function()
		ThemeData.Load()

		return ThemeData.Current.Opacity
	end

	Theme.IsFullMax = function()
		ThemeData.Load()

		return ThemeData.Current.FullMax
	end

	Theme.SetFullMax = function(enabled, root)
		ThemeData.Load()

		local Next = enabled and true or false

		if ThemeData.Current.FullMax == Next then
			return
		end

		ThemeData.Current.FullMax = Next
		Save:Set("FullMax", Next)

		if Theme.ApplyScale then
			Theme.ApplyScale()
		end

		Theme.Apply(root)
	end

	-- Every built-in theme is a glass theme: blurred, see-through fill, accent glow, white hairlines.
	Theme.IsGlass = function()
		ThemeData.Load()

		local Base = ThemeData.Themes[ThemeData.Current.Theme]

		return Base ~= nil and Base.Glass == true
	end

	-- Acrylic: the blurred world behind windows, popups and the watermark (Settings > Acrylic).
	-- On by default. Library.SetAcrylic / GetAcrylic are the same switch.
	Theme.GetBlur = function()
		ThemeData.Load()

		return ThemeData.Current.Blur ~= false
	end

	Theme.SetBlur = function(enabled, root)
		ThemeData.Load()

		local Next = enabled ~= false

		if ThemeData.Current.Blur == Next then
			return
		end

		ThemeData.Current.Blur = Next
		Save:Set("Acrylic", Next)
		Theme.Apply(root)
	end

	-- Watermark (Settings > Watermark). On by default, in the top right of Roblox's top bar row.
	-- Center is the top middle. The choice saves like the other menu settings.
	Theme.WatermarkCorners = {
		TopLeft = true,
		Center = true,
		TopRight = true,
		BottomLeft = true,
		BottomRight = true,
	}
	Theme.WatermarkHeight = 34
	Theme.WatermarkListeners = {}

	Theme.GetWatermark = function()
		ThemeData.Load()

		return ThemeData.Current.Watermark ~= false, ThemeData.Current.WatermarkCorner or "TopRight"
	end

	Theme.SetWatermark = function(enabled, corner)
		ThemeData.Load()

		local NextOn = enabled ~= false
		local NextCorner = ThemeData.Current.WatermarkCorner or "TopRight"

		if type(corner) == "string" and Theme.WatermarkCorners[corner] then
			NextCorner = corner
		end

		if ThemeData.Current.Watermark == NextOn and ThemeData.Current.WatermarkCorner == NextCorner then
			return
		end

		ThemeData.Current.Watermark = NextOn
		ThemeData.Current.WatermarkCorner = NextCorner
		Save:Set("Watermark", NextOn)
		Save:Set("WatermarkCorner", NextCorner)
		Theme.TellWatermark()
	end

	Theme.TellWatermark = function()
		local Listening = table.clone(Theme.WatermarkListeners)

		for index = 1, #Listening do
			task.spawn(Listening[index], Theme.GetWatermark())
		end
	end

	Theme.WatermarkParts = { "Name", "FPS", "Ping", "Time" }

	Theme.GetWatermarkParts = function()
		local Saved = Save:Get("WatermarkParts")
		local Picked = type(Saved) == "string" and string.split(Saved, ",") or Theme.WatermarkParts
		local Shown = {}

		for _, Name in Theme.WatermarkParts do
			Shown[Name] = table.find(Picked, Name) ~= nil
		end

		return Shown
	end

	Theme.SetWatermarkParts = function(shown)
		local Picked = {}

		for _, Name in Theme.WatermarkParts do
			if shown[Name] then
				table.insert(Picked, Name)
			end
		end

		Save:Set("WatermarkParts", table.concat(Picked, ","))
		Theme.TellWatermark()
	end

	-- A script's starting spot (CreateWindow{ Watermark = "BottomLeft" }). The player's saved pick wins.
	Theme.SetWatermarkDefault = function(corner)
		ThemeData.Load()

		if type(corner) == "string" and Theme.WatermarkCorners[corner] and Save:Get("WatermarkCorner") == nil then
			ThemeData.Current.WatermarkCorner = corner
		end
	end

	Theme.ListenWatermark = function(callback)
		local Listening = Theme.WatermarkListeners

		Listening[#Listening + 1] = callback

		return function()
			for index = 1, #Listening do
				if Listening[index] == callback then
					table.remove(Listening, index)
					break
				end
			end
		end
	end

	Theme.Transparency = function(base)
		ThemeData.Load()

		if base >= 1 then
			return 1
		end

		if base > 0.85 then
			return math.clamp(base, 0, 0.99)
		end

		return math.clamp(base + ThemeData.TransparencyExtra(), 0, 0.85) * (Theme.GetPalette().Clear or 1)
	end

	Theme.Listen = function(callback)
		ThemeData.Listeners[#ThemeData.Listeners + 1] = callback

		return function()
			for index = 1, #ThemeData.Listeners do
				if ThemeData.Listeners[index] == callback then
					table.remove(ThemeData.Listeners, index)
					break
				end
			end
		end
	end

	Theme.Bind = function(instance, role)
		ThemeData.Load()

		ThemeData.Binds[#ThemeData.Binds + 1] = {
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
		ThemeData.Load()

		ThemeData.Binds[#ThemeData.Binds + 1] = {
			Instance = instance,
			Role = "SectionStroke",
			Stroke = true,
		}

		instance.Color = Theme.GetPalette().SectionStroke
	end

	Theme.Note = function(instance, tween)
		ThemeData.Notes[#ThemeData.Notes + 1] = {
			Instance = instance,
			Tween = tween,
		}
	end

	ThemeData.ApplyBinds = function()
		local Palette = Theme.GetPalette()

		for index = 1, #ThemeData.Binds do
			local Bind = ThemeData.Binds[index]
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

	ThemeData.Retint = function(root, oldColor, newColor)
		if not root or ThemeData.ColorsClose(oldColor, newColor) then
			return
		end

		local List = root:GetDescendants()

		for index = 1, #List do
			local Item = List[index]

			if Item:GetAttribute("ThemeFixed") then
				continue
			end

			if Item:IsA("GuiObject") and ThemeData.ColorsClose(Item.BackgroundColor3, oldColor) then
				Item.BackgroundColor3 = newColor
			end

			if (Item:IsA("ImageLabel") or Item:IsA("ImageButton")) and ThemeData.ColorsClose(Item.ImageColor3, oldColor) then
				Item.ImageColor3 = newColor
			end

			if Item:IsA("UIStroke") and ThemeData.ColorsClose(Item.Color, oldColor) then
				Item.Color = newColor
			end

			if (Item:IsA("TextLabel") or Item:IsA("TextButton") or Item:IsA("TextBox")) and ThemeData.ColorsClose(Item.TextColor3, oldColor) then
				Item.TextColor3 = newColor
			end
		end
	end

	ThemeData.InkWas = setmetatable({}, { __mode = "k" })

	ThemeData.SwapInk = function(root, ink)
		if not root or ThemeData.LastInk == ink then
			return
		end

		local Last = ThemeData.LastInk
		ThemeData.LastInk = ink

		local Swap = function(item, property)
			local Color = item[property]

			if ink and math.min(Color.R, Color.G, Color.B) > 0.88 then
				ThemeData.InkWas[item] = ThemeData.InkWas[item] or {}
				ThemeData.InkWas[item][property] = Color
				item[property] = ink
			elseif Last and ThemeData.ColorsClose(Color, Last) then
				local Was = ThemeData.InkWas[item]
				item[property] = Was and Was[property] or Color3.new(1, 1, 1)
			end
		end

		for _, item in root:GetDescendants() do
			if item:GetAttribute("ThemeFixed") or item:FindFirstChildOfClass("UIGradient") then
				continue
			end

			if item:IsA("UIStroke") then
				Swap(item, "Color")
			elseif item:IsA("GuiObject") then
				Swap(item, "BackgroundColor3")

				if item:IsA("ImageLabel") or item:IsA("ImageButton") then
					Swap(item, "ImageColor3")
				elseif item:IsA("TextLabel") or item:IsA("TextButton") or item:IsA("TextBox") then
					Swap(item, "TextColor3")
				elseif item:IsA("ScrollingFrame") then
					Swap(item, "ScrollBarImageColor3")
				end
			end
		end
	end

	ThemeData.SyncTweens = function(newColor)
		for index = 1, #ThemeData.Notes do
			local Note = ThemeData.Notes[index]
			local Instance = Note.Instance

			if Instance and Instance.Parent and ThemeData.ColorsClose(Instance.BackgroundColor3, newColor) and Note.Tween then
				Note.Tween.SetProperty({
					BackgroundColor3 = newColor,
				})
			end
		end
	end

	Theme.Apply = function(root)
		ThemeData.Load()

		local NextAccent = Theme.GetAccent()

		ThemeData.ApplyBinds()
		ThemeData.SwapInk(root, Theme.GetPalette().Ink)
		ThemeData.Retint(root, ThemeData.PreviousAccent, NextAccent)
		ThemeData.SyncTweens(NextAccent)
		ThemeData.PreviousAccent = NextAccent

		-- a copy, so a listener that unsubscribes mid-loop doesn't skip the next one; each runs in
		-- its own pcall, so one failing control can't leave every later control on the old colors
		local Snapshot = table.clone(ThemeData.Listeners)

		for index = 1, #Snapshot do
			local Ok, Error = pcall(Snapshot[index])

			if not Ok then
				warn("[NativeUI] theme listener failed:", Error)
			end
		end
	end

	Theme.SetTheme = function(name, root)
		ThemeData.Load()

		if not ThemeData.Themes[name] then
			return
		end

		ThemeData.Current.Theme = name
		ThemeData.PaletteCache = nil
		Save:Set("Theme", name)
		Theme.Apply(root)
	end

	Theme.SetPrimary = function(name, root)
		ThemeData.Load()

		if name ~= "Slate" and not ThemeData.PrimaryHues[name] then
			return
		end

		ThemeData.Current.Primary = name
		ThemeData.PaletteCache = nil
		Save:Set("Primary", name)
		Theme.Apply(root)
	end

	do
		local Width = 773
		local Height = 483
		local Edge = 8
		local Root = nil
		local Hooked = false
		local CameraConn = nil
		local FitWindow = nil
		local GuiService = game:GetService("GuiService")

		Theme.DesignWidth = Width
		Theme.DesignHeight = Height
		Theme.WindowMinWidth = 640
		Theme.WindowMinHeight = 420

		-- The window's size in design pixels (before the menu scale). Default 773 x 483.
		local WindowW = function()
			return ThemeData.Current.WindowW or Width
		end

		local WindowH = function()
			return ThemeData.Current.WindowH or Height
		end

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
				return ThemeData.Current.Scale
			end

			local Fit = ThemeData.Current.FullMax
				and math.max(1, math.min(Viewport.X / Theme.WindowMinWidth, Viewport.Y / Theme.WindowMinHeight))
				or math.min(Viewport.X / WindowW(), Viewport.Y / WindowH())

			return math.min(ThemeData.Current.Scale, Fit)
		end

		-- The window may hang off the left, right and bottom, but 36 pixels of it stay on screen to
		-- drag it back by. The top edge stays on: the drag bar is up there.
		local KeepOnScreen = function(window, pixelW, pixelH)
			local Keep = 36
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
			local NextLeft = math.clamp(Left, Keep - pixelW, Bounds.X - Keep)
			local NextTop = math.clamp(Top, 0, Bounds.Y - Keep)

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

			CameraConn = Runtime.TrackInterfaceConnection(camera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
				Apply()
			end))
		end

		local HookViewport = function()
			if Hooked then
				return
			end

			Hooked = true
			HookCamera(workspace.CurrentCamera)
			Runtime.TrackInterfaceConnection(workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
				HookCamera(workspace.CurrentCamera)
				Apply()
			end))
		end

		local WasFull = false
		local CompactAnchor = Vector2.new(0.5, 0.5)
		local CompactPosition = UDim2.fromScale(0.5, 0.5)

		Apply = function()
			local Scale = Applied()
			local Full = ThemeData.Current.FullMax

			for index = 1, #ThemeData.ScaleTargets do
				local Target = ThemeData.ScaleTargets[index]

				if Target.Parent then
					Target.Scale = Scale
				end
			end

			if not FitWindow or not FitWindow.Parent then
				return
			end

			local Limit = FitWindow:FindFirstChildOfClass("UISizeConstraint")
			local Host = FitWindow:FindFirstChild("DesignHost")

			if Full then
				if Host then
					Host.Size = UDim2.fromScale(1 / Scale, 1 / Scale)
				end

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

			local PixelW = math.max(1, math.floor(WindowW() * Scale + 0.5))
			local PixelH = math.max(1, math.floor(WindowH() * Scale + 0.5))

			if Host then
				Host.Size = UDim2.fromOffset(WindowW(), WindowH())
			end

			FitWindow.Size = UDim2.fromOffset(PixelW, PixelH)
			KeepOnScreen(FitWindow, PixelW, PixelH)
		end

		Theme.ApplyScale = Apply
		Theme.AppliedScale = Applied

		Theme.GetWindowSize = function()
			ThemeData.Load()

			return WindowW(), WindowH()
		end

		-- Resize every window to width x height design pixels, kept between the minimum and
		-- what fits on screen. save = false skips writing it (used while dragging).
		Theme.SetWindowSize = function(width, height, save)
			ThemeData.Load()

			local Viewport = AvailableSize()
			local Scale = math.max(ThemeData.Current.Scale, 0.01)
			local MaxW = Viewport and math.max(Theme.WindowMinWidth, math.floor(Viewport.X / Scale)) or 2048
			local MaxH = Viewport and math.max(Theme.WindowMinHeight, math.floor(Viewport.Y / Scale)) or 2048

			ThemeData.Current.WindowW = math.clamp(math.floor(tonumber(width) or Width), Theme.WindowMinWidth, MaxW)
			ThemeData.Current.WindowH = math.clamp(math.floor(tonumber(height) or Height), Theme.WindowMinHeight, MaxH)

			if save ~= false then
				Save:Set("WindowW", ThemeData.Current.WindowW)
				Save:Set("WindowH", ThemeData.Current.WindowH)
			end

			Apply()

			return ThemeData.Current.WindowW, ThemeData.Current.WindowH
		end

		Theme.ResetWindowSize = function()
			ThemeData.Load()
			ThemeData.Current.WindowW = nil
			ThemeData.Current.WindowH = nil
			Save:Set("WindowW", nil)
			Save:Set("WindowH", nil)
			Apply()
		end
		Theme.HookViewport = HookViewport

		Theme.BindFitWindow = function(window)
			FitWindow = window
			Apply()
		end

		-- Cursor guard: Roblox shows its hover ("select") arrow over any Active GuiObject, so walking
		-- around with the menu open keeps flipping the cursor. On mouse devices the library keeps
		-- Active = false on everything in its guis. Inactive buttons still fire MouseButton1Click and
		-- InputBegan and still stop clicks from reaching the world (tools, ClickDetectors); frames that
		-- were Active only to block the world get an invisible, inactive "InputSink" button behind their
		-- children instead. Text boxes keep their text cursor. CreateWindow{ HoverCursor = true } skips this.
		Theme.GuardCursor = function(screenGui)
			if not UserInputService.MouseEnabled then
				return
			end

			local AddSink = function(host)
				if not host.Parent or host:FindFirstChild("InputSink") or host:IsA("ScrollingFrame") or host:FindFirstChildWhichIsA("UIGridStyleLayout") then
					return
				end

				local Sink = Instance.new("TextButton")
				Sink.Name = "InputSink"
				Sink.Active = false
				Sink.Selectable = false
				Sink.AutoButtonColor = false
				Sink.BackgroundTransparency = 1
				Sink.BorderSizePixel = 0
				Sink.Text = ""
				Sink.Size = UDim2.fromScale(1, 1)
				Sink.ZIndex = -1000
				Sink.Parent = host
			end

			local Settle = function(item)
				if not item.Active then
					return
				end

				item.Active = false

				if not item:IsA("GuiButton") then
					-- after the build finishes, so list layouts are in place before a sink goes in
					task.defer(AddSink, item)
				end
			end

			-- Objects already listened to. Dropdown rows that option culling parks come back through
			-- DescendantAdded; they used to get one more listener every time.
			local Watched = setmetatable({}, { __mode = "k" })

			local Watch = function(item)
				if item:IsA("UIGridStyleLayout") then
					-- a sink must never become a list item
					local Sink = item.Parent and item.Parent:FindFirstChild("InputSink")

					if Sink and Sink:IsA("TextButton") then
						Sink:Destroy()
					end

					return
				end

				if not item:IsA("GuiObject") or item:IsA("TextBox") then
					return
				end

				Settle(item)

				if Watched[item] then
					return
				end

				Watched[item] = true

				item:GetPropertyChangedSignal("Active"):Connect(function()
					Settle(item)
				end)
			end

			for _, item in screenGui:GetDescendants() do
				Watch(item)
			end

			screenGui.DescendantAdded:Connect(Watch)
		end

		-- Cursor lease: while a window is open and the mouse is unlocked (MouseBehavior Default), the mouse
		-- icon is shown, because some games hide the cursor even when it is unlocked. The lease never
		-- changes MouseBehavior: a locked mouse stays locked. Minimizing the window ends its lease.
		-- Each open window holds a lease; the game's icon setting comes back when the last lease ends.
		Theme.CursorLease = { Owners = {}, Count = 0, Saved = nil, Conn = nil }

		Theme.TakeCursorLease = function(owner)
			local Lease = Theme.CursorLease

			if Lease.Owners[owner] or not UserInputService.MouseEnabled then
				return
			end

			Lease.Owners[owner] = true
			Lease.Count += 1

			if Lease.Count == 1 then
				Lease.Saved = UserInputService.MouseIconEnabled
				-- follows the lock while open: unlocking shows the icon, locking leaves it alone
				Lease.Conn = UserInputService:GetPropertyChangedSignal("MouseBehavior"):Connect(Theme.ApplyCursorLease)
			end

			Theme.ApplyCursorLease()
		end

		Theme.ApplyCursorLease = function()
			local Lease = Theme.CursorLease

			if Lease.Count > 0 and UserInputService.MouseBehavior == Enum.MouseBehavior.Default then
				UserInputService.MouseIconEnabled = true
			end
		end

		Theme.ReturnCursorLease = function(owner)
			local Lease = Theme.CursorLease

			if not Lease.Owners[owner] then
				return
			end

			Lease.Owners[owner] = nil
			Lease.Count -= 1

			if Lease.Count == 0 and Lease.Saved ~= nil then
				if Lease.Conn then
					Lease.Conn:Disconnect()
					Lease.Conn = nil
				end

				UserInputService.MouseIconEnabled = Lease.Saved
				Lease.Saved = nil
			end
		end

		Theme.UseFitRoot = function(screenGui)
			Root = screenGui
			HookViewport()

			if screenGui then
				Runtime.TrackInterfaceConnection(screenGui:GetPropertyChangedSignal("AbsoluteSize"):Connect(Apply))
			end

			Apply()
			task.defer(Apply)
			task.delay(0.25, Apply)
		end
	end

	Theme.GetScale = function()
		ThemeData.Load()

		return ThemeData.Current.Scale
	end

	-- save = false skips writing settings.json (used while the Size slider is dragged)
	Theme.SetScale = function(scale, save)
		ThemeData.Load()

		local Percent = math.clamp(math.floor(scale * 100 + 0.5), ThemeData.ScaleMin * 100, ThemeData.ScaleMax * 100)

		ThemeData.Current.Scale = Percent / 100

		if save ~= false then
			Save:Set("Scale", Percent)
		end
		Theme.ApplyScale()

		for index = 1, #ThemeData.ScaleListeners do
			ThemeData.ScaleListeners[index]()
		end
	end

	Theme.ListenScale = function(callback)
		ThemeData.ScaleListeners[#ThemeData.ScaleListeners + 1] = callback

		return function()
			for index = 1, #ThemeData.ScaleListeners do
				if ThemeData.ScaleListeners[index] == callback then
					table.remove(ThemeData.ScaleListeners, index)
					break
				end
			end
		end
	end

	Theme.AttachScale = function(gui)
		ThemeData.Load()

		local Scale = Instance.new("UIScale")
		Scale.Name = "InterfaceScale"
		Scale.Scale = Theme.AppliedScale()
		Scale.Parent = gui
		ThemeData.ScaleTargets[#ThemeData.ScaleTargets + 1] = Scale
		Theme.HookViewport()
	end

	Theme.GetNoticeCorner = function()
		ThemeData.Load()

		return ThemeData.Current.NoticeCorner or "TopRight"
	end

	Theme.PlaceNoticeHost = function(host)
		local Name = ThemeData.Current.NoticeCorner or "TopRight"
		local Spec = Theme.NoticeCorners[Name] or Theme.NoticeCorners.TopRight

		host.AnchorPoint = Spec.Anchor
		host.Position = Spec.Position

		-- Make room for the watermark when it sits in the same corner. Top right needs none:
		-- the watermark is in Roblox's top bar row there, above the notices.
		if ThemeData.Current.Watermark ~= false and Name ~= "TopRight" and ThemeData.Current.WatermarkCorner == Name then
			local Shift = (Theme.WatermarkHeight or 40) + 10

			host.Position = Spec.Position + UDim2.fromOffset(0, Spec.Bottom and -Shift or Shift)
		end
	end

	Theme.SetNoticeCorner = function(name, root)
		ThemeData.Load()

		if not Theme.NoticeCorners[name] then
			return
		end

		ThemeData.Current.NoticeCorner = name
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

	-- Settings > Transparency: percent 0-100 (0 a solid window, 50 the normal glass, 100 very
	-- clear). save = false is a live preview for a slider drag: only the window glass and bound
	-- panels repaint and nothing is written; the next call that saves repaints everything.
	Theme.GetTransparency = function()
		ThemeData.Load()

		return ThemeData.Current.Transparency
	end

	-- callback() runs on every Transparency change, previews included. Returns a stop function.
	Theme.ListenTransparency = function(callback)
		local List = ThemeData.TransparencyListeners

		List[#List + 1] = callback

		return function()
			for index = 1, #List do
				if List[index] == callback then
					table.remove(List, index)
					break
				end
			end
		end
	end

	Theme.SetTransparency = function(percent, save, root)
		ThemeData.Load()

		if type(percent) ~= "number" or percent ~= percent then
			return
		end

		local Next = math.clamp(math.floor(percent + 0.5), 0, 100)
		local Changed = Next ~= ThemeData.Current.Transparency

		ThemeData.Current.Transparency = Next
		ThemeData.Current.Opacity = ThemeData.NearestOpacity(Next)

		if save == false then
			if Changed then
				ThemeData.ApplyBinds()

				local Snapshot = table.clone(ThemeData.TransparencyListeners)

				for index = 1, #Snapshot do
					local Ok, Error = pcall(Snapshot[index])

					if not Ok then
						warn("[NativeUI] transparency listener failed:", Error)
					end
				end
			end

			return
		end

		Save:Set("Transparency", Next)
		Theme.Apply(root)
	end

	-- Older names, now points on the Transparency slider: Solid 21%, Soft 33%, Glass 50%.
	Theme.SetOpacity = function(name, root)
		ThemeData.Load()

		if ThemeData.OpacityPercent[name] == nil then
			return
		end

		Theme.SetTransparency(ThemeData.OpacityPercent[name], true, root)
	end

	Theme.SetAccent = function(name, root)
		ThemeData.Load()

		if name ~= "Match" and not ThemeData.Accents[name] then
			return
		end

		ThemeData.Current.Accent = name
		ThemeData.Current.Custom = nil
		Save:Set("Accent", name)
		Theme.Apply(root)
	end

	Theme.SetCustomAccent = function(color, root)
		ThemeData.Load()

		local Packed = Persist.ColorRgb.PackRgb(color)

		ThemeData.Current.Accent = "Custom"
		ThemeData.Current.Custom = Persist.ColorRgb.UnpackRgb(Packed, ThemeData.Accents.Rose)
		Save:Set("Accent", "Custom")
		Save:Set("AccentR", Packed.R)
		Save:Set("AccentG", Packed.G)
		Save:Set("AccentB", Packed.B)
		Theme.Apply(root)
	end

	local Library = {}

	Theme.Mount = function(page, screenGui, window)
		ThemeData.Load()

		local Refresh
		local VisibleChanged = nil
		local HoverKey = nil
		local HexInvalid = false
		local HiddenContent = {}
		local Open = false
		local RestoreOnClose = true
		local FadeToken = 0
		local ActiveTween = nil

		-- Settings page parts and helpers (kept in a table: Luau allows 200 locals per function).
		local Parts = {}
		Parts.Panel = Instance.new("Frame")
		Parts.Panel.Name = "Settings"
		Parts.Panel.Visible = false
		Parts.Panel.Active = true
		Parts.Panel.BorderSizePixel = 0
		Parts.Panel.BackgroundTransparency = 0
		Parts.Panel.Size = UDim2.fromScale(1, 1)
		Parts.Panel.ZIndex = 20
		Parts.Panel.Parent = page

		Parts.Content = Instance.new("CanvasGroup")
		Parts.Content.Name = "Content"
		Parts.Content.BackgroundTransparency = 1
		Parts.Content.BorderSizePixel = 0
		Parts.Content.Size = UDim2.fromScale(1, 1)
		Parts.Content.GroupTransparency = 1
		Parts.Content.ZIndex = 21
		Parts.Content.Parent = Parts.Panel

		Parts.Header = Instance.new("Frame")
		Parts.Header.BackgroundTransparency = 1
		Parts.Header.BorderSizePixel = 0
		Parts.Header.Position = UDim2.fromOffset(20, 18)
		Parts.Header.Size = UDim2.new(1, -40, 0, 46)
		Parts.Header.ZIndex = 9
		Parts.Header.Parent = Parts.Content

		Parts.HeaderText = Instance.new("TextLabel")
		Parts.HeaderText.BackgroundTransparency = 1
		Parts.HeaderText.FontFace = TitleFace
		Parts.HeaderText.Text = "Settings"
		Parts.HeaderText.TextSize = 22
		Parts.HeaderText.TextXAlignment = Enum.TextXAlignment.Left
		Parts.HeaderText.Size = UDim2.new(1, -92, 0, 24)
		Parts.HeaderText.ZIndex = 9
		Parts.HeaderText.Parent = Parts.Header

		Parts.HeaderHint = Instance.new("TextLabel")
		Parts.HeaderHint.BackgroundTransparency = 1
		Parts.HeaderHint.FontFace = BodyFace
		Parts.HeaderHint.Text = "Make the menu feel like yours"
		Parts.HeaderHint.TextSize = 16
		Parts.HeaderHint.TextXAlignment = Enum.TextXAlignment.Left
		Parts.HeaderHint.Position = UDim2.fromOffset(0, 24)
		Parts.HeaderHint.Size = UDim2.new(1, -92, 0, 18)
		Parts.HeaderHint.ZIndex = 9
		Parts.HeaderHint.Parent = Parts.Header

		Parts.Close = Instance.new("TextButton")
		Parts.Close.Text = "Close"
		Parts.Close.FontFace = BodyFace
		Parts.Close.TextSize = 16
		Parts.Close.AutoButtonColor = false
		Parts.Close.AnchorPoint = Vector2.new(1, 0.5)
		Parts.Close.Position = UDim2.new(1, 0, 0.5, 0)
		Parts.Close.Size = UDim2.fromOffset(76, 32)
		Parts.Close.ZIndex = 9
		Parts.Close.Parent = Parts.Header

		Parts.CloseCorner = Instance.new("UICorner")
		Parts.CloseCorner.CornerRadius = UDim.new(0, 8)
		Parts.CloseCorner.Parent = Parts.Close

		Parts.CloseStroke = Instance.new("UIStroke")
		Parts.CloseStroke.Thickness = 1
		Parts.CloseStroke.Parent = Parts.Close

		Parts.Scroll = Instance.new("ScrollingFrame")
		Parts.Scroll.Active = true
		Parts.Scroll.BackgroundTransparency = 1
		Parts.Scroll.BorderSizePixel = 0
		Parts.Scroll.Position = UDim2.fromOffset(20, 78)
		Parts.Scroll.Size = UDim2.new(1, -40, 1, -98)
		Parts.Scroll.CanvasSize = UDim2.new()
		Parts.Scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
		Parts.Scroll.ScrollBarThickness = 4
		Parts.Scroll.ScrollingDirection = Enum.ScrollingDirection.Y
		Parts.Scroll.ElasticBehavior = Enum.ElasticBehavior.Never
		Parts.Scroll.ZIndex = 9
		Parts.Scroll.Parent = Parts.Content

		Parts.ScrollList = Instance.new("UIListLayout")
		Parts.ScrollList.FillDirection = Enum.FillDirection.Vertical
		Parts.ScrollList.SortOrder = Enum.SortOrder.LayoutOrder
		Parts.ScrollList.Padding = UDim.new(0, 12)
		Parts.ScrollList.Parent = Parts.Scroll

		Parts.ScrollPad = Instance.new("UIPadding")
		Parts.ScrollPad.PaddingLeft = UDim.new(0, 1)
		Parts.ScrollPad.PaddingTop = UDim.new(0, 1)
		Parts.ScrollPad.PaddingBottom = UDim.new(0, 8)
		Parts.ScrollPad.PaddingRight = UDim.new(0, 8)
		Parts.ScrollPad.Parent = Parts.Scroll

		-- In window mode the window's own top bar already shows "Settings" and the close buttons,
		-- so the panel starts under it and drops its own header. Full mode keeps the header.
		Parts.LayoutPanel = function()
			local Skin = window and window.Skin
			local Windowed = Skin ~= nil and Skin.TopBar ~= nil and not Theme.IsFullMax()

			Parts.Arrange()

			local PillRoom = Parts.ColumnCount == 1 and 40 or 0

			if Windowed then
				local Top = Skin.TopHeight or 50

				Parts.Panel.Position = UDim2.fromOffset(0, Top)
				Parts.Panel.Size = UDim2.new(1, 0, 1, -Top)
				Parts.Header.Visible = false
				Parts.Pills.Position = UDim2.fromOffset(24, 5)
				Parts.Scroll.Position = UDim2.fromOffset(23, 5 + PillRoom)
				Parts.Scroll.Size = UDim2.new(1, -38, 1, -19 - PillRoom)
			else
				Parts.Panel.Position = UDim2.fromOffset(0, 0)
				Parts.Panel.Size = UDim2.fromScale(1, 1)
				Parts.Header.Visible = true
				Parts.Pills.Position = UDim2.fromOffset(21, 76)
				Parts.Scroll.Position = UDim2.fromOffset(20, 78 + PillRoom)
				Parts.Scroll.Size = UDim2.new(1, -40, 1, -98 - PillRoom)
			end
		end

		Parts.RowFace = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal)
		Parts.Pages = {}
		Parts.PageName = "Look"
		Parts.Painters = {}
		Parts.HitTargets = {}
		Parts.LastOrder = 0

		Parts.NextOrder = function()
			Parts.LastOrder += 1

			return Parts.LastOrder
		end

		Parts.OnPaint = function(callback)
			Parts.Painters[#Parts.Painters + 1] = callback
		end

		Parts.RegisterHit = function(gui, key, page, clip)
			Parts.HitTargets[#Parts.HitTargets + 1] = {
				Gui = gui,
				Key = key,
				Page = page,
				Clip = clip or Parts.Scroll,
			}
		end

		Parts.Pills = Helpers.New("Frame", {
			Name = "Pills",
			BackgroundTransparency = 1,
			Size = UDim2.new(1, -40, 0, 30),
			ZIndex = 9,
		}, Parts.Content)

		Helpers.New("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 7),
		}, Parts.Pills)

		Parts.Board = Helpers.New("Frame", {
			Name = "Board",
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 0, 0),
			ZIndex = 9,
		}, Parts.Scroll)
		Helpers.New("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 16),
		}, Parts.Board)

		Parts.Columns = {}

		for index = 1, 3 do
			Parts.Columns[index] = Helpers.New("Frame", {
				Name = "Column",
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundTransparency = 1,
				LayoutOrder = index,
				ZIndex = 9,
			}, Parts.Board)
			Helpers.New("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 18) }, Parts.Columns[index])
		end

		Parts.ColumnCount = 1

		Parts.Spread = {
			{ Look = 1, Window = 1, ["On screen"] = 1, Saving = 1 },
			{ Look = 1, Window = 1, ["On screen"] = 2, Saving = 2 },
			{ Look = 1, ["On screen"] = 2, Window = 3, Saving = 3 },
		}

		Parts.Arrange = function()
			local Width = Parts.Content.AbsoluteSize.X / Helpers.LayoutScale(Parts.Content) - 40

			if Width <= 0 then
				return
			end

			local Count = Width >= 1160 and 3 or (Width >= 780 and 2 or 1)
			local ColumnWidth = (Width - 16 * (Count - 1)) / Count

			Parts.ColumnCount = Count
			Parts.Pills.Visible = Count == 1

			for index, Column in Parts.Columns do
				Column.Visible = index <= Count
				Column.Size = UDim2.new(1 / Count, -16 * (Count - 1) / Count, 0, 0)
			end

			for name, Page in Parts.Pages do
				Page.Frame.Parent = Parts.Columns[Parts.Spread[Count][name]]
				Page.Frame.Visible = Count > 1 or name == Parts.PageName
				Page.Heading.Visible = Count > 1
			end

			if Parts.StageBlock then
				Parts.StageBlock.Size = UDim2.new(1, 0, 0, math.floor(math.clamp(ColumnWidth * 0.55, 200, 320)) + 28)
			end
		end

		Parts.ShowPage = function(name)
			Parts.PageName = name
			Parts.Scroll.CanvasPosition = Vector2.zero
			Refresh()
		end

		Parts.Page = function(name)
			local Key = "page:" .. name

			local Pill = Helpers.New("TextButton", {
				Name = name,
				AutoButtonColor = false,
				AutomaticSize = Enum.AutomaticSize.X,
				BorderSizePixel = 0,
				FontFace = BodyFace,
				LayoutOrder = Parts.NextOrder(),
				Size = UDim2.fromOffset(0, 30),
				Text = name,
				TextSize = 17,
				ZIndex = 10,
			}, Parts.Pills)
			Helpers.Corner(Pill, UDim.new(1, 0))
			Helpers.New("UIPadding", { PaddingLeft = UDim.new(0, 15), PaddingRight = UDim.new(0, 15) }, Pill)

			local Stroke = Helpers.Stroke(Pill, 1)

			local Page = Helpers.New("Frame", {
				Name = name,
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundTransparency = 1,
				Size = UDim2.new(1, 0, 0, 0),
				LayoutOrder = Parts.NextOrder(),
				ZIndex = 9,
			}, Parts.Columns[1])
			Helpers.New("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 12) }, Page)

			local Heading = Helpers.Line(Page, "Heading", TitleFace, 20, 24)
			Heading.LayoutOrder = Parts.NextOrder()
			Heading.Text = name
			Heading.ZIndex = 10

			Parts.Pages[name] = {
				Frame = Page,
				Heading = Heading,
			}
			Parts.RegisterHit(Pill, Key)

			Pill.MouseButton1Click:Connect(function()
				Parts.ShowPage(name)
			end)

			Parts.OnPaint(function(palette, accent)
				Heading.TextColor3 = palette.Text
				Parts.PaintGlass(Pill, Stroke, name == Parts.PageName, HoverKey == Key, accent)
			end)

			return Page
		end

		Parts.PaintGlass = function(button, stroke, selected, hovered, accent)
			button.BackgroundColor3 = selected and accent or Theme.Ink(Color3.new(1, 1, 1))
			button.BackgroundTransparency = selected and (hovered and 0.74 or 0.8) or (hovered and 0.92 or 0.955)
			button.TextColor3 = selected and Theme.Ink(Color3.new(1, 1, 1)) or Theme.Ink(Color3.fromRGB(255, 240, 240))
			button.TextTransparency = (selected or hovered) and 0 or 0.38
			stroke.Color = accent
			stroke.Transparency = selected and 0.52 or 1
		end

		Parts.Card = function(page)
			local Frame = Helpers.New("Frame", {
				Name = "Card",
				AutomaticSize = Enum.AutomaticSize.Y,
				BorderSizePixel = 0,
				LayoutOrder = Parts.NextOrder(),
				Size = UDim2.new(1, 0, 0, 0),
				ZIndex = 9,
			}, page)
			Helpers.Corner(Frame, UDim.new(0, 16))
			Helpers.New("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }, Frame)

			local Stroke = Helpers.Stroke(Frame)

			Parts.OnPaint(function(palette)
				local Glass = Theme.IsGlass()

				Frame.BackgroundColor3 = palette.Section
				Frame.BackgroundTransparency = Theme.Transparency(palette.SectionTransparency)
				Stroke.Color = Glass and Theme.Ink(Color3.new(1, 1, 1)) or palette.SectionStroke
				Stroke.Transparency = Glass and 0.92 or 0
			end)

			return Frame
		end

		Parts.Block = function(card, height, top)
			local Holder = Helpers.New("Frame", {
				Name = "Block",
				BackgroundTransparency = 1,
				LayoutOrder = Parts.NextOrder(),
				Size = UDim2.new(1, 0, 0, height + 14 + (top or 0)),
				ZIndex = 10,
			}, card)
			Helpers.New("UIPadding", {
				PaddingLeft = UDim.new(0, 16),
				PaddingRight = UDim.new(0, 16),
				PaddingTop = UDim.new(0, top or 0),
				PaddingBottom = UDim.new(0, 14),
			}, Holder)

			return Holder
		end

		Parts.Hairline = function(card)
			local Holder = Helpers.New("Frame", {
				Name = "Hairline",
				BackgroundTransparency = 1,
				LayoutOrder = Parts.NextOrder(),
				Size = UDim2.new(1, 0, 0, 1),
				ZIndex = 10,
			}, card)
			Helpers.New("Frame", {
				BackgroundColor3 = Theme.Ink(Color3.new(1, 1, 1)),
				BackgroundTransparency = 0.94,
				BorderSizePixel = 0,
				Position = UDim2.fromOffset(16, 0),
				Size = UDim2.new(1, -32, 1, 0),
				ZIndex = 10,
			}, Holder)

			return Holder
		end

		Parts.Row = function(card, title, body, width, height)
			local Line = card:FindFirstChildWhichIsA("GuiObject") and Parts.Hairline(card)

			local Holder = Helpers.New("Frame", {
				Name = title,
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundTransparency = 1,
				LayoutOrder = Parts.NextOrder(),
				Size = UDim2.new(1, 0, 0, 0),
				ZIndex = 10,
			}, card)
			Helpers.New("UIPadding", {
				PaddingLeft = UDim.new(0, 16),
				PaddingRight = UDim.new(0, 16),
				PaddingTop = UDim.new(0, 5),
				PaddingBottom = UDim.new(0, 5),
			}, Holder)
			Helpers.New("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = UDim.new(0, 12),
			}, Holder)

			local Words = Helpers.New("Frame", {
				Name = "Words",
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundTransparency = 1,
				LayoutOrder = 1,
				Size = UDim2.new(1 - width.Scale, -width.Offset - 12, 0, 0),
				ZIndex = 10,
			}, Holder)
			Helpers.New("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }, Words)

			local Title = Helpers.Line(Words, "Title", Parts.RowFace, 18, 21)
			Title.LayoutOrder = 1
			Title.Text = title
			Title.ZIndex = 10

			local Body = Helpers.Line(Words, "Body", BodyFace, 15, 0)
			Body.AutomaticSize = Enum.AutomaticSize.Y
			Body.LayoutOrder = 2
			Body.Text = body
			Body.TextTruncate = Enum.TextTruncate.None
			Body.TextWrapped = true
			Body.ZIndex = 10
			Body.TextTransparency = 0.12

			local Control = Helpers.New("Frame", {
				Name = "Control",
				BackgroundTransparency = 1,
				LayoutOrder = 2,
				Size = UDim2.new(width.Scale, width.Offset, 0, height or 40),
				ZIndex = 10,
			}, Holder)

			Parts.OnPaint(function(palette)
				Title.TextColor3 = palette.Text
				Body.TextColor3 = palette.Text
				Body.Visible = Body.Text ~= ""
			end)

			local SetVisible = function(visible)
				Holder.Visible = visible

				if Line then
					Line.Visible = visible
				end
			end

			return Control, Body, SetVisible
		end

		Parts.Field = function(parent, placeholder)
			local Box = Helpers.New("TextBox", {
				BackgroundColor3 = Theme.Ink(Color3.new(1, 1, 1)),
				BackgroundTransparency = 0.93,
				BorderSizePixel = 0,
				ClearTextOnFocus = false,
				ClipsDescendants = true,
				FontFace = BodyFace,
				PlaceholderText = placeholder,
				Text = "",
				TextSize = 16,
				ZIndex = 10,
			}, parent)
			Helpers.Corner(Box)

			local Stroke = Helpers.Stroke(Box, 0.9)

			Parts.OnPaint(function(palette)
				Box.TextColor3 = palette.Text
				Box.PlaceholderColor3 = palette.Muted
			end)

			return Box, Stroke
		end

		Parts.Button = function(control, key, page)
			local Button = Helpers.New("TextButton", {
				AnchorPoint = Vector2.new(0, 0.5),
				AutoButtonColor = false,
				BorderSizePixel = 0,
				FontFace = Parts.RowFace,
				Position = UDim2.fromScale(0, 0.5),
				Size = UDim2.new(1, 0, 0, 32),
				TextSize = 16,
				ZIndex = 10,
			}, control)
			Helpers.Corner(Button)
			Parts.RegisterHit(Button, key, page)

			Parts.OnPaint(function(palette)
				Button.TextColor3 = palette.Text
				Button.BackgroundColor3 = Theme.Ink(Color3.new(1, 1, 1))
				Button.BackgroundTransparency = HoverKey == key and 0.86 or 0.9
			end)

			return Button
		end

		Parts.InvalidColor = Color3.fromRGB(239, 68, 68)

		Parts.PaintField = function(stroke, invalid)
			stroke.Color = invalid and Parts.InvalidColor or Theme.Ink(Color3.new(1, 1, 1))
			stroke.Transparency = invalid and 0.2 or 0.9
		end

		Parts.Check = function(control, key, page, isOn, callback)
			local Hit = Helpers.New("TextButton", {
				AutoButtonColor = false,
				BackgroundColor3 = Theme.Ink(Color3.new(1, 1, 1)),
				-- Linh: don't make this 1, taps stop working on phones
				BackgroundTransparency = 0.999,
				BorderSizePixel = 0,
				Size = UDim2.fromScale(1, 1),
				Text = "",
				ZIndex = 10,
			}, control)

			local Glow = Helpers.New("ImageLabel", {
				Active = false,
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				Image = Helpers.GlowImage,
				Position = UDim2.new(1, -11, 0.5, 0),
				Size = UDim2.fromOffset(54, 54),
				ZIndex = 10,
			}, Hit)

			local PaintBox = Helpers.CheckBox(Hit, UDim2.fromScale(1, 0.5), 11)

			Parts.RegisterHit(Hit, key, page)

			Hit.MouseButton1Click:Connect(function()
				callback(not isOn())
				Refresh()
			end)

			Parts.OnPaint(function(_, accent)
				local On = isOn()

				PaintBox(On, HoverKey == key, accent)
				Glow.ImageColor3 = accent
				Glow.ImageTransparency = On and Theme.GetPalette().Halo and 0.64 or 1
			end)
		end

		Parts.Segments = function(control, names, key, page, isChosen, callback)
			local Strip = Helpers.New("Frame", {
				AnchorPoint = Vector2.new(0, 0.5),
				BackgroundColor3 = Color3.new(0, 0, 0),
				BackgroundTransparency = 0.8,
				BorderSizePixel = 0,
				Position = UDim2.fromScale(0, 0.5),
				Size = UDim2.new(1, 0, 0, 34),
				ZIndex = 10,
			}, control)
			Helpers.Corner(Strip, UDim.new(0, 11))
			Helpers.Stroke(Strip)

			Parts.OnPaint(function(palette)
				Strip.BackgroundTransparency = palette.Ink and 0.95 or 0.8
			end)

			for index = 1, #names do
				local Name = names[index]
				local Key = key .. ":" .. Name

				local Button = Helpers.New("TextButton", {
					Name = Name,
					AutoButtonColor = false,
					BorderSizePixel = 0,
					FontFace = BodyFace,
					Position = UDim2.new((index - 1) / #names, 3, 0, 3),
					Size = UDim2.new(1 / #names, -6, 1, -6),
					Text = Name,
					TextSize = 17,
					ZIndex = 11,
				}, Strip)
				Helpers.Corner(Button, UDim.new(0, 8))

				local Stroke = Helpers.Stroke(Button, 1)

				Parts.RegisterHit(Button, Key, page)

				Button.MouseButton1Click:Connect(function()
					callback(Name)
				end)

				Parts.OnPaint(function(_, accent)
					Parts.PaintGlass(Button, Stroke, isChosen(Name), HoverKey == Key, accent)
				end)
			end
		end

		Parts.Swatches = function(control, body, names, colors, key, page, chosen, callback)
			Helpers.New("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				HorizontalAlignment = Enum.HorizontalAlignment.Right,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				SortOrder = Enum.SortOrder.LayoutOrder,
			}, control)

			local Rings = {}

			for index = 1, #names do
				local Name = names[index]
				local Color = colors[Name] or Color3.fromRGB(148, 156, 168)

				local Button = Helpers.New("TextButton", {
					Name = Name,
					AutoButtonColor = false,
					BackgroundColor3 = Theme.Ink(Color3.new(1, 1, 1)),
					BackgroundTransparency = 0.999,
					BorderSizePixel = 0,
					LayoutOrder = index,
					Size = UDim2.fromOffset(34, 34),
					Text = "",
					ZIndex = 10,
				}, control)
				Helpers.Corner(Button, UDim.new(1, 0))

				local Dot = Helpers.New("Frame", {
					Active = false,
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundColor3 = Color,
					BorderSizePixel = 0,
					Position = UDim2.fromScale(0.5, 0.5),
					Size = UDim2.fromOffset(20, 20),
					ZIndex = 11,
				}, Button)
				Dot:SetAttribute("ThemeFixed", true)
				Helpers.Corner(Dot, UDim.new(1, 0))

				if Name == "Match" then
					Parts.OnPaint(function(palette)
						Dot.BackgroundColor3 = palette.Accent
					end)
				end

				Rings[Name] = Helpers.Stroke(Button, 1)
				Rings[Name].Thickness = 2
				Parts.RegisterHit(Button, key .. ":" .. Name, page)

				Button.MouseButton1Click:Connect(function()
					callback(Name)
				end)
			end

			Parts.OnPaint(function()
				local Chosen = chosen()
				local Shown = Chosen

				for name, Ring in Rings do
					local Hovered = HoverKey == key .. ":" .. name

					Ring.Transparency = name == Chosen and 0.1 or (Hovered and 0.65 or 1)

					if Hovered then
						Shown = name
					end
				end

				body.Text = Shown == "Match" and "Matches your theme" or Shown
				body.Visible = true
			end)
		end

		Parts.MiniMenu = function(stage)
			local New = Helpers.New
			local Round = UDim.new(1, 0)

			local Menu = New("Frame", {
				Name = "Menu",
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.new(1, 1, 1),
				BorderSizePixel = 0,
				Position = UDim2.fromScale(0.5, 0.5),
				ZIndex = 11,
			}, stage)
			Menu:SetAttribute("ThemeFixed", true)
			Helpers.Corner(Menu, UDim.new(0, 12))
			Helpers.Stroke(Menu, 0.86)

			local Zoom = New("UIScale", {}, Menu)
			local Glass = New("UIGradient", { Rotation = 35 }, Menu)

			local Mark = New("Frame", {
				Name = "Mark",
				BackgroundColor3 = Color3.new(1, 1, 1),
				BorderSizePixel = 0,
				Position = UDim2.fromOffset(12, 11),
				Size = UDim2.fromOffset(20, 20),
				ZIndex = 12,
			}, Menu)
			Helpers.Corner(Mark, UDim.new(0, 6))

			local MarkGradient = New("UIGradient", { Rotation = 45 }, Mark)

			Helpers.PaintOnAccent(New("ImageLabel", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				Image = MenuIcons.Brand,
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromOffset(11, 11),
				ZIndex = 13,
			}, Mark), "ImageColor3")

			local Text = function(parent, face, size)
				local Label = Helpers.Line(parent, "Text", face, size, size + 6)
				Label.TextTruncate = Enum.TextTruncate.AtEnd
				Label.ZIndex = 13

				return Label
			end

			local Brand = Text(Menu, TitleFace, 13)
			Brand.Position = UDim2.fromOffset(38, 12)
			Brand.Size = UDim2.fromOffset(68, 19)
			Brand.Text = window and window.config and window.config.BrandText or "NATIVE"

			local Tabs = New("Frame", { BackgroundTransparency = 1, ZIndex = 12 }, Menu)
			local TabFlow = New("UIListLayout", { Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder }, Tabs)
			local TabLabels = {}

			for index = 1, 4 do
				TabLabels[index] = Text(Tabs, Parts.RowFace, 11)
				TabLabels[index].LayoutOrder = index
				TabLabels[index].Size = UDim2.fromOffset(92, 21)
				Helpers.Corner(TabLabels[index], UDim.new(0, 7))
				New("UIPadding", { PaddingLeft = UDim.new(0, 9), PaddingRight = UDim.new(0, 6) }, TabLabels[index])
			end

			local Title = Text(Menu, TitleFace, 15)
			Title.Position = UDim2.fromOffset(120, 11)
			Title.Size = UDim2.new(1, -132, 0, 21)

			local Cards = New("Frame", { BackgroundTransparency = 1, ZIndex = 12 }, Menu)
			local CardFlow = New("UIGridLayout", { CellPadding = UDim2.fromOffset(6, 6), SortOrder = Enum.SortOrder.LayoutOrder }, Cards)
			local Washes, Fills, Rows = {}, {}, {}

			local Bar = function(parent, x, width, height, list)
				local Frame = New("Frame", {
					AnchorPoint = Vector2.new(x, 0.5),
					BorderSizePixel = 0,
					Position = UDim2.new(x, x == 0 and 11 or -11, 0.5, 0),
					Size = UDim2.new(width.Scale, width.Offset, 0, height),
					ZIndex = 13,
				}, parent)
				Helpers.Corner(Frame, height > 8 and UDim.new(0, 4) or Round)
				table.insert(list, Frame)

				return Frame
			end

			for index, width in { 0.4, 0.26, 0.34, 0.22 } do
				local Card = New("Frame", { BackgroundTransparency = 0.94, BorderSizePixel = 0, LayoutOrder = index, ZIndex = 12 }, Cards)
				Helpers.Corner(Card, UDim.new(0, 8))
				table.insert(Washes, Card)
				Rows[index] = Card
				Bar(Card, 0, UDim.new(width, 0), 5, Washes).BackgroundTransparency = 0.45

				if index == 2 then
					Bar(Card, 1, UDim.new(0.44, 0), 4, Washes).BackgroundTransparency = 0.85
					Bar(Card, 1, UDim.new(0.44, 0), 4, Fills).Size = UDim2.new(0.28, 0, 0, 4)
					Fills[#Fills].AnchorPoint = Vector2.new(0, 0.5)
					Fills[#Fills].Position = UDim2.new(0.56, -11, 0.5, 0)
				elseif index == 4 then
					Bar(Card, 1, UDim.new(0, 13), 13, Washes).BackgroundTransparency = 0.85
				else
					Bar(Card, 1, UDim.new(0, 13), 13, Fills)
				end
			end

			return function()
				local Palette, Accent = Theme.GetPalette(), Theme.GetAccent()
				local Ink = Theme.Ink(Color3.new(1, 1, 1))
				local Full = Theme.IsFullMax()
				local Room = stage.AbsoluteSize / Helpers.LayoutScale(stage)
				local Screen = workspace.CurrentCamera.ViewportSize
				local Width, Height = Theme.GetWindowSize()

				local Edge = 48
				local Free = math.max(Room.Y - Edge * 2, 1)
				local TabsTop = 42
				local CardSpace = 330 * Height / Width - 54

				if Full then
					Zoom.Scale = math.min(Theme.AppliedScale(), Free / 98)
					Menu.Size = UDim2.fromOffset(Room.X / Zoom.Scale, Room.Y / Zoom.Scale)
					TabsTop = Edge / Zoom.Scale
				else
					Zoom.Scale = math.min(Width * Theme.AppliedScale() / Screen.X * Room.X / 330, Free / (330 * Height / Width))
					Menu.Size = UDim2.fromOffset(330, 330 * Height / Width)
				end

				local Shown = Full and #Rows or math.clamp(math.floor((CardSpace + 6) / 36), 1, #Rows)

				Menu.BackgroundTransparency = Theme.Transparency(Palette.WindowTransparency)
				Glass.Color = ColorSequence.new(Palette.Backdrop1, Palette.Backdrop4)
				MarkGradient.Color = Helpers.AccentGradient()
				Brand.TextColor3 = Palette.Text
				Title.TextColor3 = Palette.Text
				Mark.Visible = not Full
				Brand.Visible = not Full
				Title.Visible = not Full

				TabFlow.FillDirection = Full and Enum.FillDirection.Horizontal or Enum.FillDirection.Vertical
				Tabs.Position = UDim2.fromOffset(Full and 12 or 10, TabsTop)
				Tabs.Size = Full and UDim2.new(1, -24, 0, 21) or UDim2.new(0, 92, 1, -52)
				Tabs.ClipsDescendants = Full
				Cards.Position = Full and UDim2.fromOffset(12, TabsTop + 32) or UDim2.fromOffset(118, 42)
				Cards.Size = Full and UDim2.new(1, -24, 0, 66) or UDim2.new(1, -130, 1, -52)
				CardFlow.CellSize = UDim2.new(Full and 0.5 or 1, Full and -3 or 0, 0, Full and 30 or (CardSpace + 6) / Shown - 6)

				for index = 1, #TabLabels do
					local Tab = window and window.Tabs and window.Tabs[index]
					local Label = TabLabels[index]

					Label.Visible = Tab ~= nil
					Label.Text = Tab and Tab.config.Text or ""
					Label.TextColor3 = index == 1 and Palette.Text or Palette.Muted
					Label.BackgroundColor3 = Accent
					Label.BackgroundTransparency = index == 1 and 0.72 or 1
				end

				Title.Text = TabLabels[1].Text

				for index = 1, #Rows do
					Rows[index].Visible = index <= Shown
				end

				for index = 1, #Washes do
					Washes[index].BackgroundColor3 = Ink
				end

				for index = 1, #Fills do
					Fills[index].BackgroundColor3 = Accent
				end
			end
		end

		Parts.Stage = function(card)
			Parts.StageBlock = Parts.Block(card, 176, 14)

			local Stage = Helpers.New("Frame", {
				Name = "Stage",
				BackgroundColor3 = Color3.new(0, 0, 0),
				BackgroundTransparency = 0.72,
				BorderSizePixel = 0,
				ClipsDescendants = true,
				Size = UDim2.fromScale(1, 1),
				ZIndex = 10,
			}, Parts.StageBlock)
			Helpers.Corner(Stage, UDim.new(0, 12))
			Helpers.Stroke(Stage)

			local PaintMenu = Parts.MiniMenu(Stage)

			Stage:GetPropertyChangedSignal("AbsoluteSize"):Connect(PaintMenu)

			local Ghost = Helpers.New("Frame", {
				Name = "Ghost",
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 0.85,
				BorderSizePixel = 0,
				Visible = false,
				ZIndex = 13,
			}, Stage)
			Helpers.Corner(Ghost)
			Parts.GhostStroke = Helpers.Stroke(Ghost, 0.3)

			Parts.OnPaint(function(_, accent)
				Ghost.BackgroundColor3 = accent
				Parts.GhostStroke.Color = accent
				PaintMenu()
			end)

			return Stage, Ghost
		end

		Parts.StageItem = function(stage, ghost, name, size, spots, key, page, place, callback, icon)
			local Item = Helpers.New("TextButton", {
				Name = name,
				AnchorPoint = Vector2.new(0.5, 0.5),
				AutoButtonColor = false,
				BorderSizePixel = 0,
				FontFace = Parts.RowFace,
				Size = size,
				Text = name,
				TextSize = 15,
				ZIndex = 20,
			}, stage)
			Helpers.Corner(Item, UDim.new(0, icon and 9 or 14))

			local Stroke = Helpers.Stroke(Item, 0.8)
			local Tile = nil

			if icon then
				Item.TextXAlignment = Enum.TextXAlignment.Left
				Helpers.New("UIPadding", { PaddingLeft = UDim.new(0, 34) }, Item)

				Tile = Helpers.New("Frame", {
					AnchorPoint = Vector2.new(0, 0.5),
					BorderSizePixel = 0,
					Position = UDim2.new(0, -28, 0.5, 0),
					Size = UDim2.fromOffset(20, 20),
					ZIndex = 21,
				}, Item)
				Helpers.Corner(Tile, UDim.new(0, 6))
				Helpers.PaintOnAccent(Helpers.New("ImageLabel", {
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundTransparency = 1,
					Image = icon,
					Position = UDim2.fromScale(0.5, 0.5),
					Size = UDim2.fromOffset(12, 12),
					ZIndex = 22,
				}, Tile), "ImageColor3")
			end

			local Placed = nil

			local At = function(spot, shift)
				return UDim2.new(
					spot.X, (10 + size.X.Offset / 2) * (1 - 2 * spot.X),
					spot.Y, (10 + size.Y.Offset / 2 + shift) * (1 - 2 * spot.Y)
				)
			end

			local Find = function(spotName)
				for index = 1, #spots do
					if spots[index].Name == spotName then
						return index
					end
				end

				return 1
			end

			local Nearest = function(x, y)
				local Best, Gap = 1, math.huge

				for index = 1, #spots do
					local Distance = (Vector2.new(spots[index].X, spots[index].Y) - Vector2.new(x, y)).Magnitude

					if Distance < Gap then
						Best, Gap = index, Distance
					end
				end

				return Best
			end

			local Drag = {}

			Drag.Move = function(position)
				if not Drag.Moved and (Vector2.new(position.X, position.Y) - Drag.From).Magnitude < 5 then
					return
				end

				local Origin, Room = stage.AbsolutePosition, stage.AbsoluteSize
				local X = math.clamp((position.X - Origin.X) / Room.X, 0, 1)
				local Y = math.clamp((position.Y - Origin.Y) / Room.Y, 0, 1)

				Drag.Moved = true
				Drag.Target = Nearest(X, Y)
				Item.Position = UDim2.fromScale(X, Y)
				ghost.Size = size
				ghost.Position = At(spots[Drag.Target], 0)
				ghost.Visible = true
			end

			Drag.Drop = function()
				local Index = Drag.Moved and Drag.Target or Find((place())) % #spots + 1

				Parts.Drag = nil
				Parts.Scroll.ScrollingEnabled = true
				ghost.Visible = false
				Placed = nil
				callback(spots[Index].Name)
				Refresh()
			end

			Item.InputBegan:Connect(function(input)
				if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then
					return
				end

				Drag.From = Vector2.new(input.Position.X, input.Position.Y)
				Drag.Moved = false
				Parts.Drag = Drag
				Parts.Scroll.ScrollingEnabled = false
			end)

			Parts.RegisterHit(Item, key, page)

			Parts.OnPaint(function(palette, accent)
				local Spot, On, Shift = place()

				Item.BackgroundColor3 = palette.Popover:Lerp(accent, icon and 0 or 0.3)
				Item.BackgroundTransparency = On and 0 or 0.6
				Item.TextColor3 = palette.Text
				Item.TextTransparency = On and 0 or 0.4
				Stroke.Color = HoverKey == key and accent or Theme.Ink(Color3.new(1, 1, 1))
				Stroke.Transparency = HoverKey == key and 0.2 or 0.8

				if Tile then
					Tile.BackgroundColor3 = accent
				end

				if Parts.Drag == Drag then
					return
				end

				local Next = Spot .. Shift

				if Placed ~= Next then
					Placed = Next
					SmoothTween(Item, EaseSmooth, { Position = At(spots[Find(Spot)], Shift) })
				end
			end)
		end

		Parts.Sliders = {}

		Parts.Slider = function(control, min, max, get, preview, commit)
			local Slider = {
				Editing = false,
				Dragging = false,
				Get = get,
				Preview = preview,
				Commit = commit,
				Left = 0,
				Width = 0,
			}

			local Hit = Helpers.New("TextButton", {
				AutoButtonColor = false,
				BackgroundColor3 = Theme.Ink(Color3.new(1, 1, 1)),
				BackgroundTransparency = 0.999,
				BorderSizePixel = 0,
				Size = UDim2.new(1, -68, 1, 0),
				Text = "",
				ZIndex = 10,
			}, control)

			local Track = Helpers.New("Frame", {
				Active = false,
				AnchorPoint = Vector2.new(0, 0.5),
				BackgroundColor3 = Theme.Ink(Color3.new(1, 1, 1)),
				BackgroundTransparency = 0.9,
				BorderSizePixel = 0,
				Position = UDim2.new(0, 8, 0.5, 0),
				Size = UDim2.new(1, -16, 0, 7),
				ZIndex = 10,
			}, Hit)
			Helpers.Corner(Track, UDim.new(1, 0))

			local Fill = Helpers.New("Frame", {
				Active = false,
				BackgroundColor3 = Color3.new(1, 1, 1),
				BorderSizePixel = 0,
				ZIndex = 11,
			}, Track)
			Helpers.Corner(Fill, UDim.new(1, 0))

			local Gradient = Helpers.New("UIGradient", {}, Fill)

			local Knob = Helpers.New("Frame", {
				Active = false,
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.new(1, 1, 1),
				BorderSizePixel = 0,
				Size = UDim2.fromOffset(16, 16),
				ZIndex = 12,
			}, Track)
			Knob:SetAttribute("ThemeFixed", true)
			Helpers.Corner(Knob, UDim.new(1, 0))
			Helpers.Stroke(Knob, 0.85)

			local Box = Parts.Field(control, "")
			Box.AnchorPoint = Vector2.new(1, 0.5)
			Box.Position = UDim2.fromScale(1, 0.5)
			Box.Size = UDim2.fromOffset(58, 34)

			Slider.PercentFromX = function(x)
				if Slider.Width <= 0 then
					return get()
				end

				return math.floor(min + math.clamp((x - Slider.Left) / Slider.Width, 0, 1) * (max - min) + 0.5)
			end

			Hit.InputBegan:Connect(function(input)
				if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then
					return
				end

				Slider.Dragging = true
				Slider.Left = Track.AbsolutePosition.X
				Slider.Width = Track.AbsoluteSize.X
				preview(Slider.PercentFromX(input.Position.X))
				Refresh()
			end)

			Box.Focused:Connect(function()
				Slider.Editing = true
				Box.Text = tostring(get())
				Box.CursorPosition = #Box.Text + 1
			end)

			Box.FocusLost:Connect(function()
				Slider.Editing = false

				local Number = tonumber((Box.Text:gsub("[^%d%.]", "")))

				if Number then
					commit(Number)
				end

				Refresh()
			end)

			Parts.OnPaint(function()
				local Alpha = math.clamp((get() - min) / (max - min), 0, 1)

				Fill.Size = UDim2.fromScale(Alpha, 1)
				Gradient.Color = Helpers.AccentGradient()
				Knob.Position = UDim2.fromScale(Alpha, 0.5)

				if not Slider.Editing then
					Box.Text = get() .. "%"
				end
			end)

			Parts.Sliders[#Parts.Sliders + 1] = Slider
		end

		Parts.HidePageContent = function()
			local Children = page:GetChildren()

			for index = 1, #Children do
				local Child = Children[index]

				local Skin = window and window.Skin

				if Child == Parts.Panel or (Skin and Child == Skin.TopBar) or not Child:IsA("GuiObject") then
					continue
				end

				if HiddenContent[Child] == nil then
					HiddenContent[Child] = Child.Visible
				end

				Child.Visible = false
			end
		end

		Parts.AfterShowContent = nil

		Parts.ShowPageContent = function()
			local Pending = HiddenContent
			HiddenContent = {}

			for child, wasVisible in Pending do
				if child.Parent then
					child.Visible = wasVisible
				end
			end

			-- the saved values are from when Settings opened; the window repaints parts whose
			-- visibility depends on settings changed since (Full layout's status bar, nav line)
			if Parts.AfterShowContent then
				Parts.AfterShowContent()
			end
		end

		Parts.PlayFade = function(target, token)
			if ActiveTween then
				ActiveTween:Cancel()
				ActiveTween = nil
			end

			local Tween = TweenService:Create(Parts.Content, Helpers.FadeInfo, {
				GroupTransparency = target,
			})
			ActiveTween = Tween

			Tween.Completed:Once(function(state)
				if ActiveTween == Tween then
					ActiveTween = nil
				end

				if token ~= FadeToken or state ~= Enum.PlaybackState.Completed or target ~= 1 then
					return
				end

				Parts.Panel.Visible = false
				Parts.ShowPageContent()
			end)

			Tween:Play()
		end

		Parts.SetVisible = function(visible)
			FadeToken += 1
			local Token = FadeToken

			if visible then
				Parts.HidePageContent()
				Parts.Panel.Visible = true
				Parts.ShowChosenTheme()
				Parts.PlayFade(0, Token)
			else
				Parts.PlayFade(1, Token)
			end

			if VisibleChanged then
				VisibleChanged(visible, RestoreOnClose)
			end
		end

		Parts.RegisterHit(Parts.Close, "close")

		do
			local Page = Parts.Page("Look")
			local Colors = Parts.Card(Page)
			local TileWidth, TileGap = 112, 8

			local Tiles = Helpers.New("ScrollingFrame", {
				Name = "Themes",
				Active = true,
				AutomaticCanvasSize = Enum.AutomaticSize.X,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				CanvasSize = UDim2.new(),
				ElasticBehavior = Enum.ElasticBehavior.WhenScrollable,
				ScrollBarThickness = 4,
				ScrollingDirection = Enum.ScrollingDirection.X,
				Size = UDim2.fromScale(1, 1),
				ZIndex = 10,
			}, Parts.Block(Colors, 80, 14))

			Helpers.New("UIPadding", {
				PaddingBottom = UDim.new(0, 12),
				PaddingLeft = UDim.new(0, 1),
				PaddingRight = UDim.new(0, 1),
				PaddingTop = UDim.new(0, 1),
			}, Tiles)

			local Strip = {}

			Strip.End = function()
				return math.max(0, Tiles.AbsoluteCanvasSize.X - Tiles.AbsoluteWindowSize.X)
			end

			Strip.Move = function(position)
				if not Strip.Moved and math.abs(position.X - Strip.From) < 5 then
					return
				end

				Strip.Moved = true
				Tiles.CanvasPosition = Vector2.new(math.clamp(Strip.Start + Strip.From - position.X, 0, Strip.End()), 0)
			end

			Strip.Drop = function()
				Parts.Drag = nil
			end

			Parts.OverThemes = function(x, y)
				return x ~= nil and Parts.Panel.Visible and Page.Visible and Parts.Contains(Parts.Scroll, x, y) and Parts.Contains(Tiles, x, y)
			end

			Parts.Wheel = function(turn)
				if not Parts.OverThemes(Parts.PointerX, Parts.PointerY) then
					return
				end

				local Now = os.clock()
				local From = Strip.Goal and Now - Strip.Turned < 0.25 and Strip.Goal or Tiles.CanvasPosition.X
				local Step = (TileWidth + TileGap) * Helpers.LayoutScale(Tiles)
				local Goal = math.clamp(From - turn * Step, 0, Strip.End())

				if math.abs(Goal - From) < 1 then
					local Scroll = Parts.Scroll
					local Bottom = math.max(0, Scroll.AbsoluteCanvasSize.Y - Scroll.AbsoluteWindowSize.Y)

					SmoothTween(Scroll, EaseFast, { CanvasPosition = Vector2.new(0, math.clamp(Scroll.CanvasPosition.Y - turn * Step, 0, Bottom)) })
					return
				end

				Strip.Goal, Strip.Turned = Goal, Now
				SmoothTween(Tiles, EaseFast, { CanvasPosition = Vector2.new(Goal, 0) })
			end

			Parts.ShowChosenTheme = function()
				local Index = table.find(ThemeData.ThemeOrder, ThemeData.Current.Theme) or 1

				Tiles.CanvasPosition = Vector2.new((Index - 2) * (TileWidth + TileGap) * Helpers.LayoutScale(Tiles), 0)
			end

			Parts.OnPaint(function(_, accent)
				Tiles.ScrollBarImageColor3 = accent
			end)

			Helpers.New("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = UDim.new(0, TileGap),
			}, Tiles)

			for index = 1, #ThemeData.ThemeOrder do
				local Name = ThemeData.ThemeOrder[index]
				local ThemeColors = ThemeData.Themes[Name]
				local Key = "theme:" .. Name

				local Tile = Helpers.New("TextButton", {
					Name = Name,
					AutoButtonColor = false,
					BorderSizePixel = 0,
					FontFace = BodyFace,
					LayoutOrder = index,
					Size = UDim2.new(0, TileWidth, 1, 0),
					Text = Name,
					TextSize = 16,
					TextYAlignment = Enum.TextYAlignment.Bottom,
					ZIndex = 10,
				}, Tiles)
				Helpers.Corner(Tile)
				Helpers.New("UIPadding", {
					PaddingLeft = UDim.new(0, 6),
					PaddingRight = UDim.new(0, 6),
					PaddingTop = UDim.new(0, 6),
					PaddingBottom = UDim.new(0, 4),
				}, Tile)

				local Stroke = Helpers.Stroke(Tile, 1)

				local Preview = Helpers.New("Frame", {
					Active = false,
					BackgroundColor3 = Color3.new(1, 1, 1),
					BorderSizePixel = 0,
					Size = UDim2.new(1, 0, 0, 32),
					ZIndex = 11,
				}, Tile)
				Preview:SetAttribute("ThemeFixed", true)
				Helpers.Corner(Preview, UDim.new(0, 7))
				Helpers.Stroke(Preview)
				Helpers.New("UIGradient", {
					Color = ColorSequence.new(ThemeColors.Backdrop1, ThemeColors.Backdrop4),
					Rotation = 35,
				}, Preview)

				local Mark = Helpers.New("Frame", {
					Active = false,
					BackgroundColor3 = ThemeColors.Accent,
					BorderSizePixel = 0,
					Position = UDim2.fromOffset(7, 8),
					Size = UDim2.new(0.3, 0, 0, 6),
					ZIndex = 12,
				}, Preview)
				Mark:SetAttribute("ThemeFixed", true)
				Helpers.Corner(Mark, UDim.new(1, 0))

				Parts.RegisterHit(Tile, Key, Page, Tiles)

				Tile.InputBegan:Connect(function(input)
					if input.UserInputType == Enum.UserInputType.MouseButton1 then
						Strip.From, Strip.Start, Strip.Moved = input.Position.X, Tiles.CanvasPosition.X, false
						Parts.Drag = Strip
					end
				end)

				Tile.MouseButton1Click:Connect(function()
					if not Strip.Moved then
						Theme.SetTheme(Name, screenGui)
					end
				end)

				Parts.OnPaint(function(_, accent)
					Parts.PaintGlass(Tile, Stroke, Name == ThemeData.Current.Theme, HoverKey == Key, accent)
					end)
			end

			local PrimaryControl, PrimaryBody = Parts.Row(Colors, "Window tint", "", UDim.new(0, 204))
			Parts.Swatches(PrimaryControl, PrimaryBody, ThemeData.PrimaryOrder, ThemeData.PrimaryHues, "primary", Page, function()
				return ThemeData.Current.Primary
			end, function(name)
				Theme.SetPrimary(name, screenGui)
			end)

			local AccentControl, AccentBody = Parts.Row(Colors, "Highlight color", "", UDim.new(0, 238))
			Parts.Swatches(AccentControl, AccentBody, ThemeData.AccentOrder, ThemeData.Accents, "accent", Page, function()
				return ThemeData.Current.Accent
			end, function(name)
				Theme.SetAccent(name, screenGui)
			end)

			local HexControl, HexBody = Parts.Row(Colors, "Your own color", "", UDim.new(0, 104))
			local HexBox, HexStroke = Parts.Field(HexControl, "#FF5D6C")
			HexBox.AnchorPoint = Vector2.new(0, 0.5)
			HexBox.Position = UDim2.fromScale(0, 0.5)
			HexBox.Size = UDim2.new(1, 0, 0, 34)

			HexBox.FocusLost:Connect(function()
				local Color = Persist.ColorRgb.ParseHex(HexBox.Text)

				if not Color then
					HexInvalid = HexBox.Text ~= ""
					Refresh()

					task.delay(1.6, function()
						HexInvalid = false

						if Parts.Panel.Parent then
							Refresh()
						end
					end)
					return
				end

				HexInvalid = false

				if Persist.ColorRgb.FormatHex(Color) ~= Persist.ColorRgb.FormatHex(Theme.GetAccent()) then
					Theme.SetCustomAccent(Color, screenGui)
				end

				Refresh()
			end)

			Parts.OnPaint(function()
				Parts.PaintField(HexStroke, HexInvalid)
				HexBody.Text = HexInvalid and "Sorry, that isn't a color, please try one like #FF5D6C" or ""
				HexBody.Visible = HexInvalid

				if not HexInvalid and not HexBox:IsFocused() then
					HexBox.Text = Persist.ColorRgb.FormatHex(Theme.GetAccent())
				end
			end)

			local Glass = Parts.Card(Page)

			Parts.Slider(Parts.Row(Glass, "Transparency", "", UDim.new(0.5, 0)), 0, 100, Theme.GetTransparency, function(percent)
				Theme.SetTransparency(percent, false)
			end, function(percent)
				Theme.SetTransparency(percent, true, screenGui)
			end)

			Parts.Check(Parts.Row(Glass, "Blur", "Softens the game behind the menu", UDim.new(0, 44)), "blur", Page, Theme.GetBlur, function(on)
				Theme.SetBlur(on, screenGui)
			end)
		end

		do
			local Page = Parts.Page("Window")
			local Card = Parts.Card(Page)

			Parts.Segments(Parts.Row(Card, "Layout", "Full uses your whole screen", UDim.new(0, 156)), { "Window", "Full" }, "layout", Page, function(name)
				return (name == "Full") == Theme.IsFullMax()
			end, function(name)
				Theme.SetFullMax(name == "Full", screenGui)
			end)

			Parts.Slider(Parts.Row(Card, "Size", "", UDim.new(0.5, 0)), ThemeData.ScaleMin * 100, ThemeData.ScaleMax * 100, function()
				return math.floor(ThemeData.Current.Scale * 100 + 0.5)
			end, function(percent)
				Theme.SetScale(percent / 100, false)
			end, function(percent)
				Theme.SetScale(percent / 100)
			end)

			Parts.MenuToggleRow = Parts.Row(Card, "Open and close key", "Click it, then press the key you like", UDim.new(0, 48))
		end

		do
			local Page = Parts.Page("On screen")
			local Card = Parts.Card(Page)
			local Stage, Ghost = Parts.Stage(Card)
			local HasWatermark = not (window and type(window.config) == "table" and window.config.Watermark == false)

			Parts.StageItem(Stage, Ghost, "Notices", UDim2.fromOffset(104, 32), {
				{ Name = "TopLeft", X = 0, Y = 0 },
				{ Name = "TopRight", X = 1, Y = 0 },
				{ Name = "BottomRight", X = 1, Y = 1 },
				{ Name = "BottomLeft", X = 0, Y = 1 },
			}, "notice", Page, function()
				local Corner = Theme.GetNoticeCorner()
				local _, WatermarkCorner = Theme.GetWatermark()

				return Corner, true, HasWatermark and WatermarkCorner == Corner and 34 or 0
			end, function(name)
				Theme.SetNoticeCorner(name, screenGui)
			end, MenuIcons.Notification)

			if HasWatermark then
				Parts.StageItem(Stage, Ghost, "Watermark", UDim2.fromOffset(104, 28), {
					{ Name = "TopLeft", X = 0, Y = 0 },
					{ Name = "Center", X = 0.5, Y = 0 },
					{ Name = "TopRight", X = 1, Y = 0 },
					{ Name = "BottomRight", X = 1, Y = 1 },
					{ Name = "BottomLeft", X = 0, Y = 1 },
				}, "watermarkspot", Page, function()
					local On, Corner = Theme.GetWatermark()

					return Corner, On, 0
				end, function(name)
					Theme.SetWatermark((Theme.GetWatermark()), name)
				end)
			end

			Parts.Row(Card, "Move things around", HasWatermark and "Drag Notices or Watermark to where you want them" or "Drag Notices to where you want them", UDim.new(0, 0), 0)

			if HasWatermark then
				Parts.Check(Parts.Row(Card, "Show watermark", "A small bar that stays on your screen", UDim.new(0, 44)), "watermark", Page, function()
					return (Theme.GetWatermark())
				end, function(on)
					Theme.SetWatermark(on)
				end)

				local PickControl, _, ShowPick = Parts.Row(Card, "What it shows", "Pick one or a few", UDim.new(0, 164))
				local Pick = nil

				-- Linh: fake section, CreateMiniDropdown crashes without one
				Pick = Library.CreateMiniDropdown({
					Actions = {},
					AddAction = function() end,
					ColorPickerOverlayGui = window.ColorPickerOverlayGui,
					ParentObject = { config = { IsSelected = true } },
					References = { Actions = PickControl },
				}, {
					-- Linh: keep Text empty or Reset features clears this too
					Text = "",
					AllText = "Everything",
					ControlWidth = 164,
					MultiSelect = true,
					Options = Theme.GetWatermarkParts(),
					Order = Theme.WatermarkParts,
					Callback = function(name, _, shown)
						if not table.find({ shown.Name, shown.FPS, shown.Ping, shown.Time }, true) then
							Pick:SetSelected(name, false)
							return
						end

						Theme.SetWatermarkParts(shown)
					end,
				})

				local PickRow, PickChip = table.unpack(Pick.References)
				PickRow.AnchorPoint = Vector2.new(0, 0.5)
				PickRow.Position = UDim2.fromScale(0, 0.5)
				PickRow.Title.Visible = false
				PickChip.Position = UDim2.fromScale(1, 0.5)
				PickChip.Caption.TextSize = 16

				Parts.OnPaint(function()
					ShowPick((Theme.GetWatermark()))
				end)

				Parts.Panel.Destroying:Connect(function()
					for _, Signal in Pick.Signals do
						Signal:Disconnect()
					end
				end)
			end
		end

		Persist.LoadAutoSave()

		do
			local Page = Parts.Page("Saving")
			local Card = Parts.Card(Page)

			Parts.Check(Parts.Row(Card, "Auto save", "Remembers your features, your colors are always saved", UDim.new(0, 44)), "autosave", Page, function()
				return Persist.AutoSaveOn
			end, Persist.SetAutoSave)

			local SaveControl, SaveBody, ShowSave = Parts.Row(Card, "Save now", "", UDim.new(0, 88))
			local SaveButton, SaveGradient = Helpers.GradientButton(SaveControl, "Save")
			SaveButton.AnchorPoint = Vector2.new(0, 0.5)
			SaveButton.Position = UDim2.fromScale(0, 0.5)
			SaveButton.Size = UDim2.new(1, 0, 0, 32)
			SaveButton.ZIndex = 10

			local Noted = false
			local NoteToken = 0

			SaveButton.MouseButton1Click:Connect(function()
				Persist.SaveFeatureConfig()
				Noted = true
				NoteToken += 1
				Refresh()

				local Token = NoteToken

				task.delay(1.6, function()
					if Token ~= NoteToken then
						return
					end

					Noted = false

					if Parts.Panel.Parent then
						Refresh()
					end
				end)
			end)

			local ResetControl, ResetBody = Parts.Row(Card, "Reset features", "", UDim.new(0, 88))

			local ResetButton = Parts.Button(ResetControl, "resetscript", Page)

			local ResetStep = nil
			local ResetToken = 0

			local SetResetStep = function(step, duration)
				ResetStep = step
				ResetToken += 1
				Refresh()

				local Token = ResetToken

				task.delay(duration, function()
					if Token ~= ResetToken then
						return
					end

					ResetStep = nil

					if Parts.Panel.Parent then
						Refresh()
					end
				end)
			end

			ResetButton.MouseButton1Click:Connect(function()
				if not window or type(Save.ResetWindow) ~= "function" then
					return
				end

				if ResetStep ~= "Ask" then
					SetResetStep("Ask", 4)
					return
				end

				Save.ResetWindow(window)
				SetResetStep("Done", 1.6)
			end)

			Parts.OnPaint(function(palette)
				local Asking = ResetStep == "Ask"
				local Hovered = HoverKey == "resetscript"

				SaveGradient.Color = Helpers.AccentGradient()

				SaveBody.Text = Noted and "Saved, you're all good" or "Please save before you leave, or your changes are lost"
				SaveBody.Visible = true
				ShowSave(not Persist.AutoSaveOn)

				ResetButton.Text = Asking and "Yes, reset" or "Reset"
				ResetButton.TextColor3 = Asking and Theme.Ink(Color3.new(1, 1, 1)) or palette.Text
				ResetButton.BackgroundColor3 = Asking and Parts.InvalidColor or Theme.Ink(Color3.new(1, 1, 1))
				ResetButton.BackgroundTransparency = Asking and (Hovered and 0.1 or 0.25) or (Hovered and 0.86 or 0.91)

				if Asking then
					ResetBody.Text = "Are you sure? This can't be undone, press again to reset"
				elseif ResetStep == "Done" then
					ResetBody.Text = "Done, everything is back to normal"
				else
					ResetBody.Text = "Puts everything back to normal, your colors stay"
				end
			end)

			local AutoExecute = Parts.Card(Page)
			local Supported = Persist.CanAutoExecute
			local OwnScript = window and window.config and window.config.AutoExecute

			local OwnPart = type(OwnScript) == "string" and "task.spawn(function()\n" .. OwnScript .. "\nend)\n" or nil
			local Extra = Persist.GetAutoExecute()
			local Reopens = OwnPart ~= nil and string.sub(Extra, 1, #OwnPart) == OwnPart

			if Reopens then
				Extra = string.sub(Extra, #OwnPart + 1)
			end

			local SaveAutoExecute = function()
				Persist.SetAutoExecute((Reopens and OwnPart or "") .. Extra)
			end

			if OwnPart and Supported then
				Parts.Check(Parts.Row(AutoExecute, "Open again by itself", "Your menu comes back when you switch servers", UDim.new(0, 44)), "reopen", Page, function()
					return Reopens
				end, function(on)
					Reopens = on
					SaveAutoExecute()
				end)
			end

			local ExtraControl, ExtraBody = Parts.Row(AutoExecute, "Run another script", "", UDim.new(0, 88))
			local ExtraButton = Parts.Button(ExtraControl, "extrascript", Page)
			local ExtraBlock = Parts.Block(AutoExecute, 72, 4)
			local ExtraBox, ExtraStroke = Parts.Field(ExtraBlock, "Paste your script here")
			ExtraBox.MultiLine = true
			ExtraBox.Size = UDim2.fromScale(1, 1)
			ExtraBox.Text = Extra
			ExtraBox.TextWrapped = true
			ExtraBox.TextXAlignment = Enum.TextXAlignment.Left
			ExtraBox.TextYAlignment = Enum.TextYAlignment.Top
			Helpers.New("UIPadding", {
				PaddingLeft = UDim.new(0, 12),
				PaddingRight = UDim.new(0, 12),
				PaddingTop = UDim.new(0, 9),
				PaddingBottom = UDim.new(0, 9),
			}, ExtraBox)

			local ExtraOpen = false
			local ExtraInvalid = Supported and not loadstring(Extra)

			if ExtraInvalid then
				Extra = ""
			end

			Persist.QueueAutoExecute()

			ExtraButton.MouseButton1Click:Connect(function()
				ExtraOpen = not ExtraOpen
				Refresh()
			end)

			ExtraBox.FocusLost:Connect(function()
				ExtraInvalid = not loadstring(ExtraBox.Text)

				-- Linh: one typo in here and the menu won't reopen either
				if not ExtraInvalid then
					Extra = string.match(ExtraBox.Text, "%S") and ExtraBox.Text or ""
					SaveAutoExecute()
				end

				Refresh()
			end)

			Parts.OnPaint(function()
				ExtraControl.Visible = Supported
				ExtraBlock.Visible = Supported and ExtraOpen
				ExtraButton.Text = ExtraOpen and "Done" or (Extra == "" and "Add" or "Edit")
				Parts.PaintField(ExtraStroke, ExtraInvalid)

				if not Supported then
					ExtraBody.Text = "Sorry, your executor doesn't support this one"
				elseif ExtraInvalid then
					ExtraBody.Text = "Sorry, this code has a mistake so it isn't saved"
				elseif Extra ~= "" then
					ExtraBody.Text = "Yours runs when you switch servers"
				else
					ExtraBody.Text = "Runs when you switch servers"
				end

				ExtraBody.Visible = true
			end)

			Parts.LiveCard = Parts.Card(Page)
			Parts.LiveCard.Visible = false
			Parts.LiveEnabled = false
			Parts.LiveUrlEditing = false
			Parts.LiveEnabledChanged = nil
			Parts.LiveUrlChanged = nil

			local LiveControl, LiveBody = Parts.Row(Parts.LiveCard, "Live sync", "Live sync is off", UDim.new(0, 44))
			Parts.Status = LiveBody
			Parts.Check(LiveControl, "live", Page, function()
				return Parts.LiveEnabled
			end, function(on)
				Parts.LiveEnabled = on

				if Parts.LiveEnabledChanged then
					Parts.LiveEnabledChanged(on)
				end
			end)

			Parts.UrlBox = Parts.Field(Parts.Block(Parts.LiveCard, 36), "Panel URL")
			Parts.UrlBox.Size = UDim2.fromScale(1, 1)
			Parts.UrlBox.TextXAlignment = Enum.TextXAlignment.Left
			Helpers.New("UIPadding", { PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12) }, Parts.UrlBox)

			Parts.UrlBox.Focused:Connect(function()
				Parts.LiveUrlEditing = true
			end)

			Parts.UrlBox.FocusLost:Connect(function()
				Parts.LiveUrlEditing = false

				if Parts.LiveUrlChanged then
					Parts.LiveUrlChanged(Parts.UrlBox.Text)
				end
			end)
		end

		Refresh = function()
			local Palette = Theme.GetPalette()
			local Accent = Theme.GetAccent()

			Parts.Panel.BackgroundColor3 = Palette.Page
			Parts.Panel.BackgroundTransparency = 1
			Parts.LayoutPanel()
			Parts.HeaderText.TextColor3 = Palette.Text
			Parts.HeaderHint.TextColor3 = Palette.Text:Lerp(Palette.Muted, 0.45)
			Parts.Close.BackgroundTransparency = 1
			Parts.Close.TextColor3 = HoverKey == "close" and Accent or Palette.Text:Lerp(Palette.Muted, 0.35)
			Parts.CloseStroke.Transparency = 1

			for index = 1, #Parts.Painters do
				Parts.Painters[index](Palette, Accent)
			end
		end

		Parts.Contains = function(gui, x, y)
			local Origin = gui.AbsolutePosition
			local Size = gui.AbsoluteSize

			return x >= Origin.X and y >= Origin.Y and x <= Origin.X + Size.X and y <= Origin.Y + Size.Y
		end

		Parts.SyncHover = function(x, y)
			local Next = nil

			-- Linh: don't lock this on touch, phones scroll the page from here
			if not Parts.Drag then
				Parts.Scroll.ScrollingEnabled = UserInputService:GetLastInputType() == Enum.UserInputType.Touch or not Parts.OverThemes(x, y)
			end

			if Parts.Panel.Visible then
				local BestArea = math.huge

				for index = 1, #Parts.HitTargets do
					local Hit = Parts.HitTargets[index]
					local Gui = Hit.Gui

					if not Gui.Visible or (Hit.Page and not Hit.Page.Visible) then
						continue
					end

					if Gui:IsDescendantOf(Hit.Clip) and not Parts.Contains(Hit.Clip, x, y) then
						continue
					end

					if not Parts.Contains(Gui, x, y) then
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

		Parts.PointerX = nil
		Parts.PointerY = nil

		Parts.ResyncHover = function()
			if not Parts.PointerX then
				return
			end

			Parts.SyncHover(Parts.PointerX, Parts.PointerY)
		end

		Parts.HoverInput = Runtime.TrackInterfaceConnection(UserInputService.InputChanged:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseWheel then
				Parts.Wheel(input.Position.Z)
				return
			end

			if input.UserInputType ~= Enum.UserInputType.MouseMovement and input.UserInputType ~= Enum.UserInputType.Touch then
				return
			end

			Parts.PointerX = input.Position.X
			Parts.PointerY = input.Position.Y
			Parts.SyncHover(Parts.PointerX, Parts.PointerY)

			if Parts.Drag then
				Parts.Drag.Move(input.Position)
			end

			for index = 1, #Parts.Sliders do
				local Slider = Parts.Sliders[index]

				if Slider.Dragging then
					Slider.Preview(Slider.PercentFromX(input.Position.X))
					Refresh()
				end
			end
		end))

		Parts.SliderEndInput = Runtime.TrackInterfaceConnection(UserInputService.InputEnded:Connect(function(input)
			if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then
				return
			end

			if Parts.Drag then
				Parts.Drag.Drop()
			end

			for index = 1, #Parts.Sliders do
				local Slider = Parts.Sliders[index]

				if Slider.Dragging then
					Slider.Dragging = false
					Slider.Commit(Slider.Get())
				end
			end
		end))

		Parts.Panel.Destroying:Connect(function()
			Parts.HoverInput:Disconnect()
			Parts.SliderEndInput:Disconnect()
		end)

		Parts.Scroll:GetPropertyChangedSignal("CanvasPosition"):Connect(Parts.ResyncHover)

		Parts.Panel:GetPropertyChangedSignal("Visible"):Connect(function()
			Parts.ResyncHover()

			if not Parts.Panel.Visible then
				Library.CloseOpenMiniDropdown()
				return
			end

			task.defer(Parts.ResyncHover)
		end)

		Parts.Close.MouseButton1Click:Connect(function()
			if not Open then
				return
			end

			Open = false
			RestoreOnClose = true
			Parts.SetVisible(false)
		end)

		Parts.OnAutoSave = function()
			Refresh()
		end

		Persist.AutoSaveListeners[#Persist.AutoSaveListeners + 1] = Parts.OnAutoSave

		Parts.Panel.Destroying:Connect(function()
			for index = 1, #Persist.AutoSaveListeners do
				if Persist.AutoSaveListeners[index] == Parts.OnAutoSave then
					table.remove(Persist.AutoSaveListeners, index)
					return
				end
			end
		end)

		Parts.StopRefreshTheme = Theme.Listen(Refresh)
		Parts.Content:GetPropertyChangedSignal("AbsoluteSize"):Connect(Parts.LayoutPanel)
		Parts.Panel.Destroying:Connect(Parts.StopRefreshTheme)
		Refresh()

		return {
			MenuToggleRow = Parts.MenuToggleRow,
			OnContentShown = function(callback)
				Parts.AfterShowContent = callback
			end,
			Toggle = function()
				Open = not Open
				RestoreOnClose = true
				Parts.SetVisible(Open)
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
				Parts.SetVisible(false)
			end,
			OnVisible = function(callback)
				VisibleChanged = callback
			end,
			Live = {
				SetEnabled = function(on)
					Parts.LiveEnabled = on == true
					Refresh()
				end,
				SetUrl = function(text)
					if Parts.LiveUrlEditing then
						return
					end

					Parts.UrlBox.Text = type(text) == "string" and text or ""
				end,
				SetStatus = function(text)
					Parts.Status.Text = tostring(text or "")
				end,
				OnEnabled = function(callback)
					Parts.LiveEnabledChanged = callback
					Parts.LiveCard.Visible = true
				end,
				OnUrl = function(callback)
					Parts.LiveUrlChanged = callback
					Parts.LiveCard.Visible = true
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

	Helpers.LayoutScale = LayoutScale

	local LayoutOffset = function(gui, pixels)
		return pixels / LayoutScale(gui)
	end

	-- Action row sizes, label layout and lock overlay helpers.
	local Rows = {}
	Rows.ApplyActionLockConfig = function(config)
		local Reason = config.LockReason

		if type(Reason) == "string" and Reason ~= "" then
			config.Locked = true
		end

		config.Locked = config.Locked == true
	end

	Rows.ActionRowTitleFont = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal)
	Rows.ActionRowTitleTextSize = 19
	Rows.ActionRowTitleLineHeight = 22
	Rows.ActionRowTitleLeftInset = 16
	Rows.ActionRowHeight = 46
	Rows.ActionRowDescribedHeight = 56
	Rows.ActionRowDescriptionTextSize = 16
	Rows.InlineDescriptionsEnabled = true
	Rows.ActionRowTitleRightInset = 16
	Rows.ActionRowFieldControlWidth = 212
	Rows.ActionRowButtonControlWidth = 104
	Rows.ActionRowToggleControlWidth = 42
	Rows.ActionRowSliderTrackGap = 10
	Rows.ActionRowSliderMinTrack = 80
	Rows.ActionRowSliderValueMinWidth = 40
	Rows.ActionRowModeSegmentHeight = 28
	Rows.ActionsListLayoutPadding = 0
	-- Inter-label gutter = ActionsListLayoutPadding + LabelGroupBetweenGap + ActionsListLayoutPadding (list items: last row, gap, next header).
	Rows.LabelGroupBetweenGap = 12
	Rows.LabelGroupCardBottomPaddingMid = 2
	Rows.LabelGroupCardBottomPadding = 2

	Rows.MaxLayoutOrderForLabel = function(labelObject)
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

	Rows.CollectLabelActionRoots = function(labelObject, actionsHost)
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

	Rows.RelayoutSectionOptionLabelOrders = function(sectionOption)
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

			local Roots = Rows.CollectLabelActionRoots(Label, ActionsHost)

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

	Rows.SumActionRowsHeight = function(labelObject, actionsHost, listPadding)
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

	Rows.ActionRowTitleSize = function(controlReserve)
		return UDim2.new(1, -(Rows.ActionRowTitleLeftInset + controlReserve), 0, Rows.ActionRowTitleLineHeight)
	end

	Rows.ApplyActionRowTitleLabel = function(label, text, controlReserve)
		label.FontFace = Rows.ActionRowTitleFont
		label.FontSize = Enum.FontSize.Size14
		label.Text = text
		label.RichText = true
		label.TextColor3 = Theme.Ink(Color3.fromRGB(255, 255, 255))
		label.TextScaled = false
		label.TextSize = Rows.ActionRowTitleTextSize
		label.TextWrap = false
		label.TextWrapped = false
		label.TextYAlignment = Enum.TextYAlignment.Center
		label.AnchorPoint = Vector2.new(0, 0.5)
		label.Position = UDim2.new(0, Rows.ActionRowTitleLeftInset, 0.5, 0)
		label.Size = Rows.ActionRowTitleSize(controlReserve)
	end

	Rows.ActionRowDescriptionFont = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.SemiBold, Enum.FontStyle.Normal)

	-- Puts config.Description on a second line under the row title (one line, cut with "...").
	-- The row grows to ActionRowDescribedHeight. Hover still shows the full text when it is cut.
	-- Adds object:SetDescription(text) when the control has none. "" or nil removes the line.
	Rows.AttachActionRowDescription = function(object, row, titleLabel, config, widthOverride)
		if typeof(row) ~= "Instance" or typeof(titleLabel) ~= "Instance" then
			return
		end

		local BaseHeight = row.Size.Y.Offset
		local Description = nil
		local Showing = false

		local Sync = function()
			if not Description then
				return
			end

			Description.Position = UDim2.new(titleLabel.Position.X.Scale, titleLabel.Position.X.Offset, 0.5, 10)
			Description.Size = widthOverride or UDim2.new(titleLabel.Size.X.Scale, titleLabel.Size.X.Offset, 0, 18)
		end

		local Apply = function()
			local Text = config.Description
			Showing = Rows.InlineDescriptionsEnabled and type(Text) == "string" and Text ~= ""

			if Showing and not Description then
				Description = Instance.new("TextLabel")
				Description.Name = "RowDescription"
				Description.BackgroundTransparency = 1
				Description.BorderSizePixel = 0
				Description.AnchorPoint = Vector2.new(0, 0.5)
				Description.FontFace = Rows.ActionRowDescriptionFont
				Description.TextSize = Rows.ActionRowDescriptionTextSize
				Description.RichText = true
				Description.TextXAlignment = Enum.TextXAlignment.Left
				Description.TextYAlignment = Enum.TextYAlignment.Center
				Description.TextTruncate = Enum.TextTruncate.AtEnd
				Description.TextColor3 = Theme.Ink(Color3.fromRGB(255, 235, 235))
				Description.TextTransparency = 0.60
				Description.ZIndex = titleLabel.ZIndex
				Description.Parent = row

				titleLabel:GetPropertyChangedSignal("Size"):Connect(Sync)
				titleLabel:GetPropertyChangedSignal("Position"):Connect(function()
					local Want = Showing and -9 or 0

					if titleLabel.Position.Y.Offset ~= Want or titleLabel.Position.Y.Scale ~= 0.5 then
						titleLabel.Position = UDim2.new(titleLabel.Position.X.Scale, titleLabel.Position.X.Offset, 0.5, Want)
					end

					Sync()
				end)

				row.Destroying:Connect(Theme.Listen(function()
					Description.TextColor3 = Theme.Ink(Color3.fromRGB(255, 235, 235))
					Description.TextTransparency = 0.60
				end))
			end

			if Description then
				Description.Visible = Showing
				Description.Text = Showing and (string.gsub(Text, "\n", " ")) or ""
			end

			titleLabel.Position = UDim2.new(titleLabel.Position.X.Scale, titleLabel.Position.X.Offset, 0.5, Showing and -9 or 0)
			row.Size = UDim2.new(row.Size.X.Scale, row.Size.X.Offset, 0, Showing and Rows.ActionRowDescribedHeight or BaseHeight)
			object.Offset = row.Size.Y.Offset
			Sync()
		end

		Apply()

		if object.SetDescription == nil then
			object.SetDescription = function(_, text)
				config.Description = text
				Apply()
			end
		end
	end


	Rows.GetSectionOptionFromActionHost = function(hostObject)
		if hostObject.References and hostObject.References["ActionLabel"] then
			return hostObject.ParentObject
		end

		local LabelObject = hostObject.ParentObject

		if LabelObject and LabelObject.ParentObject then
			return LabelObject.ParentObject
		end

		return nil
	end

	Rows.ResolveActionsLayoutOrder = function(hostObject, config, actionsFrame)
		if config.LayoutOrder then
			return config.LayoutOrder
		end

		local SectionOption = Rows.GetSectionOptionFromActionHost(hostObject)

		if SectionOption and SectionOption.AllocateActionsLayoutOrder then
			return SectionOption:AllocateActionsLayoutOrder()
		end

		local SectionObject = SectionOption and SectionOption.ParentObject

		if SectionObject and SectionObject.AllocateActionsLayoutOrder then
			return SectionObject:AllocateActionsLayoutOrder()
		end

		return #actionsFrame:GetChildren()
	end

	Rows.LockOverlayIsDescendant = function(instance, overlay)
		if not overlay then
			return false
		end

		return instance == overlay or instance:IsDescendantOf(overlay)
	end

	Rows.LockHostInputs = function(hostFrame, overlay, locked)
		if not hostFrame then
			return
		end

		local Descendants = hostFrame:GetDescendants()

		for index = 1, #Descendants do
			local Instance = Descendants[index]

			if Rows.LockOverlayIsDescendant(Instance, overlay) then
				continue
			end

			if Instance:IsA("TextBox") or Instance:IsA("GuiButton") then
				Helpers.SetGuiLocked(Instance, locked)
			end
		end
	end

	Rows.CreateLockOverlay = function(hostFrame, reasonText)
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
		Veil.BackgroundTransparency = 1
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

		local IsToggleHost = hostFrame and hostFrame.Name == "ActionToggle"

		local Badge = Instance.new("Frame")
		Badge.Name = "Badge"
		Badge.AutomaticSize = Enum.AutomaticSize.XY
		Badge.AnchorPoint = IsToggleHost and Vector2.new(1, 0.5) or Vector2.new(0.5, 0.5)
		Badge.BackgroundColor3 = Theme.Ink(Color3.new(1, 1, 1))
		Badge.BackgroundTransparency = 0.94
		Badge.BorderSizePixel = 0
		Badge.Position = IsToggleHost and UDim2.new(1, -(Rows.ActionRowTitleRightInset + Rows.ActionRowToggleControlWidth + 10), 0.5, 0) or UDim2.fromScale(0.5, 0.5)
		Badge.ZIndex = 3
		Badge.Parent = Overlay

		local BadgeCorner = Instance.new("UICorner")
		BadgeCorner.CornerRadius = UDim.new(0, 7)
		BadgeCorner.Parent = Badge

		local BadgeStroke = Instance.new("UIStroke")
		BadgeStroke.Color = Theme.Ink(Color3.new(1, 1, 1))
		BadgeStroke.Thickness = 1
		BadgeStroke.Transparency = 0.92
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
		Icon.Size = UDim2.fromOffset(11, 13)
		Icon.ZIndex = 4
		Icon.Parent = ContentRow

		-- Shackle: a tall pill outline. The body covers its lower half and leaves a clean arch.
		local Shackle = Instance.new("Frame")
		Shackle.Name = "Shackle"
		Shackle.AnchorPoint = Vector2.new(0.5, 0)
		Shackle.BackgroundTransparency = 1
		Shackle.BorderSizePixel = 0
		Shackle.Position = UDim2.new(0.5, 0, 0, 1)
		Shackle.Size = UDim2.fromOffset(5, 9)
		Shackle.ZIndex = 4
		Shackle.Parent = Icon

		local ShackleCorner = Instance.new("UICorner")
		ShackleCorner.CornerRadius = UDim.new(1, 0)
		ShackleCorner.Parent = Shackle

		local ShackleStroke = Instance.new("UIStroke")
		ShackleStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		ShackleStroke.Color = Theme.GetPalette().Text
		ShackleStroke.Thickness = 1.6
		ShackleStroke.Parent = Shackle

		local Body = Instance.new("Frame")
		Body.Name = "Body"
		Body.AnchorPoint = Vector2.new(0.5, 1)
		Body.BackgroundColor3 = Theme.GetPalette().Text
		Body.BorderSizePixel = 0
		Body.Position = UDim2.new(0.5, 0, 1, 0)
		Body.Size = UDim2.fromOffset(11, 7)
		Body.ZIndex = 5
		Body.Parent = Icon

		local BodyCorner = Instance.new("UICorner")
		BodyCorner.CornerRadius = UDim.new(0, 2)
		BodyCorner.Parent = Body

		local Keyhole = Instance.new("Frame")
		Keyhole.Name = "Keyhole"
		Keyhole.AnchorPoint = Vector2.new(0.5, 0.5)
		Keyhole.BackgroundColor3 = Color3.fromRGB(34, 26, 32)
		Keyhole.BorderSizePixel = 0
		Keyhole.Position = UDim2.fromScale(0.5, 0.5)
		Keyhole.Size = UDim2.fromOffset(2, 3)
		Keyhole.ZIndex = 6
		Keyhole.Parent = Body

		local KeyholeCorner = Instance.new("UICorner")
		KeyholeCorner.CornerRadius = UDim.new(1, 0)
		KeyholeCorner.Parent = Keyhole

		local ReasonLabel = Instance.new("TextLabel")
		ReasonLabel.Name = "Reason"
		ReasonLabel.LayoutOrder = 2
		ReasonLabel.AutomaticSize = Enum.AutomaticSize.XY
		ReasonLabel.BackgroundTransparency = 1
		ReasonLabel.FontFace = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal)
		ReasonLabel.Text = reasonText
		ReasonLabel.RichText = true
		ReasonLabel.TextColor3 = Theme.GetPalette().Text
		ReasonLabel.TextSize = 12
		ReasonLabel.ZIndex = 4
		ReasonLabel.Parent = ContentRow

		local ApplyLockTheme = function()
			local Palette = Theme.GetPalette()

			Veil.BackgroundColor3 = Palette.Control
			if Theme.IsGlass() then
				Badge.BackgroundColor3 = Theme.Ink(Color3.new(1, 1, 1))
				Badge.BackgroundTransparency = 0.94
				BadgeStroke.Color = Theme.Ink(Color3.new(1, 1, 1))
				BadgeStroke.Transparency = 0.92
			else
				Badge.BackgroundColor3 = Palette.Popover or Palette.Section
				Badge.BackgroundTransparency = 0.18
				BadgeStroke.Color = Palette.SectionStroke
				BadgeStroke.Transparency = 0.5
			end
			ShackleStroke.Color = Theme.Ink(Color3.fromRGB(255, 235, 235))
			ShackleStroke.Transparency = 0.25
			Body.BackgroundColor3 = Theme.Ink(Color3.fromRGB(255, 235, 235))
			Body.BackgroundTransparency = 0.25
			ReasonLabel.TextColor3 = Theme.Ink(Color3.fromRGB(255, 235, 235))
			ReasonLabel.TextTransparency = 0.32
		end

		local DisconnectLockTheme = Theme.Listen(ApplyLockTheme)

		Overlay.Destroying:Connect(DisconnectLockTheme)

		return Overlay, ReasonLabel
	end

	Rows.AttachActionLock = function(object, config, titleLabel, getInteractables, hostFrame)
		Rows.ApplyActionLockConfig(config)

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

			LockOverlay, LockReasonLabel = Rows.CreateLockOverlay(hostFrame, Reason)
		end

		object.UpdateLockState = function(self)
			local locked = config.Locked == true
			local instances = getInteractables()

			for index = 1, #instances do
				Helpers.SetGuiLocked(instances[index], locked)
			end

			if locked and hostFrame then
				EnsureLockOverlay()
			end

			if LockOverlay then
				LockOverlay.Visible = locked
			end

			Rows.LockHostInputs(hostFrame, LockOverlay, locked)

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
	
	-- hooks (optional): Begin() runs before the drag reads the start position, End() after it ends.
	-- Slop is how far the pointer must go before gui moves; hooks.Moved is true once it has.
	Rows.StartDragEvent = function(gui, inputBox, callback, hooks)
		local Start
		local ObjectPosition
		local PendingPosition
		local DragRenderConnection

		local StopDragRender = function()
			if not DragRenderConnection then
				PendingPosition = nil
				return
			end

			DragRenderConnection:Disconnect()
			DragRenderConnection = nil
			PendingPosition = nil
		end

		-- Multiple pointer samples in one frame only need one window position update.
		local ApplyDragPosition = function()
			if not PendingPosition then
				return
			end

			if not Start or not ObjectPosition then
				PendingPosition = nil
				return
			end

			if not gui.Parent then
				StopDragRender()
				return
			end

			local Pointer = PendingPosition
			PendingPosition = nil
			local Delta = Pointer - Start

			if Delta.X == 0 and Delta.Y == 0 then
				return
			end

			if hooks and hooks.Slop and not hooks.Moved then
				if Delta.Magnitude <= hooks.Slop then
					return
				end

				hooks.Moved = true
			end

			gui.Position = UDim2.new(
				ObjectPosition.X.Scale,
				ObjectPosition.X.Offset + Delta.X,
				ObjectPosition.Y.Scale,
				ObjectPosition.Y.Offset + Delta.Y
			)
		end

		gui.Destroying:Connect(StopDragRender)
	
		return DragEvent(inputBox, function(isDragging, x, y)
			if callback then
				callback(isDragging, x, y)
			end

			if not callback and Theme.IsFullMax() then
				StopDragRender()
				Start = nil
				ObjectPosition = nil

				return
			end
	
			if isDragging then
				if not Start then
					if hooks and hooks.Begin then
						hooks.Begin()
					end

					Start = Vector2.new(x, y)
					ObjectPosition = gui.Position
				end

				PendingPosition = Vector2.new(x, y)

				if not DragRenderConnection then
					DragRenderConnection = RunService.RenderStepped:Connect(ApplyDragPosition)
				end

				return
			end

			local WasDragging = Start ~= nil

			PendingPosition = Vector2.new(x, y)
			ApplyDragPosition()
			StopDragRender()
			Start = nil
			ObjectPosition = nil

			if WasDragging and hooks and hooks.End then
				hooks.End()
			end
		end)
	end
	
	Rows.CreateSignal = function()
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

	Library.__index = Library
	Library.OnWindowVisibilityChanged = Rows.CreateSignal()

	local AccentColor = function()
		return Theme.GetAccent()
	end

	Helpers.AccentHover = function()
		return AccentColor():Lerp(Color3.new(1, 1, 1), 0.16)
	end

	local AccentSecond = function()
		local End = Theme.GetPalette().AccentEnd

		return End and AccentColor():Lerp(End, 0.42) or AccentColor():Lerp(Color3.new(1, 1, 1), 0.18)
	end

	Helpers.Fade = function(color)
		local End = Theme.GetPalette().AccentEnd

		return End and ColorSequence.new(color, color:Lerp(End, 0.42)) or ColorSequence.new(color)
	end

	local AccentGradient = function()
		return Helpers.Fade(AccentColor())
	end

	Helpers.AccentGradient = AccentGradient

	Helpers.PaintOnAccent = function(item, property)
		local Paint = function()
			item[property] = Theme.OnAccent()
		end

		Paint()
		item:SetAttribute("ThemeFixed", true)
		item.Destroying:Connect(Theme.Listen(Paint))
	end

	-- Acrylic (2026-12-15): blurs the 3D world behind a window, like the mockup's backdrop blur.
	-- Thin glass plates sit a hair in front of the camera, cut to the window's rounded shape, and a
	-- near-only depth-of-field effect blurs what is seen through them. Roblox cannot blur other GUI,
	-- only the world. Glass needs a graphics level that renders the Glass material.
	Helpers.Acrylic = {}

	do
		local GuiService = game:GetService("GuiService")
		local Lighting = game:GetService("Lighting")
		-- Linh: don't bring this closer, the blur flickers when you're far from the map center
		local PlateDistance = 0.4
		local CornerSlices = 4
		local Effect = nil
		local Users = 0
		local Muted = {}
		local Serial = 0
		-- Roblox merges every enabled depth-of-field effect into one pass. A game effect left on
		-- next to ours (Fisch switches its own back on) blurred the whole scene, also with the
		-- window minimized. So while the blur shows, the other effects in Lighting and the camera
		-- are kept off, checked every frame, and they come back as soon as nothing is blurred.
		local Watch = {
			List = {},
			Links = {},
			Camera = nil,
			Showing = false,
		}

		Watch.Add = function(child)
			if child ~= Effect and child:IsA("DepthOfFieldEffect") then
				Watch.List[child] = true
			end
		end

		Watch.Stop = function()
			for index = 1, #Watch.Links do
				Watch.Links[index]:Disconnect()
			end

			table.clear(Watch.Links)
			table.clear(Watch.List)
			Watch.Camera = nil
		end

		Watch.Start = function()
			Watch.Stop()
			Watch.Camera = workspace.CurrentCamera

			for _, Holder in { Lighting, Watch.Camera } do
				for _, Child in Holder:GetChildren() do
					Watch.Add(Child)
				end

				Watch.Links[#Watch.Links + 1] = Holder.ChildAdded:Connect(Watch.Add)
			end
		end

		-- Switches the other effects off (again, if the game turned one back on) and notes them.
		-- Effects named NativeAcrylic belong to another load of this library and are left alone.
		local MuteOtherBlur = function()
			if workspace.CurrentCamera ~= Watch.Camera then
				Watch.Start()
			end

			for Child in Watch.List do
				local Parent = Child.Parent

				if Parent ~= Lighting and Parent ~= Watch.Camera then
					Watch.List[Child] = nil
				elseif Child.Enabled and Child.Name ~= "NativeAcrylic" then
					Muted[Child] = true
					Child.Enabled = false
				end
			end
		end

		local RestoreOtherBlur = function()
			for Child in Muted do
				if Child.Parent then
					Child.Enabled = true
				end
			end

			table.clear(Muted)
		end

		-- Near-only blur: the plates sit 0.5 studs out, in front of the focus at 2, and
		-- nothing past 1 stud is touched. Off until a surface actually blurs.
		local MakeEffect = function(camera)
			Effect = Instance.new("DepthOfFieldEffect")
			Effect.Name = "NativeAcrylic"
			Effect.Enabled = false
			Effect.FarIntensity = 0
			Effect.FocusDistance = 2
			Effect.InFocusRadius = 1
			Effect.NearIntensity = 0
			Effect.Parent = camera
			Watch.Showing = false
		end

		local Acquire = function()
			Users += 1

			if not Effect or not Effect.Parent then
				MakeEffect(workspace.CurrentCamera)
			end
		end

		local Release = function()
			Users = math.max(0, Users - 1)

			if Users > 0 then
				return
			end

			if Effect then
				Effect:Destroy()
				Effect = nil
			end

			Watch.Showing = false
			RestoreOtherBlur()
			Watch.Stop()
		end

		local MakePlate = function()
			local Part = Instance.new("Part")
			Part.Name = "NativeAcrylic"
			Part.Color = Color3.new(0, 0, 0)
			Part.Material = Enum.Material.Glass
			Part.Size = Vector3.new(1, 1, 0)
			Part.Anchored = true
			Part.CanCollide = false
			Part.CanQuery = false
			Part.CanTouch = false
			Part.CastShadow = false
			Part.Locked = true
			Part.Transparency = 0.98

			local Mesh = Instance.new("SpecialMesh")
			Mesh.MeshType = Enum.MeshType.Brick
			Mesh.Offset = Vector3.new(0, 0, -0.000001)
			Mesh.Parent = Part

			local Plate = {
				Part = Part,
				Mesh = Mesh,
				Dead = false,
			}

			-- A game that clears the camera destroys the plates too; the next frame makes new ones.
			Part.Destroying:Connect(function()
				Plate.Dead = true
			end)

			return Plate
		end

		-- Screen rectangles that cover a rounded rectangle: one middle band, then thin slices that
		-- step in along each corner arc. Neighbours overlap by a pixel so no sharp seam shows.
		local CoverRects = function(x, y, w, h, radius)
			local R = math.clamp(radius, 0, math.min(w, h) / 2)

			if R < 2 then
				return { { x, y, w, h } }
			end

			local Rects = { { x, y + R - 1, w, h - R * 2 + 2 } }
			local Step = R / CornerSlices

			for index = 0, CornerSlices - 1 do
				local Top = index * Step
				local Rise = R - (Top + Step * 0.5)
				local Inset = R - math.sqrt(math.max(0, R * R - Rise * Rise))

				Rects[#Rects + 1] = { x + Inset, y + Top, w - Inset * 2, Step + 1 }
				Rects[#Rects + 1] = { x + Inset, y + h - Top - Step - 1, w - Inset * 2, Step + 1 }
			end

			return Rects
		end

		-- How strong each attached surface wants the blur this frame (0 to 1). There is one shared
		-- depth-of-field effect, so it runs at the strongest request.
		local Strengths = {}

		local ApplyStrength = function()
			if not Effect then
				return
			end

			local Strongest = 0

			for _, Value in Strengths do
				if Value > Strongest then
					Strongest = Value
				end
			end

			if Strongest > 0 then
				-- every frame, before the scene draws: the game may have switched its own back on
				MuteOtherBlur()

				if not Watch.Showing then
					Watch.Showing = true
					Effect.FocusDistance = 2
					Effect.InFocusRadius = 1
					Effect.FarIntensity = 0
					Effect.Enabled = true
				end
			elseif Watch.Showing then
				-- nothing is blurred: ours goes off and the game's own come back right away
				Watch.Showing = false
				Effect.Enabled = false
				RestoreOtherBlur()
			end

			if Effect.NearIntensity ~= Strongest then
				Effect.NearIntensity = Strongest
			end
		end

		-- True while the surface and every frame above it are visible and its ScreenGui is on.
		local OnScreen = function(gui)
			local Node = gui

			while Node do
				if Node:IsA("LayerCollector") then
					return Node.Enabled
				end

				if Node:IsA("GuiObject") and not Node.Visible then
					return false
				end

				Node = Node.Parent
			end

			return false
		end

		-- Render step names must differ between loads of the library. With plain "NativeAcrylic1",
		-- re-running a script made the old window's teardown unbind the new window's step, and the
		-- blur stopped following the window when it was dragged.
		local LoadTag = string.sub(HttpService:GenerateGUID(false), 1, 8)

		-- Glass mirrors the sky, and a plate facing the camera mirrors what is straight behind the
		-- camera, so with the sun (or moon) behind it a white disc showed in the blur. When that
		-- reflection would land on the surface, the plates tilt about the camera's right axis. The
		-- reflection then swings by twice the tilt, off the screen. Tilted plates are cut into thin
		-- strips so their outline still matches the surface.
		local GlintTilt = math.rad(35)
		local StripHeight = 14

		local EaseOut = function(t)
			return 1 - (1 - t) * (1 - t)
		end

		-- Screen point where plates tilted by `tilt` show the reflection of light direction `light`,
		-- or nil when that reflection is behind the camera.
		local GlintPoint = function(camera, light, tilt)
			local Cf = camera.CFrame
			local Normal = tilt == 0 and Cf.ZVector or (Cf * CFrame.Angles(tilt, 0, 0)).ZVector
			local View = light - 2 * light:Dot(Normal) * Normal

			if View:Dot(Cf.LookVector) <= 0.05 then
				return nil
			end

			local Point = camera:WorldToViewportPoint(Cf.Position + View)

			return Point.X, Point.Y
		end

		local GlintNear = function(camera, tilt, pos, size, margin, sun, moon)
			for index = 1, 2 do
				local Light = index == 1 and sun or moon

				-- a light under the horizon is not drawn in the sky, so glass cannot mirror it
				if Light.Y > -0.1 then
					local X, Y = GlintPoint(camera, Light, tilt)

					if X and X > pos.X - margin and Y > pos.Y - margin and X < pos.X + size.X + margin and Y < pos.Y + size.Y + margin then
						return true
					end
				end
			end

			return false
		end

		-- Pixels the plates are pulled in from the window edge. The near blur spreads a little past
		-- whatever it blurs, so this keeps the soft edge inside the window instead of around it.
		-- nil = automatic (0.8% of the screen height, about 8 px at 1080p).
		Helpers.Acrylic.Inset = nil

		Helpers.Acrylic.Attach = function(gui, radiusOf)
			Serial += 1

			local BindName = "NativeAcrylic_" .. LoadTag .. "_" .. Serial
			-- A window (CanvasGroup) blurs as much as it is opaque, so its blur fades in and out with
			-- the window's own fade instead of on a timer of its own that lagged behind.
			local Follow = gui:IsA("CanvasGroup")
			local Plates = {}
			local MoveParts, MoveOffsets, MoveTargets = {}, {}, {}
			local Wanted = false
			local Bound = false
			local Dead = false
			local FadeToken = 0
			local Level, LevelFrom, LevelTo, LevelStart, LevelTime = 0, 0, 0, 0, 0
			local Tilt = 0
			local PlateAlpha = 0.98
			local LastCf, LastPos, LastSize, LastView, LastFov, LastRadius, LastTilt, LastBoard = nil, nil, nil, nil, nil, nil, nil, nil
			local Handle = {
				Shared = Helpers.Acrylic,
			}
			local Unbind = nil

			-- AbsolutePosition is measured from under Roblox's top bar in every ScreenGui (also ones
			-- that ignore the inset), and the plates are placed in viewport space, so add the inset.
			local ScreenOffset = function()
				return (GuiService:GetGuiInset())
			end

			-- A panel on a part in the world (the 3D Home): where its gui pixels land on screen, and how
			-- many of them make one screen pixel. nil for a panel in a ScreenGui.
			local BoardOf = function(camera)
				local Surface = gui:FindFirstAncestorWhichIsA("SurfaceGui")
				local Part = Surface and Surface.Adornee

				if not Part then
					return nil
				end

				local Frame, Size, Canvas = Part.CFrame, Part.Size, Surface.CanvasSize
				local Cf = camera.CFrame
				local Eye, Look, Near = Cf.Position, Cf.LookVector, -camera.NearPlaneZ
				local Corner = Frame * Vector3.new(-Size.X / 2, Size.Y / 2, 0)
				local Across, Down = Frame.XVector * (Size.X / Canvas.X), Frame.YVector * (-Size.Y / Canvas.Y)
				local Point = function(x, y)
					return Corner + Across * x + Down * y
				end

				local From, To = gui.AbsolutePosition, gui.AbsolutePosition + gui.AbsoluteSize
				local First, Last = camera:WorldToViewportPoint(Point(From.X, From.Y)), camera:WorldToViewportPoint(Point(To.X, To.Y))

				return {
					Frame = Frame,
					Depth = function(x, y)
						return (Point(x, y) - Eye):Dot(Look)
					end,
					-- the same ray ViewportPointToRay gives, without a call for every corner of every plate
					RayAt = function(x, y)
						local Direction = (Point(x, y) - Eye).Unit

						return Eye + Direction * (Near / Direction:Dot(Look)), Direction
					end,
					Pos = Vector2.new(First.X, First.Y),
					Size = Vector2.new(Last.X - First.X, Last.Y - First.Y),
					Zoom = gui.AbsoluteSize.X / math.max(1, Last.X - First.X),
				}
			end

			local HidePlates = function()
				for index = 1, #Plates do
					local Plate = Plates[index]

					-- a destroyed part's Parent is locked; setting it would throw
					if not Plate.Dead then
						Plate.Part.Parent = nil
					end
				end

				LastCf = nil
			end

			-- Level eases from where it is to `target` over `duration`, starting after `delay`.
			local SetLevel = function(target, duration, delay)
				LevelFrom = Level
				LevelTo = target
				LevelStart = os.clock() + (delay or 0)
				LevelTime = duration

				if duration <= 0 and not delay then
					Level = target
				end
			end

			local StepLevel = function()
				if Level == LevelTo and LevelFrom == LevelTo then
					return
				end

				local Alpha = 1

				if LevelTime > 0 then
					Alpha = math.clamp((os.clock() - LevelStart) / LevelTime, 0, 1)
				elseif os.clock() < LevelStart then
					Alpha = 0
				end

				Level = LevelFrom + (LevelTo - LevelFrom) * EaseOut(Alpha)

				if Alpha >= 1 then
					Level = LevelTo
					LevelFrom = LevelTo
				end
			end

			local ChooseTilt = function(camera, pos, size, sun, moon)
				local Margin = camera.ViewportSize.Y * 0.12

				-- Flat unless the reflection would show on the surface. A tilt stays until the flat
				-- reflection is clearly away again, so the plates do not flip at the edge.
				if not GlintNear(camera, 0, pos, size, Tilt == 0 and Margin or Margin * 1.6, sun, moon) then
					return 0
				end

				if Tilt ~= 0 and not GlintNear(camera, Tilt, pos, size, Margin, sun, moon) then
					return Tilt
				end

				if not GlintNear(camera, GlintTilt, pos, size, Margin, sun, moon) then
					return GlintTilt
				end

				if not GlintNear(camera, -GlintTilt, pos, size, Margin, sun, moon) then
					return -GlintTilt
				end

				return Tilt ~= 0 and Tilt or GlintTilt
			end

			local MovePlates = function(cf)
				for index = 1, #MoveParts do
					MoveTargets[index] = cf * MoveOffsets[index]
				end

				workspace:BulkMoveTo(MoveParts, MoveTargets, Enum.BulkMoveMode.FireCFrameChanged)
			end

			local AnyPlateDead = function()
				for index = 1, #MoveParts do
					if Plates[index].Dead then
						return true
					end
				end

				return false
			end

			-- One plate per screen rectangle, a hair in front of the camera. Tilted plates are cut
			-- into strips: each strip's corners sit on the rays through its screen corners, so up
			-- close a tilted strip still covers exactly its rectangle.
			-- On a board the rectangles are gui pixels on the part, and the rays go through the part.
			local PlaceRects = function(camera, rects, tilt, board)
				local Cf = board and board.Frame or CFrame.identity
				local Slice = StripHeight * (board and board.Zoom or 1)
				local Right = Cf.XVector
				local Normal = tilt == 0 and Cf.ZVector or (Cf * CFrame.Angles(tilt, 0, 0)).ZVector
				local Up = Normal:Cross(Right)
				local Count = 0

				-- where the ray through x, y starts, and its direction
				local View = camera.ViewportSize
				local Tall = math.tan(math.rad(camera.FieldOfView) / 2)
				local Wide = Tall * View.X / View.Y
				local Near = camera.NearPlaneZ

				local RayAt = board and board.RayAt or function(x, y)
					local Direction = Vector3.new((x / View.X * 2 - 1) * Wide, (1 - y / View.Y * 2) * Tall, -1)

					return Direction * -Near, Direction.Unit
				end

				local Hit = function(x, y, origin)
					local Start, Direction = RayAt(x, y)
					local Facing = Direction:Dot(Normal)

					-- the ray runs (almost) along the plate; leave that strip out
					if Facing > -0.2 then
						return nil
					end

					return Start + Direction * ((origin - Start):Dot(Normal) / Facing)
				end

				for index = 1, #rects do
					local Rect = rects[index]
					local X, Y, W, H = Rect[1], Rect[2], Rect[3], Rect[4]
					local Pieces = tilt == 0 and 1 or math.max(1, math.ceil(H / Slice))
					local PieceHeight = H / Pieces

					for piece = 0, Pieces - 1 do
						local Top = Y + piece * PieceHeight
						-- neighbouring strips overlap by a pixel so no seam shows
						local Bottom = Top + PieceHeight + ((piece < Pieces - 1) and 1 or 0)
						local MidX = X + W * 0.5
						local MidY = (Top + Bottom) * 0.5
						local NearX = MidX

						-- measured from the edge nearest the camera, or the camera's near plane cuts it off
						if board then
							NearX = board.Depth(X, MidY) < board.Depth(X + W, MidY) and X or X + W
						end

						local Start, Direction = RayAt(NearX, MidY)
						local Origin = Start + Direction * PlateDistance
						local PTop = Hit(MidX, Top, Origin)
						local PBottom = Hit(MidX, Bottom, Origin)
						local PLeft = Hit(X, MidY, Origin)
						local PRight = Hit(X + W, MidY, Origin)

						if PTop and PBottom and PLeft and PRight then
							Count += 1

							local Plate = Plates[Count]

							if not Plate or Plate.Dead then
								Plate = MakePlate()
								Plate.Part.Transparency = PlateAlpha
								Plates[Count] = Plate
							end

							local Scale = Vector3.new(math.abs((PRight - PLeft):Dot(Right)), math.abs((PTop - PBottom):Dot(Up)), 0)

							MoveParts[Count] = Plate.Part
							MoveOffsets[Count] = CFrame.fromMatrix((PTop + PBottom) * 0.5, Right, Up, Normal)

							-- a moving camera moves the plates and keeps their size
							if not Plate.Scale or not Plate.Scale:FuzzyEq(Scale, 0.000001) then
								Plate.Scale = Scale
								Plate.Mesh.Scale = Scale
							end

							if Plate.Part.Parent ~= camera then
								Plate.Part.Parent = camera
							end
						end
					end
				end

				for index = Count + 1, #Plates do
					if not Plates[index].Dead then
						Plates[index].Part.Parent = nil
					end

					MoveParts[index], MoveOffsets[index], MoveTargets[index] = nil, nil, nil
				end

				MovePlates(board and CFrame.identity or camera.CFrame)
			end

			local Render = function()
				local Camera = workspace.CurrentCamera

				if not gui.Parent then
					Handle.Destroy()
					return
				end

				if not Camera then
					return
				end

				if Effect and not Effect.Parent then
					-- removed or destroyed by something else: make a fresh one
					MakeEffect(Camera)
				elseif Effect and Effect.Parent ~= Camera then
					Effect.Parent = Camera
				end

				StepLevel()

				local Strength = Level

				-- Hidden (also by a parent frame or its ScreenGui) or Acrylic switched off: no blur
				-- this frame, instead of fading out after the surface is already gone.
				if not Theme.GetBlur() or not OnScreen(gui) then
					Strength = 0
				elseif Follow then
					Strength *= 1 - gui.GroupTransparency
				end

				Strength = math.clamp(Strength, 0, 1)
				Strengths[Handle] = Strength
				ApplyStrength()

				if Strength <= 0.002 then
					if not Wanted then
						Unbind()
						return
					end

					-- nothing to blur right now; the plates come back when the surface shows
					local First = Plates[1]

					if First and First.Part.Parent then
						HidePlates()
					end

					return
				end

				-- The glass fades with the blur; fully clear plates draw nothing at all.
				local Alpha = Strength <= 0.002 and 1 or 1 - 0.02 * Strength

				if math.abs(Alpha - PlateAlpha) > 0.0001 then
					PlateAlpha = Alpha

					for index = 1, #Plates do
						Plates[index].Part.Transparency = Alpha
					end
				end

				local Inset = Handle.Inset or Helpers.Acrylic.Inset or math.max(4, math.floor(Camera.ViewportSize.Y * 0.008 + 0.5))
				local Board = BoardOf(Camera)

				if Board then
					Inset *= Board.Zoom
				end

				local Pos = gui.AbsolutePosition + (Board and Vector2.zero or ScreenOffset()) + Vector2.new(Inset, Inset)
				local Size = gui.AbsoluteSize - Vector2.new(Inset * 2, Inset * 2)
				local Radius = math.max(0, (radiusOf and radiusOf() or 0) - Inset)
				local Cf = Camera.CFrame
				local View = Camera.ViewportSize
				local Fov = Camera.FieldOfView
				local First = Plates[1]

				if Size.X < 2 or Size.Y < 2 then
					HidePlates()
					return
				end

				local Frame = Board and Board.Frame
				local NextTilt = ChooseTilt(Camera, Board and Board.Pos or Pos, Board and Board.Size or Size, Lighting:GetSunDirection(), Lighting:GetMoonDirection())

				if NextTilt == LastTilt and Pos == LastPos and Size == LastSize and View == LastView and Fov == LastFov and Radius == LastRadius and Frame == LastBoard and First and First.Part.Parent == Camera then
					if Cf == LastCf then
						return
					end

					if not Board and not AnyPlateDead() then
						LastCf = Cf
						MovePlates(Cf)
						return
					end
				end

				Tilt = NextTilt
				LastCf, LastPos, LastSize, LastView, LastFov, LastRadius, LastTilt, LastBoard = Cf, Pos, Size, View, Fov, Radius, NextTilt, Frame

				PlaceRects(Camera, CoverRects(Pos.X, Pos.Y, Size.X, Size.Y, Radius), NextTilt, Board)
			end

			local Bind = function()
				if Bound then
					return
				end

				Bound = true
				Acquire()
				-- After every other render step: a camera moved later (shake, a game's own camera
				-- script) would leave the plates behind it, and the blur would drop out that frame.
				-- The 3D Home moves its panels at Last + 1.
				RunService:BindToRenderStep(BindName, Enum.RenderPriority.Last.Value + 2, Render)
				Render()
			end

			Unbind = function()
				if not Bound then
					return
				end

				Bound = false
				pcall(RunService.UnbindFromRenderStep, RunService, BindName)
				Strengths[Handle] = nil
				ApplyStrength()
				HidePlates()
				Release()
			end

			local ClearPlates = function()
				for index = 1, #Plates do
					if not Plates[index].Dead then
						Plates[index].Part:Destroy()
					end
				end

				table.clear(Plates)
				table.clear(MoveParts)
				table.clear(MoveOffsets)
				table.clear(MoveTargets)
			end

			local StopImmediately = function()
				FadeToken += 1
				Unbind()
				ClearPlates()
			end

			-- On: the plates follow the surface and the blur comes up with it. Off: the blur goes
			-- down first, then the plates go, so it never pops in or out. An explicit disable does
			-- not fade: nothing acrylic stays bound or parented after the setting is off.
			local SetActive = function(on, immediate)
				on = on == true and not Dead

				if on == Wanted then
					if not on and (immediate or Bound or #Plates > 0) then
						if immediate or not Theme.GetBlur() then
							StopImmediately()
						end
					end

					return
				end

				Wanted = on
				FadeToken += 1

				local Token = FadeToken

				if on then
					-- a window's blur rides on the window's own fade-in
					SetLevel(1, Follow and 0 or 0.3)
					Bind()
				else
					if immediate or not Theme.GetBlur() then
						SetLevel(0, 0)
						StopImmediately()
						return
					end

					-- A closing window is see-through in 0.16s and the blur goes with it. The level
					-- only matters when the blur is switched off on a window that stays open.
					if Follow then
						SetLevel(0, 0.25, 0.2)
					else
						SetLevel(0, 0.18)
					end

					task.delay(0.7, function()
						if Token == FadeToken and not Wanted then
							Unbind()
						end
					end)
				end
			end

			Handle.SetEnabled = SetActive

			Handle.IsActive = function()
				return Wanted
			end

			Handle.Destroy = function()
				if Dead then
					return
				end

				Dead = true
				Wanted = false
				FadeToken += 1
				Unbind()
				ClearPlates()
			end

			return Handle
		end
	end

	-- Soft radial glow from one image (a smooth radial falloff), tinted and stretched to an ellipse.
	-- Same call shape as before; returns update(color, visible, alpha) and the image.
	Helpers.GlowImage = ResolveAsset("rbxassetid://8992230677")

	Helpers.CreateRadialGlow = function(parent, posUDim, diameterX, diameterY, color, maxAlpha, steps, zIndex)
		local Glow = Instance.new("ImageLabel")
		Glow.Name = "RadialGlow"
		Glow.Active = false
		Glow.AnchorPoint = Vector2.new(0.5, 0.5)
		Glow.BackgroundTransparency = 1
		Glow.BorderSizePixel = 0
		Glow.Image = Helpers.GlowImage
		Glow.ImageColor3 = color
		Glow.ImageTransparency = 1 - math.clamp(maxAlpha or 0.4, 0, 1)
		Glow.Position = posUDim
		Glow.Size = UDim2.fromOffset(diameterX, diameterY)
		Glow.ZIndex = zIndex or 0
		Glow:SetAttribute("ThemeFixed", true)
		Glow.Parent = parent

		return function(nextColor, visible, nextAlpha)
			if nextColor then
				Glow.ImageColor3 = nextColor
			end

			if visible ~= nil then
				Glow.Visible = visible
			end

			if nextAlpha then
				Glow.ImageTransparency = 1 - math.clamp(nextAlpha, 0, 1)
			end
		end, Glow
	end

	Helpers.CreateSoftGlow = function()
		return function() end
	end
	local ControlColor = function()
		return Theme.GetPalette().Control
	end

	Helpers.TabWash = function()
		return Theme.GetPalette().Page:Lerp(Theme.Ink(Color3.new(1, 1, 1)), 0.78)
	end

	-- Theme.Listen tied to a node: the listener is removed when the node is destroyed (Library.Destroy
	-- calls :Disconnect() on everything in node.Signals). Uses the node's own Signals list, creating it
	-- when the node has none yet, so it never lands in a parent's list through the metatable.
	local ThemeListenFor = function(object, callback)
		local Stop = Theme.Listen(callback)
		local Signals = rawget(object, "Signals")

		if not Signals then
			Signals = {}
			object.Signals = Signals
		end

		Signals[#Signals + 1] = { Disconnect = Stop }

		return Stop
	end

	Library.new = function()
		local Object = setmetatable({}, Library)
		Object.__index = Object

		Object.Windows = {}
		-- Destroy walks these on every node; the root has none of its own otherwise
		Object.Signals = {}
		Object.References = {}
		Object.Threads = {}

		return Object
	end
	
	Library.CreateWindow = function(self, config)
		Rows.InlineDescriptionsEnabled = not (type(config) == "table" and config.InlineDescriptions == false)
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

			if config.HoverCursor ~= true then
				Theme.GuardCursor(References["ScreenGui"])
			end
			do
				References["Notifications"].Active = false
				References["Notifications"].AnchorPoint = Vector2.new(1, 0)
				References["Notifications"].BackgroundColor3 = Color3.fromRGB(31.000001952052116, 35.00000171363354, 43.00000123679638)
				References["Notifications"].BackgroundTransparency = 1
				References["Notifications"].BorderColor3 = Color3.fromRGB(0, 0, 0)
				References["Notifications"].BorderSizePixel = 0
				References["Notifications"].Size = UDim2.new(0, 290, 1, -48)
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
						References["UIStroke_17"].Color = Theme.Ink(Color3.fromRGB(255, 255, 255))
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
						References["TextLabel_15"].FontFace = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.ExtraBold, Enum.FontStyle.Normal)
						References["TextLabel_15"].FontSize = Enum.FontSize.Size14
						References["TextLabel_15"].LineHeight = 1.25
						References["TextLabel_15"].Text = "      dont think we found the pet, maybe its somewhere else?"
						References["TextLabel_15"].TextColor3 = Theme.Ink(Color3.fromRGB(243.00000071525574, 245.00000059604645, 247.00000047683716))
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
					References["Navigation"].Size = UDim2.new(0, 205, 1, 0)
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
							References["BrandText"].FontFace = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.ExtraBold, Enum.FontStyle.Normal)
							References["BrandText"].FontSize = Enum.FontSize.Size18
							References["BrandText"].Text = config.BrandText or "NATIVE"
							References["BrandText"].RichText = true
							References["BrandText"].TextColor3 = Theme.Ink(Color3.fromRGB(243.00000071525574, 245.00000059604645, 247.00000047683716))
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
							References["VersionText"].FontFace = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.ExtraBold, Enum.FontStyle.Normal)
							References["VersionText"].FontSize = Enum.FontSize.Size18
							References["VersionText"].Text = config.VersionText or "v1.0.0"
							References["VersionText"].RichText = true
							References["VersionText"].TextColor3 = Theme.Ink(Color3.fromRGB(243.00000071525574, 245.00000059604645, 247.00000047683716))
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
							References["ImageLabel_14"].ImageColor3 = Theme.Ink(Color3.fromRGB(255, 255, 255))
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
								References["TextBox"].FontFace = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.SemiBold, Enum.FontStyle.Normal)
								References["TextBox"].FontSize = Enum.FontSize.Size14
								References["TextBox"].PlaceholderColor3 = Theme.GetPalette().Muted
								References["TextBox"].PlaceholderText = "Search..."
								References["TextBox"].Text = ""
								References["TextBox"].TextColor3 = Theme.Ink(Color3.fromRGB(255, 255, 255))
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
								References["UICorner_2"].CornerRadius = UDim.new(0, 13)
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

							ThemeListenFor(Object, function()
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
							References["ScrollingFrame"].ElasticBehavior = Enum.ElasticBehavior.Never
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
								References["SettingsLabel"].FontFace = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.SemiBold, Enum.FontStyle.Normal)
								References["SettingsLabel"].Text = "Settings"
								References["SettingsLabel"].TextSize = 16
								References["SettingsLabel"].TextScaled = true
								References["SettingsLabel"].TextXAlignment = Enum.TextXAlignment.Left
								References["SettingsLabel"].TextColor3 = Theme.Ink(Color3.fromRGB(243, 245, 247))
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
					References["Page"].Position = UDim2.new(0, 205, 0, 0)
					References["Page"].Size = UDim2.new(1, -205, 1, 0)
					References["Page"].Name = "Page" -- Frame
					References["Page"].Parent = References["CanvasGroup"] -- StarterGui.ScreenGui.CanvasGroup.Page
					do
						References["ScrollingFrame_2"].AutomaticCanvasSize = Enum.AutomaticSize.Y
						References["ScrollingFrame_2"].CanvasSize = UDim2.new(0, 0, 0, 0)
						-- not Always: a touch overscroll left a gap above the sections, on the next tab too
						References["ScrollingFrame_2"].ElasticBehavior = Enum.ElasticBehavior.Never
						References["ScrollingFrame_2"].ScrollBarThickness = 3
						References["ScrollingFrame_2"].ScrollBarImageColor3 = Theme.Ink(Color3.fromRGB(255, 255, 255))
						References["ScrollingFrame_2"].ScrollBarImageTransparency = 0.86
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
				References["FloatingMaximize"].Visible = false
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
					References["UIStroke_16"].Color = Theme.Ink(Color3.fromRGB(255, 255, 255))
					References["UIStroke_16"].Thickness = 1
					References["UIStroke_16"].Transparency = 0.82
					References["UIStroke_16"].Parent = References["FloatingMaximize"] -- StarterGui.ScreenGui.FloatingMaximize.UIStroke

					ThemeListenFor(Object, function()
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

		-- Window body, title row, tab row, profile.
		local Shell = {}
		Shell.StatusBarHeight = 34
		local Canvas = References["CanvasGroup"]
		Shell.DesignHost = Instance.new("Frame")
		Shell.DesignHost.Name = "DesignHost"
		Shell.DesignHost.BackgroundTransparency = 1
		Shell.DesignHost.BorderSizePixel = 0
		Shell.DesignHost.Size = UDim2.fromOffset(Theme.GetWindowSize())
		Shell.DesignHost.Parent = Canvas
		Theme.AttachScale(Shell.DesignHost)
		Theme.BindFitWindow(Canvas)

		-- Resize grip (PC only): drag the bottom-right corner to resize the whole window. The top-left
		-- corner stays put. The size saves with the menu settings; double-click the grip for the default.
		do
			local Grip = Instance.new("TextButton")
			Grip.Name = "ResizeGrip"
			Grip.AutoButtonColor = false
			Grip.Text = ""
			Grip.BackgroundTransparency = 1
			Grip.AnchorPoint = Vector2.new(1, 1)
			Grip.Position = UDim2.new(1, -6, 1, -6)
			Grip.Size = UDim2.fromOffset(22, 22)
			Grip.ZIndex = 60
			Grip.Parent = Shell.DesignHost
			Object.ResizeGrip = Grip

			local GripLines = {}

			for index, length in { 12, 6 } do
				local Line = Instance.new("Frame")
				Line.Active = false
				Line.BorderSizePixel = 0
				Line.BackgroundColor3 = Theme.Ink(Color3.new(1, 1, 1))
				Line.BackgroundTransparency = 0.72
				Line.AnchorPoint = Vector2.new(0.5, 0.5)
				Line.Rotation = -45
				Line.Size = UDim2.fromOffset(length, 2)
				Line.Position = index == 1 and UDim2.fromOffset(13, 13) or UDim2.fromOffset(17, 17)
				Line.ZIndex = 61
				Line:SetAttribute("ThemeFixed", true)
				Line.Parent = Grip

				local LineCorner = Instance.new("UICorner")
				LineCorner.CornerRadius = UDim.new(1, 0)
				LineCorner.Parent = Line

				GripLines[index] = Line
			end

			local GripDrag = nil
			local GripHover = false
			local GripLastClick = 0

			local PaintGrip = function()
				Grip.Visible = UserInputService.MouseEnabled and not Theme.IsFullMax()

				for index = 1, #GripLines do
					GripLines[index].BackgroundColor3 = GripDrag and AccentColor() or Theme.Ink(Color3.new(1, 1, 1))
					SmoothTween(GripLines[index], EaseFast, {
						BackgroundTransparency = (GripDrag and 0.1) or (GripHover and 0.38) or 0.72,
					})
				end
			end

			Object.Signals[#Object.Signals + 1] = Grip.MouseEnter:Connect(function()
				GripHover = true
				PaintGrip()
			end)

			Object.Signals[#Object.Signals + 1] = Grip.MouseLeave:Connect(function()
				GripHover = false
				PaintGrip()
			end)

			Object.Signals[#Object.Signals + 1] = Grip.InputBegan:Connect(function(input)
				if input.UserInputType ~= Enum.UserInputType.MouseButton1 or Theme.IsFullMax() then
					return
				end

				if os.clock() - GripLastClick < 0.35 then
					GripLastClick = 0
					Theme.ResetWindowSize()
					return
				end

				GripLastClick = os.clock()

				local StartW, StartH = Theme.GetWindowSize()
				local Gui = Canvas.Parent
				local Origin = Gui and Gui:IsA("GuiBase2d") and Gui.AbsolutePosition or Vector2.zero

				GripDrag = {
					Mouse = Vector2.new(input.Position.X, input.Position.Y),
					W = StartW,
					H = StartH,
					TopLeft = Canvas.AbsolutePosition - Origin,
				}
				PaintGrip()
			end)

			Object.Signals[#Object.Signals + 1] = UserInputService.InputChanged:Connect(function(input)
				if not GripDrag or input.UserInputType ~= Enum.UserInputType.MouseMovement then
					return
				end

				local Scale = math.max(Theme.AppliedScale(), 0.01)
				local Delta = (Vector2.new(input.Position.X, input.Position.Y) - GripDrag.Mouse) / Scale
				local NextW, NextH = Theme.SetWindowSize(GripDrag.W + Delta.X, GripDrag.H + Delta.Y, false)

				Scale = math.max(Theme.AppliedScale(), 0.01)

				local PixelW = math.floor(NextW * Scale + 0.5)
				local PixelH = math.floor(NextH * Scale + 0.5)

				Canvas.Position = UDim2.fromOffset(
					GripDrag.TopLeft.X + Canvas.AnchorPoint.X * PixelW,
					GripDrag.TopLeft.Y + Canvas.AnchorPoint.Y * PixelH
				)
			end)

			Object.Signals[#Object.Signals + 1] = UserInputService.InputEnded:Connect(function(input)
				if not GripDrag or input.UserInputType ~= Enum.UserInputType.MouseButton1 then
					return
				end

				GripDrag = nil

				local FinalW, FinalH = Theme.GetWindowSize()

				Theme.SetWindowSize(FinalW, FinalH, true)
				PaintGrip()
			end)

			ThemeListenFor(Object, PaintGrip)
			PaintGrip()
		end

		Shell.Body = Instance.new("Frame")
		Shell.Body.Name = "Body"
		Shell.Body.BackgroundTransparency = 1
		Shell.Body.BorderSizePixel = 0
		Shell.Body.Position = UDim2.fromScale(0, 0)
		Shell.Body.Size = UDim2.fromScale(1, 1)
		Shell.Body.Parent = Shell.DesignHost

		References["Navigation"].Parent = Shell.Body
		References["Page"].Parent = Shell.Body
		References["UIListLayout_9"].Parent = Shell.Body

		Shell.PageScroll = References["ScrollingFrame_2"]

		-- Page content sits in its own group so switching tabs can fade it in.
		Shell.PageFade = Instance.new("CanvasGroup")
		Shell.PageFade.Name = "PageFade"
		Shell.PageFade.BackgroundTransparency = 1
		Shell.PageFade.BorderSizePixel = 0
		Shell.PageFade.Size = UDim2.fromScale(1, 1)
		Shell.PageFade.ZIndex = Shell.PageScroll.ZIndex
		Shell.PageFade.Parent = References["Page"]
		Shell.PageScroll.Parent = Shell.PageFade
		Shell.PageScroll.Position = UDim2.new(0.5, 0, 0.5, -Shell.StatusBarHeight / 2)
		Shell.PageScroll.Size = UDim2.new(1, -16, 1, -(16 + Shell.StatusBarHeight))

		Shell.BodyPad = Instance.new("UIPadding")
		Shell.BodyPad.Name = "BodyPad"
		Shell.BodyPad.Parent = Shell.Body

		Shell.TitleRow = Instance.new("Frame")
		Shell.TitleRow.Name = "TitleRow"
		Shell.TitleRow.BackgroundTransparency = 1
		Shell.TitleRow.BorderSizePixel = 0
		Shell.TitleRow.Visible = false
		Shell.TitleRow.LayoutOrder = 1
		Shell.TitleRow.Size = UDim2.new(1, 0, 0, 58)

		Shell.TitleLayout = Instance.new("UIListLayout")
		Shell.TitleLayout.FillDirection = Enum.FillDirection.Horizontal
		Shell.TitleLayout.VerticalAlignment = Enum.VerticalAlignment.Center
		Shell.TitleLayout.SortOrder = Enum.SortOrder.LayoutOrder
		Shell.TitleLayout.Padding = UDim.new(0, 12)
		Shell.TitleLayout.Parent = Shell.TitleRow

		Shell.TabRow = Instance.new("Frame")
		Shell.TabRow.Name = "TabRow"
		Shell.TabRow.BackgroundTransparency = 1
		Shell.TabRow.BorderSizePixel = 0
		Shell.TabRow.Visible = false
		Shell.TabRow.LayoutOrder = 2
		Shell.TabRow.Size = UDim2.new(1, 0, 0, 58)

		Shell.TabRowLayout = Instance.new("UIListLayout")
		Shell.TabRowLayout.FillDirection = Enum.FillDirection.Horizontal
		Shell.TabRowLayout.VerticalAlignment = Enum.VerticalAlignment.Center
		Shell.TabRowLayout.SortOrder = Enum.SortOrder.LayoutOrder
		Shell.TabRowLayout.Padding = UDim.new(0, 8)
		Shell.TabRowLayout.Parent = Shell.TabRow

		Shell.BrandFlex = Instance.new("UIFlexItem")
		Shell.BrandFlex.FlexMode = Enum.UIFlexMode.Fill

		Shell.TabsFlex = Instance.new("UIFlexItem")
		Shell.TabsFlex.FlexMode = Enum.UIFlexMode.Fill

		Shell.Subtitle = Instance.new("TextLabel")
		Shell.Subtitle.Name = "Subtitle"
		Shell.Subtitle.BackgroundTransparency = 1
		Shell.Subtitle.FontFace = BodyFace
		Shell.Subtitle.Text = "Fisch"
		Shell.Subtitle.TextSize = 14
		Shell.Subtitle.TextXAlignment = Enum.TextXAlignment.Left
		Shell.Subtitle.TextTruncate = Enum.TextTruncate.AtEnd
		Shell.Subtitle.AnchorPoint = Vector2.new(0, 0)
		Shell.Subtitle.Position = UDim2.fromOffset(48, 32)
		Shell.Subtitle.Size = UDim2.new(1, -64, 0, 16)
		Shell.Subtitle.Visible = false
		Shell.Subtitle.ZIndex = 2
		Shell.Subtitle.Parent = References["Brand"]

		Shell.Profile = Instance.new("Frame")
		Shell.Profile.Name = "Profile"
		Shell.Profile.BackgroundTransparency = 1
		Shell.Profile.BorderSizePixel = 0
		Shell.Profile.LayoutOrder = 2
		Shell.Profile.Size = UDim2.fromOffset(220, 48)
		Shell.Profile.Parent = Shell.TitleRow

		Shell.ProfileLayout = Instance.new("UIListLayout")
		Shell.ProfileLayout.FillDirection = Enum.FillDirection.Horizontal
		Shell.ProfileLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
		Shell.ProfileLayout.VerticalAlignment = Enum.VerticalAlignment.Center
		Shell.ProfileLayout.Padding = UDim.new(0, 10)
		Shell.ProfileLayout.SortOrder = Enum.SortOrder.LayoutOrder
		Shell.ProfileLayout.Parent = Shell.Profile

		Shell.NameStack = Instance.new("Frame")
		Shell.NameStack.BackgroundTransparency = 1
		Shell.NameStack.BorderSizePixel = 0
		Shell.NameStack.LayoutOrder = 1
		Shell.NameStack.Size = UDim2.fromOffset(168, 40)
		Shell.NameStack.Parent = Shell.Profile

		Shell.DisplayName = Instance.new("TextLabel")
		Shell.DisplayName.BackgroundTransparency = 1
		Shell.DisplayName.FontFace = TitleFace
		Shell.DisplayName.Text = ""
		Shell.DisplayName.TextSize = 16
		Shell.DisplayName.TextXAlignment = Enum.TextXAlignment.Right
		Shell.DisplayName.TextTruncate = Enum.TextTruncate.AtEnd
		Shell.DisplayName.Size = UDim2.new(1, 0, 0, 18)
		Shell.DisplayName.Parent = Shell.NameStack

		Shell.UserName = Instance.new("TextLabel")
		Shell.UserName.BackgroundTransparency = 1
		Shell.UserName.FontFace = BodyFace
		Shell.UserName.Text = ""
		Shell.UserName.TextSize = 13
		Shell.UserName.TextXAlignment = Enum.TextXAlignment.Right
		Shell.UserName.TextTruncate = Enum.TextTruncate.AtEnd
		Shell.UserName.Position = UDim2.fromOffset(0, 20)
		Shell.UserName.Size = UDim2.new(1, 0, 0, 16)
		Shell.UserName.Parent = Shell.NameStack

		Shell.Avatar = Instance.new("ImageLabel")
		Shell.Avatar.BackgroundTransparency = 1
		Shell.Avatar.BorderSizePixel = 0
		Shell.Avatar.LayoutOrder = 2
		Shell.Avatar.Size = UDim2.fromOffset(36, 36)
		Shell.Avatar.Parent = Shell.Profile

		Shell.AvatarCorner = Instance.new("UICorner")
		Shell.AvatarCorner.CornerRadius = UDim.new(1, 0)
		Shell.AvatarCorner.Parent = Shell.Avatar

		task.spawn(function()
			local Player = Players.LocalPlayer

			if not Player then
				return
			end

			Shell.DisplayName.Text = Player.DisplayName
			Shell.UserName.Text = "@" .. Player.Name

			local Ok, Image = pcall(function()
				return Players:GetUserThumbnailAsync(Player.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
			end)

			if Ok and type(Image) == "string" and Shell.Avatar.Parent then
				Shell.Avatar.Image = Image
			end
		end)

		Shell.MenuLine = Instance.new("Frame")
		Shell.MenuLine.Name = "MenuLine"
		Shell.MenuLine.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
		Shell.MenuLine.BackgroundTransparency = 0.35
		Shell.MenuLine.BorderSizePixel = 0
		Shell.MenuLine.Size = UDim2.new(1, 0, 0, 1)
		Shell.MenuLine.ZIndex = 3
		Shell.MenuLine.Parent = References["Menu"]

		-- Footer status bar and hover tips.
		local Status = {}
		Status.StatusBar = Instance.new("Frame")
		Status.StatusBar.Name = "StatusBar"
		Status.StatusBar.AnchorPoint = Vector2.new(0, 1)
		Status.StatusBar.BackgroundColor3 = Color3.fromRGB(33, 38, 48)
		Status.StatusBar.BackgroundTransparency = 0.25
		Status.StatusBar.BorderSizePixel = 0
		Status.StatusBar.Position = UDim2.fromScale(0, 1)
		Status.StatusBar.Size = UDim2.new(1, 0, 0, Shell.StatusBarHeight)
		Status.StatusBar.ZIndex = 5
		Status.StatusBar.Parent = References["Page"]

		Status.StatusLine = Instance.new("Frame")
		Status.StatusLine.Name = "Line"
		Status.StatusLine.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
		Status.StatusLine.BackgroundTransparency = 0.35
		Status.StatusLine.BorderSizePixel = 0
		Status.StatusLine.Size = UDim2.new(1, 0, 0, 1)
		Status.StatusLine.Parent = Status.StatusBar

		Status.TipIcon = Instance.new("Frame")
		Status.TipIcon.Name = "TipIcon"
		Status.TipIcon.AnchorPoint = Vector2.new(0, 0.5)
		Status.TipIcon.BackgroundColor3 = Color3.fromRGB(154, 164, 178)
		Status.TipIcon.BackgroundTransparency = 0.82
		Status.TipIcon.BorderSizePixel = 0
		Status.TipIcon.Position = UDim2.new(0, 14, 0.5, 0)
		Status.TipIcon.Size = UDim2.fromOffset(16, 16)
		Status.TipIcon.Parent = Status.StatusBar

		Status.TipIconCorner = Instance.new("UICorner")
		Status.TipIconCorner.CornerRadius = UDim.new(1, 0)
		Status.TipIconCorner.Parent = Status.TipIcon

		Status.TipMark = Instance.new("TextLabel")
		Status.TipMark.BackgroundTransparency = 1
		Status.TipMark.FontFace = TitleFace
		Status.TipMark.Size = UDim2.fromScale(1, 1)
		Status.TipMark.Text = "!"
		Status.TipMark.TextColor3 = Theme.Ink(Color3.fromRGB(243, 245, 247))
		Status.TipMark.TextSize = 12
		Status.TipMark.Parent = Status.TipIcon

		Status.TipLabel = Instance.new("TextLabel")
		Status.TipLabel.Name = "Tip"
		Status.TipLabel.AnchorPoint = Vector2.new(0, 0.5)
		Status.TipLabel.BackgroundTransparency = 1
		Status.TipLabel.FontFace = BodyFace
		Status.TipLabel.Position = UDim2.new(0, 38, 0.5, 0)
		Status.TipLabel.Size = UDim2.new(1, -280, 1, -8)
		Status.TipLabel.Text = "Tip: Click any keybind box to rebind live."
		Status.TipLabel.RichText = true
		Status.TipLabel.TextColor3 = Color3.fromRGB(154, 164, 178)
		Status.TipLabel.TextSize = 14
		Status.TipLabel.TextTruncate = Enum.TextTruncate.AtEnd
		Status.TipLabel.TextXAlignment = Enum.TextXAlignment.Left
		Status.TipLabel.Parent = Status.StatusBar

		Status.RightCluster = Instance.new("Frame")
		Status.RightCluster.Name = "RightCluster"
		Status.RightCluster.AnchorPoint = Vector2.new(1, 0.5)
		Status.RightCluster.AutomaticSize = Enum.AutomaticSize.X
		Status.RightCluster.BackgroundTransparency = 1
		Status.RightCluster.ClipsDescendants = true
		Status.RightCluster.Position = UDim2.new(1, -14, 0.5, 0)
		Status.RightCluster.Size = UDim2.fromOffset(0, 22)
		Status.RightCluster.Parent = Status.StatusBar

		Status.RightLimit = Instance.new("UISizeConstraint")
		Status.RightLimit.MaxSize = Vector2.new(280, 22)
		Status.RightLimit.Parent = Status.RightCluster

		Status.RightLayout = Instance.new("UIListLayout")
		Status.RightLayout.FillDirection = Enum.FillDirection.Horizontal
		Status.RightLayout.VerticalAlignment = Enum.VerticalAlignment.Center
		Status.RightLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
		Status.RightLayout.Padding = UDim.new(0, 12)
		Status.RightLayout.SortOrder = Enum.SortOrder.LayoutOrder
		Status.RightLayout.Parent = Status.RightCluster

		Status.SyncPill = Instance.new("Frame")
		Status.SyncPill.Name = "Sync"
		Status.SyncPill.AutomaticSize = Enum.AutomaticSize.X
		Status.SyncPill.BackgroundColor3 = Color3.fromRGB(50, 24, 28)
		Status.SyncPill.BackgroundTransparency = 1
		Status.SyncPill.BorderSizePixel = 0
		Status.SyncPill.LayoutOrder = 1
		Status.SyncPill.Size = UDim2.fromOffset(0, 22)
		Status.SyncPill.Parent = Status.RightCluster

		Status.SyncStroke = Instance.new("UIStroke")
		Status.SyncStroke.Thickness = 1
		Status.SyncStroke.Transparency = 1
		Status.SyncStroke.Color = Color3.fromRGB(45, 45, 45)
		Status.SyncStroke.Parent = Status.SyncPill

		Status.SyncCorner = Instance.new("UICorner")
		Status.SyncCorner.CornerRadius = UDim.new(0, 8)
		Status.SyncCorner.Parent = Status.SyncPill

		Status.SyncPad = Instance.new("UIPadding")
		Status.SyncPad.PaddingLeft = UDim.new(0, 0)
		Status.SyncPad.PaddingRight = UDim.new(0, 0)
		Status.SyncPad.Parent = Status.SyncPill

		Status.SyncLayout = Instance.new("UIListLayout")
		Status.SyncLayout.FillDirection = Enum.FillDirection.Horizontal
		Status.SyncLayout.VerticalAlignment = Enum.VerticalAlignment.Center
		Status.SyncLayout.Padding = UDim.new(0, 6)
		Status.SyncLayout.SortOrder = Enum.SortOrder.LayoutOrder
		Status.SyncLayout.Parent = Status.SyncPill

		Status.SyncDot = Instance.new("Frame")
		Status.SyncDot.Name = "Dot"
		Status.SyncDot.BackgroundColor3 = Color3.fromRGB(176, 112, 112)
		Status.SyncDot.BorderSizePixel = 0
		Status.SyncDot.LayoutOrder = 1
		Status.SyncDot.Size = UDim2.fromOffset(6, 6)
		Status.SyncDot.Parent = Status.SyncPill

		Status.SyncDotCorner = Instance.new("UICorner")
		Status.SyncDotCorner.CornerRadius = UDim.new(1, 0)
		Status.SyncDotCorner.Parent = Status.SyncDot

		Status.SyncLabel = Instance.new("TextLabel")
		Status.SyncLabel.Name = "Label"
		Status.SyncLabel.AutomaticSize = Enum.AutomaticSize.X
		Status.SyncLabel.BackgroundTransparency = 1
		Status.SyncLabel.FontFace = BodyFace
		Status.SyncLabel.LayoutOrder = 2
		Status.SyncLabel.Size = UDim2.fromOffset(0, 22)
		Status.SyncLabel.Text = "Disconnected"
		Status.SyncLabel.TextColor3 = Color3.fromRGB(154, 164, 178)
		Status.SyncLabel.TextSize = 13
		Status.SyncLabel.Parent = Status.SyncPill

		Status.KeyHint = Instance.new("TextLabel")
		Status.KeyHint.Name = "KeyHint"
		Status.KeyHint.AutomaticSize = Enum.AutomaticSize.X
		Status.KeyHint.BackgroundTransparency = 1
		Status.KeyHint.FontFace = BodyFace
		Status.KeyHint.LayoutOrder = 2
		Status.KeyHint.Size = UDim2.fromOffset(0, 22)
		Status.KeyHint.Text = "RightCtrl to minimize"
		Status.KeyHint.TextColor3 = Color3.fromRGB(154, 164, 178)
		Status.KeyHint.TextSize = 13
		Status.KeyHint.Parent = Status.RightCluster

		Status.CenterCluster = Instance.new("Frame")
		Status.CenterCluster.Name = "Center"
		Status.CenterCluster.AnchorPoint = Vector2.new(0.5, 0.5)
		Status.CenterCluster.AutomaticSize = Enum.AutomaticSize.X
		Status.CenterCluster.BackgroundTransparency = 1
		Status.CenterCluster.BorderSizePixel = 0
		Status.CenterCluster.Position = UDim2.fromScale(0.5, 0.5)
		Status.CenterCluster.Size = UDim2.fromOffset(0, 22)
		Status.CenterCluster.ZIndex = 6
		Status.CenterCluster.Parent = Status.StatusBar

		Status.CenterLayout = Instance.new("UIListLayout")
		Status.CenterLayout.FillDirection = Enum.FillDirection.Horizontal
		Status.CenterLayout.VerticalAlignment = Enum.VerticalAlignment.Center
		Status.CenterLayout.Padding = UDim.new(0, 8)
		Status.CenterLayout.SortOrder = Enum.SortOrder.LayoutOrder
		Status.CenterLayout.Parent = Status.CenterCluster

		Status.LayoutButton = Instance.new("TextButton")
		Status.LayoutButton.Name = "Layout"
		Status.LayoutButton.AutoButtonColor = false
		Status.LayoutButton.FontFace = BodyFace
		Status.LayoutButton.Text = "Full"
		Status.LayoutButton.TextSize = 13
		Status.LayoutButton.LayoutOrder = 0
		Status.LayoutButton.Size = UDim2.fromOffset(64, 22)
		Status.LayoutButton.ZIndex = 7
		Status.LayoutButton.Parent = Status.CenterCluster

		Status.LayoutCorner = Instance.new("UICorner")
		Status.LayoutCorner.CornerRadius = UDim.new(0, 8)
		Status.LayoutCorner.Parent = Status.LayoutButton

		Status.LayoutStroke = Instance.new("UIStroke")
		Status.LayoutStroke.Thickness = 1
		Status.LayoutStroke.Parent = Status.LayoutButton

		Status.LayoutButton.MouseButton1Click:Connect(function()
			Theme.SetFullMax(not Theme.IsFullMax(), References["ScreenGui"])
		end)

		Helpers.BindHoverDescription(Object, Status.LayoutButton, function()
			if Theme.IsFullMax() then
				return "Back to the sidebar menu."
			end

			return "Use the whole screen, with tabs on top and up to three columns."
		end)

		Status.VersionPill = Instance.new("Frame")
		Status.VersionPill.Name = "VersionPill"
		Status.VersionPill.AutomaticSize = Enum.AutomaticSize.X
		Status.VersionPill.BackgroundColor3 = Color3.fromRGB(41, 46, 60)
		Status.VersionPill.BorderSizePixel = 0
		Status.VersionPill.LayoutOrder = 1
		Status.VersionPill.Size = UDim2.fromOffset(0, 22)
		Status.VersionPill.Parent = Status.CenterCluster

		Status.VersionPillCorner = Instance.new("UICorner")
		Status.VersionPillCorner.CornerRadius = UDim.new(0, 8)
		Status.VersionPillCorner.Parent = Status.VersionPill

		Status.VersionPillStroke = Instance.new("UIStroke")
		Status.VersionPillStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		Status.VersionPillStroke.Thickness = 1
		Status.VersionPillStroke.Transparency = 0.45
		Status.VersionPillStroke.Color = Color3.fromRGB(45, 45, 45)
		Status.VersionPillStroke.Parent = Status.VersionPill

		Status.VersionPad = Instance.new("UIPadding")
		Status.VersionPad.PaddingLeft = UDim.new(0, 8)
		Status.VersionPad.PaddingRight = UDim.new(0, 8)
		Status.VersionPad.Parent = Status.VersionPill

		Status.VersionLayout = Instance.new("UIListLayout")
		Status.VersionLayout.FillDirection = Enum.FillDirection.Horizontal
		Status.VersionLayout.VerticalAlignment = Enum.VerticalAlignment.Center
		Status.VersionLayout.Padding = UDim.new(0, 6)
		Status.VersionLayout.SortOrder = Enum.SortOrder.LayoutOrder
		Status.VersionLayout.Parent = Status.VersionPill

		Status.VersionDot = Instance.new("Frame")
		Status.VersionDot.Name = "Dot"
		Status.VersionDot.BackgroundColor3 = Color3.fromRGB(74, 222, 128)
		Status.VersionDot.BorderSizePixel = 0
		Status.VersionDot.LayoutOrder = 1
		Status.VersionDot.Size = UDim2.fromOffset(6, 6)
		Status.VersionDot.Parent = Status.VersionPill

		Status.VersionDotCorner = Instance.new("UICorner")
		Status.VersionDotCorner.CornerRadius = UDim.new(1, 0)
		Status.VersionDotCorner.Parent = Status.VersionDot

		Status.VersionLabel = Instance.new("TextLabel")
		Status.VersionLabel.Name = "Version"
		Status.VersionLabel.AutomaticSize = Enum.AutomaticSize.X
		Status.VersionLabel.BackgroundTransparency = 1
		Status.VersionLabel.FontFace = BodyFace
		Status.VersionLabel.LayoutOrder = 2
		Status.VersionLabel.Size = UDim2.fromOffset(0, 18)
		Status.VersionLabel.Text = config.VersionText or "v1.0.0"
		Status.VersionLabel.RichText = true
		Status.VersionLabel.TextSize = 13
		Status.VersionLabel.TextXAlignment = Enum.TextXAlignment.Left
		Status.VersionLabel.TextTruncate = Enum.TextTruncate.AtEnd
		Status.VersionLabel.TextColor3 = Theme.Ink(Color3.fromRGB(243, 245, 247))
		Status.VersionLabel.Parent = Status.VersionPill

		Status.VersionLimit = Instance.new("UISizeConstraint")
		Status.VersionLimit.MaxSize = Vector2.new(220, 18)
		Status.VersionLimit.Parent = Status.VersionLabel

		Status.PingLabel = Instance.new("TextLabel")
		Status.PingLabel.Name = "Ping"
		Status.PingLabel.AutomaticSize = Enum.AutomaticSize.X
		Status.PingLabel.BackgroundTransparency = 1
		Status.PingLabel.FontFace = BodyFace
		Status.PingLabel.LayoutOrder = 2
		Status.PingLabel.Size = UDim2.fromOffset(0, 18)
		Status.PingLabel.Text = "--"
		Status.PingLabel.TextSize = 13
		Status.PingLabel.TextXAlignment = Enum.TextXAlignment.Left
		Status.PingLabel.TextColor3 = Color3.fromRGB(154, 164, 178)
		Status.PingLabel.Parent = Status.CenterCluster

		Status.FitStatus = function()
			local Scale = Helpers.LayoutScale(Status.StatusBar)
			local Width = Status.StatusBar.AbsoluteSize.X / Scale
			local CenterWidth = Status.CenterCluster.AbsoluteSize.X / Scale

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

			Status.TipLabel.Size = UDim2.fromOffset(TipWidth, 18)
			Status.RightLimit.MaxSize = Vector2.new(math.max(Side - 14, 0), 22)
		end

		Status.StatusBar:GetPropertyChangedSignal("AbsoluteSize"):Connect(Status.FitStatus)
		Status.CenterCluster:GetPropertyChangedSignal("AbsoluteSize"):Connect(Status.FitStatus)
		task.defer(Status.FitStatus)

		Status.DefaultTip = "Click any keybind box to rebind live."
		Status.TipOwner = nil
		Status.TextService = game:GetService("TextService")

		Status.DescriptionOverlay = Instance.new("Frame")
		Status.DescriptionOverlay.Name = "DescriptionOverlay"
		Status.DescriptionOverlay.AutomaticSize = Enum.AutomaticSize.XY
		Status.DescriptionOverlay.BackgroundColor3 = Color3.fromRGB(22, 24, 28)
		Status.DescriptionOverlay.BackgroundTransparency = 0.04
		Status.DescriptionOverlay.BorderSizePixel = 0
		Status.DescriptionOverlay.Visible = false
		Status.DescriptionOverlay.Active = false
		Status.DescriptionOverlay.ZIndex = 40
		Status.DescriptionOverlay.Parent = References["ScreenGui"]

		Status.OverlayCorner = Instance.new("UICorner")
		Status.OverlayCorner.CornerRadius = UDim.new(0, 8)
		Status.OverlayCorner.Parent = Status.DescriptionOverlay

		Status.OverlayStroke = Instance.new("UIStroke")
		Status.OverlayStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		Status.OverlayStroke.Thickness = 1
		Status.OverlayStroke.Transparency = 0.45
		Status.OverlayStroke.Color = Color3.fromRGB(45, 45, 45)
		Status.OverlayStroke.Parent = Status.DescriptionOverlay

		Status.OverlayPad = Instance.new("UIPadding")
		Status.OverlayPad.PaddingTop = UDim.new(0, 6)
		Status.OverlayPad.PaddingBottom = UDim.new(0, 6)
		Status.OverlayPad.PaddingLeft = UDim.new(0, 8)
		Status.OverlayPad.PaddingRight = UDim.new(0, 8)
		Status.OverlayPad.Parent = Status.DescriptionOverlay

		Status.OverlayLabel = Instance.new("TextLabel")
		Status.OverlayLabel.BackgroundTransparency = 1
		Status.OverlayLabel.FontFace = BodyFace
		Status.OverlayLabel.TextSize = 13
		Status.OverlayLabel.RichText = true
		Status.OverlayLabel.TextWrapped = true
		Status.OverlayLabel.TextTruncate = Enum.TextTruncate.None
		Status.OverlayLabel.TextXAlignment = Enum.TextXAlignment.Left
		Status.OverlayLabel.TextYAlignment = Enum.TextYAlignment.Top
		Status.OverlayLabel.TextColor3 = Theme.Ink(Color3.fromRGB(243, 245, 247))
		Status.OverlayLabel.AutomaticSize = Enum.AutomaticSize.Y
		Status.OverlayLabel.Size = UDim2.fromOffset(16, 0)
		Status.OverlayLabel.ZIndex = 41
		Status.OverlayLabel.Parent = Status.DescriptionOverlay

		Status.PlaceOverlay = function(owner)
			if typeof(owner) ~= "Instance" or not owner:IsA("GuiObject") or not owner.Parent then
				Status.DescriptionOverlay.Visible = false
				return
			end

			local Gui = References["ScreenGui"]
			local GuiPos = Gui.AbsolutePosition
			local HostPos = owner.AbsolutePosition
			local HostSize = owner.AbsoluteSize
			local TipSize = Status.DescriptionOverlay.AbsoluteSize
			local Width = TipSize.X

			if Width < 1 then
				Width = Status.OverlayLabel.AbsoluteSize.X + 16
			end

			local Height = TipSize.Y

			if Height < 1 then
				Height = Status.OverlayLabel.AbsoluteSize.Y + 12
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

			Status.DescriptionOverlay.Position = UDim2.fromOffset(X, Y)
		end

		Status.ApplyTip = function(text)
			Status.TipLabel.Text = "Tip: " .. text
		end

		Status.ApplyTip(Status.DefaultTip)

		Object.SetHoverTip = function(_, owner, text)
			if not Status.TipLabel.Parent or type(text) ~= "string" or text == "" then
				return
			end

			Status.TipOwner = owner
			local Clean = string.gsub(text, "\n", " ")
			Status.ApplyTip(Clean)

			local Plain = string.gsub(Clean, "<.->", "")
			local Line = Status.TextService:GetTextSize(Plain, 13, Enum.Font.Nunito, Vector2.new(10000, 40))
			local Width = math.clamp(math.ceil(Line.X) + 4, 16, 280)
			Status.OverlayLabel.Size = UDim2.fromOffset(Width, 0)
			Status.OverlayLabel.Text = Clean
			Status.DescriptionOverlay.Visible = true
			Status.PlaceOverlay(owner)

			task.defer(function()
				if Status.TipOwner ~= owner or not Status.DescriptionOverlay.Visible then
					return
				end

				Status.PlaceOverlay(owner)
			end)
		end

		Object.ClearHoverTip = function(_, owner)
			if not Status.TipLabel.Parent or Status.TipOwner ~= owner then
				return
			end

			Status.TipOwner = nil
			Status.DescriptionOverlay.Visible = false
			Status.ApplyTip(Status.DefaultTip)
		end

		Object.GetHoverTipOwner = function()
			return Status.TipOwner
		end

		-- MouseLeave never fires when a row scrolls away, its card folds, the page or section hides,
		-- or the window minimizes, and the tip stayed on screen. While a tip shows, each frame checks
		-- that its owner is still shown and the mouse is still over it (and inside every clipping
		-- parent, so a row scrolled out of view does not count).
		do
			local GuiService = game:GetService("GuiService")
			local TipWatch = nil

			local OwnerStillHovered = function(owner)
				if typeof(owner) ~= "Instance" or not owner:IsA("GuiObject") or not owner.Parent then
					return false
				end

				local Gui = References["ScreenGui"]

				if not Gui or not Gui.Enabled or not References["CanvasGroup"].Visible or Object.WindowClosing then
					return false
				end

				-- A long press shows the tip on touch; lifting the finger clears it.
				local Touch = UserInputService:GetLastInputType() == Enum.UserInputType.Touch
				local Mouse = UserInputService:GetMouseLocation() - GuiService:GetGuiInset()
				local Node = owner
				local First = true

				while Node and not Node:IsA("LayerCollector") do
					if Node:IsA("GuiObject") then
						if not Node.Visible then
							return false
						end

						if not Touch and (First or Node.ClipsDescendants) then
							local Pos = Node.AbsolutePosition
							local Size = Node.AbsoluteSize

							if Mouse.X < Pos.X - 2 or Mouse.Y < Pos.Y - 2 or Mouse.X > Pos.X + Size.X + 2 or Mouse.Y > Pos.Y + Size.Y + 2 then
								return false
							end
						end
					end

					First = false
					Node = Node.Parent
				end

				return Node ~= nil and (not Node:IsA("ScreenGui") or Node.Enabled)
			end

			local StopTipWatch = function()
				if TipWatch then
					TipWatch:Disconnect()
					TipWatch = nil
				end
			end

			Object.Signals[#Object.Signals + 1] = Status.DescriptionOverlay:GetPropertyChangedSignal("Visible"):Connect(function()
				if not Status.DescriptionOverlay.Visible then
					StopTipWatch()
					return
				end

				if TipWatch then
					return
				end

				TipWatch = RunService.Heartbeat:Connect(function()
					if not Status.DescriptionOverlay.Parent then
						StopTipWatch()
						return
					end

					local Owner = Status.TipOwner

					if Status.DescriptionOverlay.Visible and Owner and not OwnerStillHovered(Owner) then
						Object:ClearHoverTip(Owner)
					end
				end)
			end)
		end

		Object.SetMenuKeyHint = function(_, name)
			if not Status.KeyHint.Parent then
				return
			end

			if type(name) ~= "string" or name == "" or name == "-" then
				name = "RightCtrl"
			end

			Status.KeyHint.Text = name .. " to minimize"
		end

		Status.SyncOn = Color3.fromRGB(74, 222, 128)
		Status.SyncOff = Color3.fromRGB(176, 112, 112)

		Object.SetSyncLink = function(_, link)
			if not Status.SyncPill.Parent then
				return
			end

			local Connected = link == "Connected" or link == "Polling"

			Status.SyncDot.BackgroundColor3 = Connected and Status.SyncOn or Status.SyncOff
			Status.SyncLabel.Text = Connected and "Connected" or "Disconnected"
			Status.SyncLabel.TextColor3 = Theme.GetPalette().Muted
			Status.SyncPill.BackgroundTransparency = 1
		end

		Object:SetSyncLink("Off")

		Status.PaintStatus = function()
			local Palette = Theme.GetPalette()
			local Accent = Theme.GetAccent()

			Status.StatusBar.BackgroundColor3 = Palette.Navigation
			Status.StatusBar.BackgroundTransparency = Palette.NavigationTransparency
			Status.StatusLine.BackgroundColor3 = Palette.SectionStroke
			Shell.MenuLine.BackgroundColor3 = Palette.SectionStroke
			Status.VersionPill.BackgroundColor3 = Palette.Page
			Status.VersionPill.BackgroundTransparency = 0.15
			Status.VersionPillStroke.Color = Palette.SectionStroke
			Status.TipIcon.BackgroundColor3 = Accent
			Status.TipIcon.BackgroundTransparency = 0.82
			Status.TipMark.TextColor3 = Palette.Text
			Status.TipLabel.TextColor3 = Palette.Muted
			Status.KeyHint.TextColor3 = Palette.Muted
			Status.PingLabel.TextColor3 = Palette.Muted
			Status.VersionLabel.TextColor3 = Palette.Text
			Status.SyncPill.BackgroundTransparency = 1
			Status.SyncStroke.Transparency = 1
			Status.SyncLabel.TextColor3 = Palette.Muted
			Status.LayoutButton.Text = ThemeData.Current.FullMax and "Window" or "Full"
			Status.LayoutButton.TextColor3 = Palette.Text
			Status.LayoutButton.BackgroundColor3 = Palette.Chip
			Status.LayoutButton.BackgroundTransparency = Theme.Transparency(0.15)
			Status.LayoutStroke.Color = Palette.SectionStroke
			Status.LayoutStroke.Transparency = 0.35
			Shell.DisplayName.TextColor3 = Palette.Text
			Shell.UserName.TextColor3 = Palette.Muted
			Shell.Subtitle.TextColor3 = Palette.Muted
			Shell.Avatar.BackgroundColor3 = Palette.Chip
			Status.DescriptionOverlay.BackgroundColor3 = Palette.Chip
			Status.OverlayStroke.Color = Palette.SectionStroke
			Status.OverlayLabel.TextColor3 = Palette.Text
		end

		Status.PaintStatus()
		ThemeListenFor(Object, Status.PaintStatus)

		-- Native skin (2026-12-15): Ember 1:1 frosted glass window, radial glows, brand mark, top bar.
		-- Native skin: open/close animation, top bar, blur.
		local Look = {}
		Look.NunitoFont = "rbxasset://fonts/families/Nunito.json"
		Look.SkinTopHeight = 50
		Look.SkinSearchOpen = false

		Look.SkinCorner = function(parent, radius)
			local Corner = Instance.new("UICorner")
			Corner.CornerRadius = UDim.new(0, radius)
			Corner.Parent = parent

			return Corner
		end

		References["UICorner"].CornerRadius = UDim.new(0, 18)
		Canvas.ZIndex = 2
		Shell.Body.ZIndex = 2

		Look.OutlineReveal = Instance.new("Frame")
		Look.OutlineReveal.Name = "SkinOutlineReveal"
		Look.OutlineReveal.Active = false
		Look.OutlineReveal.BackgroundTransparency = 1
		Look.OutlineReveal.BorderSizePixel = 0
		Look.OutlineReveal.Visible = false
		Look.OutlineReveal.ZIndex = 5
		Look.OutlineReveal.Parent = References["ScreenGui"]
		Look.SkinCorner(Look.OutlineReveal, 18)

		Look.OutlineStroke = Instance.new("UIStroke")
		Look.OutlineStroke.Name = "OutlineSweep"
		Look.OutlineStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		Look.OutlineStroke.Color = Theme.Ink(Color3.new(1, 1, 1))
		Look.OutlineStroke.Thickness = 1.6
		Look.OutlineStroke.Transparency = 1
		Look.OutlineStroke.Parent = Look.OutlineReveal

		Look.OutlineGradient = Instance.new("UIGradient")
		Look.OutlineGradient.Rotation = 28
		Look.OutlineGradient.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.35),
			NumberSequenceKeypoint.new(0.42, 0),
			NumberSequenceKeypoint.new(0.5, 1),
			NumberSequenceKeypoint.new(1, 1),
		})
		Look.OutlineGradient.Parent = Look.OutlineStroke

		Look.SyncOutlineReveal = function()
			Look.OutlineReveal.AnchorPoint = Canvas.AnchorPoint
			Look.OutlineReveal.Position = Canvas.Position
			Look.OutlineReveal.Size = Canvas.Size
		end

		Look.SyncOutlineReveal()
		Object.Signals[#Object.Signals + 1] = Canvas:GetPropertyChangedSignal("Position"):Connect(Look.SyncOutlineReveal)
		Object.Signals[#Object.Signals + 1] = Canvas:GetPropertyChangedSignal("Size"):Connect(Look.SyncOutlineReveal)
		Object.Signals[#Object.Signals + 1] = Canvas:GetPropertyChangedSignal("AnchorPoint"):Connect(Look.SyncOutlineReveal)

		Look.OpenScale = Instance.new("UIScale")
		Look.OpenScale.Name = "OpenScale"
		Look.OpenScale.Scale = 1
		Look.OpenScale.Parent = Canvas

		Look.OutlineScale = Instance.new("UIScale")
		Look.OutlineScale.Name = "OpenScale"
		Look.OutlineScale.Scale = 1
		Look.OutlineScale.Parent = Look.OutlineReveal

		Look.OpenAnimToken = 0
		Look.HomePosition = nil
		Look.ChipScale = 0.1
		-- Off by default: tweening a UIScale on the canvas re-lays out every row in the window each
		-- frame, which stutters on big scripts. CreateWindow WindowScaleAnimation = true keeps the zoom.
		Object.ScaleAnimation = config.WindowScaleAnimation == true
		Look.WindowSettle = TweenInfo.new(0.45, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
		Look.WindowFadeIn = TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

		-- The Position that puts the window's centre on the restore chip once it is shrunk to
		-- ChipScale. Nil when there is nothing to aim at (Full mode, chip not laid out).
		Look.ChipTarget = function(home)
			local Chip = References["FloatingMaximize"]
			local Gui = Canvas.Parent

			if Theme.IsFullMax() or not Chip or not Chip.Visible or not Gui or not Gui:IsA("LayerCollector") or Chip.AbsoluteSize.X < 1 then
				return nil
			end

			local GuiPos = Gui.AbsolutePosition
			local GuiSize = Gui.AbsoluteSize
			local SizeX = Canvas.Size.X.Scale * GuiSize.X + Canvas.Size.X.Offset
			local SizeY = Canvas.Size.Y.Scale * GuiSize.Y + Canvas.Size.Y.Offset
			local AnchorX = GuiPos.X + home.X.Scale * GuiSize.X + home.X.Offset
			local AnchorY = GuiPos.Y + home.Y.Scale * GuiSize.Y + home.Y.Offset
			local ChipCenter = Chip.AbsolutePosition + Chip.AbsoluteSize / 2
			local Anchor = Canvas.AnchorPoint
			local EndX = ChipCenter.X - (0.5 - Anchor.X) * SizeX * Look.ChipScale
			local EndY = ChipCenter.Y - (0.5 - Anchor.Y) * SizeY * Look.ChipScale

			return home + UDim2.fromOffset(EndX - AnchorX, EndY - AnchorY)
		end

		Look.PlayOutlineDraw = function(token, startScale)
			Look.SyncOutlineReveal()
			Look.OutlineScale.Scale = startScale
			SmoothTween(Look.OutlineScale, Look.WindowSettle, { Scale = 1 })
			Look.OutlineGradient.Color = ColorSequence.new(Theme.GetAccent(), AccentSecond())
			Look.OutlineGradient.Offset = Vector2.new(-1, 0)
			Look.OutlineStroke.Thickness = 1.5
			Look.OutlineStroke.Transparency = 0
			Look.OutlineReveal.Visible = true
			SmoothTween(Look.OutlineGradient, TweenInfo.new(0.8, Enum.EasingStyle.Cubic, Enum.EasingDirection.InOut), {
				Offset = Vector2.new(1, 0),
			})

			task.delay(0.72, function()
				if token ~= Look.OpenAnimToken or not Look.OutlineReveal.Parent then
					return
				end

				local Fade = SmoothTween(Look.OutlineStroke, TweenInfo.new(0.5, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
					Transparency = 1,
				})

				Fade.Completed:Once(function(state)
					if state == Enum.PlaybackState.Completed and token == Look.OpenAnimToken and Look.OutlineReveal.Parent then
						Look.OutlineReveal.Visible = false
					end
				end)
			end)
		end

		-- Open: the window fades in while rising 10px. With ScaleAnimation it flies back out of the
		-- restore chip, or grows from 96%. Then an accent line draws around the border and melts into
		-- the hairline.
		-- The window always ends exactly where it was, so dragging and saved spots are kept.
		Look.PlayWindowOpen = function()
			if Object.HomeStage and Object.HomeStage.Wanted() then
				References["FloatingMaximize"].Visible = false
				Object.HomeStage.Show()
				return
			end

			Look.OpenAnimToken += 1
			local Token = Look.OpenAnimToken
			local Full = Theme.IsFullMax()
			local Chip = References["FloatingMaximize"]
			local Home = Look.HomePosition or Canvas.Position
			local From = Object.ScaleAnimation and Chip.Visible and Look.ChipTarget(Home) or nil

			Look.HomePosition = Home
			Object.WindowAnimating = true
			Object.WindowClosing = false
			Canvas.GroupTransparency = 1
			Canvas.Visible = true

			if From then
				Canvas.Position = From
				Look.OpenScale.Scale = Look.ChipScale
				SmoothTween(Canvas, Look.WindowSettle, { Position = Home })
				SmoothTween(Chip, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { GroupTransparency = 1 })

				task.delay(0.12, function()
					if Token == Look.OpenAnimToken then
						Chip.Visible = false
					end
				end)
			elseif Object.ScaleAnimation then
				Canvas.Position = Home
				Look.OpenScale.Scale = Full and 0.99 or 0.96
				Chip.Visible = false
			else
				-- Moving the canvas is cheap; scaling it is not.
				Look.OpenScale.Scale = 1
				Chip.Visible = false
				Canvas.Position = Full and Home or Home + UDim2.fromOffset(0, 10)

				if not Full then
					SmoothTween(Canvas, Look.WindowSettle, { Position = Home })
				end
			end

			if Object.SyncBlur then
				Object.SyncBlur()
			end

			SmoothTween(Canvas, Look.WindowFadeIn, { GroupTransparency = 0 })

			if Look.OpenScale.Scale ~= 1 then
				SmoothTween(Look.OpenScale, Look.WindowSettle, { Scale = 1 })
			end

			task.delay(0.47, function()
				if Token ~= Look.OpenAnimToken then
					return
				end

				Look.HomePosition = nil
				Object.WindowAnimating = false
			end)

			if Full then
				Look.OutlineReveal.Visible = false
				return
			end

			Look.PlayOutlineDraw(Token, Look.OpenScale.Scale)
		end

		-- Minimize: the window fades out while sliding 8px down, and the restore chip fades in. With
		-- ScaleAnimation it snaps into the chip in 0.24s instead (a quick fade in Full mode).
		Look.PlayWindowClose = function()
			if Object.HomeStage and Object.HomeStage.Open then
				Object.HomeStage.Hide()
				References["FloatingMaximize"].GroupTransparency = 0
				References["FloatingMaximize"].Visible = true
				return
			end

			Look.OpenAnimToken += 1
			local Token = Look.OpenAnimToken
			local Chip = References["FloatingMaximize"]
			local Home = Look.HomePosition or Canvas.Position

			Look.HomePosition = Home
			Object.WindowAnimating = true
			Object.WindowClosing = true
			Look.OutlineReveal.Visible = false

			if Object.SyncBlur then
				Object.SyncBlur()
			end

			Chip.Visible = true
			Chip.GroupTransparency = 1

			local Target = Object.ScaleAnimation and Look.ChipTarget(Home) or nil
			local Duration = Target and 0.24 or 0.16

			if Target then
				local Motion = TweenInfo.new(Duration, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)

				SmoothTween(Canvas, Motion, { Position = Target })
				SmoothTween(Look.OpenScale, Motion, { Scale = Look.ChipScale })
				SmoothTween(Canvas, TweenInfo.new(Duration, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { GroupTransparency = 1 })
			else
				local Motion = TweenInfo.new(Duration, Enum.EasingStyle.Quad, Enum.EasingDirection.In)

				if Object.ScaleAnimation then
					SmoothTween(Look.OpenScale, Motion, { Scale = 0.97 })
				elseif not Theme.IsFullMax() then
					SmoothTween(Canvas, Motion, { Position = Home + UDim2.fromOffset(0, 8) })
				end

				SmoothTween(Canvas, Motion, { GroupTransparency = 1 })
			end

			task.delay(Duration * 0.5, function()
				if Token ~= Look.OpenAnimToken then
					return
				end

				SmoothTween(Chip, TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { GroupTransparency = 0 })
			end)

			task.delay(Duration + 0.02, function()
				if Token ~= Look.OpenAnimToken or not Canvas.Parent then
					return
				end

				Canvas.Visible = false
				Canvas.GroupTransparency = 0
				Look.OpenScale.Scale = 1
				Canvas.Position = Home
				Look.HomePosition = nil
				Object.WindowAnimating = false
			end)
		end

		-- Takes the window off screen at once, for the 3D Home. An open slide still running ends where
		-- it was headed, so the window comes back in its own spot.
		Look.DropWindow = function()
			Look.OpenAnimToken += 1
			SmoothTween(Canvas, TweenInfo.new(0), { Position = Look.HomePosition or Canvas.Position, GroupTransparency = 0 })
			SmoothTween(Look.OpenScale, TweenInfo.new(0), { Scale = 1 })
			Canvas.Position = Look.HomePosition or Canvas.Position
			Look.HomePosition = nil
			Look.OutlineReveal.Visible = false
			Object.WindowAnimating = false
			Object.WindowClosing = false
			Canvas.Visible = false
		end

		Object.DropWindow = Look.DropWindow
		Object.PlayWindowOpen = Look.PlayWindowOpen
		Object.PlayWindowClose = Look.PlayWindowClose

		Look.WindowStroke = Instance.new("UIStroke")
		Look.WindowStroke.Name = "SkinStroke"
		Look.WindowStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		Look.WindowStroke.Color = Theme.Ink(Color3.new(1, 1, 1))
		Look.WindowStroke.Transparency = 0.90
		Look.WindowStroke.Thickness = 1
		Look.WindowStroke.Parent = Canvas

		Look.SkinBackdrop = Instance.new("Frame")
		Look.SkinBackdrop.Name = "SkinBackdrop"
		Look.SkinBackdrop.Active = false
		Look.SkinBackdrop.BackgroundColor3 = Color3.new(1, 1, 1)
		Look.SkinBackdrop.BackgroundTransparency = 0.08
		Look.SkinBackdrop.BorderSizePixel = 0
		Look.SkinBackdrop.Size = UDim2.fromScale(1, 1)
		Look.SkinBackdrop.ZIndex = 0
		Look.SkinBackdrop.Parent = Canvas

		Look.BackdropGradient = Instance.new("UIGradient")
		Look.BackdropGradient.Rotation = 102
		Look.BackdropGradient.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(52, 46, 54)),
			ColorSequenceKeypoint.new(0.45, Color3.fromRGB(43, 39, 46)),
			ColorSequenceKeypoint.new(0.78, Color3.fromRGB(32, 34, 43)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(26, 32, 42)),
		})
		Look.BackdropGradient.Parent = Look.SkinBackdrop

		Look.GlowHost = Instance.new("Frame")
		Look.GlowHost.Name = "SkinGlow"
		Look.GlowHost.Active = false
		Look.GlowHost.BackgroundTransparency = 1
		Look.GlowHost.BorderSizePixel = 0
		Look.GlowHost.Size = UDim2.fromScale(1, 1)
		Look.GlowHost.ZIndex = 1
		Look.GlowHost.Parent = Shell.DesignHost

		Look.UpdateTopLeftGlow = Helpers.CreateRadialGlow(Look.GlowHost, UDim2.fromScale(0, 0), 820, 500, Theme.GetAccent(), 0.44, 22, 1)
		Look.UpdateBottomRightGlow = Helpers.CreateRadialGlow(Look.GlowHost, UDim2.fromScale(1, 1), 540, 380, AccentSecond(), 0.14, 16, 1)

		Look.TopSheen = Instance.new("Frame")
		Look.TopSheen.Name = "SkinTopSheen"
		Look.TopSheen.Active = false
		Look.TopSheen.BackgroundColor3 = Theme.Ink(Color3.new(1, 1, 1))
		Look.TopSheen.BackgroundTransparency = 0.93
		Look.TopSheen.BorderSizePixel = 0
		Look.TopSheen.Position = UDim2.fromOffset(0, 0)
		Look.TopSheen.Size = UDim2.new(1, 0, 0, 1)
		Look.TopSheen.ZIndex = 6
		Look.TopSheen.Parent = Canvas

		Look.NavLine = Instance.new("Frame")
		Look.NavLine.Name = "SkinDivider"
		Look.NavLine.Active = false
		Look.NavLine.BackgroundColor3 = Theme.Ink(Color3.new(1, 1, 1))
		Look.NavLine.BackgroundTransparency = 0.92
		Look.NavLine.BorderSizePixel = 0
		Look.NavLine.Size = UDim2.new(0, 1, 1, 0)
		Look.NavLine.ZIndex = 4
		Look.NavLine.Parent = References["Page"]

		References["UISizeConstraint_2"].MaxSize = Vector2.new(1/0, 68)
		References["UISizeConstraint_2"].MinSize = Vector2.new(0, 68)
		References["Brand"].Size = UDim2.new(1, 0, 0, 68)

		Look.Mark = Instance.new("Frame")
		Look.Mark.Name = "Mark"
		Look.Mark.AnchorPoint = Vector2.new(0, 0)
		Look.Mark.BackgroundColor3 = Color3.new(1, 1, 1)
		Look.Mark.BorderSizePixel = 0
		Look.Mark.Position = UDim2.fromOffset(18, 18)
		Look.Mark.Size = UDim2.fromOffset(32, 32)
		Look.Mark.ZIndex = 2
		Look.Mark.Parent = References["Brand"]
		Look.SkinCorner(Look.Mark, 10)

		Look.ChipGradient = Instance.new("UIGradient")
		Look.ChipGradient.Rotation = 45
		Look.ChipGradient.Parent = References["FloatingMaximize"]

		Look.MarkGradient = Instance.new("UIGradient")
		Look.MarkGradient.Rotation = 45
		Look.MarkGradient.Parent = Look.Mark

		Look.Logo = References["ImageLabel_14"]
		Look.Logo.Parent = Look.Mark
		Look.Logo.AnchorPoint = Vector2.new(0.5, 0.5)
		Look.Logo.Position = UDim2.fromScale(0.5, 0.5)
		Look.Logo.SizeConstraint = Enum.SizeConstraint.RelativeXY
		Look.Logo.Size = UDim2.fromOffset(18, 18)
		Helpers.PaintOnAccent(Look.Logo, "ImageColor3")
		Look.Logo.ZIndex = 3

		Look.SkinBrandText = References["BrandText"]
		Look.SkinBrandText.FontFace = Font.new(Look.NunitoFont, Enum.FontWeight.ExtraBold, Enum.FontStyle.Normal)
		Look.SkinBrandText.TextScaled = false
		Look.SkinBrandText.TextWrapped = false
		Look.SkinBrandText.TextSize = 20
		Look.SkinBrandText.TextTruncate = Enum.TextTruncate.AtEnd
		Look.SkinBrandText.TextXAlignment = Enum.TextXAlignment.Left
		Look.SkinBrandText.AnchorPoint = Vector2.new(0, 0)
		Look.SkinBrandText.Position = UDim2.fromOffset(61, 16)
		Look.SkinBrandText.Size = UDim2.new(1, -72, 0, 21)

		Look.SkinVersionText = References["VersionText"]
		Look.SkinVersionText.FontFace = Font.new(Look.NunitoFont, Enum.FontWeight.Bold, Enum.FontStyle.Normal)
		Look.SkinVersionText.TextScaled = false
		Look.SkinVersionText.TextWrapped = false
		Look.SkinVersionText.TextSize = 15
		Look.SkinVersionText.TextTruncate = Enum.TextTruncate.AtEnd
		Look.SkinVersionText.TextXAlignment = Enum.TextXAlignment.Left
		Look.SkinVersionText.AnchorPoint = Vector2.new(0, 0)
		Look.SkinVersionText.Position = UDim2.fromOffset(61, 35)
		Look.SkinVersionText.Size = UDim2.new(1, -72, 0, 16)

		References["UIListLayout"].Padding = UDim.new(0, 3)
		References["UIPadding"].PaddingTop = UDim.new(0, 0)
		References["UIPadding"].PaddingBottom = UDim.new(0, 6)

		References["UISizeConstraint_5"].MaxSize = Vector2.new(1/0, 52)
		References["UISizeConstraint_5"].MinSize = Vector2.new(0, 52)
		References["Menu"].Size = UDim2.new(1, 0, 0, 52)
		References["InputBox_13"].AnchorPoint = Vector2.new(0, 0.5)
		References["InputBox_13"].Position = UDim2.new(0, 12, 0.5, -2)
		References["InputBox_13"].Size = UDim2.new(1, -24, 0, 39)
		References["SettingsCorner"].CornerRadius = UDim.new(0, 12)
		References["SettingsLabel"].TextScaled = false
		References["SettingsLabel"].TextSize = 18
		References["SettingsLabel"].AnchorPoint = Vector2.new(0, 0.5)
		References["SettingsLabel"].Position = UDim2.new(0, 41, 0.5, 0)
		References["SettingsLabel"].Size = UDim2.new(1, -52, 0, 22)
		References["ImageLabel_12"].AnchorPoint = Vector2.new(0, 0.5)
		References["ImageLabel_12"].Position = UDim2.new(0, 12, 0.5, 0)
		References["ImageLabel_12"].Size = UDim2.fromOffset(18, 18)
		Shell.MenuLine.Visible = false

		Look.SettingsGradient = Instance.new("UIGradient")
		Look.SettingsGradient.Rotation = 18
		Look.SettingsGradient.Enabled = false
		Look.SettingsGradient.Parent = References["InputBox_13"]

		Look.TopBar = Instance.new("Frame")
		Look.TopBar.Name = "TopBar"
		Look.TopBar.BackgroundTransparency = 1
		Look.TopBar.BorderSizePixel = 0
		Look.TopBar.Size = UDim2.new(1, 0, 0, Look.SkinTopHeight)
		Look.TopBar.ZIndex = 3
		Look.TopBar.Parent = References["Page"]

		Look.TopBarDrag = Instance.new("ImageButton")
		Look.TopBarDrag.Name = "TopBarDrag"
		Look.TopBarDrag.AutoButtonColor = false
		Look.TopBarDrag.BackgroundTransparency = 1
		Look.TopBarDrag.ImageTransparency = 1
		Look.TopBarDrag.Size = UDim2.fromScale(1, 1)
		Look.TopBarDrag.ZIndex = 2
		Look.TopBarDrag.Parent = Look.TopBar

		-- Window drags: grabbing the window during its open slide stops the slide where it was
		-- headed (it used to pull the window back until it ended, and a quick minimize snapped to
		-- the old spot); letting go keeps 36 pixels of the window on screen.
		Look.WindowDragHooks = {
			Begin = function()
				if Look.HomePosition and not Object.WindowClosing then
					SmoothTween(Canvas, TweenInfo.new(0), { Position = Look.HomePosition })
					Canvas.Position = Look.HomePosition
					Look.HomePosition = nil
				end
			end,
			End = function()
				if Theme.ApplyScale and not Theme.IsFullMax() then
					Theme.ApplyScale()
				end
			end,
		}
		Object.WindowDragHooks = Look.WindowDragHooks

		for _, signal in { Rows.StartDragEvent(References["CanvasGroup"], Look.TopBarDrag, nil, Look.WindowDragHooks) } do
			Object.Signals[#Object.Signals + 1] = signal
		end

		Look.PageTitle = Instance.new("TextLabel")
		Look.PageTitle.Name = "Title"
		Look.PageTitle.BackgroundTransparency = 1
		Look.PageTitle.FontFace = Font.new(Look.NunitoFont, Enum.FontWeight.ExtraBold, Enum.FontStyle.Normal)
		Look.PageTitle.RichText = true
		Look.PageTitle.Text = ""
		Look.PageTitle.TextSize = 28
		Look.PageTitle.TextXAlignment = Enum.TextXAlignment.Left
		Look.PageTitle.TextTruncate = Enum.TextTruncate.AtEnd
		Look.PageTitle.AnchorPoint = Vector2.new(0, 0.5)
		Look.PageTitle.Position = UDim2.new(0, 23, 0, 30)
		Look.PageTitle.Size = UDim2.new(1, -180, 0, 32)
		Look.PageTitle.ZIndex = 3
		Look.PageTitle.Parent = Look.TopBar

		Look.TopIcons = Instance.new("Frame")
		Look.TopIcons.Name = "Buttons"
		Look.TopIcons.AnchorPoint = Vector2.new(1, 0.5)
		Look.TopIcons.AutomaticSize = Enum.AutomaticSize.X
		Look.TopIcons.BackgroundTransparency = 1
		Look.TopIcons.Position = UDim2.new(1, -14, 0, 30)
		Look.TopIcons.Size = UDim2.fromOffset(0, 34)
		Look.TopIcons.ZIndex = 3
		Look.TopIcons.Parent = Look.TopBar

		Look.TopIconsLayout = Instance.new("UIListLayout")
		Look.TopIconsLayout.FillDirection = Enum.FillDirection.Horizontal
		Look.TopIconsLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
		Look.TopIconsLayout.VerticalAlignment = Enum.VerticalAlignment.Center
		Look.TopIconsLayout.SortOrder = Enum.SortOrder.LayoutOrder
		Look.TopIconsLayout.Padding = UDim.new(0, 6)
		Look.TopIconsLayout.Parent = Look.TopIcons

		Look.TopButtons = {}

		Look.TopButton = function(order, name)
			local Button = Instance.new("ImageButton")
			Button.Name = name
			Button.AutoButtonColor = false
			Button.BackgroundColor3 = Theme.Ink(Color3.new(1, 1, 1))
			Button.BackgroundTransparency = 1
			Button.BorderSizePixel = 0
			Button.Image = ""
			Button.LayoutOrder = order
			Button.Size = UDim2.fromOffset(34, 34)
			Button.ZIndex = 3
			Button.Parent = Look.TopIcons
			Look.SkinCorner(Button, 10)

			local Entry = { Button = Button, Glyphs = {}, Hover = false }
			Look.TopButtons[#Look.TopButtons + 1] = Entry

			return Entry
		end

		Look.GlyphLine = function(entry, width, rotation)
			local Line = Instance.new("Frame")
			Line.AnchorPoint = Vector2.new(0.5, 0.5)
			Line.BorderSizePixel = 0
			Line.Position = UDim2.fromScale(0.5, 0.5)
			Line.Rotation = rotation
			Line.Size = UDim2.fromOffset(width, 2)
			Line.ZIndex = 4
			Line.Parent = entry.Button
			Look.SkinCorner(Line, 1)
			entry.Glyphs[#entry.Glyphs + 1] = Line
		end

		Look.SearchEntry = Look.TopButton(1, "SearchButton")
		Look.SearchGlyph = Instance.new("ImageLabel")
		Look.SearchGlyph.AnchorPoint = Vector2.new(0.5, 0.5)
		Look.SearchGlyph.BackgroundTransparency = 1
		Look.SearchGlyph.Image = MenuIcons.Search
		Look.SearchGlyph.Position = UDim2.fromScale(0.5, 0.5)
		Look.SearchGlyph.Size = UDim2.fromOffset(17, 17)
		Look.SearchGlyph.ZIndex = 4
		Look.SearchGlyph.Parent = Look.SearchEntry.Button
		Look.SearchEntry.Image = Look.SearchGlyph

		Look.MinimizeEntry = Look.TopButton(2, "MinimizeButton")
		Look.GlyphLine(Look.MinimizeEntry, 13, 0)

		Look.CloseEntry = Look.TopButton(3, "CloseButton")
		Look.GlyphLine(Look.CloseEntry, 14, 45)
		Look.GlyphLine(Look.CloseEntry, 14, -45)

		References["Search"].Parent = Look.TopIcons
		References["Search"].LayoutOrder = 0
		References["Search"].Size = UDim2.fromOffset(220, 34)
		References["Search"].Visible = false
		References["UISizeConstraint_3"].MaxSize = Vector2.new(1/0, 58)
		References["UISizeConstraint_3"].MinSize = Vector2.new(0, 0)
		References["TextBox"].TextSize = 16
		References["TextBox"].Size = UDim2.new(1, -46, 0, 20)
		References["TextBox"].PlaceholderText = "Search features..."

		Look.PaintTopButtons = function()
			local Palette = Theme.GetPalette()

			for index = 1, #Look.TopButtons do
				local Entry = Look.TopButtons[index]
				local Color = Entry.Hover and Palette.Text or Theme.Ink(Color3.fromRGB(255, 240, 240))
				local Trans = Entry.Hover and 0 or 0.38

				SmoothTween(Entry.Button, EaseFast, {
					BackgroundTransparency = Entry.Hover and (Entry.HoverFill or 0.945) or (Entry.RestFill or 1),
				})

				if Entry.Label then
					SmoothTween(Entry.Label, EaseFast, {
						TextTransparency = Entry.Hover and 0.2 or 0.45,
					})
				end

				if Entry.Image then
					SmoothTween(Entry.Image, EaseFast, {
						ImageColor3 = Color,
						ImageTransparency = Trans,
					})
				end

				for glyphIndex = 1, #Entry.Glyphs do
					SmoothTween(Entry.Glyphs[glyphIndex], EaseFast, {
						BackgroundColor3 = Color,
						BackgroundTransparency = Trans,
					})
				end
			end
		end

		for index = 1, #Look.TopButtons do
			local Entry = Look.TopButtons[index]

			Object.Signals[#Object.Signals + 1] = Entry.Button.MouseEnter:Connect(function()
				Entry.Hover = true
				Look.PaintTopButtons()
			end)

			Object.Signals[#Object.Signals + 1] = Entry.Button.MouseLeave:Connect(function()
				Entry.Hover = false
				Look.PaintTopButtons()
			end)
		end

		-- With the window off the left edge these buttons are all that shows of the top bar, so they
		-- drag it too. A press that moved the window is not a click.
		Look.ButtonDragHooks = {
			Slop = Helpers.ClickSlop,
			Begin = function()
				Look.ButtonDragHooks.Moved = false
				Look.WindowDragHooks.Begin()
			end,
			End = Look.WindowDragHooks.End,
		}

		Look.WasDragged = function()
			local Moved = Look.ButtonDragHooks.Moved
			Look.ButtonDragHooks.Moved = false

			return Moved
		end

		for index = 1, #Look.TopButtons do
			for _, signal in { Rows.StartDragEvent(Canvas, Look.TopButtons[index].Button, nil, Look.ButtonDragHooks) } do
				Object.Signals[#Object.Signals + 1] = signal
			end
		end

		Look.PaintSkin = nil

		Look.SetSearchOpen = function(open)
			Look.SkinSearchOpen = open == true
			Look.PaintSkin()
		end

		Object.Signals[#Object.Signals + 1] = Look.SearchEntry.Button.MouseButton1Click:Connect(function()
			if Look.WasDragged() then
				return
			end

			if Object.SearchStyle == "Spotlight" and Object.OpenSearch then
				Object:OpenSearch()
				return
			end

			Look.SetSearchOpen(true)
			References["TextBox"]:CaptureFocus()
		end)

		Object.Signals[#Object.Signals + 1] = References["TextBox"].FocusLost:Connect(function()
			task.delay(0.15, function()
				if References["TextBox"]:IsFocused() or References["TextBox"].Text ~= "" then
					return
				end

				Look.SetSearchOpen(false)
			end)
		end)

		Object.Signals[#Object.Signals + 1] = Look.MinimizeEntry.Button.MouseButton1Click:Connect(function()
			if Look.WasDragged() then
				return
			end

			Look.MinimizeEntry.Hover = false
			Look.PaintTopButtons()
			Object:Minimize()
		end)

		Object.Signals[#Object.Signals + 1] = Look.CloseEntry.Button.MouseButton1Click:Connect(function()
			if Look.WasDragged() then
				return
			end

			Look.CloseEntry.Hover = false
			Look.PaintTopButtons()

			if type(config.OnCloseClick) == "function" then
				task.spawn(config.OnCloseClick, Object)
			else
				Object:Minimize()
			end
		end)

		Object.SetPageTitle = function(text)
			Look.PageTitle.Text = text or ""
		end

		Object.PlayPageTransition = function(withTitle)
			local Settle = TweenInfo.new(0.32, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)

			Shell.PageFade.GroupTransparency = 1
			SmoothTween(Shell.PageFade, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				GroupTransparency = 0,
			})

			if Theme.IsFullMax() then
				return
			end

			if withTitle then
				Look.PageTitle.TextTransparency = 1
				Look.PageTitle.Position = UDim2.new(0, 23, 0, 34)
				SmoothTween(Look.PageTitle, Settle, {
					Position = UDim2.new(0, 23, 0, 30),
					TextTransparency = 0,
				})
			end

			-- The page list holds every tab's sections, hidden ones too, so sliding it re-placed
			-- all of them each frame and hitched on big scripts. The fade above is free; the
			-- slide is opt-in (CreateWindow PageSlide = true, or Window.PageSlide = true).
			if Object.PageSlide then
				Shell.PageScroll.Position = UDim2.new(0, 15, 0, Look.SkinTopHeight + 10)
				SmoothTween(Shell.PageScroll, Settle, {
					Position = UDim2.new(0, 15, 0, Look.SkinTopHeight),
				})
			else
				SmoothTween(Shell.PageScroll, TweenInfo.new(0), {
					Position = UDim2.new(0, 15, 0, Look.SkinTopHeight),
				})
				Shell.PageScroll.Position = UDim2.new(0, 15, 0, Look.SkinTopHeight)
			end
		end

		Object.PageSlide = config.PageSlide == true

		Object.Skin = {
			TopBar = Look.TopBar,
			TopHeight = Look.SkinTopHeight,
			Title = Look.PageTitle,
			Mark = Look.Mark,
			SettingsGradient = Look.SettingsGradient,
		}

		-- The design-size frame inside the window. Sheets that cover the window (CreatePicker) go here,
		-- so they move, scale and fade with it.
		Object.DesignHost = Shell.DesignHost

		-- Background blur (Acrylic). CreateWindow Blur = false (or Acrylic = false) turns it off for
		-- this window; Settings > Acrylic or Library.SetAcrylic(false) turns it off everywhere.
		Look.WindowBlur = Helpers.Acrylic.Attach(Canvas, function()
			return References["UICorner"].CornerRadius.Offset
		end)

		Object.Acrylic = Look.WindowBlur

		Look.BlurWanted = function()
			return config.Blur ~= false and config.Acrylic ~= false and Theme.GetBlur()
		end

		Object.BlurWanted = Look.BlurWanted

		Look.SyncBlur = function()
			local Gui = References["ScreenGui"]
			local Allowed = Look.BlurWanted()
			local Show = Allowed
				and Canvas.Visible
				and not Object.WindowClosing
				and Gui ~= nil
				and Gui.Enabled

			Look.WindowBlur.SetEnabled(Show, not Allowed)
		end

		Object.Signals[#Object.Signals + 1] = Canvas:GetPropertyChangedSignal("Visible"):Connect(Look.SyncBlur)
		Object.SyncBlur = Look.SyncBlur
		Object.Signals[#Object.Signals + 1] = References["ScreenGui"]:GetPropertyChangedSignal("Enabled"):Connect(Look.SyncBlur)
		Canvas.Destroying:Connect(Look.WindowBlur.Destroy)

		Object.SetBlur = function(_, enabled)
			config.Blur = enabled ~= false
			config.Acrylic = nil

			if Look.PaintSkin then
				Look.PaintSkin()
			end

			if Object.HomeStage then
				Object.HomeStage.Paint()
			end
		end

		Object.SetAcrylic = Object.SetBlur

		Look.PaintSkin = function()
			local Palette = Theme.GetPalette()
			local Accent = Theme.GetAccent()
			local Second = AccentSecond()
			local Full = Theme.IsFullMax()
			local Glass = Theme.IsGlass()
			local Base = Look.BlurWanted() and (Palette.BlurTransparency or 0.2) or (Palette.WindowTransparency or 0.08)

			if Full and Object.CloseSearch then
				Object:CloseSearch(true)
			end

			Look.SkinBackdrop.Visible = Glass
			Look.SkinBackdrop.BackgroundTransparency = Theme.Transparency(Base)
			Look.BackdropGradient.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Palette.Backdrop1 or Palette.Window),
				ColorSequenceKeypoint.new(0.45, Palette.Backdrop2 or Palette.Window),
				ColorSequenceKeypoint.new(0.78, Palette.Backdrop3 or Palette.Window),
				ColorSequenceKeypoint.new(1, Palette.Backdrop4 or Palette.Window),
			})

			if Glass then
				Canvas.BackgroundTransparency = 1
			end

			Look.UpdateTopLeftGlow(Accent, Glass, Palette.GlowAlpha)
			Look.UpdateBottomRightGlow(Second, Glass, Palette.GlowSecondAlpha or 0)
			Look.SyncBlur()

			Look.MarkGradient.Color = AccentGradient()
			Look.SettingsGradient.Color = AccentGradient()

			Look.SkinBrandText.TextColor3 = Palette.Text
			Look.SkinVersionText.TextColor3 = Theme.Ink(Color3.fromRGB(255, 235, 235))
			Look.SkinVersionText.TextTransparency = 0.62
			Look.SkinVersionText.Visible = not Full
			Look.PageTitle.TextColor3 = Palette.Text
			-- Settings hides the page's own parts while it is open (Theme.Mount HidePageContent) and
			-- calls PaintSkin again once they are back, so a theme or layout change made in Settings
			-- neither shows them over the panel nor gets undone on close
			local Covered = Object.SettingsPanel ~= nil and Object.SettingsPanel.IsOpen()

			Look.NavLine.Visible = not Full and not Covered
			Look.TopBar.Visible = not Full
			Status.StatusBar.Visible = Full and not Covered
			Look.TopSheen.Visible = not Full
			Look.SyncOutlineReveal()

			if Full then
				Look.Mark.AnchorPoint = Vector2.new(0, 0.5)
				Look.Mark.Position = UDim2.new(0, 0, 0.5, 0)
				Look.Mark.Size = UDim2.fromOffset(34, 34)
				References["Search"].Visible = true
				References["TextBoxFrame"].Size = UDim2.new(1, -32, 1, -16)
				Shell.PageScroll.AnchorPoint = Vector2.new(0.5, 0.5)
				Shell.PageScroll.Position = UDim2.new(0.5, 0, 0.5, -Shell.StatusBarHeight / 2)
				Shell.PageScroll.Size = UDim2.new(1, -16, 1, -(16 + Shell.StatusBarHeight))
				References["UIPadding_2"].PaddingTop = UDim.new(0, 8)
				References["UIPadding_2"].PaddingBottom = UDim.new(0, 8)
				References["UIPadding_2"].PaddingLeft = UDim.new(0, 8)
				References["UIPadding_2"].PaddingRight = UDim.new(0, 8)
			else
				Look.Mark.AnchorPoint = Vector2.new(0, 0)
				Look.Mark.Position = UDim2.fromOffset(18, 18)
				Look.Mark.Size = UDim2.fromOffset(32, 32)
				References["Search"].Visible = Look.SkinSearchOpen
				References["TextBoxFrame"].Size = UDim2.fromScale(1, 1)
				Look.SearchEntry.Button.Visible = not Look.SkinSearchOpen
				Shell.PageScroll.AnchorPoint = Vector2.new(0, 0)
				Shell.PageScroll.Position = UDim2.new(0, 15, 0, Look.SkinTopHeight)
				Shell.PageScroll.Size = UDim2.new(1, -30, 1, -Look.SkinTopHeight)
				References["UIPadding_2"].PaddingTop = UDim.new(0, 2)
				References["UIPadding_2"].PaddingBottom = UDim.new(0, 14)
				References["UIPadding_2"].PaddingLeft = UDim.new(0, 8)
				References["UIPadding_2"].PaddingRight = UDim.new(0, 8)
			end

			References["TextBoxFrame"].BackgroundColor3 = Theme.Ink(Color3.new(1, 1, 1))
			References["TextBoxFrame"].BackgroundTransparency = 0.94
			References["UIStroke_2"].Color = Theme.Ink(Color3.new(1, 1, 1))
			References["UIStroke_2"].Transparency = 0.92
			References["UIStroke_2"].Thickness = 1
			References["TextBox"].TextColor3 = Palette.Text

			Look.PaintTopButtons()

			-- The restore chip is a dark glass tile with a white logo in every state. It used to be a
			-- white fill under an accent gradient, which fought the theme's Chip colour and the hover
			-- tween, so the chip and its logo flipped between bright and dark red.
			References["FloatingMaximize"].BackgroundColor3 = Palette.Chip
			References["FloatingMaximize"].BackgroundTransparency = 0
			References["UIStroke_16"].Color = Theme.Ink(Color3.new(1, 1, 1))
			References["UIStroke_16"].Transparency = 0.86
			References["ImageLabel_13"].ImageColor3 = Theme.Ink(Color3.fromRGB(255, 240, 240))
			Look.ChipGradient.Enabled = false
		end

		Look.PaintSkin()
		ThemeListenFor(Object, Look.PaintSkin)

		-- a Settings > Transparency drag repaints only the glass, not every control
		Look.PaintGlass = function()
			local Palette = Theme.GetPalette()
			local Base = Look.BlurWanted() and (Palette.BlurTransparency or 0.2) or (Palette.WindowTransparency or 0.08)

			Look.SkinBackdrop.BackgroundTransparency = Theme.Transparency(Base)
		end

		Object.Signals[#Object.Signals + 1] = { Disconnect = Theme.ListenTransparency(Look.PaintGlass) }
		-- Full max chrome, section columns, restore chip.
		local Chrome = {}
		Chrome.ChromeSnap = nil
		Chrome.ColumnBucket = nil

		Chrome.CaptureChrome = function()
			if Chrome.ChromeSnap then
				return
			end

			local BrandText = References["BrandText"]
			local TabList = References["UIListLayout"]
			local TabPad = References["UIPadding"]
			local TabScroll = References["ScrollingFrame"]

			Chrome.ChromeSnap = {
				BodyDirection = References["UIListLayout_9"].FillDirection,
				BodyVertical = References["UIListLayout_9"].VerticalFlex,
				BodyHorizontal = References["UIListLayout_9"].HorizontalFlex,
				NavSize = References["Navigation"].Size,
				PageSize = References["Page"].Size,
				HostSize = Shell.DesignHost.Size,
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

		Chrome.RestoreChrome = function()
			local Snap = Chrome.ChromeSnap
			local BrandText = References["BrandText"]
			local TabList = References["UIListLayout"]
			local TabPad = References["UIPadding"]
			local TabScroll = References["ScrollingFrame"]

			References["UIListLayout_9"].FillDirection = Snap.BodyDirection
			References["UIListLayout_9"].VerticalFlex = Snap.BodyVertical
			References["UIListLayout_9"].HorizontalFlex = Snap.BodyHorizontal
			References["Navigation"].Size = Snap.NavSize
			References["Page"].Size = Snap.PageSize
			-- the window's current design size, not the one from the snapshot: the grip may have
			-- resized it since, and the outer frame already has the new size
			Shell.DesignHost.Size = UDim2.fromOffset(Theme.GetWindowSize())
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

			Shell.TitleRow.Visible = false
			Shell.TabRow.Visible = false
			Shell.TitleRow.Parent = nil
			Shell.TabRow.Parent = nil
			Shell.Subtitle.Visible = false
			Shell.BrandFlex.Parent = nil
			Shell.TabsFlex.Parent = nil
			Shell.BodyPad.PaddingTop = UDim.new(0, 0)
			Shell.BodyPad.PaddingBottom = UDim.new(0, 0)
			Shell.BodyPad.PaddingLeft = UDim.new(0, 0)
			Shell.BodyPad.PaddingRight = UDim.new(0, 0)
		end

		Chrome.ApplyFullChrome = function()
			local BrandText = References["BrandText"]

			References["UIListLayout_9"].FillDirection = Enum.FillDirection.Vertical
			References["UIListLayout_9"].VerticalFlex = Enum.UIFlexAlignment.None
			References["UIListLayout_9"].HorizontalFlex = Enum.UIFlexAlignment.Fill
			References["UIListLayout_2"].VerticalFlex = Enum.UIFlexAlignment.None

			References["Navigation"].Size = UDim2.new(1, 0, 0, 116)
			References["Navigation"].BackgroundTransparency = 1
			References["Page"].Size = UDim2.new(1, 0, 1, -116)
			References["Page"].BackgroundTransparency = 1
			Shell.DesignHost.Size = UDim2.fromScale(1 / Theme.AppliedScale(), 1 / Theme.AppliedScale())
			References["UICorner"].CornerRadius = UDim.new(0, 0)

			Shell.BodyPad.PaddingTop = UDim.new(0, 12)
			Shell.BodyPad.PaddingBottom = UDim.new(0, 8)
			Shell.BodyPad.PaddingLeft = UDim.new(0, 28)
			Shell.BodyPad.PaddingRight = UDim.new(0, 28)

			Shell.TitleRow.Visible = true
			Shell.TabRow.Visible = true
			Shell.TitleRow.Parent = References["Navigation"]
			Shell.TabRow.Parent = References["Navigation"]
			Shell.BrandFlex.Parent = References["Brand"]
			Shell.TabsFlex.Parent = References["Tabs"]

			References["Brand"].Parent = Shell.TitleRow
			References["Brand"].LayoutOrder = 1
			References["Brand"].Size = UDim2.new(0, 280, 1, 0)
			Shell.BrandFlex.FlexMode = Enum.UIFlexMode.Fill
			BrandText.TextScaled = false
			BrandText.TextSize = 22
			BrandText.AnchorPoint = Vector2.new(0, 0)
			BrandText.Position = UDim2.fromOffset(48, 6)
			BrandText.Size = UDim2.new(1, -16, 0, 24)
			Shell.Subtitle.Visible = true

			References["Tabs"].Parent = Shell.TabRow
			References["Tabs"].LayoutOrder = 1
			References["Tabs"].Size = UDim2.new(0, 200, 1, 0)
			Shell.TabsFlex.FlexMode = Enum.UIFlexMode.Fill

			References["Search"].Parent = Shell.TabRow
			References["Search"].LayoutOrder = 2
			References["Search"].Size = UDim2.fromOffset(210, 58)

			References["Menu"].Parent = Shell.TabRow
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

		Chrome.FlowSpans = {
			ActionLabel = true,
			ActionLabelGroupGap = true,
			ActionSeparator = true,
			ActionParagraph = true,
			ActionDropdown2 = true,
			ActionGrid = true,
		}

		Chrome.ApplySectionFlow = nil
		Chrome.ApplySectionFlow = function(section)
			if not section or not section.References then
				return
			end

			local Full = Theme.IsFullMax()
			local RowScale = 1
			local RowOffset = 0

			if Full then
				RowScale, RowOffset = Helpers.PageColumnMetrics(Shell.PageScroll)
				section.ColumnScale = 1
				section.ColumnOffset = -8
			else
				section.ColumnScale = nil
				section.ColumnOffset = nil
			end

			local Limit = section.References["UISizeConstraint_7"]

			if Limit then
				Limit.MinSize = Vector2.new(Full and 0 or 340, 0)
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
				SectionStroke.Transparency = 1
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
					Layout.Padding = UDim.new(0, Rows.ActionsListLayoutPadding)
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

						Chrome.ApplySectionFlow(section)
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

				local Span = Chrome.FlowSpans[Child.Name]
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
			Chrome.ApplySectionFlow(section)
		end

		Chrome.RefreshColumns = function(force)
			if not Shell.DesignHost.Parent then
				return
			end

			local Scale = nil

			if Theme.IsFullMax() then
				Scale = Helpers.PageColumnMetrics(Shell.PageScroll)
			end

			local Bucket = Scale or 0

			if not force and Bucket == Chrome.ColumnBucket then
				return
			end

			Chrome.ColumnBucket = Bucket

			for tabIndex = 1, #Object.Tabs do
				local Tab = Object.Tabs[tabIndex]

				if Tab.ApplyFullMax then
					Tab.ApplyFullMax(Theme.IsFullMax())
				end

				local Sections = Tab.Sections

				for sectionIndex = 1, #Sections do
					local Section = Sections[sectionIndex]
					Chrome.ApplySectionFlow(Section)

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

		Chrome.ApplyChrome = function()
			if not Shell.DesignHost.Parent then
				return
			end

			Chrome.CaptureChrome()
			Chrome.RestoreChrome()

			if Theme.IsFullMax() then
				Chrome.ApplyFullChrome()
			end

			Chrome.RefreshColumns(true)
			Status.PaintStatus()
			Look.PaintSkin()
		end

		ThemeListenFor(Object, Chrome.ApplyChrome)

		Object.Signals[#Object.Signals + 1] = Runtime.TrackInterfaceConnection(Shell.PageScroll:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
			if Theme.IsFullMax() then
				Chrome.RefreshColumns(false)
			end
		end))

		task.spawn(function()
			local MarketplaceService = game:GetService("MarketplaceService")
			local Ok, Info = pcall(MarketplaceService.GetProductInfo, MarketplaceService, game.PlaceId)

			if Ok and type(Info) == "table" and type(Info.Name) == "string" and Shell.Subtitle.Parent then
				Shell.Subtitle.Text = Info.Name
			end
		end)

		Chrome.Stats = cloneref(game:GetService("Stats"))

		Chrome.ReadPing = function()
			local Ok, Value = pcall(function()
				return Chrome.Stats.Network.ServerStatsItem["Data Ping"]:GetValue()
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
				local Ping = Chrome.ReadPing()

				if Ping then
					Status.PingLabel.Text = string.format("%dms", Ping)
				end

				task.wait(1)
			end
		end)

		Chrome.HoverState = {}
		Chrome.FrameTweenObject = CreateTween(References["FloatingMaximize"])
		Chrome.DragStartedPosition = nil
		Chrome.DragEndedPosition = nil
	
		Chrome.FrameTweenObject.UpdateProperty({
			BackgroundColor3 = true;
			Size = true;
		})
	
		Chrome.MouseModal = Instance.new("TextButton")
		Chrome.MouseModal.Name = "MouseModal"
		Chrome.MouseModal.Modal = true
		Chrome.MouseModal.AutoButtonColor = false
		Chrome.MouseModal.Active = false
		Chrome.MouseModal.BackgroundTransparency = 1
		Chrome.MouseModal.Text = ""
		Chrome.MouseModal.Size = UDim2.fromOffset(0, 0)
		Chrome.MouseModal.Visible = References["CanvasGroup"].Visible
		Chrome.MouseModal.Parent = References["ScreenGui"]

		-- Open means visible and not in the middle of its close animation: the CanvasGroup stays
		-- Visible until the fade-out ends, so a quick second press of the menu key used to close again.
		Chrome.IsWindowShown = function()
			if Object.HomeStage and Object.HomeStage.Open then
				return true
			end

			return References["CanvasGroup"].Visible and not Object.WindowClosing
		end

		Object.Maximize = function(self)
			if Chrome.IsWindowShown() then
				return
			end

			if Object.PlayWindowOpen then
				Object.PlayWindowOpen()
			else
				References["CanvasGroup"].Visible = true
				References["FloatingMaximize"].Visible = false
			end
			Library.OnWindowVisibilityChanged:Fire(Object, true)
		end
	
		Object.Minimize = function(self)
			if not Chrome.IsWindowShown() then
				return
			end

			Object:SearchHideSuggestions()

			if Library.CloseOpenMiniDropdown then
				Library.CloseOpenMiniDropdown()
			end

			if Object.SettingsPanel then
				Object.SettingsPanel.Close()
			end

			if Object.PlayWindowClose then
				Object.PlayWindowClose()
			else
				References["CanvasGroup"].Visible = false
				References["FloatingMaximize"].Visible = true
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
			Chrome.HoverState.Hovering = false
			
			Chrome.FrameTweenObject.SetProperty({
				BackgroundColor3 = Theme.GetPalette().Chip;
				Size = UDim2.new(0, 44, 0, 44)
			})
	
			Chrome.FrameTweenObject.RestoreProperty()
	
			if not Chrome.IsWindowShown() then
				Object:Maximize()
			else
				Object:Minimize()
			end
		end
	
		Chrome.MaximizeChipMoved = false

		Chrome.PlaceMaximizeChip = function()
			if Chrome.MaximizeChipMoved or Object.WindowAnimating or not References["FloatingMaximize"].Parent then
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

		Chrome.PlaceMaximizeChip()
		References["CanvasGroup"]:GetPropertyChangedSignal("AbsolutePosition"):Connect(Chrome.PlaceMaximizeChip)
		References["CanvasGroup"]:GetPropertyChangedSignal("AbsoluteSize"):Connect(Chrome.PlaceMaximizeChip)
	
		Object.SearchFilteredInstances = {}
		Object.SearchVisibleInstances = {}

		-- Search suggestions.
		local Search = {}
		Search.SuggestMaxRows = 10
		Search.SuggestVisibleRows = 5
		Search.SuggestRowHeight = function()
			return math.max(30, math.floor(44 * LayoutScale(References["TextBoxFrame"]) + 0.5))
		end

		Search.SuggestTitleSize = function()
			return math.max(12, math.floor(15 * LayoutScale(References["TextBoxFrame"]) + 0.5))
		end

		Search.SuggestPathSize = function()
			return math.max(10, math.floor(12 * LayoutScale(References["TextBoxFrame"]) + 0.5))
		end
		Search.SuggestRows = {}
		Search.CurrentEntries = {}
		Search.SelectedIndex = 0
		Search.Teardown = false

		ThemeListenFor(Object, function()
			local Palette = Theme.GetPalette()

			for index = 1, #Search.SuggestRows do
				local Row = Search.SuggestRows[index]

				Row.Path.TextColor3 = Palette.Muted
				Row.Title.TextColor3 = Palette.Text
			end
		end)

		Search.ApplyRowHighlight = function()
			for index = 1, #Search.SuggestRows do
				local Row = Search.SuggestRows[index]

				if not Row.Button.Visible then
					continue
				end

				Row.Button.BackgroundColor3 = Theme.Ink(Color3.new(1, 1, 1))
				Row.Button.BackgroundTransparency = index == Search.SelectedIndex and 0.93 or 1
			end
		end

		Search.SuggestPanel = Instance.new("CanvasGroup")
		Search.SuggestPanel.Name = "SearchSuggestions"
		Search.SuggestPanel.Visible = false
		Search.SuggestPanel.Active = false
		Search.SuggestPanel.BackgroundColor3 = Theme.GetPalette().Popover or References["Navigation"].BackgroundColor3
		Search.SuggestPanel.BackgroundTransparency = 0.04
		Search.SuggestPanel.BorderSizePixel = 0
		Search.SuggestPanel.AnchorPoint = Vector2.new(0, 0)
		Search.SuggestPanel.Position = UDim2.fromOffset(0, 0)
		Search.SuggestPanel.Size = UDim2.fromOffset(0, 0)
		Search.SuggestPanel.ZIndex = 5
		Search.SuggestPanel.ClipsDescendants = true
		Search.SuggestPanel.Parent = References["ScreenGui"]
		Object.SearchSuggestPanel = Search.SuggestPanel

		-- Color picker popover.
		local Picker = {}
		Picker.OverlayGui = Instance.new("ScreenGui")
		Picker.OverlayGui.Name = "NativeColorPickerOverlay"
		Picker.OverlayGui.ResetOnSpawn = false
		Picker.OverlayGui.DisplayOrder = 1001
		Picker.OverlayGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
		Picker.OverlayGui.IgnoreGuiInset = true
		Picker.OverlayGui.Enabled = true
		Picker.OverlayGui.Parent = Parent

		Picker.ModalVeil = Instance.new("Frame")
		Picker.ModalVeil.Name = "ColorPickerVeil"
		Picker.ModalVeil.Visible = false
		Picker.ModalVeil.Active = true
		Picker.ModalVeil.BackgroundTransparency = 1
		Picker.ModalVeil.BorderSizePixel = 0
		Picker.ModalVeil.Size = UDim2.fromScale(1, 1)
		Picker.ModalVeil.ZIndex = 1
		Picker.ModalVeil.Parent = Picker.OverlayGui

		-- blocks the world while the picker is open; an inactive button, so no hover cursor
		do
			local Sink = Instance.new("TextButton")
			Sink.Name = "InputSink"
			Sink.Active = false
			Sink.Selectable = false
			Sink.AutoButtonColor = false
			Sink.BackgroundTransparency = 1
			Sink.BorderSizePixel = 0
			Sink.Text = ""
			Sink.Size = UDim2.fromScale(1, 1)
			Sink.Parent = Picker.ModalVeil
			Object.ColorPickerVeilSink = Sink
		end

		if config.HoverCursor ~= true then
			Theme.GuardCursor(Picker.OverlayGui)
		end

		Object.ColorPickerOverlayGui = Picker.OverlayGui

		-- Watermark: a glass pill with the brand mark, the site, FPS, ping, and the time.
		-- Settings > Watermark turns it off or moves it. CreateWindow{ Watermark = false } leaves it out;
		-- Watermark = "BottomLeft" (or another spot) is the starting spot until the player picks one.
		do
			local WatermarkFont = "rbxasset://fonts/families/Nunito.json"
			local WatermarkAllowed = config.Watermark ~= false

			if type(config.Watermark) == "string" then
				Theme.SetWatermarkDefault(config.Watermark)
			end

			local WatermarkGui = Instance.new("ScreenGui")
			WatermarkGui.Name = "NativeWatermark"
			WatermarkGui.ResetOnSpawn = false
			WatermarkGui.DisplayOrder = 999
			WatermarkGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
			WatermarkGui.IgnoreGuiInset = true
			WatermarkGui.Enabled = false
			WatermarkGui.Parent = Parent
			Object.WatermarkGui = WatermarkGui

			local Pill = Instance.new("Frame")
			Pill.Name = "Watermark"
			Pill.AutomaticSize = Enum.AutomaticSize.X
			Pill.BackgroundColor3 = Color3.new(1, 1, 1)
			Pill.BorderSizePixel = 0
			Pill.Size = UDim2.fromOffset(0, Theme.WatermarkHeight)
			Pill.Parent = WatermarkGui
			Object.Watermark = Pill

			local PillCorner = Instance.new("UICorner")
			PillCorner.CornerRadius = UDim.new(1, 0)
			PillCorner.Parent = Pill

			local PillStroke = Instance.new("UIStroke")
			PillStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			PillStroke.Color = Theme.Ink(Color3.new(1, 1, 1))
			PillStroke.Transparency = 0
			PillStroke.Parent = Pill

			-- the edge fades from rose on the left to a faint white on the right
			local PillStrokeGradient = Instance.new("UIGradient")
			PillStrokeGradient.Parent = PillStroke

			-- soft accent halo under the pill
			local PillGlow = Instance.new("ImageLabel")
			PillGlow.Name = "Glow"
			PillGlow.Active = false
			PillGlow.BackgroundTransparency = 1
			PillGlow.Image = ResolveAsset("rbxassetid://8992230677")
			PillGlow.ImageTransparency = 0.84
			PillGlow.ZIndex = 0
			PillGlow.Parent = WatermarkGui
			Pill.ZIndex = 1

			local SyncGlow = function()
				local Anchor = Pill.AnchorPoint
				local Size = Pill.AbsoluteSize

				PillGlow.AnchorPoint = Anchor
				PillGlow.Position = Pill.Position + UDim2.fromOffset(Anchor.X * 40 - 20, Anchor.Y * 40 - 20)
				PillGlow.Size = UDim2.fromOffset(Size.X + 40, Size.Y + 40)
			end

			Pill:GetPropertyChangedSignal("AbsoluteSize"):Connect(SyncGlow)
			Pill:GetPropertyChangedSignal("Position"):Connect(SyncGlow)
			Pill:GetPropertyChangedSignal("AnchorPoint"):Connect(SyncGlow)

			-- Ember glass: see-through fill with the accent glowing in from the left, over the blur
			local PillGradient = Instance.new("UIGradient")
			PillGradient.Parent = Pill

			local PillPad = Instance.new("UIPadding")
			PillPad.PaddingLeft = UDim.new(0, 15)
			PillPad.PaddingRight = UDim.new(0, 15)
			PillPad.Parent = Pill

			local PillLayout = Instance.new("UIListLayout")
			PillLayout.FillDirection = Enum.FillDirection.Horizontal
			PillLayout.VerticalAlignment = Enum.VerticalAlignment.Center
			PillLayout.SortOrder = Enum.SortOrder.LayoutOrder
			PillLayout.Padding = UDim.new(0, 11)
			PillLayout.Parent = Pill

			local InkParts = {}

			local WatermarkText = function(name, order, weight, text)
				local Label = Instance.new("TextLabel")
				Label.Name = name
				Label.AutomaticSize = Enum.AutomaticSize.X
				Label.BackgroundTransparency = 1
				Label.FontFace = Font.new(WatermarkFont, weight, Enum.FontStyle.Normal)
				Label.LayoutOrder = order
				Label.RichText = true
				Label.Size = UDim2.fromOffset(0, 20)
				Label.Text = text
				Label.TextColor3 = Theme.Ink(Color3.new(1, 1, 1))
				Label.TextSize = 13
				Label.Parent = Pill
				InkParts[Label] = "TextColor3"

				return Label
			end

			local WatermarkDivider = function(order)
				local Divider = Instance.new("Frame")
				Divider.BackgroundColor3 = Theme.Ink(Color3.new(1, 1, 1))
				Divider.BackgroundTransparency = 0.76
				Divider.BorderSizePixel = 0
				Divider.LayoutOrder = order
				Divider.Size = UDim2.fromOffset(1, 14)
				Divider.Parent = Pill
				InkParts[Divider] = "BackgroundColor3"

				return Divider
			end

			local SiteText = type(config.WatermarkText) == "string" and config.WatermarkText or "getnative.cc"
			local SiteLabel = WatermarkText("Site", 2, Enum.FontWeight.ExtraBold, SiteText)

			-- "get<native>.cc": the name between "get" and the domain ending is picked out in rose.
			local PaintSite = function(accent)
				local Head, Middle, Tail = string.match(SiteText, "^(get)(.-)(%.[%w%.]+)$")

				if not Head or Middle == "" then
					SiteLabel.Text = SiteText
					return
				end

				local Rose = accent:Lerp(Theme.Ink(Color3.new(1, 1, 1)), 0.62)

				SiteLabel.Text = string.format(
					'%s<font color="#%02X%02X%02X">%s</font>%s',
					Head,
					math.floor(Rose.R * 255 + 0.5),
					math.floor(Rose.G * 255 + 0.5),
					math.floor(Rose.B * 255 + 0.5),
					Middle,
					Tail
				)
			end
			local FpsDivider = WatermarkDivider(3)
			local FpsLabel = WatermarkText("Fps", 4, Enum.FontWeight.SemiBold, "")
			local PingDivider = WatermarkDivider(5)
			local PingLabel = WatermarkText("Ping", 6, Enum.FontWeight.SemiBold, "")
			local TimeDivider = WatermarkDivider(7)
			local TimeLabel = WatermarkText("Time", 8, Enum.FontWeight.SemiBold, "")
			local WatermarkItems = {
				{ Name = "Name", Label = SiteLabel },
				{ Name = "FPS", Label = FpsLabel, Divider = FpsDivider },
				{ Name = "Ping", Label = PingLabel, Divider = PingDivider },
				{ Name = "Time", Label = TimeLabel, Divider = TimeDivider },
			}

			-- room for 3 digits so the pill does not twitch as the numbers change
			for _, Pair in { { FpsLabel, 46 }, { PingLabel, 40 }, { TimeLabel, config.WatermarkClock == "24h" and 34 or 50 } } do
				local Floor = Instance.new("UISizeConstraint")
				Floor.MinSize = Vector2.new(Pair[2], 0)
				Floor.Parent = Pair[1]
			end

			local WatermarkBlur = Helpers.Acrylic.Attach(Pill, function()
				return Theme.WatermarkHeight / 2
			end)

			-- the pill is thin, so blur nearly all of it
			WatermarkBlur.Inset = 2

			local WatermarkStats = cloneref(game:GetService("Stats"))
			local WatermarkGuiService = game:GetService("GuiService")

			local WatermarkPlace = function()
				local On, Corner = Theme.GetWatermark()
				local Inset = WatermarkGuiService:GetGuiInset().Y
				local TopRow = Inset > 0 and Inset / 2 or 0

				WatermarkGui.Enabled = WatermarkAllowed and On

				local Shown = Theme.GetWatermarkParts()
				local HasLeft = false

				for _, Item in WatermarkItems do
					Item.Label.Visible = Shown[Item.Name]

					if Item.Divider then
						Item.Divider.Visible = Shown[Item.Name] and HasLeft
					end

					HasLeft = HasLeft or Shown[Item.Name]
				end

				if Corner == "TopLeft" then
					-- under Roblox's buttons
					Pill.AnchorPoint = Vector2.new(0, 0)
					Pill.Position = UDim2.new(0, 16, 0, Inset > 0 and Inset + 8 or 12)
				elseif Corner == "BottomLeft" then
					Pill.AnchorPoint = Vector2.new(0, 1)
					Pill.Position = UDim2.new(0, 16, 1, -16)
				elseif Corner == "BottomRight" then
					Pill.AnchorPoint = Vector2.new(1, 1)
					Pill.Position = UDim2.new(1, -16, 1, -16)
				elseif TopRow > 0 then
					-- in Roblox's top bar row, level with its buttons
					Pill.AnchorPoint = Vector2.new(Corner == "Center" and 0.5 or 1, 0.5)
					Pill.Position = UDim2.new(Corner == "Center" and 0.5 or 1, Corner == "Center" and 0 or -16, 0, TopRow)
				else
					Pill.AnchorPoint = Vector2.new(Corner == "Center" and 0.5 or 1, 0)
					Pill.Position = UDim2.new(Corner == "Center" and 0.5 or 1, Corner == "Center" and 0 or -16, 0, 12)
				end

				WatermarkBlur.SetEnabled(WatermarkGui.Enabled and Theme.GetBlur())
			end

			local WatermarkPaint = function()
				if not Pill.Parent then
					return
				end

				local Palette = Theme.GetPalette()
				local Accent = AccentColor()
				local Dark = Palette.Popover or Palette.Navigation

				PillGradient.Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Palette.Halo and Accent or Dark),
					ColorSequenceKeypoint.new(0.45, Palette.Halo and Dark:Lerp(Accent, 0.1) or Dark),
					ColorSequenceKeypoint.new(1, Dark),
				})
				PillGradient.Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, Theme.GetBlur() and 0.56 or 0.36),
					NumberSequenceKeypoint.new(0.45, Theme.GetBlur() and 0.48 or 0.28),
					NumberSequenceKeypoint.new(1, Theme.GetBlur() and 0.42 or 0.22),
				})
				Pill.BackgroundTransparency = 0

				for item, property in InkParts do
					item[property] = Theme.Ink(Color3.new(1, 1, 1))
				end

				PillStroke.Color = Theme.Ink(Color3.new(1, 1, 1))
				PillStrokeGradient.Color = ColorSequence.new(Accent:Lerp(Theme.Ink(Color3.new(1, 1, 1)), 0.35), Theme.Ink(Color3.new(1, 1, 1)))
				PillStrokeGradient.Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0.5),
					NumberSequenceKeypoint.new(1, 0.82),
				})
				PillGlow.ImageColor3 = Accent
				PillGlow.Visible = WatermarkGui.Enabled and Palette.Halo == true
				PaintSite(Accent)

				WatermarkPlace()
			end

			local WatermarkTick = function(fps)
				local PingMs = nil
				local Ok, Value = pcall(function()
					return WatermarkStats.Network.ServerStatsItem["Data Ping"]:GetValue()
				end)

				if Ok and type(Value) == "number" then
					PingMs = Value
				else
					local PingOk, Seconds = pcall(function()
						return Players.LocalPlayer:GetNetworkPing()
					end)

					PingMs = PingOk and type(Seconds) == "number" and Seconds * 2000 or 0
				end

				FpsLabel.Text = string.format('<b>%d</b> <font transparency="0.45">fps</font>', math.floor(fps + 0.5))
				PingLabel.Text = string.format('<b>%d</b> <font transparency="0.45">ms</font>', math.floor(PingMs + 0.5))

				local Now = os.date("*t")

				if config.WatermarkClock == "24h" then
					TimeLabel.Text = string.format("<b>%02d:%02d</b>", Now.hour, Now.min)
				else
					local Hour = Now.hour % 12

					TimeLabel.Text = string.format('<b>%d:%02d</b> <font transparency="0.45">%s</font>', Hour == 0 and 12 or Hour, Now.min, Now.hour < 12 and "AM" or "PM")
				end

				WatermarkPlace()
			end

			local WatermarkFrames, WatermarkElapsed = 0, 0
			local WatermarkBeat = nil

			WatermarkBeat = RunService.Heartbeat:Connect(function(deltaTime)
				if not WatermarkGui.Parent then
					WatermarkBeat:Disconnect()
					WatermarkBlur.Destroy()
					return
				end

				WatermarkFrames += 1
				WatermarkElapsed += deltaTime

				if WatermarkElapsed >= 0.5 then
					WatermarkTick(WatermarkFrames / WatermarkElapsed)
					WatermarkFrames, WatermarkElapsed = 0, 0
				end
			end)
			Object.Signals[#Object.Signals + 1] = WatermarkBeat

			Object.WatermarkUnlisten = Theme.ListenWatermark(function()
				WatermarkPlace()

				if References["Notifications"] then
					Theme.PlaceNoticeHost(References["Notifications"])
				end
			end)
			ThemeListenFor(Object, WatermarkPaint)

			-- Window:SetWatermark(false) hides it, (true) shows it, ("BottomLeft") shows it there.
			-- Saved like the Settings pick.
			Object.SetWatermark = function(_, value, corner)
				if type(value) == "string" then
					Theme.SetWatermark(true, value)
				else
					Theme.SetWatermark(value ~= false, corner)
				end
			end

			Object.SetWatermarkText = function(_, text)
				SiteText = tostring(text or "getnative.cc")
				PaintSite(AccentColor())
			end

			WatermarkTick(60)
			WatermarkPaint()

			if References["Notifications"] then
				Theme.PlaceNoticeHost(References["Notifications"])
			end
		end
		Object.ColorPickerModalVeil = Picker.ModalVeil

		Picker.PopoverRoot, Picker.SvBase, Picker.Reticle, Picker.HueStrip, Picker.HueCursor, Picker.Preview, Picker.ChannelBoxes = nil

		do
			-- Frost color picker: a glass sheet with a rounded colour square, a pill hue slider, a preview
			-- dot with the hex field (the RGB chip swaps it for R / G / B fields), and quick colour dots
			-- (the theme accent first, or the picker's own config.Swatches). The Host table keeps every
			-- field the old popover had (Root, Preview, SvBase, Reticle, HueStrip, HueCursor, ChannelBoxes).
			local ColorPickerPad = 12
			local ColorPickerInner = Helpers.ColorPickerPopoverWidth - ColorPickerPad * 2
			local ColorPickerSvHeight = 124
			local ColorPickerHueTop = ColorPickerPad + ColorPickerSvHeight + 8
			local ColorPickerRowTop = ColorPickerHueTop + 22 + 8
			local ColorPickerDotsTop = ColorPickerRowTop + 30 + 12
			local ColorPickerFont = "rbxasset://fonts/families/Nunito.json"
			local ColorPickerQuickColors = {
				Color3.fromRGB(255, 122, 198),
				Color3.fromRGB(111, 139, 255),
				Color3.fromRGB(167, 123, 255),
				Color3.fromRGB(54, 211, 154),
				Color3.fromRGB(255, 181, 71),
			}

			local ColorPickerRound = function(parent, radius)
				local Corner = Instance.new("UICorner")
				Corner.CornerRadius = radius and UDim.new(0, radius) or UDim.new(1, 0)
				Corner.Parent = parent

				return Corner
			end

			local ColorPickerEdge = function(parent, transparency, thickness)
				local Stroke = Instance.new("UIStroke")
				Stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
				Stroke.Color = Theme.Ink(Color3.new(1, 1, 1))
				Stroke.Transparency = transparency
				Stroke.Thickness = thickness or 1
				Stroke.Parent = parent

				return Stroke
			end

			local ColorPickerWell = function(parent, name, position, size)
				local Well = Instance.new("Frame")
				Well.Name = name
				Well.BackgroundColor3 = Color3.new(0, 0, 0)
				Well.BackgroundTransparency = 0.78
				Well.BorderSizePixel = 0
				Well.Position = position
				Well.Size = size
				Well.ZIndex = 3
				Well.Parent = parent
				ColorPickerRound(Well, 9)

				return Well, ColorPickerEdge(Well, 0.93)
			end

			Picker.PopoverRoot = Instance.new("CanvasGroup")
			Picker.PopoverRoot.Name = "ColorPickerPopover"
			Picker.PopoverRoot.Visible = false
			Picker.PopoverRoot.Active = true
			Picker.PopoverRoot.BackgroundColor3 = Color3.fromRGB(36, 28, 36)
			Picker.PopoverRoot.BackgroundTransparency = 0.04
			Picker.PopoverRoot.BorderSizePixel = 0
			Picker.PopoverRoot.AnchorPoint = Vector2.new(1, 0)
			Picker.PopoverRoot.Position = UDim2.fromOffset(0, 0)
			Picker.PopoverRoot.Size = UDim2.fromOffset(Helpers.ColorPickerPopoverWidth, Helpers.ColorPickerPopoverHeight)
			Picker.PopoverRoot.ZIndex = 2
			Picker.PopoverRoot.Parent = Picker.OverlayGui

			ColorPickerRound(Picker.PopoverRoot, 16)
			local ColorPickerPopoverStroke = ColorPickerEdge(Picker.PopoverRoot, 0.9)

			-- Glass like the dropdown sheet: blurred world behind, see-through tint with an accent wash.
			local ColorPickerBlur = Helpers.Acrylic.Attach(Picker.PopoverRoot, function()
				return 16
			end)

			local ColorPickerTint = Instance.new("Frame")
			ColorPickerTint.Name = "Tint"
			ColorPickerTint.Active = false
			ColorPickerTint.BackgroundColor3 = AccentColor()
			ColorPickerTint.BorderSizePixel = 0
			ColorPickerTint.Size = UDim2.fromScale(1, 1)
			ColorPickerTint.ZIndex = 2
			ColorPickerTint.Parent = Picker.PopoverRoot

			local ColorPickerTintCorner = Instance.new("UICorner")
			ColorPickerTintCorner.CornerRadius = UDim.new(0, 16)
			ColorPickerTintCorner.Parent = ColorPickerTint

			local ColorPickerTintGradient = Instance.new("UIGradient")
			ColorPickerTintGradient.Rotation = 35
			ColorPickerTintGradient.Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.8),
				NumberSequenceKeypoint.new(0.55, 1),
				NumberSequenceKeypoint.new(1, 1),
			})
			ColorPickerTintGradient.Parent = ColorPickerTint

			Picker.PopoverRoot.Destroying:Connect(ColorPickerBlur.Destroy)

			Picker.PopoverRoot:GetPropertyChangedSignal("Visible"):Connect(function()
				ColorPickerBlur.SetEnabled(Picker.PopoverRoot.Visible and Theme.GetBlur())

				if Picker.PopoverRoot.Visible then
					Picker.PopoverRoot.GroupTransparency = 1
					SmoothTween(Picker.PopoverRoot, EaseFast, { GroupTransparency = 0 })
				end
			end)

			-- Colour square: hue fill, white fade from the left, black fade from the bottom.
			Picker.SvBase = Instance.new("ImageButton")
			Picker.SvBase.Name = "SvPlane"
			Picker.SvBase.AutoButtonColor = false
			Picker.SvBase.ImageTransparency = 1
			Picker.SvBase.BorderSizePixel = 0
			Picker.SvBase.Position = UDim2.fromOffset(ColorPickerPad, ColorPickerPad)
			Picker.SvBase.Size = UDim2.fromOffset(ColorPickerInner, ColorPickerSvHeight)
			Picker.SvBase.ZIndex = 3
			Picker.SvBase.Parent = Picker.PopoverRoot
			ColorPickerRound(Picker.SvBase, 11)

			local ColorPickerSvWhite = Instance.new("Frame")
			ColorPickerSvWhite.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
			ColorPickerSvWhite.BorderSizePixel = 0
			ColorPickerSvWhite.Size = UDim2.fromScale(1, 1)
			ColorPickerSvWhite.Active = false
			ColorPickerSvWhite.ZIndex = 4
			ColorPickerSvWhite.Parent = Picker.SvBase
			ColorPickerRound(ColorPickerSvWhite, 11)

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
			ColorPickerSvBlack.Parent = Picker.SvBase
			ColorPickerRound(ColorPickerSvBlack, 11)

			local ColorPickerSvBlackGrad = Instance.new("UIGradient")
			ColorPickerSvBlackGrad.Rotation = 90
			ColorPickerSvBlackGrad.Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(1, 0),
			})
			ColorPickerSvBlackGrad.Parent = ColorPickerSvBlack

			Picker.Reticle = Instance.new("Frame")
			Picker.Reticle.Name = "Reticle"
			Picker.Reticle.AnchorPoint = Vector2.new(0.5, 0.5)
			Picker.Reticle.BackgroundColor3 = Color3.new(1, 0, 0)
			Picker.Reticle.BackgroundTransparency = 0
			Picker.Reticle.Size = UDim2.fromOffset(16, 16)
			Picker.Reticle.Active = false
			Picker.Reticle.ZIndex = 6
			Picker.Reticle.Parent = Picker.SvBase
			ColorPickerRound(Picker.Reticle)
			ColorPickerEdge(Picker.Reticle, 0, 2.5)

			-- Hue: a pill slider. The strip is a 22 px hit area; the visible bar is 12 px tall.
			Picker.HueStrip = Instance.new("ImageButton")
			Picker.HueStrip.Name = "HueStrip"
			Picker.HueStrip.AutoButtonColor = false
			Picker.HueStrip.BackgroundTransparency = 1
			Picker.HueStrip.ImageTransparency = 1
			Picker.HueStrip.BorderSizePixel = 0
			Picker.HueStrip.Position = UDim2.fromOffset(ColorPickerPad + 4, ColorPickerHueTop)
			Picker.HueStrip.Size = UDim2.fromOffset(ColorPickerInner - 8, 22)
			Picker.HueStrip.ZIndex = 3
			Picker.HueStrip.Parent = Picker.PopoverRoot

			local ColorPickerHueBar = Instance.new("Frame")
			ColorPickerHueBar.Name = "Bar"
			ColorPickerHueBar.AnchorPoint = Vector2.new(0, 0.5)
			ColorPickerHueBar.BackgroundColor3 = Color3.new(1, 1, 1)
			ColorPickerHueBar.BorderSizePixel = 0
			ColorPickerHueBar.Position = UDim2.fromScale(0, 0.5)
			ColorPickerHueBar.Size = UDim2.new(1, 0, 0, 12)
			ColorPickerHueBar.Active = false
			ColorPickerHueBar.ZIndex = 3
			ColorPickerHueBar.Parent = Picker.HueStrip
			ColorPickerRound(ColorPickerHueBar)

			local ColorPickerHueGrad = Instance.new("UIGradient")
			ColorPickerHueGrad.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 0, 0)),
				ColorSequenceKeypoint.new(0.17, Color3.fromRGB(255, 255, 0)),
				ColorSequenceKeypoint.new(0.33, Color3.fromRGB(0, 255, 0)),
				ColorSequenceKeypoint.new(0.5, Color3.fromRGB(0, 255, 255)),
				ColorSequenceKeypoint.new(0.67, Color3.fromRGB(0, 0, 255)),
				ColorSequenceKeypoint.new(0.83, Color3.fromRGB(255, 0, 255)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 0, 0)),
			})
			ColorPickerHueGrad.Parent = ColorPickerHueBar

			Picker.HueCursor = Instance.new("Frame")
			Picker.HueCursor.Name = "Knob"
			Picker.HueCursor.AnchorPoint = Vector2.new(0.5, 0.5)
			Picker.HueCursor.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
			Picker.HueCursor.BorderSizePixel = 0
			Picker.HueCursor.Position = UDim2.fromScale(0, 0.5)
			Picker.HueCursor.Size = UDim2.fromOffset(18, 18)
			Picker.HueCursor.Active = false
			Picker.HueCursor.ZIndex = 5
			Picker.HueCursor.Parent = Picker.HueStrip
			ColorPickerRound(Picker.HueCursor)
			ColorPickerEdge(Picker.HueCursor, 0, 3)

			-- Value row: preview dot, hex field (or R / G / B fields) and the RGB / HEX chip.
			Picker.Preview = Instance.new("Frame")
			Picker.Preview.Name = "Preview"
			Picker.Preview.BorderSizePixel = 0
			Picker.Preview.Position = UDim2.fromOffset(ColorPickerPad, ColorPickerRowTop)
			Picker.Preview.Size = UDim2.fromOffset(30, 30)
			Picker.Preview.ZIndex = 3
			Picker.Preview.Parent = Picker.PopoverRoot
			ColorPickerRound(Picker.Preview)
			local ColorPickerPreviewStroke = ColorPickerEdge(Picker.Preview, 0.8)

			local ColorPickerFieldWidth = ColorPickerInner - 36 - 58
			local ColorPickerHexField = ColorPickerWell(Picker.PopoverRoot, "HexField", UDim2.fromOffset(ColorPickerPad + 36, ColorPickerRowTop), UDim2.fromOffset(ColorPickerFieldWidth, 30))

			local ColorPickerHash = Instance.new("TextLabel")
			ColorPickerHash.BackgroundTransparency = 1
			ColorPickerHash.FontFace = Font.new(ColorPickerFont, Enum.FontWeight.Bold, Enum.FontStyle.Normal)
			ColorPickerHash.Text = "#"
			ColorPickerHash.TextColor3 = Theme.Ink(Color3.fromRGB(255, 240, 240))
			ColorPickerHash.TextTransparency = 0.6
			ColorPickerHash.TextSize = 12
			ColorPickerHash.Position = UDim2.fromOffset(8, 0)
			ColorPickerHash.Size = UDim2.new(0, 12, 1, 0)
			ColorPickerHash.ZIndex = 4
			ColorPickerHash.Parent = ColorPickerHexField

			local ColorPickerHexBox = Instance.new("TextBox")
			ColorPickerHexBox.Name = "Hex"
			ColorPickerHexBox.BackgroundTransparency = 1
			ColorPickerHexBox.ClearTextOnFocus = false
			ColorPickerHexBox.FontFace = Font.new(ColorPickerFont, Enum.FontWeight.Bold, Enum.FontStyle.Normal)
			ColorPickerHexBox.Text = "FFFFFF"
			ColorPickerHexBox.TextColor3 = Theme.Ink(Color3.fromRGB(255, 255, 255))
			ColorPickerHexBox.TextSize = 13
			ColorPickerHexBox.TextXAlignment = Enum.TextXAlignment.Left
			ColorPickerHexBox.Position = UDim2.fromOffset(22, 0)
			ColorPickerHexBox.Size = UDim2.new(1, -26, 1, 0)
			ColorPickerHexBox.ZIndex = 4
			ColorPickerHexBox.Parent = ColorPickerHexField

			local ColorPickerRgbRow = Instance.new("Frame")
			ColorPickerRgbRow.Name = "RgbFields"
			ColorPickerRgbRow.BackgroundTransparency = 1
			ColorPickerRgbRow.Position = UDim2.fromOffset(ColorPickerPad + 36, ColorPickerRowTop)
			ColorPickerRgbRow.Size = UDim2.fromOffset(ColorPickerFieldWidth, 30)
			ColorPickerRgbRow.Visible = false
			ColorPickerRgbRow.ZIndex = 3
			ColorPickerRgbRow.Parent = Picker.PopoverRoot

			local ColorPickerRgbLayout = Instance.new("UIListLayout")
			ColorPickerRgbLayout.FillDirection = Enum.FillDirection.Horizontal
			ColorPickerRgbLayout.Padding = UDim.new(0, 4)
			ColorPickerRgbLayout.SortOrder = Enum.SortOrder.LayoutOrder
			ColorPickerRgbLayout.Parent = ColorPickerRgbRow

			Picker.ChannelBoxes = {}
			local ColorPickerChannelFields = {}
			local ColorPickerChannelLabels = { "R", "G", "B" }
			local ColorPickerChannelWidth = math.floor((ColorPickerFieldWidth - 8) / 3)

			for ChannelIndex = 1, 3 do
				local ChannelField, ChannelStroke = ColorPickerWell(ColorPickerRgbRow, ColorPickerChannelLabels[ChannelIndex], UDim2.new(), UDim2.fromOffset(ColorPickerChannelWidth, 30))
				ChannelField.LayoutOrder = ChannelIndex

				local ChannelBox = Instance.new("TextBox")
				ChannelBox.ClearTextOnFocus = false
				ChannelBox.FontFace = Font.new(ColorPickerFont, Enum.FontWeight.Bold, Enum.FontStyle.Normal)
				ChannelBox.PlaceholderText = ColorPickerChannelLabels[ChannelIndex]
				ChannelBox.Text = "0"
				ChannelBox.TextColor3 = Theme.Ink(Color3.fromRGB(255, 255, 255))
				ChannelBox.TextSize = 13
				ChannelBox.BackgroundTransparency = 1
				ChannelBox.BorderSizePixel = 0
				ChannelBox.Size = UDim2.fromScale(1, 1)
				ChannelBox.ZIndex = 4
				ChannelBox.Parent = ChannelField

				Picker.ChannelBoxes[ChannelIndex] = ChannelBox
				ColorPickerChannelFields[#ColorPickerChannelFields + 1] = {
					Field = ChannelField,
					Stroke = ChannelStroke,
				}
			end

			local ColorPickerModeChip = Instance.new("TextButton")
			ColorPickerModeChip.Name = "ModeChip"
			ColorPickerModeChip.AutoButtonColor = false
			ColorPickerModeChip.BackgroundColor3 = Color3.new(0, 0, 0)
			ColorPickerModeChip.BackgroundTransparency = 0.78
			ColorPickerModeChip.BorderSizePixel = 0
			ColorPickerModeChip.FontFace = Font.new(ColorPickerFont, Enum.FontWeight.Bold, Enum.FontStyle.Normal)
			ColorPickerModeChip.Text = "RGB"
			ColorPickerModeChip.TextColor3 = Theme.Ink(Color3.fromRGB(255, 240, 240))
			ColorPickerModeChip.TextTransparency = 0.4
			ColorPickerModeChip.TextSize = 11
			ColorPickerModeChip.Position = UDim2.fromOffset(ColorPickerPad + ColorPickerInner - 52, ColorPickerRowTop)
			ColorPickerModeChip.Size = UDim2.fromOffset(52, 30)
			ColorPickerModeChip.ZIndex = 3
			ColorPickerModeChip.Parent = Picker.PopoverRoot
			ColorPickerRound(ColorPickerModeChip, 9)
			ColorPickerEdge(ColorPickerModeChip, 0.93)

			ColorPickerModeChip.MouseButton1Click:Connect(function()
				local Rgb = not ColorPickerRgbRow.Visible

				ColorPickerRgbRow.Visible = Rgb
				ColorPickerHexField.Visible = not Rgb
				ColorPickerModeChip.Text = Rgb and "HEX" or "RGB"
			end)

			ColorPickerModeChip.MouseEnter:Connect(function()
				SmoothTween(ColorPickerModeChip, EaseFast, { TextTransparency = 0.1, BackgroundTransparency = 0.7 })
			end)

			ColorPickerModeChip.MouseLeave:Connect(function()
				SmoothTween(ColorPickerModeChip, EaseFast, { TextTransparency = 0.4, BackgroundTransparency = 0.78 })
			end)

			-- Quick colours: the theme accent, then the picker's config.Swatches or five bright defaults.
			local ColorPickerDotRow = Instance.new("Frame")
			ColorPickerDotRow.Name = "Swatches"
			ColorPickerDotRow.BackgroundTransparency = 1
			ColorPickerDotRow.Position = UDim2.fromOffset(ColorPickerPad, ColorPickerDotsTop)
			ColorPickerDotRow.Size = UDim2.fromOffset(ColorPickerInner, 20)
			ColorPickerDotRow.ZIndex = 3
			ColorPickerDotRow.Parent = Picker.PopoverRoot

			local ColorPickerDotLayout = Instance.new("UIListLayout")
			ColorPickerDotLayout.FillDirection = Enum.FillDirection.Horizontal
			ColorPickerDotLayout.Padding = UDim.new(0, 7)
			ColorPickerDotLayout.SortOrder = Enum.SortOrder.LayoutOrder
			ColorPickerDotLayout.VerticalAlignment = Enum.VerticalAlignment.Center
			ColorPickerDotLayout.Parent = ColorPickerDotRow

			local ColorPickerDots = {}

			for DotIndex = 1, 8 do
				local Holder = Instance.new("Frame")
				Holder.BackgroundTransparency = 1
				Holder.LayoutOrder = DotIndex
				Holder.Size = UDim2.fromOffset(20, 20)
				Holder.Visible = false
				Holder.ZIndex = 3
				Holder.Parent = ColorPickerDotRow
				ColorPickerRound(Holder)

				local Ring = Instance.new("UIStroke")
				Ring.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
				Ring.Thickness = 1.5
				Ring.Enabled = false
				Ring.Parent = Holder

				local Dot = Instance.new("TextButton")
				Dot.AutoButtonColor = false
				Dot.Text = ""
				Dot.AnchorPoint = Vector2.new(0.5, 0.5)
				Dot.BorderSizePixel = 0
				Dot.Position = UDim2.fromScale(0.5, 0.5)
				Dot.Size = UDim2.fromScale(1, 1)
				Dot.ZIndex = 4
				Dot.Parent = Holder
				ColorPickerRound(Dot)
				ColorPickerEdge(Dot, 0.85)

				local Entry = { Holder = Holder, Ring = Ring, Dot = Dot, Color = nil }
				ColorPickerDots[DotIndex] = Entry

				Dot.MouseButton1Click:Connect(function()
					local Host = Object.ColorPickerPopover
					local Owner = Host and Host.Owner

					if Owner and Entry.Color and not (Owner.config and Owner.config.Locked) then
						Owner:SetValue(Entry.Color, true)
					end
				end)
			end

			local ColorPickerNear = function(a, b)
				return math.abs(a.R - b.R) < 0.012 and math.abs(a.G - b.G) < 0.012 and math.abs(a.B - b.B) < 0.012
			end

			local ColorPickerPaintDots = function()
				local Host = Object.ColorPickerPopover
				local Owner = Host and Host.Owner
				local Custom = Owner and Owner.config and Owner.config.Swatches
				local Colors = { Theme.GetAccent() }
				local Source = type(Custom) == "table" and #Custom > 0 and Custom or ColorPickerQuickColors

				for index = 1, #Source do
					local Value = Persist.ColorRgb.UnpackRgb(Source[index], nil)

					if typeof(Value) == "Color3" and #Colors < #ColorPickerDots then
						Colors[#Colors + 1] = Value
					end
				end

				local Current = Picker.Preview.BackgroundColor3

				for index = 1, #ColorPickerDots do
					local Entry = ColorPickerDots[index]
					local Value = Colors[index]

					Entry.Color = Value
					Entry.Holder.Visible = Value ~= nil

					if Value then
						local Picked = ColorPickerNear(Value, Current)

						Entry.Dot.BackgroundColor3 = Value
						Entry.Ring.Color = Value
						Entry.Ring.Enabled = Picked
						Entry.Dot.Size = Picked and UDim2.fromOffset(14, 14) or UDim2.fromScale(1, 1)
					end
				end
			end

			-- Every sync writes Preview and SvBase, so the knobs, hex field and dots follow from here.
			Picker.Preview:GetPropertyChangedSignal("BackgroundColor3"):Connect(function()
				local Color = Picker.Preview.BackgroundColor3

				Picker.Reticle.BackgroundColor3 = Color

				if not ColorPickerHexBox:IsFocused() then
					ColorPickerHexBox.Text = string.sub(Persist.ColorRgb.FormatHex(Color), 2)
				end

				ColorPickerPaintDots()
			end)

			Picker.SvBase:GetPropertyChangedSignal("BackgroundColor3"):Connect(function()
				Picker.HueCursor.BackgroundColor3 = Picker.SvBase.BackgroundColor3
			end)

			ColorPickerHexBox.FocusLost:Connect(function()
				local Host = Object.ColorPickerPopover
				local Owner = Host and Host.Owner
				local Parsed = Persist.ColorRgb.ParseHex(ColorPickerHexBox.Text)

				if Owner and Parsed and not (Owner.config and Owner.config.Locked) then
					Owner:SetValue(Parsed, true)
				end

				ColorPickerHexBox.Text = string.sub(Persist.ColorRgb.FormatHex(Picker.Preview.BackgroundColor3), 2)
			end)

			Picker.PopoverRoot:GetPropertyChangedSignal("Visible"):Connect(function()
				if Picker.PopoverRoot.Visible then
					ColorPickerPaintDots()
				end
			end)

			ThemeListenFor(Object, function()
				local Palette = Theme.GetPalette()

				Picker.PopoverRoot.BackgroundColor3 = Palette.Popover or Palette.Section
				Picker.PopoverRoot.BackgroundTransparency = Theme.Transparency(Theme.GetBlur() and 0.2 or 0.04)
				ColorPickerBlur.SetEnabled(Picker.PopoverRoot.Visible and Theme.GetBlur())
				ColorPickerTint.BackgroundColor3 = Theme.GetAccent()
				ColorPickerPopoverStroke.Color = Theme.Ink(Color3.new(1, 1, 1))
				ColorPickerHexBox.TextColor3 = Palette.Text

				for index = 1, #Picker.ChannelBoxes do
					Picker.ChannelBoxes[index].TextColor3 = Palette.Text
					Picker.ChannelBoxes[index].PlaceholderColor3 = Palette.Muted
				end

				ColorPickerPaintDots()
			end)
		end

		Object.ColorPickerPopover = {
			Root = Picker.PopoverRoot,
			Preview = Picker.Preview,
			SvBase = Picker.SvBase,
			Reticle = Picker.Reticle,
			HueStrip = Picker.HueStrip,
			HueCursor = Picker.HueCursor,
			ChannelBoxes = Picker.ChannelBoxes,
			Owner = nil,
			DragMode = nil,
			Syncing = false,
			Veil = Picker.ModalVeil,
		}

		Object.ColorPickerPopoverRoot = Picker.PopoverRoot

		Object.SetColorPickerOverlayVisible = function(self, visible)
			if self.ColorPickerModalVeil then
				self.ColorPickerModalVeil.Visible = visible == true
			end
		end

		Picker.RefreshPosition = function()
			local Host = Object.ColorPickerPopover
			local Owner = Host and Host.Owner

			if not Host or not Owner or not Picker.PopoverRoot.Visible then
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

			Picker.PopoverRoot.AnchorPoint = Vector2.new(1, 0)

			if OffsetY + Helpers.ColorPickerPopoverHeight > Viewport.Y - Gap then
				OffsetY = AnchorPos.Y - Helpers.ColorPickerPopoverHeight - Gap
			end

			OffsetY = math.clamp(OffsetY, Gap, math.max(Gap, Viewport.Y - Helpers.ColorPickerPopoverHeight - Gap))

			local PopoverRight = RightEdge
			local PopoverLeft = PopoverRight - Helpers.ColorPickerPopoverWidth

			if PopoverLeft < PageLeft + PagePadding then
				PopoverLeft = PageLeft + PagePadding
				PopoverRight = PopoverLeft + Helpers.ColorPickerPopoverWidth
			end

			if PopoverRight > PageRight - PagePadding then
				PopoverRight = PageRight - PagePadding
				PopoverLeft = PopoverRight - Helpers.ColorPickerPopoverWidth
			end

			-- the window can hang off the screen; the picker stays on it
			PopoverRight = math.max(math.min(PopoverRight, Viewport.X - Gap), Helpers.ColorPickerPopoverWidth + Gap)

			Picker.PopoverRoot.Position = UDim2.fromOffset(PopoverRight, OffsetY)
		end

		Object.ColorPickerRefreshPosition = Picker.RefreshPosition

		Picker.RefreshColorPickerWithWindow = function()
			if Picker.PopoverRoot.Visible then
				Picker.RefreshPosition()
			end
		end

		References["CanvasGroup"]:GetPropertyChangedSignal("AbsolutePosition"):Connect(Picker.RefreshColorPickerWithWindow)
		References["CanvasGroup"]:GetPropertyChangedSignal("AbsoluteSize"):Connect(Picker.RefreshColorPickerWithWindow)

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

		Search.SuggestCorner = Instance.new("UICorner")
		Search.SuggestCorner.CornerRadius = UDim.new(0, 12)
		Search.SuggestCorner.Parent = Search.SuggestPanel

		Search.SuggestStroke = Instance.new("UIStroke")
		Search.SuggestStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		Search.SuggestStroke.Color = Theme.Ink(Color3.new(1, 1, 1))
		Search.SuggestStroke.Transparency = 0.9
		Search.SuggestStroke.Thickness = 1
		Search.SuggestStroke.Parent = Search.SuggestPanel

		ThemeListenFor(Object, function()
			local Palette = Theme.GetPalette()

			Search.SuggestPanel.BackgroundColor3 = Palette.Popover or Palette.Navigation
			Search.SuggestStroke.Color = Theme.Ink(Color3.new(1, 1, 1))
			Search.SuggestStroke.Transparency = 0.9
		end)

		Search.SuggestList = Instance.new("ScrollingFrame")
		Search.SuggestList.Name = "List"
		Search.SuggestList.Size = UDim2.fromScale(1, 1)
		Search.SuggestList.Active = false
		Search.SuggestList.BackgroundTransparency = 1
		Search.SuggestList.BorderSizePixel = 0
		Search.SuggestList.ScrollBarThickness = 3
		Search.SuggestList.CanvasSize = UDim2.fromOffset(0, 0)
		Search.SuggestList.AutomaticCanvasSize = Enum.AutomaticSize.Y
		Search.SuggestList.Parent = Search.SuggestPanel

		Search.SuggestPad = Instance.new("UIPadding")
		Search.SuggestPad.PaddingTop = UDim.new(0, 4)
		Search.SuggestPad.PaddingBottom = UDim.new(0, 4)
		Search.SuggestPad.PaddingLeft = UDim.new(0, 4)
		Search.SuggestPad.PaddingRight = UDim.new(0, 4)
		Search.SuggestPad.Parent = Search.SuggestList

		Search.SuggestLayout = Instance.new("UIListLayout")
		Search.SuggestLayout.SortOrder = Enum.SortOrder.LayoutOrder
		Search.SuggestLayout.Padding = UDim.new(0, 2)
		Search.SuggestLayout.Parent = Search.SuggestList

		Search.ConfigMatches = function(actionConfig, query, pathText)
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

		Search.BuildPath = function(tab, sectionOption, label)
			local TabText = tab.config.Text or "Tab"
			local OptionText = sectionOption.config.Text or "Section"
			local HeaderText = label.config.Header or "Group"

			return TabText .. " · " .. OptionText .. " · " .. HeaderText
		end

		Search.SuggestGap = 10

		Search.UpdateSuggestPosition = function(rowCount)
			rowCount = rowCount or 0

			if Search.Teardown or not Search.SuggestPanel.Parent then
				return
			end

			if not References["CanvasGroup"].Visible then
				Search.SuggestPanel.Visible = false
				return
			end

			local TextBoxFrame = References["TextBoxFrame"]
			local FramePosition = TextBoxFrame.AbsolutePosition
			local FrameSize = TextBoxFrame.AbsoluteSize
			local Scale = LayoutScale(TextBoxFrame)
			local VisibleRows = math.max(0, math.min(rowCount, Search.SuggestVisibleRows))
			local Height = VisibleRows * Search.SuggestRowHeight() + math.max(0, VisibleRows - 1) * 2 + 8
			local Width = math.max(FrameSize.X, math.floor(280 * Scale + 0.5))

			-- Right edges line up with the search field, a small gap below it.
			Search.SuggestPanel.Position = UDim2.fromOffset(FramePosition.X + FrameSize.X - Width, FramePosition.Y + FrameSize.Y + math.floor(6 * Scale + 0.5))
			Search.SuggestPanel.Size = UDim2.fromOffset(Width, Height)
		end

		Search.RefreshSuggestPosition = function()
			if Search.Teardown or not Search.SuggestPanel.Visible then
				return
			end

			local VisibleCount = 0

			for index = 1, #Search.SuggestRows do
				if Search.SuggestRows[index].Button.Visible then
					VisibleCount += 1
				end
			end

			Search.UpdateSuggestPosition(VisibleCount)
		end

		Theme.ListenScale(function()
			local RowHeight = Search.SuggestRowHeight()
			local TitleSize = Search.SuggestTitleSize()
			local PathSize = Search.SuggestPathSize()

			for index = 1, #Search.SuggestRows do
				local Row = Search.SuggestRows[index]

				Row.Button.Size = UDim2.new(1, 0, 0, RowHeight)
				Row.Title.TextSize = TitleSize
				Row.Path.TextSize = PathSize
			end

			Search.RefreshSuggestPosition()

			if Object.ColorPickerRefreshPosition then
				Object:ColorPickerRefreshPosition()
			end
		end)

		Search.PointInside = function(guiObject, point)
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
			if Search.Teardown then
				return
			end

			Search.SuggestPanel.Visible = false
			Search.SelectedIndex = 0
			Search.CurrentEntries = {}
		end

		Object.SearchRenderSuggestions = function(self, entries)
			for index = 1, #Search.SuggestRows do
				Search.SuggestRows[index].Button.Visible = false
			end

			Search.CurrentEntries = entries
			Search.SelectedIndex = #entries > 0 and 1 or 0

			if #entries == 0 then
				Search.SuggestPanel.Visible = false
				return
			end

			Search.UpdateSuggestPosition(#entries)

			for index = 1, #entries do
				local Entry = entries[index]
				local Row = Search.SuggestRows[index]

				if not Row then
					local RowIndex = index
					local Button = Instance.new("TextButton")
					Button.AutoButtonColor = false
					Button.BackgroundColor3 = Theme.Ink(Color3.new(1, 1, 1))
					Button.BackgroundTransparency = 1
					Button.BorderSizePixel = 0
					Button.Size = UDim2.new(1, 0, 0, Search.SuggestRowHeight())
					Button.Text = ""

					local ButtonCorner = Instance.new("UICorner")
					ButtonCorner.CornerRadius = UDim.new(0, 9)
					ButtonCorner.Parent = Button
					Button.Active = true
					Button.ZIndex = 2
					Button.Parent = Search.SuggestList

					local Title = Instance.new("TextLabel")
					Title.Name = "Title"
					Title.BackgroundTransparency = 1
					Title.FontFace = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal)
					Title.TextColor3 = Theme.GetPalette().Text
					Title.TextSize = Search.SuggestTitleSize()
					Title.RichText = true
					Title.TextXAlignment = Enum.TextXAlignment.Left
					Title.TextTruncate = Enum.TextTruncate.AtEnd
					Title.Position = UDim2.new(0, 12, 0, 7)
					Title.Size = UDim2.new(1, -24, 0, 17)
					Title.Active = false
					Title.ZIndex = 3
					Title.Parent = Button

					local Path = Instance.new("TextLabel")
					Path.Name = "Path"
					Path.BackgroundTransparency = 1
					Path.FontFace = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.SemiBold, Enum.FontStyle.Normal)
					Path.TextColor3 = Theme.GetPalette().Muted
					Path.TextSize = Search.SuggestPathSize()
					Path.RichText = true
					Path.TextXAlignment = Enum.TextXAlignment.Left
					Path.TextTruncate = Enum.TextTruncate.AtEnd
					Path.Position = UDim2.new(0, 12, 0, 25)
					Path.Size = UDim2.new(1, -24, 0, 14)
					Path.Active = false
					Path.ZIndex = 3
					Path.Parent = Button

					local RowSignals = {
						Button.MouseEnter:Connect(function()
							Search.SelectedIndex = RowIndex
							Search.ApplyRowHighlight()
						end),
						Button.MouseLeave:Connect(function()
							Search.ApplyRowHighlight()
						end),
						Button.MouseButton1Click:Connect(function()
							local RowEntry = Search.SuggestRows[RowIndex] and Search.SuggestRows[RowIndex].Entry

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

					Search.SuggestRows[index] = Row
				end

				Row.Button.Visible = true
				Row.Button.LayoutOrder = index
				Row.Title.Text = Entry.Title
				Row.Path.Text = Entry.Path
				Row.Entry = Entry
			end

			if not Search.SuggestPanel.Visible then
				Search.SuggestPanel.GroupTransparency = 1
				SmoothTween(Search.SuggestPanel, EaseFast, { GroupTransparency = 0 })
			end

			Search.SuggestPanel.Visible = true
			Search.ApplyRowHighlight()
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

				return #Entries >= Search.SuggestMaxRows
			end

			for tabIndex = 1, #Object.Tabs do
				local Tab = Object.Tabs[tabIndex]
				local TabText = Tab.config.Text or "Tab"
				local TabPath = "Tab"

				if Search.ConfigMatches(Tab.config, query, TabText) then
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
						local SectionPath = TabText .. " · Section"

						if Search.ConfigMatches(SectionOption.config, query, TabText .. " " .. OptionText) then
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
							local LabelPath = TabText .. " · " .. OptionText
							local LabelConfig = {
								Text = HeaderText;
								Description = Label.config.Description;
								Header = HeaderText;
							}

							if Search.ConfigMatches(LabelConfig, query, LabelPath .. " " .. HeaderText) then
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
								local Path = Search.BuildPath(Tab, SectionOption, Label)
								local Title = ActionConfig.Text or ActionConfig.Header or "Control"

								if Search.ConfigMatches(ActionConfig, query, Path) then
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

			-- as a tab click does: otherwise Settings stays over the page, and closing it later
			-- re-selects the tab it remembered
			if Object.SettingsPanel and Object.SettingsPanel.IsOpen() then
				Object.SettingsPanel.Close(false)
			end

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
			if processed or not Search.SuggestPanel.Visible then
				return
			end

			if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then
				return
			end

			local Point = Vector2.new(input.Position.X, input.Position.Y)

			if Search.PointInside(References["TextBoxFrame"], Point) or Search.PointInside(Search.SuggestPanel, Point) then
				return
			end

			Object:SearchHideSuggestions()
		end)

		-- ForceCursor (default on): the mouse icon shows and the mouse is free while this window is open.
		-- No local here: CreateWindow is at the 200-local limit, so read config directly.
		Object.Signals[#Object.Signals + 1] = References["CanvasGroup"]:GetPropertyChangedSignal("Visible"):Connect(function()
			Chrome.MouseModal.Visible = References["CanvasGroup"].Visible

			if config.ForceCursor ~= false then
				if References["CanvasGroup"].Visible then
					Theme.TakeCursorLease(Object)
				else
					Theme.ReturnCursorLease(Object)
				end
			end

			if not References["CanvasGroup"].Visible then
				Status.DescriptionOverlay.Visible = false
				Object:SearchHideSuggestions()
			end
		end)

		if config.ForceCursor ~= false and References["CanvasGroup"].Visible then
			Theme.TakeCursorLease(Object)
		end

		Search.WindowMinimize = Object.Minimize

		Object.Minimize = function(self)
			Object:SearchHideSuggestions()
			Object:HideColorPickerPopover()

			if Object.CloseSearch then
				Object:CloseSearch(true)
			end

			return Search.WindowMinimize(self)
		end

		Object.CleanUp = function(self)
			Theme.ReturnCursorLease(Object)
			ContextActionService:UnbindAction(self.WheelAction)
			Search.Teardown = true
			self:SearchHideSuggestions()
			self:HideColorPickerPopover()

			for index = 1, #Search.SuggestRows do
				local Row = Search.SuggestRows[index]
				local RowSignals = Row.Signals

				if RowSignals then
					for signalIndex = 1, #RowSignals do
						RowSignals[signalIndex]:Disconnect()
					end

					Row.Signals = nil
				end
			end

			table.clear(Search.SuggestRows)

			if Search.SuggestPanel.Parent then
				Search.SuggestPanel:Destroy()
			end

			self.SearchSuggestPanel = nil

			if self.ColorPickerOverlayGui and self.ColorPickerOverlayGui.Parent then
				self.ColorPickerOverlayGui:Destroy()
			end

			self.ColorPickerOverlayGui = nil

			if self.WatermarkUnlisten then
				self.WatermarkUnlisten()
				self.WatermarkUnlisten = nil
			end

			if self.WatermarkGui and self.WatermarkGui.Parent then
				self.WatermarkGui:Destroy()
			end

			self.WatermarkGui = nil
			self.ColorPickerModalVeil = nil
			self.ColorPickerPopoverRoot = nil
			self.ColorPickerPopover = nil
			self.ColorPickerRefreshPosition = nil

			if self.Minimize ~= Search.WindowMinimize then
				self.Minimize = Search.WindowMinimize
			end
		end

		Object.WheelAction = "NativeWheel_" .. HttpService:GenerateGUID(false)
		ContextActionService:BindActionAtPriority(Object.WheelAction, function(_, _, input)
			local Canvas = References["CanvasGroup"]
			local Open = Helpers.OpenMiniDropdown
			local X, Y = input.Position.X, input.Position.Y

			if Canvas.Visible and Helpers.Inside(Canvas, X, Y) or Open and Helpers.Inside(Open.References[3], X, Y) then
				return Enum.ContextActionResult.Sink
			end

			return Enum.ContextActionResult.Pass
		end, false, Enum.ContextActionPriority.High.Value + 1, Enum.UserInputType.MouseWheel)

		Object.Signals[#Object.Signals + 1] = RunService.PreRender:Connect(function()
			Search.RefreshSuggestPosition()
			Picker.RefreshPosition()
		end)

		Picker.ApplyPointerSv = function(position)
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

		Picker.ApplyPointerHue = function(position)
			local Host = Object.ColorPickerPopover
			local Owner = Host and Host.Owner

			if not Owner then
				return
			end

			local HueStrip = Host.HueStrip
			local Origin = HueStrip.AbsolutePosition
			local Size = HueStrip.AbsoluteSize

			if Size.X < 1 then
				return
			end

			local Hue = math.clamp((position.X - Origin.X) / Size.X, 0, 1)

			Owner:_SetHsv(Hue, Owner._PickerS, Owner._PickerV, false)
		end

		Picker.PointerFromInput = function(input)
			return Vector2.new(input.Position.X, input.Position.Y)
		end

		do
			local Pressed = function(input)
				if not Picker.PopoverRoot.Visible then
					return
				end

				if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
					Object:HideColorPickerPopover()
				end
			end

			-- the sink covers the veil, so clicks land on it
			Object.Signals[#Object.Signals + 1] = Picker.ModalVeil.InputBegan:Connect(Pressed)
			Object.Signals[#Object.Signals + 1] = Object.ColorPickerVeilSink.InputBegan:Connect(Pressed)
		end

		Object.Signals[#Object.Signals + 1] = Picker.SvBase.InputBegan:Connect(function(input)
			local Host = Object.ColorPickerPopover

			if not Host or not Host.Root.Visible then
				return
			end

			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				Host.DragMode = "sv"
				Picker.ApplyPointerSv(Picker.PointerFromInput(input))
			end
		end)

		Object.Signals[#Object.Signals + 1] = Picker.HueStrip.InputBegan:Connect(function(input)
			local Host = Object.ColorPickerPopover

			if not Host or not Host.Root.Visible then
				return
			end

			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				Host.DragMode = "hue"
				Picker.ApplyPointerHue(Picker.PointerFromInput(input))
			end
		end)

		Object.Signals[#Object.Signals + 1] = UserInputService.InputBegan:Connect(function(input, processed)
			local Host = Object.ColorPickerPopover

			if not Host or not Host.Root.Visible then
				return
			end

			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				local Position = Picker.PointerFromInput(input)

				if Helpers.IsInside(Host.SvBase, Position) then
					Host.DragMode = "sv"
					Picker.ApplyPointerSv(Position)
					return
				end

				if Helpers.IsInside(Host.HueStrip, Position) then
					Host.DragMode = "hue"
					Picker.ApplyPointerHue(Position)
					return
				end

				if Helpers.IsInside(Host.Root, Position) then
					return
				end
			end

			if processed then
				return
			end

			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				local Position = Picker.PointerFromInput(input)
				local Owner = Host.Owner
				local Anchor = Owner and Owner.PopoverAnchor

				if not Helpers.IsInside(Host.Root, Position) and (not Anchor or not Helpers.IsInside(Anchor, Position)) then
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
				Picker.ApplyPointerSv(Position)
			elseif Host.DragMode == "hue" then
				Picker.ApplyPointerHue(Position)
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
			Object.Signals[#Object.Signals + 1] = Picker.ChannelBoxes[ChannelIndex].FocusLost:Connect(function()
				local Host = Object.ColorPickerPopover
				local Owner = Host and Host.Owner

				if not Owner or Host.Syncing then
					return
				end

				local R = tonumber(Picker.ChannelBoxes[1].Text)
				local G = tonumber(Picker.ChannelBoxes[2].Text)
				local B = tonumber(Picker.ChannelBoxes[3].Text)

				if not R or not G or not B then
					Owner:UpdateState()
					return
				end

				Owner:SetValue(Color3.fromRGB(Persist.ColorRgb.ClampChannel(R), Persist.ColorRgb.ClampChannel(G), Persist.ColorRgb.ClampChannel(B)), true)
			end)
		end

		Object.Signals[#Object.Signals + 1] = UserInputService.InputBegan:Connect(function(input, processed)
			if Search.Teardown or not Search.SuggestPanel.Visible or #Search.CurrentEntries == 0 then
				return
			end

			if input.UserInputType ~= Enum.UserInputType.Keyboard then
				return
			end

			if processed and input.KeyCode ~= Enum.KeyCode.Escape then
				return
			end

			if input.KeyCode == Enum.KeyCode.Up then
				Search.SelectedIndex = Search.SelectedIndex <= 1 and #Search.CurrentEntries or Search.SelectedIndex - 1
				Search.ApplyRowHighlight()
			elseif input.KeyCode == Enum.KeyCode.Down then
				Search.SelectedIndex = Search.SelectedIndex >= #Search.CurrentEntries and 1 or Search.SelectedIndex + 1
				Search.ApplyRowHighlight()
			elseif input.KeyCode == Enum.KeyCode.Return then
				local Entry = Search.CurrentEntries[Search.SelectedIndex]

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

		-- Spotlight search (window mode). The top bar shows a "Search  Ctrl K" field; clicking it or
		-- pressing Ctrl+K dims the window and opens a search palette under the top bar. Results come
		-- from SearchCollectSuggestions, so they match the inline search. Toggles show a live switch
		-- that flips in place; every other row jumps to its setting. Full mode keeps the inline field.
		-- CreateWindow({ SearchStyle = "Inline" }) keeps the old field in the top bar instead.
		Object.SearchStyle = config.SearchStyle == "Inline" and "Inline" or "Spotlight"

		do
			local Spot = {
				Open = false,
				Rows = {},
				Entries = {},
				Selected = 0,
				Token = 0,
				ListHeight = 0,
			}
			local SpotRowHeight = 48
			local SpotHeaderHeight = 54
			local SpotFooterHeight = 34
			local SpotMaxRows = 6
			local SpotFont = "rbxasset://fonts/families/Nunito.json"
			local SpotResize = TweenInfo.new(0.2, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)

			local SpotKey = function(text, parent)
				local Key = Instance.new("TextLabel")
				Key.Name = "Key"
				Key.AutomaticSize = Enum.AutomaticSize.X
				Key.BackgroundTransparency = 1
				Key.FontFace = Font.new(SpotFont, Enum.FontWeight.Bold, Enum.FontStyle.Normal)
				Key.Text = text
				Key.TextColor3 = Theme.Ink(Color3.fromRGB(255, 240, 240))
				Key.TextTransparency = 0.45
				Key.TextSize = 11
				Key.Size = UDim2.fromOffset(0, 20)
				Key.ZIndex = 4
				Key.Parent = parent

				local Pad = Instance.new("UIPadding")
				Pad.PaddingLeft = UDim.new(0, 6)
				Pad.PaddingRight = UDim.new(0, 6)
				Pad.Parent = Key

				local Corner = Instance.new("UICorner")
				Corner.CornerRadius = UDim.new(0, 5)
				Corner.Parent = Key

				local Stroke = Instance.new("UIStroke")
				Stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
				Stroke.Color = Theme.Ink(Color3.new(1, 1, 1))
				Stroke.Transparency = 0.84
				Stroke.Parent = Key

				return Key
			end

			local SpotLine = function(parent, y, anchorBottom)
				local Line = Instance.new("Frame")
				Line.BackgroundColor3 = Theme.Ink(Color3.new(1, 1, 1))
				Line.BackgroundTransparency = 0.92
				Line.BorderSizePixel = 0
				Line.Position = anchorBottom and UDim2.new(0, 0, 1, y) or UDim2.fromOffset(0, y)
				Line.Size = UDim2.new(1, 0, 0, 1)
				Line.ZIndex = 2
				Line.Parent = parent

				return Line
			end

			local SpotVeil = Instance.new("TextButton")
			SpotVeil.Name = "SpotlightVeil"
			SpotVeil.AutoButtonColor = false
			SpotVeil.Text = ""
			SpotVeil.BackgroundColor3 = Color3.fromRGB(8, 6, 10)
			SpotVeil.BackgroundTransparency = 1
			SpotVeil.BorderSizePixel = 0
			SpotVeil.Size = UDim2.fromScale(1, 1)
			SpotVeil.Visible = false
			SpotVeil.ZIndex = 40
			SpotVeil.Parent = Shell.DesignHost

			local SpotPanel = Instance.new("CanvasGroup")
			SpotPanel.Name = "Spotlight"
			SpotPanel.Active = true
			SpotPanel.AnchorPoint = Vector2.new(0.5, 0)
			SpotPanel.Position = UDim2.new(0.5, 0, 0, Look.SkinTopHeight + 8)
			SpotPanel.Size = UDim2.new(0.7, 0, 0, SpotHeaderHeight + 1 + SpotFooterHeight)
			SpotPanel.BackgroundColor3 = Color3.fromRGB(34, 27, 34)
			SpotPanel.BackgroundTransparency = 0.04
			SpotPanel.BorderSizePixel = 0
			SpotPanel.Visible = false
			SpotPanel.ZIndex = 41
			SpotPanel.Parent = Shell.DesignHost

			local SpotConstraint = Instance.new("UISizeConstraint")
			SpotConstraint.MaxSize = Vector2.new(560, math.huge)
			SpotConstraint.MinSize = Vector2.new(280, 0)
			SpotConstraint.Parent = SpotPanel

			local SpotCorner = Instance.new("UICorner")
			SpotCorner.CornerRadius = UDim.new(0, 18)
			SpotCorner.Parent = SpotPanel

			local SpotStroke = Instance.new("UIStroke")
			SpotStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			SpotStroke.Color = Theme.Ink(Color3.new(1, 1, 1))
			SpotStroke.Transparency = 0.88
			SpotStroke.Parent = SpotPanel

			local SpotScale = Instance.new("UIScale")
			SpotScale.Name = "SpotlightScale"
			SpotScale.Parent = SpotPanel

			local SpotIcon = Instance.new("ImageLabel")
			SpotIcon.Name = "Icon"
			SpotIcon.BackgroundTransparency = 1
			SpotIcon.Image = MenuIcons.Search
			SpotIcon.AnchorPoint = Vector2.new(0, 0.5)
			SpotIcon.Position = UDim2.new(0, 18, 0, SpotHeaderHeight / 2)
			SpotIcon.Size = UDim2.fromOffset(18, 18)
			SpotIcon.ZIndex = 2
			SpotIcon.Parent = SpotPanel

			local SpotBox = Instance.new("TextBox")
			SpotBox.Name = "SpotlightBox"
			SpotBox.BackgroundTransparency = 1
			SpotBox.ClearTextOnFocus = false
			SpotBox.FontFace = Font.new(SpotFont, Enum.FontWeight.Bold, Enum.FontStyle.Normal)
			SpotBox.PlaceholderText = "Search features..."
			SpotBox.Text = ""
			SpotBox.TextSize = 18
			SpotBox.TextXAlignment = Enum.TextXAlignment.Left
			SpotBox.AnchorPoint = Vector2.new(0, 0.5)
			SpotBox.Position = UDim2.new(0, 48, 0, SpotHeaderHeight / 2)
			SpotBox.Size = UDim2.new(1, -112, 0, 26)
			SpotBox.ClipsDescendants = true
			SpotBox.ZIndex = 2
			SpotBox.Parent = SpotPanel

			local SpotEsc = SpotKey("Esc", SpotPanel)
			SpotEsc.AnchorPoint = Vector2.new(1, 0.5)
			SpotEsc.Position = UDim2.new(1, -16, 0, SpotHeaderHeight / 2)

			SpotLine(SpotPanel, SpotHeaderHeight, false)

			local SpotList = Instance.new("ScrollingFrame")
			SpotList.Name = "Results"
			SpotList.Active = true
			SpotList.BackgroundTransparency = 1
			SpotList.BorderSizePixel = 0
			SpotList.Position = UDim2.fromOffset(0, SpotHeaderHeight + 1)
			SpotList.Size = UDim2.new(1, 0, 0, 0)
			SpotList.CanvasSize = UDim2.fromOffset(0, 0)
			SpotList.AutomaticCanvasSize = Enum.AutomaticSize.Y
			SpotList.ScrollBarThickness = 3
			SpotList.ScrollBarImageTransparency = 0.6
			SpotList.ScrollingDirection = Enum.ScrollingDirection.Y
			SpotList.ZIndex = 2
			SpotList.Parent = SpotPanel

			local SpotListPad = Instance.new("UIPadding")
			SpotListPad.PaddingTop = UDim.new(0, 6)
			SpotListPad.PaddingBottom = UDim.new(0, 6)
			SpotListPad.PaddingLeft = UDim.new(0, 6)
			SpotListPad.PaddingRight = UDim.new(0, 6)
			SpotListPad.Parent = SpotList

			local SpotListLayout = Instance.new("UIListLayout")
			SpotListLayout.SortOrder = Enum.SortOrder.LayoutOrder
			SpotListLayout.Padding = UDim.new(0, 2)
			SpotListLayout.Parent = SpotList

			local SpotEmpty = Instance.new("TextLabel")
			SpotEmpty.Name = "Empty"
			SpotEmpty.BackgroundTransparency = 1
			SpotEmpty.FontFace = Font.new(SpotFont, Enum.FontWeight.SemiBold, Enum.FontStyle.Normal)
			SpotEmpty.Text = ""
			SpotEmpty.TextSize = 14
			SpotEmpty.TextTruncate = Enum.TextTruncate.AtEnd
			SpotEmpty.Position = UDim2.fromOffset(18, SpotHeaderHeight + 1)
			SpotEmpty.Size = UDim2.new(1, -36, 0, 56)
			SpotEmpty.Visible = false
			SpotEmpty.ZIndex = 2
			SpotEmpty.Parent = SpotPanel

			local SpotFooterLine = SpotLine(SpotPanel, -SpotFooterHeight - 1, true)

			local SpotHint = Instance.new("TextLabel")
			SpotHint.Name = "Hint"
			SpotHint.BackgroundTransparency = 1
			SpotHint.FontFace = Font.new(SpotFont, Enum.FontWeight.SemiBold, Enum.FontStyle.Normal)
			SpotHint.TextSize = 12
			SpotHint.TextXAlignment = Enum.TextXAlignment.Left
			SpotHint.TextTruncate = Enum.TextTruncate.AtEnd
			SpotHint.AnchorPoint = Vector2.new(0, 1)
			SpotHint.Position = UDim2.new(0, 16, 1, 0)
			SpotHint.Size = UDim2.new(1, -110, 0, SpotFooterHeight)
			SpotHint.ZIndex = 2
			SpotHint.Parent = SpotPanel

			local SpotCount = Instance.new("TextLabel")
			SpotCount.Name = "Count"
			SpotCount.BackgroundTransparency = 1
			SpotCount.FontFace = Font.new(SpotFont, Enum.FontWeight.SemiBold, Enum.FontStyle.Normal)
			SpotCount.TextSize = 12
			SpotCount.TextXAlignment = Enum.TextXAlignment.Right
			SpotCount.AnchorPoint = Vector2.new(1, 1)
			SpotCount.Position = UDim2.new(1, -16, 1, 0)
			SpotCount.Size = UDim2.new(0, 90, 0, SpotFooterHeight)
			SpotCount.ZIndex = 2
			SpotCount.Parent = SpotPanel

			local SpotEscape = function(text)
				text = string.gsub(text, "&", "&amp;")
				text = string.gsub(text, "<", "&lt;")
				text = string.gsub(text, ">", "&gt;")

				return text
			end

			local SpotMark = function(text, query, hex)
				text = tostring(text or "")

				local Start, Stop = string.find(string.lower(text), string.lower(query), 1, true)

				if query == "" or not Start then
					return SpotEscape(text)
				end

				return SpotEscape(string.sub(text, 1, Start - 1))
					.. '<font color="#' .. hex .. '">' .. SpotEscape(string.sub(text, Start, Stop)) .. "</font>"
					.. SpotEscape(string.sub(text, Stop + 1))
			end

			local SpotToggleOf = function(entry)
				local Action = entry and entry.Kind == "Action" and entry.Action

				if not Action or type(Action.SetState) ~= "function" or type(Action.Get) ~= "function" then
					return nil
				end

				local Row = Action.References and Action.References[1]

				if not Row or Row.Name ~= "ActionToggle" then
					return nil
				end

				return Action
			end

			local SpotPathFor = function(entry)
				local TabText = entry.Tab and entry.Tab.config and entry.Tab.config.Text or "Tab"

				if entry.Kind == "Tab" then
					return "Tab"
				elseif entry.Kind == "Section" then
					return "Section in " .. TabText
				elseif entry.Kind == "Label" then
					return "Group in " .. (entry.Path or TabText)
				end

				return entry.Path or ""
			end

			local SpotPaintSwitch = function(row, on, animate, locked)
				local Accent = Theme.GetAccent()
				local Info = animate and TweenInfo.new(0.2, Enum.EasingStyle.Quint, Enum.EasingDirection.Out) or TweenInfo.new(0)
				local FillTarget = on and (locked and 0.86 or 0.7) or 1
				local TickTarget = on and (locked and 0.5 or 0) or 1

				row.Fill.BackgroundColor3 = Accent
				row.Track.BackgroundTransparency = locked and 0.96 or 0.93
				row.TrackStroke.Color = on and Accent or Theme.Ink(Color3.new(1, 1, 1))
				row.TrackStroke.Transparency = locked and 0.92 or (on and 0.4 or 0.86)

				if animate then
					SmoothTween(row.Fill, Info, { BackgroundTransparency = FillTarget })
				else
					row.Fill.BackgroundTransparency = FillTarget
				end

				for index = 1, #row.TickBars do
					row.TickBars[index].BackgroundColor3 = Accent:Lerp(Theme.Ink(Color3.new(1, 1, 1)), 0.55)

					if animate then
						SmoothTween(row.TickBars[index], Info, { BackgroundTransparency = TickTarget })
					else
						row.TickBars[index].BackgroundTransparency = TickTarget
					end
				end
			end

			local SpotHighlight = function()
				for index = 1, #Spot.Rows do
					local Row = Spot.Rows[index]

					if Row.Button.Visible then
						Row.Button.BackgroundTransparency = index == Spot.Selected and 0.93 or 1
					end
				end
			end

			local SpotReveal = function()
				if Spot.Selected < 1 then
					return
				end

				local Top = 6 + (Spot.Selected - 1) * (SpotRowHeight + 2)
				local Bottom = Top + SpotRowHeight
				local View = SpotList.CanvasPosition.Y
				local Height = Spot.ListHeight

				if Top < View + 6 then
					SpotList.CanvasPosition = Vector2.new(0, math.max(0, Top - 6))
				elseif Bottom > View + Height - 6 then
					SpotList.CanvasPosition = Vector2.new(0, Bottom - Height + 6)
				end
			end

			local SpotGo

			local SpotNewRow = function(index)
				local Palette = Theme.GetPalette()
				local Row = {}

				local Button = Instance.new("TextButton")
				Button.Name = "Result"
				Button.AutoButtonColor = false
				Button.Text = ""
				Button.BackgroundColor3 = Theme.Ink(Color3.new(1, 1, 1))
				Button.BackgroundTransparency = 1
				Button.BorderSizePixel = 0
				Button.LayoutOrder = index
				Button.Size = UDim2.new(1, 0, 0, SpotRowHeight)
				Button.ZIndex = 3
				Button.Parent = SpotList

				local Corner = Instance.new("UICorner")
				Corner.CornerRadius = UDim.new(0, 11)
				Corner.Parent = Button

				local Title = Instance.new("TextLabel")
				Title.Name = "Title"
				Title.BackgroundTransparency = 1
				Title.FontFace = Font.new(SpotFont, Enum.FontWeight.Bold, Enum.FontStyle.Normal)
				Title.RichText = true
				Title.TextColor3 = Palette.Text
				Title.TextSize = 15
				Title.TextXAlignment = Enum.TextXAlignment.Left
				Title.TextTruncate = Enum.TextTruncate.AtEnd
				Title.Position = UDim2.fromOffset(12, 7)
				Title.Size = UDim2.new(1, -100, 0, 19)
				Title.ZIndex = 4
				Title.Parent = Button

				local Path = Instance.new("TextLabel")
				Path.Name = "Path"
				Path.BackgroundTransparency = 1
				Path.FontFace = Font.new(SpotFont, Enum.FontWeight.SemiBold, Enum.FontStyle.Normal)
				Path.TextColor3 = Palette.Muted
				Path.TextSize = 12
				Path.TextXAlignment = Enum.TextXAlignment.Left
				Path.TextTruncate = Enum.TextTruncate.AtEnd
				Path.Position = UDim2.fromOffset(12, 27)
				Path.Size = UDim2.new(1, -100, 0, 15)
				Path.ZIndex = 4
				Path.Parent = Button

				local Go = Instance.new("TextLabel")
				Go.Name = "Open"
				Go.BackgroundTransparency = 1
				Go.FontFace = Font.new(SpotFont, Enum.FontWeight.Bold, Enum.FontStyle.Normal)
				Go.Text = "Open  \u{203A}"
				Go.TextColor3 = Theme.Ink(Color3.fromRGB(255, 240, 240))
				Go.TextTransparency = 0.5
				Go.TextSize = 12
				Go.TextXAlignment = Enum.TextXAlignment.Right
				Go.AnchorPoint = Vector2.new(1, 0.5)
				Go.Position = UDim2.new(1, -14, 0.5, 0)
				Go.Size = UDim2.fromOffset(70, 16)
				Go.ZIndex = 4
				Go.Parent = Button

				local Track = Instance.new("Frame")
				Track.Name = "Switch"
				Track.AnchorPoint = Vector2.new(1, 0.5)
				Track.BackgroundColor3 = Theme.Ink(Color3.new(1, 1, 1))
				Track.BackgroundTransparency = 0.86
				Track.BorderSizePixel = 0
				Track.Position = UDim2.new(1, -14, 0.5, 0)
				Track.Size = UDim2.fromOffset(20, 20)
				Track.ZIndex = 4
				Track.Parent = Button

				local TrackCorner = Instance.new("UICorner")
				TrackCorner.CornerRadius = UDim.new(0, 6)

				local TrackStroke = Instance.new("UIStroke")
				TrackStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
				TrackStroke.Color = Theme.Ink(Color3.new(1, 1, 1))
				TrackStroke.Transparency = 0.86
				TrackStroke.Parent = Track
				TrackCorner.Parent = Track

				local Fill = Instance.new("Frame")
				Fill.Name = "Fill"
				Fill.BackgroundColor3 = Color3.new(1, 1, 1)
				Fill.BackgroundTransparency = 1
				Fill.BorderSizePixel = 0
				Fill.Size = UDim2.fromScale(1, 1)
				Fill.ZIndex = 5
				Fill.Parent = Track

				local FillCorner = Instance.new("UICorner")
				FillCorner.CornerRadius = UDim.new(0, 6)
				FillCorner.Parent = Fill

				local FillGradient = Instance.new("UIGradient")
				FillGradient.Enabled = false
				FillGradient.Parent = Fill

				local Knob = Instance.new("Frame")
				Knob.Name = "Tick"
				Knob.AnchorPoint = Vector2.new(0.5, 0.5)
				Knob.BackgroundTransparency = 1
				Knob.Position = UDim2.fromScale(0.5, 0.5)
				Knob.Size = UDim2.fromOffset(14, 14)
				Knob.ZIndex = 6
				Knob.Parent = Track

				local TickBars = {}

				for BarIndex = 1, 2 do
					local Bar = Instance.new("Frame")
					Bar.BorderSizePixel = 0
					Bar.AnchorPoint = Vector2.new(0, 0)
					Bar.BackgroundColor3 = Theme.Ink(Color3.new(1, 1, 1))
					Bar.BackgroundTransparency = 1
					Bar.Size = BarIndex == 1 and UDim2.fromOffset(6, 2) or UDim2.fromOffset(11, 2)
					Bar.Position = BarIndex == 1 and UDim2.fromOffset(1, 8) or UDim2.fromOffset(3, 6)
					Bar.Rotation = BarIndex == 1 and 45 or -50
					Bar.ZIndex = 6
					Bar.Parent = Knob

					local BarCorner = Instance.new("UICorner")
					BarCorner.CornerRadius = UDim.new(1, 0)
					BarCorner.Parent = Bar

					TickBars[BarIndex] = Bar
				end

				local SwitchHit = Instance.new("TextButton")
				SwitchHit.Name = "SwitchHit"
				SwitchHit.AutoButtonColor = false
				SwitchHit.Text = ""
				SwitchHit.BackgroundTransparency = 1
				SwitchHit.AnchorPoint = Vector2.new(1, 0)
				SwitchHit.Position = UDim2.fromScale(1, 0)
				SwitchHit.Size = UDim2.new(0, 48, 1, 0)
				SwitchHit.ZIndex = 7
				SwitchHit.Parent = Button

				Row.Button = Button
				Row.Title = Title
				Row.Path = Path
				Row.Go = Go
				Row.Track = Track
				Row.Fill = Fill
				Row.FillGradient = FillGradient
				Row.Knob = Knob
				Row.TickBars = TickBars
				Row.TrackStroke = TrackStroke
				Row.SwitchHit = SwitchHit

				Object.Signals[#Object.Signals + 1] = Button.MouseEnter:Connect(function()
					Spot.Selected = index
					SpotHighlight()
				end)

				Object.Signals[#Object.Signals + 1] = Button.MouseButton1Click:Connect(function()
					SpotGo(Row.Entry)
				end)

				Object.Signals[#Object.Signals + 1] = SwitchHit.MouseButton1Click:Connect(function()
					local Toggle = SpotToggleOf(Row.Entry)

					if not Toggle then
						SpotGo(Row.Entry)
						return
					end

					if Toggle.config and Toggle.config.Locked then
						return
					end

					Toggle:SetState(not Toggle:Get(), true)
					SpotPaintSwitch(Row, Toggle:Get(), true, false)
				end)

				return Row
			end

			local SpotSetHeight = function(listHeight, animate)
				local Height = SpotHeaderHeight + 1 + listHeight + (listHeight > 0 and 1 or 0) + SpotFooterHeight
				local Size = UDim2.new(0.7, 0, 0, Height)

				Spot.ListHeight = listHeight
				SpotList.Size = UDim2.new(1, 0, 0, listHeight)
				SpotFooterLine.Visible = listHeight > 0

				if animate then
					SmoothTween(SpotPanel, SpotResize, { Size = Size })
				else
					SpotPanel.Size = Size
				end
			end

			local SpotRender = function(animate)
				local Query = SpotBox.Text
				local Entries = Query ~= "" and Object:SearchCollectSuggestions(Query) or {}
				local Hex = Theme.GetAccent():Lerp(Theme.Ink(Color3.new(1, 1, 1)), 0.3):ToHex()
				local Accent = Theme.GetAccent()
				local Second = AccentSecond()

				Spot.Entries = Entries
				Spot.Selected = #Entries > 0 and 1 or 0

				for index = 1, #Entries do
					local Entry = Entries[index]
					local Row = Spot.Rows[index]

					if not Row then
						Row = SpotNewRow(index)
						Spot.Rows[index] = Row
					end

					local Toggle = SpotToggleOf(Entry)

					Row.Entry = Entry
					Row.Button.Visible = true
					Row.Title.Text = SpotMark(Entry.Title, Query, Hex)
					Row.Path.Text = SpotEscape(SpotPathFor(Entry))
					Row.Go.Visible = Toggle == nil
					Row.Track.Visible = Toggle ~= nil

					if Toggle then
						SpotPaintSwitch(Row, Toggle:Get(), false, Toggle.config and Toggle.config.Locked)
					end
				end

				for index = #Entries + 1, #Spot.Rows do
					Spot.Rows[index].Button.Visible = false
					Spot.Rows[index].Entry = nil
				end

				local Shown = math.min(#Entries, SpotMaxRows)
				local ListHeight = 0

				if #Entries > 0 then
					ListHeight = 12 + Shown * SpotRowHeight + math.max(0, Shown - 1) * 2
				elseif Query ~= "" then
					ListHeight = 56
				end

				SpotEmpty.Visible = Query ~= "" and #Entries == 0
				SpotEmpty.Text = "No matches for \u{201C}" .. Query .. "\u{201D}"
				SpotCount.Text = Query == "" and "" or (#Entries == 1 and "1 result" or (#Entries .. " results"))
				SpotHint.Text = Query == "" and "Find any tab, section or setting"
					or (UserInputService.KeyboardEnabled and "Enter opens \u{00B7} click a switch to flip it" or "Tap a row to open it")
				SpotList.CanvasPosition = Vector2.zero
				SpotSetHeight(ListHeight, animate)
				SpotHighlight()
			end

			local SpotPaint = function()
				local Palette = Theme.GetPalette()

				SpotPanel.BackgroundColor3 = Palette.Popover or Palette.Section
				SpotIcon.ImageColor3 = Theme.GetAccent():Lerp(Theme.Ink(Color3.new(1, 1, 1)), 0.25)
				SpotBox.TextColor3 = Palette.Text
				SpotBox.PlaceholderColor3 = Palette.Muted
				SpotEmpty.TextColor3 = Palette.Muted
				SpotHint.TextColor3 = Palette.Muted
				SpotCount.TextColor3 = Palette.Muted

				for index = 1, #Spot.Rows do
					Spot.Rows[index].Title.TextColor3 = Palette.Text
					Spot.Rows[index].Path.TextColor3 = Palette.Muted
				end

				if Spot.Open then
					SpotRender(false)
				end
			end

			SpotPaint()
			ThemeListenFor(Object, SpotPaint)

			Object.IsSearchOpen = function()
				return Spot.Open
			end

			Object.OpenSearch = function(_self)
				if Spot.Open or not Canvas.Visible or Object.WindowClosing then
					return
				end

				if Theme.IsFullMax() or Object.SearchStyle ~= "Spotlight" then
					References["TextBox"]:CaptureFocus()
					return
				end

				Object:SearchHideSuggestions()

				if Object.HideColorPickerPopover then
					Object:HideColorPickerPopover()
				end

				Spot.Open = true
				Spot.Token += 1
				SpotBox.Text = ""
				SpotRender(false)

				SpotVeil.Visible = true
				SpotPanel.Visible = true
				SpotVeil.BackgroundTransparency = 1
				SpotPanel.GroupTransparency = 1
				SpotScale.Scale = 0.96

				SmoothTween(SpotVeil, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { BackgroundTransparency = 0.5 })
				SmoothTween(SpotPanel, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { GroupTransparency = 0 })
				SmoothTween(SpotScale, TweenInfo.new(0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Scale = 1 })

				task.defer(function()
					if Spot.Open then
						SpotBox:CaptureFocus()
					end
				end)
			end

			Object.CloseSearch = function(_self, instant)
				if not Spot.Open then
					return
				end

				Spot.Open = false
				Spot.Token += 1

				local Token = Spot.Token

				if SpotBox:IsFocused() then
					SpotBox:ReleaseFocus()
				end

				if instant then
					SpotVeil.Visible = false
					SpotPanel.Visible = false
					return
				end

				SmoothTween(SpotVeil, TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { BackgroundTransparency = 1 })
				SmoothTween(SpotPanel, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { GroupTransparency = 1 })
				SmoothTween(SpotScale, TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Scale = 0.97 })

				task.delay(0.15, function()
					if Token == Spot.Token then
						SpotVeil.Visible = false
						SpotPanel.Visible = false
					end
				end)
			end

			SpotGo = function(entry)
				if not entry then
					return
				end

				Object:CloseSearch()
				Object:SearchNavigateTo(entry)
			end

			Object.Signals[#Object.Signals + 1] = SpotBox:GetPropertyChangedSignal("Text"):Connect(function()
				if Spot.Open then
					SpotRender(true)
				end
			end)

			Object.Signals[#Object.Signals + 1] = SpotBox.FocusLost:Connect(function(enterPressed)
				if enterPressed and Spot.Open then
					SpotGo(Spot.Entries[Spot.Selected])
				end
			end)

			Object.Signals[#Object.Signals + 1] = SpotVeil.MouseButton1Click:Connect(function()
				Object:CloseSearch()
			end)

			Object.Signals[#Object.Signals + 1] = UserInputService.InputBegan:Connect(function(input, processed)
				if input.UserInputType ~= Enum.UserInputType.Keyboard then
					return
				end

				local Key = input.KeyCode

				if Spot.Open then
					if Key == Enum.KeyCode.Escape then
						Object:CloseSearch()
					elseif Key == Enum.KeyCode.Down and #Spot.Entries > 0 then
						Spot.Selected = Spot.Selected >= #Spot.Entries and 1 or Spot.Selected + 1
						SpotHighlight()
						SpotReveal()
					elseif Key == Enum.KeyCode.Up and #Spot.Entries > 0 then
						Spot.Selected = Spot.Selected <= 1 and #Spot.Entries or Spot.Selected - 1
						SpotHighlight()
						SpotReveal()
					end

					return
				end

				if processed or Key ~= Enum.KeyCode.K or config.SearchHotkey == false then
					return
				end

				if not (UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) or UserInputService:IsKeyDown(Enum.KeyCode.RightControl)) then
					return
				end

				if Canvas.Visible and not Object.WindowClosing then
					Object:OpenSearch()
				end
			end)

			-- Top bar: the search icon becomes a "Search  Ctrl K" field that opens the palette.
			if Object.SearchStyle == "Spotlight" then
				local Ghost = Look.SearchEntry.Button
				local ShowKey = UserInputService.KeyboardEnabled and config.SearchHotkey ~= false

				Ghost.Size = UDim2.fromOffset(ShowKey and 150 or 112, 34)
				Look.SearchEntry.RestFill = 0.94
				Look.SearchEntry.HoverFill = 0.9
				Look.SearchEntry.Image.AnchorPoint = Vector2.new(0, 0.5)
				Look.SearchEntry.Image.Position = UDim2.new(0, 11, 0.5, 0)
				Look.SearchEntry.Image.Size = UDim2.fromOffset(15, 15)

				local GhostStroke = Instance.new("UIStroke")
				GhostStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
				GhostStroke.Color = Theme.Ink(Color3.new(1, 1, 1))
				GhostStroke.Transparency = 0.92
				GhostStroke.Parent = Ghost

				local GhostLabel = Instance.new("TextLabel")
				GhostLabel.Name = "Label"
				GhostLabel.BackgroundTransparency = 1
				GhostLabel.FontFace = Font.new(SpotFont, Enum.FontWeight.SemiBold, Enum.FontStyle.Normal)
				GhostLabel.Text = "Search"
				GhostLabel.TextColor3 = Theme.Ink(Color3.fromRGB(255, 240, 240))
				GhostLabel.TextTransparency = 0.45
				GhostLabel.TextSize = 14
				GhostLabel.TextXAlignment = Enum.TextXAlignment.Left
				GhostLabel.Position = UDim2.fromOffset(33, 0)
				GhostLabel.Size = UDim2.new(1, -40, 1, 0)
				GhostLabel.ZIndex = 4
				GhostLabel.Parent = Ghost
				Look.SearchEntry.Label = GhostLabel

				local GhostKey = SpotKey("Ctrl K", Ghost)
				GhostKey.AnchorPoint = Vector2.new(1, 0.5)
				GhostKey.Position = UDim2.new(1, -7, 0.5, 0)
				GhostKey.TextSize = 10
				GhostKey.Size = UDim2.fromOffset(0, 18)
				GhostKey.Visible = ShowKey

				Look.PageTitle.Size = UDim2.new(1, -300, 0, 32)
				Look.PaintTopButtons()
			end
		end

		for _, signal in {Rows.StartDragEvent(References["CanvasGroup"], References["InputBox"], nil, Object.WindowDragHooks)} do
			Object.Signals[#Object.Signals + 1] = signal
		end
	
		for _, signal in {Rows.StartDragEvent(References["FloatingMaximize"], References["InputBox_14"], function(isDragging, x, y)
			if isDragging then
				if not Chrome.DragStartedPosition then
					Chrome.DragStartedPosition = Vector2.new(x, y)
				end

				if Chrome.DragStartedPosition and (Vector2.new(x, y) - Chrome.DragStartedPosition).Magnitude > 6 then
					Chrome.MaximizeChipMoved = true
				end
			else
				if not Chrome.DragEndedPosition then
					Chrome.DragEndedPosition = Vector2.new(x, y)
				end
			end
		end)} do
			Object.Signals[#Object.Signals + 1] = signal
		end
	
		for _, signal in {HoverEvent(References["InputBox_14"], function(isHovering, x ,y)
			if isHovering then
				Chrome.FrameTweenObject.TweenProperty({
					BackgroundColor3 = Theme.GetPalette().Chip:Lerp(Theme.Ink(Color3.new(1, 1, 1)), 0.08);
					Size = UDim2.new(0, 46, 0, 46)
				})
			else
				Chrome.FrameTweenObject.RestoreProperty()
			end
		end, Chrome.HoverState)} do
			Object.Signals[#Object.Signals + 1] = signal
		end
	
		for _, signal in {ClickEvent(References["InputBox_14"], function()
			if not Chrome.DragStartedPosition or not Chrome.DragEndedPosition then
				return
			end
	
			local Distance = (Chrome.DragStartedPosition - Chrome.DragEndedPosition).Magnitude
	
			if Distance <= 12.5 then
				Object:Updated()
			end
	
			Chrome.DragStartedPosition = nil
			Chrome.DragEndedPosition = nil
		end)} do
			Object.Signals[#Object.Signals + 1] = signal
		end

		-- Settings button and page.
		local SettingsUi = {}
		SettingsUi.SettingsCallback = config.OnSettingsClick or config.SettingsCallback
		SettingsUi.SettingsPanel = Theme.Mount(References["Page"], References["ScreenGui"], Object)
		Object.SettingsPanel = SettingsUi.SettingsPanel
		SettingsUi.SettingsPanel.OnContentShown(Look.PaintSkin)
		Persist.NoticeWindow = Object
		Persist.FlushNotices()

		if Persist.RecordsRestored then
			Persist.Notice("Auto Save", "Restored data")
		end

		Persist.Notice("Auto Save", Persist.AutoSaveOn and "On" or "Off")

		if Library.EnsureMenuToggleKeybind then
			Library:EnsureMenuToggleKeybind(Object)

			if SettingsUi.SettingsPanel.MenuToggleRow and Library.MountMenuToggleSettingsRow then
				Library:MountMenuToggleSettingsRow(SettingsUi.SettingsPanel.MenuToggleRow)
			end
		end

		SettingsUi.SettingsOpen = false
		SettingsUi.SettingsHover = false
		SettingsUi.SettingsHoverState = {}
		SettingsUi.SettingsTween = CreateTween(References["InputBox_13"])

		SettingsUi.SettingsTween.UpdateProperty({
			BackgroundColor3 = true,
			BackgroundTransparency = true,
		})

		SettingsUi.RememberedTab = nil
		SettingsUi.TabText = Theme.Ink(Color3.fromRGB(243, 245, 247))

		SettingsUi.DeselectTabs = function()
			SettingsUi.RememberedTab = nil

			for index = 1, #Object.Tabs do
				local Tab = Object.Tabs[index]

				if Tab.config.IsSelected then
					SettingsUi.RememberedTab = Tab
					Tab.config.IsSelected = false
					Tab:UpdateState()
				end
			end
		end

		SettingsUi.RestoreTab = function()
			local Tab = SettingsUi.RememberedTab or Object.Tabs[1]

			if not Tab then
				return
			end

			Tab.config.IsSelected = true
			Tab:UpdateAllState(false)
			Tab:UpdateState()
		end

		SettingsUi.PaintSettingsButton = function()
			local Accent = Theme.GetAccent()
			local Palette = Theme.GetPalette()
			local Background = Theme.Ink(Color3.new(1, 1, 1))
			local Transparency = 1
			local IconColor = Theme.Ink(Color3.fromRGB(255, 240, 240))
			local TabText = Theme.Ink(Color3.fromRGB(255, 240, 240))
			local ContentTrans = 0.42

			local Skin = Object.Skin

			-- Glass, like the chosen tab: accent fill at 0.8, accent edge, soft glow, rose icon.
			if not Skin.SettingsStroke then
				local Stroke = Instance.new("UIStroke")
				Stroke.Name = "GlassStroke"
				Stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
				Stroke.Thickness = 1
				Stroke.Transparency = 1
				Stroke.Parent = References["InputBox_13"]
				Skin.SettingsStroke = Stroke

				local Glow = Instance.new("ImageLabel")
				Glow.Name = "GlassGlow"
				Glow.Active = false
				Glow.BackgroundTransparency = 1
				Glow.Image = ResolveAsset("rbxassetid://8992230677")
				Glow.ImageTransparency = 1
				Glow.AnchorPoint = Vector2.new(0.5, 0.5)
				Glow.Position = UDim2.fromScale(0.5, 0.5)
				Glow.Size = UDim2.new(1, 36, 1, 30)
				Glow.ZIndex = 0
				Glow:SetAttribute("ThemeFixed", true)
				Glow.Parent = References["InputBox_13"]
				Skin.SettingsGlow = Glow
			end

			Skin.SettingsStroke.Color = Accent
			SmoothTween(Skin.SettingsStroke, EaseSmooth, { Transparency = SettingsUi.SettingsOpen and 0.5 or 1 })
			Skin.SettingsGlow.ImageColor3 = Accent
			SmoothTween(Skin.SettingsGlow, EaseSmooth, { ImageTransparency = SettingsUi.SettingsOpen and Theme.GetPalette().Halo and 0.8 or 1 })
			References["SettingsLabel"].FontFace = Font.new("rbxasset://fonts/families/Nunito.json", SettingsUi.SettingsOpen and Enum.FontWeight.ExtraBold or Enum.FontWeight.SemiBold, Enum.FontStyle.Normal)

			if SettingsUi.SettingsOpen then
				Background = Accent
				Transparency = 0.8
				IconColor = Accent:Lerp(Theme.Ink(Color3.new(1, 1, 1)), 0.4)
				TabText = Theme.Ink(Color3.new(1, 1, 1))
				ContentTrans = 0
				Object.SetPageTitle("Settings")
			elseif SettingsUi.SettingsHover then
				Transparency = 0.955
				IconColor = Palette.Text
				TabText = Palette.Text
				ContentTrans = 0
			end

			Object.Skin.SettingsGradient.Color = AccentGradient()
			Object.Skin.SettingsGradient.Enabled = false

			SettingsUi.SettingsTween.SetProperty({
				BackgroundColor3 = Background,
				BackgroundTransparency = Transparency,
			})
			SettingsUi.SettingsTween.RestoreProperty()

			SmoothTween(References["ImageLabel_12"], EaseFast, {
				ImageColor3 = IconColor,
				ImageTransparency = ContentTrans,
			})
			SmoothTween(References["SettingsLabel"], EaseFast, {
				TextColor3 = TabText,
				TextTransparency = ContentTrans,
			})
			References["SettingsBar"].BackgroundColor3 = Accent
			References["SettingsBar"].BackgroundTransparency = 1
		end

		Theme.Bind(References["CanvasGroup"], "Window")
		Theme.Bind(References["Navigation"], "Navigation")
		Theme.Bind(References["Page"], "Page")
		Theme.Bind(References["FloatingMaximize"], "Chip")
		Theme.Note(References["InputBox_13"], SettingsUi.SettingsTween)
		ThemeListenFor(Object, function()
			Chrome.FrameTweenObject.SetProperty({
				BackgroundColor3 = Theme.GetPalette().Chip,
				Size = UDim2.fromOffset(44, 44),
			})
		end)
		ThemeListenFor(Object, SettingsUi.PaintSettingsButton)
		Theme.Apply(References["ScreenGui"])

		SettingsUi.SettingsPanel.OnVisible(function(visible, restore)
			SettingsUi.SettingsOpen = visible
			SettingsUi.SettingsHover = false
			SettingsUi.SettingsHoverState.Hovering = false
			SettingsUi.PaintSettingsButton()

			if visible then
				SettingsUi.DeselectTabs()
			elseif restore ~= false then
				SettingsUi.RestoreTab()
			end
		end)

		for _, signal in {HoverEvent(References["InputBox_13"], function(isHovering)
			SettingsUi.SettingsHover = isHovering

			if SettingsUi.SettingsOpen then
				return
			end

			SettingsUi.PaintSettingsButton()
		end, SettingsUi.SettingsHoverState)} do
			Object.Signals[#Object.Signals + 1] = signal
		end

		for _, signal in {ClickEvent(References["InputBox_13"], function()
			SettingsUi.SettingsPanel.Toggle()

			if SettingsUi.SettingsCallback then
				task.spawn(SettingsUi.SettingsCallback)
			end
		end)} do
			Object.Signals[#Object.Signals + 1] = signal
		end
	
		Theme.NoticeWindow = Object

		task.defer(Look.PlayWindowOpen)

		if config.Music ~= false then
			Object.MusicServer = type(config.MusicServer) == "string" and string.match(config.MusicServer, "^(https?://.-)/*$") or nil
			-- the default is the owner's key, and it is public on purpose: players can use their own in the tab's options
			Object.MusicToken = type(config.MusicToken) == "string" and config.MusicToken ~= "" and config.MusicToken
				or not Object.MusicServer and "apify_api_pJhbfrwTnlgUKByX6AGC4W2hxDB5fy05YbSm"
				or nil
			Object:CreateMusic()
		end

		return Object 
	end

	do
	local NoticeTweens = {}
	local NoticeReflowToken = 0
	local NoticeLimit = 5
	local NoticeGap = 9
	local NoticeAnticipate = TweenInfo.new(0.09, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	local NoticePush = TweenInfo.new(0.28, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
	local NoticeEnter = TweenInfo.new(0.38, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)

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
		-- Once: a kept connection holds the tween, and the tween holds the closed toast
		tween.Completed:Once(function()
			if NoticeTweens[frame] == tween then
				NoticeTweens[frame] = nil
			end
		end)
		tween:Play()
	end

	-- Fades every piece of a toast together (text, icon, glow, bar, outline), not just its card.
	local FadeNoticeContent = function(frame, info)
		for _, Item in frame:GetDescendants() do
			local Props = nil

			if Item:IsA("TextLabel") or Item:IsA("TextButton") or Item:IsA("TextBox") then
				Props = { TextTransparency = 1, BackgroundTransparency = 1 }
			elseif Item:IsA("ImageLabel") or Item:IsA("ImageButton") then
				Props = { ImageTransparency = 1, BackgroundTransparency = 1 }
			elseif Item:IsA("Frame") then
				Props = { BackgroundTransparency = 1 }
			elseif Item:IsA("UIStroke") then
				Props = { Transparency = 1 }
			end

			if Props then
				TweenService:Create(Item, info, Props):Play()
			end
		end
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
		local ToastGlow
	
		Object.ParentObject = self
		Object.References = References
		Object.Signals = {}
		Object.Threads = {}
	
		do
			References["Notification"].AutomaticSize = Enum.AutomaticSize.None
			References["Notification"].BackgroundColor3 = Color3.fromRGB(24, 16, 21)
			References["Notification"].BackgroundTransparency = 0.10
			References["Notification"].BorderColor3 = Color3.fromRGB(0, 0, 0)
			References["Notification"].BorderSizePixel = 0
			References["Notification"].ClipsDescendants = true
			References["Notification"].LayoutOrder = Object.ParentObject.NotificationsId
			if Theme.NoticeCorners[Theme.GetNoticeCorner()].Bottom then
				References["Notification"].AnchorPoint = Vector2.new(0, 1)
				References["Notification"].Position = UDim2.new(0, 0, 1, 80)
			else
				References["Notification"].AnchorPoint = Vector2.new(0, 0)
				References["Notification"].Position = UDim2.fromOffset(0, -80)
			end
			References["Notification"].Size = UDim2.new(1, 0, 0, HasCallback and 96 or 66)
			References["Notification"].Name = "Notification" -- Frame
			References["Notification"].Parent = Parent -- StarterGui.ScreenGui.Notifications.Notification
			do
				References["UICorner_27"].BottomLeftRadius = UDim.new(0, 16)
				References["UICorner_27"].BottomRightRadius = UDim.new(0, 16)
				References["UICorner_27"].CornerRadius = UDim.new(0, 16)
				References["UICorner_27"].TopLeftRadius = UDim.new(0, 16)
				References["UICorner_27"].TopRightRadius = UDim.new(0, 16)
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
					References["TextLabel_16"].FontFace = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.SemiBold, Enum.FontStyle.Normal)
					References["TextLabel_16"].FontSize = Enum.FontSize.Size14
					References["TextLabel_16"].Text = config.CallbackText or "Try again"
					References["TextLabel_16"].RichText = true
					References["TextLabel_16"].TextColor3 = Theme.Ink(Color3.fromRGB(255, 255, 255))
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
				References["UIStroke_18"].Color = Theme.Ink(Color3.fromRGB(255, 255, 255))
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
					References["UIStroke_19"].Color = Theme.Ink(Color3.fromRGB(255, 255, 255))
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

			-- A rounded group clips the glow to the card so it never shows past the corner.
			local ToastGlowClip = Instance.new("CanvasGroup")
			ToastGlowClip.Name = "GlowClip"
			ToastGlowClip.Active = false
			ToastGlowClip.BackgroundTransparency = 1
			ToastGlowClip.BorderSizePixel = 0
			ToastGlowClip.Size = UDim2.fromScale(1, 1)
			ToastGlowClip.ZIndex = 1
			ToastGlowClip.Parent = References["Notification"]

			local ToastGlowCorner = Instance.new("UICorner")
			ToastGlowCorner.CornerRadius = UDim.new(0, 16)
			ToastGlowCorner.Parent = ToastGlowClip

			ToastGlow = Helpers.CreateRadialGlow(ToastGlowClip, UDim2.fromOffset(20, 16), 300, 170, AccentColor(), 0.42, 14, 1)

			IconTile = Instance.new("Frame")
			IconTile.Name = "IconTile"
			IconTile.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
			IconTile.BackgroundTransparency = 0
			IconTile.BorderSizePixel = 0
			IconTile.Position = UDim2.fromOffset(13, 13)
			IconTile.Size = UDim2.fromOffset(36, 36)
			IconTile.ZIndex = 2
			IconTile.Parent = References["Notification"]

			local IconCorner = Instance.new("UICorner")
			IconCorner.CornerRadius = UDim.new(0, 11)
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
			Divider.BackgroundTransparency = 1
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
			Close.FontFace = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.SemiBold, Enum.FontStyle.Normal)
			Close.Position = UDim2.new(1, -10, 0, 31)
			Close.Size = UDim2.fromOffset(22, 22)
			Close.Text = ""
			Close.TextColor3 = Theme.Ink(Color3.fromRGB(255, 235, 235))
			Close.TextSize = 16
			Close.ZIndex = 3
			Close.Parent = References["Notification"]

			local CloseLines = {}
			for _, rot in { 45, -45 } do
				local L = Instance.new("Frame")
				L.AnchorPoint = Vector2.new(0.5, 0.5)
				L.Position = UDim2.fromScale(0.5, 0.5)
				L.Size = UDim2.fromOffset(11, 2)
				L.Rotation = rot
				L.BorderSizePixel = 0
				L.BackgroundColor3 = Theme.Ink(Color3.fromRGB(255, 235, 235))
				L.BackgroundTransparency = 0.58
				L.ZIndex = 4
				L.Parent = Close
				local LC = Instance.new("UICorner")
				LC.CornerRadius = UDim.new(1, 0)
				LC.Parent = L
				CloseLines[#CloseLines + 1] = L
			end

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
				References["Title"].FontFace = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.ExtraBold, Enum.FontStyle.Normal)
				References["Title"].FontSize = Enum.FontSize.Size14
				References["Title"].RichText = true
				References["Title"].Text = config.Title or "Pet not found"
				References["Title"].TextColor3 = Theme.Ink(Color3.fromRGB(255, 245, 245))
				References["Title"].TextScaled = false
				References["Title"].TextSize = 18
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
				References["Title"].Position = UDim2.fromOffset(60, 12)
				References["Title"].Size = UDim2.new(1, -92, 0, 20)
				References["Title"].ZIndex = 3
				References["Title"].Name = "Title" -- TextLabel
				References["Title"].Parent = References["Notification"] -- StarterGui.ScreenGui.Notifications.Notification.Title
			end
			do
				References["Description"].FontFace = BodyFace
				References["Description"].FontSize = Enum.FontSize.Size14
				References["Description"].RichText = true
				References["Description"].Text = config.Description or "WE couldn't find that pet. Try checking another AREA!"
				References["Description"].TextColor3 = Theme.Ink(Color3.fromRGB(255, 240, 240))
				References["Description"].TextTransparency = 0.38
				References["Description"].TextScaled = false
				References["Description"].TextSize = 16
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
				References["Description"].Position = UDim2.fromOffset(60, 32)
				References["Description"].Size = UDim2.new(1, -92, 0, 18)
				References["Description"].ZIndex = 3
				References["Description"].Name = "Description" -- TextLabel
				References["Description"].Parent = References["Notification"] -- StarterGui.ScreenGui.Notifications.Notification.Description
				do
					References["UITextSizeConstraint"].MaxTextSize = 16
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

		-- Time-left bar: inset from the edges with round ends so it stays inside the rounded card.
		local DurationTrack = Instance.new("Frame")
		DurationTrack.Name = "Duration"
		DurationTrack.AnchorPoint = Vector2.new(0, 1)
		DurationTrack.BackgroundColor3 = Theme.Ink(Color3.fromRGB(255, 255, 255))
		DurationTrack.BackgroundTransparency = 0.92
		DurationTrack.BorderSizePixel = 0
		DurationTrack.Position = UDim2.new(0, 16, 1, -8)
		DurationTrack.Size = UDim2.new(1, -32, 0, 3)
		DurationTrack.ZIndex = 4
		DurationTrack.Parent = References["Notification"]

		local DurationTrackCorner = Instance.new("UICorner")
		DurationTrackCorner.CornerRadius = UDim.new(1, 0)
		DurationTrackCorner.Parent = DurationTrack

		local DurationFill = Instance.new("Frame")
		DurationFill.Name = "Fill"
		DurationFill.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		DurationFill.BorderSizePixel = 0
		DurationFill.Size = UDim2.fromScale(1, 1)
		DurationFill.ZIndex = 4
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

			References["Notification"].BackgroundColor3 = Palette.Popover or Palette.Chip
			References["Notification"].BackgroundTransparency = 0.06
			References["Title"].TextColor3 = Palette.Text
			References["Description"].TextColor3 = Theme.Ink(Color3.fromRGB(255, 240, 240))
			References["Description"].TextTransparency = 0.38
			References["UIStroke_18"].Enabled = true
			References["UIStroke_18"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			References["UIStroke_18"].Color = Theme.IsGlass() and Theme.Ink(Color3.new(1, 1, 1)) or Palette.SectionStroke
			References["UIStroke_18"].Thickness = 1
			References["UIStroke_18"].Transparency = Theme.IsGlass() and 0.90 or 0.45
			References["UIGradient_5"].Enabled = false
			References["UIGradient_6"].Enabled = false
			References["UIGradient_7"].Enabled = false
			References["UIStroke_19"].Enabled = false
			References["AccentStrip"].Visible = false
			References["AccentStrip"].BackgroundColor3 = Strip
			References["ImageLabel_16"].ImageColor3 = Strip
			ToastGlow(Strip, Theme.IsGlass(), Palette.Halo and 0.42 or 0.12)

			if IconTile then
				local TileGradient = IconTile:FindFirstChild("TileGradient")

				if not TileGradient then
					TileGradient = Instance.new("UIGradient")
					TileGradient.Name = "TileGradient"
					TileGradient.Rotation = 45
					TileGradient.Parent = IconTile
				end

				IconTile.BackgroundColor3 = Color3.new(1, 1, 1)
				IconTile.BackgroundTransparency = 0
				TileGradient.Color = Helpers.Fade(Strip)
				References["ImageLabel_16"].ImageColor3 = Theme.OnAccent(Strip)
				References["ImageLabel_16"]:SetAttribute("ThemeFixed", true)
			end

			if Divider then
				Divider.BackgroundColor3 = Palette.Muted
				Divider.BackgroundTransparency = 1
			end

			if Close then
				Close.TextColor3 = Palette.Muted
			end

			DurationTrack.BackgroundTransparency = 0.92

			local FillGradient = DurationFill:FindFirstChild("FillGradient")

			if not FillGradient then
				FillGradient = Instance.new("UIGradient")
				FillGradient.Name = "FillGradient"
				FillGradient.Parent = DurationFill
			end

			DurationFill.BackgroundColor3 = Color3.new(1, 1, 1)
			FillGradient.Color = Helpers.Fade(Strip)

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
					BackgroundColor3 = Helpers.AccentHover(),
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

				task.spawn(config.Callback or NoCallback)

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

				local Leave = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In)

				FadeNoticeContent(Frame, Leave)
				PlayNoticeMotion(Frame, Leave, {
					Position = NoticePosition(Distance - 10, FromBottom),
					BackgroundTransparency = 1,
				})
			end

			if WindowObject then
				ReflowNotices(WindowObject)
			end

			task.delay(0.22, function()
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
	
		-- Music stays last, also in Home's dock
		local Last = self.Tabs[#self.Tabs]

		table.insert(self.Tabs, Last and Last.IsMusic and #self.Tabs or #self.Tabs + 1, Object)
	
		local Parent = self.References["ScrollingFrame"]
	
		local References = GetReferenceFactory(self.References)
	
		Object.ParentObject = self
		Object.References = References
		Object.Signals = {}
		Object.Threads = {}
		Object.Sections = {}

		local FullTabSize = UDim2.new(0, 152, 0, 38)
		local SidebarSize = UDim2.new(1, -24, 0, 39)

		local function TabSizeForMode()
			if Theme.IsFullMax() then
				return FullTabSize
			end

			return SidebarSize
		end

		do
			References["Tab"].AnchorPoint = Vector2.new(0.5, 0.5)
			References["Tab"].BackgroundColor3 = Helpers.TabWash()
			References["Tab"].BackgroundTransparency = 0.925000011920929
			References["Tab"].BorderColor3 = Color3.fromRGB(0, 0, 0)
			References["Tab"].BorderSizePixel = 0
			References["Tab"].Position = UDim2.new(0.5, 0, 0.5, 0)
			References["Tab"].Size = TabSizeForMode()
			References["Tab"].Name = "Tab" -- Frame
			References["Tab"].Parent = Parent -- StarterGui.ScreenGui.CanvasGroup.Navigation.Tabs.ScrollingFrame.Tab
			do
				References["TextLabel"].FontFace = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.SemiBold, Enum.FontStyle.Normal)
				References["TextLabel"].FontSize = Enum.FontSize.Size18
				References["TextLabel"].Text = config.Text or "Native"
				References["TextLabel"].TextColor3 = Theme.Ink(Color3.fromRGB(243.00000071525574, 245.00000059604645, 247.00000047683716))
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
				References["ImageLabel_2"].ImageContent = Content.fromUri(config.Asset or ResolveAsset("rbxassetid://102270248923721"))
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
		
		local TabCorner = Instance.new("UICorner")
		TabCorner.CornerRadius = UDim.new(0, 12)
		TabCorner.Parent = References["Tab"]

		local TabGradient = Instance.new("UIGradient")
		TabGradient.Rotation = 18
		TabGradient.Enabled = true
		TabGradient.Parent = References["Tab"]

		local TabSheen = Instance.new("Frame")
		TabSheen.Name = "ActiveSheen"
		TabSheen.Active = false
		TabSheen.BackgroundColor3 = Theme.Ink(Color3.new(1, 1, 1))
		TabSheen.BackgroundTransparency = 1
		TabSheen.BorderSizePixel = 0
		TabSheen.Position = UDim2.new(0, 8, 0, 0)
		TabSheen.Size = UDim2.new(1, -16, 0, 1)
		TabSheen.Visible = true
		TabSheen.ZIndex = 3
		TabSheen.Parent = References["Tab"]

		local TabFontIdle = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.SemiBold, Enum.FontStyle.Normal)
		local TabFontActive = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.ExtraBold, Enum.FontStyle.Normal)

		-- Glass tab: the chosen tab is a red glass pill with an accent edge and a soft glow.
		local TabStroke = Instance.new("UIStroke")
		TabStroke.Name = "GlassStroke"
		TabStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		TabStroke.Thickness = 1
		TabStroke.Transparency = 1
		TabStroke.Parent = References["Tab"]

		local TabGlow = Instance.new("ImageLabel")
		TabGlow.Name = "GlassGlow"
		TabGlow.Active = false
		TabGlow.BackgroundTransparency = 1
		TabGlow.Image = ResolveAsset("rbxassetid://8992230677")
		TabGlow.ImageTransparency = 1
		TabGlow.AnchorPoint = Vector2.new(0.5, 0.5)
		TabGlow.Position = UDim2.fromScale(0.5, 0.5)
		TabGlow.Size = UDim2.new(1, 36, 1, 30)
		TabGlow.ZIndex = 0
		TabGlow:SetAttribute("ThemeFixed", true)
		TabGlow.Parent = References["Tab"]

		References["TextLabel"].TextScaled = false
		References["TextLabel"].TextWrapped = false
		References["TextLabel"].TextWrap = false
		References["TextLabel"].TextSize = 18
		References["TextLabel"].TextTruncate = Enum.TextTruncate.AtEnd
		References["TextLabel"].Position = UDim2.new(0, 41, 0.5, 0)
		References["TextLabel"].Size = UDim2.new(1, -52, 0, 22)
		References["ImageLabel_2"].SizeConstraint = Enum.SizeConstraint.RelativeXY
		References["ImageLabel_2"].Position = UDim2.new(0, 12, 0.5, 0)
		References["ImageLabel_2"].Size = UDim2.fromOffset(18, 18)
		References["Bar"].Visible = false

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

			local Palette = Theme.GetPalette()
			local Accent = AccentColor()
			local Wash = config.IsSelected and Accent or Theme.Ink(Color3.new(1, 1, 1))
			local Transparency = config.IsSelected and 0.8 or 1

			TabGradient.Enabled = false
			TabStroke.Color = Accent
			SmoothTween(TabStroke, EaseSmooth, {
				Transparency = config.IsSelected and 0.5 or 1,
			})
			TabGlow.ImageColor3 = Accent
			SmoothTween(TabGlow, EaseSmooth, {
				ImageTransparency = config.IsSelected and Palette.Halo and 0.8 or 1,
			})
			SmoothTween(TabSheen, EaseSmooth, {
				BackgroundTransparency = config.IsSelected and 0.86 or 1,
			})

			if config.IsSelected then
				References["TextLabel"].FontFace = TabFontActive
				SmoothTween(References["ImageLabel_2"], EaseSmooth, {
					ImageColor3 = Accent:Lerp(Theme.Ink(Color3.new(1, 1, 1)), 0.4),
					ImageTransparency = 0,
				})
				SmoothTween(References["TextLabel"], EaseSmooth, {
					TextColor3 = Theme.Ink(Color3.new(1, 1, 1)),
					TextTransparency = 0,
				})
				References["Bar"].BackgroundTransparency = 0

				if Object.ParentObject and Object.ParentObject.SetPageTitle then
					Object.ParentObject.SetPageTitle(config.Text)
				end
			else
				References["TextLabel"].FontFace = TabFontIdle
				SmoothTween(References["ImageLabel_2"], EaseSmooth, {
					ImageColor3 = Theme.Ink(Color3.fromRGB(255, 240, 240)),
					ImageTransparency = 0.38,
				})
				SmoothTween(References["TextLabel"], EaseSmooth, {
					TextColor3 = Theme.Ink(Color3.fromRGB(255, 240, 240)),
					TextTransparency = 0.38,
				})
				References["Bar"].BackgroundTransparency = 1
			end

			TabTweenObject.SetProperty({
				BackgroundColor3 = Wash;
				BackgroundTransparency = Transparency;
			})
			TabTweenObject.TweenProperty({
				BackgroundColor3 = Wash;
				BackgroundTransparency = Transparency;
			})
	
			for _, object in Object.Sections do
				local References = object.References
	
				-- no sub-tabs yet = no room taken: the empty pill bar was a blank gap at the top
				References["SectionFrame"].Visible = config.IsSelected and (#object.SectionOptions > 0 or object.IsHome == true)

				-- a window resize does not reach hidden pills, so a tab used to open with the old height
				if config.IsSelected and object.SyncOptionsHeight then
					object.SyncOptionsHeight()
				end

				if object.IsHome == true then
					object.Sync()
				end
			end
		end
	
		if config.IsSelected then
			Object:UpdateAllState(false)
		end
	
		Object:UpdateState()

		ThemeListenFor(Object, function()
			Object:UpdateState()
		end)
	
		local HoverGrow = nil

		for _, signal in {HoverEvent(References["InputBox_12"], function(isHovering, x ,y)
			if isHovering then
				local HoverProps = {
					BackgroundColor3 = config.IsSelected and AccentColor() or Theme.Ink(Color3.new(1, 1, 1));
					BackgroundTransparency = config.IsSelected and 0.74 or 0.955;
				}

				if not config.IsSelected then
					SmoothTween(References["TextLabel"], EaseFast, {
						TextColor3 = Theme.GetPalette().Text,
						TextTransparency = 0,
					})
					SmoothTween(References["ImageLabel_2"], EaseFast, {
						ImageColor3 = Theme.GetPalette().Text,
						ImageTransparency = 0,
					})
				end

				if Theme.IsFullMax() then
					TabTweenObject.TweenProperty(HoverProps)
					References["Tab"].Size = FullTabSize
				else
					TabTweenObject.TweenProperty(HoverProps)
				end
			elseif Theme.IsFullMax() then
				TabTweenObject.TweenProperty({
					BackgroundColor3 = config.IsSelected and AccentColor() or Theme.Ink(Color3.new(1, 1, 1));
					BackgroundTransparency = config.IsSelected and 0.8 or 1;
				})
				References["Tab"].Size = FullTabSize
				Object:UpdateState()
			else
				HoverGrow = nil
				TabTweenObject.RestoreProperty()
				References["Tab"].Size = SidebarSize
				Object:UpdateState()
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
			-- every tab shares this scroller, so a new tab used to open where the last one was scrolled to
			self.References["ScrollingFrame_2"].CanvasPosition = Vector2.zero

			if Object.ParentObject and Object.ParentObject.PlayPageTransition then
				Object.ParentObject.PlayPageTransition(true)
			end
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
			-- Full width: one section per row at every window size. Half width put two sections side
			-- by side once the window was wide enough, which rescaled the page as it crossed over.
			References["SectionFrame"].Size = UDim2.new(1, 0, 0, 36 + 20)
			References["SectionFrame"].Visible = false -- until it has a sub-tab
			References["SectionFrame"].Name = "SectionFrame" -- Frame
			References["SectionFrame"].Parent = Parent -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame
			do
				References["UIPadding_5"].PaddingBottom = UDim.new(0, 0)
				References["UIPadding_5"].PaddingLeft = UDim.new(0, 0)
				References["UIPadding_5"].PaddingRight = UDim.new(0, 0)
				References["UIPadding_5"].PaddingTop = UDim.new(0, 4)
				References["UIPadding_5"].Parent = References["SectionFrame"] -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.UIPadding
			end
			do
				References["UICorner_4"].Parent = References["SectionFrame"] -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.UICorner
			end
			do
				References["UIStroke_7"].BorderStrokePosition = Enum.BorderStrokePosition.Center
				References["UIStroke_7"].Color = Color3.fromRGB(45.00000111758709, 45.00000111758709, 45.00000111758709)
				References["UIStroke_7"].Parent = References["SectionFrame"] -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.UIStroke
				References["SectionFrame"].BackgroundTransparency = 1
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
				References["Options"].Size = UDim2.new(1, 0, 0, 36)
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
					OptionScroller.ScrollBarThickness = 0
					OptionScroller.ScrollingDirection = Enum.ScrollingDirection.X
					OptionScroller.AutomaticCanvasSize = Enum.AutomaticSize.X
					OptionScroller.CanvasSize = UDim2.new(0, 0, 0, 0)
					OptionScroller.ClipsDescendants = true
					OptionScroller.Parent = References["Options"]

					local OptionScrollPad = Instance.new("UIPadding")
					OptionScrollPad.PaddingLeft = UDim.new(0, 1)
					OptionScrollPad.PaddingRight = UDim.new(0, 2)
					OptionScrollPad.PaddingTop = UDim.new(0, 2)
					OptionScrollPad.PaddingBottom = UDim.new(0, 2)
					OptionScrollPad.Parent = OptionScroller

					rawset(References, "OptionScroller", OptionScroller)

					References["UIListLayout_4"].Padding = UDim.new(0, 7)
					References["UIListLayout_4"].FillDirection = Enum.FillDirection.Horizontal
					References["UIListLayout_4"].VerticalAlignment = Enum.VerticalAlignment.Center
					References["UIListLayout_4"].SortOrder = Enum.SortOrder.LayoutOrder
					References["UIListLayout_4"].Parent = OptionScroller
				end
				do
					References["UIPadding_3"].PaddingBottom = UDim.new(0, 0)
					References["UIPadding_3"].PaddingLeft = UDim.new(0, 0)
					References["UIPadding_3"].PaddingRight = UDim.new(0, 0)
					References["UIPadding_3"].PaddingTop = UDim.new(0, 0)
					References["UIPadding_3"].Parent = References["Options"] -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Options.UIPadding
				end
				do
					References["UIStroke_8"].BorderStrokePosition = Enum.BorderStrokePosition.Center
					References["UIStroke_8"].Color = Theme.GetPalette().SectionStroke
					References["UIStroke_8"].Parent = References["Options"] -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Options.UIStroke
					Theme.BindStroke(References["UIStroke_8"])
						References["UIStroke_8"].Transparency = 1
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
				References["Actions"].Size = UDim2.new(1, -2, 0, 10)
				References["Actions"].Name = "Actions" -- Frame
				References["Actions"].Parent = References["SectionFrame"] -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions
				do
					References["UIListLayout_6"].ItemLineAlignment = Enum.ItemLineAlignment.Center
					References["UIListLayout_6"].Padding = UDim.new(0, Rows.ActionsListLayoutPadding)
					References["UIListLayout_6"].SortOrder = Enum.SortOrder.LayoutOrder
					References["UIListLayout_6"].Parent = References["Actions"] -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.UIListLayout
				end
			end
			do
				References["UIListLayout_7"].Padding = UDim.new(0, 8)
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
				References["UISizeConstraint_7"].MinSize = Vector2.new(340, 0)
				References["UISizeConstraint_7"].Parent = References["SectionFrame"] -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.UISizeConstraint
			end
		end

		Object.LayoutBaseSizes = {
			SectionFrame = References["SectionFrame"].Size,
			Actions = References["Actions"].Size,
		}

		-- Section option pills wrap onto more rows when they do not fit, instead of scrolling
		-- sideways where the last ones were cut in half or out of reach. Options grows by
		-- OptionsExtra and the section grows with it. CreateSection WrapOptions = false keeps the
		-- old one-row sideways scroller.
		Object.OptionsExtra = 0

		do
			local Scroller = rawget(References, "OptionScroller")
			local PillLayout = References["UIListLayout_4"]

			if Scroller and config.WrapOptions ~= false then
				Scroller.AutomaticCanvasSize = Enum.AutomaticSize.None
				Scroller.CanvasSize = UDim2.new(0, 0, 0, 0)
				Scroller.CanvasPosition = Vector2.zero
				Scroller.ScrollingEnabled = false
				PillLayout.Wraps = true

				local SyncOptionsHeight = function()
					local Frame = References["SectionFrame"]

					if not Frame.Parent or not Scroller.Parent then
						return
					end

					-- One row of 30px pills fits the 36px bar; each extra row adds its height + gap.
					local Content = LayoutOffset(Scroller, PillLayout.AbsoluteContentSize.Y)
					local Extra = Content > 32 and math.ceil(Content - 30) or 0

					if Extra == Object.OptionsExtra then
						return
					end

					local Delta = Extra - Object.OptionsExtra
					Object.OptionsExtra = Extra
					References["Options"].Size = UDim2.new(1, 0, 0, 36 + Extra)
					Frame.Size = Frame.Size + UDim2.fromOffset(0, Delta)
				end

				Object.SyncOptionsHeight = SyncOptionsHeight
				Object.Signals[#Object.Signals + 1] = PillLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(SyncOptionsHeight)
				task.defer(SyncOptionsHeight)
			end
		end

		local Window = self.ParentObject

		if Window and Window.ApplySectionFlow then
			Window:ApplySectionFlow(Object)
		end

		return Object
	end
	
	-- plain text: a player's display name can hold "<"
	Helpers.Line = function(parent, name, font, size, height)
		return Helpers.New("TextLabel", {
			Name = name,
			BackgroundTransparency = 1,
			FontFace = font,
			Text = "",
			TextSize = size,
			TextTruncate = Enum.TextTruncate.AtEnd,
			TextXAlignment = Enum.TextXAlignment.Left,
			Size = UDim2.new(1, 0, 0, height),
		}, parent)
	end

	-- the menu's quiet text: readable on the glow too, where the gray one is not
	Helpers.Quiet = function(label)
		label.TextColor3 = Theme.Ink(Color3.fromRGB(255, 240, 240))
		label.TextTransparency = 0.36
	end

	-- the gradient button of the Home cards and the key system: returns it, its gradient and its label
	Helpers.GradientButton = function(parent, text)
		local Button = Helpers.New("TextButton", {
			Name = "Button",
			AutoButtonColor = false,
			BackgroundColor3 = Color3.new(1, 1, 1),
			BorderSizePixel = 0,
			Text = "",
		}, parent)
		Helpers.Corner(Button)

		local Gradient = Helpers.New("UIGradient", { Rotation = 20 }, Button)

		-- its own label: the gradient would tint the button's text
		local Label = Helpers.New("TextLabel", {
			BackgroundTransparency = 1,
			FontFace = Rows.ActionRowTitleFont,
			Size = UDim2.fromScale(1, 1),
			Text = text,
			TextColor3 = Color3.new(1, 1, 1),
			TextSize = 16,
		}, Button)
		Helpers.PaintOnAccent(Label, "TextColor3")

		Button.MouseEnter:Connect(function()
			SmoothTween(Button, EaseFast, { BackgroundColor3 = Color3.fromRGB(232, 232, 232) })
		end)

		Button.MouseLeave:Connect(function()
			SmoothTween(Button, EaseFast, { BackgroundColor3 = Color3.new(1, 1, 1) })
		end)

		return Button, Gradient, Label
	end

	-- The 3D stage under Home and the key system: glass panels on tilted parts in front of the camera, the
	-- player's avatar and a greeting. Positions are design pixels on a 1280 x 720 screen, from its middle.
	Helpers.CreateStage = function(parent, blurWanted)
		local New, Line = Helpers.New, Helpers.Line
		local Pad = 16
		local Sharp = 2 -- canvas pixels per design pixel, so tilted text stays crisp
		local Reach = 8 -- studs to the panels: right at the camera, text wobbles far from the map's origin
		local BindName = "NativeHome_" .. HttpService:GenerateGUID(false)
		local Stage = { Open = false, Planes = {}, Clear = 1, Near = 0, Tilt = 1 } -- Pose(deltaTime), when set, moves the planes before each frame
		local HiddenGuis = {}
		local Lean = Vector2.zero
		local Rise = 0
		local AvatarAsked = false

		-- A floating panel is the window's glass: its see-through backdrop, the blur when Acrylic is on, and
		-- the accent glowing out of the top left corner, sized as on the window. While the stage is down
		-- (Home as a page) the window is behind the card, so the card is only a faint wash.
		Stage.MakePanel = function(panel, radius)
			Helpers.Corner(panel, UDim.new(0, radius))

			local Stroke = Helpers.Stroke(panel)
			local Shine = New("UIGradient", { Rotation = 102 }, panel)

			-- the group rounds off the glow; a plain frame would clip it square
			local Clip = New("CanvasGroup", {
				Name = "GlowClip",
				BackgroundTransparency = 1,
				Size = UDim2.fromScale(1, 1),
				ZIndex = 0,
			}, panel)
			Helpers.Corner(Clip, UDim.new(0, radius))

			local PaintGlow, Glow = Helpers.CreateRadialGlow(Clip, UDim2.new(), 0, 0, AccentColor(), 0.5)
			local Blur = Helpers.Acrylic.Attach(panel, function()
				return radius * LayoutScale(panel)
			end)

			Glow.Size = UDim2.fromScale(1.06, 1.04)
			panel.Destroying:Connect(Blur.Destroy)

			return function(isHidden)
				local Palette = Theme.GetPalette()
				local Glass = Theme.IsGlass()
				local Blurred = Stage.Open and not isHidden and blurWanted()

				Blur.SetEnabled(Blurred, not Blurred and isHidden ~= "Fading")
				Shine.Enabled = Stage.Open
				Shine.Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Palette.Backdrop1 or Palette.Window),
					ColorSequenceKeypoint.new(0.45, Palette.Backdrop2 or Palette.Window),
					ColorSequenceKeypoint.new(0.78, Palette.Backdrop3 or Palette.Window),
					ColorSequenceKeypoint.new(1, Palette.Backdrop4 or Palette.Window),
				})
				Clip.Visible = Stage.Open
				PaintGlow(AccentColor(), Glass, Palette.GlowAlpha)
				panel.BackgroundColor3 = Stage.Open and Color3.new(1, 1, 1) or Palette.Section
				panel.BackgroundTransparency = Theme.Transparency(Blurred and Palette.BlurTransparency or Stage.Open and Palette.WindowTransparency or Palette.SectionTransparency or 0) * Stage.Clear
				Stroke.Color = Glass and Theme.Ink(Color3.new(1, 1, 1)) or Palette.SectionStroke
				Stroke.Transparency = Glass and (Stage.Open and 0.9 or 0.92) or 0
			end, Glow
		end

		local MakePart = function()
			local Part = New("Part", {
				Name = "NativeHome",
				Anchored = true,
				CanCollide = false,
				CanQuery = false,
				CanTouch = false,
				CastShadow = false,
				Color = Color3.new(0, 0, 0),
				Locked = true,
				Material = Enum.Material.Neon,
				Transparency = 1,
			})

			return Part
		end

		-- Left and Right are the screen edges to land on, their depths how far away each one is. Turn swings the
		-- plane around its left edge. With Wall it is part of that plane instead: X and Top are its spot on the
		-- wall and Lift how far it stands out, all in design pixels. A wall is made before what is on it.
		Stage.MakePlane = function(plane)
			plane.Part = MakePart()
			plane.Gui = New("SurfaceGui", {
				Name = "NativeHome",
				Adornee = plane.Part,
				AlwaysOnTop = true,
				Enabled = false,
				Face = Enum.NormalId.Back,
				LightInfluence = 0,
				ResetOnSpawn = false,
				SizingMode = Enum.SurfaceGuiSizingMode.FixedSize,
				ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
			}, parent)
			plane.Root = New("Frame", {
				Name = "Root",
				BackgroundTransparency = 1,
			}, plane.Gui)
			New("UIScale", { Name = "InterfaceScale", Scale = Sharp }, plane.Root)

			plane.Sharp = Sharp
			plane.Resize = function(height)
				local Width = plane.Right - plane.Left

				plane.Height = height
				plane.Root.Size = UDim2.fromOffset(Width, height)
				plane.Gui.CanvasSize = Vector2.new(Width, height) * Sharp
			end

			plane.Resize(plane.Height)
			Stage.Planes[#Stage.Planes + 1] = plane

			return plane
		end

		local Greeting = Stage.MakePlane({ Left = -604, Right = -384, LeftDepth = 0.88, RightDepth = 1, Y = -196, Height = 78 })

		local GreetingCard = New("Frame", { BorderSizePixel = 0, Size = UDim2.fromScale(1, 1) }, Greeting.Root)

		local PaintGreeting = Stage.MakePanel(GreetingCard, 16)
		local Hello = Line(GreetingCard, "Hello", Rows.ActionRowDescriptionFont, 15, 20)
		local Who = Line(GreetingCard, "Who", Rows.ActionRowTitleFont, 21, 26)

		Hello.Position = UDim2.fromOffset(Pad, 14)
		Hello.Size = UDim2.new(1, -Pad * 2, 0, 20)
		Who.Position = UDim2.fromOffset(Pad, 36)
		Who.Size = UDim2.new(1, -Pad * 2, 0, 26)
		Who.Text = Players.LocalPlayer.DisplayName

		-- flat layer: the avatar, and Home's dock
		local Gui = New("ScreenGui", {
			Name = "NativeHome",
			DisplayOrder = 1000,
			Enabled = false,
			IgnoreGuiInset = true,
			ResetOnSpawn = false,
			ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		}, parent)

		-- frees the mouse in first person, as the window does
		New("TextButton", { Name = "MouseModal", Modal = true, Active = false, BackgroundTransparency = 1, Size = UDim2.new(), Text = "" }, Gui)

		local Flat = New("Frame", {
			Name = "Flat",
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(1280, 720),
		}, Gui)
		local FlatScale = New("UIScale", { Name = "InterfaceScale" }, Flat)

		local PaintFloor, Floor = Helpers.CreateRadialGlow(Flat, UDim2.fromOffset(300, 556), 380, 110, AccentColor(), 0.5)
		local Avatar = New("ViewportFrame", {
			Name = "Avatar",
			Ambient = Color3.fromRGB(150, 150, 160),
			BackgroundTransparency = 1,
			ImageTransparency = 1,
			LightColor = Color3.fromRGB(255, 255, 255),
			LightDirection = Vector3.new(0.6, -0.8, 1),
			Position = UDim2.fromOffset(120, 130),
			Size = UDim2.fromOffset(360, 450),
		}, Flat)
		local AvatarCamera = New("Camera", { FieldOfView = 30 }, Avatar)
		local AvatarMiddle, AvatarDistance = CFrame.identity, 14

		Avatar.CurrentCamera = AvatarCamera

		Stage.Gui, Stage.Flat, Stage.Greeting = Gui, Flat, Greeting
		Stage.Hello, Stage.Who, Stage.Avatar, Stage.Floor = Hello, Who, Avatar, Floor

		Stage.PaintScene = function()
			PaintGreeting(Stage.GreetingHidden)
			Helpers.Quiet(Hello)
			Who.TextColor3 = Theme.GetPalette().Text
			PaintFloor(AccentColor(), true, Theme.GetPalette().Halo and 0.5 or 0.18)
		end

		Stage.Greet = function()
			local Hour = tonumber(os.date("%H"))

			Hello.Text = Hour < 5 and "Good night," or Hour < 12 and "Good morning," or Hour < 18 and "Good afternoon," or "Good evening,"
		end

		local LoadAvatar = function()
			if AvatarAsked or Stage.NoAvatar then
				return
			end

			AvatarAsked = true

			-- a fresh copy from Roblox: the character itself is not touched
			local Ok, Model = pcall(Players.CreateHumanoidModelFromUserId, Players, Players.LocalPlayer.UserId)

			if not Ok or not Model or not Avatar.Parent then
				return
			end

			for _, Item in Model:GetDescendants() do
				if Item:IsA("LuaSourceContainer") then
					Item:Destroy()
				end
			end

			local Root = Model:FindFirstChild("HumanoidRootPart")

			if Root then
				Root.Anchored = true
			end

			-- joints only settle the pose inside a WorldModel, and take a frame to do it
			Model.Parent = New("WorldModel", {}, Avatar)
			task.wait(0.1)

			local Middle, Size = Model:GetBoundingBox()

			AvatarMiddle = CFrame.new(Middle.Position)
			AvatarDistance = math.max(Size.Y, Size.X * 1.25) * 0.56 / math.tan(math.rad(15))
			SmoothTween(Avatar, TweenInfo.new(0.35), { ImageTransparency = 0 })
		end

		Stage.FitScale = function()
			local View = workspace.CurrentCamera.ViewportSize

			return math.min(View.X / 1280, View.Y / 720)
		end

		-- Linh: keep these in CoreGui, the tilt still works there
		local Attach = function(plane)
			if plane.Part.Parent == parent then
				return
			end

			-- a destroyed part cannot be parented
			if not pcall(function()
				plane.Part.Parent = parent
			end) then
				plane.Part = MakePart()
				plane.Part.Parent = parent
			end
		end

		local Step = function(deltaTime)
			local Camera = workspace.CurrentCamera
			local View = Camera.ViewportSize
			local Scale = Stage.FitScale()
			local Studs = 2 * math.tan(math.rad(Camera.FieldOfView) / 2) / View.Y * Scale -- per design pixel, at depth 1
			local Mouse = UserInputService:GetMouseLocation() / View - Vector2.new(0.5, 0.5)

			Mouse = Vector2.new(math.clamp(Mouse.X, -0.5, 0.5), math.clamp(Mouse.Y, -0.5, 0.5))
			Lean = Lean:Lerp(Mouse, 1 - math.exp(-deltaTime * 7))
			Rise += (1 - Rise) * (1 - math.exp(-deltaTime * 8))
			FlatScale.Scale = Scale

			local Swing = Camera.CFrame
				* CFrame.new(0, 0, -Reach)
				* CFrame.Angles(Lean.Y * 0.05 * Stage.Tilt, (Lean.X * 0.07 - (1 - Rise) * (Stage.Sway or 0.45)) * Stage.Tilt, 0) -- faces the mouse
				* CFrame.new(0, (Rise - 1) * 0.12 * Reach, Reach + Stage.Near)

			if Stage.Pose then
				Stage.Pose(deltaTime)
			end

			if Stage.Still then
				return
			end

			for _, Plane in Stage.Planes do
				Attach(Plane)
				Plane.Gui.Adornee = Plane.Part

				local Wall = Plane.Wall
				local Turn = CFrame.Angles(0, Plane.Turn or 0, 0)

				if Wall then
					local Unit = Wall.Unit
					local Width, Height = (Plane.Right - Plane.Left) * Unit, Plane.Height * Unit
					local Corner = Vector3.new((Plane.X - (Wall.Right - Wall.Left) / 2) * Unit, (Wall.Height / 2 - Plane.Top) * Unit - Height / 2, (Plane.Lift or 0) * Unit)

					Plane.Unit = Unit
					Plane.Part.Size = Vector3.new(Width, Height, 0.001)
					Plane.Part.CFrame = Wall.Part.CFrame * CFrame.new(Corner) * Turn * CFrame.new(Width / 2, 0, 0)
					continue
				end

				-- each edge sits on the ray through its spot on screen, so the tilt fits any field of view
				local Left = Vector3.new(Plane.Left * Studs * Plane.LeftDepth, 0, -Plane.LeftDepth) * Reach
				local Right = Vector3.new(Plane.Right * Studs * Plane.RightDepth, 0, -Plane.RightDepth) * Reach
				local Across = Right - Left
				-- shortcut: tall decks shrink to fit, add scrolling when a script has more cards than read well
				local Shrink = math.min(1, 570 / Plane.Height)
				local Width = Across.Magnitude * Shrink

				Plane.Unit = Width / (Plane.Right - Plane.Left)
				Plane.Part.Size = Vector3.new(Width, Plane.Height * Plane.Unit, 0.001)
				Plane.Part.CFrame = Swing
					* CFrame.fromMatrix((Left + Right) / 2 + Vector3.new(0, Plane.Y * Studs * Reach, 0), Across.Unit, Vector3.yAxis)
					* CFrame.new(-Width / 2, 0, 0)
					* Turn
					* CFrame.new(Width / 2, 0, 0)
			end

			-- the avatar turns to the mouse too, from its own spot: 0.3 of the screen left of the middle
			AvatarCamera.CFrame = AvatarMiddle * CFrame.Angles(0, math.pi - math.atan((Lean.X + 0.3) / 0.6), 0) * CFrame.Angles(-0.06 - Lean.Y * 0.15, 0, 0) * CFrame.new(0, 0, AvatarDistance)
		end

		-- Roblox's own switch for the game's ScreenGuis. It is a toggle, so read it first. Returns
		-- whether it now is as asked.
		local ShowGameUi = function(show)
			local Ok, Visible = pcall(function()
				local GuiService = game:GetService("GuiService")
				local Custom = Enum.GuiType.Custom

				if GuiService:GetGuiIsVisible(Custom) ~= show then
					GuiService:ToggleGuiIsVisibleForCaptures(Custom)
				end

				return GuiService:GetGuiIsVisible(Custom)
			end)

			return Ok and Visible == show
		end

		-- hideGameUi hides the game's ScreenGuis until Stop. own lists the menu's guis, which stay.
		Stage.Start = function(hideGameUi, own)
			local PlayerGui = Players.LocalPlayer.PlayerGui

			Stage.Open = true
			Rise = 0
			-- it would hide a menu that sits in PlayerGui too
			Stage.UiHidden = hideGameUi and parent ~= PlayerGui and not parent:IsDescendantOf(PlayerGui) and ShowGameUi(false)

			if hideGameUi and not Stage.UiHidden then
				-- shortcut: a gui the game turns off while the stage is up comes back on, track it if one does
				local Own = { [Gui] = true }

				for _, Item in own do
					Own[Item] = true
				end

				for _, Item in PlayerGui:GetChildren() do
					if Item:IsA("ScreenGui") and Item.Enabled and not Own[Item] then
						HiddenGuis[#HiddenGuis + 1] = Item
						Item.Enabled = false
					end
				end
			end

			Stage.Greet()
			Gui.Enabled = true
			RunService:BindToRenderStep(BindName, Enum.RenderPriority.Last.Value + 1, Step)
			Step(0)

			for _, Plane in Stage.Planes do
				Plane.Gui.Enabled = true
			end

			task.spawn(LoadAvatar)
		end

		Stage.Stop = function()
			if not Stage.Open then
				return
			end

			Stage.Open = false
			RunService:UnbindFromRenderStep(BindName)
			Gui.Enabled = false

			for _, Plane in Stage.Planes do
				Plane.Gui.Enabled = false
				pcall(function()
					Plane.Part.Parent = nil
				end)
			end

			if Stage.UiHidden then
				Stage.UiHidden = false
				ShowGameUi(true)
			end

			for _, Item in HiddenGuis do
				if Item.Parent then
					Item.Enabled = true
				end
			end

			table.clear(HiddenGuis)
			Theme.ReturnCursorLease(Stage)
		end

		Stage.Destroy = function()
			Stage.Stop()
			Gui:Destroy()

			for _, Plane in Stage.Planes do
				Plane.Gui:Destroy()
				Plane.Part:Destroy()
			end
		end

		return Stage
	end

	-- Home page (2026-12-24): live cards in place of rows. See HOME in the header.
	Library.CreateHome = function(self, config)
		config = config or {}

		local Object = self:CreateSection(config)
		local New = Helpers.New
		local Window = self.ParentObject
		local Frame = Object.References["SectionFrame"]
		local Gap, Pad = 8, 16
		local Cards = {}
		local Stage = Helpers.CreateStage(Window.References["ScreenGui"].Parent, Window.BlurWanted) -- the 3D side; the flat page is Host
		local Line, Quiet = Helpers.Line, Helpers.Quiet

		Object.References["Options"].Visible = false
		Object.References["Actions"].Visible = false

		-- 2px narrower than the section, which clips: the card outlines sit outside the cards
		local Host = New("Frame", {
			Name = "Home",
			BackgroundTransparency = 1,
			Size = UDim2.new(1, -2, 0, 0),
		}, Frame)

		-- Two cards to a line, matched in height. Wide cards, and a card with no partner, take the line.
		-- Returns where each card goes, and the height they need.
		local Flow = function(list, width)
			local Half = width >= 480 and (width - Gap) / 2 or width
			local Slots = {}
			local Y = 0
			local Waiting = nil

			for index, Card in list do
				local Pairs = Half < width and not Card.Spec.Wide
				local Slot = { Card = Card, X = 0, Y = Y, Width = Pairs and Half or width }

				Slot.Height = Card.Arrange(Slot.Width)
				Slots[index] = Slot

				if Pairs and Waiting then
					Slot.X, Slot.Y = Half + Gap, Waiting.Y
					Slot.Height = math.max(Slot.Height, Waiting.Height)
					Waiting.Height = Slot.Height
					Waiting = nil
				else
					if Waiting then
						Waiting.Width = width
					end

					Waiting = Pairs and Slot or nil
				end

				Y = Slot.Y + Slot.Height + Gap
			end

			if Waiting then
				Waiting.Width = width
			end

			return Slots, math.max(0, Y - Gap)
		end

		local Place = function(slots, x)
			for _, Slot in slots do
				Slot.Card.Frame.Position = UDim2.fromOffset(x + Slot.X, Slot.Y)
				Slot.Card.Frame.Size = UDim2.fromOffset(Slot.Width, Slot.Height)
				Slot.Card.Glow.Position = UDim2.fromOffset(-x - Slot.X, -Slot.Y)
			end
		end

		local Fit = function()
			local Shown, Key = {}, ""

			for index, Card in Cards do
				if Card.Frame.Visible then
					Shown[#Shown + 1] = Card
					Key ..= index .. " "
				end
			end

			if Stage.Open then
				Stage.Fit(Shown, Key)
				return
			end

			local Width = LayoutOffset(Host, Host.AbsoluteSize.X)

			if Width < 1 then
				return
			end

			local Slots, Height = Flow(Shown, Width)

			Place(Slots, 0)
			Host.Size = UDim2.new(1, -2, 0, Height)
			Frame.Size = UDim2.new(Frame.Size.X.Scale, Frame.Size.X.Offset, 0, Height + 6)
		end

		local ActiveToggles = function()
			local List = {}

			for _, Tab in Window.Tabs do
				for _, Section in Tab.Sections do
					for _, Option in Section.SectionOptions do
						for _, Label in Option.Labels do
							for _, Action in Label.Actions do
								-- of the rows, only a toggle has SetState
								if rawget(Action, "SetState") and Action.config.State == true and not rawget(Action, "__Destroyed") then
									List[#List + 1] = Action
								end
							end
						end
					end
				end
			end

			return List
		end

		local MakeCard = function(spec)
			local Card = { Spec = spec, Data = {}, Stats = {}, Chips = {}, Toggles = {} }
			local ValueHeight = spec.Wide and 40 or 30

			Card.Frame = New("Frame", {
				Name = "HomeCard",
				BorderSizePixel = 0,
				Visible = false,
			}, Host)

			local PaintPanel, Glow = Stage.MakePanel(Card.Frame, 16)

			-- the cards share one glow, as if the window was cut into them
			Glow.Size = UDim2.fromOffset(820, 500)
			Card.Glow = Glow

			local Body = New("Frame", {
				Name = "Body",
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(Pad, 12),
				Size = UDim2.new(1, -Pad * 2, 1, -24),
			}, Card.Frame)

			local Title = Line(Body, "Title", Rows.ActionRowDescriptionFont, 15, 20)
			local Value = Line(Body, "Value", Rows.ActionRowTitleFont, spec.Wide and 36 or 25, ValueHeight)
			local Sub = Line(Body, "Sub", Rows.ActionRowDescriptionFont, 15, 20)

			local Bar = New("Frame", {
				Name = "Bar",
				BackgroundColor3 = Theme.Ink(Color3.new(1, 1, 1)),
				BackgroundTransparency = 0.9,
				BorderSizePixel = 0,
				Size = UDim2.new(1, 0, 0, 4),
			}, Body)
			Helpers.Corner(Bar, UDim.new(1, 0))

			local Fill = New("Frame", { Name = "Fill", BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0 }, Bar)
			Helpers.Corner(Fill, UDim.new(1, 0))

			-- the slider and button gradient
			local Gradients = { New("UIGradient", {}, Fill) }

			local ChipHost = New("Frame", {
				Name = "Chips",
				BackgroundTransparency = 1,
				Size = UDim2.new(1, 0, 0, 0),
			}, Body)

			local ChipLayout = New("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				Padding = UDim.new(0, 6),
				SortOrder = Enum.SortOrder.LayoutOrder,
				Wraps = true,
			}, ChipHost)

			local ButtonCount = #(spec.Buttons or {})

			for index, button in spec.Buttons or {} do
				local Button, Gradient = Helpers.GradientButton(Body, button.Text)

				Button.AnchorPoint = Vector2.new(0, 1)
				Button.Position = UDim2.new((index - 1) / ButtonCount, index > 1 and 3 or 0, 1, 0)
				Button.Size = UDim2.new(1 / ButtonCount, ButtonCount > 1 and -3 or 0, 0, 32)
				Gradients[#Gradients + 1] = Gradient
				Button.MouseButton1Click:Connect(button.Callback)
			end

			local MakeStat = function()
				local Stat = { Frame = New("Frame", { Name = "Stat", BackgroundTransparency = 1 }, Body) }

				Stat.Name = Line(Stat.Frame, "Name", Rows.ActionRowDescriptionFont, 14, 18)
				Stat.Value = Line(Stat.Frame, "Value", Rows.ActionRowTitleFont, 17, 20)
				Stat.Value.Position = UDim2.fromOffset(0, 18)

				return Stat
			end

			local MakeChip = function(toggle, order)
				local Chip = New("TextButton", {
					Name = "Chip",
					AutoButtonColor = false,
					AutomaticSize = Enum.AutomaticSize.X,
					BackgroundTransparency = 0.8,
					BorderSizePixel = 0,
					FontFace = Rows.ActionRowTitleFont,
					LayoutOrder = order,
					RichText = true, -- toggle titles accept it
					Size = UDim2.fromOffset(0, 28),
					Text = (toggle.config.Text or "Toggle") .. "  ×",
					TextSize = 15,
				}, ChipHost)
				Helpers.Corner(Chip, UDim.new(1, 0))
				Helpers.Stroke(Chip, 0.5)
				New("UIPadding", { PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12) }, Chip)

				Chip.MouseButton1Click:Connect(function()
					if toggle.config.Locked then
						return
					end

					toggle:SetState(false)
					Object.Refresh()
				end)

				return Chip
			end

			-- places what the card has to show, top to bottom, and returns the height it needs
			Card.Arrange = function(width)
				local Data = Card.Data
				local Y = 24

				local Next = function(item, shown, height)
					item.Visible = shown

					if shown then
						item.Position = UDim2.fromOffset(0, Y)
						Y += height
					end
				end

				Next(Value, Data.Value ~= nil, ValueHeight)
				Next(Sub, Data.Sub ~= nil, 20)

				if Data.Progress then
					Y += 8
				end

				Next(Bar, Data.Progress ~= nil, 4)

				local Columns = math.clamp(math.floor(width / 120), 2, 4)
				local StatCount = Data.Stats and #Data.Stats or 0

				if StatCount > 0 then
					Y += 10
				end

				for index, Stat in Card.Stats do
					local Slot = index - 1

					Stat.Frame.Visible = index <= StatCount
					Stat.Frame.Position = UDim2.new(Slot % Columns / Columns, 0, 0, Y + Slot // Columns * 44)
					Stat.Frame.Size = UDim2.new(1 / Columns, -8, 0, 38)
				end

				if StatCount > 0 then
					Y += math.ceil(StatCount / Columns) * 44 - 6
				end

				if #Card.Chips > 0 then
					Y += 4
				end

				Next(ChipHost, #Card.Chips > 0, LayoutOffset(ChipHost, ChipLayout.AbsoluteContentSize.Y))

				if ButtonCount > 0 then
					Y += 12 + 32
				end

				return math.ceil(Y) + 24
			end

			Card.Paint = function()
				local Palette = Theme.GetPalette()

				PaintPanel()
				Quiet(Title)
				Value.TextColor3 = spec.Wide and AccentColor() or Palette.Text
				Quiet(Sub)

				for _, Gradient in Gradients do
					Gradient.Color = AccentGradient()
				end

				for _, Stat in Card.Stats do
					Quiet(Stat.Name)
					Stat.Value.TextColor3 = Palette.Text
				end

				for _, Chip in Card.Chips do
					Chip.BackgroundColor3 = AccentColor()
					Chip.UIStroke.Color = AccentColor()
					Chip.TextColor3 = Palette.Text
				end
			end

			Card.Show = function(data)
				local Added = false

				Card.Data = data
				Title.Text = data.Title or spec.Title or ""
				Value.Text = tostring(data.Value or "")
				Sub.Text = tostring(data.Sub or "")
				Fill.Size = UDim2.fromScale(math.clamp(data.Progress or 0, 0, 1), 1)

				for index, stat in data.Stats or {} do
					if not Card.Stats[index] then
						Card.Stats[index] = MakeStat()
						Added = true
					end

					Card.Stats[index].Name.Text = tostring(stat[1])
					Card.Stats[index].Value.Text = tostring(stat[2])
				end

				if Added then
					Card.Paint()
				end
			end

			Card.ShowToggles = function()
				local Active = ActiveToggles()
				local Same = #Active == #Card.Toggles

				for index, toggle in Active do
					Same = Same and Card.Toggles[index] == toggle
				end

				if not Same then
					for _, Chip in Card.Chips do
						Chip:Destroy()
					end

					table.clear(Card.Chips)
					Card.Toggles = Active

					for index, toggle in Active do
						Card.Chips[index] = MakeChip(toggle, index)
					end

					Card.Paint()
				end

				return { Sub = #Active == 0 and "Nothing is on." or nil }
			end

			Object.Signals[#Object.Signals + 1] = ChipLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(Fit)
			Card.Paint()

			return Card
		end

		Object.Refresh = function()
			for _, Card in Cards do
				local Ok, Data = pcall(Card.Spec.Toggles and Card.ShowToggles or Card.Spec.Read)

				-- on the card, not in the console, which the game can read
				if not Ok then
					Data = { Sub = "Could not read this: " .. tostring(Data) }
				end

				Card.Frame.Visible = type(Data) == "table"

				if type(Data) == "table" then
					Card.Show(Data)
				end
			end

			Fit()
			Stage.Refresh()
		end

		for index, spec in config.Cards or {} do
			Cards[index] = MakeCard(spec)
		end

		-- The 3D side. Positions are design pixels on a 1280 x 720 screen, measured from its middle.
		do
			local MainWidth, SideWidth, ColumnGap = 500, 270, 14
			local DeckWidth = MainWidth + ColumnGap + SideWidth
			local DockButtons, DockHas = {}, {}
			local SplitKey, SplitAt = nil, 0

			local Deck = Stage.MakePlane({ Left = 604 - DeckWidth, Right = 604, LeftDepth = 1, RightDepth = 0.85, Y = 34, Height = 100 })
			local Dock = New("Frame", {
				Name = "Dock",
				AnchorPoint = Vector2.new(0.5, 1),
				AutomaticSize = Enum.AutomaticSize.X,
				BorderSizePixel = 0,
				Position = UDim2.new(0.5, 0, 1, -18),
				Size = UDim2.fromOffset(0, 50),
			}, Stage.Flat)

			local PaintDock = Stage.MakePanel(Dock, 15)
			-- the row sits in its own frame, so the dock's glow is not laid out as one of the tabs
			local DockRow = New("Frame", {
				Name = "Row",
				AutomaticSize = Enum.AutomaticSize.X,
				BackgroundTransparency = 1,
				Size = UDim2.fromOffset(0, 50),
			}, Dock)
			New("UIPadding", { PaddingLeft = UDim.new(0, 7), PaddingRight = UDim.new(0, 7) }, DockRow)

			local DockList = {
				FillDirection = Enum.FillDirection.Horizontal,
				Padding = UDim.new(0, 4),
				SortOrder = Enum.SortOrder.LayoutOrder,
				VerticalAlignment = Enum.VerticalAlignment.Center,
			}
			New("UIListLayout", DockList, DockRow)

			-- a script with many tabs scrolls them sideways
			local DockTabs = New("ScrollingFrame", {
				Name = "Tabs",
				AutomaticCanvasSize = Enum.AutomaticSize.X,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				CanvasSize = UDim2.new(),
				ElasticBehavior = Enum.ElasticBehavior.Never,
				LayoutOrder = 1,
				ScrollBarImageTransparency = 1, -- a 0 px bar still draws a line
				ScrollBarThickness = 0,
				ScrollingDirection = Enum.ScrollingDirection.X,
				Size = UDim2.fromOffset(0, 50),
			}, DockRow)
			New("UIPadding", { PaddingLeft = UDim.new(0, 1), PaddingRight = UDim.new(0, 1) }, DockTabs) -- the outlines
			local DockLayout = New("UIListLayout", DockList, DockTabs)

			Object.Signals[#Object.Signals + 1] = DockLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
				DockTabs.Size = UDim2.fromOffset(math.min(LayoutOffset(DockTabs, DockLayout.AbsoluteContentSize.X) + 2, 1000), 50)
			end)

			local Brand = New("Frame", {
				Name = "Brand",
				AutomaticSize = Enum.AutomaticSize.X,
				BackgroundTransparency = 1,
				Size = UDim2.fromOffset(0, 50),
			}, DockRow)
			New("UIPadding", { PaddingLeft = UDim.new(0, 3), PaddingRight = UDim.new(0, 12) }, Brand)

			local Mark = New("Frame", {
				Name = "Mark",
				AnchorPoint = Vector2.new(0, 0.5),
				BackgroundColor3 = Color3.new(1, 1, 1),
				BorderSizePixel = 0,
				Position = UDim2.fromScale(0, 0.5),
				Size = UDim2.fromOffset(32, 32),
			}, Brand)
			Helpers.Corner(Mark)

			local MarkGradient = New("UIGradient", { Rotation = 45 }, Mark)

			Helpers.PaintOnAccent(New("ImageLabel", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				Image = MenuIcons.Brand,
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromOffset(18, 18),
			}, Mark), "ImageColor3")

			local BrandName = New("TextLabel", {
				AutomaticSize = Enum.AutomaticSize.X,
				BackgroundTransparency = 1,
				FontFace = TitleFace,
				Position = UDim2.fromOffset(42, 0),
				RichText = true,
				Size = UDim2.new(0, 0, 1, 0),
				Text = Window.config.BrandText or "NATIVE",
				TextSize = 18,
			}, Brand)

			local MakeDockButton = function(parent, order, icon, text, callback)
				local Entry = {}

				Entry.Button = New("TextButton", {
					Name = "DockButton",
					AutoButtonColor = false,
					AutomaticSize = Enum.AutomaticSize.X,
					BackgroundColor3 = Theme.Ink(Color3.new(1, 1, 1)),
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					LayoutOrder = order,
					Size = UDim2.fromOffset(0, 36),
					Text = "",
				}, parent)
				Helpers.Corner(Entry.Button)
				Entry.Stroke = Helpers.Stroke(Entry.Button, 1)
				New("UIPadding", { PaddingLeft = UDim.new(0, 11), PaddingRight = UDim.new(0, 11) }, Entry.Button)

				if icon then
					Entry.Icon = New("ImageLabel", {
						AnchorPoint = Vector2.new(0, 0.5),
						BackgroundTransparency = 1,
						Image = icon,
						Position = UDim2.fromScale(0, 0.5),
						Size = UDim2.fromOffset(18, 18),
					}, Entry.Button)
				end

				Entry.Label = New("TextLabel", {
					AutomaticSize = Enum.AutomaticSize.X,
					BackgroundTransparency = 1,
					FontFace = Rows.ActionRowTitleFont,
					Position = UDim2.fromOffset(icon and 25 or 0, 0),
					RichText = true, -- tab names accept it
					Size = UDim2.new(0, 0, 1, 0),
					Text = text,
					TextSize = 16,
				}, Entry.Button)

				Entry.Button.MouseEnter:Connect(function()
					SmoothTween(Entry.Button, EaseFast, { BackgroundTransparency = Entry.Chosen and 0.74 or 0.92 })
				end)

				Entry.Button.MouseLeave:Connect(function()
					SmoothTween(Entry.Button, EaseFast, { BackgroundTransparency = Entry.Chosen and 0.8 or 1 })
				end)

				Entry.Button.MouseButton1Click:Connect(callback)
				DockButtons[#DockButtons + 1] = Entry

				return Entry
			end

			MakeDockButton(DockRow, 2, MenuIcons.Settings, "Settings", function()
				local Callback = Window.config.OnSettingsClick or Window.config.SettingsCallback

				Window.SettingsPanel.Toggle()

				if Callback then
					task.spawn(Callback)
				end
			end)

			MakeDockButton(DockRow, 3, nil, "–", function()
				Window:Minimize()
			end)

			if Window.config.HoverCursor ~= true then
				Theme.GuardCursor(Stage.Gui)
				Theme.GuardCursor(Deck.Gui)
			end

			Stage.Paint = function()
				local Palette = Theme.GetPalette()

				for _, Card in Cards do
					Card.Paint()
				end

				Stage.PaintScene()
				PaintDock()
				BrandName.TextColor3 = Palette.Text
				MarkGradient.Color = AccentGradient()

				-- the sidebar's tab colors
				for _, Entry in DockButtons do
					Entry.Button.BackgroundColor3 = Entry.Chosen and AccentColor() or Theme.Ink(Color3.new(1, 1, 1))
					Entry.Button.BackgroundTransparency = Entry.Chosen and 0.8 or 1
					Entry.Stroke.Color = AccentColor()
					Entry.Stroke.Transparency = Entry.Chosen and 0.5 or 1
					Entry.Label.TextColor3 = Entry.Chosen and Theme.Ink(Color3.new(1, 1, 1)) or Theme.Ink(Color3.fromRGB(255, 240, 240))
					Entry.Label.TextTransparency = Entry.Chosen and 0 or 0.38

					if Entry.Icon then
						Entry.Icon.ImageColor3 = Entry.Chosen and AccentColor():Lerp(Theme.Ink(Color3.new(1, 1, 1)), 0.4) or Theme.Ink(Color3.fromRGB(255, 240, 240))
						Entry.Icon.ImageTransparency = Entry.Chosen and 0 or 0.38
					end
				end
			end

			-- Main column and side column. Where to split is picked once per set of cards: chips wrap
			-- differently in each column, so picking on every read could bounce a card between them.
			Stage.Fit = function(list, key)
				local Split = function(at)
					local Main, Side = {}, {}

					for index, Card in list do
						table.insert(index <= at and Main or Side, Card)
					end

					local MainSlots, MainHeight = Flow(Main, MainWidth)
					local SideSlots, SideHeight = Flow(Side, SideWidth)

					return math.max(MainHeight, SideHeight), MainSlots, SideSlots
				end

				if key ~= SplitKey then
					local Best = math.huge

					SplitKey = key

					for at = 1, #list do
						local Height = Split(at)

						if Height < Best then
							Best, SplitAt = Height, at
						end
					end
				end

				local Height, MainSlots, SideSlots = Split(SplitAt)

				Place(MainSlots, 0)
				Place(SideSlots, MainWidth + ColumnGap)
				Height = math.max(Height, 1)

				if Height ~= Deck.Height then
					Deck.Resize(Height)
				end
			end

			Stage.Refresh = function()
				if not Stage.Open then
					return
				end

				local Added = false

				Stage.Greet()

				-- tabs the script made after Home opened
				for index, Tab in Window.Tabs do
					if not DockHas[Tab] then
						local Entry = MakeDockButton(DockTabs, Tab.IsMusic and 1000 or index, Tab.config.Asset or ResolveAsset("rbxassetid://102270248923721"), Tab.config.Text or "Tab", function()
							if Tab ~= self then
								Window:SearchNavigateTo({ Tab = Tab })
							end
						end)

						Entry.Chosen = Tab == self
						DockHas[Tab] = true
						Added = true
					end
				end

				if Added then
					Stage.Paint()
				end
			end

			-- Home is the chosen tab and the screen has room for the panels
			Stage.Wanted = function()
				return self.config.IsSelected == true and config.Flat ~= true and Stage.FitScale() >= 0.6
			end

			Stage.Show = function()
				if Stage.Open then
					return
				end

				Stage.Open = true

				if Window.References["CanvasGroup"].Visible then
					Window.DropWindow()
				end

				for _, Card in Cards do
					Card.Frame.Parent = Deck.Root
				end

				if Window.config.ForceCursor ~= false then
					Theme.TakeCursorLease(Stage)
				end

				Object.Refresh()
				Stage.Paint()
				Dock.Position = UDim2.new(0.5, 0, 1, 60)
				SmoothTween(Dock, EaseSmooth, { Position = UDim2.new(0.5, 0, 1, -18) })
				Stage.Start(config.HideGameUi == true, { Window.References["ScreenGui"], Window.WatermarkGui, Window.ColorPickerOverlayGui })
			end

			Stage.Hide = function()
				if not Stage.Open then
					return
				end

				Stage.Stop()

				for _, Card in Cards do
					Card.Frame.Parent = Host
				end

				Stage.Paint()
			end

			-- swaps the window and the panels when the chosen tab or the screen size changes
			Object.Sync = function()
				if Stage.Open and not Stage.Wanted() then
					Stage.Hide()
					Window.PlayWindowOpen()
				elseif not Stage.Open and Stage.Wanted() and Window.References["CanvasGroup"].Visible and not Window.WindowClosing then
					Stage.Show()
				end
			end

			Object.CleanUp = function()
				Stage.Hide()
				Window.HomeStage = nil
				Stage.Destroy()
			end

			Object.Signals[#Object.Signals + 1] = Window.References["ScreenGui"]:GetPropertyChangedSignal("AbsoluteSize"):Connect(Object.Sync)
			Object.Stage = Stage
			Object.IsHome = true
			Window.HomeStage = Stage
		end

		ThemeListenFor(Object, Stage.Paint)

		Object.Signals[#Object.Signals + 1] = Host:GetPropertyChangedSignal("AbsoluteSize"):Connect(Fit)
		Object.Signals[#Object.Signals + 1] = Frame:GetPropertyChangedSignal("Visible"):Connect(function()
			if Frame.Visible then
				Object.Refresh()
			end
		end)

		Frame.Visible = self.config.IsSelected == true

		Object.Threads[#Object.Threads + 1] = task.spawn(function()
			while Frame.Parent do
				if Stage.Open or (Frame.Visible and Window.References["CanvasGroup"].Visible) then
					Object.Refresh()
				end

				task.wait(0.5)
			end
		end)

		Object.Sync()

		return Object
	end

	-- Music (2026-12-25): the tab only. The player is Utility/Lyrics.luau. See MUSIC in the header.
	Library.CreateMusic = function(self)
		if self.MusicTab then
			return self.MusicTab
		end

		local Tab = self:CreateTab({
			Text = "Music",
			Asset = ResolveAsset("rbxassetid://music"),
			IsSelected = false,
		})
		local Object = Tab:CreateSection()
		local Frame = Object.References["SectionFrame"]
		local Canvas = self.References["CanvasGroup"]
		local Stop = nil
		local Asked = false

		-- the script's own tabs come later, and go above it
		Tab.IsMusic = true
		self.MusicTab = Tab
		Tab.References["Tab"].LayoutOrder = 1000
		self.References["UIListLayout"].SortOrder = Enum.SortOrder.LayoutOrder
		Object.References["Options"].Visible = false
		Object.References["Actions"].Visible = false

		-- 2px narrower than the section, which clips: the card outlines sit outside the cards
		local Host = Helpers.New("Frame", {
			Name = "Music",
			BackgroundTransparency = 1,
			Size = UDim2.new(1, -2, 0, 60),
		}, Frame)
		local Status = Helpers.Line(Host, "Status", Rows.ActionRowDescriptionFont, 16, 60)

		Status.TextWrapped = true
		Status.TextTruncate = Enum.TextTruncate.None
		Helpers.Quiet(Status)

		local SetHeight = function(height)
			Host.Size = UDim2.new(1, -2, 0, height)
			Frame.Size = UDim2.new(Frame.Size.X.Scale, Frame.Size.X.Offset, 0, height + 6)
		end

		local Open = function()
			for _, need in {
				{ "getcustomasset", getcustomasset },
				{ "listfiles", listfiles },
				{ "readfile", readfile },
				{ "writefile", writefile },
				{ "isfile", isfile },
				{ "isfolder", isfolder },
				{ "makefolder", makefolder },
			} do
				if type(need[2]) ~= "function" then
					Status.Text = "Music needs an executor with " .. need[1] .. "."
					return
				end
			end

			Status.Text = "Loading the player."

			local Ok, Result = pcall(function()
				local Source = game:HttpGet("https://raw.githubusercontent.com/Hosvile/NativeInterface/main/Utility/Lyrics.luau")

				return assert(loadstring(Source, "NativeMusic"))()
			end)

			if rawget(Object, "__Destroyed") or not Frame.Parent then
				return
			end

			if Ok then
				Ok, Result = pcall(Result.Start, {
					New = Helpers.New,
					Corner = Helpers.Corner,
					Stroke = Helpers.Stroke,
					Line = Helpers.Line,
					Quiet = Helpers.Quiet,
					SmoothTween = SmoothTween,
					EaseFast = EaseFast,
					EaseSmooth = EaseSmooth,
					AccentColor = AccentColor,
					AccentGradient = AccentGradient,
					LayoutScale = LayoutScale,
					LayoutOffset = LayoutOffset,
					TitleFont = Rows.ActionRowTitleFont,
					TextFont = Rows.ActionRowDescriptionFont,
					Theme = Theme,
					Save = Save,
					Note = ResolveAsset("rbxassetid://music"),
					Icons = ResolveAsset("rbxassetid://musicicons"),
					MusicServer = self.MusicServer,
					MusicToken = self.MusicToken,
					Host = Host,
					SetHeight = SetHeight,
					IsOpen = function()
						return Canvas.Visible and not self.WindowClosing
					end,
					IsShown = function()
						return Canvas.Visible and Frame.Visible
					end,
					Listen = function(callback)
						return { Disconnect = Theme.Listen(callback) }
					end,
					OnOpenChanged = function(callback)
						return Library.OnWindowVisibilityChanged:Connect(callback)
					end,
				})
			end

			if Ok then
				Stop = Result
				Status:Destroy()
			else
				Asked = false -- opening the tab again tries again
				Status.Text = "The player could not load. Open this tab again to retry. " .. tostring(Result)
			end
		end

		-- the page is drawn by hand, like Home: shown without sub-tabs, and told when its tab is picked
		Object.IsHome = true
		Object.Sync = function()
			if Tab.config.IsSelected and not Asked then
				Asked = true
				task.spawn(Open)
			end
		end
		Object.CleanUp = function()
			if Stop then
				Stop()
				Stop = nil
			end
		end

		SetHeight(60)

		return Tab
	end

	-- Key screen (2026-12-24): Home's 3D stage with a key field. See KEY SYSTEM in the header.
	Library.CreateKeySystem = function(_, config)
		config = config or {}

		-- a second run replaces the first one's screen, whichever copy of the library made it
		if type(Runtime.SharedEnv.__NativeKeySystemClose) == "function" then
			pcall(Runtime.SharedEnv.__NativeKeySystemClose)
		end

		local New, Line, Quiet = Helpers.New, Helpers.Line, Helpers.Quiet
		local Buttons = config.Buttons or {}
		local FormWidth, Pad = 326, 24
		local MainWidth, Height = FormWidth + Pad * 2, 282
		local TagWidth, LinkHeight = 214, 48
		local TagHeight = 58 + #Buttons * (LinkHeight + 8) + (config.Buy and 30 or 0)
		local White = Color3.new(1, 1, 1)
		local Object = { config = config, Closed = false }
		local Stage = Helpers.CreateStage(config.Parent or Players.LocalPlayer:WaitForChild("PlayerGui"), function()
			return false
		end)
		local Busy = false
		local StatusKind = nil
		local StatusCount = 0
		local Links, KeyboardSignals = {}, {}
		local StopTheme
		local Nate

		local IsFlat = Save:Get("KeyFlat") == true
		local Fit

		Stage.Tilt = IsFlat and 0 or 1

		-- Linh: pls no blur here, it puts parts in workspace
		Stage.Clear = 0.15
		Stage.NoAvatar = true
		Stage.Avatar:Destroy()
		Stage.Floor:Destroy()
		Stage.GreetingHidden = true
		Stage.Greeting.Root.Visible = false

		local Calm = game:GetService("GuiService").ReducedMotionEnabled
		local HoldTime, FadeTime = 0.9, 0.22
		local ShookAt = -1
		local DeckLeft = -(MainWidth + (#Buttons > 0 and TagWidth + 4 or 0)) / 2
		local DeckPlane = Stage.MakePlane({ Left = DeckLeft, Right = DeckLeft + MainWidth, LeftDepth = 0.97, RightDepth = 0.97, Y = 0, Height = Height, Turn = 0.09 })
		local TagPlane = #Buttons > 0 and Stage.MakePlane({ Wall = DeckPlane, X = MainWidth + 4, Top = (Height - TagHeight) / 2, Left = 0, Right = TagWidth, Height = TagHeight, Lift = 20, Turn = -0.2 })

		Stage.Sway = Calm and 0 or 0.1

		local Holder = New("Frame", {
			Name = "FlatKey",
			AnchorPoint = Vector2.new(0.5, 0),
			BackgroundTransparency = 1,
		}, Stage.Gui)
		local HolderScale = New("UIScale", { Name = "HolderScale" }, Holder)
		local Deck = New("Frame", { Name = "Deck", BackgroundTransparency = 1, Size = UDim2.fromOffset(MainWidth, Height) }, Holder)

		local OnHover = function(button, set)
			button.MouseEnter:Connect(function()
				set(true)
			end)

			button.MouseLeave:Connect(function()
				set(false)
			end)
		end

		local SpotOn = function(plane, point)
			local Ray = workspace.CurrentCamera:ViewportPointToRay(point.X, point.Y)
			local Face, Size = plane.Part.CFrame, plane.Part.Size
			local From, Way = Face:PointToObjectSpace(Ray.Origin), Face:VectorToObjectSpace(Ray.Direction)
			local Hit = From - Way * (From.Z / Way.Z)

			return Vector2.new((Hit.X / Size.X + 0.5) * MainWidth, (0.5 - Hit.Y / Size.Y) * Height)
		end

		Stage.Pose = function(deltaTime)
			local Since = os.clock() - ShookAt
			local Shake = Calm and 0 or math.sin(Since * 42) * math.exp(-Since * 11) * 9

			Deck.Position = UDim2.fromOffset(Stage.Still and Shake or 0, 0)
			if not Stage.Still then
				local Goal = IsFlat and 0 or 1

				Stage.Tilt += (Goal - Stage.Tilt) * (Calm and 1 or 1 - math.exp(-deltaTime * 9))

				if math.abs(Goal - Stage.Tilt) < 0.004 then
					Stage.Tilt = Goal
				end

				-- Linh: keep the 2, or it hops sideways when it turns 2D
				local Left = DeckLeft + Shake - (TagPlane and 2 * (1 - Stage.Tilt) or 0)

				DeckPlane.Left, DeckPlane.Right, DeckPlane.Turn = Left, Left + MainWidth, 0.09 * Stage.Tilt

				if TagPlane then
					TagPlane.X, TagPlane.Lift, TagPlane.Turn = MainWidth + 8 - 4 * Stage.Tilt, 20 * Stage.Tilt, -0.2 * Stage.Tilt
				end

				if Stage.Tilt == 0 then
					Fit()
				end
			end

			if Nate then
				Nate.Step(deltaTime)
			end
		end

		local Card = New("Frame", {
			Name = "KeyWall",
			BorderSizePixel = 0,
			Size = UDim2.fromScale(1, 1),
		}, Deck)
		local PaintCard, Glow = Stage.MakePanel(Card, 16)

		Glow.Size = UDim2.fromOffset(470, 340)

		local Main = New("Frame", {
			Name = "Body",
			AnchorPoint = Vector2.new(1, 0),
			BackgroundTransparency = 1,
			Position = UDim2.new(1, -Pad, 0, 0),
			Size = UDim2.new(0, FormWidth, 1, 0),
		}, Card)

		local Tag = #Buttons > 0 and New("Frame", { Name = "Tag", BorderSizePixel = 0 }, Holder)
		local PaintTag

		if Tag then
			local TagGlow

			PaintTag, TagGlow = Stage.MakePanel(Tag, 16)
			TagGlow.Size = UDim2.new() -- the big panel has the one glow
		end

		local Mark = New("Frame", {
			Name = "Mark",
			BackgroundColor3 = White,
			BorderSizePixel = 0,
			Position = UDim2.fromOffset(0, 18),
			Size = UDim2.fromOffset(30, 30),
		}, Main)
		Helpers.Corner(Mark)

		local MarkGradient = New("UIGradient", { Rotation = 45 }, Mark)

		Helpers.PaintOnAccent(New("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			Image = MenuIcons.Brand,
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(17, 17),
		}, Mark), "ImageColor3")

		local MarkScale = New("UIScale", {}, Mark)
		local Switch = New("TextButton", {
			Name = "Switch",
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.new(1, 14, 1, 14),
			Text = "",
		}, Mark)

		OnHover(Switch, function(on)
			SmoothTween(MarkScale, EaseFast, { Scale = on and not Calm and 1.1 or 1 })
		end)

		Switch.MouseButton1Click:Connect(function()
			if Stage.MustBeFlat then
				return
			end

			IsFlat = not IsFlat
			Save:Set("KeyFlat", IsFlat)
			Fit()
		end)

		local Brand = Line(Main, "Brand", TitleFace, 18, 30)
		Brand.Position = UDim2.fromOffset(40, config.Site and 10 or 18)
		Brand.Size = UDim2.new(1, -40, 0, 30)
		Brand.RichText = true
		Brand.Text = config.BrandText or "NATIVE"

		local Site = config.Site and New("TextButton", {
			Name = "Site",
			AutoButtonColor = false,
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundTransparency = 1,
			FontFace = Rows.ActionRowDescriptionFont,
			Position = UDim2.fromOffset(40, 34),
			Size = UDim2.fromOffset(0, 18),
			Text = config.Site.Text,
			TextSize = 15,
		}, Main)

		if Site then
			Site.MouseButton1Click:Connect(config.Site.Callback)
			OnHover(Site, function(on)
				Quiet(Site)

				if on then
					Site.TextColor3 = Theme.GetPalette().Text
					Site.TextTransparency = 0
				end
			end)
		end

		local GoldOf = function(isHovered)
			if Theme.Ink(White) ~= White then
				return isHovered and Color3.fromRGB(110, 68, 0) or Color3.fromRGB(143, 92, 0)
			end

			return isHovered and Color3.fromRGB(255, 226, 158) or Color3.fromRGB(255, 205, 96)
		end

		-- text in the gold of the mascot's key, with a little of its light behind it
		local Buy = config.Buy and New("TextButton", {
			Name = "Buy",
			AnchorPoint = Tag and Vector2.new(0.5, 1) or Vector2.new(1, 0),
			AutoButtonColor = false,
			BackgroundTransparency = 1,
			FontFace = TitleFace,
			Position = Tag and UDim2.new(0.5, 0, 1, -7) or UDim2.new(1, -34, 0, 18),
			Size = UDim2.fromOffset(90, 32), -- not automatic: that would make room for the light too
			Text = config.Buy.Text,
			TextSize = Tag and 17 or 18,
		}, Tag or Main)

		if Buy then
			local _, Light = Helpers.CreateRadialGlow(Buy, UDim2.fromScale(0.5, 0.5), 0, 0, Color3.fromRGB(255, 190, 70), 0.24, nil, -1)

			Light.Size = UDim2.new(1, 56, 1, 30)

			Buy.MouseButton1Click:Connect(config.Buy.Callback)
			OnHover(Buy, function(on)
				SmoothTween(Buy, EaseFast, { TextColor3 = GoldOf(on) })
				SmoothTween(Light, EaseFast, { ImageTransparency = on and 0.55 or 0.76 })
			end)
		end

		local Close = New("TextButton", {
			Name = "Close",
			AnchorPoint = Vector2.new(1, 0),
			AutoButtonColor = false,
			BackgroundColor3 = Theme.Ink(White),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			FontFace = Rows.ActionRowTitleFont,
			Position = UDim2.new(1, -11, 0, 13),
			Size = UDim2.fromOffset(40, 40),
			Text = "×",
			TextSize = 26,
		}, Card)
		Helpers.Corner(Close)

		local Hello = New("Frame", {
			Name = "Hello",
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(0, 101),
			Size = UDim2.new(1, 0, 0, 22),
		}, Main)
		New("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder, VerticalAlignment = Enum.VerticalAlignment.Center }, Hello)

		local Face = New("ImageLabel", {
			Name = "Face",
			BackgroundColor3 = Theme.Ink(White),
			BackgroundTransparency = 0.88,
			BorderSizePixel = 0,
			Image = "rbxthumb://type=AvatarHeadShot&id=" .. Players.LocalPlayer.UserId .. "&w=48&h=48",
			Size = UDim2.fromOffset(22, 22),
		}, Hello)
		Helpers.Corner(Face, UDim.new(1, 0))

		for index, Label in { Stage.Hello, Stage.Who } do
			Label.AutomaticSize = Enum.AutomaticSize.X
			Label.LayoutOrder = index
			Label.Size = UDim2.fromOffset(0, 22)
			Label.TextSize = 16
			Label.TextTruncate = Enum.TextTruncate.None
			Label.Parent = Hello
		end

		local Title = Line(Main, "Title", TitleFace, 28, 34)
		Title.Position = UDim2.fromOffset(0, 64)
		Title.Text = config.Title or "Enter your key"

		local Description = Line(Main, "Description", Rows.ActionRowDescriptionFont, 16, 20)
		Description.Position = UDim2.fromOffset(0, 102)
		Description.Text = config.Description or ""

		local Subtitle = Description.Text ~= "" and Description or Hello

		Hello.Visible = Subtitle == Hello

		-- the loader looks for the field's card by this name
		local KeyCard = New("Frame", { Name = "KeyCard", BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 139), Size = UDim2.new(1, 0, 0, 50) }, Main)

		-- the look of CreateInput
		local Field = New("Frame", { Name = "Field", BackgroundColor3 = Theme.Ink(White), BackgroundTransparency = 0.9, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1) }, KeyCard)
		local FieldStroke = Helpers.Stroke(Field, 0.84)
		Helpers.Corner(Field, UDim.new(0, 8))

		local Box = New("TextBox", {
			Name = "Key",
			BackgroundTransparency = 1,
			ClearTextOnFocus = false,
			ClipsDescendants = true,
			FontFace = Rows.ActionRowDescriptionFont,
			PlaceholderText = config.PlaceholderText or "Paste your key",
			Position = UDim2.fromOffset(14, 0),
			Size = UDim2.new(1, -28, 1, 0),
			Text = type(config.Key) == "string" and config.Key or "",
			TextSize = 18,
			TextXAlignment = Enum.TextXAlignment.Left,
		}, Field)

		local Status = Line(Main, "Status", Rows.ActionRowDescriptionFont, 16, 20)
		Status.Position = Description.Position

		local Launch, LaunchGradient, LaunchLabel = Helpers.GradientButton(Main, config.ButtonText or "Launch")
		Launch.Position = UDim2.fromOffset(0, 203)
		Launch.Size = UDim2.new(1, 0, 0, 50)
		Launch.UICorner.CornerRadius = UDim.new(0, 8)

		-- a script that hides the field (a notice, not a gate) hides what goes with it
		Field:GetPropertyChangedSignal("Visible"):Connect(function()
			for _, Item in { Launch, Status, Buy } do
				Item.Visible = Field.Visible
			end

			Subtitle.Visible = Status.Text == "" or not Field.Visible
		end)

		local TagTitle

		if Tag then
			TagTitle = Line(Tag, "Title", Rows.ActionRowTitleFont, 17, 24)
			TagTitle.Position = UDim2.fromOffset(16, 13)
			TagTitle.Size = UDim2.new(1, -32, 0, 24)
			TagTitle.Text = config.ButtonsTitle or "Get a key"
		end

		for index, spec in Buttons do
			local Link = {}

			Link.Button = New("TextButton", {
				Name = "Link",
				AutoButtonColor = false,
				BackgroundColor3 = Theme.Ink(White),
				BackgroundTransparency = 0.88,
				BorderSizePixel = 0,
				Position = UDim2.fromOffset(14, 46 + (index - 1) * (LinkHeight + 8)),
				Size = UDim2.new(1, -28, 0, LinkHeight),
				Text = "",
			}, Tag)
			Helpers.Corner(Link.Button, UDim.new(0, 8))

			local Tile = (spec.Icon or spec.Color) and New("Frame", {
				Name = "Tile",
				AnchorPoint = Vector2.new(0, 0.5),
				BackgroundColor3 = spec.Color or White,
				BackgroundTransparency = spec.Color and 0 or 1,
				BorderSizePixel = 0,
				Position = UDim2.new(0, 10, 0.5, 0),
				Size = spec.Icon and UDim2.fromOffset(26, 26) or UDim2.fromOffset(6, 20),
			}, Link.Button)

			if Tile then
				Helpers.Corner(Tile, UDim.new(0, spec.Icon and 7 or 3))
			end

			if spec.Icon then
				Link.Icon = New("ImageLabel", {
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundTransparency = 1,
					ImageColor3 = White,
					Position = UDim2.fromScale(0.5, 0.5),
					Size = UDim2.fromOffset(17, 17),
				}, Tile)
				Link.Tinted = not spec.Color

				-- the first time it downloads, and the screen should not wait for that
				task.spawn(function()
					Link.Icon.Image = ResolveAsset(spec.Icon)
				end)
			end

			local LabelLeft = spec.Icon and 46 or Tile and 26 or 14

			Link.Label = Line(Link.Button, "Label", Rows.ActionRowTitleFont, 16, LinkHeight)
			Link.Label.Position = UDim2.fromOffset(LabelLeft, 0)
			Link.Label.Size = UDim2.new(1, -LabelLeft - 10, 1, 0)
			Link.Label.Text = spec.Text

			OnHover(Link.Button, function(on)
				SmoothTween(Link.Button, EaseFast, { BackgroundTransparency = on and 0.8 or 0.88 })
			end)
			Link.Button.MouseButton1Click:Connect(spec.Callback)
			Links[index] = Link
		end

		-- Nate, the mascot of getnative.cc, on the panel's top edge. Click him, or pick him up and throw him.
		-- The sheet has 66 x 42 frames, 8 to a row, with his feet always at x 29. His winter set is 9 rows down.
		if config.Mascot then
			local Pixel, Stand = 3, -42 * 3
			local Clips = {
				Key = { Row = 0, Frames = 28, Pace = 0.1, Loop = 8 },
				Held = { Row = 0, Frames = 1, Pace = 1 },
				Idle = { Row = 0, Frames = 1, Pace = 1 },
				Error = { Row = 4, Frames = 6, Pace = 0.16 },
				Dance = { Row = 5, Frames = 16, Pace = 0.08 },
				Wave = { Row = 7, Frames = 16, Pace = 0.1 },
			}
			local Today = os.date("*t")
			local Winter = Today.month == 12 or Today.month == 1 and Today.day <= 6 -- the site's dates
			local Lines = Winter and { "Hi!", "Ho ho ho!", "Merry Christmas!", "Brr!", "Nice hat!" } or { "Hi!", "GG!", "On it!", "Easy.", "Grind time!" }
			local ThrownLines = { "Wheee!", "Handle with care!", "Again!" }
			local At, Speed = Vector2.new(MainWidth - Pad - 79 - 29 * Pixel, Stand), Vector2.zero
			local Clip, Clock, Until, QuietAt = Clips.Idle, 0, 0, 0
			local Held, Grab, Dragged, Thrown
			local Face = New("Frame", { Name = "Mascot", BackgroundTransparency = 1, Size = UDim2.fromOffset(66 * Pixel, 42 * Pixel), Visible = false, ZIndex = 2 }, Deck)
			local Plane = Stage.MakePlane({ Wall = DeckPlane, X = At.X, Top = At.Y, Left = 0, Right = 66 * Pixel, Height = 42 * Pixel })

			Plane.Gui.ZOffset = 30


			local Sprite = New("ImageLabel", {
				Name = "Nate",
				BackgroundTransparency = 1,
				ImageRectSize = Vector2.new(66, 42),
				ResampleMode = Enum.ResamplerMode.Pixelated,
				Size = UDim2.fromScale(1, 1),
			}, Face)

			local Body = New("TextButton", {
				Name = "Body",
				AnchorPoint = Vector2.new(0.5, 1),
				BackgroundTransparency = 1,
				Position = UDim2.new(0, 29 * Pixel, 1, 0),
				Size = UDim2.fromOffset(22 * Pixel, 24 * Pixel),
				Text = "",
			}, Face)

			local Bubble = New("TextLabel", {
				Name = "Bubble",
				AnchorPoint = Vector2.new(0.5, 0),
				AutomaticSize = Enum.AutomaticSize.X,
				BackgroundColor3 = White,
				BorderSizePixel = 0,
				FontFace = Rows.ActionRowTitleFont,
				Position = UDim2.fromOffset(29 * Pixel, 22),
				Size = UDim2.fromOffset(0, 26),
				TextColor3 = Color3.fromRGB(30, 28, 36),
				TextSize = 15,
				Visible = false,
			}, Face)
			Helpers.Corner(Bubble, UDim.new(0, 8))
			New("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) }, Bubble)

			-- the picture may have to download first. Without it he stays away.
			task.spawn(function()
				local Sheet = ResolveAsset("rbxassetid://nate")

				Sprite.Image = Sheet
				Face.Visible = Sheet ~= "rbxassetid://nate"
			end)

			Nate = { HasKey = false, Face = Face, Plane = Plane }

			Nate.Act = function(name, seconds, line)
				Clip, Clock, Until = Clips[name], 0, os.clock() + seconds
				Bubble.Visible = line ~= nil
				Bubble.Text = line or ""
				QuietAt = os.clock() + 1.6
			end

			Nate.Hop = function()
				Speed = Vector2.new(0, Calm and 0 or -330)
			end

			Body.InputBegan:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
					Held, Grab, Dragged = input, nil, 0
				end
			end)

			local Release = function()
				Held = nil

				if Dragged < 6 then
					Speed = Vector2.new(0, -330)
					Nate.Act("Wave", 1.6, Lines[math.random(#Lines)])
					return
				end

				Speed = Vector2.new(math.clamp(Speed.X, -700, 700), math.clamp(Speed.Y, -900, 700))
				Thrown = Speed.Magnitude > 250
			end

			Nate.Step = function(deltaTime)
				local Now = os.clock()

				if Held then
					local Point = Held.UserInputType == Enum.UserInputType.Touch and Vector2.new(Held.Position.X, Held.Position.Y) or UserInputService:GetMouseLocation()
					local Spot = Stage.Still and (Point - Holder.AbsolutePosition) / HolderScale.Scale or SpotOn(DeckPlane, Point)

					Grab = Grab or At - Spot

					local To = Spot + Grab

					Dragged += (To - At).Magnitude
					Speed = Speed:Lerp((To - At) / math.max(deltaTime, 0.001), 1 - math.exp(-deltaTime * 20))
					At = To

					if Dragged >= 6 then
						Nate.Act("Held", 0)
					end

					if Held.UserInputState == Enum.UserInputState.End then
						Release()
					end
				elseif At.Y < Stand or Speed.Y < 0 then
					Speed += Vector2.new(0, 1900 * deltaTime)
					At += Speed * deltaTime

					if At.Y >= Stand then
						Speed = Vector2.zero

						if Thrown then
							Thrown = false
							Nate.Act("Wave", 1.6, ThrownLines[math.random(#ThrownLines)])
						end
					end
				end

				-- he stays over the panel and never goes down over the form
				At = Vector2.new(math.clamp(At.X, -29 * Pixel + 30, MainWidth - 29 * Pixel - 30), math.min(At.Y, Stand))
				Face.Position = Stage.Still and UDim2.fromOffset(At.X, At.Y) or UDim2.new()
				Plane.X, Plane.Top = At.X, At.Y

				local Rest = Nate.HasKey and Clips.Key or Clips.Idle

				if Clip ~= Rest and Now > Until and At.Y == Stand then
					Clip, Clock = Rest, 0
				end

				Bubble.Visible = Bubble.Visible and Now < QuietAt
				Clock += deltaTime

				local Frame, Loop = math.floor(Clock / Clip.Pace), Clip.Loop or 0

				if Frame >= Clip.Frames then
					Frame = Loop + (Frame - Loop) % (Clip.Frames - Loop)
				end

				Sprite.ImageRectOffset = Vector2.new(Frame % 8 * 66, (Clip.Row + math.floor(Frame / 8) + (Winter and 9 or 0)) * 42)
			end

			Nate.Act("Wave", 1.6)
		end

		local PaintStatus = function()
			-- the toast colors
			local Color = StatusKind == "Error" and Color3.fromRGB(239, 68, 68) or StatusKind == "Success" and Color3.fromRGB(74, 222, 128)

			Subtitle.Visible = Status.Text == "" or not Field.Visible
			Quiet(Status)

			if Color then
				Status.TextColor3 = Color:Lerp(Theme.Ink(Color3.new(1, 1, 1)), 0.35)
				Status.TextTransparency = 0
			end

			FieldStroke.Color = Color or Box:IsFocused() and AccentColor() or Theme.Ink(Color3.new(1, 1, 1))
			FieldStroke.Transparency = (Color or Box:IsFocused()) and 0.4 or 0.84
		end

		local Paint = function()
			local Palette = Theme.GetPalette()

			Stage.PaintScene()
			PaintCard()
			MarkGradient.Color = AccentGradient()
			LaunchGradient.Color = ColorSequence.new(AccentColor())
			Title.TextColor3 = Palette.Text
			Brand.TextColor3 = Palette.Text
			Quiet(Description)

			if Site then
				Quiet(Site)
			end

			if Buy then
				Buy.TextColor3 = GoldOf(false)
			end

			Box.TextColor3 = Palette.Text
			Box.PlaceholderColor3 = Palette.Muted

			Quiet(Close)

			if Tag then
				PaintTag()
				TagTitle.TextColor3 = Palette.Text
			end

			for _, Link in Links do
				Link.Label.TextColor3 = Palette.Text

				if Link.Tinted then
					Link.Icon.ImageColor3 = Palette.Text
				end
			end

			PaintStatus()
		end

		Fit = function()
			local Screen = Stage.Gui.AbsoluteSize
			local Zoom = math.min(Screen.X / 1280, Screen.Y / 720)

			Stage.MustBeFlat = config.Flat == true or Zoom < 0.6

			local Flat = Stage.MustBeFlat or IsFlat and Stage.Tilt == 0
			local Upright = Tag and Flat and Screen.Y > Screen.X
			local Above = config.Mascot and 118 or 24
			local Width, Rows = MainWidth, Height

			if Tag then
				local Left, Top = Upright and 0 or MainWidth + 8, Upright and Height + 8 or (Height - TagHeight) / 2

				Tag.Parent = Flat and Holder or TagPlane.Root
				Tag.Position = Flat and UDim2.fromOffset(Left, Top) or UDim2.new()
				Tag.Size = UDim2.fromOffset(Upright and MainWidth or TagWidth, TagHeight)
				Width, Rows = Left + Tag.Size.X.Offset, math.max(Height, Top + TagHeight)
			end

			local Scale = math.min(Stage.MustBeFlat and math.max(1, Zoom) or Zoom, (Screen.X - 32) / Width, (Screen.Y - 24) / (Rows + Above))
			local Top = math.max(Above * Scale, (Screen.Y - Rows * Scale) / 2)

			local Covered = UserInputService.OnScreenKeyboardVisible and Top + 196 * Scale - UserInputService.OnScreenKeyboardPosition.Y or 0

			Stage.Still = Flat
			Deck.Parent = Flat and Holder or DeckPlane.Root

			if Nate then
				Nate.Face.Parent = Flat and Deck or Nate.Plane.Root
			end

			for _, Plane in Stage.Planes do
				Plane.Gui.Enabled = not Flat
			end

			HolderScale.Scale = Scale
			Holder.Position = UDim2.new(0.5, 0, 0, Top - math.max(0, Covered))
			Holder.Size = UDim2.fromOffset(Width, Rows)
		end

		local FadeOut = function()
			local Fade = function(gui, item)
				local Group = New("CanvasGroup", { Name = "Fade", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) }, gui)

				item.Parent = Group
				SmoothTween(Group, TweenInfo.new(FadeTime, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { GroupTransparency = 1 })
			end

			Fade(Stage.Gui, Holder)

			for _, Plane in Stage.Planes do
				Fade(Plane.Gui, Plane.Root)
			end
		end

		local Finish = function()
			Object.Closed = true
			StopTheme()
			Stage.Destroy()

			for _, Signal in KeyboardSignals do
				Signal:Disconnect()
			end

			if Runtime.SharedEnv.__NativeKeySystemClose == Object.Close then
				Runtime.SharedEnv.__NativeKeySystemClose = nil
			end
		end

		Object.SetStatus = function(_, text, kind)
			if Object.Closed then
				return
			end

			StatusKind = kind
			StatusCount += 1
			Status.Text = text or ""
			PaintStatus()

			local Mine = StatusCount

			-- "Link copied" is old news after a moment
			if not kind and not Busy then
				task.delay(5, function()
					if Mine == StatusCount and not Object.Closed then
						Status.Text = ""
						PaintStatus()
					end
				end)
			end

			if kind ~= "Error" then
				return
			end

			ShookAt = os.clock()

			if Nate then
				Nate.Act("Error", 1.9)
			end
		end

		Object.Close = function()
			if Object.Closed then
				return
			end

			Finish()

			if config.OnClose then
				task.spawn(config.OnClose)
			end
		end

		local Submit = function()
			local Key = string.match(Box.Text, "^%s*(.-)%s*$")

			if Busy or Object.Closed then
				return
			end

			if Key == "" then
				Object:SetStatus("Enter your key first.", "Error")
				return
			end

			Busy = true
			LaunchLabel.Text = "Checking..."
			Object:SetStatus("Checking your key.")

			local Ok, Valid, Message = pcall(config.Check, Key)

			if Object.Closed then
				return
			end

			LaunchLabel.Text = config.ButtonText or "Launch"

			-- only a plain true opens it, so a failed or missing check keeps it shut
			if not Ok or Valid ~= true then
				Busy = false
				Object:SetStatus(not Ok and "Could not check the key: " .. tostring(Valid) or Message or "That key did not work.", "Error")
				return
			end

			Object:SetStatus(Message or "Key accepted.", "Success")

			LaunchGradient.Color = ColorSequence.new(Color3.fromRGB(46, 174, 98))
			LaunchLabel.Text = "Unlocked"
			Box.TextEditable = false
			Box:ReleaseFocus()

			if Nate then
				Nate.Act("Dance", 5)
				Nate.Hop()
			end

			task.wait(HoldTime)

			if Object.Closed then
				return
			end

			FadeOut()
			task.wait(FadeTime)

			if Object.Closed then
				return
			end

			Finish()

			if config.OnSuccess then
				task.spawn(config.OnSuccess, Key)
			end
		end

		Launch.MouseButton1Click:Connect(Submit)
		Close.MouseButton1Click:Connect(Object.Close)

		OnHover(Close, function(on)
			SmoothTween(Close, EaseFast, { BackgroundTransparency = on and 0.9 or 1 })
		end)

		local UpdateKey = function()
			if Nate then
				Nate.HasKey = Box.Text ~= ""
			end
		end

		Box.Focused:Connect(PaintStatus)
		Box.FocusLost:Connect(function(enterPressed)
			PaintStatus()

			if enterPressed then
				Submit()
			end
		end)

		UpdateKey()
		Box:GetPropertyChangedSignal("Text"):Connect(function()
			UpdateKey()

			if not Busy then
				Object:SetStatus("")
			end
		end)

		Theme.GuardCursor(Stage.Gui)

		for _, Plane in Stage.Planes do
			Theme.GuardCursor(Plane.Gui)
		end

		Runtime.SharedEnv.__NativeKeySystemClose = Object.Close
		StopTheme = Theme.Listen(Paint)
		Theme.TakeCursorLease(Stage)
		Stage.Start(config.HideGameUi == true, {})
		Fit()
		Paint()
		Stage.Gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(Fit)

		for _, Name in { "OnScreenKeyboardVisible", "OnScreenKeyboardPosition" } do
			KeyboardSignals[#KeyboardSignals + 1] = UserInputService:GetPropertyChangedSignal(Name):Connect(Fit)
		end

		return Object
	end

	Library.CreateSectionOption = function(self, config) -- Extension
		config = config or {}
	
		local Object = setmetatable({config = config}, self)
		Object.__index = Object
	
		table.insert(self.SectionOptions, Object)
		self.References["SectionFrame"].Visible = self.ParentObject.config.IsSelected
	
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
			References["Option"].Size = UDim2.new(0, 0, 0, 30)
			References["Option"].Name = "Option" -- Frame
			References["Option"].Parent = Parent -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Options.Option
			do
				local OptionPadding = Instance.new("UIPadding")
				OptionPadding.PaddingLeft = UDim.new(0, 15)
				OptionPadding.PaddingRight = UDim.new(0, 15)
				OptionPadding.Parent = References["Option"]
			end
			do
				References["TextButton"].Active = true
				References["TextButton"].FontFace = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.ExtraBold, Enum.FontStyle.Normal)
				References["TextButton"].FontSize = Enum.FontSize.Size14
				References["TextButton"].Text = config.Text or "Farm"
				References["TextButton"].RichText = true
				References["TextButton"].TextColor3 = Theme.Ink(Color3.fromRGB(255, 255, 255))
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
				References["TextButton_3"].FontFace = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.ExtraBold, Enum.FontStyle.Normal)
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
				References["UICorner_6"].BottomLeftRadius = UDim.new(1, 0)
				References["UICorner_6"].BottomRightRadius = UDim.new(1, 0)
				References["UICorner_6"].CornerRadius = UDim.new(1, 0)
				References["UICorner_6"].TopLeftRadius = UDim.new(1, 0)
				References["UICorner_6"].TopRightRadius = UDim.new(1, 0)
				References["UICorner_6"].Parent = References["Option"] -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Options.Option.UICorner
			end
		end
	
		local OptionFontIdle = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.SemiBold, Enum.FontStyle.Normal)
		local OptionFontActive = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal)
		References["TextButton"].FontFace = OptionFontIdle
		References["TextButton"].TextSize = 17
		References["TextButton_3"].Visible = false

		local OptionStroke = Instance.new("UIStroke")
		OptionStroke.Name = "PillStroke"
		OptionStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		OptionStroke.Thickness = 1
		OptionStroke.Transparency = 1
		OptionStroke.Parent = References["Option"]

		local PaintOption = function(hover)
			local Palette = Theme.GetPalette()

			OptionStroke.Color = AccentColor()
			SmoothTween(OptionStroke, EaseSmooth, {
				Transparency = config.IsSelected and 0.52 or 1,
			})

			if config.IsSelected then
				References["TextButton"].FontFace = OptionFontActive
				SmoothTween(References["TextButton"], EaseSmooth, {
					TextColor3 = Theme.Ink(Color3.new(1, 1, 1)),
					TextTransparency = 0,
				})
			elseif hover then
				References["TextButton"].FontFace = OptionFontIdle
				SmoothTween(References["TextButton"], EaseFast, {
					TextColor3 = Palette.Text,
					TextTransparency = 0,
				})
			else
				References["TextButton"].FontFace = OptionFontIdle
				SmoothTween(References["TextButton"], EaseSmooth, {
					TextColor3 = Theme.Ink(Color3.fromRGB(255, 240, 240)),
					TextTransparency = 0.38,
				})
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
					BackgroundTransparency = 0.8;
				})

				OptionTweenObject.RestoreProperty()
			else
				OptionTweenObject.SetProperty({
					BackgroundColor3 = Theme.Ink(Color3.new(1, 1, 1));
					BackgroundTransparency = 0.955;
				})

				OptionTweenObject.RestoreProperty()
			end

			PaintOption(false)
	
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
					SetActionVisible(LabelObject.Actions[actionIndex], config.IsSelected and not LabelObject.Collapsed)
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

		-- Keep the chosen pill's outline in step with the accent, and repaint it whenever its
		-- section shows again after a tab switch.
		ThemeListenFor(Object, function()
			if References["Option"].Parent then
				PaintOption(false)
			end
		end)

		task.defer(function()
			local OptionSection = References["Option"]:FindFirstAncestor("SectionFrame")

			if OptionSection then
				Object.Signals[#Object.Signals + 1] = OptionSection:GetPropertyChangedSignal("Visible"):Connect(function()
					if OptionSection.Visible then
						PaintOption(false)
					end
				end)
			end
		end)

		for _, signal in {HoverEvent(References["TextButton"], function(isHovering, x ,y)

			if isHovering then
				OptionTweenObject.SetProperty({
					BackgroundColor3 = config.IsSelected and AccentColor() or Theme.Ink(Color3.new(1, 1, 1));
					BackgroundTransparency = config.IsSelected and 0.8 or 0.955;
				})

				OptionTweenObject.TweenProperty({
					BackgroundColor3 = config.IsSelected and AccentColor() or Theme.Ink(Color3.new(1, 1, 1));
					BackgroundTransparency = config.IsSelected and 0.74 or 0.92;
					Size = UDim2.new(0, 0, 0, 30);
				})

				PaintOption(true)
			else
				OptionTweenObject.RestoreProperty()
				PaintOption(false)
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

			local Win = Helpers.GetWindowFromNode(Object)
			if Win and Win.PlayPageTransition then
				Win.PlayPageTransition(false)
			end
		end)} do
			Object.Signals[#Object.Signals + 1] = signal
		end

		return Object
	end
	
	-- sub-tabs with a label re-layout already queued for the next frame (see Label AddAction)
	Helpers.RelayoutPending = setmetatable({}, { __mode = "k" })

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

		Object.CleanUp = function()
			if Object.GroupGapFrame then
				Object.GroupGapFrame:Destroy()
			end
		end

		local PrevLabel

		if #self.Labels > 1 then
			PrevLabel = self.Labels[#self.Labels - 1]
			PrevLabel.HasFollowingLabel = true

			local Gap = Instance.new("Frame")
			Gap.Name = "ActionLabelGroupGap"
			Gap.BackgroundTransparency = 1
			Gap.BorderSizePixel = 0
			Gap.Size = UDim2.new(1, 0, 0, Rows.LabelGroupBetweenGap)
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
			References["ActionLabel"].LayoutOrder = Rows.ResolveActionsLayoutOrder(Object, config, Parent)
			Object.LabelHeaderLayoutOrder = References["ActionLabel"].LayoutOrder
			References["ActionLabel"].ClipsDescendants = false
			References["ActionLabel"].Size = UDim2.new(1, 0, 0, 68)
			References["ActionLabel"].Name = "ActionLabel" -- Frame
			References["ActionLabel"].Parent = Parent -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionLabel
			do
				References["TextLabel_14"].FontFace = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.ExtraBold, Enum.FontStyle.Normal)
				References["TextLabel_14"].FontSize = Enum.FontSize.Size14
				References["TextLabel_14"].Text = config.Header or "Actions"
				References["TextLabel_14"].RichText = true
				References["TextLabel_14"].TextColor3 = Theme.Ink(Color3.fromRGB(255, 255, 255))
				References["TextLabel_14"].TextScaled = false
				References["TextLabel_14"].TextSize = 19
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
				References["Frame_11"].Position = UDim2.new(0.5, 0, 0, 0)
				References["Frame_11"].Size = UDim2.new(1, 0, 0, 46)
				References["Frame_11"].ZIndex = 0
				References["Frame_11"].Parent = References["ActionLabel"] -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionLabel.Frame
				do
					References["UICorner_23"].BottomLeftRadius = UDim.new(0, 16)
					References["UICorner_23"].BottomRightRadius = UDim.new(0, 16)
					References["UICorner_23"].CornerRadius = UDim.new(0, 16)
					References["UICorner_23"].TopLeftRadius = UDim.new(0, 16)
					References["UICorner_23"].TopRightRadius = UDim.new(0, 16)
					References["UICorner_23"].Parent = References["Frame_11"] -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionLabel.Frame.UICorner
				end
				do
					References["UIStroke_14"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border
					References["UIStroke_14"].Color = Theme.Ink(Color3.new(1, 1, 1))
					References["UIStroke_14"].Transparency = 0.92
					References["UIStroke_14"].Parent = References["Frame_11"] -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionLabel.Frame.UIStroke
				end
			end
			do
				References["ImageLabel_9"].ImageContent = Content.fromUri(ResolveAsset("rbxassetid://133540704903699"))
				References["ImageLabel_9"].ImageTransparency = 1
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
				References["TextLabel1"].FontFace = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.SemiBold, Enum.FontStyle.Normal)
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
				local IsNativeTheme = Theme.IsGlass()

				References["Frame_11"].BackgroundColor3 = Palette.Section
				References["Frame_11"].BackgroundTransparency = Theme.Transparency(Palette.SectionTransparency or 0)
				if IsNativeTheme then
					References["UIStroke_14"].Color = Theme.Ink(Color3.new(1, 1, 1))
					References["UIStroke_14"].Transparency = 0.92
				else
					References["UIStroke_14"].Color = Palette.SectionStroke
					References["UIStroke_14"].Transparency = 0
				end
				References["Separator"].BackgroundColor3 = Palette.SectionStroke
				References["Separator"].Visible = false
				References["TextLabel1"].TextColor3 = Theme.Ink(Color3.fromRGB(255, 235, 235))
				References["TextLabel1"].TextTransparency = 0.58
				References["TextLabel_14"].TextColor3 = Palette.Text
				References["ImageLabel_9"].ImageColor3 = Palette.Muted
			end

			ApplyLabelTheme()
			ThemeListenFor(Object, ApplyLabelTheme)
		end

		local LabelCardTop = 0
		local LabelIconInsetX = 16
		local LabelIconSize = 17
		local LabelIconTextGap = 9
		local LabelTextInsetX = LabelIconInsetX + LabelIconSize + LabelIconTextGap
		local LabelTextMarginRight = 16
		local LabelContentPadTop = 12
		local LabelContentPadBottom = 12
		local LabelTitleDescriptionGap = 3

		local LabelContentTop = LabelCardTop + LabelContentPadTop

		References["ImageLabel_9"].Size = UDim2.fromOffset(LabelIconSize, LabelIconSize)

		local LabelCount = Instance.new("TextLabel")
		LabelCount.Name = "Count"
		LabelCount.AnchorPoint = Vector2.new(0, 0.5)
		LabelCount.AutomaticSize = Enum.AutomaticSize.X
		LabelCount.BackgroundColor3 = Theme.Ink(Color3.new(1, 1, 1))
		LabelCount.BackgroundTransparency = 0.94
		LabelCount.BorderSizePixel = 0
		LabelCount.FontFace = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.ExtraBold, Enum.FontStyle.Normal)
		LabelCount.Size = UDim2.fromOffset(0, 19)
		LabelCount.Text = "0"
		LabelCount.TextSize = 14
		LabelCount.Visible = false
		LabelCount.ZIndex = 2
		LabelCount.Parent = References["ActionLabel"]

		local LabelCountPad = Instance.new("UIPadding")
		LabelCountPad.PaddingLeft = UDim.new(0, 8)
		LabelCountPad.PaddingRight = UDim.new(0, 8)
		LabelCountPad.Parent = LabelCount

		local LabelCountCorner = Instance.new("UICorner")
		LabelCountCorner.CornerRadius = UDim.new(1, 0)
		LabelCountCorner.Parent = LabelCount

		local LabelHeaderHit = Instance.new("ImageButton")
		LabelHeaderHit.Name = "HeaderHit"
		LabelHeaderHit.AutoButtonColor = false
		LabelHeaderHit.BackgroundTransparency = 1
		LabelHeaderHit.Image = ""
		LabelHeaderHit.Size = UDim2.fromScale(1, 1)
		LabelHeaderHit.ZIndex = 1
		LabelHeaderHit.Parent = References["ActionLabel"]

		Object.Collapsed = config.Collapsed == true

		local ChevronLines = {}

		for _, Spec in { { 6.2, 45 }, { 10.8, -45 } } do
			local Line = Instance.new("Frame")
			Line.Name = "Chevron"
			Line.AnchorPoint = Vector2.new(0.5, 0.5)
			Line.BorderSizePixel = 0
			Line.Position = UDim2.fromOffset(Spec[1], 8.5)
			Line.Rotation = Spec[2]
			Line.Size = UDim2.fromOffset(7, 2)
			Line.ZIndex = 2
			Line.Parent = References["ImageLabel_9"]

			local LineCorner = Instance.new("UICorner")
			LineCorner.CornerRadius = UDim.new(1, 0)
			LineCorner.Parent = Line

			ChevronLines[#ChevronLines + 1] = Line
		end

		local LabelMounted = false

		local PaintLabelChrome = function(animate)
			local Palette = Theme.GetPalette()
			local Count = #Object.Actions

			LabelCount.TextColor3 = Theme.Ink(Color3.fromRGB(255, 235, 235))
			LabelCount.TextTransparency = 0.58
			LabelCount.Text = tostring(Count)
			LabelCount.Visible = Count > 0

			local TargetRot = Object.Collapsed and 0 or 180
			if animate then
				SmoothTween(References["ImageLabel_9"], EaseSmooth, { Rotation = TargetRot })
			else
				References["ImageLabel_9"].Rotation = TargetRot
			end

			for index = 1, #ChevronLines do
				ChevronLines[index].BackgroundColor3 = Theme.Ink(Color3.fromRGB(255, 240, 240))
				ChevronLines[index].BackgroundTransparency = 0.38
			end
		end

		Object.SetCollapsed = function(_, collapsed)
			Object.Collapsed = collapsed == true
			LabelMounted = true
			PaintLabelChrome(true)

			if Object.ParentObject and Object.ParentObject.UpdateState then
				Object.ParentObject:UpdateState()
			end
		end

		Object.Signals[#Object.Signals + 1] = LabelHeaderHit.MouseEnter:Connect(function()
			if Theme.IsGlass() then
				SmoothTween(References["UIStroke_14"], EaseFast, { Transparency = 0.85 })
			end
			for index = 1, #ChevronLines do
				SmoothTween(ChevronLines[index], EaseFast, { BackgroundTransparency = 0.10 })
			end
		end)

		Object.Signals[#Object.Signals + 1] = LabelHeaderHit.MouseLeave:Connect(function()
			if Theme.IsGlass() then
				SmoothTween(References["UIStroke_14"], EaseFast, { Transparency = 0.92 })
			end
			for index = 1, #ChevronLines do
				SmoothTween(ChevronLines[index], EaseFast, { BackgroundTransparency = 0.38 })
			end
		end)

		Object.Signals[#Object.Signals + 1] = LabelHeaderHit.MouseButton1Click:Connect(function()
			Object:SetCollapsed(not Object.Collapsed)
		end)

		ThemeListenFor(Object, PaintLabelChrome)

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
			TitleLabel.TextSize = 20
			TitleLabel.TextWrapped = true
			TitleLabel.TextYAlignment = Enum.TextYAlignment.Center
			TitleLabel.Position = UDim2.new(0, LabelTextInsetX, 0, LabelContentTop)
			TitleLabel.Size = UDim2.fromOffset(TextWidth, 22)

			local TitleHeight = LayoutOffset(TitleLabel, TitleLabel.TextBounds.Y)

			if TitleHeight < 22 then
				TitleHeight = 22
			end

			TitleLabel.Size = UDim2.fromOffset(TextWidth, TitleHeight)

			local TitleWidth = math.min(LayoutOffset(TitleLabel, TitleLabel.TextBounds.X), TextWidth)
			LabelCount.Position = UDim2.new(0, LabelTextInsetX + TitleWidth + 9, 0, LabelContentTop + 11)
			PaintLabelChrome()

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

			Icon.Position = UDim2.new(0, LabelIconInsetX, 0, LabelContentTop + 11)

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

			return HeaderHeight + Rows.SumActionRowsHeight(Object, ActionsHost, ListPadding)
		end
	
		local ComputeLabelGroupCardHeight = function(groupHeight)
			local HeaderContent = Object.LabelHeaderContentHeight

			if not HeaderContent or HeaderContent < 1 then
				HeaderContent = LabelContentTop + 18 + LabelContentPadBottom
			end

			local Span = math.max(groupHeight, HeaderContent)
			local BottomPad = Object.HasFollowingLabel and Rows.LabelGroupCardBottomPaddingMid or Rows.LabelGroupCardBottomPadding

			return math.max(Span - LabelCardTop + BottomPad, 36)
		end

		Object.UpdateState = function(self)
			local ListHeight = LayoutOffset(ActionsHost, References["UIListLayout_6"].AbsoluteContentSize.Y)
			local GroupHeight = Object:ComputeGroupLayoutHeight()
			local CardHeight = ComputeLabelGroupCardHeight(GroupHeight)
			local LayoutHeight = ListHeight + Rows.LabelGroupCardBottomPadding
	
			if Object.ParentObject.config.IsSelected then
				local SectionNode = Object.ParentObject.ParentObject
				local ScaleX = BaseSizes.SectionFrame.X.Scale
				local OffsetX = BaseSizes.SectionFrame.X.Offset

				if SectionNode.ColumnScale then
					ScaleX = SectionNode.ColumnScale
					OffsetX = SectionNode.ColumnOffset or -8
				end

				SectionNode.References["SectionFrame"].Size = UDim2.new(ScaleX, OffsetX, BaseSizes.SectionFrame.Y.Scale, BaseSizes.SectionFrame.Y.Offset + LayoutHeight + 20 - 14 - 4 + 2 + (SectionNode.OptionsExtra or 0))
	
				Object.ParentObject.References["Actions"].Size = UDim2.new(BaseSizes.Actions.X.Scale, BaseSizes.Actions.X.Offset, BaseSizes.Actions.Y.Scale, BaseSizes.Actions.Y.Offset + LayoutHeight)
			end

			local TargetCardSize = UDim2.new(1, 0, 0, CardHeight)
			References["Frame_11"].Size = TargetCardSize

		end
	
		Object.AddAction = function(self, instance)
			ExistingActions[instance] = true

			-- rows are built visible when their sub-tab is selected; a group created with
			-- Collapsed = true must start with them hidden (only the sub-tab's UpdateState hid them)
			if Object.Collapsed and typeof(instance) == "Instance" and instance:IsA("GuiObject") then
				instance.Visible = false
			end

			if typeof(instance) == "Instance" and instance:IsA("GuiObject") and not instance:FindFirstChild("RowLine") then
				local RowLine = Instance.new("Frame")
				RowLine.Name = "RowLine"
				RowLine.BorderSizePixel = 0
				RowLine.Position = UDim2.fromOffset(16, 0)
				RowLine.Size = UDim2.new(1, -32, 0, 1)
				RowLine.ZIndex = 3
				RowLine.Parent = instance

				local PaintRowLine = function()
					if Theme.IsGlass() then
						RowLine.BackgroundColor3 = Theme.Ink(Color3.new(1, 1, 1))
						RowLine.BackgroundTransparency = 0.93
					else
						RowLine.BackgroundColor3 = Theme.GetPalette().SectionStroke
						RowLine.BackgroundTransparency = 0
					end
				end

				PaintRowLine()
				ThemeListenFor(Object, PaintRowLine)
			end

			PaintLabelChrome()

			local Window = Helpers.GetWindowFromNode(self)

			if Window and typeof(instance) == "Instance" and instance:IsA("GuiObject") then
				Helpers.BindHoverDescription(Window, instance, function()
					return config.Description
				end)
			end

			-- One pass per sub-tab per frame: every row added used to queue its own pass over every
			-- card in the sub-tab, and a big script ran hundreds of them in the frame after it loaded.
			local Pending = Helpers.RelayoutPending
			local Key = self.ParentObject

			if Key ~= nil then
				if Pending[Key] then
					return
				end

				Pending[Key] = true
			end

			task.defer(function()
				RunService.Heartbeat:Wait()

				if Key ~= nil then
					Pending[Key] = nil
				end

				local SectionOption = self.ParentObject

				Rows.RelayoutSectionOptionLabelOrders(SectionOption)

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
				-- a control removing itself while it is destroyed: its References are cleared by now,
				-- and the group re-lays itself out from its list's AbsoluteContentSize anyway
				if rawget(self, "__Destroyed") or rawget(Object, "__Destroyed") then
					return
				end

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
			Rows.RelayoutSectionOptionLabelOrders(Object.ParentObject)

			for LabelIndex = 1, #Object.ParentObject.Labels do
				local Label = Object.ParentObject.Labels[LabelIndex]

				if Label.UpdateState then
					Label:UpdateState()
				end
			end

			SyncLabelHeaderLayout()
		end)

		local LabelWindow = Helpers.GetWindowFromNode(Object)

		if LabelWindow then
			Helpers.BindHoverDescription(LabelWindow, References["ActionLabel"], function()
				return config.Description
			end)
		end

		return Object
	end
	
	Library.CreateButton = function(self, config)
		config = config or {}
		
		local ButtonFaceText = type(config.ButtonText) == "string" and config.ButtonText ~= "" and config.ButtonText or "Click"

		local ButtonFaceFit = function(text)
			local Plain = string.gsub(text, "<.->", "")
			local Ok, Size = pcall(function()
				return TextService:GetTextSize(Plain, 17, Enum.Font.Nunito, Vector2.new(1000, 24))
			end)
			local Width = (Ok and Size and Size.X or #Plain * 9) * 1.08

			return math.clamp(math.ceil(Width) + 32, 74, Rows.ActionRowButtonControlWidth)
		end

		local ButtonFaceWidth = ButtonFaceFit(ButtonFaceText)

		local Object = setmetatable({config = config}, self)
		Object.__index = Object
	
		table.insert(self.Actions, Object)
		
		local Parent = self.References["Actions"]
		local References = GetReferenceFactory(self.References)
	
		Object.ParentObject = self
		Object.References = References
		Object.Signals = {}
		Object.Threads = {}
		Object.Offset = Rows.ActionRowHeight
	
		do
			References["ActionButton"].Visible = self.ParentObject.config.IsSelected
			References["ActionButton"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)
			References["ActionButton"].BackgroundTransparency = 1
			References["ActionButton"].BorderColor3 = Color3.fromRGB(0, 0, 0)
			References["ActionButton"].BorderSizePixel = 0
			References["ActionButton"].LayoutOrder = Rows.ResolveActionsLayoutOrder(Object, config, Parent)
			References["ActionButton"].ClipsDescendants = true
			References["ActionButton"].Size = UDim2.new(1, 0, 0, Rows.ActionRowHeight)
			References["ActionButton"].ZIndex = 2
			References["ActionButton"].Name = "ActionButton" -- Frame
			References["ActionButton"].Parent = Parent -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionButton
			do
				Rows.ApplyActionRowTitleLabel(References["TextLabel_3"], config.Text or "Button", Rows.ActionRowTitleRightInset + Rows.ActionRowButtonControlWidth)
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
				References["InputBox_2"].Position = UDim2.new(1, -Rows.ActionRowTitleRightInset, 0.5, 0)
				References["InputBox_2"].Size = UDim2.new(0, Rows.ActionRowButtonControlWidth, 1, 0)
				References["InputBox_2"].Name = "InputBox" -- ImageButton
				References["InputBox_2"].Parent = References["ActionButton"] -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionButton.InputBox
				do
					References["Frame"].Active = false
					References["Frame"].Interactable = false
					References["Frame"].AnchorPoint = Vector2.new(1, 0.5)
					References["Frame"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)
					References["Frame"].BorderColor3 = Color3.fromRGB(0, 0, 0)
					References["Frame"].BorderSizePixel = 0
					References["Frame"].Position = UDim2.new(1, 0, 0.5, 0)
					References["Frame"].Size = UDim2.new(0, ButtonFaceWidth, 0, 32)
					References["Frame"].Parent = References["InputBox_2"] -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionButton.InputBox.Frame
					do
						References["UICorner_8"].BottomLeftRadius = UDim.new(0, 10)
						References["UICorner_8"].BottomRightRadius = UDim.new(0, 10)
						References["UICorner_8"].CornerRadius = UDim.new(0, 10)
						References["UICorner_8"].TopLeftRadius = UDim.new(0, 10)
						References["UICorner_8"].TopRightRadius = UDim.new(0, 10)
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
							References["TextLabel_4"].FontFace = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.ExtraBold, Enum.FontStyle.Normal)
							References["TextLabel_4"].FontSize = Enum.FontSize.Size14
							References["TextLabel_4"].Text = ButtonFaceText
							References["TextLabel_4"].TextColor3 = Color3.fromRGB(255, 255, 255)
							Helpers.PaintOnAccent(References["TextLabel_4"], "TextColor3")
							References["TextLabel_4"].TextScaled = false
							References["TextLabel_4"].TextSize = 17
							References["TextLabel_4"].TextWrap = false
							References["TextLabel_4"].TextWrapped = false
							References["TextLabel_4"].TextTruncate = Enum.TextTruncate.AtEnd
							References["TextLabel_4"].AnchorPoint = Vector2.new(0.5, 0.5)
							References["TextLabel_4"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)
							References["TextLabel_4"].BackgroundTransparency = 1
							References["TextLabel_4"].BorderColor3 = Color3.fromRGB(0, 0, 0)
							References["TextLabel_4"].BorderSizePixel = 0
							References["TextLabel_4"].LayoutOrder = 2
							References["TextLabel_4"].Position = UDim2.new(0.5, 0, 0.5, 0)
							References["TextLabel_4"].Size = UDim2.new(1, -20, 0, 22)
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
							References["Frame_3"].Visible = false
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
								References["ImageButton_3"].ImageContent = Content.fromUri(ResolveAsset("rbxassetid://87591153553197"))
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

		local ButtonGradient = Instance.new("UIGradient")
		ButtonGradient.Name = "ButtonGradient"
		ButtonGradient.Rotation = 20
		ButtonGradient.Color = AccentGradient()
		ButtonGradient.Parent = References["Frame"]

		ThemeListenFor(Object, function()
			ButtonGradient.Color = AccentGradient()
		end)
	
		FrameTweenObject.UpdateProperty({
			BackgroundColor3 = true;
			Size = true;
		})
	
		Object.Updated = function(self)
			HoverState.Hovering = false
			
			FrameTweenObject.SetProperty({
				BackgroundColor3 = Color3.fromRGB(255, 255, 255);
				Size = UDim2.new(0, ButtonFaceWidth, 0, 32);
			})
	
			FrameTweenObject.RestoreProperty()
		end
	
		Object.CleanUp = function(self)
			self:RemoveAction(References[1])
		end
	
		for _, signal in {HoverEvent(References["InputBox_2"], function(isHovering, x ,y)
			if isHovering then
				FrameTweenObject.SetProperty({
					BackgroundColor3 = Color3.fromRGB(255, 255, 255);
					Size = UDim2.new(0, ButtonFaceWidth, 0, 32);
				})

				FrameTweenObject.TweenProperty({
					BackgroundColor3 = Color3.fromRGB(232, 232, 232);
					Size = UDim2.new(0, ButtonFaceWidth + 2, 0, 34);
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

			task.spawn(config.Callback or NoCallback)
		end)} do
			Object.Signals[#Object.Signals + 1] = signal
		end
	
		Rows.AttachActionLock(Object, config, References["TextLabel_3"], function()
			return { References["InputBox_2"], References["Frame"] }
		end)

		Object.SetText = function(_, text)
			config.Text = text
			References["TextLabel_3"].Text = text
		end

		-- New: the label on the button face ("Click" when unset).
		Object.SetButtonText = function(_, text)
			config.ButtonText = text
			ButtonFaceText = type(text) == "string" and text ~= "" and text or "Click"
			ButtonFaceWidth = ButtonFaceFit(ButtonFaceText)
			References["TextLabel_4"].Text = ButtonFaceText
			FrameTweenObject.SetProperty({
				Size = UDim2.new(0, ButtonFaceWidth, 0, 32);
			})
			-- SetProperty only stores the size to return to after hover; resize the face now
			References["Frame"].Size = UDim2.new(0, ButtonFaceWidth, 0, 32)
		end
	
		Rows.AttachActionRowDescription(Object, References[1], References["TextLabel_3"], config)
		Helpers.BindOwnHoverDescription(self, References[1], config)
		self:AddAction(References[1])
	
		return Object
	end
	
	Library.CreateToggle = function(self, config)
		config = config or {}

		if config.State == nil then
			local Saved = Persist.Recall(Persist.ControlId(config))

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
		Object.Offset = Rows.ActionRowHeight
	
		do
			References["ActionToggle"].Visible = self.ParentObject.config.IsSelected
			References["ActionToggle"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)
			References["ActionToggle"].BackgroundTransparency = 1
			References["ActionToggle"].BorderColor3 = Color3.fromRGB(0, 0, 0)
			References["ActionToggle"].BorderSizePixel = 0
			References["ActionToggle"].LayoutOrder = Rows.ResolveActionsLayoutOrder(Object, config, Parent)
			References["ActionToggle"].ClipsDescendants = true
			References["ActionToggle"].Size = UDim2.new(1, 0, 0, Rows.ActionRowHeight)
			References["ActionToggle"].ZIndex = 2
			References["ActionToggle"].Name = "ActionToggle" -- Frame
			References["ActionToggle"].Parent = Parent -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionToggle
			do
				Rows.ApplyActionRowTitleLabel(References["TextLabel_5"], config.Text or "Toggle", Rows.ActionRowTitleRightInset + Rows.ActionRowToggleControlWidth)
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
				References["InputBox_3"].Position = UDim2.new(1, -Rows.ActionRowTitleRightInset, 0.5, 0)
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
							ToggleKnobIcon.ImageContent = Content.fromUri(ResolveAsset("rbxassetid://116133320586695"))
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
		References["Frame_4"].ZIndex = 2
		References["InputBox_3"].Size = UDim2.new(0, Rows.ActionRowToggleControlWidth, 1, 0)
		References["Frame_4"].Size = UDim2.fromOffset(Rows.ActionRowToggleControlWidth, 23)
		References["UICorner_10"].CornerRadius = UDim.new(1, 0)
		References["UIPadding_6"].PaddingLeft = UDim.new(0, 2)
		References["UIPadding_6"].PaddingRight = UDim.new(0, 2)
		References["Frame_5"].AutomaticSize = Enum.AutomaticSize.None
		References["Frame_5"].SizeConstraint = Enum.SizeConstraint.RelativeXY
		References["Frame_5"].Size = UDim2.fromOffset(19, 19)
		References["Frame_5"].ZIndex = 3
		References["UICorner_11"].CornerRadius = UDim.new(1, 0)
		References["ToggleKnobIcon"].Visible = false

		local ToggleFill = Instance.new("Frame")
		ToggleFill.Name = "Fill"
		ToggleFill.Active = false
		ToggleFill.BackgroundColor3 = Color3.new(1, 1, 1)
		ToggleFill.BackgroundTransparency = 1
		ToggleFill.BorderSizePixel = 0
		ToggleFill.Position = UDim2.fromOffset(-2, 0)
		ToggleFill.Size = UDim2.new(1, 4, 1, 0)
		ToggleFill.ZIndex = 2
		ToggleFill.Parent = References["Frame_4"]

		local ToggleFillCorner = Instance.new("UICorner")
		ToggleFillCorner.CornerRadius = UDim.new(1, 0)
		ToggleFillCorner.Parent = ToggleFill

		local ToggleGradient = Instance.new("UIGradient")
		ToggleGradient.Rotation = 18
		ToggleGradient.Parent = ToggleFill
	
		local FrameTweenObject = CreateTween(References["Frame_4"])
		local Frame2TweenObject = CreateTween(References["Frame_5"])
		Theme.Note(References["Frame_4"], FrameTweenObject)
	
		FrameTweenObject.UpdateProperty({
			BackgroundColor3 = true;
			BackgroundTransparency = true;
			Size = true;
		})

		local ToggleHover = false

		-- Glass checkbox (the default toggle look): a frosted square that fills with the accent as
		-- glass, with a red edge, a soft glow and a rose tick. CreateToggle({ Style = "Switch" }) or
		-- Library.ToggleStyle = "Switch" keeps the sliding switch.
		local CheckboxStyle = (config.Style or Library.ToggleStyle or "Checkbox") ~= "Switch"
		local CheckStroke, CheckTick, CheckTickScale, CheckGlow = nil, nil, nil, nil
		local CheckBars = {}
		local CheckWasOn = nil

		if CheckboxStyle then
			References["Frame_4"].Size = UDim2.fromOffset(22, 22)
			References["UICorner_10"].CornerRadius = UDim.new(0, 7)
			References["UIPadding_6"].PaddingLeft = UDim.new(0, 0)
			References["UIPadding_6"].PaddingRight = UDim.new(0, 0)
			References["Frame_5"].Visible = false
			ToggleFillCorner.CornerRadius = UDim.new(0, 7)
			ToggleFill.Position = UDim2.fromOffset(0, 0)
			ToggleFill.Size = UDim2.fromScale(1, 1)
			ToggleGradient.Enabled = false

			CheckStroke = Instance.new("UIStroke")
			CheckStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			CheckStroke.Color = Theme.Ink(Color3.new(1, 1, 1))
			CheckStroke.Transparency = 0.86
			CheckStroke.Parent = References["Frame_4"]

			CheckGlow = Instance.new("ImageLabel")
			CheckGlow.Name = "Glow"
			CheckGlow.Active = false
			CheckGlow.BackgroundTransparency = 1
			CheckGlow.Image = ResolveAsset("rbxassetid://8992230677")
			CheckGlow.ImageTransparency = 1
			CheckGlow.AnchorPoint = Vector2.new(0.5, 0.5)
			CheckGlow.Position = UDim2.new(1, -11, 0.5, 0)
			CheckGlow.Size = UDim2.fromOffset(54, 54)
			CheckGlow.ZIndex = 1
			CheckGlow:SetAttribute("ThemeFixed", true)
			CheckGlow.Parent = References["InputBox_3"]

			CheckTick = Instance.new("Frame")
			CheckTick.Name = "Tick"
			CheckTick.Active = false
			CheckTick.BackgroundTransparency = 1
			CheckTick.AnchorPoint = Vector2.new(0.5, 0.5)
			CheckTick.Position = UDim2.fromScale(0.5, 0.5)
			CheckTick.Size = UDim2.fromOffset(14, 14)
			CheckTick.ZIndex = 4
			CheckTick.Parent = References["Frame_4"]

			CheckTickScale = Instance.new("UIScale")
			CheckTickScale.Parent = CheckTick

			for index = 1, 2 do
				local Bar = Instance.new("Frame")
				Bar.Active = false
				Bar.BorderSizePixel = 0
				Bar.AnchorPoint = Vector2.new(0, 0)
				Bar.BackgroundColor3 = Theme.Ink(Color3.new(1, 1, 1))
				Bar.BackgroundTransparency = 1
				Bar.Size = index == 1 and UDim2.fromOffset(6, 2) or UDim2.fromOffset(11, 2)
				Bar.Position = index == 1 and UDim2.fromOffset(1, 8) or UDim2.fromOffset(3, 6)
				Bar.Rotation = index == 1 and 45 or -50
				Bar.ZIndex = 4
				Bar:SetAttribute("ThemeFixed", true)
				Bar.Parent = CheckTick

				local BarCorner = Instance.new("UICorner")
				BarCorner.CornerRadius = UDim.new(1, 0)
				BarCorner.Parent = Bar

				CheckBars[index] = Bar
			end
		end
	
		Object.UpdateState = function(self)
			local KnobIcon = References["ToggleKnobIcon"]
			local Locked = config.Locked == true

			if CheckboxStyle then
				local Accent = AccentColor()
				local On = config.State == true
				local Rose = Accent:Lerp(Theme.Ink(Color3.new(1, 1, 1)), 0.55)
				local Rest = Locked and 0.96 or ((ToggleHover and not On) and 0.89 or 0.93)

				ToggleFill.BackgroundColor3 = Accent
				SmoothTween(ToggleFill, EaseSmooth, { BackgroundTransparency = On and (Locked and 0.86 or 0.7) or 1 })
				FrameTweenObject.SetProperty({
					BackgroundColor3 = Theme.Ink(Color3.new(1, 1, 1));
					BackgroundTransparency = Locked and 0.96 or 0.93;
				})
				FrameTweenObject.TweenProperty({
					BackgroundColor3 = Theme.Ink(Color3.new(1, 1, 1));
					BackgroundTransparency = Rest;
				})

				CheckStroke.Color = On and Accent or Theme.Ink(Color3.new(1, 1, 1))
				SmoothTween(CheckStroke, EaseSmooth, {
					Transparency = Locked and 0.92 or (On and 0.4 or (ToggleHover and 0.78 or 0.86)),
				})
				CheckGlow.ImageColor3 = Accent
				SmoothTween(CheckGlow, EaseSmooth, { ImageTransparency = (On and not Locked and Theme.GetPalette().Halo) and 0.64 or 1 })

				for index = 1, #CheckBars do
					CheckBars[index].BackgroundColor3 = Rose
					SmoothTween(CheckBars[index], EaseSmooth, { BackgroundTransparency = On and (Locked and 0.5 or 0) or 1 })
				end

				if On and CheckWasOn == false then
					CheckTickScale.Scale = 0.55
					SmoothTween(CheckTickScale, TweenInfo.new(0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 })
				end

				CheckWasOn = On
				return
			end

			if config.State then
				KnobIcon.ImageContent = Content.fromUri(ResolveAsset("rbxassetid://102586401053545"))
				ToggleGradient.Color = AccentGradient()
				SmoothTween(ToggleFill, EaseSmooth, { BackgroundTransparency = Locked and 0.55 or 0 })

				local TrackTrans = Locked and 0.93 or 0.88
				FrameTweenObject.SetProperty({
					BackgroundColor3 = Theme.Ink(Color3.new(1, 1, 1));
					BackgroundTransparency = TrackTrans;
				})
				FrameTweenObject.TweenProperty({
					BackgroundColor3 = Theme.Ink(Color3.new(1, 1, 1));
					BackgroundTransparency = TrackTrans;
				})

	
				SmoothTween(References["Frame_5"], EaseSmooth, {
					AnchorPoint = Vector2.new(1, 0.5),
					Position = UDim2.new(1, 0, 0.5, 0),
					BackgroundTransparency = Locked and 0.55 or 0,
				})
			else
				KnobIcon.ImageContent = Content.fromUri(ResolveAsset("rbxassetid://116133320586695"))
				SmoothTween(ToggleFill, EaseSmooth, { BackgroundTransparency = 1 })

				local TargetTrans = Locked and 0.93 or (ToggleHover and 0.82 or 0.88)
				FrameTweenObject.SetProperty({
					BackgroundColor3 = Theme.Ink(Color3.new(1, 1, 1));
					BackgroundTransparency = Locked and 0.93 or 0.88;
				})
				FrameTweenObject.TweenProperty({
					BackgroundColor3 = Theme.Ink(Color3.new(1, 1, 1));
					BackgroundTransparency = TargetTrans;
				})
	
				SmoothTween(References["Frame_5"], EaseSmooth, {
					AnchorPoint = Vector2.new(0, 0.5),
					Position = UDim2.new(0, 0, 0.5, 0),
					BackgroundTransparency = Locked and 0.55 or 0,
				})
			end
		end

		Object.Signals[#Object.Signals + 1] = References["InputBox_3"].MouseEnter:Connect(function()
			if config.Locked then
				return
			end
			ToggleHover = true
			if CheckboxStyle then
				Object:UpdateState()
			elseif not config.State then
				SmoothTween(References["Frame_4"], EaseFast, { BackgroundTransparency = 0.82 })
			end
		end)

		Object.Signals[#Object.Signals + 1] = References["InputBox_3"].MouseLeave:Connect(function()
			ToggleHover = false
			if CheckboxStyle then
				Object:UpdateState()
			elseif not config.State and not config.Locked then
				SmoothTween(References["Frame_4"], EaseFast, { BackgroundTransparency = 0.88 })
			end
		end)
	
		Object.CleanUp = function(self)
			self:RemoveAction(References[1])
		end
	
		Object:UpdateState()

		ThemeListenFor(Object, function()
			Object:UpdateState()
		end)
	
		for _, signal in {ClickEvent(References["InputBox_3"], function()
			if config.Locked then
				return
			end
	
			config.State = not config.State

			Object:UpdateState()
			Persist.Remember(Persist.ControlId(config), config.State == true)

			if Object.ReportEnabled then
				Object.ReportEnabled()
			end

			task.spawn(config.Callback or NoCallback, config.State)
		end)} do
			Object.Signals[#Object.Signals + 1] = signal
		end
	
		Rows.AttachActionLock(Object, config, References["TextLabel_5"], function()
			return { References["InputBox_3"] }
		end, References["ActionToggle"])

		local BaseToggleLockUpdate = Object.UpdateLockState
		Object.UpdateLockState = function(self)
			BaseToggleLockUpdate(self)
			self:UpdateState()
		end
		Object:UpdateState()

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
			Persist.Remember(Persist.ControlId(config), config.State == true)

			if fireCallback == false then
				return
			end

			if (state == true) ~= WasEnabled and Object.ReportEnabled then
				Object.ReportEnabled()
			end

			if config.Callback then
				task.spawn(config.Callback or NoCallback, config.State)
			end
		end
	
		Rows.AttachActionRowDescription(Object, References[1], References["TextLabel_5"], config)
		Helpers.BindOwnHoverDescription(self, References[1], config)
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

		-- math.clamp throws when Min > Max (e.g. Min = 150 with the default Max of 100)
		if config.Min > config.Max then
			config.Min, config.Max = config.Max, config.Min
		end
		
		if config.Value == nil then
			local Saved = Persist.Recall(Persist.ControlId(config))

			if type(Saved) == "number" then
				config.Value = Saved
			else
				config.Value = config.Default
			end
		end

		if type(config.Value) ~= "number" then
			config.Value = config.Min
		end

		-- Increment = 0 is a continuous slider, not an integer one (0 % 1 == 0)
		local IntegerOnly = config.Increment > 0 and config.Increment % 1 == 0
		local IgnoreFocusLost = false

		local ValueChipFont = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal)
		local ValueChipTextSize = 17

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

		-- a continuous slider (Increment = 0) shows two decimals instead of rounding to whole numbers
		if Step <= 0 then
			Places = 2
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
		Object.Offset = Rows.ActionRowHeight
	
		do
			References["ActionSlider"].Visible = self.ParentObject.config.IsSelected
			References["ActionSlider"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)
			References["ActionSlider"].BackgroundTransparency = 1
			References["ActionSlider"].BorderColor3 = Color3.fromRGB(0, 0, 0)
			References["ActionSlider"].BorderSizePixel = 0
			References["ActionSlider"].LayoutOrder = Rows.ResolveActionsLayoutOrder(Object, config, Parent)
			References["ActionSlider"].ClipsDescendants = true
			References["ActionSlider"].Size = UDim2.new(1, 0, 0, Rows.ActionRowHeight)
			References["ActionSlider"].ZIndex = 2
			References["ActionSlider"].Name = "ActionSlider" -- Frame
			References["ActionSlider"].Parent = Parent -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionSlider
			do
				Rows.ApplyActionRowTitleLabel(
					References["TextLabel_8"],
					config.Text or "Slider",
					Rows.ActionRowTitleRightInset + Rows.ActionRowSliderValueMinWidth + Rows.ActionRowSliderTrackGap + Rows.ActionRowSliderMinTrack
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
				References["InputBox_6"].Size = UDim2.new(0.4, -8, 1, 0)
				References["InputBox_6"].Name = "InputBox" -- ImageButton
				References["InputBox_6"].Parent = References["ActionSlider"] -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionSlider.InputBox
				do
					References["BarFrame"].AnchorPoint = Vector2.new(1, 0.5)
					References["BarFrame"].BackgroundColor3 = Theme.Ink(Color3.fromRGB(255, 255, 255))
					References["BarFrame"].BackgroundTransparency = 0.8999999761581421
					References["BarFrame"].BorderColor3 = Color3.fromRGB(0, 0, 0)
					References["BarFrame"].BorderSizePixel = 0
					References["BarFrame"].LayoutOrder = 4
					References["BarFrame"].Position = UDim2.new(1, 0, 0.5, 0)
					References["BarFrame"].Size = UDim2.new(1, 0, 0, 7)
					References["BarFrame"].Name = "BarFrame" -- Frame
					References["BarFrame"].Parent = References["InputBox_6"] -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionSlider.InputBox.BarFrame
					do
						References["UICorner_14"].Parent = References["BarFrame"] -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionSlider.InputBox.BarFrame.UICorner
					end
					do
						References["UIStroke_9"].BorderStrokePosition = Enum.BorderStrokePosition.Center
						References["UIStroke_9"].Color = Color3.fromRGB(45.00000111758709, 45.00000111758709, 45.00000111758709)
						References["UIStroke_9"].Thickness = 0.75
						References["UIStroke_9"].Transparency = 1
						References["UIStroke_9"].Parent = References["BarFrame"] -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionSlider.InputBox.BarFrame.UIStroke
					end
					do
						References["ImageLabel_6"].ImageTransparency = 1
						References["ImageLabel_6"].AnchorPoint = Vector2.new(0.5, 0.5)
						References["ImageLabel_6"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)
						References["ImageLabel_6"].BorderColor3 = Color3.fromRGB(0, 0, 0)
						References["ImageLabel_6"].BorderSizePixel = 0
						References["ImageLabel_6"].Position = UDim2.new(0.5, 0, 0.5, 0)
						References["ImageLabel_6"].Size = UDim2.new(0, 16, 0, 16)
						References["ImageLabel_6"].SizeConstraint = Enum.SizeConstraint.RelativeXY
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
							References["UIStroke_10"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border
							References["UIStroke_10"].Color = AccentColor()
							References["UIStroke_10"].Thickness = 1
							References["UIStroke_10"].Transparency = 1
							References["UIStroke_10"].Parent = References["ImageLabel_6"] -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionSlider.InputBox.BarFrame.ImageLabel.UIStroke
						end
					end
					do
						References["TextLabel_9"].Visible = false
						References["TextLabel_9"].FontFace = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.SemiBold, Enum.FontStyle.Normal)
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
						References["BarFrame_2"].Size = UDim2.new(0.5, 0, 0, 8)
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
				References["TextBoxFrame_4"].BackgroundTransparency = 1
				References["TextBoxFrame_4"].BorderColor3 = Color3.fromRGB(0, 0, 0)
				References["TextBoxFrame_4"].BorderSizePixel = 0
				References["TextBoxFrame_4"].Position = UDim2.new(1, -Rows.ActionRowTitleRightInset, 0.5, 0)
				References["TextBoxFrame_4"].Size = UDim2.new(0, 42, 0, 22)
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
					ValueStroke.Transparency = 1
					ValueStroke.Parent = References["TextBoxFrame_4"]
				end
				do
					References["TextBox_4"].ClearTextOnFocus = false
					References["TextBox_4"].FontFace = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal)
					References["TextBox_4"].FontSize = Enum.FontSize.Size14
					References["TextBox_4"].PlaceholderColor3 = Theme.GetPalette().Muted
					References["TextBox_4"].PlaceholderText = ""
					References["TextBox_4"].Text = ""
					References["TextBox_4"].TextColor3 = Theme.GetPalette().Text
					References["TextBox_4"].TextScaled = false
					References["TextBox_4"].TextSize = ValueChipTextSize
					References["TextBox_4"].TextWrapped = false
					References["TextBox_4"].TextXAlignment = Enum.TextXAlignment.Right
					References["TextBox_4"].AnchorPoint = Vector2.new(0.5, 0.5)
					References["TextBox_4"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)
					References["TextBox_4"].BackgroundTransparency = 1
					References["TextBox_4"].BorderColor3 = Color3.fromRGB(0, 0, 0)
					References["TextBox_4"].BorderSizePixel = 0
					References["TextBox_4"].Position = UDim2.new(0.5, 0, 0.5, 0)
					References["TextBox_4"].Size = UDim2.new(1, -6, 0, 16)
					References["TextBox_4"].Parent = References["TextBoxFrame_4"]

					ThemeListenFor(Object, function()
						local Muted = Theme.GetPalette().Muted

						References["TextBox_4"].PlaceholderColor3 = Muted

						if References["TextBox_4"]:IsFocused() then
							return
						end

						References["TextBox_4"].TextColor3 = Theme.GetPalette().Text
					end)
				end
			end
		end
	
		local ValueMarginRight = Rows.ActionRowTitleRightInset
		local ValueTrackGap = Rows.ActionRowSliderTrackGap
		local ValueChipMinWidth = Rows.ActionRowSliderValueMinWidth
		local ValueChipMinTrack = Rows.ActionRowSliderMinTrack
		local TargetSliderTrackWidth = 184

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
				return math.max(ValueChipMinWidth, math.ceil(Bounds.X) + 8)
			end

			return math.max(ValueChipMinWidth, #displayText * 7 + 10)
		end

		local UpdateValueChipLayout = function(displayText)
			local ValueFrame = References["TextBoxFrame_4"]
			local Host = References["ActionSlider"]
			local HostWidth = LayoutOffset(Host, Host.AbsoluteSize.X)

			if HostWidth < 1 then
				HostWidth = 480
			end

			local MaxChip = math.max(ValueChipMinWidth, HostWidth - ValueMarginRight - ValueTrackGap - ValueChipMinTrack)
			local ValueWidth = math.min(MeasureValueChipWidth(displayText), MaxChip)
			local Track = References["InputBox_6"]
			local TrackWidth = math.clamp(math.min(TargetSliderTrackWidth, HostWidth * 0.42), ValueChipMinTrack, TargetSliderTrackWidth)

			Track.Size = UDim2.new(0, TrackWidth, 1, 0)
			ValueFrame.Size = UDim2.new(0, ValueWidth, 0, 22)
			Track.Position = UDim2.new(1, -(ValueMarginRight + ValueWidth + ValueTrackGap), 0.5, 0)

			References["TextLabel_8"].Size = Rows.ActionRowTitleSize(
				ValueMarginRight + ValueWidth + ValueTrackGap + TrackWidth + 8
			)
		end

		References["TextBox_4"].FontFace = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.ExtraBold, Enum.FontStyle.Normal)
		References["TextBox_4"].TextColor3 = Theme.GetPalette().Text
		References["BarFrame"].BackgroundTransparency = 0.90
		References["BarFrame_2"].BackgroundColor3 = Color3.new(1, 1, 1)

		local TrackCorner = References["BarFrame"]:FindFirstChildOfClass("UICorner") or Instance.new("UICorner")
		TrackCorner.CornerRadius = UDim.new(1, 0)
		TrackCorner.Parent = References["BarFrame"]
		References["UICorner_16"].CornerRadius = UDim.new(1, 0)

		local FillGradient = Instance.new("UIGradient")
		FillGradient.Color = AccentGradient()
		FillGradient.Parent = References["BarFrame_2"]

		ThemeListenFor(Object, function()
			FillGradient.Color = AccentGradient()
			References["BarFrame_2"].BackgroundColor3 = Color3.new(1, 1, 1)
			References["UIStroke_10"].Color = AccentColor()
		end)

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

			SmoothTween(Knob, Helpers.EaseSlider, {
				Position = UDim2.new(Alpha, 0, 0.5, 0),
			})
			SmoothTween(TrackBar, Helpers.EaseSlider, {
				Size = UDim2.new(Alpha, 0, 0, 7),
			})

			local DisplayText = FormatValue(Value)

			if not TextBox:IsFocused() then
				TextBox.Text = DisplayText
			end

			UpdateValueChipLayout(TextBox:IsFocused() and TextBox.Text or DisplayText)

			config.Value = Value
		end

		Object.Signals[#Object.Signals + 1] = References["InputBox_6"].MouseEnter:Connect(function()
			if config.Locked then
				return
			end
			SmoothTween(References["ImageLabel_6"], EaseFast, { Size = UDim2.fromOffset(18, 18) })
		end)

		Object.Signals[#Object.Signals + 1] = References["InputBox_6"].MouseLeave:Connect(function()
			if config.X then
				return
			end
			SmoothTween(References["ImageLabel_6"], EaseFast, { Size = UDim2.fromOffset(16, 16) })
		end)

		Object.Signals[#Object.Signals + 1] = References["TextBox_4"].Focused:Connect(function()
			References["TextBox_4"].TextColor3 = Theme.Ink(Color3.fromRGB(255, 255, 255))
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
				Persist.Remember(Persist.ControlId(config), config.Value)
			end

			if config.Callback then
				task.spawn(config.Callback or NoCallback, isDragging, config.Value)
			end
		end)} do
			Object.Signals[#Object.Signals + 1] = signal
		end

		Object.Signals[#Object.Signals + 1] = References["TextBox_4"]:GetPropertyChangedSignal("Text"):Connect(function()
			if not References["TextBox_4"]:IsFocused() then
				return
			end

			local Content = References["TextBox_4"].Text
			local Sanitized = Helpers.SanitizeNumberInput(Content, IntegerOnly)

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

			References["TextBox_4"].TextColor3 = Theme.GetPalette().Text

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
			Persist.Remember(Persist.ControlId(config), config.Value)

			if config.Callback then
				task.spawn(config.Callback or NoCallback, false, config.Value)
			end
		end)

		Object.Signals[#Object.Signals + 1] = References["ActionSlider"]:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
			local TextBox = References["TextBox_4"]
			local DisplayText = TextBox:IsFocused() and TextBox.Text or FormatValue(config.Value)

			UpdateValueChipLayout(DisplayText)
		end)

		Rows.AttachActionLock(Object, config, References["TextLabel_8"], function()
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
			Persist.Remember(Persist.ControlId(config), config.Value)

			if fireCallback ~= false and config.Callback then
				task.spawn(config.Callback or NoCallback, false, config.Value)
			end
		end
	
		Rows.AttachActionRowDescription(Object, References[1], References["TextLabel_8"], config, UDim2.new(0.6, -(Rows.ActionRowTitleLeftInset + 72), 0, 20))
		Helpers.BindOwnHoverDescription(self, References[1], config)
		self:AddAction(References[1])
	
		return Object
	end
	
	Library.CreateInput = function(self, config)
		config = config or {}

		if config.Value == nil then
			local Saved = Persist.Recall(Persist.ControlId(config))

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
		Object.Offset = Rows.ActionRowHeight
	
		do
			References["ActionInput"].Visible = self.ParentObject.config.IsSelected
			References["ActionInput"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)
			References["ActionInput"].BackgroundTransparency = 1
			References["ActionInput"].BorderColor3 = Color3.fromRGB(0, 0, 0)
			References["ActionInput"].BorderSizePixel = 0
			References["ActionInput"].LayoutOrder = Rows.ResolveActionsLayoutOrder(Object, config, Parent)
			References["ActionInput"].ClipsDescendants = true
			References["ActionInput"].Size = UDim2.new(1, 0, 0, Rows.ActionRowHeight)
			References["ActionInput"].ZIndex = 2
			References["ActionInput"].Name = "ActionInput" -- Frame
			References["ActionInput"].Parent = Parent -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionInput
			do
				Rows.ApplyActionRowTitleLabel(
					References["TextLabel_7"],
					config.Text or "Input",
					Rows.ActionRowTitleRightInset + Rows.ActionRowFieldControlWidth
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
				References["InputBox_5"].Position = UDim2.new(1, -Rows.ActionRowTitleRightInset, 0.5, 0)
				References["InputBox_5"].Size = UDim2.new(0, Rows.ActionRowFieldControlWidth, 1, 0)
				References["InputBox_5"].Name = "InputBox" -- ImageButton
				References["InputBox_5"].Parent = References["ActionInput"] -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionInput.InputBox
				do
					References["TextBoxFrame_3"].AnchorPoint = Vector2.new(1, 0.5)
					References["TextBoxFrame_3"].BackgroundColor3 = Theme.Ink(Color3.new(1, 1, 1))
					References["TextBoxFrame_3"].BackgroundTransparency = 0.93
					References["TextBoxFrame_3"].BorderColor3 = Color3.fromRGB(0, 0, 0)
					References["TextBoxFrame_3"].BorderSizePixel = 0
					References["TextBoxFrame_3"].LayoutOrder = 4
					References["TextBoxFrame_3"].Position = UDim2.new(1, 0, 0.5, 0)
					References["TextBoxFrame_3"].Size = UDim2.new(1, 0, 0, 34)
					References["TextBoxFrame_3"].Name = "TextBoxFrame" -- Frame
					References["TextBoxFrame_3"].Parent = References["InputBox_5"] -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionInput.InputBox.TextBoxFrame
					do
						References["UICorner_13"].CornerRadius = UDim.new(0, 10)
						References["UICorner_13"].Parent = References["TextBoxFrame_3"] -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionInput.InputBox.TextBoxFrame.UICorner
						local InputStroke = Instance.new("UIStroke")
						InputStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
						InputStroke.Color = Theme.Ink(Color3.new(1, 1, 1))
						InputStroke.Thickness = 1
						InputStroke.Transparency = 0.93
						InputStroke.Parent = References["TextBoxFrame_3"]
					end
					do
						References["ImageLabel_5"].ImageContent = Content.fromUri(ResolveAsset("rbxassetid://75115213722716"))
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
						References["TextBox_3"].FontFace = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.SemiBold, Enum.FontStyle.Normal)
						References["TextBox_3"].FontSize = Enum.FontSize.Size14
						References["TextBox_3"].PlaceholderColor3 = Color3.fromRGB(106.00000128149986, 114.0000008046627, 128.0000075697899)
						References["TextBox_3"].PlaceholderText = config.PlaceholderText or "Input..."
						References["TextBox_3"].TextColor3 = Theme.Ink(Color3.fromRGB(255, 255, 255))
						References["TextBox_3"].TextScaled = false
						References["TextBox_3"].Text = config.Value or ""
						References["TextBox_3"].TextSize = 16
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
				local Sanitized = Helpers.SanitizeNumberInput(Content, config.IntegerOnly)
	
				if Sanitized ~= Content then
					local Cursor = References["TextBox_3"].CursorPosition
	
					References["TextBox_3"].Text = Sanitized
	
					if Cursor > -1 then
						References["TextBox_3"].CursorPosition = math.clamp(Cursor - (#Content - #Sanitized), 0, #Sanitized + 1)
					end
				end
			end
	
			config.Value = References["TextBox_3"].ContentText

			-- Callback is optional; sandboxcall would rethrow "attempt to call a nil value"
			if type(config.Callback) ~= "function" then
				return
			end

			local Result, CursorOffset = Runtime.sandboxcall(config.Callback, config.Value, enterPressed)
	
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
			Persist.Remember(Persist.ControlId(config), config.Value)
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
			Persist.Remember(Persist.ControlId(config), Text)

			if fireCallback == false or not config.Callback then
				return
			end

			task.spawn(config.Callback or NoCallback, Text, false)
		end
	
		Rows.AttachActionLock(Object, config, References["TextLabel_7"], function()
			return { References["TextBox_3"], References["InputBox_5"] }
		end)

		Object.SetText = function(_, text)
			config.Text = text
			References["TextLabel_7"].Text = text
		end
	
		Rows.AttachActionRowDescription(Object, References[1], References["TextLabel_7"], config)
		Helpers.BindOwnHoverDescription(self, References[1], config)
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
		local PadX = 16
		local PadY = 11
		local Gap = 16
		local Line = 18

		local Row = Instance.new("Frame")
		Row.Name = "ActionReadout"
		Row.Visible = self.ParentObject.config.IsSelected
		Row.BackgroundTransparency = 1
		Row.BorderSizePixel = 0
		Row.Active = false
		Row.LayoutOrder = Rows.ResolveActionsLayoutOrder(Object, config, Parent)
		Row.Size = UDim2.new(1, 0, 0, PadY + Line + PadY)
		Row.Parent = Parent

		local Title = Instance.new("TextLabel")
		Title.Name = "Title"
		Title.FontFace = Rows.ActionRowTitleFont
		Title.Text = config.Text or "Status"
		Title.RichText = true
		Title.TextColor3 = Theme.Ink(Color3.fromRGB(255, 255, 255))
		Title.TextSize = Rows.ActionRowTitleTextSize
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
		Body.TextColor3 = Theme.Ink(Color3.fromRGB(255, 255, 255))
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

		Helpers.BindOwnHoverDescription(self, Row, config)
		self:AddAction(Row)
		task.defer(SyncReadout)

		return Object
	end

	Library.CreateColorPicker = function(self, config)
		config = config or {}

		if config.Value == nil then
			local Saved = Persist.Recall(Persist.ControlId(config))

			if type(Saved) == "table" and type(Saved.R) == "number" and type(Saved.G) == "number" and type(Saved.B) == "number" then
				config.Value = Color3.fromRGB(Saved.R, Saved.G, Saved.B)
			else
				config.Value = config.Default
			end
		end

		config.Value = Persist.ColorRgb.UnpackRgb(config.Value, Persist.ColorRgb.UnpackRgb(config.Default))

		local Object = setmetatable({ config = config }, self)
		Object.__index = Object

		table.insert(self.Actions, Object)

		local Parent = self.References["Actions"]
		local References = GetReferenceFactory(self.References)

		Object.ParentObject = self
		Object.References = References
		Object.Signals = {}
		Object.Threads = {}
		Object.Offset = Rows.ActionRowHeight
		Object._PickerH = 0
		Object._PickerS = 1
		Object._PickerV = 1
		Object._PopoverOpen = false
		Object.PopoverAnchor = nil

		local Window = Helpers.GetWindowFromNode(self)
		local SwatchWidth = 25
		local HexFieldWidth = Rows.ActionRowFieldControlWidth - SwatchWidth - 10

		do
			References["ActionColorPicker"].Visible = self.ParentObject.config.IsSelected
			References["ActionColorPicker"].BackgroundTransparency = 1
			References["ActionColorPicker"].BorderSizePixel = 0
			References["ActionColorPicker"].LayoutOrder = Rows.ResolveActionsLayoutOrder(Object, config, Parent)
			References["ActionColorPicker"].ClipsDescendants = true
			References["ActionColorPicker"].Size = UDim2.new(1, 0, 0, Rows.ActionRowHeight)
			References["ActionColorPicker"].ZIndex = 2
			References["ActionColorPicker"].Name = "ActionColorPicker"
			References["ActionColorPicker"].Parent = Parent

			Rows.ApplyActionRowTitleLabel(
				References["TextLabel_20"],
				config.Text or "Color",
				Rows.ActionRowTitleRightInset + Rows.ActionRowFieldControlWidth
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
			References["InputBox_20"].Position = UDim2.new(1, -Rows.ActionRowTitleRightInset, 0.5, 0)
			References["InputBox_20"].Size = UDim2.new(0, Rows.ActionRowFieldControlWidth, 1, 0)
			References["InputBox_20"].Parent = References["ActionColorPicker"]

			References["ColorSwatchButton"].AutoButtonColor = false
			References["ColorSwatchButton"].AnchorPoint = Vector2.new(1, 0.5)
			References["ColorSwatchButton"].Position = UDim2.new(1, 0, 0.5, 0)
			References["ColorSwatchButton"].Size = UDim2.fromOffset(SwatchWidth, SwatchWidth)
			References["ColorSwatchButton"].BorderSizePixel = 0
			References["ColorSwatchButton"].BackgroundColor3 = config.Value
			References["ColorSwatchButton"].Parent = References["InputBox_20"]

			References["UICorner_31"].CornerRadius = UDim.new(0, 8)
			References["UICorner_31"].Parent = References["ColorSwatchButton"]

			References["UIStroke_20"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			References["UIStroke_20"].Color = Theme.Ink(Color3.fromRGB(255, 255, 255))
			References["UIStroke_20"].Transparency = 0.80
			References["UIStroke_20"].Thickness = 1
			References["UIStroke_20"].Parent = References["ColorSwatchButton"]

			Object.PopoverAnchor = References["ColorSwatchButton"]

			References["TextBoxFrame_20"].AnchorPoint = Vector2.new(1, 0.5)
			References["TextBoxFrame_20"].BackgroundColor3 = Helpers.ColorPickerFieldFill
			References["TextBoxFrame_20"].BackgroundTransparency = 1
			References["TextBoxFrame_20"].BorderSizePixel = 0
			References["TextBoxFrame_20"].Position = UDim2.new(1, -(SwatchWidth + 10), 0.5, 0)
			References["TextBoxFrame_20"].Size = UDim2.fromOffset(HexFieldWidth - 4, 32)
			References["TextBoxFrame_20"].Parent = References["InputBox_20"]

			References["UICorner_32"].CornerRadius = UDim.new(0, 10)
			References["UICorner_32"].Parent = References["TextBoxFrame_20"]

			References["UIStroke_21"].Color = Theme.Ink(Color3.fromRGB(255, 255, 255))
			References["UIStroke_21"].Transparency = 1
			References["UIStroke_21"].Thickness = 1
			References["UIStroke_21"].Parent = References["TextBoxFrame_20"]

			References["TextBox_20"].ClearTextOnFocus = false
			References["TextBox_20"].FontFace = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.SemiBold, Enum.FontStyle.Normal)
			References["TextBox_20"].PlaceholderColor3 = Helpers.ColorPickerMuted
			References["TextBox_20"].TextColor3 = Theme.Ink(Color3.fromRGB(255, 240, 240))
			References["TextBox_20"].TextTransparency = 0.38
			References["TextBox_20"].TextXAlignment = Enum.TextXAlignment.Right
			References["TextBox_20"].TextSize = 16
			References["TextBox_20"].BackgroundTransparency = 1
			References["TextBox_20"].BorderSizePixel = 0
			References["TextBox_20"].Size = UDim2.new(1, -8, 1, 0)
			References["TextBox_20"].Position = UDim2.fromOffset(4, 0)
			References["TextBox_20"].Text = Persist.ColorRgb.FormatHex(config.Value)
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
			Host.HueCursor.Position = UDim2.new(self._PickerH, 0, 0.5, 0)

			local Packed = Persist.ColorRgb.PackRgb(config.Value)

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
			References["TextBox_20"].Text = Persist.ColorRgb.FormatHex(config.Value)
			self:_ApplyPopoverVisuals()

			if fireCallback then
				self:_CommitColorPicker(true)
			end
		end

		Object._CommitColorPicker = function(self, fireCallback)
			Persist.Remember(Persist.ControlId(config), Persist.ColorRgb.PackRgb(config.Value))

			if fireCallback and config.Callback then
				task.spawn(config.Callback or NoCallback, config.Value, true)
			end
		end

		Object.UpdateState = function(self)
			References["ColorSwatchButton"].BackgroundColor3 = config.Value
			References["TextBox_20"].Text = Persist.ColorRgb.FormatHex(config.Value)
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
			config.Value = Persist.ColorRgb.UnpackRgb(color, config.Value)
			self:UpdateState()
			Persist.Remember(Persist.ControlId(config), Persist.ColorRgb.PackRgb(config.Value))

			if fireCallback ~= false and config.Callback then
				task.spawn(config.Callback or NoCallback, config.Value, fireCallback == true)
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

		Object.Signals[#Object.Signals + 1] = References["ColorSwatchButton"].MouseEnter:Connect(function()
			if config.Locked then
				return
			end
			SmoothTween(References["ColorSwatchButton"], EaseFast, { Size = UDim2.fromOffset(27, 27) })
			SmoothTween(References["UIStroke_20"], EaseFast, { Transparency = 0.45 })
		end)

		Object.Signals[#Object.Signals + 1] = References["ColorSwatchButton"].MouseLeave:Connect(function()
			SmoothTween(References["ColorSwatchButton"], EaseFast, { Size = UDim2.fromOffset(25, 25) })
			SmoothTween(References["UIStroke_20"], EaseFast, { Transparency = 0.80 })
		end)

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

		Object.Signals[#Object.Signals + 1] = References["TextBox_20"].Focused:Connect(function()
			References["TextBoxFrame_20"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)
			References["TextBoxFrame_20"].BackgroundTransparency = 0.93
			References["UIStroke_21"].Transparency = 0.9
			References["TextBox_20"].TextTransparency = 0
		end)

		Object.Signals[#Object.Signals + 1] = References["TextBox_20"].FocusLost:Connect(function()
			References["TextBoxFrame_20"].BackgroundTransparency = 1
			References["UIStroke_21"].Transparency = 1
			References["TextBox_20"].TextTransparency = 0.38
			if config.Locked then
				return
			end

			local Parsed = Persist.ColorRgb.ParseHex(References["TextBox_20"].Text)

			if not Parsed then
				References["TextBox_20"].Text = Persist.ColorRgb.FormatHex(config.Value)
				return
			end

			Object:SetValue(Parsed, true)
		end)

		Rows.AttachActionLock(Object, config, References["TextLabel_20"], function()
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

		Rows.AttachActionRowDescription(Object, References[1], References["TextLabel_20"], config)
		Helpers.BindOwnHoverDescription(self, References[1], config)
		self:AddAction(References[1])

		return Object
	end

	-- Dropdown virtualization keeps only viewport rows plus a small buffer parented to the scrolling
	-- frame. The canvas retains the full logical height, so filtering, sorting and scrolling stay intact.
	Helpers.OptionCull = {}

	do
		local Lists = {}
		local Margin = 64
		local RowHeight = 30
		local Stepper = nil
		local UnmountHooks = setmetatable({}, { __mode = "k" })

		local RebuildChain = function(list)
			local Chain = {}
			local Node = list.Panel

			while Node and Node.Parent and not Node.Parent:IsA("LayerCollector") do
				if Node:IsA("GuiObject") then
					Chain[#Chain + 1] = Node
				end

				Node = Node.Parent
			end

			list.Chain = Chain
			list.Rooted = Node ~= nil and Node.Parent ~= nil
			list.PageScroll = list.Panel:FindFirstAncestorWhichIsA("ScrollingFrame")
			if not list.ScrollDetached then
				list.ScrollParent = list.Scroll.Parent
			end
			list.AllParked = false
			list.Dirty = true
		end

		local SyncCanvas = function(list)
			local Count = list.VisibleCount
			local Height = Count * RowHeight + math.max(0, Count - 1) * list.RowGap
			local PreviousHeight = list.ContentHeight

			list.ContentHeight = Height
			list.Scroll.CanvasSize = UDim2.fromOffset(0, Height)

			local Scale = LayoutScale(list.ScrollParent or list.Scroll)
			local MaxCanvasY = math.max(0, Height * Scale - list.Scroll.AbsoluteWindowSize.Y)
			local CanvasPosition = list.Scroll.CanvasPosition

			if CanvasPosition.Y > MaxCanvasY then
				list.Scroll.CanvasPosition = Vector2.new(CanvasPosition.X, MaxCanvasY)
			end

			if PreviousHeight == Height or not list.OnContentChanged or list.HeightUpdatePending then
				return
			end

			list.HeightUpdatePending = true
			task.defer(function()
				list.HeightUpdatePending = false

				if list.Dead or not list.OnContentChanged then
					return
				end

				list.OnContentChanged()
			end)
		end

		local GetRowOrder = function(row)
			return row.config.LayoutOrder or row.References[1].LayoutOrder or 0
		end

		local InsertOrderedRow = function(list, row)
			local Rows = list.OrderedRows
			local Order = GetRowOrder(row)
			local Last = Rows[#Rows]

			if not Last or GetRowOrder(Last) <= Order then
				Rows[#Rows + 1] = row
				return
			end

			local Low = 1
			local High = #Rows

			while Low <= High do
				local Middle = math.floor((Low + High) / 2)

				if GetRowOrder(Rows[Middle]) <= Order then
					Low = Middle + 1
				else
					High = Middle - 1
				end
			end

			table.insert(Rows, Low, row)
		end

		local RebuildRows = function(list)
			if list.OrderDirty then
				table.clear(list.OrderedRows)

				for _, Row in list.Rows do
					if not Row.References or not Row.References[1] then
						continue
					end

					list.OrderedRows[#list.OrderedRows + 1] = Row
				end

				table.sort(list.OrderedRows, function(a, b)
					return GetRowOrder(a) < GetRowOrder(b)
				end)

				list.OrderDirty = false
				list.VisibilityDirty = true
			end

			if not list.VisibilityDirty then
				return
			end

			table.clear(list.VisibleRows)
			table.clear(list.VisibleIndex)

			for _, Row in list.OrderedRows do
				local Root = Row.References[1]

				if not Root.Visible then
					continue
				end

				local Index = #list.VisibleRows + 1
				list.VisibleRows[Index] = Row
				list.VisibleIndex[Row] = Index
			end

			list.VisibleCount = #list.VisibleRows
			list.VisibilityDirty = false
			SyncCanvas(list)
		end

		local DetachScroll = function(list)
			if list.ScrollDetached or not list.Scroll.Parent then
				return
			end

			local Scroll = list.Scroll
			local Parent = Scroll.Parent
			local OriginalSize = Scroll.Size
			local AbsoluteSize = Scroll.AbsoluteSize

			if AbsoluteSize.X <= 0 or AbsoluteSize.Y <= 0 then
				local ParentSize = Parent.AbsoluteSize
				AbsoluteSize = Vector2.new(
					ParentSize.X * OriginalSize.X.Scale + OriginalSize.X.Offset,
					ParentSize.Y * OriginalSize.Y.Scale + OriginalSize.Y.Offset
				)
			end

			if AbsoluteSize.X <= 0 or AbsoluteSize.Y <= 0 then
				return
			end

			for _, Row in Scroll:GetChildren() do
				local Hook = UnmountHooks[Row]

				if Hook then
					Hook()
				end
			end

			list.ScrollParent = Parent
			list.ScrollSize = OriginalSize
			Scroll.Size = UDim2.fromOffset(AbsoluteSize.X, AbsoluteSize.Y)
			Scroll.Parent = nil
			list.ScrollDetached = true
		end

		local RestoreScroll = function(list)
			if not list.ScrollDetached or not list.ScrollParent then
				return
			end

			list.Scroll.Parent = list.ScrollParent
			list.Scroll.Size = list.ScrollSize
			list.ScrollDetached = false
			list.Dirty = true
		end

		local DetachMounted = function(list)
			if list.AllParked then
				return
			end

			local Scroll = list.Scroll

			for Root in list.Mounted do
				local Hook = UnmountHooks[Root]

				if Hook then
					Hook()
				end

				if Root.Parent == Scroll then
					Root.Parent = nil
				end

				list.Mounted[Root] = nil
			end

			list.AllParked = true
		end

		local DetachAll = function(list)
			if list.AllParked then
				return
			end

			DetachMounted(list)
		end

		local Cull = function(list)
			RebuildRows(list)

			local Scroll = list.Scroll
			local Top = Scroll.AbsolutePosition.Y
			local Bottom = Top + Scroll.AbsoluteWindowSize.Y
			local Page = list.PageScroll

			if Page then
				local PageTop = Page.AbsolutePosition.Y
				local PageBottom = PageTop + Page.AbsoluteWindowSize.Y

				if PageTop > Top then
					Top = PageTop
				end

				if PageBottom < Bottom then
					Bottom = PageBottom
				end
			end

			local First = 1
			local Last = 0
			local Count = list.VisibleCount

			if Bottom > Top and Count > 0 then
				local Scale = LayoutScale(Scroll)
				local LocalTop = (Top - Scroll.AbsolutePosition.Y + Scroll.CanvasPosition.Y - Margin) / Scale
				local LocalBottom = (Bottom - Scroll.AbsolutePosition.Y + Scroll.CanvasPosition.Y + Margin) / Scale

				if LocalBottom >= 0 and LocalTop <= list.ContentHeight then
					First = math.clamp(math.floor(LocalTop / list.RowStride) + 1, 1, Count)
					Last = math.clamp(math.floor(LocalBottom / list.RowStride) + 1, 1, Count)
				end
			end

			for Root, Row in list.Mounted do
				local Index = list.VisibleIndex[Row]

				if Index and Index >= First and Index <= Last then
					continue
				end

				local Hook = UnmountHooks[Root]

				if Hook then
					Hook()
				end

				if Root.Parent == Scroll then
					Root.Parent = nil
				end

				list.Mounted[Root] = nil
			end

			for Index = First, Last do
				local Row = list.VisibleRows[Index]
				local Root = Row.References[1]

				Root.Position = UDim2.new(0, 0, 0, (Index - 1) * list.RowStride)

				if Root.Parent ~= Scroll then
					Root.Parent = Scroll
				end

				list.Mounted[Root] = Row
			end

			list.AllParked = next(list.Mounted) == nil
			list.Dirty = false
		end

		local Step = function()
			for index = #Lists, 1, -1 do
				local list = Lists[index]

				if list.Dead then
					table.remove(Lists, index)
					continue
				end

				if list.Stale then
					list.Stale = false
					RebuildChain(list)
				end

				if not list.Rooted then
					continue
				end

				local Shown = true
				local Chain = list.Chain

				for chainIndex = 1, #Chain do
					if not Chain[chainIndex].Visible then
						Shown = false
						break
					end
				end

				if not Shown then
					list.Shown = false
					DetachAll(list)
					DetachScroll(list)
					continue
				end

				RestoreScroll(list)

				local Scroll = list.Scroll
				local Page = list.PageScroll
				local CanvasY = Scroll.CanvasPosition.Y
				local ViewH = Scroll.AbsoluteWindowSize.Y
				local Offset = Page and math.floor(Scroll.AbsolutePosition.Y - Page.AbsolutePosition.Y + 0.5) or 0
				local PageH = Page and Page.AbsoluteWindowSize.Y or 0

				if list.Dirty or not list.Shown or CanvasY ~= list.CanvasY or ViewH ~= list.ViewH or Offset ~= list.Offset or PageH ~= list.PageH then
					list.Shown = true
					list.CanvasY, list.ViewH, list.Offset, list.PageH = CanvasY, ViewH, Offset, PageH
					Cull(list)
				end
			end

			if #Lists == 0 and Stepper then
				Stepper:Disconnect()
				Stepper = nil
			end
		end

		-- Drop hover state when a row leaves the mounted range.
		Helpers.OptionCull.OnUnmount = function(row, callback)
			UnmountHooks[row] = callback

			row.Destroying:Connect(function()
				UnmountHooks[row] = nil
			end)
		end

		-- Returns a marker for row additions, removals, filtering and order changes.
		Helpers.OptionCull.Track = function(panel, scroll, layout, search, rows)
			local RowGap = layout.Padding.Offset

			layout.Parent = nil
			scroll.AutomaticCanvasSize = Enum.AutomaticSize.None

			local List = {
				Panel = panel,
				Scroll = scroll,
				ScrollParent = scroll.Parent,
				ScrollSize = scroll.Size,
				ScrollDetached = false,
				Rows = rows,
				OrderedRows = {},
				VisibleRows = {},
				VisibleIndex = {},
				Mounted = {},
				RowGap = RowGap,
				RowStride = RowHeight + RowGap,
				ContentHeight = 0,
				VisibleCount = 0,
				Dirty = true,
				Stale = true,
				AllParked = false,
				OrderDirty = false,
				VisibilityDirty = false,
			}

			local Mark = function(row, action, previousVisible)
				if List.Dead then
					return
				end

				local Root = row and row.References and row.References[1]
				local HeightChanged = false

				if action == "add" then
					if not List.OrderDirty then
						InsertOrderedRow(List, row)
					end

					List.VisibilityDirty = true

					if Root.Visible then
						List.VisibleCount += 1
						HeightChanged = true
					end
				elseif action == "remove" then
					List.OrderDirty = true
					List.VisibilityDirty = true

					if Root then
						List.Mounted[Root] = nil

						if Root.Parent == scroll then
							local Hook = UnmountHooks[Root]

							if Hook then
								Hook()
							end

							Root.Parent = nil
						end

						if Root.Visible then
							List.VisibleCount = math.max(0, List.VisibleCount - 1)
							HeightChanged = true
						end
					end
				elseif action == "visibility" then
					List.VisibilityDirty = true

					if previousVisible ~= Root.Visible then
						List.VisibleCount = math.max(0, List.VisibleCount + (Root.Visible and 1 or -1))
						HeightChanged = true
					end
				elseif action == "recount" then
					local Count = 0

					for _, Option in List.Rows do
						if Option.References and Option.References[1] and Option.References[1].Visible then
							Count += 1
						end
					end

					HeightChanged = Count ~= List.VisibleCount
					List.VisibleCount = Count
					List.VisibilityDirty = true
				else
					List.OrderDirty = true
					List.VisibilityDirty = true
				end

				List.Dirty = true
				List.AllParked = false

				if HeightChanged then
					SyncCanvas(List)
				end
			end

			if search then
				search:GetPropertyChangedSignal("ContentText"):Connect(function()
					if List.RecountPending then
						return
					end

					List.RecountPending = true
					task.defer(function()
						List.RecountPending = false

						if List.Dead then
							return
						end

						Mark(nil, "recount")
					end)
				end)
			end

			panel.AncestryChanged:Connect(function()
				List.Stale = true
			end)

			panel.Destroying:Connect(function()
				List.Dead = true

				if List.ScrollDetached then
					List.Scroll:Destroy()
					List.ScrollDetached = false
				end
			end)

			Lists[#Lists + 1] = List

			if not Stepper or not Stepper.Connected then
				Stepper = Runtime.TrackInterfaceConnection(RunService.RenderStepped:Connect(Step))
			end

			return Mark, List
		end
	end

	-- Dropdown row building (2026-12-16). Every dropdown builds its rows a few per frame after it
	-- is made. They now share a time slice of each frame: a list on screen gets up to 5 rows a frame
	-- within 3 ms (at least one row, so it never stalls), and lists that cannot be seen (another
	-- tab or sub-tab, a folded list) build in what is left of 0.25 ms, about one row a frame, so
	-- building them in the background stays inside a 240 fps frame. Every row is still built.
	Helpers.RowBudget = {
		Spent = 0,
		Users = 0,
		Link = nil,
		ShownSlice = 0.003,
		HiddenSlice = 0.00025,
	}

	do
		local Budget = Helpers.RowBudget

		Budget.Acquire = function()
			Budget.Users += 1

			if not Budget.Link then
				-- before this frame's resumed threads run, so each frame starts with a full slice
				Budget.Link = RunService.RenderStepped:Connect(function()
					Budget.Spent = 0
				end)
			end
		end

		Budget.Release = function()
			Budget.Users = math.max(0, Budget.Users - 1)

			if Budget.Users == 0 and Budget.Link then
				Budget.Link:Disconnect()
				Budget.Link = nil
				Budget.Spent = 0
			end
		end

		-- true when `gui` and every frame above it are visible and its ScreenGui is on
		Budget.Shown = function(gui)
			local Node = gui

			while Node do
				if Node:IsA("LayerCollector") then
					return Node.Enabled
				end

				if Node:IsA("GuiObject") and not Node.Visible then
					return false
				end

				Node = Node.Parent
			end

			return false
		end

		-- may one more row be built this frame? `created` is how many this list built this frame
		Budget.Take = function(shown, created)
			if shown then
				return created == 0 or Budget.Spent < Budget.ShownSlice
			end

			return Budget.Spent < Budget.HiddenSlice
		end
	end

	Library.CreateDropdown = function(self, config)
		config = config or {}

		if config.Options == nil then
			config.Options = config.Default
		end

		-- Options is optional (filled later with UpdateOptions); every loop below needs a table
		if type(config.Options) ~= "table" then
			config.Options = {}
		end

		Persist.ApplySavedChoice(config)
	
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
		Object.OptionBuildCursor = 1
		Object.OptionBuildRunning = false
		Object.SaveReady = false

		local DropdownOptionsPerFrame = 5
	
		-- whole rows only: 4 rows (30 + 2 gap) + padding, or 3 rows above the Select All footer
		local DefaultDropdownPanelHeight = config.MultiSelect and 136 or 142
		local DropdownPanelPadding = 16
		local DropdownOptionHeight = 30
		local DropdownSelectAllHeight = DropdownOptionHeight - 8
		local DropdownPanelHeight = config.MaxDropdownHeight or DefaultDropdownPanelHeight
		local LabelObject = self
		local DropdownHeaderOrder = Rows.ResolveActionsLayoutOrder(Object, config, Parent)
		local DropdownPanelOrder = config.LayoutOrder and (config.LayoutOrder + 1) or Rows.ResolveActionsLayoutOrder(Object, config, Parent)
	
		Object.Offset = Rows.ActionRowHeight + DropdownPanelHeight
	
		do
			References["ActionDropdown"].Visible = self.ParentObject.config.IsSelected
			References["ActionDropdown"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)
			References["ActionDropdown"].BackgroundTransparency = 1
			References["ActionDropdown"].BorderColor3 = Color3.fromRGB(0, 0, 0)
			References["ActionDropdown"].BorderSizePixel = 0
			References["ActionDropdown"].LayoutOrder = DropdownHeaderOrder
			References["ActionDropdown"].ClipsDescendants = true
			References["ActionDropdown"].Size = UDim2.new(1, 0, 0, Rows.ActionRowHeight)
			References["ActionDropdown"].ZIndex = 2
			References["ActionDropdown"].Name = "ActionDropdown" -- Frame
			References["ActionDropdown"].Parent = Parent -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionDropdown
	
			References["ActionDropdown2"].Visible = self.ParentObject.config.IsSelected
			References["ActionDropdown2"].BackgroundColor3 = (Theme.GetPalette().Popover or Theme.GetPalette().Section)
			ThemeListenFor(Object, function()
				References["ActionDropdown2"].BackgroundColor3 = (Theme.GetPalette().Popover or Theme.GetPalette().Section)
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
				Rows.ApplyActionRowTitleLabel(
					References["TextLabel_6"],
					config.Text or "Dropdown",
					Rows.ActionRowTitleRightInset + Rows.ActionRowFieldControlWidth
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
				References["InputBox_4"].Position = UDim2.new(1, -Rows.ActionRowTitleRightInset, 0.5, 0)
				References["InputBox_4"].Size = UDim2.new(0, Rows.ActionRowFieldControlWidth, 1, 0)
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
								ToggleKnobIcon.ImageContent = Content.fromUri(ResolveAsset("rbxassetid://116133320586695"))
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
					-- light glass field, same as the CreateMiniDropdown chip
					References["TextBoxFrame_2"].BackgroundColor3 = Theme.Ink(Color3.new(1, 1, 1))
					References["TextBoxFrame_2"].BackgroundTransparency = 0.93
					References["TextBoxFrame_2"].BorderColor3 = Color3.fromRGB(0, 0, 0)
					References["TextBoxFrame_2"].BorderSizePixel = 0
					References["TextBoxFrame_2"].LayoutOrder = 4
					References["TextBoxFrame_2"].Position = UDim2.new(1, 0, 0.5, 0)
					References["TextBoxFrame_2"].Size = UDim2.new(1, 0, 0, 34)
					References["TextBoxFrame_2"].Name = "TextBoxFrame" -- Frame
					References["TextBoxFrame_2"].Parent = References["InputBox_4"] -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionDropdown.InputBox.TextBoxFrame
					do
						References["UICorner_12"].Parent = References["TextBoxFrame_2"] -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionDropdown.InputBox.TextBoxFrame.UICorner
					end
					do
						References["ImageLabel_4"].ImageContent = Content.fromUri(ResolveAsset("rbxassetid://133540704903699"))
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
						References["TextBox_2"].FontFace = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.SemiBold, Enum.FontStyle.Normal)
						References["TextBox_2"].FontSize = Enum.FontSize.Size14
						References["TextBox_2"].PlaceholderColor3 = Theme.GetPalette().Muted
						References["TextBox_2"].PlaceholderText = config.PlaceholderText or "Option"
						References["TextBox_2"].Text = ""
						References["TextBox_2"].TextColor3 = Theme.Ink(Color3.fromRGB(255, 255, 255))
						References["TextBox_2"].TextScaled = false
						References["TextBox_2"].TextSize = 17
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
				References["ScrollingFrame_3"].ScrollBarThickness = 3
				References["ScrollingFrame_3"].ScrollBarImageColor3 = Theme.Ink(Color3.new(1, 1, 1))
				References["ScrollingFrame_3"].ScrollBarImageTransparency = 0.72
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
					References["UIPadding_4"].PaddingRight = UDim.new(0, 4)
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
						References["TextLabel_13"].FontFace = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.SemiBold, Enum.FontStyle.Normal)
						References["TextLabel_13"].FontSize = Enum.FontSize.Size14
						References["TextLabel_13"].Text = "Unselect All"
						References["TextLabel_13"].TextColor3 = Theme.Ink(Color3.fromRGB(255, 255, 255))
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
						References["ImageLabel_8"].ImageContent = Content.fromUri(ResolveAsset("rbxassetid://90114693712989"))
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
				References["UICorner_22"].CornerRadius = UDim.new(0, 10)
				References["UIListLayout_5"].Padding = UDim.new(0, 2)

				-- outlined glass panel, like the dropdown sheet
				local PanelStroke = Instance.new("UIStroke")
				PanelStroke.Name = "PanelStroke"
				PanelStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
				PanelStroke.Color = Theme.Ink(Color3.new(1, 1, 1))
				PanelStroke.Transparency = 0.9
				PanelStroke.Parent = References["ActionDropdown2"]

				References["UICorner_22"].Parent = References["ActionDropdown2"] -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionDropdown2.UICorner
			end
		end
	
		Object.MarkOptionsDirty, Object.OptionCullList = Helpers.OptionCull.Track(
			References["ActionDropdown2"],
			References["ScrollingFrame_3"],
			References["UIListLayout_5"],
			References["TextBox_2"],
			Object.DropdownOptions
		)

		Object.UpdateDropdownPanelHeight = function(self)
			if not config.FitDropdownHeight then
				return
			end

			local ContentY = Object.OptionCullList.ContentHeight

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
			Object.Offset = Rows.ActionRowHeight + Height

			if LabelObject.UpdateState then
				LabelObject:UpdateState()
			end
		end
	
		Object.OptionCullList.OnContentChanged = function()
			Object:UpdateDropdownPanelHeight()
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
	
			-- Glass checkbox (same as CreateToggle): a frosted square that fills with the accent, with a red
			-- edge, a soft glow and a rose tick. Style = "Switch" (or Library.ToggleStyle) keeps the switch.
			local CheckboxStyle = (config.Style or Library.ToggleStyle or "Checkbox") ~= "Switch"
			local Check = { Bars = {}, Hover = false, WasOn = nil }

			if CheckboxStyle then
				-- mini check: a 16px box (even, so the tick lands on the exact center) inside a 26px click area
				References["InputBox_3"].Position = UDim2.new(0, 4, 0.5, 0)
				References["InputBox_3"].Size = UDim2.fromOffset(26, 26)
				References["Frame_4"].AnchorPoint = Vector2.new(0.5, 0.5)
				References["Frame_4"].Position = UDim2.fromScale(0.5, 0.5)
				References["Frame_4"].Size = UDim2.fromOffset(16, 16)
				FrameTweenObject.SetProperty({ Size = UDim2.fromOffset(16, 16) })
				References["UICorner_10"].CornerRadius = UDim.new(0, 5)
				References["UIPadding_6"].PaddingLeft = UDim.new(0, 0)
				References["UIPadding_6"].PaddingRight = UDim.new(0, 0)
				References["Frame_5"].Visible = false
				References["TextBox_2"].Position = UDim2.new(0, 34, 0.5, 0)
				References["TextBox_2"].Size = UDim2.new(1, -66, 0, 16)


				local Fill = Instance.new("Frame")
				Fill.Name = "Fill"
				Fill.Active = false
				Fill.BackgroundColor3 = AccentColor()
				Fill.BackgroundTransparency = 1
				Fill.BorderSizePixel = 0
				Fill.Size = UDim2.fromScale(1, 1)
				Fill.ZIndex = 2
				Fill.Parent = References["Frame_4"]

				local FillCorner = Instance.new("UICorner")
				FillCorner.CornerRadius = UDim.new(0, 5)
				FillCorner.Parent = Fill

				local Stroke = Instance.new("UIStroke")
				Stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
				Stroke.Color = Theme.Ink(Color3.new(1, 1, 1))
				Stroke.Transparency = 0.86
				Stroke.Parent = References["Frame_4"]

				local Glow = Instance.new("ImageLabel")
				Glow.Name = "Glow"
				Glow.Active = false
				Glow.BackgroundTransparency = 1
				Glow.Image = ResolveAsset("rbxassetid://8992230677")
				Glow.ImageTransparency = 1
				Glow.AnchorPoint = Vector2.new(0.5, 0.5)
				Glow.Position = UDim2.fromScale(0.5, 0.5)
				Glow.Size = UDim2.fromOffset(34, 34)
				Glow.ZIndex = 1
				Glow:SetAttribute("ThemeFixed", true)
				Glow.Parent = References["InputBox_3"]

				local Tick = Instance.new("Frame")
				Tick.Name = "Tick"
				Tick.Active = false
				Tick.BackgroundTransparency = 1
				Tick.AnchorPoint = Vector2.new(0.5, 0.5)
				Tick.Position = UDim2.fromScale(0.5, 0.5)
				Tick.Size = UDim2.fromOffset(14, 14)
				Tick.ZIndex = 4
				Tick.Parent = References["Frame_4"]

				local TickScale = Instance.new("UIScale")
				TickScale.Scale = 0.72
				TickScale.Parent = Tick

				for index = 1, 2 do
					local Bar = Instance.new("Frame")
					Bar.Active = false
					Bar.BorderSizePixel = 0
					Bar.AnchorPoint = Vector2.new(0, 0)
					Bar.BackgroundColor3 = Theme.Ink(Color3.new(1, 1, 1))
					Bar.BackgroundTransparency = 1
					Bar.Size = index == 1 and UDim2.fromOffset(6, 2) or UDim2.fromOffset(11, 2)
					Bar.Position = index == 1 and UDim2.fromOffset(1, 8) or UDim2.fromOffset(3, 6)
					Bar.Rotation = index == 1 and 45 or -50
					Bar.ZIndex = 4
					Bar:SetAttribute("ThemeFixed", true)
					Bar.Parent = Tick

					local BarCorner = Instance.new("UICorner")
					BarCorner.CornerRadius = UDim.new(1, 0)
					BarCorner.Parent = Bar

					Check.Bars[index] = Bar
				end

				Check.Fill, Check.Stroke, Check.Glow, Check.Scale = Fill, Stroke, Glow, TickScale

				Object.Signals[#Object.Signals + 1] = References["InputBox_3"].MouseEnter:Connect(function()
					Check.Hover = true
					Object:UpdateToggleState()
				end)

				Object.Signals[#Object.Signals + 1] = References["InputBox_3"].MouseLeave:Connect(function()
					Check.Hover = false
					Object:UpdateToggleState()
				end)
			end

			Object.UpdateToggleState = function(self)
				local KnobIcon = References["ToggleKnobIcon"]

				if CheckboxStyle then
					local Accent = AccentColor()
					local On = config.State == true
					local Locked = config.Locked == true
					local Rose = Accent:Lerp(Theme.Ink(Color3.new(1, 1, 1)), 0.55)
					local Rest = Locked and 0.96 or ((Check.Hover and not On) and 0.89 or 0.93)

					References["ActionDropdown2"].GroupTransparency = On and 0 or 0.5
					KnobIcon.Visible = false

					Check.Fill.BackgroundColor3 = Accent
					SmoothTween(Check.Fill, EaseSmooth, { BackgroundTransparency = On and (Locked and 0.86 or 0.7) or 1 })
					FrameTweenObject.SetProperty({
						BackgroundColor3 = Theme.Ink(Color3.new(1, 1, 1));
						BackgroundTransparency = Locked and 0.96 or 0.93;
					})
					FrameTweenObject.TweenProperty({
						BackgroundColor3 = Theme.Ink(Color3.new(1, 1, 1));
						BackgroundTransparency = Rest;
					})

					Check.Stroke.Color = On and Accent or Theme.Ink(Color3.new(1, 1, 1))
					SmoothTween(Check.Stroke, EaseSmooth, {
						Transparency = Locked and 0.92 or (On and 0.4 or (Check.Hover and 0.78 or 0.86)),
					})
					Check.Glow.ImageColor3 = Accent
					SmoothTween(Check.Glow, EaseSmooth, { ImageTransparency = (On and not Locked and Theme.GetPalette().Halo) and 0.72 or 1 })

					for index = 1, #Check.Bars do
						Check.Bars[index].BackgroundColor3 = Rose
						SmoothTween(Check.Bars[index], EaseSmooth, { BackgroundTransparency = On and (Locked and 0.5 or 0) or 1 })
					end

					if On and Check.WasOn == false then
						Check.Scale.Scale = 0.72 * 0.55
						SmoothTween(Check.Scale, TweenInfo.new(0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 0.72 })
					end

					Check.WasOn = On
					return
				end


				if config.State then
					References["ActionDropdown2"].GroupTransparency = 0
	
					KnobIcon.ImageContent = Content.fromUri(ResolveAsset("rbxassetid://102586401053545"))
	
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
	
					KnobIcon.ImageContent = Content.fromUri(ResolveAsset("rbxassetid://116133320586695"))
	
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

			ThemeListenFor(Object, function()
				Object:UpdateToggleState()
			end)
	
			for _, signal in {ClickEvent(References["InputBox_3"], function()
				if config.Locked then
					return
				end

				config.State = not config.State
	
				Object:UpdateToggleState()
	
				task.spawn(config.Callback or NoCallback, "__toggle", config.State, Object.ConfigOptions)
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

			local WasVisible = Root.Visible
			Root.Visible = Matched and true or false

			if WasVisible ~= Root.Visible then
				Object.MarkOptionsDirty(optionObject, "visibility", WasVisible)
			end

			if Matched then
				Object.SearchVisibleInstances[Root] = true
			end
		end

		Object.PumpOptionInstances = function(self)
			if self.OptionBuildRunning
				or not References["ActionDropdown2"].Visible
				or self.OptionBuildCursor > #self.SortedOptions then
				return
			end

			self.OptionBuildRunning = true
			self.OptionBuildToken += 1

			local Token = self.OptionBuildToken

			task.spawn(function()
				Helpers.RowBudget.Acquire()

				while self.OptionBuildToken == Token do
					if not References["ActionDropdown2"].Visible then
						break
					end

					-- the option list itself (hidden while folded or on another page)
					local Shown = Helpers.RowBudget.Shown(References["ActionDropdown2"])
					local Created = 0
					local Waiting = false

					while self.OptionBuildCursor <= #self.SortedOptions do
						local Order = self.OptionBuildCursor
						local StateData = self.SortedOptions[Order]

						if self.OptionsLookUp[StateData.option] ~= nil then
							self.OptionBuildCursor += 1
							continue
						end

						if Created >= DropdownOptionsPerFrame or not Helpers.RowBudget.Take(Shown, Created) then
							Waiting = true
							break
						end

						local Started = os.clock()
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
						self.OptionBuildCursor += 1
						Helpers.RowBudget.Spent += os.clock() - Started
					end

					if Created == 0 and not Waiting then
						break
					end

					task.wait()
				end

				Helpers.RowBudget.Release()

				if self.OptionBuildToken == Token then
					self.OptionBuildRunning = false
				end
			end)
		end

		-- chosen options first, then the rest; each group sorted by name
		Object.SortOptionList = function(self)
			local Chosen = self.ConfigOptions

			table.sort(self.SortedOptions, function(a, b)
				local AChosen = Chosen[a.option] == true
				local BChosen = Chosen[b.option] == true

				if AChosen ~= BChosen then
					return AChosen
				end

				return a.option:lower() < b.option:lower()
			end)
		end

		-- re-sorts after a choice changes and moves the built rows to match
		Object.ResortOptions = function(self)
			self:SortOptionList()
			self.OptionBuildCursor = 1

			for order, stateData in self.SortedOptions do
				local Existing = self.OptionsLookUp[stateData.option]

				if Existing == nil then
					continue
				end

				if Existing.config.LayoutOrder ~= order then
					Existing.config.LayoutOrder = order
					Existing:UpdateLayoutOrder()
				end
			end

			self.MarkOptionsDirty()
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

			Object:SortOptionList()
			Object.OptionBuildCursor = 1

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

			-- reordered rows move without changing the list's height
			Object.MarkOptionsDirty()

			if Object.UpdateLockState then
				Object:UpdateLockState()
			end

			if not config.MultiSelect then
				local Selected = nil

				if type(config.StateKey) == "string" then
					Selected = Persist.StateGet(config.StateKey, "SelectedOption")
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
	
		-- silent = true skips the "__all" callback: single-select uses it to clear the other options
		-- right before reporting the one picked, so the host gets one callback, not an all-false map first
		Object.UpdateAllState = function(self, state, silent)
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

			self:ResortOptions()

			if silent then
				return
			end

			task.spawn(config.Callback or NoCallback, "__all", nil, Object.ConfigOptions)
		end

		Object.CleanUp = function(self)
			self.OptionBuildToken += 1
			self.OptionBuildRunning = false
			self.OptionCullList.Dead = true

			for _, Option in table.clone(self.DropdownOptions) do
				Option.ParentDestroying = true
				Option:Destroy()
			end

			self:RemoveAction(References[1])
		end
	
		for option, state in config.Options do
			if Object.ConfigOptions[option] ~= nil then
				continue
			end
			
			Object.ConfigOptions[option] = state
	
			Object.SortedOptions[#Object.SortedOptions + 1] = {option = option, state = state}
		end
	
		Object:SortOptionList()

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
	
							if string.find(value:lower(), String:lower(), 1, true) then
								Matched = true
							end
						end
	
						continue
					end
					
					if typeof(value) ~= "string" then
						continue
					end
	
					if string.find(value:lower(), String:lower(), 1, true) then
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
	
		end)
	
		Object.Signals[#Object.Signals + 1] = References["ActionDropdown"]:GetPropertyChangedSignal("Visible"):Connect(function()
			References["ActionDropdown2"].Visible = References["ActionDropdown"].Visible and not Object.Collapsed

			if References["ActionDropdown2"].Visible then
				self:AddAction(References[2])
			else
				self:RemoveAction(References[2])
			end
		end)

		Object.Signals[#Object.Signals + 1] = References["ActionDropdown2"]:GetPropertyChangedSignal("Visible"):Connect(function()
			if References["ActionDropdown2"].Visible then
				Object:PumpOptionInstances()
			end
		end)
	
		if config.MultiSelect then
			References["InputBox_10"].Visible = true

			-- the list stops above the Select All footer instead of running under it
			References["ScrollingFrame_3"].AnchorPoint = Vector2.new(0.5, 0)
			References["ScrollingFrame_3"].Position = UDim2.new(0.5, 0, 0, 8)
			References["ScrollingFrame_3"].Size = UDim2.new(1, -16, 1, -(16 + DropdownSelectAllHeight + 4))
	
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
	
		Helpers.BindOwnHoverDescription(self, References[1], config)
		for _, Child in References["TextBoxFrame_2"]:GetChildren() do
			if Child:IsA("UICorner") then
				Child.CornerRadius = UDim.new(0, 10)
			elseif Child:IsA("UIStroke") then
				Child:Destroy()
			end
		end

		do
			local FieldStroke = Instance.new("UIStroke")
			FieldStroke.Name = "FieldStroke"
			FieldStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			FieldStroke.Color = Theme.Ink(Color3.new(1, 1, 1))
			FieldStroke.Thickness = 1
			FieldStroke.Transparency = 0.93
			FieldStroke.Parent = References["TextBoxFrame_2"]
		end

		References["ImageLabel_4"].ImageTransparency = 1

		local FieldChevron = {}

		for _, Spec in { { -2.5, 45 }, { 2.5, -45 } } do
			local Line = Instance.new("Frame")
			Line.Name = "Chevron"
			Line.AnchorPoint = Vector2.new(0.5, 0.5)
			Line.BorderSizePixel = 0
			Line.Position = UDim2.new(0.5, Spec[1], 0.5, 1)
			Line.Rotation = Spec[2]
			Line.Size = UDim2.fromOffset(8, 2)
			Line.ZIndex = References["ImageLabel_4"].ZIndex + 1
			Line.Parent = References["ImageLabel_4"]

			local LineCorner = Instance.new("UICorner")
			LineCorner.CornerRadius = UDim.new(1, 0)
			LineCorner.Parent = Line

			FieldChevron[#FieldChevron + 1] = Line
		end

		local PaintFieldChevron = function()
			for index = 1, #FieldChevron do
				FieldChevron[index].BackgroundColor3 = Theme.GetPalette().Muted
			end
		end

		PaintFieldChevron()
		ThemeListenFor(Object, PaintFieldChevron)

		self:AddAction(References[1])
		self:AddAction(References[2])

		-- the chevron hides and shows the option list (CreateDropdown{ Collapsed = true } starts hidden)
		do
			local Chevron = References["ImageLabel_4"]
			local Hovered = false

			Object.Collapsed = config.Collapsed == true

			local CollapseButton = Instance.new("TextButton")
			CollapseButton.Name = "CollapseButton"
			CollapseButton.Active = false
			CollapseButton.AutoButtonColor = false
			CollapseButton.BackgroundTransparency = 1
			CollapseButton.BorderSizePixel = 0
			CollapseButton.Text = ""
			CollapseButton.AnchorPoint = Vector2.new(1, 0.5)
			CollapseButton.Position = UDim2.new(1, 0, 0.5, 0)
			CollapseButton.Size = UDim2.new(0, 34, 1, 0)
			CollapseButton.ZIndex = Chevron.ZIndex + 3
			CollapseButton.Parent = References["TextBoxFrame_2"]
			References["CollapseButton"] = CollapseButton

			local PaintChevron = function()
				local Color = Hovered and Theme.GetPalette().Text or Theme.GetPalette().Muted

				for _, Line in Chevron:GetChildren() do
					if Line.Name == "Chevron" then
						Line.BackgroundColor3 = Color
					end
				end
			end

			local ApplyCollapsed = function(instant)
				local Shown = References["ActionDropdown"].Visible and not Object.Collapsed
				local Rotation = Object.Collapsed and 0 or 180

				References["ActionDropdown2"].Visible = Shown

				if Shown then
					self:AddAction(References[2])
				else
					self:RemoveAction(References[2])
				end

				if instant then
					Chevron.Rotation = Rotation
				else
					SmoothTween(Chevron, EaseFast, { Rotation = Rotation })
				end
			end

			Object.SetCollapsed = function(_, collapsed)
				Object.Collapsed = collapsed == true
				ApplyCollapsed(false)
			end

			Object.IsCollapsed = function()
				return Object.Collapsed == true
			end

			Object.Signals[#Object.Signals + 1] = CollapseButton.MouseButton1Click:Connect(function()
				Object:SetCollapsed(not Object.Collapsed)
			end)

			Object.Signals[#Object.Signals + 1] = CollapseButton.MouseEnter:Connect(function()
				Hovered = true
				PaintChevron()
			end)

			Object.Signals[#Object.Signals + 1] = CollapseButton.MouseLeave:Connect(function()
				Hovered = false
				PaintChevron()
			end)

			-- typing a search opens a hidden list
			Object.Signals[#Object.Signals + 1] = References["TextBox_2"].Focused:Connect(function()
				if Object.Collapsed then
					Object:SetCollapsed(false)
				end
			end)

			ThemeListenFor(Object, PaintChevron)
			ApplyCollapsed(true)
		end
	
		if config.FitDropdownHeight then
			task.defer(function()
				Object:UpdateDropdownPanelHeight()
			end)
		end
	
		Rows.AttachActionLock(Object, config, References["TextLabel_6"], function()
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
				Object:UpdateAllState(false, true)
			end

			Object.ConfigOptions[optionName] = true

			for index = 1, #Object.SortedOptions do
				if Object.SortedOptions[index].option == optionName then
					Object.SortedOptions[index].state = true

					break
				end
			end

			Object:ResortOptions()

			local Option = Object.OptionsLookUp[optionName]

			if Option then
				Option.config.State = true
				Option:UpdateState()
			end

			if fireCallback ~= false and config.Callback then
				task.spawn(config.Callback or NoCallback, optionName, true, Object.ConfigOptions)
			end

			if Object.SaveReady then
				Persist.Remember(Persist.ControlId(config), Persist.ChoiceValue(config, Object.ConfigOptions))
			end
		end

		Object.Get = function()
			return Persist.ChoiceValue(config, Object.ConfigOptions)
		end

		Object:PumpOptionInstances()
		Object.SaveReady = true

		return Object
	end
	
	-- shared by every dropdown row (Font values never change, so one of each is enough)
	Helpers.OptionFonts = {
		Idle = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.SemiBold, Enum.FontStyle.Normal),
		Chosen = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
	}

	Library.CreateDropdownOption = function(self, config)
		config = config or {}
		
		local Object = setmetatable({config = config}, self)
		Object.__index = Object
	
		table.insert(self.DropdownOptions, Object)
	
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
			References["ActionToggle_2"].LayoutOrder = config.LayoutOrder or (#self.DropdownOptions + 1)
			References["ActionToggle_2"].Size = UDim2.new(1, 0, 0, 30)
			References["ActionToggle_2"].Name = "ActionToggle" -- Frame
			References["ActionToggle_2"].Parent = nil
			do
				References["TextLabel_11"].FontFace = Helpers.OptionFonts.Idle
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
						References["ImageButton_6"].ImageContent = Content.fromUri(ResolveAsset("rbxassetid://78369572108119"))
						References["ImageButton_6"].ImageColor3 = Theme.Ink(Color3.fromRGB(255, 255, 255))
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
						References["UIStroke_11"].Color = Theme.Ink(Color3.fromRGB(255, 255, 255))
						References["UIStroke_11"].Thickness = 2
						References["UIStroke_11"].Transparency = 0.8999999761581421
						References["UIStroke_11"].Parent = References["Frame_8"] -- StarterGui.ScreenGui.CanvasGroup.Page.ScrollingFrame.SectionFrame.Actions.ActionDropdown2.ScrollingFrame.ActionToggle.InputBox.Frame.UIStroke
					end
				end
			end
		end

		-- Soft list row (same look as CreateMiniDropdown): the whole row is the button, the old
		-- checkbox frame becomes the check on the right, and names truncate instead of shrinking.
		do
			local Hit = References["InputBox_8"]
			Hit.AnchorPoint = Vector2.new(0, 0.5)
			Hit.Position = UDim2.new(0, 0, 0.5, 0)
			Hit.Size = UDim2.new(1, 0, 1, 0)
			Hit.AutoButtonColor = false
			Hit.BackgroundColor3 = Theme.Ink(Color3.new(1, 1, 1))
			Hit.BackgroundTransparency = 1

			local Corner = Instance.new("UICorner")
			Corner.CornerRadius = UDim.new(0, 9)
			Corner.Parent = Hit

			local RowStroke = Instance.new("UIStroke")
			RowStroke.Name = "SoftStroke"
			RowStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			RowStroke.BorderStrokePosition = Enum.BorderStrokePosition.Inner
			RowStroke.Color = Theme.Ink(Color3.new(1, 1, 1))
			RowStroke.Transparency = 1
			RowStroke.Parent = Hit
			References["SoftStroke"] = RowStroke

			local Check = References["Frame_8"]
			Check.AnchorPoint = Vector2.new(1, 0.5)
			Check.Position = UDim2.new(1, -10, 0.5, 0)
			Check.Size = UDim2.fromOffset(14, 14)
			Check.SizeConstraint = Enum.SizeConstraint.RelativeXY
			Check.BackgroundTransparency = 1
			Check.Visible = false
			References["UIStroke_11"].Enabled = false
			References["ImageButton_6"].Visible = false

			local Bars = {}

			for BarIndex = 1, 2 do
				local Bar = Instance.new("Frame")
				Bar.Name = "Tick"
				Bar.BorderSizePixel = 0
				Bar.AnchorPoint = Vector2.new(0, 0)
				Bar.BackgroundColor3 = AccentSecond()
				Bar.Size = BarIndex == 1 and UDim2.fromOffset(6, 2) or UDim2.fromOffset(11, 2)
				Bar.Position = BarIndex == 1 and UDim2.fromOffset(1, 8) or UDim2.fromOffset(3, 6)
				Bar.Rotation = BarIndex == 1 and 45 or -50
				Bar.ZIndex = 3
				Bar.Parent = Check
				Bars[BarIndex] = Bar
			end

			References["CheckBars"] = Bars

			local Name = References["TextLabel_11"]
			Name.Position = UDim2.new(0, 11, 0.5, 0)
			Name.Size = UDim2.new(1, -40, 0, 16)
			Name.TextScaled = false
			Name.TextWrapped = false
			Name.TextTruncate = Enum.TextTruncate.AtEnd
			Name.TextSize = 16
			Name.ZIndex = 2
		end

		local NameLabel = References["TextLabel_11"]
		local NameSize = NameLabel.Size
		local NameLeft = 11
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

		local MeasureText = function(text, rich, size)
			if text == "" then
				return 0
			end

			local Ok, Bounds = pcall(function()
				local Params = Instance.new("GetTextBoundsParams")

				Params.Font = NameLabel.FontFace
				Params.Size = size or 14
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
			NameLabel.TextScaled = false
			NameLabel.TextWrapped = false
			NameLabel.TextTruncate = Enum.TextTruncate.AtEnd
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
			local NameNatural = MeasureText(NameLabel.Text, true, NameLabel.TextSize)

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
	
		FrameTweenObject.UpdateProperty({
			BackgroundColor3 = true;
			BackgroundTransparency = true;
		})
	
		local Hovered = false
		local OptionFontIdle = Helpers.OptionFonts.Idle
		local OptionFontChosen = Helpers.OptionFonts.Chosen
		-- true while the row is being built: its first look is set straight, not tweened
		local Building = true

		-- idle rows have no fill; hover is a faint white wash; the chosen row is a red glass wash with a check
		local PaintOption = function()
			local On = config.State == true
			local Accent = AccentColor()
			local Lit = On or Hovered
			local Hit = References["InputBox_8"]

			Hit.BackgroundColor3 = On and Accent or Theme.Ink(Color3.new(1, 1, 1))

			if Building then
				Hit.BackgroundTransparency = On and 0.83 or 1
			else
				SmoothTween(Hit, EaseFast, { BackgroundTransparency = On and 0.83 or (Hovered and 0.945 or 1) })
			end

			References["SoftStroke"].Color = Accent
			References["SoftStroke"].Transparency = On and 0.72 or 1
			References["Frame_8"].Visible = On

			for _, Bar in References["CheckBars"] do
				Bar.BackgroundColor3 = Accent:Lerp(Theme.Ink(Color3.new(1, 1, 1)), 0.35)
			end

			NameLabel.FontFace = On and OptionFontChosen or OptionFontIdle
			NameLabel.TextColor3 = On and Theme.Ink(Color3.new(1, 1, 1)) or (Lit and Theme.GetPalette().Text or Theme.Ink(Color3.fromRGB(255, 240, 240)))
			NameLabel.TextTransparency = Lit and 0 or 0.32
			SuffixLabel.TextColor3 = On and Theme.Ink(Color3.new(1, 1, 1)) or Theme.GetPalette().Muted
		end

		Object.Signals[#Object.Signals + 1] = References["InputBox_8"].MouseEnter:Connect(function()
			Hovered = not Object.ParentObject.config.Locked
			PaintOption()
		end)

		Object.Signals[#Object.Signals + 1] = References["InputBox_8"].MouseLeave:Connect(function()
			Hovered = false
			PaintOption()
		end)

		Helpers.OptionCull.OnUnmount(References["ActionToggle_2"], function()
			if Hovered then
				Hovered = false
				PaintOption()
			end
		end)

		PaintOption()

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
				-- counted once per option, not on every UpdateState while it is on
				if not Object.AddedOptionsEnabled then
					Object.AddedOptionsEnabled = true
					Object.ParentObject.OptionsEnabled += 1
				end
	
				Object.ParentObject.ConfigOptions[config.Text] = true
	
				PaintOption()
			else
				if Object.AddedOptionsEnabled then
					Object.AddedOptionsEnabled = false
	
					Object.ParentObject.OptionsEnabled -= 1
				end
	
				Object.ParentObject.ConfigOptions[config.Text] = false
	
				PaintOption()
			end
	
			if Object.ParentObject.OptionsEnabled > 0 then
				Object.ParentObject.References["TextLabel_13"].Text = "Unselect All"
			else
				Object.ParentObject.References["TextLabel_13"].Text = "Select All"
			end

			if Object.ParentObject.SaveReady then
				Persist.Remember(Persist.ControlId(Object.ParentObject.config), Persist.ChoiceValue(Object.ParentObject.config, Object.ParentObject.ConfigOptions))
			end
		end

		ThemeListenFor(Object, function()
			local Palette = Theme.GetPalette()

			Object.ParentObject.References["TextBox_2"].PlaceholderColor3 = Palette.Muted
			PaintOption()
		end)
	
		Object.CleanUp = function(self)
			if not Object.ParentDestroying then
				config.State = false

				Object:UpdateState()
			end
	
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

			if not Object.ParentDestroying then
				Object.ParentObject.MarkOptionsDirty(Object, "remove")
				task.spawn(config.Callback or NoCallback, config.Text, nil, Object.ParentObject.ConfigOptions)
			end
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

		-- spawned: an erroring callback must not kill the build thread that is creating the rows
		if config.State and not Object.ParentObject.config.MultiSelect and config.Callback then
			task.spawn(config.Callback, config.Text, true, Object.ParentObject.ConfigOptions)
		end
	
		for _, signal in {ClickEvent(References["InputBox_8"], function()
			if Object.ParentObject.config.Locked then
				return
			end
	
			config.State = not config.State
	
			if not Object.ParentObject.config.MultiSelect and config.State then
				Object:UpdateAllState(false, true)
			end
			
			Object:UpdateState()
	
			Object.ParentObject:ResortOptions()

			task.spawn(config.Callback or NoCallback, config.Text, config.State, Object.ParentObject.ConfigOptions)
		end)} do
			Object.Signals[#Object.Signals + 1] = signal
		end
	
		-- A new row starts unlocked, so only a locked dropdown has anything to apply. The full
		-- UpdateLockState went over every row built so far, once per new row.
		if Object.ParentObject.UpdateLockState and Object.ParentObject.config.Locked == true then
			Object.ParentObject:UpdateLockState()
		end

		Building = false
		Object.ParentObject.MarkOptionsDirty(Object, "add")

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

		-- every listed mode needs a key: SelectMode and the saved-choice restore only walk existing
		-- keys, so a mode missing from a host's saved map could never be picked or restored
		if type(config.Modes) == "table" then
			for _, modeName in config.Modes do
				if config.Options[modeName] == nil then
					config.Options[modeName] = false
				end
			end
		end

		Persist.ApplySavedChoice(config)
	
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
		Object.Offset = Rows.ActionRowHeight
	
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
			References["ActionMode"].LayoutOrder = Rows.ResolveActionsLayoutOrder(Object, config, Parent)
			References["ActionMode"].ClipsDescendants = true
			References["ActionMode"].Size = UDim2.new(1, 0, 0, Rows.ActionRowHeight)
			References["ActionMode"].ZIndex = 2
			References["ActionMode"].Name = "ActionMode"
			References["ActionMode"].Parent = Parent
	
			TitleLabel = Instance.new("TextLabel")
			TitleLabel.BackgroundColor3 = Theme.Ink(Color3.fromRGB(255, 255, 255))
			TitleLabel.BackgroundTransparency = 1
			TitleLabel.BorderColor3 = Color3.fromRGB(0, 0, 0)
			TitleLabel.BorderSizePixel = 0
			TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
			TitleLabel.ZIndex = 1
			TitleLabel.Parent = References["ActionMode"]
	
			local Variant = config.Variant == "Solid" and "Solid" or "Glass"
			local SegmentGap = 2
			local StripPad = 3

			local ModeStrip = Instance.new("Frame")
			ModeStrip.Name = "ModeStrip"
			ModeStrip.AnchorPoint = Vector2.new(1, 0.5)
			ModeStrip.BackgroundColor3 = Color3.new(0, 0, 0)
			ModeStrip.BackgroundTransparency = 0.8
			ModeStrip.BorderSizePixel = 0
			ModeStrip.Position = UDim2.new(1, -Rows.ActionRowTitleRightInset, 0.5, 0)
			ModeStrip.Size = UDim2.fromOffset(0, Rows.ActionRowModeSegmentHeight + StripPad * 2)
			ModeStrip.ZIndex = 3
			ModeStrip.Parent = References["ActionMode"]

			local ModeStripCorner = Instance.new("UICorner")
			ModeStripCorner.CornerRadius = UDim.new(0, 11)
			ModeStripCorner.Parent = ModeStrip

			local ModeStripStroke = Instance.new("UIStroke")
			ModeStripStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			ModeStripStroke.Color = Theme.Ink(Color3.new(1, 1, 1))
			ModeStripStroke.Transparency = 0.92
			ModeStripStroke.Thickness = 1
			ModeStripStroke.Parent = ModeStrip

			-- One thumb slides under the chosen segment.
			local Thumb = Instance.new("Frame")
			Thumb.Name = "Thumb"
			Thumb.Active = false
			Thumb.AnchorPoint = Vector2.new(0, 0.5)
			Thumb.BackgroundColor3 = AccentColor()
			Thumb.BackgroundTransparency = 0.78
			Thumb.BorderSizePixel = 0
			Thumb.Position = UDim2.new(0, StripPad, 0.5, 0)
			Thumb.Size = UDim2.fromOffset(0, Rows.ActionRowModeSegmentHeight)
			Thumb.Visible = false
			Thumb.ZIndex = 1
			Thumb.Parent = ModeStrip

			local ThumbCorner = Instance.new("UICorner")
			ThumbCorner.CornerRadius = UDim.new(0, 8)
			ThumbCorner.Parent = Thumb

			local ThumbStroke = Instance.new("UIStroke")
			ThumbStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			ThumbStroke.Thickness = 1
			ThumbStroke.Parent = Thumb

			local ThumbGradient = Instance.new("UIGradient")
			ThumbGradient.Rotation = Variant == "Solid" and 18 or 90
			ThumbGradient.Parent = Thumb

			local ThumbSheen = Instance.new("Frame")
			ThumbSheen.Name = "Sheen"
			ThumbSheen.Active = false
			ThumbSheen.BackgroundColor3 = Theme.Ink(Color3.new(1, 1, 1))
			ThumbSheen.BackgroundTransparency = 0.72
			ThumbSheen.BorderSizePixel = 0
			ThumbSheen.Position = UDim2.fromOffset(7, 0)
			ThumbSheen.Size = UDim2.new(1, -14, 0, 1)
			ThumbSheen.ZIndex = 1
			ThumbSheen.Parent = Thumb

			local ThumbPlaced = false

			local MeasureSegment = function(name)
				local Plain = string.gsub(name, "<.->", "")
				local Ok, Width = pcall(function()
					return TextService:GetTextSize(Plain, 17, Enum.Font.Nunito, Vector2.new(2000, 24)).X
				end)

				if not Ok or type(Width) ~= "number" then
					Width = #Plain * 8
				end

				return math.max(math.ceil(Width * 1.1) + 26, 52)
			end

			local EstimateModeStripWidth = function()
				local Total = StripPad * 2

				for index = 1, #ModeOrder do
					Total += MeasureSegment(ModeOrder[index])

					if index < #ModeOrder then
						Total += SegmentGap
					end
				end

				return Total
			end

			local SyncModeTitleLayout = function()
				local StripWidth = ModeStrip.Size.X.Offset

				if StripWidth < 1 then
					StripWidth = EstimateModeStripWidth()
				end

				Rows.ApplyActionRowTitleLabel(TitleLabel, config.Text or "Mode", Rows.ActionRowTitleRightInset + StripWidth + 4)
			end

			Object.Signals[#Object.Signals + 1] = ModeStrip:GetPropertyChangedSignal("AbsoluteSize"):Connect(SyncModeTitleLayout)

			local PlaceThumb = function(animate)
				local Selected = nil

				for index = 1, #Object.ModeSegments do
					local Segment = Object.ModeSegments[index]

					if config.Options[Segment.Name] == true then
						Selected = Segment
						break
					end
				end

				if not Selected then
					Thumb.Visible = false
					ThumbPlaced = false
					return
				end

				local Target = {
					Position = UDim2.new(0, Selected.X, 0.5, 0),
					Size = UDim2.fromOffset(Selected.Width, Rows.ActionRowModeSegmentHeight),
				}

				if animate and ThumbPlaced then
					SmoothTween(Thumb, TweenInfo.new(0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), Target)
				else
					Thumb.Position = Target.Position
					Thumb.Size = Target.Size
				end

				Thumb.Visible = true
				ThumbPlaced = true
			end

			Object.SelectMode = function(_, modeName)
				-- nil: not a mode of this control (clicking it used to clear every mode)
				if config.Locked or config.Options[modeName] ~= false then
					return
				end

				for optionName in config.Options do
					config.Options[optionName] = optionName == modeName
				end

				Object:UpdateAllSegments()
				Persist.Remember(Persist.ControlId(config), Persist.ChoiceValue(config, config.Options))

				task.spawn(config.Callback or NoCallback, modeName, true, config.Options)
			end

			Object.Get = function()
				return Persist.ChoiceValue(config, config.Options)
			end

			local SegmentFontIdle = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.SemiBold, Enum.FontStyle.Normal)
			local SegmentFontActive = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal)

			Object.UpdateAllSegments = function(_)
				local Palette = Theme.GetPalette()
				local Accent = AccentColor()
				local Glass = Theme.IsGlass()
				local Locked = config.Locked == true

				ModeStripStroke.Color = Glass and Theme.Ink(Color3.new(1, 1, 1)) or Palette.SectionStroke
				ModeStripStroke.Transparency = Glass and 0.92 or 0
				ModeStrip.BackgroundTransparency = Palette.Ink and 0.95 or Glass and 0.8 or 0.7

				if Variant == "Solid" then
					Thumb.BackgroundColor3 = Color3.new(1, 1, 1)
					Thumb.BackgroundTransparency = Locked and 0.55 or 0
					ThumbGradient.Color = AccentGradient()
					ThumbGradient.Transparency = NumberSequence.new(0)
					ThumbStroke.Transparency = 1
					ThumbSheen.BackgroundTransparency = Locked and 0.9 or 0.74
				else
					Thumb.BackgroundColor3 = Accent
					Thumb.BackgroundTransparency = Locked and 0.9 or 0.76
					ThumbGradient.Color = ColorSequence.new(Color3.new(1, 1, 1))
					ThumbGradient.Transparency = NumberSequence.new({
						NumberSequenceKeypoint.new(0, 0),
						NumberSequenceKeypoint.new(1, 0.4),
					})
					ThumbStroke.Color = Accent
					ThumbStroke.Transparency = Locked and 0.82 or 0.45
					ThumbSheen.BackgroundTransparency = Locked and 0.92 or 0.8
				end

				for index = 1, #Object.ModeSegments do
					local Segment = Object.ModeSegments[index]
					local IsSelected = config.Options[Segment.Name] == true

					Segment.Label.FontFace = IsSelected and SegmentFontActive or SegmentFontIdle
					SmoothTween(Segment.Label, EaseSmooth, {
						TextColor3 = IsSelected and (Variant == "Solid" and Theme.OnAccent() or Theme.Ink(Color3.new(1, 1, 1))) or Theme.Ink(Color3.fromRGB(255, 240, 240)),
						TextTransparency = IsSelected and 0 or 0.38,
					})

					if IsSelected then
						SmoothTween(Segment.Button, EaseFast, { BackgroundTransparency = 1 })
					end
				end

				PlaceThumb(true)
			end

			ThemeListenFor(Object, function()
				Object:UpdateAllSegments()
			end)

			local CursorX = StripPad

			for order = 1, #ModeOrder do
				local ModeName = ModeOrder[order]
				local Width = MeasureSegment(ModeName)

				local SegmentButton = Instance.new("ImageButton")
				SegmentButton.AutoButtonColor = false
				SegmentButton.ImageTransparency = 1
				SegmentButton.AnchorPoint = Vector2.new(0, 0.5)
				SegmentButton.BackgroundColor3 = Theme.Ink(Color3.new(1, 1, 1))
				SegmentButton.BackgroundTransparency = 1
				SegmentButton.BorderSizePixel = 0
				SegmentButton.LayoutOrder = order
				SegmentButton.Position = UDim2.new(0, CursorX, 0.5, 0)
				SegmentButton.Size = UDim2.fromOffset(Width, Rows.ActionRowModeSegmentHeight)
				SegmentButton.ZIndex = 2
				SegmentButton.Name = ModeName
				SegmentButton.Parent = ModeStrip

				local SegmentCorner = Instance.new("UICorner")
				SegmentCorner.CornerRadius = UDim.new(0, 8)
				SegmentCorner.Parent = SegmentButton

				local SegmentStroke = Instance.new("UIStroke")
				SegmentStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
				SegmentStroke.Color = Theme.Ink(Color3.new(1, 1, 1))
				SegmentStroke.Thickness = 1
				SegmentStroke.Transparency = 1
				SegmentStroke.Parent = SegmentButton

				local SegmentLabel = Instance.new("TextLabel")
				SegmentLabel.FontFace = SegmentFontIdle
				SegmentLabel.Text = ModeName
				SegmentLabel.RichText = true
				SegmentLabel.TextColor3 = Theme.Ink(Color3.fromRGB(255, 240, 240))
				SegmentLabel.TextTransparency = 0.38
				SegmentLabel.TextScaled = false
				SegmentLabel.TextSize = 17
				SegmentLabel.TextWrapped = false
				SegmentLabel.TextXAlignment = Enum.TextXAlignment.Center
				SegmentLabel.AnchorPoint = Vector2.new(0.5, 0.5)
				SegmentLabel.BackgroundTransparency = 1
				SegmentLabel.BorderSizePixel = 0
				SegmentLabel.Position = UDim2.fromScale(0.5, 0.5)
				SegmentLabel.Size = UDim2.fromScale(1, 1)
				SegmentLabel.ZIndex = 3
				SegmentLabel.Parent = SegmentButton

				Object.ModeSegments[#Object.ModeSegments + 1] = {
					Name = ModeName,
					Button = SegmentButton,
					Label = SegmentLabel,
					Stroke = SegmentStroke,
					X = CursorX,
					Width = Width,
				}

				CursorX += Width + SegmentGap

				Object.Signals[#Object.Signals + 1] = SegmentButton.MouseEnter:Connect(function()
					if config.Locked or config.Options[ModeName] == true then
						return
					end

					SmoothTween(SegmentButton, EaseFast, { BackgroundTransparency = 0.95 })
					SmoothTween(SegmentLabel, EaseFast, { TextColor3 = Theme.GetPalette().Text, TextTransparency = 0 })
				end)

				Object.Signals[#Object.Signals + 1] = SegmentButton.MouseLeave:Connect(function()
					SmoothTween(SegmentButton, EaseFast, { BackgroundTransparency = 1 })

					if config.Options[ModeName] == true then
						return
					end

					SmoothTween(SegmentLabel, EaseFast, { TextColor3 = Theme.Ink(Color3.fromRGB(255, 240, 240)), TextTransparency = 0.38 })
				end)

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

			ModeStrip.Size = UDim2.fromOffset(CursorX - SegmentGap + StripPad, Rows.ActionRowModeSegmentHeight + StripPad * 2)

			task.defer(SyncModeTitleLayout)
	
			Rows.AttachActionLock(Object, config, TitleLabel, function()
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
	
		Rows.AttachActionRowDescription(Object, References[1], TitleLabel, config)
		Helpers.BindOwnHoverDescription(self, References[1], config)
		self:AddAction(References[1])
	
		return Object
	end

	Helpers.OpenMiniDropdown = nil

	-- The open mini dropdown's list lives on the overlay gui, outside the window, so hiding the
	-- window alone leaves it floating over the game. Window.Minimize closes it through this.
	Library.CloseOpenMiniDropdown = function()
		if Helpers.OpenMiniDropdown and Helpers.OpenMiniDropdown.CloseMenu then
			Helpers.OpenMiniDropdown:CloseMenu()
		end
	end

	Library.CreateMiniDropdown = function(self, config)
		config = config or {}

		if config.Options == nil then
			config.Options = config.Default or {}
		end

		Persist.ApplySavedChoice(config)

		local Object = setmetatable({ config = config }, self)
		Object.__index = Object

		table.insert(self.Actions, Object)

		local Parent = self.References["Actions"]
		local LabelObject = self
		local OptionHeight = 34
		local OptionGap = 2
		local MenuPad = 12
		local MenuTargetHeight = OptionHeight + MenuPad
		local MaxHeight = config.MaxDropdownHeight or (OptionHeight * 7 + OptionGap * 6 + MenuPad)

		Object.ParentObject = self
		Object.Signals = {}
		Object.Threads = {}
		Object.Rows = {}
		Object.OptionSuffixes = {}
		Object.Offset = Rows.ActionRowHeight

		if type(config.Suffixes) == "table" then
			for option, suffix in next, config.Suffixes do
				if type(option) == "string" and type(suffix) == "string" and suffix ~= "" then
					Object.OptionSuffixes[option] = suffix
				end
			end
		end

		if type(config.StateKey) == "string" then
			if config.MultiSelect then
				local Saved = Persist.StateGet(config.StateKey, "SelectedOptions")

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
				local Saved = Persist.StateGet(config.StateKey, "SelectedOption")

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
		Row.LayoutOrder = Rows.ResolveActionsLayoutOrder(Object, config, Parent)
		Row.Size = UDim2.new(1, 0, 0, Rows.ActionRowHeight)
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
		Chip.BackgroundColor3 = Theme.Ink(Color3.new(1, 1, 1))
		Chip.BackgroundTransparency = 0.93
		Chip.BorderSizePixel = 0
		Chip.Position = UDim2.new(1, -Rows.ActionRowTitleRightInset, 0.5, 0)
		Chip.Size = UDim2.fromOffset(config.ControlWidth or Rows.ActionRowFieldControlWidth, 34)
		Chip.ZIndex = 3
		Chip.Parent = Row

		local ChipCorner = Instance.new("UICorner")
		ChipCorner.CornerRadius = UDim.new(0, 10)
		ChipCorner.Parent = Chip

		local ChipStroke = Instance.new("UIStroke")
		ChipStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		ChipStroke.Color = Theme.Ink(Color3.new(1, 1, 1))
		ChipStroke.Thickness = 1
		ChipStroke.Transparency = 0.93
		ChipStroke.Parent = Chip

		local ChipLabel = Instance.new("TextLabel")
		ChipLabel.Name = "Caption"
		ChipLabel.BackgroundTransparency = 1
		ChipLabel.FontFace = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.SemiBold, Enum.FontStyle.Normal)
		ChipLabel.TextSize = 18
		ChipLabel.RichText = true
		ChipLabel.TextColor3 = Theme.GetPalette().Text
		ChipLabel.TextXAlignment = Enum.TextXAlignment.Left
		ChipLabel.TextTruncate = Enum.TextTruncate.AtEnd
		ChipLabel.AnchorPoint = Vector2.new(0, 0.5)
		ChipLabel.Position = UDim2.new(0, 13, 0.5, 0)
		ChipLabel.Size = UDim2.new(1, -38, 0, 20)
		ChipLabel.ZIndex = 4
		ChipLabel.Parent = Chip

		local Glyph = Instance.new("Frame")
		Glyph.Name = "Glyph"
		Glyph.BackgroundTransparency = 1
		Glyph.BorderSizePixel = 0
		Glyph.AnchorPoint = Vector2.new(1, 0.5)
		Glyph.Position = UDim2.new(1, -10, 0.5, 0)
		Glyph.Size = UDim2.fromOffset(16, 16)
		Glyph.ZIndex = 4
		Glyph.Parent = Chip

		local Bars = {}

		for index = 1, 2 do
			local Bar = Instance.new("Frame")
			Bar.BackgroundColor3 = Theme.Ink(Color3.fromRGB(255, 240, 240))
			Bar.BackgroundTransparency = 0.38
			Bar.BorderSizePixel = 0
			Bar.AnchorPoint = Vector2.new(0.5, 0.5)
			Bar.Size = UDim2.fromOffset(6.5, 2)
			Bar.Position = UDim2.new(0, index == 1 and 5.8 or 10.2, 0.5, 0)
			Bar.Rotation = index == 1 and 45 or -45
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
		Menu.BackgroundColor3 = Theme.GetPalette().Popover or Theme.GetPalette().Navigation
		Menu.BackgroundTransparency = 0.05
		Menu.BorderSizePixel = 0
		Menu.ClipsDescendants = true
		Menu.Position = UDim2.fromOffset(0, 0)
		Menu.Size = UDim2.fromOffset(Rows.ActionRowFieldControlWidth, OptionHeight + MenuPad)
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

		-- Glass: the world behind the sheet is blurred with the same Acrylic plates as the window,
		-- with a soft accent wash in the top-left corner. Roblox cannot blur GUI under the sheet,
		-- so the fill stays near-solid (0.06 with blur, 0.03 without) and the window never shows through.
		local MenuBlur = Helpers.Acrylic.Attach(Menu, function()
			return 14
		end)

		local MenuTint = Instance.new("Frame")
		MenuTint.Name = "Tint"
		MenuTint.Active = false
		MenuTint.BackgroundColor3 = AccentColor()
		MenuTint.BorderSizePixel = 0
		MenuTint.Size = UDim2.fromScale(1, 1)
		MenuTint.ZIndex = 5
		MenuTint.Parent = Menu

		local MenuTintCorner = Instance.new("UICorner")
		MenuTintCorner.CornerRadius = UDim.new(0, 14)
		MenuTintCorner.Parent = MenuTint

		local MenuTintGradient = Instance.new("UIGradient")
		MenuTintGradient.Rotation = 35
		MenuTintGradient.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.84),
			NumberSequenceKeypoint.new(0.55, 1),
			NumberSequenceKeypoint.new(1, 1),
		})
		MenuTintGradient.Parent = MenuTint

		local MenuCorner = Instance.new("UICorner")
		MenuCorner.CornerRadius = UDim.new(0, 14)
		MenuCorner.Parent = Menu

		local MenuStroke = Instance.new("UIStroke")
		MenuStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		MenuStroke.Color = Theme.Ink(Color3.new(1, 1, 1))
		MenuStroke.Transparency = 0.90
		MenuStroke.Thickness = 1
		MenuStroke.Parent = Menu

		local HeaderHeight = 32

		local MenuHeader = Instance.new("TextLabel")
		MenuHeader.Name = "Header"
		MenuHeader.BackgroundTransparency = 1
		MenuHeader.FontFace = ChipLabel.FontFace
		MenuHeader.Text = config.Text or "Dropdown"
		MenuHeader.RichText = true
		MenuHeader.TextSize = 15
		MenuHeader.TextColor3 = Theme.GetPalette().Muted
		MenuHeader.TextXAlignment = Enum.TextXAlignment.Left
		MenuHeader.TextTruncate = Enum.TextTruncate.AtEnd
		MenuHeader.Position = UDim2.new(0, 12, 0, 6)
		MenuHeader.Size = UDim2.new(1, -24, 0, 18)
		MenuHeader.ZIndex = 7
		MenuHeader.Parent = Menu

		local MenuSearch = Instance.new("TextBox")
		MenuSearch.Name = "Search"
		MenuSearch.BackgroundTransparency = 1
		MenuSearch.BorderSizePixel = 0
		MenuSearch.ClearTextOnFocus = false
		MenuSearch.FontFace = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.SemiBold, Enum.FontStyle.Normal)
		MenuSearch.PlaceholderText = "Search..."
		MenuSearch.Text = ""
		MenuSearch.TextSize = 15
		MenuSearch.TextXAlignment = Enum.TextXAlignment.Left
		MenuSearch.TextTruncate = Enum.TextTruncate.AtEnd
		MenuSearch.Position = UDim2.new(0, 36, 0, 5)
		MenuSearch.Size = UDim2.new(1, -50, 0, 28)
		MenuSearch.Visible = false
		MenuSearch.ZIndex = 7
		MenuSearch.Parent = Menu

		local MenuSearchIcon = Instance.new("ImageLabel")
		MenuSearchIcon.Name = "SearchIcon"
		MenuSearchIcon.BackgroundTransparency = 1
		MenuSearchIcon.Image = MenuIcons.Search
		MenuSearchIcon.AnchorPoint = Vector2.new(0, 0.5)
		MenuSearchIcon.Position = UDim2.new(0, 15, 0, 19)
		MenuSearchIcon.Size = UDim2.fromOffset(14, 14)
		MenuSearchIcon.Visible = false
		MenuSearchIcon.ZIndex = 7
		MenuSearchIcon.Parent = Menu

		-- Kept for scripts that look it up; the soft list uses a flat search bar, so it stays hidden.
		local MenuSearchPill = Instance.new("Frame")
		MenuSearchPill.Name = "SearchPill"
		MenuSearchPill.BackgroundColor3 = Theme.Ink(Color3.new(1, 1, 1))
		MenuSearchPill.BackgroundTransparency = 0.95
		MenuSearchPill.BorderSizePixel = 0
		MenuSearchPill.Position = UDim2.new(0, 8, 0, 8)
		MenuSearchPill.Size = UDim2.new(1, -16, 0, 30)
		MenuSearchPill.Visible = false
		MenuSearchPill.ZIndex = 6
		MenuSearchPill.Parent = Menu

		local MenuSearchPillCorner = Instance.new("UICorner")
		MenuSearchPillCorner.CornerRadius = UDim.new(1, 0)
		MenuSearchPillCorner.Parent = MenuSearchPill

		local MenuSearchPillStroke = Instance.new("UIStroke")
		MenuSearchPillStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		MenuSearchPillStroke.Color = Theme.Ink(Color3.new(1, 1, 1))
		MenuSearchPillStroke.Transparency = 0.93
		MenuSearchPillStroke.Parent = MenuSearchPill

		local MenuDivider = Instance.new("Frame")
		MenuDivider.Name = "Divider"
		MenuDivider.BackgroundColor3 = Theme.Ink(Color3.new(1, 1, 1))
		MenuDivider.BackgroundTransparency = 0.93
		MenuDivider.BorderSizePixel = 0
		MenuDivider.Size = UDim2.new(1, 0, 0, 1)
		MenuDivider.ZIndex = 7
		MenuDivider.Parent = Menu


		local Scroll = Instance.new("ScrollingFrame")
		Scroll.Name = "Options"
		Scroll.BackgroundTransparency = 1
		Scroll.BorderSizePixel = 0
		Scroll.Position = UDim2.new(0, 0, 0, HeaderHeight)
		Scroll.Size = UDim2.new(1, 0, 1, -HeaderHeight)
		Scroll.CanvasSize = UDim2.new()
		Scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
		Scroll.ScrollBarThickness = 3
		Scroll.ScrollBarImageTransparency = 0.72
		Scroll.VerticalScrollBarInset = Enum.ScrollBarInset.None
		Scroll.ScrollBarImageColor3 = Theme.Ink(Color3.new(1, 1, 1))
		Scroll.ScrollingDirection = Enum.ScrollingDirection.Y
		Scroll.Active = true
		Scroll.ZIndex = 6
		Scroll.Parent = Menu

		local ScrollPad = Instance.new("UIPadding")
		ScrollPad.PaddingTop = UDim.new(0, 6)
		ScrollPad.PaddingBottom = UDim.new(0, 6)
		ScrollPad.PaddingLeft = UDim.new(0, 6)
		ScrollPad.PaddingRight = UDim.new(0, 6)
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
				return TextService:GetTextSize(Plain, 17, Enum.Font.Nunito, Vector2.new(2000, 24)).X
			end)

			if Ok and type(Width) == "number" then
				return math.ceil(Width * 1.1) + 2
			end

			return #text * 9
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

			if config.AllText and Count == #Names then
				return config.AllText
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
			Rows.ApplyActionRowTitleLabel(TitleLabel, config.Text or "Dropdown", Rows.ActionRowTitleRightInset + Chip.Size.X.Offset + 8)
			TitleLabel.TextColor3 = Theme.GetPalette().Text
		end

		local PaintChip = function()
			local Caption = ChipCaption()

			ChipLabel.Text = Caption
			if Caption == "None" then
				ChipLabel.TextColor3 = Theme.Ink(Color3.fromRGB(255, 235, 235))
				ChipLabel.TextTransparency = 0.62
			else
				ChipLabel.TextColor3 = Theme.GetPalette().Text
				ChipLabel.TextTransparency = 0
			end
			Chip.Size = UDim2.fromOffset(config.ControlWidth or Rows.ActionRowFieldControlWidth, 34)
			SyncTitle()
		end

		local OptFontIdle = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.SemiBold, Enum.FontStyle.Normal)
		local OptFontSel = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal)

		local ApplyTheme = function()
			local Palette = Theme.GetPalette()

			local Accent = AccentColor()

			Chip.BackgroundColor3 = Theme.Ink(Color3.new(1, 1, 1))
			Chip.BackgroundTransparency = Menu.Visible and 0.90 or 0.93
			ChipStroke.Color = Theme.Ink(Color3.new(1, 1, 1))
			ChipStroke.Transparency = Menu.Visible and 0.86 or 0.93
			Menu.BackgroundColor3 = Palette.Popover:Lerp(Palette.Control, 0.5)
			Menu.BackgroundTransparency = Theme.GetBlur() and 0.06 or 0.03
			MenuBlur.SetEnabled(Menu.Visible and Theme.GetBlur())
			MenuTint.BackgroundColor3 = Accent
			MenuStroke.Color = Theme.Ink(Color3.new(1, 1, 1))
			MenuStroke.Transparency = 0.90
			MenuHeader.TextColor3 = Theme.Ink(Color3.fromRGB(255, 235, 235))
			MenuHeader.TextTransparency = 0.60
			MenuSearch.TextColor3 = Palette.Text
			MenuSearch.PlaceholderColor3 = Color3.fromRGB(165, 148, 152)
			MenuSearchIcon.ImageColor3 = Theme.Ink(Color3.fromRGB(255, 235, 235))
			MenuSearchIcon.ImageTransparency = 0.60
			TitleLabel.TextColor3 = Palette.Text
			if ChipLabel.Text == "None" then
				ChipLabel.TextColor3 = Theme.Ink(Color3.fromRGB(255, 235, 235))
				ChipLabel.TextTransparency = 0.62
			else
				ChipLabel.TextColor3 = Palette.Text
				ChipLabel.TextTransparency = 0
			end
			Scroll.ScrollBarImageColor3 = Theme.Ink(Color3.new(1, 1, 1))
			SmoothTween(Glyph, EaseSmooth, { Rotation = Menu.Visible and 180 or 0 })

			for index = 1, #Bars do
				Bars[index].BackgroundColor3 = Theme.Ink(Color3.fromRGB(255, 240, 240))
				Bars[index].BackgroundTransparency = Menu.Visible and 0.15 or 0.38
			end

			for index = 1, #Object.Rows do
				local Entry = Object.Rows[index]
				local Selected = config.Options[Entry.Name] == true
				local Filled = Selected and not config.MultiSelect

				-- Soft list: idle rows have no fill or outline; the chosen row is a red glass wash.
				Entry.Button.BackgroundColor3 = Filled and Accent or Theme.Ink(Color3.new(1, 1, 1))
				Entry.Button.BackgroundTransparency = Filled and 0.83 or (Entry.Hovered and 0.945 or 1)

				if Entry.Stroke then
					Entry.Stroke.Color = Accent
					Entry.Stroke.Transparency = Filled and 0.72 or 1
				end

				Entry.NameLabel.Position = UDim2.new(0, 11, 0.5, 0)

				if Entry.SuffixLabel and Entry.NameWidth then
					Entry.SuffixLabel.Position = UDim2.new(0, 11 + Entry.NameWidth + 8, 0.5, 0)
				end
				Entry.NameLabel.FontFace = Selected and OptFontSel or OptFontIdle
				Entry.NameLabel.TextColor3 = Selected and Theme.Ink(Color3.fromRGB(255, 255, 255)) or Theme.Ink(Color3.fromRGB(255, 240, 240))
				Entry.NameLabel.TextTransparency = Selected and 0 or 0.32

				if Entry.PaintBox then
					Entry.PaintBox(Selected, Entry.Hovered, Accent)
				else
					Entry.Check.Visible = Selected

					for _, Stroke in Entry.Check:GetChildren() do
						if Stroke:IsA("Frame") then
							Stroke.BackgroundColor3 = Accent:Lerp(Theme.Ink(Color3.new(1, 1, 1)), 0.35)
						end
					end
				end

				if Entry.SuffixLabel then
					Entry.SuffixLabel.TextColor3 = Selected and Theme.Ink(Color3.fromRGB(255, 255, 255)) or Palette.Muted
				end
			end
		end

		local FitMenu = function(names)
			local Width = Chip.Size.X.Offset

			for index = 1, #names do
				local Name = names[index]
				local Suffix = SuffixFor(Name)
				local TextWidth = Measure(Name) + 52

				if Suffix then
					TextWidth += Measure(Suffix) + 12
				end

				if TextWidth > Width then
					Width = TextWidth
				end
			end

			Width = config.ControlWidth and math.clamp(Width, config.ControlWidth, 290) or math.clamp(Width + 14, Rows.ActionRowFieldControlWidth, 290)

			local Count = #names
			local Searchable = Count >= 5
			local Titled = not Searchable and config.Text ~= ""
			HeaderHeight = Searchable and 38 or (Titled and 30 or 0)
			MenuHeader.Visible = Titled
			MenuSearch.Visible = Searchable
			MenuSearchIcon.Visible = Searchable
			MenuSearchPill.Visible = false
			MenuDivider.Visible = HeaderHeight > 0
			MenuDivider.Position = UDim2.new(0, 0, 0, HeaderHeight - 1)
			Scroll.Position = UDim2.new(0, 0, 0, HeaderHeight)
			Scroll.Size = UDim2.new(1, 0, 1, -HeaderHeight)

			local Content = MenuPad + Count * OptionHeight + math.max(Count - 1, 0) * OptionGap
			local ListHeight = math.min(math.max(Content, OptionHeight + MenuPad), MaxHeight)
			local Height = HeaderHeight + ListHeight

			MenuTargetHeight = Height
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
					Persist.StateSet(config.StateKey, "SelectedOption", name)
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

			Persist.StateSet(config.StateKey, "SelectedOptions", Selected)
		end

		local Fire = function(name, enabled)
			WriteSelection(name, enabled)

			if config.Callback then
				task.spawn(config.Callback or NoCallback, name, enabled, config.Options)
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
			local Gap = 6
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
			MenuBlur.SetEnabled(false)
			MenuSearch.Text = ""
			StopFollow()
			ApplyTheme()

			if Helpers.OpenMiniDropdown == self then
				Helpers.OpenMiniDropdown = nil
			end
		end

		Object.OpenMenu = function(self)
			if config.Locked then
				return
			end

			if Helpers.OpenMiniDropdown and Helpers.OpenMiniDropdown ~= self and Helpers.OpenMiniDropdown.CloseMenu then
				Helpers.OpenMiniDropdown:CloseMenu()
			end

			local TargetW = Menu.Size.X.Offset
			local TargetH = MenuTargetHeight
			if TargetH < 24 then
				TargetH = Menu.Size.Y.Offset
			end

			Menu.Size = UDim2.fromOffset(TargetW, TargetH)
			Menu.Visible = true
			ApplyTheme()
			PlaceMenu()

			local StartH = math.max(24, math.floor(TargetH * 0.84))
			Menu.Size = UDim2.fromOffset(TargetW, StartH)
			Menu.BackgroundTransparency = 0.25
			MenuBlur.SetEnabled(Theme.GetBlur())
			SmoothTween(Menu, EaseSmooth, {
				Size = UDim2.fromOffset(TargetW, TargetH),
				BackgroundTransparency = Theme.GetBlur() and 0.06 or 0.03,
			})

			Helpers.OpenMiniDropdown = self
			StopFollow()
			FollowMenu = RunService.PreRender:Connect(function()
				if not Menu.Visible or not Chip.Parent then
					StopFollow()
					return
				end

				PlaceMenu()
			end)
		end

		Object.Signals[#Object.Signals + 1] = Chip.MouseEnter:Connect(function()
			if config.Locked then
				return
			end
			SmoothTween(Chip, EaseFast, { BackgroundTransparency = 0.89 })
			SmoothTween(ChipStroke, EaseFast, { Transparency = 0.84 })
		end)

		Object.Signals[#Object.Signals + 1] = Chip.MouseLeave:Connect(function()
			SmoothTween(Chip, EaseFast, { BackgroundTransparency = Menu.Visible and 0.90 or 0.93 })
			SmoothTween(ChipStroke, EaseFast, { Transparency = Menu.Visible and 0.86 or 0.93 })
		end)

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
				Button.BackgroundColor3 = Theme.Ink(Color3.new(1, 1, 1))
				Button.BackgroundTransparency = 1
				Button.BorderSizePixel = 0
				Button.LayoutOrder = index
				Button.Size = UDim2.new(1, 0, 0, OptionHeight)
				Button.ZIndex = 7
				Button.Parent = Scroll

				local Corner = Instance.new("UICorner")
				Corner.CornerRadius = UDim.new(0, 9)
				Corner.Parent = Button

				local RowStroke = Instance.new("UIStroke")
				RowStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
				RowStroke.Color = Theme.Ink(Color3.new(1, 1, 1))
				RowStroke.Transparency = 1
				RowStroke.Parent = Button

				local Check = Instance.new("Frame")
				Check.Name = "Check"
				Check.BackgroundTransparency = 1
				Check.AnchorPoint = Vector2.new(1, 0.5)
				Check.Position = UDim2.new(1, -10, 0.5, 0)
				Check.Size = UDim2.fromOffset(14, 14)
				Check.Visible = false
				Check.ZIndex = 8
				Check.Parent = Button

				for StrokeIndex = 1, 2 do
					local Stroke = Instance.new("Frame")
					Stroke.BorderSizePixel = 0
					Stroke.AnchorPoint = Vector2.new(0, 0)
					Stroke.BackgroundColor3 = AccentSecond()
					Stroke.Size = StrokeIndex == 1 and UDim2.fromOffset(6, 2) or UDim2.fromOffset(11, 2)
					Stroke.Position = StrokeIndex == 1 and UDim2.fromOffset(1, 8) or UDim2.fromOffset(3, 6)
					Stroke.Rotation = StrokeIndex == 1 and 45 or -50
					Stroke.ZIndex = 8
					Stroke.Parent = Check
				end


				local NameLabel = Instance.new("TextLabel")
				NameLabel.BackgroundTransparency = 1
				NameLabel.FontFace = OptFontIdle
				NameLabel.Text = Name
				NameLabel.RichText = true
				NameLabel.TextSize = 16
				NameLabel.TextXAlignment = Enum.TextXAlignment.Left
				NameLabel.TextTruncate = Enum.TextTruncate.AtEnd
				NameLabel.AnchorPoint = Vector2.new(0, 0.5)
				local NameWidth = Measure(Name)
				local SuffixWidth = Suffix and Measure(Suffix) or 0
				local Inner = math.max(Menu.Size.X.Offset - 58, 48)
				local NameBudget = Inner

				if Suffix then
					NameBudget = math.max(Inner - SuffixWidth - 8, 24)
				end

				NameWidth = math.min(NameWidth, NameBudget)

				NameLabel.Position = UDim2.new(0, 11, 0.5, 0)
				NameLabel.Size = UDim2.fromOffset(NameWidth, 20)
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
					SuffixLabel.Position = UDim2.new(0, 11 + NameWidth + 8, 0.5, 0)
					SuffixLabel.Size = UDim2.fromOffset(math.min(SuffixWidth, math.max(Inner - NameWidth - 8, 24)), 16)
					SuffixLabel.ZIndex = 8
					SuffixLabel.Parent = Button
				end

				Object.Rows[#Object.Rows + 1] = {
					Name = Name,
					Button = Button,
					NameLabel = NameLabel,
					SuffixLabel = SuffixLabel,
					Check = Check,
					Hovered = false,
					PaintBox = config.MultiSelect and Helpers.CheckBox(Button, UDim2.new(1, -7, 0.5, 0), 8) or nil,
					Stroke = RowStroke,
					NameWidth = NameWidth,
				}

				local Entry = Object.Rows[#Object.Rows]

				-- not kept in Object.Signals: they close with the button, and every Rebuild makes new ones
				Button.MouseEnter:Connect(function()
					Entry.Hovered = true

					if config.Locked or (config.Options[Name] == true and not config.MultiSelect) then
						return
					end

					if Entry.PaintBox then
						Entry.PaintBox(config.Options[Name] == true, true, AccentColor())
					end

					Button.BackgroundColor3 = Theme.Ink(Color3.new(1, 1, 1))
					SmoothTween(Button, EaseFast, { BackgroundTransparency = 0.945 })
					SmoothTween(NameLabel, EaseFast, { TextColor3 = Theme.GetPalette().Text, TextTransparency = 0 })
				end)

				Button.MouseLeave:Connect(function()
					Entry.Hovered = false

					if Entry.PaintBox then
						Entry.PaintBox(config.Options[Name] == true, false, AccentColor())
						SmoothTween(Button, EaseFast, { BackgroundTransparency = 1 })
					end

					if config.Options[Name] == true then
						return
					end
					SmoothTween(Button, EaseFast, { BackgroundTransparency = 1 })
					SmoothTween(NameLabel, EaseFast, { TextColor3 = Theme.Ink(Color3.fromRGB(255, 240, 240)), TextTransparency = 0.32 })
				end)

				ClickEvent(Button, function()
					if config.Locked then
						return
					end

					local Enabled = true

					if config.MultiSelect then
						Enabled = config.Options[Name] ~= true
						config.Options[Name] = Enabled
						ApplyTheme()
						PaintChip()
						Persist.Remember(Persist.ControlId(config), Persist.ChoiceValue(config, config.Options))
						Fire(Name, Enabled)
						return
					end

					for option in next, config.Options do
						config.Options[option] = option == Name
					end

					ApplyTheme()
					PaintChip()
					Object:CloseMenu()
					Persist.Remember(Persist.ControlId(config), Persist.ChoiceValue(config, config.Options))
					Fire(Name, true)
				end)
			end

			PaintChip()
			ApplyTheme()
		end

		for _, signal in { MenuSearch:GetPropertyChangedSignal("Text"):Connect(function()
			local Query = string.lower(MenuSearch.Text)

			for index = 1, #Object.Rows do
				local Entry = Object.Rows[index]
				local Plain = string.lower((string.gsub(Entry.Name, "<.->", "")))
				local Suffix = SuffixFor(Entry.Name)
				local Match = Query == "" or string.find(Plain, Query, 1, true) ~= nil

				if not Match and Suffix then
					Match = string.find(string.lower((string.gsub(Suffix, "<.->", ""))), Query, 1, true) ~= nil
				end

				Entry.Button.Visible = Match
			end
		end) } do
			Object.Signals[#Object.Signals + 1] = signal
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
			Persist.Remember(Persist.ControlId(config), Persist.ChoiceValue(config, config.Options))

			if fireCallback == false then
				WriteSelection(optionName, true)
				return
			end

			Fire(optionName, true)
		end

		Object.Get = function()
			return Persist.ChoiceValue(config, config.Options)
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
					local Saved = Persist.StateGet(config.StateKey, "SelectedOptions")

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
					local Saved = Persist.StateGet(config.StateKey, "SelectedOption")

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

			if Helpers.OpenMiniDropdown == Object then
				Helpers.OpenMiniDropdown = nil
			end

			StopFollow()
			MenuBlur.Destroy()

			if Menu.Parent then
				Menu:Destroy()
			end
		end)

		Rows.AttachActionLock(Object, config, nil, function()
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
		Rows.AttachActionRowDescription(Object, Row, TitleLabel, config)
		Helpers.BindOwnHoverDescription(LabelObject, Row, config)
		LabelObject:AddAction(Row)

		return Object
	end

	Helpers.New = function(className, props, parent)
		local Instance_ = Instance.new(className)

		for key, value in next, props do
			Instance_[key] = value
		end

		if parent then
			Instance_.Parent = parent
		end

		return Instance_
	end

	Helpers.Inside = function(gui, x, y)
		local Position, Size = gui.AbsolutePosition, gui.AbsoluteSize

		return x >= Position.X and x <= Position.X + Size.X and y >= Position.Y and y <= Position.Y + Size.Y
	end

	Helpers.CheckBox = function(parent, position, zIndex)
		local Square = Helpers.New("Frame", {
			Name = "Box",
			Active = false,
			AnchorPoint = Vector2.new(1, 0.5),
			BorderSizePixel = 0,
			Position = position,
			Size = UDim2.fromOffset(22, 22),
			ZIndex = zIndex,
		}, parent)
		Helpers.Corner(Square, UDim.new(0, 7))

		local Stroke = Helpers.Stroke(Square)
		local Bars = {}

		for index = 1, 2 do
			Bars[index] = Helpers.New("Frame", {
				Active = false,
				BorderSizePixel = 0,
				Position = index == 1 and UDim2.fromOffset(5, 12) or UDim2.fromOffset(7, 10),
				Rotation = index == 1 and 45 or -50,
				Size = index == 1 and UDim2.fromOffset(6, 2) or UDim2.fromOffset(11, 2),
				ZIndex = zIndex + 1,
			}, Square)
			Helpers.Corner(Bars[index], UDim.new(1, 0))
		end

		return function(on, hovered, accent)
			Square.BackgroundColor3 = on and accent or Theme.Ink(Color3.new(1, 1, 1))
			Square.BackgroundTransparency = on and 0.7 or (hovered and 0.89 or 0.93)
			Stroke.Color = on and accent or Theme.Ink(Color3.new(1, 1, 1))
			Stroke.Transparency = on and 0.4 or (hovered and 0.78 or 0.86)

			for index = 1, #Bars do
				Bars[index].BackgroundColor3 = accent:Lerp(Theme.Ink(Color3.new(1, 1, 1)), 0.55)
				Bars[index].Visible = on
			end
		end
	end

	Helpers.Corner = function(parent, radius)
		return Helpers.New("UICorner", { CornerRadius = radius or UDim.new(0, 10) }, parent)
	end

	Helpers.Stroke = function(parent, transparency)
		return Helpers.New("UIStroke", {
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Color = Theme.Ink(Color3.new(1, 1, 1)),
			Thickness = 1,
			Transparency = transparency or 0.92,
		}, parent)
	end

	-- the item's image, or nil when it has none ("" or an asset link with no id, "rbxassetid://")
	Helpers.IconOf = function(item)
		local Icon = item and item.Icon

		if type(Icon) ~= "string" or Icon == "" then
			return nil
		end

		if string.match(string.lower(Icon), "^rbxassetid://") and not string.match(Icon, "%d") then
			return nil
		end

		return Icon
	end

	-- Card picker (2026-12-20): a row whose field opens a sheet of icon cards over the window. Search,
	-- group tabs, "Hide completed", option chips per card, Clear and Done. See PICKER in the header.
	Library.CreatePicker = function(self, config)
		config = config or {}

		local Object = setmetatable({ config = config }, self)
		Object.__index = Object

		table.insert(self.Actions, Object)

		local Parent = self.References["Actions"]
		local LabelObject = self
		local FontFamily = "rbxasset://fonts/families/Nunito.json"
		local White = Color3.new(1, 1, 1)
		local Rose = Color3.fromRGB(255, 240, 240)
		local Gold = Color3.fromRGB(255, 196, 107)

		Object.ParentObject = self
		Object.Signals = {}
		Object.Threads = {}
		Object.Offset = Rows.ActionRowHeight
		Object.IsPicker = true

		-- Everything the picker keeps lives in Pick, so this function stays well under the local limit.
		local Pick = {
			Items = {},
			ById = {},
			Chosen = {},
			Order = {},
			Groups = type(config.Groups) == "table" and config.Groups or {},
			Noun = type(config.Noun) == "string" and config.Noun ~= "" and config.Noun or "items",
			Title = config.Title or config.Text or "Choose",
			Subtitle = config.Subtitle,
			HideDoneLabel = config.HideDone == nil and "Hide completed" or config.HideDone,
			HideDone = config.HideDoneDefault == true,
			Single = config.Single == true,
			OnePerGroup = config.OnePerGroup == true,
			IsOpen = false,
			Group = "All",
			Cards = {},
			Blocks = {},
			Tabs = {},
			Generation = 0,
			Token = 0,
			Dirty = true,
			ChipHit = false,
			FilterQueued = false,
			Ui = nil,
			-- tab sizes, roomiest first; Pick.FitTabs steps down while the row is wider than the sheet
			TabSizes = {
				{ Pad = 14, Text = 15, Gap = 6 },
				{ Pad = 11, Text = 15, Gap = 5 },
				{ Pad = 9, Text = 14, Gap = 4 },
				{ Pad = 7, Text = 13, Gap = 3 },
				{ Pad = 5, Text = 12, Gap = 3 },
			},
			TabSize = 1,
			Fonts = {
				SemiBold = Font.new(FontFamily, Enum.FontWeight.SemiBold, Enum.FontStyle.Normal),
				Bold = Font.new(FontFamily, Enum.FontWeight.Bold, Enum.FontStyle.Normal),
				ExtraBold = Font.new(FontFamily, Enum.FontWeight.ExtraBold, Enum.FontStyle.Normal),
			},
		}

		Pick.New = Helpers.New
		Pick.Corner = Helpers.Corner
		Pick.Stroke = Helpers.Stroke
		Pick.IconOf = Helpers.IconOf

		Pick.Pad = function(parent, left, right, top, bottom)
			return Pick.New("UIPadding", {
				PaddingLeft = UDim.new(0, left or 0),
				PaddingRight = UDim.new(0, right or 0),
				PaddingTop = UDim.new(0, top or 0),
				PaddingBottom = UDim.new(0, bottom or 0),
			}, parent)
		end

		Pick.Stack = function(parent, horizontal, padding, alignX)
			return Pick.New("UIListLayout", {
				FillDirection = horizontal and Enum.FillDirection.Horizontal or Enum.FillDirection.Vertical,
				Padding = UDim.new(0, padding or 0),
				SortOrder = Enum.SortOrder.LayoutOrder,
				VerticalAlignment = horizontal and Enum.VerticalAlignment.Center or Enum.VerticalAlignment.Top,
				HorizontalAlignment = alignX or Enum.HorizontalAlignment.Left,
			}, parent)
		end

		-- Sets or tweens properties. A direct set first cancels a tween still moving the same property.
		Pick.Apply = function(instance, props, animate)
			if animate then
				SmoothTween(instance, EaseFast, props)
				return
			end

			local Slots = Helpers.ActiveSmoothTweens[instance]

			for key, value in next, props do
				if Slots and Slots[key] then
					Slots[key]:Cancel()
					Slots[key] = nil
				end

				instance[key] = value
			end
		end

		Pick.Escape = function(text)
			return (string.gsub(string.gsub(string.gsub(tostring(text), "&", "&amp;"), "<", "&lt;"), ">", "&gt;"))
		end

		Pick.Plain = function(text)
			return (string.gsub(tostring(text or ""), "<.->", ""))
		end

		Pick.KeyOf = function(item, option)
			return option and (item.Id .. "|" .. option.Id) or item.Id
		end

		Pick.ItemOf = function(key)
			return Pick.ById[string.match(key, "^[^|]+") or key]
		end

		Pick.HasOptions = function(item)
			return type(item.Options) == "table" and #item.Options > 0
		end

		Pick.OptionDone = function(item, option)
			if type(item.Done) == "table" then
				return item.Done[option.Id] == true
			end

			return item.Done == true
		end

		Pick.ItemDone = function(item)
			if Pick.HasOptions(item) then
				for _, option in ipairs(item.Options) do
					if not Pick.OptionDone(item, option) then
						return false
					end
				end

				return true
			end

			return item.Done == true
		end

		-- Single and OnePerGroup drop the picks a new item pick replaces (items without options only).
		Pick.SetChosen = function(key, on)
			if on and not Pick.Chosen[key] and not string.find(key, "|", 1, true) and (Pick.Single or Pick.OnePerGroup) then
				local Item = Pick.ById[key]

				for index = #Pick.Order, 1, -1 do
					local Other = Pick.Order[index]
					local OtherItem = Pick.ItemOf(Other)

					if Pick.Single or (Item and OtherItem and OtherItem.Group == Item.Group) then
						Pick.Chosen[Other] = nil
						table.remove(Pick.Order, index)
					end
				end
			end

			if on and not Pick.Chosen[key] then
				Pick.Chosen[key] = true
				Pick.Order[#Pick.Order + 1] = key
			elseif not on and Pick.Chosen[key] then
				Pick.Chosen[key] = nil

				local Index = table.find(Pick.Order, key)

				if Index then
					table.remove(Pick.Order, Index)
				end
			end
		end

		-- A small glass tick box (the CreateToggle look at a smaller size).
		Pick.MakeCheck = function(parent, size)
			local Check = {}

			Check.Frame = Pick.New("Frame", {
				Name = "Check",
				BackgroundColor3 = Theme.Ink(White),
				BackgroundTransparency = 0.93,
				BorderSizePixel = 0,
				Size = UDim2.fromOffset(size, size),
				ZIndex = 5,
			}, parent)
			Pick.Corner(Check.Frame, UDim.new(0, math.floor(size * 0.32)))
			Check.Stroke = Pick.Stroke(Check.Frame, 0.86)

			Check.Fill = Pick.New("Frame", {
				Name = "Fill",
				BackgroundColor3 = AccentColor(),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Size = UDim2.fromScale(1, 1),
				ZIndex = 5,
			}, Check.Frame)
			Pick.Corner(Check.Fill, UDim.new(0, math.floor(size * 0.32)))

			local Tick = Pick.New("Frame", {
				Name = "Tick",
				BackgroundTransparency = 1,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromOffset(14, 14),
				ZIndex = 6,
			}, Check.Frame)

			Check.Scale = Pick.New("UIScale", { Scale = size / 22 }, Tick)
			Check.Bars = {}

			for index = 1, 2 do
				local Bar = Pick.New("Frame", {
					BorderSizePixel = 0,
					BackgroundColor3 = Theme.Ink(White),
					BackgroundTransparency = 1,
					Size = index == 1 and UDim2.fromOffset(6, 2) or UDim2.fromOffset(11, 2),
					Position = index == 1 and UDim2.fromOffset(1, 8) or UDim2.fromOffset(3, 6),
					Rotation = index == 1 and 45 or -50,
					ZIndex = 6,
				}, Tick)
				Pick.Corner(Bar, UDim.new(1, 0))
				Check.Bars[index] = Bar
			end

			Check.State = nil

			Check.Paint = function(on, hover, animate)
				local Accent = AccentColor()

				Check.Fill.BackgroundColor3 = Accent
				Check.Stroke.Color = on and Accent or Theme.Ink(White)
				Pick.Apply(Check.Fill, { BackgroundTransparency = on and 0.7 or 1 }, animate)
				Pick.Apply(Check.Frame, { BackgroundTransparency = (hover and not on) and 0.89 or 0.93 }, animate)
				Pick.Apply(Check.Stroke, { Transparency = on and 0.4 or (hover and 0.78 or 0.86) }, animate)

				for index = 1, #Check.Bars do
					Check.Bars[index].BackgroundColor3 = Accent:Lerp(Theme.Ink(White), 0.55)
					Pick.Apply(Check.Bars[index], { BackgroundTransparency = on and 0 or 1 }, animate)
				end

				if on and Check.State == false and animate then
					local Base = size / 22

					Check.Scale.Scale = Base * 0.55
					SmoothTween(Check.Scale, TweenInfo.new(0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = Base })
				end

				Check.State = on
			end

			return Check
		end

		--[[ the row: title on the left, a field with the first picks' icons and a count on the right ]]
		local Row = Pick.New("Frame", {
			Name = "ActionPicker",
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ClipsDescendants = false,
			LayoutOrder = Rows.ResolveActionsLayoutOrder(Object, config, Parent),
			Size = UDim2.new(1, 0, 0, Rows.ActionRowHeight),
			Visible = self.ParentObject.config.IsSelected,
			ZIndex = 2,
		}, Parent)

		local TitleLabel = Pick.New("TextLabel", {
			Name = "Title",
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 3,
		}, Row)

		local Field = Pick.New("TextButton", {
			Name = "Field",
			AutoButtonColor = false,
			Text = "",
			AnchorPoint = Vector2.new(1, 0.5),
			BackgroundColor3 = Theme.Ink(White),
			BackgroundTransparency = 0.93,
			BorderSizePixel = 0,
			Position = UDim2.new(1, -Rows.ActionRowTitleRightInset, 0.5, 0),
			Size = UDim2.fromOffset(Rows.ActionRowFieldControlWidth, 34),
			ZIndex = 3,
		}, Row)
		Pick.Corner(Field, UDim.new(0, 10))

		local FieldStroke = Pick.Stroke(Field, 0.93)

		local Faces = Pick.New("Frame", {
			Name = "Faces",
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 8, 0.5, 0),
			Size = UDim2.fromOffset(0, 22),
			ZIndex = 4,
		}, Field)

		local Caption = Pick.New("TextLabel", {
			Name = "Caption",
			BackgroundTransparency = 1,
			FontFace = Pick.Fonts.SemiBold,
			TextSize = 18,
			RichText = true,
			TextColor3 = Theme.GetPalette().Text,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 13, 0.5, 0),
			Size = UDim2.new(1, -43, 0, 20),
			ZIndex = 4,
		}, Field)

		local Glyph = Pick.New("Frame", {
			Name = "Glyph",
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -10, 0.5, 0),
			Size = UDim2.fromOffset(16, 16),
			Rotation = -90,
			ZIndex = 4,
		}, Field)

		Pick.GlyphBars = {}

		for index = 1, 2 do
			local Bar = Pick.New("Frame", {
				BackgroundColor3 = Theme.Ink(Rose),
				BackgroundTransparency = 0.38,
				BorderSizePixel = 0,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Size = UDim2.fromOffset(6.5, 2),
				Position = UDim2.new(0, index == 1 and 5.8 or 10.2, 0.5, 0),
				Rotation = index == 1 and 45 or -45,
				ZIndex = 4,
			}, Glyph)
			Pick.Corner(Bar, UDim.new(1, 0))
			Pick.GlyphBars[index] = Bar
		end

		Object.References = { Row, Field }

		Pick.SyncTitle = function()
			Rows.ApplyActionRowTitleLabel(TitleLabel, config.Text or "Picker", Rows.ActionRowTitleRightInset + Field.Size.X.Offset + 8)
			TitleLabel.TextColor3 = Theme.GetPalette().Text
		end

		Pick.PaintField = function(animate)
			local Open = Pick.IsOpen
			local Hover = Pick.FieldHover and not config.Locked

			FieldStroke.Color = Open and AccentColor() or Theme.Ink(White)
			Pick.Apply(Field, { BackgroundTransparency = Open and 0.9 or (Hover and 0.89 or 0.93) }, animate)
			Pick.Apply(FieldStroke, { Transparency = Open and 0.55 or (Hover and 0.84 or 0.93) }, animate)

			for index = 1, #Pick.GlyphBars do
				Pick.GlyphBars[index].BackgroundTransparency = (Open or Hover) and 0.15 or 0.38
			end
		end

		-- The field: up to three picked items' icons, then "None", the picked name (Single) or "N selected".
		Pick.RenderField = function()
			for _, child in Faces:GetChildren() do
				child:Destroy()
			end

			local Palette = Theme.GetPalette()
			local Shown, Seen = 0, {}

			for _, key in ipairs(Pick.Order) do
				local Item = Pick.ItemOf(key)

				if Item and Pick.IconOf(Item) and not Seen[Item.Id] and Shown < 3 then
					Seen[Item.Id] = true

					local Face = Pick.New("Frame", {
						BackgroundColor3 = Palette.Popover or Palette.Section,
						BorderSizePixel = 0,
						Position = UDim2.fromOffset(Shown * 13, 0),
						Size = UDim2.fromOffset(22, 22),
						ZIndex = 7 - Shown,
					}, Faces)
					Pick.Corner(Face, UDim.new(0, 7))
					Pick.Stroke(Face, 0.84)
					Pick.New("ImageLabel", {
						BackgroundTransparency = 1,
						Image = Item.Icon,
						AnchorPoint = Vector2.new(0.5, 0.5),
						Position = UDim2.fromScale(0.5, 0.5),
						Size = UDim2.fromOffset(17, 17),
						ScaleType = Enum.ScaleType.Fit,
						ZIndex = 7 - Shown,
					}, Face)

					Shown += 1
				end
			end

			local Inset = Shown > 0 and (8 + 22 + (Shown - 1) * 13 + 8) or 13
			local Count = #Pick.Order
			local Picked = Pick.Single and Count > 0 and Pick.ItemOf(Pick.Order[1])

			Faces.Size = UDim2.fromOffset(Shown > 0 and (22 + (Shown - 1) * 13) or 0, 22)
			Caption.Position = UDim2.new(0, Inset, 0.5, 0)
			Caption.Size = UDim2.new(1, -(Inset + 30), 0, 20)

			if Count == 0 then
				Caption.Text = "None"
				Caption.TextColor3 = Theme.Ink(Color3.fromRGB(255, 235, 235))
				Caption.TextTransparency = 0.62
			else
				Caption.Text = Picked and Pick.Escape(Picked.Name) or (Count .. " selected")
				Caption.TextColor3 = Palette.Text
				Caption.TextTransparency = 0
			end
		end

		-- After a change: field, open sheet, saved record, then the callback with a copy of the keys.
		Pick.Commit = function(fire)
			Pick.RenderField()

			if Pick.Ui and Pick.IsOpen then
				Pick.Restyle(true)
			end

			Persist.Remember(Persist.ControlId(config), table.clone(Pick.Order))

			if fire ~= false and config.Callback then
				task.spawn(config.Callback, table.clone(Pick.Order))
			end
		end

		--[[ the sheet, built the first time it opens ]]
		Pick.FindHost = function()
			local Node = LabelObject

			while Node do
				local Host = rawget(Node, "DesignHost")

				if Host then
					return Host, Node
				end

				Node = rawget(Node, "ParentObject")
			end

			return nil, nil
		end

		Pick.Build = function()
			local Host, WindowObject = Pick.FindHost()

			if not Host then
				return nil
			end

			local Palette = Theme.GetPalette()
			local Ui = { Window = WindowObject }
			local HeaderTop = 16
			local ToolbarTop = 70
			local ListTop = 112
			local FooterHeight = 60

			-- dims the window; a click on it closes the sheet
			Ui.Veil = Pick.New("TextButton", {
				Name = "PickerVeil",
				AutoButtonColor = false,
				Text = "",
				BackgroundColor3 = Color3.fromRGB(8, 6, 10),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Size = UDim2.fromScale(1, 1),
				Visible = false,
				ZIndex = 60,
			}, Host)

			Ui.Panel = Pick.New("CanvasGroup", {
				Name = "PickerSheet",
				Active = true,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.new(1, -44, 1, -44),
				BackgroundColor3 = Palette.Popover or Palette.Section,
				BackgroundTransparency = 0.03,
				BorderSizePixel = 0,
				GroupTransparency = 1,
				Visible = false,
				ZIndex = 61,
			}, Host)
			Pick.New("UISizeConstraint", { MaxSize = Vector2.new(880, 660) }, Ui.Panel)
			Pick.Corner(Ui.Panel, UDim.new(0, 18))
			Pick.Stroke(Ui.Panel, 0.88)
			Ui.Scale = Pick.New("UIScale", { Name = "PickerScale" }, Ui.Panel)

			-- a soft accent wash in the top-left corner, like the menus
			Ui.Tint = Pick.New("Frame", {
				Name = "Tint",
				BackgroundColor3 = AccentColor(),
				BorderSizePixel = 0,
				Size = UDim2.fromScale(1, 1),
				ZIndex = 1,
			}, Ui.Panel)
			Pick.Corner(Ui.Tint, UDim.new(0, 18))
			Pick.New("UIGradient", {
				Rotation = 35,
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0.86),
					NumberSequenceKeypoint.new(0.5, 1),
					NumberSequenceKeypoint.new(1, 1),
				}),
			}, Ui.Tint)

			-- header: title and subtitle on the left, search and close on the right
			Ui.Title = Pick.New("TextLabel", {
				Name = "Title",
				BackgroundTransparency = 1,
				FontFace = Pick.Fonts.ExtraBold,
				RichText = true,
				Text = Pick.Title,
				TextSize = 22,
				TextColor3 = Palette.Text,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextTruncate = Enum.TextTruncate.AtEnd,
				Position = UDim2.fromOffset(22, HeaderTop),
				Size = UDim2.new(1, -332, 0, 26),
				ZIndex = 3,
			}, Ui.Panel)

			Ui.Subtitle = Pick.New("TextLabel", {
				Name = "Subtitle",
				BackgroundTransparency = 1,
				FontFace = Pick.Fonts.SemiBold,
				RichText = true,
				Text = Pick.Subtitle or "",
				TextSize = 15,
				TextColor3 = Palette.Muted,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextTruncate = Enum.TextTruncate.AtEnd,
				Position = UDim2.fromOffset(22, HeaderTop + 28),
				Size = UDim2.new(1, -332, 0, 18),
				Visible = (Pick.Subtitle or "") ~= "",
				ZIndex = 3,
			}, Ui.Panel)

			Ui.Close = Pick.New("TextButton", {
				Name = "Close",
				AutoButtonColor = false,
				Text = "",
				AnchorPoint = Vector2.new(1, 0),
				BackgroundColor3 = Theme.Ink(White),
				BackgroundTransparency = 0.94,
				BorderSizePixel = 0,
				Position = UDim2.new(1, -16, 0, HeaderTop + 2),
				Size = UDim2.fromOffset(32, 32),
				ZIndex = 3,
			}, Ui.Panel)
			Pick.Corner(Ui.Close, UDim.new(1, 0))
			Ui.CloseStroke = Pick.Stroke(Ui.Close, 0.9)

			for index = 1, 2 do
				local Bar = Pick.New("Frame", {
					BackgroundColor3 = Theme.Ink(Rose),
					BackgroundTransparency = 0.3,
					BorderSizePixel = 0,
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(0.5, 0.5),
					Size = UDim2.fromOffset(12, 2),
					Rotation = index == 1 and 45 or -45,
					ZIndex = 4,
				}, Ui.Close)
				Pick.Corner(Bar, UDim.new(1, 0))
			end

			Ui.Search = Pick.New("Frame", {
				Name = "Search",
				AnchorPoint = Vector2.new(1, 0),
				BackgroundColor3 = Theme.Ink(White),
				BackgroundTransparency = 0.94,
				BorderSizePixel = 0,
				Position = UDim2.new(1, -58, 0, HeaderTop),
				Size = UDim2.fromOffset(236, 36),
				ZIndex = 3,
			}, Ui.Panel)
			Pick.Corner(Ui.Search, UDim.new(0, 11))
			Ui.SearchStroke = Pick.Stroke(Ui.Search, 0.92)
			Ui.SearchIcon = Pick.New("ImageLabel", {
				BackgroundTransparency = 1,
				Image = MenuIcons.Search,
				ImageColor3 = Theme.Ink(Rose),
				ImageTransparency = 0.45,
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.new(0, 12, 0.5, 0),
				Size = UDim2.fromOffset(15, 15),
				ZIndex = 4,
			}, Ui.Search)
			Ui.Query = Pick.New("TextBox", {
				Name = "Query",
				BackgroundTransparency = 1,
				ClearTextOnFocus = false,
				FontFace = Pick.Fonts.SemiBold,
				PlaceholderText = "Search " .. Pick.Noun,
				PlaceholderColor3 = Palette.Muted,
				Text = "",
				TextColor3 = Palette.Text,
				TextSize = 16,
				TextXAlignment = Enum.TextXAlignment.Left,
				Position = UDim2.fromOffset(34, 0),
				Size = UDim2.new(1, -44, 1, 0),
				ClipsDescendants = true,
				ZIndex = 4,
			}, Ui.Search)

			-- toolbar: the group tabs (All first) in one row across the sheet. They never scroll:
			-- Pick.FitTabs makes them smaller until the row fits.
			Ui.Strip = Pick.New("Frame", {
				Name = "Tabs",
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				ClipsDescendants = true,
				Position = UDim2.fromOffset(20, ToolbarTop),
				Size = UDim2.new(1, -40, 0, 34),
				ZIndex = 3,
			}, Ui.Panel)
			Pick.Pad(Ui.Strip, 2, 2, 2, 2)
			Ui.StripLayout = Pick.Stack(Ui.Strip, true, Pick.TabSizes[Pick.TabSize].Gap)

			-- the hide-completed box sits in the footer, left of Done, so the tabs get the whole row
			if Pick.HideDoneLabel then
				Ui.Hide = Pick.New("TextButton", {
					Name = "HideDone",
					AutoButtonColor = false,
					Text = "",
					AnchorPoint = Vector2.new(1, 0.5),
					BackgroundTransparency = 1,
					Position = UDim2.new(1, -(22 + 104 + 18), 1, -FooterHeight / 2),
					Size = UDim2.fromOffset(180, 34),
					ZIndex = 3,
				}, Ui.Panel)
				Pick.Stack(Ui.Hide, true, 8, Enum.HorizontalAlignment.Right)
				Ui.HideCheck = Pick.MakeCheck(Ui.Hide, 18)
				Ui.HideCheck.Frame.LayoutOrder = 1
				Ui.HideLabel = Pick.New("TextLabel", {
					BackgroundTransparency = 1,
					FontFace = Pick.Fonts.SemiBold,
					RichText = true,
					Text = Pick.HideDoneLabel,
					TextSize = 15,
					TextColor3 = Theme.Ink(Rose),
					TextTransparency = 0.35,
					AutomaticSize = Enum.AutomaticSize.X,
					Size = UDim2.fromOffset(0, 34),
					LayoutOrder = 2,
					ZIndex = 4,
				}, Ui.Hide)
				Ui.HideCheck.Paint(Pick.HideDone, false, false)
			end

			-- the cards: one block per group (a heading, then a two-column grid)
			Ui.Scroll = Pick.New("ScrollingFrame", {
				Name = "Cards",
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Position = UDim2.fromOffset(0, ListTop),
				Size = UDim2.new(1, -4, 1, -(ListTop + FooterHeight)),
				CanvasSize = UDim2.new(),
				AutomaticCanvasSize = Enum.AutomaticSize.Y,
				ScrollBarThickness = 3,
				ScrollBarImageColor3 = Theme.Ink(White),
				ScrollBarImageTransparency = 0.6,
				ScrollingDirection = Enum.ScrollingDirection.Y,
				ZIndex = 2,
			}, Ui.Panel)
			Pick.Pad(Ui.Scroll, 22, 18, 2, 16)
			Pick.Stack(Ui.Scroll, false, 18)

			Ui.Empty = Pick.New("TextLabel", {
				Name = "Empty",
				BackgroundTransparency = 1,
				FontFace = Pick.Fonts.SemiBold,
				Text = "",
				TextSize = 16,
				TextColor3 = Palette.Muted,
				TextXAlignment = Enum.TextXAlignment.Center,
				AnchorPoint = Vector2.new(0.5, 0),
				Position = UDim2.new(0.5, 0, 0, ListTop + 44),
				Size = UDim2.new(1, -44, 0, 22),
				Visible = false,
				ZIndex = 3,
			}, Ui.Panel)

			-- footer: the count and Clear on the left, hide completed and Done on the right
			Pick.New("Frame", {
				Name = "Line",
				BackgroundColor3 = Theme.Ink(White),
				BackgroundTransparency = 0.92,
				BorderSizePixel = 0,
				Position = UDim2.new(0, 0, 1, -FooterHeight),
				Size = UDim2.new(1, 0, 0, 1),
				ZIndex = 3,
			}, Ui.Panel)

			Ui.FootLeft = Pick.New("Frame", {
				Name = "Picked",
				BackgroundTransparency = 1,
				Position = UDim2.new(0, 22, 1, -FooterHeight),
				Size = UDim2.new(1, Ui.Hide and -(22 + 104 + 18 + 180 + 12 + 22) or -160, 0, FooterHeight),
				ZIndex = 3,
			}, Ui.Panel)
			Pick.Stack(Ui.FootLeft, true, 14)

			Ui.Count = Pick.New("TextLabel", {
				Name = "Count",
				BackgroundTransparency = 1,
				FontFace = Pick.Fonts.SemiBold,
				RichText = true,
				Text = "",
				TextSize = 16,
				TextColor3 = Palette.Muted,
				TextTruncate = Enum.TextTruncate.AtEnd,
				AutomaticSize = Enum.AutomaticSize.X,
				Size = UDim2.fromOffset(0, 22),
				LayoutOrder = 1,
				ZIndex = 4,
			}, Ui.FootLeft)

			Ui.Clear = Pick.New("TextButton", {
				Name = "Clear",
				AutoButtonColor = false,
				BackgroundTransparency = 1,
				FontFace = Pick.Fonts.Bold,
				Text = "Clear",
				TextSize = 16,
				TextColor3 = AccentColor():Lerp(Theme.Ink(White), 0.35),
				AutomaticSize = Enum.AutomaticSize.X,
				Size = UDim2.fromOffset(0, 22),
				LayoutOrder = 2,
				ZIndex = 4,
			}, Ui.FootLeft)

			Ui.Done = Pick.New("TextButton", {
				Name = "Done",
				AutoButtonColor = false,
				AnchorPoint = Vector2.new(1, 0.5),
				BackgroundColor3 = White,
				BorderSizePixel = 0,
				Text = "",
				Position = UDim2.new(1, -22, 1, -FooterHeight / 2),
				Size = UDim2.fromOffset(104, 36),
				ZIndex = 4,
			}, Ui.Panel)
			Pick.Corner(Ui.Done, UDim.new(0, 11))
			-- the gradient tints its parent's text too, so the label is a child it does not reach
			Ui.DoneGradient = Pick.New("UIGradient", { Rotation = 20, Color = AccentGradient() }, Ui.Done)
			Ui.DoneScale = Pick.New("UIScale", {}, Ui.Done)
			Helpers.PaintOnAccent(Pick.New("TextLabel", {
				Name = "Label",
				BackgroundTransparency = 1,
				FontFace = Pick.Fonts.ExtraBold,
				Text = "Done",
				TextSize = 17,
				Size = UDim2.fromScale(1, 1),
				ZIndex = 5,
			}, Ui.Done), "TextColor3")

			-- events
			local Track = function(signal)
				Object.Signals[#Object.Signals + 1] = signal
			end

			Track(Ui.Veil.MouseButton1Click:Connect(function()
				Object:Close()
			end))

			Track(Ui.StripLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
				Pick.FitTabs()
			end))

			Track(Ui.Strip:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
				Pick.FitTabs()
			end))

			Track(Ui.Close.MouseButton1Click:Connect(function()
				Object:Close()
			end))

			Track(Ui.Close.MouseEnter:Connect(function()
				SmoothTween(Ui.Close, EaseFast, { BackgroundTransparency = 0.88 })
			end))

			Track(Ui.Close.MouseLeave:Connect(function()
				SmoothTween(Ui.Close, EaseFast, { BackgroundTransparency = 0.94 })
			end))

			Track(Ui.Done.MouseButton1Click:Connect(function()
				Object:Close()
			end))

			Track(Ui.Done.MouseEnter:Connect(function()
				Ui.DoneGradient.Color = ColorSequence.new(AccentColor():Lerp(White, 0.1), AccentSecond():Lerp(White, 0.1))
			end))

			Track(Ui.Done.MouseLeave:Connect(function()
				Ui.DoneGradient.Color = AccentGradient()
				SmoothTween(Ui.DoneScale, EaseFast, { Scale = 1 })
			end))

			Track(Ui.Done.MouseButton1Down:Connect(function()
				SmoothTween(Ui.DoneScale, EaseFast, { Scale = 0.96 })
			end))

			Track(Ui.Done.MouseButton1Up:Connect(function()
				SmoothTween(Ui.DoneScale, EaseSmooth, { Scale = 1 })
			end))

			Track(Ui.Clear.MouseButton1Click:Connect(function()
				if config.Locked then
					return
				end

				table.clear(Pick.Chosen)
				table.clear(Pick.Order)
				Pick.Commit(true)
			end))

			if Ui.Hide then
				Track(Ui.Hide.MouseButton1Click:Connect(function()
					Pick.HideDone = not Pick.HideDone
					Ui.HideCheck.Paint(Pick.HideDone, true, true)
					Pick.Filter()
					Ui.Scroll.CanvasPosition = Vector2.zero
				end))

				Track(Ui.Hide.MouseEnter:Connect(function()
					Ui.HideCheck.Paint(Pick.HideDone, true, true)
				end))

				Track(Ui.Hide.MouseLeave:Connect(function()
					Ui.HideCheck.Paint(Pick.HideDone, false, true)
				end))
			end

			Track(Ui.Query.Focused:Connect(function()
				Ui.SearchStroke.Color = AccentColor()
				SmoothTween(Ui.SearchStroke, EaseFast, { Transparency = 0.5 })
			end))

			Track(Ui.Query.FocusLost:Connect(function()
				Ui.SearchStroke.Color = Theme.Ink(White)
				SmoothTween(Ui.SearchStroke, EaseFast, { Transparency = 0.92 })
			end))

			Track(Ui.Query:GetPropertyChangedSignal("Text"):Connect(function()
				Pick.Filter()
				Ui.Scroll.CanvasPosition = Vector2.zero
			end))

			return Ui
		end

		-- one chip per option: off, picked (accent) or done (a tick, not clickable)
		Pick.MakeChip = function(parent, item, option, order)
			local Chip = { Option = option, Hovered = false }

			Chip.Frame = Pick.New("TextButton", {
				Name = "Chip",
				AutoButtonColor = false,
				Text = "",
				BackgroundColor3 = Theme.Ink(White),
				BackgroundTransparency = 0.94,
				BorderSizePixel = 0,
				AutomaticSize = Enum.AutomaticSize.X,
				Size = UDim2.fromOffset(0, 22),
				LayoutOrder = order,
				ZIndex = 5,
			}, parent)
			Pick.Corner(Chip.Frame, UDim.new(0, 7))
			Chip.Stroke = Pick.Stroke(Chip.Frame, 0.9)
			Pick.Pad(Chip.Frame, 8, 8)
			Pick.Stack(Chip.Frame, true, 4)

			Chip.Tick = Pick.New("Frame", {
				Name = "Tick",
				BackgroundTransparency = 1,
				Size = UDim2.fromOffset(10, 10),
				LayoutOrder = 1,
				Visible = false,
				ZIndex = 6,
			}, Chip.Frame)

			for index = 1, 2 do
				local Bar = Pick.New("Frame", {
					BorderSizePixel = 0,
					BackgroundColor3 = Theme.Ink(Rose),
					BackgroundTransparency = 0.45,
					Size = index == 1 and UDim2.fromOffset(4, 2) or UDim2.fromOffset(8, 2),
					Position = index == 1 and UDim2.fromOffset(0, 5) or UDim2.fromOffset(2, 4),
					Rotation = index == 1 and 45 or -50,
					ZIndex = 6,
				}, Chip.Tick)
				Pick.Corner(Bar, UDim.new(1, 0))
			end

			Chip.Text = Pick.New("TextLabel", {
				BackgroundTransparency = 1,
				FontFace = Pick.Fonts.Bold,
				RichText = true,
				Text = "",
				TextSize = 13,
				TextColor3 = Theme.Ink(Rose),
				AutomaticSize = Enum.AutomaticSize.X,
				Size = UDim2.fromOffset(0, 22),
				LayoutOrder = 2,
				ZIndex = 6,
			}, Chip.Frame)

			Chip.Paint = function(animate)
				local Palette = Theme.GetPalette()
				local Accent = AccentColor()
				local Done = Pick.OptionDone(item, option)
				local On = Pick.Chosen[Pick.KeyOf(item, option)] == true and not Done
				local Star = option.Star and ('<font color="#%s">\u{2605}</font> '):format((Done and Palette.Muted or Gold):ToHex()) or ""
				local Note = ""

				if option.Note and not Done then
					Note = ('  <font color="#%s">%s</font>'):format((On and Accent:Lerp(Theme.Ink(White), 0.6) or Palette.Muted):ToHex(), Pick.Escape(option.Note))
				end

				Chip.Text.Text = Star .. Pick.Escape(option.Name or option.Id) .. Note
				Chip.Tick.Visible = Done

				if Done then
					Chip.Stroke.Color = Theme.Ink(White)
					Pick.Apply(Chip.Frame, { BackgroundTransparency = 1 }, animate)
					Pick.Apply(Chip.Stroke, { Transparency = 0.92 }, animate)
					Pick.Apply(Chip.Text, { TextColor3 = Palette.Muted, TextTransparency = 0.2 }, animate)
				elseif On then
					Chip.Frame.BackgroundColor3 = Accent
					Chip.Stroke.Color = Accent
					Pick.Apply(Chip.Frame, { BackgroundTransparency = 0.78 }, animate)
					Pick.Apply(Chip.Stroke, { Transparency = 0.45 }, animate)
					Pick.Apply(Chip.Text, { TextColor3 = Theme.Ink(White), TextTransparency = 0 }, animate)
				else
					Chip.Frame.BackgroundColor3 = Theme.Ink(White)
					Chip.Stroke.Color = Theme.Ink(White)
					Pick.Apply(Chip.Frame, { BackgroundTransparency = Chip.Hovered and 0.9 or 0.94 }, animate)
					Pick.Apply(Chip.Stroke, { Transparency = 0.9 }, animate)
					Pick.Apply(Chip.Text, { TextColor3 = Chip.Hovered and Palette.Text or Theme.Ink(Rose), TextTransparency = Chip.Hovered and 0 or 0.25 }, animate)
				end
			end

			Chip.Frame.MouseEnter:Connect(function()
				Chip.Hovered = true
				Chip.Paint(true)
			end)

			Chip.Frame.MouseLeave:Connect(function()
				Chip.Hovered = false
				Chip.Paint(true)
			end)

			Chip.Frame.MouseButton1Click:Connect(function()
				-- the card under the chip must not also take this click
				Pick.ChipHit = true
				task.defer(task.defer, function()
					Pick.ChipHit = false
				end)

				if config.Locked or Pick.OptionDone(item, option) then
					return
				end

				local Key = Pick.KeyOf(item, option)

				Pick.SetChosen(Key, not Pick.Chosen[Key])
				Pick.Commit(true)
			end)

			return Chip
		end

		Pick.MakeCard = function(parent, item, order)
			local Palette = Theme.GetPalette()
			local HasOptions = Pick.HasOptions(item)
			local Card = { Item = item, Hovered = false, Chips = {} }

			Card.Frame = Pick.New("TextButton", {
				Name = "Card",
				AutoButtonColor = false,
				Text = "",
				BackgroundColor3 = Theme.Ink(White),
				BackgroundTransparency = 0.955,
				BorderSizePixel = 0,
				LayoutOrder = order,
				ZIndex = 3,
			}, parent)
			Pick.Corner(Card.Frame, UDim.new(0, 13))
			Card.Stroke = Pick.Stroke(Card.Frame, 0.92)

			local Tile = Pick.New("Frame", {
				Name = "Tile",
				BackgroundColor3 = typeof(item.IconColor) == "Color3" and item.IconColor or Color3.new(0, 0, 0),
				BackgroundTransparency = typeof(item.IconColor) == "Color3" and 0.78 or 0.7,
				BorderSizePixel = 0,
				Position = UDim2.fromOffset(10, 10),
				Size = UDim2.fromOffset(48, 48),
				ZIndex = 4,
			}, Card.Frame)
			Pick.Corner(Tile, UDim.new(0, 11))
			Pick.Stroke(Tile, 0.93)

			Card.Image = Pick.New("ImageLabel", {
				Name = "Icon",
				BackgroundTransparency = 1,
				Image = Pick.IconOf(item) or "",
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromOffset(38, 38),
				ScaleType = Enum.ScaleType.Fit,
				ZIndex = 5,
			}, Tile)

			if not Pick.IconOf(item) then
				Pick.New("TextLabel", {
					BackgroundTransparency = 1,
					FontFace = Pick.Fonts.ExtraBold,
					Text = string.upper(string.sub(Pick.Plain(item.Name), 1, 1)),
					TextSize = 20,
					TextColor3 = Theme.Ink(Rose),
					TextTransparency = 0.4,
					Size = UDim2.fromScale(1, 1),
					ZIndex = 5,
				}, Tile)
			end

			Card.Name = Pick.New("TextLabel", {
				Name = "Name",
				BackgroundTransparency = 1,
				FontFace = Pick.Fonts.Bold,
				RichText = false,
				Text = tostring(item.Name or item.Id),
				TextSize = 16,
				TextColor3 = Palette.Text,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextTruncate = Enum.TextTruncate.AtEnd,
				Position = UDim2.fromOffset(68, 12),
				Size = UDim2.new(1, -(68 + (HasOptions and 12 or 46)), 0, 20),
				ZIndex = 4,
			}, Card.Frame)

			local Line = Pick.New("Frame", {
				Name = "Line",
				BackgroundTransparency = 1,
				ClipsDescendants = true,
				Position = UDim2.fromOffset(68, 36),
				Size = UDim2.new(1, -(68 + (HasOptions and 10 or 46)), 0, 24),
				ZIndex = 4,
			}, Card.Frame)
			Pick.Stack(Line, true, 6)

			if HasOptions then
				for index, option in ipairs(item.Options) do
					Card.Chips[index] = Pick.MakeChip(Line, item, option, index)
				end
			end

			Card.Sub = Pick.New("TextLabel", {
				Name = "Sub",
				BackgroundTransparency = 1,
				FontFace = Pick.Fonts.SemiBold,
				RichText = true,
				Text = item.Sub or "",
				TextSize = 13,
				TextColor3 = Palette.Muted,
				AutomaticSize = Enum.AutomaticSize.X,
				Size = UDim2.fromOffset(0, 22),
				LayoutOrder = 100,
				Visible = (item.Sub or "") ~= "",
				ZIndex = 5,
			}, Line)

			if not HasOptions then
				Card.Check = Pick.MakeCheck(Card.Frame, 22)
				Card.Check.Frame.AnchorPoint = Vector2.new(1, 0.5)
				Card.Check.Frame.Position = UDim2.new(1, -14, 0.5, 0)
			end

			Card.Paint = function(animate)
				local Pal = Theme.GetPalette()
				local Accent = AccentColor()
				local Done = Pick.ItemDone(item)
				local Any = false

				if HasOptions then
					for _, option in ipairs(item.Options) do
						if Pick.Chosen[Pick.KeyOf(item, option)] and not Pick.OptionDone(item, option) then
							Any = true
						end
					end

					for _, Chip in ipairs(Card.Chips) do
						Chip.Paint(animate)
					end
				else
					Any = Pick.Chosen[Pick.KeyOf(item)] == true and not Done
					Card.Check.Paint(Any, Card.Hovered and not Done, animate)
				end

				Card.Sub.Text = item.Sub or ""
				Card.Sub.Visible = (item.Sub or "") ~= ""
				Card.Sub.TextColor3 = Pal.Muted
				Card.Name.TextColor3 = Done and Pal.Muted or Pal.Text
				Card.Image.ImageTransparency = Done and 0.5 or 0

				if Any then
					Card.Frame.BackgroundColor3 = Accent
					Card.Stroke.Color = Accent
					Pick.Apply(Card.Frame, { BackgroundTransparency = Card.Hovered and 0.84 or 0.87 }, animate)
					Pick.Apply(Card.Stroke, { Transparency = 0.5 }, animate)
				else
					Card.Frame.BackgroundColor3 = Theme.Ink(White)
					Card.Stroke.Color = Theme.Ink(White)
					Pick.Apply(Card.Frame, { BackgroundTransparency = Card.Hovered and 0.935 or 0.955 }, animate)
					Pick.Apply(Card.Stroke, { Transparency = Card.Hovered and 0.88 or 0.92 }, animate)
				end
			end

			Card.Frame.MouseEnter:Connect(function()
				Card.Hovered = true
				Card.Paint(true)
			end)

			Card.Frame.MouseLeave:Connect(function()
				Card.Hovered = false
				Card.Paint(true)
			end)

			-- A card with options picks every option still to do, or drops them all when all are picked.
			local Act = function()
				if config.Locked then
					return
				end

				if HasOptions then
					local All = true

					for _, option in ipairs(item.Options) do
						if not Pick.OptionDone(item, option) and not Pick.Chosen[Pick.KeyOf(item, option)] then
							All = false
						end
					end

					for _, option in ipairs(item.Options) do
						Pick.SetChosen(Pick.KeyOf(item, option), not All and not Pick.OptionDone(item, option))
					end
				elseif Pick.Single then
					-- picking is choosing: the picked card stays picked and the sheet closes
					Pick.SetChosen(Pick.KeyOf(item), true)
					Pick.Commit(true)
					Object:Close()
					return
				elseif not Pick.ItemDone(item) then
					Pick.SetChosen(Pick.KeyOf(item), not Pick.Chosen[Pick.KeyOf(item)])
				else
					return
				end

				Pick.Commit(true)
			end

			Card.Frame.MouseButton1Click:Connect(function()
				if Pick.ChipHit then
					return
				end

				task.defer(function()
					if not Pick.ChipHit then
						Act()
					end
				end)
			end)

			return Card
		end

		Pick.PaintTabs = function(animate)
			local Palette = Theme.GetPalette()
			local Accent = AccentColor()

			for _, Tab in ipairs(Pick.Tabs) do
				local On = Pick.Group == Tab.Id
				local Hex = (On and Theme.Ink(White) or Palette.Muted):ToHex()

				Tab.Button.Text = Pick.Escape(Tab.Name) .. ('  <font color="#%s" transparency="%s">%d</font>'):format(Hex, On and "0.35" or "0.2", Tab.Count or 0)
				Tab.Button.Visible = Tab.Id == "All" or (Tab.Count or 0) > 0 or On
				Tab.Button.FontFace = On and Pick.Fonts.ExtraBold or Pick.Fonts.Bold
				Tab.Stroke.Color = Accent

				if On then
					Tab.Button.BackgroundColor3 = Accent
					Pick.Apply(Tab.Button, { BackgroundTransparency = 0.8, TextColor3 = Theme.Ink(White), TextTransparency = 0 }, animate)
					Pick.Apply(Tab.Stroke, { Transparency = 0.52 }, animate)
				else
					Tab.Button.BackgroundColor3 = Theme.Ink(White)
					Pick.Apply(Tab.Button, {
						BackgroundTransparency = Tab.Hovered and 0.93 or 0.955,
						TextColor3 = Tab.Hovered and Palette.Text or Theme.Ink(Rose),
						TextTransparency = Tab.Hovered and 0 or 0.38,
					}, animate)
					Pick.Apply(Tab.Stroke, { Transparency = 1 }, animate)
				end
			end
		end

		Pick.SizeTab = function(Tab)
			local Size = Pick.TabSizes[Pick.TabSize]

			Tab.Button.TextSize = Size.Text
			Tab.Padding.PaddingLeft = UDim.new(0, Size.Pad)
			Tab.Padding.PaddingRight = UDim.new(0, Size.Pad)
		end

		Pick.SizeTabs = function()
			local Ui = Pick.Ui

			if not Ui then
				return
			end

			Ui.StripLayout.Padding = UDim.new(0, Pick.TabSizes[Pick.TabSize].Gap)

			for _, Tab in ipairs(Pick.Tabs) do
				Pick.SizeTab(Tab)
			end
		end

		-- One size smaller while the row of tabs is wider than the sheet. It runs again each time the
		-- row's width changes, so it keeps stepping until the row fits. Room and row are both read
		-- after the sheet's scale, so the open animation does not change the answer.
		Pick.FitTabs = function(reset)
			local Ui = Pick.Ui

			if not Ui then
				return
			end

			if reset and Pick.TabSize ~= 1 then
				Pick.TabSize = 1
				Pick.SizeTabs()
				return
			end

			local Room = Ui.Strip.AbsoluteSize.X - 4

			if Room <= 0 then
				return
			end

			if Ui.StripLayout.AbsoluteContentSize.X > Room + 0.5 and Pick.TabSize < #Pick.TabSizes then
				Pick.TabSize += 1
				Pick.SizeTabs()
			end
		end

		Pick.MakeTab = function(id, name, order)
			local Tab = { Id = id, Name = name, Count = 0, Hovered = false }

			Tab.Button = Pick.New("TextButton", {
				Name = "Tab",
				AutoButtonColor = false,
				RichText = true,
				FontFace = Pick.Fonts.Bold,
				Text = Pick.Escape(name),
				TextSize = 15,
				TextColor3 = Theme.Ink(Rose),
				BackgroundColor3 = Theme.Ink(White),
				BackgroundTransparency = 0.955,
				BorderSizePixel = 0,
				AutomaticSize = Enum.AutomaticSize.X,
				Size = UDim2.fromOffset(0, 30),
				LayoutOrder = order,
				ZIndex = 4,
			}, Pick.Ui.Strip)
			Pick.Corner(Tab.Button, UDim.new(1, 0))
			Tab.Padding = Pick.Pad(Tab.Button, 14, 14)
			Tab.Stroke = Pick.Stroke(Tab.Button, 1)
			Pick.SizeTab(Tab)

			Tab.Button.MouseEnter:Connect(function()
				Tab.Hovered = true
				Pick.PaintTabs(true)
			end)

			Tab.Button.MouseLeave:Connect(function()
				Tab.Hovered = false
				Pick.PaintTabs(true)
			end)

			Tab.Button.MouseButton1Click:Connect(function()
				if Pick.Group == id then
					return
				end

				Pick.Group = id
				Pick.Filter()
				Pick.PaintTabs(true)
				Pick.Ui.Scroll.CanvasPosition = Vector2.zero
			end)

			Pick.Tabs[#Pick.Tabs + 1] = Tab

			return Tab
		end

		-- which cards show: the tab's group, the search, and hide completed
		Pick.Matches = function(item)
			if Pick.HideDone and Pick.ItemDone(item) then
				return false
			end

			local Query = string.lower(Pick.Ui.Query.Text)

			if Query == "" then
				return true
			end

			local Haystack = string.lower(tostring(item.Name or "") .. " " .. Pick.Plain(item.Sub) .. " " .. tostring(item.Search or ""))

			return string.find(Haystack, Query, 1, true) ~= nil
		end

		Pick.Filter = function()
			local Ui = Pick.Ui

			if not Ui then
				return
			end

			local Total, Counts = 0, {}

			for _, Card in ipairs(Pick.Cards) do
				local Item = Card.Item
				local Hit = Pick.Matches(Item)

				if Hit then
					Total += 1
					Counts[Item.Group] = (Counts[Item.Group] or 0) + 1
				end

				Card.Frame.Visible = Hit and (Pick.Group == "All" or Pick.Group == Item.Group)
			end

			local Shown = 0

			for _, Block in ipairs(Pick.Blocks) do
				local Count = Counts[Block.Id] or 0

				Block.Frame.Visible = Count > 0 and (Pick.Group == "All" or Pick.Group == Block.Id)
				Block.Count.Text = tostring(Count)

				if Block.Frame.Visible then
					Shown += Count
				end
			end

			for _, Tab in ipairs(Pick.Tabs) do
				Tab.Count = Tab.Id == "All" and Total or (Counts[Tab.Id] or 0)
			end

			Pick.PaintTabs(false)
			Ui.Empty.Visible = Shown == 0
			Ui.Empty.Text = #Pick.Items == 0 and (type(config.Loading) == "string" and config.Loading or ("Loading " .. Pick.Noun .. "..."))
				or ("No " .. Pick.Noun .. " match")
		end

		-- many UpdateItem calls in a row filter once, on the next resumption
		Pick.QueueFilter = function()
			if Pick.FilterQueued then
				return
			end

			Pick.FilterQueued = true

			task.defer(function()
				Pick.FilterQueued = false

				if Pick.IsOpen then
					Pick.Filter()
				end
			end)
		end

		-- (Re)makes every block, card and tab from Pick.Items. Cards come in batches a frame apart, so a
		-- long list fills in while the sheet rises instead of holding the frame it opens on.
		Pick.Populate = function()
			local Ui = Pick.Ui

			if not Ui then
				return
			end

			Pick.Generation += 1

			local Mine = Pick.Generation

			Pick.Dirty = false

			for _, Block in ipairs(Pick.Blocks) do
				Block.Frame:Destroy()
			end

			for _, Tab in ipairs(Pick.Tabs) do
				Tab.Button:Destroy()
			end

			table.clear(Pick.Blocks)
			table.clear(Pick.Cards)
			table.clear(Pick.Tabs)

			local Palette = Theme.GetPalette()
			local Groups, Known, GridOf = {}, {}, {}

			for _, Group in ipairs(Pick.Groups) do
				local Id = type(Group) == "table" and (Group.Id or Group.Name)

				if Id and not Known[Id] then
					Known[Id] = true
					Groups[#Groups + 1] = { Id = Id, Name = Group.Name or Id }
				end
			end

			for _, Item in ipairs(Pick.Items) do
				local Id = Item.Group or "Other"

				Item.Group = Id

				if not Known[Id] then
					Known[Id] = true
					Groups[#Groups + 1] = { Id = Id, Name = Id }
				end
			end

			Pick.MakeTab("All", "All", 0)

			for index, Group in ipairs(Groups) do
				local Block = { Id = Group.Id }

				Block.Frame = Pick.New("Frame", {
					Name = "Group",
					BackgroundTransparency = 1,
					Size = UDim2.new(1, 0, 0, 0),
					AutomaticSize = Enum.AutomaticSize.Y,
					LayoutOrder = index,
					ZIndex = 2,
				}, Ui.Scroll)
				Pick.Stack(Block.Frame, false, 10)

				local Head = Pick.New("Frame", {
					Name = "Head",
					BackgroundTransparency = 1,
					Size = UDim2.new(1, 0, 0, 20),
					LayoutOrder = 1,
					ZIndex = 2,
				}, Block.Frame)
				Pick.Stack(Head, true, 8)

				Pick.New("TextLabel", {
					BackgroundTransparency = 1,
					FontFace = Pick.Fonts.ExtraBold,
					RichText = true,
					Text = Pick.Escape(Group.Name),
					TextSize = 15,
					TextColor3 = Theme.Ink(Rose),
					TextTransparency = 0.3,
					AutomaticSize = Enum.AutomaticSize.X,
					Size = UDim2.fromOffset(0, 20),
					LayoutOrder = 1,
					ZIndex = 3,
				}, Head)

				Block.Count = Pick.New("TextLabel", {
					BackgroundTransparency = 1,
					FontFace = Pick.Fonts.Bold,
					Text = "0",
					TextSize = 13,
					TextColor3 = Palette.Muted,
					AutomaticSize = Enum.AutomaticSize.X,
					Size = UDim2.fromOffset(0, 20),
					LayoutOrder = 2,
					ZIndex = 3,
				}, Head)

				local Grid = Pick.New("Frame", {
					Name = "Grid",
					BackgroundTransparency = 1,
					Size = UDim2.new(1, 0, 0, 0),
					AutomaticSize = Enum.AutomaticSize.Y,
					LayoutOrder = 2,
					ZIndex = 2,
				}, Block.Frame)
				Pick.New("UIGridLayout", {
					CellSize = UDim2.new(0.5, -5, 0, 68),
					CellPadding = UDim2.fromOffset(10, 10),
					SortOrder = Enum.SortOrder.LayoutOrder,
				}, Grid)

				GridOf[Group.Id] = Grid
				Pick.Blocks[#Pick.Blocks + 1] = Block
				Pick.MakeTab(Group.Id, Group.Name, index)
			end

			if Pick.Group ~= "All" and not Known[Pick.Group] then
				Pick.Group = "All"
			end

			local Items = table.clone(Pick.Items)

			for index, Item in ipairs(Items) do
				local Card = Pick.MakeCard(GridOf[Item.Group], Item, index)

				Card.Paint(false)
				Pick.Cards[#Pick.Cards + 1] = Card

				if index % 30 == 0 and index < #Items then
					Pick.Filter()
					task.wait()

					if Pick.Generation ~= Mine then
						return
					end
				end
			end

			Pick.Filter()
		end

		Pick.Restyle = function(animate)
			local Ui = Pick.Ui

			if not Ui then
				return
			end

			for _, Card in ipairs(Pick.Cards) do
				Card.Paint(animate)
			end

			local Count = #Pick.Order
			local Picked = Pick.Single and Count > 0 and Pick.ItemOf(Pick.Order[1])

			Ui.Count.Text = Count == 0 and ("No " .. Pick.Noun .. " picked") or (Picked and Pick.Escape(Picked.Name) or (Count .. " selected"))
			Ui.Clear.Visible = Count > 0 and not Pick.Single
		end

		Pick.PaintTheme = function()
			local Palette = Theme.GetPalette()

			Pick.SyncTitle()
			Pick.RenderField()
			Pick.PaintField(false)

			local Ui = Pick.Ui

			if not Ui then
				return
			end

			Ui.Panel.BackgroundColor3 = Palette.Popover or Palette.Section
			Ui.Tint.BackgroundColor3 = AccentColor()
			Ui.Title.TextColor3 = Palette.Text
			Ui.Subtitle.TextColor3 = Palette.Muted
			Ui.Query.TextColor3 = Palette.Text
			Ui.Query.PlaceholderColor3 = Palette.Muted
			Ui.Count.TextColor3 = Palette.Muted
			Ui.Empty.TextColor3 = Palette.Muted
			Ui.Clear.TextColor3 = AccentColor():Lerp(Theme.Ink(White), 0.35)
			Ui.DoneGradient.Color = AccentGradient()

			if Ui.HideCheck then
				Ui.HideCheck.Paint(Pick.HideDone, false, false)
			end

			for _, Block in ipairs(Pick.Blocks) do
				Block.Count.TextColor3 = Palette.Muted
			end

			Pick.PaintTabs(false)
			Pick.Restyle(false)
		end

		--[[ methods ]]
		Object.Open = function(_self)
			if Pick.IsOpen or config.Locked then
				return
			end

			if not Pick.Ui then
				Pick.Ui = Pick.Build()

				if not Pick.Ui then
					return
				end
			end

			local Ui = Pick.Ui
			local WindowObject = Ui.Window

			Library.CloseOpenMiniDropdown()

			if WindowObject then
				if type(WindowObject.CloseSearch) == "function" then
					pcall(WindowObject.CloseSearch, WindowObject, true)
				end

				if type(WindowObject.HideColorPickerPopover) == "function" then
					pcall(WindowObject.HideColorPickerPopover, WindowObject)
				end
			end

			Pick.IsOpen = true
			Pick.Token += 1

			if Pick.Dirty then
				task.spawn(Pick.Populate)
			end

			Ui.Title.Text = Pick.Title
			Ui.Subtitle.Text = Pick.Subtitle or ""
			Ui.Subtitle.Visible = (Pick.Subtitle or "") ~= ""
			Pick.Restyle(false)
			Pick.Filter()
			Pick.PaintField(true)
			-- start from the roomiest tabs: the window may have grown since the sheet was last open
			Pick.FitTabs(true)

			Ui.Veil.Visible = true
			Ui.Panel.Visible = true
			Ui.Veil.BackgroundTransparency = 1
			Ui.Panel.GroupTransparency = 1
			Ui.Scale.Scale = 0.96

			SmoothTween(Ui.Veil, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { BackgroundTransparency = 0.45 })
			SmoothTween(Ui.Panel, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { GroupTransparency = 0 })
			SmoothTween(Ui.Scale, TweenInfo.new(0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Scale = 1 })

			if type(config.OnOpen) == "function" then
				task.spawn(config.OnOpen)
			end
		end

		Object.Close = function(_self, instant)
			if not Pick.IsOpen then
				return
			end

			Pick.IsOpen = false
			Pick.Token += 1
			Pick.PaintField(not instant)

			local Ui = Pick.Ui
			local Token = Pick.Token

			if not Ui then
				return
			end

			if Ui.Query:IsFocused() then
				Ui.Query:ReleaseFocus()
			end

			if instant then
				Ui.Veil.Visible = false
				Ui.Panel.Visible = false
				return
			end

			SmoothTween(Ui.Veil, TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { BackgroundTransparency = 1 })
			SmoothTween(Ui.Panel, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { GroupTransparency = 1 })
			SmoothTween(Ui.Scale, TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Scale = 0.97 })

			task.delay(0.15, function()
				if Token == Pick.Token and Ui.Panel.Parent then
					Ui.Veil.Visible = false
					Ui.Panel.Visible = false
				end
			end)
		end

		Object.IsOpen = function()
			return Pick.IsOpen
		end

		Object.SetItems = function(_self, items)
			local Clean = {}

			table.clear(Pick.ById)

			for _, Item in ipairs(type(items) == "table" and items or {}) do
				if type(Item) == "table" and Item.Id ~= nil then
					Item.Id = tostring(Item.Id)
					Pick.ById[Item.Id] = Item
					Clean[#Clean + 1] = Item
				end
			end

			Pick.Items = Clean
			Pick.Dirty = true

			if Pick.IsOpen and Pick.Ui then
				task.spawn(Pick.Populate)
			end

			Pick.RenderField()
		end

		Object.Refresh = Object.SetItems

		Object.UpdateItem = function(_self, id, changes)
			local Item = Pick.ById[tostring(id)]

			if not Item or type(changes) ~= "table" then
				return
			end

			local Rebuild = type(changes.Options) == "table" and type(Item.Options) == "table" and #changes.Options ~= #Item.Options

			for key, value in next, changes do
				Item[key] = value
			end

			if not Pick.Ui or Pick.Dirty then
				return
			end

			if Rebuild then
				Pick.Dirty = true

				if Pick.IsOpen then
					task.spawn(Pick.Populate)
				end

				return
			end

			for _, Card in ipairs(Pick.Cards) do
				if Card.Item == Item then
					Card.Paint(Pick.IsOpen)
					break
				end
			end

			if Pick.IsOpen then
				Pick.QueueFilter()
			end
		end

		Object.Update = Object.UpdateItem

		Object.SetValue = function(_self, keys, fireCallback)
			table.clear(Pick.Chosen)
			table.clear(Pick.Order)

			for _, key in ipairs(type(keys) == "table" and keys or { keys }) do
				if type(key) == "string" and key ~= "" then
					Pick.SetChosen(key, true)
				end
			end

			Pick.Commit(fireCallback ~= false)
		end

		Object.Get = function()
			return table.clone(Pick.Order)
		end

		Object.GetValue = Object.Get

		Object.IsChosen = function(_self, key)
			return Pick.Chosen[key] == true
		end

		Object.SetTitle = function(_self, title, subtitle)
			Pick.Title = title or Pick.Title
			Pick.Subtitle = subtitle or Pick.Subtitle

			if Pick.Ui then
				Pick.Ui.Title.Text = Pick.Title
				Pick.Ui.Subtitle.Text = Pick.Subtitle or ""
				Pick.Ui.Subtitle.Visible = (Pick.Subtitle or "") ~= ""
			end
		end

		Object.SetText = function(_self, text)
			config.Text = text
			Pick.SyncTitle()
		end

		Object.CleanUp = function()
			Object:Close(true)
			LabelObject:RemoveAction(Row)
		end

		--[[ wiring ]]
		Object.Signals[#Object.Signals + 1] = Field.MouseEnter:Connect(function()
			Pick.FieldHover = true
			Pick.PaintField(true)
		end)

		Object.Signals[#Object.Signals + 1] = Field.MouseLeave:Connect(function()
			Pick.FieldHover = false
			Pick.PaintField(true)
		end)

		for _, signal in { ClickEvent(Field, function()
			if config.Locked then
				return
			end

			if Pick.IsOpen then
				Object:Close()
				return
			end

			Object:Open()
		end) } do
			Object.Signals[#Object.Signals + 1] = signal
		end

		Object.Signals[#Object.Signals + 1] = UserInputService.InputBegan:Connect(function(input)
			if Pick.IsOpen and input.KeyCode == Enum.KeyCode.Escape then
				Object:Close()
			end
		end)

		-- a hidden row (its tab or sub-tab switched away) takes the sheet down with it
		Object.Signals[#Object.Signals + 1] = Row:GetPropertyChangedSignal("Visible"):Connect(function()
			if not Row.Visible and Pick.IsOpen then
				Object:Close(true)
			end
		end)

		Object.Signals[#Object.Signals + 1] = Row.Destroying:Connect(function()
			Pick.Generation += 1
			Pick.IsOpen = false

			local Ui = Pick.Ui

			Pick.Ui = nil

			if Ui then
				if Ui.Veil.Parent then
					Ui.Veil:Destroy()
				end

				if Ui.Panel.Parent then
					Ui.Panel:Destroy()
				end
			end
		end)

		ThemeListenFor(Object, Pick.PaintTheme)

		Rows.AttachActionLock(Object, config, nil, function()
			return { Field }
		end, Row)

		local BaseUpdateLockState = Object.UpdateLockState

		Object.UpdateLockState = function(lockSelf)
			if BaseUpdateLockState then
				BaseUpdateLockState(lockSelf)
			end

			if config.Locked then
				lockSelf:Close(true)
			end
		end

		-- items, then the picks: config.Value, else the saved record, else Default
		Object:SetItems(config.Items)

		do
			local Initial = config.Value

			if type(Initial) ~= "table" then
				local Saved = Persist.Recall(Persist.ControlId(config))

				Initial = type(Saved) == "table" and Saved or config.Default
			end

			for _, key in ipairs(type(Initial) == "table" and Initial or {}) do
				if type(key) == "string" and key ~= "" then
					Pick.SetChosen(key, true)
				end
			end
		end

		Pick.SyncTitle()
		Pick.RenderField()
		Pick.PaintField(false)
		Rows.AttachActionRowDescription(Object, Row, TitleLabel, config)
		Helpers.BindOwnHoverDescription(LabelObject, Row, config)
		LabelObject:AddAction(Row)

		return Object
	end

	-- A grid of picture cards on the page itself: count, search box, cards. See GRID in the header.
	-- CreatePicker is the one for choosing many things in a sheet.
	Library.CreateGrid = function(self, config)
		config = config or {}

		local Object = setmetatable({ config = config }, self)
		Object.__index = Object

		table.insert(self.Actions, Object)

		local New = Helpers.New
		local White = Color3.new(1, 1, 1)
		local Noun = type(config.Noun) == "string" and config.Noun ~= "" and config.Noun or "items"
		local Inset, Gap = 16, 10
		local GridTop, CardHeight, MinCardWidth = 56, 154, 150
		local Items, Cards = {}, {}
		local Generation = 0

		config.Text = config.Text or Noun -- the name menu search lists it under

		Object.ParentObject = self
		Object.Signals = {}
		Object.Threads = {}

		local Row = New("Frame", {
			Name = "ActionGrid",
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			LayoutOrder = Rows.ResolveActionsLayoutOrder(Object, config, self.References["Actions"]),
			Size = UDim2.new(1, 0, 0, GridTop),
			Visible = self.ParentObject.config.IsSelected,
		}, self.References["Actions"])

		Object.References = { Row }

		local Count = New("TextLabel", {
			Name = "Count",
			BackgroundTransparency = 1,
			FontFace = Rows.ActionRowDescriptionFont,
			TextSize = 15,
			TextXAlignment = Enum.TextXAlignment.Left,
			Position = UDim2.fromOffset(Inset, 11),
			Size = UDim2.new(1, -(Inset * 2 + 216), 0, 34),
		}, Row)

		local Search = New("Frame", {
			Name = "Search",
			AnchorPoint = Vector2.new(1, 0),
			BackgroundColor3 = Theme.Ink(White),
			BackgroundTransparency = 0.93,
			BorderSizePixel = 0,
			Position = UDim2.new(1, -Inset, 0, 11),
			Size = UDim2.fromOffset(206, 34),
		}, Row)
		Helpers.Corner(Search)
		Helpers.Stroke(Search, 0.93)

		local Query = New("TextBox", {
			Name = "Query",
			BackgroundTransparency = 1,
			ClearTextOnFocus = false,
			ClipsDescendants = true,
			FontFace = Rows.ActionRowDescriptionFont,
			PlaceholderText = "Search " .. Noun,
			Text = "",
			TextSize = 16,
			TextXAlignment = Enum.TextXAlignment.Left,
			Position = UDim2.fromOffset(13, 0),
			Size = UDim2.new(1, -26, 1, 0),
		}, Search)

		local Empty = New("TextLabel", {
			Name = "Empty",
			BackgroundTransparency = 1,
			FontFace = Rows.ActionRowDescriptionFont,
			Text = "No " .. Noun .. " found",
			TextSize = 15,
			Position = UDim2.fromOffset(Inset, GridTop),
			Size = UDim2.new(1, -Inset * 2, 0, 40),
		}, Row)

		-- One Gap wider than the cards need: each cell is 1/Columns of it minus a Gap, so rounding can
		-- never push the last card of a line onto the next one.
		local Host = New("Frame", {
			Name = "Grid",
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(Inset, GridTop),
			Size = UDim2.new(1, Gap - Inset * 2, 1, -GridTop),
		}, Row)

		local Layout = New("UIGridLayout", {
			CellPadding = UDim2.fromOffset(Gap, Gap),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}, Host)

		-- shows the cards that match the search, then sizes the row to the lines they take
		local Fit = function()
			local Needle = string.lower(Query.Text)
			local Shown = 0

			for _, Card in Cards do
				local Item = Card.Item
				local Words = string.lower((Item.Name or Item.Id) .. "\n" .. (Item.Sub or ""))

				Card.Frame.Visible = string.find(Words, Needle, 1, true) ~= nil
				Shown += Card.Frame.Visible and 1 or 0
			end

			local Columns = math.max(1, math.floor(LayoutOffset(Host, Host.AbsoluteSize.X) / (MinCardWidth + Gap)))
			local Height = GridTop + math.max(40, math.ceil(Shown / Columns) * (CardHeight + Gap) - Gap) + 14

			Count.Text = Shown .. " " .. Noun
			Empty.Visible = Shown == 0
			Layout.CellSize = UDim2.new(1 / Columns, -Gap, 0, CardHeight)

			if Row.Size.Y.Offset ~= Height then
				Row.Size = UDim2.new(Row.Size.X.Scale, Row.Size.X.Offset, 0, Height)
				Object.Offset = Height
				self:UpdateState()
			end
		end

		local MakeCard = function(item, order)
			local Card = { Item = item }

			Card.Frame = New("TextButton", {
				Name = "Card",
				AutoButtonColor = false,
				Text = "",
				BackgroundColor3 = Theme.Ink(White),
				BackgroundTransparency = 0.955,
				BorderSizePixel = 0,
				LayoutOrder = order,
			}, Host)
			Helpers.Corner(Card.Frame, UDim.new(0, 13))

			local Stroke = Helpers.Stroke(Card.Frame, 0.92)

			local Tile = New("Frame", {
				Name = "Tile",
				BackgroundColor3 = Color3.new(0, 0, 0),
				BackgroundTransparency = 0.75,
				BorderSizePixel = 0,
				Position = UDim2.fromOffset(8, 8),
				Size = UDim2.new(1, -16, 0, 88),
			}, Card.Frame)
			Helpers.Corner(Tile)

			local Line = function(name, font, size, y)
				return New("TextLabel", {
					Name = name,
					BackgroundTransparency = 1,
					FontFace = font,
					TextSize = size,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextTruncate = Enum.TextTruncate.AtEnd,
					Position = UDim2.fromOffset(12, y),
					Size = UDim2.new(1, -24, 0, 20),
				}, Card.Frame)
			end

			local Name = Line("Name", Rows.ActionRowTitleFont, 16, 102)
			local Sub = Line("Sub", Rows.ActionRowDescriptionFont, 14, 122)

			local Dot = New("Frame", {
				Name = "Dot",
				AnchorPoint = Vector2.new(0.5, 0.5),
				BorderSizePixel = 0,
				Position = UDim2.new(1, -20, 0, 20),
				Size = UDim2.fromOffset(8, 8),
				ZIndex = 2,
			}, Card.Frame)
			Helpers.Corner(Dot, UDim.new(1, 0))

			Card.Paint = function()
				local Palette = Theme.GetPalette()

				Name.Text = item.Name or item.Id
				Name.TextColor3 = Palette.Text
				Sub.Text = item.Sub or ""
				Sub.TextColor3 = item.Active and AccentColor() or Palette.Muted
				Sub.TextTransparency = item.Active and 0.25 or 0
				Dot.BackgroundColor3 = AccentColor()
				Dot.Visible = item.Active == true
			end

			Card.ShowIcon = function()
				local Icon = item.Icon

				for _, Child in Tile:GetChildren() do
					if Child:IsA("GuiObject") and Child ~= Icon then
						Child:Destroy()
					end
				end

				if typeof(Icon) == "Instance" then
					Icon.Size = UDim2.fromScale(1, 1)
					Icon.Parent = Tile
				elseif Helpers.IconOf(item) then
					New("ImageLabel", {
						BackgroundTransparency = 1,
						Image = Icon,
						ScaleType = Enum.ScaleType.Fit,
						Position = UDim2.fromOffset(6, 6),
						Size = UDim2.new(1, -12, 1, -12),
					}, Tile)
				else
					New("TextLabel", {
						BackgroundTransparency = 1,
						FontFace = Rows.ActionRowTitleFont,
						Text = string.upper(string.sub(item.Name or item.Id, 1, 1)),
						TextSize = 26,
						TextColor3 = Theme.Ink(White),
						TextTransparency = 0.5,
						Size = UDim2.fromScale(1, 1),
					}, Tile)
				end
			end

			local Hover = function(on)
				SmoothTween(Card.Frame, EaseFast, { BackgroundTransparency = on and 0.92 or 0.955 })
				SmoothTween(Stroke, EaseFast, { Transparency = on and 0.84 or 0.92 })
			end

			Card.Frame.MouseEnter:Connect(function()
				Hover(true)
			end)

			Card.Frame.MouseLeave:Connect(function()
				Hover(false)
			end)

			Card.Frame.MouseButton1Click:Connect(function()
				if type(config.Callback) == "function" then
					config.Callback(item.Id, item)
				end
			end)

			Card.Paint()
			Card.ShowIcon()

			return Card
		end

		Object.SetItems = function(_, items)
			Generation += 1

			local Mine = Generation

			for _, Card in Cards do
				-- the script may show this picture again later (guns > skins > back to guns)
				if typeof(Card.Item.Icon) == "Instance" then
					Card.Item.Icon.Parent = nil
				end

				Card.Frame:Destroy()
			end

			table.clear(Cards)
			Items = items or {}
			Query.Text = ""

			-- 30 cards a frame, as the picker does, so a long list does not hold one
			task.spawn(function()
				for index, item in Items do
					Cards[index] = MakeCard(item, index)

					if index % 30 == 0 then
						Fit()
						task.wait()

						if Generation ~= Mine then
							return
						end
					end
				end

				Fit()
			end)
		end

		Object.UpdateItem = function(_, id, changes)
			for index, item in Items do
				if item.Id ~= id then
					continue
				end

				for key, value in changes do
					item[key] = value
				end

				if Cards[index] then
					if changes.Icon ~= nil then
						Cards[index].ShowIcon()
					end

					Cards[index].Paint()
					Fit()
				end

				return
			end
		end

		Object.CleanUp = function()
			Generation += 1
			Object:RemoveAction(Row)
		end

		local Paint = function()
			local Palette = Theme.GetPalette()

			Count.TextColor3 = Palette.Muted
			Empty.TextColor3 = Palette.Muted
			Query.TextColor3 = Palette.Text
			Query.PlaceholderColor3 = Palette.Muted

			for _, Card in Cards do
				Card.Paint()
			end
		end

		Paint()
		ThemeListenFor(Object, Paint)

		Object.Signals[#Object.Signals + 1] = Query:GetPropertyChangedSignal("Text"):Connect(Fit)
		Object.Signals[#Object.Signals + 1] = Host:GetPropertyChangedSignal("AbsoluteSize"):Connect(Fit)

		-- no hover tip: AddAction would show the group's description over every card
		Row:SetAttribute("NativeHoverBound", true)
		self:AddAction(Row)
		Object:SetItems(config.Items)

		return Object
	end

	Library.CreateSeparator = function(self, config)
		config = config or {}

		local Object = setmetatable({ config = config }, self)
		Object.__index = Object

		table.insert(self.Actions, Object)

		local Parent = self.References["Actions"]
		local ParagraphInsetX = 16
		local HorizontalMargin = 16

		local Row = Instance.new("Frame")
		Row.Name = "ActionSeparator"
		Row.Visible = self.ParentObject.config.IsSelected
		Row.BackgroundTransparency = 1
		Row.BorderSizePixel = 0
		Row.LayoutOrder = Rows.ResolveActionsLayoutOrder(Object, config, Parent)
		Row.Size = UDim2.new(1, 0, 0, 17)
		Row.Parent = Parent

		local Line = Instance.new("Frame")
		Line.Name = "Line"
		Line.AnchorPoint = Vector2.new(0, 0.5)
		Line.BackgroundColor3 = Theme.GetPalette().SectionStroke
		ThemeListenFor(Object, function()
			Line.BackgroundColor3 = Theme.GetPalette().SectionStroke
		end)
		Line.BackgroundTransparency = 0.1
		Line.BorderSizePixel = 0
		Line.Position = UDim2.new(0, ParagraphInsetX, 0.5, 0)
		Line.Size = UDim2.new(1, -(ParagraphInsetX + HorizontalMargin), 0, 1)
		Line.Parent = Row

		Object.ParentObject = self
		Object.References = { Row, Line }
		Object.Signals = rawget(Object, "Signals") or {} -- keeps the theme listener added above
		Object.Threads = {}
		Object.Offset = 17

		Object.CleanUp = function()
			Object:RemoveAction(Row)
		end

		Helpers.BindOwnHoverDescription(self, Row, config)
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
		local ParagraphInsetX = 16
		local HorizontalMargin = 16
		local ParagraphPaddingTop = 2
		local ParagraphPaddingBottom = 8

		local Row = Instance.new("Frame")
		Row.Name = "ActionParagraph"
		Row.Visible = self.ParentObject.config.IsSelected
		Row.BackgroundTransparency = 1
		Row.BorderSizePixel = 0
		Row.LayoutOrder = Rows.ResolveActionsLayoutOrder(Object, config, Parent)
		Row.Size = UDim2.new(1, 0, 0, 20)
		Row.Parent = Parent

		local Body = Instance.new("TextLabel")
		Body.Name = "Body"
		Body.FontFace = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.SemiBold, Enum.FontStyle.Normal)
		Body.Text = config.Text or config.Description or ""
		Body.RichText = true
		Body.TextColor3 = Theme.GetPalette().Muted
		ThemeListenFor(Object, function()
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
		Object.Signals = rawget(Object, "Signals") or {} -- keeps the theme listener added above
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

		Helpers.BindOwnHoverDescription(self, Row, config)
		self:AddAction(Row)
		task.defer(SyncParagraphLayout)

		return Object
	end
	
	-- Every list a node can hold children in. A sub-tab has both Actions (always empty) and Labels,
	-- so all of them are walked, not just the first one found.
	Helpers.ChildListKeys = { "Actions", "Labels", "SectionOptions", "Sections", "Tabs", "Windows" }

	Library.Destroy = function(self)
		-- a second Destroy (or a parent's, after this node was destroyed on its own) is a no-op, so
		-- CleanUp can't run twice and unregister a newer control's keybind with the same id
		if rawget(self, "__Destroyed") then
			return
		end

		rawset(self, "__Destroyed", true)

		local CleanUp = rawget(self, "CleanUp")

		if CleanUp then
			self:CleanUp()
		end

		for _, Key in Helpers.ChildListKeys do
			local ObjectTable = rawget(self, Key)

			if type(ObjectTable) == "table" then
				-- each child's Destroy runs its own CleanUp
				for _, object in table.clone(ObjectTable) do
					object:Destroy()
				end

				table.clear(ObjectTable)
			end
		end

		for _, signal in self.Signals or {} do
			signal:Disconnect()
		end

		-- References also holds plain tables (a dropdown row's CheckBars); their instances go with the row
		for _, reference in self.References or {} do
			if typeof(reference) == "Instance" then
				reference:Destroy()
			end
		end

		for _, thread in self.Threads or {} do
			pcall(task.cancel, thread)
		end

		if rawget(self, "Windows") then
			Runtime.DisconnectOwnInterfaceConnections()

			if Library.KeybindForceShutdown then
				Library.KeybindForceShutdown()
			end
		elseif Library.KeybindShutdownInputWhenIdle and self.References then
			Library.KeybindShutdownInputWhenIdle()
		end

	
		if self.References then
			table.clear(self.References)
		end

		if self.Signals then
			table.clear(self.Signals)
		end

		if self.Threads then
			table.clear(self.Threads)
		end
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

			-- Enum indexing throws for names that aren't key codes (MouseButton1, a typo in a save)
			local Ok, KeyCode = pcall(function()
				return Enum.KeyCode[name]
			end)

			if Ok and KeyCode then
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
				Strip.Position = UDim2.new(1, -Rows.ActionRowTitleRightInset, 0.5, 0)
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
			local Raw = Persist.StateGet(KeybindStorageState, id)

			if Raw == nil then
				Raw = Persist.Recall("Keybind:" .. id)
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
					Persist.StateSet(KeybindStorageState, bindId, false)
					Persist.Remember("Keybind:" .. bindId, false)
				end

				Persist.StateSet(KeybindStorageState, id, keyName)
				Persist.Remember("Keybind:" .. id, keyName)
			else
				Persist.StateSet(KeybindStorageState, id, false)
				Persist.Remember("Keybind:" .. id, false)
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

			KeybindInputConnection = Runtime.TrackInterfaceConnection(UserInputService.InputBegan:Connect(function(input)
				if Runtime.KeybindInputGuard.IsChatInputFocused() then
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

				if Runtime.KeybindInputGuard.IsSuppressed() and (Token == "ButtonR2" or Token == "ButtonL2") then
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
			local IsNativeTheme = Theme.IsGlass()

			stroke.Color = IsNativeTheme and Theme.Ink(Color3.new(1, 1, 1)) or Palette.SectionStroke

			if listening then
				chip.BackgroundColor3 = KeybindActiveColor()
				chip.BackgroundTransparency = 0.35
				stroke.Color = KeybindActiveColor()
				stroke.Transparency = 0.35
				label.Text = "..."
				label.TextColor3 = Theme.Ink(Color3.fromRGB(255, 255, 255))
				label.TextTransparency = 0
				return
			end

			if keyName then
				chip.BackgroundColor3 = IsNativeTheme and Theme.Ink(Color3.new(1, 1, 1)) or KeybindIdleColor()
				chip.BackgroundTransparency = IsNativeTheme and 0.93 or 0.78
				stroke.Transparency = IsNativeTheme and 0.93 or 0.55
				label.Text = KeybindFormatDisplayName(keyName)
				label.TextColor3 = Theme.Ink(Color3.fromRGB(255, 240, 240))
				label.TextTransparency = 0.36
				return
			end

			chip.BackgroundColor3 = IsNativeTheme and Theme.Ink(Color3.new(1, 1, 1)) or KeybindIdleColor()
			chip.BackgroundTransparency = IsNativeTheme and 0.95 or 0.88
			stroke.Transparency = IsNativeTheme and 0.94 or 0.72
			label.Text = "-"
			label.TextColor3 = Theme.Ink(Color3.fromRGB(255, 240, 240))
			label.TextTransparency = 0.55
		end

		local KeybindCreateChip = function(parent, layoutOrder, displayText)
			local TextWidth = math.clamp(#displayText * 8 + 16, 26, 52)

			local Chip = Instance.new("ImageButton")
			Chip.AutoButtonColor = false
			Chip.ImageTransparency = 1
			Chip.BackgroundColor3 = Theme.Ink(Color3.new(1, 1, 1))
			Chip.BackgroundTransparency = 0.93
			Chip.BorderSizePixel = 0
			Chip.LayoutOrder = layoutOrder
			Chip.Size = UDim2.new(0, TextWidth, 0, 24)
			Chip.Parent = parent

			local Corner = Instance.new("UICorner")
			Corner.CornerRadius = UDim.new(0, 7)
			Corner.Parent = Chip

			local Stroke = Instance.new("UIStroke")
			Stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			Stroke.Color = Theme.Ink(Color3.new(1, 1, 1))
			Stroke.Thickness = 1
			Stroke.Transparency = 0.93
			Stroke.Parent = Chip

			local Label = Instance.new("TextLabel")
			Label.FontFace = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.ExtraBold, Enum.FontStyle.Normal)
			Label.FontSize = Enum.FontSize.Size14
			Label.Text = displayText
			Label.TextColor3 = Theme.Ink(Color3.fromRGB(255, 240, 240))
			Label.TextTransparency = 0.36
			Label.TextScaled = false
			Label.TextSize = 14
			Label.BackgroundTransparency = 1
			Label.BorderSizePixel = 0
			Label.AnchorPoint = Vector2.new(0.5, 0.5)
			Label.Position = UDim2.new(0.5, 0, 0.5, 0)
			Label.Size = UDim2.new(1, -6, 0, 16)
			Label.ZIndex = 2
			Label.Parent = Chip

			Chip.MouseEnter:Connect(function()
				if Theme.IsGlass() and Chip.Interactable ~= false then
					SmoothTween(Chip, EaseFast, { BackgroundTransparency = 0.87 })
					SmoothTween(Stroke, EaseFast, { Transparency = 0.85 })
				end
			end)
			Chip.MouseLeave:Connect(function()
				if Theme.IsGlass() then
					SmoothTween(Chip, EaseFast, { BackgroundTransparency = 0.93 })
					SmoothTween(Stroke, EaseFast, { Transparency = 0.93 })
				end
			end)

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
					Persist.StateSet(KeybindStorageState, bindId, false)
				end

				Persist.StateSet(KeybindStorageState, id, keyName)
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
			local IsNativeTheme = Theme.IsGlass()

			if enabled then
				button.BackgroundColor3 = KeybindActiveColor()
				button.BackgroundTransparency = 0.76
				stroke.Color = KeybindActiveColor()
				stroke.Transparency = 0.45
				icon.ImageColor3 = Theme.Ink(Color3.fromRGB(255, 255, 255))
				icon.ImageTransparency = 0
				return
			end

			button.BackgroundColor3 = IsNativeTheme and Theme.Ink(Color3.new(1, 1, 1)) or KeybindIdleColor()
			button.BackgroundTransparency = IsNativeTheme and 0.93 or 0.88
			stroke.Color = IsNativeTheme and Theme.Ink(Color3.new(1, 1, 1)) or Palette.SectionStroke
			stroke.Transparency = IsNativeTheme and 0.93 or 0.45
			icon.ImageColor3 = Theme.Ink(Color3.fromRGB(255, 240, 240))
			icon.ImageTransparency = 0.42
		end

		local NotifyCreateButton = function(parent)
			local Button = Instance.new("ImageButton")
			Button.Name = "NotifyToggle"
			Button.AutoButtonColor = false
			Button.ImageTransparency = 1
			Button.BackgroundColor3 = Theme.Ink(Color3.new(1, 1, 1))
			Button.BackgroundTransparency = 0.93
			Button.BorderSizePixel = 0
			Button.LayoutOrder = 0
			Button.Size = UDim2.new(0, 24, 0, 24)
			Button.Parent = parent

			local Corner = Instance.new("UICorner")
			Corner.CornerRadius = UDim.new(0, 7)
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
			Icon.Size = UDim2.fromOffset(13, 13)
			Icon.ImageContent = Content.fromUri(MenuIcons.Notification)
			Icon.ZIndex = 2
			Icon.Parent = Button

			Button.MouseEnter:Connect(function()
				if Theme.IsGlass() and Button.Interactable ~= false then
					SmoothTween(Button, EaseFast, { BackgroundTransparency = 0.87 })
					SmoothTween(Stroke, EaseFast, { Transparency = 0.85 })
				end
			end)
			Button.MouseLeave:Connect(function()
				if Theme.IsGlass() then
					SmoothTween(Button, EaseFast, { BackgroundTransparency = 0.93 })
					SmoothTween(Stroke, EaseFast, { Transparency = 0.93 })
				end
			end)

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
					NotifyFlags[id] = Persist.StateGet(NotifyStorageState, id) == true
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

				titleLabel.Size = Rows.ActionRowTitleSize(Rows.ActionRowTitleRightInset + StripWidth)
			end

			local UpdateDisplay = function()
				local BoundName = KeybindBindingsById[id] and KeybindBindingsById[id].KeyName
				local Listening = KeybindListeningId == id

				KeybindApplyChipStyle(ChipButton, ChipLabel, ChipStroke, BoundName, Listening)

				if NotifyButton then
					NotifyApplyStyle(NotifyButton, NotifyIcon, NotifyStroke, NotifyFlags[id] == true)
				end

				local DisplayName = Listening and "..." or KeybindFormatDisplayName(BoundName)
				local TextWidth = math.clamp(#DisplayName * 8 + 16, 26, 52)

				ChipButton.Size = UDim2.new(0, TextWidth, 0, 24)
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
					Persist.StateSet(NotifyStorageState, id, Enabled)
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

				-- only this control's entry: a newer control may have registered the same id since
				local Pending = KeybindPendingRegistry[id]

				if Pending and Pending.Object == object then
					KeybindPendingRegistry[id] = nil
				end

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

				-- a destroyed control's References table rebuilds parts on access, so check the flag
				if not Object or rawget(Object, "__Destroyed") then
					KeybindPendingRegistry[id] = nil
					continue
				end

				local References = Object.References

				if not References then
					continue
				end

				if Entry.Index == "CreateToggle" then
					local Config = Object.config

					KeybindAttachAction(id, Object, Entry.KeybindOption, References["ActionToggle"], References["InputBox_3"], Rows.ActionRowToggleControlWidth, References["TextLabel_5"], function()
						if Config.Locked then
							return
						end

						Config.State = not Config.State
						Object:UpdateState()
						-- saved like a click on the toggle, so the next load keeps it
						Persist.Remember(Persist.ControlId(Config), Config.State == true)

						if Object.ReportEnabled then
							Object.ReportEnabled()
						end

						if Config.Callback then
							task.spawn(Config.Callback or NoCallback, Config.State)
						end
					end, true)
				elseif Entry.Index == "CreateButton" then
					local Config = Object.config

					KeybindAttachAction(id, Object, Entry.KeybindOption, References["ActionButton"], References["InputBox_2"], Rows.ActionRowButtonControlWidth, References["TextLabel_3"], function()
						if Config.Locked then
							return
						end

						if Object.Updated then
							Object:Updated()
						end

						if Config.Callback then
							task.spawn(Config.Callback or NoCallback)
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
				Runtime.TrackInterfaceConnection(UserInputService:GetPropertyChangedSignal("KeyboardEnabled"):Connect(KeybindTryAttachPending)),
				Runtime.TrackInterfaceConnection(UserInputService:GetPropertyChangedSignal("GamepadEnabled"):Connect(KeybindTryAttachPending)),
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
			Persist.StateSet(NotifyStorageState, id, NotifyFlags[id])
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
				local TextWidth = math.clamp(#DisplayName * 8 + 16, 26, 52)

				ChipButton.Size = UDim2.new(0, TextWidth, 0, 24)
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

				Persist.Remember(Persist.ControlId(Config), Persist.ChoiceValue(Config, Config.Options))

				if Config.Callback then
					task.spawn(Config.Callback or NoCallback, Selected, true, Config.Options)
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
						task.spawn(Config.Callback or NoCallback, "__toggle", Config.State, action.ConfigOptions)
					end
				end

				Persist.Remember(Persist.ControlId(Config), Persist.ChoiceValue(Config, action.ConfigOptions))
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
						Persist.StateSet(Config.StateKey, "SelectedOptions", SelectedNames)
					else
						Persist.StateSet(Config.StateKey, "SelectedOption", Selected)
					end
				end

				if type(action.CloseMenu) == "function" then
					action:CloseMenu()
				end

				if type(action.Rebuild) == "function" then
					action:Rebuild()
				end

				Persist.Remember(Persist.ControlId(Config), Persist.ChoiceValue(Config, Config.Options))

				if Config.Callback then
					task.spawn(Config.Callback or NoCallback, Selected, Selected ~= nil)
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
					Value = Persist.ColorRgb.UnpackRgb(Value, Color3.fromRGB(255, 255, 255))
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

				-- CreatePicker: back to its Default keys (none when it has no Default)
				if rawget(action, "IsPicker") == true then
					local Factory = FactoryValue(action.config)

					action:SetValue(type(Factory) == "table" and Factory or {}, true)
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
				Persist.StateSet(NotifyStorageState, id, false)
			end

			KeybindRefreshDisplays()
			Persist.RecordsDirty = true
			Persist.WriteRecords(true, true)
			Persist.Notice("Reset", "Features are back to default")
		end
	end
	
	Library.Theme = Theme
	Library.Save = Save
	Library.SetAutoSave = Persist.SetAutoSave
	-- Acrylic switch, the same one as Settings > Acrylic (saved). Library.SetAcrylic(false) and
	-- Library:SetAcrylic(false) both work.
	Library.SetAcrylic = function(first, second)
		local Enabled = first

		if type(first) == "table" then
			Enabled = second
		end

		Theme.SetBlur(Enabled ~= false)
	end
	Library.GetAcrylic = function()
		return Theme.GetBlur()
	end
	-- Settings > Transparency from a script (saved): 0 a solid window, 50 the normal glass, 100
	-- very clear. Library.SetTransparency(30) and Library:SetTransparency(30) both work.
	Library.SetTransparency = function(first, second)
		local Percent = first

		if type(first) == "table" then
			Percent = second
		end

		Theme.SetTransparency(Percent)
	end
	Library.GetTransparency = function()
		return Theme.GetTransparency()
	end
	Library.IsAutoSaveEnabled = Persist.IsAutoSaveEnabled
	Library.SaveConfig = Persist.SaveFeatureConfig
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
		return Persist.Recall(id)
	end
	Library.BindState = function(store)
		Persist.StateStore = store
		Persist.LoadAutoSave()
		Persist.ApplyAutoSave(Persist.AutoSaveOn)
	end

	return Library
end)()
