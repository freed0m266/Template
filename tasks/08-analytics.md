# 08 — Anonymní analytika přes TelemetryDeck

**Status:** Done — 2026-12-03

**Priorita:** Template update · **Úsilí:** M · **Dopad:** Medium

**Závisí na:** [04 — Testovací infrastruktura](04-test-infrastructure-and-snapshots.md), [07 — Kostra pro vydání](07-release-skeleton.md)

## Cíl

Šablona má analytiku jako všech šest Martinových aplikací: `AnalyticsServicing` + `NoopAnalyticsService` v Core,
TelemetryDeck v samostatném modulu `Analytics`, který linkuje jen app target, a TEST build neodešle nic.
Bez přepínače souhlasu.

## Kontext

- Rozhodnuto: bez přepínače, jako tempoo (ADR 0009), widget-coin a calando. Důvod: TelemetryDeck hashuje ID na
  zařízení, žádné IDFA ani ATT; vypnutí za běhu by muselo zastavit i signály, které SDK posílá samo. Přepínač jde
  doplnit později (vzor tallyloop `AnalyticsConsentStore`). Zásady ochrany osobních údajů a privacy label jsou
  pak jediné místo, které sběr popisuje, a musí být přesné.
- Vzory: `~/Development/tempoo/Analytics/Sources/{AnalyticsRuntime,TelemetryDeckAnalyticsService}.swift`,
  `~/Development/tempoo/Tuist/ProjectDescriptionHelpers/Targets/Analytics.swift`, `AppSetup.telemetryDeckAppID`,
  `~/Development/tempoo/docs/analytics.md`, ADR `~/Development/tempoo/docs/adr/0009-anonymous-analytics-without-a-consent-toggle.md`,
  `AnalyticsEvent` a `AnalyticsEventTests` v tempoo Core.
- `~/.claude/indie-apps.md` › Read TelemetryDeck through its UI.

## Scope

### 1. Core

`AnalyticsServicing`, `NoopAnalyticsService` (výchozí sink), `AnalyticsEvent` jako uzavřený enum bez `String`
v payloadu, factory na `AppDependency`.

### 2. Modul Analytics

Target `Analytics` s TelemetryDeck SDK (`Tuist/Package.swift`), linkuje ho jen app target. SDK nenastartuje v
previews, pod XCTestem ani s prázdným App ID.

### 3. AppSetup

`telemetryDeckAppID` zapsaný do Info.plist: Testing → `""` (SDK vůbec nenastartuje), Production → prázdný, dokud
aplikace nemá vlastní TelemetryDeck app. Komentář říká, kam ID patří a že není tajné.

### 4. Start

Zapojení v `AppDelegate`; test mode jen pro produkční build spuštěný z Xcode (`DEBUG`).

### 5. Privacy

Doplň `fastlane/asc-config/privacy-labels.yaml` (z tasku 07) a privacy manifest o to, co TelemetryDeck sbírá —
podle tempoo.

### 6. CLAUDE.md a docs

- „Where code goes": modul `Analytics`; eventy jsou uzavřený `AnalyticsEvent` v Core, reportuje je VM, který akci
  viděl, a **nikdy nenesou text, který uživatel napsal**.
- `docs/analytics.md` rename-neutrálně podle tempoo (co musí změnit privacy label a manifest ve stejném diffu)
  a řádek v „When to read what".
- ADR o chybějícím přepínači převezmi z tempoo 0009, přeložený do angličtiny a rename-neutrální.

### 7. Testy

Kontrakt `AnalyticsEvent` (jména signálů a hodnoty parametrů z pevného seznamu) v `coreTests`.

## Mimo scope

- Přepínač souhlasu, `AnalyticsConsentStore`.
- Konkrétní eventy aplikace (enum zůstane kostrou).
- Registrace aplikace v TelemetryDecku.

## Hotovo když

- TEST build nenastartuje SDK (ověř logem nebo breakpointem), Production build s prázdným ID taky ne.
- App target je jediný, kdo linkuje TelemetryDeck (`tuist graph` nebo vygenerovaný projekt).
- Test kontraktu projde; build projde.

## Rizika

- Prázdný `AnalyticsEvent` může narazit na stejný problém s raw type jako `FeatureFlag` (task 03).
- Salt / identifikátor uživatele se po vydání nesmí měnit (tallyloop ADR 0004) — pokud ho šablona nastavuje,
  komentář to musí říct.

## Reference

- `~/Development/tempoo/docs/adr/0009-anonymous-analytics-without-a-consent-toggle.md`, `~/Development/tempoo/docs/analytics.md`
- `~/Development/tallyloop/docs/adr/0004-anonymous-analytics.md` (opt-out varianta)
- `~/Development/tempoo/Analytics/`, `~/Development/tempoo/Tuist/ProjectDescriptionHelpers/Targets/Analytics.swift`
