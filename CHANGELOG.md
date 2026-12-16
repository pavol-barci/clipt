# Changelog

All notable changes to this project are documented here. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and the project uses
[Semantic Versioning](https://semver.org/).

## [Unreleased]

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
