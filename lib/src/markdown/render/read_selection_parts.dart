/// What a selection of the read view says, block by block.
library;

import 'dart:ui';

import 'package:niman/src/markdown/render/read_selection_blocks.dart';
import 'package:niman/src/markdown/render/read_selection_edge.dart';

/// Where a selection of the read view is: `line`, the first line of the
/// block it starts in; `start`, its first character in that block's text;
/// `end`, one past its last there, or null when it runs on into later
/// blocks; the `text` selected; and `anchor`, where it is on screen (in the
/// window's coordinates), for a panel that opens beside it: the selection's
/// own box when its menu knows it, else where the pointer last was, null
/// when neither is known.
typedef ReadSelection = ({
  int line,
  int start,
  int? end,
  String text,
  Rect? anchor,
});

/// What is selected of a block that is drawn: its characters there, and —
/// for one with an edge of the selection inside it — their text.
typedef ReadSelectedPart = ({int start, int end, String text});

/// A selection as it was when it was asked for: the blocks between its two
/// edges, those no frame has built read from the note.
///
/// Nothing is read until its text is wanted: a menu that opens over a long
/// chapter costs nothing.
final class ReadSelectionParts {
  /// The [blocks] from [low] to [high], of which [drawn] are on screen, by
  /// their line.
  new({
    required this.blocks,
    required this.low,
    required this.high,
    required this.drawn,
    required this.anchor,
  });

  /// All there is to select.
  final ReadSelectionBlocks blocks;

  /// Where it starts, whichever way it was made.
  final ReadSelectionEdge low;

  /// Where it ends.
  final ReadSelectionEdge high;

  /// What the blocks on screen have of it.
  final Map<int, ReadSelectedPart> drawn;

  /// Where it is on screen.
  final Rect? anchor;

  /// How long the reading of its text goes on before a frame has its turn.
  static const Duration _slice = Duration(milliseconds: 4);

  String? _text;

  /// The text selected, read now.
  String get text =>
      _text ??= [for (final part in _parts()) part.text].join('\n');

  /// The text selected, read a few milliseconds at a time: a book that is
  /// one chapter from its first page to its last is a long one.
  Future<String> gather() async {
    final known = _text;
    if (known != null) return known;
    final read = <String>[];
    final clock = Stopwatch()..start();
    for (final part in _parts()) {
      read.add(part.text);
      if (clock.elapsed < _slice) continue;
      await Future<void>.delayed(Duration.zero);
      clock.reset();
    }
    return _text = read.join('\n');
  }

  /// The blocks with some text selected in them, in order.
  Iterable<({int line, String text})> _parts() sync* {
    for (var i = blocks.from(low.line); i < blocks.length; i++) {
      final line = blocks.lineOf(i);
      final fromLow = low.placeOf(line);
      final fromHigh = high.placeOf(line);
      if (fromHigh > 0) return;
      if (fromLow < 0) continue;
      final text = fromLow == 0 || fromHigh == 0
          ? drawn[line]?.text ?? ''
          : blocks.textOf(i);
      if (text.isNotEmpty) yield (line: line, text: text);
    }
  }

  /// Where the selection is in the note; null for one with no word in it, or
  /// among the footnotes, which are not where they are drawn.
  ReadSelection? get selection {
    final parts = _parts().take(2).toList();
    if (parts.isEmpty || text.trim().isEmpty) return null;
    final line = parts.first.line;
    if (line >= blocks.end) return null;
    final part = drawn[line];
    return (
      line: line,
      start: part?.start ?? 0,
      end: parts.length == 1 ? part?.end : null,
      text: text,
      anchor: anchor,
    );
  }
}
