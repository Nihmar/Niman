/// Replacing the chosen hits in the edits of a book (#1537): each chapter that
/// has one is opened to be edited and its replacements worked out, and only
/// then, all together, are they made, a chapter's as one edit its undo takes
/// back at once.
library;

import 'dart:typed_data';

import 'package:niman/src/epub/editing/chapter_editing.dart';
import 'package:niman/src/epub/editing/epub_edit_session.dart';
import 'package:niman/src/epub/replace/replace_plan.dart';
import 'package:niman/src/epub/replace/replace_refusal.dart';
import 'package:niman/src/markdown/edit/edit_step.dart';
import 'package:niman/src/markdown/edit/selection_model.dart';

/// The hits chosen in one chapter: hit `i` is the characters
/// `[starts[i], ends[i])` of leaf `leaves[i]` of `searched`.
typedef ReplaceChoice = ({
  String file,
  List<String> searched,
  Int32List leaves,
  Int32List starts,
  Int32List ends,
});

/// What came of a replace.
final class ReplaceOutcome {
  /// What was done.
  const new({
    this.replaced = 0,
    this.refused = const {},
    this.places = const {},
    this.cancelled = false,
  });

  /// How many hits were replaced.
  final int replaced;

  /// How many were not, by why.
  final Map<ReplaceRefusal, int> refused;

  /// The line of the first replacement in each chapter that has one, in the
  /// text as it is edited now, by the chapter's file; in reading order.
  final Map<String, int> places;

  /// Whether it was stopped before anything was changed.
  final bool cancelled;

  /// How many hits were not replaced.
  int get left => refused.values.fold(0, (sum, count) => sum + count);
}

/// Replaces the hits of [choices], in reading order, with [replacement] in the
/// chapters [session] edits.
///
/// [onProgress] is told how many chapters are worked out; once [cancelled]
/// says so, nothing is changed at all. Throws [ChapterOpenException] when the
/// book is not the file the session knows: nothing is changed then either.
Future<ReplaceOutcome> replaceInBook(
  EpubEditSession session,
  List<ReplaceChoice> choices,
  String replacement, {
  void Function(int done)? onProgress,
  bool Function()? cancelled,
}) async {
  final refused = <ReplaceRefusal, int>{};
  void refuse(ReplaceRefusal why, int count) =>
      refused[why] = (refused[why] ?? 0) + count;
  final plans = <(String, ChapterEditing, int, ReplacePlan)>[];
  for (var i = 0; i < choices.length; i++) {
    if (cancelled?.call() ?? false) {
      return const ReplaceOutcome(cancelled: true);
    }
    final choice = choices[i];
    try {
      final editing = await session.open(choice.file);
      final revision = editing.buffer.revision;
      final plan = await planReplacementsInBackground(
        ReplaceRequest(
          markdown: editing.text,
          searched: choice.searched,
          leaves: choice.leaves,
          starts: choice.starts,
          ends: choice.ends,
          replacement: replacement,
          locked: [
            for (final block in editing.guard.blocks) (block.first, block.last),
          ],
        ),
      );
      plans.add((choice.file, editing, revision, plan));
    } on ChapterOpenException catch (error) {
      if (error.failure == ChapterOpenFailure.bookChanged) rethrow;
      refuse(ReplaceRefusal.unopened, choice.leaves.length);
    }
    onProgress?.call(i + 1);
  }
  if (cancelled?.call() ?? false) return const ReplaceOutcome(cancelled: true);
  // From here on nothing waits: the book gets all of it, or none.
  var replaced = 0;
  final places = <String, int>{};
  for (final (file, editing, revision, plan) in plans) {
    for (final why in plan.refused.values) {
      refuse(why, 1);
    }
    final at = plan.at;
    if (at == null) continue;
    if (editing.buffer.revision != revision || !_make(editing, plan)) {
      refuse(ReplaceRefusal.changed, plan.replaced);
      continue;
    }
    replaced += plan.replaced;
    places[file] = editing.buffer.lineOf(at);
  }
  await session.settle();
  return ReplaceOutcome(replaced: replaced, refused: refused, places: places);
}

/// Makes [plan]'s edits in [editing] as one; false when they were not made.
bool _make(ChapterEditing editing, ReplacePlan plan) {
  final edits = plan.edits;
  // The same words again: nothing to change, and nothing wrong.
  if (edits.isEmpty) return true;
  final buffer = editing.buffer;
  final hunks = <EditHunk>[];
  final text = StringBuffer();
  var at = edits.first.start;
  for (final edit in edits) {
    text
      ..write(buffer.substring(at, edit.start))
      ..write(edit.text);
    hunks.add(
      EditHunk(
        gap: edit.start - at,
        removed: buffer.substring(edit.start, edit.end),
        inserted: edit.text,
      ),
    );
    at = edit.end;
  }
  final before = buffer.revision;
  editing.surface.replaceRange(
    edits.first.start,
    at,
    '$text',
    caret: SelectionModel.at(plan.at!),
    follow: false,
    verbatim: true,
    hunks: hunks,
  );
  return buffer.revision != before;
}
