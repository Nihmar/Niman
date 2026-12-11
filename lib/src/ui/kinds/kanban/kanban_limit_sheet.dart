import 'package:flutter/widgets.dart';
import 'package:niman/src/ui/kinds/kanban/kanban_text_sheet.dart';
import 'package:niman/src/ui/strings.dart';

/// Asks for the card limit of a column (#1489), [current] shown in the field.
///
/// Gives the number typed, or null when the sheet is dismissed or the text is
/// not a whole number above zero: nothing then changes. Taking a limit away
/// is its own menu entry, not an empty answer.
Future<int?> askKanbanLimit(BuildContext context, {int? current}) async {
  final text = await showKanbanTextSheet(
    context,
    title: AppStrings.kanbanSetLimit,
    hint: AppStrings.kanbanLimitHint,
    initial: current == null ? '' : '$current',
  );
  final limit = text == null ? null : int.tryParse(text);
  return limit != null && limit > 0 ? limit : null;
}
