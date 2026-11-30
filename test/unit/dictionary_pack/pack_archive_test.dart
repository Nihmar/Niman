// The published archive (#1381): a gzipped tar the app unpacks as a stream.
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/dictionary/tar_unpacker.dart';
import 'package:path/path.dart' as p;

import '../../../tool/dictionary_pack/pack_archive.dart';

void main() {
  late Directory dir;
  setUp(() => dir = Directory.systemTemp.createTempSync('niman_archive'));
  tearDown(() => dir.deleteSync(recursive: true));

  test('a pack bigger than the buffers makes the round trip, '
      'smaller than its files', () async {
    final folder = Directory(p.join(dir.path, 'niman-xx'))..createSync();
    // A `.syn` of repeating records packs well; the `.dict.dz` stands for
    // data that is compressed already and does not.
    final syn = Uint8List(3 * (1 << 20) + 17);
    for (var i = 0; i < syn.length; i++) {
      syn[i] = 'talossa\u0000'.codeUnitAt(i % 8);
    }
    var seed = 7;
    final dz = Uint8List(1 << 20);
    for (var i = 0; i < dz.length; i++) {
      seed = (seed * 1103515245 + 12345) & 0x7fffffff;
      dz[i] = seed >> 16;
    }
    final files = {
      'niman-xx.ifo': Uint8List.fromList('ifo'.codeUnits),
      'niman-xx.idx': Uint8List(0),
      'niman-xx.syn': syn,
      'niman-xx.dict.dz': dz,
    };
    for (final MapEntry(:key, :value) in files.entries) {
      File(p.join(folder.path, key)).writeAsBytesSync(value);
    }

    final archive = File(p.join(dir.path, 'niman-xx.tar.gz'));
    writePackArchive(folder, 'niman-xx', archive);
    expect(archive.lengthSync(), lessThan(syn.length ~/ 2 + dz.length + 4096));
    expect(await readPackMemberNames(archive), files.keys.toList());

    final out = Directory(p.join(dir.path, 'out'));
    await TarUnpacker.unpack(archive, out);
    files.forEach((name, bytes) {
      expect(
        File(p.join(out.path, name)).readAsBytesSync(),
        bytes,
        reason: name,
      );
    });
  });

  test('the .ifo is read without inflating the rest', () async {
    final folder = Directory(p.join(dir.path, 'niman-xx'))..createSync();
    for (final name in ['ifo', 'idx', 'syn', 'dict.dz']) {
      File(p.join(folder.path, 'niman-xx.$name')).writeAsStringSync(name);
    }
    final archive = File(p.join(dir.path, 'niman-xx.tar.gz'));
    writePackArchive(folder, 'niman-xx', archive);
    final members = await readPackArchive(
      archive,
      wanted: (name) => name.endsWith('.ifo'),
      limit: 1,
    );
    expect(members.keys, ['niman-xx.ifo']);
    expect(String.fromCharCodes(members.values.single), 'ifo');
  });
}
