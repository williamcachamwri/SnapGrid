import XCTest
@testable import SnapGrid

final class SettingsStoreTests: XCTestCase {
    private func makeStore(suite: String = "SnapGridTests.\(UUID().uuidString)") -> (SettingsStore, UserDefaults) {
        let defaults = UserDefaults(suiteName: suite)!
        defaults.removePersistentDomain(forName: suite)
        return (SettingsStore(defaults: defaults), defaults)
    }

    func testFreshStoreMatchesDefaultPreferences() {
        let (store, _) = makeStore()
        XCTAssertEqual(store.snapshot(), AppPreferences())
        XCTAssertEqual(store.snapshot(), SettingsStore.defaultPreferences)
    }

    func testDefaultLayoutsEnabled() {
        let (store, _) = makeStore()
        XCTAssertTrue(store.enabledLayouts.contains(.leftHalf))
        XCTAssertTrue(store.enabledLayouts.contains(.bottomRight))
        XCTAssertFalse(store.enabledLayouts.contains(.restore))
        XCTAssertEqual(store.enabledLayouts.count, 10)
    }

    func testDefaultHotkeysMatchDefinition() {
        let (store, _) = makeStore()
        XCTAssertEqual(store.hotkey(for: .leftHalf), ShortcutDefinition.defaultShortcuts[.leftHalf])
        XCTAssertEqual(store.hotkey(for: .maximize), ShortcutDefinition.defaultShortcuts[.maximize])
    }

    func testPersistingAndReadingShortcutOverride() {
        let (store, defaults) = makeStore()
        let custom = Hotkey.arrows(.upArrow, control: true, option: true, shift: true)
        store.setHotkey(custom, for: .leftHalf)
        XCTAssertEqual(store.hotkey(for: .leftHalf), custom)
        XCTAssertNotNil(defaults.data(forKey: "recordedShortcuts"))
    }

    func testResetShortcutsClearsOverrides() {
        let (store, _) = makeStore()
        store.setHotkey(.arrows(.upArrow), for: .leftHalf)
        store.resetShortcutsToDefaults()
        XCTAssertEqual(store.hotkey(for: .leftHalf), ShortcutDefinition.defaultShortcuts[.leftHalf])
    }

    func testResetRestoresDefaults() {
        let (store, _) = makeStore()
        store.snapGap = 12
        store.appearance = .dark
        store.enabledLayouts = [.leftHalf]
        store.reset()
        XCTAssertEqual(store.snapGap, 0)
        XCTAssertEqual(store.appearance, .system)
        XCTAssertEqual(store.enabledLayouts, .allLayouts)
    }

    func testSnapGapPointsClampsToRange() {
        let prefs = AppPreferences(snapGap: 100)
        XCTAssertEqual(prefs.snapGapPoints, 24)
        let negative = AppPreferences(snapGap: -5)
        XCTAssertEqual(negative.snapGapPoints, 0)
    }

    func testExportJSONContainsPreferences() throws {
        let (store, _) = makeStore()
        let data = try store.exportJSON()
        let object = try JSONSerialization.jsonObject(with: data) as? [String: Any]
        XCTAssertNotNil(object?["preferences"])
        XCTAssertNotNil(object?["shortcuts"])
    }
}
