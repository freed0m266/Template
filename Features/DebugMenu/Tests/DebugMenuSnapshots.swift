//
//  DebugMenuSnapshots.swift
//  DebugMenu_Tests
//
//  Created by Martin Svoboda on 03.12.2026.
//  Copyright © 2026 Freedom Martin, s.r.o. All rights reserved.
//

import XCTest
import TemplateTesting
@testable import DebugMenu

@MainActor
final class DebugMenuSnapshots: XCTestCase {
	/// No feature flags: the normal state between features.
	func testDefault() {
		AssertSnapshot(DebugMenuView(viewModel: DebugMenuViewModelMock()).inPreview())
	}

	/// A build that carries flags lists each one by its compilation condition.
	func testWithFeatureFlags() {
		let viewModel = DebugMenuViewModelMock(featureFlags: ["NOTIFICATIONS", "WIDGETS"])

		AssertSnapshot(DebugMenuView(viewModel: viewModel).inPreview())
	}
}
