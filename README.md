# Clipt

**Version:** 0.11.0

A personal macOS menu-bar screenshot tool. Press a shortcut, drag an area, and
the image is on the clipboard. A small preview grows out of the notch for a few
seconds. Ignore it and it's gone; click it and a Liquid Glass markup window
opens to draw on the image, then copy, share or save it.

Clipt does only these few things, does them quickly, and asks for as little
access to the Mac as possible: it runs inside the macOS App Sandbox, has no
network access and no third-party dependencies, never asks for Accessibility or
Input Monitoring, and never writes a screenshot to disk unless you choose Save.

The approved design is in
[`docs/superpowers/specs/2026-12-16-clipt-design.md`](docs/superpowers/specs/2026-12-16-clipt-design.md).

## Features

So far:

- **⇧⌘2 from any app**, including over fullscreen apps and video. The screen
  under the pointer freezes instantly and stays perfectly still while a light
  frost fades in. Drag an area: it shows sharp with a white border. Release to
  copy it; **Esc** cancels. A click without a drag keeps the overlay open.
- The area goes to the **clipboard as a PNG** at full Retina resolution. Nothing
  is written to disk: no temp files, no history.
- **Notch preview:** the selection flashes white and its thumbnail flies into a
  black island that grows out of the notch: "Copied to clipboard · Click to mark
  up" with a countdown ring (5 s). Rest the pointer on it to pause the countdown
  and show ×; × closes it. When the time runs out it's gone for good and the
  image stays only on the clipboard. On a display without a notch it's a pill
  just below the menu bar, on the display you captured. It sits in front of
  Dockside's notch island and also shows over fullscreen apps. With Reduce
  Motion on, the thumbnail appears without flying. Click it to open the
  markup editor.
- **Markup editor:** a Liquid Glass window, centred on the display you
  captured, always on top until you close it, with no Dock icon and not in ⌘Tab.
  It shows the capture at its real size, or scaled to fit 88 % of the screen
  for a big one. Draw with the brush (a click leaves a dot) or the shapes:
  rectangle, ellipse, circle and arrow, each dragged from where you press to
  where you release (hold Shift for a square, a circle or an arrow in 45°
  steps; a drag shorter than 3 pt adds nothing), text, and the hide tools.
  Undo and redo, then **Copy** (⌘C) to put the marked-up image on the clipboard and
  close. **Share** opens the macOS share menu (AirDrop, Messages, Mail, Notes…)
  and closes once the image is sent; dismissing the menu keeps the editor
  open. **Save** (⌘S) asks where, named `Clipt YYYY-MM-DD at HH.MM.SS`, as PNG
  or JPEG (pick it in Format); it closes after writing the file and stays open
  if you cancel. Share always sends PNG. Text you are still typing is included.
  × or ⌘W discards everything; the clipboard keeps the original capture.
  Esc closes too and, by default, discards (a stored setting can make it copy
  instead, in Settings). Drag the toolbar's empty area or
  the glass border to move the window. Closing returns you to the app you were
  in. The shortcut does nothing while the editor is open.
- **Toolbar:** × · brush · shapes (shows the last shape used; ▾ lists all four)
  · text · hide (shows the last hide tool used; ▾ lists both) · select text · width ▾ (six
  line widths) · colour control · undo · redo · share · save · **Copy**. Buttons
  light up under the pointer; rest on one to see its name, shortcut and what
  it does.
- **Customise the toolbar:** right-click the toolbar and choose **Edit
  Toolbar…**. Drag tools to reorder them, click − to hide one and + to bring it
  back, **Reset to Default** to start over, then **Done** (or Esc). Hidden
  tools are listed in a ▾ after the last tool (tinted while one of them is in
  use), and their keys still work. The layout is remembered.
- **Text:** with the text tool (T), click on the image and type. Enter keeps
  it, Shift+Enter starts a new line, Esc drops it, and clicking elsewhere keeps
  it. The text uses the current colour, and widths 1–6 give sizes 13, 16, 20,
  26, 34 and 44 pt. While typing, ⌘Z undoes typing and ⌘V pastes plain text;
  ⌘C or **Copy** keeps the text and copies. Typed text is never logged.
