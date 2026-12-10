/// A diagram of a note saved as an image file: where it goes asked as a
/// note's export asks (`export_destination.dart`), the file made
/// (`diagram_image.dart`) and written where the user chose
/// (`export_delivery.dart`) — outside the app, or into a folder of the
/// library.
library;

import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:niman/src/diagrams/diagram_image.dart';
import 'package:niman/src/markdown/render/diagram_save_scope.dart';
import 'package:niman/src/ui/export_delivery.dart';
import 'package:niman/src/ui/export_destination.dart';
import 'package:niman/src/ui/export_seams.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:path/path.dart' as p;

/// Saves the diagram [request] asks for, of the note at the absolute
/// [notePath], as a file named [stem] — the extension the format's; what a
/// note view is lent to save its diagrams with.
typedef DiagramSaver = Future<void> Function(
  BuildContext context, {
  required String notePath,
  required String stem,
  required DiagramSaveRequest request,
});

/// The saving of diagrams as images, for one library.
final class DiagramExportFlow {
  /// Saves into the library whose absolute root [root] answers, through
  /// [seams]; [reveal] shows a folder in the tree, [pickFolder] asks for
  /// one of the library's, [startFolder] says where the system's save
  /// dialog opens for a library at a root, and [wrote] tells the library's
  /// index of the file made there.
  const new({
    required this.root,
    required this.seams,
    required this.reveal,
    required this.pickFolder,
    required this.startFolder,
    required this.wrote,
  });

  /// The open library's absolute root, or null when there is none.
  final String? Function() root;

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
  /// dismissed question writes nothing.
  Future<void> save(
    BuildContext context, {
    required String notePath,
    required String stem,
    required DiagramSaveRequest request,
  }) async {
    final root = this.root();
    if (root == null) return;
    final format = request.format;
    final name = '$stem.${format.extension}';
    final destination = await showExportDestinationDialog(
      context,
      what: AppStrings.exportDestinationWhat(format.label, name),
      // The note's own folder: the picture beside the note it is from.
      folder: _folderOf(notePath, root),
      pickFolder: (current) => pickFolder(context, current),
    );
    if (destination == null || !context.mounted) return;
    final delivery = ExportDelivery(
      saveExportFile: seams.saveExportFile,
      pickExportFolder: seams.pickExportFolder,
      wide: seams.wide,
      reveal: reveal,
      openRoot: this.root,
      wrote: wrote,
    );
    final bytes = await _bytes(context, request, delivery);
    if (bytes == null || !context.mounted) return;
    final start = await startFolder(root);
    if (!context.mounted) return;
    await delivery.deliverNote(
      context,
      (
        payload: (name: name, bytes: bytes, mimeType: format.mimeType),
        selectable: true,
        engineFailure: null,
      ),
      destination,
      root: root,
      initialDirectory: start,
    );
  }

  /// The file's bytes, or null when they could not be made — which is
  /// said, as a failed export is.
  Future<Uint8List?> _bytes(
    BuildContext context,
    DiagramSaveRequest request,
    ExportDelivery delivery,
  ) async {
    try {
      return await diagramImageBytes(
        request.drawing,
        request.style,
        format: request.format,
        background: request.background,
      );
    } on Object catch (error) {
      if (context.mounted) delivery.showFailed(context, error);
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
