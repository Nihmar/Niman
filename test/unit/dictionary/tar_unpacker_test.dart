// The unpacker of a downloaded pack (#1382): the archive came from the
// network, so what it will not write matters as much as what it does.
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/dictionary/tar_unpacker.dart';
import 'package:path/path.dart' as p;

import 'pack_tar.dart';

void main() {
  late Directory dir;
  late Directory out;
  setUp(() {
    dir = Directory.systemTemp.createTempSync('niman_tar');
    out = Directory(p.join(dir.path, 'out'));
  });
  tearDown(() => dir.deleteSync(recursive: true));

  File write(List<int> bytes) =>
      File(p.join(dir.path, 'a.tar.gz'))..writeAsBytesSync(bytes);

  Future<void> expectRefused(File archive, [bool Function(String)? accepts]) {
    return expectLater(
      TarUnpacker.unpack(archive, out, accepts: accepts),
      throwsA(isA<FormatException>()),
    );
  }

  test('a pack as the pipeline archives it is unpacked file by file', () async {
    final tar = await fixtureTar(dir);
    final names = await TarUnpacker.unpack(tar, out);
    expect(names, [
      'niman-it.ifo',
      'niman-it.idx',
      'niman-it.syn',
      'niman-it.dict.dz',
    ]);
    for (final name in names) {
      final source = File(
        p.join('test', 'fixtures', 'dictionary', 'niman-it', name),
      );
      expect(
        File(p.join(out.path, name)).readAsBytesSync(),
        source.readAsBytesSync(),
        reason: name,
      );
    }
  });

  test('a member bigger than the copy buffer arrives whole', () async {
    final big = List<int>.generate((1 << 20) * 2 + 777, (i) => i % 251);
    final names = await TarUnpacker.unpack(
      write(
        tarBytes([
          (name: 'big.bin', data: big),
          (name: 'b', data: [1]),
        ]),
      ),
      out,
    );
    expect(names, ['big.bin', 'b']);
    expect(File(p.join(out.path, 'big.bin')).readAsBytesSync(), big);
  });

  test('a member that does not compress arrives whole', () async {
    // Bytes from a generator no compressor can model: the gzip stream is as
    // long as the data, so chunks of both sizes cross the member's edges.
    var seed = 12345;
    final noise = Uint8List(300000);
    for (var i = 0; i < noise.length; i++) {
      seed = (seed * 1103515245 + 12345) & 0x7fffffff;
      noise[i] = seed >> 16;
    }
    await TarUnpacker.unpack(
      write(tarBytes([(name: 'noise', data: noise)])),
      out,
    );
    expect(File(p.join(out.path, 'noise')).readAsBytesSync(), noise);
  });

  test('an archive cut inside a member is refused', () async {
    final tar = await fixtureTar(dir);
    // Cut the gzip stream, as a download that stopped would leave it.
    final bytes = tar.readAsBytesSync();
    await expectRefused(write(bytes.sublist(0, 60)));
    await expectRefused(write(bytes.sublist(0, bytes.length ~/ 2)));
  });

  test('an archive whose tar is cut at a member boundary has no end marker: '
      'refused', () async {
    final bytes = tarBytes([
      (name: 'a', data: [1, 2, 3]),
    ], endMarker: false);
    await expectRefused(write(bytes));
    await expectRefused(write(bytes.sublist(0, 20)));
    await expectRefused(write(const []));
  });

  test('a tar that is not gzipped is refused', () async {
    await expectRefused(
      write(
        tarBytes([
          (name: 'a', data: [1]),
        ], gzipped: false),
      ),
    );
    await expectRefused(write('not an archive at all'.codeUnits));
  });

  test('a gzip stream damaged inside, or in its trailer, is refused', () async {
    final good = tarBytes([(name: 'a', data: List<int>.filled(5000, 7))]);
    // The trailer holds the CRC-32 of the data, then its length.
    final badCrc = Uint8List.fromList(good)..[good.length - 8] ^= 0xff;
    await expectRefused(write(badCrc));
    // A flipped byte inside the deflate data.
    final damaged = Uint8List.fromList(good)..[good.length ~/ 2] ^= 0xff;
    await expectRefused(write(damaged));
  });

  test('a damaged header is refused', () async {
    await expectRefused(
      write(
        tarBytes([
          (name: 'a', data: [1]),
        ], corruptChecksum: true),
      ),
    );
  });

  test('only plain files with a bare name are written', () async {
    for (final name in [
      '../evil',
      'sub/dir',
      r'sub\dir',
      'C:evil',
      '.hidden',
    ]) {
      await expectRefused(
        write(
          tarBytes([
            (name: name, data: [1]),
          ]),
        ),
      );
    }
    // A directory, a symbolic link, an extended header.
    for (final type in ['5', '2', 'x']) {
      await expectRefused(
        write(tarBytes([(name: 'a', data: const [])], type: type)),
      );
    }
    expect(File(p.join(dir.path, 'evil')).existsSync(), isFalse);
  });

  test(
    'a name the caller does not expect is refused before it is written',
    () async {
      final archive = write(
        tarBytes([
          (name: 'niman-it.ifo', data: [1]),
          (name: 'surprise.exe', data: [2]),
        ]),
      );
      await expectRefused(archive, (name) => name.startsWith('niman-it.'));
      expect(File(p.join(out.path, 'surprise.exe')).existsSync(), isFalse);
    },
  );

  test('a member named twice is refused', () async {
    await expectRefused(
      write(
        tarBytes([
          (name: 'a', data: [1]),
          (name: 'a', data: [2]),
        ]),
      ),
    );
  });
}
