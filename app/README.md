# Fence Calculator & Estimator — Milestone 1

Offline fence material calculator with saved projects. Flutter, Android first.
Package: `com.praveen.fencecalculator`. Display name: **Fence Calculator & Estimator**.

## What M1 does

- New / edit project: fence type (Wood Privacy, Wood Picket, Vinyl, Chain Link, Composite, Aluminium / Ornamental), total length, height, post spacing, panel width, picket width/gap, gates, waste % (default 10%), prices per item, feet/metres toggle.
- Calculates: sections, line + gate posts, panels, pickets, rails (2 per section ≤ 6 ft, else 3), chain-link wire + rolls (50 ft / 15 m), concrete bags (1 per post, 50 lb / 25 kg), waste ONLY on pickets/rails/wire, total cost + cost per ft/m.
- Saved projects (sqflite, on the phone only): list, open, edit, duplicate, delete.
- Results screen: grouped materials list with waste split, Share as plain text (no PDF in M1).
- No ads, no Firebase, no backend, no login, no analytics in M1.

## Formulas (exact)

- sections = ceil(length / spacing); line_posts = sections + 1; gate_posts = gates × 2
- panels = ceil(length / panel_width); pickets = ceil(length / (picket width + gap))
- rails = sections × rails_per_section; wire_rolls = ceil(wire_length / 50 ft or 15 m)
- concrete_bags = total_posts × 1; waste = ceil(base × waste% / 100) on pickets/rails/wire only

Worked check: 150 ft Wood Privacy, 6 ft, 8 ft spacing, 1 gate, post $10, panel $50 → 20 line posts, 2 gate posts, 22 total, 19 panels, $1,150 total, $7.67/ft.

## How Codex runs it on Praveen's PC (Galaxy A25)

Do NOT build an APK or bundle. Do NOT ask Praveen to run terminal / ADB commands.

```bash
cd <repo clone>
flutter pub get
flutter analyze
flutter test
flutter run
```

`flutter run` installs directly on the connected Galaxy A25, launches the app, and runs the full real flow from `MILESTONE-1.md` §4: create "Backyard Test" (150 ft, 6 ft, 8 ft spacing, 1 gate, post $10, panel $50), check 22 posts / 19 panels / $1,150 / $7.67 per ft, save, reopen, edit length to 100 ft, delete the test project. Report the commit hash, analyze result, test count and phone flow pass/fail.

## Project layout

```
lib/main.dart                  App entry, dark-green theme (#1B5E20)
lib/models/project.dart        FenceProject model + defaults + sqflite mapping
lib/calculator/fence_calculator.dart   Pure logic, no Flutter — unit-tested
lib/database/database_helper.dart    sqflite CRUD
lib/screens/home_screen.dart         Saved projects list
lib/screens/project_form_screen.dart New / edit form
lib/screens/results_screen.dart      Materials list + cost + share
test/fence_calculator_test.dart       8 M1 tests
```

Research notes: `../RESEARCH.md`. M1 spec: `../MILESTONE-1.md`.
Disclaimer in-app: estimates for planning only — check local codes, post depth and supplier prices before ordering.
