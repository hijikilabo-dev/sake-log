import UIKit
import UserNotifications
import WebKit

/// Runs the bundled web app and supplies what a browser normally provides:
/// file saving (via the share sheet), alert/confirm dialogs, camera
/// permission, opening external links in Safari and the local notification
/// that asks whether drinking has ended.
final class WebViewController: UIViewController {
    private var webView: WKWebView!
    private lazy var appearance = AppearanceBridge { [weak self] color in
        self?.view.backgroundColor = color
        self?.webView?.backgroundColor = color
        self?.applyInterfaceStyle()
    }
    private var downloads: [WKDownload: URL] = [:]
    private var pageReady = false

    override func viewDidLoad() {
        super.viewDidLoad()
        let config = WKWebViewConfiguration()
        config.websiteDataStore = .default()
        config.allowsInlineMediaPlayback = true // camera preview uses <video playsinline>
        config.mediaTypesRequiringUserActionForPlayback = []
        if let root = Bundle.main.url(forResource: "beer-save", withExtension: nil) {
            config.setURLSchemeHandler(BundleSchemeHandler(root: root), forURLScheme: BundleSchemeHandler.scheme)
        }
        // In-app updates come from the App Store, so hide the web version's
        // update check and notice.
        let hideUpdates = WKUserScript(
            source: """
            const style = document.createElement('style');
            style.textContent = '.updateCard, #updateHomeNotice, #updateDot { display: none !important; }';
            document.documentElement.appendChild(style);
            """,
            injectionTime: .atDocumentEnd,
            forMainFrameOnly: true
        )
        config.userContentController.addUserScript(hideUpdates)
        config.userContentController.addScriptMessageHandler(appearance, contentWorld: .page, name: "kanlogAppearance")
        // Matches the page background so the status bar area blends in.
        view.backgroundColor = appearance.backgroundColor
        // The page reports when the "drinking ended?" reminder is due (kanlog-app.js).
        config.userContentController.add(FinishReminderHandler(), name: FinishReminder.messageName)
        config.userContentController.add(DrinkingActivityHandler(), name: DrinkingActivity.messageName)
        NotificationCenter.default.addObserver(self, selector: #selector(deliverAction), name: AppAction.requested, object: nil)

        webView = WKWebView(frame: .zero, configuration: config)
        webView.navigationDelegate = self
        webView.uiDelegate = self
        webView.isOpaque = false
        webView.backgroundColor = view.backgroundColor
        webView.scrollView.contentInsetAdjustmentBehavior = .never
        #if DEBUG
        if #available(iOS 16.4, *) { webView.isInspectable = true } // Safari > Develop
        #endif

        webView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(webView)
        NSLayoutConstraint.activate([
            webView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            webView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            webView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            webView.bottomAnchor.constraint(equalTo: view.bottomAnchor), // CSS handles the home indicator
        ])
        webView.load(URLRequest(url: BundleSchemeHandler.startURL))
    }

    override func viewIsAppearing(_ animated: Bool) {
        super.viewIsAppearing(animated)
        applyInterfaceStyle()
    }

    /// The forest theme is dark: the window needs to know, so the status bar,
    /// keyboard, pickers and alerts stay readable.
    private func applyInterfaceStyle() {
        view.window?.overrideUserInterfaceStyle = appearance.interfaceStyle
    }

    private func openExternally(_ url: URL) {
        UIApplication.shared.open(url)
    }

    private func share(_ file: URL) {
        let sheet = UIActivityViewController(activityItems: [file], applicationActivities: nil)
        sheet.popoverPresentationController?.sourceView = view
        sheet.popoverPresentationController?.sourceRect = CGRect(x: view.bounds.midX, y: view.bounds.midY, width: 0, height: 0)
        present(sheet, animated: true)
    }
}

extension WebViewController: WKNavigationDelegate {
    func webView(_ webView: WKWebView, decidePolicyFor action: WKNavigationAction, decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
        // <a download> (JSON/CSV backups) becomes a WKDownload.
        if action.shouldPerformDownload {
            decisionHandler(.download)
            return
        }
        guard let url = action.request.url else { return decisionHandler(.cancel) }
        switch url.scheme {
        case BundleSchemeHandler.scheme, "blob", "about", "data":
            decisionHandler(.allow)
        default:
            openExternally(url)
            decisionHandler(.cancel)
        }
    }

