import 'dart:io';

import 'package:flutter/services.dart';
import 'package:niman/src/core/word_segmenter/channel_word_segmenter.dart';
import 'package:niman/src/core/word_segmenter/core_foundation_library.dart';
import 'package:niman/src/core/word_segmenter/core_foundation_word_segmenter.dart';
import 'package:niman/src/core/word_segmenter/icu_library.dart';
import 'package:niman/src/core/word_segmenter/icu_word_segmenter.dart';
import 'package:niman/src/core/word_segmenter/word_segmenter.dart';

/// The word segmenter of the platform Niman runs on (#1403), opened the first
/// time a run of unspaced script is asked about: a library with no such text
/// in it never loads ICU.
///
/// Windows and Linux call the system's ICU directly; macOS and iOS call
/// CoreFoundation's string tokenizer (ICU is not public API there); Android
/// asks Java's ICU through the `niman/wordbreak` channel. Where there is none,
/// every answer is null and the editor's fallback rule stands.
final class PlatformWordSegmenter implements WordSegmenter {
  /// The segmenter of this platform.
  new();

  late final WordSegmenter? _segmenter = _open();

  static WordSegmenter? _open() {
    if (Platform.isAndroid) {
      return ChannelWordSegmenter(const MethodChannel('niman/wordbreak'));
    }
    final apple = CoreFoundationLibrary.load();
    if (apple != null) return CoreFoundationWordSegmenter(apple.tokenRanges);
    final icu = IcuLibrary.load();
    return icu == null ? null : IcuWordSegmenter(icu);
  }

  @override
  List<int>? segment(String run) => _segmenter?.segment(run);
}
