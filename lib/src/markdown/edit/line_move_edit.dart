import 'package:niman/src/markdown/edit/line_edit.dart';
import 'package:niman/src/markdown/edit/selection_model.dart';
import 'package:niman/src/markdown/source_buffer.dart';

/// The edit that moves the lines [selection] touches one place up (or down) in
/// [buffer], past the line above (below) them, or null at the end of the note.
///
/// A line is the unit, and a folded heading is its section: the lines of a
/// heading that is folded go with it, and a heading that is folded above or
/// below them is passed whole, hidden lines and all ([folded]). A selection
/// that ends at the start of a line does not take that line along, and its
/// ends stay where they were on the moved lines.
///
/// The line endings stay where they were *in the note*, not with the lines:
/// the last line of a note that does not end with a break is still the last
/// one afterwards, and a note with mixed endings keeps each break where it
/// was. Only the two blocks swapped are read.
LineEdit? moveLinesEdit(
  SourceBuffer buffer,
  SelectionModel selection, {
  required bool up,
  FoldedLines? folded,
}) {
  final at = selection.clampTo(buffer.length);
  final touched = touchedWithFolds(buffer, at, folded);
  final int upperFirst;
  final int upperLast;
  final int lowerFirst;
  final int lowerLast;
  if (up) {
    if (touched.first == 0) return null;
    final hidden = folded?.call(touched.first - 1);
    upperFirst = hidden == null ? touched.first - 1 : hidden.start - 1;
    upperLast = touched.first - 1;
    lowerFirst = touched.first;
    lowerLast = touched.last;
  } else {
    if (touched.last + 1 >= buffer.lineCount) return null;
    upperFirst = touched.first;
    upperLast = touched.last;
    lowerFirst = touched.last + 1;
    lowerLast = sectionEnd(buffer, lowerFirst, folded);
  }
  final upperCount = upperLast - upperFirst + 1;
  final lowerCount = lowerLast - lowerFirst + 1;
  final total = upperCount + lowerCount;
  final lines = <String>[
    for (var line = upperFirst; line <= lowerLast; line++) buffer.lineAt(line),
  ];
  final breaks = <String>[
    for (var line = upperFirst; line <= lowerLast; line++)
      buffer.terminatorAt(line),
  ];
  // The lower block first, then the upper one, in the places the note's own
  // line breaks hold.
  final order = <int>[
    for (var index = upperCount; index < total; index++) index,
    for (var index = 0; index < upperCount; index++) index,
  ];
  final start = buffer.offsetOfLine(upperFirst);
  final starts = <int>[start];
  final text = StringBuffer();
  for (var slot = 0; slot < total; slot++) {
    final line = lines[order[slot]];
    text.write(line);
    if (slot < total - 1) text.write(breaks[slot]);
    starts.add(starts[slot] + line.length + breaks[slot].length);
  }
  // Where a line of the block that moved stands afterwards.
  int slotOf(int line) {
    final index = line - upperFirst;
    return index < upperCount ? index + lowerCount : index - upperCount;
  }

  int place(int offset) {
    final line = buffer.lineOf(offset);
    // The selection's end at the start of the line below the block: it
    // follows the block's own end, line break included.
    if (line > touched.last) return starts[slotOf(touched.last) + 1];
    final slot = slotOf(line);
    final column = offset - buffer.offsetOfLine(line);
    final length = lines[order[slot]].length;
    return starts[slot] + (column < length ? column : length);
  }

  return lineReplacement(
    buffer,
    start: start,
    end: buffer.offsetOfLine(lowerLast) + buffer.lineLengthAt(lowerLast),
    text: text.toString(),
    selection: SelectionModel(
      anchor: place(at.anchor),
      extent: place(at.extent),
    ),
    carried: <LineCarry>[
      (from: lowerFirst, count: lowerCount, to: upperFirst),
      (from: upperFirst, count: upperCount, to: upperFirst + lowerCount),
    ],
  );
}

/// The edit that copies the lines [selection] touches above them (or below
/// them, [up] false), the selection going to the copy that is not the
/// original's place: the upper one for a copy up and the lower one for a copy
/// down, so a second press goes on from where the first one left it.
///
/// A folded heading is copied with its section ([folded]); the copy is
/// folded as the original is.
LineEdit duplicateLinesEdit(
  SourceBuffer buffer,
  SelectionModel selection, {
  required bool up,
  FoldedLines? folded,
}) {
  final at = selection.clampTo(buffer.length);
  final touched = touchedWithFolds(buffer, at, folded);
  final first = buffer.offsetOfLine(touched.first);
  final last = buffer.offsetOfLine(touched.last);
  final lastEnd = last + buffer.lineLengthAt(touched.last);
  final block = buffer.substring(first, lastEnd);
  final ending = buffer.terminatorAt(touched.last);
  final eol = ending.isEmpty ? buffer.eol : ending;
  final count = touched.last - touched.first + 1;
  if (up) {
    // The original goes down, below the copy; the selection stays where the
    // lines were, now on the copy.
    return LineEdit(
      start: first,
      end: first,
      text: '$block$eol',
      selection: at,
      carried: <LineCarry>[
        (from: touched.first, count: count, to: touched.first + count),
        (from: touched.first, count: count, to: touched.first),
      ],
    );
  }
  final shift = lastEnd + eol.length - first;
  return LineEdit(
    start: lastEnd,
    end: lastEnd,
    text: '$eol$block',
    selection: SelectionModel(
      anchor: at.anchor + shift,
      extent: at.extent + shift,
    ),
    carried: <LineCarry>[
      (from: touched.first, count: count, to: touched.first),
      (from: touched.first, count: count, to: touched.last + 1),
    ],
  );
}
