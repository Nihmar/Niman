/// The field a whiteboard's text card is written in (#1610), in its card and
/// in the List's dialog.
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/todo_link_suggestions.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_spelling.dart';

/// A plain field of Markdown whose keys are its own: undo, the arrows and
/// `Backspace` act on the text, never on the cards around it.
///
/// A `[[` link typed in it is completed by [links]; the list is drawn by the
/// owner, where it has the room. The owner hears every edit, a link picked
/// included, from the [controller].
final class WhiteboardTextField extends StatelessWidget {
  /// The field over [controller].
  const new({
    required this.controller,
    required this.links,
    this.focusNode,
    this.fieldKey,
    this.onEscape,
    this.expands = false,
    this.minLines,
    this.maxLines,
    this.decoration,
    super.key,
  });

  /// The text, and its spelling.
  final WhiteboardTextController controller;

  /// The notes offered while a `[[` link is typed.
  final TodoLinkSuggestions links;

  /// The field's focus.
  final FocusNode? focusNode;

  /// The key of the field itself.
  final Key? fieldKey;

  /// `Escape` with no list up; null leaves the key to what is around.
  final VoidCallback? onEscape;

  /// Whether it fills the box it is in.
  final bool expands;

  /// The least lines shown.
  final int? minLines;

  /// The most lines shown before it scrolls.
  final int? maxLines;

  /// Its decoration.
  final InputDecoration? decoration;

  static bool get _command =>
      HardwareKeyboard.instance.isControlPressed ||
      HardwareKeyboard.instance.isMetaPressed;

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    // The keys of a word being composed are the input method's.
    if (controller.value.composing.isValid) {
      return KeyEventResult.skipRemainingHandlers;
    }
    final listed = links.handleKey(event);
    if (listed == KeyEventResult.handled) return listed;
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.escape) {
      final end = onEscape;
      if (end == null) return KeyEventResult.ignored;
      if (event is KeyDownEvent) end();
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.tab && !_command) {
      if (event is! KeyUpEvent && !HardwareKeyboard.instance.isShiftPressed) {
        _insertTab();
      }
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  void _insertTab() {
    final value = controller.value;
    if (!value.selection.isValid) return;
    controller.value = value.replaced(value.selection, '\t');
  }

  /// What no shortcut of the field took: a letter goes to the platform, which
  /// writes it, and to nobody around the field, whose single keys are
  /// commands. One with `Ctrl` goes on, to the app.
  KeyEventResult _keep(FocusNode node, KeyEvent event) =>
      _command ? KeyEventResult.ignored : KeyEventResult.skipRemainingHandlers;

  /// The field's menu, after what the word under the caret could be.
  Widget _menu(BuildContext context, EditableTextState field) =>
      AdaptiveTextSelectionToolbar.buttonItems(
        anchors: field.contextMenuAnchors,
        buttonItems: [
          ...controller.menu(
            replace: (word, by) => field.userUpdateTextEditingValue(
              field.textEditingValue.replaced(word, by),
              SelectionChangedCause.toolbar,
            ),
            close: field.hideToolbar,
          ),
          ...field.contextMenuButtonItems,
        ],
      );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // The app has the same shortcuts around everything, further out than
    // whatever holds this field: from there they would come too late.
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onKeyEvent: _keep,
      child: DefaultTextEditingShortcuts(
        child: Shortcuts(
          shortcuts: const {
            SingleActivator(LogicalKeyboardKey.keyY, control: true):
                RedoTextIntent(SelectionChangedCause.keyboard),
          },
          child: Focus(
            canRequestFocus: false,
            skipTraversal: true,
            onKeyEvent: _onKey,
            child: TextField(
              key: fieldKey,
              controller: controller,
              focusNode: focusNode,
              autofocus: true,
              expands: expands,
              minLines: minLines,
              maxLines: maxLines,
              keyboardType: TextInputType.multiline,
              textAlignVertical: TextAlignVertical.top,
              textCapitalization: TextCapitalization.sentences,
              style: theme.textTheme.bodyMedium?.copyWith(height: 1.3),
              decoration:
                  decoration ??
                  InputDecoration.collapsed(
                    hintText: AppStrings.whiteboardAddText,
                  ),
              onChanged: (_) => links.edited(),
              contextMenuBuilder: _menu,
            ),
          ),
        ),
      ),
    );
  }
}
