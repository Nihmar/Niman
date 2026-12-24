/// The whiteboards the notes of a folder's export embed (#1615).
///
/// The export's isolate cannot draw: it asks the UI isolate, a note at a time,
/// for the picture of each, as it asks it for a print.
library;

import 'dart:isolate';

import 'package:niman/src/export/export_sources.dart';
import 'package:niman/src/export/export_tree_pages.dart';
import 'package:niman/src/export/whiteboard_pictures.dart';
import 'package:niman/src/whiteboard/whiteboard_path.dart';
import 'package:path/path.dart' as p;

/// A whiteboard an export's isolate wants drawn, answered with the path of its
/// picture, or null.
final class TreeExportWhiteboard {
  /// Asks for the whiteboard at the absolute [path], answered on [reply].
  const new(this.path, this.reply);

  /// The `.canvas` file.
  final String path;

  /// Where the answer goes.
  final SendPort reply;

  /// Has [pictures] draw it, and answers.
  Future<void> serve(WhiteboardPictures? pictures) async =>
      reply.send(await pictures?.of(path));
}

/// The pictures of the whiteboards [text] embeds, a note in [noteDir] of
/// [tree], by the target as written: absolute paths, drawn by the isolate that
/// listens to [events].
Future<Map<String, String>> drawnWhiteboards(
  String text,
  String noteDir,
  ExportTreeWalk tree,
  SendPort events,
) async {
  final drawn = <String, String>{};
  for (final target in ExportSources.pictureTargets(text)) {
    final file = ExportTreePages.fileIn(target, noteDir, tree.files);
    if (file == null || !isWhiteboardPath(file)) continue;
    final reply = ReceivePort();
    events.send(TreeExportWhiteboard(p.join(tree.root, file), reply.sendPort));
    if (await reply.first case final String picture) drawn[target] = picture;
  }
  return drawn;
}
