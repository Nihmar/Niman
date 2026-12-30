/// The places of a book's text an entry can be put at: the one being read,
/// and its headings.
library;

import 'package:archive/archive_io.dart' show InputFileStream;
import 'package:niman/src/core/run_apart.dart';
import 'package:niman/src/epub/contents/chapter_anchors.dart';
import 'package:niman/src/epub/contents/contents_chapter.dart';
import 'package:niman/src/epub/contents/contents_entry.dart';
import 'package:niman/src/epub/contents/contents_package.dart';
import 'package:niman/src/epub/contents/contents_words.dart';
import 'package:niman/src/epub/edit/chapter_md.dart';
import 'package:niman/src/epub/epub_archive.dart';

/// The place being read: where it is, and whether it had to be the start of
/// its chapter because nothing in the chapter can be marked.
typedef ContentsHere = ({
  ContentsSpot spot,
  ContentsChapter chapter,
  bool onlyStart,
});

/// The headings of a chapter.
typedef ChapterHeadings = ({
  String file,
  ContentsChapter chapter,
  List<ContentsSpot> headings,
  bool onlyStart,
});

/// The place at [line] of the chapter [file] of the book at [path], on an
/// isolate. [navigation] is the book's navigation document. Null when the
/// book does not have the chapter any more.
Future<ContentsHere?> contentsHere({
  required String path,
  required String file,
  required int line,
  String? navigation,
}) => runApart(() => contentsHereNow(path, file, line, navigation));

/// [contentsHere], here: synchronous, for an isolate.
ContentsHere? contentsHereNow(
  String path,
  String file,
  int line,
  String? navigation,
) => _reading(path, (archive) {
  final places = ChapterAnchors.of(archive, file);
  if (places == null || places.blocks.isEmpty) return null;
  final block = places.blocks.firstWhere(
    (block) =>
        line <= (block.lastLine < block.line ? block.line : block.lastLine),
    orElse: () => places.blocks.last,
  );
  final free = places.fragmentAt(block.line) != null;
  final canMark =
      free ||
      (file != navigation &&
          places.marked([block.line]).ids.containsKey(block.line));
  return (
    spot: ContentsSpot.at(
      file,
      places,
      block,
      _title(places, block),
      canMark: canMark,
    ),
    chapter: ContentsChapter.of(places),
    onlyStart: !canMark,
  );
});

/// The words at [block], or the first after it when it has none: a picture,
/// a rule.
String _title(ChapterAnchors places, MdLeaf block) {
  for (final next in places.blocks.skip(places.blocks.indexOf(block))) {
    final words = wordsOfBlock(places.source, next);
    if (words.isNotEmpty) return words;
  }
  return '';
}

/// The headings of the chapters of the book at [path], chapter by chapter, on
/// an isolate. The navigation document's own are not among them.
Future<List<ChapterHeadings>> contentsHeadings(String path) =>
    runApart(() => contentsHeadingsNow(path));

/// [contentsHeadings], here: synchronous, for an isolate.
List<ChapterHeadings> contentsHeadingsNow(String path) =>
    _reading(path, (archive) {
      final package = ContentsPackage.of(archive);
      return [
        for (final file in {...package.spine})
          if (file != package.nav)
            if (ChapterAnchors.of(archive, file) case final places?)
              _headings(file, places),
      ];
    });

ChapterHeadings _headings(String file, ChapterAnchors places) {
  final found = [
    for (final block in places.blocks)
      if (block.kind == MdKind.heading)
        if (wordsOfBlock(places.source, block) case final title
            when title.isNotEmpty)
          (block: block, title: title),
  ];
  final marked = places.marked([for (final one in found) one.block.line]).ids;
  bool canOpen(MdLeaf block) =>
      places.fragmentAt(block.line) != null || marked.containsKey(block.line);
  final some = found.where((one) => canOpen(one.block)).toList();
  final onlyStart = some.length < found.length;
  return (
    file: file,
    chapter: ContentsChapter.of(places),
    headings: [
      // Of a chapter none of whose headings can be opened, the first names
      // its start.
      if (some.isEmpty && found.isNotEmpty)
        ContentsSpot.at(
          file,
          places,
          found.first.block,
          found.first.title,
          canMark: false,
        ),
      for (final one in some)
        ContentsSpot.at(file, places, one.block, one.title, canMark: true),
    ],
    onlyStart: onlyStart,
  );
}

/// [entries] with the places that have no `id` yet found again in the book at
/// [path], which changed since, on an isolate.
Future<List<ContentsEntry>> contentsRelocated(
  String path,
  List<ContentsEntry> entries,
) => runApart(() => contentsRelocatedNow(path, entries));

/// [contentsRelocated], here: synchronous, for an isolate.
///
/// A place is the nearest that says what it said. Where nothing does, the
/// entry opens its chapter at the start.
List<ContentsEntry> contentsRelocatedNow(
  String path,
  List<ContentsEntry> entries,
) => _reading(path, (archive) {
  final chapters = <String, ChapterAnchors?>{};
  return [
    for (final entry in entries)
      if (entry.place case (:final file, :final line, :final text))
        _relocated(
          entry,
          chapters[file] ??= ChapterAnchors.of(archive, file),
          file,
          line,
          text,
        )
      else
        entry,
  ];
});

ContentsEntry _relocated(
  ContentsEntry entry,
  ChapterAnchors? places,
  String file,
  int line,
  String text,
) {
  final lines = places?.source.document.lines ?? const <String>[];
  final same = [
    for (final block in places?.blocks ?? const <MdLeaf>[])
      if (lines[block.line] == text) block.line,
  ]..sort((a, b) => (a - line).abs().compareTo((b - line).abs()));
  final at = same.firstOrNull;
  final fragment = at == null ? '' : places!.fragmentAt(at);
  final marked =
      at != null &&
      fragment == null &&
      places!.marked([at]).ids.containsKey(at);
  return entry.placed(
    target: marked ? null : (file: file, fragment: fragment ?? ''),
    place: marked ? (file: file, line: at, text: text) : null,
  );
}

T _reading<T>(String path, T Function(EpubArchive archive) read) {
  final input = InputFileStream(path);
  try {
    return read(EpubArchive.open(input));
  } finally {
    input.closeSync();
  }
}
