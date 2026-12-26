/// Reading the body of a `view` fence (#1599).
library;

import 'package:meta/meta.dart';
import 'package:niman/src/todo/todo_block_error.dart';
import 'package:niman/src/todo/todo_block_keys.dart';

/// How a block draws what it finds.
enum ViewShow {
  /// A row for each note, a column for each field.
  table,

  /// A card for each note.
  cards,

  /// The cards in columns, by the value of a field.
  columns,

  /// How many notes have each value of a field.
  counts,

  /// The words of the project against its goal (#1600).
  progress,

  /// The projects that are part of it, with their words (#1602).
  projects,

  /// The chapters of its Manuscript, with their words.
  chapters,

  /// What happens in it, in the order it does.
  timeline,

  /// What is left to sort out in it.
  checks;

  /// Whether it shows the project the note is in, and not what a query finds.
  bool get ofProject => index >= progress.index;
}

/// The keys of a `view` block, and what each takes, as it is written: syntax,
/// not words, so the same in every language.
const Map<String, String> viewBlockKeys = {
  'find': 'type:scene -status:done',
  'show':
      'table, cards, columns, counts, '
      'progress, projects, chapters, timeline, checks',
  'fields': 'title, status, words',
  'group': 'status',
  'sort': 'when, -words',
  'limit': '1-500',
  'in': 'project, library, Folder/Name',
  'width': 'full, half',
};

/// Those that say what is asked, which a part of a project has no use for.
const List<String> viewQuestionKeys = ['find', 'fields', 'group', 'sort'];

/// A block read: the question, and never an answer.
///
/// A block with any [errors] finds nothing: a half-read question would show a
/// list that looks right.
@immutable
final class ViewBlock {
  /// The question of the keys given.
  const new({
    this.find = '',
    this.show = ViewShow.table,
    this.fields = const ['title'],
    this.group,
    this.sort,
    this.limit = 50,
    this.place,
    this.half = false,
    this.written = const {},
    this.errors = const [],
  });

  /// Reads the body of a fence, [source], one `key: value` to a line. Blank
  /// lines and the spaces round a line are ignored; keys are read in any case.
  factory parse(String source) {
    final read = <String, String>{};
    final lines = <String, int>{};
    final errors = <TodoBlockError>[];
    for (final (at, raw) in source.split('\n').indexed) {
      final text = raw.trim();
      if (text.isEmpty) continue;
      void fail(TodoBlockErrorKind kind, String key, [String value = '']) =>
          errors.add(
            TodoBlockError(
              kind: kind,
              line: at + 1,
              key: key,
              value: value,
              expected: viewBlockKeys[key] ?? '',
              suggestion: kind == TodoBlockErrorKind.unknownKey
                  ? nearestKey(key, viewBlockKeys.keys)
                  : null,
            ),
          );
      final colon = text.indexOf(':');
      if (colon < 0) {
        fail(TodoBlockErrorKind.noColon, text);
        continue;
      }
      final written = text.substring(0, colon).trim();
      final key = written.toLowerCase();
      final value = text.substring(colon + 1).trim();
      if (!viewBlockKeys.containsKey(key)) {
        fail(TodoBlockErrorKind.unknownKey, written);
      } else if (value.isEmpty) {
        fail(TodoBlockErrorKind.missingValue, key);
      } else if (read.containsKey(key)) {
        fail(TodoBlockErrorKind.repeatedKey, key);
      } else if (!_reads(key, value)) {
        fail(TodoBlockErrorKind.badValue, key, value);
      } else {
        read[key] = value;
        lines[key] = at + 1;
      }
    }
    final show = read['show'] == null
        ? ViewShow.table
        : ViewShow.values.byName(read['show']!.toLowerCase());
    if (show.ofProject) {
      // They ask nothing: a question they left out unsaid would look answered.
      for (final key in viewQuestionKeys) {
        if (lines[key] case final line?) {
          errors.add(
            TodoBlockError(
              kind: TodoBlockErrorKind.unknownKey,
              line: line,
              key: key,
            ),
          );
        }
      }
      errors.sort((a, b) => a.line.compareTo(b.line));
    }
    return ViewBlock(
      find: read['find'] ?? '',
      show: show,
      fields: _names(read['fields'] ?? 'title'),
      group:
          read['group'] ??
          (show == ViewShow.columns || show == ViewShow.counts
              ? 'status'
              : null),
      sort: read['sort'],
      limit: int.parse(read['limit'] ?? '50'),
      place: read['in'],
      half: read['width']?.toLowerCase() == 'half',
      written: read,
      errors: errors,
    );
  }

  static bool _reads(String key, String value) => switch (key) {
    'show' => ViewShow.values.any((it) => it.name == value.toLowerCase()),
    'fields' => _names(value).isNotEmpty,
    'width' => const {'full', 'half'}.contains(value.toLowerCase()),
    'group' => !value.contains(','),
    'sort' => RegExp(r'^-?[^\s,:-][^\s,:]*$').hasMatch(value),
    'limit' => switch (int.tryParse(value)) {
      final count? => count >= 1 && count <= 500,
      null => false,
    },
    _ => true,
  };

  static List<String> _names(String value) => [
    for (final name in value.split(','))
      if (name.trim() case final name when name.isNotEmpty) name,
  ];

  /// The query, in the language of the search box; empty for every note.
  final String find;

  /// How it is drawn.
  final ViewShow show;

  /// What a row or a card shows, in order, as written.
  final List<String> fields;

  /// The field that makes the columns, the groups or the counts; null for one
  /// list.
  final String? group;

  /// The field it is in the order of, `-` in front for the reverse; null for
  /// the order of the search.
  final String? sort;

  /// How many notes it shows at most.
  final int limit;

  /// Where it looks, as written: `project`, `library` or a folder. Null for the
  /// project it is in, or the library outside of one.
  final String? place;

  /// Whether it takes half the width of an Overview that has two columns; a
  /// note has one, and there it is as wide as any.
  final bool half;

  /// The lines that could be read, by their key.
  final Map<String, String> written;

  /// The lines that could not be read, in order.
  final List<TodoBlockError> errors;
}
