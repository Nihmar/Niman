import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/ui/new_shell_items.dart';
import 'package:niman/src/ui/rail/rail_actions.dart';
import 'package:niman/src/ui/rail/rail_item.dart';
import 'package:niman/src/ui/rail/rail_metrics.dart';
import 'package:niman/src/ui/strings.dart';

/// **New**, under the library: the create menu, filled with the accent on a
/// pointer's rail, a tinted square on a thumb's.
final class RailNewItem extends StatelessWidget {
  /// The item for [metrics], opening [actions]' create menu.
  const new({
    required this.metrics,
    required this.actions,
    required this.tooltip,
    super.key,
  });

  /// The rail's size.
  final RailMetrics metrics;

  /// Where the menu's entries come from and what a choice does.
  final RailActions actions;

  /// The tooltip: the name, with the key of a new note.
  final String tooltip;

  Future<void> _open(BuildContext context) async {
    final item = await showRailMenu<NewShellItem>(
      context,
      items: actions.newItems(context),
    );
    if (item != null) actions.onNewItem(item);
  }

  @override
  Widget build(BuildContext context) {
    if (!metrics.touch) {
      return RailItem(
        metrics: metrics,
        buttonKey: const Key('rail-new'),
        icon: Icons.add,
        label: AppStrings.actionNew,
        tooltip: tooltip,
        tone: RailItemTone.accent,
        onPressed: (context) => unawaited(_open(context)),
      );
    }
    final scheme = Theme.of(context).colorScheme;
    return Tooltip(
      message: tooltip,
      child: Material(
        color: railTint(scheme),
        borderRadius: BorderRadius.circular(16),
        child: Builder(
          builder: (context) => InkWell(
            key: const Key('rail-new'),
            borderRadius: BorderRadius.circular(16),
            onTap: () => unawaited(_open(context)),
            child: SizedBox.square(
              dimension: metrics.labelled ? 56 : 48,
              child: Icon(Icons.add, size: 26, color: scheme.primary),
            ),
          ),
        ),
      ),
    );
  }
}
