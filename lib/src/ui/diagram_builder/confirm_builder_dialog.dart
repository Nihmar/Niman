import 'package:flutter/material.dart';
import 'package:niman/src/ui/strings.dart';

/// Asks [title] and [body], answering whether [confirm] was chosen.
Future<bool> confirmBuilderDialog(
  BuildContext context, {
  required String title,
  required String body,
  required String confirm,
}) async {
  final answer = await showDialog<bool>(
    context: context,
    builder: (dialog) => AlertDialog(
      title: Text(title),
      content: Text(body),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialog, false),
          child: Text(AppStrings.actionCancel),
        ),
        TextButton(
          key: const Key('builder-confirm'),
          onPressed: () => Navigator.pop(dialog, true),
          child: Text(confirm),
        ),
      ],
    ),
  );
  return answer ?? false;
}
