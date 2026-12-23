/// A box round participants of the sequence the builder edits (#1584).
library;

import 'package:flutter/foundation.dart';

/// One box: its [title] and its [colour] behind the participants that name
/// its [id], which stand side by side.
@immutable
final class SequenceBoxDraft {
  /// Creates a box.
  const new({
    required this.id,
    this.title = '',
    this.colour,
    this.kept = const [],
    this.keptAtEnd = const [],
  });

  /// What its participants name it by; never written, and never the id of a
  /// participant, which has no space in it.
  final String id;

  /// The text at its top; may be empty.
  final String title;

  /// Its colour as written, or null for none.
  final String? colour;

  /// The lines kept as written after the one that opens it.
  final List<String> kept;

  /// The lines kept as written after the `end` that closes it.
  final List<String> keptAtEnd;

  /// This box with what is given changed; the id and the colour stay.
  SequenceBoxDraft copyWith({
    String? title,
    List<String>? kept,
    List<String>? keptAtEnd,
  }) => SequenceBoxDraft(
    id: id,
    title: title ?? this.title,
    colour: colour,
    kept: kept ?? this.kept,
    keptAtEnd: keptAtEnd ?? this.keptAtEnd,
  );

  /// This box in [colour], as Mermaid writes one, or in none.
  SequenceBoxDraft coloured(String? colour) => SequenceBoxDraft(
    id: id,
    title: title,
    colour: colour,
    kept: kept,
    keptAtEnd: keptAtEnd,
  );

  @override
  bool operator ==(Object other) =>
      other is SequenceBoxDraft &&
      other.id == id &&
      other.title == title &&
      other.colour == colour &&
      listEquals(other.kept, kept) &&
      listEquals(other.keptAtEnd, keptAtEnd);

  @override
  int get hashCode => Object.hash(
    id,
    title,
    colour,
    Object.hashAll(kept),
    Object.hashAll(keptAtEnd),
  );

  @override
  String toString() => 'SequenceBoxDraft($id, $title, $colour)';
}
