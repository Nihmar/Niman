/// What an edit does to a text, as a list of parts: keep so many units,
/// insert this, delete that.
///
/// It is what lets an edit made somewhere else enter an open note as an edit
/// rather than as a new text: two edits of the same text are moved past each
/// other ([TextOp.over]), so both land. The merge of a change on the disk into
/// unsaved text, the undo steps such a change moves under, and live editing
/// are all this one sum.
library;

import 'dart:math' as math;

import 'package:meta/meta.dart';
import 'package:niman/src/diff/line_diff.dart';

/// One part of a [TextOp].
@immutable
sealed class TextPart {
  const new();

  /// How many units it stands for.
  int get length;

  /// The part's units `[from, to)`.
  TextPart cut(int from, int to);
}

/// Text left as it is.
final class KeepPart extends TextPart {
  /// Keeps [length] units.
  const new(this.length);

  @override
  final int length;

  @override
  KeepPart cut(int from, int to) => KeepPart(to - from);
}

/// Text put in.
final class InsertPart extends TextPart {
  /// Inserts [text].
  const new(this.text);

  /// What is put in.
  final String text;

  @override
  int get length => text.length;

  @override
  InsertPart cut(int from, int to) => InsertPart(text.substring(from, to));
}

/// Text taken out. It carries the text, so the operation can be undone and a
/// text it was not made for is noticed.
final class DeletePart extends TextPart {
  /// Deletes [text].
  const new(this.text);

  /// What is taken out.
  final String text;

  @override
  int get length => text.length;

  @override
  DeletePart cut(int from, int to) => DeletePart(text.substring(from, to));
}

/// One replacement: at `at`, `removed` became `inserted`.
typedef TextChange = ({int at, String removed, String inserted});

/// An edit of a whole text. What follows the last part is kept.
///
/// Canonical: neighbours of a kind are one part, an insertion comes before the
/// deletion at the same place, and the last part is never a keep — so two
/// devices that work out the same edit hold the same parts.
@immutable
final class TextOp {
  const new _(this.parts);

  /// The edit made of [parts].
  factory of(Iterable<TextPart> parts) {
    final builder = _Builder();
    parts.forEach(builder.add);
    return builder.done();
  }

  /// The edit that replaces [removed] at [at] with [inserted].
  factory replace(int at, String removed, String inserted) =>
      TextOp.of([KeepPart(at), InsertPart(inserted), DeletePart(removed)]);

  /// Reads what [toJson] wrote; throws a [FormatException] on anything else.
  factory fromJson(Object? json) {
    if (json is! List) throw const FormatException('not an edit');
    return TextOp.of([
      for (final part in json)
        switch (part) {
          final int n when n > 0 => KeepPart(n),
          final String s => InsertPart(s),
          {'d': final String s} => DeletePart(s),
          _ => throw const FormatException('not a part of an edit'),
        },
    ]);
  }

  /// The edit that turns [before] into [after], by lines and, inside the
  /// lines that changed, by words.
  factory between(String before, String after) {
    final builder = _Builder();
    _diff(before, after, builder);
    return builder.done();
  }

  /// The edit that turns [before] into [after] a moment later: the one stretch
  /// they differ in, to the letter, since a word half typed is no other word.
  factory typed(String before, String after) {
    final most = before.length < after.length ? before.length : after.length;
    var head = 0;
    while (head < most && before.codeUnitAt(head) == after.codeUnitAt(head)) {
      head++;
    }
    // Neither end is between the halves of one character.
    if (head > 0 && before.codeUnitAt(head - 1) & 0xFC00 == 0xD800) head--;
    var tail = 0;
    while (tail < most - head &&
        before.codeUnitAt(before.length - 1 - tail) ==
            after.codeUnitAt(after.length - 1 - tail)) {
      tail++;
    }
    if (tail > 0 &&
        before.codeUnitAt(before.length - tail) & 0xFC00 == 0xDC00) {
      tail--;
    }
    final removed = before.substring(head, before.length - tail);
    final inserted = after.substring(head, after.length - tail);
    return (removed.isEmpty || inserted.isEmpty
            ? TextOp.replace(0, removed, inserted)
            : TextOp.between(removed, inserted))
        .shiftedBy(head);
  }

