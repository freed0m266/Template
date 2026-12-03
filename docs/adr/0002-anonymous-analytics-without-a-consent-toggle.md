# Anonymous analytics without a consent toggle

The app sends anonymous usage signals through TelemetryDeck. The usual setup for that is a switch in Settings,
**opt-out and on by default**, with a consent store behind it.

**Decision: the app has no switch.** It relies on TelemetryDeck's reading that anonymous collection — an
identifier hashed on the device, no IDFA, no App Tracking Transparency prompt — needs no consent under GDPR or
ePrivacy. A switch earns its place in an app whose main promise is privacy, such as a keyboard; an app that makes
no such promise does not need one.

What holds regardless, and what nobody should "fix":

1. **Never content.** Names, notes, dates and values the user entered are never sent, not even hashed. The type
   enforces it, not discipline: `AnalyticsEvent` is a closed enum without a single `String` in a payload, and
   `AnalyticsEventTests` checks that every parameter value comes from a fixed list.
2. **The SDK lives in the app only.** `TelemetryDeckAnalyticsService` lives in its own `Analytics` target, which
   only the app target links. `TemplateCore` and the features know just the protocol, so an app extension never
   gets the SDK.
3. **A TEST build sends nothing.** Otherwise the first month of data would mostly measure the developer, and that
   cannot be cleaned up afterwards. Only the production build gets an App ID, so the SDK never starts in a TEST
   build at all. Test mode is left for a production build run from Xcode (`DEBUG`).

## Considered alternatives

- **An opt-out switch.** Rejected: switching off has to stop the signals the SDK sends on its own (sessions), so
  guarding `report` is not enough, and `TelemetryDeck.terminate()` has a race that needs working around. That is UI
  and state for a choice anonymous collection does not require.
- **Opt-in.** Rejected: data from a self-selected minority cannot answer how many people get through onboarding.

## Consequences

- Nothing in the app mentions analytics, so **the privacy policy is the only place that describes it** and has
  to be accurate. The same goes for the App Store privacy label ([docs/analytics.md](../analytics.md)).
- A switch can still be added later, and cheaply: a consent check in `TelemetryDeckAnalyticsService` that sets
  `analyticsDisabled` on the running SDK rather than calling `terminate()`.
