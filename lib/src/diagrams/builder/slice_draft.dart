/// A slice of the pie the builder edits (#1415).
library;

import 'package:flutter/foundation.dart';

/// One slice: a label and a value.
@immutable
final class SliceDraft {
  /// Creates a slice.
  const new({required this.label, required this.value});

  /// The text in the legend. Empty is a slice with no name.
  final String label;

  /// Its size next to the others; above zero.
  final double value;

  /// This slice with [label] and [value] changed where they are not null.
  SliceDraft copyWith({String? label, double? value}) =>
      SliceDraft(label: label ?? this.label, value: value ?? this.value);

  @override
  bool operator ==(Object other) =>
      other is SliceDraft && other.label == label && other.value == value;

  @override
  int get hashCode => Object.hash(label, value);

  @override
  String toString() => 'SliceDraft($label, $value)';
}
