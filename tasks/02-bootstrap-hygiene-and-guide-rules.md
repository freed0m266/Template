# 02 — Bootstrap, hygiena a obecná pravidla v CLAUDE.md

**Status:** Done — 2026-12-02

**Priorita:** Template update · **Úsilí:** S · **Dopad:** Medium

## Cíl

`setup.sh` založí čistý projekt: v `tasks/` nechá jen ukázkový task 01, ponese kanonický dashboard skript a
`CLAUDE.md` bude napojený na Martinovy sdílené soubory (`indie-apps.md`, `CONTEXT.md`, `VISION.md`) a bude mít
pravidla pro build, která se opakují ve čtyřech aplikacích. Minimální iOS je 27.0.

## Kontext

- `tasks/` se při bootstrapu kopíruje do každé nové aplikace. Tasky 02 a výš jsou údržba šablony samotné a
  v nové aplikaci nemají co dělat. Rozhodnuto: maže je `setup.sh`, ne ruka, aby to platilo i pro další kola úprav.
- `scripts/finalize_docs.sh` už umí bloky `<!-- template-only:start -->` … `<!-- template-only:end -->`. Řádky
  tasků 02+ v `tasks/README.md` v takovém bloku už jsou.
- `tasks/dashboard.html` je v `.gitignore` (commit c089275), ale pořád trackovaný — `git ls-files tasks` ho vypíše.
- `scripts/generate_dashboard.py` v šabloně je z 2026-07-06 a není kanonický. Kanonická kopie je
  `~/Development/my-canadian-ios/scripts/generate_dashboard.py` (globální `~/.claude/CLAUDE.md` › „Task files must
  parse on the dashboard"); `moje-euc-ios` má byte-identickou. Proti šabloně má `PROJECT_NAME = REPO_ROOT.name`,
  fallback na `## Kontext` a CSS opravy přetékání karet. Neobsahuje slovo `Template`, takže ho rename nezmění.
- Všech pět Martinových aplikací (tempoo, keymoji, widget-coin, calando, palettio) má na třetím řádku `CLAUDE.md`
  import `@~/.claude/indie-apps.md`; šablona ne. Šablona slouží jen pro jeho vlastní aplikace, nikdy pro klientské
  (MojeEUC, myCANADIAN), takže import patří do ní.
- Pravidla, která mají aspoň čtyři aplikace a šablona ne:
  - Modul se nikdy nejmenuje jako Apple framework, ani privátní (tempoo, keymoji, widget-coin, calando). Xcode
    spouští previews s `DYLD_FRAMEWORK_PATH` na build products, takže stejnojmenný framework dostane i systémový
    kód: privátní `Settings.framework` z iOS 27 shodil každé SwiftUI preview. Proto `SettingsHub`.
  - Po přidání nového `.swift` souboru `tuist generate`, jinak `xcodebuild test` soubor tiše přeskočí (keymoji,
    widget-coin, calando, tallyloop).
  - Testy s `-collect-test-diagnostics never` (widget-coin, calando).
- Minimální iOS: šablona 26.0, tempoo a tallyloop 27.0, calando 26.5. Rozhodnuto 27.0.

## Scope

### 1. setup.sh maže tasky šablony

- Při bootstrapu smaž každý `tasks/[0-9][0-9]-*.md` kromě `tasks/01-example-task.md` (v `setup.sh`, nebo
  ve `finalize_docs.sh`, pokud to tam sedí líp — rozhodni podle toho, kde to bude čitelnější).
- Ověř, že `finalize_docs.sh` zpracuje i `tasks/README.md` a blok s řádky 02+ zmizí.
- Do template-only části `CLAUDE.md` („Writing Docs In This Repo") přidej jednu větu: tasky 02 a výš jsou údržba
  šablony a bootstrap je maže.

### 2. Dashboard

- Nahraď `scripts/generate_dashboard.py` kanonickou kopií z my-canadian-ios, byte-identicky (`cp`).
- `git rm --cached tasks/dashboard.html`.
- Uprav zmínky o dashboardu v `README.md` / `tasks/README.md`, jen pokud po výměně přestanou sedět.

### 3. .gitignore

Přidej `.claude/settings.local.json`, `.claude/worktrees/`, `__pycache__/`, `*.pyc`. (Tajné klíče pro vydání
řeší task 07.)

### 4. CLAUDE.md

- Pod nadpis `# Template` přidej `@~/.claude/indie-apps.md` (stejné místo jako v aplikacích).
- „When to read what" — dva řádky podle tempoo `CLAUDE.md` (řádky 19–20), rename-neutrálně:
  - Naming a new domain type, property, or concept → `CONTEXT.md` (glosář; zakládá ho skill grill-with-docs).
  - Deciding whether a capability belongs in the product, or writing a new `tasks/` file → `VISION.md` (zakládá
    ho skill make-vision).
- „Build and generation": tři pravidla výše (Apple framework jméno modulu i s důvodem, `tuist generate` po novém
  souboru, `-collect-test-diagnostics never` v ukázkovém `xcodebuild test`). Jména modulů `SettingsHub`
  zmiň jako příklad.
- Dodrž „Writing Docs In This Repo": žádné „the template" ve větě, která má přežít bootstrap.

### 5. iOS 27

`IPHONEOS_DEPLOYMENT_TARGET` v `Project.swift` na `27.0`; v `README.md` › Requirements Xcode 27+ a iOS 27+.

## Mimo scope

- Srovnání rozjetých kopií dashboard skriptu v ostatních repech (keymoji, widget-coin, tempoo, calando, palettio).
- Pravidla pro snapshoty (task 04), views a lokalizaci (task 05), chyby (task 06), vydání (task 07).
- Úprava ukázkového tasku 01 (dvouúrovňové L10n klíče řeší task 05).

## Hotovo když

- `cmp scripts/generate_dashboard.py ~/Development/my-canadian-ios/scripts/generate_dashboard.py` nic nevypíše.
- `git ls-files tasks/dashboard.html` nic nevypíše a `python3 scripts/generate_dashboard.py --no-open` nehlásí
  žádné varování.
- Zkušební bootstrap na kopii (`cp -R` šablony do scratchpadu, tam `./setup.sh Sample`, Team ID přeskočit):
  `tasks/` obsahuje jen `01-example-task.md` a `README.md`, v `README.md` nejsou řádky 02+, `AGENTS.md` je pořád
  symlink na `CLAUDE.md`, výpis „Remaining mentions of template" nehlásí nic nového. Kopii pak smaž.
- `xcodebuild … build` projde s iOS 27.0.

## Rizika

- `setup.sh` maže `.git` a přejmenovává adresář — nikdy ho nespouštěj v pracovní kopii šablony, jen v kopii.
- Kanonický skript má jinou sadu bucketů priority než keymoji větev (žádné `v1.1+`, žádný `LEADING_BUCKETS`).
  Pro šablonu to nevadí: bucket `Template update` skončí abecedně na konci.

## Reference

- `~/.claude/CLAUDE.md` — „Task files must parse on the dashboard", „Save each memory in the layer it belongs to"
- `~/Development/my-canadian-ios/scripts/generate_dashboard.py` — kanonická kopie
- `~/Development/tempoo/CLAUDE.md` — „When to read what", „Where code goes" (Apple framework)
- `~/Development/widget-coin/CLAUDE.md`, `~/Development/keymoji/CLAUDE.md` — `tuist generate` po novém souboru
- `scripts/finalize_docs.sh`, `setup.sh`
