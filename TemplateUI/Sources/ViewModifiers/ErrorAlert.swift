//
//  ErrorAlert.swift
//  TemplateUI
//
//  Created by Martin Svoboda on 03.12.2026.
//  Copyright © 2026 Freedom Martin, s.r.o. All rights reserved.
//

import SwiftUI
import TemplateCore

public extension View {
	/// Presents `error` as an alert and clears the binding on dismiss. An alert is the whole error UI in this app —
	/// no bespoke error screens, states, or inline components.
	func error(_ error: Binding<AppError?>) -> some View {
		alert(
			error.wrappedValue?.title ?? "",
			isPresented: Binding(
				get: { error.wrappedValue != nil },
				set: {
					guard !$0 else { return }
					error.wrappedValue = nil
				}
			),
			presenting: error.wrappedValue
		) { _ in
			// The default OK button dismisses, which the binding above turns into a clear.
		} message: { presented in
			Text(presented.message)
		}
	}
}
