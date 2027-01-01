/// Deleting a task from the list: at once, with Undo in the notice (a task has
/// no trash to come back from).
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/todo/todo_controller.dart';
import 'package:niman/src/todo/todo_store.dart';
import 'package:niman/src/ui/strings.dart';

/// Takes [entry] out of its file, `done.txt` when [done], and offers it back
/// on [messenger]. A delete that failed says so on the controller, and there
/// is nothing to undo.
Future<void> deleteTodoTask(
  ScaffoldMessengerState messenger,
  TodoController controller,
  TodoEntry entry, {
  required bool done,
}) async {
  final gone = await (done
      ? controller.deleteDone(entry)
      : controller.deleteTodo(entry));
  if (!gone || !messenger.mounted) return;
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        // An action would keep it up until it is dismissed by hand.
        persist: false,
        content: Text(AppStrings.deletedMessage),
        action: SnackBarAction(
          label: AppStrings.actionUndo,
          onPressed: () => unawaited(controller.restore(entry, done: done)),
        ),
      ),
    );
}
