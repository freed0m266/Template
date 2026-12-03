//
//  TelemetryDeckAnalyticsServiceTests.swift
//  Analytics_Tests
//
//  Created by Martin Svoboda on 03.12.2026.
//  Copyright © 2026 Freedom Martin, s.r.o. All rights reserved.
//

import TemplateCore
import XCTest
@testable import Analytics

/// When the SDK starts — through the `Provider` seam, so TelemetryDeck itself never boots and nothing reaches the
/// network.
@MainActor
final class TelemetryDeckAnalyticsServiceTests: XCTestCase {
	private var provider: TelemetryDeckProviderMock!

	override func setUp() {
		super.setUp()
		provider = TelemetryDeckProviderMock()
	}

	override func tearDown() {
		provider = nil
		super.tearDown()
	}

	/// A TEST build never gets an App ID, so the SDK never starts there and the developer's own use never reaches the
	/// dashboard. The tests run hosted in a TEST build, whose Info.plist this is.
	func testATestBuildCarriesAnEmptyAppID() {
		let appID = Bundle.main.object(forInfoDictionaryKey: TelemetryDeckAnalyticsService.appIDKey) as? String

		XCTAssertEqual(appID, "")
	}

	func testWithoutAnAppIDTheSDKNeverStarts() {
		let service = TelemetryDeckAnalyticsService(appID: "", provider: provider.provider)

		service.activate()

		XCTAssertTrue(provider.startedAppIDs.isEmpty)
		XCTAssertTrue(provider.sentSignalNames.isEmpty)
	}

	func testActivatingStartsTheSDKOnceAndSendsNothingOfItsOwn() {
		let service = TelemetryDeckAnalyticsService(appID: "APP-ID", provider: provider.provider)

		service.activate()
		service.activate()

		XCTAssertEqual(provider.startedAppIDs, ["APP-ID"])
		XCTAssertTrue(provider.sentSignalNames.isEmpty, "The session signal is the SDK's to send")
	}
}

/// Records what the service asks of the SDK.
private final class TelemetryDeckProviderMock {
	private(set) var startedAppIDs: [String] = []
	private(set) var sentSignalNames: [String] = []

	var provider: TelemetryDeckAnalyticsService.Provider {
		.init(
			start: { [unowned self] appID in startedAppIDs.append(appID) },
			send: { [unowned self] signalName, _ in sentSignalNames.append(signalName) }
		)
	}
}
