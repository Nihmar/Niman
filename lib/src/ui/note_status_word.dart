import 'package:niman/src/library/note_gone.dart';
import 'package:niman/src/ui/note_save_pipeline.dart';
import 'package:niman/src/ui/note_session.dart';
import 'package:niman/src/ui/strings.dart';

/// The status row's word on the note: loading, saving, unsaved, saved — and
/// the first failure of a run of saves, which keeps saying it until the save
/// lands (#1054).
String noteStatusWord(NoteSession session, NoteSavePipeline saves) {
  if (session.error != null) return AppStrings.noteStatusError;
  if (session.loading) return AppStrings.noteStatusLoading;
  if (saves.failure.value case final failure? when !saves.saving) {
    return failure.error is NoteGoneException
        ? AppStrings.noteStatusGone
        : AppStrings.noteStatusSaveFailed;
  }
  if (saves.saving) return AppStrings.noteStatusSaving;
  if (saves.dirty) return AppStrings.noteStatusUnsaved;
  return AppStrings.noteStatusSaved;
}
