// What the index remembers of the languages its stems were made with (#1508):
// each change of it is one transaction, so a process killed in the middle
// leaves the state as it was.
import 'package:drift/drift.dart'
    show ApplyInterceptor, QueryExecutor, QueryInterceptor, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/db/stem_state.dart';

/// Fails a write of the cursor while [failing] is set: the process that dies
/// between two of the writes of a change.
final class _Dying extends QueryInterceptor {
  bool failing = false;

  @override
  Future<void> runCustom(
    QueryExecutor executor,
    String statement,
    List<Object?> args,
  ) {
    if (failing && args.contains('stems_cursor') && args.contains('0')) {
      throw StateError('killed here');
    }
    return executor.runCustom(statement, args);
  }
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late IndexDatabase db;
  late _Dying dying;
  late StemState state;

  setUp(() async {
    dying = _Dying();
    db = IndexDatabase(NativeDatabase.memory().interceptWith(dying));
    state = StemState(db);
    // An index with a note, stemmed in Italian, and a pass for it at note 7.
    await db.customStatement(
      "INSERT INTO notes_fts (rowid, title, body) VALUES (1, 'a', 'b')",
    );
    expect(await state.arm('it'), isTrue);
    await state.advance(7);
  });

  tearDown(() => db.close());

  test('a change of languages killed before its cursor is written leaves the '
      'pass as it was', () async {
    dying.failing = true;
    await expectLater(state.arm('en'), throwsStateError);
    dying.failing = false;
    expect(await state.pending, 'it');
    expect(await state.cursor, 7);
  });

  test('the same for the pass finished, and for a note made stale', () async {
    // Finished: the three writes are one.
    await state.finish();
    expect(await state.done, 'it');
    expect(await state.pending, isNull);
    // A stale note re-opens it in one go.
    await state.stale(3, 'en');
    expect(await state.pending, 'en');
    expect(await state.cursor, 2);
    expect(await state.done, isNull);
    final pass = await state.pass;
    expect(pass, (signature: 'en', cursor: 2));
  });
}
