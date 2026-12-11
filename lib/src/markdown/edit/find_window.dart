/// A few lines of a note read as one text, for a query that has a line break
/// in it (#1468).
library;

import 'package:niman/src/markdown/source_buffer.dart';

/// Lines `[first, last)` of a [SourceBuffer] joined into one string, a line
/// break being one `\n` whatever the line ends with in the note, with the way
/// back from a place in the string to an offset of the note.
///
/// The note itself is never joined: a query with no line break is read a
/// line at a time (#1047), and one that has a line break is read in windows
/// of a few lines, so a `\r\n` note is searched with `\n` as a `\n` one is.
final class FindWindow {
  /// The window over lines `[first, last)` of [buffer].
  factory of(SourceBuffer buffer, int first, int last) {
    final text = StringBuffer();
    final here = <int>[];
    final there = <int>[];
    var at = 0;
    var offset = buffer.offsetOfLine(first);
    for (var line = first; line < last; line++) {
      here.add(at);
      there.add(offset);
      final body = buffer.lineAt(line);
      final ends = buffer.terminatorAt(line).isNotEmpty;
      text.write(body);
      if (ends) text.write('\n');
      at += body.length + (ends ? 1 : 0);
      offset += body.length + buffer.terminatorAt(line).length;
    }
    here.add(at);
    there.add(offset);
    return FindWindow._(text.toString(), first, here, there);
  }

  const new _(this.text, this.first, this._here, this._there);

  /// The lines, joined.
  final String text;

  /// The note's line the window starts at.
  final int first;

  /// Where each line starts in [text], and where the window ends; and where
  /// each starts in the note.
  final List<int> _here;
  final List<int> _there;

  /// How many lines the window holds.
  int get lines => _here.length - 1;

  /// The line of the window (0 is [first]) that the place [at] of [text] is
  /// on.
  int lineAt(int at) {
    var low = 0;
    var high = lines - 1;
    while (low < high) {
      final middle = (low + high + 1) >> 1;
      if (_here[middle] <= at) {
        low = middle;
      } else {
        high = middle - 1;
      }
    }
    return low;
  }

  /// Where the place [at] of [text] is in the note: a line break, which is
  /// one character here, is the two of a `\r\n` there, so the place after it
  /// is the next line's start and the place at it is the end of the line's
  /// text.
  int noteOffset(int at) {
    if (at >= _here[lines]) return _there[lines];
    final line = lineAt(at);
    return _there[line] + (at - _here[line]);
  }

  /// Where the note's offset [offset] is in [text]: the way back from
  /// [noteOffset], for an offset that is no further in than the end of its
  /// line's text.
  int placeOf(int offset) {
    var low = 0;
    var high = lines - 1;
    while (low < high) {
      final middle = (low + high + 1) >> 1;
      if (_there[middle] <= offset) {
        low = middle;
      } else {
        high = middle - 1;
      }
    }
    final into = offset - _there[low];
    final room = _here[low + 1] - _here[low];
    return _here[low] + (into > room ? room : into);
  }

  /// Where line [line] of the window (0 is [first]) starts in the note.
  int noteStartOf(int line) => _there[line];
}
