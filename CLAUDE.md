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
    │   └── MountainShape.swift      # Triangle/mountain shape for state intensities
    └── Views/
        ├── ContinentsView.swift     # Root: animated ring of continents w/ tap targets
        ├── SubEmotionsView.swift    # States for a chosen emotion
        └── SubEmotionDetailView.swift
```

Navigation uses `NavigationStack` with value-based `NavigationLink(value: emotion)`.

## Key domain model (Models/Emotion.swift)

- `Emotion` — id, name, color, `colorPalette: [[Double]]` (RGB triples mirroring `configsByEmotion`), `gradientStops: [GradientStop]`, and `states: [EmotionState]`.
- `EmotionState` — sub-emotion with `intensityRank`, `rangeMin/rangeMax` on a 0–10 intensity axis, and `peakOffsetX/Y` in domain units (drives mountain peak positioning).
- `GradientStop` — `color` + `location` (0…1).

Hashing/equality on both types is by `id` only.

## Conventions

- SwiftUI only — no UIKit unless unavoidable.
- Custom font: `.raleway(size:weight:)` extension (see `Extensions/Color+Emotions.swift`).
- Color palettes and gradient definitions come from the JS reference — preserve fidelity when adjusting.
- Light mode is forced (`.preferredColorScheme(.light)` at the app root).
- `ContinentLayout.center(emotionIndex:in:)` positions continents on the ring; reuse rather than recomputing positions.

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
