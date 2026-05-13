import SwiftUI

// MARK: - Ring config (pre-seeded, deterministic)
//
// Values are pure factors so that absolute size adapts to the device at draw time.
// Mirrors Circle.js constants:
//   STROKE_WIDTH_MIN = 0.4, STROKE_WIDTH_VAR = 1.2
//   SIZE_MOD = 1 / (1 + 0.5 * (STROKE_WIDTH_MIN + STROKE_WIDTH_VAR)) ≈ 0.5556
//   weight = (0.4 + rand * 1.2) * size
//   initSpeed = rand * 0.2

struct RingConfig {
    let weightFactor: Double   // 0.4 ... 1.6  (multiplier on continent size)
    let initSpeed: Double      // 0 ... 0.2
    let phaseOffset: Double    // 0 ... 1, staggers ring spawns
    let colorIndex: Int        // index into emotion palette
}

// MARK: - Drift config (sinusoidal wander per continent)

struct DriftConfig {
    let freqX: Double   // radians/second
    let freqY: Double
    let phaseX: Double  // radians
    let phaseY: Double
    let breathFreq: Double   // radians/second, slow blob-wide pulsation
    let breathPhase: Double  // radians, staggers blobs
}

// MARK: - Continent layout

struct ContinentLayout {
    /// Offset from screen center as a fraction of screen height, matching
    /// BASE_TRANSFORMS from Continent.js:
    ///   anger:    (0.02, -0.20)
    ///   fear:    (-0.17, -0.16)
    ///   disgust: (-0.12,  0.14)
    ///   sadness:  (0.19,  0.00)
    ///   enjoyment:(0.02,  0.21)
    static let offsets: [(x: Double, y: Double)] = [
        ( 0.02, -0.20),   // anger
        (-0.17, -0.16),   // fear
        (-0.12,  0.14),   // disgust
        ( 0.19,  0.00),   // sadness
        ( 0.02,  0.21),   // enjoyment
    ]

    static func center(emotionIndex: Int, in size: CGSize) -> CGPoint {
        let cx = size.width  / 2
        let cy = size.height / 2
        let off = offsets[emotionIndex]
        return CGPoint(x: cx + off.x * size.height,
                       y: cy + off.y * size.height)
    }
}

// MARK: - Pre-computation

enum RingGeometry {
    static let ringsPerEmotion = 12
    static let baseSizeFactor: Double = 0.22                 // BASE_TRANSFORMS.size
    static let sizeMod: Double = 1.0 / 1.8                   // SIZE_MOD
    static let baseSpeed: Double = 0.05                       // BASE_SPEED
    static let baseAlpha: Double = 0.4                        // BASE_ALPHA
    static let driftAmplitudeFactor: Double = 0.015           // maxDist as fraction of screen height
    static let breathAmplitude: Double = 0.06                 // ±6% size pulsation

    /// Seeded pseudo-random in [0, 1) — purely deterministic.
    static func rand(_ n: Int) -> Double {
        let x = sin(Double(n) * 127.1) * 43758.5453123
        return x - floor(x)
    }

    static func rings(for emotionIndex: Int) -> [RingConfig] {
        let seed = emotionIndex * 300
        return (0..<ringsPerEmotion).map { i in
            let s = seed + i * 11
            return RingConfig(
                weightFactor: 0.4 + rand(s + 1) * 1.2,
                initSpeed:    rand(s + 2) * 0.2,
                phaseOffset:  rand(s + 3),
                colorIndex:   Int(rand(s + 4) * 1000) % 7
            )
        }
    }

    static func drift(for emotionIndex: Int) -> DriftConfig {
        let s = emotionIndex * 700
        let breathPeriod = 5.5 + rand(s + 4) * 1.5            // 5.5..7s
        return DriftConfig(
            freqX:      0.10 + rand(s)     * 0.15,            // ~25..60s period
            freqY:      0.12 + rand(s + 1) * 0.15,
            phaseX:           rand(s + 2) * .pi * 2,
            phaseY:           rand(s + 3) * .pi * 2,
            breathFreq: 2 * .pi / breathPeriod,
            breathPhase:      rand(s + 5) * .pi * 2
        )
    }

    /// Continent size in pt for a given screen height.
    static func continentSize(forScreenHeight h: Double) -> Double {
        baseSizeFactor * h * sizeMod
    }

    /// Pre-built arrays, computed once.
    static let allRings:  [[RingConfig]] = (0..<5).map { rings(for: $0) }
    static let allDrifts: [DriftConfig] = (0..<5).map { drift(for: $0) }
}
