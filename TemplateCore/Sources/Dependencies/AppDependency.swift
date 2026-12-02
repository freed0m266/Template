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

	// MARK: - Navigation

	/// The one router every screen navigates through: navigation is shared state, so a second instance would be a
	/// second, invisible stack. Public because the app target binds its root view to it.
	public let router = AppRouter()
}

public nonisolated(unsafe) let dependencies = AppDependency()
