/// The phone's More sheet: what Settings → Navigation has under More, in its
/// order, as the New sheet's tiles, then the library's own rows — sync, another
/// library, import and convert, trash — as its smaller rows. One tap on the
/// bar's More and one on a choice.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/ui/more/more_choice.dart';
import 'package:niman/src/ui/more/more_host.dart';
import 'package:niman/src/ui/more/more_sync_row.dart';
import 'package:niman/src/ui/rail/library_menu.dart';
import 'package:niman/src/ui/sheet_row.dart';
import 'package:niman/src/ui/sheet_tile.dart';
import 'package:niman/src/ui/shell_navigation.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:path/path.dart' as p;

/// The sheet's content; it scrolls where the screen is short.
final class MoreSheet extends StatelessWidget {
  /// The sheet over [host].
  const new({required this.host, super.key});

  /// The shell's side of the sheet.
  final MoreHost host;

  static const double _gap = 8;

  void _choose(BuildContext context, MoreChoice choice) =>
      Navigator.pop<MoreChoice>(context, choice);

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: host.controller.librarySettings.features,
      builder: (context, _) => _build(context),
    );
  }

  Widget _build(BuildContext context) {
    final theme = Theme.of(context);
    final phone = host.phone;
    final root = host.controller.root;
    final sync = host.controller.sync;
    final places = phone.plan.more;
    final glyph = theme.colorScheme.onSurfaceVariant;
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        key: const Key('more-sheet-scroll'),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: Column(
            key: const Key('more-sheet'),
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  AppStrings.tabMore,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              LayoutBuilder(
                builder: (context, box) {
                  final width = (box.maxWidth - 2 * _gap) / 3;
                  return Wrap(
                    spacing: _gap,
                    runSpacing: _gap,
                    children: [
                      for (final place in places)
                        SizedBox(
                          width: width,
                          child: SheetTile(
                            actionKey: Key(
                              place.tab == ShellTab.settings
                                  ? 'more-settings'
                                  : 'more-place-${place.name}',
                            ),
                            icon: place.icon,
                            label: place.label,
                            subtitle: place.tab == ShellTab.study
                                ? _StudyDue(host: host)
                                : null,
                            onTap: () =>
                                _choose(context, MorePlaceChoice(place.tab)),
                          ),
                        ),
                    ],
                  );
                },
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(0, 12, 0, 4),
                child: Text(
                  root == null ? AppStrings.appTitle : p.basename(root),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (sync != null)
                MoreSyncRow(
                  sync: sync,
                  onTap: () => _choose(context, const MoreSyncChoice()),
                ),
              LayoutBuilder(
                builder: (context, box) => Wrap(
                  children: [
                    SizedBox(
                      width: box.maxWidth / 2,
                      child: SheetRow(
                        actionKey: const Key('more-library'),
                        leading: Icon(
                          Icons.layers_outlined,
                          size: 20,
                          color: glyph,
                        ),
                        label: AppStrings.switchLibraryTitle,
                        onTap: () => _choose(
                          context,
                          const MoreMenuChoice(LibraryMenuPart.libraries),
                        ),
                      ),
                    ),
                    SizedBox(
                      width: box.maxWidth / 2,
                      child: SheetRow(
                        actionKey: const Key('more-import'),
                        leading: Icon(Icons.swap_vert, size: 20, color: glyph),
                        label: AppStrings.moreImportConvert,
                        onTap: () => _choose(
                          context,
                          const MoreMenuChoice(LibraryMenuPart.tools),
                        ),
                      ),
                    ),
                    SizedBox(
                      width: box.maxWidth / 2,
                      child: SheetRow(
                        actionKey: const Key('more-attachments'),
                        leading: Icon(
                          Icons.attach_file_outlined,
                          size: 20,
                          color: glyph,
                        ),
                        label: AppStrings.attachmentsTitle,
                        onTap: () =>
                            _choose(context, const MoreAttachmentsChoice()),
                      ),
                    ),
                    SizedBox(
                      width: box.maxWidth / 2,
                      child: SheetRow(
                        actionKey: const Key('more-trash'),
                        leading: Icon(
                          Icons.delete_outline,
                          size: 20,
                          color: glyph,
                        ),
                        label: AppStrings.trashTitle,
                        onTap: () => _choose(context, const MoreTrashChoice()),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// How many cards are due, under Study: only once the decks have been read,
/// and without reading them.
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
        return Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Text(
            AppStrings.flashcardsDueCount(due),
            key: const Key('more-study-due'),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        );
      },
    );
  }
}
