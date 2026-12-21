import 'package:flutter/material.dart';
import 'package:niman/src/search/task_events.dart';
import 'package:niman/src/ui/search_phone/search_phone_nothing.dart';
import 'package:niman/src/ui/search_task_events.dart';

/// The open tasks holding the words typed, read from the snapshot in memory:
/// what the Tasks chip counts and lists.
///
/// The answer to a text is kept until the text changes or the tasks move, so
/// the count on the chip and the list under it are one read.
final class SearchPhoneTasks extends ChangeNotifier {
  /// The tasks [events] holds.
  new(this.events) {
    events.changes.addListener(_moved);
  }

  /// Where the tasks are read from.
  final TaskEvents events;

  String? _text;
  List<TaskEventHit> _hits = const [];

  /// The tasks whose text holds the words of [text]; none for an empty one.
  List<TaskEventHit> hits(String text) {
    final words = text.trim();
    if (words.isEmpty) return const [];
    if (words != _text) {
      _text = words;
      _hits = events.allOpenTasks(words);
    }
    return _hits;
  }

  void _moved() {
    _text = null;
    notifyListeners();
  }

  @override
  void dispose() {
    events.changes.removeListener(_moved);
    super.dispose();
  }
}

/// The list under the Tasks chip: a task a row, a press opens it as a task
/// among the results does.
final class SearchPhoneTaskList extends StatelessWidget {
  /// The tasks of [tasks] for the words in [query].
  const new({
    required this.tasks,
    required this.query,
    required this.onOpen,
    this.eventTimesClock = false,
    super.key,
  });

  /// The open tasks.
  final SearchPhoneTasks tasks;

  /// The query box's text.
  final TextEditingController query;

  /// Opens a task.
  final void Function(TaskEventHit hit)? onOpen;

  /// Whether a time is read as a clock rather than as written.
  final bool eventTimesClock;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([query, tasks]),
      builder: (context, _) {
        final hits = tasks.hits(query.text);
        if (hits.isEmpty) return const SearchPhoneNothing();
        final today = DateTime.now();
        return ListView.builder(
          key: const Key('search-phone-tasks'),
          itemCount: hits.length,
          itemBuilder: (context, at) => searchTaskEventRow(
            context,
            hits[at],
            today: today,
            asClock: eventTimesClock,
            onTap: onOpen == null ? null : () => onOpen!(hits[at]),
          ),
        );
      },
    );
  }
}
