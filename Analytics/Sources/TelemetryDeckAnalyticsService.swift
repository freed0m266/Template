//
//  TelemetryDeckAnalyticsService.swift
//  Analytics
//
//  Created by Martin Svoboda on 03.12.2026.
//  Copyright © 2026 Freedom Martin, s.r.o. All rights reserved.
//

import Foundation
import TelemetryDeck
import TemplateCore

/// `AnalyticsServicing` over the TelemetryDeck SDK, and the one file that imports it. It lives in the app-only
/// `Analytics` framework so the SDK never reaches `TemplateCore`, the features, or an app extension.
///
/// - **No App ID, no SDK.** `AppSetup.telemetryDeckAppID` reaches the app through its Info.plist. A TEST build has
///   an empty one, and so does a production build until the app has a TelemetryDeck app of its own. With an empty
///   ID the SDK is never initialized and nothing leaves the device.
/// - **Started on activation, not at launch.** Initializing the SDK sends `TelemetryDeck.Session.started` straight
///   away, so a launch into the background must not do it — see `AnalyticsServicing.activate()`.
/// - **Test mode is the SDK's call**, which follows `DEBUG`: a production build run from Xcode reports in Test mode,
///   and only an archive reports live.
public final class TelemetryDeckAnalyticsService: AnalyticsServicing {
	/// Seam over the SDK, so the start rules are testable without TelemetryDeck and without network.
	struct Provider {
		var start: (_ appID: String) -> Void
		var send: (_ signalName: String, _ parameters: [String: String]) -> Void
	}

	/// The Info.plist key `AppSetup.telemetryDeckAppID` is written under.
	static let appIDKey = "TelemetryDeckAppID"

	private let appID: String
	private let provider: Provider
	private var isStarted = false

	// MARK: - Init

	public convenience init(bundle: Bundle = .main) {
		self.init(
			appID: bundle.object(forInfoDictionaryKey: Self.appIDKey) as? String ?? "",
			provider: .telemetryDeck
		)
	}

	init(appID: String, provider: Provider) {
		self.appID = appID
		self.provider = provider
	}

	// MARK: - Public API

	public func activate() {
		startIfNeeded()
	}

	public func report(_ event: AnalyticsEvent) {
		guard startIfNeeded() else { return }

		provider.send(event.signalName, event.parameters)
	}

	// MARK: - Private API

	/// Whether the SDK is running once this returns.
	@discardableResult
	private func startIfNeeded() -> Bool {
		guard !appID.isEmpty else { return false }
		guard !isStarted else { return true }

		provider.start(appID)
		isStarted = true
		return true
	}
}

extension TelemetryDeckAnalyticsService.Provider {
	static var telemetryDeck: Self {
		.init(
			start: { appID in
				// No salt, so the SDK hashes `identifierForVendor` with an empty one. Setting or changing a salt once the
				// app has shipped gives every install a new identifier, and the dashboard counts each as a new user.
				TelemetryDeck.initialize(config: TelemetryDeck.Config(appID: appID))
			},
			send: { signalName, parameters in
				TelemetryDeck.signal(signalName, parameters: parameters)
			}
		)
	}
}
