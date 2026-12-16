# Clipt

**Version:** 0.1.0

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

- Menu-bar icon with the version and commit, and **Quit Clipt** (⌘Q).
- No Dock icon; runs sandboxed with the hardened runtime.
- Logs its version at startup.

### Permissions and entitlements

- App Sandbox, hardened runtime. No other entitlements yet.
- No privacy permissions yet. Screen Recording arrives with capturing (0.2.0).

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

Check the startup log line:

```bash
log show --last 1m --predicate 'subsystem == "net.barci.clipt"'
```

## Test

```bash
swift test
```

## Uninstall

1. Choose **Quit Clipt** from its menu-bar icon.
2. Delete `~/Applications/Clipt.app`.
3. Optionally delete the certificate: open **Keychain Access**, search for
   *Clipt Local Signing* and delete the certificate and its private key.
4. Optionally reset permissions: `tccutil reset All net.barci.clipt`.

## Troubleshooting

- **`Signing identity missing: run scripts/make-cert.sh once`:** the certificate
  doesn't exist or isn't trusted for code signing. Run `scripts/make-cert.sh`.
- **macOS asks for the same permission again after every rebuild:** the app's
  signature changed. Check that `codesign -dr - build/Clipt.app` mentions
  `certificate leaf` and that you didn't recreate the certificate.
- **No menu-bar icon:** the menu bar may be full; hide other icons or check that
  Clipt is running with `pgrep -x Clipt`.
- **`swift test` fails with `plugin for module 'TestingMacros' not found`:** a
  stale build cache; it happens after new test targets are added. Run
  `rm -rf .build` and test again.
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

## Roadmap

Build order from the design:

1. ~~Scaffold~~ (0.1.0): build script, signing, menu-bar shell
2. Capture to clipboard (0.2.0): settings, global shortcut (default ⌘⇧2),
   frozen frosted selection overlay, PNG on the clipboard
3. Notch preview (0.3.0): flash and fly-to-notch, timer with hover pause and ×,
   pill on screens without a notch
4. Editor shell (0.4.0): glass window, toolbar, canvas, brush, undo/redo,
   Copy/⌘C, close/⌘W discards
5. Shapes, widths, colours (0.5.0)
6. Text and hiding (0.6.0): text, Redact, Pixelate
7. Share and save (0.7.0)
8. Settings window (0.8.0): shortcut recorder, launch at login, background,
   frost, preview duration

Later ideas: a magnifier loupe in the overlay, editing shapes after drawing.
