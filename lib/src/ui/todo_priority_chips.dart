/// The todo dialog's priority row: one chip per common choice, the task's
/// own rare one among them, and the rest of the alphabet behind *More*
/// (split out of `todo_edit_dialog.dart` for #710).
///
/// A priority the task already carries is always among the chips, even
/// outside the common six: a `(M)` typed elsewhere must be visible here,
/// and must survive a save that did not touch it.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/core/settings/library_settings.dart';
import 'package:niman/src/ui/device_shape.dart';
import 'package:niman/src/ui/form_pair.dart';
import 'package:niman/src/ui/menu_choice_button.dart';
import 'package:niman/src/ui/pointer_density.dart';
import 'package:niman/src/ui/strings.dart';

/// The priority chips, over [current] (null = none); where a pointer is, a
/// field with the same choices in its menu.
final class TodoPriorityChips extends StatelessWidget {
  /// Creates the row; [onChanged] reports a choice (null clears it).
  const new({required this.current, required this.onChanged, super.key});

  /// The task's priority letter, or null for none.
  final String? current;

  /// Reports a chosen letter, or null.
  final ValueChanged<String?> onChanged;

  /// The letters the row shows without *More*; a phone shows the first three,
  /// which hold on one line.
  static const List<String> _common = ['A', 'B', 'C', 'D', 'E', 'F'];

  /// The menu's entry that opens the whole alphabet; no priority is a word.
  static const String _more = 'more';

  @override
  Widget build(BuildContext context) {
    final common = isWideShell(context) ? _common : _common.take(3);
    final letters = <String>[
      ...common,
      if (current != null && !common.contains(current)) current!,
    ];
    if (pointerDense(Theme.of(context))) {
      return MenuChoiceButton<String?>(
        value: current,
        decoration: formFieldFrame(label: AppStrings.todoPriorityTitle),
        itemKey: (letter) => Key('todo-priority-${letter ?? 'none'}'),
        options: [
          (null, AppStrings.todoNoPriorityShort),
          for (final letter in letters) (letter, letter),
          (_more, AppStrings.todoMorePriorities),
        ],
        onChanged: (letter) =>
            letter == _more ? _pickOther(context) : onChanged(letter),
      );
    }
    return Wrap(
      spacing: 6,
      children: [
        ChoiceChip(
          key: const Key('todo-priority-none'),
          label: Text(AppStrings.todoNoPriorityShort),
          selected: current == null,
          onSelected: (_) => onChanged(null),
        ),
        for (final letter in letters)
          ChoiceChip(
            key: Key('todo-priority-$letter'),
            label: Text(letter),
            selected: current == letter,
            onSelected: (_) => onChanged(letter),
          ),
        ActionChip(
          key: const Key('todo-priority-more'),
          label: Text(AppStrings.todoMorePriorities),
          onPressed: () => _pickOther(context),
        ),
      ],
    );
  }

  /// The rest of the alphabet, as a grid small enough to read at once.
  ///
  /// Desktop gets a compact, fixed-width dialog: a `SimpleDialog` there
  /// stretches to the window and laid all twenty-six chips on one line
  /// (user, 2026-09-10). The phone keeps the sheet-like dialog.
  Future<void> _pickOther(BuildContext context) async {
    final wide = MediaQuery.sizeOf(context).width >= wideBreakpoint;
    final picked = wide
        ? await showDialog<String>(
            context: context,
            builder: (context) => AlertDialog(
              key: const Key('todo-priority-grid'),
              title: Text(AppStrings.todoPriorityTitle),
              content: SizedBox(
                width: 320,
                child: Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (var code = 65; code <= 90; code++)
                      _letterChip(context, code),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(AppStrings.actionCancel),
                ),
              ],
            ),
          )
        : await showDialog<String>(
            context: context,
            builder: (context) => SimpleDialog(
              key: const Key('todo-priority-grid'),
              title: Text(AppStrings.todoPriorityTitle),
              contentPadding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              children: [
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (var code = 65; code <= 90; code++)
                      _letterChip(context, code),
                  ],
                ),
              ],
            ),
          );
    // The row may be gone by the time the grid closes (#784): the dialog
    // that owned it closed under the grid, and its state is disposed.
    if (picked == null || !context.mounted) return;
    onChanged(picked);
  }

  /// One A-Z chip of [_pickOther]'s grid.
  Widget _letterChip(BuildContext context, int code) {
    final letter = String.fromCharCode(code);
    return ActionChip(
      key: Key('todo-priority-pick-$letter'),
      label: Text(letter),
      onPressed: () => Navigator.pop(context, letter),
    );
  }
}
