/// The dialog that edits a whiteboard text card's Markdown from the List
/// (#1609).
library;

import 'package:flutter/material.dart';
import 'package:niman/src/links/suggester.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/todo_link_options.dart';
import 'package:niman/src/ui/todo_link_suggestions.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_text_field.dart';

/// Edits a text card's Markdown in a dialog, which closes with the text.
final class WhiteboardTextCardDialog extends StatefulWidget {
  /// The dialog editing [text].
  const new({required this.text, this.suggester, super.key});

  /// The card's text when it opens.
  final String text;

  /// The library the notes of a `[[` link come from; null offers none.
  final WikilinkSuggester? suggester;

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
  late final TodoLinkSuggestions _links = TodoLinkSuggestions(
    _controller,
    () => widget.suggester,
  );

  @override
  void dispose() {
    _links.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    key: const Key('whiteboard-text-dialog'),
    scrollable: true,
    title: Text(AppStrings.whiteboardEditText),
    content: SizedBox(
      width: 420,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          WhiteboardTextField(
            fieldKey: const Key('whiteboard-text-field'),
            controller: _controller,
            links: _links,
            minLines: 4,
            maxLines: 10,
            decoration: InputDecoration(hintText: AppStrings.whiteboardAddText),
          ),
          TodoLinkOptions(suggestions: _links),
        ],
      ),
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
