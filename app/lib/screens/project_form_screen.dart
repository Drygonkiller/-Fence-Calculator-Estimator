import 'package:material_ui/material_ui.dart';

import '../models/project.dart';
import 'results_screen.dart';

/// New / Edit project form.
///
/// Validates length > 0, height > 0 and spacing > 0 and shows the error
/// under the field — never a crash, never a silent bad save.
/// Picket fields show only for Wood Picket; gate width only when gates > 0.
class ProjectFormScreen extends StatefulWidget {
  const ProjectFormScreen({super.key, this.existing});

  final FenceProject? existing;

  @override
  State<ProjectFormScreen> createState() => _ProjectFormScreenState();
}

class _ProjectFormScreenState extends State<ProjectFormScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _lengthController;
  late final TextEditingController _heightController;
  late final TextEditingController _spacingController;
  late final TextEditingController _panelWidthController;
  late final TextEditingController _picketWidthController;
  late final TextEditingController _picketGapController;
  late final TextEditingController _gatesController;
  late final TextEditingController _gateWidthController;
  late final TextEditingController _wasteController;
  late final TextEditingController _postPriceController;
  late final TextEditingController _panelPriceController;
  late final TextEditingController _picketPriceController;
  late final TextEditingController _railPriceController;
  late final TextEditingController _wirePriceController;
  late final TextEditingController _concretePriceController;
  late final TextEditingController _gatePriceController;

  late String slope;
  final currency = TextEditingController();
  final extras = <String, TextEditingController>{};
  final others = <(TextEditingController, TextEditingController, bool)>[];
  String? gateCheck(String? v) {
    final n = int.tryParse(v ?? '');
    return n == null || n < 0 || n > 10 ? 'Enter 0 to 10 gates' : null;
  }

  late String _fenceType;
  late bool _isMetric;

  @override
  void initState() {
    super.initState();
    final FenceProject p = widget.existing ?? FenceProject.defaults();
    slope = p.slope;
    currency.text = p.currency;
    for (final key in ['hours', 'rate', 'tax', 'markup']) {
      extras[key] = TextEditingController(text: _num(p.options[key] ?? 0.0));
    }
    for (final r in p.runs.skip(1)) {
      others.add((
        TextEditingController(text: _num(r[0])),
        TextEditingController(text: r[1].toString()),
        r[2] as bool
      ));
    }
    _fenceType = p.fenceType;
    _isMetric = p.isMetric;
    _nameController = TextEditingController(text: p.name);
    _lengthController = TextEditingController(text: _num(p.runs.first[0]));
    _heightController = TextEditingController(text: _num(p.height));
    _spacingController = TextEditingController(text: _num(p.spacing));
    _panelWidthController = TextEditingController(text: _num(p.panelWidth));
    _picketWidthController = TextEditingController(text: _num(p.picketWidth));
    _picketGapController = TextEditingController(text: _num(p.picketGap));
    _gatesController = TextEditingController(text: p.runs.first[1].toString());
    _gateWidthController = TextEditingController(text: _num(p.gateWidth));
    _wasteController = TextEditingController(text: _num(p.wastePercent));
    _postPriceController = TextEditingController(text: _num(p.postPrice));
    _panelPriceController = TextEditingController(text: _num(p.panelPrice));
    _picketPriceController = TextEditingController(text: _num(p.picketPrice));
    _railPriceController = TextEditingController(text: _num(p.railPrice));
    _wirePriceController =
        TextEditingController(text: _num(p.wirePricePerUnit));
    _concretePriceController =
        TextEditingController(text: _num(p.concreteBagPrice));
    _gatePriceController = TextEditingController(text: _num(p.gatePrice));
  }

  static String _num(double v) =>
      v == v.truncateToDouble() ? v.toInt().toString() : v.toString();

  @override
  void dispose() {
    for (final TextEditingController c in <TextEditingController>[
      _nameController,
      _lengthController,
      _heightController,
      _spacingController,
      _panelWidthController,
      _picketWidthController,
      _picketGapController,
      _gatesController,
      _gateWidthController,
      _wasteController,
      _postPriceController,
      _panelPriceController,
      _picketPriceController,
      _railPriceController,
      _wirePriceController,
      _concretePriceController,
      _gatePriceController,
    ]) {
      c.dispose();
    }
    currency.dispose();
    for (final c in extras.values) {
      c.dispose();
    }
    for (final r in others) {
      r.$1.dispose();
      r.$2.dispose();
    }
    super.dispose();
  }

  double _parse(TextEditingController c, double fallback) =>
      double.tryParse(c.text.trim()) ?? fallback;

  String? _positive(String? value, String label) {
    final double? v = double.tryParse(value?.trim() ?? '');
    if (v == null || v <= 0) return '$label must be greater than 0';
    return null;
  }

  void _calculate() {
    if (!_formKey.currentState!.validate()) return;
    final runs = <List<dynamic>>[
      [_parse(_lengthController, 0), int.parse(_gatesController.text), false],
      for (final r in others) [_parse(r.$1, 0), int.parse(r.$2.text), r.$3]
    ];
    final String name = _nameController.text.trim().isEmpty
        ? 'My Fence'
        : _nameController.text.trim();
    final FenceProject project =
        (widget.existing ?? FenceProject.defaults()).copyWith(
      name: name,
      fenceType: _fenceType,
      length: runs.fold<double>(0, (a, r) => a + (r[0] as double)),
      options: {
        'runs': runs,
        'currency': currency.text.trim().toUpperCase(),
        'slope': slope,
        for (final e in extras.entries) e.key: _parse(e.value, 0)
      },
      height: _parse(_heightController, 0),
      spacing: _parse(_spacingController, 8),
      panelWidth: _parse(_panelWidthController, 8),
      picketWidth: _parse(_picketWidthController, 5.5),
      picketGap: _parse(_picketGapController, 0),
      gates: runs.fold<int>(0, (a, r) => a + (r[1] as int)),
      gateWidth: _parse(_gateWidthController, 4),
      wastePercent: _parse(_wasteController, 10),
      postPrice: _parse(_postPriceController, 0),
      panelPrice: _parse(_panelPriceController, 0),
      picketPrice: _parse(_picketPriceController, 0),
      railPrice: _parse(_railPriceController, 0),
      wirePricePerUnit: _parse(_wirePriceController, 0),
      concreteBagPrice: _parse(_concretePriceController, 0),
      gatePrice: _parse(_gatePriceController, 0),
      isMetric: _isMetric,
    );
    Navigator.push<bool>(
      context,
      MaterialPageRoute<bool>(
        builder: (_) => ResultsScreen(project: project),
      ),
    );
  }

  Widget _field({
    required TextEditingController controller,
    required String label,
    required String suffix,
    String? Function(String?)? validator,
    TextInputType keyboard =
        const TextInputType.numberWithOptions(decimal: true),
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboard,
        decoration: InputDecoration(
          labelText: label,
          suffixText: suffix,
          border: const OutlineInputBorder(),
        ),
        validator: validator ??
            (v) {
              if (v == null || v.isEmpty) return null;
              final n = double.tryParse(v);
              return n == null ||
                      !n.isFinite ||
                      n < 0 ||
                      (controller == _wasteController && n > 25)
                  ? 'Enter a valid amount'
                  : null;
            },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final String unit = _isMetric ? 'm' : 'ft';
    final String smallUnit = _isMetric ? 'mm' : 'in';
    final int gates = int.tryParse(_gatesController.text.trim()) ?? 0;
    return Scaffold(
      appBar: AppBar(
        title:
            Text(widget.existing?.id == null ? 'New Project' : 'Edit Project'),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: <Widget>[
                TextFormField(
                  controller: _nameController,
                  keyboardType: TextInputType.text,
                  decoration: const InputDecoration(
                    labelText: 'Project name',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _fenceType,
                  decoration: const InputDecoration(
                    labelText: 'Fence type',
                    border: OutlineInputBorder(),
                  ),
                  items: FenceProject.fenceTypes
                      .map((String t) =>
                          DropdownMenuItem<String>(value: t, child: Text(t)))
                      .toList(),
                  onChanged: (String? v) {
                    if (v != null) setState(() => _fenceType = v);
                  },
                ),
                const SizedBox(height: 12),
                Row(
                  children: <Widget>[
                    const Text('Units: '),
                    ChoiceChip(
                      label: const Text('Feet'),
                      selected: !_isMetric,
                      onSelected: (_) => setState(() => _isMetric = false),
                    ),
                    const SizedBox(width: 8),
                    ChoiceChip(
                      label: const Text('Metres'),
                      selected: _isMetric,
                      onSelected: (_) => setState(() => _isMetric = true),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _field(
                  controller: _lengthController,
                  label: 'Run 1 length',
                  suffix: unit,
                  validator: (String? v) => _positive(v, 'Length'),
                ),
                _field(
                  controller: _heightController,
                  label: 'Fence height',
                  suffix: unit,
                  validator: (String? v) => _positive(v, 'Height'),
                ),
                _field(
                  controller: _spacingController,
                  label: 'Post spacing (4–10 $unit)',
                  suffix: unit,
                  validator: (String? v) => _positive(v, 'Post spacing'),
                ),
                if (_fenceType != 'Wood Picket' && _fenceType != 'Chain Link')
                  _field(
                    controller: _panelWidthController,
                    label: 'Panel width',
                    suffix: unit,
                    validator: (String? v) => _positive(v, 'Panel width'),
                  ),
                if (_fenceType == 'Wood Picket') ...<Widget>[
                  _field(
                    controller: _picketWidthController,
                    label: 'Picket width (1x6 = 5.5)',
                    suffix: smallUnit,
                  ),
                  _field(
                    controller: _picketGapController,
                    label: 'Gap between pickets',
                    suffix: smallUnit,
                  ),
                ],
                _field(
                  controller: _gatesController,
                  label: 'Run 1 gates',
                  validator: gateCheck,
                  suffix: '',
                  keyboard: TextInputType.number,
                ),
                for (var i = 0; i < others.length; i++)
                  Column(key: ObjectKey(others[i].$1), children: [
                    _field(
                        controller: others[i].$1,
                        label: 'Run ${i + 2} length',
                        suffix: unit,
                        validator: (v) => _positive(v, 'Length')),
                    _field(
                        controller: others[i].$2,
                        label: 'Run ${i + 2} gates',
                        suffix: '',
                        validator: gateCheck),
                    Row(children: [
                      Expanded(
                          child: CheckboxListTile(
                              title: const Text('Share corner post'),
                              value: others[i].$3,
                              onChanged: (v) => setState(() {
                                    final r = others[i];
                                    others[i] = (r.$1, r.$2, v!);
                                  }))),
                      IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () => setState(() {
                                final r = others.removeAt(i);
                                r.$1.dispose();
                                r.$2.dispose();
                              }))
                    ])
                  ]),
                OutlinedButton.icon(
                    onPressed: () => setState(() => others.add((
                          TextEditingController(),
                          TextEditingController(text: '0'),
                          true
                        ))),
                    icon: const Icon(Icons.add),
                    label: const Text('Add run')),
                DropdownButtonFormField(
                    initialValue: slope,
                    decoration: const InputDecoration(labelText: 'Slope'),
                    items: [
                      for (final x in ['Step', 'Rack'])
                        DropdownMenuItem(value: x, child: Text(x))
                    ],
                    onChanged: (v) => slope = v!),
                const SizedBox(height: 16),
                if (gates >= 0)
                  _field(
                    controller: _gateWidthController,
                    label: 'Gate width each',
                    suffix: unit,
                  ),
                _field(
                  controller: _wasteController,
                  label: 'Waste allowance (0–25%, cut materials only)',
                  suffix: '%',
                ),
                TextFormField(
                    controller: currency,
                    decoration:
                        const InputDecoration(labelText: 'Currency code'),
                    maxLength: 3,
                    onChanged: (_) => setState(() {}),
                    validator: (v) => v?.trim().length == 3
                        ? null
                        : 'Three letters required'),
                for (final e in const {
                  'hours': 'Labour hours',
                  'rate': 'Hourly rate',
                  'tax': 'Tax on materials',
                  'markup': 'Markup on materials and labour'
                }.entries)
                  _field(
                      controller: extras[e.key]!,
                      label: e.value,
                      suffix: e.key == 'hours'
                          ? 'h'
                          : e.key == 'rate'
                              ? currency.text
                              : '%'),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    'Prices (optional — leave 0 to see quantities only)',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
                _field(
                    controller: _postPriceController,
                    label: 'Post price each',
                    suffix: currency.text),
                _field(
                    controller: _panelPriceController,
                    label: 'Panel price each',
                    suffix: currency.text),
                _field(
                    controller: _picketPriceController,
                    label: 'Picket price each',
                    suffix: currency.text),
                _field(
                    controller: _railPriceController,
                    label: 'Rail price each',
                    suffix: currency.text),
                _field(
                    controller: _wirePriceController,
                    label: 'Wire price per $unit',
                    suffix: currency.text),
                _field(
                    controller: _concretePriceController,
                    label: 'Concrete bag price each',
                    suffix: currency.text),
                _field(
                    controller: _gatePriceController,
                    label: 'Gate price each',
                    suffix: currency.text),
                SizedBox(
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _calculate,
                    child: const Text(
                      'Calculate',
                      style: TextStyle(fontSize: 18),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Estimates for planning only. Check local codes, post depth '
                  'and supplier prices before ordering.',
                  style: TextStyle(color: Colors.black54),
                ),
              ],
            )),
      ),
    );
  }
}
