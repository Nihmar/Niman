/// The questions a whiteboard asks (#1610), and what it says: over the pane
/// while it is there, and nothing once it is gone.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/core/files.dart';
import 'package:niman/src/ui/note_services.dart';
import 'package:niman/src/ui/strings.dart';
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
  });

  /// The whiteboard.
  final WhiteboardController controller;

  /// Where the questions are asked.
  final BuildContext? Function() context;

  /// What the library lends.
  final NoteServices Function() services;

  /// The whiteboard's own library-relative path.
  final String Function() libraryPath;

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

  /// Asks for a note of the library; null when given up.
  Future<String?> note() async {
    final context = this.context();
    if (context == null) return null;
    final path = await showWhiteboardNotePicker(
      context,
      findNotes: services().findNotes,
      present: {
        for (final node in controller.scene?.cards ?? const <WhiteboardNode>[])
          ?node.file,
      },
    );
    return gone ? null : path;
  }

  /// The library-relative path of a note called [name] beside the whiteboard.
  String beside(String name) => joinRel([
    parentOf(libraryPath()),
    '${sanitizeName(name, fallback: AppStrings.newNoteTitle)}.md',
  ]);
}
