/// One open whiteboard with everything that works on it (#1609, #1610): the
/// file, the view, the selection, the commands. The pane makes one for each
/// file it shows.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/ui/note_services.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_adding.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_ask.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_card_sources.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_controller.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_files.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_flows.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_notice.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_saving.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_session.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_viewport.dart';

/// The collaborators of one open whiteboard.
final class WhiteboardWorkings {
  /// Opens the file at [path], looked at through [viewport]. [write] opens a
  /// new text card to be written in, [onNotice] says what became of the
  /// file, and [openPanel] shows the library's files beside the surface.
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
    required bool Function() openPanel,
  }) : session = WhiteboardSession(
         path: path,
         services: services(),
         onNotice: onNotice,
       ) {
    _newSources = () =>
        WhiteboardCardSources(whiteboard: libraryPath(), services: services());
    sources = _newSources();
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
      sources: () => sources,
    );
    adding = WhiteboardAdding(
      controller: controller,
      ask: ask,
      write: write,
      openPanel: openPanel,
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
    saving = WhiteboardSaving(
      controller: controller,
      services: services,
      path: () => session.path,
      libraryPath: libraryPath,
      context: context,
    );
  }

  /// The file.
  final WhiteboardSession session;

  /// Where it is looked at.
  final WhiteboardViewport viewport;

  late final WhiteboardCardSources Function() _newSources;

  /// Where the cards find their files.
  late WhiteboardCardSources sources;

  /// The toolbar of a desktop, which what can be added opens from.
  final GlobalKey toolsKey = GlobalKey();

  /// The file moved, and what its cards name is looked for from there.
  void moved(String path) {
    session.moved(path);
    lookAnew();
  }

  /// The library changed what it lends: the files are looked for in it.
  void lookAnew() {
    sources.dispose();
    sources = _newSources();
  }

  /// The cards and what is selected.
  late final WhiteboardController controller;

  /// What adds cards.
  late final WhiteboardAdding adding;

  /// What opens and names them.
  late final WhiteboardFlows flows;

  /// What saves them as a picture or a PDF.
  late final WhiteboardSaving saving;

  /// Closes the file, its unsaved edits held for the library to write.
  void close() {
    controller.dispose();
    session.close();
    sources.dispose();
  }
}
