import '../ads.dart';
import '../report.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../calculator/fence_calculator.dart';
import '../database/database_helper.dart';
import '../models/project.dart';
import 'project_form_screen.dart';

/// Results: the full materials list, grouped, with waste split out and
/// total cost + cost per ft/m. Save, Save As New, Share (plain text),
/// Edit Inputs. Saving works offline; reopening shows the same numbers.
class ResultsScreen extends StatefulWidget {
  const ResultsScreen({super.key, required this.project});

  final FenceProject project;

  @override
  State<ResultsScreen> createState() => _ResultsScreenState();
}

class _ResultsScreenState extends State<ResultsScreen> {
  late FenceProject _project;
  late FenceCalculation _result;
  String? _error;
  bool _saved = false;

  @override
  void initState() {
    super.initState();
    _project = widget.project;
    _compute();
  }

  void _compute() {
    try {
      _result = _project.estimate();
      _error = null;
    } on ArgumentError catch (e) {
      _error = e.message;
    }
  }

  Future<void> _save({required bool asNew}) async {
    final FenceProject toSave =
        asNew ? _project.copyWith(fresh: true) : _project;
    final FenceProject saved = await DatabaseHelper.instance.save(toSave);
    if (!mounted) return;
    afterSave();
    setState(() {
      _project = saved;
      _saved = true;
    });
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Project saved')),
    );
  }

  Future<void> _share() async {
    final String text = FenceCalculator.shareText(
      projectName: _project.name,
      fenceType: _project.fenceType,
      length: _project.length,
      height: _project.height,
      unitLabel: _project.unitLabel,
      result: _result,
      wastePercent: _project.wastePercent,
    );
    await Share.share(
        _project.currency == "USD"
            ? text
            : text.replaceAll(r'$', "${_project.currency} "),
        subject: 'Fence estimate — ${_project.name}');
  }

  Future<void> _edit() async {
    await Navigator.push<bool>(
      context,
      MaterialPageRoute<bool>(
        builder: (_) => ProjectFormScreen(existing: _project),
      ),
    );
  }

  Widget _row(String label, String value, {String? cost}) {
    return Padding(
        padding: const EdgeInsets.symmetric(vertical: 9),
        child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(child: Text(label)),
            Flexible(
                child: Text(value,
                    textAlign: TextAlign.right,
                    style: const TextStyle(fontWeight: FontWeight.bold)))
          ]),
          if (cost != null)
            Text(cost, style: const TextStyle(color: Colors.black54))
        ]));
  }

  String _lineCost(double unitPrice, num qty) =>
      '${_project.money(unitPrice)} each · ${_project.money(unitPrice * qty)}';

  @override
  Widget build(BuildContext context) {
    final String unit = _project.unitLabel;
    return Scaffold(
      bottomNavigationBar: const TestBanner(),
      appBar: AppBar(title: Text(_project.name), actions: [
        IconButton(
            tooltip: 'Home',
            onPressed: () => Navigator.popUntil(context, (r) => r.isFirst),
            icon: const Icon(Icons.home))
      ]),
      body: _error != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  _error!,
                  style: const TextStyle(fontSize: 18, color: Colors.red),
                  textAlign: TextAlign.center,
                ),
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: <Widget>[
                Text(
                  '${_project.fenceType} • '
                  '${_project.length.toStringAsFixed(0)} $unit long • '
                  '${_project.height.toStringAsFixed(1)} $unit high',
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                const Text('Posts',
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                _row(
                  'Total posts',
                  '${_result.totalPosts}',
                  cost: _lineCost(_project.postPrice, _result.totalPosts),
                ),
                _row('Line posts', '${_result.linePosts}'),
                _row('Gate posts (2 per gate)', '${_result.gatePosts}'),
                const Text('Panels / Pickets',
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                if (_project.fenceType == 'Wood Picket')
                  _row(
                    'Pickets',
                    '${_result.pickets} + ${_result.picketWaste} waste'
                        ' = ${_result.picketsWithWaste}',
                    cost: _lineCost(
                        _project.picketPrice, _result.picketsWithWaste),
                  )
                else if (_project.fenceType != 'Chain Link')
                  _row(
                    'Panels',
                    '${_result.panels}',
                    cost: _lineCost(_project.panelPrice, _result.panels),
                  ),
                if (_project.fenceType == 'Chain Link') ...<Widget>[
                  const Text('Wire',
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  _row(
                    'Wire',
                    '${_result.wireLength.toStringAsFixed(1)} $unit'
                        ' + ${_result.wireWaste.toStringAsFixed(1)} waste',
                    cost: _lineCost(
                        _project.wirePricePerUnit, _result.wireWithWaste),
                  ),
                  _row('Wire rolls (50 ft / 15 m)', '${_result.wireRolls}'),
                ],
                const Text('Rails',
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                _row(
                  'Rails (${_result.railsPerSection} per section)',
                  '${_result.rails} + ${_result.railWaste} waste'
                      ' = ${_result.railsWithWaste}',
                  cost: _lineCost(_project.railPrice, _result.railsWithWaste),
                ),
                const Text('Concrete',
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                _row(
                  'Concrete bags (50 lb / 25 kg)',
                  '${_result.concreteBags}',
                  cost: _lineCost(
                      _project.concreteBagPrice, _result.concreteBags),
                ),
                const Text('Gates',
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                _row(
                  'Gates',
                  '${_project.gates}',
                  cost: _lineCost(_project.gatePrice, _project.gates),
                ),
                const Divider(),
                Text(
                    'Slope: ${_project.slope} • ${_project.runs.length} run(s)'),
                if (_result.labour + _result.tax + _result.markup > 0) ...[
                  for (final e in breakdown(_result).entries)
                    _row(e.key, _project.money(e.value))
                ],
                ...<Widget>[
                  ListTile(
                    title: const Text('Grand total',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold)),
                    trailing: Text(
                      _project.money(_result.totalCost),
                      style: const TextStyle(
                          fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                  ),
                  ListTile(
                    title: Text('Cost per $unit'),
                    trailing: Text(_project.money(_result.costPerUnitLength)),
                  ),
                ],
                const SizedBox(height: 8),
                Text(
                  'Waste ${_project.wastePercent.toStringAsFixed(0)}% '
                  'applies to cut materials only (pickets, rails, wire) — '
                  'never to posts, panels or gates.',
                  style: const TextStyle(color: Colors.black54),
                ),
                const SizedBox(height: 16),
                OutlinedButton(
                    onPressed: () => sharePdf(_project, _result),
                    child: const Text('Share PDF')),
                SizedBox(
                  height: 52,
                  child: ElevatedButton(
                    onPressed: () => _save(asNew: false),
                    child: Text(_saved ? 'Saved ✓' : 'Save Project',
                        style: const TextStyle(fontSize: 18)),
                  ),
                ),
                const SizedBox(height: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    SizedBox(
                      child: OutlinedButton(
                        onPressed: () => _save(asNew: true),
                        child: const Text('Save As New'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    SizedBox(
                      child: OutlinedButton(
                        onPressed: _share,
                        child: const Text('Share Text'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    SizedBox(
                      child: OutlinedButton(
                        onPressed: _edit,
                        child: const Text('Edit Inputs'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
    );
  }
}
