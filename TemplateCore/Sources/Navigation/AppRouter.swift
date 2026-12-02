//
//  AppRouter.swift
//  TemplateCore
//
//  Created by Martin Svoboda on 02.12.2026.
//  Copyright © 2026 Freedom Martin, s.r.o. All rights reserved.
//

import Foundation
import Observation

/// Holds app-level navigation state, so a view model can move the user to another screen without the presenting
/// view passing closures down and without feature modules depending on each other.
///
/// Only as wide as the app navigates: the pushed stack, one modal route, and the confirmation a finished piece of
/// work leaves behind.
@MainActor
@Observable
public final class AppRouter {
	/// The pushed navigation stack above the root screen. Settable so the root can bind it and a swipe back or a
	/// navigation-bar tap stays in sync.
	public var path: [AppRoute] = []

	/// The modal route on screen, or `nil` when none is. Settable so the presenting view can bind it and an
	/// interactive swipe-down stays in sync.
	public var sheet: AppRoute?

	/// Set when something the user should see confirmed has finished. The root shows it as a toast and clears it
	/// once the toast has been up long enough.
	public var notice: AppNotice?

	// MARK: - Init

	/// `nonisolated` so the `AppDependency` singleton can be built off the main actor. Every property starts out
	/// empty.
	public nonisolated init() {}

	// MARK: - Public API

	public func navigateTo(_ route: AppRoute) {
		path.append(route)
	}

	/// Pops `count` screens, or the whole stack when it is shorter — asking for more than is there is a "go back to
	/// the root" the caller couldn't count, not a reason to trap.
	public func navigateBack(_ count: Int = 1) {
		path.removeLast(min(max(count, 0), path.count))
	}

	public func presentSheet(_ route: AppRoute) {
		sheet = route
	}

	/// Closes the modal. Pass a `notice` when the user completed something worth confirming — it outlives the
	/// dismissal, so the toast lands on the screen underneath rather than on the disappearing modal. Without one, a
	/// notice already on screen stays up.
	public func dismissSheet(notice: AppNotice? = nil) {
		sheet = nil
		if let notice {
			self.notice = notice
		}
	}
}