  /// The edit that does nothing.
  static const TextOp none = TextOp._([]);

  /// The parts, in order.
  final List<TextPart> parts;

  /// Whether it does nothing.
  bool get isEmpty => parts.isEmpty;

  /// As JSON: a number keeps, a string inserts, `{"d": …}` deletes.
  List<Object> toJson() => [
    for (final part in parts)
      switch (part) {
        KeepPart(:final length) => length,
        InsertPart(:final text) => text,
        DeletePart(:final text) => {'d': text},
      },
  ];

  /// [text] after the edit; throws a [StateError] when it is not the text the
  /// edit was made for.
  String apply(String text) {
    final out = StringBuffer();
    var at = 0;
    for (final part in parts) {
      switch (part) {
        case KeepPart(:final length):
          if (at + length > text.length) throw StateError('edit past the end');
          out.write(text.substring(at, at + length));
          at += length;
        case InsertPart(text: final inserted):
          out.write(inserted);
        case DeletePart(text: final removed):
          if (!text.startsWith(removed, at)) {
            throw StateError('not the text the edit was made for');
          }
          at += removed.length;
      }
    }
    out.write(text.substring(at));
    return out.toString();
  }

  /// The replacements it is made of, each at its place in the text as the ones
  /// before it left it: made in order, they are the edit.
  Iterable<TextChange> get changes sync* {
    var at = 0;
    var inserted = '';
    for (final part in parts) {
      switch (part) {
        case KeepPart(:final length):
          if (inserted.isNotEmpty) {
            yield (at: at, removed: '', inserted: inserted);
          }
          at += inserted.length + length;
          inserted = '';
        case InsertPart(:final text):
          inserted = text;
        case DeletePart(:final text):
          yield (at: at, removed: text, inserted: inserted);
          at += inserted.length;
          inserted = '';
      }
    }
    if (inserted.isNotEmpty) yield (at: at, removed: '', inserted: inserted);
  }

  /// The edit that takes this one back.
  TextOp get inverse => TextOp.of([
    for (final part in parts)
      switch (part) {
        KeepPart() => part,
        InsertPart(:final text) => DeletePart(text),
        DeletePart(:final text) => InsertPart(text),
      },
  ]);

  /// The first and the last offset it touches, in the text before it; null
  /// when it does nothing.
  (int, int)? get reach {
    if (parts.isEmpty) return null;
    var end = 0;
    for (final part in parts) {
      if (part is! InsertPart) end += part.length;
    }
    final first = parts.first;
    return (first is KeepPart ? first.length : 0, end);
  }

  /// The same edit [by] units further on.
  TextOp shiftedBy(int by) {
    if (by == 0 || parts.isEmpty) return this;
    final first = parts.first;
    final keep = first is KeepPart ? first.length : 0;
    return TextOp.of([
      KeepPart(keep + by),
      ...parts.skip(first is KeepPart ? 1 : 0),
    ]);
  }

  /// This edit as it is after [other], both made on the same text.
  ///
  /// Where both insert at one place, text put before a word comes before the
  /// word's replacement; otherwise the one that is [first] comes first. The
  /// two sides must say opposite things, and then
  /// `other then this.over(other)` is `this then other.over(this)`.
  TextOp over(TextOp other, {required bool first}) {
    final out = _Builder();
    final mine = _Reader(parts);
    final theirs = _Reader(other.parts);
    while (mine.current != null) {
      final a = mine.current!;
      final b = theirs.current;
      final before = mine.replaces == theirs.replaces ? first : theirs.replaces;
      if (b is InsertPart && !(a is InsertPart && before)) {
        out.add(KeepPart(b.length));
        theirs.take(b.length);
        continue;
      }
      if (a is InsertPart) {
        out.add(a);
        mine.take(a.length);
        continue;
      }
      final n = b == null ? a.length : math.min(a.length, b.length);
      final part = mine.take(n);
      if (b != null) theirs.take(n);
      if (b is! DeletePart) out.add(part);
    }
    return out.done();
  }

