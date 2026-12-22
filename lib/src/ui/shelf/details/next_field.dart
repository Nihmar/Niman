import 'package:flutter/widgets.dart';

/// Moves the focus from the field that has it to the next field of its form,
/// past the buttons between them: a phone's keyboard, whose *next* asks for
/// it, would close on one. After the last it lets the focus go.
void focusNextField(BuildContext context) {
  final now = FocusManager.instance.primaryFocus;
  final fields = [
    for (final node in FocusScope.of(context).traversalDescendants)
      if (node.context?.findAncestorWidgetOfExactType<EditableText>() != null)
        node,
  ];
  final at = now == null ? -1 : fields.indexOf(now);
  if (at >= 0 && at + 1 < fields.length) {
    fields[at + 1].requestFocus();
  } else {
    now?.unfocus();
  }
}
