import Foundation
import Combine
import AppKit

@MainActor
final class UpdateChecker: ObservableObject {
    static let shared = UpdateChecker()

    enum State: Equatable {
        case idle
        case checking
        case upToDate
        case available(String)
        case failed(String)
    }

    @Published private(set) var state: State = .idle

    func check() {
        state = .checking

        let api = URL(string: "https://api.github.com/repos/\(AppInfo.githubOwner)/\(AppInfo.githubRepo)/releases/latest")!
        var request = URLRequest(url: api)
        request.setValue("application/vnd.github+json", forHTTPHeaderField: "Accept")
        request.setValue("LiveWall", forHTTPHeaderField: "User-Agent")
        request.timeoutInterval = 15

        Task {
            do {
                let (data, response) = try await URLSession.shared.data(for: request)
                guard let http = response as? HTTPURLResponse else {
                    state = .failed("No response from GitHub.")
                    return
                }

                switch http.statusCode {
                case 200:
                    let release = try JSONDecoder().decode(Release.self, from: data)
                    let latest = release.tagName.trimmingCharacters(in: CharacterSet(charactersIn: "vV "))
                    state = isNewer(latest, than: AppInfo.version) ? .available(latest) : .upToDate
                case 404:
                    state = .failed("No releases published yet.")
                default:
                    state = .failed("GitHub returned status \(http.statusCode).")
                }
            } catch {
                state = .failed("Update check failed: \(error.localizedDescription)")
            }
        }
    }

    func openReleasePage() {
        NSWorkspace.shared.open(AppInfo.releasesURL)
    }

    private func isNewer(_ latest: String, than current: String) -> Bool {
        let a = latest.split(separator: ".").map { Int($0) ?? 0 }
        let b = current.split(separator: ".").map { Int($0) ?? 0 }

        for i in 0..<max(a.count, b.count) {
            let x = i < a.count ? a[i] : 0
            let y = i < b.count ? b[i] : 0
            if x != y { return x > y }
        }
        return false
    }

    private struct Release: Decodable {
        let tagName: String

        enum CodingKeys: String, CodingKey {
            case tagName = "tag_name"
        }
    }
}
