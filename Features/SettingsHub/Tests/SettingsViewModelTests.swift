//
//  SettingsViewModelTests.swift
//  SettingsHub_Tests
//
//  Created by Martin Svoboda on 03.12.2026.
//  Copyright © 2026 Freedom Martin, s.r.o. All rights reserved.
//

import Foundation
import TemplateCore
import TemplateResources
import XCTest
@testable import SettingsHub

/// The mail to support. A simulator has no mail app to open it in, so the URL it would open is checked here: the
/// address, a subject, and the version and the system under room for the user's own text.
@MainActor
final class SettingsViewModelTests: XCTestCase {
	func testSupportEmailGoesToTheSupportAddress() throws {
		let components = try supportEmail(of: makeViewModel())

		XCTAssertEqual(components.scheme, "mailto")
		XCTAssertEqual(components.path, SettingsLinks.supportAddress)
	}

	func testSupportEmailCarriesTheVersionAndTheSystemInItsBody() throws {
		let components = try supportEmail(of: makeViewModel(version: "1.2.3 (45) · TEST", system: "iOS 27.2"))

		XCTAssertEqual(value(of: "subject", in: components), "\(L10n.General.title) Support")
		XCTAssertEqual(value(of: "body", in: components), "\n\n\n—\n\(L10n.General.title) 1.2.3 (45) · TEST\niOS 27.2")
	}

	/// A mail app splits the query on `&` and `=` and reads `+` as a plus, so none of them may reach it unencoded —
	/// not even from a version or a subject that happens to contain one.
	func testSupportEmailEncodesWhatWouldSplitItsQuery() throws {
		let url = try XCTUnwrap(SettingsLinks.supportEmail(subject: "Q&A = 1 + 1", details: ["a&b=c"]))
		let components = try XCTUnwrap(URLComponents(url: url, resolvingAgainstBaseURL: false))

		XCTAssertEqual(value(of: "subject", in: components), "Q&A = 1 + 1")
		XCTAssertEqual(value(of: "body", in: components), "\n\n\n—\na&b=c")
		XCTAssertFalse(url.absoluteString.contains("+"))
	}

	// MARK: - Helpers

	private func makeViewModel(version: String = "1.0.0 (1)", system: String = "iOS 27.2") -> SettingsViewModel {
		SettingsViewModel(dependencies: SettingsDependencies(router: AppRouter()), version: version, system: system)
	}

	private func supportEmail(of viewModel: SettingsViewModel) throws -> URLComponents {
		let url = try XCTUnwrap(viewModel.supportEmailURL)
		return try XCTUnwrap(URLComponents(url: url, resolvingAgainstBaseURL: false))
	}

	private func value(of name: String, in components: URLComponents) -> String? {
		components.queryItems?.first { $0.name == name }?.value
	}
}
