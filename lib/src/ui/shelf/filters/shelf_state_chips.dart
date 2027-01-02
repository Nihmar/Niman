import 'package:flutter/material.dart';
import 'package:niman/src/shelf/grid/shelf_read_state.dart';
import 'package:niman/src/ui/shelf/filters/shelf_chip.dart';
import 'package:niman/src/ui/shelf/filters/shelf_controls.dart';
import 'package:niman/src/ui/shelf/filters/shelf_filter_labels.dart';
import 'package:niman/src/ui/strings.dart';

/// All, Reading, Unread and Read, each with how many books it holds (#1523).
///
/// All is the state with none chosen; choosing the state in force again
/// turns it off. Where no column offers them the **Duplicates** come last: a
/// page, not a state. The chips keep their width whichever is chosen.
final class ShelfStateChips extends StatelessWidget {
  /// The chips over [controls], in one scrolling row where [scroll] is set
  /// and wrapped where it is not. Keys: `shelf-state-all` and
  /// `shelf-state-` with the state's name.
  const new({required this.controls, this.scroll = false, super.key});

  /// What the chips show and change.
  final ShelfControls controls;

  /// Whether the chips stay on one row, scrolled sideways.
  final bool scroll;

  @override
  Widget build(BuildContext context) {
    final filter = controls.filter;
    void pick(ShelfReadState? state) =>
        controls.onFilter(filter.copyWith(state: () => state));
    final chips = [
      ShelfChip(
        key: const Key('shelf-state-all'),
        label: _count(AppStrings.shelfAll, controls.counts.all),
        selected: filter.state == null,
        onTap: () => pick(null),
      ),
      for (final state in ShelfReadState.values)
        ShelfChip(
          key: Key('shelf-state-${state.name}'),
          label: _count(
            ShelfLabels.state(state),
            controls.counts.states[state],
          ),
          selected: filter.state == state,
          onTap: () => pick(filter.state == state ? null : state),
        ),
      if (controls.onDuplicates case final open?)
        ShelfChip(
          key: const Key('shelf-duplicates-open'),
          icon: Icons.file_copy_outlined,
          label: AppStrings.attachmentsDuplicates,
          onTap: open,
        ),
    ];
    return Semantics(
      container: true,
      label: AppStrings.shelfState,
      child: scroll ? _scrolling(chips) : _wrapped(chips),
    );
  }

  Widget _wrapped(List<Widget> chips) =>
      Wrap(spacing: 8, runSpacing: 4, children: chips);

  Widget _scrolling(List<Widget> chips) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final chip in chips)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 8),
              child: chip,
            ),
        ],
      ),
    );
  }

  static String _count(String label, int? count) => '$label · ${count ?? 0}';
}
