import SwiftUI

struct GradientStop: Hashable {
    let color: Color
    let location: Double  // 0.0 … 1.0
}

struct Emotion: Identifiable, Hashable {
    let id: String
    let name: String
    let color: Color
    // RGB palette from Continent.js configsByEmotion, e.g. [[204,28,23], ...]
    let colorPalette: [[Double]]
    // Horizontal gradient stops (left-to-right across each triangle's base),
    // mirroring states.js #<emotion>-gradient stops.
    let gradientStops: [GradientStop]
    var states: [EmotionState]

    func hash(into hasher: inout Hasher) { hasher.combine(id) }
    static func == (lhs: Emotion, rhs: Emotion) -> Bool { lhs.id == rhs.id }
}

struct EmotionState: Identifiable, Hashable {
    let id: String
    let name: String
    let description: String
    let intensityRank: Int   // 1 = mildest
    let rangeMin: Double     // position on 0–10 intensity axis
    let rangeMax: Double
    let peakOffsetX: Double  // domain-units, applied to peak x
    let peakOffsetY: Double  // domain-units, applied to peak y (multiplied by strengthMod)

    var rangeCenter: Double { (rangeMin + rangeMax) / 2 }
    var rangeWidth:  Double { rangeMax - rangeMin }

    func hash(into hasher: inout Hasher) { hasher.combine(id) }
    static func == (lhs: EmotionState, rhs: EmotionState) -> Bool { lhs.id == rhs.id }
}
