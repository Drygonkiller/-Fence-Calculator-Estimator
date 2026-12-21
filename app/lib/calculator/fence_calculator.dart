/// Pure calculation logic for Fence Calculator & Estimator.
///
/// No Flutter, no database, no I/O here — so it can be unit-tested alone.
/// Every quantity is rounded UP to a whole number. Never a fraction of a
/// post, panel or bag. Length 0 or negative returns an error, never a
/// divide-by-zero crash.
///
/// Units: the caller passes lengths in the project's own unit (feet or
/// metres). Picket width / gap are passed in INCHES for imperial projects
/// and MILLIMETRES for metric projects. The calculator converts them to
/// the project unit internally (12 in = 1 ft, 1000 mm = 1 m).
///
/// M1 simplifications (deliberate, see RESEARCH.md):
/// - rails_per_section is 2 when height <= 6 ft (1.8 m), else 3.
/// - concrete is 1 bag (50 lb / 25 kg) per post, for every post.
/// - waste applies ONLY to pickets, rails and wire — never to posts,
///   panels or gates.
class FenceCalculation {
  const FenceCalculation({
    required this.sections,
    required this.materials,
    required this.labour,
    required this.tax,
    required this.markup,
    required this.linePosts,
    required this.gatePosts,
    required this.totalPosts,
    required this.panels,
    required this.pickets,
    required this.picketsWithWaste,
    required this.picketWaste,
    required this.railsPerSection,
    required this.rails,
    required this.railsWithWaste,
    required this.railWaste,
    required this.wireLength,
    required this.wireWithWaste,
    required this.wireWaste,
    required this.wireRolls,
    required this.concreteBags,
    required this.totalCost,
    required this.costPerUnitLength,
    required this.hasPrices,
  });

  final double materials, labour, tax, markup;
  final int sections;
  final int linePosts;
  final int gatePosts;
  final int totalPosts;
  final int panels;
  final int pickets;
  final int picketsWithWaste;
  final int picketWaste;
  final int railsPerSection;
  final int rails;
  final int railsWithWaste;
  final int railWaste;
  final double wireLength;
  final double wireWithWaste;
  final double wireWaste;
  final int wireRolls;
  final int concreteBags;
  final double totalCost;
  final double costPerUnitLength;
  final bool hasPrices;
}

