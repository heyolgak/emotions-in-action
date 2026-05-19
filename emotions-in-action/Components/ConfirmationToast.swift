import SwiftUI

/// Liquid Glass capsule shown after an emotion is logged. Mirrors the
/// design's `Toast` component (components.jsx).
struct ConfirmationToast: View {
    let emotionName: String
    let color: Color

    var body: some View {
        HStack(spacing: 10) {
            Circle()
                .fill(color)
                .frame(width: 10, height: 10)
                .shadow(color: color, radius: 6)
            Text("\(emotionName) logged")
                .font(.system(size: 17, weight: .semibold))
                .tracking(-0.4)
                .foregroundStyle(.white)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
        .glassEffect(.regular, in: .capsule)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Logged \(emotionName)")
        .accessibilityAddTraits(.isStaticText)
    }
}

#Preview {
    ZStack {
        Color(red: 26/255, green: 26/255, blue: 26/255).ignoresSafeArea()
        ConfirmationToast(emotionName: "Anxiety", color: EmotionData.fear.color)
    }
}
