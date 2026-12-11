// #1489: the notes of a tag with the value one frontmatter field holds in
// each — what a board over a tag query reads.
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/core/name_sort_key.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/search/tag_repo.dart';

void main() {
  late IndexDatabase db;
  late TagRepo repo;

  Future<void> note(
    int id,
    String path, {
    List<String> tags = const [],
    Map<String, List<String>> fields = const {},
  }) async {
    final name = path.split('/').last;
    await db.customStatement(
      'INSERT INTO notes '
      '(id, path, parent, name, name_key, is_dir, size, modified, created) '
      'VALUES (?1, ?2, 0, ?3, ?4, 0, 1, 0, 0)',
      [id, path, name, nameSortKey(name)],
    );
    for (final tag in tags) {
      await db.customStatement(
        'INSERT INTO note_tags (tag, note_id, is_frontmatter) '
        'VALUES (?1, ?2, 1)',
        [tag, id],
      );
    }
    for (final MapEntry(:key, :value) in fields.entries) {
      for (final v in value) {
        await db.customStatement(
          'INSERT INTO frontmatter_fields (note_id, key, value) '
          'VALUES (?1, ?2, ?3)',
          [id, key, v],
        );
      }
    }
  }

  setUp(() async {
    db = IndexDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    repo = TagRepo(db);
    await note(
      1,
      'b.md',
      tags: ['work'],
      fields: {
        'status': ['Doing'],
      },
    );
    await note(
      2,
      'a.md',
      tags: ['work'],
      fields: {
        'status': ['To do'],
      },
    );
    await note(3, 'c.md', tags: ['work']);
    await note(
      4,
      'd.md',
      tags: ['home'],
      fields: {
        'status': ['Done'],
      },
    );
    await note(
      5,
      'e.md',
      fields: {
        'status': ['Done'],
      },
    );
    await note(
      6,
      'f.md',
      tags: ['work'],
      fields: {
        'status': ['Zed', 'Alpha'],
        'owner': ['me'],
      },
    );
  });

  test('lists the notes of the tag in path order with their value', () async {
    final rows = await repo.notesWithTagField('work', 'status');
    expect(
      [for (final r in rows) (r.note.path, r.value)],
      [('a.md', 'To do'), ('b.md', 'Doing'), ('c.md', null), ('f.md', 'Alpha')],
    );
  });

  test('a note of another tag, or of none, is not listed', () async {
    final rows = await repo.notesWithTagField('home', 'status');
    expect([for (final r in rows) r.note.path], ['d.md']);
    expect(await repo.notesWithTagField('nothing', 'status'), isEmpty);
  });

  test('the field is read whatever case it is asked in', () async {
    final rows = await repo.notesWithTagField('work', 'Status');
    expect(rows.first.value, 'To do');
  });

  test('another field reads another value', () async {
    final rows = await repo.notesWithTagField('work', 'owner');
    expect([for (final r in rows) r.value], [null, null, null, 'me']);
  });

  test('a list-valued field gives one row per note, the first value', () async {
    final rows = await repo.notesWithTagField('work', 'status');
    expect(rows.where((r) => r.note.path == 'f.md').length, 1);
  });

  test('the limit bounds what is read', () async {
    final rows = await repo.notesWithTagField('work', 'status', limit: 2);
    expect([for (final r in rows) r.note.path], ['a.md', 'b.md']);
  });
}
