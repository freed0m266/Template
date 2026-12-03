# 05 — Navigace, toast a podoba featury

**Status:** Done — 2026-12-03

**Priorita:** Template update · **Úsilí:** M · **Dopad:** High

**Závisí na:** [04 — Testovací infrastruktura](04-test-infrastructure-and-snapshots.md)

## Cíl

Šablona má router, za kterým stojí pravidlo „route mapuje na view jen app target": `AppRouter`, `AppRoute`,
`Navigating` a `AppNotice` v Core, `Toast` v UI a `ContentView` jako jediné místo, kde se route mění na view.
Feature scaffold i pravidla pro views a lokalizaci odpovídají tempoo.

## Kontext

- `CLAUDE.md` šablony říká, že app target je „The only place a route maps to a view", ale žádný router neexistuje:
  `AppDependency` drží jen `networkService`, `ContentView` je `Text`.
- Router má tempoo, keymoji, widget-coin a calando. Vzory: `~/Development/tempoo/TempooCore/Sources/Navigation/
  {AppRouter,AppRoute,Navigating}.swift`, `~/Development/keymoji/KeymojiCore/Sources/Navigation/AppNotice.swift`,
  toast v `~/Development/tempoo/TempooUI/Sources/Toast/{Toast,ToastItem,ToastView}.swift`, mapování rout v
  `~/Development/tempoo/Tempoo/Sources/Views/ContentView.swift`.
- Odstranit, co je specifické: `WidgetLink` a onboarding `root` z tempoo, `openFromHub` / `hubSelection` /
  `analyticsSubScreen` z keymoji, barva `.mintGreen` v toastu.
- Pravidla pro views a lokalizaci z tempoo `CLAUDE.md` (sekce Views a Localization) jsou rozhodnutá. Pravidla
  o chybách a potvrzeních řeší task 06.
- `tasks/01-example-task.md` radí tříúrovňové klíče `<feature>.<section>.<key>` — v rozporu s novým pravidlem.
- `scripts/new_feature.sh`: widget-coin opravil řazené vkládání do manifestu (`insert_sorted_entry`, commit
  ac3e3f2); šablona zase zvládá prázdné `features: []` a styl bez čárky na konci. Zachovat obojí.

## Scope

### 1. Navigace v Core

- `AppRoute`, `AppRouter` (`@Observable`: cesta, sheet, notice), `Navigating` s rozšířením `navigateTo(_:)`,
  `navigateBack(_:)`, `presentSheet(_:)`, `dismissSheet(notice:)`, `AppNotice` (nese zprávu, ne `ToastItem`).
- Jedna instance v `AppDependency.router`, do featur jde přes `*Dependencies` jako každý jiný collaborator.
- Router jen tak široký, jak aplikace naviguje — žádné spekulativní destinace.

### 2. Toast v UI

`Toast`, `ToastItem`, `ToastView` a modifier `.toast(_:)` s neutrálními barvami ze sémantiky systému.
Snapshot `.fixed` v `designTests`.

### 3. ContentView

`NavigationStack(path:)` + `navigationDestination(for: AppRoute.self)` + sdílený sheet + notice → toast po
zavření sheetu. Jediné místo, kde se route mapuje na view.

### 4. Feature scaffold

- `@MainActor public protocol __FEATURE__ViewModeling: Navigating`, VM splní `router` přes
  `var router: AppRouter { dependencies.router }`; mock taky.
- View soubor podle view pravidel: bez `// MARK:`, pevné pořadí členů, `typealias Texts = L10n.__FEATURE__`,
  `#Preview` v `#if DEBUG`.
- `new_feature.sh`: řazené vkládání z widget-coinu se zachováním prázdného `features: []`.

### 5. CLAUDE.md

- Nová sekce „Navigation" podle tempoo (bez onboarding `root` a `WidgetLink`): router drží stav, screen jmenuje
  `AppRoute`, ne modul; `*ViewModeling` dědí `Navigating`; VM naviguje přes rozšíření, nikdy
  `dependencies.router.…`; `dismissSheet(notice:)` nechá toast; router roste jen s potřebou.
- „Views": `// MARK:` ve view souborech ne (oprav dnešní větu o `// MARK: -` organizaci — platí jen pro VM,
  use case, repository, service); pevné pořadí členů (typealias Texts / stav / ne-View computed vars / ne-View
  funcs / init / body / View vars / View funcs); jeden view soubor na modul, subview je `private var` / `func`,
  komponenta odchází jen do UI a jen když nezná doménu; tlačítko bez argumentů může předat metodu přímo; sheet
  není push — zavírá se `ToolbarItem(placement: .cancellationAction)` s `L10n.General.cancel` volajícím
  `dismissSheet()`; `#Preview` v `#if DEBUG`.
- „Localization": klíče dvouúrovňové `<screen>.<element>`, view deklaruje `typealias Texts = L10n.<Screen>`,
  klíče abecedně, angličtina.

### 6. Ukázkový task

`tasks/01-example-task.md` › Lokalizace přepiš na dvouúrovňové klíče a `typealias Texts`.

## Mimo scope

- `AppError`, alerty, potvrzení (task 06).
- Settings a debug menu jako routy (task 09).
- Onboarding jako `root` routeru.
- ADR pro router (keymoji 0012) — jen pokud by bez něj pravidla nedávala smysl.

## Hotovo když

- Vzorová featura z `new_feature.sh` (na konci smazaná) se zkompiluje, naviguje přes `Navigating` a její
  snapshot projde na obou simulátorech.
- Toast snapshot projde (světlý i tmavý).
- `grep -rn "MARK" scripts/templates/Feature/Sources/__FEATURE__View.swift` nic nenajde.
- `new_feature.sh` funguje na prázdném `features: []` i se dvěma featurami (vložení na správné místo abecedně).

## Rizika

- `AppRoute` bez casu: `navigationDestination(for:)` s prázdným enumem — ověř, že se zkompiluje, nebo zvol tvar,
  který nevyžaduje falešnou routu.
- `L10n.General.cancel` vyžaduje klíč `general.cancel` v `Localizable.strings`.

## Reference

- `~/Development/tempoo/CLAUDE.md` › Views, Navigation, Localization
- `~/Development/tempoo/TempooCore/Sources/Navigation/`, `~/Development/keymoji/KeymojiCore/Sources/Navigation/`
- `~/Development/tempoo/TempooUI/Sources/Toast/`
- `~/Development/widget-coin/scripts/new_feature.sh` (commit ac3e3f2)
