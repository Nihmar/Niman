/// The phone's More page: the places the bar does not hold, the library's
/// own rows — sync, another library, import and convert, trash — and
/// Settings at the foot. Kept mounted like the tabs, reached by the bar.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/ui/action_sheet.dart';
import 'package:niman/src/ui/more/more_host.dart';
import 'package:niman/src/ui/more/more_sync_row.dart';
import 'package:niman/src/ui/rail/library_menu.dart';
import 'package:niman/src/ui/shell_navigation.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:path/path.dart' as p;

/// The page.
final class MorePage extends StatelessWidget {
  /// The page over [host].
  const new({required this.host, super.key});

  /// The shell's side of the page.
  final MoreHost host;

  Future<void> _choose(BuildContext context, LibraryMenuPart part) async {
    final controller = host.controller;
    final menu = host.libraryMenu;
    final root = controller.root;
    // Read again as the sheet opens; it shows the list read last meanwhile.
    unawaited(menu.known.refresh(controller));
    final choice = await showActionSheet<LibraryMenuChoice>(
      context,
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final phone = host.phone;
    final root = host.controller.root;
    final sync = host.controller.sync;
    return Material(
      key: const Key('more-page'),
      child: Column(
        children: [
          Expanded(
            // Rebuilt as More is opened, so the decks' count is read afresh.
            child: ListenableBuilder(
              listenable: phone.more,
              builder: (context, _) => ListView(
                children: [
                  if (phone.plan.more.isNotEmpty) ...[
                    _Heading(AppStrings.morePlaces),
                    for (final place in phone.plan.more)
                      ListTile(
                        key: Key('more-place-${place.name}'),
                        leading: Icon(place.icon),
                        title: Text(place.label),
                        trailing: place.tab == ShellTab.study
                            ? _StudyDue(host: host)
                            : null,
                        onTap: () => phone.openFromMore(place.tab),
                      ),
                  ],
                  _Heading(
                    root == null ? AppStrings.appTitle : p.basename(root),
                  ),
                  if (sync != null) MoreSyncRow(host: host, sync: sync),
                  ListTile(
                    key: const Key('more-library'),
                    leading: const Icon(Icons.layers_outlined),
                    title: Text(AppStrings.switchLibraryTitle),
                    onTap: () =>
                        unawaited(_choose(context, LibraryMenuPart.libraries)),
                  ),
                  ListTile(
                    key: const Key('more-import'),
                    leading: const Icon(Icons.swap_vert),
                    title: Text(AppStrings.moreImportConvert),
                    onTap: () =>
                        unawaited(_choose(context, LibraryMenuPart.tools)),
                  ),
                  ListTile(
                    key: const Key('more-trash'),
                    leading: const Icon(Icons.delete_outline),
                    title: Text(AppStrings.trashTitle),
                    onTap: () => host.openTrash(context),
                  ),
                ],
              ),
            ),
          ),
          Divider(height: 1, color: theme.colorScheme.outlineVariant),
          ListTile(
            key: const Key('more-settings'),
            leading: const Icon(Icons.settings_outlined),
            title: Text(AppStrings.tabSettings),
            onTap: () => phone.openFromMore(ShellTab.settings),
          ),
        ],
      ),
    );
  }
}

/// A heading over a group of rows.
final class _Heading extends StatelessWidget {
  const new(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: theme.textTheme.labelMedium?.copyWith(
          color: theme.colorScheme.primary,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

/// How many cards are due, at Study's right: only once the decks have been
/// read, and without reading them.
final class _StudyDue extends StatelessWidget {
  const new({required this.host});

  final MoreHost host;

  @override
  Widget build(BuildContext context) {
    final catalog = host.decks();
    if (catalog == null) return const SizedBox.shrink();
    final theme = Theme.of(context);
    return ListenableBuilder(
      listenable: catalog,
      builder: (context, _) {
        final due = catalog.loaded
            ? catalog.summaries.fold(0, (sum, deck) => sum + deck.due)
            : 0;
        if (due == 0) return const SizedBox.shrink();
        return Text(
          AppStrings.flashcardsDueCount(due),
          key: const Key('more-study-due'),
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        );
      },
    );
  }
}
