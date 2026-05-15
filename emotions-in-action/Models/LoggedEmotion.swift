import Foundation

struct LoggedEmotion: Identifiable, Hashable {
    let id = UUID()
    let date: Date
    let emotionID: String
    let stateID: String
}
