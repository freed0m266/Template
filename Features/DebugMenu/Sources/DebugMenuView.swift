//
//  DebugMenuView.swift
//  DebugMenu
//
//  Created by Martin Svoboda on 03.12.2026.
//  Copyright © 2026 Freedom Martin, s.r.o. All rights reserved.
//

#if DEBUG
import SwiftUI
import TemplateUI

/// Developer tools. The whole module is compiled out of a release build, so its text is English literals: there is
/// nothing here to translate.
public struct DebugMenuView<ViewModel: DebugMenuViewModeling>: View {
	@State private var viewModel: ViewModel

	public init(viewModel: ViewModel) {
		_viewModel = .init(wrappedValue: viewModel)
	}

	public var body: some View {
		Form {
			buildSection
			featureFlagsSection
			overridesSection
		}
		.navigationTitle("Debug menu")
		.navigationBarTitleDisplayMode(.inline)
		.error($viewModel.error)
	}

	private var buildSection: some View {
		Section("Build") {
			LabeledContent("Environment", value: viewModel.environment)
			LabeledContent("Version", value: viewModel.version)
			LabeledContent("Bundle ID", value: viewModel.bundleID)
		}
	}

	private var featureFlagsSection: some View {
		Section("Feature flags") {
			if viewModel.featureFlags.isEmpty {
				Text("None")
					.foregroundStyle(.secondary)
			} else {
				ForEach(viewModel.featureFlags, id: \.self) { flag in
					Text(flag)
						.monospaced()
				}
			}
		}
	}

	/// Empty until the first switch that makes this build behave differently — a forced free plan, a replayed
	/// onboarding. Each one is a row here, stored by a `DebugOverrides` type in `TemplateCore` that is itself
	/// `#if DEBUG`, so no override can reach a release build.
	private var overridesSection: some View {
		Section("Overrides") {
			Text("None yet")
				.foregroundStyle(.secondary)
		}
	}
}

#Preview {
	DebugMenuView(viewModel: DebugMenuViewModelMock()).inPreview()
}
#endif
