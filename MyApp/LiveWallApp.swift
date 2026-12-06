import SwiftUI
import AppKit

@main
struct LiveWallApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

    var body: some Scene {
        MenuBarExtra(AppInfo.name, systemImage: "play.rectangle.fill") {
            MenuBarMenu()
        }

        Window(AppInfo.name, id: "settings") {
            ContentView()
        }
        .windowResizability(.contentSize)

        Window("About \(AppInfo.name)", id: "about") {
            AboutView()
        }
        .windowResizability(.contentSize)
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        Task { @MainActor in
            WallpaperManager.applyDockPolicy(WallpaperManager.shared.hideFromDock)
            WallpaperManager.shared.restoreLastVideo()
            OnboardingController.shared.showIfFirstLaunch()
        }
    }
}

struct MenuBarMenu: View {
    @ObservedObject private var manager = WallpaperManager.shared
    @Environment(\.openWindow) private var openWindow

    var body: some View {
        Button("Open \(AppInfo.name)") {
            openWindow(id: "settings")
            NSApp.activate(ignoringOtherApps: true)
        }

        Button("Choose Video…") {
            manager.chooseVideo()
        }

        Button(manager.isPlaying ? "Pause" : "Play") {
            manager.togglePlayback()
        }

        Toggle("Mute", isOn: $manager.isMuted)
        Toggle("Power Saver (1080p)", isOn: $manager.powerSaver)
        Toggle("Launch at Login", isOn: $manager.launchAtLogin)
        Toggle("Hide from Dock", isOn: $manager.hideFromDock)
        Toggle("Restore Last Video on Launch", isOn: $manager.restoreOnLaunch)

        Divider()

        Button("How to Use…") {
            OnboardingController.shared.show()
        }

        Button("About \(AppInfo.name)") {
            openWindow(id: "about")
            NSApp.activate(ignoringOtherApps: true)
        }

        Button("Check for Updates…") {
            UpdateChecker.shared.check()
            openWindow(id: "about")
            NSApp.activate(ignoringOtherApps: true)
        }

        Divider()

        Button("Quit \(AppInfo.name)") {
            NSApp.terminate(nil)
        }
        .keyboardShortcut("q")
    }
}

enum AppInfo {
    static let name = "LiveWall"
    static let author = "Aveesha Senevirathne"

    static let version: String =
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.0.0"

    static let githubOwner = "aveeshasenevirathne2-hub"
    static let githubRepo = "LiveWall"

    static let xURL = URL(string: "https://x.com/AveeshaSen")!
    static let discordURL = URL(string: "https://discord.gg/zWd5yA4Axu")!
    static let telegramURL = URL(string: "https://t.me/loopsearch")!
    static let githubURL = URL(string: "https://github.com/aveeshasenevirathne2-hub")!
    static let issuesURL = URL(string: "https://github.com/aveeshasenevirathne2-hub/LiveWall/issues")!
    static let releasesURL = URL(string: "https://github.com/aveeshasenevirathne2-hub/LiveWall/releases")!
}
