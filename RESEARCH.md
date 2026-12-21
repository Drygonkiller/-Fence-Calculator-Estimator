# Fence Calculator & Estimator — Deep Research (2026-12-21)

Researched by buddy (subagent) on 2026-12-21. Sources are web pages read that day.
M1 spec in `MILESTONE-1.md` is authoritative where it simplifies a real-world rule;
differences are noted, not silently changed.

## 1. Post spacing and panels

- "Eight feet for standard prebuilt panels, six to eight feet for board-by-board wood fences — six feet for a stiffer six-foot privacy fence or windy sites — and eight to ten feet for chain-link line posts." — https://figurotools.tech/fence-post-spacing-checklist
- "Prebuilt wood panels | 8 ft (panel width) | Panels are manufactured 8 ft wide; posts must land at panel joints" — same source.
- "The standard fence post spacing is 8 feet on center for wood privacy, picket, and vinyl fence, 8 to 10 feet for chain link" — https://www.mybuilderbase.com/guides/outdoor/fence-basics/
- "Standard fence panel sizes in the United States are 6 feet and 8 feet wide by 4, 5, or 6 feet tall for wood privacy panels" — same source.
- "Divide its length by 8, round up, and you have the number of sections" / "The quick way is the total length divided by 8, plus one [posts]." — https://buildreadyguide.com/blog/fence-post-spacing
- M1 choice: default spacing 8 ft / 2.4 m, panel width 8 ft / 2.4 m, editable 4–10 ft. This matches the US standard.

## 2. Pickets and rails

- "a 1x6 picket is 5½ inches, not 6" and "Butted privacy: the board's actual width. 1x6 = 5.5″. Spaced pickets: width plus gap. 1x6 with a 2″ gap = 7.5″." — https://www.fencelevel.com/fence-picket-calculator
- "An 8 ft section of 6 ft privacy fence takes 18 butted 1x6 pickets" — same source (18 × 5.5 in = 99 in ≈ 8 ft, consistent).
- "Rails are simply rails per section times sections: two up to 4 ft tall, three at 5–6 ft, four above that." — https://www.fencelevel.com/fence-picket-calculator
- Also: "each section takes two horizontal rails on a fence up to 5 ft tall, and three rails at 6 ft" — https://probuildcalcs.com/fence-calculator/
- M1 SIMPLIFICATION (kept): rails_per_section = 2 if height <= 6 ft, else 3. Real guides use 2 / 3 / 4 by height; M1 deliberately uses only 2 / 3 for a first milestone. Do not "fix" this in M1 — it is a spec decision, and the unit tests assert it.

## 3. Chain link wire and concrete

- "Fabric is sold by height in 50-ft rolls." / "50 ft of 4 ft chain link takes 1 roll of fabric" — https://gablemath.com/fence/chain-link-fence-calculator/50-ft-4-ft-chain-link
- "Chain link fabric is sold in 50 ft rolls at the height of the fence." — https://twocutweb.com/tools/chain-link-fence-bill/
- "About one 50 lb bag of fast-setting concrete per line post and two per terminal post" — https://twocutweb.com/tools/chain-link-fence-bill/ and https://www.calcbuilt.com/chain-link-fence-calculator/
- "One 50 lb bag of fast-setting concrete fills about 0.5 cu ft. A typical 4x4 post hole takes 1–2 bags per post." — https://dixonappstudio.com/blog/fence-cost-calculator-guide/
- M1 SIMPLIFICATION (kept): concrete_bags = total_posts × 1 (50 lb / 25 kg bag). Terminal posts in real life take 2 bags; M1 uses 1 for every post for simplicity. Note this in the app's disclaimer, do not change the formula in M1.
- M1 wire rolls: ceil(wire_length / 50 ft) imperial, ceil(wire_length / 15 m) metric.

## 4. Waste allowance

