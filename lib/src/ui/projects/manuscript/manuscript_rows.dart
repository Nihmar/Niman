/// The Manuscript as a list, before it is drawn (#1592): filtered, ordered and
/// grouped, and where a row dropped somewhere in it goes.
library;

import 'package:meta/meta.dart';
import 'package:niman/src/projects/manuscript.dart';
import 'package:niman/src/projects/project_field.dart';
import 'package:niman/src/ui/projects/manuscript/manuscript_scenes.dart';

/// One row of the list.
@immutable
sealed class ManuscriptRow {
  const new();
}

/// The title of a part.
final class PartRow extends ManuscriptRow {
  /// The part called [name].
  const new(this.name);

  /// Its title.
  final String name;
}

/// A chapter's name, over what is in it.
final class ChapterRow extends ManuscriptRow {
  /// The row of [chapter].
  const new(this.chapter);

  /// The chapter.
  final ManuscriptChapter chapter;
}

/// The value a group of scenes has in common.
final class GroupRow extends ManuscriptRow {
  /// The group of [value], of [count] scenes.
  const new(this.value, this.count);

  /// The value; empty for the scenes that have none.
  final String value;

  /// How many they are.
  final int count;
}

/// A scene.
final class SceneRow extends ManuscriptRow {
  /// The row of [entry].
  const new(this.entry);

  /// The scene.
  final SceneEntry entry;
}

/// An item that is no scene.
final class OtherRow extends ManuscriptRow {
  /// The row of [line].
  const new(this.line);

  /// The item.
  final ManuscriptLine line;
}

/// A line that is no item, as written.
final class AsideRow extends ManuscriptRow {
  /// The row of [text].
  const new(this.text);

  /// The line.
  final String text;
}

/// What a list is ordered or grouped by.
@immutable
sealed class SceneKey {
  const new();
}

/// The order of the book, and its chapters.
final class ByBook extends SceneKey {
  /// The book.
  const new();
}

/// The scenes' names; as a group, none at all.
final class ByName extends SceneKey {
  /// The names.
  const new();
}

/// The scenes' words.
final class ByWords extends SceneKey {
  /// The words.
  const new();
}

/// A field of the scenes.
@immutable
final class ByField extends SceneKey {
  /// The field.
  const new(this.field);

  /// The field.
  final ProjectField field;

  @override
  bool operator ==(Object other) =>
      other is ByField && other.field.key == field.key;

  @override
  int get hashCode => field.key.hashCode;
}

/// Whether [a] and [b] are the same one.
bool sameKey(SceneKey a, SceneKey b) =>
    a == b || (a is! ByField && a.runtimeType == b.runtimeType);

/// How the list is read.
typedef ManuscriptView = ({
  String filter,
  SceneKey order,
  bool descending,
  SceneKey group,
});

/// The book as it is.
const ManuscriptView bookView = (
  filter: '',
  order: ByBook(),
  descending: false,
  group: ByBook(),
);

/// Whether [view] is the book as it is, whose rows can be moved.
bool showsBook(ManuscriptView view) =>
    view.filter.trim().isEmpty &&
    view.order is ByBook &&
    !view.descending &&
    view.group is ByBook;