    func webView(_ webView: WKWebView, navigationAction: WKNavigationAction, didBecome download: WKDownload) {
        download.delegate = self
    }

    func webView(_ webView: WKWebView, navigationResponse: WKNavigationResponse, didBecome download: WKDownload) {
        download.delegate = self
    }

    func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
        pageReady = false
    }

    // The page's scripts have run: hand over an action that was waiting.
    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        pageReady = true
        deliverAction()
    }

    // The web content process can be killed in the background; reload it.
    func webViewWebContentProcessDidTerminate(_ webView: WKWebView) {
        pageReady = false
        webView.reload()
    }
}

extension WebViewController {
    /// Passes a notification button or home screen quick action to the page
    /// (window.kanlogAction in kanlog-app.js), once.
    @objc private func deliverAction() {
        guard pageReady, let action = AppAction.take() else { return }
        webView.evaluateJavaScript("window.kanlogAction?.('\(action.rawValue)') === true") { _, error in
            // The page was gone; keep the action for the next load.
            if error != nil { AppAction.restore(action) }
        }
    }
}

extension WebViewController: WKDownloadDelegate {
    func download(_ download: WKDownload, decideDestinationUsing response: URLResponse, suggestedFilename: String, completionHandler: @escaping (URL?) -> Void) {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let destination = folder.appendingPathComponent(suggestedFilename)
        downloads[download] = destination
        completionHandler(destination)
    }

    func downloadDidFinish(_ download: WKDownload) {
        guard let file = downloads.removeValue(forKey: download) else { return }
        share(file)
    }

    func download(_ download: WKDownload, didFailWithError error: Error, resumeData: Data?) {
        downloads.removeValue(forKey: download)
        let alert = UIAlertController(title: "保存できませんでした", message: error.localizedDescription, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}

extension WebViewController: WKUIDelegate {
    func webView(_ webView: WKWebView, runJavaScriptAlertPanelWithMessage message: String, initiatedByFrame frame: WKFrameInfo, completionHandler: @escaping () -> Void) {
        let alert = UIAlertController(title: nil, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default) { _ in completionHandler() })
        present(alert, animated: true)
    }

    func webView(_ webView: WKWebView, runJavaScriptConfirmPanelWithMessage message: String, initiatedByFrame frame: WKFrameInfo, completionHandler: @escaping (Bool) -> Void) {
        let alert = UIAlertController(title: nil, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "キャンセル", style: .cancel) { _ in completionHandler(false) })
        alert.addAction(UIAlertAction(title: "OK", style: .default) { _ in completionHandler(true) })
        present(alert, animated: true)
    }

    // target="_blank" links open in Safari.
    func webView(_ webView: WKWebView, createWebViewWith configuration: WKWebViewConfiguration, for action: WKNavigationAction, windowFeatures: WKWindowFeatures) -> WKWebView? {
        if let url = action.request.url { openExternally(url) }
        return nil
    }

    // The system camera prompt (NSCameraUsageDescription) is shown once;
    // don't ask a second time for the bundled page.
    func webView(_ webView: WKWebView, requestMediaCapturePermissionFor origin: WKSecurityOrigin, initiatedByFrame frame: WKFrameInfo, type: WKMediaCaptureType, decisionHandler: @escaping (WKPermissionDecision) -> Void) {
        decisionHandler(origin.protocol == BundleSchemeHandler.scheme ? .grant : .prompt)
    }
}


// Only the bundled main page may select a bundled app icon.
@MainActor
private final class AppearanceBridge: NSObject, WKScriptMessageHandlerWithReply {
    private let updateBackground: (UIColor) -> Void
    private let alternateIcon = "AppIconLinen"
    private let fallbackKey = "kanlogAppearance"

    init(updateBackground: @escaping (UIColor) -> Void) {
        self.updateBackground = updateBackground
    }

    private var selected: String {
        if !UIApplication.shared.supportsAlternateIcons {
            return UserDefaults.standard.string(forKey: fallbackKey) == "linen" ? "linen" : "forest"
        }
        return UIApplication.shared.alternateIconName == alternateIcon ? "linen" : "forest"
    }

