import SwiftUI
import SwiftData

struct EmotionsView: View {
    let emotion: Emotion

    @State private var selectedState: EmotionState?
    @State private var scrollPositionID: String?
    @State private var toastItem: ToastItem?
    @State private var sheetContentHeight: CGFloat = 220

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.modelContext) private var modelContext

    private struct ToastItem: Equatable, Identifiable {
        let id = UUID()
        let name: String
        let color: Color
    }

    private let domainMax: Double = 10.0
    // Per-emotion Y scale: most emotions cap at 10, sadness's 1.25× isosceles
    // pushes the tallest peak (anguish) to ~11.75 — we expand the y-axis
    // dynamically so every state fits inside the chart.
    private var yDomainMax: Double {
        let peaks = emotion.states.map {
            baseStrengthMod * $0.rangeCenter + $0.peakOffsetY
        }
        return max(10.0, (peaks.max() ?? 10.0) * 1.05)
    }
    // states.js: sadness's isosceles peak Y = 1.25 * centerX; others = 1.0 * centerX.
    private var baseStrengthMod: Double { emotion.id == "sadness" ? 1.25 : 1.0 }

    // Label sits ABOVE each peak. Gap = distance from peak tip to label center.
    private let labelGapAbovePeak: CGFloat = 16
    // states.js shifts overlapping labels by 30px vertically; we use 24pt to
    // keep stacked rows close to the peak.
    private let collisionLevelOffset: CGFloat = 24
    // Approximate line height for the 18pt Raleway label (used for collision
    // boxes; SwiftUI lays out the actual text from intrinsic size).
    private let estLabelHeight: CGFloat = 24
    // Padding added to the measured collision rect on each side. UIFont width
    // measurement falls back to SF Pro (Raleway has no exact PostScript-name
    // match for `UIFont(name: "Raleway", …)`), which is slightly narrower than
    // SwiftUI's actual Raleway-Regular render. Without this pad, neighbouring
    // labels can pass collision detection but visibly overlap on screen.
    private let labelCollisionPad: CGFloat = 4
    // Top space reserved for stacked labels above the tallest peak. The
    // cross-level collision check can push dense emotions (sadness/enjoyment)
    // to level 6+ — sized for up to 7 levels (0…6) so the topmost label
    // doesn't clip against the chart's top edge.
    // = 6 * collisionLevelOffset + halfH + labelGap + margin = 144 + 12 + 16 + 8
    private let labelTopReserve: CGFloat = 180
    private let labelFontSize: CGFloat = 13

    private let minChartWidth: CGFloat = 720
    // Inset at the very start and end of the scale (NOT around the whole
    // chart) — keeps the leftmost peak / "LEAST INTENSE" axis label and the
    // rightmost peak / "MOST INTENSE" off the chart edges. Mirrors the
    // headerView's `.padding(.horizontal, 24)`.
    private let scaleEndPadding: CGFloat = 24
    // Inner bound for label clamping so the label edge never exceeds the chart.
    private let labelEdgeMargin: CGFloat = 4

    var body: some View {
        VStack(spacing: 0) {
            headerView
            Spacer(minLength: 0)
            scrollableChart
        }
        .background(Color(red: 26/255, green: 26/255, blue: 26/255))
        // Chart peak labels and the bottom axis are `.position()`-laid with
        // hand-computed collision rects — they can't scale arbitrarily without
        // breaking layout. Cap the whole view at .xxLarge so accessibility
        // sizes still tick up flow-laid header text without overflowing peaks.
        .dynamicTypeSize(...(.xxLarge))
        // Intentional: no `.navigationTitle` — the visible emotion title is
        // hand-laid in `headerView` (uppercased serif, custom tracking), matching
        // the Atlas tab's hand-laid title convention. `.inline` keeps the system
        // nav bar at standard height so the back chevron sits compact above the
        // chart instead of reserving large-title space.
        .navigationBarTitleDisplayMode(.inline)
        .sheet(item: $selectedState) { state in
            EmotionDetailCallout(
                state: state,
                emotion: emotion,
                onCancel: { selectedState = nil },
                onLog: { logEmotion(state) }
            )
            .onGeometryChange(for: CGFloat.self) { proxy in
                proxy.size.height
            } action: { newHeight in
                sheetContentHeight = newHeight
            }
            .presentationDetents([.height(sheetContentHeight)])
            .presentationDragIndicator(.hidden)
        }
        .overlay(alignment: .bottom) {
            if let toast = toastItem {
                ConfirmationToast(emotionName: toast.name, color: toast.color)
                    // Sit where the action sheet was: roughly the upper half of
                    // the dismissed sheet's content area. Sheet height is captured
                    // in `sheetContentHeight`; the 0.6 factor places the toast
                    // near the sheet's top edge so the dismiss → confirm motion
                    // feels continuous in the same screen region.
                    .padding(.bottom, max(sheetContentHeight * 0.6, 80))
                    .transition(toastTransition)
                    .id(toast.id)
            }
        }
        .animation(reduceMotion ? .easeInOut(duration: 0.2) : .spring(duration: 0.35), value: toastItem)
    }

    private var toastTransition: AnyTransition {
        reduceMotion
            ? .opacity
            : .move(edge: .bottom).combined(with: .opacity)
    }

    private func logEmotion(_ state: EmotionState) {
        UINotificationFeedbackGenerator().notificationOccurred(.success)
        modelContext.insert(LoggedEmotion(
            date: .now,
            emotionID: emotion.id,
            stateID: state.id
        ))
        selectedState = nil
        let item = ToastItem(name: state.name, color: emotion.color)
        toastItem = item
        // Toast auto-dismisses in 2.5s — too fast for VoiceOver users to
        // navigate to it, so announce the confirmation directly.
        UIAccessibility.post(notification: .announcement, argument: "Logged \(state.name)")
        Task {
            try? await Task.sleep(for: .milliseconds(2500))
            if toastItem?.id == item.id { toastItem = nil }
        }
    }

    private func selectState(_ state: EmotionState) {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        selectedState = state
    }

    private func shapeOpacity(for state: EmotionState) -> Double {
        guard let sel = selectedState else { return 1.0 }
        return state.id == sel.id ? 1.0 : 0.15
    }

    private func labelOpacity(for state: EmotionState) -> Double {
        guard let sel = selectedState else { return 1.0 }
        return state.id == sel.id ? 0.0 : 0.3
    }

    // MARK: - Header

    private var headerView: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                // section-text h1 on the web: 46px, font-weight normal (400), uppercased.
                Text(emotion.name.uppercased())
                    .font(.system(.largeTitle, design: .serif).weight(.regular))
                    .tracking(0.5)
                    .foregroundStyle(emotion.color)
                Text("Tap a state to learn more")
                    .font(.subheadline)
                    .tracking(-0.24)
                    .foregroundStyle(Color(red: 235/255, green: 235/255, blue: 245/255).opacity(0.55))
            }
            Spacer()
        }
        .padding(.horizontal, 24)
        .padding(.top, 20)
        .padding(.bottom, 8)
    }

    // MARK: - Triangle landscape

    private struct TriangleLayout {
        let leftX: CGFloat
        let rightX: CGFloat
        let peakX: CGFloat
        let peakY: CGFloat
        let baseY: CGFloat
    }

    /// Drawing order for the shapes — mirrors states.js `parseStates` sort:
    /// largest peaks (highest range.min + range.max) first, so they render
    /// behind; shorter/narrower peaks last, so they sit on top and stay
    /// visible. Tiebreaks: lower range.min first, then descending name.
    /// Fear gets a manual override that pushes `panic` one slot toward the
    /// front (matches the splice in the JS).
    /// Returns (originalIndex, state) — the original index is preserved so
    /// disgust's deterministic facet seed stays stable per state.
    private func drawOrder(for emotion: Emotion) -> [(Int, EmotionState)] {
        var ordered = emotion.states.enumerated().sorted { a, b in
            let da = a.element.rangeMin + a.element.rangeMax
            let db = b.element.rangeMin + b.element.rangeMax
            if da != db { return da > db }
            if a.element.rangeMin != b.element.rangeMin {
                return a.element.rangeMin < b.element.rangeMin
            }
            return a.element.name > b.element.name
        }.map { ($0.offset, $0.element) }

        if emotion.id == "fear",
           let panicIdx = ordered.firstIndex(where: { $0.1.id == "panic" }),
           panicIdx + 1 < ordered.count {
            let panic = ordered.remove(at: panicIdx)
            ordered.insert(panic, at: panicIdx + 1)
        }
        return ordered
    }

    private func layout(for state: EmotionState, gw: CGFloat, gh: CGFloat) -> TriangleLayout {
        // states.js isosceles + offsetPoints:
        //   peakX = centerX + offsetX
        //   peakY = baseStrengthMod * centerX + offsetY   (offsetY is multiplied by the
        //   outer strengthMod=1.0, NOT by 1.25 even for sadness)
        let centerX     = state.rangeCenter
        let peakXDomain = centerX + state.peakOffsetX
        let peakYDomain = baseStrengthMod * centerX + state.peakOffsetY

        // Scale 0…10 maps to [scaleEndPadding, gw - scaleEndPadding] — gutter
        // only at the very left and very right of the scale.
        let usableWidth = max(gw - 2 * scaleEndPadding, 0)
        let leftX  = scaleEndPadding + CGFloat(state.rangeMin / domainMax) * usableWidth
        let rightX = scaleEndPadding + CGFloat(state.rangeMax / domainMax) * usableWidth
        let peakX  = scaleEndPadding + CGFloat(peakXDomain / domainMax) * usableWidth
        let drawableHeight = max(gh - labelTopReserve, 0)
        let peakH  = CGFloat(peakYDomain / yDomainMax) * drawableHeight
        return TriangleLayout(
            leftX: leftX, rightX: rightX, peakX: peakX,
            peakY: gh - peakH, baseY: gh
        )
    }

    private var scrollableChart: some View {
        GeometryReader { outer in
            let chartWidth = max(outer.size.width, minChartWidth)
            let totalHeight = outer.size.height
            // 10pt tick + 15pt gap + ~14pt label + small bottom margin (matches
            // states.js xAxis.tickSize(10) and xAxisLabels.tickSize(25)).
            let axisHeight: CGFloat = 44
            let landscapeHeight = max(totalHeight - axisHeight, 0)

            ScrollView(.horizontal, showsIndicators: false) {
                VStack(spacing: 0) {
                    landscapeView(width: chartWidth, height: landscapeHeight)
                    bottomAxis(width: chartWidth)
                        .frame(height: axisHeight, alignment: .top)
                }
                .frame(width: chartWidth)
            }
            // Center the selected state's peak in the viewport via the
            // hidden scrollTargetMarkers (see below). SwiftUI clamps the
            // resolved offset to [0, chartWidth - viewportWidth], so peaks
            // near the start/end naturally sit 24pt from the screen edge —
            // matching scaleEndPadding and the header's back-button column.
            .scrollPosition(id: $scrollPositionID, anchor: .center)
            .onChange(of: selectedState?.id) { _, newID in
                guard let id = newID else { return }
                withAnimation(.easeInOut(duration: 0.45)) {
                    scrollPositionID = id
                }
            }
        }
        .padding(.bottom, 20)
    }

    private func landscapeView(width gw: CGFloat, height gh: CGFloat) -> some View {
        let stops = Gradient(stops: emotion.gradientStops.map {
            Gradient.Stop(color: $0.color, location: CGFloat($0.location))
        })
        let placed = placedLabels(gw: gw, gh: gh)

        return ZStack(alignment: .bottom) {
            Canvas { context, size in
                context.fill(
                    Path(CGRect(origin: .zero, size: size)),
                    with: .color(Color(red: 26/255, green: 26/255, blue: 26/255))
                )

                for (idx, state) in drawOrder(for: emotion) {
                    let l = layout(for: state, gw: gw, gh: gh)
                    let path = EmotionShape.path(
                        emotionID: emotion.id,
                        leftBase:  CGPoint(x: l.leftX,  y: l.baseY),
                        peak:      CGPoint(x: l.peakX,  y: l.peakY),
                        rightBase: CGPoint(x: l.rightX, y: l.baseY),
                        seed: UInt64(idx + 1) &* 2654435761
                    )
                    // On the dark backdrop, use additive (plusLighter) blending
                    // so overlapping gradient-filled shapes brighten where they
                    // stack — the dark-mode analogue of the original multiply.
                    context.drawLayer { layer in
                        layer.blendMode = .plusLighter
                        layer.fill(path, with: .linearGradient(
                            stops,
                            startPoint: CGPoint(x: l.leftX,  y: l.baseY),
                            endPoint:   CGPoint(x: l.rightX, y: l.baseY)
                        ))
                    }
                }
            }
            .frame(width: gw, height: gh)
            // states.js applies an SVG blur filter to sadness shapes
            // (stdDeviation up to 3). Matched here with a SwiftUI blur on
            // the Canvas only — the ZStack's labels stay sharp.
            .blur(radius: emotion.id == "sadness" ? 3 : 0)
            // Background dismisser. Attached directly to the Canvas
            // (always present, lowest in the outer ZStack), not a
            // conditional overlay. A separate conditional layer was
            // racing with the state Buttons: on the second tap it would
            // fire AFTER the Button action and reset `selectedState` to
            // nil, which made `onChange` guard out and skip the
            // scroll-to-center.
            .contentShape(Rectangle())
            .onTapGesture {
                if selectedState != nil { selectedState = nil }
            }
            .accessibilityHidden(true)

            // Tap targets
            ForEach(emotion.states) { state in
                let l = layout(for: state, gw: gw, gh: gh)
                let width = l.rightX - l.leftX
                let height = l.baseY - l.peakY

                Button {
                    selectState(state)
                } label: {
                    Color.clear
                        .frame(width: max(width, 44), height: max(height, 44))
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .position(x: l.peakX, y: gh - height / 2)
                // Duplicate hit-target sitting under the visible label Button —
                // hide from VoiceOver so each peak announces once.
                .accessibilityHidden(true)
            }

            // Hidden scroll-target markers — one per state at its peakX,
            // wrapped in `.scrollTargetLayout()` so `.scrollPosition(id:)`
            // can center each peak by id.
            scrollTargetMarkers(width: gw)

            // states.js renders these as <h3>NAME</h3>: web body is 18px, h3 inherits
            // 1em × normal (400) Raleway with no letter-spacing. We resolve label
            // positions with an N-level collision pass so overlapping peaks
            // (especially in sadness/enjoyment with 11–13 states) don't produce
            // overlapping labels.
            ForEach(placed, id: \.state.id) { item in
                Button {
                    selectState(item.state)
                } label: {
                    Text(item.state.name.uppercased())
                        .font(.system(size: labelFontSize, weight: .semibold))
                        .tracking(1)
                        .foregroundStyle(emotion.color)
                        .fixedSize()
                        .frame(minHeight: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .position(item.center)
                .opacity(labelOpacity(for: item.state))
                .accessibilityLabel(item.state.name)
                .accessibilityHint("Opens details for \(item.state.name)")
                // VoiceOver order = visual left→right by peakX. `placed` is
                // returned in data order (stable diffing), so we set per-item
                // sort priority. Higher = read first; negating peakX puts the
                // leftmost (least-intense) peak first.
                .accessibilitySortPriority(-Double(item.center.x))
            }
            .animation(.easeInOut(duration: 0.3), value: selectedState?.id)
        }
        .frame(width: gw, height: gh)
        .clipped()
    }

    /// Hidden 1pt-tall row of zero-width markers placed in normal HStack
    /// flow at each state's peakX. Each marker carries `.id(state.id)`,
    /// and the HStack uses `.scrollTargetLayout()` so the enclosing
    /// `ScrollView`'s `.scrollPosition(id:anchor: .center)` binding can
    /// center any peak by id. Markers are not hit-testable and have no
    /// visual presence.
    private func scrollTargetMarkers(width gw: CGFloat) -> some View {
        // Sort states by peakX so leading-padding + spacers between markers
        // produce the correct positions in HStack flow.
        let sorted = emotion.states
            .map { (state: $0, peakX: layout(for: $0, gw: gw, gh: 0).peakX) }
            .sorted { $0.peakX < $1.peakX }

        return HStack(alignment: .top, spacing: 0) {
            if let firstX = sorted.first?.peakX {
                Color.clear.frame(width: firstX, height: 1)
            }
            ForEach(Array(sorted.enumerated()), id: \.element.state.id) { i, item in
                Color.clear
                    .frame(width: 1, height: 1)
                    .id(item.state.id)
                if i < sorted.count - 1 {
                    let gap = max(0, sorted[i + 1].peakX - item.peakX - 1)
                    Color.clear.frame(width: gap, height: 1)
                }
            }
        }
        .scrollTargetLayout()
        .frame(width: gw, height: 1, alignment: .topLeading)
        .allowsHitTesting(false)
    }

    // MARK: - Label placement (collision detection)

    private struct PlacedLabel {
        let state: EmotionState
        let center: CGPoint
    }

    /// Dynamic placement: labels are processed left-to-right by peakX. Each
    /// one tries level 0 (peakY - labelGapAbovePeak); if its rect intersects
    /// ANY rect already placed (regardless of level), it tries level 1, then
    /// 2, …, until it fits.
    ///
    /// The cross-level check matters because peaks vary in height: a label at
    /// level 1 sitting on a tall peak can occupy the same screen Y as a label
    /// at level 0 sitting on a shorter peak. A per-level-only check misses
    /// that and produces visible overlaps.
    private func placedLabels(gw: CGFloat, gh: CGFloat) -> [PlacedLabel] {
        let halfH = estLabelHeight / 2

        let raw = emotion.states.map { state -> (state: EmotionState, peakX: CGFloat, peakY: CGFloat, halfW: CGFloat) in
            let l = layout(for: state, gw: gw, gh: gh)
            let w = labelWidth(state.name.uppercased())
            // Pad the half-width so the collision rect is wider than the
            // measured text — see `labelCollisionPad` for why.
            return (state, l.peakX, l.peakY, w / 2 + labelCollisionPad)
        }

        let sorted = raw.sorted { $0.peakX < $1.peakX }

        var placed: [CGRect] = []
        var resultsByID: [String: PlacedLabel] = [:]

        for entry in sorted {
            let baseY = entry.peakY - labelGapAbovePeak
            // Clamp X so the label always fits inside the chart frame —
            // peaks at the extremes (e.g. frustration's peak at the chart's
            // left edge) would otherwise push the label off-screen.
            let minCenterX = entry.halfW + labelEdgeMargin
            let maxCenterX = gw - entry.halfW - labelEdgeMargin
            let centerX = max(minCenterX, min(entry.peakX, maxCenterX))
            let baseRect = CGRect(
                x: centerX - entry.halfW,
                y: baseY - halfH,
                width: entry.halfW * 2,
                height: estLabelHeight
            )

            var level = 0
            var rect = baseRect
            while placed.contains(where: { $0.intersects(rect) }) {
                level += 1
                rect = baseRect.offsetBy(dx: 0, dy: -CGFloat(level) * collisionLevelOffset)
                if level > 10 { break }  // safety cap
            }
            placed.append(rect)
            let center = CGPoint(x: centerX, y: baseY - CGFloat(level) * collisionLevelOffset)
            resultsByID[entry.state.id] = PlacedLabel(state: entry.state, center: center)
        }

        // Preserve the original (data) order so SwiftUI's diffing stays stable.
        return emotion.states.compactMap { resultsByID[$0.id] }
    }

    private func labelWidth(_ text: String) -> CGFloat {
        let uiFont = UIFont.systemFont(ofSize: labelFontSize, weight: .semibold)
        let tracked = NSAttributedString(string: text, attributes: [
            .font: uiFont,
            .kern: 1.0,
        ])
        return tracked.size().width
    }

    // MARK: - Bottom axis

    private func bottomAxis(width: CGFloat) -> some View {
        // states.js: xAxis is `d3.svg.axis().orient('bottom').ticks(10)
        //            .tickSize(10)`; xAxisLabels is `.tickSize(25)`, so the
        // end labels sit 25 pt below the axis line. Axis line/ticks use the
        // SCSS `stroke: $text-color` (#4D4D4D); labels use `%raleway-light`
        // (font-weight 200 → Font.Weight.thin) at 0.8em (~14 pt).
        let usableWidth = max(width - 2 * scaleEndPadding, 0)
        let axisColor = Color(red: 235/255, green: 235/255, blue: 245/255).opacity(0.45)
        return VStack(spacing: 15) {
            ZStack(alignment: .topLeading) {
                Rectangle()
                    .fill(axisColor)
                    .frame(width: usableWidth, height: 1)
                    .offset(x: scaleEndPadding, y: 0)

                ForEach(0...10, id: \.self) { i in
                    Rectangle()
                        .fill(axisColor)
                        .frame(width: 1, height: 10)
                        .offset(x: scaleEndPadding + CGFloat(i) / 10 * usableWidth, y: 0)
                }
            }
            // Use `.leading` alignment — without it the outer frame defaults to
            // .center, adding an extra (width - usableWidth)/2 = scaleEndPadding
            // shift on top of our explicit offsets and pushing the axis 24pt to
            // the right of where the shapes start.
            .frame(width: width, height: 10, alignment: .leading)

            HStack {
                Text("LEAST INTENSE")
                Spacer()
                Text("MOST INTENSE")
            }
            .font(.system(size: 11, weight: .semibold))
            .tracking(1.5)
            .foregroundStyle(axisColor)
            .padding(.horizontal, scaleEndPadding)
            .frame(width: width)
        }
        // Decorative scale legend — the peak labels carry the meaningful
        // content for VoiceOver.
        .accessibilityHidden(true)
    }
}

#Preview("Default (dark)") {
    NavigationStack { EmotionsView(emotion: EmotionData.anger) }
        .preferredColorScheme(.dark)
}

#Preview("Dynamic Type XL") {
    NavigationStack { EmotionsView(emotion: EmotionData.anger) }
        .preferredColorScheme(.dark)
        .dynamicTypeSize(.accessibility5)
}
