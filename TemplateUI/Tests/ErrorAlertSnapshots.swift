//
//  ErrorAlertSnapshots.swift
//  TemplateUI_Tests
//
//  Created by Martin Svoboda on 03.12.2026.
//  Copyright © 2026 Freedom Martin, s.r.o. All rights reserved.
//

import SwiftUI
import TemplateCore
import TemplateTesting
import TemplateUI
import XCTest

@MainActor
final class ErrorAlertSnapshots: XCTestCase {
	func testUserFacing() {
		let error = AppError.userFacing(message: "The end date can't be before the start date.")
		AssertSnapshot(Text("Content").error(.constant(error)), drawsPresentations: true)
	}
}