class FenceCalculator {
  /// Calculates a full materials list.
  ///
  /// Throws [ArgumentError] when [length], [height] or [spacing] is
  /// not a positive finite number. Callers must catch it and show a
  /// field error — the app must never crash on bad input.
  static FenceCalculation calculate({
    required double length,
    required double height,
    required double spacing,
    required double panelWidth,
    required double picketWidth,
    required double picketGap,
    required int gates,
    required double wastePercent,
    required bool isMetric,
    required String fenceType,
    required double postPrice,
    required double panelPrice,
    required double picketPrice,
    required double railPrice,
    required double wirePricePerUnit,
    required double concreteBagPrice,
    required double gatePrice,
    List<double> runs = const [],
    int? sharedCorners,
    double hours = 0,
    double rate = 0,
    double taxPercent = 0,
    double markupPercent = 0,
  }) {
    if (length.isNaN || length <= 0) {
      throw ArgumentError('Fence length must be greater than 0.');
    }
    if (height.isNaN || height <= 0) {
      throw ArgumentError('Fence height must be greater than 0.');
    }
    if (spacing.isNaN || spacing <= 0) {
      throw ArgumentError('Post spacing must be greater than 0.');
    }
    if (panelWidth.isNaN || panelWidth <= 0) {
      throw ArgumentError('Panel width must be greater than 0.');
    }
    final lengths = runs.isEmpty ? [length] : runs;
    if (lengths.any((v) => !v.isFinite || v <= 0)) {
      throw ArgumentError('Invalid run length');
    }
    length = lengths.reduce((a, b) => a + b);
    final safeGates = gates.clamp(0, 10 * lengths.length);
    final double safeWaste = wastePercent.clamp(0, 25);

    final int sections =
        lengths.fold<int>(0, (sum, v) => sum + (v / spacing).ceil());
    final int linePosts =
        sections + lengths.length - (sharedCorners ?? lengths.length - 1);
    final int gatePosts = safeGates * 2;
    final int totalPosts = linePosts + gatePosts;

    final int panels = (length / panelWidth).ceil();

    // Pickets: length in the project unit, picket width+gap converted
    // from inches (imperial) or millimetres (metric) to that unit.
    final double picketPitch = isMetric
        ? (picketWidth + picketGap) / 1000.0
        : (picketWidth + picketGap) / 12.0;
    final int pickets = picketPitch > 0 ? (length / picketPitch).ceil() : 0;

    // Rails: 2 per section up to 6 ft / 1.8 m, else 3. Not for Chain Link.
    final double heightLimit = isMetric ? 1.8 : 6.0;
    final int railsPerSection = height <= heightLimit ? 2 : 3;
    final bool isChainLink = fenceType == 'Chain Link';
    final int rails = isChainLink ? 0 : sections * railsPerSection;

    // Chain Link wire: length is the wire length; rolls are 50 ft / 15 m.
    final double wireLength = isChainLink ? length : 0;
    final double rollLength = isMetric ? 15.0 : 50.0;
    final int wireRolls = isChainLink ? (wireLength / rollLength).ceil() : 0;

    final int concreteBags = totalPosts * 1;

    // Waste: ONLY on pickets, rails and wire. Never on posts/panels/gates.
    int wasteFor(int base) => (base * safeWaste / 100).ceil();
    final int picketWaste = wasteFor(pickets);
    final int railWaste = wasteFor(rails);
    final double wireWaste = wireLength * safeWaste / 100;
    final int picketsWithWaste = pickets + picketWaste;
    final int railsWithWaste = rails + railWaste;
    final double wireWithWaste = wireLength + wireWaste;

    final bool isPanelType = fenceType != 'Wood Picket' && !isChainLink;
    final double materials = (totalPosts * postPrice) +
        (isPanelType ? panels * panelPrice : 0) +
        (fenceType == 'Wood Picket' ? picketsWithWaste * picketPrice : 0) +
        (railsWithWaste * railPrice) +
        (wireWithWaste * wirePricePerUnit) +
        (concreteBags * concreteBagPrice) +
        (safeGates * gatePrice);
    final labour = hours * rate,
        tax = materials * taxPercent / 100,
        markup = (materials + labour) * markupPercent / 100;
    final totalCost = materials + labour + tax + markup;
    final bool hasPrices = labour > 0 ||
        postPrice > 0 ||
        panelPrice > 0 ||
        picketPrice > 0 ||
        railPrice > 0 ||
        wirePricePerUnit > 0 ||
        concreteBagPrice > 0 ||
        gatePrice > 0;
    final double costPerUnitLength = length > 0 ? totalCost / length : 0;

    return FenceCalculation(
      sections: sections,
      materials: materials,
      labour: labour,
      tax: tax,
      markup: markup,
      linePosts: linePosts,
      gatePosts: gatePosts,
      totalPosts: totalPosts,
      panels: panels,
      pickets: pickets,
      picketsWithWaste: picketsWithWaste,
      picketWaste: picketWaste,
      railsPerSection: railsPerSection,
      rails: rails,
      railsWithWaste: railsWithWaste,
      railWaste: railWaste,
      wireLength: wireLength,
      wireWithWaste: wireWithWaste,
      wireWaste: wireWaste,
      wireRolls: wireRolls,
      concreteBags: concreteBags,
      totalCost: totalCost,
      costPerUnitLength: costPerUnitLength,
      hasPrices: hasPrices,
    );
  }

  /// One-line money formatting used by the results screen.
  static String money(double value) => '\$${value.toStringAsFixed(2)}';

  /// The plain-text share summary (no PDF in M1).
  static String shareText({
    required String projectName,
    required String fenceType,
    required double length,
    required double height,
    required String unitLabel,
    required FenceCalculation result,
    required double wastePercent,
  }) {
    final buf = StringBuffer();
    buf.writeln('Fence Calculator & Estimator');
    buf.writeln('$projectName — $fenceType');
    buf.writeln(
        'Length: ${length.toStringAsFixed(1)} $unitLabel, Height: ${height.toStringAsFixed(1)} $unitLabel');
    buf.writeln('Posts: ${result.totalPosts} '
        '(${result.linePosts} line + ${result.gatePosts} gate)');
    if (fenceType == 'Wood Picket') {
      buf.writeln(
          'Pickets: ${result.pickets} + ${result.picketWaste} waste = ${result.picketsWithWaste}');
    } else if (fenceType != 'Chain Link') {
      buf.writeln('Panels: ${result.panels}');
    }
    if (fenceType == 'Chain Link') {
      buf.writeln(
          'Wire: ${result.wireLength.toStringAsFixed(1)} $unitLabel (${result.wireRolls} rolls)');
    }
    buf.writeln(
        'Rails: ${result.rails} + ${result.railWaste} waste = ${result.railsWithWaste}');
    buf.writeln('Concrete bags (50 lb / 25 kg): ${result.concreteBags}');
    buf.writeln('Waste allowance: ${wastePercent.toStringAsFixed(0)}% '
        '(cut materials only)');
    if (result.hasPrices) {
      buf.writeln('Total cost: ${money(result.totalCost)}');
      buf.writeln('Cost per $unitLabel: ${money(result.costPerUnitLength)}');
    }
    buf.writeln('Estimates for planning only. Check local codes and '
        'supplier prices before ordering.');
    return buf.toString();
  }
}
