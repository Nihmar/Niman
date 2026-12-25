import 'package:drift/native.dart';
import 'package:niman/src/db/dao.dart';
import 'package:niman/src/db/index_content_store.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/frontmatter/fields.dart';
import 'package:niman/src/frontmatter/parser.dart';
import 'package:niman/src/search/search_repo.dart';

import 'fake_library_session.dart';

/// Has [session] answer its searches from a real index of the notes it holds,
/// for a test of what a query finds. [reindex] reads them again.
final class IndexedLibrary {
  /// The index of [session], still empty: [reindex] fills it.
  new(this.session) {
    session
      ..searchSourceOverride = SearchRepo(db, root: session.root!)
      ..fieldSourceOverride = FieldRepo(db);
  }

  /// The library.
  final FakeLibrarySession session;

  /// Its index.
  final IndexDatabase db = IndexDatabase(NativeDatabase.memory());

  /// Reads every note again, [words] being how many each path has.
  Future<void> reindex({Map<String, int> words = const {}}) async {
    final store = IndexContentStore(db, NoteDao(db));
    await db.customStatement('DELETE FROM frontmatter_fields');
    await db.customStatement('DELETE FROM notes_fts');
    await db.customStatement('DELETE FROM notes');
    for (final note in session.liveRows) {
      await db.customStatement(
        'INSERT INTO notes (id, path, parent, name, name_key, is_dir, size, '
        'modified, created, words, title) '
        'VALUES (?1, ?2, 0, ?3, ?3, ?4, 1, ?5, 0, ?6, ?7)',
        [
          note.id,
          note.path,
          note.name,
          if (note.isDir) 1 else 0,
          note.modified.millisecondsSinceEpoch ~/ 1000,
          words[note.path],
          note.title,
        ],
      );
      if (note.isDir) continue;
      final text = await session.readNote(note.path);
      await db.customStatement(
        'INSERT INTO notes_fts (rowid, title, body) VALUES (?1, ?2, ?3)',
        [note.id, note.name, text],
      );
      await store.writeFields(
        note.id,
        fields: parseFrontmatter(text)?.fields ?? const {},
        date: null,
        pinned: false,
      );
    }
  }
}
