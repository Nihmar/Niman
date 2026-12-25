/// The steps of an open whiteboard that undo takes back and redo makes again,
/// also after the file was changed by somebody else (#1613).
library;

import 'package:niman/src/whiteboard/whiteboard_merge.dart';

/// The undo and redo steps of one whiteboard.
///
/// A step is a whole text, which is fast and exact while the whiteboard is the
/// user's alone. Once another change came in between, the text as it was would
/// take that change away too: what is taken back then is only what the step
/// did, merged with the text there is now.
final class WhiteboardSteps {
  final List<_Step> _undo = [];
  final List<_Step> _redo = [];

  /// Whether there is a step to take back.
  bool get canUndo => _undo.isNotEmpty;

  /// Whether there is one to make again.
  bool get canRedo => _redo.isNotEmpty;

  /// An edit is about to change [text].
  void add(String text) {
    _undo.add(_Step(text));
    if (_undo.length > 100) _undo.removeAt(0);
    _redo.clear();
  }

  /// Somebody else's change is about to come over [text].
  void changedUnder(String text) {
    _undo.lastOrNull?.from ??= text;
    _redo.lastOrNull?.from ??= text;
  }

  /// Forgets every step.
  void clear() {
    _undo.clear();
    _redo.clear();
  }

  /// [text] with the last step taken back; null when there is nothing left to
  /// take back in it.
  String? undo(String text) => _go(text, _undo, _redo);

  /// [text] with the last step taken back made again.
  String? redo(String text) => _go(text, _redo, _undo);

  static String? _go(String text, List<_Step> steps, List<_Step> back) {
    while (steps.isNotEmpty) {
      final step = steps.removeLast();
      final from = step.from;
      // Where the next one starts, if it is not the text there will be.
      if (from != null) steps.lastOrNull?.from ??= step.to;
      final to = from == null || from == text
          ? step.to
          : _apply(text, from: from, to: step.to);
      // One the other change has gone over has nothing to give back.
      if (to == null || to == text) continue;
      back.add(_Step(text));
      return to;
    }
    return null;
  }

  /// What went from [from] to [to], done to [text]; null when it was written
  /// over there.
  static String? _apply(
    String text, {
    required String from,
    required String to,
  }) {
    final merge = mergeWhiteboards(base: from, local: text, remote: to);
    return merge.duplicated.isEmpty ? merge.text : null;
  }
}

/// A step: the text it leads [to], and the one it starts [from] when that is
/// not the text on screen.
final class _Step {
  new(this.to);

  final String to;
  String? from;
}
