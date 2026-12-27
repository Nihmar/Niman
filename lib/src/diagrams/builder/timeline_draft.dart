/// The timeline the builder edits (#1585): periods under sections, each
/// with its events.
library;

import 'package:flutter/foundation.dart';
import 'package:niman/src/diagrams/builder/sectioned_draft.dart';

/// A period of a timeline; the events after it are its own.
final class PeriodDraft extends SectionedRow {
  /// The period [label].
  const new({required super.key, this.label = ''});

  /// What it is called.
  final String label;

  @override
  int get rank => 1;

  @override
  String get text => label;

  @override
  PeriodDraft withText(String text) => PeriodDraft(key: key, label: text);

  @override
  bool operator ==(Object other) =>
      other is PeriodDraft && other.label == label;

  @override
  int get hashCode => Object.hash(PeriodDraft, label);
}

/// An event of the period before it.
final class EventDraft extends SectionedRow {
  /// The event [label].
  const new({required super.key, this.label = ''});

  /// What happened.
  final String label;

  @override
  int get rank => 2;

  @override
  String get text => label;

  @override
  EventDraft withText(String text) => EventDraft(key: key, label: text);

  @override
  bool operator ==(Object other) => other is EventDraft && other.label == label;

  @override
  int get hashCode => Object.hash(EventDraft, label);
}

/// A timeline.
@immutable
final class TimelineDraft extends SectionedDraft {
  /// Creates a timeline.
  const new({super.rows = const [], super.title, super.preamble});

  @override
  bool get isComplete => rows.any((row) => row is PeriodDraft);

  @override
  TimelineDraft withRows(List<SectionedRow> rows) =>
      TimelineDraft(rows: rows, title: title, preamble: preamble);

  @override
  TimelineDraft withTitle(String title) => TimelineDraft(
    rows: rows,
    title: title.isEmpty ? null : title,
    preamble: preamble,
  );

  @override
  TimelineDraft withPreamble(List<String> preamble) =>
      TimelineDraft(rows: rows, title: title, preamble: preamble);

  /// This timeline with a new period after the row [key] and what goes with
  /// it, or last, and its key.
  (TimelineDraft, String) addPeriod(String? key) {
    final from = key == null ? -1 : indexOf(key);
    if (from < 0) return _add(rows.length, PeriodDraft(key: freshKey));
    final period = _periodOf(from);
    return _add(
      period == null ? from + 1 : endOf(period),
      PeriodDraft(key: freshKey),
    );
  }

  /// Whether the row [key] is in a period, and an event can go after it.
  bool canAddEvent(String? key) {
    final from = key == null ? -1 : indexOf(key);
    return from >= 0 && _periodOf(from) != null;
  }

  /// This timeline with a new event after the row [key] — last of a period —
  /// and its key.
  (TimelineDraft, String) addEvent(String key) {
    final from = indexOf(key);
    return _add(
      rows[from] is EventDraft ? from + 1 : endOf(_periodOf(from)!),
      EventDraft(key: freshKey),
    );
  }

  (TimelineDraft, String) _add(int at, SectionedRow row) =>
      (withRows([...rows]..insert(at, row)), row.key);

  /// Where the period the row at [index] is of stands, or null.
  int? _periodOf(int index) {
    final at = rows.lastIndexWhere((row) => (row.rank ?? 2) < 2, index);
    return at >= 0 && rows[at] is PeriodDraft ? at : null;
  }

  @override
  bool operator ==(Object other) =>
      other is TimelineDraft &&
      listEquals(other.rows, rows) &&
      other.title == title &&
      listEquals(other.preamble, preamble);

  @override
  int get hashCode =>
      Object.hash(Object.hashAll(rows), title, Object.hashAll(preamble));
}
