import Foundation

/// Developer tools, reached from Settings. Every source is `#if DEBUG`, so a release build links an empty framework
/// and has no route to it.
public let debugMenu = Feature(
	name: "DebugMenu",
	dependencies: [
		.target(name: core.name),
		.target(name: design.name),
		.target(name: resources.name)
	],
	hasTests: true,
	hasTesting: true
)
