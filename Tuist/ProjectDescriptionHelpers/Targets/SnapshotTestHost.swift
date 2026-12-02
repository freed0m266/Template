import ProjectDescription

public extension SettingsDictionary {
	/// Hosts a unit-test bundle inside the app so snapshot tests can render with
	/// `drawHierarchyInKeyWindow: true`.
	///
	/// Liquid Glass controls are `UIVisualEffectView`s: they sample whatever is *behind* them. Rendered
	/// offscreen — which is what a test bundle with no host does — there is no backdrop to sample and the
	/// control comes out blank or black. Drawing through a real key window fixes that, and a key window
	/// only exists when the tests run inside a host application.
	///
	/// Every test target takes it, logic-only ones included, so all tests run the same way. A target that
	/// takes it also depends on the app (`.target(name: appTargetName)`): the bundle links against the app
	/// binary, and without the dependency nothing builds the app first and the link fails with "not found".
	static var snapshotTestHost: SettingsDictionary {
		[
			"BUNDLE_LOADER": "$(TEST_HOST)",
			"TEST_HOST": "$(BUILT_PRODUCTS_DIR)/\(appTargetName).app/\(appTargetName)"
		]
	}
}
