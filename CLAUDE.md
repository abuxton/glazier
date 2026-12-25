# Glazier

A native macOS glass board: a Liquid Glass panel on the desktop to draw on, and
later to hold widgets, pins and diagrams. It is for the owner's own Mac first,
with an iPad as an extended display. Read `PLAN.md` for what exists and what is next.

## Standards

- Swift 6 with strict concurrency. AppKit first; SwiftUI only where it clearly helps.
- Low memory and one small process. Menu bar app, no Dock icon.
- No polling where a system event exists. Hidden glass does no drawing.
- No network requests unless a feature needs them.
- Small files with one job each. No force unwraps. Focused tests.
- Reuse permissively licensed open source, and record it in `THIRD_PARTY.md`.
- Change `Vendor/Noda` as little as possible, so changes could be offered upstream.
  Glazier's own additions there say so at the top of the file.

## Commands

```bash
swift build -c release            # build
swift test                        # test
.build/release/Glazier            # run; --hidden starts with the glass hidden
footprint "$(pgrep -x Glazier)"   # memory of the running app
ps -o time= -p "$(pgrep -x Glazier)"   # processor time; read twice, 30 s apart
```

Set `GLAZIER_DATA_DIR=tmp/data` when trying things out, to leave the real board alone.
The glass then stays on the desktop it was opened on, instead of showing on all of them.

## Working here

- Work is tracked in `untl` tickets, with copies in GitHub issues. Changes to
  tickets are published to GitHub. Check both for duplicates before adding one.
- Nothing is pushed without the owner's say so. Never push to `main`.
- Temporary files go in `tmp/`, which is not committed.

<!-- agenttrail -->
## agenttrail plan convention
Maintain PLAN.md as the living plan. It is read by the project OWNER, not by you — write it for them.
- nodes are COMPONENTS of the system being built (`## Plain-language name {#id}`), not phases or sprints; keep the map at 5-9 components regardless of repo size — grow tasks, not cards, and split a component only when one agent could no longer own it for a session
- naming rule: titles are verb-led, plain-language, and CONCRETE — the owner can tell when it is done ("Read alerts out loud", "Watch the repo"). Never engineer-speak ("fs watcher + activity signal") and never vague vibes ("Decide what matters"); put the engineer phrasing on a `tech:` line under the heading
- tasks inside a component: `- [ ] Plain outcome {#id}`, optional indented `tech:` line beneath; mark a task `[~]` BEFORE you start it and save PLAN.md immediately — this drives the live in-progress view; flip it to `[x]` the moment it completes, `[!]` if stuck (clear once unblocked). Never batch plan updates for the end of the session
- when you mark a task `[~]`, add an indented `by: <your name>` line under it (claude, codex, cursor, …) and leave it there when done — it is the record of who did what
- edges under a component heading: `needs: [id, id]` = must come after those components; `links: [id, id]` = interconnected with / talks to
- `files: [src/audio/**, config.py]` under a component declares which paths it owns — keep it current; it is how the live view knows which component you are really working in, including when you revisit finished work
- `{#id}`s are stable — never rename, only add or remove nodes
- if a component's job is storing or distilling KNOWLEDGE (a vault, research notes, learnings) rather than producing the product itself, add an indented `kind: knowledge` line under its heading — the map renders it as a knowledge organ. If a component is a HUMAN step (a person must act — review, approve, post by hand), mark it `kind: human` instead — it renders dashed in its own color so the owner can spot where they enter the loop. A component whose output is an operable artifact (a local console, dashboard, generated page) may add an indented `url:` line — the card becomes clickable and opens it; omit kind:/url: for everything else
- open tasks carry an indented `from:` line naming their provenance — `from: agent` when YOU are declaring it as your own imminent build intent (the owner corrects these on sight if wrong), `from: roadmap` when it comes from planning documents (durable intent, backloggable); omit when neither
- new work NEVER creates a component by default: it lands as your session todos plus tasks under the component whose files it touches. Add a NEW component only when the system grows a durable new part. Durable is not a prediction — test it NOW: something else already depends on it (load-bearing), deleting it would change what the product does, you can name a plausible second task for it, and it owns files no component claims. Record the addition under `## decisions`. Time corrects mistakes cheaply: merge a card back into its neighbor if no second change ever comes; promote a task to a card when work keeps clustering in files its siblings never touch. Remove a component only when that part is deleted from the product
- before ending a session, graduate your plan-worthy completed todos into PLAN.md as `[x]` tasks (with `by:`) — housekeeping todos stay out of the plan
- record any plan-affecting decision under `## decisions` BEFORE implementing it
