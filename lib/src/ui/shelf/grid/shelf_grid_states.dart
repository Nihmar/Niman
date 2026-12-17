import 'package:flutter/material.dart';
import 'package:niman/src/shelf/grid/shelf_filter.dart';
import 'package:niman/src/ui/shelf/grid/shelf_grid_controller.dart';
import 'package:niman/src/ui/strings.dart';

/// What stands in the grid's place when it has no books to show (#1523): the
/// first read, a library without books, a filter that matches none, a read
/// that failed. With books shown and a failed read it is the line under them
/// that says so.
final class ShelfGridStates extends StatelessWidget {
  /// The state of [controller].
  const new({required this.controller, super.key});

  /// What is shown.
  final ShelfGridController controller;

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final Widget child;
    if (c.hasFailed) {
      child = _Message(
        key: const Key('shelf-grid-failed'),
        text: AppStrings.shelfLoadFailed,
        action: AppStrings.actionRetry,
        onAction: c.retry,
      );
    } else if (c.isLoading) {
      child = const Padding(
        padding: EdgeInsets.all(32),
        child: SizedBox.square(
          dimension: 24,
          child: CircularProgressIndicator(
            key: Key('shelf-grid-loading'),
            strokeWidth: 2,
          ),
        ),
      );
    } else if (c.filter.isNone) {
      child = _Message(
        key: const Key('shelf-grid-empty'),
        text: AppStrings.shelfNoBooks,
        icon: Icons.menu_book_outlined,
      );
    } else {
      child = _Message(
        key: const Key('shelf-grid-no-match'),
        text: AppStrings.shelfNoMatch,
        icon: Icons.search_off_outlined,
        action: AppStrings.shelfClearFilters,
        onAction: () => c.filter = ShelfFilter.none,
      );
    }
    return SliverToBoxAdapter(child: Center(child: child));
  }
}

final class _Message extends StatelessWidget {
  const new({
    required this.text,
    this.icon,
    this.action,
    this.onAction,
    super.key,
  });

  final String text;
  final IconData? icon;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 40, color: muted),
            const SizedBox(height: 12),
          ],
          Text(
            text,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(color: muted),
          ),
          if (action != null) ...[
            const SizedBox(height: 12),
            OutlinedButton(onPressed: onAction, child: Text(action!)),
          ],
        ],
      ),
    );
  }
}
