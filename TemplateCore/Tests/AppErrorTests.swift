//
//  AppErrorTests.swift
//  TemplateCore_Tests
//
//  Created by Martin Svoboda on 03.12.2026.
//  Copyright © 2026 Freedom Martin, s.r.o. All rights reserved.
//

import TemplateCore
import TemplateResources
import XCTest

final class AppErrorTests: XCTestCase {
	func testUserMessageBecomesUserFacing() {
		let error = AppError(SampleError.correctable)

		guard case let .userFacing(message) = error else {
			return XCTFail("Expected a user-facing error, got \(error)")
		}
		XCTAssertEqual(message, SampleError.correctableMessage)
		XCTAssertEqual(error.message, SampleError.correctableMessage)
	}

	func testNilUserMessageIsUnexpected() {
		let error = AppError(SampleError.defect)

		guard case .unexpected = error else {
			return XCTFail("Expected an unexpected error, got \(error)")
		}
	}

	func testPlainErrorIsUnexpected() {
		let error = AppError(URLError(.notConnectedToInternet))

		guard case .unexpected = error else {
			return XCTFail("Expected an unexpected error, got \(error)")
		}
	}

	func testAnAppErrorIsNotWrappedTwice() {
		let error = AppError(AppError(SampleError.correctable))

		guard case .userFacing = error else {
			return XCTFail("Expected the user-facing error to pass through, got \(error)")
		}
	}

	func testUnexpectedMessageNamesTheUnderlyingErrorOnlyInTest() {
		let error = AppError(SampleError.defect)

		#if TEST
		XCTAssertEqual(error.message, "\(L10n.Error.defaultMessage)\n\nSampleError.defect")
		#else
		XCTAssertEqual(error.message, L10n.Error.defaultMessage)
		#endif
	}
}

private enum SampleError: UserFacingError {
	case correctable
	case defect

	static let correctableMessage = "Pick a later date."

	var userMessage: String? {
		switch self {
		case .correctable:
			Self.correctableMessage
		case .defect:
			nil
		}
	}
}
