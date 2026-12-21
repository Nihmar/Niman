/// What a library with no note and no folder shows where its notes would be:
/// what the folder holds, and the three ways to fill it.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/library/indexing_status.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/ui/strings.dart';

/// Whether the notes' tree, read last, had no row at all.
///
/// The tree says it where it reads its rows: nothing is asked of the disk or
/// of the index for it. It is false until the tree has read something.
final class LibraryEmptiness extends ValueNotifier<bool> {
  /// A library not yet known to be empty.
  new() : super(false);
}

/// [invitation] where the library is empty and settled, [otherwise] where it
/// is not or may still be being read.
///
/// The index is settled once no pass is reading the notes: an empty tree
/// before that is the library not yet read, not a library with nothing in it.
final class EmptyLibraryGate extends StatelessWidget {
  /// The gate over [emptiness], for [controller]'s library.
  const new({
    required this.emptiness,
    required this.controller,
    required this.invitation,
    required this.otherwise,
    super.key,
  });

  /// What the tree last read.
  final LibraryEmptiness emptiness;

  /// The library, whose index says when it is settled.
  final LibrarySession controller;

  /// What an empty library shows.
  final Widget Function() invitation;

  /// What anything else shows.
  final Widget otherwise;

  /// Whether the library's index is not being read.
  static bool settled(LibrarySession controller) =>
      controller.indexProgress == null && !IndexingStatus.contentOwed.value;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<bool>(
    valueListenable: emptiness,
    builder: (context, empty, _) => !empty
        ? otherwise
        : StreamBuilder<int>(
            stream: controller.events,
            builder: (context, _) =>
                settled(controller) ? invitation() : otherwise,
          ),
  );
}

/// The invitation: a title, a line, and three large buttons — the first
/// filled, the others tonal.
final class EmptyLibraryInvitation extends StatelessWidget {
  /// The invitation whose buttons run [onWrite], [onImportFolder] and
  /// [onImportNotion].
  const new({
    required this.onWrite,
    required this.onImportFolder,
    required this.onImportNotion,
    super.key,
  });

  /// Writes the first note.
  final VoidCallback onWrite;

  /// Imports a folder, an Obsidian vault too.
  final VoidCallback onImportFolder;

  /// Imports a Notion export.
  final VoidCallback onImportNotion;

  /// The widest the column of buttons is.
  static const double _width = 400;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: constraints.hasBoundedHeight ? constraints.maxHeight : 0,
          ),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: _width),
                child: Column(
                  key: const Key('empty-library'),
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 12,
                  children: [
                    Text(
                      AppStrings.emptyLibraryTitle,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      AppStrings.emptyLibraryBody,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 4),
                    _button(
                      theme,
                      key: 'empty-library-write',
                      icon: Icons.edit_note,
                      title: AppStrings.emptyLibraryWrite,
                      hint: AppStrings.emptyLibraryWriteHint,
                      onPressed: onWrite,
                      filled: true,
                    ),
                    _button(
                      theme,
                      key: 'empty-library-import-folder',
                      icon: Icons.folder_open_outlined,
                      title: AppStrings.importFolderSettingsTitle,
                      hint: AppStrings.emptyLibraryImportFolderHint,
                      onPressed: onImportFolder,
                    ),
                    _button(
                      theme,
                      key: 'empty-library-import-notion',
                      icon: Icons.import_export,
                      title: AppStrings.emptyLibraryImportNotion,
                      hint: AppStrings.emptyLibraryImportNotionHint,
                      onPressed: onImportNotion,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _button(
    ThemeData theme, {
    required String key,
    required IconData icon,
    required String title,
    required String hint,
    required VoidCallback onPressed,
    bool filled = false,
  }) {
    final scheme = theme.colorScheme;
    final ink = filled ? scheme.onPrimary : scheme.onSurface;
    final style = FilledButton.styleFrom(
      minimumSize: const Size.fromHeight(64),
      alignment: AlignmentDirectional.centerStart,
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: 16,
        vertical: 10,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    );
    final label = Row(
      children: [
        Icon(icon, color: filled ? ink : scheme.primary),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: ink,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                hint,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: filled
                      ? ink.withValues(alpha: 0.85)
                      : scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
    return filled
        ? FilledButton(
            key: Key(key),
            onPressed: onPressed,
            style: style,
            child: label,
          )
        : FilledButton.tonal(
            key: Key(key),
            onPressed: onPressed,
            style: style,
            child: label,
          );
  }
}
