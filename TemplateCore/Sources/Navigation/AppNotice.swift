//
//  AppNotice.swift
//  TemplateCore
//
//  Created by Martin Svoboda on 02.12.2026.
//  Copyright © 2026 Freedom Martin, s.r.o. All rights reserved.
//

import Foundation

/// A one-shot confirmation the root shows as a toast above the whole stack, so it survives the screen that produced
/// it closing.
///
/// Carries a ready message rather than a case per event: the wording belongs to the feature that finished the work,
/// and `TemplateCore` sits below the design system, so it cannot speak in `ToastItem`s.
public struct AppNotice: Hashable, Identifiable, Sendable {
	/// Fresh per notice, so the same message posted twice is two different values — the root's timer restarts
	/// instead of the second one expiring with the first.
	public let id: UUID
	public let message: String

	public init(id: UUID = UUID(), message: String) {
		self.id = id
		self.message = message
	}
}
