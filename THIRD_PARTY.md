# Third-party code

## Noda

- Source: https://github.com/woodti/noda
- Commit: `594d1f8b98691f4230497b02483662f185cef7a9`
- Licence: MIT, kept in [Vendor/Noda/LICENSE](Vendor/Noda/LICENSE)
- Where: `Vendor/Noda`

Left out: the app itself, the AI folder, the command line tool, the update
checker, the Spotlight indexer and every translation except English.

Added by Glazier, not part of Noda:

- `Sources/NodaCanvas/NodaCanvas.swift`: public way in to the canvas view
- `Sources/NodaCore/Offline/`: stand-ins that do nothing, in place of the AI
  and Spotlight code

To see every change made to Noda's own files, compare with the commit titled
"vendor the parts of Noda the canvas needs, unmodified":

```bash
git diff --stat --diff-filter=M ":/vendor the parts of Noda" -- Vendor/Noda
```

On the 24th of December 2026 that showed 3 of Noda's own files changed, with
49 lines added and 46 removed (20 and 45 before the glass, pens and notes
work):

- `NodaCanvas/InfiniteCanvasView.swift`: options to skip the background, set
  the pen width, let Glazier draw an element's body and take over adding
  sticky notes
- `NodaCore/Engine/CanvasRenderer.swift`: passes the body-drawing option
  through, and leaves out the background when asked
- `NodaCore/Localization/AppLanguage.swift`: English only
