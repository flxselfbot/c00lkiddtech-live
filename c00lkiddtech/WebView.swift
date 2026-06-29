import SwiftUI
import UIKit
import WebKit

struct WebView: View {
    @ObservedObject var model: WebViewModel

    var body: some View {
        WebViewRepresentable(model: model)
    }
}

private struct WebViewRepresentable: UIViewRepresentable {
    @ObservedObject var model: WebViewModel

    func makeCoordinator() -> WebViewCoordinator {
        WebViewCoordinator(model: model)
    }

    func makeUIView(context: Context) -> WKWebView {
        let configuration = WKWebViewConfiguration()
        configuration.allowsInlineMediaPlayback = true
        configuration.mediaTypesRequiringUserActionForPlayback = []
        ContentBlocker.configure(configuration)

        let webView = WKWebView(frame: .zero, configuration: configuration)
        webView.navigationDelegate = context.coordinator
        webView.uiDelegate = context.coordinator
        webView.allowsBackForwardNavigationGestures = true
        webView.isOpaque = false
        webView.backgroundColor = .clear
        webView.scrollView.backgroundColor = .clear
        webView.scrollView.contentInsetAdjustmentBehavior = .never

        let refresh = UIRefreshControl()
        refresh.tintColor = UIColor(red: 0.22, green: 0.88, blue: 0.48, alpha: 1)
        refresh.addTarget(context.coordinator, action: #selector(WebViewCoordinator.handleRefresh(_:)), for: .valueChanged)
        webView.scrollView.refreshControl = refresh
        context.coordinator.refreshControl = refresh

        context.coordinator.model.webView = webView
        context.coordinator.observe(webView)
        webView.load(URLRequest(url: AppTheme.homeURL))
        return webView
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {}
}

final class WebViewCoordinator: NSObject, WKNavigationDelegate, WKUIDelegate {
    let model: WebViewModel
    weak var refreshControl: UIRefreshControl?
    private var progressObservation: NSKeyValueObservation?
    private var titleObservation: NSKeyValueObservation?
    private var canGoBackObservation: NSKeyValueObservation?
    private var canGoForwardObservation: NSKeyValueObservation?

    init(model: WebViewModel) {
        self.model = model
    }

    func observe(_ webView: WKWebView) {
        progressObservation = webView.observe(\.estimatedProgress, options: [.new]) { [weak self] webView, _ in
            Task { @MainActor in
                self?.model.progress = webView.estimatedProgress
                self?.model.isLoading = webView.estimatedProgress < 1
            }
        }
        titleObservation = webView.observe(\.title, options: [.new]) { [weak self] _, _ in
            Task { @MainActor in self?.model.syncNavigationState() }
        }
        canGoBackObservation = webView.observe(\.canGoBack, options: [.new]) { [weak self] _, _ in
            Task { @MainActor in self?.model.syncNavigationState() }
        }
        canGoForwardObservation = webView.observe(\.canGoForward, options: [.new]) { [weak self] _, _ in
            Task { @MainActor in self?.model.syncNavigationState() }
        }
    }

    @objc func handleRefresh(_ sender: UIRefreshControl) {
        model.reload()
    }

    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        model.isLoading = false
        model.progress = 1
        model.hasFinishedFirstLoad = true
        model.syncNavigationState()
        refreshControl?.endRefreshing()
        ContentBlocker.stripAds(in: webView)
    }

    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        handleFailure(error)
    }

    func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
        handleFailure(error)
    }

    func webView(
        _ webView: WKWebView,
        decidePolicyFor navigationAction: WKNavigationAction,
        decisionHandler: @escaping (WKNavigationActionPolicy) -> Void
    ) {
        guard let url = navigationAction.request.url else {
            decisionHandler(.allow)
            return
        }
        if ContentBlocker.isAdURL(url) {
            decisionHandler(.cancel)
            return
        }
        let scheme = url.scheme?.lowercased() ?? ""
        if scheme == "mailto" || scheme == "tel" {
            DispatchQueue.main.async { PlatformServices.open(url) }
            decisionHandler(.cancel)
            return
        }
        if model.destination(for: url) == .external {
            DispatchQueue.main.async { PlatformServices.open(url) }
            decisionHandler(.cancel)
            return
        }
        decisionHandler(.allow)
    }

    func webView(
        _ webView: WKWebView,
        createWebViewWith configuration: WKWebViewConfiguration,
        for navigationAction: WKNavigationAction,
        windowFeatures: WKWindowFeatures
    ) -> WKWebView? {
        if navigationAction.targetFrame == nil, let url = navigationAction.request.url {
            if model.destination(for: url) == .inApp {
                webView.load(URLRequest(url: url))
            } else {
                PlatformServices.open(url)
            }
        }
        return nil
    }

    private func handleFailure(_ error: Error) {
        let nsError = error as NSError
        if nsError.domain == NSURLErrorDomain, nsError.code == NSURLErrorCancelled { return }
        model.isLoading = false
        model.errorMessage = error.localizedDescription
        refreshControl?.endRefreshing()
    }
}
