/// What the chapter editor's buttons and keys do (#1535): the few formats a
/// book's text has and the write-back can store — bold, italic, a heading, a
/// quote — and the line break inside a paragraph.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/editor/md_editing.dart';
import 'package:niman/src/editor/toolbar_item.dart';
import 'package:niman/src/markdown/surface_controller.dart';
import 'package:niman/src/ui/heading_level_sheet.dart';

/// The actions of the chapter on [surface], which may change while the
/// chapter does.
final class EpubEditActions {
  /// Actions on the surface [surface] gives; the editor takes the focus back
  /// through [refocus] once one is done.
  const new({
    required this.surface,
    required this.refocus,
    required this.context,
  });

  /// The editor's place in the tree, for the heading's picker.
  final BuildContext Function() context;

  /// The chapter being edited, or null between two chapters.
  final MarkdownSurfaceController? Function() surface;

  /// Gives the editor the keyboard back.
  final VoidCallback refocus;

  /// The formats the editor offers, in the order the toolbar shows them.
  static const List<ToolbarItem> formats = [
    ToolbarItem.bold,
    ToolbarItem.italic,
    ToolbarItem.heading,
    ToolbarItem.quote,
  ];

  /// What each format does; the heading's picker grows from the place it was
  /// pressed in ([headingAt]).
  Map<ToolbarItem, VoidCallback> get actions => {
    ToolbarItem.bold: () => _wrap('**'),
    ToolbarItem.italic: () => _wrap('*'),
    ToolbarItem.heading: () => unawaited(headingAt(null)),
    ToolbarItem.quote: () => _run(
      (text, selection) => toggleQuote(text: text, selection: selection),
    ),
  };

  void _wrap(String mark) => _run(
    (text, selection) => wrapSelection(
      text: text,
      selection: selection,
      left: mark,
      right: mark,
    ),
  );

  void _run(
    MarkdownEdit Function(String text, TextSelection selection) command,
  ) {
    surface()?.applyLineCommand(command);
    refocus();
  }

  /// Asks which heading, from [anchor] on a pointer's menu, and sets it.
  Future<void> headingAt(Rect? anchor) async {
    final level = await showHeadingLevelDialog(context(), anchor: anchor);
    if (level == null) return;
    _run(
      (text, selection) =>
          setHeading(text: text, selection: selection, level: level),
    );
  }

  /// A hard line break at the caret: the break stays inside the paragraph.
  void lineBreak() {
    surface()?.replaceSelection('\\\n');
    refocus();
  }

  /// A new paragraph at the caret.
  void newParagraph() {
    surface()?.replaceSelection('\n\n');
    refocus();
  }
}
