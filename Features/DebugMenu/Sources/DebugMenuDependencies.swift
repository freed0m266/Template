//
//  DebugMenuDependencies.swift
//  DebugMenu
//
//  Created by Martin Svoboda on 03.12.2026.
//  Copyright © 2026 Freedom Martin, s.r.o. All rights reserved.
//

#if DEBUG
import TemplateCore

public struct DebugMenuDependencies {
	let router: AppRouter
}

extension AppDependency {
	var debugMenu: DebugMenuDependencies {
		.init(
			router: router
		)
	}
}
#endif
