import ActivityKit
import Foundation
import WebKit

/// Shows "drinking now" on the lock screen and Dynamic Island while a session is open.
/// The page sends the current totals and pace (kanlog-app.js), or { start: null } when finished.
@MainActor
enum DrinkingActivity {
    static let messageName = "kanlogSession"
    private static var last: Task<Void, Never>?

    static func update(_ body: Any) {
        guard #available(iOS 16.2, *), let message = body as? [String: Any] else { return }
        var state: DrinkingAttributes.ContentState?
        if let start = message["start"] as? Double, let count = message["count"] as? Int {
            state = .init(
                startedAt: Date(timeIntervalSince1970: start / 1000),
                count: count,
                grams: message["grams"] as? Double,
                nextGrams: message["nextGrams"] as? Double,
                lastAt: (message["lastAt"] as? Double).map { Date(timeIntervalSince1970: $0 / 1000) },
                elapsedMinutes: message["elapsedMinutes"] as? Int,
                typicalMinutes: message["typicalMinutes"] as? Int
            )
        }
        // One at a time, so a quick "start then finish" cannot run out of order.
        let previous = last
        last = Task {
            await previous?.value
            await apply(state)
        }
    }

    @available(iOS 16.2, *)
    private static func apply(_ state: DrinkingAttributes.ContentState?) async {
        var shown: Activity<DrinkingAttributes>?
        for activity in Activity<DrinkingAttributes>.activities {
            let alive = activity.activityState == .active || activity.activityState == .stale
            if state != nil, alive, shown == nil {
                shown = activity
            } else {
                await activity.end(nil, dismissalPolicy: .immediate)
            }
        }
        guard let state else { return }
        let content = ActivityContent(state: state, staleDate: nil)
        if let shown {
            await shown.update(content)
        } else {
            // Fails when the user turned Live Activities off; the app works without it.
            _ = try? Activity.request(attributes: DrinkingAttributes(), content: content)
        }
    }
}

final class DrinkingActivityHandler: NSObject, WKScriptMessageHandler {
    func userContentController(_ userContentController: WKUserContentController, didReceive message: WKScriptMessage) {
        guard message.frameInfo.isMainFrame else { return }
        DrinkingActivity.update(message.body)
    }
}
