import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/core/settings/custom_theme_repo.dart';
import 'package:niman/src/core/settings/device_settings_store.dart';
import 'package:niman/src/core/settings/library_settings.dart';
import 'package:niman/src/core/theme.dart';
import 'package:niman/src/db/app_database.dart';
import 'package:niman/src/sync/sync_store.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart';

import '../fakes/sample_themes.dart';

/// The `library_settings` table as it stood through v13, before T-ML-02
/// dropped it. A rewound database has to bring it back itself: the
/// current schema no longer creates it, so `onCreate` leaves nothing to
/// drop columns from.
const _createLibrarySettings =
    'CREATE TABLE library_settings ( '
    'path TEXT NOT NULL PRIMARY KEY, '
    'trash_enabled INTEGER NOT NULL, '
    'history_versions INTEGER NOT NULL, '
    'quick_note_path TEXT, '
    "list_note_folder TEXT NOT NULL DEFAULT 'Lists')";

// The note index as it stood through v14, before T-ML-03 gave every
// library its own file. Column shapes do not matter here — the v15
// migration only drops these tables — but their presence does.
const _createNotes =
    'CREATE TABLE notes ( '
    'id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, '
    'path TEXT NOT NULL UNIQUE, parent INTEGER NOT NULL, '
    'name TEXT NOT NULL, is_dir INTEGER NOT NULL, '
    'size INTEGER NOT NULL, modified INTEGER NOT NULL, sha256 TEXT)';
const _createNoteStems =
    'CREATE TABLE note_stems ( '
    'stem TEXT NOT NULL, note_id INTEGER NOT NULL, source TEXT NOT NULL)';
const _createTags = 'CREATE TABLE tags (name TEXT NOT NULL PRIMARY KEY)';
const _createNoteTags =
    'CREATE TABLE note_tags ( '
    'tag TEXT NOT NULL, note_id INTEGER NOT NULL, '
    'is_frontmatter INTEGER NOT NULL)';
const _createNoteLinks =
    'CREATE TABLE note_links ( '
    'from_note INTEGER NOT NULL, to_note INTEGER NOT NULL, '
    'kind TEXT NOT NULL)';
const _createNotesFts =
    'CREATE VIRTUAL TABLE notes_fts USING fts5(title, body)';

const List<String> _createIndexTables = [
  _createNotes,
  _createNoteStems,
  _createTags,
  _createNoteTags,
  _createNoteLinks,
  _createNotesFts,
];

/// The seven editor settings as `app_settings` columns, before T-ML-10
/// moved them into each library's own file.
const List<String> _editorSettingColumns = [
  'line_numbers BOOLEAN NOT NULL DEFAULT 1',
  'editor_autofocus BOOLEAN NOT NULL DEFAULT 0',
  'reminder_show_tokens BOOLEAN NOT NULL DEFAULT 0',
  "tree_sort TEXT NOT NULL DEFAULT 'nameAsc'",
  "link_type TEXT NOT NULL DEFAULT 'wikilink'",
  'indent_width INTEGER NOT NULL DEFAULT 2',
  "editor_toolbar TEXT NOT NULL DEFAULT ''",
];

/// Takes the v32 certificate-trust column back off `sync_destinations`: a
/// database shaped like v31 or earlier has no such column, and the upgrade
/// that adds it is what the tests about those shapes are about (#454).
Future<void> _dropTrustedCertFingerprint(AppDatabase db) => db.customStatement(
  'ALTER TABLE sync_destinations DROP COLUMN trusted_cert_fingerprint',
);

/// The names of those tables, for asserting they are gone.
const List<String> _indexTableNames = [
  'notes',
  'note_stems',
  'tags',
  'note_tags',
  'note_links',
  'notes_fts',
];

/// Turns a freshly created (current-schema) database into one shaped like
/// [version], by undoing every schema change made after it.
///
/// One list rather than one per test: a test that forgets an entry does
/// not fail on the migration it is about, it fails on a duplicate-column
/// error somewhere else, and the next schema bump would have to be
/// repeated in every test in the file.
Future<void> _rewindTo(AppDatabase db, int version) async {
  Future<void> drop(String table, String column) =>
      db.customStatement('ALTER TABLE $table DROP COLUMN $column');

  if (version < 37) await drop('app_settings', 'keep_open');
  if (version < 36) await drop('app_settings', 'holidays');
  if (version < 35) await db.customStatement('DROP TABLE sync_folders');
  if (version < 34) await drop('app_settings', 'pdf_paper');
  if (version < 33) {
    await db.customStatement('DROP TABLE sync_pending_downloads');
  }
  if (version < 32) await _dropTrustedCertFingerprint(db);
  if (version < 31) {
    for (final column in [
      'welcome_seen',
      'markdown_experience',
      'tour_seen',
      'tour_step',
      'tour_offer',
    ]) {
      await drop('app_settings', column);
    }
  }
  if (version < 30) await db.customStatement('DROP TABLE custom_themes');
  if (version < 29) await drop('sync_items', 'base_text');
  if (version < 28) {
    await db.customStatement('DROP TABLE library_device_settings');
  }
  if (version < 27) {
    // The editor|preview split columns lived here from v5 through v26.
    await db.customStatement(
      'ALTER TABLE app_settings ADD COLUMN preview_mode '
      "TEXT NOT NULL DEFAULT 'auto'",
    );
    await db.customStatement(
      'ALTER TABLE app_settings ADD COLUMN split_ratio '
      'REAL NOT NULL DEFAULT 0.55',
    );
  }
  if (version < 26) await drop('app_settings', 'close_to_tray');
  if (version < 25) await drop('app_settings', 'pinned_commands');
  if (version < 24) await drop('app_settings', 'key_map');
  if (version < 23) await db.customStatement('DROP TABLE workspaces');
  if (version < 22) {
    for (final table in ['sync_destinations', 'sync_items', 'sync_ops']) {
      await db.customStatement('DROP TABLE $table');
    }
  }
  if (version < 21) {
    await drop('app_settings', 'auto_update_enabled');
    await drop('app_settings', 'last_update_check_ms');
  }
  if (version < 20) await drop('app_settings', 'changelog_seen_version');
  if (version < 19) {
    await db.customStatement('DROP TABLE widget_configs');
  }
  if (version < 18) {
    await drop('app_settings', 'theme_brightness');
    await drop('app_settings', 'theme_palette');
  }
  if (version < 17) {
    // The seven settings v17 hands to the libraries were columns here.
    for (final column in _editorSettingColumns) {
      await db.customStatement('ALTER TABLE app_settings ADD COLUMN $column');
    }
  }
  if (version < 16) await db.customStatement('DROP TABLE known_libraries');
  if (version < 15) {
    for (final statement in _createIndexTables) {
      await db.customStatement(statement);
    }
  }
  if (version < 14) {
    await drop('app_settings', 'legacy_library_settings');
    await db.customStatement(_createLibrarySettings);
  }
  if (version < 13) await drop('app_settings', 'language');
  if (version < 12) await drop('app_settings', 'editor_toolbar');
  if (version < 11) await drop('library_settings', 'list_note_folder');
  if (version < 10) {
    await drop('app_settings', 'link_type');
    await drop('app_settings', 'indent_width');
  }
  if (version < 9) await drop('app_settings', 'reminder_show_tokens');
  if (version < 8) {
    await db.customStatement('DROP TABLE IF EXISTS notes_fts');
    await db.customStatement('DROP TABLE IF EXISTS note_links');
    await db.customStatement('DROP TABLE IF EXISTS note_tags');
    await db.customStatement('DROP TABLE IF EXISTS note_stems');
    await db.customStatement('DROP TABLE IF EXISTS tags');
  }
  if (version < 7) await drop('app_settings', 'tree_sort');
  if (version < 6) await drop('library_settings', 'quick_note_path');
  if (version < 5) {
    await drop('app_settings', 'preview_mode');
    await drop('app_settings', 'split_ratio');
  }
  if (version < 4) await drop('app_settings', 'editor_autofocus');
  if (version < 3) await drop('app_settings', 'line_numbers');
  if (version < 2) await drop('app_settings', 'debug_logs_enabled');
  await db.customStatement('PRAGMA user_version = $version');
}

