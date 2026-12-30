# Macchiato

A menu bar utility that keeps your Mac from going to sleep, dimming the screen or starting the screen saver. It is a Swift migration of [Caffeine](https://github.com/TioComeGfas/caffeine).

## Usage

The main window looks like System Settings and follows the design of your macOS version. It shows the state and the time left, lets you turn Macchiato on or off or choose a duration, and holds the settings: default duration, start at login, activate at launch and whether the window opens at launch. The About section links to this repository. When you close it, the app stays in the menu bar:

- **Click** the cup to turn it on or off. An empty cup means that your Mac can sleep. With coffee, it stays awake: the level drops as time runs out, and a bolt means that it never expires.
- **Right-click, ⌘-click or ⌃-click** for the quick actions: "Activate for", open the window and quit.
- **Double-click quickly**, or open the app again, to show the main window.

It does not need the Accessibility permission. It does not prevent sleep when you close the lid or choose Sleep.

The app is available in 67 languages, right-to-left ones included, and follows the language of your Mac. You can choose another one for Macchiato in System Settings › General › Language & Region. Most translations have not been reviewed by native speakers yet: [corrections are welcome](CONTRIBUTING.md#translate).

## Automation

```applescript
tell application "Macchiato"
    turn on            -- indefinitely
    turn on for 3600   -- seconds
    get active
    turn off
end tell
```

macOS asks for the Automation permission the first time. The app also posts the distributed notifications `cl.tiocomegfas.app.macchiato.activation` (seconds in `object`, `-1` if it never expires) and `cl.tiocomegfas.app.macchiato.deactivation`.

## Development

Runs on macOS 14 or later. Building it requires Xcode 27.3. There are no external dependencies. See [CONTRIBUTING.md](CONTRIBUTING.md) to build, test, translate and propose changes.

## License and credits

[MIT](LICENSE). Based on Caffeine by Tomas Franzén (Lighthead Software) and Michael Jones (IntelliScape Computer Solutions), also under the MIT license: see [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md). This is an independent project, not affiliated with them.
