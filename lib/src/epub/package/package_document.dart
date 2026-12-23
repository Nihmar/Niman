import 'dart:typed_data';

import 'package:niman/src/epub/edit/chapter_encoding.dart';
import 'package:niman/src/epub/edit/chapter_markup.dart';
import 'package:niman/src/epub/edit/chapter_markup_parser.dart';
import 'package:niman/src/epub/edit/chapter_splice.dart';
import 'package:niman/src/epub/epub_archive.dart';
import 'package:niman/src/epub/epub_text_bytes.dart';
import 'package:niman/src/epub/package/markup_edits.dart';
import 'package:path/path.dart' as p;

/// What an EPUB 3 says of when it was changed.
const String modifiedProperty = 'dcterms:modified';

/// [at] as [modifiedProperty] has to write it: UTC, to the second.
String packageTime(DateTime at) =>
    '${at.toUtc().toIso8601String().substring(0, 19)}Z';

/// A book's package document as text to edit in place: its elements, where
/// each stands, and the edits made so far.
final class PackageDocument {
  new _(this.path, this._encoding, this.document, this.metadata, this.manifest);

  /// The package document at [path] of the zip, whose file is [bytes].
  ///
  /// Throws an [EpubRefused] when it is not one.
  factory read(String path, Uint8List bytes) {
    final XDoc document;
    try {
      document = parseChapterMarkup(decodeEpubText(bytes));
    } on ChapterMarkupError catch (error) {
      throw EpubRefused(EpubRefusal.notABook, '"$path" is not XML: $error');
    }
    XEl? named(String name) =>
        document.elements.where((e) => localNameOf(e) == name).firstOrNull;
    final metadata = named('metadata');
    final manifest = named('manifest');
    if (metadata == null ||
        metadata.selfClosed ||
        manifest == null ||
        manifest.selfClosed) {
      throw EpubRefused(EpubRefusal.notABook, '"$path" lists no files');
    }
    return PackageDocument._(
      path,
      ChapterEncoding.of(bytes),
      document,
      metadata,
      manifest,
    );
  }

  /// Its path in the zip.
  final String path;

  final ChapterEncoding _encoding;

  /// Its elements, over its text.
  final XDoc document;

  /// What the book says of itself.
  final XEl metadata;

  /// The files of the book.
  final XEl manifest;

  /// The edits made so far.
  final Splices edits = Splices();

  late final Set<String> _ids = {
    for (final element in document.elements)
      if (element.id.isNotEmpty) element.id,
  };

  /// The folder its hrefs start from.
  String get dir => p.posix.dirname(path);

  /// Whether it is EPUB 3: `properties` of a file and `<meta property>` are
  /// its own, and EPUB 2 knows neither.
  late final bool isEpub3 = () {
    final root = document.elements.first;
    final major = (root.attr('version') ?? '').trim().split('.').first;
    return (int.tryParse(major) ?? 2) >= 3;
  }();

  /// An id nothing of the document has, nor was given before: [base], or
  /// [base] with a number.
  String freeId(String base) {
    var id = base;
    for (var n = 2; !_ids.add(id); n++) {
      id = '$base-$n';
    }
    return id;
  }

  /// The line break and the blanks before [element], when it starts a line.
  String indentOf(XEl? element) {
    if (element == null) return '';
    final source = document.source;
    var from = element.start;
    while (from > 0 && source[from - 1].trim().isEmpty) {
      from--;
    }
    final blank = source.substring(from, element.start);
    final line = blank.lastIndexOf('\n');
    if (line < 0) return '';
    final start = line > 0 && blank[line - 1] == '\r' ? line - 1 : line;
    return blank.substring(start);
  }

  /// Says that the book was changed [at], as an EPUB 3 has to; an EPUB 2 has
  /// no way to say it, and is left alone.
  void setModified(DateTime at) {
    if (!isEpub3) return;
    final text = packageTime(at);
    final now = metadata.descendants
        .where(
          (element) =>
              localNameOf(element) == 'meta' &&
              element.attr('property')?.trim() == modifiedProperty &&
              element.attribute('refines') == null,
        )
        .firstOrNull;
    if (now != null && !now.selfClosed) {
      edits.replace(now.openEnd, now.closeStart, text);
      return;
    }
    final last = metadata.children.whereType<XEl>().lastOrNull;
    final name = '${prefixOf(metadata)}meta';
    edits.insert(
      last?.end ?? metadata.openEnd,
      '${indentOf(last)}<$name property="$modifiedProperty">$text</$name>',
    );
  }

  /// The document with its edits, as its file's bytes; null when there is
  /// none.
  Uint8List? get written =>
      edits.isEmpty ? null : _encoding.encode(edits.applyTo(document.source));
}
