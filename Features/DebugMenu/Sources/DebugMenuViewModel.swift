//
//  DebugMenuViewModel.swift
//  DebugMenu
//
//  Created by Martin Svoboda on 03.12.2026.
//  Copyright © 2026 Freedom Martin, s.r.o. All rights reserved.
//

#if DEBUG
import Foundation
import Observation
import TemplateCore

@MainActor
public protocol DebugMenuViewModeling: Navigating {
	/// `TEST` or `PROD`: the `TUIST_ENVIRONMENT` the project was generated with.
	var environment: String { get }
	/// `1.0.0 (412)`, without the environment, which has a row of its own.
	var version: String { get }
	var bundleID: String { get }
	/// The compilation conditions of the feature flags this build carries, as `AppSetup.activeFeatureFlags` picked them.
	var featureFlags: [String] { get }
	var error: AppError? { get set }
}

@MainActor
public func debugMenuVM() -> some DebugMenuViewModeling {
	DebugMenuViewModel(dependencies: dependencies.debugMenu)
}

/// Which build this is and how it was generated, read from the build itself rather than remembered.
@Observable
final class DebugMenuViewModel: BaseViewModel, DebugMenuViewModeling {
	/// The `Info.plist` key Tuist writes the active flags into (`Tuist/…/Targets/App.swift`), the only place a running
	/// build can list them from: a compilation condition cannot be enumerated.
	static let featureFlagsKey = "FeatureFlags"

	var environment: String {
		#if TEST
		"TEST"
		#else
		"PROD"
		#endif
	}

	let version = AppVersion.number
	let bundleID = Bundle.main.bundleIdentifier ?? "—"
	let featureFlags = Bundle.main.object(forInfoDictionaryKey: featureFlagsKey) as? [String] ?? []

	var router: AppRouter { dependencies.router }

	private let dependencies: DebugMenuDependencies

	// MARK: - Init

	init(dependencies: DebugMenuDependencies) {
		self.dependencies = dependencies
		super.init()
	}
}
#endif
