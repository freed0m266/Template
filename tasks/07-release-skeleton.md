# 07 — Kostra pro vydání: metadata, asc-config, privacy manifest

**Status:** Done — 2026-12-03

**Priorita:** Template update · **Úsilí:** S · **Dopad:** Medium

## Cíl

Nová aplikace má od prvního commitu soubory, které čtou `/release-asc` a skill app-store-prep, privacy manifest
a deklarované šifrování — takže první vydání nezačíná dohledáváním struktury v jiné aplikaci.

## Kontext

- `/release-asc` (`~/.claude/skills/release-asc/REFERENCE.md`) čte texty z `fastlane/metadata/<locale>/*.txt`
  (včetně `release_notes.txt`), review info z `fastlane/metadata/review_information/`, screenshoty z
  `fastlane/screenshots/<locale>/` a bundle ID z `AppSetup.moduleBundleIDPrefix`. App Privacy vyplňuje Claude podle
  `fastlane/asc-config/privacy-labels.yaml` (`~/.claude/indie-apps.md`).
- Martin fastlane lanes nepoužívá (vydává `/release-asc`, ASC drobnosti dělá Claude v Chrome) — žádný `Fastfile`.
- Privacy manifest mají tempoo, widget-coin, calando a tallyloop; `ITSAppUsesNonExemptEncryption: false` má
  tempoo a keymoji v `Targets/App.swift`.
- Vzory: `~/Development/tempoo/fastlane/metadata/`, `~/Development/tempoo/fastlane/asc-config/` (README.md a yaml),
  šablony v `~/.claude/skills/app-store-prep/`, `~/Development/tempoo/Tempoo/Resources/PrivacyInfo.xcprivacy`.
- `BuildPhases/SetVersions.sh`: archiv vyžaduje tag `vX.Y.Z` na HEAD; `CLAUDE.md` šablony to neříká.

## Scope

### 1. fastlane/metadata

- `en-US/`: `name`, `subtitle`, `description`, `keywords`, `promotional_text`, `release_notes`, `support_url`,
  `privacy_url`, `marketing_url` (`.txt`) s viditelnými placeholdery, které `/release-asc` nepustí dál.
- `copyright.txt`.
- `review_information/`: kontakt převezmi z tempoo (u všech aplikací stejný), `notes.txt` jako placeholder.

### 2. fastlane/asc-config

`README.md` (podle tempoo, rename-neutrálně) a yaml pro `privacy-labels` (výchozí: žádná sbíraná data — task 08
doplní analytiku), `encryption`, `age-rating`, `content-rights`, `pricing`. Bez `iap` / `subscription-groups`.

### 3. Privacy manifest a šifrování

- `PrivacyInfo.xcprivacy` pro app (`Template/Resources/`) a pro každý modul, který používá required-reason API
  (UserDefaults → `CA92.1`). Deklaruj jen to, co kód opravdu volá; zapoj do Tuist resources.
- `"ITSAppUsesNonExemptEncryption": false` v `Targets/App.swift`.

### 4. .gitignore

`*.p8`, `AuthKey_*`, `fastlane/.env`, `fastlane/report.xml`.

### 5. CLAUDE.md

- „Build and generation": archiv vyžaduje tag `vX.Y.Z` na HEAD (`BuildPhases/SetVersions.sh`); vydání jde přes
  `/release-asc` (Claude-side; Codex ho nemá).
- „When to read what": řádek „Preparing a release or changing `fastlane/`" → `fastlane/asc-config/README.md`.

## Mimo scope

- Fastfile, Deliverfile, lanes.
- Screenshot scény a `app_store_captures.sh` (zamítnuto).
- Licence v Settings.bundle (zamítnuto).
- Analytika v privacy label (task 08).

## Hotovo když

- Struktura `fastlane/` odpovídá tomu, co popisuje `~/.claude/skills/release-asc/REFERENCE.md` (porovnej
  s tempoo).
- Info.plist sestavené aplikace obsahuje `ITSAppUsesNonExemptEncryption = NO` a bundle obsahuje
  `PrivacyInfo.xcprivacy` (ověř v build products).
- Build projde.

## Rizika

- Placeholder text v metadatech nesmí jít omylem do ASC — volte tvar, který je na první pohled placeholder.
- `review_information` obsahuje Martinův kontakt — repo musí zůstat soukromé (všechny jeho aplikace to tak mají).

## Reference

- `~/.claude/skills/release-asc/REFERENCE.md`, `~/.claude/skills/app-store-prep/`
- `~/.claude/indie-apps.md` › Release with /release-asc, Do App Store Connect chores yourself in Chrome
- `~/Development/tempoo/fastlane/`, `~/Development/tempoo/docs/build.md`
