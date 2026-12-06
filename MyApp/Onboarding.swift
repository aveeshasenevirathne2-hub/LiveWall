import SwiftUI
import AppKit

@MainActor
final class OnboardingController {
    static let shared = OnboardingController()

    private var window: NSWindow?
    private let seenKey = "LiveWall.onboardingSeen"

    func showIfFirstLaunch() {
        guard !UserDefaults.standard.bool(forKey: seenKey) else { return }
        UserDefaults.standard.set(true, forKey: seenKey)
        show()
    }

    func show() {
        if window == nil {
            let host = NSHostingController(rootView: OnboardingView(onFinish: { [weak self] in
                self?.window?.close()
            }))
            let win = NSWindow(contentViewController: host)
            win.styleMask = [.titled, .closable, .fullSizeContentView]
            win.titlebarAppearsTransparent = true
            win.titleVisibility = .hidden
            win.isMovableByWindowBackground = true
            win.isReleasedWhenClosed = false
            win.setContentSize(NSSize(width: 460, height: 580))
            win.center()
            window = win
        }
        NSApp.activate(ignoringOtherApps: true)
        window?.makeKeyAndOrderFront(nil)
    }
}

struct OnboardingView: View {
    let onFinish: () -> Void

    @State private var step = 0
    @State private var animate = false

    private struct Step {
        let icon: String
        let title: String
        let text: String
    }

    private let steps: [Step] = [
        Step(icon: "play.rectangle.fill",
             title: "Find LiveWall in your menu bar",
             text: "Look at the top-right of your screen for the ▶ icon. Click it any time to open settings, pause, mute, or check for updates."),
        Step(icon: "folder.fill",
             title: "Choose a video",
             text: "Click Choose Video, or drop an MP4 or MOV onto the preview. It plays behind your desktop icons."),
        Step(icon: "leaf.fill",
             title: "Save power",
             text: "Turn on Power Saver (1080p) if your Mac runs warm. The wallpaper pauses when the desktop is covered."),
        Step(icon: "lock.fill",
             title: "About the lock screen",
             text: "macOS can't play video on the lock screen. LiveWall sets a still frame from your video as the desktop picture, and the lock screen shows that.")
    ]

    var body: some View {
        ZStack {
            MotionBackground()

            GlassEffectContainer(spacing: 16) {
                VStack(spacing: 18) {
                    menuBarHint
                    stepCard
                    dots
                    navButtons
                }
                .padding(24)
                .glassEffect(
                    .regular.tint(.white.opacity(0.05)),
                    in: RoundedRectangle(cornerRadius: 28, style: .continuous)
                )
                .padding(14)
            }
        }
        .frame(width: 460, height: 580)
        .preferredColorScheme(.dark)
        .onAppear {
            withAnimation(.easeInOut(duration: 1.2).repeatForever(autoreverses: true)) {
                animate = true
            }
        }
    }

    // Mock menu bar with a pulsing ring around the LiveWall icon and a bouncing arrow
    private var menuBarHint: some View {
        VStack(spacing: 6) {
            HStack(spacing: 14) {
                Spacer()
                Image(systemName: "wifi")
                    .foregroundStyle(.white.opacity(0.35))
                Image(systemName: "battery.75percent")
                    .foregroundStyle(.white.opacity(0.35))
                ZStack {
                    Circle()
                        .stroke(Color.white.opacity(animate ? 0 : 0.9), lineWidth: 1.5)
                        .frame(width: 26, height: 26)
                        .scaleEffect(animate ? 1.6 : 0.8)
                    Image(systemName: "play.rectangle.fill")
                        .foregroundStyle(.white)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .glassEffect(.regular, in: Capsule())

            Image(systemName: "arrow.up")
                .font(.system(size: 14, weight: .bold))
                .foregroundStyle(.white)
                .offset(y: animate ? -3 : 3)
                .padding(.trailing, 26)
                .frame(maxWidth: .infinity, alignment: .trailing)
        }
    }

    private var stepCard: some View {
        let current = steps[step]
        return VStack(spacing: 12) {
            Image(systemName: current.icon)
                .font(.system(size: 34, weight: .light))
                .foregroundStyle(.white)
                .frame(height: 44)
            Text(current.title)
                .font(.title3.weight(.semibold))
                .foregroundStyle(.white)
                .multilineTextAlignment(.center)
            Text(current.text)
                .font(.callout)
                .foregroundStyle(Color.dimWhite)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, minHeight: 180)
        .id(step)
        .transition(.opacity.combined(with: .move(edge: .trailing)))
    }

    private var dots: some View {
        HStack(spacing: 8) {
            ForEach(steps.indices, id: \.self) { i in
                Capsule()
                    .fill(i == step ? Color.white : Color.white.opacity(0.25))
                    .frame(width: i == step ? 22 : 8, height: 8)
            }
        }
        .animation(.spring(response: 0.4, dampingFraction: 0.8), value: step)
    }

    private var navButtons: some View {
        HStack {
            Button("Back") {
                withAnimation(.spring(response: 0.45, dampingFraction: 0.85)) {
                    step -= 1
                }
            }
            .buttonStyle(.glass)
            .disabled(step == 0)

            Spacer()

            let isLast = step == steps.count - 1
            Button(isLast ? "Get Started" : "Next") {
                if isLast {
                    onFinish()
                } else {
                    withAnimation(.spring(response: 0.45, dampingFraction: 0.85)) {
                        step += 1
                    }
                }
            }
            .buttonStyle(.glassProminent)
            .tint(.white)
            .foregroundStyle(.black)
        }
        .controlSize(.large)
    }
}
