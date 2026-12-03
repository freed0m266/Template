//
//  SettingsViewModelMock.swift
//  SettingsHub
//
//  Created by Martin Svoboda on 03.12.2026.
//  Copyright © 2026 Freedom Martin, s.r.o. All rights reserved.
//

#if DEBUG
import Observation
import TemplateCore

@MainActor
@Observable
final class SettingsViewModelMock: SettingsViewModeling {
	/// A router of its own, so whatever a preview or a test navigates to stays with this mock.
	let router = AppRouter()
	/// Pinned, not read from the bundle: the build number moves with every commit, and the reference PNG would move
	/// with it.
	var version = "1.0.0 (412) · TEST"
	var error: AppError?

	func openSupportEmail() {}
	func openPrivacyPolicy() {}
	func openTermsOfUse() {}
}
#endif
