# Analytics and the App Store privacy label

The app sends anonymous usage signals to [TelemetryDeck](https://telemetrydeck.com), with no consent switch — see
[ADR 0002](adr/0002-anonymous-analytics-without-a-consent-toggle.md). This file is the record of what lives outside
the code: the TelemetryDeck app, and what the App Store has to be told. The events themselves are documented where
they are defined, in `TemplateCore/Sources/Analytics/AnalyticsEvent.swift`.

## TelemetryDeck app

**None yet.** `AppSetup.telemetryDeckAppID` is empty in both environments, so no build sends anything. Once the app
has a TelemetryDeck app of its own, its App ID goes into the `.production` branch, and its name, App ID and
creation date go here.

- **A TEST build sends nothing, for good.** Its ID stays empty, and an empty ID means the SDK never starts, so the
  developer's own use never reaches the dashboard — not even its Test mode.
- **A production build leaves Test mode to the SDK**, which follows `DEBUG`: run from Xcode it reports in Test
  mode, and only an archive reports live. Checking a new signal end to end therefore means a production build run
  from Xcode (`TUIST_ENVIRONMENT=Production tuist generate`).
- The ID reaches the app through its Info.plist (`TelemetryDeckAppID`). It is not a secret — every signal carries
  it in the clear.
- **No salt is set**, so the SDK hashes `identifierForVendor` with an empty one. Setting or changing a salt once the
  app has shipped gives every install a new identifier, and the dashboard counts each as a new user.

## What is sent

- The `AnalyticsEvent` signals, whose parameters are fixed labels only — never text the user typed, a date, or a
  number the user entered. `AnalyticsEventTests` checks that shape for every case.
- What the SDK sends on its own: `TelemetryDeck.Session.started` on every launch and return to the foreground,
  `TelemetryDeck.Acquisition.newInstallDetected` on the first launch, and with every signal the app version,
  device model, OS version, language, region, and time zone — plus, as of SDK 2.14, the screen size and
  orientation, the accessibility settings (text size, bold text, reduce motion …), when the signal was sent (hour,
  weekday, week of year), whether the build runs in the simulator, TestFlight or the App Store, and this install's
  session count, session length, days used, and first session date.
- The user identifier is TelemetryDeck's SHA-256 hash of `identifierForVendor`, computed on the device.

Nothing is sent from a test run or a SwiftUI preview (`AnalyticsRuntime`), and nothing is sent before the app first
becomes active — a launch into the background never counts as a session.

## Reporting an event

The view model that saw the action reports it. Its feature takes `let analytics: AnalyticsServicing` in its
`<Feature>Dependencies`, wired from `AppDependency.analytics` like the router; that property is main-actor
isolated, so the `var <feature>` that wires it becomes `@MainActor` too. A new case spells its name in
`signalName` (`Namespace.event`) and its payload in `parameters`, and goes into the lists in `AnalyticsEventTests`.

Until `AnalyticsEvent` has its first case, every function that takes one warns "will never be executed", like
those taking an `AppRoute`.

## Privacy label

The answers for the **App Privacy** section of App Store Connect. They have to match
`Template/Resources/PrivacyInfo.xcprivacy`, and both have to match the code — the label is written from what is
sent, not from what was meant. They hold from the first release, App ID or not: the SDK's own manifest ships in
the app and declares the same two types.

**Data Used to Track You:** none. No IDFA, no App Tracking Transparency prompt.

**Data Not Linked to You:**

| Category | Data type | Purpose | Source |
| --- | --- | --- | --- |
| Usage Data | Product Interaction | Analytics | Every signal above, the SDK's own included |
| Identifiers | Device ID | Analytics | The hashed `identifierForVendor`; the SDK's own manifest declares it too |

Everything else is **not collected** — User Content above all. A signal that names a purchased product adds
Purchases → Purchase History; one that carries a failure reason adds Diagnostics → Other Diagnostic Data.

**Update this table in the same change** that adds an `AnalyticsEvent` case, a parameter, or another SDK that sends
anything. The same change updates the privacy manifest and `fastlane/asc-config/privacy-labels.yaml`; the answers
entered in App Store Connect and the privacy policy at the URL in `fastlane/metadata/en-US/privacy_url.txt` follow
with the next release.
