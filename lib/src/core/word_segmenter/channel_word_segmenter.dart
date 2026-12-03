import 'dart:async';

import 'package:flutter/services.dart';
import 'package:niman/src/core/word_segmenter/cached_word_segmenter.dart';

/// Word boundaries from a platform channel (#1403): Android reaches ICU only
/// through Java's `android.icu.text.BreakIterator`.
///
/// A channel answers later than it is asked, and a key handler cannot wait:
/// the first ask for a run starts the call and answers null, the editor uses
/// its fallback rule, and the answer, once it comes, is kept for the next ask.
final class ChannelWordSegmenter extends CachedWordSegmenter {
  /// A segmenter over `channel`, which answers `wordBreaks` with the offsets.
  new(this._channel);

  final MethodChannel _channel;
  final Set<String> _asked = <String>{};
  bool _absent = false;

  @override
  List<int>? compute(String run) {
    if (_absent || !_asked.add(run)) return null;
    unawaited(_ask(run));
    return null;
  }

  Future<void> _ask(String run) async {
    try {
      final breaks = await _channel.invokeListMethod<int>('wordBreaks', run);
      if (breaks != null) {
        remember(run, <int>[
          for (final at in breaks)
            if (at > 0 && at < run.length) at,
        ]);
      }
    } on MissingPluginException {
      // An engine without the activity's channels: nothing will answer.
      _absent = true;
    } on PlatformException {
      // This run only: the next one may be fine.
    } finally {
      _asked.remove(run);
    }
  }
}
