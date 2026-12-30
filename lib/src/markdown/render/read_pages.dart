/// The read view a page at a time, as a book is turned: where the page that
/// starts at an offset ends, and where the one after it and the one before it
/// start.
///
/// The view stays the scroll view it is — its blocks placed by the height map,
/// its places, its selection — and only stops being scrolled by hand: a page
/// is the offset it starts at, and the sliver draws from there to the last
/// line that fits ([ReadPages.endOf]). So a page costs what is on screen, on a
/// text of any length, and there is no count of the pages: counting them
/// would lay the whole book out.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:niman/src/markdown/block.dart';
import 'package:niman/src/markdown/render/ink_spans.dart';
import 'package:niman/src/markdown/render/markdown_blocks_sliver.dart';
import 'package:niman/src/markdown/render/prose_span.dart';
import 'package:niman/src/markdown/render/read_entries.dart';

/// A line, or a picture, drawn: where, in the text's own offsets, and in which
/// block.
typedef _Ink = ({double top, double bottom, int index});

/// Where a page starts: how far into which block.
typedef _Start = ({int index, double into});

/// The pages of one read view, owned by who turns them.
final class ReadPages {
  /// Pages where each of [openings], source lines in order, starts a new one:
  /// a book's chapters.
  new({this.openings = const []});

  /// The pages facing [left]'s on their right.
  new facing(ReadPages left) : openings = left.openings, _left = left {
    _filled.value = false;
  }

  /// The lines that start a page of their own.
  List<int> openings;

  /// The page these face, whose next page they show: they start where it ends,
  /// and are turned with it.
  ReadPages? _left;

  /// The page on the right of these, when two are shown side by side.
  ReadPages? get right => _right;
  ReadPages? _right;
  set right(ReadPages? value) {
    if (identical(value, _right)) return;
    _right = value;
    // Shown on: turned by one, or by two.
    _turned.clear();
  }

  /// Whether there is a page to show: none on the right of a book's last.
  ValueListenable<bool> get filled => _filled;
  final ValueNotifier<bool> _filled = ValueNotifier(true);

  /// How much is laid out above and below the page, in heights of it: the page
  /// before and the one after, and the blank lines between.
  double get cached => _right == null ? 1.5 : 2.5;

  /// Less than this is no distance: the sum of the heights above an offset is
  /// not exact to the last digit.
  static const double _hair = 0.5;

  ReadEntries? _entries;
  ScrollController? _scroll;

  /// What draws the blocks, set by itself.
  RenderSliverMarkdownBlocks? sliver;

  /// The pages turned forward from, by block and how far into it, so that
  /// turning back shows them as they were.
  final List<_Start> _turned = [];

  /// Where the last turn started from, for it to be taken back.
  ({_Start start, List<_Start> turned})? _undo;

  /// What is drawn of the blocks laid out, in order; null until it is asked
  /// after a layout.
  List<_Ink>? _ink;
  bool _settling = false;

  /// The view shows [entries], moved by [scroll].
  void attach(ReadEntries entries, ScrollController scroll) {
    _entries = entries;
    _scroll = scroll;
  }

  /// [drawer] draws the blocks no more.
  void dropped(RenderSliverMarkdownBlocks drawer) {
    if (identical(drawer, sliver)) sliver = null;
  }

