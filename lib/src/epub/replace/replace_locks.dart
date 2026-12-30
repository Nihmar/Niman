/// Which of the searched paragraphs of a chapter cannot be edited (#1537),
/// known before anything is replaced: the book is read for it off the UI
/// isolate, a chapter at a time.
library;

import 'dart:io';

import 'package:niman/src/core/disk_stamp.dart';
import 'package:niman/src/core/run_apart.dart';
import 'package:niman/src/epub/edit/chapter_lock.dart';
import 'package:niman/src/epub/edit/zip_layout.dart';
import 'package:niman/src/epub/editing/chapter_load.dart';
import 'package:niman/src/epub/replace/replace_plan.dart';
import 'package:niman/src/epub/replace/replace_reading.dart';

/// The locks of a chapter's searched leaves.
final class ReplaceLocks {
  /// The chapter is locked by [whole], or leaf by leaf by [leaves].
  const new({this.whole, this.leaves = const {}});

  /// Why none of the chapter can be edited; null when some can.
  final ChapterLock? whole;

  /// Why each leaf that cannot be edited cannot, by its place among those
  /// searched.
  final Map<int, ChapterLock> leaves;

  /// Why leaf [index] cannot be edited; null when it can.
  ChapterLock? of(int index) => whole ?? leaves[index];
}

/// The locks of the leaves [searched] of the chapter [file] of the book at
/// [path], on an isolate. Null when the chapter cannot be read, or the book is
/// not the file [expected] any more: the replacing then says it.
Future<ReplaceLocks?> readReplaceLocks({
  required String path,
  required String file,
  required List<String> searched,
  DiskStamp? expected,
}) => runApart(() {
  final stamp = DiskStamp.of(path);
  if (stamp == null || (expected != null && !expected.sameAs(stamp))) {
    return null;
  }
  RandomAccessFile? input;
  try {
    input = File(path).openSync();
    final source = readChapterSource(input, ZipLayout.read(input), file);
    if (source == null) return null;
    return replaceLocksOf(
      markdown: source.markdown,
      whole: source.lock,
      locked: [
        for (final block in source.blocks)
          if (block.lock case final lock?)
            (first: block.firstLine, last: block.lastLine, lock: lock),
      ],
      searched: searched,
    );
  } on Object {
    return null;
  } finally {
    input?.closeSync();
  }
});

/// The locks of the leaves [searched], here: [locked] are the lines of
/// [markdown] that cannot be edited.
ReplaceLocks replaceLocksOf({
  required String markdown,
  required ChapterLock? whole,
  required List<({int first, int last, ChapterLock lock})> locked,
  required List<String> searched,
}) {
  if (whole != null || locked.isEmpty) return ReplaceLocks(whole: whole);
  final leaves = ReplaceReading.of(markdown).leaves;
  final places = placeLeaves(searched, [for (final leaf in leaves) leaf.text]);
  final out = <int, ChapterLock>{};
  for (var i = 0; i < places.length; i++) {
    if (places[i] < 0) continue;
    final lines = leaves[places[i]].node.lines;
    for (final (:first, :last, :lock) in locked) {
      if (first <= lines.last.line && last >= lines.first.line) out[i] = lock;
    }
  }
  return ReplaceLocks(leaves: out);
}
