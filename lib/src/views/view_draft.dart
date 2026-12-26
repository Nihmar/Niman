/// A `view` block being made (#1599).
library;

import 'package:meta/meta.dart';
import 'package:niman/src/views/view_block.dart';

/// The lines of a block while they are changed: a change makes another draft,
/// so the one before is there to go back to.
@immutable
final class ViewDraft {
  /// The draft of a block with the lines [_values], by their key.
  const new([this._values = const {}]);

  /// The draft of the block [source]: the lines it can be read from. The wrong
  /// ones are left out, to be said again.
  factory read(String source) => ViewDraft(ViewBlock.parse(source).written);

  final Map<String, String> _values;

  /// What the line [key] says, or null without one.
  String? operator [](String key) => _values[key];

  /// This draft with [value] in the line [key], or without the line when it
  /// says nothing.
  ViewDraft set(String key, String? value) {
    final text = value?.trim() ?? '';
    return ViewDraft({
      for (final it in _values.entries)
        if (it.key != key) it.key: it.value,
      if (text.isNotEmpty) key: text,
    });
  }

  /// The body of the fence: a line for each thing said, in the order of
  /// [viewBlockKeys]. A part of a project asks nothing, so what the draft has
  /// of a question stays out of it, and comes back with another `show:`.
  String get source {
    final asks = !block.show.ofProject;
    return [
      for (final key in viewBlockKeys.keys)
        if (_values[key] case final value?
            when asks || !viewQuestionKeys.contains(key))
          '$key: $value',
    ].join('\n');
  }

  /// What the block of this draft is.
  ViewBlock get block => ViewBlock.parse(
    [for (final it in _values.entries) '${it.key}: ${it.value}'].join('\n'),
  );
}
