//
//  AnalyticsRuntimeTests.swift
//  Analytics_Tests
//
//  Created by Martin Svoboda on 03.12.2026.
//  Copyright © 2026 Freedom Martin, s.r.o. All rights reserved.
//

import TemplateCore
import XCTest
@testable import Analytics

/// Every test target runs hosted in the app, so the app's launch installs a service during each test run. Without
/// this, a test run of a build with a real App ID would show up in the dashboard as usage.
@MainActor
final class AnalyticsRuntimeTests: XCTestCase {
	func testATestRunGetsAServiceThatSendsNothing() {
		for key in ["XCTestConfigurationFilePath", "XCTestBundlePath"] {
			let service = AnalyticsRuntime.makeService(environment: [key: "/tmp/Tests.xctest"])

			XCTAssertTrue(service is NoopAnalyticsService, key)
		}
	}

	func testAPreviewGetsAServiceThatSendsNothing() {
		let service = AnalyticsRuntime.makeService(environment: ["XCODE_RUNNING_FOR_PREVIEWS": "1"])

		XCTAssertTrue(service is NoopAnalyticsService)
	}

	func testTheAppGetsTelemetryDeck() {
		let service = AnalyticsRuntime.makeService(environment: [:])

		XCTAssertTrue(service is TelemetryDeckAnalyticsService)
	}

	/// The check the app's launch actually makes, against the environment of this very run.
	func testThisTestRunIsRecognisedAsOne() {
		XCTAssertTrue(AnalyticsRuntime.isTestOrPreview(environment: ProcessInfo.processInfo.environment))
		XCTAssertTrue(dependencies.analytics is NoopAnalyticsService)
	}
}
