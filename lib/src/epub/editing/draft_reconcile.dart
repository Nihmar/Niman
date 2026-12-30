/// A draft whose book already has what it says (#1535): the app was closed
/// between a save's publishing the book and its taking the draft away. Its
/// chapters read as the book's own, and go; what is left is kept.
library;

import 'dart:io';

import 'package:niman/src/core/disk_stamp.dart';
import 'package:niman/src/core/run_apart.dart';
import 'package:niman/src/epub/draft/epub_draft.dart';
import 'package:niman/src/epub/edit/chapter_source.dart';
import 'package:niman/src/epub/edit/zip_entry_read.dart';
import 'package:niman/src/epub/edit/zip_layout.dart';
import 'package:niman/src/epub/editing/changed_count.dart';
import 'package:niman/src/epub/editing/chapter_load.dart';
import 'package:niman/src/epub/epub_archive.dart' show epubMaxTextBytes;

/// [draft] without the chapters the book at [path] holds as they are written
/// there; the same draft, identical, when the book is the file it was made
/// on or nothing is. On an isolate.
Future<EpubDraft> reconcileDraft(String path, EpubDraft draft) async =>
    await runApart<EpubDraft?>(() {
      // A draft that comes back from an isolate is a copy: one that is the
      // same is said to be, not sent.
      final next = reconcileDraftNow(path, draft);
      return identical(next, draft) ? null : next;
    }) ??
    draft;

/// [reconcileDraft], here.
EpubDraft reconcileDraftNow(String path, EpubDraft draft) {
  final stamp = DiskStamp.of(path);
  if (stamp == null ||
      (stamp.size == draft.size &&
          stamp.modified.millisecondsSinceEpoch == draft.modifiedMs)) {
    return draft;
  }
  RandomAccessFile? input;
  try {
    input = File(path).openSync();
    final layout = ZipLayout.read(input);
    final kept = <String, DraftChapter>{};
    var dropped = false;
    for (final MapEntry(key: file, value: chapter) in draft.chapters.entries) {
      final entry = layout.named(file);
      if (entry == null) {
        kept[file] = chapter;
        continue;
      }
      final resolve = chapterPictureResolver(layout, file);
      final now = EpubChapterSource.read(
        fileName: file,
        bytes: readZipEntry(input, layout, entry, limit: epubMaxTextBytes),
        pictureInBook: (src) => resolve(src) != null,
      ).markdown;
      if (changedParagraphsOf(now, chapter.edited) == 0 &&
          chapter.original != chapter.edited) {
        dropped = true;
        // What the book holds is the draft's now; only what was not placed
        // is still to do.
        if (chapter.unplaced.isNotEmpty) {
          kept[file] = DraftChapter(
            original: now,
            edited: now,
            unplaced: chapter.unplaced,
          );
        }
      } else {
        kept[file] = chapter;
      }
    }
    return dropped ? draft.withChapters(kept) : draft;
  } on Object {
    return draft;
  } finally {
    input?.closeSync();
  }
}
