/// What the chapter editor asks when it is left with changes that are not in
/// the book (#1535): keep them as the draft, discard them, or go on.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/ui/strings.dart';

/// The way out the writer chose.
enum EpubEditLeave {
  /// Throw the changes away.
  discard,

  /// Leave, and keep the changes as the draft.
  keep,

  /// Stay in the editor.
  stay,
}

/// Asks which way out. A dismissed question — Esc, a tap beside it — is
/// [EpubEditLeave.stay]: nothing is thrown away unless the writer says so.
Future<EpubEditLeave> askEpubEditLeave(BuildContext context) async {
  final choice = await showDialog<EpubEditLeave>(
    context: context,
    builder: (context) => AlertDialog(
      key: const Key('epub-edit-leave'),
      title: Text(AppStrings.epubEditLeaveTitle),
      content: Text(AppStrings.epubEditLeaveBody),
      actions: [
        TextButton(
          key: const Key('epub-edit-leave-discard'),
          onPressed: () => Navigator.of(context).pop(EpubEditLeave.discard),
          child: Text(AppStrings.epubEditDiscard),
        ),
        TextButton(
          key: const Key('epub-edit-leave-stay'),
          onPressed: () => Navigator.of(context).pop(EpubEditLeave.stay),
          child: Text(AppStrings.epubEditContinue),
        ),
        FilledButton(
          key: const Key('epub-edit-leave-keep'),
          onPressed: () => Navigator.of(context).pop(EpubEditLeave.keep),
          child: Text(AppStrings.epubEditLeaveKeep),
        ),
      ],
    ),
  );
  return choice ?? EpubEditLeave.stay;
}
