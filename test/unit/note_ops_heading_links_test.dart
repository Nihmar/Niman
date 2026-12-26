// A heading renamed in a note: the links to it in other notes are found
// through the index and followed through the write path (#1460).
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/core/settings/library_config_repo.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/db/indexer.dart';
import 'package:niman/src/editor/outline.dart';
import 'package:niman/src/library/note_ops.dart';
import 'package:path/path.dart' as p;

void main() {
  late Directory root;
  late Directory dbDir;
  late IndexDatabase db;
  late NoteOps ops;

  setUp(() async {
    root = await Directory.current.createTemp('niman_heading_links_');
    dbDir = await Directory.current.createTemp('niman_heading_links_db_');
    db = IndexDatabase(NativeDatabase(File(p.join(dbDir.path, 'test.sqlite'))));
    addTearDown(db.close);
    ops = NoteOps(
      root: root.path,
      db: db,
      indexer: Indexer(db),
      config: LibraryConfigRepo(root.path),
    );
  });

  tearDown(() async {
    await ops.writer.indexed;
    await root.delete(recursive: true);
    await dbDir.delete(recursive: true);
  });

  const before = '# Title\n\n## Details\n\nText [[#Details]].\n';
  const after = '# Title\n\n## More details\n\nText [[#Details]].\n';

  Future<void> seed() async {
    await ops.createNote(parentPath: '', name: 'Note', content: before);
    await ops.createNote(
      parentPath: '',
      name: 'Ref',
      content: 'See [[Note#Details]] and [[Other#Details]].\n',
    );
    await ops.createNote(
      parentPath: '',
      name: 'Md',
      content: '[x](Note.md#details)\n',
    );
    await ops.createNote(parentPath: '', name: 'Unrelated', content: 'Hi.\n');
    await ops.createNote(parentPath: '', name: 'Other', content: '# Details\n');
    await ops.writer.indexed;
  }

  test('the links to the renamed heading are found and followed', () async {
    await seed();
    // The renamed note is saved with its new heading, as closing it does.
    await ops.saveNote('Note.md', after);
    await ops.writer.indexed;
    final plan = await ops.planHeadingLinks(
      'Note.md',
      outlineOfText(before),
      outlineOfText(after),
    );
    expect(plan, isNotNull);
    expect(plan!.renames.single.to, 'More details');
    expect(plan.paths, ['Md.md', 'Note.md', 'Ref.md']);

    final report = await plan.apply();
    await ops.writer.indexed;
    expect(report.changed, 3);
    expect(
      await ops.readNote('Ref.md'),
      'See [[Note#More details]] and [[Other#Details]].\n',
    );
    expect(await ops.readNote('Md.md'), '[x](Note.md#more-details)\n');
    expect(
      await ops.readNote('Note.md'),
      '# Title\n\n## More details\n\nText [[#More details]].\n',
    );
    expect(await ops.readNote('Unrelated.md'), 'Hi.\n');
  });

  // Long enough that its links are read and rewritten in an isolate.
  final long = List.filled(3000, 'A paragraph of the novel.').join('\n\n');

  test('the links of a long note follow a heading and a name', () async {
    await seed();
    await ops.createNote(
      parentPath: '',
      name: 'Novel',
      content: '$long\n\nSee [[Note#Details]] and [[Ref]].\n',
    );
    await ops.saveNote('Note.md', after);
    await ops.writer.indexed;
    final plan = await ops.planHeadingLinks(
      'Note.md',
      outlineOfText(before),
      outlineOfText(after),
    );
    expect(plan!.paths, contains('Novel.md'));
    await plan.apply();
    await ops.writer.indexed;
    expect(
      await ops.readNote('Novel.md'),
      '$long\n\nSee [[Note#More details]] and [[Ref]].\n',
    );

    await ops.rename('Ref.md', 'Source', confirmLinks: (_) async => true);
    await ops.linkQuestion;
    await ops.writer.indexed;
    expect(
      await ops.readNote('Novel.md'),
      '$long\n\nSee [[Note#More details]] and [[Source]].\n',
    );
  });

  test('no plan when no heading was renamed or no link names one', () async {
    await seed();
    expect(
      await ops.planHeadingLinks(
        'Note.md',
        outlineOfText(before),
        outlineOfText(before),
      ),
      isNull,
    );
    expect(
      await ops.planHeadingLinks(
        'Unrelated.md',
        outlineOfText('# A\n'),
        outlineOfText('# B\n'),
      ),
      isNull,
    );
  });
}
