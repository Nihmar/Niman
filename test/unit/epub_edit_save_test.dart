// Saving the changes of a book (#1533): the book is written again beside the
// old one, checked, and put in its place by the library's own operation; the
// old one goes to the trash once.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/core/files.dart';
import 'package:niman/src/core/settings/library_config_repo.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/db/indexer.dart';
import 'package:niman/src/epub/edit/epub_edit_refusal.dart';
import 'package:niman/src/epub/edit/epub_edit_save.dart';
import 'package:niman/src/epub/edit/epub_edit_verify.dart' show EpubVerifier;
import 'package:niman/src/epub/edit/epub_save_failure.dart';
import 'package:niman/src/epub/edit/zip_unsupported.dart';
import 'package:niman/src/library/file_changed_on_disk.dart';
import 'package:niman/src/library/note_op_seams.dart' show FileReplacement;
import 'package:niman/src/library/note_ops.dart';
import 'package:path/path.dart' as p;

import '../fakes/epub_zip.dart';
import '../fakes/zip_builder.dart';
import '../fakes/zip_inspect.dart';

Uint8List _bytes(String text) => Uint8List.fromList(utf8.encode(text));

/// Fails the check of the written book.
void _failingVerifier(String patched, Map<String, Uint8List> replaced) {
  throw const EpubSaveUnverified('on purpose');
}

/// Whether this machine lets a program make a symbolic link: on Windows that
/// takes a privilege.
final bool _canLink = () {
  final probe = Directory.systemTemp.createTempSync('niman_link_probe');
  try {
    File(p.join(probe.path, 't')).writeAsStringSync('t');
    Link(p.join(probe.path, 'l')).createSync(p.join(probe.path, 't'));
    return true;
  } on FileSystemException {
    return false;
  } finally {
    probe.deleteSync(recursive: true);
  }
}();

