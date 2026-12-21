import 'dart:convert';
import '../calculator/fence_calculator.dart';

/// One saved fence project. Stored locally with sqflite, never uploaded.
///
/// All lengths are in the project's own unit: feet when [isMetric] is
/// false, metres when true. Picket width / gap are in inches (imperial)
/// or millimetres (metric) — see `lib/calculator/fence_calculator.dart`.
class FenceProject {
  FenceProject({
    this.id,
    this.options = const {},
    required this.name,
    required this.fenceType,
    required this.length,
    required this.height,
    required this.spacing,
    required this.panelWidth,
    required this.picketWidth,
    required this.picketGap,
    required this.gates,
    required this.gateWidth,
    required this.wastePercent,
    required this.postPrice,
    required this.panelPrice,
    required this.picketPrice,
    required this.railPrice,
    required this.wirePricePerUnit,
    required this.concreteBagPrice,
    required this.gatePrice,
    required this.isMetric,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  /// The six fence types offered in M1.
  static const List<String> fenceTypes = <String>[
    'Wood Privacy',
    'Wood Picket',
    'Vinyl',
    'Chain Link',
    'Composite',
    'Aluminium / Ornamental',
  ];

  final Map<String, dynamic> options;
  String get currency => options['currency'] ?? 'USD';
  String money(num n) =>
      (currency == 'USD' ? r'$' : '$currency ') + n.toStringAsFixed(2);
  String get slope => options['slope'] ?? 'Step';
  List get runs =>
      options['runs'] ??
      [
        [length, gates, false]
      ];
  FenceCalculation estimate() => FenceCalculator.calculate(
      runs: [for (final r in runs) (r[0] as num).toDouble()],
      sharedCorners: runs.skip(1).where((r) => r[2] == true).length,
      hours: options['hours'] ?? 0.0,
      rate: options['rate'] ?? 0.0,
      taxPercent: options['tax'] ?? 0.0,
      markupPercent: options['markup'] ?? 0.0,
      length: length,
      height: height,
      spacing: spacing,
      panelWidth: panelWidth,
      picketWidth: picketWidth,
      picketGap: picketGap,
      gates: gates,
      wastePercent: wastePercent,
      isMetric: isMetric,
      fenceType: fenceType,
      postPrice: postPrice,
      panelPrice: panelPrice,
      picketPrice: picketPrice,
      railPrice: railPrice,
      wirePricePerUnit: wirePricePerUnit,
      concreteBagPrice: concreteBagPrice,
      gatePrice: gatePrice);
  final int? id;
  final String name;
  final String fenceType;
  final double length;
  final double height;
  final double spacing;
  final double panelWidth;
  final double picketWidth;
  final double picketGap;
  final int gates;
  final double gateWidth;
  final double wastePercent;
  final double postPrice;
  final double panelPrice;
  final double picketPrice;
  final double railPrice;
  final double wirePricePerUnit;
  final double concreteBagPrice;
  final double gatePrice;
  final bool isMetric;
  final DateTime createdAt;
  final DateTime updatedAt;

  String get unitLabel => isMetric ? 'm' : 'ft';
  String get unitName => isMetric ? 'metres' : 'feet';

  FenceProject copyWith({
    int? id,
    Map<String, dynamic>? options,
    bool fresh = false,
    String? name,
    String? fenceType,
    double? length,
    double? height,
    double? spacing,
    double? panelWidth,
    double? picketWidth,
    double? picketGap,
    int? gates,
    double? gateWidth,
    double? wastePercent,
    double? postPrice,
    double? panelPrice,
    double? picketPrice,
    double? railPrice,
    double? wirePricePerUnit,
    double? concreteBagPrice,
    double? gatePrice,
    bool? isMetric,
  }) {
    return FenceProject(
      id: fresh ? null : id ?? this.id,
      options: options ?? this.options,
      name: name ?? this.name,
      fenceType: fenceType ?? this.fenceType,
      length: length ?? this.length,
      height: height ?? this.height,
      spacing: spacing ?? this.spacing,
      panelWidth: panelWidth ?? this.panelWidth,
      picketWidth: picketWidth ?? this.picketWidth,
      picketGap: picketGap ?? this.picketGap,
      gates: gates ?? this.gates,
      gateWidth: gateWidth ?? this.gateWidth,
      wastePercent: wastePercent ?? this.wastePercent,
      postPrice: postPrice ?? this.postPrice,
      panelPrice: panelPrice ?? this.panelPrice,
      picketPrice: picketPrice ?? this.picketPrice,
      railPrice: railPrice ?? this.railPrice,
      wirePricePerUnit: wirePricePerUnit ?? this.wirePricePerUnit,
      concreteBagPrice: concreteBagPrice ?? this.concreteBagPrice,
      gatePrice: gatePrice ?? this.gatePrice,
      isMetric: isMetric ?? this.isMetric,
      createdAt: createdAt,
      updatedAt: DateTime.now(),
    );
  }

  /// A new project with the M1 defaults (US imperial, 6 ft privacy).
  factory FenceProject.defaults() {
    return FenceProject(
      name: 'My Fence',
      fenceType: 'Wood Privacy',
      length: 100,
      height: 6,
      spacing: 8,
      panelWidth: 8,
      picketWidth: 5.5,
      picketGap: 0,
      gates: 0,
      gateWidth: 4,
      wastePercent: 10,
      postPrice: 0,
      panelPrice: 0,
      picketPrice: 0,
      railPrice: 0,
      wirePricePerUnit: 0,
      concreteBagPrice: 0,
      gatePrice: 0,
      isMetric: false,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'options': jsonEncode(options),
      'name': name,
      'fenceType': fenceType,
      'length': length,
      'height': height,
      'spacing': spacing,
      'panelWidth': panelWidth,
      'picketWidth': picketWidth,
      'picketGap': picketGap,
      'gates': gates,
      'gateWidth': gateWidth,
      'wastePercent': wastePercent,
      'postPrice': postPrice,
      'panelPrice': panelPrice,
      'picketPrice': picketPrice,
      'railPrice': railPrice,
      'wirePricePerUnit': wirePricePerUnit,
      'concreteBagPrice': concreteBagPrice,
      'gatePrice': gatePrice,
      'isMetric': isMetric ? 1 : 0,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'updatedAt': updatedAt.millisecondsSinceEpoch,
    };
  }

  factory FenceProject.fromMap(Map<String, dynamic> map) {
    return FenceProject(
      options: jsonDecode(map['options'] ?? '{}'),
      id: map['id'] as int?,
      name: map['name'] as String,
      fenceType: map['fenceType'] as String,
      length: (map['length'] as num).toDouble(),
      height: (map['height'] as num).toDouble(),
      spacing: (map['spacing'] as num).toDouble(),
      panelWidth: (map['panelWidth'] as num).toDouble(),
      picketWidth: (map['picketWidth'] as num).toDouble(),
      picketGap: (map['picketGap'] as num).toDouble(),
      gates: map['gates'] as int,
      gateWidth: (map['gateWidth'] as num).toDouble(),
      wastePercent: (map['wastePercent'] as num).toDouble(),
      postPrice: (map['postPrice'] as num).toDouble(),
      panelPrice: (map['panelPrice'] as num).toDouble(),
      picketPrice: (map['picketPrice'] as num).toDouble(),
      railPrice: (map['railPrice'] as num).toDouble(),
      wirePricePerUnit: (map['wirePricePerUnit'] as num).toDouble(),
      concreteBagPrice: (map['concreteBagPrice'] as num).toDouble(),
      gatePrice: (map['gatePrice'] as num).toDouble(),
      isMetric: (map['isMetric'] as int) == 1,
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt'] as int),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(map['updatedAt'] as int),
    );
  }
}
