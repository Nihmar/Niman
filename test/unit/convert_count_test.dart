// How many notes folders hold (#1548): counted as the conversion walks, off
// the UI isolate.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/convert/convert_count.dart';
import 'package:path/path.dart' as p;

void main() {
  late Directory lib;

  setUp(() async {
    lib = await Directory.systemTemp.createTemp('niman_count_');
    for (final path in [
      'a.md',
      'B.MD',
      'pic.png',
      p.join('Trips', 'one.md'),
      p.join('Trips', 'Deep', 'two.md'),
      p.join('Trips', 'Deep', 'page.html'),
      p.join('.niman', 'trash', 'gone.md'),
      p.join('Trips', '.hidden.md'),
    ]) {
      final file = File(p.join(lib.path, path));
      await file.parent.create(recursive: true);
      await file.writeAsString('# note\n');
    }
  });

  tearDown(() => lib.delete(recursive: true));

  test('counts the Markdown notes at any depth, hidden ones not', () async {
    expect(await countNotesOnDisk(lib.path, ['']), 4);
    expect(await countNotesOnDisk(lib.path, ['Trips']), 2);
    expect(await countNotesOnDisk(lib.path, ['Trips/Deep']), 1);
  });

  test('adds up folders, and a folder that is gone holds none', () async {
    expect(await countNotesOnDisk(lib.path, ['Trips/Deep', 'Missing']), 1);
    expect(await countNotesOnDisk(lib.path, const []), 0);
  });
}
