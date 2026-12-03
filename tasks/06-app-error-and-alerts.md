# 06 — AppError a chyby jako alerty

**Status:** Done — 2026-12-03

**Priorita:** Template update · **Úsilí:** S · **Dopad:** High

**Závisí na:** [05 — Navigace, toast a podoba featury](05-navigation-toast-and-feature-shape.md)

## Cíl

Jedna cesta od jakékoli vyhozené chyby k tomu, co uživatel uvidí: `AppError` + `UserFacingError`,
`BaseViewModel.showError(_ error: Error)` a alert přes `.error($viewModel.error)`.

## Kontext

- Dnes: `BaseViewModel` má `errorMessage: String?` a `showError(_ message: String)`. `Localizable.strings` už má
  `error.defaultTitle` / `error.defaultMessage`.
- Vzor: `~/Development/tempoo/TempooCore/Sources/Shared/{AppError,ErrorPresentable,BaseViewModel}.swift`,
  sekce „Errors" v tempoo `CLAUDE.md` (řádky 242–254). widget-coin má totéž.
- `BaseViewModel` zůstává `@Observable open class` (commit d9d37cc), jako v tempoo, calando, palettio a tallyloop:
  bez `@Observable` na základní třídě view nevidí změny `isLoading` a `error` z podtřídy.

## Scope

### 1. AppError

`AppError` + `UserFacingError` v Core: vrstvy si nechávají vlastní přesné chyby a konformují k `UserFacingError`;
`userMessage == nil` znamená defekt → `.unexpected`, který v PROD ukáže obecnou větu a v TEST připojí konkrétní
popis přes `#if TEST`.

### 2. BaseViewModel

`error: AppError?` místo `errorMessage`, `showError(_ error: Error)` vždy zaloguje syrovou chybu a nastaví
`error`. Zachovej subsystem z bundle ID. Test v `coreTests`, že změna `isLoading` a `error` je pozorovatelná
přes podtřídu (vzor widget-coin `WidgetCoinCore/Tests/BaseViewModelTests.swift`).

### 3. Alert

Modifier `.error($viewModel.error)` (vzor `ErrorPresentable.swift`) — umísti ho podle pravidel modulů v `CLAUDE.md`
(SwiftUI modifier patří do UI, pokud mu to závislosti dovolí).

### 4. CLAUDE.md

Sekce „Errors" podle tempoo: jeden `AppError`, žádný error typ per vrstva/featura; `showError(_:)` je jediné místo
převodu; chyby jsou alerty, nikdy vlastní view, error stav ani inline komponenta; potvrzení je `alert`, nikdy
`confirmationDialog`.

### 5. Scaffold

VM ve scaffoldu chytá chyby přes `showError(error)`; mock má `error`.

## Mimo scope

- Retry logika, offline stavy.
- `NetworkError` → `UserFacingError` nad rámec konformance, kterou vyžaduje build.

## Hotovo když

- Test pozorovatelnosti přes podtřídu projde.
- Snapshot alertu chyby projde (keymoji umí snapshotovat prezentované alerty — `drawsPresentations`).
- Nikde nezůstal `errorMessage`.

## Rizika

- Alert prezentovaný ze snapshotu se nemusí vykreslit bez hostované aplikace — task 04 musí být hotový.

## Reference

- `~/Development/tempoo/CLAUDE.md` › Errors
- `~/Development/tempoo/TempooCore/Sources/Shared/{AppError,ErrorPresentable,BaseViewModel}.swift`
- `~/Development/widget-coin/WidgetCoinCore/Tests/BaseViewModelTests.swift`
