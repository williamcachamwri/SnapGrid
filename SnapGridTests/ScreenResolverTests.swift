import XCTest
@testable import SnapGrid

final class ScreenResolverTests: XCTestCase {
    private let primary = ScreenRect(0, 0, 1920, 1080)
    private let secondary = ScreenRect(1920, 0, 1920, 1080)

    func testReturnsNilForEmptyScreens() {
        XCTAssertNil(ScreenResolver.screen(forWindow: primary, in: []))
    }

    func testReturnsFirstScreenWhenNoOverlap() {
        let farAway = ScreenRect(10_000, 10_000, 100, 100)
        XCTAssertEqual(ScreenResolver.screen(forWindow: farAway, in: [primary, secondary]), primary)
    }

    func testPicksScreenWithMostOverlap() {
        // Window mostly on the secondary display.
        let window = ScreenRect(1800, 0, 400, 1080)
        XCTAssertEqual(ScreenResolver.screen(forWindow: window, in: [primary, secondary]), secondary)
    }

    func testPicksPrimaryWhenCenterLiesThere() {
        let window = ScreenRect(800, 400, 200, 200)
        XCTAssertEqual(ScreenResolver.screenByCenter(forWindow: window, in: [primary, secondary]), primary)
    }

    func testPicksSecondaryWhenCenterLiesThere() {
        let window = ScreenRect(2400, 400, 200, 200)
        XCTAssertEqual(ScreenResolver.screenByCenter(forWindow: window, in: [primary, secondary]), secondary)
    }

    func testCenterFallsBackToOverlap() {
        let offscreen = ScreenRect(2400, 5_000, 100, 100) // center offscreen
        // No screen contains the center, and there is no overlap with any screen,
        // so it falls back to the first screen in the array.
        XCTAssertEqual(ScreenResolver.screenByCenter(forWindow: offscreen, in: [primary, secondary]), primary)
    }

    func testIntersectionAreaFullOverlap() {
        XCTAssertEqual(ScreenResolver.intersectionArea(primary, primary), 1920 * 1080)
    }

    func testIntersectionAreaNoOverlap() {
        XCTAssertEqual(ScreenResolver.intersectionArea(primary, secondary), 0)
    }

    func testIntersectionAreaPartial() {
        let window = ScreenRect(1900, 0, 100, 1080)
        XCTAssertEqual(ScreenResolver.intersectionArea(window, primary), 20 * 1080)
        XCTAssertEqual(ScreenResolver.intersectionArea(window, secondary), 80 * 1080)
    }
}
