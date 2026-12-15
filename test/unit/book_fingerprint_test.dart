// What tells a book file's content apart without reading all of it (#1522).
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/shelf/book_fingerprint.dart';
import 'package:path/path.dart' as p;

void main() {
  late Directory dir;

  setUp(() => dir = Directory.systemTemp.createTempSync('niman_fp_'));
  tearDown(() => dir.deleteSync(recursive: true));

  Future<String> fingerprintOf(String name, List<int> bytes) async {
    final file = File(p.join(dir.path, name))..writeAsBytesSync(bytes);
    return await bookFingerprint(file.path);
  }

  Uint8List bytes(int length, {int? change, int value = 7}) {
    final out = Uint8List(length);
    for (var i = 0; i < length; i++) {
      out[i] = i * 31 % 251;
    }
    if (change != null) out[change] = out[change] ^ value;
    return out;
  }

  test('is the same for a file renamed or moved', () async {
    final first = await fingerprintOf('a.pdf', bytes(300000));
    Directory(p.join(dir.path, 'sub')).createSync();
    File(p.join(dir.path, 'a.pdf'))
        .renameSync(p.join(dir.path, 'sub', 'b.pdf'));
    expect(await bookFingerprint(p.join(dir.path, 'sub', 'b.pdf')), first);
  });

  test('is a SHA-256 in hex', () async {
    expect(
      await fingerprintOf('a', bytes(10)),
      matches(RegExp(r'^[0-9a-f]{64}$')),
    );
  });

  test('changes with a change at either end of a large file', () async {
    const size = 1 << 20;
    final base = await fingerprintOf('base', bytes(size));
    expect(await fingerprintOf('head', bytes(size, change: 0)), isNot(base));
    expect(
      await fingerprintOf('head2', bytes(size, change: 65535)),
      isNot(base),
    );
    expect(
      await fingerprintOf('tail', bytes(size, change: size - 1)),
      isNot(base),
    );
    expect(
      await fingerprintOf('tail2', bytes(size, change: size - 65536)),
      isNot(base),
    );
  });

  test('does not read the middle of a large file', () async {
    const size = 1 << 20;
    final base = await fingerprintOf('base', bytes(size));
    expect(await fingerprintOf('mid', bytes(size, change: size ~/ 2)), base);
  });

  test('changes with the size, whatever the ends say', () async {
    expect(
      await fingerprintOf('a', Uint8List(100000)),
      isNot(await fingerprintOf('b', Uint8List(100001))),
    );
  });

  test(
    'sees every byte of a file shorter than its two ends together',
    () async {
      for (final size in [0, 1, 65535, 65536, 65537, 100000, 131072, 131073]) {
        final base = await fingerprintOf('base$size', bytes(size));
        if (size == 0) continue;
        for (final at in {0, size ~/ 2, size - 1}) {
          expect(
            await fingerprintOf('c$size-$at', bytes(size, change: at)),
            size > 131072 && at == size ~/ 2 ? base : isNot(base),
            reason: 'byte $at of $size',
          );
        }
      }
    },
  );

  test('says a file that is not there as a file system error', () {
    expect(
      bookFingerprint(p.join(dir.path, 'missing.pdf')),
      throwsA(isA<FileSystemException>()),
    );
  });
}
