// A note's name written in another note without a link (#1461): the text
// finder, and the list built over the index, the full-text candidates and
// the notes' files.
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/core/settings/library_config_repo.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/db/indexer.dart';
import 'package:niman/src/library/note_ops.dart';
import 'package:niman/src/links/unlinked_mention_reader.dart';
import 'package:niman/src/links/unlinked_mentions.dart';
import 'package:path/path.dart' as p;

void main() {
  group('nameSpotsIn', () {
    List<String> found(String text, List<String> names) => [
      for (final s in nameSpotsIn(text, names)) text.substring(s.start, s.end),
    ];

    test('whole words, whatever the case', () {
      expect(
        found('Meet Project Alpha, project alpha and ProjectAlpha.', [
          'Project Alpha',
        ]),
        ['Project Alpha', 'project alpha'],
      );
      expect(found('Planning and replanning', ['plan']), isEmpty);
    });

    test('the longest name at a place wins', () {
      expect(found('About Project Alpha.', ['Project', 'Project Alpha']), [
        'Project Alpha',
      ]);
    });

    test('a name too short to count is none', () {
      expect(found('A note about it.', ['A', 'it']), isEmpty);
    });

    test('a link, an embed, code, a fence and the frontmatter are no text', () {
      const text =
          '---\ntitle: Celestia\n---\n\n'
          'See [[Celestia]] and [Celestia](celestia.md) and ![[Celestia]]\n'
          'and `Celestia` and [x][Celestia]\n\n'
          '```\nCelestia\n```\n\n'
          'Plain Celestia here, and **bold Celestia**.\n\n'
          '[Celestia]: celestia.md\n';
      expect(found(text, ['Celestia']), ['Celestia', 'Celestia']);
    });

    test('a name in a heading, a list, a quote and a table counts', () {
      const text =
          '# About Celestia\n\n- item Celestia\n\n> quote Celestia\n\n'
          '| a |\n|---|\n| Celestia |\n';
      expect(found(text, ['Celestia']), hasLength(4));
    });

    test("an escaped name is not the note's own text", () {
      expect(found(r'Cel\estia is here', ['Celestia']), isEmpty);
    });
  });

  group('linkFirstMention', () {
    test('writes the words as they were, the target when it is them', () {
      expect(
        linkFirstMention('Go to celestia now. Celestia.', [
          'Celestia',
        ], 'Celestia'),
        'Go to [[Celestia|celestia]] now. Celestia.',
      );
      expect(
        linkFirstMention('Go to Celestia now.', ['Celestia'], 'Celestia'),
        'Go to [[Celestia]] now.',
      );
    });

    test('an alias keeps the words as the alias', () {
      expect(
        linkFirstMention('The Moon Base.', ['Moon Base'], 'Celestia'),
        'The [[Celestia|Moon Base]].',
      );
    });

    test('a mention in a table row takes no alias', () {
      const text = '| name |\n|---|\n| the moon base |\n\nMoon base.\n';
      expect(
        linkFirstMention(text, ['Moon Base'], 'Celestia'),
        '| name |\n|---|\n| the moon base |\n\n[[Celestia|Moon base]].\n',
      );
    });

    test('no mention, no change', () {
      expect(linkFirstMention('Nothing.', ['Celestia'], 'Celestia'), isNull);
      expect(
        linkFirstMention('[[Celestia]]', ['Celestia'], 'Celestia'),
        isNull,
      );
    });
  });

  group('UnlinkedMentionReader', () {
    late Directory root;
    late Directory dbDir;
    late IndexDatabase db;
    late NoteOps ops;
    late UnlinkedMentionReader reader;

    setUp(() async {
      root = await Directory.current.createTemp('niman_unlinked_');
      dbDir = await Directory.current.createTemp('niman_unlinked_db_');
      db = IndexDatabase(
        NativeDatabase(File(p.join(dbDir.path, 'test.sqlite'))),
      );
      addTearDown(db.close);
      ops = NoteOps(
        root: root.path,
        db: db,
        indexer: Indexer(db),
        config: LibraryConfigRepo(root.path),
      );
      reader = UnlinkedMentionReader(db, read: ops.unlinkedMentionContexts);
    });

    tearDown(() async {
      await ops.writer.indexed;
      await root.delete(recursive: true);
      await dbDir.delete(recursive: true);
    });

    Future<void> seed() async {
      await ops.createNote(
        parentPath: '',
        name: 'Celestia',
        content: '---\naliases: [Moon Base]\n---\n\nThe note.\n',
      );
      await ops.createNote(
        parentPath: '',
        name: 'Names',
        content: 'We went to Celestia last year.\n',
      );
      await ops.createNote(
        parentPath: '',
        name: 'Alias',
        content: 'The moon base is quiet.\n',
      );
      await ops.createNote(
        parentPath: '',
        name: 'Linked',
        content: 'Celestia is [[Celestia]] already, and said Celestia too.\n',
      );
      await ops.createNote(
        parentPath: '',
        name: 'InCode',
        content: 'Only `Celestia` in code.\n',
      );
      await ops.createNote(
        parentPath: '',
        name: 'Other',
        content: 'Nothing.\n',
      );
      await ops.writer.indexed;
    }

    test('lists the notes that say the name or an alias, unlinked', () async {
      await seed();
      final found = await reader.unlinkedMentionsOf('Celestia.md');
      expect(found.names, containsAll(['Celestia', 'moon base']));
      // A note that links the note once is a candidate all the same: its
      // other, unlinked mention counts, the linked one does not.
      expect(
        {for (final m in found.items) m.path},
        {'Names.md', 'Alias.md', 'Linked.md'},
      );
      final linked = found.items.firstWhere((m) => m.path == 'Linked.md');
      expect(linked.context, contains('said Celestia too'));
      final names = found.items.firstWhere((m) => m.path == 'Names.md');
      expect(names.context, 'We went to Celestia last year.');
    });

    test('the target a link is written with is the shortest unique', () async {
      await seed();
      expect(await reader.linkTargetOf('Celestia.md'), 'Celestia');
      expect(await reader.linkTargetOf('Gone.md'), isNull);
    });

    test('linking a mention makes the note one that links', () async {
      await seed();
      final found = await reader.unlinkedMentionsOf('Celestia.md');
      await ops.rewriteNotes([
        'Alias.md',
      ], (path, text) => linkFirstMention(text, found.names, 'Celestia'));
      await ops.writer.indexed;
      expect(
        await ops.readNote('Alias.md'),
        'The [[Celestia|moon base]] is quiet.\n',
      );
      final after = await reader.unlinkedMentionsOf('Celestia.md');
      expect({for (final m in after.items) m.path}, {'Names.md', 'Linked.md'});
    });

    test('a note whose only mention is its link is not listed', () async {
      await ops.createNote(parentPath: '', name: 'Moon', content: 'x\n');
      await ops.createNote(
        parentPath: '',
        name: 'OnlyLinked',
        content: 'See [[Moon]] and [Moon](Moon.md).\n',
      );
      await ops.writer.indexed;
      expect((await reader.unlinkedMentionsOf('Moon.md')).items, isEmpty);
    });

    test(
      'the candidates are read in batches, a few isolates at once',
      () async {
        for (var i = 0; i < 40; i++) {
          await ops.createNote(
            parentPath: '',
            name: 'Many $i',
            content: 'We went to Celestia, trip $i.\n',
          );
        }
        await ops.createNote(parentPath: '', name: 'Celestia', content: 'x\n');
        await ops.writer.indexed;
        final sizes = <int>[];
        final batched = UnlinkedMentionReader(
          db,
          read: (paths, names) {
            sizes.add(paths.length);
            return ops.unlinkedMentionContexts(paths, names);
          },
        );
        final found = await batched.unlinkedMentionsOf('Celestia.md');
        expect(found.items, hasLength(UnlinkedMentionReader.shown));
        expect(found.truncated, isTrue);
        expect(sizes.every((n) => n <= UnlinkedMentionReader.batch), isTrue);
        // 30 notes found in 4 isolates' waves of 8: not a spawn a note.
        expect(sizes.length, lessThanOrEqualTo(8));
      },
    );

    test(
      'the best matches come first: the name in the title weighs more',
      () async {
        await ops.createNote(parentPath: '', name: 'Moon', content: 'x\n');
        await ops.createNote(
          parentPath: '',
          name: 'AAA',
          content: 'Long text about many things, and the Moon once.\n',
        );
        await ops.createNote(
          parentPath: '',
          name: 'ZZZ',
          content: '---\ntitle: Moon base\n---\n\nThe Moon.\n',
        );
        await ops.writer.indexed;
        final found = await reader.unlinkedMentionsOf('Moon.md');
        // Path order would put AAA first.
        expect(found.items.map((m) => m.path).toList(), ['ZZZ.md', 'AAA.md']);
      },
    );

    test('a note with a name too short to count lists nothing', () async {
      await ops.createNote(parentPath: '', name: 'It', content: 'x\n');
      await ops.createNote(parentPath: '', name: 'B', content: 'It is it.\n');
      await ops.writer.indexed;
      expect((await reader.unlinkedMentionsOf('It.md')).items, isEmpty);
    });
  });
}
