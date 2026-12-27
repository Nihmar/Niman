/// What a Gantt chart and a timeline share (#1585): rows under sections, as
/// they are written, each known by a key of its own.
library;

import 'package:flutter/foundation.dart';
import 'package:niman/src/diagrams/builder/draft_part.dart';
import 'package:niman/src/diagrams/builder/rows_draft.dart';

/// A row of a [SectionedDraft].
///
/// Two rows that say the same are equal whatever their keys: a key is the
/// builder's own, and is never written.
@immutable
abstract base class SectionedRow {
  /// Const for subclasses.
  const new({required this.key});

  /// What the builder knows it by.
  final String key;

  /// How deep it is — 0 for a section, which holds the rows after it up to
  /// the next — or null for one that belongs to nothing.
  int? get rank;

  /// Its text, or null when it has none to type.
  String? get text;

  /// This row with [text].
  SectionedRow withText(String text);
}

/// Where a section starts.
final class SectionRowDraft extends SectionedRow {
  /// The section called [name].
  const new({required super.key, this.name = ''});

  /// What it is called.
  final String name;

  @override
  int get rank => 0;

  @override
  String get text => name;

  @override
  SectionRowDraft withText(String text) =>
      SectionRowDraft(key: key, name: text);

  @override
  bool operator ==(Object other) =>
      other is SectionRowDraft && other.name == name;

  @override
  int get hashCode => Object.hash(SectionRowDraft, name);
}

/// A line kept as it was written: a comment, a statement that is not drawn.
final class KeptRowDraft extends SectionedRow {
  /// The line [line].
  const new({required super.key, required this.line});

  /// The line.
  final String line;

  @override
  int? get rank => null;

  @override
  String? get text => null;

  @override
  KeptRowDraft withText(String text) => this;

  @override
  bool operator ==(Object other) => other is KeptRowDraft && other.line == line;

  @override
  int get hashCode => Object.hash(KeptRowDraft, line);
}

/// A draft of rows under sections.
abstract base class SectionedDraft extends RowsDraft {
  /// Const for subclasses.
  const new({required this.rows, this.title, this.preamble = const []});

  @override
  final List<SectionedRow> rows;

  @override
  final String? title;

  /// The lines kept as written before the header.
  final List<String> preamble;

  /// This draft with [rows].
  SectionedDraft withRows(List<SectionedRow> rows);

  /// This draft with [preamble].
  SectionedDraft withPreamble(List<String> preamble);

  /// Where the row [key] is, or -1.
  int indexOf(String key) => rows.indexWhere((row) => row.key == key);

  /// The row [key], or null.
  SectionedRow? rowWith(String? key) {
    for (final row in rows) {
      if (row.key == key) return row;
    }
    return null;
  }

  /// A key no row has.
  String get freshKey {
    var number = rows.length;
    while (indexOf('r$number') >= 0) {
      number++;
    }
    return 'r$number';
  }

  @override
  int? rowOf(DraftPart part) {
    final at = part is DraftBox ? indexOf(part.id) : -1;
    return at < 0 ? null : at;
  }

  @override
  String? textAt(int index) => rows[index].text;

  @override
  SectionedDraft withTextAt(int index, String text) =>
      withRow(index, rows[index].withText(text));

  /// This draft with the row at [index] made [row].
  SectionedDraft withRow(int index, SectionedRow row) =>
      withRows([...rows]..[index] = row);

  /// This draft with a new section after the one the row [key] is in, or
  /// last, and its key.
  (SectionedDraft, String) addSection(String? key) {
    final fresh = freshKey;
    final from = key == null ? -1 : indexOf(key);
    final at = from < 0
        ? rows.length
        : _next(from + 1, (row) => row.rank == 0) ?? rows.length;
    return (
      withRows([...rows]..insert(at, SectionRowDraft(key: fresh))),
      fresh,
    );
  }

  int? _next(int from, bool Function(SectionedRow row) test) {
    final at = rows.indexWhere(test, from);
    return at < 0 ? null : at;
  }

  /// The index past what goes with the row at [index]: all of a section, a
  /// period's events.
  int endOf(int index) {
    final rank = rows[index].rank;
    if (rank == null) return index + 1;
    final next =
        _next(index + 1, (row) => row.rank != null && row.rank! <= rank) ??
        rows.length;
    if (rank == 0) return next;
    // A line kept after the last of them is not theirs.
    return rows.lastIndexWhere((row) => row.rank != null, next - 1) + 1;
  }

  /// This draft without the row at [index]. A section leaves what it held.
  @override
  SectionedDraft removeRow(int index) => withRows(
    [...rows]
      ..removeRange(index, rows[index].rank == 0 ? index + 1 : endOf(index)),
  );

  /// A section moves with all it holds, to where another starts; the rest
  /// only to where the row before leaves it a place.
  @override
  SectionedDraft moveRow(int from, int to) =>
      _place(from, to < from ? to : to + 1);

  @override
  SectionedDraft stepRow(int index, {required bool after}) {
    final to = after ? endOf(index) + 1 : index - 1;
    return to < 0 || to > rows.length ? this : _place(index, to);
  }

  SectionedDraft _place(int from, int to) {
    final end = endOf(from);
    final rank = rows[from].rank;
    var at = to.clamp(0, rows.length);
    if (at >= from && at <= end) return this;
    final up = at < from;
    if (rank != null) {
      // Not among what goes with another row as deep as this one.
      bool splits(int at) {
        if (at >= rows.length) return false;
        final next = _next(at, (row) => row.rank != null);
        if (next == null) return rank == 0;
        return rows[next].rank! > rank;
      }

      while (at > 0 && at < rows.length && splits(at)) {
        at += up ? -1 : 1;
      }
      // What comes before the first section is in none, and stays so.
      if (rank == 0 && splits(at)) {
        at = _next(0, (row) => row.rank == 0) ?? from;
      }
      if (at >= from && at <= end) return this;
    }
    final moved = [...rows]..removeRange(from, end);
    final place = at < from ? at : at - (end - from);
    if (rank != null && rank > 1) {
      final before = moved.take(place).where((row) => row.rank != null);
      // An event needs a period.
      if (before.isEmpty || before.last.rank! < rank - 1) return this;
    }
    return withRows(moved..insertAll(place, rows.sublist(from, end)));
  }
}
