//
//  Navigating.swift
//  TemplateCore
//
//  Created by Martin Svoboda on 02.12.2026.
//  Copyright © 2026 Freedom Martin, s.r.o. All rights reserved.
//

import Foundation
import Observation

/// A view model that can move the user to another screen. It names the router; the extension below does the
/// navigating, so no call site reaches into the router itself.
@MainActor
public protocol Navigating: Observable {
	var router: AppRouter { get }
}

public extension Navigating {
	func navigateTo(_ route: AppRoute) {
		router.navigateTo(route)
	}

	func navigateBack(_ count: Int = 1) {
		router.navigateBack(count)
	}

	func presentSheet(_ route: AppRoute) {
		router.presentSheet(route)
	}

	func dismissSheet(notice: AppNotice? = nil) {
		router.dismissSheet(notice: notice)
	}
}
