/// The library item's menu on the wide shell's rail: what opens it,
/// what its rows do, and the rail's other items' actions — **New** and the
/// trash — which the shell hands over with it.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/ui/action_sheet.dart';
import 'package:niman/src/ui/app_shortcuts.dart';
import 'package:niman/src/ui/new_shell_items.dart';
import 'package:niman/src/ui/rail/known_libraries_cache.dart';
import 'package:niman/src/ui/rail/library_menu.dart';
import 'package:niman/src/ui/rail/rail_actions.dart';
import 'package:niman/src/ui/shell_navigation.dart';
import 'package:niman/src/ui/shell_sync_actions.dart';
import 'package:niman/src/ui/shell_windows.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/unsaved_notes.dart';
import 'package:path/path.dart' as p;

/// Opens the library's menu and carries out its rows.
final class ShellLibraryMenu {
  /// The menu of [controller]'s library.
  new({
    required this.controller,
    required this.unsaved,
    required this.windows,
    required this.syncActions,
    required this.commands,
    required this.importFolder,
    required this.newItem,
    required this.openTrash,
    required this.placeMenu,
    required this.context,
    required this.mounted,
  });

  /// The open library.
  final LibrarySession controller;

  /// The open notes, saved before the library is left (#351).
  final UnsavedTracker unsaved;

  /// The library window, behind **Switch library**.
  final ShellWindows windows;

  /// The sync's panel and run.
  final ShellSyncActions syncActions;

  /// The commands that can run here and now: the conversions are among them
  /// when the library offers them.
  final Map<AppCommand, VoidCallback> Function() commands;

  /// Picks a folder from outside and imports it.
  final Future<void> Function(BuildContext context) importFolder;

  /// Runs a create action of **New**.
  final void Function(BuildContext context, NewShellItem item) newItem;

  /// Opens the trash.
  final void Function(LibrarySession controller) openTrash;

  /// The shell's context, which a row's flow runs on once the menu is gone.
  final BuildContext Function() context;

  /// Whether the shell is still up.
  final bool Function() mounted;

  /// The known libraries, at hand when the menu opens.
  final KnownLibrariesCache known = KnownLibrariesCache();

  /// Opens the menu of a place from its rail item.
  final void Function(BuildContext item, ShellTab tab) placeMenu;

  /// What the rail's items do. Built once, when the shell first draws the
  /// rail, which is also when the list of libraries is first read: the menu
  /// then opens with it already there.
  late final RailActions railActions = _actions();

  RailActions _actions() {
    unawaited(known.refresh(controller));
    return RailActions(
      newItems: (context) => newShellItemEntries(
        context,
        controller.librarySettings.features.value,
      ),
      onNewItem: (item) => newItem(context(), item),
      onOpenTrash: () => openTrash(controller),
      onLibraryMenu: (item) => unawaited(open(item)),
      onPlaceMenu: placeMenu,
    );
  }

  /// The import and the conversions the library offers, in the order the
  /// rows have them: the rail's menu and the phone's More sheet both show them.
  List<LibraryMenuAction> offered(Map<AppCommand, VoidCallback> available) => [
    LibraryMenuAction.importFolder,
    for (final (command, action) in _converts)
      if (available.containsKey(command)) action,
  ];

  /// The conversions the menu offers, in the order the rows have them.
  static const List<(AppCommand, LibraryMenuAction)> _converts = [
    (AppCommand.convertEpub, LibraryMenuAction.convertBook),
    (AppCommand.convertHtml, LibraryMenuAction.convertPage),
    (AppCommand.exportLibrary, LibraryMenuAction.convertLibrary),
  ];

  /// Opens the menu from [item], the library item's context, and runs the
  /// row chosen.
  Future<void> open(BuildContext item) async {
    // Read again while it opens; what is on screen is the list read last.
    unawaited(known.refresh(controller));
    final available = commands();
    final anchor = railPopoverAnchor(item);
    final root = controller.root;
    final choice = await showActionSheet<LibraryMenuChoice>(
      item,
      anchor: anchor,
      menuMaxWidth: 340,
      anchored: true,
      items: (_) => [
        LibraryMenuBody(
          name: root == null ? AppStrings.appTitle : p.basename(root),
          root: root,
          sync: controller.sync,
          known: known,
          offered: offered(available),
        ),
      ],
    );
    if (choice == null || !mounted()) return;
    await _run(choice, available, anchor);
  }

  /// Carries out a row chosen from a part of the menu drawn elsewhere: the
  /// phone's More sheet.
  Future<void> run(LibraryMenuChoice choice) => _run(choice, commands(), null);

  Future<void> _run(
    LibraryMenuChoice choice,
    Map<AppCommand, VoidCallback> available,
    Rect? anchor,
  ) async {
    final context = this.context();
    switch (choice.action) {
      case LibraryMenuAction.syncNow:
        await syncActions.run(context, controller);
      case LibraryMenuAction.syncDetails:
        await syncActions.openPanel(context, controller, anchor: anchor);
      case LibraryMenuAction.attachments:
        available[AppCommand.manageAttachments]?.call();
      case LibraryMenuAction.importFolder:
        await importFolder(context);
      case LibraryMenuAction.convertBook:
        available[AppCommand.convertEpub]?.call();
      case LibraryMenuAction.convertPage:
        available[AppCommand.convertHtml]?.call();
      case LibraryMenuAction.convertLibrary:
        available[AppCommand.exportLibrary]?.call();
      case LibraryMenuAction.switchTo:
        if (choice.path case final path? when path != controller.root) {
          await _leave((session) => session.switchTo(path));
        }
      case LibraryMenuAction.openOrCreate:
        windows.switchLibrary(context);
      case LibraryMenuAction.closeLibrary:
        await _leave((session) => session.close());
    }
  }

  /// Saves the open notes, then runs [leave], as the library window does: a
  /// note that will not save keeps the library open and says why.
  Future<void> _leave(Future<void> Function(LibrarySession) leave) async {
    final failed = await saveBeforeLeaving(unsaved);
    if (!mounted()) return;
    if (failed != null) {
      ScaffoldMessenger.of(context())
          .showSnackBar(SnackBar(content: Text('$failed')));
      return;
    }
    await leave(controller);
  }
}
