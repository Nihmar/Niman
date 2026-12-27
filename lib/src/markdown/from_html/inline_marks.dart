/// The marks the inline writer puts where a page's formatting begins and
/// ends, and their Markdown once the whole run is known: two of a kind that
/// touch are one, and what stands at the start of a line is seen there.
library;

import 'package:niman/src/markdown/text_escape.dart';

/// A formatting whose marker in Markdown is a run of characters, which two
/// markers side by side would make a longer run of: `**a****b**` is no
/// strong text.
enum InlineMark {
  /// `*a*`
  emphasis('*', '\uFDD0', '\uFDD1'),

  /// `**a**`
  strong('**', '\uFDD2', '\uFDD3'),

  /// `~~a~~`
  strike('~~', '\uFDD4', '\uFDD5'),

  /// `==a==`
  highlight('==', '\uFDD6', '\uFDD7'),

  /// `` `a` ``; what is between its marks is the code itself.
  code('`', '\uFDD8', '\uFDD9');

  new(this.syntax, this.open, this.close);

  /// Its Markdown.
  final String syntax;

  /// Stands for the marker that opens it: a noncharacter, which no page's
  /// text has.
  final String open;

  /// Stands for the marker that closes it.
  final String close;
}

/// Reads a run of inline content written with [InlineMark]s.
abstract final class InlineMarks {
  /// Stands for a hard line break.
  static const String lineBreak = '\uFDDA';

  /// Stands for a `<br>` that ends a paragraph.
  static const String split = '\uFDDB';

  /// [text], from the page, with nothing in it that would read as a mark.
  static String clean(String text) =>
      _hasMark(text) ? text.replaceAll(_marks, '') : text;

  /// Whether [text] holds a mark: a look at each character, which nearly
  /// every text ends at.
  static bool _hasMark(String text) {
    for (var at = 0; at < text.length; at++) {
      final unit = text.codeUnitAt(at);
      if (unit >= 0xFDD0 && unit <= 0xFDDB) return true;
    }
    return false;
  }

  /// [clean], of a text that may be none.
  static String? cleanOrNull(String? text) => text == null ? null : clean(text);

  /// The Markdown of [run]; with [line] a line break is a space, as it is
  /// in a heading or a cell.
  static String write(String run, {bool line = false}) {
    if (!_hasMark(run)) return run;
    var text = run;
    // Taking out the marks between two can bring together the ones around
    // them: `</i></b><b><i>`.
    for (
      var length = _marksTouch(run) ? -1 : run.length;
      length != text.length;
    ) {
      length = text.length;
      for (final mark in InlineMark.values) {
        text = text.replaceAll('${mark.close}${mark.open}', '');
      }
    }
    if (text.contains(InlineMark.code.open)) {
      text = text.replaceAllMapped(_code, (match) => _codeSpan(match[1]!));
    }
    text = _withSyntax(text);
    if (line) return text.replaceAll(lineBreak, ' ');
    // A line after a break opens a list as one after a blank line does.
    final lines = text.split(lineBreak);
    return [
      lines.first,
      for (final next in lines.skip(1)) escapeMarkdownLineStart(next),
    ].join('\\\n');
  }

  /// Whether two marks stand side by side in [text].
  static bool _marksTouch(String text) {
    var marks = 0;
    for (var at = 0; at < text.length; at++) {
      final unit = text.codeUnitAt(at);
      marks = unit >= 0xFDD0 && unit <= 0xFDDB ? marks + 1 : 0;
      if (marks == 2) return true;
    }
    return false;
  }

  /// [text] with the Markdown of each [InlineMark] in its place, in one walk:
  /// a book has a run a paragraph, and opening it waits for them all.
  static String _withSyntax(String text) {
    final out = StringBuffer();
    var from = 0;
    for (var at = 0; at < text.length; at++) {
      // The marks open and close in pairs, from the first on.
      final mark = (text.codeUnitAt(at) - 0xFDD0) >> 1;
      if (mark < 0 || mark >= InlineMark.values.length) continue;
      out
        ..write(text.substring(from, at))
        ..write(InlineMark.values[mark].syntax);
      from = at + 1;
    }
    return (out..write(text.substring(from))).toString();
  }

  static String _codeSpan(String code) =>
      code.contains('`') ? '`` $code ``' : '`$code`';

  static final RegExp _marks = RegExp('[\uFDD0-\uFDDB]');
  static final RegExp _code = RegExp('\uFDD8([^\uFDD9]*)\uFDD9');
}
