import XCTest

@testable import {{EXECUTABLE}}Core

final class AppInfoTests: XCTestCase {
    func testBundledBuildShowsVersionAndBuild() {
        XCTAssertEqual(AppInfo.versionLabel(short: "1.2.0", build: "5"), "Version 1.2.0 (5)")
    }

    func testBareBinaryShowsDev() {
        XCTAssertEqual(AppInfo.versionLabel(short: nil, build: nil), "Version 0.0.0-dev")
    }
}
