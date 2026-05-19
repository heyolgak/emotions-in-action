import SwiftUI

/// Sheet content shown when a state is tapped. The enclosing sheet provides
/// the Liquid Glass surface and the drag-indicator dismiss affordance, so
/// this view is pure content: name, definition, and the action pair.
///
/// HIG note: a standard sheet places Cancel on the leading toolbar edge and
/// Done on the trailing edge. This view intentionally uses inline body
/// buttons instead because the sheet is a single content-sized detent acting
/// as a callout — the buttons are part of the content, not chrome — and the
/// Liquid Glass capsule treatment is the design language for the action pair.
struct EmotionDetailCallout: View {
    let state: EmotionState
    let emotion: Emotion
    let onCancel: () -> Void
    let onLog: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(state.name.uppercased())
                .font(.system(.title2, design: .serif).weight(.medium))
                .tracking(1.4)
                .foregroundStyle(emotion.color)
                .frame(maxWidth: .infinity, alignment: .leading)

            Text(state.description)
                .font(.subheadline)
                .tracking(-0.24)
                .lineSpacing(4)
                .foregroundStyle(emotion.color.opacity(0.92))
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)

            // Liquid Glass capsules. Tints are deliberately translucent
            // (the JSX design uses ${color}55 / ${color}33 — 33% / 20%)
            // so the glass material's translucency and refraction read,
            // instead of saturating into a solid filled pill.
            VStack(spacing: 10) {
                Button(action: onLog) {
                    Text("Log this emotion")
                        .font(.headline)
                        .foregroundStyle(emotion.color)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                }
                .buttonStyle(.plain)
                .glassEffect(
                    .regular.tint(emotion.color.opacity(0.40)).interactive(),
                    in: .capsule
                )
                .accessibilityLabel("Log \(state.name)")
                .accessibilityHint("Records this emotion in your calendar")

                Button(role: .cancel, action: onCancel) {
                    Text("Cancel")
                        .font(.headline)
                        .foregroundStyle(emotion.color)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                }
                .buttonStyle(.plain)
                .glassEffect(
                    .regular.tint(emotion.color.opacity(0.12)).interactive(),
                    in: .capsule
                )
            }
            .padding(.top, 6)
        }
        .padding(.horizontal, 20)
        .padding(.top, 24)
        .padding(.bottom, 20)
        .fixedSize(horizontal: false, vertical: true)
    }
}

private struct EmotionDetailCalloutPreviewHost: View {
    var body: some View {
        Color(red: 26/255, green: 26/255, blue: 26/255)
            .ignoresSafeArea()
            .sheet(isPresented: .constant(true)) {
                EmotionDetailCallout(
                    state: EmotionData.fear.states.first(where: { $0.id == "anxiety" })
                        ?? EmotionData.anger.states[0],
                    emotion: EmotionData.fear,
                    onCancel: {},
                    onLog: {}
                )
                .presentationDetents([.medium])
                .presentationDragIndicator(.hidden)
            }
    }
}

#Preview("Default (dark)") {
    EmotionDetailCalloutPreviewHost()
        .preferredColorScheme(.dark)
}

#Preview("Dynamic Type XL") {
    EmotionDetailCalloutPreviewHost()
        .preferredColorScheme(.dark)
        .dynamicTypeSize(.accessibility5)
}
