/// The phone's **New** sheet: a bottom sheet over the page with what can be
/// made — six tiles, then smaller rows in two columns. One tap on the `+` and
/// one on a choice.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/core/settings/features.dart';
import 'package:niman/src/ui/new_sheet/new_sheet_item.dart';
import 'package:niman/src/ui/sheet_row.dart';
import 'package:niman/src/ui/sheet_tile.dart';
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
                          child: SheetTile(
                            actionKey: Key(e.key),
                            icon: e.icon,
                            label: e.label,
                            onTap: () => _choose(context, e.item),
                          ),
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
                        child: SheetRow(
                          actionKey: Key(e.key),
                          leading: Icon(
                            e.icon,
                            size: 20,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                          label: e.label,
                          onTap: () => _choose(context, e.item),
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

void _choose(BuildContext context, NewSheetItem item) =>
    Navigator.pop<NewSheetItem>(context, item);
