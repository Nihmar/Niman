/// One chapter of a book, ready to be edited as Markdown (#1534).
///
/// The chapter's XHTML is read once: converted to the Markdown the editor
/// shows, with the same lines the reader shows, and traced, so that every
/// block of that Markdown is known to come from a place of the XHTML — or
/// known not to, and shown read-only with the reason.
library;

import 'dart:typed_data';

import 'package:niman/src/epub/edit/chapter_bind.dart';
import 'package:niman/src/epub/edit/chapter_convert.dart';
import 'package:niman/src/epub/edit/chapter_encoding.dart';
import 'package:niman/src/epub/edit/chapter_lock.dart';
import 'package:niman/src/epub/edit/chapter_markup.dart';
import 'package:niman/src/epub/edit/chapter_markup_parser.dart';
import 'package:niman/src/epub/edit/chapter_md.dart';
import 'package:niman/src/epub/edit/chapter_rules.dart';
import 'package:niman/src/epub/edit/chapter_site_builder.dart';
import 'package:niman/src/epub/edit/chapter_trace.dart';
import 'package:niman/src/epub/epub_text_bytes.dart';

/// What a block of the Markdown is.
enum ChapterBlockKind {
  /// A paragraph.
  paragraph,

  /// A heading.
  heading,

  /// The words of a list item.
  item,

  /// The words of a note.
  note,

  /// A table.
  table,

  /// Code.
  code,

  /// A thematic break.
  rule,

  /// What the chapter has no way to say.
  other,
}

/// One block of the chapter's Markdown, as the editor shows it.
final class ChapterBlock {
  /// A block.
  const new({
    required this.kind,
    required this.firstLine,
    required this.lastLine,
    required this.sourceStart,
    required this.sourceEnd,
    required this.lock,
  });

  /// What it is.
  final ChapterBlockKind kind;

  /// The first line of the Markdown it covers.
  final int firstLine;

  /// The last line it covers.
  final int lastLine;

  /// Where it stands in the XHTML; -1 when it is not traced.
  final int sourceStart;

  /// See [sourceStart].
  final int sourceEnd;

  /// Why it cannot be edited; null when it can.
  final ChapterLock? lock;

  /// Whether it can be edited.
  bool get editable => lock == null;
}

/// A chapter, to be edited.
final class EpubChapterSource {
  new _(
    this.fileName,
    this.bytes,
    this.xhtml,
    this.encoding,
    this.markdown,
    this.anchors,
    this.document,
    this.markup,
    this.notes,
    this.builder,
    this.pictureInBook,
    this.lock,
  );

  /// Reads the chapter in [bytes]; [pictureInBook] says whether a picture,
  /// by its `src` as the chapter wrote it, is in the book.
  factory read({
    required String fileName,
    required Uint8List bytes,
    required bool Function(String src) pictureInBook,
  }) {
    final xhtml = decodeEpubText(bytes);
    final encoding = ChapterEncoding.of(bytes);
    final converter = chapterConverter(pictureInBook);
    final (:markdown, :anchors) = converter.convert(xhtml, xhtml: true);
    final document = MdDoc(markdown);
    ChapterLock? lock;
    XDoc? markup;
    NoteRules? notes;
    SiteBuilder? builder;
    if (!_sameBytes(encoding.encode(xhtml), bytes)) {
      lock = const ChapterLock(
        ChapterLockReason.bytes,
        'its bytes are not text its encoding can write back as they are',
      );
    } else {
      try {
        markup = parseChapterMarkup(xhtml);
        if (markup.body == null) {
          lock = const ChapterLock(ChapterLockReason.noBody, 'it has no body');
        }
      } on ChapterMarkupError catch (error) {
        lock = ChapterLock(
          ChapterLockReason.notXml,
          'it is not well-formed XML (${error.message})',
        );
      }
    }
    TraceResult? trace;
    if (lock == null && markup != null) {
      notes = NoteRules(markup);
      builder = SiteBuilder(markup, notes, pictureInBook);
      trace = traceChapter(
        markup,
        notes,
        markdown,
        (marked) => converter.convert(marked, xhtml: true),
      );
      lock = trace.lock;
    }
    if (lock != null || trace == null || builder == null || notes == null) {
      lockLeaves(
        document,
        lock ??
            const ChapterLock(ChapterLockReason.notTraced, 'it was not traced'),
      );
    } else {
      bindLeaves(document, notes, trace, builder);
      // A file that is all contents list is the contents list.
      final leaves = document.leaves;
      if (leaves.isNotEmpty &&
          leaves.every((l) => l.lock?.reason == ChapterLockReason.contents)) {
        lock = leaves.first.lock;
      }
    }
    return EpubChapterSource._(
      fileName,
      bytes,
      xhtml,
      encoding,
      markdown,
      anchors,
      document,
      markup,
      notes,
      builder,
      pictureInBook,
      lock,
    );
  }

  /// The chapter's file name.
  final String fileName;

  /// The chapter's bytes, as the book has them.
  final Uint8List bytes;

  /// The XHTML.
  final String xhtml;

  /// How the bytes are encoded.
  final ChapterEncoding encoding;

  /// The chapter as Markdown, the lines of the reader's, its links and
  /// pictures pointing at what the chapter wrote.
  final String markdown;

  /// The line of [markdown] each `id` of the chapter is on.
  final Map<String, int> anchors;

  /// The Markdown read into blocks.
  final MdDoc document;

  /// The XHTML as a tree; null when the chapter is not well-formed.
  final XDoc? markup;

  /// The chapter's notes.
  final NoteRules? notes;

  /// Builds the sites of the XHTML.
  final SiteBuilder? builder;

  /// Whether the book has a picture.
  final bool Function(String src) pictureInBook;

  /// Why no block of the chapter can be edited; null when some can.
  final ChapterLock? lock;

  /// Whether the chapter can be edited.
  bool get editable => lock == null;

  /// The blocks of the Markdown, in order, each with whether it can be
  /// edited.
  late final List<ChapterBlock> blocks = [
    for (final leaf in document.leaves)
      ChapterBlock(
        kind: switch (leaf.kind) {
          MdKind.paragraph => ChapterBlockKind.paragraph,
          MdKind.heading => ChapterBlockKind.heading,
          MdKind.item => ChapterBlockKind.item,
          MdKind.note => ChapterBlockKind.note,
          MdKind.table => ChapterBlockKind.table,
          MdKind.code => ChapterBlockKind.code,
          MdKind.rule => ChapterBlockKind.rule,
          MdKind.opaque => ChapterBlockKind.other,
        },
        firstLine: leaf.line,
        lastLine: leaf.lastLine < leaf.line ? leaf.line : leaf.lastLine,
        sourceStart: leaf.site?.start ?? -1,
        sourceEnd: leaf.site?.end ?? -1,
        lock: leaf.lock,
      ),
  ];

  static bool _sameBytes(Uint8List a, Uint8List b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
