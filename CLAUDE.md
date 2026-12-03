# Template

@~/.claude/indie-apps.md

<!-- template-description -->
iOS app template with a modular SwiftUI architecture, managed with Tuist. Clone it, run `./setup.sh
<ProjectName>`, and you have a signed-and-generatable modular app skeleton to build a real product on.

This file is the whole project guide. It is loaded into every session automatically — do not re-read
it, and do not go looking for a second guide. `AGENTS.md` is a symlink to this file so Codex reads the
same text.

<!-- template-only:start -->
## Writing Docs In This Repo

Everything here is inherited verbatim by every project generated from it, so prose has to survive
`setup.sh`. Two rules:

- **Never write "the template" in a sentence that should survive.** `rename_project.sh` leaves the
  English word alone (it only rewrites dotted/slashed identifiers like `com.acme.template`), so such a
  sentence reaches the new project claiming the project is a template. Write rename-neutral prose
  instead — "the project follows MVVM", not "the template follows MVVM". Referring to the *feature*
  template under `scripts/templates/` is fine: it still exists after bootstrap.
- **Wrap bootstrap-only passages in markers.** `scripts/finalize_docs.sh` strips them once the rename
  is done, so nothing describing `setup.sh` or the clone step is left behind. Two HTML comments, both
  invisible in rendered Markdown — see the raw source of this very section for the exact spelling:
  - `template-only:start` … `template-only:end` — the block and its markers are deleted, along with
    any blank lines trailing it. Use it for whole sections, like README's "Quick start".
  - `template-description` — the marker and the paragraph *directly below it, up to the first blank
    line*, become a one-line TODO naming the new project. Text after that blank line survives.
    `README.md` and this file each carry one.

`setup.sh` prints every surviving mention of "template" at the end of a bootstrap, so a missed one
shows up while there is still someone watching.

Tasks `02` and up in `tasks/` maintain the template itself: `finalize_docs.sh` deletes them during the
bootstrap and keeps only `01-example-task.md`, so their rows in `tasks/README.md` belong in a
`template-only` block.

Both bootstrap scripts read `ROOT_DIR` from their own location, and `setup.sh` moves them to the repo
root before running them — that is why they operate on the whole project and not on `scripts/`.
Their `find` uses `-type f`, so a symlinked `AGENTS.md` is skipped rather than replaced by a regular
file: the rename and finalize passes reach this file's content exactly once.
<!-- template-only:end -->

## When to read what

Everything else is read on demand. Each trigger below is an observable event, not a topic:

| Trigger | Read |
| --- | --- |
| Naming a new domain type, property, or concept | `CONTEXT.md` — the glossary, including terms deliberately avoided; the `grill-with-docs` skill creates it |
| Deciding whether a capability belongs in the product, or writing a new `tasks/` file | `VISION.md` — goals, non-goals, deferred risks; the Claude-side `make-vision` skill creates it |
| About to deviate from a rule below, or a rule here looks arbitrary | [docs/adr/](docs/adr/) — the *why* behind non-obvious decisions |
| The user names a task number without invoking `/task` | `tasks/<NN>-*.md` — Scope and Mimo scope are binding |
| Adding or changing an `AnalyticsEvent`, the TelemetryDeck App ID, or any SDK that sends data | [docs/analytics.md](docs/analytics.md) — the privacy label and manifest that change in the same diff |
| Preparing a release or changing `fastlane/` | `fastlane/asc-config/README.md` — what each file feeds in App Store Connect, the `[TODO: …]` placeholders |

Never trust a directory listing written in prose — including in `README.md`. Run `ls`.

## Where code goes

- `Template` — `@main`, `AppDelegate` (logger setup), top-level views. The only place a route maps to
  a view.
- `TemplateCore` — `AppDependency`, navigation (`AppRouter`, `AppRoute`), `BaseViewModel`, `AppError`,
  `Logger`, Foundation extensions, `NetworkService`. Anything two features would otherwise duplicate.
