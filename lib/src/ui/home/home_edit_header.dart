/// The line over the Home (#535): the day and the way into editing; while
/// editing, where the Home is kept, a reset and the way out.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/ui/date_text.dart';
import 'package:niman/src/ui/holidays/holiday_frieze.dart';
import 'package:niman/src/ui/home/home_edit_dialogs.dart';
import 'package:niman/src/ui/home/home_editing.dart';
import 'package:niman/src/ui/home/home_scope_switch.dart';
import 'package:niman/src/ui/pointer_density.dart';
import 'package:niman/src/ui/strings.dart';

/// Today, said under the title or beside it.
String _today() => dateText(DateTime.now(), weekday: true, long: true);

/// Puts the default Home back, after asking.
Future<void> _reset(BuildContext context, HomeEditing home) async {
  if (await confirmHomeReset(context)) await home.reset();
}

/// The wide Home's title, today's date and the way into editing; while
/// editing, where the Home is kept, a reset and *Done*.
final class HomeGridHeader extends StatelessWidget {
  /// The header of [home]; [onEdit] hears editing turned on or off.
  const new({
    required this.home,
    required this.editing,
    required this.onEdit,
    super.key,
  });

  /// The room over the header, to the pane's top edge.
  static const double top = 8;

  /// The Home.
  final HomeEditing home;

  /// Whether it is being edited.
  final bool editing;

  /// Turns editing on or off.
  final ValueChanged<bool> onEdit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    // A Wrap, not a Row: the Home can be a pane on a wide window (#712), and
    // the edit controls drop to a second line rather than run the header past
    // a narrow pane's edge.
    final line = Wrap(
      spacing: 12,
      runSpacing: 4,
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              editing ? AppStrings.homeEdit : AppStrings.tabHome,
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(width: 12),
            if (!editing) Text(_today(), style: muted),
          ],
        ),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          alignment: WrapAlignment.end,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            if (editing) ...[
              HomeScopeSwitch(editing: home),
              TextButton(
                key: const Key('home-reset'),
                onPressed: () => _reset(context, home),
                child: Text(AppStrings.homeReset),
              ),
              FilledButton.icon(
                key: const Key('home-edit-done'),
                onPressed: () => onEdit(false),
                icon: const Icon(Icons.check),
                label: Text(AppStrings.homeEditDone),
              ),
            ] else
              TextButton.icon(
                key: const Key('home-edit'),
                onPressed: () => onEdit(true),
                icon: const Icon(Icons.edit_outlined),
                label: Text(AppStrings.homeEdit),
              ),
          ],
        ),
      ],
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (editing) line else HolidayTitleLine(above: top, child: line),
          if (editing) Text(AppStrings.homeGridHint, style: muted),
        ],
      ),
    );
  }
}

/// The phone's line over the column: today's date (the app bar says *Home*)
/// and the way into editing; while editing, what can be done, a reset and,
/// where the way in was, the way out.
final class HomeColumnHeader extends StatelessWidget {
  /// The header of [home]; [onEdit] hears editing turned on or off.
  const new({
    required this.home,
    required this.editing,
    required this.onEdit,
    super.key,
  });

  /// The Home.
  final HomeEditing home;

  /// Whether it is being edited.
  final bool editing;

  /// Turns editing on or off.
  final ValueChanged<bool> onEdit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    // The phone's app bar has the way in and the way out, in its own slot.
    final bar = Scaffold.maybeOf(context)?.hasAppBar ?? false;
    if (!editing && bar) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Text(_today(), style: muted),
      );
    }
    if (!editing) {
      return Row(
        children: [
          Expanded(child: Text(_today(), style: muted)),
          HomeEditButton(editing: editing, onEdit: onEdit),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                AppStrings.homeEdit,
                style: theme.textTheme.titleMedium,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            TextButton(
              key: const Key('home-reset'),
              onPressed: () => _reset(context, home),
              child: Text(AppStrings.homeReset),
            ),
            if (!bar) HomeEditButton(editing: editing, onEdit: onEdit),
          ],
        ),
        const SizedBox(height: 4),
        HomeScopeSwitch(editing: home),
        const SizedBox(height: 8),
        // A mouse drags a tile at once; a finger presses it a moment.
        Text(
          pointerDense(theme)
              ? AppStrings.homeGridHint
              : AppStrings.homeColumnHint,
          style: muted,
        ),
        const SizedBox(height: 12),
      ],
    );
  }
}

/// The way into editing the narrow Home and, in the same place, the way out.
final class HomeEditButton extends StatelessWidget {
  /// The button; [onEdit] hears editing turned on or off.
  const new({required this.editing, required this.onEdit, super.key});

  /// Whether the Home is being edited.
  final bool editing;

  /// Turns editing on or off.
  final ValueChanged<bool> onEdit;

  @override
  Widget build(BuildContext context) => editing
      ? IconButton.filledTonal(
          key: const Key('home-edit-done'),
          tooltip: AppStrings.homeEditDone,
          onPressed: () => onEdit(false),
          icon: const Icon(Icons.check),
        )
      : IconButton(
          key: const Key('home-edit'),
          tooltip: AppStrings.homeEdit,
          onPressed: () => onEdit(true),
          icon: const Icon(Icons.edit_outlined),
        );
}
