# Fence Calculator & Estimator — Final App Prompt (paste whole to Codex)

Paste the prompt below into Codex whole. Do not paste it in parts.

```
You are building the FINAL version of Fence Calculator & Estimator from the design and the M1 code already in GitHub. Do not start from zero.

READ FIRST — IN THIS ORDER
1. Repo: https://github.com/Drygonkiller/-Fence-Calculator-Estimator.git — note the repo name starts with a hyphen, use the URL exactly. Branch main, head 31ae2c2 (M1 code in app/).
2. Read DESIGN.md in the repo root (full final design) and app/README.md and app/lib/calculator/fence_calculator.dart. DESIGN.md is the source of truth. Keep every M1 formula exactly — do not "fix" the M1 simplifications (rails 2 if <=6 ft else 3, concrete 1 bag per post, waste only on pickets/rails/wire).
3. Existing M1 code already has: Home saved-projects list, project form, results screen, sqflite database, calculator + 8 tests, dark green #1B5E20 theme, package com.praveen.fencecalculator, app name Fence Calculator & Estimator. Keep it, extend it, do not rewrite it from scratch unless a file is broken.

GOAL — FINAL APP
Build the complete, Play-ready (but NOT yet published) final app: M1 + multi-run corners, price book, PDF share, labour/tax/markup, search/sort, AdMob test ads only. Fully offline except ads. No Firebase, no backend, no API, no account, no login.

FINAL FEATURES — ADD THESE TO M1, KEEP ALL M1 FEATURES
1. Multi-run projects: a project has 1+ straight runs, each with its own length and gates. Corners share a post: line_posts = sum over runs of (ceil(run_length/spacing)+1) minus shared_corners. A single-run project must still give the exact M1 numbers.
2. Slope choice per project: Step or Rack (display only on results/PDF, do not change quantities).
3. Price Book: one saved price per item (post, panel, picket, rail, wire per ft/m, concrete bag, gate), used as default for new projects, editable in Settings / Price Book screen. Saved on device, survives app updates.
4. Labour / tax / markup (all optional, default 0): labour hours + rate, tax % on materials only, markup % on materials+labour. Show each line: materials total, + labour, + tax, + markup = grand total, and cost per ft/m = grand total / total_length.
5. Share PDF: clean PDF with project name, date, fence type, length, height, full materials list with quantities (base + waste), all costs, grand total, and disclaimer "Estimates for planning only. Check local codes, post depth and supplier prices before ordering." Use pdf + printing packages. Keep Share Text from M1 as well.
6. Home: add search box and sort by date / cost / name. Keep New, Duplicate, Delete (confirm), Rename.
7. Ads — final only: banner on Home and Results only, using Google AdMob TEST IDs only. Interstitial after Save, at most once per 3 saves, never on first save, never during calculation. Do NOT use a real AdMob ID, do NOT ask for one, do NOT put any secret or key in code or chat.
8. Settings: units ft/m, currency USD default, default waste 10%, default spacing 8 ft.
9. Design: keep M1 design — white background, dark green header #1B5E20, dark text, one green accent button, large fields/buttons, English only. No stock photos.

CALCULATOR — CORRECTED CHECK (USE THIS, NOT THE OLD M1 PROMPT NUMBER)
- 150 ft, Wood Privacy, 6 ft, 8 ft spacing, 1 gate, post $10, panel $50, waste 10%, no labour/tax/markup = 20 line posts, 2 gate posts, 22 total, 19 panels, 38 rails + 4 waste = 42, 22 concrete bags, $1,170 total, $7.80/ft.
- $1,150 / $7.67 is the 0-gate total only (20 posts). Do not expect $1,150 for the 1-gate test.

TESTS — REQUIRED
- Keep all 8 M1 tests in test/fence_calculator_test.dart and make them pass.
- Add tests 9-14 from DESIGN.md §10: multi-run shared corner, price book default, waste on rails not posts, tax/markup maths, length/height/spacing 0 errors, save-reopen identical.
- Run flutter analyze (must be clean) and flutter test (all must pass). Fix failures yourself, do not report "tests failed".

GIT AND PUSH
- Work in the existing repo clone. Do not create a new repo.
- Commit with message: "Final app: multi-run, price book, PDF, labour/tax/markup, test ads"
- Push to origin main on https://github.com/Drygonkiller/-Fence-Calculator-Estimator.git and report the exact commit hash. A push is only done when you can show the hash.
- Do NOT add .github/workflows, google-services.json, any API key, secret, or real AdMob ID.

STOP AND REPORT BLOCKED — DO NOT ASK THE USER FOR TERMINAL COMMANDS
- If you hit a login, billing, credential, paid-plan or licence step, stop that step and report BLOCKED with the exact error. Never ask the user for a password, and never ask the user to run PowerShell, cmd, ADB or logcat commands.
- The user only taps on the phone and reports what he sees. You do all terminal / ADB work yourself in your own session. If your session cannot reach the device, fix your own session or report BLOCKED with the exact error.

MANDATORY FINISH BLOCK — A MILESTONE IS NOT DONE WHEN IT ONLY BUILDS
1. Run flutter analyze — must be clean.
2. Run flutter test — all tests must pass.
3. Build and install DIRECTLY on the user's Galaxy A25 with flutter run (or adb install -r). Do not build an APK or bundle file. Do not ask the user to install it himself.
4. Launch the app on the phone and run the full real flow:
   a. Create "Backyard Test", Wood Privacy, 150 ft, 6 ft, 8 ft spacing, 1 gate, waste 10%, post $10, panel $50. Check: 22 total posts, 19 panels, 42 rails, $1,170 total, $7.80/ft.
   b. Save it, go Home, reopen it — inputs and results must match.
   c. Add a second run of 50 ft, save, check the shared-corner post count changes correctly.
   d. Share as Text and as PDF — both must open.
   e. Edit length to 100 ft, save, check numbers change. Delete the test project.
5. Report: commit hash, flutter analyze result, test count passed / failed, what was installed, the exact phone flow above with pass/fail for each step, and what remains unverified. Do not call it done or clean until the phone flow has passed.
```
