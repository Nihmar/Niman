/// The loudness of a WAV along its length (#1478): a few dozen peaks, for the
/// waveform a voice clip draws instead of a plain track.
library;

import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:niman/src/core/run_apart.dart';
import 'package:niman/src/library/wav_duration.dart' show wavHeaderProbeBytes;

/// How many peaks a clip's waveform has.
const int wavPeakBars = 64;

/// How many bytes of a bar's stretch are read for its peak: the whole of a
/// short stretch, the start of a long one. A clip an hour long would be read
/// whole otherwise, for a picture a few dozen bars wide.
const int wavPeakWindowBytes = 16 * 1024;

/// What a WAV's header says of how its samples are laid out.
typedef WavLayout = ({
  int dataStart,
  int dataBytes,
  int blockAlign,
  int bits,
  bool float,
});

/// The layout of the WAV whose leading [header] bytes are given and whose
/// file is [fileLength] long; null when it is not a RIFF/WAVE file of PCM
/// samples (8, 16, 24 or 32 bits, or 32-bit floats).
WavLayout? wavLayoutOf(Uint8List header, int fileLength) {
  if (header.length < 12) return null;
  final bytes = ByteData.sublistView(header);
  if (_tag(header, 0) != 'RIFF' || _tag(header, 8) != 'WAVE') return null;
  int? format;
  int? blockAlign;
  int? bits;
  var offset = 12;
  while (offset + 8 <= header.length) {
    final id = _tag(header, offset);
    final size = bytes.getUint32(offset + 4, Endian.little);
    final body = offset + 8;
    if (id == 'fmt ' && body + 16 <= header.length) {
      format = bytes.getUint16(body, Endian.little);
      blockAlign = bytes.getUint16(body + 12, Endian.little);
      bits = bytes.getUint16(body + 14, Endian.little);
    } else if (id == 'data') {
      if (format == null || blockAlign == null || bits == null) return null;
      // 1 is PCM, 3 is IEEE float, 0xFFFE says the real one in the extension
      // after: taken as PCM, which is what every recorder writes it for.
      final float = format == 3;
      if (format != 1 && format != 3 && format != 0xFFFE) return null;
      if (blockAlign == 0 || !_bitsRead.contains(bits)) return null;
      if (float && bits != 32) return null;
      final onDisk = fileLength - body;
      final dataBytes = size == 0 || size == 0xFFFFFFFF || size > onDisk
          ? onDisk
          : size;
      return (
        dataStart: body,
        dataBytes: dataBytes,
        blockAlign: blockAlign,
        bits: bits,
        float: float,
      );
    }
    // Chunks are word-aligned: an odd size carries one pad byte.
    offset = body + size + (size.isOdd ? 1 : 0);
  }
  return null;
}

const Set<int> _bitsRead = {8, 16, 24, 32};

/// The largest sample, as a fraction of the loudest a sample can be, among
/// the frames in [block] laid out as [layout] says: the peak of a stretch.
double wavPeakOf(Uint8List block, WavLayout layout) {
  final data = ByteData.sublistView(block);
  final step = layout.bits ~/ 8;
  var peak = 0.0;
  for (var at = 0; at + step <= block.length; at += step) {
    final double sample;
    if (layout.float) {
      sample = data.getFloat32(at, Endian.little).abs();
    } else {
      sample = switch (layout.bits) {
        8 => ((data.getUint8(at) - 128) / 128).abs(),
        16 => data.getInt16(at, Endian.little).abs() / 32768,
        24 => _int24(block, at).abs() / 8388608,
        _ => data.getInt32(at, Endian.little).abs() / 2147483648,
      };
    }
    if (sample.isFinite && sample > peak) peak = sample;
  }
  return math.min(peak, 1);
}

int _int24(Uint8List block, int at) {
  final value = (block[at + 2] << 16) | (block[at + 1] << 8) | block[at];
  return value >= 0x800000 ? value - 0x1000000 : value;
}

/// The peaks of the WAV in [file], [bars] of them, each 0 to 1 against the
/// loudest of them; null when it is no WAV that can be read, or holds no
/// sample.
List<double>? wavPeaksOf(RandomAccessFile file, {int bars = wavPeakBars}) {
  final length = file.lengthSync();
  final layout = wavLayoutOf(file.readSync(wavHeaderProbeBytes), length);
  if (layout == null || layout.dataBytes < layout.blockAlign) return null;
  final frames = layout.dataBytes ~/ layout.blockAlign;
  final peaks = <double>[];
  for (var bar = 0; bar < bars; bar++) {
    final first = frames * bar ~/ bars;
    final last = math.max(first + 1, frames * (bar + 1) ~/ bars);
    final span = (last - first) * layout.blockAlign;
    final window = math.min(span, wavPeakWindowBytes);
    final aligned = window - window % layout.blockAlign;
    file.setPositionSync(layout.dataStart + first * layout.blockAlign);
    final block = file.readSync(math.max(aligned, layout.blockAlign));
    peaks.add(block.isEmpty ? 0 : wavPeakOf(block, layout));
  }
  final loudest = peaks.fold<double>(0, math.max);
  if (loudest == 0) return List.filled(bars, 0);
  return [for (final peak in peaks) peak / loudest];
}

/// The peaks of the `.wav` files among [absolutePaths], read off the UI
/// isolate. Paths that are missing, unreadable or not a WAV that can be read
/// are left out.
Future<Map<String, List<double>>> readWavPeaks(List<String> absolutePaths) {
  final wavs = [
    for (final path in absolutePaths)
      if (path.toLowerCase().endsWith('.wav')) path,
  ];
  if (wavs.isEmpty) return Future.value(const {});
  return runApart(() => _probe(wavs));
}

Map<String, List<double>> _probe(List<String> paths) {
  final out = <String, List<double>>{};
  for (final path in paths) {
    RandomAccessFile? file;
    try {
      file = File(path).openSync();
      final peaks = wavPeaksOf(file);
      if (peaks != null) out[path] = peaks;
    } on FileSystemException {
      // A clip that is gone or unreadable simply has no waveform.
    } finally {
      file?.closeSync();
    }
  }
  return out;
}

String _tag(Uint8List bytes, int offset) =>
    String.fromCharCodes(bytes.sublist(offset, offset + 4));
