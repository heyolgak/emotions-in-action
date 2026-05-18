import SwiftUI

/// Web-style tooltip: rectangular white card with a thin outside stroke and a
/// soft shadow. Sized to its text content so descriptions never clip.
struct EmotionDetailCallout: View {
    let state: EmotionState
    let emotion: Emotion
    let onClose: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .top, spacing: 8) {
                // Match the chart's state labels: 18pt Raleway regular uppercased
                // in the emotion's color.
                Text(state.name.uppercased())
                    .font(.system(size: 17, weight: .bold))
                    .tracking(1.4)
                    .foregroundStyle(emotion.color)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)

                Button(action: onClose) {
                    Image(systemName: "xmark")
                        .font(.system(size: 14, weight: .regular))
                        .foregroundStyle(emotion.color)
                        .frame(width: 24, height: 24)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }

            // Body text matches the header's "Tap a state to learn more"
            // size (16pt). Color matches the name per design.
            Text(state.description)
                .font(.system(size: 15, weight: .regular))
                .foregroundStyle(emotion.color)
                .lineSpacing(5)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .frame(maxWidth: 280, alignment: .leading)
        .fixedSize(horizontal: false, vertical: true)
        .background(Color.white)
        .overlay(
            Rectangle()
                .stroke(emotion.color, lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(0.15), radius: 4, x: 0, y: 2)
    }
}

private struct EmotionDetailCalloutPreviewWrapper: View {
    var body: some View {
        ZStack {
            Color.gray.opacity(0.1).ignoresSafeArea()
            EmotionDetailCallout(
                state: EmotionData.fear.states.first(where: { $0.id == "anxiety" })
                    ?? EmotionData.anger.states[0],
                emotion: EmotionData.fear,
                onClose: {}
            )
        }
    }
}

#Preview("Default (dark)") {
    EmotionDetailCalloutPreviewWrapper()
        .preferredColorScheme(.dark)
}

#Preview("Dynamic Type XL") {
    EmotionDetailCalloutPreviewWrapper()
        .preferredColorScheme(.dark)
        .dynamicTypeSize(.accessibility5)
}
