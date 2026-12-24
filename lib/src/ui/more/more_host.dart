/// What the More sheet asks of the shell: the ways into what it lists, and
/// the sheets its library rows open once More is gone.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/flashcards/deck_catalog_controller.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/ui/action_sheet.dart';
import 'package:niman/src/ui/phone/phone_navigation.dart';
import 'package:niman/src/ui/rail/library_menu.dart';
import 'package:niman/src/ui/shell_library_menu.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:path/path.dart' as p;

/// The shell's side of the More sheet.
final class MoreHost {
  /// The sheet's way into [controller]'s library: [phone] says what is under
  /// More and opens the places and pages, [libraryMenu] holds what it shares
  /// with the rail's menu, [openSyncPanel] and [openTrash] open the sync panel
  /// and the trash, and [decks] the decks as far as they have been read.
  const new({
    required this.controller,
    required this.phone,
    required this.libraryMenu,
    required this.openSyncPanel,
    required this.openTrash,
    required this.openAttachments,
    required this.decks,
    required this.context,
  });

  /// The open library.
  final LibrarySession controller;

  /// The bar, More and the pages.
  final PhoneNavigation phone;

  /// The library's menu on the rail: its rows, its handlers, the libraries it
  /// knows.
  final ShellLibraryMenu libraryMenu;

  /// Opens the sync panel.
  final void Function(BuildContext context) openSyncPanel;

  /// Opens the trash.
  final void Function(BuildContext context) openTrash;

  /// Opens the attachment manager (#1580).
  final VoidCallback openAttachments;

  /// The decks, or null while nothing has read them: asking never scans.
  final DeckCatalogController? Function() decks;

  /// The shell's context, which a row's flow runs on once a sheet is gone.
  final BuildContext Function() context;

  /// Opens [part] of the library's menu — Switch library or Import and
  /// convert — as a sheet of its own, over the shell once More is gone, and
  /// runs what it chose.
  Future<void> openMenuPart(LibraryMenuPart part) async {
    final shell = context();
    if (!shell.mounted) return;
    final menu = libraryMenu;
    final root = controller.root;
    // Read again as the sheet opens; it shows the list read last meanwhile.
    unawaited(menu.known.refresh(controller));
    final choice = await showActionSheet<LibraryMenuChoice>(
      shell,
      sheetKey: Key('more-${part.name}-sheet'),
      items: (_) => [
        LibraryMenuBody(
          name: root == null ? AppStrings.appTitle : p.basename(root),
          root: root,
          sync: controller.sync,
          known: menu.known,
          offered: menu.offered(menu.commands()),
          part: part,
        ),
      ],
    );
    if (choice != null) await menu.run(choice);
  }
}
