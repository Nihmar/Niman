/// Where an export goes once it is made (#24): the file written, and the
/// banner that says where it landed.
library;

import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:niman/src/convert/note_file_builder.dart';
import 'package:niman/src/core/files.dart';
import 'package:niman/src/export/export_files.dart';
import 'package:niman/src/ui/export_destination.dart';
import 'package:niman/src/ui/file_tree_context.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:path/path.dart' as p;

/// Where an export landed: `place` says it, `path` is its absolute path when
/// `place` is not it, and `folder` is the library-relative folder it is in
/// when it is in the library, whose absolute root is `root`.
typedef ExportLanding = ({
  String place,
  String? path,
  String? folder,
  String? root,
});

/// Writes what an export made and says where it went.
final class ExportDelivery {
  /// Saves through [saveExportFile] and [pickExportFolder]; [wide] says
  /// whether the window is wide, as the banner's close button needs, and
  /// [reveal] shows a folder of the library in the tree — when [openRoot],
  /// the root of the library open now, is still the one the file was
  /// written into — and [wrote] tells that library's index of the file.
  const new({
    required this.saveExportFile,
    required this.pickExportFolder,
    required this.wide,
    required this.reveal,
    required this.openRoot,
    required this.wrote,
  });

  /// Saves one exported file where the user picks.
  final SaveExportFile saveExportFile;

  /// Picks the folder a folder's export is written into.
  final PickExportFolder pickExportFolder;

  /// Whether the window is wide: a close button on the banner there.
  final bool Function() wide;

  /// Shows a folder of the library in the tree, by library-relative path.
  final void Function(String folder) reveal;

  /// The root of the library open now, or null when there is none.
  final String? Function() openRoot;

  /// Tells the index of the library at the given root of a file an export
  /// wrote into it, by absolute path (`LibrarySession.wrote`): the file is
  /// written behind the ops' back, and waiting for the watcher to see it
  /// left it out of the tree and the search until a re-index.
  final Future<void> Function(String root, String path) wrote;

  /// Tells the index of [path] when it is in the library open now — the
  /// one written into, or a place the save dialog picked inside it.
  Future<void> _indexIfInLibrary(String path) async {
    final root = openRoot();
    if (root == null || !p.isWithin(root, path)) return;
    try {
      await wrote(root, path);
    } on Object {
      // The watcher, or the next walk, is still there to find it.
    }
  }

  /// Writes the note [built] where [destination] says: outside the app
  /// ([saveNote]) or into the library's folder under [root] — a name no file
  /// there holds ([uniqueFileName]: `note_1.pdf`), written whole under a
  /// hidden name and renamed, then told to the index — and says where it
  /// went.
  Future<void> deliverNote(
    BuildContext context,
    ConvertBuilt built,
    ExportDestination destination, {
    required String root,
    String? initialDirectory,
  }) async {
    switch (destination) {
      case ExportOutside():
        await saveNote(context, built, initialDirectory: initialDirectory);
      case ExportIntoLibrary(:final folder):
        await _writeIntoLibrary(context, built, folder, root);
    }
  }

  Future<void> _writeIntoLibrary(
    BuildContext context,
    ConvertBuilt built,
    String folder,
    String root,
  ) async {
    final dir = Directory(folder.isEmpty ? root : p.join(root, folder));
    final wanted = built.payload.name;
    final String name;
    try {
      name = await uniqueFileName(
        dir,
        p.basenameWithoutExtension(wanted),
        p.extension(wanted),
      );
      await writeFileAtomically(
        File(p.join(dir.path, name)),
        built.payload.bytes,
      );
    } on Object catch (error) {
      if (context.mounted) showFailed(context, error);
      return;
    }
    await _indexIfInLibrary(p.join(dir.path, name));
    if (!context.mounted) return;
    showLanded(
      context,
      (
        place: folder.isEmpty ? name : '$folder/$name',
        path: p.join(dir.path, name),
        folder: folder,
        root: root,
      ),
      picture: !built.selectable,
      engineFailure: built.engineFailure,
    );
  }

  /// Saves the note [built] where the user picks — the save dialog, opening
  /// at [initialDirectory] — and says where it landed. A dismissed dialog
  /// says nothing; a failed write says so.
  Future<void> saveNote(
    BuildContext context,
    ConvertBuilt built, {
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
    if (place == null) return;
    // The save dialog may have been pointed inside the library.
    await _indexIfInLibrary(place);
    if (!context.mounted) return;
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

  /// Says where an export [landing] is, showing its folder in the tree when
  /// it is in the library — and that library is still the one open: a long
  /// export outlives a switch of library, and its folder is not in this
  /// tree. [picture] and [engineFailure] as [showDone].
  void showLanded(
    BuildContext context,
    ExportLanding landing, {
    bool picture = false,
    String? engineFailure,
  }) {
    final folder = landing.folder;
    if (folder != null && landing.root == openRoot()) reveal(folder);
    showDone(
      context,
      landing.place,
      picture: picture,
      engineFailure: engineFailure,
      path: landing.path,
    );
  }

  /// Says where an export landed, with a way to its folder where the OS
  /// can be given one (a desktop; on Android the picker already knows),
  /// and — for a PDF drawn here — that it is a picture of the pages, with
  /// [engineFailure] saying why when the engine was there and failed.
  ///
  /// [path] is the file's absolute path when [place] is not it — a file in
  /// the library is said by its library-relative path — for the way to the
  /// file manager.
  void showDone(
    BuildContext context,
    String place, {
    bool picture = false,
    String? engineFailure,
    String? path,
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
                onPressed: () => unawaited(_reveal(context, path ?? place)),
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
