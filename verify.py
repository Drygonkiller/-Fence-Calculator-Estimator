"""Mirror of lib/calculator/fence_calculator.dart (M1 formulas).
Run: python3 verify.py  — no Flutter/Dart SDK needed in this VM.
"""
import math

def calc(length, height, spacing, panel_width, picket_width, picket_gap,
         gates, waste_pct, is_metric, fence_type,
         post_price=0, panel_price=0, picket_price=0, rail_price=0,
         wire_price=0, concrete_price=0, gate_price=0):
    if length <= 0:
        raise ValueError('Fence length must be greater than 0.')
    if height <= 0:
        raise ValueError('Fence height must be greater than 0.')
    if spacing <= 0:
        raise ValueError('Post spacing must be greater than 0.')
    if panel_width <= 0:
        raise ValueError('Panel width must be greater than 0.')
    gates = max(0, min(10, gates))
    waste_pct = max(0, min(25, waste_pct))
    sections = math.ceil(length / spacing)
    line_posts = sections + 1
    gate_posts = gates * 2
    total_posts = line_posts + gate_posts
    panels = math.ceil(length / panel_width)
    pitch = (picket_width + picket_gap) / (1000.0 if is_metric else 12.0)
    pickets = math.ceil(length / pitch) if pitch > 0 else 0
    height_limit = 1.8 if is_metric else 6.0
    rails_per_section = 2 if height <= height_limit else 3
    is_chain = fence_type == 'Chain Link'
    rails = 0 if is_chain else sections * rails_per_section
    wire_length = length if is_chain else 0
    roll_len = 15.0 if is_metric else 50.0
    wire_rolls = math.ceil(wire_length / roll_len) if is_chain else 0
    concrete = total_posts * 1
    def waste(base):
        return math.ceil(base * waste_pct / 100)
    picket_waste, rail_waste = waste(pickets), waste(rails)
    wire_waste = wire_length * waste_pct / 100
    pickets_w = pickets + picket_waste
    rails_w = rails + rail_waste
    wire_w = wire_length + wire_waste
    is_panel = fence_type not in ('Wood Picket', 'Chain Link')
    total = (total_posts * post_price
             + (panels * panel_price if is_panel else 0)
             + (pickets_w * picket_price if fence_type == 'Wood Picket' else 0)
             + rails_w * rail_price + wire_w * wire_price
             + concrete * concrete_price + gates * gate_price)
    return dict(sections=sections, line_posts=line_posts,
                gate_posts=gate_posts, total_posts=total_posts,
                panels=panels, pickets=pickets, picket_waste=picket_waste,
                pickets_with_waste=pickets_w, rails_per_section=rails_per_section,
                rails=rails, rails_with_waste=rails_w, rail_waste=rail_waste,
                wire_length=wire_length, wire_rolls=wire_rolls,
                concrete_bags=concrete, total_cost=total,
                cost_per_ft=total / length if length else 0)

def base(**kw):
    d = dict(length=150, height=6, spacing=8, panel_width=8,
             picket_width=5.5, picket_gap=0, gates=0, waste_pct=10,
             is_metric=False, fence_type='Wood Privacy')
    d.update(kw)
    return calc(**d)

passed = failed = 0
def check(name, cond, detail=''):
    global passed, failed
    if cond:
        passed += 1
        print(f'PASS: {name} {detail}')
    else:
        failed += 1
        print(f'FAIL: {name} {detail}')

r = base()
check('1. 150ft/8ft -> 19 sections, 20 line posts, 20 total',
      r['sections'] == 19 and r['line_posts'] == 20 and r['total_posts'] == 20,
      f"got sections={r['sections']} line={r['line_posts']} total={r['total_posts']}")
r = base(gates=1)
check('2. +1 gate -> 2 gate posts, 22 total',
      r['gate_posts'] == 2 and r['total_posts'] == 22,
      f"got gate={r['gate_posts']} total={r['total_posts']}")
r = base()
check('3. 150ft / 8ft panel -> 19 panels', r['panels'] == 19,
      f"got panels={r['panels']}")
r = base(length=100, fence_type='Wood Picket')
check('4. Waste 10% on pickets (219+22=241), never on posts (14)',
      r['pickets'] == 219 and r['picket_waste'] == 22
      and r['pickets_with_waste'] == 241 and r['total_posts'] == 14,
      f"got pickets={r['pickets']} waste={r['picket_waste']} "
      f"total={r['pickets_with_waste']} posts={r['total_posts']}")
r = base(post_price=10, panel_price=50)
check('5. Cost 20x$10 + 19x$50 = $1150, $7.67/ft',
      r['total_cost'] == 1150 and f"{r['cost_per_ft']:.2f}" == '7.67',
      f"got total=${r['total_cost']:.0f} per_ft=${r['cost_per_ft']:.2f}")
r = base(length=100, fence_type='Chain Link')
check('6. Chain Link 100ft -> 100ft wire, 2 rolls, 0 rails',
      r['wire_length'] == 100 and r['wire_rolls'] == 2 and r['rails'] == 0,
      f"got wire={r['wire_length']} rolls={r['wire_rolls']} rails={r['rails']}")
lo, hi = base(height=6), base(height=8)
check('7. Rails: 6ft -> 2/section (38), 8ft -> 3/section (57)',
      lo['rails_per_section'] == 2 and lo['rails'] == 38
      and hi['rails_per_section'] == 3 and hi['rails'] == 57,
      f"got 6ft={lo['rails_per_section']}/{lo['rails']} 8ft={hi['rails_per_section']}/{hi['rails']}")
try:
    base(length=0)
    check('8. Length 0 raises error (no divide-by-zero)', False, 'no error raised')
except ValueError as e:
    check('8. Length 0 raises error (no divide-by-zero)', True, f'raised: {e}')

print(f'\nResult: {passed}/8 passed, {failed} failed')
print('Backyard Test (150ft Wood Privacy, 1 gate, $10 post, $50 panel):')
bt = base(gates=1, post_price=10, panel_price=50)
print(f"  line_posts={bt['line_posts']} gate_posts={bt['gate_posts']} "
      f"total_posts={bt['total_posts']} panels={bt['panels']} "
      f"total=${bt['total_cost']:.0f} per_ft=${bt['cost_per_ft']:.2f}")