- `TemplateUI` — the design system, the toast and the error alert included. A component that knows no
  domain belongs here from its first use, never in a feature (see Views).
- `TemplateResources` — `Localizable.strings` and the generated `L10n` alias.
- `TemplateTesting` — `AssertSnapshot` and other test helpers.
- `Analytics` — the TelemetryDeck SDK behind `AnalyticsServicing`, linked into the app and nothing else. Events
  are the closed `AnalyticsEvent` enum in `TemplateCore`, reported by the view model that saw the action, and
  **never carry text the user typed** — see [ADR 0002](docs/adr/0002-anonymous-analytics-without-a-consent-toggle.md).
- `Features/<Name>` — one screen's worth of feature framework. Features never import each other.

## Build and generation

Regenerate the Xcode project after target, resource, or package changes:

```bash
tuist generate
```

Two Tuist environments select the bundle ID, home-screen display name, and app icon. The default is
`Testing` — a sandboxed `.test` build (`Template TEST`, recolored `AppIcon-test`) that installs
alongside a production build. **A production archive MUST regenerate with the env-var first:**

```bash
TUIST_ENVIRONMENT=Production tuist generate
```

Without that prefix, `tuist generate` bakes `.test` identifiers into the workspace and any archive from
it is a TEST build. The environment resolves at generate time, not at `xcodebuild` time. See
[ADR 0001](docs/adr/0001-tuist-environments-default-testing.md).

**An archive also needs a `vX.Y.Z` tag on HEAD.** `BuildPhases/SetVersions.sh` takes the marketing version from
that tag and the build number from the commit count, and fails an archive of an untagged HEAD. A release goes
through `/release-asc <X.Y.Z>`, a Claude-side command that tags, archives and fills App Store Connect from
`fastlane/`. Codex has no counterpart, so a release never runs from Codex.

**A required-reason API is declared by the module that calls it.** `Template/Resources/PrivacyInfo.xcprivacy` is
the app's privacy manifest. A framework that calls `UserDefaults` or another required-reason API gets its own
`<Module>/Resources/PrivacyInfo.xcprivacy` with only the reasons it uses (`CA92.1` for its own defaults) and a
`resources:` glob in its target. Anything new that sends data off the device updates the app's manifest and
`fastlane/asc-config/privacy-labels.yaml` in the same change.

**After creating any new `.swift` file, run `tuist generate` before building or testing.** Target
sources are globs expanded at generation time, so a brand-new file is not in the project until you
regenerate — and `xcodebuild test` then **passes while silently skipping it**. A new test "going green"
can mean it never compiled. The tell is a linked target failing with `cannot find 'X' in scope` while
the framework's own tests pass.

**Never name a module after an Apple framework — private ones included.** Check the simulator runtime's
`System/Library/Frameworks` and `System/Library/PrivateFrameworks` first. Xcode starts previews (and
Run) with `DYLD_FRAMEWORK_PATH` on the build products, so dyld hands a same-named framework of ours to
system code that asks for its own: iOS 27's private `Settings.framework` crashed every SwiftUI preview
that way (`Expected @rpath/Settings.framework/Settings to be a pseudodylib`). A settings screen's module
is therefore `SettingsHub`, while the screen itself stays *Settings*.

Build the app:

```bash
xcodebuild -workspace Template.xcworkspace -scheme Template -destination 'generic/platform=iOS Simulator' build
```

Run focused test schemes through the **workspace**, not the project — the `.xcodeproj` alone does not
link the SPM package projects (SwiftyBeaver, SnapshotTesting), so a `-project` run fails with
`Unable to find module dependency`. Run them on the project's own simulator, which `scripts/snapshots.sh`
creates; snapshot classes go through that script instead (see Tests and snapshots):

```bash
xcodebuild test -workspace Template.xcworkspace -scheme <Target>_Tests -destination 'platform=iOS Simulator,OS=27.2,name=Template iPhone 18 Pro Max' -collect-test-diagnostics never
```

