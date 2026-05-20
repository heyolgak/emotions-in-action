#if DEBUG
import Foundation
import SwiftData

/// DEBUG-only seed for the calendar so a fresh install isn't empty.
/// Inserts ~90 sample logs across the past 60 days (weighted ~1.5 per day)
/// if the store has no `LoggedEmotion`s yet. Re-runs are no-ops because the
/// guard checks the existing count.
enum DebugSeed {
    static func seedLogsIfEmpty(context: ModelContext) {
        let descriptor = FetchDescriptor<LoggedEmotion>()
        guard let count = try? context.fetchCount(descriptor), count == 0 else { return }

        for log in sampleLogs(today: .now) {
            context.insert(log)
        }
    }

    private static func sampleLogs(today: Date) -> [LoggedEmotion] {
        let cal = Calendar.current
        let emotions = EmotionData.all
        var rng = SystemRandomNumberGenerator()
        var logs: [LoggedEmotion] = []

        for daysAgo in 0..<60 {
            guard let day = cal.date(byAdding: .day, value: -daysAgo, to: today) else { continue }

            // Distribution: ~20% of days empty, ~30% with one log, ~30% two,
            // ~20% three. Avoids "every day has logs" and keeps the calendar
            // visually varied.
            let logCount: Int
            switch Int.random(in: 0..<10, using: &rng) {
            case 0, 1:       logCount = 0
            case 2, 3, 4:    logCount = 1
            case 5, 6, 7:    logCount = 2
            default:         logCount = 3
            }

            for _ in 0..<logCount {
                guard let emotion = emotions.randomElement(using: &rng),
                      let state = emotion.states.randomElement(using: &rng) else { continue }
                let hour = Int.random(in: 7...22, using: &rng)
                let minute = Int.random(in: 0..<60, using: &rng)
                guard let logDate = cal.date(
                    bySettingHour: hour, minute: minute, second: 0, of: day
                ) else { continue }
                logs.append(LoggedEmotion(
                    date: logDate, emotionID: emotion.id, stateID: state.id
                ))
            }
        }
        return logs
    }
}
#endif
