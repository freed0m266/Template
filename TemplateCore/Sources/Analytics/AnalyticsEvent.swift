//
//  AnalyticsEvent.swift
//  TemplateCore
//
//  Created by Martin Svoboda on 03.12.2026.
//  Copyright © 2026 Freedom Martin, s.r.o. All rights reserved.
//

import Foundation

/// Every anonymous signal the app sends. A closed enum rather than a name and a dictionary, so "never content" is a
/// property of the type: no case takes a `String`, and every parameter value is a fixed label or the raw value of a
/// fixed `CaseIterable` enum. `AnalyticsEventTests` pins the names and checks that shape.
///
/// A case arrives with the view model that first reports it, never ahead of it — no cases is the starting state.
/// That is why there is no raw type: an enum with no cases cannot declare one, and a case with a payload could not
/// have one anyway. A new case spells its name in `signalName` and its payload in `parameters`.
///
/// **Launches, first launches, and the app version are not here** — TelemetryDeck sends them itself:
/// `TelemetryDeck.Session.started` on every launch and return to the foreground,
/// `TelemetryDeck.Acquisition.newInstallDetected` on the first one, and the version with every signal.
///
/// Adding a case or a parameter can change what the App Store privacy label has to say — see
/// [docs/analytics.md](../../../docs/analytics.md).
public enum AnalyticsEvent: Equatable, Sendable {
	/// `Namespace.event`, such as `Onboarding.started`. **A wire contract**, and so are the values `parameters`
	/// sends: renaming either splits one line in the dashboard into two that nothing joins back up.
	public var signalName: String {
		switch self {}
	}

	/// Fixed labels only — a `Bool` spelled as two words, or the raw value of a `CaseIterable` enum. Never a name, a
	/// note, a date, or a number the user entered, not even hashed.
	public var parameters: [String: String] {
		switch self {}
	}
}
