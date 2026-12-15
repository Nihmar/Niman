import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:niman/src/ui/strings.dart';

/// The feeds walked (#1521): the catalog, then each step down, the last one
/// the page on screen. **Back** goes up one step; a step in the trail goes
/// up to it.
final class CatalogBreadcrumb extends StatelessWidget {
  /// The trail [titles]; [onBack] goes up one step, null at the root, and
  /// [onGoTo] goes up to the step at an index.
  const new({
    required this.titles,
    required this.onBack,
    required this.onGoTo,
    this.showBack = true,
    super.key,
  });

  /// The steps, the catalog first.
  final List<String> titles;

  /// **Back**; null disables it.
  final VoidCallback? onBack;

  /// Goes up to the step at the index.
  final ValueChanged<int> onGoTo;

  /// Whether the trail has its own **Back** (a pushed page has the app
  /// bar's).
  final bool showBack;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        if (showBack)
          IconButton(
            key: const Key('catalog-back'),
            tooltip: AppStrings.catalogBack,
            icon: const Icon(Icons.arrow_back),
            onPressed: onBack,
          ),
        Expanded(
          child: LayoutBuilder(
            builder: (context, box) => SingleChildScrollView(
              key: const Key('catalog-breadcrumb'),
              scrollDirection: Axis.horizontal,
              reverse: true,
              padding: EdgeInsets.only(left: showBack ? 0 : 16, right: 8),
              // A trail shorter than the room starts where the room does; a
              // longer one shows its end.
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minWidth: math.max(0, box.maxWidth - (showBack ? 8 : 24)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var i = 0; i < titles.length; i++) ...[
                      if (i > 0)
                        Icon(
                          Icons.chevron_right,
                          size: 18,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      if (i == titles.length - 1)
                        Text(
                          titles[i],
                          key: Key('catalog-crumb-$i'),
                          style: theme.textTheme.titleSmall,
                        )
                      else
                        TextButton(
                          key: Key('catalog-crumb-$i'),
                          onPressed: () => onGoTo(i),
                          child: Text(titles[i]),
                        ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
