//
//  AppError.swift
//  TemplateCore
//
//  Created by Martin Svoboda on 03.12.2026.
//  Copyright © 2026 Freedom Martin, s.r.o. All rights reserved.
//

import Foundation
import TemplateResources

/// The single error type the UI ever presents. Anything thrown anywhere in the app funnels through
/// `AppError.init(_:)`, which sorts it into one of two kinds:
///
/// - `.userFacing` — the user did something correctable. The message is deliberate, localized, and shown
///   identically in TEST and PROD.
/// - `.unexpected` — a defect or an environment failure the user can't act on. PROD shows one generic sentence;
///   TEST appends the underlying description so a failure is diagnosable without a debugger.
///
/// This is intentionally the *only* error enum in the app. Layers keep throwing their own precise types; they
/// just declare which of their cases are worth showing by conforming to `UserFacingError`.
public enum AppError: Error {
	case userFacing(message: String)
	case unexpected(underlying: Error)

	// MARK: - Init

	/// Wraps any error. Already-wrapped errors pass through unchanged so a rethrow can't nest them.
	public init(_ error: Error) {
		switch error {
		case let appError as AppError:
			self = appError
		case let userFacing as UserFacingError:
			if let message = userFacing.userMessage {
				self = .userFacing(message: message)
			} else {
				self = .unexpected(underlying: error)
			}
		default:
			self = .unexpected(underlying: error)
		}
	}

	// MARK: - Public API

	public var title: String {
		L10n.Error.defaultTitle
	}

	public var message: String {
		switch self {
		case let .userFacing(message):
			return message
		case let .unexpected(underlying):
			#if TEST
			// The TEST build is the daily driver (see ADR 0001), so it must say what actually broke.
			return "\(L10n.Error.defaultMessage)\n\n\(Self.diagnosticDescription(of: underlying))"
			#else
			return L10n.Error.defaultMessage
			#endif
		}
	}

	// MARK: - Private API

	/// `localizedDescription` on a plain Swift `Error` collapses to "The operation couldn't be completed", which
	/// hides the case name. Reflecting the value keeps the case (and any payload) readable.
	private static func diagnosticDescription(of error: Error) -> String {
		let type = String(describing: Swift.type(of: error))
		if let localized = error as? LocalizedError, let reason = localized.errorDescription {
			return "\(type): \(reason)"
		}
		return "\(type).\(String(describing: error))"
	}
}

/// Opt-in for error types that have something worth saying to the user. Returning `nil` for a case means "this one
/// is a defect, not a message" — it lands in `.unexpected` and stays generic in PROD.
///
/// Conform existing error enums to this instead of inventing a new enum per layer.
public protocol UserFacingError: Error {
	var userMessage: String? { get }
}
