//
//  DebugMenuViewModelTests.swift
//  DebugMenu_Tests
//
//  Created by Martin Svoboda on 03.12.2026.
//  Copyright © 2026 Freedom Martin, s.r.o. All rights reserved.
//

import Foundation
import XCTest
@testable import DebugMenu

@MainActor
final class DebugMenuViewModelTests: XCTestCase {
	/// The key is spelled twice — where Tuist writes it and where the view model reads it — and a mismatch would not
	/// fail anywhere: the menu would just say *None* whatever the build carries. An array even with no flag at all.
	func testFeatureFlagsKeyIsInTheBuiltInfoPlist() {
		XCTAssertNotNil(Bundle.main.object(forInfoDictionaryKey: DebugMenuViewModel.featureFlagsKey) as? [String])
	}
}
