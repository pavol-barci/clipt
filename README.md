# Clipt

**Shortcut. Drag. It's on your clipboard.**

**Version:** 1.0.0

![Clipt: press the shortcut, drag an area, and the capture lands on the clipboard with a preview in the notch](assets/demo.webp)

A small macOS menu-bar screenshot tool. Press ⇧⌘2, drag an area, and the
image is on the clipboard. A preview grows out of the notch: ignore it and it's
gone, or click it to mark the image up in a Liquid Glass editor, then copy,
share or save it.

## Highlights

- **⇧⌘2 from any app**, over fullscreen apps and video too. The screen freezes
  and frosts; drag an area and it's copied as a full-resolution PNG.
- **Notch preview** with a countdown; hover to keep it, click to edit.
- **Markup editor:** brush, shapes, arrows, text, Redact and Pixelate, colours,
  widths, undo and redo; then Copy, Share or Save (PNG or JPEG).
- **Copy text** straight off the screenshot with macOS Live Text; redacted
  text stays hidden.
- **Your toolbar and settings:** reorder or hide tools, pick your shortcut,
  frost or dim, preview time, launch at login.
- **Private by design:** sandboxed, offline, nothing saved to disk, Screen
  Recording is the only permission.

## Install

Clipt needs macOS 26 or later.

**From a disk image:** download `Clipt-<version>.dmg` from the
[latest release](../../releases/latest), open it, drag Clipt to Applications
and open it from there. It isn't notarised, so macOS blocks the first open:
choose **Done**, then System Settings → Privacy & Security → **Open Anyway**.

**From source** (Command Line Tools are enough, no Xcode):

```bash
xcode-select --install
scripts/make-cert.sh
./build.sh --install --run
```

`make-cert.sh` creates a local signing certificate once, so Screen Recording
stays allowed across rebuilds. Details in [DOCS.md](DOCS.md#build-from-source).

On the first capture macOS asks for Screen Recording; allow it.

## Keys

| Key | Does |
|---|---|
| ⇧⌘2 | Capture (changeable in Settings) |
| ⌘C · ⌘S · ⌘W | Copy and close · Save · Discard |
| B · R · O · C · A · T | Brush · rectangle · ellipse · circle · arrow · text |
| X · P | Redact · Pixelate |
| ⌥ (hold) | Select text |
| ⌘Z · ⇧⌘Z | Undo · Redo |

The full guide, every setting, building, releasing and troubleshooting are
in **[DOCS.md](DOCS.md)**.

## Roadmap

Done: capture to the clipboard (0.2), notch preview (0.3), the markup editor
(0.4–0.6), share and save (0.7), the customisable toolbar (0.8), select text
with Live Text (0.9), Settings (0.10), the shareable disk image (0.11) and a
polish pass for 1.0. The full history is in [CHANGELOG.md](CHANGELOG.md).

Next: 1.1, a fully editable toolbar: every button can be hidden or moved
anywhere, and hidden ones wait in the overflow menu, grouped like the toolbar.

Ideas: a magnifier loupe in the overlay, editing shapes after drawing, hover
tips drawn inside the editor's glass, a soft shadow under the editor.

## License

[MIT](LICENSE). Use it, fork it, change it, ship it; pull requests are
welcome.
