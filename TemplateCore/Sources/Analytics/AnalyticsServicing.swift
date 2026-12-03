//
//  AnalyticsServicing.swift
//  TemplateCore
//
//  Created by Martin Svoboda on 03.12.2026.
//  Copyright © 2026 Freedom Martin, s.r.o. All rights reserved.
//

import Foundation

/// Where the app sends its anonymous usage signals. **Never content**: what can be sent is exactly what
/// `AnalyticsEvent` can spell, and no case of it carries text the user typed.
///
/// The TelemetryDeck implementation lives in the app-only `Analytics` framework, so this protocol is all
/// `TemplateCore` and the features ever see — and all an app extension would ever link. There is no consent switch
/// to consult: collection is anonymous, and the app deliberately has none — see
/// [ADR 0002](../../../docs/adr/0002-anonymous-analytics-without-a-consent-toggle.md).
///
/// `@MainActor` because every signal starts at something a view model saw, and the one instance is shared app state.
@MainActor
public protocol AnalyticsServicing: AnyObject {
	/// Starts the SDK, which from then on reports a session of its own on every launch and every return to the
	/// foreground. Called when the app first becomes active rather than at launch, so a launch into the background
	/// never counts as a session. Idempotent.
	func activate()

	/// Sends one event, starting the SDK first if `activate()` has not run yet.
	func report(_ event: AnalyticsEvent)
}

/// Sends nothing. What `AppDependency` holds until the app installs the real service, and what the app installs
/// instead under XCTest and in SwiftUI previews: the test bundles run hosted in the app, and a test run is not usage.
public final class NoopAnalyticsService: AnalyticsServicing {
	public init() {}

	public func activate() {}

	public func report(_ event: AnalyticsEvent) {}
}
