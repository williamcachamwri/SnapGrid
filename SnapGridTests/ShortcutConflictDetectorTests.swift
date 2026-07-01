import XCTest
@testable import SnapGrid

final class ShortcutConflictDetectorTests: XCTestCase {
    private let left = Hotkey.arrows(.leftArrow, control: true, option: true)
    private let right = Hotkey.arrows(.rightArrow, control: true, option: true)

    func testNoConflictsWhenUnique() {
        let hotkeys: [SnapAction: Hotkey] = [
            .leftHalf: left,
            .rightHalf: right,
        ]
        XCTAssertTrue(ShortcutConflictDetector.conflicts(in: hotkeys).isEmpty)
    }

    func testDetectsDuplicateCombination() {
        let hotkeys: [SnapAction: Hotkey] = [
            .leftHalf: left,
            .topLeft: left,
        ]
        let conflicts = ShortcutConflictDetector.conflicts(in: hotkeys)
        XCTAssertEqual(conflicts.count, 1)
        XCTAssertEqual(Set(conflicts[0].actions), [.leftHalf, .topLeft])
    }

    func testIgnoresDisabledHotkeys() {
        var disabled = left
        disabled.isEnabled = false
        let hotkeys: [SnapAction: Hotkey] = [
            .leftHalf: left,
            .topLeft: disabled,
        ]
        XCTAssertTrue(ShortcutConflictDetector.conflicts(in: hotkeys).isEmpty)
    }

    func testExcludingActionReturnsOthers() {
        let hotkeys: [SnapAction: Hotkey] = [
            .leftHalf: left,
            .topLeft: left,
        ]
        let others = ShortcutConflictDetector.conflicts(for: left, excluding: .leftHalf, in: hotkeys)
        XCTAssertEqual(others, [.topLeft])
    }

    func testHasConflictFlag() {
        let hotkeys: [SnapAction: Hotkey] = [
            .leftHalf: left,
            .topLeft: left,
        ]
        XCTAssertTrue(ShortcutConflictDetector.hasConflict(for: left, excluding: .topLeft, in: hotkeys))
        XCTAssertFalse(ShortcutConflictDetector.hasConflict(for: right, excluding: .topLeft, in: hotkeys))
    }

    func testModifiersOnlyEntriesIgnored() {
        let noModifiers = Hotkey(keyCode: 0, modifiers: 0)
        let hotkeys: [SnapAction: Hotkey] = [
            .leftHalf: noModifiers,
            .topLeft: noModifiers,
        ]
        XCTAssertTrue(ShortcutConflictDetector.conflicts(in: hotkeys).isEmpty)
    }
}
