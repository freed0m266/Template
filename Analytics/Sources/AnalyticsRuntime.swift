//
//  AnalyticsRuntime.swift
//  Analytics
//
//  Created by Martin Svoboda on 03.12.2026.
//  Copyright © 2026 Freedom Martin, s.r.o. All rights reserved.
//

import Foundation
import TemplateCore

/// Picks the analytics service for the running process.
public enum AnalyticsRuntime {
	/// TelemetryDeck, except under XCTest and in SwiftUI previews. The test bundles run hosted in the app, so its
	/// `AppDelegate` installs a service during every test run too — and a test run is not usage.
	@MainActor
	public static func makeService(
		environment: [String: String] = ProcessInfo.processInfo.environment
	) -> AnalyticsServicing {
		guard !isTestOrPreview(environment: environment) else { return NoopAnalyticsService() }
		return TelemetryDeckAnalyticsService()
	}

	static func isTestOrPreview(environment: [String: String]) -> Bool {
		environment["XCODE_RUNNING_FOR_PREVIEWS"] == "1"
			|| environment["XCTestConfigurationFilePath"] != nil
			|| environment["XCTestBundlePath"] != nil
	}
}
