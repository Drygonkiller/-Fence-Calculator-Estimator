import 'package:flutter/material.dart';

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

  late String _fenceType;
  late bool _isMetric;

  @override
  void initState() {
    super.initState();
    final FenceProject p = widget.existing ?? FenceProject.defaults();
    _fenceType = p.fenceType;
    _isMetric = p.isMetric;
    _nameController = TextEditingController(text: p.name);
    _lengthController =
        TextEditingController(text: _num(p.length));
    _heightController = TextEditingController(text: _num(p.height));
    _spacingController = TextEditingController(text: _num(p.spacing));
    _panelWidthController =
        TextEditingController(text: _num(p.panelWidth));
    _picketWidthController =
        TextEditingController(text: _num(p.picketWidth));
    _picketGapController = TextEditingController(text: _num(p.picketGap));
    _gatesController =
        TextEditingController(text: p.gates.toString());
    _gateWidthController =
        TextEditingController(text: _num(p.gateWidth));
    _wasteController =
        TextEditingController(text: _num(p.wastePercent));
    _postPriceController =
        TextEditingController(text: _num(p.postPrice));
    _panelPriceController =
        TextEditingController(text: _num(p.panelPrice));
    _picketPriceController =
        TextEditingController(text: _num(p.picketPrice));
    _railPriceController =
        TextEditingController(text: _num(p.railPrice));
    _wirePriceController =
        TextEditingController(text: _num(p.wirePricePerUnit));
    _concretePriceController =
        TextEditingController(text: _num(p.concreteBagPrice));
    _gatePriceController =
        TextEditingController(text: _num(p.gatePrice));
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
    final String name = _nameController.text.trim().isEmpty
        ? 'My Fence'
        : _nameController.text.trim();
    final FenceProject project = (widget.existing ??
            FenceProject.defaults())
        .copyWith(
      name: name,
      fenceType: _fenceType,
      length: _parse(_lengthController, 0),
      height: _parse(_heightController, 0),
      spacing: _parse(_spacingController, 8),
      panelWidth: _parse(_panelWidthController, 8),
      picketWidth: _parse(_picketWidthController, 5.5),
      picketGap: _parse(_picketGapController, 0),
      gates: int.tryParse(_gatesController.text.trim()) ?? 0,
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
    TextInputType keyboard = TextInputType.number,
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
        validator: validator,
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
        title: Text(widget.existing == null
            ? 'New Project'
            : 'Edit Project'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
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
              value: _fenceType,
              decoration: const InputDecoration(
                labelText: 'Fence type',
                border: OutlineInputBorder(),
              ),
              items: FenceProject.fenceTypes
                  .map((String t) => DropdownMenuItem<String>(
                      value: t, child: Text(t)))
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
              label: 'Total fence length',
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
            if (_fenceType != 'Wood Picket' &&
                _fenceType != 'Chain Link')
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
              label: 'Number of gates (0–10)',
              suffix: '',
              keyboard: TextInputType.number,
            ),
            if (gates > 0)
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
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Text(
                'Prices (optional — leave 0 to see quantities only)',
                style:
                    TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
            _field(
                controller: _postPriceController,
                label: 'Post price each',
                suffix: '\$'),
            _field(
                controller: _panelPriceController,
                label: 'Panel price each',
                suffix: '\$'),
            _field(
                controller: _picketPriceController,
                label: 'Picket price each',
                suffix: '\$'),
            _field(
                controller: _railPriceController,
                label: 'Rail price each',
                suffix: '\$'),
            _field(
                controller: _wirePriceController,
                label: 'Wire price per $unit',
                suffix: '\$'),
            _field(
                controller: _concretePriceController,
                label: 'Concrete bag price each',
                suffix: '\$'),
            _field(
                controller: _gatePriceController,
                label: 'Gate price each',
                suffix: '\$'),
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
        ),
      ),
    );
  }
}
