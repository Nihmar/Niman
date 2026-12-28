/// The marked rows renamed by rules, over the single row's own rename.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/core/settings/library_settings.dart' show LinkUpdate;
import 'package:niman/src/rename/rename_run.dart';
import 'package:niman/src/ui/rename/rename_screen.dart';
import 'package:niman/src/ui/shell_row_actions.dart';

/// Opens the rename of [paths] by rules. True once some have a new name, false
/// when it was turned back from or undone.
Future<bool> renameMarked(
  BuildContext context,
  ShellRowActions rows,
  List<String> paths,
) async {
  final session = rows.controller;
  final ops = session.ops;
  if (ops == null) return false;
  final settings = session.librarySettings;
  final files = await session.tree.toRename(paths);
  final recipes = await settings.renameRecipes;
  final mode = await settings.linkUpdate;
  if (files.files.isEmpty || !context.mounted) return false;
  // Whether the links follow, asked once for all the files and not at each.
  bool? follow;
  Future<bool> asked(int notes) async =>
      follow ??= await rows.confirmLinks?.call(notes) ?? false;

  Future<String> rename(String path, String name, {required bool asIs}) async {
    final row = await ops.rename(
      path,
      name,
      asIs: asIs,
      confirmLinks: asked,
      onLinksRewritten: rows.onLinksRewritten,
      flushOpen: rows.saveOpen,
      taskLinks: rows.taskLinks,
    );
    rows.onMoved(path, row.path);
    // The next file may be one whose links are being written: it is renamed
    // once they are.
    await ops.linkQuestion;
    return row.path;
  }

  Future<bool> work(
    Future<void> Function(RenameEntry rename) work, {
    required int linking,
  }) async {
    var ran = false;
    await rows.guard(() async {
      await rows.saveOpen();
      if (linking > 0 && mode == LinkUpdate.ask) {
        follow = null;
        await asked(linking);
      }
      ran = true;
      await work(rename);
    });
    return ran;
  }

  return await showRenameScreen(
    context,
    linksFollow: mode != LinkUpdate.never,
    files: files,
    work: work,
    recipes: recipes,
    editRecipes: (change) async {
      await settings.editRenameRecipes(change);
      return await settings.renameRecipes;
    },
  );
}
