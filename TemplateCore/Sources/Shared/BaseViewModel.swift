//
//  BaseViewModel.swift
//  TemplateCore
//
//  Created by Martin Svoboda on 26.04.2026.
//  Copyright © 2026 Freedom Martin, s.r.o. All rights reserved.
//

import Foundation
import Observation
import os.log

@MainActor
@Observable
open class BaseViewModel {
	public var isLoading = false
	public var error: AppError?
	
	// MARK: - Init
	
	public init() {
		os_log("🧠 👶 %@", log: Self.lifecycleLog(), type: .info, "\(self)")
	}
	
	// MARK: - Deinit
	
	deinit {
		os_log("🧠 ⚰️ %@", log: Self.lifecycleLog(), type: .info, "\(self)")
	}
	
	// MARK: - Public API
	
	/// The single funnel from any thrown error to something presentable. Always log the raw error — the
	/// user-facing text is deliberately lossy in PROD, the log is not.
	public func showError(_ error: Error) {
		Logger.error(error)
		self.error = AppError(error)
	}
	
	// MARK: - Private API
	
	private nonisolated static func lifecycleLog() -> OSLog {
		OSLog(subsystem: Bundle.main.bundleIdentifier ?? "-", category: "Lifecycle")
	}
}
