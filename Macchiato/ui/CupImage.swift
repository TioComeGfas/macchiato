import DeveloperToolsSupport

extension ImageResource {
    /// `strength` is nil while Macchiato is inactive: the cup is empty.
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
