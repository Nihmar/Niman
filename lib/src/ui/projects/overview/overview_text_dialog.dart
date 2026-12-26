import 'package:flutter/material.dart';
import 'package:niman/src/ui/strings.dart';

/// Asks for the text of a panel, in Markdown, starting from [text]; null when
/// it is given up.
Future<String?> showOverviewText(BuildContext context, {String text = ''}) =>
    showDialog<String>(
      context: context,
      builder: (context) => _TextDialog(text: text),
    );

final class _TextDialog extends StatefulWidget {
  const new({required this.text});

  final String text;

  @override
  State<_TextDialog> createState() => _TextDialogState();
}

final class _TextDialogState extends State<_TextDialog> {
  late final TextEditingController _text = TextEditingController(
    text: widget.text,
  );

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(AppStrings.whiteboardKindText),
    content: SizedBox(
      width: 480,
      child: TextField(
        key: const Key('panel-text'),
        controller: _text,
        autofocus: true,
        minLines: 5,
        maxLines: 14,
        decoration: const InputDecoration(border: OutlineInputBorder()),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text(AppStrings.actionCancel),
      ),
      FilledButton(
        key: const Key('panel-text-save'),
        onPressed: () => Navigator.pop(context, _text.text),
        child: Text(AppStrings.actionSave),
      ),
    ],
  );
}
