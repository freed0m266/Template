import ProjectDescription

/// The app target, its product and its executable share this name. Test targets reach the app through it (they run
/// hosted in it, see `SettingsDictionary.snapshotTestHost`), never through `app` itself: `app` depends on every
/// feature, so a feature naming `app` would initialize in a cycle.
let appTargetName = "Template"
private let setup = AppSetup.current

/// Reverse-DNS prefix for framework and test target bundle IDs. Environment-agnostic on purpose:
/// embedded frameworks don't install separately, so they keep a stable ID across TEST/PROD. Only the
/// app target takes the `.test` suffix (see `AppSetup`), via `setup.bundleID`.
let appBundleId = setup.moduleBundleIDPrefix

public let app: Target = .target(
	name: appTargetName,
	destinations: [.iPhone],
	product: .app,
	bundleId: setup.bundleID,
	infoPlist: .extendingDefault(with: [
		"CFBundleDisplayName": .string(setup.appName),
		// The build's active flags, for the debug menu to list (`DebugMenuViewModel.featureFlagsKey`): a compilation
		// condition cannot be enumerated at runtime. For display only — code gates on the condition itself.
		"FeatureFlags": .array(setup.activeFeatureFlags.map { .string($0.compilationCondition) }),
		// Export compliance: only the encryption built into iOS (HTTPS, Data Protection). With the key in the binary
		// App Store Connect stops asking for every build; fastlane/asc-config/encryption.yaml says the same.
		"ITSAppUsesNonExemptEncryption": false,
		"TelemetryDeckAppID": .string(setup.telemetryDeckAppID),
		"UILaunchScreen": [
			"UIColorName": "BackgroundColor",
		],
		"UIApplicationSceneManifest": [
			"UIApplicationSupportsMultipleScenes": false,
			"UISceneConfigurations": .dictionary([:]),
		],
	]),
	sources: ["\(appTargetName)/Sources/**"],
	resources: ["\(appTargetName)/Resources/**"],
	scripts: [
		.swiftlint,
		.setVersions
	],
	dependencies: [
		.target(analytics),
		.target(core),
		.target(debugMenu),
		.target(design),
		.target(resources),
		.target(settingsHub)
	],
	settings: .settings(
		base: [
			"ASSETCATALOG_COMPILER_APPICON_NAME": .string(setup.appIconName),
			// No accent colour asset: controls take the system tint. Tuist names `AccentColor` by default, and
			// actool warns about a name with no asset behind it.
			"ASSETCATALOG_COMPILER_GLOBAL_ACCENT_COLOR_NAME": "",
		]
	)
)
