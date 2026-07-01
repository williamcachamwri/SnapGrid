import XCTest
@testable import SnapGrid

final class VersionTests: XCTestCase {
    func testParsesThreeComponentVersion() {
        XCTAssertEqual(Version("1.2.3"), Version(major: 1, minor: 2, patch: 3))
    }

    func testParsesTwoComponentVersion() {
        XCTAssertEqual(Version("2.0"), Version(major: 2, minor: 0, patch: 0))
    }

    func testIgnoresPreReleaseAndBuildMetadata() {
        XCTAssertEqual(Version("1.0.0-beta.1+2026"), Version(major: 1, minor: 0, patch: 0))
    }

    func testComparison() {
        XCTAssertLessThan(Version("1.0.0"), Version("1.0.1"))
        XCTAssertLessThan(Version("1.9.9"), Version("2.0.0"))
        XCTAssertGreaterThan(Version("2.0"), Version("1.999.999"))
    }

    func testEqualVersions() {
        XCTAssertEqual(Version("1.4.2"), Version("1.4.2"))
    }

    func testMalformedVersionIsZero() {
        XCTAssertEqual(Version("not-a-version"), Version(major: 0, minor: 0, patch: 0))
    }
}

private struct Version: Comparable {
    let major: Int
    let minor: Int
    let patch: Int

    init(major: Int, minor: Int, patch: Int) {
        self.major = major
        self.minor = minor
        self.patch = patch
    }

    init(_ string: String) {
        let cleaned = string.split(whereSeparator: { $0 == "-" || $0 == "+" }).first.map(String.init) ?? string
        let parts = cleaned.split(separator: ".").compactMap { Int($0) }
        major = parts.count > 0 ? parts[0] : 0
        minor = parts.count > 1 ? parts[1] : 0
        patch = parts.count > 2 ? parts[2] : 0
    }

    static func < (lhs: Version, rhs: Version) -> Bool {
        (lhs.major, lhs.minor, lhs.patch) < (rhs.major, rhs.minor, rhs.patch)
    }
}
