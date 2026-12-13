import Foundation

/// What the About panel and the menu show as the running version.
public enum AppInfo {
    /// "Version 1.2.0 (5)", or "Version 0.0.0-dev" for a `swift run` binary that has no bundle.
    public static func versionLabel(short: String?, build: String?) -> String {
        guard let short, !short.isEmpty else { return "Version 0.0.0-dev" }
        guard let build, !build.isEmpty else { return "Version \(short)" }
        return "Version \(short) (\(build))"
    }

    public static var current: String {
        let info = Bundle.main.infoDictionary
        return versionLabel(
            short: info?["CFBundleShortVersionString"] as? String,
            build: info?["CFBundleVersion"] as? String
        )
    }
}
