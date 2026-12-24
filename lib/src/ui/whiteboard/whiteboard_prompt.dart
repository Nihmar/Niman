/// The one line a whiteboard asks for (#1610): the name of a group, the label
/// of an arrow, the address of a page, the name of a new note.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/ui/strings.dart';

/// Asks for [title], starting from [initial]: the text, or null when it is
/// given up. [name] tells the dialogs apart in their keys; [needed] keeps OK
/// off while nothing is written.
Future<String?> askWhiteboardLine(
  BuildContext context, {
  required String name,
  required String title,
  String initial = '',
  TextInputType? keyboardType,
  bool needed = false,
}) => showDialog<String>(
  context: context,
  builder: (context) => _LineDialog(
    name: name,
    title: title,
    initial: initial,
    keyboardType: keyboardType,
    needed: needed,
  ),
);

final class _LineDialog extends StatefulWidget {
  const new({
    required this.name,
    required this.title,
    required this.initial,
    required this.keyboardType,
    required this.needed,
  });

  final String name;
  final String title;
  final String initial;
  final TextInputType? keyboardType;
  final bool needed;

  @override
  State<_LineDialog> createState() => _LineDialogState();
}

final class _LineDialogState extends State<_LineDialog> {
  late final TextEditingController _text = TextEditingController.fromValue(
    TextEditingValue(
      text: widget.initial,
      selection: TextSelection(
        baseOffset: 0,
        extentOffset: widget.initial.length,
      ),
    ),
  );

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  bool get _ready => !widget.needed || _text.text.trim().isNotEmpty;

  void _done() {
    if (_ready) Navigator.pop(context, _text.text.trim());
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    key: Key('whiteboard-${widget.name}-dialog'),
    title: Text(widget.title),
    content: TextField(
      key: Key('whiteboard-${widget.name}-field'),
      controller: _text,
      autofocus: true,
      keyboardType: widget.keyboardType,
      onChanged: (_) => setState(() {}),
      onSubmitted: (_) => _done(),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text(AppStrings.actionCancel),
      ),
      TextButton(
        key: Key('whiteboard-${widget.name}-ok'),
        onPressed: _ready ? _done : null,
        child: Text(AppStrings.actionOk),
      ),
    ],
  );
}
