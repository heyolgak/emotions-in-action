import SwiftUI

/// Tiny mark below a calendar day cell summarizing its logged emotions.
///
/// - 0 logs → reserves a 5pt-tall empty slot so cell heights stay stable.
/// - 1 log  → a single 5pt circle in the emotion color, with a soft glow.
/// - 2–5 logs → a colored bar split into one segment per log.
/// - 6+ logs → capped at 5 segments to keep the row width predictable.
struct LogIndicator: View {
    let logs: [LoggedEmotion]

    var body: some View {
        if logs.isEmpty {
            Color.clear.frame(height: 5)
        } else if logs.count == 1 {
            let c = color(for: logs[0])
            Circle()
                .fill(c)
                .frame(width: 5, height: 5)
                .shadow(color: c.opacity(0.6), radius: 3)
        } else {
            let segs = Array(logs.prefix(5))
            HStack(spacing: 0) {
                ForEach(segs.indices, id: \.self) { i in
                    Rectangle().fill(color(for: segs[i]))
                }
            }
            .frame(width: CGFloat(6 * segs.count + 4), height: 5)
            .clipShape(Capsule())
            .shadow(color: .white.opacity(0.08), radius: 3)
        }
    }

    private func color(for log: LoggedEmotion) -> Color {
        EmotionData.all.first(where: { $0.id == log.emotionID })?.color ?? .white
    }
}

#Preview("Indicators (dark)") {
    let make: (String) -> LoggedEmotion = { id in
        LoggedEmotion(date: .now, emotionID: id, stateID: "")
    }
    return ZStack {
        Color(red: 26/255, green: 26/255, blue: 26/255).ignoresSafeArea()
        VStack(spacing: 24) {
            LogIndicator(logs: [])
            LogIndicator(logs: [make("anger")])
            LogIndicator(logs: [make("sadness"), make("fear")])
            LogIndicator(logs: [
                make("anger"), make("sadness"), make("fear"),
                make("disgust"), make("enjoyment"),
            ])
            LogIndicator(logs: Array(repeating: make("enjoyment"), count: 8))
        }
    }
    .preferredColorScheme(.dark)
}

#Preview("Indicators (Dynamic Type XL)") {
    let make: (String) -> LoggedEmotion = { id in
        LoggedEmotion(date: .now, emotionID: id, stateID: "")
    }
    return ZStack {
        Color(red: 26/255, green: 26/255, blue: 26/255).ignoresSafeArea()
        LogIndicator(logs: [make("sadness"), make("fear")])
    }
    .preferredColorScheme(.dark)
    .dynamicTypeSize(.accessibility5)
}
