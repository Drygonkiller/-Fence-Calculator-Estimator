import 'package:pdf/widgets.dart' as pw;
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';
import 'models/project.dart';
import 'calculator/fence_calculator.dart';

Map<String, double> breakdown(FenceCalculation r) => {
      'Materials': r.materials,
      'Labour': r.labour,
      'Tax': r.tax,
      'Markup': r.markup
    };
Future<void> sharePdf(FenceProject p, FenceCalculation r) async {
  final doc = pw.Document();
  List<String> row(String item, num base, num waste, double price) => [
        item,
        '$base + $waste = ${base + waste}',
        p.money(price),
        p.money((base + waste) * price)
      ];
  doc.addPage(pw.MultiPage(
      build: (_) => [
            pw.Text(
                'FENCE ESTIMATE    /    ${DateTime.now().toString().split(' ').first}',
                style: const pw.TextStyle(color: PdfColors.green900)),
            pw.Header(level: 0, text: p.name),
            pw.Text(
                '${p.fenceType}   |   ${p.length} ${p.unitLabel} long   |   ${p.height} ${p.unitLabel} high   |   ${p.slope}'),
            pw.SizedBox(height: 20),
            pw.TableHelper.fromTextArray(
                headerDecoration:
                    const pw.BoxDecoration(color: PdfColors.green900),
                headerStyle: const pw.TextStyle(color: PdfColors.white),
                cellPadding: const pw.EdgeInsets.all(8),
                headers: [
                  'Material',
                  'Base + waste',
                  'Unit price',
                  'Amount'
                ],
                data: [
                  row('Posts', r.totalPosts, 0, p.postPrice),
                  if (p.fenceType == 'Wood Picket')
                    row('Pickets', r.pickets, r.picketWaste, p.picketPrice)
                  else if (p.fenceType == 'Chain Link')
                    row('Wire (${p.unitLabel})', r.wireLength, r.wireWaste,
                        p.wirePricePerUnit)
                  else
                    row('Panels', r.panels, 0, p.panelPrice),
                  if (r.rails > 0)
                    row('Rails', r.rails, r.railWaste, p.railPrice),
                  row('Concrete bags', r.concreteBags, 0, p.concreteBagPrice),
                  row('Gates', p.gates, 0, p.gatePrice)
                ]),
            pw.SizedBox(height: 18),
            for (final e in breakdown(r).entries)
              pw.Padding(
                  padding: const pw.EdgeInsets.all(4),
                  child: pw.Text('${e.key}    ${p.money(e.value)}')),
            pw.Header(
                level: 1,
                text:
                    'Grand total    ${p.money(r.totalCost)}    /    ${p.money(r.costPerUnitLength)} per ${p.unitLabel}'),
            pw.Text(
                'Estimates for planning only. Check local codes, post depth and supplier prices before ordering.')
          ]));
  await Printing.sharePdf(
      bytes: await doc.save(), filename: 'Fence-estimate.pdf');
}
