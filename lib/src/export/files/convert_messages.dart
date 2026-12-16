/// What a conversion's isolate says to the UI isolate, and the question it
/// asks (#1547).
///
/// All plain data: the isolate has no session, no link index and no tasks,
/// and says what it did one fact at a time, so that a handle that has to kill
/// it still knows what it wrote and what it left behind.
library;

import 'dart:isolate';

import 'package:meta/meta.dart';
import 'package:niman/src/export/files/convert_plan.dart';
import 'package:niman/src/export/files/convert_result.dart';
import 'package:niman/src/export/printed_todo_block.dart';

/// The notes and where each goes: the first thing said, and what a retry
/// reuses.
@immutable
final class ConvertPlanned {
  /// The [plan] of a run.
  const new(this.plan);

  /// The plan.
  final ConvertPlan plan;
}

/// A folder the run made: kept in case a kill leaves it empty.
@immutable
final class ConvertMadeFolder {
  /// The folder at [path] was made.
  const new(this.path);

  /// The folder, absolute.
  final String path;
}

/// The hidden file being written, or null once it is renamed in or removed.
@immutable
final class ConvertTemp {
  /// A write is under way at [path].
  const new(this.path);

  /// The temp file, absolute.
  final String? path;
}

/// The folder a PDF run prints its pages in.
@immutable
final class ConvertScratch {
  /// The scratch folder is at [path].
  const new(this.path);

  /// The folder, absolute.
  final String path;
}

/// A note was converted into [path].
@immutable
final class ConvertWrote {
  /// The note [note] is now the file at [path].
  const new(this.note, this.path);

  /// The note, library-relative.
  final String note;

  /// The file, absolute, as it was finally named.
  final String path;
}

/// Where a pause has got to, as the isolate says it.
enum ConvertHold {
  /// The run goes on: no pause, or the one there was is lifted.
  released,

  /// The pause is heard; the note in hand is still being finished.
  heard,

  /// The note in hand is done and the next does not start until the run goes
  /// on: nothing is being written.
  waiting,
}

/// The isolate's word on its pause: [state] is where it has got to.
@immutable
final class ConvertHoldNotice {
  /// The pause is at [state].
  const new(this.state);

  /// Where it is.
  final ConvertHold state;
}

/// The run is over, as [end] says; the isolate has nothing more to say.
@immutable
final class ConvertEnded {
  /// The run ended as [end].
  const new(this.end);

  /// How it ended.
  final ConvertEnd end;
}

/// What the UI isolate alone can answer about a note: where its pictures and
/// its cover are, which the link index knows, and what its `todo` fences list,
/// which the tasks know.
///
/// The isolate sends the targets and the fences' sources it took from the
/// note, never its text; it asks for no more than the note needs, and not at
/// all for a note that needs nothing.
@immutable
final class ConvertAsk {
  /// Asks about the note at [note].
  const new({
    required this.note,
    required this.pictures,
    required this.todo,
    required this.reply,
    this.cover,
  });

  /// The note, library-relative.
  final String note;

  /// The picture targets as the note writes them.
  final List<String> pictures;

  /// The cover's target, as the note's frontmatter writes it.
  final String? cover;

  /// The source of each closed `todo` fence.
  final List<String> todo;

  /// Where the [ConvertAnswer] goes.
  final SendPort reply;
}

/// What the UI isolate knows of a note.
@immutable
final class ConvertAnswer {
  /// The answer: each picture target that was found, as the file it is.
  const new({
    this.pictures = const <String, String>{},
    this.cover,
    this.todo = const <String, PrintedTodoBlock>{},
    this.error,
  });

  /// An answer that says the question could not be answered, for [error].
  const new failed(String this.error)
    : pictures = const <String, String>{},
      cover = null,
      todo = const <String, PrintedTodoBlock>{};

  /// Absolute paths, by the target as written; a target not found is not in
  /// it, and stays as the note wrote it.
  final Map<String, String> pictures;

  /// The cover's file, absolute; null when there is none or it was not found.
  final String? cover;

  /// The lists the fences are now, by the key of their source.
  final PrintedTodoBlocks todo;

  /// Why the note cannot be converted, when the question could not be
  /// answered.
  final String? error;
}

/// How the UI side answers a [ConvertAsk]. See `convertResolver`.
typedef ConvertResolver = Future<ConvertAnswer> Function(ConvertAsk ask);
