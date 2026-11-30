import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:niman/src/editor/context_menu_items.dart';
import 'package:niman/src/markdown/render/source_view.dart';
import 'package:niman/src/markdown/surface_controller.dart';
import 'package:niman/src/spellcheck/editor_spell_check.dart';
import 'package:niman/src/ui/app_shortcuts.dart';
import 'package:niman/src/ui/dictionary_look_up_action.dart';
import 'package:niman/src/ui/dictionary_lookup_flow.dart';
import 'package:niman/src/ui/strings.dart';

/// Look up in the note's editor (#1385): the context menu's entry and the
/// key, over the selection or, with none, the word at the caret.
///
/// The word is the one the spelling's entries name, and the language the
/// library's first spelling language (`DictionarySurface.text`). The panel
/// hangs under the word on a desktop and is a sheet on a phone; a note has
/// no passage to annotate, so *Annotate with the definition* stays greyed.
///
/// The note view owns this and hands it the surface and the source pane,
/// each through a callback read when the menu opens or the key is pressed.
final class NoteLookUp {
  /// Look-up over the note [surface] holds, placed by [sourceView]'s layout.
  ///
  /// [context] and [mounted] are the note view's, for the panel.
  new({
    required this.surface,
    required this.sourceView,
    required this.context,
    required this.mounted,
  });

  /// The note on the editor surface, or null before one is open.
  final MarkdownSurfaceController? Function() surface;

  /// The source pane's state, when it is built.
  final MarkdownSourceViewState? Function() sourceView;

  /// The note view's context.
  final BuildContext Function() context;

  /// Whether the note view is still mounted.
  final bool Function() mounted;

  /// How much of a selection is looked up: a phrase has an entry of its
  /// own, a page does not, and the engine falls back to the first word.
  static const int _reach = 200;

  static final RegExp _letter = RegExp(r'\p{L}', unicode: true);

  /// The context menu's entry: greyed, with its reason, while there is no
  /// word to look up, so the menu and a phone's bar keep their shape.
  ContextMenuAction menuAction() {
    final target = _target();
    final keys = editorLookUpShortcut();
    return ContextMenuAction(
      id: 'menu-look-up',
      label: AppStrings.lookUpAction,
      icon: Icons.menu_book_outlined,
      word: true,
      shortcut: keys == null ? null : describeActivator(keys),
      onPressed: target == null ? null : () => unawaited(lookUp()),
      hint: target == null ? AppStrings.lookUpSelectWord : null,
    );
  }

  /// Handles [event] for the note's focus [node]: a `Focus.onKeyEvent`. The
  /// key is the editor's only while no command of the app or formatting
  /// action holds it ([editorLookUpShortcut]).
  KeyEventResult onKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    final keys = editorLookUpShortcut();
    if (keys == null || !keys.accepts(event, HardwareKeyboard.instance)) {
      return KeyEventResult.ignored;
    }
    if (_target() == null) return KeyEventResult.ignored;
    unawaited(lookUp());
    return KeyEventResult.handled;
  }

  /// Looks the selection, or the word at the caret, up; nothing when there
  /// is none.
  Future<void> lookUp() async {
    final target = _target();
    if (target == null || !mounted()) return;
    await showDictionaryLookup(
      context(),
      selection: target.text,
      surface: DictionarySurface.text,
      anchor: _anchorOf(target.start, target.end),
    );
  }

  /// What to look up and where it stands in the note, or null for neither
  /// a selection with a letter in it nor a word at the caret.
  ({String text, int start, int end})? _target() {
    final surface = this.surface();
    if (surface == null) return null;
    final buffer = surface.buffer;
    final selection = surface.selection.clampTo(buffer.length);
    if (!selection.isCollapsed) {
      final text = buffer.substring(
        selection.start,
        math.min(selection.end, selection.start + _reach),
      );
      if (!_letter.hasMatch(text)) return null;
      return (text: text, start: selection.start, end: selection.end);
    }
    final line = buffer.lineOf(selection.start);
    final lineStart = buffer.offsetOfLine(line);
    final text = buffer.lineAt(line);
    final span = spellWordSpanAt(text, selection.start - lineStart);
    if (span == null) return null;
    return (
      text: text.substring(span.start, span.end),
      start: lineStart + span.start,
      end: lineStart + span.end,
    );
  }

  /// The place `[start, end)` is drawn at, in the window's coordinates;
  /// null while its lines are not built.
  Rect? _anchorOf(int start, int end) {
    final view = sourceView();
    final first = view?.caretRectAt(start);
    final last = view?.caretRectAt(end);
    if (first == null || last == null) return first ?? last;
    return first.expandToInclude(last);
  }
}
