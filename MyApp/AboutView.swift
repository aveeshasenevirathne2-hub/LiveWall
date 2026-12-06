import SwiftUI
import AppKit

struct AboutView: View {
    @ObservedObject private var updater = UpdateChecker.shared

    var body: some View {
        ZStack {
            MotionBackground()

            GlassEffectContainer(spacing: 16) {
                VStack(spacing: 18) {
                    header
                    updateCard
                    linksCard
                }
                .padding(24)
                .glassEffect(
                    .regular.tint(.white.opacity(0.05)),
                    in: RoundedRectangle(cornerRadius: 28, style: .continuous)
                )
                .padding(14)
            }
        }
        .frame(width: 460, height: 740)
        .preferredColorScheme(.dark)
    }

    private var header: some View {
        VStack(spacing: 8) {
            Text(AppInfo.name)
                .font(.system(size: 34, weight: .bold, design: .serif))
                .foregroundStyle(
                    LinearGradient(colors: [.white, Color(white: 0.55)],
                                   startPoint: .topLeading, endPoint: .bottomTrailing)
                )
            Text("Version \(AppInfo.version)")
                .font(.caption)
                .foregroundStyle(Color.dimWhite)
            Text("Made by \(AppInfo.author)")
                .font(.headline)
                .foregroundStyle(.white)
            Text("Live video wallpapers for macOS")
                .font(.subheadline)
                .foregroundStyle(Color.dimWhite)
        }
    }

    private var updateCard: some View {
        VStack(spacing: 12) {
            statusView

            Button {
                UpdateChecker.shared.check()
            } label: {
                Label("Check for Updates", systemImage: "arrow.triangle.2.circlepath")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.glass)
            .controlSize(.large)
        }
    }

    @ViewBuilder
    private var statusView: some View {
        switch updater.state {
        case .idle:
            caption("Check whether a newer version is available.")
        case .checking:
            ProgressView()
                .controlSize(.small)
        case .upToDate:
            caption("You're up to date.")
        case .available(let version):
            Button("Download v\(version)") {
                updater.openReleasePage()
            }
            .buttonStyle(.glassProminent)
            .tint(.white)
            .foregroundStyle(.black)
            .controlSize(.large)
        case .failed(let message):
            caption(message)
        }
    }

    private func caption(_ text: String) -> some View {
        Text(text)
            .font(.caption)
            .foregroundStyle(Color.dimWhite)
            .multilineTextAlignment(.center)
    }

    private var linksCard: some View {
        VStack(spacing: 10) {
            linkButton("X (Twitter)", icon: "at", url: AppInfo.xURL)
            linkButton("Discord community", icon: "bubble.left.and.bubble.right.fill", url: AppInfo.discordURL)
            linkButton("Telegram channel", icon: "paperplane.fill", url: AppInfo.telegramURL)
            linkButton("Feature requests and support", icon: "lifepreserver.fill", url: AppInfo.issuesURL)
            linkButton("My other apps on GitHub", icon: "square.stack.3d.up.fill", url: AppInfo.githubURL)
        }
    }

    private func linkButton(_ title: String, icon: String, url: URL) -> some View {
        Button {
            NSWorkspace.shared.open(url)
        } label: {
            Label(title, systemImage: icon)
                .frame(maxWidth: .infinity)
        }
        .buttonStyle(.glass)
        .controlSize(.large)
    }
}
