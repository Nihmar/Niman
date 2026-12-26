// The Overview of a project of three thousand notes (#1593), in a library of
// many more: what one read of it costs, off a real index built in SQL.
//
// Printing the measure is the point of a perf test. Every run asserts a
// backstop; NIMAN_PERF=1 the bar. `NIMAN_SCALE=1000000` is the library the
// design names.
// ignore_for_file: avoid_print
@Timeout(Duration(minutes: 15))
library;

import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/frontmatter/fields.dart';
import 'package:niman/src/links/library_links.dart';
import 'package:niman/src/projects/project_overview.dart';
import 'package:niman/src/projects/projects_state.dart';
import 'package:path/path.dart' as p;

import '../fakes/fake_library_session.dart';
import 'stall_meter.dart';

/// The notes of the library that are in no project.
final int _scale =
    int.tryParse(Platform.environment['NIMAN_SCALE'] ?? '') ?? 50000;

const int _scenes = 2000;
const int _characters = 1000;

void main() {
  test('the Overview of three thousand notes is read', () async {
    const barMs = 250;
    final dir = Directory.systemTemp.createTempSync('niman_overview');
    addTearDown(() => dir.delete(recursive: true));
    // Another isolate's, as the app's own is: what is left on this one is what
    // the screen waits for.
    const stallBarMs = 24;
    final db = IndexDatabase(
      NativeDatabase.createInBackground(File(p.join(dir.path, 'index.db'))),
    );
    addTearDown(db.close);
    // The numbers from 0 to `count`, as a statement's source.
    String upTo(int count) =>
        'WITH RECURSIVE n(i) AS (SELECT 0 UNION ALL SELECT i + 1 FROM n '
        'WHERE i < ${count - 1}) ';
    Future<void> notes(int count, int from, String folder, String name) async {
      await db.customStatement(
        '${upTo(count)}INSERT INTO notes (id, path, parent, name, name_key, '
        'is_dir, size, modified, created, words) '
        "SELECT i + $from, '$folder/$name' || i || '.md', 0, "
        "'$name' || i || '.md', lower('$name') || i || '.md', 0, 100, "
        '1577836800 + i, 1577836800, 900 FROM n',
      );
      await db.customStatement(
        '${upTo(count)}INSERT INTO note_stems (stem, note_id, source) '
        "SELECT lower('$name') || i, i + $from, 'file' FROM n",
      );
    }

    Future<void> field(int count, int from, String key, String value) =>
        db.customStatement(
          '${upTo(count)}INSERT INTO frontmatter_fields (note_id, key, value) '
          "SELECT i + $from, '$key', $value FROM n",
        );
    const scenes = 10000000;
    const characters = 20000000;
    const own = 30000000;
    await notes(_scale, 1, 'Notes', 'Note');
    await field(_scale, 1, 'type', "'note'");
    await notes(_scenes, scenes, 'Book/Scenes', 'Scene ');
    await field(_scenes, scenes, 'type', "'scene'");
    await field(_scenes, scenes, 'status', "'Draft'");
    await field(
      _scenes,
      scenes,
      'pov',
      "'[[Character ' || (i % $_characters) || ']]'",
    );
    await notes(_characters, characters, 'Book/Characters', 'Character ');
    await field(_characters, characters, 'type', "'character'");
    for (final (at, (path, type)) in [
      ('Book/Book.md', 'project'),
      ('Book/Manuscript.md', 'manuscript'),
    ].indexed) {
      await db.customStatement(
        'INSERT INTO notes (id, path, parent, name, name_key, is_dir, size, '
        "modified, created) VALUES (${own + at}, '$path', 0, "
        "'${path.split('/').last}', '${path.split('/').last}', 0, 1, 1, 1)",
      );
      await field(1, own + at, 'type', "'$type'");
    }
    await db.customStatement('PRAGMA optimize');

    final session = FakeLibrarySession();
    addTearDown(session.dispose);
    await session.open('/library', create: true);
    final book = StringBuffer('---\ntype: manuscript\n---\n');
    for (var scene = 0; scene < _scenes - 5; scene++) {
      if (scene % 20 == 0) book.write('\n## Chapter ${scene ~/ 20}\n\n');
      book.write('- [[Scene $scene]]\n');
    }
    await session.createFolder(parentPath: '', name: 'Book');
    await session.createNote(
      parentPath: 'Book',
      name: 'Manuscript',
      content: book.toString(),
    );
    session
      ..fieldSourceOverride = FieldRepo(db)
      ..linkSourceOverride = IndexLibraryLinks(db);
    final state = ProjectsState(session);
    addTearDown(state.dispose);

    var best = 1 << 62;
    final stalls = <int>[];
    late ProjectOverview overview;
    for (var round = 0; round < 5; round++) {
      // What a save does: everything read before is dropped.
      await state.refresh();
      final watch = Stopwatch()..start();
      overview = await readProjectOverview(
        state,
        state.projects.of('Book/Book.md')!,
      );
      watch.stop();
      if (watch.elapsedMicroseconds < best) best = watch.elapsedMicroseconds;
      await state.refresh();
      stalls.add(
        await longestStallOf(
          () => readProjectOverview(state, state.projects.of('Book/Book.md')!),
        ),
      );
    }
    expect(overview.words, (_scenes - 5) * 900);
    expect(overview.chapters, hasLength(100));
    expect(overview.loose, hasLength(5));
    expect(overview.characters.first.scenes, 2);
    final held = Platform.environment['NIMAN_PERF'] == '1' ? barMs : barMs * 10;
    print(
      'the Overview of ${_scenes + _characters} notes beside $_scale: '
      '${best / 1000} ms (held to $held)',
    );
    expect(best / 1000, lessThan(held));
    stalls.sort();
    final stall = stalls[stalls.length ~/ 2] / 1000;
    final heldStall = held ~/ barMs * stallBarMs;
    print('it held the UI isolate for $stall ms (held to $heldStall)');
    expect(stall, lessThan(heldStall));
  });
}
