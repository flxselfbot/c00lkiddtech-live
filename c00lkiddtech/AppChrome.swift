import SwiftUI

struct AppHeader: View {
    @ObservedObject var model: WebViewModel

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 10) {
                VStack(alignment: .leading, spacing: 1) {
                    Text("c00lkiddtech")
                        .font(.system(size: 17, weight: .bold, design: .rounded))
                        .foregroundStyle(AppTheme.textPrimary)
                    Text(model.pageTitle)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(AppTheme.textSecondary)
                        .lineLimit(1)
                }

                Spacer(minLength: 8)

                Button(action: model.reload) {
                    Image(systemName: "arrow.clockwise")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(AppTheme.accent)
                        .frame(width: 36, height: 36)
                        .background(AppTheme.accentSoft, in: Circle())
                }
                .accessibilityLabel("Reload")
            }
            .padding(.horizontal, 16)
            .padding(.top, 6)
            .padding(.bottom, 10)

            ProgressBar(progress: model.isLoading ? max(model.progress, 0.08) : 0)
                .frame(height: model.isLoading ? 3 : 0)
                .opacity(model.isLoading ? 1 : 0)
                .animation(.easeInOut(duration: 0.2), value: model.isLoading)
        }
        .background(AppTheme.toolbarBackground)
    }
}

struct ProgressBar: View {
    let progress: Double

    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .leading) {
                Rectangle().fill(AppTheme.accentSoft)
                Rectangle()
                    .fill(AppTheme.progressGradient)
                    .frame(width: geometry.size.width * min(max(progress, 0), 1))
            }
        }
        .clipShape(Capsule())
        .padding(.horizontal, 16)
        .padding(.bottom, 8)
    }
}

struct ErrorOverlay: View {
    let message: String
    let onRetry: () -> Void
    let onDismiss: () -> Void

    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "wifi.exclamationmark")
                .font(.system(size: 36))
                .foregroundStyle(AppTheme.accent)

            Text("Couldn't load page")
                .font(.system(size: 18, weight: .bold, design: .rounded))
                .foregroundStyle(AppTheme.textPrimary)

            Text(message)
                .font(.system(size: 14))
                .foregroundStyle(AppTheme.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)

            HStack(spacing: 12) {
                Button("Dismiss", action: onDismiss)
                    .buttonStyle(SecondaryChromeButtonStyle())
                Button("Try Again", action: onRetry)
                    .buttonStyle(PrimaryChromeButtonStyle())
            }
        }
        .padding(24)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .padding(32)
    }
}

struct PrimaryChromeButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 15, weight: .semibold))
            .foregroundStyle(.white)
            .padding(.horizontal, 18)
            .padding(.vertical, 10)
            .background(AppTheme.accent.opacity(configuration.isPressed ? 0.8 : 1), in: Capsule())
    }
}

struct SecondaryChromeButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 15, weight: .semibold))
            .foregroundStyle(AppTheme.accent)
            .padding(.horizontal, 18)
            .padding(.vertical, 10)
            .background(AppTheme.accentSoft.opacity(configuration.isPressed ? 0.6 : 1), in: Capsule())
    }
}
