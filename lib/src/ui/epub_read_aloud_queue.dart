/// The read-aloud engine of the platforms that have no service of their own
/// (#1475): iOS, macOS, Windows and Linux speak one sentence at a time
/// through a [SpeechBackend], and this keeps the queue, the ids and the events
/// the book's reading (`EpubReadAloud`) is written against.
///
/// Android's engine is a native service that queues and announces by itself
/// (`AndroidReadAloudEngine`); here the queue is Dart's, so a backend needs
/// only to speak a sentence and say when it is over.
library;

import 'dart:async';
import 'dart:collection';

import 'package:niman/src/ui/epub_read_aloud_engine.dart';

/// How a sentence's speaking ended.
enum SpeechOutcome {
  /// It was spoken to its end.
  spoken,

  /// It could not be spoken: no voice, no engine.
  failed,
}

/// A voice a backend offers: its `name`, and the `locale` it speaks
/// (`it-IT`, `en_US`).
typedef SpeechVoice = ({String name, String locale});

/// The system's speech, one sentence at a time.
abstract interface class SpeechBackend {
  /// Speaks [text] and completes when it is over: spoken, stopped by [stop]
  /// (which also answers [SpeechOutcome.spoken]: the caller knows it
  /// stopped it) or failed. [rate] is 1 for normal; [voice] a name from
  /// [voices], null for the default; [language] a code (`it`, `en-US`) the
  /// default voice is chosen for.
  Future<SpeechOutcome> speak(
    String text, {
    required double rate,
    String? voice,
    String? language,
  });

  /// Stops what is being spoken.
  Future<void> stop();

  /// The voices installed, empty when the platform does not say.
  Future<List<SpeechVoice>> voices();
}

/// A [ReadAloudEngine] over a [SpeechBackend].
final class QueuedReadAloudEngine implements ReadAloudEngine {
  /// An engine that speaks with [_backend].
  new(this._backend, {this.hasSettings = false});

  final SpeechBackend _backend;

  @override
  final bool hasSettings;

  final StreamController<ReadAloudEvent> _events =
      StreamController<ReadAloudEvent>.broadcast();
  final Queue<_Utterance> _queue = Queue();

  /// Counts the stops: a sentence that finishes after the queue was flushed
  /// is not told.
  int _generation = 0;
  bool _running = false;

  @override
  Stream<ReadAloudEvent> get events => _events.stream;

  @override
  Future<void> speak(
    int id,
    String text, {
    required bool flush,
    required double rate,
    String? voice,
    String? language,
  }) async {
    if (flush) {
      _generation++;
      _queue.clear();
      await _backend.stop();
    }
    _queue.add(
      _Utterance(
        id: id,
        text: text,
        rate: rate,
        voice: voice,
        language: language,
      ),
    );
    if (!_running) unawaited(_run());
  }

  Future<void> _run() async {
    _running = true;
    try {
      while (_queue.isNotEmpty) {
        final next = _queue.removeFirst();
        final generation = _generation;
        _events.add(ReadAloudStarted(next.id));
        final outcome = await _backend.speak(
          next.text,
          rate: next.rate,
          voice: next.voice,
          language: next.language,
        );
        // Flushed meanwhile: what comes next is the new queue's.
        if (generation != _generation) continue;
        _events.add(
          outcome == SpeechOutcome.spoken
              ? ReadAloudDone(next.id)
              : ReadAloudFailed(next.id),
        );
        if (outcome == SpeechOutcome.failed) _queue.clear();
      }
    } finally {
      _running = false;
    }
  }

  @override
  Future<void> stop() async {
    _generation++;
    _queue.clear();
    await _backend.stop();
  }

  @override
  Future<ReadAloudVoices> voices(String? language) async {
    final all = await _backend.voices();
    final wanted = _primary(language);
    final matching = [
      for (final voice in all)
        if (wanted == null || _primary(voice.locale) == wanted) voice,
    ];
    return (
      languageName: language ?? '',
      // A platform that does not list its voices does not say it has none:
      // the default one reads.
      available: all.isEmpty || matching.isNotEmpty,
      voices: [
        for (final voice in matching) (name: voice.name, network: false),
      ],
    );
  }

  @override
  Future<void> sample(String voice, String text, {required double rate}) async {
    _generation++;
    _queue.clear();
    await _backend.stop();
    await _backend.speak(text, rate: rate, voice: voice);
  }

  @override
  Future<void> openSettings() async {}

  @override
  Future<void> show({
    required String title,
    required String chapter,
    required bool playing,
    required String channel,
  }) async {}

  @override
  Future<void> hide() async {}
}

/// The language of a locale: `it` of `it-IT`, `it_IT` or `IT`.
String? _primary(String? locale) {
  if (locale == null || locale.isEmpty) return null;
  return locale.split(RegExp('[-_]')).first.toLowerCase();
}

final class _Utterance {
  const new({
    required this.id,
    required this.text,
    required this.rate,
    this.voice,
    this.language,
  });

  final int id;
  final String text;
  final double rate;
  final String? voice;
  final String? language;
}
