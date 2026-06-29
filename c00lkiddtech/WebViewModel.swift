import Combine
import SwiftUI
import WebKit

enum LinkDestination {
    case inApp
    case external
}

@MainActor
final class WebViewModel: ObservableObject {
    @Published var progress: Double = 0
    @Published var isLoading = true
    @Published var canGoBack = false
    @Published var canGoForward = false
    @Published var pageTitle = "c00lkiddtech"
    @Published var currentURL: URL = AppTheme.homeURL
    @Published var errorMessage: String?
    @Published var hasFinishedFirstLoad = false

    weak var webView: WKWebView?

    func reload() {
        errorMessage = nil
        webView?.reload()
    }

    func goHome() {
        load(AppTheme.homeURL)
    }

    func load(_ url: URL) {
        errorMessage = nil
        webView?.load(URLRequest(url: url))
    }

    func dismissError() {
        errorMessage = nil
    }

    func destination(for url: URL) -> LinkDestination {
        guard let host = url.host?.lowercased() else { return .external }
        if host == "c00lkiddtech.live" || host.hasSuffix(".c00lkiddtech.live") {
            return .inApp
        }
        return .external
    }

    func syncNavigationState() {
        guard let webView else { return }
        canGoBack = webView.canGoBack
        canGoForward = webView.canGoForward
        if let url = webView.url {
            currentURL = url
        }
        pageTitle = webView.title?.isEmpty == false ? webView.title! : "c00lkiddtech"
    }
}
