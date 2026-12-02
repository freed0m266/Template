/// A capability that is in the code but switched on per environment at `tuist generate` time, independent of
/// the environment's own identifiers. Each active flag becomes a Swift active-compilation condition named by
/// its `compilationCondition`, so runtime code gates on `#if NOTIFICATIONS` the same way it gates on `#if TEST`.
///
/// A flag gates **entry points** — the screen section that shows the feature, the service start that sets it
/// going — never the domain code behind them, so that code keeps compiling and being tested in every
/// environment. Which flags a build gets is decided in `AppSetup.activeFeatureFlags`.
///
/// A flag is temporary: once its feature ships in production, delete the case and every `#if` that names it.
///
/// No flags at all is the normal state between features, so the enum must compile without a single case. That
/// is why it has no `String` raw type (an enum with no cases cannot declare one): a new flag adds its case here
/// and its condition to the switch in `compilationCondition`.
public enum FeatureFlag: CaseIterable, Sendable {
	/// The Swift active-compilation condition the flag becomes — upper case, like `TEST` and `PROD`.
	var compilationCondition: String {
		switch self {}
	}
}
