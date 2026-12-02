import ProjectDescription

private let targetName = "TemplateUI"

public let design = Target.target(
	name: targetName,
	destinations: [.iPhone],
	product: .framework,
	bundleId: "\(appBundleId).ui",
	sources: "\(targetName)/Sources/**",
	dependencies: [
		.target(name: core.name),
		.target(name: resources.name)
	]
)

public let designTests: Target = .target(
	name: targetName + "_Tests",
	destinations: [.iPhone],
	product: .unitTests,
	bundleId: "\(appBundleId).ui.unittests",
	sources: "\(targetName)/Tests/**",
	// SnapshotTesting is intentionally *not* listed here: it is a static product and TemplateTesting
	// already links it. Linking it twice duplicates its symbols into both binaries, which is what
	// `tuist generate` warns about.
	dependencies: [
		.target(design),
		.target(testing),
		.target(name: appTargetName)
	],
	settings: .settings(base: .snapshotTestHost)
)
