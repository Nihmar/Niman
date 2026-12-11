/// Reading the text of a picture's area, a page of a comic, a part of a PDF's
/// page (#1479): the same engine as a recognized file, for one image and
/// no note. The text is handed back, to copy, annotate or look up.
library;

import 'dart:ui';

import 'package:niman/src/ocr/ocr_installation.dart';
import 'package:niman/src/ocr/ocr_language.dart';
import 'package:niman/src/ocr/ocr_line.dart';
import 'package:niman/src/ocr/ocr_page_source.dart';
import 'package:niman/src/ocr/ocr_queue.dart';

/// Said when the engine or a language is not on the device: reading an area
/// downloads nothing, the settings and recognizing a file do.
final class OcrNotReady implements Exception {
  /// What is missing: the engine, or the languages' names.
  const new(this.missing);

  /// The names of what is missing.
  final List<String> missing;

  @override
  String toString() => 'OcrNotReady($missing)';
}

/// The text of [lines], a paragraph to a block: the lines of a paragraph
/// joined by a space (a line broken at a hyphen is joined to the next), the
/// paragraphs by a blank line.
String ocrLinesText(List<OcrLine> lines) {
  final paragraphs = <StringBuffer>[];
  for (final line in lines) {
    final text = line.text.trim();
    if (text.isEmpty) continue;
    if (paragraphs.isEmpty || line.paragraphStart) {
      paragraphs.add(StringBuffer(text));
      continue;
    }
    final last = paragraphs.last;
    final soFar = last.toString();
    if (soFar.endsWith('-') && !soFar.endsWith(' -')) {
      // A word broken at the line's end: the next line goes on with it.
      last
        ..clear()
        ..write(soFar.substring(0, soFar.length - 1))
        ..write(text);
    } else {
      last
        ..write(' ')
        ..write(text);
    }
  }
  return paragraphs.join('\n\n');
}

/// What reads the text of an image: [OcrAreaReader], or a stand-in in a test.
abstract interface class OcrTextReader {
  /// The text of [pixels], [area] of them (fractions of their width and
  /// height) when given.
  Future<String> read(OcrPixels pixels, {Rect? area});
}

/// Reads images with the installation's engine and languages.
final class OcrAreaReader implements OcrTextReader {
  /// A reader over [installation]. [start] starts the recognizing worker,
  /// replaced in a test.
  new({required this.installation, OcrRecognizerStarter? start})
    : _start = start ?? startOcrWorker;

  /// The engine, the languages and the quality chosen.
  final OcrInstallation installation;

  final OcrRecognizerStarter _start;

  /// The languages an image is read in: the default one, and the second.
  List<OcrLanguage> get languages => [
    installation.defaultLanguage(),
    ?installation.alsoLanguage(),
  ];

  /// The text of [pixels], [area] of them (fractions of their width and
  /// height) when given.
  ///
  /// Throws an [OcrNotReady] when the engine or a language is not on the
  /// device.
  @override
  Future<String> read(OcrPixels pixels, {Rect? area}) async {
    if (!installation.loaded) await installation.load();
    await installation.rescan();
    final langs = languages;
    final missing = installation.missingFor(langs);
    if (missing.isNotEmpty) {
      throw OcrNotReady([for (final item in missing) item.id]);
    }
    final engine = installation.engine;
    final datapath = installation.datapath(installation.settings.quality);
    if (engine == null || datapath == null) throw const OcrNotReady(['engine']);
    final wanted = area == null ? pixels : await cropOcrPixels(pixels, area);
    final recognizer = await _start(
      engine: engine.name,
      datapath: datapath,
      languages: langs.map((language) => language.code).join('+'),
    );
    try {
      return ocrLinesText(await recognizer.recognize(wanted));
    } finally {
      recognizer.close();
    }
  }
}
