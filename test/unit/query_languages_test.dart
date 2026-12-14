// The languages a query is stemmed in (#1508): the library's and those its
// notes name, read once and kept until the index changes.
import 'dart:async';

import 'package:drift/drift.dart'
    show ApplyInterceptor, QueryExecutor, QueryInterceptor, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/search/query/query_languages.dart';
import 'package:niman/src/search/tokens/stem_language.dart';

/// Holds the answer of the read of the notes' languages: it is taken from the
/// index when the read begins and lands when [gate] opens.
final class _Held extends QueryInterceptor {
  Completer<void>? gate;

  @override
  Future<List<Map<String, Object?>>> runSelect(
    QueryExecutor executor,
    String statement,
    List<Object?> args,
  ) async {
    final rows = await executor.runSelect(statement, args);
    if (statement.contains('frontmatter_fields')) await gate?.future;
    return rows;
  }
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late IndexDatabase db;
  late _Held held;
  late QueryLanguages languages;

  setUp(() {
    held = _Held();
    db = IndexDatabase(NativeDatabase.memory().interceptWith(held));
    languages = QueryLanguages(db, () => {StemLanguage.italian});
  });

  tearDown(() => db.close());

  Future<void> noteIn(int id, String lang) => db.customStatement(
    'INSERT INTO frontmatter_fields (note_id, key, value) '
    "VALUES ($id, 'lang', '$lang')",
  );

  test('the library languages and those of the notes, in order', () async {
    await noteIn(1, 'en');
    await noteIn(2, 'pt-BR');
    await noteIn(3, 'ru');
    expect(await languages.all(), [
      StemLanguage.italian,
      StemLanguage.english,
      StemLanguage.portuguese,
    ]);
  });

  test(
    'a change of the index during the read is not undone when it lands',
    () async {
      final gate = held.gate = Completer<void>();
      final first = languages.all();
      // The read has the index as it was, and the index changes under it.
      await Future<void>.delayed(const Duration(milliseconds: 50));
      held.gate = null;
      await noteIn(1, 'fr');
      languages.invalidate();
      gate.complete();
      // The old read lands: that query may use it, the next must not.
      expect(await first, [StemLanguage.italian]);
      expect(await languages.all(), [
        StemLanguage.italian,
        StemLanguage.french,
      ]);
    },
  );
}
