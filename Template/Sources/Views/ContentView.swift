//
//  ContentView.swift
//  Template
//
//  Created by Martin Svoboda on 26.04.2026.
//  Copyright © 2026 Freedom Martin, s.r.o. All rights reserved.
//

import SwiftUI
import TemplateCore
import TemplateResources
import TemplateUI

/// The one place that maps an `AppRoute` to a view. Feature modules ask the router for a destination and stay
/// independent of each other; only the app links them all.
struct ContentView: View {
	/// How long a confirmation toast stays up. `ToastView` has no lifetime of its own — whoever shows it clears it.
	private static let noticeDuration: Duration = .seconds(2)

	/// Not `@State`: the router is shared app state owned by `AppDependency`, this view only binds to it.
	@Bindable private var router = dependencies.router

	private var toast: Binding<ToastItem?> {
		Binding(
			get: { router.notice.map { .success($0.message) } },
			set: { item in
				guard item == nil else { return }
				router.notice = nil
			}
		)
	}

	var body: some View {
		NavigationStack(path: $router.path) {
			Text(L10n.General.title)
				.navigationDestination(for: AppRoute.self, destination: destination)
		}
		.softTopScrollEdge()
		.sheet(item: $router.sheet) { route in
			NavigationStack {
				destination(route)
			}
			.softTopScrollEdge()
		}
		.toast(toast)
		.task(id: router.notice) {
			guard router.notice != nil else { return }
			do {
				try await Task.sleep(for: Self.noticeDuration)
			} catch {
				// A newer notice replaced this one and cancelled the wait — clearing now would wipe the toast that
				// just arrived. The task started for the new notice owns the clear.
				return
			}
			router.notice = nil
		}
	}

	/// Every route in one mapping, pushed or presented alike: a route is only ever shown one way, so splitting this
	/// per presentation style would only cost the compiler's exhaustiveness check.
	@ViewBuilder
	private func destination(_ route: AppRoute) -> some View {
		switch route {
		// Swift refuses a switch with no case, and `AppRoute` starts with none. `@unknown default` compiles without
		// one and still warns about a route left unmapped; delete it once `AppRoute` has a case, so an unmapped
		// route is an error rather than a warning and an empty screen.
		@unknown default:
			EmptyView()
		}
	}
}

#if DEBUG
#Preview {
	ContentView()
}
#endif
