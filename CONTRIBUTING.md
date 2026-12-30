# Contributing

Issues and pull requests are welcome, in English or Spanish.

## Build and test

You do not need an Apple Developer account. From the command line, sign locally:

```sh
xcodebuild test -project Macchiato.xcodeproj -scheme Macchiato \
  -destination 'platform=macOS' -only-testing:MacchiatoTests \
  CODE_SIGN_STYLE=Manual CODE_SIGN_IDENTITY=- DEVELOPMENT_TEAM=
```

In Xcode, choose your own team in Signing & Capabilities, and leave that change out of your pull request.

`MacchiatoUITests` drives the real menu bar, so macOS asks you to authorize UI automation. While that request is pending, the unit tests also wait.

## Translate

Texts live in `Macchiato/Localizable.xcstrings` and `Macchiato/InfoPlist.xcstrings`. To add a language:

1. Open both files in Xcode, press **+** and choose the language.
2. Translate every entry, including the plurals.
3. Copy `Macchiato/en.lproj/Credits.rtf` to `<language>.lproj` and translate the text above the license. Keep the license in English.
4. Run the app in that language and check that nothing is cut off.

## Propose a change

- Branch from `develop` and open the pull request against it.
- Add tests for new behavior and keep `swiftlint` clean.
- New visible texts need English and Spanish.
- Update both READMEs and `CHANGELOG.md` when users will notice the change.
- The app icon is `design/AppIcon.svg`. Regenerate the PNG files with `swift design/render-app-icon.swift`.

Explain the behavior you expect in the pull request.

By contributing, you agree that your work is released under the [MIT license](LICENSE).