    var backgroundColor: UIColor {
        if selected == "linen" {
            return UIColor(red: 0xF4 / 255, green: 0xF0 / 255, blue: 0xEC / 255, alpha: 1)
        }
        return UIColor(red: 0, green: 0x48 / 255, blue: 0x34 / 255, alpha: 1)
    }

    var interfaceStyle: UIUserInterfaceStyle { selected == "linen" ? .light : .dark }

    func userContentController(
        _ userContentController: WKUserContentController,
        didReceive message: WKScriptMessage,
        replyHandler: @escaping (Any?, String?) -> Void
    ) {
        let frame = message.frameInfo
        guard frame.isMainFrame,
              frame.securityOrigin.protocol == BundleSchemeHandler.scheme,
              frame.securityOrigin.host == "localhost",
              let requested = message.body as? String else {
            replyHandler(nil, "外観を変更できません。")
            return
        }
        if requested == "current" {
            replyHandler(selected, nil)
            return
        }
        guard requested == "forest" || requested == "linen" else {
            replyHandler(nil, "選べない外観です。")
            return
        }
        guard UIApplication.shared.supportsAlternateIcons else {
            UserDefaults.standard.set(requested, forKey: fallbackKey)
            updateBackground(backgroundColor)
            replyHandler(requested, nil)
            return
        }
        let icon = requested == "linen" ? alternateIcon : nil
        UIApplication.shared.setAlternateIconName(icon) { [weak self] error in
            Task { @MainActor in
                guard let self, error == nil else {
                    replyHandler(nil, "アイコンを変更できませんでした。")
                    return
                }
                self.updateBackground(self.backgroundColor)
                replyHandler(self.selected, nil)
            }
        }
    }
}

/// One local notification, an hour after the last can of an unfinished
/// session, asking whether drinking has ended. The page sends the due time
/// ({at: milliseconds since 1970}) whenever it changes, or {at: null} when
/// no session is open. Each message replaces the previous reminder, so a new
/// can moves it and ending the session removes it. A due time that has
/// already passed schedules nothing: the home screen asks instead.
enum FinishReminder {
    static let messageName = "kanlogReminder"
    static let identifier = "finish-reminder"
    static let categoryIdentifier = "finish-reminder"

    /// The buttons shown when the reminder is pressed and held. Both open the
    /// app, because the records live in the page.
    static var category: UNNotificationCategory {
        UNNotificationCategory(
            identifier: categoryIdentifier,
            actions: [
                UNNotificationAction(identifier: AppAction.add.rawValue, title: "もう1本", options: [.foreground]),
                UNNotificationAction(identifier: AppAction.finish.rawValue, title: "終わった（最後の1本の時刻で）", options: [.foreground]),
            ],
            intentIdentifiers: []
        )
    }

    static func update(_ body: Any) {
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: [identifier])
        center.removeDeliveredNotifications(withIdentifiers: [identifier])
        guard let message = body as? [String: Any], let at = (message["at"] as? NSNumber)?.doubleValue,
              at / 1000 - Date().timeIntervalSince1970 > 1 else { return }
        // Asked the first time a session has a reminder; later calls return the stored answer.
        center.requestAuthorization(options: [.alert, .sound]) { granted, _ in
            let interval = at / 1000 - Date().timeIntervalSince1970
            guard granted, interval > 1 else { return }
            let content = UNMutableNotificationContent()
            content.title = "飲酒は終わりましたか？"
            content.body = "最後の1本から1時間たちました。長押しすると、ここから記録できます。"
            content.sound = .default
            content.categoryIdentifier = categoryIdentifier
            let trigger = UNTimeIntervalNotificationTrigger(timeInterval: interval, repeats: false)
            center.add(UNNotificationRequest(identifier: identifier, content: content, trigger: trigger))
        }
    }
}

/// Receives the page's messages. It holds no reference to the view
/// controller, so the content controller keeping it alive makes no cycle.
final class FinishReminderHandler: NSObject, WKScriptMessageHandler {
    func userContentController(_ userContentController: WKUserContentController, didReceive message: WKScriptMessage) {
        guard message.frameInfo.isMainFrame else { return }
        FinishReminder.update(message.body)
    }
}
