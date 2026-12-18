/// The palette's notes: the ones that have the words in their name, then,
/// when they are few, the ones that hold the words in their text.
library;

import 'dart:async';

import 'package:niman/src/core/logging.dart';

/// Looks the notes up for what is typed, off the keystroke: a debounce, the
/// names, and then the text of the notes through the search seam. Each answer
/// is for the text typed when it was asked, and a later text voids it.
final class PaletteNoteSearch {
  /// Looks notes up by [byName], and by [inText] when given.
  new({
    required this.byName,
    required this.onNames,
    required this.onText,
    this.inText,
  });

  /// How long a text rests before it is looked up.
  static const Duration debounce = Duration(milliseconds: 120);

  /// The names found are few below this: the text of the notes is read too.
  static const int fewNames = 6;

  /// The notes named by a text, library-relative paths.
  final Future<List<String>> Function(String text) byName;

  /// The notes holding a text's words, when there is a way to ask.
  final Future<List<String>> Function(String text)? inText;

  /// The notes named by the text came in: what the list holds now.
  final void Function(List<String> names) onNames;

  /// The notes holding the text came in, those not named already.
  final void Function(List<String> late) onText;

  int _token = 0;
  Timer? _timer;

  /// Whether the names for the text now typed are still being looked up.
  bool get pending => _pending;
  bool _pending = false;

  /// The notes' text is being read, and the text to read it for next: one
  /// reading at a time, so a slow one is never queued behind by the texts of a
  /// fast typist, of which only the last counts.
  bool _reading = false;
  (String, int, Set<String>)? _next;

  /// Looks [text] up, voiding what was asked before it. Nothing typed asks
  /// nothing.
  void ask(String text) {
    _timer?.cancel();
    final token = ++_token;
    if (text.trim().isEmpty) {
      _pending = false;
      return;
    }
    _pending = true;
    _timer = Timer(debounce, () => unawaited(_run(text, token)));
  }

  /// Gives up what is asked or waiting.
  void cancel() {
    _timer?.cancel();
    _token++;
    _pending = false;
  }

  /// Lets go of the timer.
  void dispose() => cancel();

  Future<void> _run(String text, int token) async {
    final names = await _safe(byName, text);
    if (token != _token) return;
    _pending = false;
    onNames(names);
    if (inText == null || names.length >= fewNames) return;
    _next = (text, token, names.toSet());
    if (!_reading) await _readText(inText!);
  }

  /// Reads the notes' text for what is asked last, until nothing is.
  Future<void> _readText(
    Future<List<String>> Function(String text) inText,
  ) async {
    _reading = true;
    while (_next != null) {
      final (text, token, named) = _next!;
      _next = null;
      if (token != _token) continue;
      final held = await _safe(inText, text);
      if (token != _token) continue;
      final late = [
        for (final path in held)
          if (!named.contains(path)) path,
      ];
      if (late.isNotEmpty) onText(late);
    }
    _reading = false;
  }

  Future<List<String>> _safe(
    Future<List<String>> Function(String text) look,
    String text,
  ) async {
    try {
      return await look(text);
    } on Object catch (e) {
      const AppLogger(name: 'palette').warning('note lookup failed: $e');
      return const [];
    }
  }
}