Always pass `-collect-test-diagnostics never` to CLI test runs. Without it, every failing run makes
`xcodebuild` wait on simulator diagnostics for 20+ minutes after the tests themselves finish.

SwiftLint runs through a build phase via Mint. Keep code lint-clean instead of bypassing it.

## Architecture

```
View → ViewModel → UseCase → Repository → Service (API)
```

- Every ViewModel, UseCase, Repository, and Service is backed by a protocol (protocol-first).
- Protocols are named `<Name>...ing` — `ExampleViewModeling`, `ExampleUseCasing`.
- Dependencies are injected via the global `AppDependency` container
  (`nonisolated(unsafe) let dependencies`).
- Shared framework types are `public`; implementations stay `internal` unless a public surface is
  required.
- Prefer small, explicit types over broad abstractions. Add a protocol where the architecture needs
  testability or a module boundary, not as decoration.

## Dependency wiring

Every UseCase gets a factory method on `AppDependency`, declared in the feature's own
`<Feature>Dependencies.swift` (a feature's `*UseCasing` protocol is `internal`, so it cannot live in
the core framework). The `var <feature>: <Feature>Dependencies` computed property then wires everything
as a **flat list of factory calls** — never an inline
`ExampleUseCase(repository:calculator:)` construction inside the `.init(...)`. One shape at every
wiring site.

## Feature pattern

```text
Features/<Name>/
  Sources/
    <Name>View.swift
    <Name>ViewModel.swift
    <Name>Dependencies.swift   # the router and every other collaborator
  Testing/
    <Name>ViewModelMock.swift
  Tests/
    <Name>Snapshots.swift
```

- `@MainActor public protocol <Name>ViewModeling: Navigating` (see Navigation).
- Concrete view models use `@Observable`, inherit `BaseViewModel`, and are `internal` unless a public
  surface is required.
- Views are generic over the protocol: `struct FeatureView<ViewModel: FeatureViewModeling>: View`.
- Views hold state with `@State private var viewModel`; use `@Bindable` when bindings are needed.
- Factory functions are public and main-actor isolated: `public func featureVM() -> some FeatureViewModeling`.
- Mocks live in `Features/<Name>/Testing/`, wrapped in `#if DEBUG`, and power previews and snapshots.
- UseCase entry points are always `execute(...)`.

Scaffold a new feature with `./scripts/new_feature.sh FeatureName` — it copies the isolated
`scripts/templates/Feature` template, adds the feature to `Project.swift` and the app's dependencies in
name order, and adds its first localization key — then run `tuist generate`.

## Views

- **A screen view's `init` takes the view model and nothing else.** No closure parameters
  (`onSelect:`, `onCreate:`) — navigation and actions are view-model methods, even when the body is
  still a `// TODO`. A closure in an init is a sign logic leaked into the view.
- **A view file carries no `// MARK:`.** Member order is the organization. View models, use cases,
  repositories, and services keep their `// MARK: -` sections.
- **Member order in a view is fixed**, and `body` is the divider:

  ```text
  typealias Texts
  @State / @Environment / stored properties
  non-View computed vars          // bindings, flags, derived values
  non-View funcs
  init
  body
  View vars                       // content, list, emptyState …
  View funcs                      // row(_:), card(item:) …
  ```

  Vars before funcs applies above `body` and below it, separately.
- **One feature module, one view file.** A subview is a `private var` or `private func` in the screen
  view, not a second file. A component leaves the feature only by moving to `TemplateUI`, and only when
  it no longer knows the domain: it takes primitives (a `String`, a `Double`, a `Bool`), never one of
  the feature's models. Reuse count is not the test — a domain-free component belongs in `TemplateUI`
  on its first use, a domain-aware one never does.
- A button that calls a no-argument method may pass it straight through — `action: viewModel.save`.
  Reach for a trailing closure when the call needs arguments: `Button { viewModel.delete(item) }`.
