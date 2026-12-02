# 04 — Testovací infrastruktura a snapshoty na kanonických simulátorech

**Status:** Done — 2026-12-02

**Priorita:** Template update · **Úsilí:** L · **Dopad:** High

## Cíl

Testy běží tak jako v aplikacích: hostované v aplikaci, i pro Core a UI, v `en_US`, a snapshoty se kreslí nativně
na páru `<App> iPhone 18 Pro Max` + `<App> iPhone 13 mini` (iOS 27.2) přes `scripts/snapshots.sh`. Aplikace se řídí
vzhledem systému a každý snapshot má světlou i tmavou referenci.

## Kontext

- Dnešní stav šablony:
  - `TemplateTesting/Tests/AssertSnapshot.swift` kreslí offscreen (`drawHierarchyInKeyWindow: false`) přes
    `ViewImageConfig.iPhone13ProMax`, světle i tmavě, `record: .missing`.
  - `Tuist/ProjectDescriptionHelpers/Targets/App.swift:21` vynucuje `UIUserInterfaceStyle: Dark`, takže světlé
    reference ukazují něco, co aplikace nikdy nezobrazí.
  - Žádný test target není hostovaný (`TEST_HOST` / `BUNDLE_LOADER` chybí), Core a UI nemají test targety,
    jazyk testů není pevný, `CLAUDE.md` radí `name=<available iPhone>` — v rozporu s globální politikou simulátorů.
- Rozhodnuto: vzhled podle systému (4 ze 6 aplikací), snapshoty světlé i tmavé.
- Liquid Glass ovládací prvky jsou `UIVisualEffectView`, které vzorkují pozadí; offscreen nemají co vzorkovat
  a vyjdou prázdné. Proto host app + `drawHierarchyInKeyWindow: true` (tempoo `CLAUDE.md` › Tests and snapshots).
- Globální `~/.claude/CLAUDE.md` › „Use only the fixed simulators": projekt vlastní pár `<App> iPhone 18 Pro Max` +
  `<App> iPhone 13 mini` na aktuálním iOS (27.2); vytváří ho `scripts/snapshots.sh`. `simulator-guard.py` jména
  `Template iPhone …` pustí a rename je přepíše na `<NewName> iPhone …` (PascalCase `Template` se mění všude).
- Vzory:
  - tempoo: `TempooTesting/Tests/AssertSnapshot.swift` (jen tmavý; `.screen` / `.fixed`, `AssertSnapshot(UIImage)`,
    sRGB, animace vypnuté), `Tuist/…/Targets/SnapshotTestHost.swift`, `TempooUI/Sources/ViewModifiers/
    AnimationsEnabled.swift`, `Workspace.swift`, `scripts/snapshots.sh`.
  - keymoji: `KeymojiTesting/Tests/AssertSnapshot.swift` — světlá i tmavá varianta, jména referencí
    `<test>.iPhone-18-Pro-Max-light.png` / `-dark.png`; `InPreview` s `colorScheme: ColorScheme?` (snapshoty
    předávají `nil`); `scripts/snapshots.sh`.
  - widget-coin: `Targets/{Feature,Core,Design}.swift` s hostem, `coreTests` / `designTests`.

## Scope

### 1. Vzhled podle systému

- Smaž `UIUserInterfaceStyle` z `Targets/App.swift`.
- `InPreview` (`TemplateUI/Sources/ViewModifiers/InPreview.swift`): výchozí `colorScheme` tak, aby preview šlo
  přepnout a snapshot si vzhled určoval sám (vzor keymoji).

### 2. Hostované testy a nové test targety

- `SnapshotTestHost.swift` podle tempoo; test target featury závisí na aplikaci a bere `.snapshotTestHost`.
- `coreTests` (Core) a `designTests` (UI, hostovaný); `Testing` target závisí na UI, pokud to `AssertSnapshot`
  potřebuje (animace).
- Core sources zahrnou `TemplateCore/Testing/**` se složkami `Mocks/` a `Samples/`.

### 3. Pevný jazyk testů

`automaticSchemesOptions: .enabled(testLanguage: "en", testRegion: "US")` v `Project.swift` a `Workspace.swift`
se stejným nastavením pro workspace schéma, které spouští `snapshots.sh` (vzor tempoo).

