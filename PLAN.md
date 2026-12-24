# glazier

## Draw on an endless board {#canvas}
tech: Noda's canvas as library targets NodaCore and NodaCanvas; GitHub #2
files: [Vendor/Noda/**, THIRD_PARTY.md]
- [x] Split Noda's canvas into a reusable library {#canvas-split}
  tech: GitHub #2
  by: claude
- [x] Let the glass show through behind drawings {#canvas-clear}
  tech: drawsBackground option in CanvasRenderer; GitHub #2
  by: claude
- [ ] Show architecture diagrams you can move and follow {#canvas-diagrams}
  tech: Mermaid import; GitHub #9
  from: roadmap

## Float a pane of glass on the desktop {#glass}
tech: NSPanel + NSGlassEffectView
needs: [canvas]
links: [controls, boards]
files: [Sources/Glazier/Glass/**, Tests/GlazierTests/DisplayPlacementTests.swift]
- [~] Show one resizable glass pane with the board on it {#glass-panel}
  tech: GitHub #1
  by: claude
- [x] Move the glass to another display and fit it there {#glass-display}
  tech: DisplayPlacement; GitHub #1, #11
  by: claude
- [ ] Open several panes at once {#glass-panes}
  tech: GitHub #4
  from: roadmap
- [ ] Look right on an iPad used as a second display {#glass-ipad}
  tech: Sidecar; GitHub #11
  from: roadmap
- [ ] Flip a pane to use its other side {#glass-double}
  tech: GitHub #13
  from: roadmap

## Control it from the menu bar {#controls}
tech: NSStatusItem, RegisterEventHotKey
links: [glass]
files: [Sources/Glazier/Controls/**, Sources/Glazier/main.swift, Sources/Glazier/AppController.swift]
- [x] Show, hide, draw, move and quit from a menu bar icon {#controls-menu}
  tech: GitHub #3
  by: claude
- [~] Show or hide the glass with Option+Shift+G {#controls-hotkey}
  tech: GitHub #3
  by: claude

## Save the board and bring it back {#boards}
tech: JSON in Application Support
needs: [canvas]
files: [Sources/Glazier/Boards/**, Tests/GlazierTests/BoardSessionTests.swift]
- [x] Save drawings and load them next time {#boards-save}
  tech: GitHub #1
  by: claude
- [ ] Export and import the setup as a file {#boards-export}
  tech: GitHub #10
  from: roadmap

## Put useful things on the glass {#items}
tech: not started
needs: [glass, boards]
- [ ] Place items anywhere and drag them around {#items-place}
  tech: GitHub #5
  from: roadmap
- [ ] Pin files, folders, websites and apps {#items-pins}
  tech: GitHub #6
  from: roadmap
- [ ] Show system figures and repository status {#items-widgets}
  tech: GitHub #7
  from: roadmap
- [ ] Show recent clipboard items {#items-clipboard}
  tech: GitHub #8
  from: roadmap
- [ ] Drag items from one pane to another {#items-between}
  tech: GitHub #14
  from: roadmap

## Keep it small and fast {#budget}
tech: measurements and standards
needs: [glass]
files: [scripts/**, docs/**, CLAUDE.md, AGENTS.md]
- [~] Measure memory, processor use and size {#budget-measure}
  tech: footprint, ps; GitHub #1
  by: claude
- [ ] Set a memory budget from the measurements {#budget-set}
  tech: GitHub #12
  from: agent

## decisions
- 2026-12-24: native Mac app built from Noda's MIT-licensed canvas; chosen by the owner
- 2026-12-24: Noda's code is copied in at a pinned commit, with its network, AI and Spotlight code compiled out
- 2026-12-24: untl is not set up yet because it would publish tickets and an email address to this public repo; GitHub issues track the work until the owner decides
- 2026-12-24: hiding the glass removes its views and drawing caches, so a hidden board draws nothing; the undo history stays in memory
- 2026-12-24: glass, shortcut and memory tasks stay in progress until checked by eye on an unlocked screen
