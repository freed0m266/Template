//
//  SettingsViewModel.swift
//  SettingsHub
//
//  Created by Martin Svoboda on 03.12.2026.
//  Copyright © 2026 Freedom Martin, s.r.o. All rights reserved.
//

import Observation
import TemplateCore
import TemplateResources
import UIKit

@MainActor
public protocol SettingsViewModeling: Navigating {
	/// The version row: `1.0.0 (412)`, and `1.0.0 (412) · TEST` in a TEST build. The mock pins it, so a snapshot does
	/// not chase the build number.
	var version: String { get }
	var error: AppError? { get set }

	/// A new mail to support in the user's mail app, the app's version and the system filled in.
	func openSupportEmail()
	func openPrivacyPolicy()
	func openTermsOfUse()
}

@MainActor
public func settingsVM() -> some SettingsViewModeling {
	SettingsViewModel(dependencies: dependencies.settings)
}

/// Everything about the app rather than its content: the way to support, the legal text, and which build this is.
@Observable
final class SettingsViewModel: BaseViewModel, SettingsViewModeling {
	let version: String

	var router: AppRouter { dependencies.router }

	/// The mail `openSupportEmail()` opens.
	var supportEmailURL: URL? {
		SettingsLinks.supportEmail(
			subject: L10n.Settings.supportEmailSubject(L10n.General.title),
			details: ["\(L10n.General.title) \(version)", system]
		)
	}

	private let dependencies: SettingsDependencies
	/// The system the app runs on, `iOS 27.2`.
	private let system: String

	// MARK: - Init

	/// `version` and `system` default to the running build and device; a test pins them.
	init(
		dependencies: SettingsDependencies,
		version: String = AppVersion.current,
		system: String = "\(UIDevice.current.systemName) \(UIDevice.current.systemVersion)"
	) {
		self.dependencies = dependencies
		self.version = version
		self.system = system
		super.init()
	}

	// MARK: - Public API

	func openSupportEmail() {
		open(supportEmailURL)
	}

	func openPrivacyPolicy() {
		open(SettingsLinks.privacyPolicy)
	}

	func openTermsOfUse() {
		open(SettingsLinks.termsOfUse)
	}

	// MARK: - Private API

	/// Hands the link to whatever handles it: Safari, the mail app.
	private func open(_ url: URL?) {
		guard let url else { return }
		UIApplication.shared.open(url)
	}
}
