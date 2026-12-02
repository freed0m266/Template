//
//  Toast.swift
//  TemplateUI
//
//  Created by Martin Svoboda on 02.12.2026.
//  Copyright © 2026 Freedom Martin, s.r.o. All rights reserved.
//

import SwiftUI

private struct ToastModifier: ViewModifier {
	@Binding var item: ToastItem?

	func body(content: Content) -> some View {
		content
			.overlay(alignment: .top) {
				ToastView(item: $item)
			}
			.animation(.snappy, value: item)
	}
}

public extension View {
	/// Presents a toast pinned to the top safe area, driven by an optional binding. The toast has no lifetime of
	/// its own: whoever sets the binding sets it back to `nil` to dismiss it.
	func toast(_ item: Binding<ToastItem?>) -> some View {
		modifier(ToastModifier(item: item))
	}
}
