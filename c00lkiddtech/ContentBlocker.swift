import Foundation
import WebKit

enum ContentBlocker {
    static let hideAdsScript = """
    (function() {
        const selectors = [
            '#carbonads', 'ins.adsbygoogle', 'iframe[src*="doubleclick"]',
            'iframe[src*="googlesyndication"]', 'iframe[src*="carbonads"]',
            '[id^="google_ads"]', '[class*="ad-container"]', '[data-ad]'
        ];
        function stripAds() {
            selectors.forEach(function(sel) {
                try {
                    document.querySelectorAll(sel).forEach(function(el) { el.remove(); });
                } catch (e) {}
            });
        }
        stripAds();
        if (!window.__c00lkiddtechAdObserver) {
            window.__c00lkiddtechAdObserver = new MutationObserver(stripAds);
            window.__c00lkiddtechAdObserver.observe(document.documentElement, { childList: true, subtree: true });
        }
    })();
    """

    private static let blockedDomains = [
        "doubleclick.net", "googlesyndication.com", "googleadservices.com",
        "carbonads.com", "adnxs.com", "taboola.com", "outbrain.com"
    ]

    static func configure(_ configuration: WKWebViewConfiguration) {
        let script = WKUserScript(source: hideAdsScript, injectionTime: .atDocumentEnd, forMainFrameOnly: false)
        configuration.userContentController.addUserScript(script)
    }

    static func isAdURL(_ url: URL) -> Bool {
        let host = (url.host ?? "").lowercased()
        return blockedDomains.contains { host == $0 || host.hasSuffix(".\($0)") }
    }

    static func stripAds(in webView: WKWebView) {
        webView.evaluateJavaScript(hideAdsScript, completionHandler: nil)
    }
}
