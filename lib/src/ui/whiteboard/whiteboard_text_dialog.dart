/// The sheet that edits a whiteboard text card's Markdown (#1609).
library;

import 'package:flutter/material.dart';
import 'package:niman/src/ui/strings.dart';

/// Edits a text card's Markdown in a dialog.
final class WhiteboardTextCardDialog extends StatefulWidget {
  /// The dialog editing [text].
  const new({required this.text, super.key});

  /// The card's text when it opens.
  final String text;

  @override
  State<WhiteboardTextCardDialog> createState() =>
      WhiteboardTextCardDialogState();
}

/// The open dialog's state.
final class WhiteboardTextCardDialogState
    extends State<WhiteboardTextCardDialog> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.text,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    key: const Key('whiteboard-text-dialog'),
    title: Text(AppStrings.todoEditAction),
    content: TextField(
      key: const Key('whiteboard-text-field'),
      controller: _controller,
      maxLines: 6,
      minLines: 3,
      autofocus: true,
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text(AppStrings.actionCancel),
      ),
      TextButton(
        key: const Key('whiteboard-text-save'),
        onPressed: () => Navigator.pop(context, _controller.text),
        child: Text(AppStrings.actionSave),
      ),
    ],
  );
}
