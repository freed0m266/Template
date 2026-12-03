//
//  AppDependency.swift
//  TemplateCore
//
//  Created by Martin Svoboda on 26.04.2026.
//  Copyright © 2026 Freedom Martin, s.r.o. All rights reserved.
//

import Foundation

public final class AppDependency {

	// MARK: - Services

	let networkService: NetworkServicing = NetworkService()

	// MARK: - Analytics

	/// Stored and settable rather than a factory: the TelemetryDeck implementation lives in the app-only `Analytics`
	/// framework, which this module cannot see, so the app installs it at launch. Until then — and in every unit test,
	/// which builds its view models from mocks anyway — nothing is sent.
	///
	/// `lazy` because a main-actor default value cannot be built by this container's nonisolated initializer.
	@MainActor public lazy var analytics: AnalyticsServicing = NoopAnalyticsService()

	// MARK: - Navigation

	/// The one router every screen navigates through: navigation is shared state, so a second instance would be a
	/// second, invisible stack. Public because the app target binds its root view to it.
	public let router = AppRouter()

	// MARK: - Init

	/// Written out because the synthesized one would be main-actor isolated by `analytics`, while the global
	/// container is built off the main actor.
	init() {}
}

public nonisolated(unsafe) let dependencies = AppDependency()
