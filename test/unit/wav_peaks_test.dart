// The waveform of a voice clip (#1478): the loudness of a WAV along its
// length, read from the file in a few dozen peaks.
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/library/wav_peaks.dart';
import 'package:path/path.dart' as p;

/// A one-channel WAV of [samples] (-1 to 1), [bits] wide, with its 44-byte
/// header; [format] 3 writes IEEE floats, and [dataSize] overrides the size
/// the header gives the data.
Uint8List _wav(
  List<double> samples, {
  int bits = 16,
  int format = 1,
  int? dataSize,
}) {
  final step = bits ~/ 8;
  final out = ByteData(44 + samples.length * step);
  void tag(int at, String text) {
    for (var i = 0; i < 4; i++) {
      out.setUint8(at + i, text.codeUnitAt(i));
    }
  }

  tag(0, 'RIFF');
  out.setUint32(4, 36 + samples.length * step, Endian.little);
  tag(8, 'WAVE');
  tag(12, 'fmt ');
  out
    ..setUint32(16, 16, Endian.little)
    ..setUint16(20, format, Endian.little)
    ..setUint16(22, 1, Endian.little)
    ..setUint32(24, 16000, Endian.little)
    ..setUint32(28, 16000 * step, Endian.little)
    ..setUint16(32, step, Endian.little)
    ..setUint16(34, bits, Endian.little);
  tag(36, 'data');
  out.setUint32(40, dataSize ?? samples.length * step, Endian.little);
  for (final (i, sample) in samples.indexed) {
    final at = 44 + i * step;
    switch (bits) {
      case 8:
        out.setUint8(at, (sample * 127 + 128).round());
      case 16:
        out.setInt16(at, (sample * 32767).round(), Endian.little);
      case 24:
        final value = (sample * 8388607).round();
        final unsigned = value < 0 ? value + 0x1000000 : value;
        out
          ..setUint8(at, unsigned & 0xFF)
          ..setUint8(at + 1, (unsigned >> 8) & 0xFF)
          ..setUint8(at + 2, (unsigned >> 16) & 0xFF);
      case 32 when format == 3:
        out.setFloat32(at, sample, Endian.little);
      default:
        out.setInt32(at, (sample * 2147483647).round(), Endian.little);
    }
  }
  return out.buffer.asUint8List();
}

/// 64 stretches of 100 samples each: stretch `i` as loud as `levels[i % n]`.
List<double> _stretches(List<double> levels) => [
  for (var bar = 0; bar < 64; bar++)
    for (var i = 0; i < 100; i++)
      (i.isEven ? 1 : -1) * levels[bar % levels.length],
];

void main() {
  late Directory dir;
  setUp(() => dir = Directory.systemTemp.createTempSync('niman_peaks_'));
  tearDown(() => dir.deleteSync(recursive: true));

  List<double>? peaksOfBytes(Uint8List bytes) {
    final file = File(p.join(dir.path, 'a.wav'))..writeAsBytesSync(bytes);
    final open = file.openSync();
    try {
      return wavPeaksOf(open);
    } finally {
      open.closeSync();
    }
  }

  group('the layout', () {
    test('is read from the header', () {
      final bytes = _wav([0.1, 0.2, 0.3]);
      final layout = wavLayoutOf(bytes, bytes.length)!;
      expect(layout.dataStart, 44);
      expect(layout.dataBytes, 6);
      expect(layout.blockAlign, 2);
      expect(layout.bits, 16);
      expect(layout.float, isFalse);
    });

    test('falls back to the bytes on disk for a size nobody patched', () {
      final bytes = _wav([0.1, 0.2, 0.3], dataSize: 0);
      expect(wavLayoutOf(bytes, bytes.length)!.dataBytes, 6);
      final big = _wav([0.1, 0.2, 0.3], dataSize: 0xFFFFFFFF);
      expect(wavLayoutOf(big, big.length)!.dataBytes, 6);
    });

    test('is none for what is not a PCM WAV', () {
      expect(wavLayoutOf(Uint8List(8), 8), isNull);
      expect(wavLayoutOf(Uint8List.fromList(List.filled(64, 0)), 64), isNull);
      final adpcm = _wav([0.1], format: 2);
      expect(wavLayoutOf(adpcm, adpcm.length), isNull);
    });
  });

  group('the peaks', () {
    test('follow the loudness along the clip, the loudest being 1', () {
      final peaks = peaksOfBytes(_wav(_stretches([0.5, 0.25, 0.1])))!;
      expect(peaks, hasLength(wavPeakBars));
      expect(peaks[0], closeTo(1, 0.01));
      expect(peaks[1], closeTo(0.5, 0.01));
      expect(peaks[2], closeTo(0.2, 0.01));
      expect(peaks[3], closeTo(1, 0.01));
    });

    test('are the same for every width a sample is written in', () {
      for (final (bits, format) in [
        (8, 1),
        (16, 1),
        (24, 1),
        (32, 1),
        (32, 3),
      ]) {
        final peaks = peaksOfBytes(
          _wav(_stretches([0.8, 0.4]), bits: bits, format: format),
        )!;
        expect(
          peaks[0],
          closeTo(1, 0.02),
          reason: '$bits bits, format $format',
        );
        expect(
          peaks[1],
          closeTo(0.5, 0.03),
          reason: '$bits bits, format $format',
        );
      }
    });

    test('of silence are all zero, and of nothing there are none', () {
      expect(peaksOfBytes(_wav(List.filled(6400, 0))), everyElement(0));
      expect(peaksOfBytes(_wav(const [])), isNull);
    });

    test('of a clip shorter than the bars are still the bars', () {
      final peaks = peaksOfBytes(_wav([0.2, 0.9, 0.4]))!;
      expect(peaks, hasLength(wavPeakBars));
      expect(peaks.reduce((a, b) => a > b ? a : b), 1);
    });

    test('read only a window of a long stretch', () {
      // Each stretch is four windows long. The first is quiet in its window
      // and loud after it, which is not looked at; the rest are as loud as
      // 0.5 all through.
      const window = wavPeakWindowBytes ~/ 2;
      final samples = [
        for (var bar = 0; bar < wavPeakBars; bar++)
          for (var i = 0; i < window * 4; i++)
            if (bar != 0) 0.5 else if (i >= window) 0.9 else 0.1,
      ];
      final peaks = peaksOfBytes(_wav(samples))!;
      expect(peaks[0], closeTo(0.2, 0.01));
      expect(peaks[1], closeTo(1, 0.01));
    });
  });

  group('the files', () {
    test('are read off the UI isolate, the unreadable left out', () async {
      File(p.join(dir.path, 'a.wav')).writeAsBytesSync(_wav(_stretches([0.5])));
      File(p.join(dir.path, 'b.mp3')).writeAsBytesSync([1, 2, 3]);
      File(p.join(dir.path, 'c.wav')).writeAsBytesSync([1, 2, 3]);
      final read = await readWavPeaks([
        p.join(dir.path, 'a.wav'),
        p.join(dir.path, 'b.mp3'),
        p.join(dir.path, 'c.wav'),
        p.join(dir.path, 'gone.wav'),
      ]);
      expect(read.keys, [p.join(dir.path, 'a.wav')]);
      expect(read.values.single, hasLength(wavPeakBars));
    });
  });
}
