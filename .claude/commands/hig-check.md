---
description: Audit Apple HIG and Liquid Glass guidance for a planned UI change. Read-only — produces a report, not code.
argument-hint: <component or surface you're about to build / revise>
---

# HIG check

Run this **before** creating a new SwiftUI view/component or revising an existing one. This command is read-only — do not edit any file, write Swift, or begin implementation. The user reads the report, then explicitly authorizes the next step.

## Input

`$ARGUMENTS` — the component, view, or surface in question (e.g. "tab bar reordering", "sheet with custom detents", "secondary action button"). If empty, ask the user to name the surface and wait for their reply before continuing.

## Workflow

1. **Restate the task** in one sentence and list the SwiftUI/UIKit components likely in play (e.g. `TabView`, `Sheet`, `Button`, `Material`, `Toolbar`, `List`).

2. **Search the local cache** at [docs/apple/](../../docs/apple/):
   - Grep [docs/apple/hig/](../../docs/apple/hig/) for each component name and the surface keywords. Read the matched pages in full, not just the grep lines.
   - Grep [docs/apple/liquid-glass/](../../docs/apple/liquid-glass/) if anything visual, material, or translucent is in scope.
   - If a relevant component has no page in the cache, say so and recommend re-running [scripts/sync-apple-docs.py](../../scripts/sync-apple-docs.py) rather than guessing.

3. **Report back** in this exact shape, with file:line citations so the user can jump to source, then stop:

   ```
   ## Surface
   <one-sentence restatement>

   ## Native components to prefer
   - <component> — <why; cite docs/apple/.../page.md:line>

   ## HIG constraints that apply
   - <constraint> — <cite docs/apple/.../page.md:line>

   ## Liquid Glass guidance
   - <bullet> — <cite docs/apple/liquid-glass/<page>.md:line>
   (omit section if N/A)

   ## Accessibility must-haves
   - <label / Dynamic Type / VO order / 44pt hit target — whichever apply>

   ## Open questions for the user
   - <bullet>
   (omit section if none)
   ```

4. End the turn after the report. Do not propose a diff, write Swift, or call Edit/Write tools during this command.

## Out of scope

- Editing any file.
- Fetching live Apple docs — the cache at `docs/apple/` is the source of truth; if stale, refresh via `scripts/sync-apple-docs.py`.
- Reviewing existing code style or structure — `/review` and `/simplify` cover that.
