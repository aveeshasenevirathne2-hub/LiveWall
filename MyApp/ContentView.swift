import SwiftUI
import AppKit
import UniformTypeIdentifiers

extension Color {
    static let softWhite = Color(white: 0.95)
    static let dimWhite = Color(white: 0.6)
}

struct ContentView: View {
    @ObservedObject private var manager = WallpaperManager.shared
    @ObservedObject private var updater = UpdateChecker.shared
    @Environment(\.openWindow) private var openWindow
    @State private var isDropTargeted = false

    var body: some View {
        ZStack {
            MotionBackground()

            GlassGroup(spacing: 18) {
                VStack(spacing: 16) {
                    header
                    previewCard
                    controls
                    settingsCard
                    footer
                    Spacer(minLength: 0)
                }
                .padding(24)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .glassCard(
                    in: RoundedRectangle(cornerRadius: 32, style: .continuous),
                    tint: .white.opacity(0.04)
                )
                .padding(10)
            }
        }
        .frame(width: 460, height: 880)
        .preferredColorScheme(.dark)
        .onDrop(of: [.fileURL], isTargeted: $isDropTargeted, perform: handleDrop)
        .onAppear { autoCheckForUpdates() }
    }

    // MARK: Header

    private var header: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 4) {
                Text("LiveWall")
                    .font(.system(size: 32, weight: .bold, design: .serif))
                    .foregroundStyle(
                        LinearGradient(colors: [.white, Color(white: 0.55)],
                                       startPoint: .topLeading, endPoint: .bottomTrailing)
                    )
                Text("Live video wallpapers")
                    .font(.subheadline)
                    .foregroundStyle(Color.dimWhite)
            }
            Spacer()
            statusBadge
        }
    }

    private var statusBadge: some View {
        HStack(spacing: 6) {
            Circle()
                .fill(manager.isPlaying ? Color.white : Color.gray)
                .frame(width: 8, height: 8)
            Text(manager.isPlaying ? "Playing" : "Paused")
                .font(.caption.weight(.medium))
                .foregroundStyle(.white.opacity(0.85))
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
        .glassCard(in: Capsule(), tint: .clear)
    }

    // MARK: Preview

    private var previewCard: some View {
        ZStack {
            if let image = manager.previewImage {
                Image(nsImage: image)
                    .resizable()
                    .scaledToFill()
            } else {
                VStack(spacing: 12) {
                    Image(systemName: "square.and.arrow.down.on.square")
                        .font(.system(size: 36, weight: .light))
                        .foregroundStyle(.white)
                    Text("Drop an MP4 here")
                        .font(.headline)
                        .foregroundStyle(.white)
                    Text("or click Choose Video")
                        .font(.caption)
                        .foregroundStyle(Color.dimWhite)
                }
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: 180)
        .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
        .glassCard(
            in: RoundedRectangle(cornerRadius: 26, style: .continuous),
            tint: .white.opacity(isDropTargeted ? 0.15 : 0.06)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .strokeBorder(
                    Color.white.opacity(isDropTargeted ? 0.9 : 0.25),
                    lineWidth: isDropTargeted ? 2 : 1
                )
        )
    }

    // MARK: Controls

    private var controls: some View {
        GlassGroup(spacing: 14) {
            HStack(spacing: 12) {
                Button {
                    manager.chooseVideo()
                } label: {
                    Label("Choose Video", systemImage: "folder")
                        .frame(maxWidth: .infinity)
                }
                .glassProminentButton()
                .controlSize(.large)
                .tint(.white)
                .foregroundStyle(.black)

                Button {
                    manager.togglePlayback()
                } label: {
                    Image(systemName: manager.isPlaying ? "pause.fill" : "play.fill")
                        .frame(width: 22)
                }
                .glassButton()
                .controlSize(.large)

                Button {
                    manager.isMuted.toggle()
                } label: {
                    Image(systemName: manager.isMuted ? "speaker.slash.fill" : "speaker.wave.2.fill")
                        .frame(width: 22)
                }
                .glassButton()
                .controlSize(.large)
            }
        }
    }

    // MARK: Settings

    private var settingsCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            Toggle(isOn: $manager.powerSaver) {
                Label("Power Saver (1080p)", systemImage: "leaf.fill")
                    .foregroundStyle(.white)
            }
            .toggleStyle(.switch)
            .tint(.white)

            Toggle(isOn: $manager.launchAtLogin) {
                Label("Launch at Login", systemImage: "power")
                    .foregroundStyle(.white)
            }
            .toggleStyle(.switch)
            .tint(.white)

            Toggle(isOn: $manager.hideFromDock) {
                Label("Hide from Dock (menu bar only)", systemImage: "dock.rectangle")
                    .foregroundStyle(.white)
            }
            .toggleStyle(.switch)
            .tint(.white)

            Toggle(isOn: $manager.restoreOnLaunch) {
                Label("Restore last video on launch", systemImage: "arrow.counterclockwise")
                    .foregroundStyle(.white)
            }
            .toggleStyle(.switch)
            .tint(.white)

            HStack(spacing: 10) {
                Image(systemName: "speaker.wave.1.fill")
                    .foregroundStyle(.white)
                Slider(value: $manager.volume, in: 0...1)
                    .tint(.white)
                Image(systemName: "speaker.wave.3.fill")
                    .foregroundStyle(.white)
            }

            Divider().overlay(Color.white.opacity(0.2))

            HStack(spacing: 8) {
                Image(systemName: "film")
                    .foregroundStyle(.white)
                Text(manager.videoURL?.lastPathComponent ?? "No video selected")
                    .lineLimit(1)
                    .truncationMode(.middle)
                    .foregroundStyle(.secondary)
                Spacer()
            }
            .font(.callout)

            HStack(spacing: 8) {
                Circle()
                    .fill(Color.white)
                    .frame(width: 6, height: 6)
                Text("Auto-loop guard: On")
                    .font(.caption)
                    .foregroundStyle(Color.dimWhite)
            }

            HStack(spacing: 8) {
                Image(systemName: "lock.fill")
                    .foregroundStyle(.white)
                Text(manager.lockScreenStatus)
                    .font(.caption)
                    .foregroundStyle(Color.dimWhite)
                    .lineLimit(2)
                Spacer()
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassCard(
            in: RoundedRectangle(cornerRadius: 26, style: .continuous),
            tint: .white.opacity(0.05)
        )
    }

    // MARK: Footer

    private var footer: some View {
        HStack(spacing: 10) {
            GlassGroup(spacing: 10) {
                HStack(spacing: 10) {
                    Button {
                        showAbout()
                    } label: {
                        Label("About", systemImage: "info.circle")
                    }
                    .glassButton()
                    .controlSize(.regular)

                    Button {
                        UpdateChecker.shared.check()
                        showAbout()
                    } label: {
                        Label("Check for Updates", systemImage: "arrow.triangle.2.circlepath")
                    }
                    .glassButton()
                    .controlSize(.regular)
                }
            }

            Spacer()

            updateStatus
        }
    }

    @ViewBuilder
    private var updateStatus: some View {
        switch updater.state {
        case .available(let version):
            Button("v\(version) available") {
                updater.openReleasePage()
            }
            .glassButton()
            .controlSize(.regular)
            .font(.caption.weight(.semibold))
        case .checking:
            Text("Checking…")
                .font(.caption)
                .foregroundStyle(Color.dimWhite)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .glassCard(in: Capsule(), tint: .clear)
        default:
            EmptyView()
        }
    }

    private func showAbout() {
        openWindow(id: "about")
        NSApp.activate(ignoringOtherApps: true)
    }

    private func autoCheckForUpdates() {
        let key = "LiveWall.lastUpdateCheck"
        let last = UserDefaults.standard.double(forKey: key)
        let now = Date().timeIntervalSince1970

        if now - last > 86_400 {
            UserDefaults.standard.set(now, forKey: key)
            updater.check()
        }
    }

    // MARK: Drag and drop

    private func handleDrop(_ providers: [NSItemProvider]) -> Bool {
        guard let provider = providers.first else { return false }

        _ = provider.loadObject(ofClass: URL.self) { url, _ in
            guard let url,
                  ["mp4", "mov", "m4v"].contains(url.pathExtension.lowercased()) else { return }
            Task { @MainActor in
                WallpaperManager.shared.setVideo(url, updateStill: true)
            }
        }
        return true
    }
}

// MARK: - Background

struct MotionBackground: View {
    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 20.0)) { timeline in
            let t = timeline.date.timeIntervalSinceReferenceDate

            Canvas { context, size in
                let glowA = CGPoint(
                    x: size.width * (0.5 + 0.35 * sin(t * 0.12)),
                    y: size.height * (0.3 + 0.12 * cos(t * 0.09))
                )
                let glowB = CGPoint(
                    x: size.width * (0.5 - 0.35 * cos(t * 0.1)),
                    y: size.height * (0.75 + 0.12 * sin(t * 0.11))
                )

                let full = Path(CGRect(origin: .zero, size: size))

                context.fill(full, with: .radialGradient(
                    Gradient(colors: [Color.white.opacity(0.16), .clear]),
                    center: glowA,
                    startRadius: 0,
                    endRadius: 340
                ))

                context.fill(full, with: .radialGradient(
                    Gradient(colors: [Color.white.opacity(0.10), .clear]),
                    center: glowB,
                    startRadius: 0,
                    endRadius: 300
                ))

                for i in 0..<50 {
                    let fi = Double(i)
                    let seedX = hash(fi * 1.7)
                    let seedY = hash(fi * 3.1)
                    let speed = 0.6 + hash(fi * 5.3) * 1.0
                    let radius = 0.8 + hash(fi * 7.9) * 1.8

                    let x = seedX * size.width + sin(t * 0.6 + fi) * 14
                    let progress = fract(seedY + t * speed * 0.05)
                    let y = size.height - progress * (size.height + 20)

                    let twinkle = 0.3 + 0.4 * (0.5 + 0.5 * sin(t * 1.4 + fi * 2.3))

                    let dot = CGRect(x: x - radius, y: y - radius,
                                     width: radius * 2, height: radius * 2)
                    context.fill(Path(ellipseIn: dot),
                                 with: .color(.white.opacity(twinkle)))
                }
            }
        }
        .background(Color.black)
        .ignoresSafeArea()
    }

    private func hash(_ n: Double) -> Double {
        let s = sin(n * 12.9898) * 43758.5453
        return s - floor(s)
    }

    private func fract(_ v: Double) -> Double {
        v - floor(v)
    }
}
