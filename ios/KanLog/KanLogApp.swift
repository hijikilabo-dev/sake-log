import SwiftUI
import UserNotifications

@main
struct KanLogApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

    var body: some Scene {
        WindowGroup {
            WebAppView()
                .ignoresSafeArea()
                // The buttons on the lock screen display (kanlog://add, kanlog://finish).
                .onOpenURL { url in
                    if url.scheme == "kanlog", let action = url.host.flatMap(AppAction.init) { AppAction.request(action) }
                }
        }
    }
}

/// Hosts the bundled web app (beer-save) in a WKWebView.
struct WebAppView: UIViewControllerRepresentable {
    func makeUIViewController(context: Context) -> WebViewController { WebViewController() }
    func updateUIViewController(_ controller: WebViewController, context: Context) {}
}

/// Something asked for from outside the page: a notification or lock screen button. It waits here until the page can take it.
@MainActor
enum AppAction: String {
    case add, finish

    static let requested = Notification.Name("KanLogActionRequested")
    private static var pending: AppAction?

    static func request(_ action: AppAction) {
        pending = action
        NotificationCenter.default.post(name: requested, object: nil)
    }

    static func take() -> AppAction? {
        defer { pending = nil }
        return pending
    }

    static func restore(_ action: AppAction) { pending = pending ?? action }
}

/// The notification delegate is set here so that a button pressed while the
/// app was not running still arrives.
final class AppDelegate: NSObject, UIApplicationDelegate, UNUserNotificationCenterDelegate {
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil) -> Bool {
        let center = UNUserNotificationCenter.current()
        center.delegate = self
        center.setNotificationCategories([FinishReminder.category])
        return true
    }

    // Show the reminder as a banner even while the app is open.
    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification, withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        completionHandler([.banner, .sound])
    }

    func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse, withCompletionHandler completionHandler: @escaping () -> Void) {
        let identifier = response.actionIdentifier
        Task { @MainActor in
            if let action = AppAction(rawValue: identifier) { AppAction.request(action) }
            completionHandler()
        }
    }
}
