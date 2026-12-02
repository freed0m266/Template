//
//  AppRouterTests.swift
//  TemplateCore_Tests
//
//  Created by Martin Svoboda on 03.12.2026.
//  Copyright © 2026 Freedom Martin, s.r.o. All rights reserved.
//

import Observation
import TemplateCore
import XCTest

@MainActor
@Observable
private final class NavigatingMock: Navigating {
	let router = AppRouter()
}

@MainActor
final class AppRouterTests: XCTestCase {
	func testNavigateBackPastTheRootLeavesAnEmptyStack() {
		let router = AppRouter()

		router.navigateBack(3)
		router.navigateBack(-1)

		XCTAssertEqual(router.path, [])
	}

	func testDismissSheetLeavesItsNotice() {
		let router = AppRouter()
		let notice = AppNotice(message: "Saved")

		router.dismissSheet(notice: notice)

		XCTAssertNil(router.sheet)
		XCTAssertEqual(router.notice, notice)
	}

	func testDismissSheetWithoutANoticeKeepsTheOneOnScreen() {
		let router = AppRouter()
		let notice = AppNotice(message: "Saved")
		router.dismissSheet(notice: notice)

		router.dismissSheet()

		XCTAssertEqual(router.notice, notice)
	}

	func testSameMessageTwiceIsTwoNotices() {
		XCTAssertNotEqual(AppNotice(message: "Saved"), AppNotice(message: "Saved"))
	}

	func testNavigatingGoesThroughItsRouter() {
		let viewModel = NavigatingMock()
		let notice = AppNotice(message: "Saved")

		viewModel.dismissSheet(notice: notice)

		XCTAssertEqual(viewModel.router.notice, notice)
	}
}
