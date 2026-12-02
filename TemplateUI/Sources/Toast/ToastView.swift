//
//  ToastView.swift
//  TemplateUI
//
//  Created by Martin Svoboda on 02.12.2026.
//  Copyright © 2026 Freedom Martin, s.r.o. All rights reserved.
//

import SwiftUI

/// A short message in a capsule, in the system's own colours: a plain background that follows the appearance, and
/// the semantic green or red for the outcome.
public struct ToastView: View {
	@Binding var item: ToastItem?

	public init(item: Binding<ToastItem?>) {
		_item = item
	}

	public var body: some View {
		if let item {
			HStack(spacing: 12) {
				icon(for: item.type)

				Text(item.text)
					.font(.subheadline.weight(.medium))
					.foregroundStyle(.primary)
					.lineLimit(3)
					.multilineTextAlignment(.center)
			}
			.padding(16)
			.background(Color(.secondarySystemBackground), in: .capsule)
			.shadow(color: .black.opacity(0.16), radius: 6, x: 0, y: 2)
			.zIndex(1)
			.transition(.move(edge: .top).combined(with: .opacity))
			.padding(.horizontal, 24)
			// Room to slide out of: without it the toast fades at the safe area's edge instead of leaving upwards.
			.padding(.bottom, 64)
		}
	}

	@ViewBuilder
	private func icon(for type: ToastItem.ToastType) -> some View {
		switch type {
		case .success:
			Icon.checkmarkCircleFill
				.size(20)
				.foregroundStyle(.green)
		case .fail:
			Icon.xmarkCircleFill
				.size(20)
				.foregroundStyle(.red)
		}
	}
}

#if DEBUG
#Preview {
	VStack(spacing: 40) {
		ToastView(item: .constant(.success("Success message")))

		ToastView(item: .constant(.failure("Unknown error")))
	}
	.padding(40)
}
#endif
