/// How many events and tasks an entry's day has, at the right of the strip
/// over it: the way to the day's page, where they are.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/ui/journal/journal_sources.dart';
import 'package:niman/src/ui/strings.dart';

/// The day's counts. Each keeps its place at zero, said softer, so the strip
/// does not move from one day to the next; a part the library has off is not
/// there.
final class JournalStripTallies extends StatefulWidget {
  /// The counts of [day] in [sources]; [onPressed] opens the day.
  const new({
    required this.day,
    required this.sources,
    required this.onPressed,
    super.key,
  });

  /// The entry's day.
  final DateTime day;

  /// The calendar's events and the tasks due.
  final JournalSources sources;

  /// Opens the day's page.
  final VoidCallback onPressed;

  @override
  State<JournalStripTallies> createState() => _JournalStripTalliesState();
}

final class _JournalStripTalliesState extends State<JournalStripTallies> {
  late Listenable _follows;

  /// Counted when the day or the files change, not on every build.
  late ({int? events, int? tasks}) _counts = _count();

  Listenable _merge() => Listenable.merge([
    widget.sources.calendarChanged,
    widget.sources.tasksChanged,
  ])..addListener(_changed);

  ({int? events, int? tasks}) _count() => (
    events: widget.sources.eventsOn?.call(widget.day).length,
    tasks: widget.sources.dueOn?.call(widget.day).length,
  );

  @override
  void initState() {
    super.initState();
    _follows = _merge();
  }

  void _changed() {
    final counts = _count();
    if (counts != _counts) setState(() => _counts = counts);
  }

  @override
  void didUpdateWidget(covariant JournalStripTallies oldWidget) {
    super.didUpdateWidget(oldWidget);
    final before = oldWidget.sources;
    final now = widget.sources;
    final moved =
        before.calendarChanged != now.calendarChanged ||
        before.tasksChanged != now.tasksChanged;
    if (moved) {
      _follows.removeListener(_changed);
      _follows = _merge();
    }
    if (moved || oldWidget.day != widget.day) _counts = _count();
  }

  @override
  void dispose() {
    _follows.removeListener(_changed);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      if (_counts.events case final count?)
        _tally(
          context,
          name: 'events',
          icon: Icons.event_outlined,
          label: AppStrings.journalEvents,
          count: count,
        ),
      if (_counts.tasks case final count?)
        _tally(
          context,
          name: 'tasks',
          icon: Icons.check_box_outlined,
          label: AppStrings.journalDayTasks,
          count: count,
        ),
    ],
  );

  Widget _tally(
    BuildContext context, {
    required String name,
    required IconData icon,
    required String label,
    required int count,
  }) {
    final scheme = Theme.of(context).colorScheme;
    return Tooltip(
      message: '$label: $count',
      child: TextButton.icon(
        key: Key('journal-strip-$name'),
        onPressed: widget.onPressed,
        style: TextButton.styleFrom(
          foregroundColor: count == 0
              ? scheme.outline
              : scheme.onSurfaceVariant,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          minimumSize: const Size(52, 32),
        ),
        icon: Icon(icon, size: 16),
        label: Text('$count'),
      ),
    );
  }
}
