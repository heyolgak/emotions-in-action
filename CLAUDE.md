# emotions-in-action

A SwiftUI iOS app visualizing emotions as a map of "continents." Each continent represents a primary emotion; tapping one drills into its sub-emotions (states), and each state has a detail view. Visuals are heavily custom-drawn (Canvas, custom shapes, gradients) and animated.

The design is ported from a JavaScript reference (`Continent.js`, `states.js`) — color palettes and gradient stops in the Swift models mirror those source files.

## Project structure

```
emotions-in-action/
├── emotions-in-action.xcodeproj/
└── emotions-in-action/
    ├── emotions-in-action.swift     # @main App; registers Raleway fonts at launch
    ├── Assets.xcassets/
    ├── Fonts/                       # Raleway TTFs (registered via CTFontManager)
    ├── Extensions/
    │   └── Color+Emotions.swift     # Custom Color helpers (+ likely .raleway font modifier)
    ├── Models/
    │   ├── Emotion.swift            # Emotion, EmotionState, GradientStop
    │   └── EmotionData.swift        # Static EmotionData.all — source of truth for content
    ├── Components/
    │   ├── ContinentBlob.swift      # Continent rendering (Canvas drawing)
    │   ├── MountainShape.swift      # Triangle/mountain shape for state intensities
    │   └── NavBar.swift             # Root TabView (Atlas / Calendar) with custom glyphs
    └── Views/
        ├── ContinentsView.swift     # Atlas tab: animated ring of continents w/ tap targets
        ├── EmotionsView.swift       # States for a chosen emotion
        ├── EmotionDetailView.swift
        └── CalendarView.swift       # Calendar tab (placeholder "Coming soon")
```

Root view is `NavBar` (a `TabView` with Atlas + Calendar tabs). Each tab embeds its own `NavigationStack`; within the Atlas stack, drilling into emotions uses value-based `NavigationLink(value: emotion)`.

## Key domain model (Models/Emotion.swift)

- `Emotion` — id, name, color, `colorPalette: [[Double]]` (RGB triples mirroring `configsByEmotion`), `gradientStops: [GradientStop]`, and `states: [EmotionState]`.
- `EmotionState` — sub-emotion with `intensityRank`, `rangeMin/rangeMax` on a 0–10 intensity axis, and `peakOffsetX/Y` in domain units (drives mountain peak positioning).
- `GradientStop` — `color` + `location` (0…1).

Hashing/equality on both types is by `id` only.

## Conventions

- SwiftUI-first — see [Platform](#platform) and [UI work — required workflow](#ui-work--required-workflow).
- Custom font: `.raleway(size:weight:)` extension (see `Extensions/Color+Emotions.swift`).
- Color palettes and gradient definitions come from the JS reference — preserve fidelity when adjusting.
- Dark mode is forced (`.preferredColorScheme(.dark)` at the app root); the app uses a dark theme ported from the Claude design. Liquid Glass surfaces are evaluated against this dark theme — light-mode testing is N/A while the force is in place.
- `ContinentLayout.center(emotionIndex:in:)` positions continents on the ring; reuse rather than recomputing positions.

## Platform

- **Framework:** SwiftUI. Use `UIViewRepresentable` / `UIViewControllerRepresentable` only when SwiftUI cannot reasonably express the UI.
- **Deployment target:** iOS 26. No `#available` gates are needed for current features.
- **Design language:** Liquid Glass (iOS 26+).

## UI work — required workflow

Before writing or modifying any view, follow this order:

1. **Check local Apple docs first** in [docs/apple/](docs/apple/):
   - [docs/apple/hig/](docs/apple/hig/) — Human Interface Guidelines (component patterns, layout, interaction).
   - [docs/apple/liquid-glass/](docs/apple/liquid-glass/) — Liquid Glass adoption guide.
   - These are the source of truth. Grep them for the component or pattern you're about to build.
2. **Prefer native components** in this order:
   1. A standard SwiftUI component (`TabView`, `NavigationStack`, `List`, `Form`, `Menu`, `Button`, etc.) with the appropriate style modifier.
   2. A SwiftUI component wrapping a UIKit one via `UIViewRepresentable`.
   3. A custom component — only if (1) and (2) genuinely don't fit. State the reason in a code comment when going custom.
3. **Apply Liquid Glass correctly:**
   - Use system materials and `.glassEffect()` / `GlassEffectContainer` rather than reinventing translucency with blurs and gradients.
   - Respect concentricity: corner radii should align with the enclosing container.
   - Don't stack glass on glass — group with `GlassEffectContainer` instead.
   - Verify contrast on busy backgrounds in dark mode (the app is dark-forced at the root). Light-mode testing is out of scope while `.preferredColorScheme(.dark)` is enforced.

## Accessibility (non-negotiable)

- Every interactive element has an accessibility label.
- Support Dynamic Type — no hard-coded font sizes for body text.
- Verify VoiceOver order matches visual order.
- Hit targets ≥ 44×44 pt.

## Code style

- One view per file for non-trivial views.
- Extract subviews when a `body` exceeds ~50 lines.
- Every view has a `#Preview` rendered in the app's dark theme (`.preferredColorScheme(.dark)`) and a Dynamic Type XL variant (`.dynamicTypeSize(.accessibility5)` or similar).

## When unsure

- Ask before inventing a pattern that isn't in the HIG.
- If the local docs don't cover something, say so rather than guessing — re-run [scripts/sync-apple-docs.py](scripts/sync-apple-docs.py) to refresh the cache rather than shipping a hallucinated API.

## Building / running

Open `emotions-in-action.xcodeproj` in Xcode and run on an iOS Simulator (or device). There is no SwiftPM / external dependency setup — pure Xcode project, Swift + SwiftUI, fonts bundled in `Fonts/`.

### Command-line builds (for Claude)

Build for a simulator without opening Xcode:

```sh
# List available simulators
xcrun simctl list devices available

# Build for a generic iOS Simulator
xcodebuild \
  -project emotions-in-action.xcodeproj \
  -scheme emotions-in-action \
  -destination 'generic/platform=iOS Simulator' \
  build

# Build + run tests (if/when a test target exists)
xcodebuild \
  -project emotions-in-action.xcodeproj \
  -scheme emotions-in-action \
  -destination 'platform=iOS Simulator,name=iPhone 15' \
  test

# Quieter output via xcbeautify (optional): pipe with `| xcbeautify`
```

Prefer `xcodebuild build` over `clean build` during iteration — full cleans are slow and rarely needed.

## Notes for Claude

- This is a personal/learning "vibecoding" project — bias toward small, focused changes and preserving the existing visual style.
- Visual changes are easier to evaluate in the simulator than to reason about from code; when unsure, say so rather than guessing.
- When adding new emotions or states, update `EmotionData.swift` — it's the single source of truth.
- Ask before creating a new git branch. Don't infer the strategy from context (e.g. "previous PR merged → new branch") — propose a name and wait for confirmation. Same goes for branch deletion, force pushes, and other shared-state git operations.
- **Never `git commit` or `git push` without an explicit, unambiguous instruction for *that* step.** Wording like "continue with PR N", "do PR N", or "build it" is *not* approval to commit or push — it's approval to write and verify the code. Stop after the build passes, show the diff, and wait. Approval for one PR's push does not roll forward to the next.
- The user always opens pull requests themselves. After pushing a branch (only when explicitly told to push), hand back the GitHub "create PR" URL plus a ready-to-paste title and body — do not run `gh pr create` and do not suggest installing `gh`.
