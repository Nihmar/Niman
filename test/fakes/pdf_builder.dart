// Builds a small PDF in a test: one blank page and an information
// dictionary, with its cross-reference table, so pdfium loads it as it is.
import 'dart:convert';
import 'dart:typed_data';

/// A PDF with the information dictionary [info] (`Title`, `Author`, ...).
///
/// A value is written as a PDF text string: as it is when it is plain ASCII,
/// as UTF-16BE with a byte order mark otherwise. A null [info] writes none.
Uint8List testPdf({Map<String, String>? info}) {
  return _pdf([
    '<< /Type /Catalog /Pages 2 0 R >>',
    '<< /Type /Pages /Kids [3 0 R] /Count 1 >>',
    '<< /Type /Page /Parent 2 0 R /MediaBox [0 0 200 200] >>',
    if (info != null) '<< ${_entries(info)} >>',
  ], trailer: info == null ? '' : ' /Info 4 0 R');
}

/// The PDF of [objects], the catalogue first, with its cross-reference
/// table and the [trailer]'s own entries.
Uint8List _pdf(List<String> objects, {String trailer = ''}) {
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
    ..write(trailer)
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

/// A PDF of [pages] pages whose outline names each title's page, from 1. They
/// are blank but for the lines [texts] gives some of them, by their number from
/// 1: each line 20 points under the one before, from the page's top.
Uint8List testOutlinedPdf({
  required int pages,
  required List<(String title, int page)> outline,
  Map<int, List<String>> texts = const {},
}) {
  // The catalogue, the pages' tree and the outline's root, then the pages,
  // then the entries.
  const firstPage = 4;
  final firstEntry = firstPage + pages;
  final lastEntry = firstEntry + outline.length - 1;
  // The text of the pages that have some, and its font, after the entries.
  final font = lastEntry + 1;
  final written = texts.keys.toList();
  String resources(int page) => !texts.containsKey(page)
      ? ''
      : '/Resources << /Font << /F1 $font 0 R >> >>'
            ' /Contents ${font + 1 + written.indexOf(page)} 0 R';
  String content(List<String> lines) {
    final text = [
      for (final (i, line) in lines.indexed)
        'BT /F1 12 Tf 20 ${180 - 20 * i} Td ${_text(line)} Tj ET',
    ].join('\n');
    return '<< /Length ${text.length} >>\nstream\n$text\nendstream';
  }

  final kids = [for (var i = 0; i < pages; i++) '${firstPage + i} 0 R'];
  final ends = '/First $firstEntry 0 R /Last $lastEntry 0 R';
  String entry(int index) {
    final (title, page) = outline[index];
    final at = firstEntry + index;
    return [
      '<< /Title ${_text(title)} /Parent 3 0 R',
      '/Dest [${firstPage + page - 1} 0 R /Fit]',
      if (at > firstEntry) '/Prev ${at - 1} 0 R',
      if (at < lastEntry) '/Next ${at + 1} 0 R',
      '>>',
    ].join(' ');
  }

  return _pdf([
    '<< /Type /Catalog /Pages 2 0 R /Outlines 3 0 R >>',
    '<< /Type /Pages /Count $pages /Kids [${kids.join(' ')}] >>',
    '<< /Type /Outlines /Count ${outline.length} $ends >>',
    for (var i = 0; i < pages; i++)
      [
        '<< /Type /Page /Parent 2 0 R /MediaBox [0 0 200 200]',
        resources(i + 1),
        '>>',
      ].join(' '),
    for (var i = 0; i < outline.length; i++) entry(i),
    if (texts.isNotEmpty)
      '<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica >>',
    for (final page in written) content(texts[page]!),
  ]);
}
