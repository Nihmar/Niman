import 'package:flutter/material.dart';
import 'package:niman/src/sync/sync_service.dart';
import 'package:niman/src/ui/rail/rail_item.dart';
import 'package:niman/src/ui/rail/rail_metrics.dart';
import 'package:niman/src/ui/rail/rail_sync_badge.dart';
import 'package:niman/src/ui/strings.dart';

/// The library's item, at the rail's head: the library's name under a
/// `layers` icon — a thumb's has its initial on the accent instead — and the
/// sync's state on its corner. It opens the library's menu.
final class RailLibraryItem extends StatelessWidget {
  /// The item for the library called [library], whose sync is [sync].
  const new({
    required this.metrics,
    required this.library,
    required this.sync,
    required this.onPressed,
    super.key,
  });

  /// The rail's size.
  final RailMetrics metrics;

  /// The open library's name.
  final String library;

  /// The library's sync, or null without one.
  final SyncService? sync;

  /// Opens the menu, from the item's context.
  final void Function(BuildContext context) onPressed;

  @override
  Widget build(BuildContext context) {
    final sync = this.sync;
    final badge = sync == null ? null : RailSyncBadge(sync: sync);
    final tip = '${AppStrings.switchLibraryTitle}: $library';
    if (!metrics.touch) {
      return RailItem(
        metrics: metrics,
        buttonKey: const Key('rail-library'),
        icon: Icons.layers_outlined,
        selectedIcon: Icons.layers,
        label: library,
        tooltip: tip,
        semanticLabel: tip,
        badge: badge,
        onPressed: onPressed,
      );
    }
    final scheme = Theme.of(context).colorScheme;
    final initial = library.trim().isEmpty
        ? '·'
        : library.trim().characters.first.toUpperCase();
    return Tooltip(
      message: tip,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Material(
            color: scheme.primary,
            borderRadius: BorderRadius.circular(14),
            child: Builder(
              builder: (context) => InkWell(
                key: const Key('rail-library'),
                borderRadius: BorderRadius.circular(14),
                onTap: () => onPressed(context),
                child: SizedBox.square(
                  dimension: metrics.labelled ? 48 : 44,
                  child: Center(
                    child: Text(
                      initial,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: scheme.onPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (badge != null) Positioned(right: -2, top: -2, child: badge),
        ],
      ),
    );
  }
}
