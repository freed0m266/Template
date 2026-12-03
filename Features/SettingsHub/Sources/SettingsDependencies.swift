//
//  SettingsDependencies.swift
//  SettingsHub
//
//  Created by Martin Svoboda on 03.12.2026.
//  Copyright © 2026 Freedom Martin, s.r.o. All rights reserved.
//

import TemplateCore

public struct SettingsDependencies {
	let router: AppRouter
}

extension AppDependency {
	var settings: SettingsDependencies {
		.init(
			router: router
		)
	}
}
