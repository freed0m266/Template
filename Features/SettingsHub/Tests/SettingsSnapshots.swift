//
//  SettingsSnapshots.swift
//  SettingsHub_Tests
//
//  Created by Martin Svoboda on 03.12.2026.
//  Copyright © 2026 Freedom Martin, s.r.o. All rights reserved.
//

import XCTest
import TemplateTesting
@testable import SettingsHub

@MainActor
final class SettingsSnapshots: XCTestCase {
	/// Tests run against a DEBUG build, so the Developer section is in the reference. A release build drops it along
	/// with the route behind it: there is no second state of that section to record.
	func testDefault() {
		AssertSnapshot(SettingsView(viewModel: SettingsViewModelMock()).inPreview())
	}
}
