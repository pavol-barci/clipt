# Clipt documentation

Everything about using, building and troubleshooting Clipt. The short version
is in the [README](README.md).

- [Using Clipt](#using-clipt)
  - [Settings](#settings)
  - [Permissions and entitlements](#permissions-and-entitlements)
- [Build from source](#build-from-source)
- [Releasing](#releasing)
- [Uninstall](#uninstall)
- [Troubleshooting](#troubleshooting)

## Using Clipt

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
  just below the menu bar, on the display you captured. It also shows over
  fullscreen apps. With Reduce
  Motion on, the thumbnail appears without flying. Click it to open the
  markup editor.
- **Markup editor:** a Liquid Glass window, centred on the display you
  captured, always on top until you close it, with no Dock icon and not in ⌘Tab.
  It shows the capture at its real size, or scaled to fit 88 % of the screen
  for a big one. Draw with the brush (a click leaves a dot) or the shapes:
  rectangle, ellipse, circle and arrow (an open, round-ended head), each dragged from where you press to
  where you release (hold Shift for a square, a circle or an arrow in 45°
  steps; a drag shorter than 3 pt adds nothing), text, and the hide tools.
  Undo and redo, then **Copy** (⌘C) to put the marked-up image on the clipboard and
  close. **Share** opens the macOS share menu (AirDrop, Messages, Mail, Notes…)
  and closes once the image is sent; dismissing the menu keeps the editor
  open. **Save** (⌘S) asks where, named `Clipt YYYY-MM-DD at HH.MM.SS`, as PNG
  or JPEG (pick it in Format); it closes after writing the file and stays open
  if you cancel. If the file can't be written, an alert says so and the editor
  stays open with your marks. Share always sends PNG. Text you are still typing is included.
  × or ⌘W discards everything; the clipboard keeps the original capture.
  Esc closes too and discards. Drag the toolbar's empty area or
  the glass border to move the window. Closing returns you to the app you were
  in. While the editor is open, the shortcut brings it to the front instead of
  starting a new capture.
- **Toolbar:** × · brush · shapes (shows the last shape used; ▾ lists all four)
  · text · hide (shows the last hide tool used; ▾ lists both) · select text · width ▾ (six
  line widths) · colour (current colour and HEX, ▾ palette) · pointer colour
  (the colour under the pointer, Tab takes it) · undo · redo · share · save ·
  **Copy**, with a divider after select text and after the pointer colour.
  The toolbar sits on a slightly lighter band above the image. Buttons light
  up under the pointer (a tool and its ▾ light up together); rest on one to
  see its name, shortcut and what it does.
- **Customise the toolbar:** right-click the toolbar and choose **Edit
  Toolbar…**. Everything except × can be dragged anywhere, across the
  dividers: tools, select text, width, colour, pointer colour, undo, redo,
  share, save and Copy, and the dividers and the gap before share too. While
  editing, every item shows as a compact tile so the whole toolbar fits, and a
  tray below it holds the hidden items, **Reset to Default** and **Done**.
  Click − to hide an item and + in the tray to bring it back, then **Done** (or
  Esc). Dividers that would end up at an edge, next to each
  other or next to the gap aren't drawn. Hidden items wait behind a ••• at the
  right end of the toolbar (tinted while a hidden tool is in use), grouped under
  Tools, Style, History and Output; the menu never scrolls and opens in two
  columns when one would be too tall. Width and colour show their choices there,
  undo, redo, share, save and Copy are rows with their shortcuts. Keys work
  whether or not a button is shown. The layout is remembered, and a layout
  from 1.0 keeps its tool order.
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
  control shows the current colour with its HEX code below it (click it to copy
  the HEX as text). Next to it, the colour and HEX under the pointer while the
  pointer is over the screenshot, with no magnifier and the normal cursor;
  **Tab** takes it. The space stays in place when the pointer leaves, so the
  toolbar never shifts. HEX codes are sRGB.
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

**Settings…** in the menu (or opening Clipt again) brings a glass window to the
front, above other apps; once you switch to another app it becomes an ordinary
window that other apps can cover. Closing it leaves an open editor in place. Every change applies
at once.

- **Capture shortcut:** click it and press the new keys; Esc cancels. It needs
  ⌘, ⌃ or ⌥. If another app already uses it, Clipt says so and keeps the old
  one. The old shortcut is paused while you record. Shortcuts macOS itself uses
  (like ⌘⇧4) never reach Clipt; turn them off in System Settings → Keyboard →
  Keyboard Shortcuts first.
- **Launch at login:** on or off; if macOS asks for approval, **Open** goes to
  System Settings → Login Items.
- **Selection:** Frosted or Dimmed background, and its intensity 0–10: how
  much the frost blurs (10 blurs 3 pt) or how dark the dim is (5 is −0.7 EV,
  10 is −1.4 EV). Each background keeps its own intensity.
- **Preview:** how long the notch preview stays, 2–10 s.
- **Menu bar:** show or hide the menu bar icon.
- The footer shows the version and whether Screen Recording is allowed, with a
  button to System Settings when it isn't.
- ×, Esc or ⌘W closes it.

Defaults: ⇧⌘2, launch at login off, frosted, frost 5, dim 5, preview 5 s,
icon shown. Settings from before 1.1.6 carry over: the old 0–16 frost scales
to 0–10 (3 or more becomes 10), and the old Esc setting is dropped.

### Permissions and entitlements

- App Sandbox, hardened runtime, plus `files.user-selected.read-write` so Save
  can write the one file you choose. No other entitlements. Clipt writes files
  only where you choose in Save.
- **Screen Recording.** While it's off, Clipt opens a short guide at launch:
  **Open System Settings** goes straight to Screen & System Audio Recording
  (and adds Clipt to the list), you turn Clipt on, then choose **Quit &
  Reopen** when macOS asks or **Relaunch Clipt** in the guide. The guide
  closes by itself once access is on. Clipt captures only when you press the shortcut or choose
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

## Build from source

### Requirements

- macOS 26 or later.
- Apple Command Line Tools (`xcode-select --install`). Full Xcode is not needed.

### One-time setup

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

### Build

```bash
./build.sh
```

It compiles a release build, assembles `build/Clipt.app` with the version from
`VERSION` and the current git commit (`-dirty` when there are uncommitted
changes, `unknown` outside a git checkout), signs it and verifies the signature.

### Install and run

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

### Make a disk image to share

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
  3. follows Clipt's Screen Recording guide, which opens on that first launch.
- **Cleans up after itself:** opened from Applications while its disk image
  is still mounted, Clipt offers **Clean Up**: it ejects the image and,
  after you select the `.dmg` once in a dialog (the sandbox needs that), moves
  it to the Trash. **Not Now** asks again next time while the image is
  mounted. Opened straight from the disk image, Clipt asks you to move it to
  Applications first and quits.

### Test

```bash
swift test --build-system native
```

The new build system in Command Line Tools 27.2 can't find Swift Testing's
macros, so the tests use the native one.

## Releasing

Two GitHub Actions workflows live in `.github/workflows/`:

- **Test** runs `swift test` on every push to `main` and on every pull request.
- **Release** runs only when you start it: GitHub → **Actions** → **Release**
  → **Run workflow**. It reads `VERSION`, stops if that version is already
  released or has no `CHANGELOG.md` entry, runs the tests, builds the DMG with
  `scripts/make-dmg.sh`, and publishes a GitHub release `v<version>` with the
  DMG attached and that version's CHANGELOG entry as the notes. The tag is
  created if it doesn't exist yet.

So a release is: bump `VERSION`, add the CHANGELOG entry, push to `main`, then
press **Run workflow**.

### One-time setup: the signing certificate

The workflow signs the app with the same **Clipt Local Signing** certificate as
your Mac, so people who update keep their Screen Recording permission. Give it
to GitHub as two repository secrets:

1. Open **Keychain Access**, choose the **login** keychain and **My
   Certificates**, right-click **Clipt Local Signing** → **Export…**, save it
   as `clipt-signing.p12` and set a password.
2. Copy it as text:

   ```bash
   base64 -i clipt-signing.p12 | pbcopy
   ```

3. On GitHub: the repository → **Settings** → **Secrets and variables** →
   **Actions** → **New repository secret**:
   - `CLIPT_SIGNING_P12`: paste the text.
   - `CLIPT_SIGNING_PASSWORD`: the password from step 1.
4. Delete `clipt-signing.p12`.

Secrets are never shown in logs and aren't available to pull requests from
forks. The certificate only signs Clipt; it can't publish anything on its own.

## Uninstall

1. Choose **Quit Clipt** from its menu-bar icon.
2. Delete Clipt.app from Applications (`/Applications` from the disk image,
   `~/Applications` when built with `./build.sh --install`).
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
  permission only after a restart of the app. Choose **Relaunch Clipt** in the
  guide, or quit Clipt and open it again.
- **No menu-bar icon:** the menu bar may be full; hide other icons or check that
  Clipt is running with `pgrep -x Clipt`.
- **`swift test` fails with `plugin for module 'TestingMacros' not found`:** a
  stale build cache; it happens after new test targets are added. Run
  `rm -rf .build` and test again, with `--build-system native` (without it the
  error stays).
- **`ld: warning: search path '/Library/Developer/CommandLineTools/Developer/…' not found`:**
  harmless. SwiftPM adds linker search paths that only exist with full Xcode.
  The build and tests are unaffected.
