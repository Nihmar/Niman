import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/ui/action_sheet.dart';
import 'package:niman/src/ui/phone/phone_bar_view.dart';
import 'package:niman/src/ui/pointer_density.dart';
import 'package:niman/src/ui/shell_marked_batch.dart';
import 'package:niman/src/ui/shell_marked_entries.dart';
import 'package:niman/src/ui/tree_marks.dart';
import 'package:niman/src/ui/tree_selection_header.dart';

/// Where the selection's bar is: in the phone's bottom navigation's place, or
/// at the foot of the wide layout's Files pane.
enum TreeSelectionBarShape {
  /// The phone's: the bar's height, an icon over a label.
  phone,

  /// The wide layout's, at the foot of the notes column: icons.
  wide,
}

/// The actions of the marked rows, in the place of the bar that is under the
/// Files pane (#1549). They are [markedBarEntries]: the ones that do not
/// apply to what is marked are grey, in their places, never left out.
final class TreeSelectionBar extends StatefulWidget {
  /// A bar over [marks] whose buttons call [onAction]; [findAll] reads the
  /// marked rows from the index, to know what can be done to them.
  ///
  /// With [withCount] — a pane with no header of its own to carry it — the bar
  /// begins with the close button and the count.
  const new({
    required this.marks,
    required this.findAll,
    required this.onAction,
    required this.shape,
    this.withCount = false,
    super.key,
  });

  /// The rows marked.
  final TreeMarks marks;

  /// The marked rows the index holds, by path, read in one batch.
  final Future<Map<String, Note>> Function(Iterable<String> paths) findAll;

  /// Carries out an action on the marked rows, a dialog of it growing from
  /// the anchor. It runs on the shell's context, not the bar's: the bar goes
  /// when the last marked row leaves the index, before the action is done.
  final Future<void> Function(MarkedAction action, Rect anchor) onAction;

  /// Where the bar is.
  final TreeSelectionBarShape shape;

  /// Whether the bar also holds the close button and the count.
  final bool withCount;

  /// More marked rows than this are not looked at one by one: every action
  /// is offered, and the one chosen reads them once.
  static const int factsLimit = 400;

  @override
  State<TreeSelectionBar> createState() => _TreeSelectionBarState();
}

final class _TreeSelectionBarState extends State<TreeSelectionBar> {
  /// The marked rows read so far, by path: a tap reads the row it marked,
  /// not the rows marked before it.
  final Map<String, Note> _known = {};

  /// What the marked rows can be given, or null while that is not known.
  MarkedFacts? _facts;

  /// Whether an action is under way: a second would run over the first.
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    widget.marks.addListener(_marked);
    _marked();
  }

  @override
  void didUpdateWidget(TreeSelectionBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.marks != oldWidget.marks) {
      oldWidget.marks.removeListener(_marked);
      widget.marks.addListener(_marked);
      _known.clear();
      _marked();
    }
  }

  @override
  void dispose() {
    widget.marks.removeListener(_marked);
    super.dispose();
  }

  void _marked() => unawaited(_read());

  Future<void> _read() async {
    final marks = widget.marks;
    if (marks.length > TreeSelectionBar.factsLimit) {
      if (mounted && _facts != null) setState(() => _facts = null);
      return;
    }
    final paths = marks.toList();
    _known.removeWhere((path, _) => !marks.contains(path));
    final unread = [
      for (final path in paths)
        if (!_known.containsKey(path)) path,
    ];
    if (unread.isNotEmpty) {
      final notes = await widget.findAll(unread);
      if (!mounted) return;
      for (final path in unread) {
        if (notes[path] case final note?) _known[path] = note;
      }
    }
    final current = widget.marks.toList();
    setState(() {
      _facts = MarkedFacts([for (final path in current) ?_known[path]]);
    });
  }

  Future<void> _act(MarkedAction action) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await widget.onAction(action, menuAnchorOf(context) ?? Rect.zero);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final entries = markedBarEntries(_facts);
    final scheme = Theme.of(context).colorScheme;
    return switch (widget.shape) {
      TreeSelectionBarShape.phone => Material(
        key: const Key('selection-bar'),
        color: scheme.secondaryContainer,
        child: SafeArea(
          top: false,
          child: SizedBox(
            // The phone bar's own height: nothing above it moves.
            height: PhoneBarView.heightOf(context),
            child: Row(
              children: [
                for (final entry in entries)
                  Expanded(child: _phoneItem(context, entry)),
              ],
            ),
          ),
        ),
      ),
      TreeSelectionBarShape.wide => _wide(context, entries),
    };
  }

  Color _ink(BuildContext context, MarkedEntry entry) {
    final scheme = Theme.of(context).colorScheme;
    if (!entry.enabled || _busy) return Theme.of(context).disabledColor;
    return entry.destructive ? scheme.error : scheme.onSecondaryContainer;
  }

  Widget _phoneItem(BuildContext context, MarkedEntry entry) {
    final ink = _ink(context, entry);
    return Semantics(
      button: true,
      enabled: entry.enabled && !_busy,
      label: entry.label,
      excludeSemantics: true,
      child: InkWell(
        key: Key('selection-bar-${entry.action.name}'),
        onTap: entry.enabled && !_busy
            ? () => unawaited(_act(entry.action))
            : null,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(entry.icon, color: ink),
            const SizedBox(height: 4),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  entry.label,
                  maxLines: 1,
                  style: Theme.of(context).textTheme.labelMedium
                      ?.copyWith(color: ink),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _wide(BuildContext context, List<MarkedEntry> entries) {
    final theme = Theme.of(context);
    final touch = thumbDense(theme);
    // A thumb's 48 and the room around it, or a mouse's.
    final height = touch ? 54.0 : 44.0;
    return Material(
      key: const Key('selection-bar'),
      color: theme.colorScheme.secondaryContainer,
      child: SizedBox(
        height: height,
        child: IconButtonTheme(
          data: IconButtonThemeData(
            style: touch
                ? null
                : IconButton.styleFrom(
                    minimumSize: const Size(30, 30),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    padding: EdgeInsets.zero,
                  ),
          ),
          child: Row(
            children: [
              if (widget.withCount) ...[
                const SizedBox(width: 4),
                TreeSelectionClose(marks: widget.marks),
                const SizedBox(width: 4),
                Expanded(
                  child: TreeSelectionCount(
                    marks: widget.marks,
                    style: theme.textTheme.titleSmall,
                  ),
                ),
              ] else
                const SizedBox(width: 4),
              for (final entry in entries) _wideItem(context, entry),
              const SizedBox(width: 4),
            ],
          ),
        ),
      ),
    );
  }

  Widget _wideItem(BuildContext context, MarkedEntry entry) {
    final button = IconButton(
      key: Key('selection-bar-${entry.action.name}'),
      tooltip: entry.label,
      icon: Icon(entry.icon),
      color: _ink(context, entry),
      onPressed: entry.enabled && !_busy
          ? () => unawaited(_act(entry.action))
          : null,
    );
    return widget.withCount ? button : Expanded(child: button);
  }
}
