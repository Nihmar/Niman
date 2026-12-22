import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/ui/action_sheet.dart';
import 'package:niman/src/ui/pointer_density.dart';
import 'package:niman/src/ui/shelf/actions/shelf_book_actions.dart';
import 'package:niman/src/ui/shelf/actions/shelf_book_menu.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/tree_selection_header.dart';

/// What can be done to the books selected, over the foot of the page: the
/// close button, the count, **Select all**, and the actions.
///
/// In a wide page it is one line of icons; in a narrow one the actions are a
/// line of their own, each icon over its name. The actions a library that does
/// not annotate has no use for are not there.
final class ShelfSelectionBar extends StatelessWidget {
  /// A bar over the selection of [actions].
  const new({required this.actions, super.key});

  /// What the buttons do.
  final ShelfBookActions actions;

  /// The narrowest page the bar is one line in.
  static const double oneLine = 560;

  static double _line(ThemeData theme) => thumbDense(theme) ? 54 : 44;

  static const double _named = 60;

  /// The height of the bar at the foot of a page [width] wide.
  static double heightFor(BuildContext context, double width) =>
      _line(Theme.of(context)) +
      (width < oneLine ? _named : 0) +
      MediaQuery.paddingOf(context).bottom;

  static const List<ShelfBookAction> _all = [
    ShelfBookAction.rate,
    ShelfBookAction.markRead,
    ShelfBookAction.markUnread,
    ShelfBookAction.save,
    ShelfBookAction.delete,
  ];

  static (IconData, String) _look(ShelfBookAction action) => switch (action) {
    ShelfBookAction.rate => (Icons.star_border, AppStrings.shelfRating),
    ShelfBookAction.markRead => (
      Icons.check_circle_outline,
      AppStrings.shelfMarkRead,
    ),
    ShelfBookAction.markUnread => (
      Icons.radio_button_unchecked,
      AppStrings.shelfMarkUnread,
    ),
    ShelfBookAction.save => (Icons.save_alt_outlined, AppStrings.shelfSaveCopy),
    ShelfBookAction.delete => (Icons.delete_outline, AppStrings.actionDelete),
    _ => throw ArgumentError.value(action, 'action', 'not of a selection'),
  };

  /// What stands under the icon where there is room for a word.
  static String _short(ShelfBookAction action) => switch (action) {
    ShelfBookAction.markRead => AppStrings.shelfRead,
    ShelfBookAction.markUnread => AppStrings.shelfUnread,
    ShelfBookAction.save => AppStrings.actionSave,
    _ => _look(action).$2,
  };

  Future<void> _press(BuildContext context, ShelfBookAction action) async {
    final choice = action == ShelfBookAction.rate
        ? await showShelfStarsMenu(context, anchor: menuAnchorOf(context))
        : (action: action, stars: null);
    if (choice != null) await actions.runSelected(choice);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final marks = actions.selection.marks;
    final shown = [
      for (final action in _all)
        if (switch (action) {
          ShelfBookAction.save => true,
          ShelfBookAction.delete => actions.deletes,
          _ => actions.annotates,
        })
          action,
    ];
    return Material(
      key: const Key('selection-bar'),
      color: scheme.secondaryContainer,
      child: ValueListenableBuilder<bool>(
        valueListenable: actions.busy,
        builder: (context, busy, _) => LayoutBuilder(
          builder: (context, constraints) {
            final narrow = constraints.maxWidth < oneLine;
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  height: _line(theme),
                  child: Row(
                    children: [
                      const SizedBox(width: 4),
                      TreeSelectionClose(marks: marks),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Semantics(
                          liveRegion: true,
                          child: TreeSelectionCount(
                            marks: marks,
                            style: theme.textTheme.titleSmall?.copyWith(
                              color: scheme.onSecondaryContainer,
                            ),
                          ),
                        ),
                      ),
                      IconButton(
                        key: const Key('selection-bar-all'),
                        tooltip: MaterialLocalizations.of(context)
                            .selectAllButtonLabel,
                        icon: const Icon(Icons.select_all),
                        color: scheme.onSecondaryContainer,
                        onPressed: busy
                            ? null
                            : () => unawaited(actions.selection.selectAll()),
                      ),
                      if (!narrow)
                        for (final action in shown)
                          _icon(action, scheme, busy: busy),
                      const SizedBox(width: 4),
                    ],
                  ),
                ),
                if (narrow)
                  SizedBox(
                    height: _named,
                    child: Row(
                      children: [
                        for (final action in shown)
                          Expanded(child: _item(action, theme, busy: busy)),
                      ],
                    ),
                  ),
                SizedBox(height: MediaQuery.paddingOf(context).bottom),
              ],
            );
          },
        ),
      ),
    );
  }

  static Color _ink(ShelfBookAction action, ColorScheme scheme) =>
      action == ShelfBookAction.delete
      ? scheme.error
      : scheme.onSecondaryContainer;

  Widget _icon(
    ShelfBookAction action,
    ColorScheme scheme, {
    required bool busy,
  }) => Builder(
    builder: (context) => IconButton(
      key: Key('selection-bar-${action.name}'),
      tooltip: _look(action).$2,
      icon: Icon(_look(action).$1),
      color: _ink(action, scheme),
      onPressed: busy ? null : () => unawaited(_press(context, action)),
    ),
  );

  Widget _item(ShelfBookAction action, ThemeData theme, {required bool busy}) {
    final (icon, name) = _look(action);
    final ink = busy ? theme.disabledColor : _ink(action, theme.colorScheme);
    return Builder(
      builder: (context) {
        final press = busy ? null : () => unawaited(_press(context, action));
        return Semantics(
          button: true,
          enabled: !busy,
          label: name,
          excludeSemantics: true,
          onTap: press,
          child: InkWell(
            key: Key('selection-bar-${action.name}'),
            onTap: press,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: ink),
                const SizedBox(height: 2),
                Flexible(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        _short(action),
                        maxLines: 1,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: ink,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
