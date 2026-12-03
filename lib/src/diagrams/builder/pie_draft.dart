/// The pie chart the builder edits (#1415): a title, whether the values are
/// shown, and the slices.
library;

import 'package:flutter/foundation.dart';
import 'package:niman/src/diagrams/builder/diagram_draft.dart';
import 'package:niman/src/diagrams/builder/draft_lists.dart';
import 'package:niman/src/diagrams/builder/slice_draft.dart';

/// A pie chart. An empty [title] is none.
@immutable
final class PieDraft implements DiagramDraft {
  /// Creates a pie chart.
  const new({this.title, this.showData = false, this.slices = const []});

  /// The title above the pie, or null.
  final String? title;

  /// Whether the legend writes each slice's value beside its label.
  final bool showData;

  /// The slices, in the order they are written.
  final List<SliceDraft> slices;

  /// The title as Mermaid draws it: null when there is none.
  String? get effectiveTitle =>
      (title == null || title!.isEmpty) ? null : title;

  @override
  bool get isComplete => slices.isNotEmpty && slices.every(_isValid);

  static bool _isValid(SliceDraft slice) =>
      slice.value.isFinite && slice.value > 0;

  /// This pie with [title] (null or empty for none).
  PieDraft withTitle(String? title) =>
      PieDraft(title: title, showData: showData, slices: slices);

  /// This pie showing its values or not.
  PieDraft withShowData({required bool showData}) =>
      PieDraft(title: title, showData: showData, slices: slices);

  /// This pie with a slice added at the end.
  PieDraft addSlice({String label = '', double value = 1}) =>
      _with([...slices, SliceDraft(label: label, value: value)]);

  /// This pie with the slice at [index] given [label] and [value] where
  /// they are not null.
  PieDraft updateSlice(int index, {String? label, double? value}) => _with(
    [...slices]..[index] = slices[index].copyWith(label: label, value: value),
  );

  /// This pie without the slice at [index].
  PieDraft removeSlice(int index) => _with([...slices]..removeAt(index));

  /// This pie with the slice at [from] moved to index [to] of the list it
  /// ends up in.
  PieDraft moveSlice(int from, int to) => _with(moveInList(slices, from, to));

  PieDraft _with(List<SliceDraft> slices) => PieDraft(
    title: title,
    showData: showData,
    slices: List.unmodifiable(slices),
  );

  @override
  bool operator ==(Object other) =>
      other is PieDraft &&
      other.effectiveTitle == effectiveTitle &&
      other.showData == showData &&
      listEquals(other.slices, slices);

  @override
  int get hashCode =>
      Object.hash(effectiveTitle, showData, Object.hashAll(slices));
}
