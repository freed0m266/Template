//
//  __FEATURE__Dependencies.swift
//  __FEATURE__
//
//  Created by Martin Svoboda on __CREATED_DATE__.
//  Copyright © 2026 Freedom Martin, s.r.o. All rights reserved.
//

import TemplateCore

public struct __FEATURE__Dependencies {
	let router: AppRouter
}

extension AppDependency {
	var __feature__: __FEATURE__Dependencies {
		.init(
			router: router
		)
	}
}
