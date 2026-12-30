import AppKit
import Testing
@testable import Macchiato

@MainActor
struct PreferencesStoreTests {
    let preferences = FakePreferences()
    let loginItem = FakeLoginItem()

    @Test func RF07_loadsAndSavesPreferences() {
        preferences.defaultDuration = .oneHour
        let store = PreferencesStore(preferences: preferences, loginItem: loginItem)
        #expect(store.showsPreferencesAtLaunch)
        #expect(store.defaultDuration == .oneHour)

        store.showsPreferencesAtLaunch = false
        store.activatesAtLaunch = true
        store.defaultDuration = .tenMinutes
        #expect(!preferences.showsPreferencesAtLaunch)
        #expect(preferences.activatesAtLaunch)
        #expect(preferences.defaultDuration == .tenMinutes)
    }

    @Test func RF07_enablesAndDisablesTheLoginItem() {
        let store = PreferencesStore(preferences: preferences, loginItem: loginItem)
        store.setStartsAtLogin(true)
        #expect(store.startsAtLogin)
        #expect(loginItem.status == .enabled)
        store.setStartsAtLogin(false)
        #expect(!store.startsAtLogin)
        #expect(store.loginItemMessage == nil)
    }

    @Test func RF07_showsTheErrorAndTheRealStatus() {
        loginItem.fails = true
        let store = PreferencesStore(preferences: preferences, loginItem: loginItem)
        store.setStartsAtLogin(true)
        #expect(!store.startsAtLogin)
        #expect(store.loginItemMessage != nil)
    }

    @Test func RF07_explainsThatApprovalIsPending() {
        loginItem.statusAfterEnabling = .requiresApproval
        let store = PreferencesStore(preferences: preferences, loginItem: loginItem)
        store.setStartsAtLogin(true)
        #expect(store.startsAtLogin)
        #expect(store.loginItemMessage != nil)
        loginItem.status = .enabled
        store.refreshLoginItem()
        #expect(store.loginItemMessage == nil)
    }
}

@MainActor
struct PreferencesWindowControllerTests {
    @Test func RF07_refreshesTheLoginItemWhenTheWindowIsFocusedAgain() {
        let loginItem = FakeLoginItem()
        loginItem.status = .requiresApproval
        let store = PreferencesStore(preferences: FakePreferences(), loginItem: loginItem)
        let controller = PreferencesWindowController(store: store)
        loginItem.status = .enabled
        controller.windowDidBecomeKey(Notification(name: NSWindow.didBecomeKeyNotification))
        #expect(store.loginItemMessage == nil)
    }
}

@MainActor
struct UserDefaultsPreferencesTests {
    @Test func RF07_persistsWithTheOriginalKeys() throws {
        let suite = "UserDefaultsPreferencesTests"
        let defaults = try #require(UserDefaults(suiteName: suite))
        defaults.removePersistentDomain(forName: suite)
        defer { defaults.removePersistentDomain(forName: suite) }

        let preferences = UserDefaultsPreferences(defaults: defaults)
        #expect(preferences.showsPreferencesAtLaunch)
        #expect(!preferences.activatesAtLaunch)
        #expect(preferences.defaultDuration == .indefinitely)

        preferences.showsPreferencesAtLaunch = false
        preferences.activatesAtLaunch = true
        preferences.defaultDuration = .twoHours
        #expect(defaults.bool(forKey: "SuppressLaunchMessage"))
        #expect(defaults.bool(forKey: "ActivateOnLaunch"))
        #expect(defaults.integer(forKey: "DefaultDuration") == 120)

        defaults.set(7, forKey: "DefaultDuration")
        #expect(preferences.defaultDuration == .indefinitely)
    }
}
