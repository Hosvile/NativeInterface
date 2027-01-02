# Changelog

Newest first. Changed something? Add a line under today: `- Name: what changed`

## 2027-01-03

- Hosvile: a dropdown you clear with Unselect All stays cleared on the next run, also when its options were never shown

## 2027-01-02

- Hosvile: lyrics go away while a song is paused, in 3D and on the screen, and the line comes back when you resume
- Hosvile: when the YouTube and Spotify converter hits its monthly limit, the Music tab tells players to set up their own free Apify key

## 2026-12-31

- Linh: the menu and key screen don't error anymore if you run them before the game's camera is there
- Linh: the menu stays sharp on low graphics now, the text used to go soft there
- Linh: the New Year letters write themselves now, click one to see it all at once
- Linh: the New Year mail and Nate's party hat wait for January 1 like the theme, even if your script picks `"NewYear"` itself
- Linh: added `Library.Version` and `Library.Channel`, players see them at the bottom of Settings, where Nate hides. Clicking there copies their version, executor and window size for bug reports
- Hosvile: closed dropdowns no longer do work every frame while they are hidden, so the menu costs less FPS

## 2026-12-30

- Linh: the New Year theme is only there January 1 to 6, Hanukkah comes out January 1 and stays
- Linh: added Volt, purple and black
- Linh: Nate is on the key screen by default now, use `Mascot = false` if you don't want him
- Linh: the holiday looks load by themselves now, you don't need the `Library.Holiday` line anymore, set it to `false` if you don't want them
- Linh: scrolling is smooth now, with a scroll bar that's easier to grab and soft edges on the page
- Linh: after the mail, Nate brings the New Year and Hanukkah themes to Settings and changes the menu to New Year, only once a year

## 2026-12-29

- Linh: the docs are in markdown now, not at the top of init.luau
- Linh: a notification's button doesn't cover the text anymore
- Linh: Nate's holiday looks are in `Utility/Holidays.luau` now, off until you set `Library.Holiday`, then it picks one by the date
- Linh: he has a New Year look, with a party hat and mail after the key
- Linh: soft text is easier to read in every theme, use `Theme.QuietText` and `Theme.HintColor()` for yours
- Linh: hovering a card or its rows doesn't pop up the card's description anymore
- Linh: new blur, all inside CoreGui now, nothing in the camera or Lighting anymore, and it's light on fps
- Linh: rows stay in the order you add them, a slider could drop to the bottom of its card
- Linh: text rows and paragraphs keep the right spacing when Size isn't 100%
- Linh: added the New Year and Hanukkah themes, they come with their own little decorations
- Linh: hiding the menu keeps Settings open, it used to bring you back to Home
- Linh: the New Year mail opens after the menu loads now, once a day, so people who use `script_key` get it too

## 2026-12-28

- Linh: redid the Settings page
- Linh: added CreateWindow({ AutoExecute = "your loader" }), reopens the menu after a server hop
- Linh: added Ocean, White, Sakura and Forest
- Linh: added Theme.Ink(color), use it for white stuff or White theme breaks
- Linh: added the Match highlight, it follows the theme
- Linh: new key screen, click the logo to switch 3D and 2D
- Linh: Home's 3D parts are in CoreGui now, not the camera
- Linh: blur stays in place far from the map center, it used to flicker and slide
- Music: Sway, a toggle that is on at first. 3D lyrics drift, ride a wave and pulse with the song.
- Music: 3D lyrics no longer sink into the ground.
- Music: Volume Boost, a slider that makes songs up to 10 times louder.
- Music: a new 3D line pushes the older ones up instead of replacing them. Up to three stay, fade more with each new line, and are gone after 8 seconds. Lyric Stack, a slider, sets how many: 0 to 3.
- Music: a song that does not report as loaded after 2.5 seconds is played anyway. If it does not move, it is tried again, 3 times in all.
- Music: new first settings. The visualizer is on, in 3D with 16 bars, and the glow is 10%. Settings a player already saved stay.
- Music: gradient and glow for the lyrics, and a visualizer of glowing bars with a reflection that follows the song's spectrum, in 3D or on the screen. Size, height, bars and colors are in the tab's options.

## 2026-12-27

- The window can be dragged off the left, right and bottom of the screen. 36 pixels stay on to drag it back by. The search, minimize and close buttons drag the window too.
- Long sessions: closed notifications and dropdown rows are let go of. The library kept every instance it ever made. Controls stop listening to the mouse once it leaves them, and CreateMiniDropdown drops the old rows' connections on each UpdateOptions.

## 2026-12-25