void main() {
  late Directory root;
  late Directory dbDir;
  late IndexDatabase db;
  late NoteOps ops;
  late List<String> hints;
  const book = 'Books/novel.epub';

  setUp(() async {
    root = Directory.systemTemp.createTempSync('niman_save_');
    dbDir = Directory.systemTemp.createTempSync('niman_save_db_');
    db = IndexDatabase(NativeDatabase(File(p.join(dbDir.path, 'test.sqlite'))));
    final indexer = Indexer(db);
    ops = NoteOps(
      root: root.path,
      db: db,
      indexer: indexer,
      config: LibraryConfigRepo(root.path),
    );
    hints = [];
    ops.syncHints = (path, kind, {fromPath}) => hints.add('${kind.name} $path');
    Directory(p.join(root.path, 'Books')).createSync();
    await indexer.fullScan(root.path);
  });

  tearDown(() async {
    await ops.writer.indexed;
    await db.close();
    root.deleteSync(recursive: true);
    dbDir.deleteSync(recursive: true);
  });

  String abs(String path) => p.join(root.path, path);

  /// The book of [parts] at [book], indexed.
  Future<void> install(List<ZipPart> parts) async {
    buildZip(parts, comment: 'kept').writeTo(abs(book));
    await ops.writer.indexed;
    await Indexer(db).fullScan(root.path);
  }

  Future<FileReplacement> save(
    Map<String, Uint8List> replacements, {
    DiskStamp? opened,
    EpubVerifier? verify,
    Future<FileReplacement> Function(File ready, DiskStamp opened)? publish,
  }) => saveEpubEdits(
    path: abs(book),
    opened: opened ?? DiskStamp.of(abs(book))!,
    replacements: replacements,
    publish:
        publish ??
        (ready, stamp) => ops.replaceFileWith(book, ready, unchanged: stamp),
    verify: verify,
  );

  /// Nothing of a write is left in the book's folder.
  void expectNoTemp() {
    final names = Directory(p.dirname(abs(book)))
        .listSync()
        .map((e) => p.basename(e.path))
        .toList();
    expect(names, ['novel.epub']);
  }

  test('saves: the book replaced, the old one in the trash', () async {
    await install(epubParts(streamed: true, extras: true));
    final before = File(abs(book)).readAsBytesSync();
    final stamp = DiskStamp.of(abs(book))!;
    final result = await save({'OEBPS/c2.xhtml': _bytes('<p>new</p>')});
    expect(result.trashed, isTrue);
    expect(result.stamp, isNotNull);
    expect(result.stamp!.sameAs(DiskStamp.of(abs(book))), isTrue);
    final out = ZipInspection.read(abs(book));
    expect(out.contents['OEBPS/c2.xhtml'], _bytes('<p>new</p>'));
    expect(out.fileOrder.first, 'mimetype');
    // The old book is in the trash, whole.
    final item = (await ops.trashItems()).single;
    expect(item.originalPath, book);
    expect(File(abs('.trash/${item.name}')).readAsBytesSync(), before);
    expect(hints, ['changed $book']);
    expectNoTemp();
    expect(stamp.sameAs(DiskStamp.of(abs(book))), isFalse);
  });

  test('nothing to replace is no save', () async {
    await install(epubParts());
    await expectLater(save({}), throwsArgumentError);
    expect(await ops.trashItems(), isEmpty);
  });

  test('every other entry is the bytes it was, header included', () async {
    final parts = epubParts(streamed: true, extras: true);
    await install(parts);
    final before = ZipInspection.read(abs(book));
    await save({'OEBPS/c1.xhtml': _bytes('<p>1</p>')});
    final out = ZipInspection.read(abs(book));
    for (final name in before.fileOrder) {
      if (name == 'OEBPS/c1.xhtml') continue;
      expect(out.records[name], before.records[name], reason: name);
      expect(out.rows[name], before.rows[name], reason: name);
    }
    // And the archive reads the same book.
    final read = ZipDecoder().decodeBytes(out.bytes);
    expect(read.length, before.fileOrder.length);
    expect(String.fromCharCodes(out.tail.sublist(22)), 'kept');
  });

  test('with the trash off nothing is kept, and it says so', () async {
    await install(epubParts());
    await ops.setTrashEnabled(enabled: false);
    final result = await save({'OEBPS/c2.xhtml': _bytes('<p>new</p>')});
    expect(result.trashed, isFalse);
    expect(await ops.trashItems(), isEmpty);
    expect(
      ZipInspection.read(abs(book)).contents['OEBPS/c2.xhtml'],
      _bytes('<p>new</p>'),
    );
    expectNoTemp();
  });

  test('several saves keep one original each', () async {
    await install(epubParts());
    await save({'OEBPS/c1.xhtml': _bytes('<p>a</p>')});
    await save({'OEBPS/c1.xhtml': _bytes('<p>b</p>')});
    expect(await ops.trashItems(), hasLength(2));
  });

  group('the book is not the one that was opened', () {
    test('changed before the save', () async {
      await install(epubParts());
      final opened = DiskStamp.of(abs(book))!;
      File(abs(book))
          .writeAsBytesSync([...File(abs(book)).readAsBytesSync(), 0]);
      final changed = File(abs(book)).readAsBytesSync();
      await expectLater(
        save({'OEBPS/c1.xhtml': _bytes('<p>x</p>')}, opened: opened),
        throwsA(isA<EpubChangedOnDisk>()),
      );
      expect(File(abs(book)).readAsBytesSync(), changed);
      expect(await ops.trashItems(), isEmpty);
      expectNoTemp();
    });

    test('changed while the new one was being written', () async {
      await install(epubParts());
      final opened = DiskStamp.of(abs(book))!;
      final original = File(abs(book)).readAsBytesSync();
      // A sync lands between the check in the isolate and the operation.
      await expectLater(
        save(
          {'OEBPS/c1.xhtml': _bytes('<p>x</p>')},
          opened: opened,
          publish: (ready, stamp) {
            File(abs(book)).writeAsBytesSync([...original, 1, 2, 3]);
            return ops.replaceFileWith(book, ready, unchanged: stamp);
          },
        ),
        throwsA(isA<FileChangedOnDisk>()),
      );
      expect(File(abs(book)).readAsBytesSync(), [...original, 1, 2, 3]);
      expect(await ops.trashItems(), isEmpty);
      expect(hints, isEmpty);
      expectNoTemp();
    });
  });

  group('a failure leaves the book and no temp', () {
    test('a name the book does not hold', () async {
      await install(epubParts());
      final before = File(abs(book)).readAsBytesSync();
      await expectLater(
        save({'OEBPS/none.xhtml': _bytes('<p>x</p>')}),
        throwsA(isA<ZipEntryNotReplaceable>()),
      );
      expect(File(abs(book)).readAsBytesSync(), before);
      expectNoTemp();
    });

    test('a check of the written book that fails', () async {
      await install(epubParts());
      final before = File(abs(book)).readAsBytesSync();
      await expectLater(
        save({'OEBPS/c1.xhtml': _bytes('<p>x</p>')}, verify: _failingVerifier),
        throwsA(isA<EpubSaveUnverified>()),
      );
      expect(File(abs(book)).readAsBytesSync(), before);
      expect(await ops.trashItems(), isEmpty);
      expectNoTemp();
    });

    test('a chapter that stopped being XML', () async {
      await install(epubParts());
      final before = File(abs(book)).readAsBytesSync();
      await expectLater(
        save({'OEBPS/c1.xhtml': _bytes('<p>unclosed')}),
        throwsA(isA<EpubSaveUnverified>()),
      );
      expect(File(abs(book)).readAsBytesSync(), before);
      expectNoTemp();
    });

    test('a publish that throws', () async {
      await install(epubParts());
      final before = File(abs(book)).readAsBytesSync();
      await expectLater(
        save({
          'OEBPS/c1.xhtml': _bytes('<p>x</p>'),
        }, publish: (ready, stamp) => throw StateError('no')),
        throwsStateError,
      );
      expect(File(abs(book)).readAsBytesSync(), before);
      expectNoTemp();
    });

    test('a book that is a folder in the index is refused by the ops', () {
      expect(
        () => ops.replaceFileWith('Books', File(abs('x'))),
        throwsArgumentError,
      );
    });
  });

  group('the book may not be edited', () {
    Future<void> refused(
      List<ZipPart> parts,
      EpubEditRefusal reason, {
      Map<String, Uint8List>? replacements,
    }) async {
      await install(parts);
      final before = File(abs(book)).readAsBytesSync();
      await expectLater(
        save(replacements ?? {'OEBPS/c1.xhtml': _bytes('<p>x</p>')}),
        throwsA(isA<EpubEditRefused>().having((e) => e.reason, 'r', reason)),
      );
      expect(File(abs(book)).readAsBytesSync(), before);
      expectNoTemp();
    }

    test('DRM, a signature, a licence, a zip it cannot write', () async {
      await refused(
        epubParts(
          metaInf: {
            'encryption.xml': encryptionXml({
              'OEBPS/c1.xhtml': 'http://www.w3.org/2001/04/xmlenc#aes128-cbc',
            }),
          },
        ),
        EpubEditRefusal.protected,
      );
      await refused(
        epubParts(metaInf: {'signatures.xml': '<s/>'}),
        EpubEditRefusal.signed,
      );
      await refused(
        epubParts(metaInf: {'license.lcpl': '{}'}),
        EpubEditRefusal.protected,
      );
      await refused([
        ...epubParts(),
        ZipPart('OEBPS/c3.xhtml', const []),
      ], EpubEditRefusal.unsupportedZip);
    });
  });

  group('obfuscated fonts', () {
    final fonts = {'OEBPS/a.otf': List.generate(3000, (i) => i % 256)};
    List<ZipPart> withFonts({String identifier = 'urn:uuid:1'}) => epubParts(
      identifier: identifier,
      extraFiles: fonts,
      metaInf: {
        'encryption.xml': encryptionXml({'OEBPS/a.otf': idpfObfuscation}),
      },
    );

    test('the book is edited normally and the font stays as it was', () async {
      await install(withFonts());
      final before = ZipInspection.read(abs(book));
      await save({'OEBPS/c1.xhtml': _bytes('<p>x</p>')});
      final out = ZipInspection.read(abs(book));
      expect(out.records['OEBPS/a.otf'], before.records['OEBPS/a.otf']);
      expect(out.contents['OEBPS/c1.xhtml'], _bytes('<p>x</p>'));
    });

    test('the font itself is never replaced', () async {
      await install(withFonts());
      await expectLater(
        save({'OEBPS/a.otf': Uint8List(10)}),
        throwsA(isA<ZipEntryNotReplaceable>()),
      );
      expectNoTemp();
    });

    test('the package identifier is the fonts key, and stays', () async {
      await install(withFonts());
      final opf = ZipInspection.read(abs(book)).contents['OEBPS/content.opf']!;
      final text = utf8.decode(opf);
      // The title may change; the identifier may not.
      await save({
        'OEBPS/content.opf': _bytes(text.replaceFirst('A Test Book', 'Other')),
      });
      await expectLater(
        save({
          'OEBPS/content.opf': _bytes(
            text.replaceFirst('urn:uuid:1', 'urn:uuid:2'),
          ),
        }),
        throwsA(isA<ZipEntryNotReplaceable>()),
      );
      expectNoTemp();
    });

    test('a book with no fonts may change its identifier', () async {
      await install(epubParts(identifier: 'urn:uuid:1'));
      final opf = utf8.decode(
        ZipInspection.read(abs(book)).contents['OEBPS/content.opf']!,
      );
      await save({
        'OEBPS/content.opf': _bytes(
          opf.replaceFirst('urn:uuid:1', 'urn:uuid:2'),
        ),
      });
    });
  });

  test('a book through a link is written where the link points', () async {
    await install(epubParts());
    final target = Directory(p.join(root.path, 'Elsewhere'))..createSync();
    File(abs(book)).renameSync(p.join(target.path, 'real.epub'));
    Link(abs(book)).createSync(p.join(target.path, 'real.epub'));
    // The index does not hold a link, so the publish is the file level one
    // the operation ends in.
    await save(
      {'OEBPS/c1.xhtml': _bytes('<p>L</p>')},
      publish: (ready, stamp) async =>
          (trashed: false, stamp: await publishTempFile(ready, abs(book))),
    );
    expect(FileSystemEntity.isLinkSync(abs(book)), isTrue);
    expect(
      ZipInspection.read(p.join(target.path, 'real.epub'))
          .contents['OEBPS/c1.xhtml'],
      _bytes('<p>L</p>'),
    );
    expect(Directory(target.path).listSync().map((e) => p.basename(e.path)), [
      'real.epub',
    ]);
    expect(Directory(p.dirname(abs(book))).listSync(), hasLength(1));
  }, skip: _canLink ? null : 'symbolic links need a privilege here');
}