  /// This edit followed by [next], as one.
  TextOp then(TextOp next) {
    final out = _Builder();
    final first = _Reader(parts);
    final second = _Reader(next.parts);
    while (first.current != null || second.current != null) {
      final a = first.current;
      final b = second.current;
      if (a is DeletePart) {
        out.add(first.take(a.length));
        continue;
      }
      if (b is InsertPart) {
        out.add(second.take(b.length));
        continue;
      }
      final n = a == null
          ? b!.length
          : b == null
          ? a.length
          : math.min(a.length, b.length);
      final left = a == null ? KeepPart(n) : first.take(n);
      final right = b == null ? KeepPart(n) : second.take(n);
      if (right is DeletePart) {
        // Text the first put in and the second took out was never there.
        if (left is! InsertPart) out.add(right);
      } else {
        out.add(left);
      }
    }
    return out.done();
  }

  /// Where [offset] of the text before the edit is after it. Text inserted
  /// exactly there goes after it, or before it when [pushed].
  int map(int offset, {bool pushed = false}) {
    var before = 0;
    var after = 0;
    for (final part in parts) {
      if (before > offset) break;
      switch (part) {
        case KeepPart(:final length):
          if (before + length > offset) return after + offset - before;
          before += length;
          after += length;
        case InsertPart(:final length):
          if (before == offset && !pushed) return after;
          after += length;
        case DeletePart(:final length):
          if (before + length > offset) return after;
          before += length;
      }
    }
    return after + math.max(0, offset - before);
  }

  /// What this edit and [other], both made on the same text, make together —
  /// this one moved past the other — or null when they changed the same words
  /// differently, or inserted at one place text that is not whole lines: one
  /// of the two would land inside the other.
  ///
  /// What both did alike is done once.
  TextOp? mergedOver(TextOp other) {
    final theirs = other._spans.toList();
    final kept = <TextPart>[];
    var at = 0;
    for (final mine in _spans) {
      if (theirs.contains(mine)) continue;
      for (final span in theirs) {
        if (mine.start < span.end && span.start < mine.end) {
          // Text both took out is simply gone.
          if (mine.inserted.isEmpty && span.inserted.isEmpty) continue;
          return null;
        }
        final here =
            mine.start == mine.end &&
            span.start == span.end &&
            mine.start == span.start;
        if (here &&
            !(_wholeLines(mine.inserted) && _wholeLines(span.inserted))) {
          return null;
        }
      }
      kept
        ..add(KeepPart(mine.start - at))
        ..add(InsertPart(mine.inserted))
        ..add(DeletePart(mine.removed));
      at = mine.end;
    }
    return TextOp.of(kept).over(other, first: false);
  }

  static bool _wholeLines(String text) =>
      text.endsWith('\n') || text.startsWith('\n');

  /// What it changes, in the offsets of the text before it.
  Iterable<({int start, int end, String removed, String inserted})>
  get _spans sync* {
    var shift = 0;
    for (final change in changes) {
      final start = change.at - shift;
      yield (
        start: start,
        end: start + change.removed.length,
        removed: change.removed,
        inserted: change.inserted,
      );
      shift += change.inserted.length - change.removed.length;
    }
  }

  @override
  bool operator ==(Object other) =>
      other is TextOp && '${other.toJson()}' == '${toJson()}';

  @override
  int get hashCode => '${toJson()}'.hashCode;

  @override
  String toString() => 'TextOp${toJson()}';

  /// How many units of a changed stretch are still compared word by word.
  static const int _wordsUpTo = 20000;

  /// How many edits a comparison looks for before it takes the stretch whole:
  /// the search is quadratic in them.
  static const int _maxEdits = 600;

  static final RegExp _word = RegExp(
    r'[\p{L}\p{N}\p{M}_]+|.',
    unicode: true,
    dotAll: true,
  );

