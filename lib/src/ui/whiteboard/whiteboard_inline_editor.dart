/// A text card edited in place on the whiteboard (#1610).
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:niman/src/ui/strings.dart';

/// The editor that takes the place of a text card while it is being written;
/// every change is handed to [onChanged] and [onDone] closes it.
final class WhiteboardInlineEditor extends StatefulWidget {
  /// The editor of [initialText], edited as [onChanged] says and closed by
  /// [onDone].
  const new({
    required this.nodeId,
    required this.initialText,
    required this.onChanged,
    required this.onDone,
    super.key,
  });

  /// The card being edited.
  final String nodeId;

  /// The card's text when editing started.
  final String initialText;

  /// Called with the whole text as it changes.
  final ValueChanged<String> onChanged;

  /// Called when editing ends (Escape, Blur or Done).
  final VoidCallback onDone;

  @override
  State<WhiteboardInlineEditor> createState() => _WhiteboardInlineEditorState();
}

final class _WhiteboardInlineEditorState extends State<WhiteboardInlineEditor> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initialText,
  );
  final FocusNode _focus = FocusNode();
  bool _hadFocus = false;

  @override
  void initState() {
    super.initState();
    _focus.addListener(_onFocus);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focus.requestFocus();
    });
  }

  @override
  void didUpdateWidget(WhiteboardInlineEditor old) {
    super.didUpdateWidget(old);
    if (old.nodeId != widget.nodeId) {
      _controller.text = widget.initialText;
      _hadFocus = false;
    } else if (widget.initialText != _controller.text) {
      _controller.value = TextEditingValue(
        text: widget.initialText,
        selection: TextSelection.collapsed(offset: widget.initialText.length),
      );
    }
  }

  @override
  void dispose() {
    _focus.removeListener(_onFocus);
    _focus.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _onFocus() {
    if (_focus.hasFocus) {
      _hadFocus = true;
    } else if (_hadFocus) {
      widget.onDone();
    }
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.escape) {
      widget.onDone();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Material(
      key: Key('whiteboard-inline-editor-${widget.nodeId}'),
      color: scheme.surfaceContainerHighest,
      elevation: 3,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: scheme.primary, width: 2),
      ),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Focus(
          onKeyEvent: _onKey,
          child: TextField(
            key: Key('whiteboard-inline-field-${widget.nodeId}'),
            controller: _controller,
            focusNode: _focus,
            maxLines: null,
            expands: true,
            autofocus: true,
            textAlignVertical: TextAlignVertical.top,
            style: theme.textTheme.bodyMedium?.copyWith(height: 1.3),
            decoration: InputDecoration.collapsed(
              hintText: AppStrings.whiteboardAddText,
            ),
            onChanged: widget.onChanged,
            onTapOutside: (_) => widget.onDone(),
          ),
        ),
      ),
    );
  }
}
