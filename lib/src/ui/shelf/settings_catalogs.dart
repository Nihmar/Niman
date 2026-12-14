import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/ui/settings_area.dart';
import 'package:niman/src/ui/settings_keys.dart';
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
