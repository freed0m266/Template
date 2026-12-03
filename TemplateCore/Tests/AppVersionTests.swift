//
//  AppVersionTests.swift
//  TemplateCore_Tests
//
//  Created by Martin Svoboda on 03.12.2026.
//  Copyright © 2026 Freedom Martin, s.r.o. All rights reserved.
//

import TemplateCore
import XCTest

final class AppVersionTests: XCTestCase {
	/// Read from the host app's built `Info.plist`, where `SetVersions` writes both numbers — never the stand-in for a
	/// missing key.
	func testNumberIsTheBuiltVersionAndBuild() {
		XCTAssertNotNil(AppVersion.number.wholeMatch(of: #/\d+\.\d+\.\d+ \(\d+\)/#))
	}

	func testCurrentNamesTheTestBuildOnly() {
		#if TEST
		XCTAssertEqual(AppVersion.current, "\(AppVersion.number) · TEST")
		#else
		XCTAssertEqual(AppVersion.current, AppVersion.number)
		#endif
	}
}
