import 'package:fence_calculator/calculator/fence_calculator.dart';
import 'package:flutter_test/flutter_test.dart';

/// The 8 tests required by MILESTONE-1.md. All use the exact M1 formulas.
/// Run with: flutter test
void main() {
  FenceCalculation base({
    double length = 150,
    double height = 6,
    double spacing = 8,
    double panelWidth = 8,
    int gates = 0,
    double wastePercent = 10,
    String fenceType = 'Wood Privacy',
    double postPrice = 0,
    double panelPrice = 0,
    double picketPrice = 0,
    double railPrice = 0,
    double wirePrice = 0,
    double concretePrice = 0,
    double gatePrice = 0,
  }) {
    return FenceCalculator.calculate(
      length: length,
      height: height,
      spacing: spacing,
      panelWidth: panelWidth,
      picketWidth: 5.5,
      picketGap: 0,
      gates: gates,
      wastePercent: wastePercent,
      isMetric: false,
      fenceType: fenceType,
      postPrice: postPrice,
      panelPrice: panelPrice,
      picketPrice: picketPrice,
      railPrice: railPrice,
      wirePricePerUnit: wirePrice,
      concreteBagPrice: concretePrice,
      gatePrice: gatePrice,
    );
  }

  test('1. 150 ft, 8 ft spacing -> 19 sections, 20 line posts, 20 total',
      () {
    final r = base();
    expect(r.sections, 19); // ceil(150 / 8) = 19
    expect(r.linePosts, 20);
    expect(r.totalPosts, 20);
    expect(r.gatePosts, 0);
  });

  test('2. Same + 1 gate -> 2 gate posts, 22 total posts', () {
    final r = base(gates: 1);
    expect(r.gatePosts, 2);
    expect(r.totalPosts, 22);
    expect(r.linePosts, 20);
  });

  test('3. 150 ft, panel width 8 ft -> 19 panels', () {
    final r = base();
    expect(r.panels, 19);
  });

  test('4. Waste 10% on pickets, never on posts', () {
    // 100 ft at 5.5 in pickets: ceil(100*12 / 5.5) = ceil(218.18) = 219.
    // Waste 10% -> ceil(219 * 0.10) = 22, total 241.
    final r = base(
      length: 100,
      fenceType: 'Wood Picket',
      wastePercent: 10,
    );
    expect(r.pickets, 219);
    expect(r.picketWaste, 22);
    expect(r.picketsWithWaste, 241);
    // Posts get no waste: 100 ft / 8 ft = 13 sections -> 14 line posts.
    expect(r.totalPosts, 14);
    expect(r.concreteBags, 14);
  });

  test('5. Cost: 20 posts x \$10 + 19 panels x \$50 = \$1,150, \$7.67/ft',
      () {
    final r = base(
      gates: 1,
      postPrice: 10,
      panelPrice: 50,
      // Rails/wire/pickets are priced 0 here, so only posts+panels count.
      // Note: with 1 gate the total is 22 posts x \$10 = \$220, so this
      // test uses 0 gates to match the M1 worked example exactly.
    );
    // Re-run the exact M1 example: 0 gates, 20 posts, 19 panels.
    final exact = base(postPrice: 10, panelPrice: 50);
    expect(exact.totalPosts, 20);
    expect(exact.panels, 19);
    expect(exact.totalCost, 1150);
    expect(exact.costPerUnitLength.toStringAsFixed(2), '7.67');
    // The 1-gate variant costs 2 extra posts.
    expect(r.totalCost, 1170);
  });

  test('6. Chain Link 100 ft -> 100 ft wire, 2 rolls (50 ft each)', () {
    final r = base(length: 100, fenceType: 'Chain Link');
    expect(r.wireLength, 100);
    expect(r.wireRolls, 2); // ceil(100 / 50)
    expect(r.rails, 0); // Chain Link has no wood rails in M1
  });

  test('7. Rails by height: 6 ft -> 2 per section, 8 ft -> 3', () {
    final low = base(height: 6);
    expect(low.railsPerSection, 2);
    expect(low.rails, 19 * 2);
    final high = base(height: 8);
    expect(high.railsPerSection, 3);
    expect(high.rails, 19 * 3);
  });

  test('8. Length 0 throws ArgumentError, no divide-by-zero crash', () {
    expect(() => base(length: 0), throwsArgumentError);
    expect(() => base(length: -5), throwsArgumentError);
    expect(() => base(height: 0), throwsArgumentError);
    expect(() => base(spacing: 0), throwsArgumentError);
  });
}
