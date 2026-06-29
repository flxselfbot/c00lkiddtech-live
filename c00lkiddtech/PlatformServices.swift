import UIKit

enum PlatformServices {
    static func open(_ url: URL) {
        UIApplication.shared.open(url)
    }
}