- Music: players can add their own Apify key in the tab's options. It is used before the script's.
- Music: YouTube and Spotify links work in every script, through the library's Apify token. CreateWindow's MusicToken replaces it (see MUSIC).
- Music: a link box over the song list. With CreateWindow's MusicServer it downloads YouTube and Spotify links as MP3s, with title, artist and cover (see MUSIC).
- Music: Camera Lock lets go while shift lock or first person is on. It used to turn the character away from where the player aimed.
- Music: songs can be deleted from the list. The search also finds albums in the Internet Archive's music collections, and downloads from a pasted link.
- Music: Follow Time, a slider for how long 3D lyrics move with the camera, 0 to 2.5 seconds, 0.6 at first.
- Music: 3D lyrics move with the camera for 0.3 seconds before they stay in place. They always appear whole on the screen. Camera Lock, a new option, glides the camera from line to line.
- Music: a song that does not load is tried 3 times, and a song that repeats is no longer loaded again.
- Music: the song list always says how to add songs, and its search box finds free ones on Audius and downloads them.
- Music: a tab that plays the songs in Native/Interface/Music, with synced lyrics on the page, on the screen and in the 3D world, and a mini player while the menu is closed. Every window has it, unless CreateWindow gets Music = false (see MUSIC).

## 2026-12-24

- CreateKeySystem: the Discord and link icons load with getcustomasset from the repo's Assets, or from Roblox without it.
- CreateKeySystem: a good key turns the button green while the panes slide apart and everything fades together, in 0.2 seconds. The panel used to swing edge on, which squashed it.
- CreateKeySystem: Buy is gold text with a soft light in place of a gold button. Its panes are more solid than the window, so the world does not show through the text on low graphics. A status without a kind goes away after 5 seconds.
- CreateKeySystem: the avatar is behind the panel, so a big one cannot cover text. Site, Buy and Mascot are new, all off unless the script asks.
- Home and the key screen turn toward the mouse. They turned away from it.
- CreateKeySystem is two panes of the window's glass at a slight angle, with the window's flat controls, and it swings open on a good key. Link buttons take a Color. Home's stage sits further from the camera, so its text no longer wobbles far from the map's origin.
- CreateKeySystem: a key screen on Home's 3D stage, before any window. The script supplies Check and the links. Home's stage is now Helpers.CreateStage, shared by both.
- CreateHome's 3D panels are the window's glass: no dark layer over the world, one accent glow across the cards, and the Acrylic blur behind them. Acrylic can blur behind a tilted SurfaceGui panel.
- CreateHome HideGameUi uses Roblox's own UI switch. Turning each gui's Enabled off is now only the fallback.
- CreateHome is 3D: tilted panels over a dimmed world, the avatar, a greeting and a dock of tabs, in the window's glass, glow and gradients. HideGameUi hides the game's own UI meanwhile. Flat = true, or a small screen, keeps the page in the window.
- CreateHome: a tab of live cards (value, progress, stats, buttons) and a chip for every toggle that is on.

## 2026-12-23

- Settings > Auto Execute, the first card: code that runs again after a server hop or rejoin. Saved per game in its own file.
- The page and the tab list no longer overscroll on touch, which left a gap above the sections. A tab opens at its top instead of where the last tab was scrolled to. Destroying a card removes its gap too. A section with no sub-tabs takes no room, and wrapped pills have the right height as soon as their tab opens after a resize.
- CreateGrid: picture cards on the page with a count and a search box. Clicking a card runs Callback(id, item). SetItems swaps the list, UpdateItem repaints one card.

## 2026-12-20

- CreatePicker: a row whose field opens a card sheet over the window (search, group tab pills with counts, hide completed, icon cards with option chips, Clear and Done). Value is the list of picked keys, saved in state.json; Settings > Reset puts Default back. Window.DesignHost is the frame it opens in.

## 2026-12-19

- An open window shows the mouse icon while the mouse is unlocked (MouseBehavior Default), so games that hide the cursor while unlocked still show one. It never changes the lock; closing the window restores the game's icon setting. CreateWindow ForceCursor = false opts out.

## 2026-12-17

- Turning Acrylic off immediately unbinds its render steps, removes its plates and effect, and restores game depth of field without waiting for the normal fade.
- Collapsed dropdowns wait to build their option rows until opened. The row builder resumes from its last unbuilt option instead of rescanning every built row each frame.
- Window dragging applies only the latest pointer position once per rendered frame, avoiding redundant layout work from multiple input events.
- Dropdown rows outside the viewport detach from the scrolling frame; the canvas preserves full list height.

## 2026-12-16

