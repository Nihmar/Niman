/// What a pane with no note on screen offers (#1134): the ways in — a new
/// note, a note from a template, today's journal entry, the note picker —
/// and the notes shown last, where a session starts. A new tab shows it, and
/// so does a pane with nothing open.
///
/// A thumb gets tall buttons; a pointer a compact list, each row naming its
/// keys, with the command palette in it.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/ui/app_shortcuts.dart';
import 'package:niman/src/ui/holidays/holiday_scene.dart';
import 'package:niman/src/ui/key_map.dart';
import 'package:niman/src/ui/menu_row.dart';
import 'package:niman/src/ui/note_tab_bar.dart';
import 'package:niman/src/ui/pointer_density.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:path/path.dart' as p;

/// The launcher, centred in the pane.
final class PaneLauncher extends StatelessWidget {
  /// The launcher's actions, and the [recent] notes to offer.
  const new({
    required this.onNewNote,
    required this.onNewFromTemplate,
    required this.onTodayEntry,
    required this.onGoToNote,
    required this.onCommands,
    required this.recent,
    required this.onOpen,
    super.key,
  });

  /// Makes a new note, in this pane.
  final VoidCallback onNewNote;

  /// Makes a note from a template, in this pane.
  final VoidCallback onNewFromTemplate;

  /// Opens today's journal entry, in this pane; null, and no button, while
  /// the library keeps no journal.
  final VoidCallback? onTodayEntry;

  /// Opens the note picker.
  final VoidCallback onGoToNote;

  /// Opens the command palette: a row of the pointer's list alone.
  final VoidCallback onCommands;

  /// The notes shown last, library-relative, the latest first.
  final List<String> recent;

  /// Opens a note of [recent].
  final ValueChanged<String> onOpen;

  /// The width of the action column.
  static const double _width = 300;

  /// The width of the pointer's list, its keys at the end.
  static const double _pointerWidth = 360;

  Widget _pointerList(ThemeData theme) {
    final quiet = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    Widget row(
      String key,
      IconData icon,
      String label,
      VoidCallback onTap, {
      String? end,
    }) => InkWell(
      key: Key(key),
      onTap: onTap,
      borderRadius: BorderRadius.circular(4),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Row(
          spacing: 12,
          children: [
            Expanded(
              child: MenuRow(icon: icon, label: label),
            ),
            if (end != null)
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: _pointerWidth / 2),
                child: Text(
                  end,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: quiet,
                ),
              ),
          ],
        ),
      ),
    );
    String? keys(AppCommand command) =>
        switch (AppKeyMap.current.value.bindingOf(command)) {
          final SingleActivator binding => describeActivator(binding),
          _ => null,
        };
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        row(
          'launcher-new-note',
          Icons.edit_note,
          AppStrings.newNoteTitle,
          onNewNote,
          end: keys(AppCommand.newNote),
        ),
        row(
          'launcher-template',
          Icons.dashboard_customize_outlined,
          AppStrings.newFromTemplateTitle,
          onNewFromTemplate,
        ),
        if (onTodayEntry case final onToday?)
          row(
            'launcher-today',
            Icons.today_outlined,
            AppStrings.homeTileJournalToday,
            onToday,
            end: keys(AppCommand.journalToday),
          ),
        row(
          'launcher-go-to-note',
          Icons.search,
          AppStrings.goToNoteTitle,
          onGoToNote,
          end: keys(AppCommand.goToNote),
        ),
        row(
          'launcher-commands',
          Icons.bolt_outlined,
          AppStrings.commandPaletteTitle,
          onCommands,
          end: keys(AppCommand.openPalette),
        ),
        if (recent.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 20, 10, 4),
            child: Text(
              AppStrings.launcherRecent,
              style: quiet?.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
          for (final (i, path) in recent.indexed)
            row(
              'launcher-recent-$i',
              Icons.description_outlined,
              noteTabLabel(path),
              () => onOpen(path),
              end: switch (p.posix.dirname(path)) {
                '.' => null,
                final folder => folder.replaceAll('/', ' / '),
              },
            ),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (pointerDense(theme)) {
      return HolidayPane(
        key: const ValueKey('detail-empty'),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: SizedBox(width: _pointerWidth, child: _pointerList(theme)),
        ),
      );
    }
    final muted = theme.colorScheme.onSurfaceVariant;
    Widget action(String key, IconData icon, String label, VoidCallback on) =>
        OutlinedButton.icon(
          key: Key(key),
          onPressed: on,
          icon: Icon(icon),
          label: Text(label),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(56),
            alignment: AlignmentDirectional.centerStart,
            padding: const EdgeInsetsDirectional.symmetric(horizontal: 24),
            shape: const StadiumBorder(),
            foregroundColor: theme.colorScheme.onSurface,
            textStyle: theme.textTheme.bodyLarge,
          ),
        );
    return HolidayPane(
      key: const ValueKey('detail-empty'),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: SizedBox(
          width: _width,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              action(
                'launcher-new-note',
                Icons.edit_note,
                AppStrings.newNoteTitle,
                onNewNote,
              ),
              action(
                'launcher-template',
                Icons.dashboard_customize_outlined,
                AppStrings.newFromTemplateTitle,
                onNewFromTemplate,
              ),
              if (onTodayEntry case final onToday?)
                action(
                  'launcher-today',
                  Icons.today_outlined,
                  AppStrings.homeTileJournalToday,
                  onToday,
                ),
              action(
                'launcher-go-to-note',
                Icons.search,
                AppStrings.goToNoteTitle,
                onGoToNote,
              ),
              if (recent.isNotEmpty) ...[
                const SizedBox(height: 20),
                Padding(
                  padding: const EdgeInsetsDirectional.only(start: 16),
                  child: Text(
                    AppStrings.launcherRecent,
                    style: theme.textTheme.labelMedium?.copyWith(color: muted),
                  ),
                ),
                for (final (i, path) in recent.indexed)
                  TextButton(
                    key: Key('launcher-recent-$i'),
                    onPressed: () => onOpen(path),
                    style: TextButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                      alignment: AlignmentDirectional.centerStart,
                      foregroundColor: theme.colorScheme.onSurface,
                    ),
                    child: Row(
                      spacing: 14,
                      children: [
                        Icon(Icons.history, size: 18, color: muted),
                        Expanded(
                          child: Text(
                            noteTabLabel(path),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (p.posix.dirname(path) case final folder
                            when folder != '.')
                          Flexible(
                            child: Text(
                              folder,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: muted,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
