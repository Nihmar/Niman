/// The questions a whiteboard asks (#1610), and what it says: over the pane
/// while it is there, and nothing once it is gone.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/core/files.dart';
import 'package:niman/src/ui/note_services.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_card_sources.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_controller.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_note_picker.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_prompt.dart';
import 'package:niman/src/whiteboard/whiteboard_document.dart';

/// Asks for one open whiteboard.
final class WhiteboardAsk {
  /// Asks over [context], null once the whiteboard is gone.
  const new({
    required this.controller,
    required this.context,
    required this.services,
    required this.libraryPath,
    required this.sources,
  });

  /// The whiteboard.
  final WhiteboardController controller;

  /// Where the questions are asked.
  final BuildContext? Function() context;

  /// What the library lends.
  final NoteServices Function() services;

  /// The whiteboard's own library-relative path.
  final String Function() libraryPath;

  /// Where the cards find their files.
  final WhiteboardCardSources Function() sources;

  /// Whether the whiteboard went while something was asked: the answer changes
  /// nothing then.
  bool get gone => context() == null;

  /// Says [text] at the foot of the window.
  void say(String key, String text) {
    final context = this.context();
    if (context == null) return;
    ScaffoldMessenger.maybeOf(context)
      ?..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(key: Key(key), content: Text(text)));
  }

  /// Asks for one line; null when given up or when the whiteboard went.
  Future<String?> line({
    required String name,
    required String title,
    String initial = '',
    TextInputType? keyboardType,
    bool needed = false,
  }) async {
    final context = this.context();
    if (context == null) return null;
    final line = await askWhiteboardLine(
      context,
      name: name,
      title: title,
      initial: initial,
      keyboardType: keyboardType,
      needed: needed,
    );
    return this.context() == null ? null : line;
  }

  /// Asks for a file of the library; null when given up. [title] says what it
  /// is for; by default, to be added.
  Future<String?> file({String? title}) async {
    final present = await this.present();
    final context = this.context();
    if (context == null || !context.mounted) return null;
    final path = await showWhiteboardNotePicker(
      context,
      findNotes: services().findNotes,
      recent: services().recentFiles,
      exclude: libraryPath(),
      title: title,
      present: present,
      project: sources().project,
    );
    return gone ? null : path;
  }

  /// The files of the library the whiteboard has a card of.
  Future<Set<String>> present() => sources().pathsOf({
    for (final node in controller.scene?.cards ?? const <WhiteboardNode>[])
      ?node.file,
  });

  /// The library-relative path of a note called [name] beside the whiteboard.
  String beside(String name) => joinRel([
    parentOf(libraryPath()),
    '${sanitizeName(name, fallback: AppStrings.newNoteTitle)}.md',
  ]);
}
