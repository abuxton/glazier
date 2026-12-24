# Glazier

A pane of Liquid Glass for your Mac desktop that you can draw on. It lives in
the menu bar and has no Dock icon. This is an early proof: one pane, one board.

Needs macOS 26 or later, an Apple silicon Mac and Swift 6.2 or later.

## Build and run

```bash
swift build -c release
```

```bash
.build/release/Glazier
```

Add `--hidden` to start with the glass hidden. Quit from the menu bar icon.

## Use

- **Option+Shift+G** shows or hides the glass from any app.
- The menu bar icon has Show or Hide Glass, Draw, Add Note, Glass (Clear or
  Frosted), Move to Next Display and Quit.
- The toolbar at the bottom has select, pen and note. Colours appear beside them
  for the pen, or for the note you have selected.
- Double-click empty glass to stick a note there, and type.
- Drag the grip at the top to move the glass, and its edges to resize it.
- With the glass in front, one key picks a tool: `P` pen, `R` rectangle,
  `O` ellipse, `D` diamond, `A` arrow, `T` text, `N` sticky note, `V` select.
- Command+Z undoes. Scroll to pan, pinch to zoom.

The board is saved as JSON in `~/Library/Application Support/Glazier/board.json`.
Set `GLAZIER_DATA_DIR` to use another folder. A board that can't be read is kept
beside it as `board-unreadable-….json`. The glass style is in `settings.json`.

Glazier makes no network requests.

## Known limits

- With Reduce Transparency on in macOS Accessibility settings, frosted glass is
  milky but doesn't blur what is behind it.
- Pens don't respond to pressure yet; faster strokes are thinner.
- Dropping a `.noda` file on the glass opens that file, and edits then save to
  it until Glazier restarts.
- Panning or zooming alone isn't saved until something on the board changes.

## Credits

The canvas is from [Noda](https://github.com/woodti/noda), under the MIT
licence. See [THIRD_PARTY.md](THIRD_PARTY.md).
