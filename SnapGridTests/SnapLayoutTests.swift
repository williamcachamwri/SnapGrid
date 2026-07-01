import XCTest
@testable import SnapGrid

final class SnapLayoutTests: XCTestCase {
    private let screen = ScreenRect(0, 0, 1920, 1080)

    func testMaximizeFillsScreen() {
        XCTAssertEqual(SnapLayout.frame(for: .maximize, in: screen), screen)
    }

    func testLeftHalfRegion() {
        XCTAssertEqual(SnapLayout.region(for: .leftHalf, in: screen), ScreenRect(0, 0, 960, 1080))
    }

    func testRightHalfRegion() {
        XCTAssertEqual(SnapLayout.region(for: .rightHalf, in: screen), ScreenRect(960, 0, 960, 1080))
    }

    func testTopHalfIsUpperInFlippedSpace() {
        // NSScreen origin is bottom-left, so the top half occupies the upper band.
        XCTAssertEqual(SnapLayout.region(for: .topHalf, in: screen), ScreenRect(0, 540, 1920, 540))
    }

    func testBottomHalfIsLowerInFlippedSpace() {
        XCTAssertEqual(SnapLayout.region(for: .bottomHalf, in: screen), ScreenRect(0, 0, 1920, 540))
    }

    func testQuarters() {
        XCTAssertEqual(SnapLayout.region(for: .topLeft, in: screen), ScreenRect(0, 540, 960, 540))
        XCTAssertEqual(SnapLayout.region(for: .topRight, in: screen), ScreenRect(960, 540, 960, 540))
        XCTAssertEqual(SnapLayout.region(for: .bottomLeft, in: screen), ScreenRect(0, 0, 960, 540))
        XCTAssertEqual(SnapLayout.region(for: .bottomRight, in: screen), ScreenRect(960, 0, 960, 540))
    }

    func testCenterProduces75PercentCenteredFrame() {
        let expected = ScreenRect(240, 135, 1440, 810)
        XCTAssertEqual(SnapLayout.frame(for: .center, in: screen), expected)
    }

    func testGapInsetsEachSide() {
        let frame = SnapLayout.frame(for: .leftHalf, in: screen, gap: 10)
        XCTAssertEqual(frame, ScreenRect(10, 10, 940, 1060))
    }

    func testHalfWidthsDoNotOverlapWithGap() {
        let left = SnapLayout.frame(for: .leftHalf, in: screen, gap: 10)
        let right = SnapLayout.frame(for: .rightHalf, in: screen, gap: 10)
        XCTAssertEqual(left.maxX, 950)
        XCTAssertEqual(right.minX, 970)
        XCTAssertLessThan(left.maxX, right.minX)
    }

    func testInsetByZeroIsIdentity() {
        XCTAssertEqual(screen.insetBy(0), screen)
    }

    func testInsetByKeepsMinimumSize() {
        let tiny = ScreenRect(0, 0, 5, 5)
        let inset = tiny.insetBy(100)
        // When the inset exceeds the rectangle size, the result is centred at the
        // midpoint with the original non-negative dimensions.
        XCTAssertEqual(inset, ScreenRect(2.5, 2.5, 5, 5))
    }
}
