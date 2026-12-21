# Fence Calculator & Estimator — Full Design (Final App)

App name: **Fence Calculator & Estimator** (28 chars, Play title limit 30)
Package: `com.praveen.fencecalculator`
Repo: https://github.com/Drygonkiller/-Fence-Calculator-Estimator (main, head 31ae2c2 on 2026-12-21, M1 code already in `app/`)
Stack: Flutter + Dart, Android first, fully offline, no Firebase, no backend, no account, no login.
Source of truth: this DESIGN.md + the M1 code in `app/`. Where this design simplifies a real rule, the simplification is stated and kept.

## 1. Goal
A homeowner or contractor opens the app, makes a fence project in under 1 minute, gets an exact materials list and cost, saves it on the phone, and shares it as text or PDF. Saved projects are FREE — that is the gap vs Smart Fencing Calculator, where saved projects are a paid Pro feature.

## 2. Steps / screens (in order)
1. **Home — Saved Projects:** list (name, type, length, total cost, edited date), search box, sort by date / cost / name. Tap to open. New Project, Duplicate, Delete (confirm), Rename.
2. **Project Form:** name, fence type, unit toggle ft/m, currency USD default, runs (see §3), height, spacing, panel width, picket width+gap, gates, waste %, prices (§5), labour/tax/markup (optional, §5).
3. **Results — Materials List:** grouped Posts / Panels-Pickets / Rails / Wire / Concrete / Gates, each row quantity + waste split + unit price + line cost. Total cost, cost per ft/m, length, type, height. Buttons: Save, Save As New, Share Text, Share PDF, Edit Inputs.
4. **Price Book:** saved supplier prices per item, reused across projects, editable, CSV import/export is NOT in final — manual edit only.
5. **Settings:** units ft/m, currency, default waste 10%, default spacing 8 ft, disclaimer text.

## 3. Fence types and runs
Types: Wood Privacy, Wood Picket, Vinyl, Chain Link, Composite, Aluminium / Ornamental.
Runs: a project has 1 or more straight runs. Each run has its own length and gates. Corners share a post: total line posts = sum over runs of (ceil(run_length/spacing)+1) minus (number_of_shared_corners). For M1 compatibility, a single-run project must give the M1 numbers exactly.
Slope: Step or Rack choice per project (affects rails only in display note in final — do not change quantities for slope in final, show the choice on the PDF).

## 4. Calculator — exact formulas (CORRECTED)
- sections per run = ceil(run_length / post_spacing)
- line_posts = sum(sections+1) - shared_corners
- gate_posts = total_gates * 2
- total_posts = line_posts + gate_posts
- panels = ceil(total_length / panel_width) — Wood Privacy, Vinyl, Composite, Aluminium
- pickets = ceil(total_length / (picket_width + gap)) — Wood Picket only
- rails_per_section = 2 if height <= 6 ft (1.8 m), else 3
- rails = total_sections * rails_per_section — not for Chain Link
- wire_length = total_length — Chain Link only; wire_rolls = ceil(wire_length / 50 ft) or / 15 m
- concrete_bags = total_posts * 1 (50 lb / 25 kg bag)
- Waste: default 10%, editable 0–25%, applies ONLY to pickets, rails, wire. Never to posts, panels, gates. waste_qty = ceil(base * waste% / 100). Show base + waste = total.
- Costs: materials total = posts*post_price + panels*panel_price + pickets_with_waste*picket_price + rails_with_waste*rail_price + wire_with_waste*wire_price + concrete*bag_price + gates*gate_price. Labour (optional hours * rate), tax % (optional, on materials only), markup % (optional). Grand total = materials + labour, then tax, then markup — show each line. Cost per ft/m = grand_total / total_length.
- Round all quantities UP to whole numbers. No divide by zero: length/height/spacing <= 0 returns an error, never crashes.
- **CORRECTED CHECK:** 150 ft, Wood Privacy, 6 ft, 8 ft spacing, 1 gate, post $10, panel $50, waste 10%, no labour/tax/markup = 20 line posts, 2 gate posts, 22 total, 19 panels, 38 rails + 4 waste = 42, 22 concrete bags, **$1,170 total, $7.80/ft**. $1,150 / $7.67 is the 0-gate total only.

## 5. Prices, labour, tax
- Per-project prices: post, panel, picket, rail, wire per ft/m, concrete bag, gate — all optional, default 0, saved with project.
- Price Book: one saved price per item, used as default for new projects, editable any time.
- Labour: hours + rate per hour, optional. Tax % optional. Markup % optional. If all are 0, show materials total only.

## 6. Share
- Share Text: plain-text summary (project name, type, length, materials with quantities, total cost, cost per ft).
- Share PDF: clean PDF with the same list, project name, date, total, disclaimer "Estimates for planning only. Check local codes, post depth and supplier prices before ordering." PDF uses the `pdf` + `printing` Flutter packages. No logo in final.
- Save Project must work offline and reopen with exactly the same inputs and results.

## 7. Ads (final only, NOT in M1)
- Banner ad on Home and Results only, using Google AdMob TEST IDs in the build. Interstitial after Save, at most once per 3 saves, never on first save, never during calculation.
- Do NOT put a real AdMob ID or any secret in the code or in chat. Real IDs are swapped in by Praveen before Play release only.
- No analytics, no telemetry, no external network calls except ads.

## 8. Design
- White background, dark green header #1B5E20, dark text, one green accent button. Large fields and buttons, contractor-friendly. English only in final. No stock photos. One small fence illustration is allowed on the empty Home state only.

## 9. Data
- sqflite, on-device only. Tables: projects, price_book. No destructive migration: an update must keep old projects, prices and settings.
- .gitignore covers build/, .dart_tool/, *.keystore. Never push google-services.json, keys, secrets, or .github/workflows.

## 10. Tests (final, must all pass)
Keep all 8 M1 tests, plus:
9. Multi-run: two runs 100 ft + 50 ft, 8 ft spacing, 1 shared corner = sections 13+7=20, line posts 21-1=20? — compute in test: (13+1)+(7+1)-1 = 21 line posts.
10. Price Book default fills a new project price.
11. Waste 10% on rails 38 = 38+4=42, waste on posts = 0.
12. Tax/markup: materials $1,170 + labour 0, tax 0, markup 0 = $1,170. With tax 10% = $1,287.
13. Length 0, height 0, spacing 0 all return errors, no crash.
14. Save → reopen returns identical inputs and results.

## 11. Play Store listing (for later, not in the build)
- Title: Fence Calculator & Estimator
- Short description: Fence material & cost calculator: posts, panels, wire, gates.
- Long description must repeat: fence calculator, fence cost calculator, fence estimator, posts, panels, pickets, rails, wire, concrete, gates, waste, saved projects, offline.
- Category: Tools. No claim of IRD / code approval. Disclaimer in listing: estimates for planning only.
- Tags (managed, in order — first 5 go in Play Console > Store presence > Manage tags): fence calculator, fence cost calculator, fence estimator, fence material calculator, fence post calculator. Extra keywords for the long description only: picket fence calculator, privacy fence cost calculator, chain link fence calculator. Full listing in PLAY-LISTING.md.

## 12. What final does NOT do
No GPS walk, no 3D view, no account, no cloud sync, no login, no camera measurement, no supplier API. Labour/tax/markup are simple inputs only, not a quote system.
