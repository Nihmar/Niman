/// What a row of the phone's More sheet chose, carried out once the sheet is
/// gone: as the New sheet answers and the flow runs after it.
library;

import 'package:niman/src/ui/rail/library_menu.dart';
import 'package:niman/src/ui/shell_navigation.dart';

/// One choice of the More sheet.
sealed class MoreChoice {
  const new();
}

/// A place, or a page, under More: [tab] to open.
final class MorePlaceChoice extends MoreChoice {
  /// Chose [tab].
  const new(this.tab);

  /// The destination to open.
  final ShellTab tab;
}

/// A part of the library's menu, opened as a sheet of its own.
final class MoreMenuChoice extends MoreChoice {
  /// Chose [part].
  const new(this.part);

  /// Which part of the menu to open.
  final LibraryMenuPart part;
}

/// Opens the sync panel.
final class MoreSyncChoice extends MoreChoice {
  /// Chose Sync.
  const new();
}

/// Opens the trash.
final class MoreTrashChoice extends MoreChoice {
  /// Chose Trash.
  const new();
}

/// The attachment manager (#1580).
final class MoreAttachmentsChoice extends MoreChoice {
  /// The attachment manager's row.
  const new();
}
