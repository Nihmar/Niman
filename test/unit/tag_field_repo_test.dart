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
    final found = await repo.notesWithTagField('work', 'status');
    expect(
      [for (final r in found.notes) (r.note.path, r.value)],
      [('a.md', 'To do'), ('b.md', 'Doing'), ('c.md', null), ('f.md', 'Alpha')],
    );
    expect(found.total, 4);
  });

  test('a note of another tag, or of none, is not listed', () async {
    final found = await repo.notesWithTagField('home', 'status');
    expect([for (final r in found.notes) r.note.path], ['d.md']);
    expect((await repo.notesWithTagField('nothing', 'status')).notes, isEmpty);
  });

  test('the field is read whatever case it is asked in', () async {
    final found = await repo.notesWithTagField('work', 'Status');
    expect(found.notes.first.value, 'To do');
  });

  test('another field reads another value', () async {
    final found = await repo.notesWithTagField('work', 'owner');
    expect([for (final r in found.notes) r.value], [null, null, null, 'me']);
  });

  test(
    'a list-valued field gives one card per note, the first value',
    () async {
      final found = await repo.notesWithTagField('work', 'status');
      expect(found.notes.where((r) => r.note.path == 'f.md').length, 1);
    },
  );

  test('the limit counts notes, not the rows of a list-valued field', () async {
    // f.md has two values: read as joined rows it would have taken the
    // fourth place and left itself out of a limit of four, or kept three.
    final four = await repo.notesWithTagField('work', 'status', limit: 4);
    expect(
      [for (final r in four.notes) r.note.path],
      ['a.md', 'b.md', 'c.md', 'f.md'],
    );
    expect(four.total, 4);
    final three = await repo.notesWithTagField('work', 'status', limit: 3);
    expect(
      [for (final r in three.notes) r.note.path],
      ['a.md', 'b.md', 'c.md'],
    );
  });

  test('a list that was cut says how many notes the tag has in all', () async {
    final found = await repo.notesWithTagField('work', 'status', limit: 2);
    expect([for (final r in found.notes) r.note.path], ['a.md', 'b.md']);
    expect(found.total, 4);
  });
}
