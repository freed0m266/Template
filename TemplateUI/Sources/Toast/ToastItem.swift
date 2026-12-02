//
//  ToastItem.swift
//  TemplateUI
//
//  Created by Martin Svoboda on 02.12.2026.
//  Copyright © 2026 Freedom Martin, s.r.o. All rights reserved.
//

import Foundation

public struct ToastItem: Equatable, Sendable {
	public let text: String
	public let type: ToastType

	public init(text: String, type: ToastType) {
		self.text = text
		self.type = type
	}
}

public extension ToastItem {
	enum ToastType: Sendable {
		case success
		case fail
	}

	static func success(_ message: String) -> ToastItem {
		.init(text: message, type: .success)
	}

	static func failure(_ message: String) -> ToastItem {
		.init(text: message, type: .fail)
	}
}
