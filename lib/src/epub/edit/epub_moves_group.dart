/// A stretch of a chapter that changed, old and new side by side (#1536): the
/// blocks between two that read the same, or one block that changed with the
/// ones that came of it or went into it.
///
/// Its blocks' texts are laid end to end, a line break between two, and
/// `keptRuns` says which characters of the old are in the new. A paragraph
/// split and two joined are then no special case: the characters move from
/// one block to the next as any others.
library;

import 'package:niman/src/epub/edit/chapter_align.dart' show TextRun;
import 'package:niman/src/epub/edit/epub_moves_runs.dart';

/// Where a block and an offset in it are, in the new text of a group.
typedef NewPlace = ({int block, int offset});

/// A passage of the old text of a group, as it is in the new: from a place
/// to a place, the end excluded.
typedef NewSpan = ({NewPlace start, NewPlace end});

/// One changed stretch.
final class MoveGroup {
  /// The group of the old blocks [oldBlocks] and the new [newBlocks], whose
  /// texts are [oldTexts] and [newTexts].
  factory(
    List<int> oldBlocks,
    List<int> newBlocks,
    List<String> oldTexts,
    List<String> newTexts,
  ) {
    final oldBase = _bases(oldTexts);
    final newBase = _bases(newTexts);
    final oldText = oldTexts.join(_break);
    final newText = newTexts.join(_break);
    return MoveGroup._(
      oldBlocks,
      newBlocks,
      oldBase,
      newBase,
      oldText,
      newText,
      wordRuns(oldText, newText),
    );
  }

  const new _(
    this.oldBlocks,
    this.newBlocks,
    this._oldBase,
    this._newBase,
    this._oldText,
    this._newText,
    this._runs,
  );

  /// The old blocks, by their index in the old text.
  final List<int> oldBlocks;

  /// The new blocks.
  final List<int> newBlocks;

  final List<int> _oldBase;
  final List<int> _newBase;
  final String _oldText;
  final String _newText;
  final List<TextRun> _runs;

  static const String _break = '\n';

  static List<int> _bases(List<String> texts) {
    final out = <int>[];
    var at = 0;
    for (final text in texts) {
      out.add(at);
      at += text.length + _break.length;
    }
    return out;
  }

  /// Where the characters `[start, end)` of the old block at [slot] of
  /// [oldBlocks] are in the new text, or null when they are not any more:
  /// they were taken out, or so little of them is left that the words are
  /// another's.
  ///
  /// A passage covers what was typed inside it and what took the place of
  /// what it held; what was typed at its edges is outside it.
  NewSpan? span(int slot, int start, int end) {
    final from = _oldBase[slot] + start;
    final to = _oldBase[slot] + end;
    if (!_alive(from, to)) return null;
    var first = _startOf(from);
    var last = _endOf(to - 1);
    // Whole blocks of the new text that came between are not its own.
    while (first < _newText.length && _newText.startsWith(_break, first)) {
      first++;
    }
    while (last > first && _newText.startsWith(_break, last - 1)) {
      last--;
    }
    if (last <= first) return null;
    return (start: _placeOf(first), end: _placeOf(last - 1, end: true));
  }

  /// The place the first character of the old block at [slot] that is still
  /// in the new text went to; null when none is.
  NewPlace? home(int slot) {
    final from = _oldBase[slot];
    final to = from + _slotLength(slot);
    for (final run in _runsFrom(from)) {
      if (run.oldStart >= to) return null;
      final at = run.oldStart < from ? from : run.oldStart;
      return _placeOf(run.newStart + (at - run.oldStart));
    }
    return null;
  }

  int _slotLength(int slot) {
    final next = slot + 1 < _oldBase.length
        ? _oldBase[slot + 1] - _break.length
        : _oldText.length;
    return next - _oldBase[slot];
  }

