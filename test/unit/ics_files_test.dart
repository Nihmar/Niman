// The disk side of the .ics import and export (#1491): the library's own
// calendar.txt, written once, kept byte for byte where nothing is added.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/calendar/ics_files.dart';
import 'package:path/path.dart' as p;

void main() {
  late Directory dir;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('niman_ics_');
  });

  tearDown(() => dir.delete(recursive: true));

  File calendar() => File(p.join(dir.path, 'calendar.txt'));

  String source(String body) {
    final file = File(p.join(dir.path, 'in.ics'))
      ..writeAsStringSync(
        'BEGIN:VCALENDAR\r\nVERSION:2.0\r\n$body\r\nEND:VCALENDAR\r\n',
      );
    return file.path;
  }

  test(
    'an import makes calendar.txt, and a second one leaves it alone',
    () async {
      final path = source(
        'BEGIN:VEVENT\r\nUID:a\r\nDTSTART;VALUE=DATE:20260512\r\n'
        'SUMMARY:Holiday\r\nEND:VEVENT',
      );
      final first = await importIcsFile(root: dir.path, source: path);
      expect(first.imported, 1);
      final written = calendar().readAsBytesSync();
      expect(utf8.decode(written), contains('Holiday.'));

      final stamp = calendar().lastModifiedSync();
      final second = await importIcsFile(root: dir.path, source: path);
      expect(second.imported, 0);
      expect(second.duplicates, 1);
      expect(calendar().readAsBytesSync(), written);
      expect(calendar().lastModifiedSync(), stamp);
    },
  );

  test('a calendar.txt that is not UTF-8 is refused, not rewritten', () async {
    calendar().writeAsBytesSync([0x32, 0x30, 0xff, 0xfe]);
    final path = source(
      'BEGIN:VEVENT\r\nUID:a\r\nDTSTART;VALUE=DATE:20260512\r\n'
      'SUMMARY:Holiday\r\nEND:VEVENT',
    );
    await expectLater(
      importIcsFile(root: dir.path, source: path),
      throwsA(isA<StateError>()),
    );
    expect(calendar().readAsBytesSync(), [0x32, 0x30, 0xff, 0xfe]);
  });

  test('an export reads the library file, a range at a time', () async {
    calendar().writeAsStringSync(
      '2026-05-12 w20 Tue  9 Standup.\n2026-06-30 w27 Tue  Late.\n',
    );
    final all = await exportIcsFile(root: dir.path);
    expect(all.events, 2);
    final some = await exportIcsFile(
      root: dir.path,
      from: DateTime(2026, 5),
      to: DateTime(2026, 5, 31),
    );
    expect(some.events, 1);
    expect(utf8.decode(some.bytes), contains('SUMMARY:Standup'));
  });

  test(
    'an export of a library with no calendar.txt is an empty calendar',
    () async {
      final made = await exportIcsFile(root: dir.path);
      expect(made.events, 0);
      expect(utf8.decode(made.bytes), startsWith('BEGIN:VCALENDAR'));
    },
  );
}
