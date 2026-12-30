import Foundation

/// The App Store only accepts x.y.z as the public version, so the build number is stored apart.
enum AppVersion {
    static func text(info: [String: Any]? = Bundle.main.infoDictionary) -> String {
        ["CFBundleShortVersionString", "CFBundleVersion"]
            .compactMap { info?[$0] as? String }
            .joined(separator: ".")
    }
}
