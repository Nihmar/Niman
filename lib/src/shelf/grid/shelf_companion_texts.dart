/// Which books have a review, and which are annotated (#1523): what only the
/// text of their companion notes says.
library;

import 'dart:io';

import 'package:niman/src/annotations/annotation_mark.dart';
import 'package:niman/src/annotations/review_block.dart';
import 'package:niman/src/core/run_apart.dart';
import 'package:niman/src/markdown/note_load.dart';
import 'package:niman/src/shelf/grid/shelf_companion.dart';
import 'package:path/path.dart' as p;

/// What the text of a companion says.
typedef CompanionText = ({bool review, bool annotated});

/// Reads the companion notes of the library at [root], on an isolate and only
/// when a filter asks; a note read once is read again when it changes.
final class ShelfCompanionTexts {
  /// The texts of the library at [root] (absolute).
  new(this.root);

  /// The library's absolute path.
  final String root;

  final Map<String, (ShelfCompanion, CompanionText)> _read = {};

  /// The books among those of [companions] with a review, and the annotated
  /// ones. The review is the one in a book's first companion, which is where
  /// it is written (`VerdictNotes`).
  Future<({Set<int> reviewed, Set<int> annotated})> of(
    List<ShelfCompanion> companions,
  ) async {
    final stale = [
      for (final note in companions)
        if (!_holds(note)) note,
    ];
    if (stale.isNotEmpty) {
      final read = await _texts(root, [for (final note in stale) note.path]);
      for (final (i, note) in stale.indexed) {
        if (read[i] case final text?) {
          _read[note.path] = (note, text);
        } else {
          _read.remove(note.path);
        }
      }
    }
    final paths = {for (final note in companions) note.path};
    _read.removeWhere((path, _) => !paths.contains(path));
    final seen = <int>{};
    final reviewed = <int>{};
    final annotated = <int>{};
    for (final note in companions) {
      final first = seen.add(note.book);
      final text = _read[note.path]?.$2;
      if (text == null) continue;
      if (first && text.review) reviewed.add(note.book);
      if (text.annotated) annotated.add(note.book);
    }
    return (reviewed: reviewed, annotated: annotated);
  }

  bool _holds(ShelfCompanion note) {
    final held = _read[note.path]?.$1;
    return held != null &&
        held.size == note.size &&
        held.modified == note.modified;
  }

  /// What each note says, null for one that cannot be read now.
  static Future<List<CompanionText?>> _texts(String root, List<String> paths) =>
      runApart(() async {
        final out = <CompanionText?>[];
        for (final path in paths) {
          try {
            final file = File(p.joinAll([root, ...path.split('/')]));
            final text = normalizedLineEndings(await file.readAsString());
            out.add((
              review: reviewOf(text).isNotEmpty,
              // A bookmark is no highlight, and says nothing of the book.
              annotated: annotationLinksIn(text).any((l) => !l.bookmark),
            ));
          } on FileSystemException {
            out.add(null);
          }
        }
        return out;
      });
}
