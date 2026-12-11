/// The system's speech behind [SpeechBackend] (#1475): `flutter_tts` on iOS,
/// macOS and Windows (AVSpeechSynthesizer, the Windows speech API), and
/// speech-dispatcher's `spd-say` on Linux, which has no plugin.
///
/// Native code none of which could be run on the machine this was written
/// on: the mapping of the speed and of the voices is the documented one of
/// each platform, to be checked on the devices (see the issue).
library;

import 'dart:async';
import 'dart:io';

import 'package:flutter_tts/flutter_tts.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/ui/epub_read_aloud_queue.dart';

const AppLogger _log = AppLogger(name: 'read-aloud');

/// The speech rate `flutter_tts` takes for [rate] (1 is normal): its own scale
/// runs 0 to 1 with 0.5 as the normal speed on iOS, macOS and Windows, so
/// half to twice is a quarter to the top of it.
double flutterTtsRate(double rate) => (0.5 * rate).clamp(0.1, 1.0);

/// The rate `spd-say -r` takes for [rate]: -100 to 100, 0 being normal.
int speechDispatcherRate(double rate) =>
    ((rate - 1) * 100).round().clamp(-100, 100);

/// The voices a `spd-say -L` listing names: the lines under its header, a
/// name, a language and a variant to a line. The language is the code the
/// daemon uses (`it`, `en-US`).
List<SpeechVoice> parseSpdVoices(String listing) {
  final voices = <SpeechVoice>[];
  final lines = listing.split('\n');
  for (final line in lines.skip(1)) {
    final parts = line.trim().split(RegExp(r'\s+'));
    if (parts.length < 2 || parts.first.isEmpty) continue;
    voices.add((name: parts[0], locale: parts[1]));
  }
  return voices;
}

/// iOS, macOS and Windows: the plugin speaks, and tells when it is done.
final class FlutterTtsBackend implements SpeechBackend {
  /// The plugin's backend; [tts] is a seam for a test.
  new([FlutterTts? tts]) : _given = tts;

  final FlutterTts? _given;

  // Made when first used: the plugin's channel needs the app's bindings,
  // which an engine made at start-up (or by a test) may come before.
  late final FlutterTts _tts = _given ?? FlutterTts();
  bool _ready = false;
  bool _failed = false;
  List<SpeechVoice>? _voices;

  Future<void> _prepare() async {
    if (_ready) return;
    _ready = true;
    // `speak` then completes when the sentence is over, which is what the
    // queue waits on.
    await _tts.awaitSpeakCompletion(true);
    _tts.setErrorHandler((message) {
      _log.warning('speech failed: $message');
      _failed = true;
    });
  }

  @override
  Future<SpeechOutcome> speak(
    String text, {
    required double rate,
    String? voice,
    String? language,
  }) async {
    try {
      await _prepare();
      _failed = false;
      await _tts.setSpeechRate(flutterTtsRate(rate));
      final chosen = await _voiceFor(voice, language);
      if (chosen != null) {
        await _tts.setVoice({'name': chosen.name, 'locale': chosen.locale});
      } else if (language != null) {
        await _tts.setLanguage(language);
      }
      await _tts.speak(text);
      return _failed ? SpeechOutcome.failed : SpeechOutcome.spoken;
    } on Object catch (error) {
      _log.warning('speech failed: $error');
      return SpeechOutcome.failed;
    }
  }

  /// The voice to speak with: the one named, else the first voice that
  /// speaks the [language]; null for the plugin's default.
  Future<SpeechVoice?> _voiceFor(String? voice, String? language) async {
    if (voice == null && language == null) return null;
    final all = await voices();
    if (voice != null) {
      for (final candidate in all) {
        if (candidate.name == voice) return candidate;
      }
    }
    final wanted = language?.split(RegExp('[-_]')).first.toLowerCase();
    if (wanted == null) return null;
    for (final candidate in all) {
      if (candidate.locale.split(RegExp('[-_]')).first.toLowerCase() ==
          wanted) {
        return candidate;
      }
    }
    return null;
  }

  @override
  Future<void> stop() async {
    try {
      await _tts.stop();
    } on Object catch (error) {
      _log.warning('could not stop the speech: $error');
    }
  }

  @override
  Future<List<SpeechVoice>> voices() async {
    final known = _voices;
    if (known != null) return known;
    try {
      final listed = await _tts.getVoices;
      return _voices = [
        if (listed is List)
          for (final voice in listed)
            if (voice is Map && voice['name'] is String)
              (
                name: voice['name'] as String,
                locale: '${voice['locale'] ?? ''}',
              ),
      ];
    } on Object catch (error) {
      _log.warning('could not list the voices: $error');
      return const [];
    }
  }
}

/// Linux: speech-dispatcher through its `spd-say` client, which waits for the
/// sentence to be spoken (`-w`) and is told to stop by `spd-say -S`.
final class SpeechDispatcherBackend implements SpeechBackend {
  /// The backend; [run] runs a process, a seam for a test.
  new({
    Future<ProcessResult> Function(String command, List<String> arguments)? run,
  }) : _run = run ?? Process.run;

  final Future<ProcessResult> Function(String command, List<String> arguments)
  _run;

  static const String _client = 'spd-say';

  @override
  Future<SpeechOutcome> speak(
    String text, {
    required double rate,
    String? voice,
    String? language,
  }) async {
    try {
      final result = await _run(_client, [
        '-w',
        '-r',
        '${speechDispatcherRate(rate)}',
        if (language != null) ...['-l', language],
        if (voice != null) ...['-y', voice],
        '--',
        text,
      ]);
      return result.exitCode == 0 ? SpeechOutcome.spoken : SpeechOutcome.failed;
    } on ProcessException catch (error) {
      // No client: speech-dispatcher is not installed.
      _log.warning('speech-dispatcher is not there: ${error.message}');
      return SpeechOutcome.failed;
    }
  }

  @override
  Future<void> stop() async {
    try {
      await _run(_client, ['-S']);
    } on ProcessException {
      // Nothing to stop where there is no client.
    }
  }

  @override
  Future<List<SpeechVoice>> voices() async {
    try {
      final result = await _run(_client, ['-L']);
      if (result.exitCode != 0) return const [];
      return parseSpdVoices('${result.stdout}');
    } on ProcessException {
      return const [];
    }
  }
}
