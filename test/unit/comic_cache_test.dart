// The comics' cache (#1420): a folder a reader has open is told by a
// heartbeat file, so pruning, which another comic's isolate or another
// process runs, spares it, and a crashed reader's folder is prunable again.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/comic/comic_cache.dart';
import 'package:path/path.dart' as p;

void main() {
  late Directory dir;
  late String cache;
  setUp(() {
    dir = Directory.systemTemp.createTempSync('niman_comic_cache_');
    cache = p.join(dir.path, 'comic');
    Directory(cache).createSync();
  });
  tearDown(() => dir.deleteSync(recursive: true));

  /// A comic folder last used [ago] before now.
  String folder(String name, Duration ago) {
    final path = p.join(cache, name);
    Directory(path).createSync();
    File(p.join(path, '.used'))
      ..writeAsBytesSync(const [])
      ..setLastModifiedSync(DateTime.now().subtract(ago));
    return path;
  }

  File beat(String folder) => File(p.join(folder, '.open'));

  List<String> left() => [
    for (final entry in Directory(cache).listSync()) p.basename(entry.path),
  ];

  /// Enough folders for pruning to take [taken] of them, the oldest first.
  void fill(int taken) {
    for (var i = 0; i < comicCacheMaxFolders + taken; i++) {
      folder('f${i.toString().padLeft(3, '0')}', Duration(days: 500 - i));
    }
  }

  group('the heartbeat of a folder', () {
    test('of a folder not beaten says it is not in use', () {
      expect(comicFolderInUse(folder('a', Duration.zero)), isFalse);
      expect(comicFolderInUse(p.join(cache, 'missing')), isFalse);
    });

    test('is in use from the beat, for a while, until it ends', () {
      final a = folder('a', Duration.zero);
      beatComicFolder(a);
      expect(comicFolderInUse(a), isTrue);
      beat(a).setLastModifiedSync(
        DateTime.now().subtract(comicHeartbeatMaxAge * 0.5),
      );
      expect(comicFolderInUse(a), isTrue);
      beatComicFolder(a);
      expect(
        DateTime.now().difference(beat(a).statSync().modified),
        lessThan(const Duration(seconds: 30)),
      );
      endComicFolderBeat(a);
      expect(beat(a).existsSync(), isFalse);
      expect(comicFolderInUse(a), isFalse);
      endComicFolderBeat(a);
    });

    test('a crashed reader leaves one that ages out', () {
      final a = folder('a', Duration.zero);
      beatComicFolder(a);
      beat(
        a,
      ).setLastModifiedSync(DateTime.now().subtract(comicHeartbeatMaxAge * 2));
      expect(comicFolderInUse(a), isFalse);
    });

    test('is written where there is no folder to hold it: it is not', () {
      beatComicFolder(p.join(cache, 'missing', 'deeper'));
      expect(left(), isEmpty);
    });
  });

  group('pruning the cache of comics', () {
    test('spares the folder of another comic that is open', () {
      fill(5);
      // The open comic is the oldest of all: it would be the first to go.
      final open = folder('open', const Duration(days: 900));
      beatComicFolder(open);
      pruneComicCache(cache, p.join(cache, 'f104'));
      expect(left(), contains('open'));
      expect(left(), isNot(contains('f000')));
      // It still counts: 106 folders, 100 allowed, 6 taken, the open one not.
      expect(left(), hasLength(comicCacheMaxFolders));
    });

    test('takes it once its reader is done, or has been gone for a while', () {
      fill(0);
      final done = folder('done', const Duration(days: 900));
      beatComicFolder(done);
      pruneComicCache(cache, p.join(cache, 'f099'));
      expect(left(), contains('done'));
      endComicFolderBeat(done);
      // Back over the bound by one folder: the oldest goes, which is it.
      folder('extra', Duration.zero);
      pruneComicCache(cache, p.join(cache, 'f099'));
      expect(left(), isNot(contains('done')));

      folder('extra2', Duration.zero);
      final crashed = folder('crashed', const Duration(days: 900));
      beatComicFolder(crashed);
      beat(
        crashed,
      ).setLastModifiedSync(DateTime.now().subtract(comicHeartbeatMaxAge * 2));
      pruneComicCache(cache, p.join(cache, 'f099'));
      expect(left(), isNot(contains('crashed')));
    });

    test('keeps a folder it is opened on, and marks it open', () async {
      fill(3);
      final mine = p.join(cache, 'mine');
      await keepComicFolder(cache, mine);
      expect(comicFolderInUse(mine), isTrue);
      expect(left(), contains('mine'));
      expect(left(), hasLength(comicCacheMaxFolders));
    });
  });
}
