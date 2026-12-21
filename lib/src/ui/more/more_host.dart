/// What the More page asks of the shell: the ways into what it lists.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/flashcards/deck_catalog_controller.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/ui/phone/phone_navigation.dart';
import 'package:niman/src/ui/shell_library_menu.dart';

/// The shell's side of the More page.
final class MoreHost {
  /// The page's way into [controller]'s library: [phone] says what is under
  /// More and opens the places and pages, [libraryMenu] holds what it shares
  /// with the rail's menu, [openSyncPanel] and [openTrash] open the sync panel
  /// and the trash, and [decks] the decks as far as they have been read.
  const new({
    required this.controller,
    required this.phone,
    required this.libraryMenu,
    required this.openSyncPanel,
    required this.openTrash,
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

  /// The decks, or null while nothing has read them: asking never scans.
  final DeckCatalogController? Function() decks;

  /// The shell's context, which a row's flow runs on once a sheet is gone.
  final BuildContext Function() context;
}
