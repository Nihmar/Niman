/// The filter of a Todos widget (#1488): the `+project`, `@context` and
/// `#tag` tokens a task must all carry to show in it, chosen where the
/// widget is placed (or reconfigured) and kept with the instance.
///
/// It is the list's own token filter (`TodoFilter`, whose chips are AND-ed),
/// so a task passes here exactly when it passes there. The config screen
/// writes the text as typed under `todo_<id>_filter`; Dart reads it at every
/// push, in the app and in the background tap, and does the narrowing.
library;

import 'package:home_widget/home_widget.dart';
import 'package:niman/src/core/recurrence/recurrence_dates.dart';
import 'package:niman/src/todo/todo_filter.dart';
import 'package:niman/src/todo/todo_store.dart';
import 'package:niman/src/widget/widget_configs.dart';
import 'package:niman/src/widget/widget_payload.dart';

/// The most tokens a widget's filter holds.
const int maxWidgetFilterTokens = 8;

/// Reads the filter of the todo widget [id], as tokens; none for a widget
/// with no filter.
typedef TodoWidgetFilterReader = Future<List<String>> Function(int id);

/// The key the filter of the todo widget [androidWidgetId] is kept under.
String todoWidgetFilterKey(int androidWidgetId) =>
    '${widgetPayloadKey(WidgetProvider.todo, androidWidgetId)}_filter';

final RegExp _token = RegExp(r'^[+@#]\S+$');

/// The tokens [text] says: the words that are `+project`, `@context` or
/// `#tag`, once each, in order and at most [maxWidgetFilterTokens]; anything
/// else typed is left out.
List<String> parseTodoWidgetFilter(String? text) {
  final tokens = <String>[];
  for (final word in (text ?? '').split(RegExp(r'\s+'))) {
    if (_token.hasMatch(word) && !tokens.contains(word)) tokens.add(word);
    if (tokens.length == maxWidgetFilterTokens) break;
  }
  return tokens;
}

/// The filter the platform keeps for the todo widget [id]; none off Android
/// or when it cannot be read.
Future<List<String>> readTodoWidgetFilter(int id) async {
  try {
    return parseTodoWidgetFilter(
      await HomeWidget.getWidgetData<String>(todoWidgetFilterKey(id)),
    );
  } on Object {
    return const <String>[];
  }
}

/// [snapshot] with the open tasks that carry every one of [tokens]; the
/// snapshot itself for no tokens. A task keeps its line, so a tap on it
/// still lands on the right one.
TodoSnapshot narrowTodoSnapshot(
  TodoSnapshot snapshot,
  List<String> tokens,
  DateTime today,
) {
  if (tokens.isEmpty) return snapshot;
  final filter = TodoFilter(tokens: tokens.toSet());
  final day = dateOnly(today);
  return TodoSnapshot(
    todo: [
      for (final entry in snapshot.todo)
        if (filter.matches(entry.task, day)) entry,
    ],
    done: snapshot.done,
  );
}
