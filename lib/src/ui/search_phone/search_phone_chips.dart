import 'package:flutter/material.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/ui/search_filters_button.dart';
import 'package:niman/src/ui/search_phone/search_phone_chip.dart';
import 'package:niman/src/ui/strings.dart';

/// The row of chips under the phone's query box: Notes, Tasks, Commands and
/// Filters, in one row that scrolls sideways.
///
/// The chip chosen says what is listed under it. A count takes the room it
/// needs from the start, so a chip keeps its place while a late result fills
/// its number in. Filters is not a list: it opens the menu that writes a
/// filter into the query, and it wears the accent while the query holds one.
final class SearchPhoneChips extends StatelessWidget {
  /// The chips: [selected] is the list on show, [onSelected] hears a press.
  /// [notes] and [tasks] are the counts, null while not known; [tasksOn] says
  /// the Todo feature is on, without which there is no Tasks chip.
  const new({
    required this.selected,
    required this.onSelected,
    required this.notes,
    required this.tasks,
    required this.tasksOn,
    required this.session,
    required this.filtersOn,
    required this.onAddFilter,
    super.key,
  });

  /// The list on show.
  final SearchPhoneChip selected;

  /// A chip of a list was pressed.
  final ValueChanged<SearchPhoneChip> onSelected;

  /// The notes' count, as it is written, or null.
  final String? notes;

  /// The tasks' count, as it is written, or null.
  final String? tasks;

  /// Whether the Todo feature is on.
  final bool tasksOn;

  /// The open library, for what the Filters menu picks from.
  final LibrarySession session;

  /// Whether the query holds a filter.
  final bool filtersOn;

  /// Adds the text of a filter to the query.
  final ValueChanged<String> onAddFilter;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    Widget list(SearchPhoneChip chip, String label, {String? count}) =>
        ChoiceChip(
          key: Key('search-phone-chip-${chip.name}'),
          label: _Label(
            label,
            count: count,
            counted: chip != SearchPhoneChip.commands,
          ),
          selected: chip == selected,
          showCheckmark: false,
          visualDensity: VisualDensity.compact,
          side: BorderSide(color: scheme.outlineVariant),
          onSelected: (_) => onSelected(chip),
        );
    return SingleChildScrollView(
      key: const Key('search-phone-chips'),
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          list(SearchPhoneChip.notes, AppStrings.paletteNotes, count: notes),
          if (tasksOn) ...[
            const SizedBox(width: 8),
            list(SearchPhoneChip.tasks, AppStrings.todoTitle, count: tasks),
          ],
          const SizedBox(width: 8),
          list(SearchPhoneChip.commands, AppStrings.paletteCommands),
          const SizedBox(width: 8),
          SearchFiltersButton(
            session: session,
            onAdd: onAddFilter,
            child: _FiltersChip(on: filtersOn),
          ),
        ],
      ),
    );
  }
}

/// A chip's name and, after it, its count in a room kept for three signs.
final class _Label extends StatelessWidget {
  const new(this.text, {required this.count, required this.counted});

  final String text;
  final String? count;
  final bool counted;

  @override
  Widget build(BuildContext context) {
    if (!counted) return Text(text);
    const widest = '99+';
    final style = Theme.of(context).textTheme.labelLarge
        ?.copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(text),
        const SizedBox(width: 6),
        // The widest count is laid out and never seen: it is the room.
        Stack(
          alignment: AlignmentDirectional.centerStart,
          children: [
            ExcludeSemantics(
              child: Opacity(opacity: 0, child: Text(widest, style: style)),
            ),
            if (count case final count?) Text(count, style: style),
          ],
        ),
      ],
    );
  }
}

/// What the Filters menu opens from: not a list, so not a choice chip.
final class _FiltersChip extends StatelessWidget {
  const new({required this.on});

  final bool on;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = on ? scheme.primary : null;
    return Padding(
      // As tall as the chips beside it, the tap target of a thumb.
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Chip(
        key: const Key('search-phone-chip-filters'),
        avatar: Icon(Icons.filter_alt_outlined, size: 18, color: color),
        label: Text(AppStrings.searchFiltersTooltip),
        labelStyle: color == null ? null : TextStyle(color: color),
        visualDensity: VisualDensity.compact,
        side: BorderSide(color: color ?? scheme.outlineVariant),
      ),
    );
  }
}