  static void _diff(String before, String after, _Builder out) {
    final a = _lines(before);
    final b = _lines(after);
    _script(a, b, out, (removed, inserted) {
      if (removed.isEmpty ||
          inserted.isEmpty ||
          removed.length + inserted.length > _wordsUpTo) {
        out
          ..add(InsertPart(inserted))
          ..add(DeletePart(removed));
        return;
      }
      _script(
        [for (final m in _word.allMatches(removed)) m[0]!],
        [for (final m in _word.allMatches(inserted)) m[0]!],
        out,
        (removed, inserted) => out
          ..add(InsertPart(inserted))
          ..add(DeletePart(removed)),
      );
    });
  }

  /// Compares [a] and [b] and hands each stretch that differs to [changed];
  /// what is the same is kept in [out].
  static void _script(
    List<String> a,
    List<String> b,
    _Builder out,
    void Function(String removed, String inserted) changed,
  ) {
    var head = 0;
    while (head < a.length && head < b.length && a[head] == b[head]) {
      out.add(KeepPart(a[head].length));
      head++;
    }
    var tail = 0;
    while (tail < a.length - head &&
        tail < b.length - head &&
        a[a.length - 1 - tail] == b[b.length - 1 - tail]) {
      tail++;
    }
    final midA = a.sublist(head, a.length - tail);
    final midB = b.sublist(head, b.length - tail);
    final removed = StringBuffer();
    final inserted = StringBuffer();
    void flush() {
      if (removed.isEmpty && inserted.isEmpty) return;
      changed('$removed', '$inserted');
      removed.clear();
      inserted.clear();
    }

    var i = 0;
    var j = 0;
    for (final kind in editScript(midA, midB, _maxEdits)) {
      switch (kind) {
        case DiffKind.same:
          flush();
          out.add(KeepPart(midA[i].length));
          i++;
          j++;
        case DiffKind.removed:
          removed.write(midA[i++]);
        case DiffKind.added:
          inserted.write(midB[j++]);
      }
    }
    flush();
    for (var t = a.length - tail; t < a.length; t++) {
      out.add(KeepPart(a[t].length));
    }
  }

  /// [text] in lines, each with its break.
  static List<String> _lines(String text) {
    final lines = <String>[];
    var from = 0;
    while (from < text.length) {
      final at = text.indexOf('\n', from);
      final to = at < 0 ? text.length : at + 1;
      lines.add(text.substring(from, to));
      from = to;
    }
    return lines;
  }
}

/// Puts parts together in the canonical form.
final class _Builder {
  final List<TextPart> _parts = [];
  int _keep = 0;
  final StringBuffer _inserted = StringBuffer();
  final StringBuffer _deleted = StringBuffer();

  void add(TextPart part) {
    if (part.length == 0) return;
    switch (part) {
      case KeepPart(:final length):
        _flushChange();
        _keep += length;
      case InsertPart(:final text):
        _inserted.write(text);
      case DeletePart(:final text):
        _deleted.write(text);
    }
  }

  void _flushChange() {
    if (_inserted.isEmpty && _deleted.isEmpty) return;
    if (_keep > 0) _parts.add(KeepPart(_keep));
    _keep = 0;
    if (_inserted.isNotEmpty) _parts.add(InsertPart('$_inserted'));
    if (_deleted.isNotEmpty) _parts.add(DeletePart('$_deleted'));
    _inserted.clear();
    _deleted.clear();
  }

  TextOp done() {
    _flushChange();
    return TextOp._(List.unmodifiable(_parts));
  }
}

/// Walks parts, taking a piece at a time.
final class _Reader {
  new(this._parts);

  final List<TextPart> _parts;
  int _index = 0;
  int _taken = 0;

  /// What is left of the part it stands in, or null at the end.
  TextPart? get current {
    if (_index >= _parts.length) return null;
    final part = _parts[_index];
    return _taken == 0 ? part : part.cut(_taken, part.length);
  }

  /// Whether the insertion it stands in is half of a replacement.
  bool get replaces =>
      _index + 1 < _parts.length && _parts[_index + 1] is DeletePart;

  TextPart take(int n) {
    final part = _parts[_index];
    final piece = part.cut(_taken, _taken + n);
    _taken += n;
    if (_taken == part.length) {
      _index++;
      _taken = 0;
    }
    return piece;
  }
}
