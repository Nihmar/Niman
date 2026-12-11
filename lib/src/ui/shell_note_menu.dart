/// The shell's [NoteMenuSource] (#1454): the note actions of a tab's menu and
/// a search hit's menu, the tree row's own, run through [ShellRowActions].
library;

import 'package:flutter/material.dart';
import 'package:niman/src/core/files.dart';
import 'package:niman/src/core/settings/features.dart';
import 'package:niman/src/ui/note_menu_source.dart';
import 'package:niman/src/ui/shell_row_actions.dart';
import 'package:niman/src/ui/shell_row_menu.dart';

/// The shared note actions, over the open library.
final class ShellNoteMenu implements NoteMenuSource {
  /// Entries read when a menu opens: [features] and [offersOcr] are the
  /// tree row's own; a choice runs through [rows].
  new({required this.rows, required this.features, required this.offersOcr});

  /// The actions on one row, which a choice is run through.
  final ShellRowActions rows;

  /// The library's features: a menu offers what is on.
  final Features Function() features;

  /// Whether the menu offers Recognize text (#594).
  final bool Function() offersOcr;

  @override
  Future<List<List<RowMenuEntry>>> groups(String path) async {
    final ops = rows.controller.ops;
    final note = await ops?.find(path);
    if (ops == null || note == null) return const [];
    return noteMenuGroups(
      note,
      isQuickNote: await ops.quickNotePath == path,
      offersRecognize: offersOcr(),
      features: features(),
    );
  }

  @override
  Future<void> run(
    BuildContext context,
    String path,
    String value,
    Rect anchor,
  ) async {
    final note = await rows.controller.ops?.find(path);
    if (note == null || !context.mounted) return;
    await rows.run(context, value, note, parentOf(path), anchor: anchor);
  }
}
