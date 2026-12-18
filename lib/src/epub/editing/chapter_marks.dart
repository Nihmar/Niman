/// The words of a chapter that are not the book's (#1535), found as the
/// chapter is edited: each line of the text remembers the line of the
/// chapter as it was that it came from, and only the lines an edit touched
/// are compared again.
library;

import 'package:niman/src/epub/edit/chapter_align.dart';
import 'package:niman/src/epub/edit/chapter_align_markdown.dart';
import 'package:niman/src/epub/edit/chapter_diff.dart';
import 'package:niman/src/markdown/source_buffer.dart';
import 'package:niman/src/markdown/source_edit.dart';

/// What the words of a line are: a run of letters and digits, or one
/// punctuation mark. The marks that only format are not words.
final RegExp _word = RegExp(
  r'[\p{L}\p{N}]+|[^\s\p{L}\p{N}*_~`#>]',
  unicode: true,
);

/// The lines of a chapter's text compared with the chapter as it was.
final class ChapterMarks {
  /// Compares the lines of [buffer] with [original], the chapter's lines.
  /// [origin] says which original line each line of the buffer came from,
  /// -1 for a new one; by default the buffer is the original.
  new({required List<String> original, required this.buffer, List<int>? origin})
    : _original = original,
      _bySame = {
        for (var i = original.length - 1; i >= 0; i--)
          if (original[i].trim().isNotEmpty) original[i]: i,
      },
      _origin = origin ?? [for (var i = 0; i < buffer.lineCount; i++) i],
      _ranges = List<List<(int, int)>?>.generate(buffer.lineCount, (_) => null);

  /// Where each line of a text that was edited came from in [original]:
  /// what the alignment of the two says.
  static List<int> originsOf(String original, String edited) {
    final alignment = alignChapterMarkdown(original, edited);
    final lines = edited.replaceAll('\r\n', '\n').split('\n').length;
    final out = List<int>.filled(lines, -1);
    for (final entry in alignment.entries) {
      if (entry.newIndex < 0 || entry.oldIndex < 0) continue;
      if (entry.kind != AlignKind.kept && entry.kind != AlignKind.changed) {
        continue;
      }
      final before = alignment.oldBlocks[entry.oldIndex];
      final now = alignment.newBlocks[entry.newIndex];
      for (var i = 0; i <= now.lastLine - now.firstLine; i++) {
        if (now.firstLine + i >= lines) break;
        if (before.firstLine + i <= before.lastLine) {
          out[now.firstLine + i] = before.firstLine + i;
        }
      }
    }
    return out;
  }

  /// The text being edited.
  final SourceBuffer buffer;

  final List<String> _original;
  final Map<String, int> _bySame;
  final List<int> _origin;
  final List<List<(int, int)>?> _ranges;

  /// How many words of [line] differ from the chapter as it was: the ranges
  /// of the line, local to it.
  List<(int, int)> changedIn(int line) {
    if (line < 0 || line >= _ranges.length) return const [];
    return _ranges[line] ??= _compare(line);
  }

  /// Whether [line] is not one of the chapter's lines as it was: it has
  /// words, and they are written nowhere in the chapter as it was. The line
  /// of a changed word is one, and so is one that only lost words.
  bool isChangedLine(int line) {
    if (line < 0 || line >= buffer.lineCount) return false;
    final text = buffer.lineAt(line);
    return text.trim().isNotEmpty && !_bySame.containsKey(text);
  }

  /// The line of the chapter as it was that [line] came from: its own, or
  /// the nearest above it that came from one; 0 when none did.
  int originOf(int line) {
    for (var at = line.clamp(0, _origin.length - 1); at >= 0; at--) {
      if (_origin[at] >= 0) return _origin[at];
    }
    return 0;
  }

  /// The line that stands now where the line [origin] of the chapter as it
  /// was did: the one that came from it, or the last that came from one
  /// before it.
  int lineFrom(int origin) {
    var found = 0;
    for (var at = 0; at < _origin.length; at++) {
      if (_origin[at] == origin) return at;
      if (_origin[at] >= 0 && _origin[at] < origin) found = at;
    }
    return found;
  }

  /// Follows [edit], which replaced [SourceEdit.removedLines] lines from
  /// [SourceEdit.firstLine] by [SourceEdit.insertedLines].
  void edited(SourceEdit edit) {
    final first = edit.firstLine;
    final removed = edit.removedLines;
    final before = _origin.sublist(first, first + removed);
    final fresh = <int>[];
    for (var i = 0; i < edit.insertedLines; i++) {
      final text = buffer.lineAt(first + i);
      final same = _bySame[text];
      if (same != null) {
        fresh.add(same);
      } else if (i == 0 && before.isNotEmpty) {
        // The line the edit began on is the one it was.
        fresh.add(before.first);
      } else if (edit.insertedLines == removed && i < before.length) {
        fresh.add(before[i]);
      } else {
        fresh.add(-1);
      }
    }
    _origin.replaceRange(first, first + removed, fresh);
    _ranges.replaceRange(first, first + removed, [
      for (var i = 0; i < fresh.length; i++) null,
    ]);
  }

  List<(int, int)> _compare(int line) {
    final text = buffer.lineAt(line);
    if (text.trim().isEmpty || _bySame.containsKey(text)) return const [];
    final from = _origin[line];
    final now = [
      for (final match in _word.allMatches(text)) (match.start, match.end),
    ];
    if (now.isEmpty) return const [];
    final words = [for (final (s, e) in now) text.substring(s, e)];
    final kept = <int>{};
    if (from >= 0 && from < _original.length) {
      final was = [
        for (final match in _word.allMatches(_original[from])) match[0]!,
      ];
      final ids = <String, int>{};
      int id(String word) => ids.putIfAbsent(word, () => ids.length);
      for (final (_, j) in diffMatches(
        [for (final word in was) id(word)],
        [for (final word in words) id(word)],
      )) {
        kept.add(j);
      }
    }
    final out = <(int, int)>[];
    for (var i = 0; i < now.length; i++) {
      if (kept.contains(i)) continue;
      final (s, e) = now[i];
      // Neighbours that are both new read as one stretch.
      if (out.isNotEmpty &&
          !kept.contains(i - 1) &&
          text.substring(out.last.$2, s).trim().isEmpty) {
        out[out.length - 1] = (out.last.$1, e);
      } else {
        out.add((s, e));
      }
    }
    return out;
  }
}
