import SwiftUI

struct ContentView: View {
    @StateObject private var model = WebViewModel()
    @State private var showSplash = true

    var body: some View {
        ZStack {
            AppTheme.background.ignoresSafeArea()

            VStack(spacing: 0) {
                AppHeader(model: model)
                WebView(model: model)
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .padding(.horizontal, 8)
                    .padding(.bottom, 8)
            }

            if let message = model.errorMessage {
                ErrorOverlay(message: message, onRetry: model.reload, onDismiss: model.dismissError)
                    .transition(.opacity.combined(with: .scale(scale: 0.96)))
            }

            if showSplash {
                SplashView()
                    .transition(.opacity)
                    .zIndex(1)
            }
        }
        .animation(.easeInOut(duration: 0.25), value: model.errorMessage != nil)
        .onChange(of: model.hasFinishedFirstLoad) { _, finished in
            guard finished, showSplash else { return }
            withAnimation(.easeOut(duration: 0.45)) {
                showSplash = false
            }
        }
    }
}
