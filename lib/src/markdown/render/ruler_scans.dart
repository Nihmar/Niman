import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:niman/src/editor/highlighting.dart';
import 'package:niman/src/editor/outline.dart';
import 'package:niman/src/markdown/render/line_buckets.dart';
import 'package:niman/src/markdown/source_buffer.dart';
import 'package:niman/src/spellcheck/editor_spell_check.dart';

/// The lines of the note the overview ruler marks for its headings and for
/// the words the spelling flags (#1402).
///
/// Neither is a thing the pane keeps for the whole note: the underlines are
/// judged a line at a time as a line is laid out, and the outline is made
/// from the scan's blocks when it is asked for. So both are read here, a
/// moment after the writer stops: the headings at once, off the outline the
/// pane already holds, and the spelling by a pass over every line of the note,
/// in the background, [sliceLines] lines or [sliceTime] at most between two
/// hand-backs of the frame. An edit stops the pass and starts it again after
/// the next pause, from the top of the note; what was read before keeps being
/// drawn until the new pass is through, so the marks do not flicker.
///
/// The pass shares the underlines' word verdicts, so a word is asked of the
/// dictionary once, and it keeps the lines it flags in [LineBuckets] — a space
/// of a fixed size, whatever the number of errors. Nothing here limits the
/// note's size or the number of marks.
final class RulerScans extends ChangeNotifier {
  /// The marks of the note [_buffer] gives, its headings read through
  /// [_headings] — null while the scan has not got to them — and its lines'
  /// tokens through [_tokensAt], null while they are not known.
  new({
    required this._buffer,
    required this._headings,
    required this._tokensAt,
    required this._mounted,
    this.pause = const Duration(milliseconds: 600),
    this.handBack = _frame,
  });

  /// The note.
  final SourceBuffer Function() _buffer;

  /// The note's headings, or null while the scan has not read them.
  final List<OutlineEntry>? Function() _headings;

  /// A line's tokens, or null while they are not known.
  final List<Token>? Function(int index) _tokensAt;

  /// Whether the editor is still in use.
  final bool Function() _mounted;

  /// How long the writer is let alone before the note is read.
  final Duration pause;

  /// Gives the frame back between two slices of the spelling pass; a test
  /// counts what a slice read.
  final Future<void> Function() handBack;

  static Future<void> _frame() => Future<void>.delayed(Duration.zero);

  /// The most lines the spelling pass reads before it hands the frame back.
  static const int sliceLines = 512;

  /// The longest the spelling pass keeps the frame before it hands it back.
  static const Duration sliceTime = Duration(milliseconds: 6);

  EditorSpellCheck? _spell;
  Timer? _timer;
  int _run = 0;
  List<int> _headingLines = const <int>[];
  LineBuckets? _spelling;
  bool _disposed = false;

  /// The lines a heading stands on, ascending.
  List<int> get headingLines => _headingLines;

  /// The lines a word is flagged on, or null before the first pass is
  /// through.
  LineBuckets? get spelling => _spelling;

  /// Follows [spell]: a new dictionary, or a word added, reads the note
  /// again.
  void watch(EditorSpellCheck? spell) {
    if (identical(spell, _spell)) return;
    _spell?.removeListener(refresh);
    _spell = spell;
    spell?.addListener(refresh);
    refresh();
  }

  /// Reads the note again once the writer pauses.
  void refresh() {
    if (_disposed) return;
    _timer?.cancel();
    // A pass in flight is of the note as it was.
    _run++;
    _timer = Timer(pause, () => unawaited(_read()));
  }

  Future<void> _read() async {
    if (_disposed || !_mounted()) return;
    final headings = _headings();
    final lines = <int>[...?headings?.map((entry) => entry.line)];
    if (!listEquals(lines, _headingLines)) {
      _headingLines = lines;
      notifyListeners();
    }
    final spell = _spell;
    if (spell == null || !spell.enabled) {
      if (_spelling != null) {
        _spelling = null;
        notifyListeners();
      }
      return;
    }
    final run = _run;
    final buffer = _buffer();
    final revision = buffer.revision;
    bool current() =>
        !_disposed &&
        run == _run &&
        _mounted() &&
        identical(_buffer(), buffer) &&
        buffer.revision == revision;
    final found = LineBuckets(buffer.lineCount);
    final clock = Stopwatch()..start();
    var inSlice = 0;
    for (var index = 0; index < buffer.lineCount; index++) {
      if (inSlice >= sliceLines || clock.elapsed >= sliceTime) {
        await handBack();
        if (!current()) return;
        clock.reset();
        inSlice = 0;
      }
      inSlice++;
      final text = buffer.lineAt(index);
      final tokens = _tokensAt(index);
      // A line whose tokens are not known is not judged: its code and links
      // would come back flagged (#373).
      if (tokens == null) continue;
      if (spell.lineHasMisspelling(text, skip: spellSkipRanges(tokens))) {
        found.add(index);
      }
    }
    if (!current()) return;
    _spelling = found;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    _spell?.removeListener(refresh);
    super.dispose();
  }
}
