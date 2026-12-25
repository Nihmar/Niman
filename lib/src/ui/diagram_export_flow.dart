/// A diagram of a note saved as an image file: where it goes asked as a
/// note's export asks (`export_destination.dart`), the file made
/// (`diagram_image.dart`) and written where the user chose
/// (`export_delivery.dart`) — outside the app, or into a folder of the
/// library.
library;

import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/diagrams/diagram_image.dart';
import 'package:niman/src/markdown/render/diagram_save_scope.dart';
import 'package:niman/src/ui/export_delivery.dart';
import 'package:niman/src/ui/export_destination.dart';
import 'package:niman/src/ui/export_seams.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:path/path.dart' as p;

const AppLogger _log = AppLogger(name: 'diagram-export');

/// Saves the diagram [request] asks for, of the note at the absolute
/// [notePath], as a file named [stem] — the extension the format's; what a
/// note view is lent to save its diagrams with. It does not depend on the
/// note's tab staying open, and does not throw: a failure is said.
typedef DiagramSaver = Future<void> Function({
  required String notePath,
  required String stem,
  required DiagramSaveRequest request,
});

/// Saves the drawing [make] gives as a file named [name], of the media type
/// [mimeType] and called [label] in the question, for the file at the absolute
/// path [beside]. As [DiagramSaver], it does not throw.
typedef FileSaver = Future<void> Function({
  required String beside,
  required String name,
  required String label,
  required String mimeType,
  required Future<Uint8List> Function() make,
});

/// The saving of diagrams and other drawings, for one library.
final class DiagramExportFlow {
  /// Saves into the library whose absolute root [root] answers, through
  /// [seams]; [context] is the shell's, which asks and says what happened
  /// whatever becomes of the note's tab, [reveal] shows a folder in the
  /// tree, [pickFolder] asks for one of the library's, [startFolder] says
  /// where the system's save dialog opens for a library at a root, and
  /// [wrote] tells the library's index of the file made there.
  const new({
    required this.root,
    required this.context,
    required this.seams,
    required this.reveal,
    required this.pickFolder,
    required this.startFolder,
    required this.wrote,
  });

  /// The open library's absolute root, or null when there is none.
  final String? Function() root;

  /// The shell's context, which outlives a note's tab: the question is put
  /// on it and the outcome said on it, so closing the tab the diagram was
  /// saved from while the picture is drawn does not drop the save.
  final BuildContext Function() context;

  /// The dialogs the file goes through.
  final ExportSeams seams;

  /// Shows a folder in the tree.
  final void Function(String folder) reveal;

  /// Asks for a folder of the library, from the library-relative current
  /// one; null when the picker is dismissed.
  final Future<String?> Function(BuildContext context, String current)
  pickFolder;

  /// Where the system's save dialog opens for the library at an absolute
  /// root; null leaves it to the system.
  final Future<String?> Function(String root) startFolder;

  /// Tells the index of the library at the given root of a file the flow
  /// wrote into it, by absolute path (`LibrarySession.wrote`): the file is
  /// written behind the ops' back, and waiting for the watcher to see it
  /// left it out of the tree and the search until a re-index.
  final Future<void> Function(String root, String path) wrote;

  /// Asks where the diagram goes, makes its file and writes it there; a
  /// dismissed question writes nothing, and a failure after it — the
  /// picture, the folder the dialog opens at, the write — is said, as a
  /// failed export is.
  Future<void> save({
    required String notePath,
    required String stem,
    required DiagramSaveRequest request,
  }) => saveFile(
    beside: notePath,
    name: '$stem.${request.format.extension}',
    label: request.format.label,
    mimeType: request.format.mimeType,
    make: () => diagramImageBytes(
      request.drawing,
      request.style,
      format: request.format,
      background: request.background,
    ),
  );

  /// Asks where the file goes, [make]s it and writes it there, as [save] does
  /// for a diagram (#1615).
  Future<void> saveFile({
    required String beside,
    required String name,
    required String label,
    required String mimeType,
    required Future<Uint8List> Function() make,
  }) async {
    final root = this.root();
    if (root == null || !context().mounted) return;
    final destination = await showExportDestinationDialog(
      context(),
      what: AppStrings.exportDestinationWhat(label, name),
      // The file's own folder: the picture beside what it is from.
      folder: _folderOf(beside, root),
      pickFolder: (current) => pickFolder(context(), current),
    );
    if (destination == null) return;
    final delivery = ExportDelivery(
      saveExportFile: seams.saveExportFile,
      pickExportFolder: seams.pickExportFolder,
      wide: seams.wide,
      reveal: reveal,
      openRoot: this.root,
      wrote: wrote,
    );
    try {
      final bytes = await make();
      final start = await _startFolder(root);
      if (!context().mounted) return;
      await delivery.deliverNote(
        context(),
        (
          payload: (name: name, bytes: bytes, mimeType: mimeType),
          selectable: true,
          engineFailure: null,
        ),
        destination,
        root: root,
        initialDirectory: start,
      );
    } on Object catch (error) {
      if (context().mounted) delivery.showFailed(context(), error);
    }
  }

  /// Where the system's save dialog opens for the library at [root]; null,
  /// the system's own folder, when that cannot be said: a hint is no reason
  /// to drop the save.
  Future<String?> _startFolder(String root) async {
    try {
      return await startFolder(root);
    } on Object catch (error) {
      _log.warning('no start folder for a diagram save: $error');
      return null;
    }
  }

  /// The library-relative folder of the note at the absolute [path]; the
  /// top when the note is not in the library at [root].
  static String _folderOf(String path, String root) {
    if (!p.isWithin(root, path)) return '';
    final folder = p.dirname(p.relative(path, from: root));
    return folder == '.' ? '' : p.posix.joinAll(p.split(folder));
  }
}
