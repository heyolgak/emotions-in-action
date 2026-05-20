import SwiftUI

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let r = Double((int >> 16) & 0xFF) / 255
        let g = Double((int >> 8) & 0xFF) / 255
        let b = Double(int & 0xFF) / 255
        self.init(red: r, green: g, blue: b)
    }

    static let anger = Color(hex: "CC1C2B")
    static let fear = Color(hex: "8F278B")
    static let disgust = Color(hex: "006837")
    static let sadness = Color(hex: "4046A4")
    static let enjoyment = Color(hex: "F8881D")
    static let textPrimary = Color(hex: "4D4D4D")

    // Lighter siblings used for log-block text/accent on the dark backdrop —
    // the primary palette is too saturated to read at small sizes against the
    // 20%-alpha tinted backgrounds used in the day-detail timeline.
    static let angerSoft = Color(hex: "E36373")
    static let fearSoft = Color(hex: "BD7AB8")
    static let disgustSoft = Color(hex: "4E9F71")
    static let sadnessSoft = Color(hex: "7B81C4")
    static let enjoymentSoft = Color(hex: "FBB570")

    static func softColor(forEmotionID id: String) -> Color {
        switch id {
        case "anger": return .angerSoft
        case "fear": return .fearSoft
        case "disgust": return .disgustSoft
        case "sadness": return .sadnessSoft
        case "enjoyment": return .enjoymentSoft
        default: return .white
        }
    }
}

extension Font {
    /// Raleway from the bundled variable font (registered at app launch).
    /// Falls back to the system font if the family is unavailable.
    static func raleway(size: CGFloat, weight: Font.Weight = .regular) -> Font {
        Font.custom("Raleway", size: size).weight(weight)
    }
}
