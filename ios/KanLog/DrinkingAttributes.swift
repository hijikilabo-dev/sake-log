import ActivityKit
import Foundation

/// What the lock screen shows while drinking. Compiled into both the app and the widget.
/// Product names are left out on purpose: others can see a locked screen.
struct DrinkingAttributes: ActivityAttributes {
    struct ContentState: Codable, Hashable {
        var startedAt: Date
        var count: Int
        // Optional so an activity created before the app update can still be decoded.
        var grams: Double?
        var nextGrams: Double?
        var lastAt: Date?
        var elapsedMinutes: Int?
        var typicalMinutes: Int?
    }
}