/// The settings v14 parked on its way out of `library_settings`, keyed by
/// library path.
Future<Map<String, Map<String, Object?>>> _parked(AppDatabase db) async {
  final row = (await db.select(db.appSettings).get()).single;
  if (row.legacyLibrarySettings.isEmpty) return {};
  final decoded = jsonDecode(row.legacyLibrarySettings) as Map<String, Object?>;
  return {
    for (final entry in decoded.entries)
      entry.key: entry.value! as Map<String, Object?>,
  };
}

void main() {
  late Directory tempDir;
  late File dbFile;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('niman_migrate_');
    dbFile = File(p.join(tempDir.path, 'niman.db'));
  });

  tearDown(() async {
    await tempDir.delete(recursive: true);
  });

  test(
    'v1 databases gain debug_logs_enabled on upgrade, keeping data',
    () async {
      {
        final db = AppDatabase(NativeDatabase(dbFile));
        await _rewindTo(db, 1);
        await db.customStatement(
          "INSERT INTO app_settings (id, library_path) VALUES (1, '/old/root')",
        );
        await db.close();
      }

      final db = AppDatabase(NativeDatabase(dbFile));
      final row = (await db.select(db.appSettings).get()).single;
      expect(row.id, 1);
      expect(row.libraryPath, '/old/root');
      expect(row.debugLogsEnabled, true);
      await db.close();
    },
  );

  test(
    'v2 databases gain line_numbers on upgrade, persisting old rows',
    () async {
      {
        final db = AppDatabase(NativeDatabase(dbFile));
        await _rewindTo(db, 2);
        await db.customStatement(
          "INSERT INTO app_settings (id, library_path) VALUES (1, '/old/root')",
        );
        await db.close();
      }

      final db = AppDatabase(NativeDatabase(dbFile));
      final row = (await db.select(db.appSettings).get()).single;
      expect(row.id, 1);
      expect(row.libraryPath, '/old/root');
      expect(row.debugLogsEnabled, true);
      await db.close();
    },
  );

  test(
    'v3 databases gain editor_autofocus on upgrade, keeping values',
    () async {
      {
        final db = AppDatabase(NativeDatabase(dbFile));
        await _rewindTo(db, 3);
        await db.customStatement(
          "INSERT INTO app_settings (id, library_path) VALUES (1, '/old/root')",
        );
        await db.close();
      }

      final db = AppDatabase(NativeDatabase(dbFile));
      final row = (await db.select(db.appSettings).get()).single;
      expect(row.id, 1);
      expect(row.libraryPath, '/old/root');
      await db.close();
    },
  );

  test(
    'v4 databases arrive at the current schema with their row intact',
    () async {
      // v5 added `preview_mode` + `split_ratio` here and v27 took them away
      // again, so what a database this old has to prove is that the whole
      // chain leaves the one row that cannot be rebuilt alone.
      {
        final db = AppDatabase(NativeDatabase(dbFile));
        await _rewindTo(db, 4);
        await db.customStatement(
          "INSERT INTO app_settings (id, library_path) VALUES (1, '/old/root')",
        );
        await db.close();
      }

      final db = AppDatabase(NativeDatabase(dbFile));
      final row = (await db.select(db.appSettings).get()).single;
      expect(row.id, 1);
      expect(row.libraryPath, '/old/root');
      await db.close();
    },
  );

  test('v5 databases gain quick_note_path on upgrade, keeping library '
      'settings', () async {
    {
      final db = AppDatabase(NativeDatabase(dbFile));
      await _rewindTo(db, 5);
      await db.customStatement(
        'INSERT INTO library_settings (path, trash_enabled, '
        "history_versions) VALUES ('/lib', 1, 10)",
      );
      await db.close();
    }

    // v6 adds the column and v14 carries the row out of the table; the
    // settings themselves survive both.
    final db = AppDatabase(NativeDatabase(dbFile));
    final lib = (await _parked(db))['/lib']!;
    expect(lib['trashEnabled'], true);
    expect(lib['historyVersions'], 10);
    // A row that never chose a quick note parks without the key.
    expect(lib.containsKey('quickNotePath'), isFalse);
    await db.close();
  });

  test('v6 databases gain tree_sort on upgrade, keeping values', () async {
    {
      final db = AppDatabase(NativeDatabase(dbFile));
      await _rewindTo(db, 6);
      await db.customStatement(
        "INSERT INTO app_settings (id, library_path) VALUES (1, '/old/root')",
      );
      await db.close();
    }

    final db = AppDatabase(NativeDatabase(dbFile));
    final row = (await db.select(db.appSettings).get()).single;
    expect(row.id, 1);
    expect(row.libraryPath, '/old/root');
    // The column the upgrade adds starts at its default, and v17 carries it
    // into the parked settings rather than dropping it.
    expect((await _parked(db))['/old/root']!['treeSort'], 'nameAsc');
    await db.close();
  });

  test('v7 databases keep their app_settings across the whole chain', () async {
    // v8 used to create the M3 index tables here. They are the index's
    // business now (T-ML-03), so what this version has to prove is that
    // a database old enough to predate them still arrives with its
    // settings — the only rows in the file that cannot be rebuilt.
    {
      final db = AppDatabase(NativeDatabase(dbFile));
      await _rewindTo(db, 7);
      await db.customStatement(
        "INSERT INTO app_settings (id, library_path) VALUES (1, '/old/root')",
      );
      await db.close();
    }

    final db = AppDatabase(NativeDatabase(dbFile));
    final row = (await db.select(db.appSettings).get()).single;
    expect(row.id, 1);
    expect(row.libraryPath, '/old/root');
    expect(row.language, 'system');
    await db.close();
  });

  test(
    'v8 databases gain reminder_show_tokens on upgrade, keeping values',
    () async {
      {
        final db = AppDatabase(NativeDatabase(dbFile));
        await _rewindTo(db, 8);
        await db.customStatement(
          'INSERT INTO app_settings (id, library_path, tree_sort) '
          "VALUES (1, '/old/root', 'nameDesc')",
        );
        await db.close();
      }

      final db = AppDatabase(NativeDatabase(dbFile));
      final row = (await db.select(db.appSettings).get()).single;
      expect(row.libraryPath, '/old/root');
      final parked = (await _parked(db))['/old/root']!;
      expect(parked['treeSort'], 'nameDesc', reason: 'the value the row had');
      // Off by default: an upgrade must not start putting +project and
      // @context into notifications that never had them.
      expect(parked['reminderShowTokens'], false);
      await db.close();
    },
  );

  test('v9 databases gain link_type and indent_width on upgrade, keeping '
      'values', () async {
    {
      final db = AppDatabase(NativeDatabase(dbFile));
      await _rewindTo(db, 9);
      await db.customStatement(
        "INSERT INTO app_settings (id, library_path) VALUES (1, '/old/root')",
      );
      await db.close();
    }

    final db = AppDatabase(NativeDatabase(dbFile));
    final row = (await db.select(db.appSettings).get()).single;
    expect(row.id, 1);
    expect(row.libraryPath, '/old/root');
    // Wikilink by default; a 2-space indent (the pre-M5 default), carried
    // into the parked settings by v17.
    final parked = (await _parked(db))['/old/root']!;
    expect(parked['linkType'], 'wikilink');
    expect(parked['indentWidth'], 2);
    await db.close();
  });

  test('v10 databases gain list_note_folder on upgrade, keeping library '
      'settings', () async {
    {
      final db = AppDatabase(NativeDatabase(dbFile));
      await _rewindTo(db, 10);
      await db.customStatement(
        'INSERT INTO library_settings (path, trash_enabled, '
        "history_versions) VALUES ('/lib', 1, 10)",
      );
      await db.close();
    }

    final db = AppDatabase(NativeDatabase(dbFile));
    final lib = (await _parked(db))['/lib']!;
    expect(lib['trashEnabled'], true);
    expect(lib['historyVersions'], 10);
    // The default list folder appears on upgrade, and travels with the
    // rest when v14 empties the table.
    expect(lib['listNoteFolder'], 'Lists');
    await db.close();
  });

  test(
    'v11 databases gain editor_toolbar on upgrade, keeping the settings',
    () async {
      {
        final db = AppDatabase(NativeDatabase(dbFile));
        await _rewindTo(db, 11);
        await db.customStatement(
          'INSERT INTO app_settings (id, library_path, indent_width) '
          "VALUES (1, '/old/root', 4)",
        );
        await db.close();
      }

      final db = AppDatabase(NativeDatabase(dbFile));
      final row = (await db.select(db.appSettings).get()).single;
      expect(row.libraryPath, '/old/root');
      // The indent the row had is kept; empty is "the shipped toolbar";
      // nothing to migrate into it.
      final parked = (await _parked(db))['/old/root']!;
      expect(parked['indentWidth'], 4);
      expect(parked['editorToolbar'], '');
      await db.close();
    },
  );

  test(
    'v12 databases gain language on upgrade, keeping the settings',
    () async {
      {
        final db = AppDatabase(NativeDatabase(dbFile));
        await _rewindTo(db, 12);
        await db.customStatement(
          'INSERT INTO app_settings (id, library_path, editor_toolbar) '
          "VALUES (1, '/old/root', 'link,-bold')",
        );
        await db.close();
      }

      final db = AppDatabase(NativeDatabase(dbFile));
      final row = (await db.select(db.appSettings).get()).single;
      expect(row.libraryPath, '/old/root');
      // The toolbar the row had is carried into the parked settings; an
      // existing library follows the OS, as it did before the setting
      // existed.
      expect((await _parked(db))['/old/root']!['editorToolbar'], 'link,-bold');
      expect(row.language, 'system');
      await db.close();
    },
  );

  group('v13 → v14: library_settings is dropped, its rows parked', () {
    test('every row is carried out of the table before it goes', () async {
      {
        final db = AppDatabase(NativeDatabase(dbFile));
        await _rewindTo(db, 13);
        await db.customStatement(
          'INSERT INTO library_settings (path, trash_enabled, '
          'history_versions, quick_note_path, list_note_folder) '
          "VALUES ('/work', 0, 25, 'Inbox/Scratch.md', 'Checklists')",
        );
        await db.customStatement(
          'INSERT INTO library_settings (path, trash_enabled, '
          "history_versions) VALUES ('/personal', 1, 10)",
        );
        await db.close();
      }

      final db = AppDatabase(NativeDatabase(dbFile));
      final parked = await _parked(db);
      expect(parked.keys, unorderedEquals(['/work', '/personal']));
      expect(parked['/work'], {
        'trashEnabled': false,
        'historyVersions': 25,
        'quickNotePath': 'Inbox/Scratch.md',
        'listNoteFolder': 'Checklists',
      });
      expect(parked['/personal'], {
        'trashEnabled': true,
        'historyVersions': 10,
        'listNoteFolder': 'Lists',
      });

      // The table itself is gone.
      final tables = await db
          .customSelect(
            "SELECT name FROM sqlite_master WHERE type = 'table' "
            "AND name = 'library_settings'",
          )
          .get();
      expect(tables, isEmpty);
      await db.close();
    });

    test('an empty table parks nothing and leaves no app_settings row '
        'behind', () async {
      {
        final db = AppDatabase(NativeDatabase(dbFile));
        await _rewindTo(db, 13);
        await db.close();
      }

      final db = AppDatabase(NativeDatabase(dbFile));
      // Nothing to carry: the upgrade must not invent a settings row.
      expect(await db.select(db.appSettings).get(), isEmpty);
      await db.close();
    });

    test('the app settings survive the drop', () async {
      {
        final db = AppDatabase(NativeDatabase(dbFile));
        await _rewindTo(db, 13);
        await db.customStatement(
          'INSERT INTO app_settings (id, library_path, language) '
          "VALUES (1, '/old/root', 'it')",
        );
        await db.customStatement(
          'INSERT INTO library_settings (path, trash_enabled, '
          "history_versions) VALUES ('/old/root', 0, 3)",
        );
        await db.close();
      }

      final db = AppDatabase(NativeDatabase(dbFile));
      final row = (await db.select(db.appSettings).get()).single;
      expect(row.libraryPath, '/old/root');
      expect(row.language, 'it');
      expect((await _parked(db))['/old/root']!['historyVersions'], 3);
      await db.close();
    });
  });

  group('v14 → v15: the index leaves the app database', () {
    /// The tables still in [db], of those the index used to own.
    Future<List<String>> indexTables(AppDatabase db) async {
      final rows = await db
          .customSelect('SELECT name FROM sqlite_master')
          .get();
      return rows
          .map((r) => r.read<String>('name'))
          .where(_indexTableNames.contains)
          .toList();
    }

    test('every index table is dropped', () async {
      {
        final db = AppDatabase(NativeDatabase(dbFile));
        await _rewindTo(db, 14);
        expect(await indexTables(db), hasLength(6));
        await db.close();
      }

      final db = AppDatabase(NativeDatabase(dbFile));
      // The index is rebuildable, and each library now keeps its own
      // (T-ML-03): these rows are re-derived by the first scan.
      expect(await indexTables(db), isEmpty);
      await db.close();
    });

    test('the settings, which are not rebuildable, survive', () async {
      {
        final db = AppDatabase(NativeDatabase(dbFile));
        await _rewindTo(db, 14);
        await db.customStatement(
          'INSERT INTO app_settings (id, library_path, language, '
          "editor_toolbar) VALUES (1, '/old/root', 'it', 'link,-bold')",
        );
        await db.customStatement(
          'INSERT INTO notes (path, parent, name, is_dir, size, modified) '
          "VALUES ('a.md', 0, 'a.md', 0, 1, 0)",
        );
        await db.close();
      }

      final db = AppDatabase(NativeDatabase(dbFile));
      final row = (await db.select(db.appSettings).get()).single;
      expect(row.libraryPath, '/old/root');
      expect(row.language, 'it');
      await db.close();
    });

    test('a database with no index tables upgrades anyway', () async {
      // An install that never got as far as v8 has none of them; the
      // drop must not care.
      {
        final db = AppDatabase(NativeDatabase(dbFile));
        // Rewinding past v8 already removes the M3 tables; `notes` is the
        // one that goes back to v1, so drop that too and leave nothing.
        await _rewindTo(db, 7);
        await db.customStatement('DROP TABLE notes');
        await db.customStatement(
          "INSERT INTO app_settings (id, library_path) VALUES (1, '/old')",
        );
        await db.close();
      }

      final db = AppDatabase(NativeDatabase(dbFile));
      expect(
        (await db.select(db.appSettings).get()).single.libraryPath,
        '/old',
      );
      expect(await indexTables(db), isEmpty);
      await db.close();
    });
  });

  group('v15 → v16: the known-library registry appears', () {
    test('the library being resumed is seeded into it', () async {
      {
        final db = AppDatabase(NativeDatabase(dbFile));
        await _rewindTo(db, 15);
        await db.customStatement(
          "INSERT INTO app_settings (id, library_path) VALUES (1, '/lib/Work')",
        );
        await db.close();
      }

      // An upgrade must not land on an empty home screen while a library
      // is open (T-ML-04).
      final db = AppDatabase(NativeDatabase(dbFile));
      final entry = (await db.select(db.knownLibraries).get()).single;
      expect(entry.path, '/lib/Work');
      expect(entry.name, 'Work');
      await db.close();
    });

    test('an install with no library resumes with an empty list', () async {
      {
        final db = AppDatabase(NativeDatabase(dbFile));
        await _rewindTo(db, 15);
        await db.customStatement(
          'INSERT INTO app_settings (id, library_path) VALUES (1, NULL)',
        );
        await db.close();
      }

      final db = AppDatabase(NativeDatabase(dbFile));
      expect(await db.select(db.knownLibraries).get(), isEmpty);
      await db.close();
    });
  });

  group('v16 → v17: the editor settings go to the libraries', () {
    test('every known library is handed the current values', () async {
      {
        final db = AppDatabase(NativeDatabase(dbFile));
        await _rewindTo(db, 16);
        await db.customStatement(
          'INSERT INTO app_settings (id, library_path, line_numbers, '
          'indent_width, link_type, editor_toolbar) '
          "VALUES (1, '/lib/Work', 0, 6, 'markdown', 'link,-bold')",
        );
        for (final path in ['/lib/Work', '/lib/Personal']) {
          await db.customStatement(
            'INSERT INTO known_libraries (path, name, last_opened) '
            "VALUES ('$path', 'x', 0)",
          );
        }
        await db.close();
      }

      // They were one value for every library; each one now gets its own
      // copy, so nobody's configuration is lost by the move.
      final db = AppDatabase(NativeDatabase(dbFile));
      final parked = await _parked(db);
      expect(parked.keys, unorderedEquals(['/lib/Work', '/lib/Personal']));
      for (final entry in parked.values) {
        expect(entry['lineNumbers'], false);
        expect(entry['indentWidth'], 6);
        expect(entry['linkType'], 'markdown');
        expect(entry['editorToolbar'], 'link,-bold');
      }
      await db.close();
    });

    test('the columns are gone from the table', () async {
      {
        final db = AppDatabase(NativeDatabase(dbFile));
        await _rewindTo(db, 16);
        await db.close();
      }

      final db = AppDatabase(NativeDatabase(dbFile));
      final columns = await db
          .customSelect("SELECT name FROM pragma_table_info('app_settings')")
          .get();
      final names = columns.map((r) => r.read<String>('name'));
      expect(names, isNot(contains('line_numbers')));
      expect(names, isNot(contains('editor_toolbar')));
      // The two that followed the screen rather than the library outlived
      // this migration by eleven versions, and are gone with the split.
      expect(names, isNot(contains('preview_mode')));
      expect(names, isNot(contains('split_ratio')));
      await db.close();
    });

    test('an install with no library parks nothing', () async {
      {
        final db = AppDatabase(NativeDatabase(dbFile));
        await _rewindTo(db, 16);
        await db.customStatement(
          'INSERT INTO app_settings (id, library_path) VALUES (1, NULL)',
        );
        await db.close();
      }

      final db = AppDatabase(NativeDatabase(dbFile));
      expect(await _parked(db), isEmpty);
      await db.close();
    });

    test('what an earlier migration parked is kept', () async {
      {
        final db = AppDatabase(NativeDatabase(dbFile));
        await _rewindTo(db, 13);
        await db.customStatement(
          'INSERT INTO library_settings (path, trash_enabled, '
          "history_versions) VALUES ('/lib/Work', 0, 3)",
        );
        await db.customStatement(
          'INSERT INTO app_settings (id, library_path, indent_width) '
          "VALUES (1, '/lib/Work', 6)",
        );
        await db.close();
      }

      // v14 parks the trash toggle, v16 registers the library, v17 adds
      // the editor settings to the same entry rather than replacing it.
      final db = AppDatabase(NativeDatabase(dbFile));
      final entry = (await _parked(db))['/lib/Work']!;
      expect(entry['trashEnabled'], false);
      expect(entry['historyVersions'], 3);
      expect(entry['indentWidth'], 6);
      await db.close();
    });
  });

  group('v17 → v18: the theme appears', () {
    test('an existing install keeps the look it had', () async {
      {
        final db = AppDatabase(NativeDatabase(dbFile));
        await _rewindTo(db, 17);
        await db.customStatement(
          'INSERT INTO app_settings (id, library_path, language) '
          "VALUES (1, '/old/root', 'it')",
        );
        await db.close();
      }

      // The device's brightness and the device's colors: what the app
      // wore before there was anything to choose (T-M6-05).
      final db = AppDatabase(NativeDatabase(dbFile));
      final repo = AppSettingsRepo(db);
      expect(await repo.themeBrightness(), AppBrightness.system);
      expect(await repo.themeId(), 'system');
      expect((await db.select(db.appSettings).get()).single.language, 'it');
      await db.close();
    });

    test('a chosen theme survives the round trip', () async {
      final db = AppDatabase(NativeDatabase(dbFile));
      final repo = AppSettingsRepo(db);
      await repo.setThemeBrightness(AppBrightness.night);
      await repo.setThemeId('gruvbox');

      expect(await repo.themeBrightness(), AppBrightness.night);
      expect(await repo.themeId(), 'gruvbox');
      await db.close();
    });

    test('a stored id is kept as it is, never rewritten', () async {
      // The id reads as a theme in `themeFromId`; storing it is what the
      // repo does, and an id from a later build has to survive untouched
      // for that build to find it again.
      final db = AppDatabase(NativeDatabase(dbFile));
      await db.customStatement(
        'INSERT INTO app_settings (id, theme_palette) '
        "VALUES (1, 'dracula')",
      );
      expect(await AppSettingsRepo(db).themeId(), 'dracula');
      await db.close();
    });
  });

  test('v26 databases lose the split columns on upgrade', () async {
    {
      final db = AppDatabase(NativeDatabase(dbFile));
      await _rewindTo(db, 26);
      await db.customStatement(
        'INSERT INTO app_settings (id, library_path) VALUES '
        "(1, '/old/root')",
      );
      await db.close();
    }

    final db = AppDatabase(NativeDatabase(dbFile));
    final columns = await db
        .customSelect("SELECT name FROM pragma_table_info('app_settings')")
        .get();
    final names = columns.map((r) => r.read<String>('name'));
    expect(names, isNot(contains('preview_mode')));
    expect(names, isNot(contains('split_ratio')));
    // The row itself cannot be rebuilt, and the drop must not take it.
    expect(
      (await db.select(db.appSettings).get()).single.libraryPath,
      '/old/root',
    );
    await db.close();
  });

  test('a fresh database holds the settings, registry, widgets, sync '
      'state, workspaces and device settings alone', () async {
    final db = AppDatabase(NativeDatabase(dbFile));
    final tables = await db
        .customSelect(
          "SELECT name FROM sqlite_master WHERE type = 'table' "
          "AND name NOT LIKE 'sqlite_%'",
        )
        .get();
    expect(
      tables.map((r) => r.read<String>('name')),
      unorderedEquals([
        'app_settings',
        'known_libraries',
        'widget_configs',
        'sync_destinations',
        'sync_items',
        'sync_ops',
        'sync_pending_downloads',
        'sync_folders',
        'workspaces',
        'library_device_settings',
        'custom_themes',
      ]),
    );
    expect(await db.select(db.appSettings).get(), isEmpty);
    expect(await db.select(db.knownLibraries).get(), isEmpty);
    expect(await db.select(db.widgetConfigs).get(), isEmpty);
    await db.close();
  });

  group('v18 → v19: the widget configs appear', () {
    test('an existing install upgrades with an empty widget table', () async {
      {
        final db = AppDatabase(NativeDatabase(dbFile));
        await _rewindTo(db, 18);
        await db.customStatement(
          "INSERT INTO app_settings (id, library_path) VALUES (1, '/lib/Work')",
        );
        await db.customStatement(
          'INSERT INTO known_libraries (path, name, last_opened) '
          "VALUES ('/lib/Work', 'Work', 0)",
        );
        await db.close();
      }

      final db = AppDatabase(NativeDatabase(dbFile));
      expect(await db.select(db.widgetConfigs).get(), isEmpty);
      // The settings and the registry survive the upgrade untouched.
      expect(
        (await db.select(db.appSettings).get()).single.libraryPath,
        '/lib/Work',
      );
      expect(
        (await db.select(db.knownLibraries).get()).single.path,
        '/lib/Work',
      );
      await db.close();
    });
  });

  group('v19 → v20: the changelog-seen version appears (issue #80)', () {
    test('an existing install is seeded to the pre-feature version', () async {
      {
        final db = AppDatabase(NativeDatabase(dbFile));
        await _rewindTo(db, 19);
        await db.customStatement(
          "INSERT INTO app_settings (id, library_path) VALUES (1, '/lib/Work')",
        );
        await db.close();
      }

      final db = AppDatabase(NativeDatabase(dbFile));
      final row = (await db.select(db.appSettings).get()).single;
      // Seeded, not null: an upgrade into the build that ships the
      // changelog shows that build's notes on its first launch, while a
      // fresh install's null is what keeps the dialog off.
      expect(row.changelogSeenVersion, '0.0.3');
      await db.close();
    });

    test(
      'a fresh install carries no seen version, keeping the dialog off',
      () async {
        final db = AppDatabase(NativeDatabase(dbFile));
        await db
            .into(db.appSettings)
            .insert(AppSettingsCompanion.insert(id: const Value(1)));
        final row = (await db.select(db.appSettings).get()).single;
        expect(row.changelogSeenVersion, equals(null));
        await db.close();
      },
    );
  });

  group('v20 → v21: the auto-update state appears', () {
    test('an existing install upgrades with checks off', () async {
      {
        final db = AppDatabase(NativeDatabase(dbFile));
        await _rewindTo(db, 20);
        await db.customStatement(
          "INSERT INTO app_settings (id, library_path) VALUES (1, '/lib/Work')",
        );
        await db.close();
      }

      final db = AppDatabase(NativeDatabase(dbFile));
      final repo = AppSettingsRepo(db);
      expect(await repo.autoUpdateEnabled(), false);
      expect(await repo.lastUpdateCheck(), equals(null));
      // The settings survive the upgrade untouched.
      expect(
        (await db.select(db.appSettings).get()).single.libraryPath,
        '/lib/Work',
      );
      await db.close();
    });

    test('the toggle and the last check round-trip', () async {
      final db = AppDatabase(NativeDatabase(dbFile));
      final repo = AppSettingsRepo(db);
      await repo.setAutoUpdateEnabled(enabled: false);
      expect(await repo.autoUpdateEnabled(), false);
      final time = DateTime.utc(2026, 9, 15, 12);
      await repo.setLastUpdateCheck(time);
      expect(await repo.lastUpdateCheck(), time);
      await db.close();
    });
  });

  group('v21 → v22: the sync state appears (M5)', () {
    test('an existing install upgrades with no library syncing', () async {
      {
        final db = AppDatabase(NativeDatabase(dbFile));
        await _rewindTo(db, 21);
        await db.customStatement(
          "INSERT INTO app_settings (id, library_path) VALUES (1, '/lib/Work')",
        );
        await db.customStatement(
          'INSERT INTO known_libraries (path, name, last_opened) '
          "VALUES ('/lib/Work', 'Work', 0)",
        );
        await db.close();
      }

      final db = AppDatabase(NativeDatabase(dbFile));
      expect(await db.select(db.syncDestinations).get(), isEmpty);
      expect(await db.select(db.syncItems).get(), isEmpty);
      expect(await db.select(db.syncOps).get(), isEmpty);
      // The settings and the registry survive the upgrade untouched.
      expect(
        (await db.select(db.appSettings).get()).single.libraryPath,
        '/lib/Work',
      );
      expect(
        (await db.select(db.knownLibraries).get()).single.path,
        '/lib/Work',
      );
      // The new tables take writes after the upgrade.
      await db
          .into(db.syncOps)
          .insert(
            SyncOpsCompanion.insert(
              libraryPath: '/lib/Work',
              path: 'a.md',
              kind: 'changed',
              createdAtMs: 1,
            ),
          );
      expect(await db.select(db.syncOps).get(), hasLength(1));
      await db.close();
    });

    test(
      'a hint per path: a second row for the same path is refused',
      () async {
        final db = AppDatabase(NativeDatabase(dbFile));
        SyncOpsCompanion op() => SyncOpsCompanion.insert(
          libraryPath: '/lib/Work',
          path: 'a.md',
          kind: 'changed',
          createdAtMs: 1,
        );
        await db.into(db.syncOps).insert(op());
        await expectLater(
          db.into(db.syncOps).insert(op()),
          throwsA(isA<SqliteException>()),
        );
        await db.close();
      },
    );
  });

  group('v22 → v23: the workspaces appear (#23)', () {
    test('an existing install upgrades with nothing open', () async {
      {
        final db = AppDatabase(NativeDatabase(dbFile));
        await _rewindTo(db, 22);
        await db.customStatement(
          'INSERT INTO known_libraries (path, name, last_opened) '
          "VALUES ('/lib/Work', 'Work', 0)",
        );
        await db.close();
      }

      final db = AppDatabase(NativeDatabase(dbFile));
      expect(await db.select(db.workspaces).get(), isEmpty);
      expect(
        (await db.select(db.knownLibraries).get()).single.path,
        '/lib/Work',
      );
      await db
          .into(db.workspaces)
          .insert(
            WorkspacesCompanion.insert(
              libraryPath: '/lib/Work',
              state: '{}',
              updatedAt: DateTime(2026, 9, 18),
            ),
          );
      expect(await db.select(db.workspaces).get(), hasLength(1));
      await db.close();
    });
  });

  group('v23 → v24: the key map appears (#159)', () {
    test('an existing install upgrades with every key as shipped', () async {
      {
        final db = AppDatabase(NativeDatabase(dbFile));
        await _rewindTo(db, 23);
        await db.customStatement(
          "INSERT INTO app_settings (id, library_path) VALUES (1, '/lib/Work')",
        );
        await db.close();
      }
      final db = AppDatabase(NativeDatabase(dbFile));
      final repo = AppSettingsRepo(db);
      expect(await repo.keyMap(), equals(null));
      await repo.setKeyMap('{"newNote":null}');
      expect(await repo.keyMap(), '{"newNote":null}');
      expect(
        (await db.select(db.appSettings).get()).single.libraryPath,
        '/lib/Work',
      );
      await db.close();
    });
  });

  group('v24 → v25: the pinned commands appear (#208)', () {
    test('an existing install upgrades with nothing pinned', () async {
      {
        final db = AppDatabase(NativeDatabase(dbFile));
        await _rewindTo(db, 24);
        await db.customStatement(
          'INSERT INTO app_settings (id, library_path, key_map) '
          "VALUES (1, '/lib/Work', '{\"newNote\":null}')",
        );
        await db.close();
      }
      final db = AppDatabase(NativeDatabase(dbFile));
      final repo = AppSettingsRepo(db);
      expect(await repo.pinnedCommands(), equals(null));
      await repo.setPinnedCommands('["zenMode"]');
      expect(await repo.pinnedCommands(), '["zenMode"]');
      // The keys the device already had are untouched.
      expect(await repo.keyMap(), '{"newNote":null}');
      expect(
        (await db.select(db.appSettings).get()).single.libraryPath,
        '/lib/Work',
      );
      await db.close();
    });
  });

  group('v25 → v26: close to tray appears (#209)', () {
    test('an existing install upgrades with it on', () async {
      {
        final db = AppDatabase(NativeDatabase(dbFile));
        await _rewindTo(db, 25);
        await db.customStatement(
          "INSERT INTO app_settings (id, library_path) VALUES (1, '/lib/W')",
        );
        await db.close();
      }
      final db = AppDatabase(NativeDatabase(dbFile));
      final repo = AppSettingsRepo(db);
      // On: the desktop reminders need Niman alive, and the tray is how
      // the window comes back.
      expect(await repo.closeToTray(), isTrue);
      await repo.setCloseToTray(enabled: false);
      expect(await repo.closeToTray(), isFalse);
      await db.close();
    });
  });

  group('v36 → v37: Keep Niman open appears', () {
    test('an existing install upgrades with it off', () async {
      {
        final db = AppDatabase(NativeDatabase(dbFile));
        await _rewindTo(db, 36);
        await db.customStatement(
          "INSERT INTO app_settings (id, library_path) VALUES (1, '/lib/W')",
        );
        await db.close();
      }
      final db = AppDatabase(NativeDatabase(dbFile));
      final repo = AppSettingsRepo(db);
      expect(await repo.keepOpen(), isFalse);
      await repo.setKeepOpen(enabled: true);
      expect(await repo.keepOpen(), isTrue);
      await db.close();
    });
  });

  group('a database two builds shared (2026-09-22)', () {
    test('stamped back to v26 by an older build, it opens again', () async {
      {
        final db = AppDatabase(NativeDatabase(dbFile));
        await db.customStatement(
          "INSERT INTO app_settings (id, library_path) VALUES (1, '/lib/W')",
        );
        // What a v26 release leaves after opening a v27 database: the
        // number taken back down, the columns already gone — and nothing
        // of v32's certificate trust, which no v26 build had (#454).
        await _dropTrustedCertFingerprint(db);
        await db.customStatement('PRAGMA user_version = 26');
        await db.close();
      }
      final db = AppDatabase(NativeDatabase(dbFile));
      expect(
        (await db.select(db.appSettings).get()).single.libraryPath,
        '/lib/W',
      );
      await db.close();
    });

    test('one from a newer build is refused, not stamped down', () async {
      {
        final db = AppDatabase(NativeDatabase(dbFile));
        await db.customStatement('SELECT 1');
        await db.customStatement('PRAGMA user_version = 99');
        await db.close();
      }
      final db = AppDatabase(NativeDatabase(dbFile));
      await expectLater(db.select(db.appSettings).get(), throwsStateError);
      await db.close();
    });
  });

  group('v27–v29, numbered on two branches at once', () {
    // A testing build of the settings-sync branch stamped v27 with its
    // table and v28 with `base_text`, the split columns still there; one
    // of the unified-surface branch stamped v27 with the columns gone.
    // Each opens here and ends with the same schema.
    Future<void> opensAndHasAll() async {
      final db = AppDatabase(NativeDatabase(dbFile));
      expect(
        (await db.select(db.appSettings).get()).single.libraryPath,
        '/lib/W',
      );
      final columns = await db
          .customSelect('PRAGMA table_info(app_settings)')
          .get();
      expect(
        columns.map((row) => row.read<String>('name')),
        isNot(contains('preview_mode')),
      );
      expect(await DbDeviceSettingsStore(db).read('/lib/W'), equals(null));
      expect(await db.select(db.syncItems).get(), isEmpty);
      await db.close();
    }

    Future<void> stamp(int version, {required bool baseText}) async {
      final db = AppDatabase(NativeDatabase(dbFile));
      await db.customStatement(
        "INSERT INTO app_settings (id, library_path) VALUES (1, '/lib/W')",
      );
      await db.customStatement(
        'ALTER TABLE app_settings ADD COLUMN preview_mode '
        "TEXT NOT NULL DEFAULT 'auto'",
      );
      if (!baseText) {
        await db.customStatement(
          'ALTER TABLE sync_items DROP COLUMN base_text',
        );
      }
      // Both branches are older than the certificate trust (#454): a v27 or
      // v28 database is one without the column.
      await _dropTrustedCertFingerprint(db);
      await db.customStatement('PRAGMA user_version = $version');
      await db.close();
    }

    test("the settings-sync branch's v27 opens", () async {
      await stamp(27, baseText: false);
      await opensAndHasAll();
    });

    test("the settings-sync branch's v28 opens", () async {
      await stamp(28, baseText: true);
      await opensAndHasAll();
    });
  });

  group('v27 → v28: device settings get their own table', () {
    test('an existing install upgrades with it empty', () async {
      {
        final db = AppDatabase(NativeDatabase(dbFile));
        await _rewindTo(db, 27);
        await db.close();
      }
      final db = AppDatabase(NativeDatabase(dbFile));
      final store = DbDeviceSettingsStore(db);
      expect(await store.read('/lib/W'), equals(null));
      await store.write('/lib/W', {'treeWidth': 300.0, 'lineNumbers': false});
      expect(await store.read('/lib/W'), {
        'treeWidth': 300.0,
        'lineNumbers': false,
      });
      await store.remove('/lib/W');
      expect(await store.read('/lib/W'), equals(null));
      await db.close();
    });
  });

  group('v28 → v29: the settings files get a merge base', () {
    test('existing sync rows upgrade with none', () async {
      {
        final db = AppDatabase(NativeDatabase(dbFile));
        await _rewindTo(db, 28);
        await db.customStatement(
          'INSERT INTO sync_items (library_path, path, local_sha256, '
          'local_size, local_mtime_ms, remote_size, remote_mtime_ms, '
          'remote_unverified, synced_at_ms) '
          "VALUES ('/lib/W', '.niman/settings.json', 'abc', 2, 1, 2, 1, 0, 1)",
        );
        await db.close();
      }
      final db = AppDatabase(NativeDatabase(dbFile));
      final row = await db.select(db.syncItems).getSingle();
      expect(row.path, '.niman/settings.json');
      expect(row.baseText, equals(null));
      await db.close();
    });
  });

  group('v29 → v30: custom themes appear (#269)', () {
    test("the themes branch's v27 opens with its themes kept", () async {
      {
        // A testing build of the themes branch stamped v27 on top of v26:
        // the table there, the split columns too, nothing from v27–v29.
        final db = AppDatabase(NativeDatabase(dbFile));
        await _rewindTo(db, 26);
        await db.createMigrator().createTable(db.customThemes);
        await db.customStatement(
          'CREATE UNIQUE INDEX ${AppDatabase.customThemeNameIndex} '
          'ON custom_themes (name COLLATE NOCASE)',
        );
        await CustomThemeRepo(db)
            .save(sampleCustomTheme(id: 'mine', name: 'Mine'));
        await db.customStatement(
          'INSERT INTO app_settings (id, library_path) '
          "VALUES (1, '/lib/Work')",
        );
        await db.customStatement('PRAGMA user_version = 27');
        await db.close();
      }
      final db = AppDatabase(NativeDatabase(dbFile));
      expect(
        await CustomThemeRepo(db).byId('mine'),
        sampleCustomTheme(id: 'mine', name: 'Mine'),
      );
      expect(await DbDeviceSettingsStore(db).read('/lib/Work'), equals(null));
      final columns = await db
          .customSelect('PRAGMA table_info(app_settings)')
          .get();
      expect(
        columns.map((row) => row.read<String>('name')),
        isNot(contains('preview_mode')),
      );
      await db.close();
    });

    test('an existing install upgrades with none of its own', () async {
      {
        final db = AppDatabase(NativeDatabase(dbFile));
        await _rewindTo(db, 29);
        await db.customStatement(
          'INSERT INTO app_settings (id, library_path) '
          "VALUES (1, '/lib/Work')",
        );
        await db.close();
      }

      final db = AppDatabase(NativeDatabase(dbFile));
      final repo = CustomThemeRepo(db);
      // Empty: the shipped palettes are still there, the user's own start
      // from nothing.
      expect(await repo.list(), isEmpty);

      final theme = sampleCustomTheme(id: 'mine', name: 'Mine');
      await repo.save(theme);
      expect(await repo.byId('mine'), theme);

      // The name index the migration had to create by hand, since
      // `createTable` makes tables and not the indexes on them.
      await expectLater(
        repo.save(sampleCustomTheme(id: 'other', name: 'mine')),
        throwsA(isA<Exception>()),
      );
      await db.close();
    });
  });

  group('v30 → v31: the first-run welcome appears (#266)', () {
    late File dbFile;

    setUp(() async {
      final dir = await Directory.systemTemp.createTemp('niman_v31_');
      addTearDown(() => dir.delete(recursive: true));
      dbFile = File(p.join(dir.path, 'app.db'));
    });

    test('an existing install is marked as already welcomed', () async {
      {
        final db = AppDatabase(NativeDatabase(dbFile));
        await _rewindTo(db, 30);
        await db.customStatement(
          'INSERT INTO app_settings (id, library_path) '
          "VALUES (1, '/lib/Work')",
        );
        await db.close();
      }

      final db = AppDatabase(NativeDatabase(dbFile));
      final repo = AppSettingsRepo(db);
      final state = await repo.firstRun();
      expect(
        state.deckSeen,
        isTrue,
        reason: 'an install with a library is not welcomed as a new one',
      );
      expect(state.experience, null);
      expect(state.tourSeen, isFalse);
      expect(state.tourStep, 0);
      expect(state.tourOffer, isFalse);

      // And the answer round-trips, so the deck is once and not twice.
      await repo.setWelcomeSeen(seen: false);
      await repo.setMarkdownExperience('some');
      await repo.setTourSeen(seen: true);
      await repo.setTourStep(3);
      await repo.setTourOffer(offer: true);
      final written = await repo.firstRun();
      expect(written.deckSeen, isFalse);
      expect(written.experience, 'some');
      expect(written.tourSeen, isTrue);
      expect(written.tourStep, 3);
      expect(written.tourOffer, isTrue);

      // The upgrade lives in the row, not in the column's default: a row
      // written later in the same database starts unseen.
      await db.customStatement('DELETE FROM app_settings');
      await repo.setTourStep(0);
      expect((await repo.firstRun()).deckSeen, isFalse);
      await db.close();
    });

    test('a fresh database starts unseen', () async {
      final db = AppDatabase(NativeDatabase(dbFile));
      final state = await AppSettingsRepo(db).firstRun();
      expect(state.deckSeen, isFalse);
      expect(state.experience, null);
      await db.close();
    });
  });

  group('v31 → v32: a destination may trust a certificate (#454)', () {
    test('an existing install upgrades trusting nothing, row intact', () async {
      {
        final db = AppDatabase(NativeDatabase(dbFile));
        await _rewindTo(db, 31);
        // The key as `saveDestination` wrote it, normalized: on Windows
        // that is `\lib\Work`, and a row keyed `/lib/Work` is one the store
        // never finds.
        await db.customStatement(
          'INSERT INTO sync_destinations (library_path, url, username) '
          "VALUES (?, 'https://nas.example/dav/', 'ale')",
          [p.normalize('/lib/Work')],
        );
        await db.close();
      }

      final db = AppDatabase(NativeDatabase(dbFile));
      // Closed on failure too: an open handle keeps Windows from deleting
      // the folder, and the teardown's error buries the test's own.
      addTearDown(db.close);
      final store = SyncStore(db);
      final row = (await store.destination('/lib/Work'))!;
      expect(row.url, 'https://nas.example/dav/');
      expect(row.username, 'ale');
      // The upgrade trusts nothing it was not told to: a destination that
      // worked over http is not quietly accepted over https.
      expect(row.trustedCertFingerprint, equals(null));

      // And the column takes writes after the upgrade.
      await store.setTrustedFingerprint('/lib/Work', 'AA:BB:CC');
      expect(
        (await store.destination('/lib/Work'))!.trustedCertFingerprint,
        'AA:BB:CC',
      );
    });
  });

  group('v34 → v35: what a sync listed of the remote folders (#1492)', () {
    for (final from in [34, 21]) {
      test('a v$from install gets the table, empty and writable', () async {
        {
          final db = AppDatabase(NativeDatabase(dbFile));
          await _rewindTo(db, from);
          await db.close();
        }

        final db = AppDatabase(NativeDatabase(dbFile));
        addTearDown(db.close);
        await SyncStore(db).folders.replace(
          '/lib',
          upserts: {'A': (etag: 'e', listing: '{}')},
          keep: {'A'},
        );
        expect(await SyncStore(db).folders.etags('/lib'), {'A': 'e'});
        // Another library's rows are its own.
        expect(await SyncStore(db).folders.etags('/other'), isEmpty);
      });
    }
  });

  group("v33 → v34: the PDF export's paper (#1285)", () {
    for (final from in [33, 21]) {
      test('a v$from install prints on A4 until another is picked', () async {
        {
          final db = AppDatabase(NativeDatabase(dbFile));
          await _rewindTo(db, from);
          await db.customStatement(
            "INSERT INTO app_settings (id, library_path) VALUES (1, '/lib')",
          );
          await db.close();
        }

        final db = AppDatabase(NativeDatabase(dbFile));
        addTearDown(db.close);
        final repo = AppSettingsRepo(db);
        expect(await repo.pdfPaper(), 'a4');
        await repo.setPdfPaper('letter');
        expect(await repo.pdfPaper(), 'letter');
      });
    }

    test('a file that has the column already is left alone', () async {
      {
        final db = AppDatabase(NativeDatabase(dbFile));
        await db.customStatement(
          "INSERT INTO app_settings (id, library_path) VALUES (1, '/lib')",
        );
        await AppSettingsRepo(db).setPdfPaper('a3');
        // The file a testing build left: the column made, the number not.
        await db.customStatement('PRAGMA user_version = 33');
        await db.close();
      }

      final db = AppDatabase(NativeDatabase(dbFile));
      addTearDown(db.close);
      expect(await AppSettingsRepo(db).pdfPaper(), 'a3');
    });
  });

  group('v32 → v33: downloads being written are remembered', () {
    for (final from in [32, 21]) {
      test('a v$from install gets the table, its rows intact', () async {
        {
          final db = AppDatabase(NativeDatabase(dbFile));
          await _rewindTo(db, from);
          if (from >= 22) {
            await db.customStatement(
              'INSERT INTO sync_destinations (library_path, url, username) '
              "VALUES (?, 'https://nas.example/dav/', 'ale')",
              [p.normalize('/lib/Work')],
            );
          }
          await db.close();
        }

        final db = AppDatabase(NativeDatabase(dbFile));
        addTearDown(db.close);
        final store = SyncStore(db);
        if (from >= 22) {
          expect(
            (await store.destination('/lib/Work'))!.url,
            'https://nas.example/dav/',
          );
        }
        await store.pendingDownloads.mark('/lib/Work', 'a.md');
        expect(await store.pendingDownloads.pending('/lib/Work'), ['a.md']);
      });
    }

    test('a table that is there already is left alone', () async {
      {
        final db = AppDatabase(NativeDatabase(dbFile));
        // The file a testing build left: the table made, the number not.
        await db.customStatement('PRAGMA user_version = 32');
        await db.close();
      }

      final db = AppDatabase(NativeDatabase(dbFile));
      addTearDown(db.close);
      expect(
        await SyncStore(db).pendingDownloads.pending('/lib/Work'),
        isEmpty,
      );
    });
  });

  // #312: the app database had one connection per caller, and on the first
  // launch after an update two of them upgraded the same file at once: both
  // read the old schema, one added `welcome_seen`, and the other's `ALTER`
  // came out as `duplicate column name` (the phone's crash report). The
  // upgrade now runs under the write lock, in one transaction.
  group('two connections on one file (#312)', () {
    late Directory dir;
    late File dbFile;

    setUp(() async {
      dir = await Directory.systemTemp.createTemp('niman_race_');
      addTearDown(() => dir.delete(recursive: true));
      dbFile = File(p.join(dir.path, 'app.db'));
    });

    /// A connection like the app's own, setup included: the wait for
    /// another migrator's lock is what the test is about.
    AppDatabase open() =>
        AppDatabase(NativeDatabase(dbFile, setup: appDatabaseSetup));

    /// The schema version the file carries, as drift reads it.
    Future<int> versionOf(AppDatabase db) async {
      final rows = await db.customSelect('PRAGMA user_version').get();
      return rows.single.read<int>('user_version');
    }

    test('a v30 file opened twice runs one migration', () async {
      {
        final db = open();
        await _rewindTo(db, 30);
        await db.customStatement(
          "INSERT INTO app_settings (id, library_path) VALUES (1, '/lib')",
        );
        await db.close();
      }

      final first = open();
      final second = open();
      // Both read the version and step into the upgrade before either has
      // finished it: this is the launch that crashed.
      final rows = await Future.wait([
        first.select(first.appSettings).get(),
        second.select(second.appSettings).get(),
      ]);
      expect(rows[0], hasLength(1));
      expect(rows[1], hasLength(1));
      expect(await versionOf(first), 37);
      expect(await versionOf(second), 37);
      // The upgrade ran once, and the row that was there is the row it
      // welcomed.
      expect((await AppSettingsRepo(first).firstRun()).deckSeen, isTrue);
      await first.close();
      await second.close();
    });

    test('a v30 file the v31 columns reached early still opens', () async {
      // The file an interrupted upgrade used to leave behind: the columns
      // are there and the version is not. The guards skip what is already
      // applied, and the row keeps the value it has.
      {
        final db = open();
        await _rewindTo(db, 30);
        await db.customStatement(
          "INSERT INTO app_settings (id, library_path) VALUES (1, '/lib')",
        );
        for (final column in [
          'welcome_seen BOOLEAN NOT NULL DEFAULT 0',
          'markdown_experience TEXT',
          'tour_seen BOOLEAN NOT NULL DEFAULT 0',
          'tour_step INTEGER NOT NULL DEFAULT 0',
          'tour_offer BOOLEAN NOT NULL DEFAULT 0',
        ]) {
          await db.customStatement(
            'ALTER TABLE app_settings ADD COLUMN $column',
          );
        }
        await db.close();
      }

      final db = open();
      expect((await AppSettingsRepo(db).firstRun()).deckSeen, isFalse);
      expect(await versionOf(db), 37);
      await db.close();
    });

    test('a step that fails rolls the whole upgrade back', () async {
      {
        final db = open();
        await _rewindTo(db, 21);
        // A column a half-applied migration would have left behind: the
        // `from < 24` step's own ALTER now fails.
        await db.customStatement(
          'ALTER TABLE app_settings ADD COLUMN key_map TEXT',
        );
        await db.close();
      }

      final db = open();
      await expectLater(
        db.select(db.appSettings).get(),
        throwsA(isA<SqliteException>()),
      );
      await db.close();

      // The file itself, not through drift: the column this test put there
      // fails every migration attempt, and what the check is about is what
      // the *file* kept. Nothing of the chain it walked before the failure
      // is in it, and the version is still 21 for the next launch to
      // migrate.
      final raw = sqlite3.open(dbFile.path);
      addTearDown(raw.close);
      expect(raw.userVersion, 21);
      final tables = {
        for (final row in raw.select(
          "SELECT name FROM sqlite_master WHERE type = 'table'",
        ))
          row['name'] as String,
      };
      expect(
        tables,
        isNot(contains('sync_destinations')),
        reason: 'an upgrade that cannot finish changes nothing',
      );
      expect(tables, isNot(contains('workspaces')));
    });
  });
}
