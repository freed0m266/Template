import ProjectDescription

private let targetName = "TemplateCore"

public let core: Target = .target(
	name: targetName,
	destinations: [.iPhone],
	product: .framework,
	bundleId: "\(appBundleId).core",
	// `Testing/` holds the shared mocks and samples (`#if DEBUG`), which features use in their own mocks, previews
	// and tests — so it ships inside the framework rather than in a test target.
	sources: [
		"\(targetName)/Sources/**",
		"\(targetName)/Testing/**"
	],
	dependencies: [
		.target(name: resources.name),
		.external(name: "SwiftyBeaver")
	]
)

public let coreTests: Target = .target(
	name: targetName + "_Tests",
	destinations: [.iPhone],
	product: .unitTests,
	bundleId: "\(appBundleId).core.unittests",
	sources: "\(targetName)/Tests/**",
	dependencies: [
		.target(core),
		.target(name: appTargetName)
	],
	settings: .settings(base: .snapshotTestHost)
)
