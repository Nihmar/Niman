/// The note actions a tab's menu and a search hit's menu share with the tree
/// row's (#1454): the entries, and what choosing one does.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/ui/shell_row_menu.dart';

/// Where a menu about a note gets the actions on it: the one list the tree
/// row, the tab and the search hit all read ([noteMenuGroups]).
abstract interface class NoteMenuSource {
  /// The entries for the note at library-relative [path], in groups; none
  /// when it is not in the library.
  Future<List<List<RowMenuEntry>>> groups(String path);

  /// Runs the entry [value] on the note at [path], a pointer's menu growing
  /// from [anchor].
  Future<void> run(
    BuildContext context,
    String path,
    String value,
    Rect anchor,
  );
}