- Library body, CreateWindow and Theme.Mount keep their state in tables (see STRUCTURE), so the file compiles on executors that count every local. CreateWindow had 201 at the color picker. No API change.
- Acrylic keeps the game's own depth of field off for every frame it blurs and gives it back as soon as nothing is blurred. A game effect switched back on (Fisch) used to merge with it and blur the whole scene, also with the window minimized.
- A blurred surface stops blurring the frame it, a parent, or its ScreenGui hides. Closed lists and a hidden watermark no longer leave the blur up for a moment.
- Settings > Acrylic (On / Off) switches every blur, saved as "Acrylic". Library.SetAcrylic / GetAcrylic, Window:SetAcrylic, CreateWindow Acrylic = false.
- Acrylic replaces plates and its effect when a game destroys them (it used to error every frame with no blur), and places the plates after every other render step so a late camera move cannot drop the blur for a frame.
- Dropdown rows build in a time slice of each frame shared by every dropdown, lists on screen first, and a new row no longer re-applies the lock state to every row before it. A big script's load dip is shallow and spread over a few seconds instead of deep (690-row test menu, uncapped: 45-52 fps for a second before, 126-176 fps for about three seconds now).
- Settings > Transparency: a 0-100% slider for how see-through the menu is (50% is the old look, 0% solid), saved as "Transparency". Library.SetTransparency / GetTransparency, Theme.SetTransparency / GetTransparency / ListenTransparency. Theme.SetOpacity names map onto it (see TRANSPARENCY).
- Settings > Acrylic Off now saves. "Acrylic" was not in the saved keys, so the switch went back to On after a rejoin.
- Tab and sub-tab switches fade the page in without sliding the whole page list, which hitched on big scripts (worst frame 12.5 ms, 7 ms without). CreateWindow PageSlide = true keeps the slide.
- Rows added to a card queue one re-layout of their sub-tab per frame instead of one each. A big script no longer has a 70-130 ms frame right after it loads.
- The cursor guard listens to each object once. Dropdown rows that scroll out of view and back used to add a listener every time.

## 2026-12-15

