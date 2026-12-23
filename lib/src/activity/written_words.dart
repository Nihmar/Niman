import 'dart:math' as math;

import 'package:niman/src/markdown/edit/edit_history.dart';

/// How many words of an open note its writer wrote (#1576): how much the note
/// has grown since it was opened, without what was brought into it (a paste, a
/// template, a restored copy), and never less than none.
///
/// Text cut is taken off and remembered, so that pasting it back, there or
/// elsewhere in the note, is a move and not a loss. Undo and redo go through
/// the same edits the other way round: what was brought and is undone was
/// never the writer's, so it is not taken off either. The steps that need
/// remembering are found by the history's own number for them
/// ([EditHistory.position]).
final class WrittenWords {
  /// The writer's own growth, below zero when they took out more than they
  /// wrote.
  int _growth = 0;

  /// The words cut and not pasted back yet.
  int _cut = 0;

  /// The words already said to be written.
  int _said = 0;

  /// What each step that was not written did to [_growth] and to [_cut].
  final Map<(int, int), ({int growth, int cut})> _steps = {};

  HistoryPosition? _at;
  bool _brings = false;
  bool _cuts = false;

  /// Makes [edit], whose text is not the writer's: it is brought in, or [cut]
  /// out.
  void notWritten(void Function() edit, {bool cut = false}) {
    _cuts = cut;
    _brings = !cut;
    try {
      edit();
    } finally {
      _cuts = _brings = false;
    }
  }

  /// Follows an edit that changed the note's words by [change] and left its
  /// history at [now]; returns how many more words are written than before,
  /// fewer when they were taken out.
  int edited(int change, HistoryPosition now) {
    final (epoch, serial, _, _) = now;
    final before = switch (_at) {
      (final was, final serial, _, _) when was == epoch => serial,
      _ => 0,
    };
    _at = now;
    // The step made or done again is the one the history is at now; the step
    // undone, the one it was at.
    final step = (epoch, math.max(before, serial));
    if (_steps[step] case final known?) {
      final sign = serial == step.$2 ? 1 : -1;
      _growth += sign * known.growth;
      _cut += sign * known.cut;
    } else if (_brings || _cuts) {
      final growth = _cuts || change < 0 ? change : math.min(change, _cut);
      final cut = _cuts || change > 0 ? -growth : 0;
      _growth += growth;
      _cut += cut;
      _steps[step] = (growth: growth, cut: cut);
    } else {
      _growth += change;
    }
    final written = math.max(0, _growth);
    final more = written - _said;
    _said = written;
    return more;
  }
}
