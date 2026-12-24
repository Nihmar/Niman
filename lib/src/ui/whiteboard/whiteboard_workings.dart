/// One open whiteboard with everything that works on it (#1609, #1610): the
/// file, the view, the selection, the commands. The pane makes one for each
/// file it shows.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/ui/note_services.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_adding.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_ask.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_controller.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_files.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_flows.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_notice.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_previews.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_session.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_viewport.dart';

/// The collaborators of one open whiteboard.
final class WhiteboardWorkings {
  /// Opens the file at [path], looked at through [viewport]. [write] opens a
  /// new text card to be written in, and [onNotice] says what became of the
  /// file.
  new({
    required String path,
    required this.viewport,
    required NoteServices Function() services,
    required String? Function() root,
    required String Function() libraryPath,
    required String Function() attachmentsFolder,
    required BuildContext? Function() context,
    required void Function(String id) write,
    required void Function(WhiteboardNotice notice) onNotice,
  }) : session = WhiteboardSession(
         path: path,
         services: services(),
         onNotice: onNotice,
       ),
       previews = WhiteboardPreviews(source: () => services().linkSource) {
    controller = WhiteboardController(
      session: session,
      viewport: viewport,
      onActivate: () => flows.activate(),
      onAddText: (at) => adding.addText(at: at),
    );
    final ask = WhiteboardAsk(
      controller: controller,
      context: context,
      services: services,
      libraryPath: libraryPath,
    );
    adding = WhiteboardAdding(
      controller: controller,
      ask: ask,
      write: write,
      files: WhiteboardFiles(
        root: root,
        services: services,
        attachmentsFolder: attachmentsFolder,
        messenger: () {
          final at = context();
          return at == null ? null : ScaffoldMessenger.maybeOf(at);
        },
      ),
    );
    flows = WhiteboardFlows(controller: controller, ask: ask, root: root);
  }

  /// The file.
  final WhiteboardSession session;

  /// Where it is looked at.
  final WhiteboardViewport viewport;

  /// The notes' first lines.
  final WhiteboardPreviews previews;

  /// The cards and what is selected.
  late final WhiteboardController controller;

  /// What adds cards.
  late final WhiteboardAdding adding;

  /// What opens and names them.
  late final WhiteboardFlows flows;

  /// Closes the file, its unsaved edits held for the library to write.
  void close() {
    controller.dispose();
    session.close();
  }
}
