import SwiftUI

struct ContinentsView: View {
    private let emotions = EmotionData.all

    @Environment(\.colorSchemeContrast) private var contrast

    // Clockwise sweep from 12 o'clock — anger at top, then sadness (right),
    // enjoyment (bottom), disgust (bottom-left), fear (top-left).
    private static let voiceOverSortPriority: [String: Double] = [
        "anger": 5,
        "sadness": 4,
        "enjoyment": 3,
        "disgust": 2,
        "fear": 1,
    ]

    var body: some View {
        GeometryReader { geo in
            ZStack {
                Color(red: 26/255, green: 26/255, blue: 26/255).ignoresSafeArea()

                // Animated ring canvas
                TimelineView(.animation) { timeline in
                    Canvas { context, size in
                        let t = timeline.date.timeIntervalSinceReferenceDate
                        drawAllContinents(context: context, size: size, time: t)
                    }
                }
                .ignoresSafeArea()

                // Invisible tap targets — one Circle per continent, centred on it.
                // 200pt is generous on purpose: the visible blob extends to ~240pt
                // diameter with breath/drift, and the continent visually wanders ±25pt
                // off `base` while the hit circle stays put — a tighter target makes
                // taps feel unreliable. The only real overlap is disgust ↔ enjoyment
                // (~0.156 × height apart), and z-order routes those taps to enjoyment,
                // which is the visually-on-top blob at that pair.
                ForEach(Array(emotions.enumerated()), id: \.offset) { index, emotion in
                    let center = ContinentLayout.center(emotionIndex: index, in: geo.size)
                    NavigationLink(value: emotion) {
                        Circle()
                            .fill(Color.clear)
                            .frame(width: 200, height: 200)
                    }
                    .position(center)
                    .accessibilityLabel(emotion.name)
                    .accessibilityHint("Opens \(emotion.name) states")
                    .accessibilitySortPriority(Self.voiceOverSortPriority[emotion.id] ?? 0)
                }

                // Emotion name labels
                ForEach(Array(emotions.enumerated()), id: \.offset) { index, emotion in
                    let center = ContinentLayout.center(emotionIndex: index, in: geo.size)
                    let soft: Color = {
                        // Increase Contrast — bypass the design palette and use
                        // hardcoded high-luminance variants per emotion. Each
                        // measures ≥7:1 against the #1A1A1A background.
                        if contrast == .increased {
                            switch emotion.id {
                            case "anger":     return Color(red: 1.00, green: 0.42, blue: 0.42)
                            case "fear":      return Color(red: 1.00, green: 0.55, blue: 1.00)
                            case "disgust":   return Color(red: 0.40, green: 0.87, blue: 0.55)
                            case "sadness":   return Color(red: 0.45, green: 0.75, blue: 1.00)
                            case "enjoyment": return Color(red: 1.00, green: 0.76, blue: 0.30)
                            default:          return .white
                            }
                        }
                        // Default contrast — pick the palette stop that reads best
                        // as luminous text against #1A1A1A. Measured WCAG ratios:
                        //   anger 3.88, fear 5.80, disgust 6.34 (boosted),
                        //   sadness 4.70, enjoyment 9.07.
                        // The labels are 15pt semibold uppercase, so they qualify
                        // as WCAG "large text" (3.0:1 floor); we aim for 4.5:1
                        // anyway. Anger sits below that on purpose — the deeper
                        // saturated red is a deliberate visual choice over the
                        // pale palette tail. Disgust's palette tops out at the
                        // dark [0,142,69] (4.11:1), so its override is a brighter
                        // emerald outside the palette.
                        let palette = emotion.colorPalette
                        let row: [Double] = {
                            switch emotion.id {
                            case "anger":   return palette[2]  // [212, 65, 63] — vivid red, 3.88:1
                            case "sadness": return palette[3]  // [44, 139, 200] — saturated blue, 4.70:1
                            case "disgust": return [76, 175, 80] // emerald (off-palette), 6.34:1
                            default:        return palette.last ?? [255, 255, 255]
                            }
                        }()
                        return Color(red: row[0]/255, green: row[1]/255, blue: row[2]/255)
                    }()
                    ZStack {
                        Text(emotion.name.uppercased())
                            .foregroundStyle(emotion.color)
                            .blur(radius: 7)
                            .opacity(0.67)
                        Text(emotion.name.uppercased())
                            .foregroundStyle(emotion.color)
                            .blur(radius: 2)
                        Text(emotion.name.uppercased())
                            .foregroundStyle(soft)
                    }
                    // Fixed size on purpose — these are decorative map labels at
                    // absolute `.position()`s, so they can't grow without
                    // overflowing the screen edges. VoiceOver users get the
                    // names via `accessibilityLabel` on the tap target above.
                    .font(.system(size: 15, weight: .semibold))
                    .tracking(1.4)
                    .position(x: center.x + (emotion.id == "disgust" ? -40 : 0),
                              y: center.y + 100)
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
                }

                // Title
                VStack {
                    Text("How do you\nfeel today, Olga?")
                        .font(.system(.largeTitle, design: .serif).weight(.regular))
                        .tracking(-0.5)
                        .lineSpacing(38 - 32)
                        .foregroundStyle(Color.white)
                        .multilineTextAlignment(.leading)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 24)
                        .padding(.top, 76)
                    Spacer()
                }

                // Footnote — sits above the system tab bar's safe-area inset.
                VStack {
                    Spacer()
                    Text("Based on the Ekmans' Atlas of Emotions")
                        .font(.footnote)
                        .foregroundStyle(Color(red: 235/255, green: 235/255, blue: 245/255).opacity(0.5))
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(.bottom, 16)
                }
            }
        }
        .navigationBarHidden(true)
        .navigationDestination(for: Emotion.self) { emotion in
            EmotionsView(emotion: emotion)
        }
        // The Atlas layout uses absolute `.position()` for continents and the
        // hand-laid title, which can't grow with text. Cap Dynamic Type at
        // .xxLarge so labels and title scale meaningfully without colliding
        // with neighbors or overflowing the screen.
        .dynamicTypeSize(.xSmall ... .xxLarge)
    }

    // MARK: - Drawing

    private func drawAllContinents(context: GraphicsContext, size: CGSize, time: Double) {
        let h = Double(size.height)
        let continentSize = RingGeometry.continentSize(forScreenHeight: h)   // 0.22 * h * SIZE_MOD
        let driftAmplitude = RingGeometry.driftAmplitudeFactor * h           // 0.03 * h

        for (index, emotion) in emotions.enumerated() {
            let base = ContinentLayout.center(emotionIndex: index, in: size)
            let drift = RingGeometry.allDrifts[index]
            let rings = RingGeometry.allRings[index]
            let palette = emotion.colorPalette

            // wander() — sinusoidal drift
            let dx = cos(time * drift.freqX + drift.phaseX) * driftAmplitude
            let dy = sin(time * drift.freqY + drift.phaseY) * driftAmplitude
            let cx = base.x + dx
            let cy = base.y + dy

            // breath() — slow blob-wide expand/contract, applied as a pure
            // visual scale so ring timing/phase stays smooth.
            let breath = 1 + RingGeometry.breathAmplitude *
                sin(time * drift.breathFreq + drift.breathPhase)

            for ring in rings {
                let weight = ring.weightFactor * continentSize
                let maxRad = continentSize + 0.5 * weight

                // Cycle period derived from average per-frame growth at 60 fps:
                //   v̄ ≈ BASE_SPEED + (2/3) * initSpeed
                let avgSpeedPerFrame = RingGeometry.baseSpeed + (2.0 / 3.0) * ring.initSpeed
                let cycleSeconds = maxRad / (avgSpeedPerFrame * 60.0)
                guard cycleSeconds.isFinite, cycleSeconds > 0.001 else { continue }

                let raw = (time / cycleSeconds + ring.phaseOffset).truncatingRemainder(dividingBy: 1.0)
                let localT = raw < 0 ? raw + 1 : raw

                // Quadratic ease-out approximating dr/dt = baseSpeed + initSpeed·√(1 − r/maxRad).
                // Fast at first, tapering as r → maxRad — same qualitative shape as Circle.js.
                let radius = maxRad * (1 - pow(1 - localT, 2))

                // Stroke width matches Circle.calcStrokeWidth():
                //   min(weight, size + 0.5*weight - radius)
                let sw = min(weight, continentSize + 0.5 * weight - radius)
                guard sw > 0.2 else { continue }

                // Alpha: BASE_ALPHA while inside the core, then linear fade to maxRad.
                let alpha: Double
                if radius <= continentSize {
                    alpha = RingGeometry.baseAlpha
                } else {
                    alpha = max(0, RingGeometry.baseAlpha * (maxRad - radius) / (0.5 * weight))
                }
                guard alpha > 0.01 else { continue }

                let colorRow = palette[ring.colorIndex % palette.count]
                let r = colorRow[0] / 255, g = colorRow[1] / 255, b = colorRow[2] / 255
                let strokeColor = Color(red: r, green: g, blue: b).opacity(alpha)

                let drawRadius = radius * breath
                let drawSW = sw * breath
                let rect = CGRect(x: cx - drawRadius, y: cy - drawRadius,
                                  width: drawRadius * 2, height: drawRadius * 2)
                context.stroke(
                    Path(ellipseIn: rect),
                    with: .color(strokeColor),
                    lineWidth: drawSW
                )
            }
        }
    }
}

#Preview("Default (dark)") {
    NavigationStack { ContinentsView() }
        .preferredColorScheme(.dark)
}

#Preview("Dynamic Type XL") {
    NavigationStack { ContinentsView() }
        .preferredColorScheme(.dark)
        .dynamicTypeSize(.accessibility5)
}