- **A presented screen is not a pushed screen.** A sheet dismisses through
  `ToolbarItem(placement: .cancellationAction)` with `L10n.General.cancel` calling `dismissSheet()`,
  never through a button the view invents and places itself.
- `#Preview` blocks — and files that exist only for previews — are wrapped in `#if DEBUG`.
- Follow the existing tab-indented Swift style.
- Keep comments concise — explain non-obvious decisions, not the obvious.

## Navigation

- `AppRouter` (`TemplateCore/Sources/Navigation/`) holds navigation state: the pushed `path`, one
  `sheet`, and one `notice`. `AppDependency.router` is the one shared instance, injected into a
  feature's `*Dependencies` like any other collaborator.
- A screen is named by an `AppRoute` case, **not** by the module that draws it. `ContentView` is the
  only place that maps a route to a view, pushed or presented alike. Feature modules therefore never
  depend on each other.
- **A `*ViewModeling` protocol inherits `Navigating`**, whose `router` requirement the concrete view
  model satisfies with `var router: AppRouter { dependencies.router }`, and a mock with a router of its
  own (`let router = AppRouter()`). View models then navigate through the `Navigating` extension —
  `navigateTo(_:)`, `navigateBack(_:)`, `presentSheet(_:)`, `dismissSheet(notice:)` — never through
  `dependencies.router.…` at the call site.
- `dismissSheet(notice:)` closes a modal and leaves behind an `AppNotice` — a confirmation the root
  shows as a toast once the modal is off screen. `TemplateCore` sits below the design system, so the
  notice carries a message, not a `ToastItem`.
- The router is only as wide as the app navigates. Add an `AppRoute` case when a screen actually pushes
  or presents it, and a router method when a screen needs one; don't grow either speculatively.
- **A route to a DEBUG-only screen is itself `#if DEBUG`**, and so is its case in `ContentView`'s switch:
  a release build then has no route to a screen it does not contain, and the switch stays exhaustive in
  both builds.

## Errors

- **One error enum: `AppError`.** Never add a presentation-level error type per repository, use case,
  or feature. Layers keep their own precise error types and conform them to `UserFacingError`.
- `UserFacingError.userMessage` returning `nil` means "this is a defect, not a message" — it becomes
  `.unexpected`, which shows a generic sentence in PROD and appends the concrete description in TEST
  via the `#if TEST` compilation condition, so a daily TEST build stays diagnosable without a debugger.
- `BaseViewModel.showError(_:)` is the only conversion point: it logs the raw error and sets `error`. A
  view model catches with `showError(error)`. A `*ViewModeling` protocol declares
  `var error: AppError? { get set }`, and its mock carries the same property.
- **Errors are alerts, never bespoke views.** Present with `.error($viewModel.error)`. Do not build an
  error screen, an error state, or an inline error component.
- **A confirmation is an `alert`, never a `confirmationDialog`** — including one raised from a
  `.swipeActions` row, where an action sheet sliding up from the bottom edge reads as unrelated to the
  row that opened it.

## Localization

- User-facing text goes through `L10n`, never an inline string literal. Text compiled only into a DEBUG
  build — the debug menu, the Settings row that opens it — is an English literal instead: it never ships.
- Keys are two levels: `<screen>.<element>`, e.g. `settings.deleteTitle`. **Do not nest a third level**
  (`settings.delete.title`) — Tuist synthesizes it into `L10n.Settings.Delete.title`, which is noise.
- Each view declares `typealias Texts = L10n.<Screen>` and then uses `Texts.deleteTitle`. The namespace
  exists only once the screen has a key, so `new_feature.sh` adds `<feature>.title` up front.
- English only, keys sorted alphabetically in `Localizable.strings`.

## Feature flags

