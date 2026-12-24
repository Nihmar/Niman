import 'package:flutter/foundation.dart';
import 'package:niman/src/library/note_writer.dart';
import 'package:niman/src/library/rescan_scheduler.dart';
import 'package:niman/src/library/session.dart';

/// Whether the open library's notes are still being read into the index
/// (#1068).
///
/// A library indexed for the first time opens on its tree and reads its
/// notes behind it, so for a while Search, Tags and the links of a note
/// answer from a partial index. The screens that read those say so while this
/// is true. One library is open at a time, so one flag serves; the session
/// sets it for the length of the content pass and clears it when the pass
/// ends, fails or the library closes.
abstract final class IndexingStatus {
  /// True while a content pass is reading the library's notes.
  static final ValueNotifier<bool> contentOwed = ValueNotifier<bool>(false);
}

/// Waits for the index of [session] to have every save made so far and to be
/// up with the disk, and says whether it is: a file is told unused by nothing
/// less (#1581). [rescans] and [writer] are the open library's, null once it
/// is closed.
Future<bool> indexSettled(
  LibrarySession session,
  RescanScheduler? Function() rescans,
  NoteWriter? Function() writer,
) async {
  final walks = rescans();
  final saves = writer();
  if (walks == null || saves == null) return false;
  await walks.settled();
  await saves.indexed;
  return identical(walks, rescans()) &&
      !walks.running &&
      session.indexProgress == null &&
      !IndexingStatus.contentOwed.value;
}
