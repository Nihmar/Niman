// The library and the stems of its notes (#1508): the spell-check dictionaries
// of its settings are the languages the notes are stemmed in, and choosing
// others makes the stems again in the background.
import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart' show Variable, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/db/app_database.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/db/indexer.dart';
import 'package:niman/src/db/stem_state.dart';
import 'package:niman/src/library/index_progress_throttle.dart';
import 'package:niman/src/library/library_index_passes.dart';
import 'package:niman/src/library/library_state.dart';
import 'package:niman/src/search/tokens/stem_language.dart';
import 'package:path/path.dart' as p;

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late Directory tmp;
  late Directory root;
  late IndexDatabase index;

  setUp(() {
    tmp = Directory.systemTemp.createTempSync('niman_library_stems_');
    root = Directory(p.join(tmp.path, 'library'))..createSync();
    Directory(p.join(root.path, '.niman')).createSync();
    File(p.join(root.path, '.niman', 'settings.json'))
        .writeAsStringSync('{"spellDictionaries": ["it_IT"]}');
    File(p.join(root.path, 'a.md')).writeAsStringSync('il gatto correva\n');
    File(p.join(root.path, 'b.md')).writeAsStringSync('the cat was running\n');
  });

  tearDown(() => tmp.deleteSync(recursive: true));

  LibraryController makeController() => LibraryController(
    () async => AppDatabase(NativeDatabase(File(p.join(tmp.path, 'app.db')))),
    indexDbFactory: (path) async => index = IndexDatabase(
      NativeDatabase(File(p.join(tmp.path, 'index.db'))),
    ),
    indexFileOf: (path) async => File(p.join(tmp.path, 'index.db')),
    rescanInterval: const Duration(hours: 1),
    resumeReconcileDelay: const Duration(milliseconds: 10),
  );

  Future<void> until(Future<bool> Function() done) async {
    for (var i = 0; i < 400; i++) {
      if (await done()) return;
      await Future<void>.delayed(const Duration(milliseconds: 50));
    }
    fail('the index did not get there');
  }

  Future<bool> hasStem(String stem, String path) async {
    final rows = await index
        .customSelect(
          'SELECT 1 FROM stems_fts JOIN notes ON notes.id = stems_fts.rowid '
          'WHERE stems_fts MATCH ? AND notes.path = ?',
          variables: [Variable<String>('"$stem"'), Variable<String>(path)],
        )
        .get();
    return rows.isNotEmpty;
  }

  test('the library follows its dictionaries, and changes them in the '
      'background', () async {
    final controller = makeController();
    addTearDown(controller.dispose);
    await controller.open(root.path, create: false);
    // Italian, from the settings: the first index writes every row with it.
    await until(() => hasStem('corr', 'a.md'));
    expect(await hasStem('run', 'b.md'), isFalse);
    expect(await StemState(index).done, 'it');

    await controller.librarySettings.setSpellDictionaries(['en_US']);
    await until(() async => await StemState(index).done == 'en');
    expect(await hasStem('run', 'b.md'), isTrue);
    expect(await hasStem('corr', 'a.md'), isFalse);
    expect(await StemState(index).pending, isNull);

    // Russian has no stemmer: nothing to make again.
    await controller.librarySettings.setSpellDictionaries(['en_US', 'ru_RU']);
    expect(await StemState(index).pending, isNull);
    expect(await StemState(index).done, 'en');
    await controller.close();
  });
  test('the passes run one after the other: the first to end does not clear '
      'the progress of the one still running', () async {
    final memory = IndexDatabase(NativeDatabase.memory());
    addTearDown(memory.close);
    final indexer = Indexer(memory);
    await indexer.setStemLanguages({StemLanguage.italian});
    await indexer.fullScan(root.path);
    expect(await indexer.setStemLanguages({StemLanguage.english}), isTrue);

    final passes = LibraryIndexPasses(
      IndexProgressThrottle(show: ({required tree}) {}),
      () {},
    );
    final gate = Completer<void>();
    final first = passes.readContents(indexer, () => gate.future);
    var restemmed = false;
    final second = passes.restem(
      root.path,
      indexer,
      stopped: () {
        restemmed = true;
        return false;
      },
    );
    await Future<void>.delayed(const Duration(milliseconds: 200));
    expect(restemmed, isFalse, reason: 'it waits for the pass that is on');
    expect(indexer.onProgress, isNotNull);

    gate.complete();
    await Future.wait([first, second]);
    expect(restemmed, isTrue);
    expect(await StemState(memory).done, 'en');
    expect(indexer.onProgress, isNull);
  });

  test(
    'an index closed before it says whether a pass is owed is no error',
    () async {
      final memory = IndexDatabase(NativeDatabase.memory());
      final indexer = Indexer(memory);
      await indexer.fullScan(root.path);
      await memory.close();
      final passes = LibraryIndexPasses(
        IndexProgressThrottle(show: ({required tree}) {}),
        () {},
      );
      await passes.restem(root.path, indexer, stopped: () => false);
    },
  );
}
