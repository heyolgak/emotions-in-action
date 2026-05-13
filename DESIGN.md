________________


iOS Emotion Tracking App — Design Brief
Project overview
Design a four-screen iOS app for logging and reviewing emotions, grounded in the Atlas of Emotions by Paul and Eve Ekman (https://atlasofemotions.org). The user can (a) explore five emotion "continents," see the emotions within each, and log how they feel, and (b) review past logs on a calendar.
Target: iPhone 16 Pro, 393 × 852 pt, iOS 26 with Liquid Glass adopted throughout.
Visual approach
Dark mode only, across the whole app. The Atlas screens (1 and 2) are a dark adaptation of Ekman's painterly Atlas aesthetic: luminous, slightly desaturated continent colors with soft outer glow, layered translucency reading as light emission against the black void — like nebulae, not ink on paper. The Calendar screens (3 and 4) follow iOS 26 Calendar conventions: clean, minimal, system-native. The whole app feels contemplative and spacious; closer to a meditation app than a productivity tracker.
Global design system
Background: true black (#000) throughout.
Palette (iOS system colors, applied with translucency and glow on the Atlas screens):
* Anger → systemRed (#FF453A)
* Sadness → systemBlue (#0A84FF)
* Fear → systemPurple (#BF5AF2)
* Disgust → systemGreen (#30D158)
* Enjoyment → systemOrange (#FF9F0A)
Plus white, grays for chrome, and standard iOS dark-mode label/separator tokens.
Typography:
* New York (serif), Regular — Large Titles only, 34pt / 41pt line height.
* SF Pro — everything else. Follow Apple's Dynamic Type scale: Title 1 (28pt), Title 2 (22pt), Title 3 (20pt), Headline (17pt Semibold), Body (17pt), Subhead (15pt), Footnote (13pt), Caption (12pt).
* Reference: https://developer.apple.com/design/human-interface-guidelines/typography
Liquid Glass:
* Adopt per https://developer.apple.com/documentation/TechnologyOverviews/adopting-liquid-glass.
* Use for: the tab bar, back button, year/month selectors, action button clusters, the Today button, view-switcher pills, the emotion detail card, the Log button, and the confirmation toast.
* Properties to express: translucency, subtle specular edge highlights, soft inner glow, clear depth layering above the background.
Tab bar (visible on Screens 1, 3, 4 — hidden on Screen 2):
* Standard iOS 26 floating Liquid Glass pill near the bottom of the screen.
* Two tabs: Atlas (default, active on Screen 1) and Calendar (active on Screens 3 and 4).
* Use appropriate SF Symbols (e.g., circle.hexagongrid or similar organic glyph for Atlas; calendar for Calendar). Active tab in white; inactive in gray.
Motion:
* Slow, breath-like. Continent shapes and emotion peaks oscillate gently (4–6 second cycles, staggered phases).
* Spring physics on tap interactions, low stiffness.
* No abrupt transitions.
________________


Screen 1 — Atlas (root)
Background: true black.
Large title: "Olga, how do you feel today?" — New York Regular, 34pt, white, top of safe area, standard leading padding.
Five continents arranged across the canvas:
* Each continent is an irregular organic blob — soft, asymmetric ellipse, not a perfect circle.
* Each blob is filled with its continent color rendered as layered translucency with a soft outer glow: think of a slightly desaturated luminous form emitting light against the black background. Subtle inner gradient (brighter at center, fading toward edges). Outer halo extending well beyond the blob's edge.
* The five blobs overlap heavily in a dense composition — not a grid. Where blobs cross, the colors mix and brighten. Reference the spatial density of reference 1.png, but in dark adaptation.
* Suggested arrangement: Anger top-center, Fear upper-left, Sadness right, Disgust lower-left, Enjoyment lower-center.
* Slow breathing animation: each blob scales 1.0 → 1.04 → 1.0 over ~5 seconds, with staggered phases so the group pulses out of sync. Slight horizontal/vertical drift (±6pt) on a longer cycle.
* Label for each continent: name in SF Pro Subhead Semibold (15pt), in the continent's color, uppercase, positioned at or just outside the blob's edge. Names: ANGER, SADNESS, FEAR, DISGUST, ENJOYMENT.
Footer text: "Based on the Ekmans' Atlas of Emotions" — SF Pro Footnote (13pt), gray, centered, just above the tab bar.
Tab bar: floating Liquid Glass pill, Atlas tab active.
Interaction: tapping a continent transitions to Screen 2 with that continent's color theme and emotion set.
________________


Screen 2 — Continent detail (emotions as a mountain range)
Background: true black. Tab bar hidden on this screen.
Back button: Liquid Glass circle with chevron.left SF Symbol, top-left of safe area, on a translucent dark background.
Title: Continent name in New York Regular, 34pt, in the continent's color, uppercase, left-aligned beneath the back button. (e.g., "ENJOYMENT" in systemOrange.)
Subtitle: "Tap a state to learn more" — SF Pro Subhead (15pt), gray, beneath the title.
Mountain range visualization filling the lower half of the screen:
* Each emotion within the continent is rendered as a translucent triangular peak in the continent's color, rising from the bottom edge of the screen. On dark mode, peaks read as glowing, slightly desaturated forms with soft edges — light emission, not paint.
* Peaks overlap with translucency (~40–50% opacity each), and overlapping regions blend into richer, brighter color.
* Peaks are arranged left-to-right along an intensity axis: least intense on the left, most intense on the right.
* Show tick marks along the baseline.
* "LEAST INTENSE" label bottom-left, SF Pro Caption (12pt), uppercase, gray.
* Each peak's name label sits at or just above its tip, in SF Pro Subhead Semibold (15pt), in the continent's color, uppercase.
* Match the structure of reference 2_1.png (light) translated to dark.
Emotion sets per continent (from Ekman's actual taxonomy at atlasofemotions.org; use 6–8 emotions per continent for visual clarity):
* Anger: Annoyance, Frustration, Exasperation, Argumentativeness, Bitterness, Vengefulness, Fury
* Sadness: Disappointment, Discouragement, Distraughtness, Resignation, Helplessness, Hopelessness, Grief, Despair
* Fear: Trepidation, Nervousness, Anxiety, Dread, Desperation, Panic, Horror, Terror
* Disgust: Dislike, Aversion, Distaste, Repugnance, Revulsion, Abhorrence, Loathing
* Enjoyment: Sensory Pleasure, Rejoicing, Compassion/Joy, Amusement, Schadenfreude, Relief, Peace, Pride
Use the Enjoyment set in the mock (per reference 2_1.png).
Tap interaction (per reference 2_2.png):
* Tapping a peak brings up a Liquid Glass detail card overlaid on the canvas, roughly 80% screen width, positioned in the upper-middle area.
* Card contents:
   * Emotion name — SF Pro Headline (17pt) Semibold, in continent color, uppercase.
   * Close button (×) — top-right of card, in continent color.
   * Short definition — SF Pro Body (15pt), in continent color at slightly reduced opacity. Example for Exasperation: "Anger caused by a repeated or strong nuisance."
   * Log button — Liquid Glass capsule, full card-width, beneath the description. Label "Log this emotion" in SF Pro Headline Semibold, in continent color.
* The tapped peak scales up slightly and brightens; other peaks dim to ~25% opacity.
Logging behavior:
1. User taps "Log this emotion."
2. Haptic confirmation.
3. Detail card animates closed; mountain range fades out; screen transitions to Screen 1 (Atlas).
4. On Atlas, an auto-dismissing Liquid Glass toast appears centered near the top: "{Emotion} logged" in SF Pro Headline (17pt), white, with a small colored dot (continent color) preceding the text. Fades in over 200ms, holds for ~2s, fades out over 300ms.
________________


Screen 3 — Calendar (month view)
Reference 3.png directly. This screen mirrors the iOS 26 Calendar app.
Background: true black.
Top chrome (Liquid Glass pills):
* Top-left: year pill — chevron.left + "2026", SF Pro Body, white.
* Top-right: action cluster pill containing three icons — view-switcher (segmented glyph), search (magnifying glass), add (+).
Month label: "May" — SF Pro Display, ~36pt, Bold, white, left-aligned beneath the chrome row. Inline month dividers (e.g., "Jun", "Apr") appear as the user scrolls.
Weekday header: M T W T F S S — SF Pro Caption, gray, evenly spaced 7-column.
Day grid:
* Day numbers in SF Pro Title 2 (22pt), white for current month, dimmed gray for weekends and adjacent months.
* Default scroll position: Today is visible on screen load.
* Today marker: filled white circle with black numeral inside. (Replaces the red circle in the iOS Calendar reference.)
* If Today has logged emotions, the dot/capsule indicator appears beneath the white circle just like any other date.
Logged emotion indicators (per the updated reference 3.png):
* One emotion logged that day: a single 4pt-diameter dot in the continent's color, centered beneath the day number.
* Two to five emotions logged that day: a horizontal capsule beneath the day number, divided into equal-width color segments — one segment per logged emotion, in the order they were logged. Capsule height ~4pt, total width scales with segment count.
* More than five emotions: show the first five segments only (no "…" needed at this stage).
* Empty dates show just the day number — no placeholder.
Bottom chrome:
* Bottom-left: "Today" Liquid Glass pill — tapping snaps the view back to today's row.
* Bottom-center: floating Liquid Glass tab bar (Atlas / Calendar), Calendar tab active.
* Bottom-right: view-switcher pill with two icons (month grid, inbox/list).
Empty calendar state (no emotions ever logged): identical to the populated view, but with zero dots or capsules anywhere. Scrolled to Today. The "Today" pill and tab bar remain visible.
Interaction: tapping a date → Screen 4.
________________


Screen 4 — Date detail
Reference 4.png directly.
Background: true black. Tab bar visible (Calendar tab active).
Top chrome:
* Top-left: month pill — chevron.left + month name (e.g., "May"), SF Pro Body, white. Tapping returns to Screen 3.
* Top-right: action cluster pill — list-view, search, add.
Week strip (pinned beneath the chrome, horizontal scroll):
* Seven days of the selected week, weekday letters (M T W T F S S) above and day numbers below.
* Selected day: filled white circle with black numeral.
* Other days: white text for in-month, gray for adjacent months.
* Horizontal swipe shifts to adjacent weeks.
Date title: "Tuesday – 5 May 2026" — SF Pro Headline (17pt), white, centered, beneath the week strip with a hairline separator above and below.
Timeline body:
* Vertical scrollable timeline spanning 00:00–23:59.
* Default visible range on load: 11:00–21:00 (scrolled to land in this window).
* Hour markers at each hour, SF Pro Footnote (13pt), gray, left-aligned.
* Hairline horizontal separators per hour.
Logged emotions appear as colored bars placed at their logged time (reference 4.png shows the event-block pattern):
* Bar background: continent color at ~20% opacity.
* Left edge: solid 3pt vertical accent in the full continent color.
* Inside the bar:
   * Emotion name — SF Pro Headline (15pt) Semibold, in continent color. e.g., "Frustration."
   * Time — SF Pro Caption (12pt), in continent color, with a clock SF Symbol prefix. e.g., "🕐 14:32".
* Bar height matches roughly one hour slot. Multiple emotions logged in the same hour stack vertically.
Empty state for the day: if no emotions logged, show "No emotions logged" — SF Pro Body (17pt), gray, centered in the timeline area.
Bottom chrome: same "Today" pill (snaps to today's date) + floating tab bar + view-switcher cluster.
________________


Deliverables
* All four screens designed as a connected flow.
* Tap/active states for: continents (Screen 1), emotion peaks and the detail card (Screen 2), dates (Screen 3), week-strip days (Screen 4), and tab bar tabs.
* The "{Emotion} logged" confirmation toast on Atlas.
* Brief motion annotations (timing, easing) for the breathing animations, mode transitions, tap responses, and toast.