/// The lines of a chapter that cannot be edited, as the editor's guard
/// (#1535): a table with merged cells, a formula, or the whole chapter.
///
/// A locked block is guarded with the blank lines around it, so that no
/// edit can join it to the paragraph next to it. The guard follows the lines
/// as the text above them grows and shrinks.
library;

import 'package:niman/src/epub/edit/chapter_lock.dart';
import 'package:niman/src/markdown/edit/edit_guard.dart';
import 'package:niman/src/markdown/source_edit.dart';

/// A stretch of lines that may not be edited, and why.
typedef LockedStretch = ({int first, int last, ChapterLock lock});

/// The guard of one chapter's buffer.
final class LockedLines implements EditGuard {
  /// Guards the blocks [blocks] — their first and last lines and the
  /// reason each is locked — in a text whose line [isBlank] says is empty,
  /// [lineCount] lines long.
  new({
    required Iterable<LockedStretch> blocks,
    required bool Function(int line) isBlank,
    required int lineCount,
    this.onRefused,
    this.onApplied,
  }) : _blocks = [...blocks]..sort((a, b) => a.first.compareTo(b.first)) {
    _zones = [];
    for (final block in _blocks) {
      var first = block.first;
      var last = block.last;
      if (first > 0 && isBlank(first - 1)) first--;
      if (last + 1 < lineCount && isBlank(last + 1)) last++;
      if (_zones.isNotEmpty && first <= _zones.last.last + 1) {
        final before = _zones.removeLast();
        _zones.add((
          first: before.first,
          last: last > before.last ? last : before.last,
          lock: before.lock,
        ));
      } else {
        _zones.add((first: first, last: last, lock: block.lock));
      }
    }
  }

  /// A guard over a chapter none of which can be edited.
  factory whole({
    required int lineCount,
    required ChapterLock lock,
    void Function(ChapterLock lock)? onRefused,
  }) => LockedLines(
    blocks: [(first: 0, last: lineCount - 1, lock: lock)],
    isBlank: (_) => false,
    lineCount: lineCount,
    onRefused: onRefused,
  );

  /// Told why an edit was not made.
  void Function(ChapterLock lock)? onRefused;

  /// Told of every edit made, once the guard has followed its lines.
  void Function(SourceEdit edit)? onApplied;

  final List<LockedStretch> _blocks;
  late List<LockedStretch> _zones;

  /// The locked blocks, as the lines they stand on now.
  List<LockedStretch> get blocks => List.unmodifiable(_blocks);

  /// Whether nothing is locked.
  bool get isEmpty => _blocks.isEmpty;

  /// Why line [line] is locked, or null when it is free: the block's own
  /// lines, not the blank ones round it.
  ChapterLock? lockOf(int line) {
    final at = _blockAt(line);
    return at < 0 ? null : _blocks[at].lock;
  }

  /// Whether [line] is the first of its locked block.
  bool opensBlock(int line) {
    final at = _blockAt(line);
    return at >= 0 && _blocks[at].first == line;
  }

  int _blockAt(int line) {
    var low = 0;
    var high = _blocks.length - 1;
    while (low <= high) {
      final mid = (low + high) >> 1;
      final block = _blocks[mid];
      if (line < block.first) {
        high = mid - 1;
      } else if (line > block.last) {
        low = mid + 1;
      } else {
        return mid;
      }
    }
    return -1;
  }

  ChapterLock? _refusing;

  @override
  String? refusal(Iterable<(int, int)> spans) {
    for (final (first, last) in spans) {
      for (final zone in _zones) {
        if (zone.last < first) continue;
        if (zone.first > last) break;
        _refusing = zone.lock;
        return zone.lock.reason.name;
      }
    }
    return null;
  }

  @override
  void refused(String reason) {
    final lock = _refusing;
    if (lock != null) onRefused?.call(lock);
  }

  @override
  void applied(SourceEdit edit) {
    _follow(edit);
    onApplied?.call(edit);
  }

  void _follow(SourceEdit edit) {
    final delta = edit.lineDelta;
    if (delta == 0) return;
    final from = edit.firstUntouchedLine;
    LockedStretch shifted(LockedStretch s) {
      if (s.first < from) return s;
      return (first: s.first + delta, last: s.last + delta, lock: s.lock);
    }

    List<LockedStretch> moved(List<LockedStretch> stretches) => [
      for (final s in stretches) shifted(s),
    ];
    final blocks = moved(_blocks);
    _blocks
      ..clear()
      ..addAll(blocks);
    _zones = moved(_zones);
  }
}
