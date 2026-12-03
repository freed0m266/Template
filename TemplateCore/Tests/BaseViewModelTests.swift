//
//  BaseViewModelTests.swift
//  TemplateCore_Tests
//
//  Created by Martin Svoboda on 03.12.2026.
//  Copyright © 2026 Freedom Martin, s.r.o. All rights reserved.
//

import Observation
import Synchronization
import TemplateCore
import XCTest

/// Every feature's view model is an `@Observable` subclass. The state the base class holds must reach a view too, or
/// a loading or error state stays off screen until something else on the screen changes.
@MainActor
final class BaseViewModelTests: XCTestCase {
	func testIsLoadingIsObservedThroughASubclass() {
		let viewModel = SampleViewModel()
		let changed = observeChange { _ = viewModel.isLoading }

		viewModel.isLoading = true

		XCTAssertTrue(changed.value)
	}

	func testErrorIsObservedThroughASubclass() {
		let viewModel = SampleViewModel()
		let changed = observeChange { _ = viewModel.error }

		viewModel.showError(SampleError.correctable)

		XCTAssertTrue(changed.value)
	}

	func testShowErrorWrapsTheErrorForTheAlert() {
		let viewModel = SampleViewModel()

		viewModel.showError(SampleError.correctable)

		guard case let .userFacing(message) = viewModel.error else {
			return XCTFail("Expected a user-facing error, got \(String(describing: viewModel.error))")
		}
		XCTAssertEqual(message, SampleError.correctableMessage)
	}

	func testSubclassPropertyIsStillObserved() {
		let viewModel = SampleViewModel()
		let changed = observeChange { _ = viewModel.items }

		viewModel.items = [1]

		XCTAssertTrue(changed.value)
	}

	// MARK: - Helpers

	/// Whether anything `read` touched has changed since.
	private func observeChange(_ read: () -> Void) -> ChangeFlag {
		let flag = ChangeFlag()
		withObservationTracking(read) { flag.set() }
		return flag
	}
}

// MARK: - Test doubles

@Observable
private final class SampleViewModel: BaseViewModel {
	var items: [Int] = []
}

private enum SampleError: UserFacingError {
	case correctable

	static let correctableMessage = "Pick a later date."

	var userMessage: String? {
		Self.correctableMessage
	}
}

private final class ChangeFlag: Sendable {
	private let changed = Mutex(false)

	var value: Bool { changed.withLock { $0 } }

	func set() {
		changed.withLock { $0 = true }
	}
}
