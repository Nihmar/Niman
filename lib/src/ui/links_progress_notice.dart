import 'package:flutter/material.dart';
import 'package:niman/src/library/note_relocation.dart' show linkRewriteBatch;
import 'package:niman/src/ui/strings.dart';

/// Says how far the rewrite of the links to a note that moved has come
/// (#1041), in one snack bar that is replaced as it goes and leaves when it
/// is done: a rewrite of a thousand notes runs after the move has returned,
/// and would otherwise be unseen. A rewrite of a few notes is over before
/// it would be read, and says nothing.
void showLinksProgress(BuildContext context, int done, int total) {
  if (total <= linkRewriteBatch) return;
  final messenger = ScaffoldMessenger.of(context)..clearSnackBars();
  if (done >= total) return;
  messenger.showSnackBar(
    SnackBar(
      content: Text(AppStrings.linksUpdating(done, total)),
      duration: const Duration(seconds: 30),
    ),
  );
}