- **Select text:** click the text-viewfinder button after the tools (or hold
  ⌥) and drag across text in the screenshot, as with macOS Live Text. ⌘C
  copies the selected text and keeps the editor open; with nothing selected,
  ⌘C copies the image as usual. While holding ⌥, ⌥⌘C copies; releasing ⌥ with
  text selected keeps the mode on. Esc or picking a tool leaves the mode. Text
  under a Redact box can't be selected. The text is read on the Mac and never
  logged; if there is none, the button's tip says so.
- **Hide content:** **Redact** (X) covers the dragged box with solid black and
  is safe for secrets. **Pixelate** (P) turns it into blocks of at least 9 pt;
  it can sometimes be reversed, so use Redact for passwords. Pixelate always
  works from the original screenshot, so marks drawn earlier under it don't
  show through. Shift makes a square.
- **Colours:** the colour ▾ has 8 base colours, the last custom colour as a
  ninth swatch, and **More Colours…** for the macOS colour picker. The colour
  control shows the current colour and its HEX code (click the HEX to copy it
  as text). With the pointer over the screenshot it also shows the colour and
  HEX under the pointer, with no magnifier and the normal cursor; **Tab** takes
  it. HEX codes are sRGB.
- The editor remembers the last tool, shape, hide tool, colour and width.

  | Key | In the editor |
  |---|---|
  | ⌘C | Copy the marked-up image and close, or the selected text (stays open) |
  | ⌘S | Save as PNG or JPEG and close |
  | ⌘Z / ⇧⌘Z | Undo / redo |
  | ⌘W | Discard and close |
  | Esc | Close: discard (default) or copy, per setting |
  | B | Brush |
  | R / O / C / A | Rectangle / ellipse / circle / arrow |
  | T | Text (Enter keeps, Shift+Enter new line, Esc drops) |
  | X / P | Redact / pixelate |
  | Shift while dragging | Square, circle, arrow in 45° steps |
  | 1–6 | Line width |
  | Tab | Take the colour under the pointer |
  | ⌥ (hold) | Select text (⌥⌘C copies; release with text selected to stay) |
- Pressing the shortcut again while a capture is open does nothing; while the
  preview shows, it closes the preview and starts a new capture.
