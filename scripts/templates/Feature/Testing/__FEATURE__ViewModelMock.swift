//
//  __FEATURE__ViewModelMock.swift
//  __FEATURE__
//
//  Created by Martin Svoboda on __CREATED_DATE__.
//  Copyright © 2026 Freedom Martin, s.r.o. All rights reserved.
//

#if DEBUG
import Observation
import TemplateCore

@MainActor
@Observable
final class __FEATURE__ViewModelMock: __FEATURE__ViewModeling {
	/// A router of its own, so whatever a preview or a test navigates to stays with this mock.
	let router = AppRouter()
	var error: AppError?
}
#endif
