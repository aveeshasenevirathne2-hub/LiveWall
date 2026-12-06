
import Foundation

enum AppInfo {
    static let name = "LiveWall"
    static let author = "Aveesha Senevirathne"

    static let version: String =
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.0.0"

    static let githubOwner = "aveeshasenevirathne2-hub"
    static let githubRepo = "LiveWall"

    static let xURL = URL(string: "https://x.com/AveeshaSen")!
    static let discordURL = URL(string: "https://discord.gg/zWd5yA4Axu")!
    static let githubURL = URL(string: "https://github.com/aveeshasenevirathne2-hub")!
    static let issuesURL = URL(string: "https://github.com/aveeshasenevirathne2-hub/LiveWall/issues")!
    static let releasesURL = URL(string: "https://github.com/aveeshasenevirathne2-hub/LiveWall/releases")!
}
