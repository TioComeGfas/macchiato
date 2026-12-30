import DeveloperToolsSupport

extension ImageResource {
    static func cup(_ strength: CoffeeStrength?) -> ImageResource {
        switch strength {
        case nil: .cupInactive
        case .light: .cupLight
        case .medium: .cupMedium
        case .strong: .cupStrong
        case .extraStrong: .cupExtraStrong
        }
    }
}
