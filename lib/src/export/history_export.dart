import 'dart:typed_data';

import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../state/history_controller.dart';

String _fmtTime(DateTime t) => DateFormat('yyyy-MM-dd HH:mm').format(t);

String buildPlainText(List<HistoryEntry> entries) {
  final b = StringBuffer('Calculation history\n');
  for (final e in entries) {
    b.writeln('${_fmtTime(e.time)}  ${e.expression} = ${e.result}');
  }
  return b.toString();
}

String buildCsv(List<HistoryEntry> entries) {
  String esc(String s) => '"${s.replaceAll('"', '""')}"';
  final b = StringBuffer('time,tool,expression,result,pinned\n');
  for (final e in entries) {
    b.writeln([
      esc(_fmtTime(e.time)),
      esc(e.tool),
      esc(e.expression),
      esc(e.result),
      e.pinned,
    ].join(','));
  }
  return b.toString();
}

Future<Uint8List> buildPdf(List<HistoryEntry> entries) async {
  final doc = pw.Document();
  doc.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      build: (context) => [
        pw.Header(level: 0, child: pw.Text('Calculation History')),
        pw.TableHelper.fromTextArray(
          headers: ['Time', 'Expression', 'Result'],
          cellStyle: const pw.TextStyle(fontSize: 9),
          headerStyle: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold),
          data: entries
              .map((e) => [_fmtTime(e.time), e.expression, e.result])
              .toList(),
        ),
      ],
    ),
  );
  return doc.save();
}
