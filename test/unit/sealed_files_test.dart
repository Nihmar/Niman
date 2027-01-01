import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/core/run_apart.dart';
import 'package:niman/src/core/sealed/library_seal.dart';
import 'package:niman/src/core/sealed/sealed_files.dart';
import 'package:niman/src/core/sealed/sealed_format.dart';
import 'package:path/path.dart' as p;

void main() {
  late Directory outside;
  late String root;
  late Uint8List key;

  setUp(() {
    outside = Directory.systemTemp.createTempSync('niman-sealed-');
    root = p.join(outside.path, 'Notes');
    Directory(root).createSync();
    key = sealedRandom(32);
    SealedFiles.roots = [(path: root, key: key)];
  });

  tearDown(() {
    SealedFiles.roots = const [];
    outside.deleteSync(recursive: true);
  });

  String at(String name) => p.joinAll([root, ...name.split('/')]);

  test('a file is encrypted on the disk and nowhere else', () async {
    await File(at('a/b.md')).create(recursive: true);
    await File(at('a/b.md')).writeAsString('the secret');
    expect(File(at('a/b.md')).readAsStringSync(), 'the secret');
    expect(File(at('a/b.md')).lengthSync(), 10);
    expect(FileStat.statSync(at('a/b.md')).size, 10);
    expect(FileSystemEntity.isFileSync(at('a/b.md')), isTrue);
    expect(
      Directory(root)
          .listSync(recursive: true)
          .map((e) => p.relative(e.path, from: root)),
      unorderedEquals(['a', p.join('a', 'b.md')]),
    );

    final disk = rawFile(at('a/b.md.sealed'));
    expect(rawFile(at('a/b.md')).existsSync(), isFalse);
    expect(latin1.decode(disk.readAsBytesSync()), isNot(contains('secret')));

    // Out of the folder it can be read by anyone, and back in it no more.
    final out = p.join(outside.path, 'b.md');
    File(at('a/b.md')).renameSync(out);
    expect(rawFile(out).readAsStringSync(), 'the secret');
    await File(out).rename(at('c.md'));
    expect(await File(at('c.md')).readAsString(), 'the secret');
    expect(rawFile(at('c.md')).existsSync(), isFalse);
    await Directory(at('a')).rename(p.join(outside.path, 'a'));
    expect(Directory(at('a')).existsSync(), isFalse);
  });

  test('one put there by another program is read, and then encrypted', () {
    rawFile(at('a.md')).writeAsStringSync('as it is');
    expect(File(at('a.md')).readAsStringSync(), 'as it is');
    File(at('a.md')).writeAsStringSync(', and more', mode: FileMode.append);
    expect(File(at('a.md')).readAsStringSync(), 'as it is, and more');
    expect(rawFile(at('a.md')).existsSync(), isFalse);
    File(at('a.md')).deleteSync();
    expect(File(at('a.md')).existsSync(), isFalse);
  });

  test('a changed, moved or cut file does not open', () {
    final text = Uint8List(sealedPiece * 2 + 5);
    File(at('a')).writeAsBytesSync(text);
    final disk = rawFile(at('a.sealed'));
    final good = disk.readAsBytesSync();
    const piece = sealedPiece + sealedExtra;
    final bad = [
      Uint8List.fromList(good)..[good.length ~/ 2] ^= 1,
      Uint8List.fromList(good)..[12] ^= 1,
      good.sublist(0, sealedHeader + piece * 2),
      good.sublist(0, sealedHeader + piece),
      Uint8List.fromList([
        ...good.sublist(0, sealedHeader),
        ...good.sublist(sealedHeader + piece, sealedHeader + piece * 2),
        ...good.sublist(sealedHeader, sealedHeader + piece),
        ...good.sublist(sealedHeader + piece * 2),
      ]),
    ];
    for (final bytes in bad) {
      disk.writeAsBytesSync(bytes);
      expect(
        File(at('a')).readAsBytesSync,
        throwsA(isA<FileSystemException>()),
      );
    }
    disk.writeAsBytesSync(good);
    expect(File(at('a')).readAsBytesSync(), text);
  });

  test('it behaves as a file does, whatever is done to it', () async {
    for (var seed = 0; seed < 25; seed++) {
      final random = Random(seed);
      final plain = File(p.join(outside.path, 'plain'));
      final sealed = File(at('sealed'));
      final both = [plain, sealed];
      Uint8List some() => Uint8List.fromList(
        List.generate(
          random.nextBool() ? random.nextInt(50) : random.nextInt(150000),
          (_) => random.nextInt(256),
        ),
      );
      for (final file in both) {
        if (file.existsSync()) file.deleteSync();
      }
      for (var step = 0; step < 12; step++) {
        final data = some();
        switch (random.nextInt(4)) {
          case 0:
            for (final file in both) {
              await file.writeAsBytes(data);
            }
          case 1:
            for (final file in both) {
              file.writeAsBytesSync(data, mode: FileMode.append);
            }
          case 2:
            for (final file in both) {
              final sink = file.openWrite()..add(data);
              await sink.addStream(Stream.value(data));
              await sink.close();
            }
          case 3:
            final turns = [
              for (var i = 0; i < 6; i++)
                (random.nextInt(4), random.nextInt(200000), some()),
            ];
            final seen = <List<Object>>[];
            for (final file in both) {
              final open = file.openSync(mode: FileMode.append);
              final said = <Object>[];
              for (final (what, where, bytes) in turns) {
                switch (what) {
                  case 0:
                    open
                      ..setPositionSync(where)
                      ..writeFromSync(bytes);
                  case 1:
                    open.setPositionSync(min(where, open.lengthSync()));
                    said.add(open.readSync(bytes.length));
                  case 2:
                    open.truncateSync(where);
                  case 3:
                    open.flushSync();
                }
                said.add((open.lengthSync(), open.positionSync()));
              }
              open.closeSync();
              seen.add(said);
            }
            expect(seen.last, seen.first, reason: 'seed $seed, step $step');
        }
        final reason = 'seed $seed, step $step';
        if (!plain.existsSync()) continue;
        final now = plain.readAsBytesSync();
        expect(sealed.lengthSync(), now.length, reason: reason);
        expect(await sealed.readAsBytes(), now, reason: reason);
        final from = random.nextInt(now.length + 1);
        final to = from + random.nextInt(now.length - from + 1);
        final part = await sealed.openRead(from, to).expand((d) => d).toList();
        expect(part, now.sublist(from, to), reason: reason);
      }
    }
  });

  test('the isolates the app starts see the same', () async {
    File(at('a.md')).writeAsStringSync('here');
    final path = at('a.md');
    expect(await runApart(() => File(path).readAsStringSync()), 'here');

    // None is started any other way.
    final other = RegExp(
      r'\bIsolate\.run\b(<|\()|Isolate\.spawn(<.*?>)?\(\s*(?!inApart\(|\s)'
      r'|await compute\(',
    );
    final core = p.join('lib', 'src', 'core');
    final found = [
      for (final file in Directory('lib').listSync(recursive: true))
        if (file is File && file.path.endsWith('.dart'))
          if (!p.isWithin(p.join(core, 'sealed'), file.path) &&
              file.path != p.join(core, 'run_apart.dart'))
            for (final match in other.allMatches(
              file
                  .readAsLinesSync()
                  .where((line) => !line.trimLeft().startsWith('//'))
                  .join('\n'),
            ))
              '${file.path}: ${match[0]}',
    ];
    expect(found, isEmpty);
  });

  test('a library is encrypted, stopped half way, and opened again', () async {
    SealedFiles.roots = const [];
    final big = Uint8List.fromList(List.generate(200000, (i) => i % 251));
    final when = DateTime(2024, 5, 6, 7, 8, 10);
    File(at('a.md'))
      ..writeAsStringSync('one')
      ..setLastModifiedSync(when);
    File(at('.niman/deep/book.pdf'))
      ..createSync(recursive: true)
      ..writeAsBytesSync(big);
    File(at('empty.md')).createSync();

    final drawn = await LibrarySeal.create(root, 'a password');
    expect(await LibrarySeal.isLocked(root), isTrue);
    await expectLater(LibrarySeal.check(root), throwsA(isA<LibraryLocked>()));
    // What a run that was stopped leaves behind.
    File(at('a.md.sealing')).writeAsStringSync('hal');
    final seen = <(int, int)>[];
    final failed = await LibrarySeal.sealFiles(
      root,
      drawn,
      progress: (done, all) => seen.add((done, all)),
    );
    expect(failed, isEmpty);
    expect(seen.last, (4, 4));
    expect(
      [
        for (final one in Directory(root).listSync(recursive: true))
          if (one is File) p.basename(one.path),
      ],
      unorderedEquals([
        sealMarker,
        'a.md.sealed',
        'book.pdf.sealed',
        'empty.md.sealed',
      ]),
    );

    await expectLater(
      LibrarySeal.unlock(root, 'another'),
      throwsA(isA<WrongPassword>()),
    );
    final found = await LibrarySeal.unlock(root, 'a password');
    expect(found, drawn);
    SealedFiles.roots = [(path: root, key: found)];
    expect(await LibrarySeal.isLocked(root), isFalse);
    expect(File(at('a.md')).readAsStringSync(), 'one');
    expect(File(at('a.md')).lastModifiedSync(), when);
    expect(File(at('empty.md')).readAsBytesSync(), isEmpty);
    expect(
      Directory(root).listSync().map((e) => p.basename(e.path)),
      unorderedEquals(['a.md', 'empty.md', '.niman']),
    );

    await LibrarySeal.setPassword(root, found, 'a new one');
    expect(await LibrarySeal.unlock(root, 'a new one'), drawn);
    SealedFiles.roots = const [];
    expect(await LibrarySeal.openFiles(root, found), isEmpty);
    expect(File(at('a.md')).readAsStringSync(), 'one');
    expect(File(at('a.md')).lastModifiedSync(), when);
    expect(File(at('.niman/deep/book.pdf')).readAsBytesSync(), big);
    expect(await LibrarySeal.isSealed(root), isFalse);
  });

  test('one that another program wrote beside it is kept, not lost', () async {
    SealedFiles.roots = const [];
    File(at('a.md')).writeAsStringSync('mine');
    final drawn = await LibrarySeal.create(root, 'a password');
    await LibrarySeal.sealFiles(root, drawn);
    SealedFiles.roots = [(path: root, key: drawn)];
    rawFile(at('a.md')).writeAsStringSync('theirs');
    expect(await LibrarySeal.sealFiles(root, drawn), isEmpty);
    expect(rawFile(at('a.md')).existsSync(), isFalse);
    expect(
      {
        for (final one in Directory(root).listSync().whereType<File>())
          if (p.extension(one.path) == '.md') one.readAsStringSync(),
      },
      {'mine', 'theirs'},
    );
  });

  test(
    'opened again, nothing is written over, and no key is drawn twice',
    () async {
      SealedFiles.roots = const [];
      final note = at('a.md');
      await File(note).writeAsString('one');
      final drawn = await LibrarySeal.create(root, 'a password');
      await expectLater(
        LibrarySeal.create(root, 'another'),
        throwsA(isA<FileSystemException>()),
      );
      await LibrarySeal.sealFiles(root, drawn);
      await rawFile(note).writeAsString('by another program');
      expect(await LibrarySeal.openFiles(root, drawn), isEmpty);
      expect(await rawFile(note).readAsString(), 'by another program');
      expect(await rawFile(p.join(root, 'a 2.md')).readAsString(), 'one');
    },
  );

  test('what changes in the folder is told by its own name', () async {
    final events = <String>[];
    final watch = Directory(root)
        .watch(recursive: true)
        .listen((e) => events.add(p.basename(e.path)));
    addTearDown(watch.cancel);
    for (var tries = 0; !events.contains('a.md') && tries < 500; tries++) {
      File(at('a.md')).writeAsStringSync('$tries');
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }
    expect(events.toSet(), {'a.md'});
  }, skip: !FileSystemEntity.isWatchSupported);
}
