/// Audio formats other than WAV decoded by the system: MediaCodec on
/// Android (`AudioDecoder.kt`), AVFoundation on macOS and iOS, through
/// `packages/niman_apple` (docs/records/transcription.md). Niman ships no
/// FFmpeg.
///
/// The decoder writes a PCM16 WAV at the source's own rate and channels;
/// the Dart resampler takes it to whisper's 16 kHz mono like any recorded
/// clip, so the two paths are filtered the same way.
library;

import 'dart:io';

import 'package:flutter/services.dart';

/// Decodes the audio at `source` into a WAV at `target`.
typedef AudioDecoder = Future<void> Function({
  required String source,
  required String target,
});

/// The host's decoder, or null where it has none: Linux and Windows take
/// WAV only.
AudioDecoder? systemAudioDecoder() =>
    Platform.isAndroid || Platform.isIOS || Platform.isMacOS
    ? _decodeWithSystem
    : null;

const MethodChannel _audio = MethodChannel('niman/audio');

Future<void> _decodeWithSystem({
  required String source,
  required String target,
}) => _audio.invokeMethod<void>('decodeToWav', {
  'source': source,
  'target': target,
});
