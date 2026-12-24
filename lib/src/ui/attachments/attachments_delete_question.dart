import 'package:flutter/material.dart';
import 'package:niman/src/ui/attachments/attachment_words.dart';
import 'package:niman/src/ui/strings.dart';

/// Asks once, in a library with its trash off, whether [count] files taking
/// [bytes] are to be deleted for good (#1581, #1582).
Future<bool> askAttachmentsDeletion(
  BuildContext context, {
  required int count,
  required int bytes,
}) async {
  final sure = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(
        AppStrings.attachmentsDeleteTitle(count, attachmentSize(bytes)),
      ),
      content: Text(AppStrings.attachmentsDeleteBody),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(AppStrings.actionCancel),
        ),
        TextButton(
          key: const Key('attachments-delete-confirm'),
          style: TextButton.styleFrom(
            foregroundColor: Theme.of(context).colorScheme.error,
          ),
          onPressed: () => Navigator.pop(context, true),
          child: Text(AppStrings.actionDelete),
        ),
      ],
    ),
  );
  return sure ?? false;
}
