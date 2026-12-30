/// What saving the edits of a book would do (#1535): each changed chapter
/// written back, block by block, and read back — or refused, with the block
/// that is why — before anything is saved. Run on an isolate; plain data.
library;

import 'dart:io';
import 'dart:typed_data';

import 'package:niman/src/core/disk_stamp.dart';
import 'package:niman/src/core/run_apart.dart';
import 'package:niman/src/epub/edit/chapter_changes.dart';
import 'package:niman/src/epub/edit/chapter_failure.dart';
import 'package:niman/src/epub/edit/chapter_source.dart';
import 'package:niman/src/epub/edit/chapter_write.dart';
import 'package:niman/src/epub/edit/epub_moves.dart';
import 'package:niman/src/epub/edit/zip_entry_read.dart';
import 'package:niman/src/epub/edit/zip_layout.dart';
import 'package:niman/src/epub/editing/chapter_load.dart';
import 'package:niman/src/epub/epub_archive.dart' show epubMaxTextBytes;

/// What saving does to one chapter.
final class ChapterReview {
  /// A chapter written back: its [changes], the new [markdown] it reads as
  /// and the [bytes] of the file.
  const new written({
    required this.file,
    required this.edited,
    required this.changes,
    required this.markdown,
    required this.bytes,
  }) : failure = null;

  /// A chapter that cannot be written: [failure] says which block.
  const new refused({
    required this.file,
    required this.edited,
    required ChapterWriteFailure this.failure,
  }) : changes = const [],
       markdown = '',
       bytes = null;

  /// The chapter's path in the zip.
  final String file;

  /// The Markdown the review was made from.
  final String edited;

  /// What changes, block by block.
  final List<ChapterChange> changes;

  /// The chapter as it reads once written.
  final String markdown;

  /// The chapter's new bytes; null when it cannot be written.
  final Uint8List? bytes;

  /// Why it cannot be written; null when it can.
  final ChapterWriteFailure? failure;
}

/// What saving would do to the book.
final class EpubEditReview {
  /// A review of [chapters], in reading order.
  const new({required this.chapters, required this.moves, required this.stamp});

  /// The chapters that change.
  final List<ChapterReview> chapters;

  /// Where the places of each written chapter went, by its file.
  final Map<String, ChapterMoves> moves;

  /// The book as it was read.
  final DiskStamp stamp;

  /// How many blocks change in all.
  int get changes =>
      chapters.fold(0, (sum, chapter) => sum + chapter.changes.length);

  /// The chapters that cannot be written.
  List<ChapterReview> get refused => [
    for (final chapter in chapters)
      if (chapter.failure != null) chapter,
  ];

  /// Whether it can be saved: there is something, and all of it can be
  /// written.
  bool get canSave => chapters.isNotEmpty && refused.isEmpty;

  /// The new bytes of every chapter, by its file in the zip.
  Map<String, Uint8List> get replacements => {
    for (final chapter in chapters) chapter.file: ?chapter.bytes,
  };

  /// Whether the review was made from exactly these [edited] texts.
  bool madeFrom(Map<String, String> edited) {
    if (edited.length != chapters.length) return false;
    for (final chapter in chapters) {
      if (edited[chapter.file] != chapter.edited) return false;
    }
    return true;
  }
}

/// The book is not the file the review was asked of: it changed on disk.
final class EpubReviewChanged implements Exception {
  /// The book at [path] changed.
  const new(this.path);

  /// The book.
  final String path;

  @override
  String toString() => 'EpubReviewChanged($path)';
}

/// Reviews the edits [edited] — Markdown by chapter file, in the order they
/// are to be written — of the book at [path], which must still be [expected].
/// On an isolate.
///
/// Throws [EpubReviewChanged].
Future<EpubEditReview> reviewEdits({
  required String path,
  required Map<String, String> edited,
  required DiskStamp expected,
}) => runApart(() => reviewEditsNow(path, edited, expected));

/// [reviewEdits], here: synchronous, for an isolate.
EpubEditReview reviewEditsNow(
  String path,
  Map<String, String> edited,
  DiskStamp expected,
) {
  if (!expected.sameAs(DiskStamp.of(path))) throw EpubReviewChanged(path);
  final input = File(path).openSync();
  try {
    final layout = ZipLayout.read(input);
    final chapters = <ChapterReview>[];
    final moves = <String, ChapterMoves>{};
    for (final MapEntry(key: file, value: text) in edited.entries) {
      final entry = layout.named(file);
      if (entry == null) throw EpubReviewChanged(path);
      try {
        final bytes = readZipEntry(
          input,
          layout,
          entry,
          limit: epubMaxTextBytes,
        );
        final resolve = chapterPictureResolver(layout, file);
        final source = EpubChapterSource.read(
          fileName: file,
          bytes: bytes,
          pictureInBook: (src) => resolve(src) != null,
        );
        if (text.replaceAll('\r\n', '\n') == source.markdown) continue;
        final back = writeBackChapter(source, text);
        chapters.add(
          ChapterReview.written(
            file: file,
            edited: text,
            changes: back.changes,
            markdown: back.markdown,
            bytes: back.bytes,
          ),
        );
        moves[file] = ChapterMoves.between(source.markdown, back.markdown);
      } on ChapterWriteFailure catch (failure) {
        chapters.add(
          ChapterReview.refused(file: file, edited: text, failure: failure),
        );
      } on Object catch (error) {
        // Whatever else goes wrong in one chapter is that chapter's refusal,
        // not the whole review's; its detail is for the log of whoever asked.
        chapters.add(
          ChapterReview.refused(
            file: file,
            edited: text,
            failure: ChapterWriteFailure(
              ChapterFailureReason.unreadable,
              -1,
              '',
              '$error',
            ),
          ),
        );
      }
    }
    if (!expected.sameAs(DiskStamp.of(path))) throw EpubReviewChanged(path);
    return EpubEditReview(chapters: chapters, moves: moves, stamp: expected);
  } finally {
    input.closeSync();
  }
}