- Menu-bar icon (Clipt's corner-bracket mark) with **Capture ⇧⌘2**,
  **Settings…** (⌘,), **Hide Menu Bar Icon**, the version and commit, and
  **Quit Clipt** (⌘Q). If another app already owns the shortcut, the menu says
  so under **Capture**.
- **Hide the menu bar icon:** choose **Hide Menu Bar Icon** (or turn off **Show
  menu bar icon** in Settings). Clipt keeps running and the shortcut still
  works. To bring the icon back, open Clipt again from Applications, Spotlight
  or Launchpad while it runs; that also opens Settings.
- App icon in Finder and Spotlight: the same mark on Clipt's warm gradient.
- No Dock icon; runs sandboxed with the hardened runtime.
- Logs its version at startup, and timings and sizes for each capture (never
  image content).

### Settings

**Settings…** in the menu (or opening Clipt again) shows a glass window; every
change applies at once.

- **Capture shortcut:** click it and press the new keys; Esc cancels. It needs
  ⌘, ⌃ or ⌥. If another app already uses it, Clipt says so and keeps the old
  one. The old shortcut is paused while you record. Shortcuts macOS itself uses
  (like ⌘⇧4) never reach Clipt; turn them off in System Settings → Keyboard →
  Keyboard Shortcuts first.
- **Launch at login:** on or off; if macOS asks for approval, **Open** goes to
  System Settings → Login Items.
- **Selection:** Frosted or Dimmed background, and the frost amount 0–16.
- **Preview:** how long the notch preview stays, 2–10 s.
- **Editor:** what Esc does: discard changes or copy the edits.
- **Menu bar:** show or hide the menu bar icon.
- The footer shows the version and whether Screen Recording is allowed, with a
  button to System Settings when it isn't.
- ×, Esc or ⌘W closes it.

Defaults: ⇧⌘2, launch at login off, frosted, frost 4, preview 5 s, Esc
discards, icon shown.

### Permissions and entitlements

- App Sandbox, hardened runtime, plus `files.user-selected.read-write` so Save
  can write the one file you choose. No other entitlements. Clipt writes files
  only where you choose in Save.
- **Screen Recording**, asked by macOS the first time you capture (not at
  launch). Clipt captures only when you press the shortcut or choose
  **Capture**, only the display under the pointer, and never its own windows.
  If access is still off on a later capture, the notch island says "Clipt needs
  Screen Recording" with **Open Settings**; allow Clipt under Privacy & Security
  → Screen Recording, then quit and reopen Clipt. Other capture problems show
  in the island too.
- Now and then macOS asks whether Clipt may keep *"bypass the system private
  window picker"*. That's macOS's periodic check for apps that capture the
  screen directly instead of through the system picker; Clipt needs it to
  capture without asking each time. Choose **Allow**.
- To revoke: System Settings → Privacy & Security → Screen Recording, or
  `tccutil reset ScreenCapture net.barci.clipt`.

## Requirements

- macOS 26 or later (developed on macOS 27.2.1).
- Apple Command Line Tools (`xcode-select --install`). Full Xcode is not needed.

## One-time setup

1. Install the Command Line Tools if you haven't:

   ```bash
   xcode-select --install
   ```

2. Create the local signing certificate:

   ```bash
   scripts/make-cert.sh
   ```

   It creates a self-signed certificate called **Clipt Local Signing** in your
   login keychain and asks for your login password once to trust it for code
   signing. Running it again does nothing. Signing every build with the same
   certificate keeps the Screen Recording permission across rebuilds.

   The first build afterwards may show "codesign wants to access key …". Enter
   your login password and choose **Always Allow**.

## Build

```bash
./build.sh
```

It compiles a release build, assembles `build/Clipt.app` with the version from
`VERSION` and the current git commit (`-dirty` when there are uncommitted
changes, `unknown` outside a git checkout), signs it and verifies the signature.

## Install and run

```bash
./build.sh --install --run
```

- `--install` copies the app to `~/Applications/Clipt.app`. A running copy is
  quit first.
- `--run` opens the app (the installed copy with `--install`).

Check the startup log line, and after a capture its timings and sizes:

```bash
log show --last 5m --info --debug --predicate 'subsystem == "net.barci.clipt"'
```

## Share Clipt

```bash
scripts/make-dmg.sh
```

- Builds Clipt (as `./build.sh` does) and packs it into
  `build/Clipt-<version>.dmg`: a window with Clipt, an arrow to an
  Applications shortcut, and how to open it the first time. It refuses to
  build with uncommitted changes; `--allow-dirty` skips that check. The first
  run may ask to let Terminal control Finder (it lays out the window); if
  you decline, the DMG still works with Finder's default layout.
- The app inside is signed with Clipt Local Signing; the DMG itself is left
  unsigned, because macOS refuses to open a signed image from an unknown
  developer.
- There is no notarisation (it needs a paid Apple Developer account). The
  person you send it to:
  1. opens the DMG and drags Clipt to Applications;
  2. opens Clipt from Applications. macOS blocks it once ("Apple could not
     verify…"): **Done**, then System Settings → Privacy & Security →
     **Open Anyway**, and open it again;
  3. allows Screen Recording on the first capture.
- **Cleans up after itself:** opened from Applications while its disk image
  is still mounted, Clipt offers **Clean Up**: it ejects the image and,
  after you select the `.dmg` once in a dialog (the sandbox needs that), moves
  it to the Trash. **Not Now** asks again next time while the image is
  mounted. Opened straight from the disk image, Clipt asks you to move it to
  Applications first and quits.

## Test

```bash
swift test --build-system native
```

The new build system in Command Line Tools 27.2 can't find Swift Testing's
macros, so the tests use the native one.

## Uninstall

1. Choose **Quit Clipt** from its menu-bar icon.
2. Delete `~/Applications/Clipt.app`.
3. Optionally delete the certificate: open **Keychain Access**, search for
   *Clipt Local Signing* and delete the certificate and its private key.
4. Optionally reset permissions: `tccutil reset All net.barci.clipt`.

## Troubleshooting

- **The menu bar icon is gone:** it was hidden with **Hide Menu Bar Icon**.
  Open Clipt again (Applications, Spotlight or `open ~/Applications/Clipt.app`)
  while it runs and the icon comes back.
- **The app icon in Finder looks old after a rebuild:** delete `build/AppIcon.icns`
  and build again; Finder may also need `killall Finder`.
- **The thumbnail doesn't fly into the notch:** Reduce Motion is on (System
  Settings → Accessibility → Display); the preview then appears without the
  flight.
- **`Signing identity missing: run scripts/make-cert.sh once`:** the certificate
  doesn't exist or isn't trusted for code signing. Run `scripts/make-cert.sh`.
- **macOS asks for the same permission again after every rebuild:** the app's
  signature changed. Check that `codesign -dr - build/Clipt.app` mentions
  `certificate leaf` and that you didn't recreate the certificate.
- **⇧⌘2 does nothing and the menu says the shortcut is unavailable:** another
  app owns it. Quit that app or change its shortcut, or pick another one in
  Clipt's Settings. **Capture** in the menu always
  works.
- **"Clipt needs Screen Recording" even after allowing it:** macOS applies the
  permission only after a restart of the app. Quit Clipt and open it again.
- **No menu-bar icon:** the menu bar may be full; hide other icons or check that
  Clipt is running with `pgrep -x Clipt`.
- **`swift test` fails with `plugin for module 'TestingMacros' not found`:** a
  stale build cache; it happens after new test targets are added. Run
  `rm -rf .build` and test again, with `--build-system native` (without it the
  error stays).
- **`ld: warning: search path '/Library/Developer/CommandLineTools/Developer/…' not found`:**
  harmless. SwiftPM adds linker search paths that only exist with full Xcode.
  The build and tests are unaffected.

## Spikes

- [`spike/ui-mock/index.html`](spike/ui-mock/index.html): the approved clickable
  design mock (overlay, notch preview, Liquid Glass editor, Settings). Open it
  in a browser.
- [`spike/probe/`](spike/probe/README.md): a throwaway app that proved the
  sandboxed capture flow works; results in
  [`spike/probe/RESULTS.md`](spike/probe/RESULTS.md).
- [`spike/livetext/`](spike/livetext/README.md): a throwaway app that proved
  Live Text selection works over Clipt's canvas in the sandbox; results in
  [`spike/livetext/RESULTS.md`](spike/livetext/RESULTS.md).
- [`spike/glass/`](spike/glass/README.md): glass window and tip variants side
  by side, used to pick the editor's edges.
- [`spike/dmg/`](spike/dmg/README.md): what a sandboxed, self-signed app can do
  with the disk image it came from; results in
  [`spike/dmg/RESULTS.md`](spike/dmg/RESULTS.md).

## Roadmap

Build order from the design:

1. ~~Scaffold~~ (0.1.0): build script, signing, menu-bar shell
2. ~~Capture to clipboard~~ (0.2.0): settings, global shortcut (default ⇧⌘2),
   frozen frosted selection overlay, PNG on the clipboard
3. ~~Notch preview~~ (0.3.0): flash and fly-to-notch, timer with hover pause
   and ×, pill on screens without a notch; logo icon; hideable menu bar icon
4. ~~Editor shell~~ (0.4.0): glass window, toolbar, canvas, brush, undo/redo,
   Copy/⌘C, close/⌘W discards, Esc closes (discards or copies, per setting)
5. ~~Shapes, widths, colours~~ (0.5.0): base colours plus the full system colour
   picker; the toolbar's colour control shows the HEX code and previews the
   colour under the pointer (no magnifier), Tab takes it
6. ~~Text and hiding~~ (0.6.0): text, Redact, Pixelate
7. ~~Share and save~~ (0.7.0)
8. ~~Customisable toolbar~~ (0.8.0): reorder, hide, hidden tools in a ▾ menu
9. ~~Select text~~ (0.9.0): select and copy text in the screenshot with macOS's
   own Live Text
10. ~~Settings window~~ (0.10.0): shortcut recorder, launch at login,
   background, frost, preview duration, Esc in the editor, show menu bar icon
11. ~~Ship~~ (0.11.0): a DMG to share Clipt (signed app, unsigned image),
   which offers to clean itself up once Clipt is installed

Later ideas: a magnifier loupe in the overlay, editing shapes after drawing,
hover tips drawn inside the editor's glass instead of as a dark card, a soft
shadow under the editor that follows its rounded glass.
