import 'package:material_ui/material_ui.dart';
import '../database/database_helper.dart';
import '../models/project.dart';

Future<void> settings(BuildContext context) async {
  final db = DatabaseHelper.instance;
  final p = await db.defaults();
  if (!context.mounted) return;
  final data = p.toMap();
  final form = GlobalKey<FormState>();
  var metric = p.isMetric;
  var code = p.currency;
  await Navigator.push(
      context,
      MaterialPageRoute<void>(
          builder: (context) => StatefulBuilder(
              builder: (context, refresh) => Scaffold(
                  appBar: AppBar(title: const Text('Settings & Price Book')),
                  body: SingleChildScrollView(
                      padding: const EdgeInsets.all(20),
                      child: Form(
                          key: form,
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                SwitchListTile(
                                    title: Text(metric ? 'Metres' : 'Feet'),
                                    value: metric,
                                    onChanged: (v) => refresh(() {
                                          metric = v;
                                          data['spacing'] = v ? 2.4 : 8.0;
                                        })),
                                TextFormField(
                                    initialValue: code,
                                    decoration: const InputDecoration(
                                        labelText: 'Currency code'),
                                    validator: (v) => RegExp(r'^[a-zA-Z]{3}$')
                                            .hasMatch(v ?? '')
                                        ? null
                                        : 'Enter three letters',
                                    onSaved: (v) => code = v!.toUpperCase()),
                                for (final e in {
                                  'spacing':
                                      'Default spacing (${metric ? 'm' : 'ft'})',
                                  'wastePercent': 'Default waste (%)',
                                  'postPrice': 'Post',
                                  'panelPrice': 'Panel',
                                  'railPrice': 'Rail',
                                  'picketPrice': 'Picket',
                                  'wirePricePerUnit':
                                      'Wire per ${metric ? 'm' : 'ft'}',
                                  'concreteBagPrice': 'Concrete bag',
                                  'gatePrice': 'Gate'
                                }.entries) ...[
                                  if (e.key == 'postPrice')
                                    const Padding(
                                        padding: EdgeInsets.only(top: 24),
                                        child: Text('Price Book',
                                            style: TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 20))),
                                  TextFormField(
                                      key: ValueKey(e.value),
                                      initialValue: data[e.key].toString(),
                                      keyboardType:
                                          const TextInputType.numberWithOptions(
                                              decimal: true),
                                      decoration:
                                          InputDecoration(labelText: e.value),
                                      validator: (v) {
                                        final n = double.tryParse(v ?? '');
                                        return n == null ||
                                                !n.isFinite ||
                                                n < 0 ||
                                                (e.key == 'spacing' &&
                                                    n == 0) ||
                                                (e.key == 'wastePercent' &&
                                                    n > 25)
                                            ? 'Check this amount'
                                            : null;
                                      },
                                      onSaved: (v) =>
                                          data[e.key] = double.parse(v!))
                                ],
                                const SizedBox(height: 20),
                                ElevatedButton(
                                    onPressed: () async {
                                      if (!form.currentState!.validate()) {
                                        return;
                                      }
                                      form.currentState!.save();
                                      await db.setDefaults(
                                          FenceProject.fromMap(data).copyWith(
                                              isMetric: metric,
                                              height: metric ? 1.8 : 6,
                                              panelWidth: metric ? 2.4 : 8,
                                              picketWidth: metric ? 140 : 5.5,
                                              gateWidth: metric ? 1.2 : 4,
                                              options: {'currency': code}));
                                      if (context.mounted) {
                                        Navigator.pop(context);
                                      }
                                    },
                                    child: const Text('Save defaults')),
                                const Text(
                                    'Estimates for planning only. Check local codes, post depth and supplier prices before ordering.')
                              ])))))));
}
