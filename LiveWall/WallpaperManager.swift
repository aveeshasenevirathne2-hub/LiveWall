import SwiftUI
import Combine
import AppKit
import AVFoundation
import ServiceManagement

@MainActor
final class WallpaperManager: ObservableObject {
    static let shared = WallpaperManager()

    private static let powerKey = "LiveWall.powerSaver"
    private static let pathKey = "LiveWall.lastVideoPath"
    private static let stillKey = "LiveWall.lastStillPath"
    private static let dockKey = "LiveWall.hideFromDock"
    private static let restoreKey = "LiveWall.restoreOnLaunch"
    private static let volumeKey = "LiveWall.volume"

    @Published private(set) var videoURL: URL?
    @Published private(set) var isPlaying = true
    @Published private(set) var player: AVQueuePlayer?
    @Published private(set) var previewImage: NSImage?
    @Published private(set) var lockScreenStatus = "Not set yet"

    @Published var isMuted: Bool = true {
        didSet { player?.isMuted = isMuted }
    }

    @Published var volume: Float {
        didSet {
            UserDefaults.standard.set(volume, forKey: Self.volumeKey)
            player?.volume = volume
        }
    }

    @Published var launchAtLogin: Bool {
        didSet { applyLaunchAtLogin() }
    }

    @Published var powerSaver: Bool {
        didSet {
            UserDefaults.standard.set(powerSaver, forKey: Self.powerKey)
            if let url = videoURL { setVideo(url, updateStill: false) }
        }
    }

    @Published var hideFromDock: Bool {
        didSet {
            UserDefaults.standard.set(hideFromDock, forKey: Self.dockKey)
            Self.applyDockPolicy(hideFromDock)
        }
    }

    @Published var restoreOnLaunch: Bool {
        didSet { UserDefaults.standard.set(restoreOnLaunch, forKey: Self.restoreKey) }
    }

    private var looper: AVPlayerLooper?
    private var windows: [WallpaperWindow] = []
    private var systemPaused = false
    private var watchdog: Timer?

    private init() {
        let d = UserDefaults.standard
        launchAtLogin = SMAppService.mainApp.status == .enabled
        powerSaver = d.object(forKey: Self.powerKey) as? Bool ?? true
        hideFromDock = d.bool(forKey: Self.dockKey)
        restoreOnLaunch = d.object(forKey: Self.restoreKey) as? Bool ?? true
        volume = d.object(forKey: Self.volumeKey) as? Float ?? 0.5
        observeSystem()
        startWatchdog()
    }

    /// Hides the Dock icon (menu bar only) or shows it again.
    static func applyDockPolicy(_ hide: Bool) {
        NSApp.setActivationPolicy(hide ? .accessory : .regular)
    }

    // MARK: - Video

    func chooseVideo() {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [.mpeg4Movie, .quickTimeMovie]
        panel.allowsMultipleSelection = false
        panel.canChooseDirectories = false
        panel.message = "Choose a video for your wallpaper"

        if panel.runModal() == .OK, let url = panel.url {
            setVideo(url, updateStill: true)
        }
    }

    /// - Parameter updateStill: true only when the user picks a new video.
    func setVideo(_ url: URL, updateStill: Bool = true) {
        player?.pause()
        looper = nil

        let item = AVPlayerItem(url: url)
        item.preferredForwardBufferDuration = 2
        if powerSaver {
            item.preferredMaximumResolution = CGSize(width: 1920, height: 1080)
        }

        let queue = AVQueuePlayer()
        queue.isMuted = isMuted
        queue.volume = volume
        queue.allowsExternalPlayback = false
        queue.preventsDisplaySleepDuringVideoPlayback = false
        looper = AVPlayerLooper(player: queue, templateItem: item)

        player = queue
        videoURL = url
        UserDefaults.standard.set(url.path, forKey: Self.pathKey)

        if updateStill || previewImage == nil {
            previewImage = makePreview(for: url)
        }
        if updateStill {
            updateLockScreenImage(from: url)
        }

        rebuildWindows()
        updatePlayback()
    }

    /// Reopens the last video chosen, if the option is on and the file still exists.
    func restoreLastVideo() {
        guard restoreOnLaunch else { return }
        guard let path = UserDefaults.standard.string(forKey: Self.pathKey) else { return }

        guard FileManager.default.fileExists(atPath: path) else {
            lockScreenStatus = "Last video was moved or deleted. Choose it again."
            return
        }
        setVideo(URL(fileURLWithPath: path), updateStill: false)
    }

    // MARK: - Still frames (preview and lock screen)

    private func extractFrame(from url: URL, maxSize: CGSize?) -> CGImage? {
        let generator = AVAssetImageGenerator(asset: AVURLAsset(url: url))
        generator.appliesPreferredTrackTransform = true
        generator.requestedTimeToleranceBefore = .zero
        generator.requestedTimeToleranceAfter = .zero
        if let maxSize { generator.maximumSize = maxSize }

        let candidates = [CMTime(seconds: 1, preferredTimescale: 600), .zero]
        for time in candidates {
            if let image = try? generator.copyCGImage(at: time, actualTime: nil) {
                return image
            }
        }
        return nil
    }

    private func makePreview(for url: URL) -> NSImage? {
        guard let cgImage = extractFrame(from: url, maxSize: CGSize(width: 960, height: 600)) else {
            return nil
        }
        return NSImage(cgImage: cgImage, size: NSSize(width: cgImage.width, height: cgImage.height))
    }