/// The rows of [scenes], read as [view].
List<ManuscriptRow> manuscriptRows(
  ManuscriptScenes scenes,
  ManuscriptView view,
) {
  final manuscript = scenes.manuscript;
  if (showsBook(view)) {
    final rows = <ManuscriptRow>[
      for (final aside in manuscript.asides) AsideRow(aside),
    ];
    var part = -1;
    // A part with no chapter has its title too.
    void partsUpTo(int last) {
      while (part < last) {
        final it = manuscript.parts[++part];
        rows
          ..add(PartRow(it.name))
          ..addAll([for (final aside in it.asides) AsideRow(aside)]);
      }
    }

    for (final chapter in manuscript.chapters) {
      partsUpTo(chapter.part);
      rows
        ..add(ChapterRow(chapter))
        ..addAll([
          for (final aside in chapter.asides) AsideRow(aside),
          for (final line in chapter.lines)
            switch (scenes.entries[line]) {
              final entry? => SceneRow(entry),
              null => OtherRow(line),
            },
        ]);
    }
    partsUpTo(manuscript.parts.length - 1);
    return rows;
  }
  final wanted = view.filter.trim().toLowerCase();
  final shown = [
    for (final entry in scenes.entries.values)
      if (wanted.isEmpty || _says(entry, scenes, wanted)) entry,
  ];
  _sort(shown, view);
  switch (view.group) {
    case ByName() || ByWords():
      return [for (final entry in shown) SceneRow(entry)];
    case ByBook():
      return [
        for (final chapter in manuscript.chapters)
          if ([
                for (final entry in shown)
                  if (entry.line!.chapter == chapter.index) entry,
              ]
              case final inIt when inIt.isNotEmpty) ...[
            ChapterRow(chapter),
            for (final entry in inIt) SceneRow(entry),
          ],
      ];
    case ByField(:final field):
      final groups = <String, List<SceneEntry>>{};
      for (final entry in shown) {
        (groups[entry.value(field)] ??= []).add(entry);
      }
      final values = groups.keys.toList()
        ..sort((a, b) {
          // The ones that say nothing are last; a choice is in its own order.
          if (a.isEmpty != b.isEmpty) return a.isEmpty ? 1 : -1;
          final at = field.choices.indexOf(a);
          final bt = field.choices.indexOf(b);
          if (at >= 0 && bt >= 0) return at.compareTo(bt);
          return _compareIn(groups[a]!.first, groups[b]!.first, field);
        });
      return [
        for (final value in values) ...[
          GroupRow(value, groups[value]!.length),
          for (final entry in groups[value]!) SceneRow(entry),
        ],
      ];
  }
}

bool _says(SceneEntry entry, ManuscriptScenes scenes, String wanted) =>
    entry.name.toLowerCase().contains(wanted) ||
    scenes.manuscript.chapters[entry.line!.chapter].name.toLowerCase().contains(
      wanted,
    ) ||
    scenes.fields.any(
      (field) => entry.value(field).toLowerCase().contains(wanted),
    );

void _sort(List<SceneEntry> entries, ManuscriptView view) {
  int by(SceneEntry a, SceneEntry b) => switch (view.order) {
    ByBook() => 0,
    ByName() => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
    ByWords() => (a.words ?? 0).compareTo(b.words ?? 0),
    ByField(:final field) => _compareIn(a, b, field),
  };
  entries.sort((a, b) {
    final order = view.descending ? by(b, a) : by(a, b);
    if (order != 0) return order;
    // Equal ones are in the order of the book.
    final book = a.line!.number.compareTo(b.line!.number);
    return view.order is ByBook && view.descending ? -book : book;
  });
}

int _compareIn(SceneEntry a, SceneEntry b, ProjectField field) {
  if (field.kind == ProjectFieldKind.storyDate) {
    final (at, bt) = (a.dateIn(field), b.dateIn(field));
    if (at != null && bt != null) return at.compareTo(bt);
    // One that says no day is before the first of them, as one that is empty.
    if (at != null || bt != null) return at == null ? -1 : 1;
  }
  return _compare(a.value(field), b.value(field), field);
}

int _compare(String a, String b, ProjectField field) {
  final at = field.choices.indexOf(a);
  final bt = field.choices.indexOf(b);
  if (at >= 0 && bt >= 0) return at.compareTo(bt);
  final an = num.tryParse(a);
  final bn = num.tryParse(b);
  if (an != null && bn != null) return an.compareTo(bn);
  return a.toLowerCase().compareTo(b.toLowerCase());
}

/// Where the item at [from] of [rows] goes when it is dropped at [to], a place
/// in the list without it: a chapter and a place among its items. Null for a
/// place before the first chapter, and for a row that is no item.
({ManuscriptLine line, int chapter, int index})? droppedAt(
  List<ManuscriptRow> rows,
  int from,
  int to,
) {
  final line = _lineOf(rows[from]);
  if (line == null) return null;
  final rest = [...rows]..removeAt(from);
  var index = 0;
  for (var at = to - 1; at >= 0; at--) {
    switch (rest[at]) {
      case ChapterRow(:final chapter):
        return (line: line, chapter: chapter.index, index: index);
      case SceneRow() || OtherRow():
        index++;
      case PartRow() || GroupRow() || AsideRow():
        break;
    }
  }
  return null;
}

ManuscriptLine? _lineOf(ManuscriptRow row) => switch (row) {
  SceneRow(:final entry) => entry.line,
  OtherRow(:final line) => line,
  _ => null,
};