  /// Whether enough of `[from, to)` of the old text is in the new to be the
  /// same passage: a third of its words, a word being there when two thirds
  /// of its letters and digits stayed, one at least as it was when there are
  /// more than one; or any of it when it has no words. The odd letters two
  /// different words share are not the words.
  bool _alive(int from, int to) {
    var words = 0;
    var kept = 0;
    var whole = 0;
    var any = false;
    var o = from;
    while (o < to) {
      final stays = _stays(o);
      any = any || stays;
      if (!_letter(_oldText.codeUnitAt(o))) {
        o++;
        continue;
      }
      var letters = 0;
      var staying = 0;
      for (; o < to && _letter(_oldText.codeUnitAt(o)); o++) {
        letters++;
        if (_stays(o)) staying++;
      }
      words++;
      if (staying * 3 >= letters * 2) kept++;
      if (staying == letters) whole++;
    }
    return words == 0
        ? any
        : kept * 3 >= words && kept > 0 && (words == 1 || whole > 0);
  }

  /// Whether the character at [o] of the old text is in the new.
  bool _stays(int o) => _runIndexAt(o) >= 0;

  /// Where the old offset [o] starts in the new text: where its character
  /// went, or — when it was taken out or typed over — where what took its
  /// place begins.
  int _startOf(int o) {
    final at = _runIndexAt(o);
    if (at >= 0) return _runs[at].newStart + (o - _runs[at].oldStart);
    final before = _runBefore(o);
    return before == null ? 0 : before.newStart + before.length;
  }

  /// Where the old offset [o], the last of a passage, ends in the new text.
  int _endOf(int o) {
    final at = _runIndexAt(o);
    if (at >= 0) return _runs[at].newStart + (o - _runs[at].oldStart) + 1;
    final after = _runAfter(o);
    return after == null ? _newText.length : after.newStart;
  }

  /// The runs that end after [o], from the first.
  Iterable<TextRun> _runsFrom(int o) sync* {
    var low = 0;
    var high = _runs.length;
    while (low < high) {
      final middle = (low + high) >> 1;
      if (_runs[middle].oldStart + _runs[middle].length <= o) {
        low = middle + 1;
      } else {
        high = middle;
      }
    }
    for (var i = low; i < _runs.length; i++) {
      yield _runs[i];
    }
  }

  /// The run holding the old offset [o], or -1.
  int _runIndexAt(int o) {
    var low = 0;
    var high = _runs.length - 1;
    while (low <= high) {
      final middle = (low + high) >> 1;
      final run = _runs[middle];
      if (o < run.oldStart) {
        high = middle - 1;
      } else if (o >= run.oldStart + run.length) {
        low = middle + 1;
      } else {
        return middle;
      }
    }
    return -1;
  }

  TextRun? _runBefore(int o) {
    TextRun? found;
    for (var low = 0, high = _runs.length - 1; low <= high;) {
      final middle = (low + high) >> 1;
      if (_runs[middle].oldStart + _runs[middle].length <= o) {
        found = _runs[middle];
        low = middle + 1;
      } else {
        high = middle - 1;
      }
    }
    return found;
  }

  TextRun? _runAfter(int o) {
    TextRun? found;
    for (var low = 0, high = _runs.length - 1; low <= high;) {
      final middle = (low + high) >> 1;
      if (_runs[middle].oldStart > o) {
        found = _runs[middle];
        high = middle - 1;
      } else {
        low = middle + 1;
      }
    }
    return found;
  }

  /// The block and offset of the new offset [at]; with [end], of the end of
  /// a range, which is one past its last character.
  NewPlace _placeOf(int at, {bool end = false}) {
    var low = 0;
    var high = _newBase.length - 1;
    while (low < high) {
      final middle = (low + high + 1) >> 1;
      if (_newBase[middle] <= at) {
        low = middle;
      } else {
        high = middle - 1;
      }
    }
    return (block: newBlocks[low], offset: at - _newBase[low] + (end ? 1 : 0));
  }

  static bool _letter(int unit) => _letters.hasMatch(String.fromCharCode(unit));

  static final RegExp _letters = RegExp(r'[\p{L}\p{N}]', unicode: true);
}
