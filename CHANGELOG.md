# Changelog

## 1.0.0.1

### Added

- Swift migration of Caffeine 1.1.4: menu bar icon, timed activation, AppleScript and distributed notifications.
- Main window to use and set up the app; the Dock icon appears while it is open.
- The cup shows the charge according to the time left; the strongest one means that the activation never expires.
- Interface in 67 languages, following the language of the Mac.
- Website with the download, the support page and the privacy policy.
- Automatic checks for every pull request and automatic releases with the binary, signed and notarized by Apple.
- MIT license, contribution guide, code of conduct, security policy, and issue and pull request templates.
- Window with the look of System Settings, built with native components that follow the design of each macOS version.
- Durations listed from the longest to the shortest.
- Low memory use in the menu bar: about 13 MB, also after closing the window, when it used to stay at 33 MB.
- Version shown as `x.y.z.build`.
- About section with the version, the source code on GitHub, how to contribute and the license.
- Support for macOS 14 or later.
- New icons for the app, the menu bar and the window.
- Start at login through `SMAppService`.

### Changed from Caffeine

- The app is called Macchiato, also in AppleScript.
- The menu bar menu holds only quick actions.
- The Accessibility permission is no longer requested.
- "Help & Feedback" and its links to IntelliScape are gone.
- Sleep is allowed again while another macOS user is using the screen.
- Notifications use the Macchiato identifier and carry the duration in `object`.
