import Foundation

/// Apple defines the public version as x.y.z, so the build number is stored apart.
enum AppVersion {
    static func text(info: [String: Any]? = Bundle.main.infoDictionary) -> String {
        ["CFBundleShortVersionString", "CFBundleVersion"]
            .compactMap { info?[$0] as? String }
            .joined(separator: ".")
    }
}
