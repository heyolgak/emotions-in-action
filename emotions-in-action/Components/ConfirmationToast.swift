import SwiftUI

/// Liquid Glass capsule shown after an emotion is logged. Mirrors the
/// design's `Toast` component (components.jsx).
struct ConfirmationToast: View {
    let emotionName: String
    let color: Color

    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency

    var body: some View {
        HStack(spacing: 10) {
            Circle()
                .fill(color)
                .frame(width: 10, height: 10)
                .shadow(color: color, radius: 6)
            Text("\(emotionName) logged")
                .font(.body)
                .tracking(-0.4)
                .foregroundStyle(color)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
        .modifier(ToastBackground(reduceTransparency: reduceTransparency))
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Logged \(emotionName)")
        .accessibilityAddTraits(.isStaticText)
    }
}

private struct ToastBackground: ViewModifier {
    let reduceTransparency: Bool

    func body(content: Content) -> some View {
        if reduceTransparency {
            content
                .background(Color(red: 38/255, green: 38/255, blue: 38/255), in: .capsule)
                .overlay(Capsule().stroke(.white.opacity(0.08)))
        } else {
            content.glassEffect(.regular, in: .capsule)
        }
    }
}

#Preview {
    ZStack {
        Color(red: 26/255, green: 26/255, blue: 26/255).ignoresSafeArea()
        ConfirmationToast(emotionName: "Anxiety", color: EmotionData.fear.color)
    }
}
