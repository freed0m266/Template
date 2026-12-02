# 03 — Feature flagy v době generování

**Status:** Done — 2026-12-02

**Priorita:** Template update · **Úsilí:** S · **Dopad:** Medium

## Cíl

Hotová, ale ještě nevydaná featura se schová za compile-time feature flag: case `FeatureFlag` v Tuistu, zapnutý
podle prostředí v `AppSetup.activeFeatureFlags` a zapečený při `tuist generate` jako Swift compilation condition.
TEST build nese všechny flagy, produkce jen to, co se vydává. Stejně jako tempoo, keymoji a widget-coin.

## Kontext

- Šablona má prostředí Testing / Production (ADR 0001) a `AppSetup.settings` už nastavuje
  `swiftActiveCompilationConditions(environment.swiftConditions)` — flagy se jen přidají k podmínkám prostředí.
- Vzor: `~/Development/tempoo/Tuist/ProjectDescriptionHelpers/Environment/FeatureFlag.swift`,
  `AppSetup.activeFeatureFlags` a `settings` v `…/Environment/AppSetup.swift` tamtéž, sekce „Feature flags"
  v tempoo `CLAUDE.md` (řádky 276–292). keymoji má totéž jako `FeatureFlags.swift`, widget-coin `FeatureFlag.swift`.
- Šablona zatím žádný flag nemá.

## Scope

### 1. Tuist

- `Tuist/ProjectDescriptionHelpers/Environment/FeatureFlag.swift` — enum flagů s dokumentačním komentářem
  podle tempoo (flag hlídá vstupní body, ne doménový kód; je dočasný).
- `AppSetup.activeFeatureFlags`: `.testing` → všechny, `.production` → žádný.
- `AppSetup.settings` přidá podmínky flagů k `environment.swiftConditions`; uprav komentář u `settings`.

### 2. CLAUDE.md

Nová sekce „Feature flags" podle tempoo, rename-neutrálně: compile-time flag, nikdy runtime přepínač ani remote
config, nikdy `#if TEST` místo flagu; TEST nese všechny; hlídají se vstupní body, doménový kód, testy a mocky
zůstávají bez `#if`; změna za flagem se ještě jednou ověří buildem po `TUIST_ENVIRONMENT=Production tuist
generate` a pak se vygeneruje zpět Testing; flag se po vydání featury maže i se všemi `#if`.

## Mimo scope

- Zobrazení aktivních flagů v debug menu (task 09 se rozhodne sám).
- Runtime overrides, remote config.

## Hotovo když

- `tuist generate` projde v obou prostředích s nula flagy.
- Zkušební flag (přidaný jen pro ověření a pak smazaný): po `tuist generate` je jeho podmínka v
  `SWIFT_ACTIVE_COMPILATION_CONDITIONS` vygenerovaného projektu, po `TUIST_ENVIRONMENT=Production tuist generate`
  tam není. Na konci se vygeneruje zpět Testing.
- Build projde.

## Rizika

- **Enum bez jediného casu nesmí mít raw type** (`an enum with no cases cannot declare a raw type`). Tempoo má
  `enum FeatureFlag: String` s jedním casem; šablona nemá žádný. Zvol tvar, který se zkompiluje s nula casy
  (např. bez raw type a `var compilationCondition: String { switch self {} }`), a nepřidávej falešný ukázkový flag,
  který by každá nová aplikace musela mazat.
- Global `~/.claude/CLAUDE.md` zmiňuje, že Production projekt flagy vykompiluje — to je přesně tohle chování,
  ne chyba.

## Reference

- `~/Development/tempoo/Tuist/ProjectDescriptionHelpers/Environment/{FeatureFlag,AppSetup}.swift`
- `~/Development/tempoo/CLAUDE.md` › Feature flags
- `docs/adr/0001-tuist-environments-default-testing.md`
