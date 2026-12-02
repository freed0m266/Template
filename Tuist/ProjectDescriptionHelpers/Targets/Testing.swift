import ProjectDescription

private let targetName = "TemplateTesting"

public let testing: Target = .target(
	name: targetName,
	destinations: [.iPhone],
	product: .framework,
	bundleId: "\(appBundleId).testing",
	sources: "\(targetName)/Tests/**",
	dependencies: [
		.xctest,
		// `AssertSnapshot` turns off the design system's `\.animationsEnabled` switch, so it has to see it.
		.target(name: design.name),
		.external(name: "SnapshotTesting")
	]
)
