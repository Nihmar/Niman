/// The phone's **New** sheet: a bottom sheet over the page with what can be
/// made — six tiles, then smaller rows in two columns. One tap on the `+` and
/// one on a choice.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/core/settings/features.dart';
import 'package:niman/src/ui/new_sheet/new_sheet_item.dart';
import 'package:niman/src/ui/strings.dart';

/// Shows the sheet over [context] and answers what was chosen, or null when
/// it was put away.
Future<NewSheetItem?> showNewSheet(
  BuildContext context, {
  required Features features,
}) => showModalBottomSheet<NewSheetItem>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  useSafeArea: true,
  builder: (context) => NewSheet(features: features),
);

/// The sheet's content; it scrolls where the screen is short.
final class NewSheet extends StatelessWidget {
  /// The sheet of a library with [features].
  const new({required this.features, super.key});

  /// The library's features: what one that is off makes is left out.
  final Features features;

  static const double _gap = 8;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final entries = newSheetEntries(features);
    final tiles = [
      for (final e in entries)
        if (e.tile) e,
    ];
    final rows = [
      for (final e in entries)
        if (!e.tile) e,
    ];
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        key: const Key('new-sheet-scroll'),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: Column(
            key: const Key('new-sheet'),
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  AppStrings.actionNew,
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
                      for (final e in tiles)
                        SizedBox(
                          width: width,
                          child: _Tile(entry: e),
                        ),
                    ],
                  );
                },
              ),
              if (rows.isNotEmpty) const SizedBox(height: 8),
              LayoutBuilder(
                builder: (context, box) => Wrap(
                  children: [
                    for (final e in rows)
                      SizedBox(
                        width: box.maxWidth / 2,
                        child: _Row(entry: e),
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

void _choose(BuildContext context, NewSheetItem item) =>
    Navigator.pop<NewSheetItem>(context, item);

/// One of the six tiles: the icon over its name.
final class _Tile extends StatelessWidget {
  const new({required this.entry});

  final NewSheetEntry entry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: theme.colorScheme.surfaceContainerHighest,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        key: Key(entry.key),
        borderRadius: BorderRadius.circular(14),
        onTap: () => _choose(context, entry.item),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 14),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(entry.icon, color: theme.colorScheme.primary),
              const SizedBox(height: 8),
              Text(
                entry.label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: theme.textTheme.labelMedium,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One of the smaller rows: the icon beside its name.
final class _Row extends StatelessWidget {
  const new({required this.entry});

  final NewSheetEntry entry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      key: Key(entry.key),
      borderRadius: BorderRadius.circular(10),
      onTap: () => _choose(context, entry.item),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 44),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
          child: Row(
            children: [
              Icon(
                entry.icon,
                size: 20,
                color: theme.colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  entry.label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