  /// The blocks were laid out: what they draw is read again, and once the
  /// frame is over the page starts at a line of theirs, should its own have
  /// moved.
  void laidOut() {
    _ink = null;
    if (_settling) return;
    _settling = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _settling = false;
      final scroll = _scroll;
      if (sliver == null || scroll == null || !scroll.hasClients) return;
      if (_left case final left?) {
        left._turnRight();
        return;
      }
      final start = scroll.position.pixels;
      final placed = place(start);
      if ((placed - start).abs() > _hair) scroll.jumpTo(placed);
      _turnRight();
    });
  }

  /// Shows the next page on the right, from the very line it starts at: the two
  /// views draw the same blocks, each with a height map of its own.
  void _turnRight() {
    final right = _right;
    final start = this.start;
    if (right == null || start == null) return;
    final next = nextOf(start);
    right._filled.value = next != null;
    final scroll = right._scroll;
    if (next == null || right.start == null || scroll == null) return;
    final (:index, :into) = _startOf(next);
    final to = right._entries!.heights!.offsetOf(index) + into;
    if ((scroll.position.pixels - to).abs() > _hair) scroll.jumpTo(to);
  }

  _Start _startOf(double offset) {
    final heights = _entries!.heights!;
    final index = heights.indexAt(offset + _hair) ?? 0;
    return (index: index, into: offset - heights.offsetOf(index));
  }

  /// Where the page on screen starts; null while there is none.
  double? get start {
    final scroll = _scroll;
    return _ready && scroll != null && scroll.hasClients
        ? scroll.position.pixels
        : null;
  }

  /// Whether the last page is on screen.
  bool get atEnd => switch (start) {
    final start? => after(start) == null,
    null => false,
  };

  /// Where the page shown after the ones from [start] starts: past both of two
  /// side by side; null when there is none.
  double? after(double start) {
    final next = nextOf(start);
    return next == null || _right == null ? next : nextOf(next);
  }

  /// Where what is shown from [start] ends: the last page of it.
  double shownTo(double start) =>
      endOf(_right == null ? start : nextOf(start) ?? start);

  /// Goes to the next page, or to the one before when [forward] is false;
  /// false where there is none.
  bool turn({required bool forward}) {
    final start = this.start;
    if (start == null) return false;
    final turned = [..._turned];
    final to = forward ? after(start) : _back(start);
    if (to == null) return false;
    final from = _startOf(start);
    _undo = (start: from, turned: turned);
    if (forward) _turned.add(from);
    _scroll!.jumpTo(to);
    _turnRight();
    return true;
  }

  /// Takes the last turn back: a page dragged, and let go of before it turned.
  void takeBack() {
    final left = _undo;
    _undo = null;
    if (left == null || start == null) return;
    _turned
      ..clear()
      ..addAll(left.turned);
    final (:index, :into) = left.start;
    _scroll!.jumpTo(_entries!.heights!.offsetOf(index) + into);
    _turnRight();
  }

  /// The page turned forward from to the one at [start], as it was, or the
  /// one that ends there.
  double? _back(double start) {
    if (_turned.isNotEmpty) {
      final (:index, :into) = _turned.removeLast();
      final heights = _entries!.heights!;
      if (index < heights.length) {
        final was = heights.offsetOf(index) + into;
        final next = was < start - _hair && was > start - cached * _height
            ? after(was)
            : null;
        if (next != null && (next - start).abs() <= _hair) return was;
      }
      // Another place, or another setting, since: no page of then is one now.
      _turned.clear();
    }
    final before = beforeOf(start);
    return before == null || _right == null
        ? before
        : beforeOf(before) ?? before;
  }

  bool get _ready =>
      (sliver?.attached ?? false) &&
      sliver!.firstChild != null &&
      _entries?.heights != null;

  double get _height => sliver!.constraints.viewportMainAxisExtent;

  /// Where the character [at] of block [index], counted as it is read, is
  /// drawn; null while the block is not laid out.
  double? topOf(int index, int at) {
    if (!_ready) return null;
    final sliver = this.sliver!;
    for (
      var child = sliver.firstChild;
      child != null;
      child = sliver.childAfter(child)
    ) {
      if (sliver.indexOf(child) != index) continue;
      final offset = sliver.childScrollOffset(child)!;
      var before = 0;
      for (final prose in DrawnProse.under(child)) {
        if (at < before + prose.length) {
          final box = prose.paragraph
              .getBoxesForSelection(prose.laidOut(at - before, at - before + 1))
              .firstOrNull;
          if (box == null) break;
          return offset +
              MatrixUtils.transformPoint(
                prose.paragraph.getTransformTo(child),
                Offset(box.left, box.top),
              ).dy;
        }
        before += prose.length;
      }
      return offset;
    }
    return null;
  }

  /// Whether the line at [top] is on the page on screen.
  bool shows(double top) => switch (start) {
    final start? => top >= start - _hair && top < shownTo(start) - _hair,
    null => false,
  };

  /// Where the page starting at [start] ends: under the last line that fits
  /// whole, before a chapter that opens a page of its own, and not under a
  /// heading whose text would be on the next.
  double endOf(double start) {
    if (!_ready) return double.infinity;
    var end = start + _height;
    var opening = false;
    for (final (:index, :offset) in _laid) {
      if (offset <= start + _hair) continue;
      if (offset >= end) break;
      if (_opens(index)) {
        end = offset;
        opening = true;
        break;
      }
    }
    final ink = _drawn;
    var last = ink.lastIndexWhere((line) => line.top < end - _hair);
    if (last < 0 || ink[last].bottom <= start + _hair) return end;
    if (ink[last].bottom > end + _hair) {
      // Taller than the page itself, it has nowhere to end but here.
      if (ink[last].top <= start + _hair) return end;
      end = ink[last].top;
      last--;
    }
    if (opening || last == ink.length - 1) return end;
    final blocks = _entries!.blocks;
    while (last >= 0 && blocks[ink[last].index].kind == BlockKind.heading) {
      final top = _entries!.heights!.offsetOf(ink[last].index);
      if (top <= start + _hair) break;
      end = top;
      last = ink.lastIndexWhere((line) => line.top < end - _hair);
    }
    return end;
  }

  /// Where the page after the one starting at [start] starts; null when that
  /// is the last.
  double? nextOf(double start) {
    final end = endOf(start);
    for (final line in _drawn) {
      if (line.bottom <= end + _hair) continue;
      return line.top < end - _hair ? end : _startAt(line, end);
    }
    return null;
  }

  /// Where the page that ends at [start] starts, or null at the text's own
  /// start: as high as a page goes, or where the chapter opens.
  double? beforeOf(double start) {
    if (start <= _hair) return null;
    final from = math.max<double>(0, start - _height);
    double? opened;
    for (final (:index, :offset) in _laid) {
      if (offset >= start - _hair) break;
      if (offset >= from - _hair && _opens(index)) opened = offset;
    }
    if (opened != null) return opened;
    if (from == 0) return 0;
    for (final line in _drawn) {
      if (line.top >= start - _hair) break;
      if (line.top >= from - _hair) return _startAt(line, from);
    }
    return from;
  }

  /// The start of the page that shows what is at [offset]: the top of the line
  /// there, of the next where there is none, or of the last page past the
  /// text's end. [offset] itself where nothing is laid out yet.
  double place(double offset) {
    if (offset <= _hair || !_ready) return offset;
    for (final line in _drawn) {
      if (line.bottom <= offset + _hair) continue;
      if (line.top >= offset - _hair) {
        return _covers(offset) ? _startAt(line, offset) : offset;
      }
      return line.bottom - line.top > _height ? offset : line.top;
    }
    final last = sliver!.lastChild!;
    final count = _entries!.heights!.length;
    if (_drawn.isEmpty || sliver!.indexOf(last) != count - 1) return offset;
    return beforeOf(_drawn.last.bottom) ?? 0;
  }

  /// Whether the blocks laid out reach up to [offset].
  bool _covers(double offset) =>
      sliver!.childScrollOffset(sliver!.firstChild!)! <= offset + _hair;

  /// The start of a page whose first line is [line], not above [from]: the top
  /// of its block, when the block starts there too, as a link to it lands.
  double _startAt(_Ink line, double from) {
    final top = _entries!.heights!.offsetOf(line.index);
    return top >= from - _hair ? top : line.top;
  }

  /// Whether block [index] starts a page of its own.
  bool _opens(int index) {
    final block = _entries!.blocks[index];
    var low = 0;
    var high = openings.length;
    while (low < high) {
      final mid = (low + high) >> 1;
      openings[mid] < block.startLine ? low = mid + 1 : high = mid;
    }
    return low < openings.length && openings[low] < block.endLine;
  }

  /// The blocks laid out, and where each starts.
  Iterable<({int index, double offset})> get _laid sync* {
    final sliver = this.sliver!;
    for (
      var child = sliver.firstChild;
      child != null;
      child = sliver.childAfter(child)
    ) {
      yield (
        index: sliver.indexOf(child),
        offset: sliver.childScrollOffset(child)!,
      );
    }
  }

  List<_Ink> get _drawn => _ink ??= _read();

  List<_Ink> _read() {
    final sliver = this.sliver!;
    final blocks = _entries!.blocks;
    final ink = <_Ink>[];
    for (
      var child = sliver.firstChild;
      child != null;
      child = sliver.childAfter(child)
    ) {
      final index = sliver.indexOf(child);
      if (blocks[index].kind == BlockKind.blank) continue;
      final offset = sliver.childScrollOffset(child)!;
      final spans =
          inkSpansOf(child).where((span) => span.$2 - span.$1 > _hair).toList()
            ..sort((a, b) => a.$1.compareTo(b.$1));
      final first = ink.length;
      for (final (top, bottom) in spans) {
        // What is drawn side by side is one line: a word in bold, a row's
        // cells. Two lines that only touch are two.
        if (ink.length > first && offset + top < ink.last.bottom - _hair) {
          final line = ink.last;
          ink.last = (
            top: line.top,
            bottom: math.max(line.bottom, offset + bottom),
            index: index,
          );
        } else {
          ink.add((top: offset + top, bottom: offset + bottom, index: index));
        }
      }
    }
    return ink;
  }
}
