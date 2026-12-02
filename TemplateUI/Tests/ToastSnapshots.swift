//
//  ToastSnapshots.swift
//  TemplateUI_Tests
//
//  Created by Martin Svoboda on 02.12.2026.
//  Copyright © 2026 Freedom Martin, s.r.o. All rights reserved.
//

import SwiftUI
import TemplateTesting
import TemplateUI
import XCTest

@MainActor
final class ToastSnapshots: XCTestCase {
	func testSuccess() {
		AssertSnapshot(ToastView(item: .constant(.success("Saved"))), layout: .fixed(width: 402, height: 160))
	}

	func testFailureWrapping() {
		let message = "The connection was lost before the changes reached the server. Try again in a moment."
		AssertSnapshot(ToastView(item: .constant(.failure(message))), layout: .fixed(width: 402, height: 200))
	}
}
