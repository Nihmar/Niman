/// Cutting a WAV clip down to a stretch of it (#1478): the clip's samples
/// from a start to an end, in a WAV of their own.
///
/// Only a WAV: the app records WAV, and has neither a decoder nor an encoder
/// for the other formats on every platform. The samples are copied as they
/// are, so nothing is re-encoded and nothing is lost but what is cut.
library;

import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:niman/src/core/run_apart.dart';
import 'package:niman/src/library/wav_duration.dart' show wavHeaderProbeBytes;
import 'package:niman/src/library/wav_peaks.dart';

/// The WAV in [file], from [start] to [end], whole: its `fmt ` chunk as it
/// was and the samples between. Null when it is no WAV of PCM samples, or
/// nothing is left of the stretch.
Uint8List? trimWavOf(RandomAccessFile file, Duration start, Duration end) {
  final length = file.lengthSync();
  final header = file.readSync(wavHeaderProbeBytes);
  final layout = wavLayoutOf(header, length);
  final fmt = _fmtChunk(header);
  if (layout == null || fmt == null) return null;
  final rate = ByteData.sublistView(fmt).getUint32(4, Endian.little);
  if (rate == 0) return null;
  final frames = layout.dataBytes ~/ layout.blockAlign;
  int frameAt(Duration time) => math.min(
    frames,
    math.max(0, time.inMicroseconds * rate ~/ Duration.microsecondsPerSecond),
  );
  final first = frameAt(start);
  final last = frameAt(end);
  if (last <= first) return null;
  final bytes = (last - first) * layout.blockAlign;
  file.setPositionSync(layout.dataStart + first * layout.blockAlign);
  final samples = file.readSync(bytes);
  final pad = samples.length.isOdd ? 1 : 0;
  final fmtPad = fmt.length.isOdd ? 1 : 0;
  final out = ByteData(12 + 8 + fmt.length + fmtPad + 8 + samples.length + pad);
  void tag(int at, String text) {
    for (var i = 0; i < 4; i++) {
      out.setUint8(at + i, text.codeUnitAt(i));
    }
  }

  var at = 0;
  tag(at, 'RIFF');
  out.setUint32(at + 4, out.lengthInBytes - 8, Endian.little);
  tag(at + 8, 'WAVE');
  at = 12;
  tag(at, 'fmt ');
  out.setUint32(at + 4, fmt.length, Endian.little);
  at += 8;
  out.buffer.asUint8List().setRange(at, at + fmt.length, fmt);
  at += fmt.length + fmtPad;
  tag(at, 'data');
  out.setUint32(at + 4, samples.length, Endian.little);
  at += 8;
  out.buffer.asUint8List().setRange(at, at + samples.length, samples);
  return out.buffer.asUint8List();
}

/// The body of the `fmt ` chunk of the WAV whose leading bytes are [header].
Uint8List? _fmtChunk(Uint8List header) {
  final bytes = ByteData.sublistView(header);
  var offset = 12;
  while (offset + 8 <= header.length) {
    final id = String.fromCharCodes(header.sublist(offset, offset + 4));
    final size = bytes.getUint32(offset + 4, Endian.little);
    final body = offset + 8;
    if (id == 'fmt ') {
      if (size < 16 || body + size > header.length) return null;
      return Uint8List.fromList(header.sublist(body, body + size));
    }
    if (id == 'data') return null;
    offset = body + size + (size.isOdd ? 1 : 0);
  }
  return null;
}

/// The WAV at [path] from [start] to [end], read off the UI isolate; null
/// where it cannot be cut ([trimWavOf]).
Future<Uint8List?> trimWavFile(String path, Duration start, Duration end) =>
    runApart(() {
      final file = File(path).openSync();
      try {
        return trimWavOf(file, start, end);
      } finally {
        file.closeSync();
      }
    });
