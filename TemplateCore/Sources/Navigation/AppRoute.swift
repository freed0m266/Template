//
//  AppRoute.swift
//  TemplateCore
//
//  Created by Martin Svoboda on 02.12.2026.
//  Copyright © 2026 Freedom Martin, s.r.o. All rights reserved.
//

import Foundation

/// Every screen the app can navigate to, named here rather than in the module that draws it. A feature asks for a
/// destination without importing the feature that draws it; the app target is the one place that maps a route to a
/// view.
///
/// A case arrives with the first screen that is actually pushed or presented, never ahead of it.
public enum AppRoute: Hashable, Identifiable, Sendable {
	/// Support, the legal links, and the app's version.
	case settings
	#if DEBUG
	/// What this build is and how it was generated. Conditional, so a release build has no route to a screen it does
	/// not contain — which also keeps the app's route-to-view mapping exhaustive in both builds.
	case debugMenu
	#endif

	public var id: Self { self }
}
