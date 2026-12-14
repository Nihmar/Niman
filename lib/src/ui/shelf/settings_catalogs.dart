import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/ui/folder_picker.dart';
import 'package:niman/src/ui/settings_area.dart';
import 'package:niman/src/ui/settings_keys.dart';
import 'package:niman/src/ui/settings_rows.dart';
import 'package:niman/src/ui/shelf/catalog_actions.dart';
import 'package:niman/src/ui/shelf/shelf_catalogs.dart';
import 'package:niman/src/ui/shelf/shelf_catalogs_body.dart';
import 'package:niman/src/ui/strings.dart';

/// Settings → Library → Catalogs (#1520): the library's OPDS catalogs, to
/// add, edit and remove. It is the way to the first catalog that does not
/// need the Shelf, which starts hidden and is offered once there is one.
final class SettingsCatalogsScreen extends StatefulWidget {
  /// The area for [controller]'s library; [highlight] is the row the
  /// settings search landed on.
  const new({required this.controller, this.highlight, super.key});

  /// The session holding the settings.
  final LibrarySession controller;

  /// The row to flash, or null.
  final Key? highlight;

  @override
  State<SettingsCatalogsScreen> createState() => _SettingsCatalogsScreenState();
}

final class _SettingsCatalogsScreenState extends State<SettingsCatalogsScreen> {
  late final ShelfCatalogs _catalogs = ShelfCatalogs(widget.controller);
  late final CatalogActions _actions = CatalogActions(
    session: widget.controller,
    catalogs: _catalogs,
  );

  /// The folder the books go in; empty until a download names it.
  String _folder = '';

  /// The library's folders, for the "to create" badge.
  Set<String> _folderPaths = const {};

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    final books = widget.controller.librarySettings.books;
    final folder = await books?.downloads.folder.current() ?? '';
    final folders = await widget.controller.tree.folders();
    if (!mounted) return;
    setState(() {
      _folder = folder;
      _folderPaths = {for (final f in folders) f.path};
    });
  }

  /// Picks where the downloaded books go, among the library's folders as the
  /// other folder settings do.
  Future<void> _pickFolder() async {
    final books = widget.controller.librarySettings.books;
    final ops = widget.controller.ops;
    if (books == null || ops == null) return;
    final folders = await widget.controller.tree.folders();
    if (!mounted) return;
    final picked = await showFolderPicker(
      context,
      title: AppStrings.catalogDownloadFolderTitle,
      folders: folders,
      ops: ops,
      current: _shownFolder,
    );
    if (picked == null) return;
    await books.downloads.folder.set(picked);
    widget.controller.notify();
    await _load();
  }

  /// What the row shows: the folder, or the name the first download will
  /// give it.
  String get _shownFolder =>
      _folder.isEmpty ? AppStrings.booksFolderDefault : _folder;

  @override
  void dispose() {
    _catalogs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SettingsAreaShell(
    title: AppStrings.shelfCatalogs,
    controller: widget.controller,
    library: true,
    highlight: widget.highlight,
    body: ListView(
      padding: const EdgeInsets.only(bottom: 16),
      children: [
        HighlightRow(
          key: SettingsKeys.booksFolder,
          child: SettingsValueRow(
            title: AppStrings.catalogDownloadFolderTitle,
            subtitle: AppStrings.catalogDownloadFolderHint,
            value: _shownFolder,
            badge: _folderPaths.contains(_shownFolder)
                ? null
                : AppStrings.settingsFolderToCreate,
            onTap: () => unawaited(_pickFolder()),
          ),
        ),
        HighlightRow(
          key: SettingsKeys.catalogs,
          child: ShelfCatalogsBody(
            catalogs: _catalogs,
            actions: _actions,
            // A catalog is browsed on the Shelf: here it is changed.
            onOpen: (catalog) => unawaited(_actions.edit(context, catalog)),
          ),
        ),
      ],
    ),
  );
}
