import ProjectDescription

private let targetName = "Analytics"

/// The TelemetryDeck SDK, wrapped. Linked **only** into the app: the SDK-free `AnalyticsServicing` and
/// `AnalyticsEvent` live in `TemplateCore`, so neither the feature frameworks nor an app extension ever see a network
/// SDK — see ADR 0002.
public let analytics: Target = .target(
	name: targetName,
	destinations: [.iPhone],
	product: .framework,
	bundleId: "\(appBundleId).analytics",
	sources: "\(targetName)/Sources/**",
	dependencies: [
		.target(name: core.name),
		.external(name: "TelemetryDeck")
	]
)

public let analyticsTests: Target = .target(
	name: "\(targetName)_Tests",
	destinations: [.iPhone],
	product: .unitTests,
	bundleId: "\(appBundleId).analytics.unittests",
	sources: "\(targetName)/Tests/**",
	dependencies: [
		.target(name: targetName),
		.target(name: appTargetName)
	],
	settings: .settings(base: .snapshotTestHost)
)