### 4. AssertSnapshot

- Kanonický pár podle model identifieru a runtime 27.2, jinde test selže s odkazem na `scripts/snapshots.sh`.
- `.screen` (celá obrazovka simulátoru, jedna reference na zařízení a vzhled) a `.fixed(width:height:)` (jen na
  18 Pro Max), `longContentSnapshotHeight` s limitem výšky, `AssertSnapshot(UIImage)`.
- Kreslení v key window hostu, sRGB, animace vypnuté přes `animationsEnabled` environment switch v UI.
- Světlá i tmavá reference, pojmenování jako keymoji (`-light` / `-dark`).
- `record: nil` → rozhoduje `SNAPSHOT_TESTING_RECORD` z běhu.
- Bez iPad / Duo / emoji částí z keymoji.

### 5. scripts/snapshots.sh

Podle tempoo nebo keymoji: založí chybějící `<App> iPhone 18 Pro Max` a `<App> iPhone 13 mini` (iOS 27.2), pustí
všechny snapshot třídy na obou najednou (`-only-testing` podle `AssertSnapshot(`), `--record[=MODE]`, filtr,
`-collect-test-diagnostics never`. Jméno aplikace si odvoď tak, aby po bootstrapu sedělo bez ruční úpravy.
`scripts/delete_snapshot_references.sh` ať vynechá `build/` (vzor keymoji).

### 6. CLAUDE.md

Přepiš „Tests and snapshots" podle tempoo, rename-neutrálně a pro světlý i tmavý vzhled: host + key window kvůli
Liquid Glass, animace kreslí finální hodnotu, kanonický pár a pojmenování referencí, spouštění přes
`scripts/snapshots.sh` (nahradí `name=<available iPhone>`), test volá `AssertSnapshot(` přímo, `en_US` určují
schémata, reference s nulou nebo prázdným stavem v rozporu s názvem testu je rozbitá. Přidej konvenci mocků a
samples (reference type → `<Name>Mock`, value type → `<Type>+Samples.swift` s `.sample`; sample žije v modulu,
který vlastní typ; `Testing/Mocks/` + `Testing/Samples/` v Core; vše v `#if DEBUG`) — tempoo › Mocks and samples.

### 7. Feature scaffold

`scripts/templates/Feature/Tests/__FEATURE__Snapshots.swift` odpovídá novému `AssertSnapshot`.

## Mimo scope

- iPad, iPhone Duo, Apple Watch.
- Přechod na Swift Testing (žádná aplikace ho nepoužívá).
- `reuse_index.py` z tempoo (zamítnuto).

## Hotovo když

- `scripts/snapshots.sh` na čisté šabloně projde; vzorová featura vytvořená `new_feature.sh` (na konci smazaná)
  dostane 4 reference (2 zařízení × světlá/tmavá) a druhý běh bez `--record` projde.
- Snapshot s `.buttonStyle(.glassProminent)` ukáže tlačítko, ne prázdné místo (ověřeno na vzorové featuře).
- `coreTests` a `designTests` existují, mají aspoň jeden test a běží.
- Simulátory po práci vypnuté (`xcrun simctl shutdown`).

## Rizika

- Pár simulátorů může v tu chvíli používat jiná session — pak `Template tmp <topic> <datum>` a po práci smazat.
- Workspace schéma bez `Workspace.swift` bere jazyk simulátoru a reference s daty pak nesedí.
- Rename: všechno, co v `snapshots.sh` nese jméno projektu, musí po `setup.sh` sedět — ověř zkušebním bootstrapem
  na kopii (task 02 popisuje jak).

## Reference

- `~/Development/tempoo/CLAUDE.md` › Tests and snapshots, Mocks and samples
- `~/Development/tempoo/TempooTesting/Tests/AssertSnapshot.swift`, `~/Development/keymoji/KeymojiTesting/Tests/AssertSnapshot.swift`
- `~/Development/tempoo/Tuist/ProjectDescriptionHelpers/Targets/{SnapshotTestHost,Feature,Core,Design,Testing}.swift`
- `~/Development/tempoo/scripts/snapshots.sh`, `~/Development/keymoji/scripts/snapshots.sh`
- `~/.claude/CLAUDE.md` › Use only the fixed simulators
