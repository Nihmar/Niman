// Cutting a WAV clip to a stretch of it (#1478): the samples between two
// times, in a WAV of their own, copied as they were.
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/library/wav_duration.dart';
import 'package:niman/src/library/wav_peaks.dart';
import 'package:niman/src/library/wav_trim.dart';
import 'package:niman/src/ui/kinds/audio_trimming.dart';
import 'package:path/path.dart' as p;

import '../fakes/fake_library_session.dart';

/// A one-second-a-10-frames WAV (10 frames a second) of 16-bit mono: frame
/// `i` holds the sample `i + 1`, so what a cut kept can be read back.
Uint8List _wav({int frames = 100, int rate = 10, bool extra = false}) {
  final data = frames * 2;
  final out = ByteData(44 + (extra ? 12 : 0) + data);
  void tag(int at, String text) {
    for (var i = 0; i < 4; i++) {
      out.setUint8(at + i, text.codeUnitAt(i));
    }
  }

  tag(0, 'RIFF');
  out.setUint32(4, out.lengthInBytes - 8, Endian.little);
  tag(8, 'WAVE');
  var at = 12;
  if (extra) {
    // A chunk before `fmt `, as some recorders write one.
    tag(at, 'LIST');
    out.setUint32(at + 4, 4, Endian.little);
    at += 12;
  }
  tag(at, 'fmt ');
  out
    ..setUint32(at + 4, 16, Endian.little)
    ..setUint16(at + 8, 1, Endian.little)
    ..setUint16(at + 10, 1, Endian.little)
    ..setUint32(at + 12, rate, Endian.little)
    ..setUint32(at + 16, rate * 2, Endian.little)
    ..setUint16(at + 20, 2, Endian.little)
    ..setUint16(at + 22, 16, Endian.little);
  tag(at + 24, 'data');
  out.setUint32(at + 28, data, Endian.little);
  for (var i = 0; i < frames; i++) {
    out.setInt16(at + 32 + i * 2, i + 1, Endian.little);
  }
  return out.buffer.asUint8List();
}

