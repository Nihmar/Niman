// Builds a small PDF in a test: one blank page and an information
// dictionary, with its cross-reference table, so pdfium loads it as it is.
import 'dart:convert';
import 'dart:typed_data';

/// A PDF with the information dictionary [info] (`Title`, `Author`, ...).
///
/// A value is written as a PDF text string: as it is when it is plain ASCII,
/// as UTF-16BE with a byte order mark otherwise. A null [info] writes none.
Uint8List testPdf({Map<String, String>? info}) {
  final objects = <String>[
    '<< /Type /Catalog /Pages 2 0 R >>',
    '<< /Type /Pages /Kids [3 0 R] /Count 1 >>',
    '<< /Type /Page /Parent 2 0 R /MediaBox [0 0 200 200] >>',
    if (info != null) '<< ${_entries(info)} >>',
  ];
  final out = BytesBuilder()..add(latin1.encode('%PDF-1.4\n'));
  final offsets = <int>[];
  for (final (index, body) in objects.indexed) {
    offsets.add(out.length);
    out.add(latin1.encode('${index + 1} 0 obj\n$body\nendobj\n'));
  }
  final xref = out.length;
  final table = StringBuffer('xref\n0 ${objects.length + 1}\n')
    ..write('0000000000 65535 f \n');
  for (final offset in offsets) {
    table.write('${offset.toString().padLeft(10, '0')} 00000 n \n');
  }
  table
    ..write('trailer\n<< /Size ${objects.length + 1} /Root 1 0 R')
    ..write(info == null ? '' : ' /Info 4 0 R')
    ..write(' >>\nstartxref\n$xref\n%%EOF\n');
  out.add(latin1.encode(table.toString()));
  return out.takeBytes();
}

String _entries(Map<String, String> info) =>
    [for (final MapEntry(:key, :value) in info.entries) '/$key ${_text(value)}']
        .join(' ');

String _text(String value) {
  if (value.codeUnits.every((unit) => unit < 128)) {
    final escaped = value
        .replaceAll(r'\', r'\\')
        .replaceAll('(', r'\(')
        .replaceAll(')', r'\)');
    return '($escaped)';
  }
  final hex = StringBuffer('FEFF');
  for (final unit in value.codeUnits) {
    hex.write(unit.toRadixString(16).padLeft(4, '0'));
  }
  return '<$hex>';
}
