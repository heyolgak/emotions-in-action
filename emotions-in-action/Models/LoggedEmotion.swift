import Foundation
import SwiftData

@Model
final class LoggedEmotion {
    var date: Date
    var emotionID: String
    var stateID: String

    init(date: Date, emotionID: String, stateID: String) {
        self.date = date
        self.emotionID = emotionID
        self.stateID = stateID
    }
}
