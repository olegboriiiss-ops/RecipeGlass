import SwiftUI
import WebKit
import UserNotifications

struct WebContainer: UIViewControllerRepresentable {
    func makeUIViewController(context: Context) -> WebVC { WebVC() }
    func updateUIViewController(_ vc: WebVC, context: Context) {}
}

final class WebVC: UIViewController, WKNavigationDelegate, WKUIDelegate {
    private var web: WKWebView!
    private var lastUnread = 0
    private var obs: NSKeyValueObservation?
    private let home = URL(string: "https://vk.ru")!

    override var preferredStatusBarStyle: UIStatusBarStyle { .default }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor(red: 0.098, green: 0.098, blue: 0.098, alpha: 1)
        let cfg = WKWebViewConfiguration()
        cfg.websiteDataStore = .default()
        cfg.allowsInlineMediaPlayback = true
        cfg.mediaTypesRequiringUserActionForPlayback = []
        cfg.allowsPictureInPictureMediaPlayback = true
        cfg.defaultWebpagePreferences.allowsContentJavaScript = true
        web = WKWebView(frame: .zero, configuration: cfg)
        web.navigationDelegate = self
        web.uiDelegate = self
        web.allowsBackForwardNavigationGestures = true
        web.scrollView.contentInsetAdjustmentBehavior = .never
        web.scrollView.bounces = true
        web.isOpaque = false
        web.backgroundColor = view.backgroundColor
        web.customUserAgent = "Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.0 Mobile/15E148 Safari/604.1"
        web.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(web)
        NSLayoutConstraint.activate([
            web.topAnchor.constraint(equalTo: view.topAnchor),
            web.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            web.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            web.trailingAnchor.constraint(equalTo: view.trailingAnchor)
        ])
        let rc = UIRefreshControl()
        rc.addTarget(self, action: #selector(reload(_:)), for: .valueChanged)
        web.scrollView.refreshControl = rc
        obs = web.observe(\.title, options: [.new]) { [weak self] w, _ in self?.titleChanged(w.title ?? "") }
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { _, _ in }
        web.load(URLRequest(url: home))
    }

    @objc private func reload(_ rc: UIRefreshControl) {
        web.reload()
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) { rc.endRefreshing() }
    }

    private func titleChanged(_ t: String) {
        var n = 0
        if t.hasPrefix("("), let end = t.firstIndex(of: ")") {
            n = Int(t[t.index(after: t.startIndex)..<end]) ?? 0
        }
        UNUserNotificationCenter.current().setBadgeCount(n)
        if n > lastUnread {
            let c = UNMutableNotificationContent()
            c.title = "VK"; c.body = "Новых уведомлений: \(n)"; c.sound = .default
            UNUserNotificationCenter.current().add(UNNotificationRequest(identifier: UUID().uuidString, content: c, trigger: nil))
        }
        lastUnread = n
    }

    func webView(_ webView: WKWebView, decidePolicyFor action: WKNavigationAction,
                 decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
        guard let url = action.request.url, let host = url.host else { decisionHandler(.allow); return }
        let inside = ["vk.ru", "vk.com", "vkuser.net", "vkuseraudio.net", "userapi.com", "id.vk.ru", "login.vk.ru", "mail.ru", "vkvideo.ru", "okcdn.ru"]
        if action.targetFrame?.isMainFrame == true, action.navigationType == .linkActivated,
           !inside.contains(where: { host == $0 || host.hasSuffix("." + $0) }) {
            UIApplication.shared.open(url); decisionHandler(.cancel); return
        }
        decisionHandler(.allow)
    }

    func webView(_ webView: WKWebView, createWebViewWith c: WKWebViewConfiguration,
                 for a: WKNavigationAction, windowFeatures: WKWindowFeatures) -> WKWebView? {
        if a.targetFrame == nil { webView.load(a.request) }
        return nil
    }

    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        web.scrollView.refreshControl?.endRefreshing()
    }
}
