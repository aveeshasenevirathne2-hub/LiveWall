# LiveWall

LiveWall is a native macOS app that plays a video as your live desktop wallpaper. It runs behind your desktop icons on every connected screen, and it's built with SwiftUI and AVFoundation, with a black-and-white interface and Liquid Glass styling.

![LiveWall](MyApp/Assets.xcassets/AppIcon.appiconset/icon_512x512@2x.png)

## Features

- **Live video wallpaper** on every display, looping without gaps
- **Drag and drop** an MP4, MOV, or M4V onto the window, or use **Choose Video**
- **Play, pause, and mute** from the window or the menu bar
- **Power Saver (1080p)** mode, which asks the decoder for a smaller frame size to reduce heat
- **Saves power automatically:** playback pauses when the desktop is covered, the screen sleeps, the Mac is locked, or Low Power Mode is on
- **Auto-recovery:** a background check restarts playback if it stops or the video fails to load
- **Remembers your video** and restores it when you open the app
- **Launch at Login** option
- **Menu bar controls**, including Open, Choose Video, Play/Pause, Mute, Power Saver, Launch at Login, How to Use, About, Check for Updates, and Quit
- **First-launch guide** with a short walkthrough (reopen it from **How to Use**)
- **Check for Updates:** checks GitHub once a day and shows a link when a newer version is released

## Lock screen

macOS doesn't allow apps to play video on the lock screen. LiveWall saves a full-resolution still frame from your video and sets it as the desktop picture, so the lock screen shows that frame.

## Install

1. Download **LiveWall.dmg** from the [Releases](https://github.com/aveeshasenevirathne2-hub/LiveWall/releases) page.
2. Open the DMG and drag **LiveWall** into **Applications**.
3. Open LiveWall. Because the app isn't notarized by Apple, the first time you need to right-click it and choose **Open**.
4. Click **Choose Video** and pick an MP4 or MOV file.

## Tips for best performance

- Use **H.264 MP4** at **1080p** if possible. Large 4K HEVC files use much more power.
- Turn on **Power Saver (1080p)** if your Mac gets warm.
- Keep the desktop covered when you're not looking at it. Playback pauses automatically.

## Requirements

- macOS 26 (Tahoe) or later

## Build from source

1. Open `Untitled Project.xcodeproj` in Xcode 26.
2. Select the **MyApp** scheme and **My Mac**.
3. Press **⌘R** to run.

## Limitations

- No video on the lock screen (see above).
- Uses CPU and GPU while playing. Video size and format have the biggest effect.

## Support and links

- Feature requests and bug reports: [GitHub Issues](https://github.com/aveeshasenevirathne2-hub/Liv

git checkout -- README.md
cat > README.md << 'EOF'
# LiveWall

LiveWall is a native macOS app that plays a video as your live desktop wallpaper. It runs behind your desktop icons on every connected screen. Built with SwiftUI and AVFoundation.

## Features

- Live video wallpaper on every display, looping without gaps
- Drag and drop an MP4, MOV, or M4V, or use **Choose Video**
- Play, pause, and mute from the window or the menu bar
- **Power Saver (1080p)** mode to reduce heat
- Pauses automatically when the desktop is covered, the screen sleeps, the Mac is locked, or Low Power Mode is on
- Auto-recovery if playback stops
- Remembers your video and restores it on launch
- Launch at Login
- First-launch guide (reopen from **How to Use** in the menu bar)
- Daily update check from GitHub

## Lock screen

macOS doesn't allow video on the lock screen. LiveWall sets a full-resolution still frame from your video as the desktop picture, so the lock screen shows that frame.

## Install

1. Download **LiveWall.dmg** from the [Releases](https://github.com/aveeshasenevirathne2-hub/LiveWall/releases) page.
2. Drag **LiveWall** into **Applications**.
3. The first time, right-click LiveWall and choose **Open**, because the app isn't notarized.
4. Click **Choose Video** and pick an MP4 or MOV.

## Tips

- Use H.264 MP4 at 1080p. Large 4K HEVC files use much more power.
- Turn on **Power Saver (1080p)** if your Mac gets warm.

## Requirements

- macOS 26 (Tahoe) or later

## Build from source

Open `Untitled Project.xcodeproj` in Xcode 26, select the **MyApp** scheme and **My Mac**, then press **⌘R**.

## Links

- Issues and feature requests: [GitHub Issues](https://github.com/aveeshasenevirathne2-hub/LiveWall/issues)
- X: [@AveeshaSen](https://x.com/AveeshaSen)
- Discord: [Join](https://discord.gg/zWd5yA4Axu)
- Telegram: [t.me/loopsearch](https://t.me/loopsearch)
- More apps: [github.com/aveeshasenevirathne2-hub](https://github.com/aveeshasenevirathne2-hub)

## Made by

Aveesha Senevirathne

## License

MIT. See [LICENSE](LICENSE).
