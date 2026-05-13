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
}

extension Font {
    /// Raleway from the bundled variable font (registered at app launch).
    /// Falls back to the system font if the family is unavailable.
    static func raleway(size: CGFloat, weight: Font.Weight = .regular) -> Font {
        Font.custom("Raleway", size: size).weight(weight)
    }
}
