import AppKit
import AVFoundation

final class WallpaperWindow: NSWindow {
    init(screen: NSScreen) {
        super.init(
            contentRect: screen.frame,
            styleMask: .borderless,
            backing: .buffered,
            defer: false
        )
        setFrame(screen.frame, display: true)
        level = NSWindow.Level(rawValue: Int(CGWindowLevelForKey(.desktopWindow)))
        collectionBehavior = [.canJoinAllSpaces, .stationary, .ignoresCycle, .fullScreenNone]
        ignoresMouseEvents = true
        isOpaque = true
        backgroundColor = .black
        hasShadow = false
        isReleasedWhenClosed = false
        hidesOnDeactivate = false
        canHide = false
    }

    /// Keeps the wallpaper behind icons, even after switching apps.
    func keepOnDesktop() {
        setFrame(screen?.frame ?? frame, display: false)
        orderFront(nil)
    }
}

final class PlayerView: NSView {
    private let playerLayer = AVPlayerLayer()

    init(player: AVPlayer?) {
        super.init(frame: .zero)
        wantsLayer = true
        autoresizingMask = [.width, .height]
        playerLayer.videoGravity = .resizeAspectFill
        playerLayer.drawsAsynchronously = true
        playerLayer.player = player
        layer?.backgroundColor = NSColor.black.cgColor
        layer?.addSublayer(playerLayer)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not used")
    }

    var player: AVPlayer? {
        get { playerLayer.player }
        set { playerLayer.player = newValue }
    }

    override func layout() {
        super.layout()
        playerLayer.frame = bounds
    }
}
