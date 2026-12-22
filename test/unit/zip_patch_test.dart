// A zip written again with some entries replaced (#1533): every other record
// is the bytes it was, header included.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/epub/edit/epub_edit_verify.dart';
import 'package:niman/src/epub/edit/epub_save_failure.dart';
import 'package:niman/src/epub/edit/zip_patch.dart';
import 'package:niman/src/epub/edit/zip_unsupported.dart';
import 'package:path/path.dart' as p;

import '../fakes/epub_zip.dart';
import '../fakes/zip_builder.dart';
import '../fakes/zip_inspect.dart';

Uint8List _bytes(String text) => Uint8List.fromList(utf8.encode(text));

void main() {
  late Directory dir;
  setUp(() => dir = Directory.systemTemp.createTempSync('niman_zip_patch_'));
  tearDown(() => dir.deleteSync(recursive: true));

  String path(String name) => p.join(dir.path, name);

  /// Patches [built] with [replacements]; the inspection of the result.
  ZipInspection patch(BuiltZip built, Map<String, Uint8List> replacements) {
    built.writeTo(path('in.zip'));
    patchZip(path('in.zip'), replacements, path('out.zip'));
    return ZipInspection.read(path('out.zip'));
  }

  /// Everything but [changed] is what it was: its record byte for byte, its
  /// row, its place.
  void expectUntouched(BuiltZip built, ZipInspection out, Set<String> changed) {
    final before = ZipInspection.read(path('in.zip'));
    expect(out.fileOrder, before.fileOrder);
    expect(out.directoryOrder, before.directoryOrder);
    for (final name in before.fileOrder) {
      if (changed.contains(name)) continue;
      expect(out.records[name], before.records[name], reason: name);
      expect(out.rows[name], before.rows[name], reason: name);
      expect(out.contents[name], before.contents[name], reason: name);
    }
  }

  test('one deflated chapter replaced, every other record as it was', () {
    final built = buildZip(epubParts());
    final out = patch(built, {'OEBPS/c2.xhtml': _bytes('<p>new text</p>')});
    expect(out.contents['OEBPS/c2.xhtml'], _bytes('<p>new text</p>'));
    expectUntouched(built, out, {'OEBPS/c2.xhtml'});
    expect(out.fileOrder.first, 'mimetype');
    // The archive reads it too.
    final read = ZipDecoder().decodeBytes(out.bytes);
    expect(
      utf8.decode(read.findFile('OEBPS/c2.xhtml')!.readBytes()!),
      '<p>new text</p>',
    );
    expect(read.findFile('OEBPS/c3.xhtml'), isNotNull);
  });

  test('the changed entry keeps its name, date, attributes and extra', () {
    final built = buildZip(epubParts(extras: true), comment: 'a comment');
    final out = patch(built, {'OEBPS/c1.xhtml': _bytes('<p>x</p>')});
    final before = ZipInspection.read(path('in.zip'));
    final row = out.rows['OEBPS/c1.xhtml']!;
    final old = before.rows['OEBPS/c1.xhtml']!;
    // Name length, extra length, comment length, attributes, date and time,
    // made-by version: not touched.
    for (final range in [(0, 6), (12, 16), (28, 42), (46, row.length)]) {
      expect(row.sublist(range.$1, range.$2), old.sublist(range.$1, range.$2));
    }
    final record = out.records['OEBPS/c1.xhtml']!;
    final oldRecord = before.records['OEBPS/c1.xhtml']!;
    // The local header keeps its date and time, name and extra field.
    expect(record.sublist(10, 14), oldRecord.sublist(10, 14));
    expect(
      record.sublist(26, 30 + 'OEBPS/c1.xhtml'.length + 9),
      oldRecord.sublist(26, 30 + 'OEBPS/c1.xhtml'.length + 9),
    );
  });

  test('the zip comment is kept, a signature in it too', () {
    final comment = [
      ...utf8.encode('see '),
      0x50, 0x4b, 0x05, 0x06, // an end record's signature
      ...List.filled(18, 0),
      ...utf8.encode(' there'),
    ];
    final built = buildZip(epubParts(), commentBytes: comment);
    final out = patch(built, {'OEBPS/c1.xhtml': _bytes('<p>x</p>')});
    final before = ZipInspection.read(path('in.zip'));
    expect(out.tail.sublist(22), comment);
    expect(out.tail.length, before.tail.length);
    expectUntouched(built, out, {'OEBPS/c1.xhtml'});
  });

  test('records with a data descriptor are copied with it', () {
    for (final signature in [true, false]) {
      final parts = [
        for (final part in epubParts(streamed: true))
          ZipPart(
            part.name,
            part.content,
            deflate: part.deflate,
            descriptor: part.name != 'mimetype',
            descriptorSignature: signature,
          ),
      ];
      final built = buildZip(parts);
      final out = patch(built, {'OEBPS/c2.xhtml': _bytes('<p>new</p>')});
      expectUntouched(built, out, {'OEBPS/c2.xhtml'});
      // The replaced one has its sizes in the header and no descriptor.
      final record = out.records['OEBPS/c2.xhtml']!;
      final flags = ByteData.sublistView(record).getUint16(6, Endian.little);
      expect(flags & 8, 0);
      expect(
        ByteData.sublistView(record).getUint32(18, Endian.little),
        greaterThan(0),
      );
      expect(out.contents['OEBPS/c2.xhtml'], _bytes('<p>new</p>'));
    }
  });

  test('a replaced entry that had a descriptor leaves no stray bytes', () {
    final built = buildZip(epubParts(streamed: true));
    final out = patch(built, {'OEBPS/c2.xhtml': _bytes('<p>new</p>')});
    final record = out.records['OEBPS/c2.xhtml']!;
    final view = ByteData.sublistView(record);
    final end =
        30 +
        view.getUint16(26, Endian.little) +
        view.getUint16(28, Endian.little) +
        view.getUint32(18, Endian.little);
    expect(record.length, end);
  });

  test('stored stays stored, deflated is deflated, empty is stored', () {
    final built = buildZip(epubParts());
    final out = patch(built, {
      'OEBPS/picture.png': Uint8List.fromList(List.filled(1000, 7)),
      'OEBPS/c1.xhtml': _bytes('<p>' * 200),
      'OEBPS/c3.xhtml': Uint8List(0),
    });
    int method(String name) =>
        ByteData.sublistView(out.records[name]!).getUint16(8, Endian.little);
    expect(method('OEBPS/picture.png'), 0);
    expect(out.records['OEBPS/picture.png']!.length, 30 + 17 + 1000);
    expect(method('OEBPS/c1.xhtml'), 8);
    expect(out.records['OEBPS/c1.xhtml']!.length, lessThan(30 + 14 + 600));
    expect(out.contents['OEBPS/c3.xhtml'], isEmpty);
    expect(method('OEBPS/c3.xhtml'), 0);
  });

  test('a zero-length entry is copied, and can be filled', () {
    final parts = [
      ...epubParts(),
      ZipPart('OEBPS/empty.txt', const [], deflate: false),
      ZipPart('OEBPS/empty-deflated.txt', const []),
    ];
    final built = buildZip(parts);
    final same = patch(built, {'OEBPS/c1.xhtml': _bytes('<p>x</p>')});
    expectUntouched(built, same, {'OEBPS/c1.xhtml'});
    final filled = patch(built, {
      'OEBPS/empty.txt': _bytes('now text'),
      'OEBPS/empty-deflated.txt': _bytes('now text too'),
    });
    expect(filled.contents['OEBPS/empty.txt'], _bytes('now text'));
    expect(filled.contents['OEBPS/empty-deflated.txt'], _bytes('now text too'));
    expectUntouched(built, filled, {
      'OEBPS/empty.txt',
      'OEBPS/empty-deflated.txt',
    });
  });

  test('folder entries are carried and a name with a slash is replaced', () {
    final parts = [
      ZipPart('mimetype', ascii.encode('application/epub+zip'), deflate: false),
      ZipPart('OEBPS/', const [], deflate: false),
      ZipPart('OEBPS/text/', const [], deflate: false),
      ZipPart('OEBPS/text/a.xhtml', _bytes('<p>a</p>')),
    ];
    final built = buildZip(parts);
    final out = patch(built, {'OEBPS/text/a.xhtml': _bytes('<p>b</p>')});
    expectUntouched(built, out, {'OEBPS/text/a.xhtml'});
    expect(out.contents['OEBPS/text/a.xhtml'], _bytes('<p>b</p>'));
    expect(
      () => patch(built, {'OEBPS/text/': _bytes('x')}),
      throwsA(isA<ZipEntryNotReplaceable>()),
    );
  });

  test('bytes between records and before the end are kept', () {
    final parts = [
      for (final part in epubParts())
        ZipPart(
          part.name,
          part.content,
          deflate: part.deflate,
          gapAfter: part.name == 'OEBPS/c2.xhtml' ? [1, 2, 3, 4, 5] : const [],
        ),
    ];
    final built = buildZip(
      parts,
      betweenDirectoryAndEnd: [9, 9, 9],
      comment: 'z',
    );
    final out = patch(built, {
      'OEBPS/c2.xhtml': _bytes('<p>new</p>'),
      'OEBPS/c1.xhtml': _bytes('<p>one</p>'),
    });
    expectUntouched(built, out, {'OEBPS/c2.xhtml', 'OEBPS/c1.xhtml'});
    expect(
      out.records['OEBPS/c2.xhtml']!.sublist(
        out.records['OEBPS/c2.xhtml']!.length - 5,
      ),
      [1, 2, 3, 4, 5],
    );
    final before = ZipInspection.read(path('in.zip'));
    // The end record says where the directory is, which moved.
    expect(out.tail.sublist(0, 19), before.tail.sublist(0, 19));
    expect(out.tail.sublist(23), before.tail.sublist(23));
  });

  test('a directory in another order than the file keeps its order', () {
    final built = buildZip(epubParts(), reverseDirectory: true);
    final out = patch(built, {'OEBPS/c2.xhtml': _bytes('<p>new</p>')});
    expectUntouched(built, out, {'OEBPS/c2.xhtml'});
    expect(out.directoryOrder.first, 'OEBPS/picture.png');
    expect(out.fileOrder.first, 'mimetype');
  });

  test('a replacement can be given twice by the same bytes, and nothing', () {
    final built = buildZip(epubParts());
    final out = patch(built, const {});
    expect(out.bytes, built.bytes);
  });

  group('refusals', () {
    // [early]: found in the directory, before the output is made. A zip
    // found damaged in the middle of the copy leaves a partial file when the
    // system will not let it go just then (a scanner holds it), for the
    // sweep of stale temp files.
    void refuses(BuiltZip built, ZipProblem problem, {bool early = true}) {
      built.writeTo(path('in.zip'));
      expect(
        () => patchZip(path('in.zip'), {
          'OEBPS/c1.xhtml': _bytes('x'),
        }, path('out.zip')),
        throwsA(
          isA<ZipUnsupported>().having((e) => e.problem, 'problem', problem),
        ),
      );
      if (early) expect(File(path('out.zip')).existsSync(), isFalse);
    }

    test('an entry encrypted by the zip', () {
      refuses(
        buildZip([
          for (final part in epubParts())
            ZipPart(
              part.name,
              part.content,
              deflate: part.deflate,
              flags: part.name == 'OEBPS/c3.xhtml' ? 1 : 0,
            ),
        ]),
        ZipProblem.encrypted,
      );
    });

    test('a Zip64 extra field', () {
      refuses(
        buildZip([
          for (final part in epubParts())
            ZipPart(
              part.name,
              part.content,
              deflate: part.deflate,
              centralExtra: part.name == 'OEBPS/c3.xhtml'
                  ? [1, 0, 8, 0, 0, 0, 0, 0, 0, 0, 0, 0]
                  : const [],
            ),
        ]),
        ZipProblem.zip64,
      );
    });

    test('a Zip64 end of directory', () {
      final built = buildZip(epubParts());
      final bytes = Uint8List.fromList(built.bytes);
      // The locator sits right before the end record.
      final end = bytes.length - 22;
      final locator = Uint8List(20);
      ByteData.sublistView(locator).setUint32(0, 0x07064b50, Endian.little);
      final zip = Uint8List.fromList([
        ...bytes.sublist(0, end),
        ...locator,
        ...bytes.sublist(end),
      ]);
      refuses(BuiltZip(zip, built.records), ZipProblem.zip64);
    });

    test('two entries with the same name', () {
      refuses(
        buildZip([
          ...epubParts(),
          ZipPart('OEBPS/c1.xhtml', _bytes('<p>again</p>')),
        ]),
        ZipProblem.duplicateName,
      );
    });

    test('a comment that ends in a whole end record is ambiguous', () {
      // Which of the two ends the zip is a question this writer will not
      // answer by a guess.
      final fake = Uint8List(22);
      ByteData.sublistView(fake).setUint32(0, 0x06054b50, Endian.little);
      refuses(buildZip(epubParts(), commentBytes: fake), ZipProblem.damaged);
    });

    test('two names that resolve to the same entry', () {
      refuses(
        buildZip([
          ...epubParts(),
          ZipPart(
            'OEBPS/c1.xhtml',
            _bytes('<p>again</p>'),
            nameBytes: utf8.encode('OEBPS/c1.xhtml'),
            flags: 0x800,
          ),
        ]),
        ZipProblem.duplicateName,
      );
    });

    test('bytes before the first record', () {
      refuses(buildZip(epubParts(), prefixBytes: 10), ZipProblem.prefixed);
    });

    test('a zip in several pieces', () {
      final built = buildZip(epubParts());
      final bytes = Uint8List.fromList(built.bytes);
      ByteData.sublistView(
        bytes,
        bytes.length - 22,
      ).setUint16(4, 1, Endian.little);
      refuses(BuiltZip(bytes, built.records), ZipProblem.multiDisk);
    });

    test('a directory that disagrees with a local header', () {
      final built = buildZip(epubParts());
      final bytes = Uint8List.fromList(built.bytes);
      // One letter of a name, in the record and not in the directory.
      final at = built.records['OEBPS/c1.xhtml']!.$1 + 30 + 6;
      bytes[at] = 0x58;
      refuses(BuiltZip(bytes, built.records), ZipProblem.damaged, early: false);
    });

    test('a directory that points past its place', () {
      final built = buildZip(epubParts());
      final bytes = Uint8List.fromList(built.bytes);
      final (start, _) = built.records['OEBPS/c1.xhtml']!;
      // The record's first four bytes are not a signature.
      bytes[start] = 0;
      refuses(BuiltZip(bytes, built.records), ZipProblem.damaged, early: false);
    });

    test('not a zip', () {
      File(path('in.zip')).writeAsBytesSync(List.filled(500, 3));
      expect(
        () => patchZip(path('in.zip'), const {}, path('out.zip')),
        throwsA(
          isA<ZipUnsupported>().having(
            (e) => e.problem,
            'problem',
            ZipProblem.notAZip,
          ),
        ),
      );
    });
  });

  group('names', () {
    test('a name the book does not hold, mimetype and folders', () {
      buildZip(epubParts()).writeTo(path('in.zip'));
      for (final name in ['OEBPS/none.xhtml', 'mimetype', 'oebps/c1.xhtml']) {
        expect(
          () => patchZip(path('in.zip'), {name: _bytes('x')}, path('out.zip')),
          throwsA(isA<ZipEntryNotReplaceable>()),
          reason: name,
        );
      }
      expect(File(path('out.zip')).existsSync(), isFalse);
    });

    test('a name in code page 437 is the one the archive resolves', () {
      // "caf" and an e with an acute accent: byte 0x82 in code page 437, an
      // invalid UTF-8 sequence.
      const cp437 = [0x63, 0x61, 0x66, 0x82];
      final built = buildZip([
        ...epubParts(),
        ZipPart('café', _bytes('old'), nameBytes: cp437),
      ])..writeTo(path('in.zip'));
      final archive = ZipDecoder().decodeBytes(built.bytes);
      final resolved = archive.files.last.name;
      expect(resolved, 'caf\u00e9');
      patchZip(path('in.zip'), {resolved: _bytes('new')}, path('out.zip'));
      final out = ZipInspection.read(path('out.zip'));
      expect(out.contents[resolved], _bytes('new'));
    });

    test('a UTF-8 name, with the flag and without it', () {
      final built = buildZip([
        ...epubParts(),
        ZipPart('OEBPS/a\u00e8.xhtml', _bytes('a'), flags: 0x800),
        ZipPart('OEBPS/b\u00e8.xhtml', _bytes('b')),
      ])..writeTo(path('in.zip'));
      final names = ZipDecoder()
          .decodeBytes(built.bytes)
          .files
          .map((f) => f.name)
          .toList();
      expect(
        names,
        containsAll(['OEBPS/a\u00e8.xhtml', 'OEBPS/b\u00e8.xhtml']),
      );
      patchZip(path('in.zip'), {
        'OEBPS/a\u00e8.xhtml': _bytes('A'),
        'OEBPS/b\u00e8.xhtml': _bytes('B'),
      }, path('out.zip'));
      final out = ZipInspection.read(path('out.zip'));
      expect(out.contents['OEBPS/a\u00e8.xhtml'], _bytes('A'));
      expect(out.contents['OEBPS/b\u00e8.xhtml'], _bytes('B'));
    });

    test('a Unicode Path field names the entry as the archive does', () {
      const name = [0x63, 0x61, 0x66, 0x82];
      final path8 = utf8.encode('caf\u00e9');
      final crc = getCrc32(name);
      final field = [
        0x75, 0x70, // id
        ...[(5 + path8.length) & 0xFF, 0],
        1,
        crc & 0xFF, (crc >> 8) & 0xFF, (crc >> 16) & 0xFF, (crc >> 24) & 0xFF,
        ...path8,
      ];
      final built = buildZip([
        ...epubParts(),
        ZipPart('x', _bytes('old'), nameBytes: name, centralExtra: field),
      ])..writeTo(path('in.zip'));
      final resolved = ZipDecoder().decodeBytes(built.bytes).files.last.name;
      patchZip(path('in.zip'), {resolved: _bytes('new')}, path('out.zip'));
      expect(
        ZipInspection.read(path('out.zip')).contents[resolved],
        _bytes('new'),
      );
    });
  });

  group('entries added and taken out (a cover)', () {
    ZipInspection change(
      BuiltZip built, {
      Map<String, Uint8List> replaced = const {},
      Map<String, Uint8List> added = const {},
      Set<String> removed = const {},
    }) {
      built.writeTo(path('in.zip'));
      patchZip(
        path('in.zip'),
        replaced,
        path('out.zip'),
        added: added,
        removed: removed,
      );
      verifyPatchedZip(
        path('in.zip'),
        path('out.zip'),
        replaced,
        added: added,
        removed: removed,
      );
      return ZipInspection.read(path('out.zip'));
    }

    test('a new file is last, stored, and every record is as it was', () {
      final built = buildZip(epubParts(streamed: true), comment: 'a comment');
      final out = change(built, added: {'OEBPS/cover.jpg': _bytes('picture')});
      final before = ZipInspection.read(path('in.zip'));
      expect(out.fileOrder, [...before.fileOrder, 'OEBPS/cover.jpg']);
      expect(out.directoryOrder, [...before.directoryOrder, 'OEBPS/cover.jpg']);
      for (final name in before.fileOrder) {
        expect(out.records[name], before.records[name], reason: name);
        expect(out.rows[name], before.rows[name], reason: name);
      }
      // The comment follows the end record.
      expect(out.tail.sublist(22), before.tail.sublist(22));
      final read = ZipDecoder().decodeBytes(out.bytes, verify: true);
      final file = read.findFile('OEBPS/cover.jpg')!;
      expect(file.compression, CompressionType.none);
      expect(file.readBytes(), _bytes('picture'));
      expect(read.length, before.fileOrder.length + 1);
    });

    test('a file taken out leaves the others as they were', () {
      final built = buildZip(epubParts(extras: true));
      final out = change(built, removed: {'OEBPS/c1.xhtml'});
      final before = ZipInspection.read(path('in.zip'));
      expect(out.fileOrder, [...before.fileOrder]..remove('OEBPS/c1.xhtml'));
      expect(out.fileOrder.first, 'mimetype');
      for (final name in out.fileOrder) {
        expect(out.records[name], before.records[name], reason: name);
        expect(out.rows[name], before.rows[name], reason: name);
      }
      expect(ZipDecoder().decodeBytes(out.bytes).length, out.fileOrder.length);
    });

    test('all three at once, the new name not ASCII', () {
      final out = change(
        buildZip(epubParts()),
        replaced: {'OEBPS/content.opf': _bytes('<package/>')},
        added: {'OEBPS/im\u00e0genes/cover.png': _bytes('png')},
        removed: {'OEBPS/picture.png'},
      );
      expect(out.contents['OEBPS/content.opf'], _bytes('<package/>'));
      expect(out.contents.containsKey('OEBPS/picture.png'), isFalse);
      final read = ZipDecoder().decodeBytes(out.bytes);
      expect(
        read.findFile('OEBPS/im\u00e0genes/cover.png')!.readBytes(),
        _bytes('png'),
      );
    });

    test('mimetype is not taken out, nor a name added twice', () {
      buildZip(epubParts()).writeTo(path('in.zip'));
      for (final call in [
        () => patchZip(
          path('in.zip'),
          {},
          path('out.zip'),
          removed: {'mimetype'},
        ),
        () => patchZip(
          path('in.zip'),
          {},
          path('out.zip'),
          added: {'OEBPS/c1.xhtml': _bytes('x')},
        ),
      ]) {
        expect(call, throwsA(isA<ZipEntryNotReplaceable>()));
      }
      expect(File(path('out.zip')).existsSync(), isFalse);
    });

    test('a file added or taken out unasked fails the check', () {
      buildZip(epubParts()).writeTo(path('in.zip'));
      patchZip(
        path('in.zip'),
        {},
        path('out.zip'),
        added: {'OEBPS/cover.jpg': _bytes('picture')},
      );
      expect(
        () => verifyPatchedZip(path('in.zip'), path('out.zip'), {}),
        throwsA(isA<EpubSaveUnverified>()),
      );
      expect(
        () => verifyPatchedZip(
          path('in.zip'),
          path('out.zip'),
          {},
          added: {'OEBPS/cover.jpg': _bytes('another')},
        ),
        throwsA(isA<EpubSaveUnverified>()),
      );
    });
  });

  test('a name that is not there fails before the output is touched', () {
    buildZip(epubParts()).writeTo(path('in.zip'));
    File(path('out.zip')).writeAsStringSync('old');
    expect(
      () => patchZip(path('in.zip'), {'nope': _bytes('x')}, path('out.zip')),
      throwsA(isA<ZipEntryNotReplaceable>()),
    );
    expect(File(path('out.zip')).readAsStringSync(), 'old');
  });
}
