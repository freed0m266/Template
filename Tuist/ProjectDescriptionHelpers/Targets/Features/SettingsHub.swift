import Foundation

/// The Settings screen: support, the legal links, the version, and in a DEBUG build the way to the debug menu.
///
/// **Not `Settings`**: iOS 27 ships a private `Settings.framework`, and a module of that name crashes every SwiftUI
/// preview — see "Never name a module after an Apple framework" in `CLAUDE.md`.
public let settingsHub = Feature(
	name: "SettingsHub",
	dependencies: [
		.target(name: core.name),
		.target(name: design.name),
		.target(name: resources.name)
	],
	hasTests: true,
	hasTesting: true
)
