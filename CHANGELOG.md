# Changelog

All notable changes to this project are documented here. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and the project uses
[Semantic Versioning](https://semver.org/).

## [Unreleased]

## [1.1.6] - 2026-12-18

### Added

- A Screen Recording guide opens at launch while access is off: **Open System
  Settings** goes straight to the right page and adds Clipt to the list, and
  **Relaunch Clipt** restarts it so the permission takes effect. It closes by
  itself once access is on.
- Dimmed selection has an intensity slider, 0–10; 5 is the old fixed dim.

### Changed

- Frost runs 0–10, where 10 is the old 3; the old 4–16 were never useful.
  Saved frost scales over (3 or more becomes 10). Frost and Dim share one
  **Intensity** row that follows the chosen background. Default 5 for both.
- The × in the Settings window sits exactly in the middle of its circle.

### Removed

- The "Esc closes the window and…" setting: Esc in the editor always discards,
  like × and ⌘W.

## [1.1.5] - 2026-12-17

### Changed

- Selected tools, menu rows and the ••• button (while a hidden tool is in use)
  show a pale blue icon on a blue-tinted tile, a fixed blue that reads clearly
  on light and dark screenshots instead of the system accent colour.

## [1.1.4] - 2026-12-17

### Fixed

- Tab takes the colour under the pointer while a toolbar menu is open, such
  as the ••• menu showing a hidden pointer colour.

## [1.1.3] - 2026-12-17

### Fixed

- A gap separates the toolbar band from the top of the image.
- Toolbar menus no longer show a blue focus ring on a row when they open.
- Settings opens focused when chosen from the menu bar menu; it logs whether
  Clipt became active and the window took focus.

## [1.1.2] - 2026-12-17

### Changed

- Arrows have an open head: two round-ended wings at 40°, drawn at the line
  width, ending where you release.
- The toolbar sits on a slightly lighter frosted band with a faint line below
  it, so it reads apart from the image.
- The close button is a small grey circle, like the system's.
- The colour readout is smaller, so it lines up with the toolbar icons.
- A tool and its ▾ (shapes, hide, colour) light up together under the pointer.
- Hidden items open from a ••• button the size of the other buttons. Their
  menu never scrolls: it opens in two columns of about equal height when one
  column would be too tall.

### Fixed

- Settings opens focused, so its switches show their colour straight away.

## [1.1.1] - 2026-12-17

### Fixed

- The highlight on a row in the toolbar's menus follows the menu's rounded
  corners, so the gap around it stays even.

## [1.1.0] - 2026-12-17

### Added

- Edit Toolbar… now covers the whole toolbar. Everything except × can be
  hidden or dragged anywhere, across the dividers: tools, Select Text, Width,
  Colour, the pointer colour, Undo, Redo, Share, Save and Copy. The two
  dividers and the gap before Share can be moved too. While editing, every
  item is a compact tile so the whole toolbar fits, and a tray below it holds
  the hidden items, Reset to Default and Done.
- Hidden items wait in the ▾ menu at the right end of the toolbar, grouped
  under Tools, Style, History and Output. Width and Colour show their choices
  there, and Undo, Redo, Share, Save and Copy are rows with their shortcuts.

### Changed

- The colour control is now two items: the current colour with its palette,
  and the colour under the pointer with its Tab hint.
- The ▾ menu of hidden items sits at the right end of the toolbar.
- A shown item returns to its usual place instead of the end of the toolbar.

## [1.0.0] - 2026-12-17

The first stable release: everything from 0.1 to 0.11, plus a polish pass.

### Fixed

- With Caps Lock on, ⌘V, ⌘X and ⌘A in the editor's text box and ⌘W in Settings
  work again.
- ⌘C, ⌘V, ⌘X, ⌘A and ⌘Z work in the Save panel's name field. Recording a
  shortcut in Settings still takes every key.
- Letters that aren't a tool shortcut, and Shift-Tab, no longer beep or move
  focus around the toolbar.
- The colour under the pointer clears when you switch to another app.
- The editor's tool, colour, width and toolbar layout are saved as you change
  them, so quitting Clipt with the editor open keeps them.
- A save that fails shows an alert instead of doing nothing.
- Text notes turn Windows-style and other unusual line breaks into normal ones
  and drop blank lines at the end.
- A perfectly flat redact or pixelate drag no longer adds an invisible mark.
- The **Tab** hint next to the pointer colour stays on one line.

## [0.11.3] - 2026-12-17

### Fixed

- Closing Settings while the editor was open hid the editor too, and Clipt then
  ignored the shortcut and **Capture** until it was restarted. Closing either
  window now leaves the other one in place, and the shortcut brings a hidden
  editor back to the front.
- Settings could open behind other apps, reachable only through Mission
  Control. It now opens above them and drops to an ordinary window once you
  switch to another app.

## [0.11.2] - 2026-12-17

### Fixed

- The Settings window no longer stays above other apps. Opening it from the
  menu still brings it to the front.
- The editor's colour control keeps a fixed width: the current colour and the
  colour under the pointer each show a swatch with the HEX below it, and the
  pointer readout keeps its place (dimmed) when the pointer leaves the
  screenshot, so the toolbar no longer shifts or squeezes the HEX into "#…".
  The editor is at least 920 points wide so the whole toolbar fits.

## [0.11.1] - 2026-12-17

### Fixed

- The crosshair shows while you drag a selection. macOS only lets the active
  app change the cursor, so Clipt now becomes active while the overlay is up
  and hands focus back to the app you were in when it closes. The screenshot
  is taken before that, so it still shows that app as it was.

## [0.11.0] - 2026-12-17

### Added

- `scripts/make-dmg.sh` builds `build/Clipt-<version>.dmg`: a dark window
  with Clipt, an arrow to Applications, and how to open it the first time
  (System Settings → Privacy & Security → Open Anyway). The app is signed;
  the image is not, since macOS won't open a signed image from an unknown
  developer.
- Opened from Applications while its disk image is mounted, Clipt offers to
  eject it and move the `.dmg` to the Trash (you select the file once, as
  the sandbox requires).
- Opened straight from the disk image, Clipt asks to be moved to
  Applications first and quits.

## [0.10.0] - 2026-12-17

### Added

- Settings window (glass, like the editor): capture shortcut recorder (Esc
  cancels, needs ⌘ ⌃ or ⌥, says when another app uses it and keeps the old
  one), launch at login (shows when macOS needs approval), Frosted or Dimmed
  background, frost 0–16, preview 2–10 s, what Esc does in the editor, show
  menu bar icon, and a footer with the version and Screen Recording status.
  Changes apply at once.
- Settings… (⌘,) in the menu bar menu; opening Clipt again also opens
  Settings.

## [0.9.2] - 2026-12-17

### Fixed

- No faint square corners behind the editor's rounded glass: the glass sits in
  a view clipped to the same rounded shape.
- Hover tips are a plain dark rounded card with a faint light edge instead of
  glass, so they no longer show a dark outline where they sit over the
  editor's glass.

## [0.9.1] - 2026-12-17

### Fixed

- The editor window no longer shows a dark, nearly square outline around its
  rounded glass: macOS drew the window's outline and shadow from its
  rectangle, so the editor now goes without the system shadow, like the tips.

## [0.9.0] - 2026-12-17

### Added

- Select Text: the text-viewfinder button after the tools, or hold ⌥, to
  select text in the screenshot with macOS's own Live Text. ⌘C copies the
  selected text as plain text and keeps the editor open; with nothing
  selected, ⌘C copies the image and closes as before. Esc or any tool leaves
  the mode. While holding ⌥, ⌥⌘C copies the selection; releasing ⌥ with text
  selected keeps the mode on so ⌘C still copies it.
- Text under a Redact box is never selectable: the marked-up image is what
  gets read, again after every change to the marks.
- Reading happens on the Mac; recognised or copied text is never logged.

### Fixed

- Hover tips no longer have a dark rim.

## [0.8.0] - 2026-12-17

### Added

- Edit Toolbar… in the toolbar's right-click menu: drag tools to reorder them,
  − hides one, + brings it back, Reset to Default starts over, Done or Esc
  finishes. Drawing and other keys pause while editing.
- Hidden tools are listed in a ▾ after the last tool, tinted while one of them
  is in use; their keys keep working.
- The toolbar layout is remembered (editor preferences schema 3; saved
  preferences carry over).

## [0.7.0] - 2026-12-17

### Added

- Share: the macOS share menu under the share button, with the marked-up image
  as PNG. The editor closes once the image is sent and stays open if the menu
  is dismissed or sharing fails.
- Save (⌘S): a Save sheet named `Clipt YYYY-MM-DD at HH.MM.SS`, PNG or JPEG
  (quality 0.9) from its Format menu. The editor closes after the file is
  written and stays open on Cancel or a failed write.
- Toolbar buttons and menu rows light up under the pointer. Resting on a
  button for a moment shows a glass tip with its name, shortcut and what it
  does; moving along the toolbar switches tips at once.
- The `com.apple.security.files.user-selected.read-write` entitlement, so Save
  can write the file you pick. Logs never contain file names, paths or share
  targets.

## [0.6.0] - 2026-12-16

### Added

- Text tool (T): click to place, type, Enter keeps, Shift+Enter adds a line,
  Esc drops, clicking elsewhere keeps. Current colour; sizes 13–44 pt follow
  the width. ⌘Z, ⌘V, ⌘X and ⌘A work while typing; ⌘C or Copy keeps the text
  and copies.
- Hide content ▾: Redact (X), a solid black box, and Pixelate (P), blocks taken
  from the original screenshot, labelled as reversible.
- The hide button shows the last hide tool used, and it is remembered.

### Changed

- The toolbar is built in tool order: brush · shapes ▾ · text · hide ▾.
- Arrows look softer: the head has rounded corners and a swept-back base.
- Softer base colours: red #E5534B, orange #EC8A3A, yellow #E8C547, green
  #57A773, blue #4A90E2, purple #9B72CF, off-white #F5F5F7 and near-black
  #1D1D1F. A remembered old bright preset moves to its new shade.
- Editor preferences moved to schema 2; saved 0.5.0 preferences carry over.

### Fixed

- The crosshair cursor now shows over every app when the selection starts;
  over some apps (for example browsers) it stayed an arrow.

## [0.5.0] - 2026-12-16

### Added

- Shapes: rectangle (R), ellipse (O), circle (C) and arrow (A), dragged from
  start to end. Shift makes a square or a circle and snaps arrows to 45°, live
  while dragging. A drag under 3 pt adds nothing.
- Six line widths: the width ▾ menu or keys 1–6.
- Colours: 8 base colours, the last custom colour, and **More Colours…** with
  the macOS colour picker.
- Colour control: the current colour and HEX (click to copy the HEX); over the
  screenshot it previews the colour under the pointer, and Tab takes it.
- The editor remembers the last tool, shape, colour and width.

### Fixed

- A tool key pressed mid-drag no longer changes the mark being drawn.
- Keys keep working after clicking a toolbar control.

## [0.4.0] - 2026-12-16

### Added

- Markup editor: clicking the notch preview opens a Liquid Glass window,
  always on top, with no Dock icon. Brush (red, 5 pt; a click leaves a dot),
  undo and redo (⌘Z / ⇧⌘Z and toolbar arrows), **Copy** / ⌘C copies the
  marked-up image and closes, × / ⌘W discards, Esc closes and discards or
  copies per the stored setting. Focus returns to the previous app.
- The extension points the next tools use: the annotation model, the tool
  contract and registry, and editor actions.

### Changed

- Clicking the preview opens the editor instead of closing the preview.

## [0.3.1] - 2026-12-16

### Fixed

- Notch preview: the thumbnail now sits as far from the island's bottom edge
  as from its left edge (14 pt); the island is 86 pt tall, and its content
  stays below the notch on Macs with a taller notch.
- The countdown now pauses when the preview appears right under the pointer,
  not only after the pointer moves onto it.
- The countdown ring keeps running while a menu is open, instead of freezing
  and then closing the preview at once.

## [0.3.0] - 2026-12-16

### Added

- Notch preview: a white flash on the selection, then the thumbnail flies into
  a black island that grows out of the notch with "Copied to clipboard · Click
  to mark up" and a countdown ring (5 s). Hover pauses it and shows ×; × closes
  it; when the time runs out it's gone for good. A pill below the menu bar on
  displays without a notch. In front of Dockside's island and over fullscreen
  apps. No flight with Reduce Motion.
- A new shortcut while the preview shows closes it and starts a new capture.
- Clipt's logo mark as the menu bar icon, and an app icon generated at build
  time.
- **Hide Menu Bar Icon**; opening Clipt again while it runs brings the icon back.
- Stored setting for what Esc does in the editor (discard by default, or copy
  the edits), used once the editor arrives.

### Changed

- No size label while selecting.
- Capture problems, including missing Screen Recording access, show in the
  notch island instead of an alert.
- Settings schema 2 (menu bar icon, Esc in the editor); older settings migrate.
- Clicking the preview closes it until the editor arrives in 0.4.0.

## [0.2.1] - 2026-12-16

### Fixed

- The first capture without Screen Recording showed macOS's own prompt and
  Clipt's alert on top of each other. Now the first time only macOS asks;
  Clipt's alert appears on later attempts while access is still off.
- A shortcut pressed while that alert was open could start another capture
  behind it. The shortcut is ignored until the alert closes, and focus goes
  back to the previous app afterwards.

## [0.2.0] - 2026-12-16

### Added

- Global shortcut ⇧⌘2 (Carbon hot key; no Accessibility or Input Monitoring
  needed). If another app already uses it, the menu says so.
- **Capture** in the menu, showing the shortcut.
- Frozen, frosted selection overlay on the display under the pointer: the
  screen stays perfectly still, the frost fades in over 220 ms, the selection
  shows sharp with a white border and a size pill. Esc cancels; a click without
  a drag keeps the overlay open.
- The selected area goes to the clipboard as a full-resolution PNG. Nothing is
  written to disk.
- Screen Recording is asked on the first capture; if it isn't allowed, an alert
  explains how to allow it and opens System Settings.
- Versioned app settings (shortcut, background, frost, preview duration),
  read at launch; the Settings window comes later.

## [0.1.0] - 2026-12-16

### Added

- Menu-bar shell: scissors icon with the version and commit, and **Quit Clipt**.
- Runs sandboxed with the hardened runtime, with no Dock icon.
- Logs its version at startup.
- Build script, local signing certificate script and Swift Testing setup.