    private func updateLockScreenImage(from url: URL) {
        guard let cgImage = extractFrame(from: url, maxSize: nil) else {
            lockScreenStatus = "Could not read a frame from this video"
            return
        }

        let folder = FileManager.default
            .urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("LiveWall", isDirectory: true)
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)

        if let old = UserDefaults.standard.string(forKey: Self.stillKey) {
            try? FileManager.default.removeItem(atPath: old)
        }

        let stamp = Int(Date().timeIntervalSince1970)
        let fileURL = folder.appendingPathComponent("lockscreen-\(stamp).jpg")

        let rep = NSBitmapImageRep(cgImage: cgImage)
        guard let data = rep.representation(using: .jpeg, properties: [.compressionFactor: 0.92]) else {
            lockScreenStatus = "Could not encode the frame"
            return
        }

        do {
            try data.write(to: fileURL, options: .atomic)
            UserDefaults.standard.set(fileURL.path, forKey: Self.stillKey)
        } catch {
            lockScreenStatus = "Could not save the frame: \(error.localizedDescription)"
            return
        }

        var failures = 0
        for screen in NSScreen.screens {
            do {
                try NSWorkspace.shared.setDesktopImageURL(fileURL, for: screen, options: [:])
            } catch {
                failures += 1
                print("Desktop image error: \(error.localizedDescription)")
            }
        }

        lockScreenStatus = failures == 0
            ? "Lock screen image updated. Lock your Mac to check."
            : "Failed on \(failures) screen(s). See Xcode console."
    }

    // MARK: - Playback

    func togglePlayback() {
        isPlaying.toggle()
        updatePlayback()
    }

    private var desktopIsVisible: Bool {
        windows.isEmpty || windows.contains { $0.occlusionState.contains(.visible) }
    }

    private var shouldPlay: Bool {
        let lowPower = ProcessInfo.processInfo.isLowPowerModeEnabled
        return isPlaying && !systemPaused && !lowPower && desktopIsVisible
    }

    private func updatePlayback() {
        if shouldPlay {
            player?.play()
        } else {
            player?.pause()
        }
    }

    // MARK: - Auto-loop guard

    private func startWatchdog() {
        watchdog = Timer.scheduledTimer(withTimeInterval: 5, repeats: true) { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.healthCheck()
            }
        }
    }

    private func healthCheck() {
        guard let url = videoURL else { return }

        let itemFailed = player?.currentItem?.status == .failed
        let loopFailed = looper?.status == .failed
        if itemFailed || loopFailed {
            setVideo(url, updateStill: false)
            return
        }

        if shouldPlay, let player, player.rate == 0 {
            player.play()
        }
    }

    // MARK: - Windows (one per screen)

    private func rebuildWindows() {
        windows.forEach { $0.orderOut(nil) }
        windows = []

        guard player != nil else { return }

        windows = NSScreen.screens.map { screen in
            let window = WallpaperWindow(screen: screen)
            window.contentView = PlayerView(player: player)
            window.keepOnDesktop()

            NotificationCenter.default.addObserver(
                forName: NSWindow.didChangeOcclusionStateNotification,
                object: window, queue: .main
            ) { [weak self] _ in
                Task { @MainActor [weak self] in
                    self?.updatePlayback()
                }
            }
            return window
        }
        updatePlayback()
    }

    // MARK: - System events

    private func observeSystem() {
        let center = NotificationCenter.default

        center.addObserver(forName: NSApplication.didChangeScreenParametersNotification,
                           object: nil, queue: .main) { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.rebuildWindows()
            }
        }

        center.addObserver(forName: .NSProcessInfoPowerStateDidChange,
                           object: nil, queue: .main) { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.updatePlayback()
            }
        }

        let workspace = NSWorkspace.shared.notificationCenter

        workspace.addObserver(forName: NSWorkspace.didActivateApplicationNotification,
                              object: nil, queue: .main) { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.windows.forEach { $0.keepOnDesktop() }
                self?.updatePlayback()
            }
        }

        let pauseEvents: [NSNotification.Name] = [
            NSWorkspace.screensDidSleepNotification,
            NSWorkspace.sessionDidResignActiveNotification
        ]
        let resumeEvents: [NSNotification.Name] = [
            NSWorkspace.screensDidWakeNotification,
            NSWorkspace.sessionDidBecomeActiveNotification
        ]

        for name in pauseEvents {
            workspace.addObserver(forName: name, object: nil, queue: .main) { [weak self] _ in
                Task { @MainActor [weak self] in
                    self?.systemPaused = true
                    self?.updatePlayback()
                }
            }
        }

        for name in resumeEvents {
            workspace.addObserver(forName: name, object: nil, queue: .main) { [weak self] _ in
                Task { @MainActor [weak self] in
                    self?.systemPaused = false
                    self?.updatePlayback()
                    self?.windows.forEach { $0.keepOnDesktop() }
                }
            }
        }
    }

    // MARK: - Launch at login

    private func applyLaunchAtLogin() {
        do {
            if launchAtLogin {
                try SMAppService.mainApp.register()
            } else {
                try SMAppService.mainApp.unregister()
            }
        } catch {
            print("Launch at login error: \(error.localizedDescription)")
        }
    }
}
