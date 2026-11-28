import SwiftUI
import WebKit

struct VKScreen: View {
    @StateObject private var model = VKModel()

    var body: some View {
        VStack(spacing: 0) {
            if model.loading {
                ProgressView(value: model.progress)
                    .progressViewStyle(.linear)
                    .tint(Color(red: 0.0, green: 0.45, blue: 0.95))
            }
            VKWeb(model: model)
            HStack(spacing: 42) {
                Button { model.web?.goBack() } label: { Image(systemName: "chevron.left") }
                    .disabled(!(model.web?.canGoBack ?? false))
                Button { model.web?.goForward() } label: { Image(systemName: "chevron.right") }
                    .disabled(!(model.web?.canGoForward ?? false))
                Button { model.web?.reload() } label: { Image(systemName: "arrow.clockwise") }
                Button { model.openHome() } label: { Image(systemName: "house") }
            }
            .font(.system(size: 18, weight: .semibold))
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity)
            .background(.bar)
        }
        .overlay {
            if let error = model.error {
                VStack(spacing: 12) {
                    Image(systemName: "wifi.slash").font(.largeTitle)
                    Text("Не удалось открыть VK").font(.headline)
                    Text(error).font(.footnote).foregroundStyle(.secondary)
                    Button("Повторить") { model.web?.reload() }
                        .buttonStyle(.borderedProminent)
                }
                .padding(24)
                .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 20))
                .padding(24)
            }
        }
    }
}

final class VKModel: ObservableObject {
    @Published var loading = true
    @Published var progress = 0.0
    @Published var error: String?
    weak var web: WKWebView?
    private var observation: NSKeyValueObservation?

    func attach(_ view: WKWebView) {
        web = view
        observation = view.observe(\.estimatedProgress, options: [.new]) { [weak self] observed, _ in
            DispatchQueue.main.async {
                self?.progress = observed.estimatedProgress
                self?.loading = observed.isLoading
            }
        }
        openHome()
    }

    func openHome() {
        web?.load(URLRequest(url: URL(string: "https://vk.ru")!,
                             cachePolicy: .useProtocolCachePolicy,
                             timeoutInterval: 30))
    }
}

struct VKWeb: UIViewRepresentable {
    @ObservedObject var model: VKModel

    func makeCoordinator() -> Coordinator { Coordinator(model) }

    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.websiteDataStore = .default()
        config.allowsInlineMediaPlayback = true

        let view = WKWebView(frame: .zero, configuration: config)
        view.allowsBackForwardNavigationGestures = true
        let refresh = UIRefreshControl()
        refresh.addTarget(context.coordinator, action: #selector(Coordinator.refresh),
                          for: .valueChanged)
        view.scrollView.refreshControl = refresh
        view.navigationDelegate = context.coordinator
        view.uiDelegate = context.coordinator
        model.attach(view)
        return view
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {}

    final class Coordinator: NSObject, WKNavigationDelegate, WKUIDelegate {
        private let model: VKModel
        init(_ model: VKModel) { self.model = model }

        @objc func refresh() {
            model.web?.reload()
            model.web?.scrollView.refreshControl?.endRefreshing()
        }

        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            model.error = nil
        }

        func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
            model.error = error.localizedDescription
        }

        func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
            model.error = error.localizedDescription
        }

        func webView(_ webView: WKWebView, decidePolicyFor action: WKNavigationAction,
                     decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
            guard let url = action.request.url, let scheme = url.scheme?.lowercased() else {
                decisionHandler(.cancel); return
            }
            if scheme == "https" || scheme == "http" {
                let host = (url.host ?? "").lowercased()
                if host == "vk.ru" || host.hasSuffix(".vk.ru") {
                    decisionHandler(.allow)
                } else if action.navigationType == .linkActivated {
                    UIApplication.shared.open(url)
                    decisionHandler(.cancel)
                } else {
                    decisionHandler(.allow)
                }
            } else if ["tel", "mailto", "sms"].contains(scheme) {
                UIApplication.shared.open(url)
                decisionHandler(.cancel)
            } else {
                decisionHandler(.cancel)
            }
        }

        func webView(_ webView: WKWebView, createWebViewWith configuration: WKWebViewConfiguration,
                     for action: WKNavigationAction, windowFeatures: WKWindowFeatures) -> WKWebView? {
            if action.targetFrame == nil { webView.load(action.request) }
            return nil
        }
    }
}