- Native skin: Native theme is the default (glass window, accent glow, Nunito). Palette keys Popover and Faint. Dark, Midnight, Graphite kept.
- Window chrome: brand mark, gradient tab pills, top bar with page title, search, minimize, close. Footer shows in Full mode only.
- CreateWindow OnCloseClick(window) for the X button (default minimizes). Window.SetPageTitle(text). Window.Skin.
- Section options are round pills. CreateLabel is a card with chevron, count badge, row hairlines. Header click folds it. CreateLabel Collapsed, label:SetCollapsed.
- Rows are 58 px. Row Description shows as a second line under the title (row 74 px). CreateWindow InlineDescriptions = false keeps hover-only tips. object:SetDescription.
- Switch, slider, mode, toast tile and bar use the accent-to-gold gradient. Switch off is a faint white track.
- CreateButton is a gradient pill sized to ButtonText (default "Click"), no cursor icon. button:SetButtonText.
- CreateMiniDropdown is a field with a chevron. List rows are 40 px with a check on the chosen one. 5+ options get a filter box.
- CreateColorPicker shows the hex as quiet text and a 32 px swatch on the right. The hex is still editable.
- Key chips are 28 px tall and sit beside the switch or button instead of over it.
- Minimize and restore fade and slide instead of zooming, so big scripts do not stutter. CreateWindow WindowScaleAnimation = true keeps the zoom.
- Hover tips clear when the row scrolls away, its card folds, its page hides, or the window minimizes. Window:GetHoverTipOwner.
- Section option pills wrap onto more lines when they do not fit, so every pill can be seen and clicked. CreateSection WrapOptions = false keeps the sideways scroller.
- Dropdown rows scrolled out of view park their contents outside the window, so dragging, minimizing and reopening a big script stay smooth.
- The window blur fades with the window on minimize and reopen. The glass tilts away from the sun and moon so it no longer shows a white glint.
- Sections always take the full page width, one per row. A wide window no longer puts two side by side.
- Removing a dropdown option no longer errors on the row's check-mark table, so player lists update when someone leaves.
- Changing theme, accent, primary, opacity or blur (or leaving Full) after a grip resize keeps the window's content at the new size. It used to go back to the size from load and spill past the edge.
- Theme listeners run one by one in pcall and leave with their control on Destroy, so a removed option no longer stops every later control from recoloring.
- Settings Save and Library.SaveConfig write state.json when Auto Save is off. They used to say "Already saved" without writing.
- root:Destroy() runs to the end, and Window:Destroy() reaches every group and control, so keybinds stop with the menu. A second Destroy does nothing.
- Dropdown search matches plain text; ( [ % no longer error. Dropdowns without Options work. Single-select fires one callback per pick. Select All count no longer drifts.
- Size slider follows the mouse while it rescales the menu and saves once on release. The hex box keeps what you type. Settings put the Full layout status bar back right on close.
- Menu key pressed twice quickly reopens the menu. Dropping the window keeps it on screen. Grabbing it during the open slide no longer jitters. Minimize closes an open mini dropdown.
- Toggle hotkeys save the new state. Mouse buttons can be bound. A destroyed toggle's keybind no longer comes back.
- Clicks count when the control slides away under a still pointer (sub-tab pills during the page slide), so a quick second click is no longer dropped. A press may move 8 px and still click.
- CreateLabel Collapsed hides its rows from the start. CreateInput works without a Callback. CreateSlider accepts Min above Max and Increment 0. SetButtonText resizes the button.

## 2026-12-14

- CreateInput value stays 14px. TextScaled is off, and a long value truncates at the end instead of shrinking.
- CreateReadout is a status line: title on the left, wrapping text on the right. It is not a text box.
- Caller text is rich text: brand, version, tabs, section names, label titles and descriptions, row titles, paragraphs, readouts, option names, suffixes, mode names, lock reasons, toasts, search hits, and hover tips. Typed boxes stay plain.
- CreateLabel title width uses the card width after the menu scale, so a long header fits instead of wrapping in a short box.

## 2026-12-13

- Full max fills the safe area. Tabs sit on top at 160 by 42, search stays on that row, and sections use up to three columns. Window puts the sidebar back, including tab width. Saved as FullMax.
- Settings > Reset script puts every feature back to its default, writes state.json, and runs OnSettingsReset so the host can flush its own config. Menu colors stay.

## 2026-12-12

- The window's real size is the scaled size, and it stays inside the safe area so a landscape phone does not clip it.

## 2026-12-11

- The menu stays at its design size and scales down when the screen is too small, including landscape phones.

## 2026-12-10

- Settings cards sit in two columns and use the same section color and outline as the menu.

## 2026-12-09

- Toasts are compact cards in the menu colors, about 15% larger. A new toast slides in after the stack lifts, then the older ones move down. Five stay on screen. Errors stay red and saves stay green.
- Settings has a notice corner. Notices stack out from the corner you pick.

## 2026-12-07

- Auto Save writes each control to Native/Interface/state.json. Read it with control:Get or Library.GetState. Off keeps later edits until Save. Menu theme still uses settings.json.
- Auto Save starts off. A saved AutoSave value in settings.json still wins. A new Auto Save notice replaces the previous one.
- CreateMiniDropdown list takes the click, so the control under the open list is not clicked too.
- CreateMiniDropdown list header uses the muted text color so it does not look like a choice.
- CreateMiniDropdown list scrollbar overlays the rows instead of shifting them.
- CreateMiniDropdown chosen rows and the open chip use the accent. The list header shows the dropdown name, and the list is parented to the window like search suggestions.
- CreateMiniDropdown: name on the left, current choice on the right. Control and Section colors follow theme, accent, primary, and opacity. MultiSelect writes SelectedOptions.
- CreateMiniDropdown: compact choice chip, list opens under it, accent on the selected row. Order, Suffixes, ShowValue, StateKey.
- Dropdown suffix sits beside the option name. It no longer pins to the far edge, so it stays off the scrollbar and Unselect All.
- Keybound toggles: bell left of the key chip. On sends a toast when that feature is enabled. Saved in States["Notifies"].
- Keybind set no longer blocks the new key for 0.35s. Losing textbox focus no longer cancels the listen, and the pressed key is applied immediately.
- Keybind input no longer reads InputObject.Target.
- Window footer: version pill, ping, live sync, hover tip, minimize key.
- Toasts are compact cards: kind color bar, icon tile, title, one description line, close.

## 2026-12-06

- Lock badge draws its padlock. The core MenuButtonLocked texture was not showing next to the reason.
- CreateDropdown Suffixes is painted with the first row build. Market catalogs pass Options and Suffixes together.
- Dropdown option Suffix is display-only. The option key stays the data name. UpdateOptions suffixes is only for a later list change.

## 2026-12-05

- Single file, no requires. Chrome icons are inlined. Appearance saves to Native/Interface/settings.json. Host calls Library.BindState(store) for keybinds and dropdown choices.

## 2026-12-03

- Library owns its service connections and disconnects them on root Destroy and on the next interface load. Color and keybind-guard helpers are inlined.
- Identity icons (tabs, search, settings, section headers, notifications) come from @modules/menu-icons. Brand and the minimized chip stay the Native leaf. Control glyphs unchanged.

## 2026-11-06

- UpdateOptions reapplies the saved single-select choice so load does not leave SelectedOption unset.
- Section and button hovers lighten the live accent instead of the old red.

## 2026-10-22

- CreateDropdown header toggle is inset inside the field (clears the corner) and the value text centers on that row.

## 2026-10-20

- CreateColorPicker: floating ScreenGui popover (SV + hue + RGB); States {R,G,B}.

## 2026-10-13

- CreateNotification: compact top-right toast layout, optional callback action, no rotating accent.

## 2026-10-07

- Section LayoutBaseSizes for multi section-option tabs; label group height from row bounds; dropdown panel order + relayout on fit height.
- CreateLabel description uses TextBounds auto height (no TextScaled); header grows with wrapped copy.
- Label header content padding (top/bottom/sides) and icon aligned to title+description block.
- CreateLabel group card height includes bottom padding; fit dropdown height accounts for canvas + multi-select footer.
- Action row titles (button/toggle/slider/input/dropdown/mode): ApplyActionRowTitleLabel, 14px semibold, TextScaled off, offset width reserve (no 0.625/0.375 label split).
- CreateLabel Frame_11 header-only (no group-span overflow); action row clip; stable Actions layout order; mode strip width reserve.
- Frame_11 clamped to header content (never LabelHeaderHeight gap fallback); layout order per section option; mode segments fixed height.
- CreateLabel Frame_11 spans label block (header + rows until next ActionLabel); ActionLabel list height stays header-only.
- ActionLabelGroupGap spacer between consecutive CreateLabel groups on the same section option.
- CreateLabel group card height uses max(absolute bbox, summed row fallback) so all owned rows stay inside Frame_11.
- CreateLabel group card height from label.Actions rows; ActionLabelGroupGap after previous label max LayoutOrder; gap on previous label.
- CreateLabel inter-label gap 15px; group card bottom inset 16px.
- CreateLabel group card bottom inset 20px; reserve Actions height on last label so SectionFrame does not clip card.
- Multi-label groups: card bottom inset in enlarged ActionLabelGroupGap; last label keeps full bottom inset + Actions reserve.
- CreateLabel Frame_11 capped at GroupGapFrame top; inter-label gap back to LabelGroupBetweenGap only.
- Actions height always includes last-group card bottom reserve; Frame_11 fills to gap top between labels.
- CreateLabel inter-label gap 8px; Frame_11 stops before pre-gap list padding.
- CreateLabel ActionLabelGroupGap height 2px.
- Remove ActionLabelGroupGap list item; inter-label spacing = Actions UIListLayout padding (2px); GroupBoundaryLabel caps Frame_11.
- CreateLabel Frame_11 height from label.Actions only (no gap instances, no AbsolutePosition cap); HasFollowingLabel toggles bottom inset.
- RelayoutSectionOptionLabelOrders keeps each label block contiguous (header then rows) in Actions list order.
- CreateLabel inter-label ActionLabelGroupGap 6px; relayout inserts gap between label groups.
- CreateLabel inter-label ActionLabelGroupGap 4px.
- CreateLabel group card bottom inset 12px (last) / 4px (mid); matches LabelContentPadBottom.
- CreateLabel inter-label ActionLabelGroupGap 2px (LabelGroupBetweenGap).
- CreateLabel inter-label gutter 8px (0px spacer + list padding); mid card bottom 6px.
- Navigation search TextBox: TextScaled off, 14px type; placeholder contrast lifted above body muted gray.
- CreateLabel group title line metrics use 18px row height baseline with TextBounds wrap growth.

## 2026-09-29

- CreateNotification: CleanUp removes from Window.Notifications (fixes max-3 infinite loop).
- Section Options: horizontal OptionScroller + auto-width chips (many sub-tabs visible).
- CreateLabel group Frame_11 uses per-label group height (until next ActionLabel), not full Actions list.
- CreateParagraph/Separator: align with label description (42px), auto height, visible rule + padding.
- Lifecycle Destroy order; keybind hot-plug registry; SetText/SetState APIs; search keyboard nav; CreateSeparator/Paragraph; toast Kind/max 3; settings gear callback; empty Label Description layout.
- METHOD catalog rewrite; keybind gating; search on ScreenGui.
- SAMPLE section: CreateButton/Toggle/Slider/Mode/Toast + Lock/Keybind matrices.
