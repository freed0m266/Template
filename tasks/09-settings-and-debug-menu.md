# 09 — Nastavení a debug menu

**Status:** Done — 2026-12-03

**Priorita:** Template update · **Úsilí:** M · **Dopad:** Medium

**Závisí na:** [03 — Feature flagy](03-feature-flags.md), [05 — Navigace](05-navigation-toast-and-feature-shape.md), [06 — AppError](06-app-error-and-alerts.md)

## Cíl

Šablona má dvě featury, které má skoro každá Martinova aplikace: `SettingsHub` (podpora, právní odkazy, verze)
a `DebugMenu` dostupné jen v DEBUG buildu, obě jako routy routeru.

## Kontext

- DebugMenu má 5 ze 6 aplikací, SettingsHub tempoo, keymoji a widget-coin. Vzory:
  `~/Development/tempoo/Features/{SettingsHub,DebugMenu}/`, `~/Development/widget-coin/Features/SettingsHub/`.
- Modul se nesmí jmenovat `Settings` (privátní `Settings.framework` v iOS 27 shodí previews) — proto `SettingsHub`,
  obrazovka se dál jmenuje *Settings*.
- „Drobné helpery" (AppVersion, URLs, UIDevice.modelIdentifier …) jako sada zamítnuté — featury si postaví jen
  to, co samy potřebují, a nic víc.

## Scope

### 1. SettingsHub

Sekce Podpora (e-mail na podporu s verzí aplikace v těle), Právní (zásady ochrany osobních údajů, Apple EULA),
řádek verze (verze + build, v TEST s označením TEST). V DEBUG buildu řádek do debug menu. Odkazy jako
placeholdery na jednom místě, které nová aplikace vyplní.

### 2. DebugMenu

Jen `#if DEBUG`: prostředí (TEST/PROD), verze, bundle ID a prázdná sekce pro budoucí `DebugOverrides` se
stručným komentářem. Aktivní feature flagy zobraz, jen pokud to jde bez generovaného kódu.

### 3. Routy

`AppRoute` dostane cases pro obě obrazovky, `ContentView` je mapuje; na kořenové obrazovce vstup do Nastavení
(ozubené kolo v toolbaru). S prvním casem smaž `@unknown default` v `ContentView` — tím zmizí i varování „will
never be executed", která prázdný `AppRoute` dává.

### 4. Testy a texty

Snapshoty obou obrazovek, dvouúrovňové L10n klíče, VM testy pro sestavení e-mailu na podporu.

## Mimo scope

- Paywall, StoreKit, plán (zamítnuto).
- Přepínač analytiky (rozhodnuto bez něj).
- Výběr ikony, vzhledu, onboarding.
- What's New a review prompt (zamítnuto).

## Hotovo když

- V simulátoru: z kořenové obrazovky do Nastavení, odtud do debug menu; v Production buildu řádek debug menu
  není (ověř `TUIST_ENVIRONMENT=Production tuist generate` + Release build, pak zpět Testing).
- Snapshoty obou obrazovek projdou na obou simulátorech, světlé i tmavé.
- E-mail na podporu otevře mail s předvyplněnou verzí (v simulátoru stačí ověřit URL v testu).

## Rizika

- Simulátor nemá Mail — `mailto:` ověřit testem, ne ručně.
- Odkazy na zásady a podporu musí nová aplikace vyplnit; ať jsou vidět jako placeholder, ne jako funkční URL
  na Martinův jiný produkt.

## Reference

- `~/Development/tempoo/Features/SettingsHub/`, `~/Development/tempoo/Features/DebugMenu/`
- `~/Development/widget-coin/Features/SettingsHub/`
- `~/Development/tempoo/CLAUDE.md` › Where code goes (Apple framework jména)