- FenceWalk: "A spare allowance, 10% to start, goes on the cut materials, never on posts or panels." — https://clearstackapps.com/apps/fencewalk
- "Plus automatic 10% overage recommendations to account for cuts and mistakes." — https://apps.apple.com/st/app/fence-calculator-estimator/id6757995799
- "order = net x (1 + waste%)" / "Typical range: Straight 10% · cut-up 15% · diagonal/complex 20%." — https://www.atlascalcs.com/fence-waste-calculator
- M1 rule (followed exactly): waste % (default 10%, 0–25%) applies ONLY to pickets, rails and wire. Never to posts, panels or gates. Waste quantity = ceil(base × waste% / 100), shown as base + waste = total.

## 5. Core formulas (trusted by fence professionals)

- "Posts = (Length / Spacing) + 1" / "Pickets = Length / (Width + Gap)" — https://apps.apple.com/st/app/fence-calculator-estimator/id6757995799
- "posts = (linear feet / spacing) + 1 per run + 1 per corner + 1 per gate side" / "panels = linear feet / panel width (typically 6 or 8 ft)" — https://dixonappstudio.com/blog/fence-cost-calculator-guide/
- M1 formulas (authoritative, all ceil / round-up, no fractions):
  - sections = ceil(length / spacing); line_posts = sections + 1; gate_posts = gates × 2; total_posts = line_posts + gate_posts
  - panels = ceil(length / panel_width); pickets = ceil(length_in_units / (picket_width + gap))
  - rails = sections × rails_per_section (2 if height ≤ 6 ft / 1.8 m, else 3; not for Chain Link)
  - wire_length = length; wire_rolls = ceil(wire_length / 50 ft or 15 m) (Chain Link only)
  - concrete_bags = total_posts × 1
  - total_cost = posts×post_price + panels×panel_price + pickets_with_waste×picket_price + rails_with_waste×rail_price + wire_with_waste×wire_price + concrete×bag_price + gates×gate_price
  - cost_per_unit_length = total_cost / length

## 6. Competitors (AppBrain / Play, checked 2026-12-21 by parent agent)

| App | Total installs | Last 30 days | Notes |
|---|---|---|---|
| Smart Fencing Calculator (DixonAppStudio) | 57 | 29 | Most complete: Fence Line Planner, 12+ fence types, drawn plan, shopping list, PDF/quote. Saved projects are a Pro (paid) feature. |
| Fence Calculator - Estimator (Rizvan Adzhoyan) | 330 | 23 | "Fence material & cost calculator. Wood, chain link, vinyl, metal. Offline." |
| GateCraft - Gate & Fence Calc. | 6,700 | 54 | Gate-focused, professional, offline, no ads. Largest of the dedicated apps. |
| Fence Calculator & Estimator (Trade2Money) | 9 | 7 | Launched Sep 2026, same name as this app. |
| FenceWalk | — | — | $4.99 once, GPS walk-the-line, 6 fence types, 10% spare on cut materials only, jobs stay on phone, no account. |
| Fence Calculator & Quote Maker | — | — | First release Dec 2026, 3D view, Pro €4.99/mo, PDF quotes. |

No dedicated fence calculator has 100k+ installs. Low competition AND low proven demand.
Gap this app fills in M1: saved projects FREE (not Pro), fully offline, simple single-screen flow, no account, no GPS/3D complexity, exact waste rule shown openly. That is the M1 differentiator — not more fence types.

## 7. Keyword volume (checked 2026-12-21 by parent agent)

- "fence calculator" ~9,000 US searches/mo (11,000 worldwide), peak 16,000 Mar 2026.
- "fence cost calculator" ~2,000/mo; "fence post depth calculator" 2,900; "picket fence calculator" 2,300.
- App name locked: **Fence Calculator & Estimator** (28 chars, fits Play 30-char title limit).

## 8. What M1 does NOT do (deliberately)

- No ads, no analytics, no Firebase, no backend, no login.
- No GPS walk, no 3D view, no PDF quote, no multi-run corner sharing (M1 uses one total length; corners/gates are counted as gate posts only).
- No labour cost, tax, markup or permit cost in M1 — materials + gates only.
- Disclaimer needed in-app: "Estimates for planning only. Check local codes, post depth and supplier prices before ordering."