void main() {
  late Directory dir;
  setUp(() => dir = Directory.systemTemp.createTempSync('niman_trim_'));
  tearDown(() => dir.deleteSync(recursive: true));

  Uint8List? trim(Uint8List wav, Duration start, Duration end) {
    final file = File(p.join(dir.path, 'a.wav'))..writeAsBytesSync(wav);
    final open = file.openSync();
    try {
      return trimWavOf(open, start, end);
    } finally {
      open.closeSync();
    }
  }

  List<int> samples(Uint8List wav) {
    final layout = wavLayoutOf(wav, wav.length)!;
    final data = ByteData.sublistView(wav);
    return [
      for (var i = 0; i < layout.dataBytes ~/ 2; i++)
        data.getInt16(layout.dataStart + i * 2, Endian.little),
    ];
  }

  test('keeps the samples between the two times, as they were', () {
    final cut = trim(
      _wav(),
      const Duration(seconds: 2),
      const Duration(seconds: 5),
    )!;
    expect(samples(cut), [for (var i = 21; i <= 50; i++) i]);
  });

  test('is a WAV the others read: its length, its sizes, its format', () {
    final cut = trim(
      _wav(),
      const Duration(seconds: 2),
      const Duration(seconds: 5),
    )!;
    expect(wavDurationOf(cut, cut.length), const Duration(seconds: 3));
    final header = ByteData.sublistView(cut);
    expect(header.getUint32(4, Endian.little), cut.length - 8);
    final layout = wavLayoutOf(cut, cut.length)!;
    expect((layout.bits, layout.blockAlign, layout.float), (16, 2, false));
    // The file is as long as its header says, and no more.
    expect(layout.dataStart + layout.dataBytes, cut.length);
  });

  test('keeps the rate the clip had, a chunk before its format or not', () {
    final cut = trim(
      _wav(extra: true, rate: 20, frames: 200),
      const Duration(seconds: 1),
      const Duration(seconds: 2),
    )!;
    expect(wavDurationOf(cut, cut.length), const Duration(seconds: 1));
    expect(samples(cut).first, 21);
    expect(samples(cut), hasLength(20));
  });

  test('is kept within the clip: a stretch past its end ends at it', () {
    final cut = trim(
      _wav(),
      const Duration(seconds: 8),
      const Duration(hours: 1),
    )!;
    expect(samples(cut), [for (var i = 81; i <= 100; i++) i]);
    final whole = trim(_wav(), Duration.zero, const Duration(hours: 1))!;
    expect(samples(whole), [for (var i = 1; i <= 100; i++) i]);
  });

  test('is none where nothing is left, or the clip is no PCM WAV', () {
    expect(
      trim(_wav(), const Duration(seconds: 3), const Duration(seconds: 3)),
      isNull,
    );
    expect(
      trim(_wav(), const Duration(seconds: 5), const Duration(seconds: 2)),
      isNull,
    );
    expect(
      trim(_wav(), const Duration(hours: 1), const Duration(hours: 2)),
      isNull,
    );
    expect(
      trim(
        Uint8List.fromList(List.filled(80, 7)),
        Duration.zero,
        const Duration(seconds: 1),
      ),
      isNull,
    );
  });

  test('is cut off the UI isolate, from the file', () async {
    final file = File(p.join(dir.path, 'b.wav'))..writeAsBytesSync(_wav());
    final cut = await trimWavFile(
      file.path,
      const Duration(seconds: 1),
      const Duration(seconds: 2),
    );
    expect(samples(cut!), [for (var i = 11; i <= 20; i++) i]);
    expect(
      await trimWavFile(
        p.join(dir.path, 'gone.wav'),
        Duration.zero,
        const Duration(seconds: 1),
      ).then((_) => 'cut', onError: (_) => 'failed'),
      'failed',
    );
  });

  group('the library', () {
    late FakeLibrarySession session;
    late AudioTrimming trimming;
    setUp(() async {
      session = FakeLibrarySession();
      await session.open(dir.path, create: false);
      Directory(p.join(dir.path, 'assets')).createSync();
      File(p.join(dir.path, 'assets', 'a.wav')).writeAsBytesSync(_wav());
      await session.seedFile('assets/a.wav');
      trimming = AudioTrimming(
        libraryRoot: dir.path,
        attachmentsFolder: 'assets',
        session: () => session,
      );
    });

    test('a copy is a clip of the library, the original untouched', () async {
      final relative = await trimming.saveCopy(
        p.join(dir.path, 'assets', 'a.wav'),
        const Duration(seconds: 2),
        const Duration(seconds: 5),
      );
      final copy = File(p.join(dir.path, relative));
      expect(copy.existsSync(), isTrue);
      expect(relative, isNot('assets/a.wav'));
      expect(samples(copy.readAsBytesSync()), [
        for (var i = 21; i <= 50; i++) i,
      ]);
      expect(
        File(p.join(dir.path, 'assets', 'a.wav')).readAsBytesSync(),
        _wav(),
      );
    });

    test(
      'a replacement is written under the name, the old one trashed',
      () async {
        await trimming.replace(
          p.join(dir.path, 'assets', 'a.wav'),
          const Duration(seconds: 2),
          const Duration(seconds: 5),
        );
        final kept = File(p.join(dir.path, 'assets', 'a.wav'))
            .readAsBytesSync();
        expect(samples(kept), [for (var i = 21; i <= 50; i++) i]);
        expect(
          (await session.trashItems()).single.originalPath,
          'assets/a.wav',
        );
      },
    );

    test('is offered where the library keeps a trash', () async {
      expect(await trimming.canReplace(), isTrue);
      await session.setTrashEnabled(enabled: false);
      expect(await trimming.canReplace(), isFalse);
    });

    test('says when the clip cannot be cut', () async {
      File(p.join(dir.path, 'assets', 'b.wav')).writeAsBytesSync([1, 2, 3]);
      await expectLater(
        trimming.replace(
          p.join(dir.path, 'assets', 'b.wav'),
          Duration.zero,
          const Duration(seconds: 1),
        ),
        throwsFormatException,
      );
    });
  });
}
