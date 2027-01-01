import 'dart:io';

import 'package:niman/src/core/logging.dart';
import 'package:niman/src/transcription/system_audio_decoder.dart';
import 'package:niman/src/transcription/wav_convert.dart';
import 'package:path/path.dart' as p;

/// Converts a WAV clip for whisper; [convertWavForWhisper] in the app.
typedef WavConverter = Future<WavConversion> Function({
  required String source,
  required String target,
});

/// A clip ready for whisper: its `path` in the work folder and its length
/// in ms.
typedef PreparedClip = ({String path, int lengthMs});

/// Puts the clip at [audioPath] in [work] the way whisper reads it: a
/// 16 kHz mono WAV converted by [convert]. Another format is first decoded
/// to a WAV by [decode] where the host has one (MediaCodec on Android,
/// AVFoundation on the Apple platforms), then converted like any WAV.
///
/// Always a file in [work], never beside the clip, which is in the library.
/// [label] prefixes the log lines.
Future<PreparedClip> prepareClip({
  required String audioPath,
  required Directory work,
  required WavConverter convert,
  required String label,
  AudioDecoder? decode,
}) async {
  final clock = Stopwatch()..start();
  var wav = p.extension(audioPath).toLowerCase() == '.wav' ? audioPath : null;
  if (wav == null && decode != null) {
    wav = p.join(work.path, 'decoded.wav');
    await decode(source: audioPath, target: wav);
    _log.info(
      '$label: decoded ${p.extension(audioPath)} by the system '
      '(${clock.elapsedMilliseconds} ms)',
    );
  }
  if (wav == null) {
    throw const UnsupportedAudioException('only WAV on this platform');
  }
  final target = p.join(work.path, 'input.wav');
  final report = await convert(source: wav, target: target);
  final lengthMs = report.outputFrames * 1000 ~/ whisperSampleRate;
  _log.info(
    '$label: converted ${report.sampleRate} Hz ${report.channels} ch '
    '${report.bits} bit, ${report.bytesIn} b -> ${report.bytesOut} b, '
    '$lengthMs ms of audio; read ${report.readMs} ms, '
    'filter ${report.dspMs} ms, write ${report.writeMs} ms, '
    'total ${clock.elapsedMilliseconds} ms',
  );
  return (path: target, lengthMs: lengthMs);
}

const _log = AppLogger(name: 'transcription');
