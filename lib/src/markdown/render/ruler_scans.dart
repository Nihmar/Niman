import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:niman/src/editor/highlighting.dart';
import 'package:niman/src/editor/outline.dart';
import 'package:niman/src/markdown/source_buffer.dart';
import 'package:niman/src/spellcheck/editor_spell_check.dart';

/// The lines of the note the overview ruler marks for its headings and for
/// the words the spelling flags (#1402).
///
/// Neither is a thing the pane keeps for the whole note: the underlines are
/// judged a line at a time as a line is laid out, and the outline is made
/// from the scan's blocks when it is asked for. So both are read here, a
/// moment after the writer stops — the headings at once, the spelling by the
/// panel's own whole-note pass ([SpellScan]), a slice a frame, handing the
/// frame back — and read again after the next edit; the ruler paints what was
/// last read. The pass shares the underlines' word verdicts, so a word is
/// asked of the dictionary once. It lists at most [EditorSpellCheck.maxIssues]
/// words, so the ruler marks the first of them.
///
/// A note past [headingLimit] lines has no headings read, and past
/// [spellingLimit] no spelling, so that neither costs a huge note a pass over
/// all of it.
final class RulerScans extends ChangeNotifier {
  /// The marks of the note [_buffer] gives, its headings read through
  /// [_headings] — null while the scan has not got to them — and its lines'
  /// tokens through [_tokensAt], null while they are not known.
  new({
    required this._buffer,
    required this._headings,
    required this._tokensAt,
    required this._mounted,
  });

  /// The note.
  final SourceBuffer Function() _buffer;

  /// The note's headings, or null while the scan has not read them.
  final List<OutlineEntry>? Function() _headings;

  /// A line's tokens, or null while they are not known.
  final List<Token>? Function(int index) _tokensAt;

  /// Whether the editor is still in use.
  final bool Function() _mounted;

  /// The most lines of a note whose headings are read.
  static const int headingLimit = 100000;

  /// The most lines of a note the spelling's pass reads.
  static const int spellingLimit = 20000;

  /// How long the writer is let alone before the note is read.
  static const Duration pause = Duration(milliseconds: 600);

  EditorSpellCheck? _spell;
  Timer? _timer;
  SpellScan? _scan;
  List<int> _headingLines = const <int>[];
  List<int> _spellingLines = const <int>[];
  bool _disposed = false;

  /// The lines a heading stands on, ascending.
  List<int> get headingLines => _headingLines;

  /// The lines a word is flagged on, ascending.
  List<int> get spellingLines => _spellingLines;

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
    _scan?.cancel();
    _scan = null;
    _timer = Timer(pause, () => unawaited(_run()));
  }

  Future<void> _run() async {
    if (_disposed || !_mounted()) return;
    final buffer = _buffer();
    final headings = buffer.lineCount > headingLimit ? null : _headings();
    _publish(<int>[...?headings?.map((entry) => entry.line)], spelling: false);
    final spell = _spell;
    if (spell == null || !spell.enabled || buffer.lineCount > spellingLimit) {
      _publish(const <int>[], spelling: true);
      return;
    }
    final revision = buffer.revision;
    final scan = _scan = spell.startScan(
      lineCount: buffer.lineCount,
      lineAt: (index) {
        final text = buffer.lineAt(index);
        final tokens = _tokensAt(index);
        // A line whose tokens are not known is not judged: its code and
        // links would come back underlined (#373).
        return (
          text: text,
          skip: tokens == null
              ? <TextRange>[TextRange(start: 0, end: text.length)]
              : spellSkipRanges(tokens),
        );
      },
      current: () =>
          !_disposed &&
          _mounted() &&
          identical(_buffer(), buffer) &&
          buffer.revision == revision,
    );
    await scan.run();
    if (_disposed || !identical(_scan, scan) || !scan.done) return;
    _scan = null;
    _publish(
      <int>{for (final issue in scan.issues) issue.line}.toList()..sort(),
      spelling: true,
    );
  }

  void _publish(List<int> lines, {required bool spelling}) {
    if (listEquals(lines, spelling ? _spellingLines : _headingLines)) return;
    if (spelling) {
      _spellingLines = lines;
    } else {
      _headingLines = lines;
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    _scan?.cancel();
    _spell?.removeListener(refresh);
    super.dispose();
  }
}
