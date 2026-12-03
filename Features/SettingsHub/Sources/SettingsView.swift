//
//  SettingsView.swift
//  SettingsHub
//
//  Created by Martin Svoboda on 03.12.2026.
//  Copyright © 2026 Freedom Martin, s.r.o. All rights reserved.
//

import SwiftUI
import TemplateResources
import TemplateUI

public struct SettingsView<ViewModel: SettingsViewModeling>: View {
	typealias Texts = L10n.Settings

	@State private var viewModel: ViewModel

	public init(viewModel: ViewModel) {
		_viewModel = .init(wrappedValue: viewModel)
	}

	public var body: some View {
		Form {
			supportSection
			legalSection
			versionSection
			#if DEBUG
			developerSection
			#endif
		}
		.navigationTitle(Texts.title)
		.navigationBarTitleDisplayMode(.inline)
		.error($viewModel.error)
	}

	private var supportSection: some View {
		Section(Texts.supportHeader) {
			Button(Texts.contactSupport, action: viewModel.openSupportEmail)
		}
	}

	private var legalSection: some View {
		Section(Texts.legalHeader) {
			Button(Texts.privacyPolicy, action: viewModel.openPrivacyPolicy)
			Button(Texts.termsOfUse, action: viewModel.openTermsOfUse)
		}
	}

	private var versionSection: some View {
		Section {
			LabeledContent(Texts.version, value: viewModel.version)
		}
	}

	#if DEBUG
	/// Compiled out of a release build, like the route behind it, so there is nothing to hide at runtime. English on
	/// purpose: it never ships, so it is not localized.
	private var developerSection: some View {
		Section("Developer") {
			Button("Debug menu") {
				viewModel.navigateTo(.debugMenu)
			}
		}
	}
	#endif
}

#if DEBUG
#Preview {
	SettingsView(viewModel: SettingsViewModelMock()).inPreview()
}
#endif