- A feature that is built but not ready for production hides behind a **compile-time feature flag**: a case
  of `FeatureFlag` (`Tuist/ProjectDescriptionHelpers/Environment/FeatureFlag.swift`), switched on per
  environment in `AppSetup.activeFeatureFlags`, and baked in at `tuist generate` as the Swift compilation
  condition its `compilationCondition` names. Code gates on that condition (`#if NOTIFICATIONS`). Never on a
  runtime switch or a remote config, and never on `#if TEST` standing in for a flag.
- `FeatureFlag` has no raw type and must compile with zero cases — no flags is the normal state. A new flag
  adds its case and spells its upper-case condition in `compilationCondition`'s switch.
- TEST carries every flag, production only what ships. Like the environment itself, changing a build's
  flags means regenerating.
- **Gate entry points, not code**: the section or button that shows the feature, the `start()` that sets it
  going. Domain code, its tests, and its mocks stay unconditional, so they keep compiling and passing in both
  environments, and a test never needs a flag's `#if`.
- Tests and snapshots run in TEST, where every flag is on. A change behind a flag is therefore checked once
  more with `TUIST_ENVIRONMENT=Production tuist generate` and a build, and the workspace regenerated back to
  Testing afterwards.
- A flag is temporary. When its feature ships, the case and every `#if` naming it are deleted in the same
  change.

## Tests and snapshots

- Pure logic change → add or update the target's unit tests (`TemplateCore/Tests`, `TemplateUI/Tests`, a
  feature's `Tests`). UI change → add or update the matching `Features/<Name>/Tests/*Snapshots.swift`, or
  `TemplateUI/Tests` for a design-system component.
- **Every test target runs hosted in the app**: `SettingsDictionary.snapshotTestHost`
  (`Tuist/ProjectDescriptionHelpers/Targets/SnapshotTestHost.swift`) plus a dependency on the app target. A
  new test target takes both. `AssertSnapshot` draws in the host's key window
  (`drawHierarchyInKeyWindow: true`): Liquid Glass controls (`.buttonStyle(.glassProminent)`, toolbars) are
  `UIVisualEffectView`s that sample the backdrop behind them, and offscreen there is nothing to sample.
  **A flat or missing control in a snapshot is this, not a bug in the view.**
- **An animated component must render its final value when `\.animationsEnabled` is off**, or every
  snapshot of it records the starting frame. A snapshot renders one frame with no run loop: a `.task` that
  counts up never runs, and a `UIView` animation never advances. Components animate off that TemplateUI
  environment switch, which `AssertSnapshot` turns off for the whole tree — a screen view cannot be asked to
  thread an `animation: false` down to a ring buried three levels inside it.
- **A presented alert or sheet is not in the view's hierarchy**, so a plain snapshot leaves it out. Pass
  `drawsPresentations: true` (`.screen` only): `AssertSnapshot` then draws the whole key window once the
  presentation is up.
- **Appearances belong to the helper.** The app follows the system's appearance, so every view gets a light
  and a dark reference. A snapshot never sets `.preferredColorScheme` (`inPreview()` sets none unless
  asked): in the key window it reaches the app's window and leaks into the next test.
- **Canonical snapshot simulators: iPhone 18 Pro Max and iPhone 13 mini, iOS 27.2** — the
  `com.apple.CoreSimulator.SimRuntime.iOS-27-2` runtime, not the device-specific `iOS-27-2-iPhone19-4`.
  A screen is drawn natively, filling the screen of the simulator the test runs on, and gets a reference
  per device and appearance: `testDefault.iPhone-18-Pro-Max-light.png`, `testDefault.iPhone-13-mini-dark.png`,
  and `…-light-long.png` / `…-dark-long.png` for `longContentSnapshotHeight:` (at most 2730 pt —
  `drawHierarchy` draws a taller window as one black image). A view of a fixed size
  (`layout: .fixed(width:height:)` — a component, a toast) looks the same on every phone, so it is taken on
  the 18 Pro Max alone, in both appearances; a finished picture (`AssertSnapshot(UIImage)`) too, in one
  reference named after the device only. `AssertSnapshot` holds the pair by model identifier and runtime
  and fails on any other device or runtime; `scripts/snapshots.sh` holds it too — change both and this
  rule together, and re-record the whole suite in one change after reviewing the diffs. Never a
  `ViewImageConfig` of another iPhone: the tests run hosted in the app, so the safe area comes from the
  simulator whatever the config says.
