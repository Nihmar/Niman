/// What a pane holds of a reading aloud (#1276, #1476): it starts one —
/// asking first when the device has no voice for the text's language —
/// marks the sentence spoken, follows it until the reader scrolls away by
/// hand, and brings the view back on *Back to the voice*. A book's pane and
/// a note's only wire it in.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/epub/read_aloud_text.dart' show ReadAloudParagraph;
import 'package:niman/src/markdown/render/mark_highlight.dart';
import 'package:niman/src/markdown/render/markdown_read_view.dart';
import 'package:niman/src/markdown/render/range_highlight.dart';
import 'package:niman/src/ui/epub_read_aloud.dart';
import 'package:niman/src/ui/epub_read_aloud_bar.dart';
import 'package:niman/src/ui/epub_read_aloud_engine.dart';
import 'package:niman/src/ui/epub_read_aloud_sheet.dart';
import 'package:niman/src/ui/strings.dart';

/// The reading aloud of one text on screen.
class ReadAloudHost extends ChangeNotifier {
  /// Reads a text of [lineCount] lines, in parts that start at
  /// [chapterLines], with [engine]: [paragraphsOf] gives what the voice
  /// reads between two lines, [chapterTitle] names a part and [onSpoken] is
  /// told each paragraph's line as the voice reaches it. [view] is the read
  /// view the text is drawn in, once it is, for the voice to be followed in.
  new({
    required this.engine,
    required this.language,
    required this.title,
    required this.chapterLines,
    required this.lineCount,
    required this.paragraphsOf,
    required this.chapterTitle,
    required this.view,
    required this.onSpoken,
  });

  /// The engine.
  final ReadAloudEngine engine;

  /// The text's language tag, when it names one.
  final String? language;

  /// The title the notification shows.
  final String title;

  /// The line each part of the text starts at.
  final List<int> chapterLines;

  /// The lines of the text.
  final int lineCount;

  /// What the voice reads of the lines from the first to the second.
  final List<ReadAloudParagraph> Function(int start, int end) paragraphsOf;

  /// The name of the part at an index.
  final String Function(int chapter) chapterTitle;

  /// The text's read view, once drawn; null where it is not on screen.
  final MarkdownReadViewState? Function() view;

  /// Told the line the voice has reached: the place to keep.
  final ValueChanged<int> onSpoken;

  EpubReadAloud? _reading;
  ReadAloudVoices? _voices;
  int? _followed;

  /// The reading, while one is on.
  EpubReadAloud? get reading => _reading;

  /// Whether a reading is on: the player in the row's place.
  bool get active => _reading?.active ?? false;

  /// Whether the reader has scrolled away from the voice by hand.
  bool get away => _away;
  bool _away = false;

  /// Reads from the paragraph at [line]; first, when the device has no
  /// voice for the text's language, says so, and reads on only if asked.
  Future<void> start(BuildContext context, int line) async {
    final voices = _voices ??= await engine.voices(language);
    if (!voices.available && language != null) {
      if (!context.mounted) return;
      final read = await showReadAloudNoVoice(
        context,
        engine,
        voices.languageName,
      );
      if (!read) return;
    }
    final reading = _reading ??= EpubReadAloud(
      engine: engine,
      chapterLines: chapterLines,
      lineCount: lineCount,
      paragraphsOf: paragraphsOf,
      title: title,
      chapterTitle: chapterTitle,
      channel: AppStrings.readAloudChannel,
      language: available ? language : null,
      onSpoken: onSpoken,
    )..addListener(_follow);
    _away = false;
    _followed = null;
    if (!reading.start(line)) return;
    notifyListeners();
  }

  /// Whether the text's language has a voice on the device.
  bool get available => _voices?.available ?? false;

  /// The sentence spoken, as the view marks it.
  List<BlockMark> get marks => switch (_reading?.sentence) {
    final spoken? when active => [
      (
        line: spoken.line,
        chars: spoken.sentence.chars,
        highlight: HighlightColour.yellow,
      ),
    ],
    _ => const [],
  };

  /// The view was moved by hand: it stops following the voice.
  void scrolledByHand() {
    if (!active || _away) return;
    _away = true;
    notifyListeners();
  }

  /// Brings the view back to the voice, and follows it again.
  void back() {
    _away = false;
    _followed = null;
    _follow();
  }

  void _follow() {
    final spoken = _reading?.sentence;
    final view = this.view();
    // A paragraph goes to the top once; a page is turned in its middle.
    if (active &&
        !_away &&
        spoken != null &&
        (spoken.line != _followed || (view?.turns ?? false))) {
      _followed = spoken.line;
      view?.reveal(spoken.line, at: spoken.sentence.chars?.start ?? 0);
    }
    notifyListeners();
  }

  /// The player's bar, in the row's place.
  Widget bar(BuildContext context) {
    final reading = _reading!;
    final voices = _voices;
    final language = voices?.languageName ?? '';
    return EpubReadAloudBar(
      reading: reading,
      voiceName: language.isEmpty
          ? AppStrings.readAloudDeviceVoice
          : '$language · ${AppStrings.readAloudDeviceVoice}',
      onVoice: (anchor) => unawaited(
        showReadAloudVoiceSheet(
          context,
          reading: reading,
          voices:
              voices ??
              (languageName: language, available: false, voices: const []),
          anchor: anchor,
        ),
      ),
    );
  }

  /// [book] with *Back to the voice* over it once the reader has scrolled
  /// away, and its drags heard.
  Widget around(Widget book) => over(
    book,
    away: active && _away,
    onScrolled: scrolledByHand,
    onBack: back,
  );

  /// [book] with its drags heard, and *Back to the voice* over it while
  /// [away]: the same widgets whether a reading is on or not, so a book
  /// drawn before one starts keeps its state when it does.
  static Widget over(
    Widget book, {
    required bool away,
    required VoidCallback onScrolled,
    required VoidCallback onBack,
  }) => NotificationListener<ScrollStartNotification>(
    onNotification: (notification) {
      if (notification.dragDetails != null) onScrolled();
      return false;
    },
    child: Stack(
      children: [
        book,
        if (away)
          Positioned(
            left: 0,
            right: 0,
            bottom: 16,
            child: Center(
              child: FilledButton.icon(
                key: const Key('read-aloud-back'),
                icon: const Icon(Icons.arrow_downward),
                label: Text(AppStrings.readAloudBackToVoice),
                onPressed: onBack,
              ),
            ),
          ),
      ],
    ),
  );

  @override
  void dispose() {
    _reading?.removeListener(_follow);
    _reading?.dispose();
    _reading = null;
    super.dispose();
  }
}
