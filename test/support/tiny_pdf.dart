// A PDF written by hand for tests that need real pdfium text extraction
// (#1510): one font (Helvetica), one text object a page, each line placed with
// its own `Td`. [pages] holds the lines of each page; a page with no lines has
// no text, as a scanned one has none.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:pdfrx/pdfrx.dart';

/// The bytes of a PDF whose page `i` holds the lines `pages[i]`.
Uint8List tinyPdf(List<List<String>> pages) {
  final objects = <String>[];
  final kids = [for (var i = 0; i < pages.length; i++) '${4 + i * 2} 0 R'];
  objects
    ..add('<< /Type /Catalog /Pages 2 0 R >>')
    ..add('<< /Type /Pages /Kids [${kids.join(' ')}] /Count ${pages.length} >>')
    ..add(
      '<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica '
      '/Encoding /WinAnsiEncoding >>',
    );
  for (var i = 0; i < pages.length; i++) {
    final stream = StringBuffer('BT /F1 12 Tf 14 TL 40 740 Td ');
    for (final line in pages[i]) {
      final escaped = line
          .replaceAll(r'\', r'\\')
          .replaceAll('(', r'\(')
          .replaceAll(')', r'\)');
      stream.write('($escaped) Tj T* ');
    }
    stream.write('ET');
    final content = '${5 + i * 2}';
    objects
      ..add(
        '<< /Type /Page /Parent 2 0 R /MediaBox [0 0 612 792] '
        '/Resources << /Font << /F1 3 0 R >> >> /Contents $content 0 R >>',
      )
      ..add('<< /Length ${stream.length} >>\nstream\n$stream\nendstream');
  }
  final out = StringBuffer('%PDF-1.4\n');
  final offsets = <int>[];
  for (var i = 0; i < objects.length; i++) {
    offsets.add(out.length);
    out.write('${i + 1} 0 obj\n${objects[i]}\nendobj\n');
  }
  final xref = out.length;
  out
    ..write('xref\n0 ${objects.length + 1}\n0000000000 65535 f \n')
    ..writeAll([
      for (final offset in offsets)
        '${offset.toString().padLeft(10, '0')} 00000 n \n',
    ])
    ..write(
      'trailer\n<< /Size ${objects.length + 1} /Root 1 0 R >>\n'
      'startxref\n$xref\n%%EOF\n',
    );
  // ASCII only: the offsets are in characters and bytes alike.
  return Uint8List.fromList(latin1.encode(out.toString()));
}

/// Starts pdfium for a plain Dart host (`flutter test`), once, with [temp] as
/// the folder it keeps its files in.
Future<void> startPdfiumForTests(Directory temp) =>
    pdfrxInitialize(tmpPath: temp.path);
