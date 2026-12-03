//
//  AnalyticsEventTests.swift
//  TemplateCore_Tests
//
//  Created by Martin Svoboda on 03.12.2026.
//  Copyright © 2026 Freedom Martin, s.r.o. All rights reserved.
//

import TemplateCore
import XCTest

/// The wire contract of `AnalyticsEvent`, and the one promise it exists to keep: **no event carries text the user
/// typed.** Checked by shape rather than by example — every parameter value has to come from a fixed, app-defined
/// list, so a name, a note, or a number smuggled into a payload fails here.
///
/// A new case goes into `everyEvent` with every value its payload can take, its names into `signalNames`, its keys
/// into `parameterKeys`, and the `allCases` of the enums its values come from into `fixedLabels`.
final class AnalyticsEventTests: XCTestCase {
	// MARK: - The shape of every payload

	func testNoEventCarriesAnythingButAFixedLabel() {
		for event in Self.everyEvent {
			XCTAssertTrue(Self.isFixedSignalName(event.signalName), "\(event.signalName) is not a fixed Namespace.event")
			for (key, value) in event.parameters {
				XCTAssertTrue(Self.parameterKeys.contains(key), "\(event.signalName) sends an unexpected key \(key)")
				XCTAssertTrue(Self.fixedLabels.contains(value), "\(event.signalName) sends \(value) as \(key)")
			}
		}
	}

	/// The check above is only as good as its pattern, which has to refuse a name with anything spliced into it.
	func testTheNamePatternAcceptsOnlyNamespaceDotEvent() {
		for name in ["Onboarding.started", "Paywall.purchaseCompleted"] {
			XCTAssertTrue(Self.isFixedSignalName(name), name)
		}
		for name in ["onboarding.started", "Onboarding", "Onboarding.started.today", "Note.Buy milk", "Log.created2"] {
			XCTAssertFalse(Self.isFixedSignalName(name), name)
		}
	}

	// MARK: - Names

	/// Renaming a signal splits its history in the dashboard, so the names are pinned one by one.
	func testSignalNamesAreStable() {
		XCTAssertEqual(Self.everyEvent.map(\.signalName), Self.signalNames)
	}

	// MARK: - Helpers

	/// `Namespace.event`, both halves letters only — no room for a value spliced into the name.
	private static func isFixedSignalName(_ name: String) -> Bool {
		name.wholeMatch(of: #/[A-Z][A-Za-z]+\.[a-z][A-Za-z]+/#) != nil
	}

	// MARK: - Every event

	/// Every case, with every value its payload can take.
	private static let everyEvent: [AnalyticsEvent] = {
		let events: [AnalyticsEvent] = []
		events.forEach(remindToList)
		return events
	}()

	/// Stops compiling once a case is added, which is the reminder to add it to `everyEvent` as well — an event
	/// missing from that list would skip the shape check entirely.
	private static func remindToList(_ event: AnalyticsEvent) {
		switch event {}
	}

	/// What `everyEvent` has to send, name by name.
	private static let signalNames: [String] = []

	private static let parameterKeys: Set<String> = []

	/// Everything a parameter value may be: the raw values of the enums the payloads are built from. All of it ships
	/// in the binary; none of it can come from the keyboard.
	private static let fixedLabels: Set<String> = []
}
