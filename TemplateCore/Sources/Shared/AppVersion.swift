//
//  AppVersion.swift
//  TemplateCore
//
//  Created by Martin Svoboda on 03.12.2026.
//  Copyright © 2026 Freedom Martin, s.r.o. All rights reserved.
//

import Foundation

/// The build the user is running. Both numbers come from the built `Info.plist`, where the `SetVersions` build phase
/// writes them, so this reads what an App Store submission carries rather than anything checked in.
public enum AppVersion {
	/// The version as the user is shown it: `1.0.0 (412)`, and `1.0.0 (412) · TEST` in a TEST build. The TEST build
	/// installs beside the production one (see ADR 0001), and a bug report has to say which of the two it came from.
	public static var current: String {
		#if TEST
		"\(number) · TEST"
		#else
		number
		#endif
	}

	/// Marketing version and build, `1.0.0 (412)`, without the environment.
	public static var number: String {
		"\(string(forKey: "CFBundleShortVersionString")) (\(string(forKey: "CFBundleVersion")))"
	}

	// MARK: - Private API

	private static func string(forKey key: String) -> String {
		Bundle.main.object(forInfoDictionaryKey: key) as? String ?? "—"
	}
}
