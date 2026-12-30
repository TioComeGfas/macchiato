# Contributing

Issues and pull requests are welcome, in English or Spanish.

## Build and test

You do not need an Apple Developer account: the project signs locally by default.

```sh
xcodebuild test -project Macchiato.xcodeproj -scheme Macchiato \
  -destination 'platform=macOS' -only-testing:MacchiatoTests
```

To sign with your own team, create `Config/Local.xcconfig`, which git ignores, instead of choosing it in Signing & Capabilities:

```
DEVELOPMENT_TEAM = <your team ID>
CODE_SIGN_IDENTITY = Apple Development
```

`MacchiatoUITests` drives the real menu bar, so macOS asks you to authorize UI automation. While that request is pending, the unit tests also wait.

Five seconds after its window is closed, the app replaces itself with a new process to free the memory that the window used (see `MemoryReclaimer`). The Xcode debugger detaches at that point.

## Translate

Texts live in `Macchiato/Localizable.xcstrings` and `Macchiato/InfoPlist.xcstrings`. Most languages have not been reviewed by a native speaker, so corrections are very welcome. The names of the durations come from macOS. To add a language:

1. Open both files in Xcode, press **+** and choose the language.
2. Translate every entry, including the plurals.
3. Run the app in that language and check that nothing is cut off.

## Propose a change

- Branch from `develop` and open the pull request against it.
- Add tests for new behavior and keep `swiftlint` clean.
- New visible texts need a translation in every language; a test checks that none is missing.
- Documentation is written only in English.
- Update both READMEs and `CHANGELOG.md` when users will notice the change.
- The version is always shown as `x.y.z.build`: `MARKETING_VERSION` holds `x.y.z` and `CURRENT_PROJECT_VERSION` the build.
- The app icon is `design/AppIcon.svg`. Regenerate the PNG files with `swift design/render-app-icon.swift`.

Explain the behavior you expect in the pull request.

By contributing, you agree that your work is released under the [MIT license](LICENSE).