- **Run snapshots with `scripts/snapshots.sh [--record[=MODE]] [FILTER…]`.** It runs every snapshot class
  on both simulators at once, creating `Template iPhone 18 Pro Max` and `Template iPhone 13 mini` if they
  are missing, and leaves the other tests out. A run records only references missing on disk; `--record`
  re-records every one it reaches, `--record=failed` only those that fail. A recorded reference fails its
  test, so run the script again without `--record` — that run must pass. Two runs at once share the
  simulators and break each other. By hand, pass `-destination` flags pinned by udid or
  `platform=iOS Simulator,OS=27.2,name=…`; a bare device name means `OS:latest`.
- A snapshot test calls `AssertSnapshot(` directly — no wrapper, no configuration struct, no local
  SnapshotTesting strategy. That call is how `scripts/snapshots.sh` finds the snapshot classes.
- **Tests run in `en_US` because the test schemes say so** (`testLanguage` / `testRegion` in `Project.swift`
  and `Workspace.swift`), never because `AssertSnapshot` or a production formatter pins a locale.
- Do not link `SnapshotTesting` directly from a test target — `TemplateTesting` already links it, and
  linking a static product twice makes `tuist generate` warn.
- Do not silently accept snapshot churn. Verify the visual change matches the task before recording.
  `scripts/delete_snapshot_references.sh` deletes all reference PNGs to force a clean re-record with
  `scripts/snapshots.sh --record`.
- **A reference PNG that shows a zero, an empty ring, or a blank state that contradicts the test's own
  name is a broken reference, not a baseline.** Look at what you recorded before committing it.

## Mocks and samples

- **A reference type gets a mock; a value type gets a sample.** A stand-in for a service, repository,
  router, or view model is `<Name>Mock`. A ready-made value of a struct or enum — `Date` and `String`
  included — lives in `<Type>+Samples.swift` as `.sample`, `.samples`, or a variant named for what makes it
  different. Never `.mock` on a value type, and never `fixture` for either.
- **A sample lives in the module that owns its type, from its first use.** A sample of a `TemplateCore`
  model is `public` in `TemplateCore/Testing/Samples/` even while only one feature uses it. A sample tucked
  inside a feature's mock is invisible to the next feature, which then writes its own.
- `TemplateCore/Testing/` splits into `Mocks/` and `Samples/` and is compiled into the framework, so every
  feature reaches them. A feature keeps its `*Mock`s at the root of its `Testing/` and adds
  `Testing/Samples/` with the first sample of its own model. Mocks and samples are wrapped in `#if DEBUG`.

## Maintaining this file

**Two different agents read this file.** Claude Code loads it as `CLAUDE.md`; Codex loads the same
bytes as `AGENTS.md`, which is a symlink to it. Editing rules follow from that:

- Keep instructions agent-neutral. Do not phrase a rule around one agent's tools. Naming a Claude
  slash command is fine — say it is Claude-side and name the Codex counterpart.
- **Never let `AGENTS.md` become a regular file again.** `sed -i`, `perl -i`, and `>` redirection all
  replace a symlink with a copy; edit `CLAUDE.md` instead. If `ls -l AGENTS.md` stops printing
  `-> CLAUDE.md`, the two have silently diverged and the drift is back.
- When a new project convention is decided, write it **here** — not into memory, not into `README.md`.
- **Keep project-level overrides to a minimum.** Do not restate a slash command's own steps here, and
  do not add rules that already hold everywhere. A `## Task workflow` section is warranted only when the
  project genuinely departs from the task command's defaults — a different base branch, an extra gate.
- Normative statements only: never add directory trees, file listings, or "what currently exists"
  summaries. Those drift silently and then lie.
