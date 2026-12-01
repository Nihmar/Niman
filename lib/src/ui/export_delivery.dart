/// Where an export goes once it is made (#24, split out of
/// `shell_export_flow.dart`): the file written, and the banner that says
/// where it landed.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/export/export_files.dart';
import 'package:niman/src/ui/file_tree_context.dart';
import 'package:niman/src/ui/note_export_builder.dart';
import 'package:niman/src/ui/strings.dart';

/// Writes what an export made and says where it went.
final class ExportDelivery {
  /// Saves through [saveExportFile]; [wide] says whether the window is
  /// wide, as the banner's close button needs.
  const new({required this.saveExportFile, required this.wide});

  /// Saves one exported file where the user picks.
  final SaveExportFile saveExportFile;

  /// Whether the window is wide: a close button on the banner there.
  final bool Function() wide;

  /// Saves the note [built] where the user picks — the save dialog, opening
  /// at [initialDirectory] — and says where it landed. A dismissed dialog
  /// says nothing; a failed write says so.
  Future<void> saveNote(
    BuildContext context,
    BuiltNoteExport built, {
    String? initialDirectory,
  }) async {
    final payload = built.payload;
    final String? place;
    try {
      place = await saveExportFile(
        name: payload.name,
        bytes: payload.bytes,
        mimeType: payload.mimeType,
        dialogTitle: AppStrings.exportTitle,
        // Where the library says the dialog opens (#1286).
        initialDirectory: initialDirectory,
      );
    } on Object catch (error) {
      if (context.mounted) showFailed(context, error);
      return;
    }
    if (place == null || !context.mounted) return;
    showDone(
      context,
      place,
      picture: !built.selectable,
      engineFailure: built.engineFailure,
    );
  }

  /// Says an export failed with [error].
  void showFailed(BuildContext context, Object error) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(AppStrings.exportFailed(error))));
  }

  /// Says where an export landed, with a way to its folder where the OS
  /// can be given one (a desktop; on Android the picker already knows),
  /// and — for a PDF drawn here — that it is a picture of the pages, with
  /// [engineFailure] saying why when the engine was there and failed.
  void showDone(
    BuildContext context,
    String place, {
    bool picture = false,
    String? engineFailure,
  }) {
    final lines = <String>[AppStrings.exportDone(place)];
    if (picture) {
      lines.add(AppStrings.exportPdfPicture);
      if (engineFailure != null) {
        lines.add(AppStrings.exportPdfEngineFailed(engineFailure));
      }
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        // An action would keep it up until it is dismissed by hand (#508):
        // the banner says where the file went, and the way there is offered,
        // not demanded — it goes on its own.
        persist: false,
        // A close button on the roomy layouts; a phone has the swipe and the
        // timeout, and no width to spare for it.
        showCloseIcon: wide(),
        content: Text(lines.join('\n')),
        action: supportsTreeContextActions
            ? SnackBarAction(
                label: AppStrings.openInFileManager,
                onPressed: () => unawaited(_reveal(context, place)),
              )
            : null,
      ),
    );
  }

  /// Shows the export in the file manager, reporting the outcome: a button
  /// that silently does nothing is worse than no button.
  Future<void> _reveal(BuildContext context, String place) async {
    final outcome = await runTreeContextAction(
      place,
      TreeContextAction.openInFileManager,
    );
    if (!context.mounted || outcome == TreeContextOutcome.opened) return;
    final message = switch (outcome) {
      TreeContextOutcome.missing => AppStrings.openFileMissing,
      _ => AppStrings.openFileFailed,
    };
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }
}
