/// What a library gives the save of a book's text (#1535), from its session.
library;

import 'package:niman/src/annotations/epub_place_follow.dart';
import 'package:niman/src/epub/editing/epub_edit_saver.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/reading/reading_positions.dart';

/// The seams of a save in the library of [controller], with [saveOpen]
/// saving the notes that have unsaved text; null while it has no operations.
Future<EpubSaveSeams?> Function() epubSaveSeamsOf(
  LibrarySession controller,
  Future<void> Function() saveOpen,
) => () async {
  final ops = controller.ops;
  final root = controller.root;
  if (ops == null || root == null) return null;
  final fields = await controller.fieldSource;
  final links = await controller.linkSource;
  return EpubSaveSeams(
    ops: ops,
    follow: fields == null || links == null
        ? null
        : EpubPlaceFollow(
            ops: ops,
            fields: fields,
            links: links,
            mentions: links,
            positions: ReadingPositions(root),
          ),
    flushOpen: saveOpen,
    syncs: () => controller.sync?.status.destination != null,
  );
};
