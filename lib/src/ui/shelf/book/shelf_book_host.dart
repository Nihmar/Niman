/// What the shell gives the Shelf for a library book's page (#1524) and for
/// what is done to the books from their list.
library;

import 'package:flutter/widgets.dart';
import 'package:niman/src/attachments/duplicates/duplicate_group.dart';
import 'package:niman/src/export/export_files.dart';
import 'package:niman/src/ui/unsaved_notes.dart';

/// The shell's side of the library's books.
@immutable
final class ShelfBookHost {
  /// The seams given.
  const new({
    required this.openPlace,
    this.readIncognito,
    this.unsaved,
    this.delete,
    this.keepOne,
    this.saveFile,
    this.pickFolder,
  });

  /// Opens the file at a library-relative path at the place a link's fragment
  /// names.
  final void Function(String path, String fragment) openPlace;

  /// Opens the file at a library-relative path in incognito; null where that
  /// is not offered.
  final ValueChanged<String>? readIncognito;

  /// The texts the disk does not have yet, the review among them.
  final UnsavedTracker? unsaved;

  /// Moves the files at library-relative paths to the trash, as the tree
  /// does: what is open of them is closed, and one Undo brings them back.
  final Future<void> Function(BuildContext context, List<String> paths)? delete;

  /// Keeps the file at a library-relative path of a group in the place of the
  /// others, which go to the trash once what named them names it.
  final Future<void> Function(
    BuildContext context,
    DuplicateGroup group,
    String kept,
  )?
  keepOne;

  /// The system's save dialog; the app's own when null.
  final SaveExportFile? saveFile;

  /// The system's folder dialog; the app's own when null.
  final PickExportFolder? pickFolder;
}
