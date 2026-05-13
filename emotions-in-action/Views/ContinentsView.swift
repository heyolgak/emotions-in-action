import SwiftUI

struct ContinentsView: View {
    private let emotions = EmotionData.all

    var body: some View {
        GeometryReader { geo in
            ZStack {
                Color.white.ignoresSafeArea()

                // Animated ring canvas
                TimelineView(.animation) { timeline in
                    Canvas { context, size in
                        let t = timeline.date.timeIntervalSinceReferenceDate
                        drawAllContinents(context: context, size: size, time: t)
                    }
                }
                .ignoresSafeArea()

                // Invisible tap targets — one Circle per continent, centred on it
                ForEach(Array(emotions.enumerated()), id: \.offset) { index, emotion in
                    let center = ContinentLayout.center(emotionIndex: index, in: geo.size)
                    NavigationLink(value: emotion) {
                        Circle()
                            .fill(Color.clear)
                            .frame(width: 200, height: 200)
                    }
                    .position(center)
                }

                // Emotion name labels
                ForEach(Array(emotions.enumerated()), id: \.offset) { index, emotion in
                    let center = ContinentLayout.center(emotionIndex: index, in: geo.size)
                    Text(emotion.name.uppercased())
                        .font(.raleway(size: 16, weight: .regular))
                        .foregroundStyle(emotion.color)
                        .position(x: center.x, y: center.y + 100)
                        .allowsHitTesting(false)
                }

                // Title + footer
                VStack {
                    VStack(alignment: .center, spacing: 0) {
                        Text("ATLAS")
                        Text("OF")
                        Text("EMOTIONS")
                    }
                    .font(.raleway(size: 32, weight: .regular))
                    .tracking(1)
                    .foregroundStyle(Color.black)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.top, 36)
                    Spacer()
                    VStack(spacing: 4) {
                        Text("Five continents of emotion.")
                        Text("Tap one to explore what you feel.")
                    }
                    .font(.raleway(size: 16, weight: .regular))
                    .foregroundStyle(Color.textPrimary)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.bottom, 28)
                }
            }
        }
        .navigationBarHidden(true)
        .navigationDestination(for: Emotion.self) { emotion in
            SubEmotionsView(emotion: emotion)
        }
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

#Preview {
    NavigationStack { ContinentsView() }
}
