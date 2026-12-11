import 'package:flutter/material.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/ui/name_dialog.dart';
import 'package:niman/src/ui/strings.dart';

/// "Keep this version" (#1467), from the note's ⋮ menu: asks for a name, saves
/// the open notes so the disk holds what is on screen, and keeps the note's
/// text as it is now under that name. The history's rotation never drops a
/// kept version; the history page lists it by its name, and releasing it
/// there lets it rotate like any other.
Future<void> keepNoteVersionFlow(
  BuildContext context,
  NoteOperations? ops,
  String path, {
  required Future<void> Function() saveOpen,
}) async {
  if (ops == null) return;
  final messenger = ScaffoldMessenger.of(context);
  final name = (await showNameDialog(
    context,
    title: AppStrings.historyKeepTitle,
    initial: '',
  ))?.trim();
  if (name == null || name.isEmpty) return;
  try {
    await saveOpen();
    final kept = await ops.keepNoteVersion(path, name);
    messenger.showSnackBar(
      SnackBar(content: Text(AppStrings.historyKeptDone(kept))),
    );
  } on Object catch (error) {
    const AppLogger(name: 'history').warning('keep "$path": $error');
    messenger.showSnackBar(
      SnackBar(content: Text(AppStrings.noteSaveFailedSnack)),
    );
  }
}
