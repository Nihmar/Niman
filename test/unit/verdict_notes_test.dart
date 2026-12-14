// A file's rating, finished day and review, kept in its companion note
// (#1524): read without making one, written alone, made as annotating makes
// one.
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/annotations/annotation.dart';
import 'package:niman/src/annotations/companion_notes.dart';
import 'package:niman/src/annotations/file_verdict.dart';
import 'package:niman/src/annotations/verdict_notes.dart';
import 'package:niman/src/core/settings/library_config_repo.dart';
import 'package:niman/src/core/settings/library_settings.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/db/indexer.dart';
import 'package:niman/src/frontmatter/fields.dart';
import 'package:niman/src/library/note_ops.dart';
import 'package:niman/src/links/resolver.dart';
import 'package:niman/src/reading/book_location.dart';
import 'package:path/path.dart' as p;

const String _dune = 'Books/Dune.pdf';

void main() {
  late Directory root;
  late Directory dbDir;
  late IndexDatabase db;
  late NoteOps ops;
  late CompanionNotes companions;
  late VerdictNotes verdicts;

  setUp(() async {
    root = await Directory.current.createTemp('niman_verdict_');
    dbDir = await Directory.current.createTemp('niman_verdict_db_');
    db = IndexDatabase(NativeDatabase(File(p.join(dbDir.path, 'test.sqlite'))));
    final indexer = Indexer(db);
    ops = NoteOps(
      root: root.path,
      db: db,
      indexer: indexer,
      config: LibraryConfigRepo(root.path),
    );
    companions = CompanionNotes(
      fields: FieldRepo(db),
      links: LinkResolver(db),
      ops: ops,
    );
    verdicts = VerdictNotes(
      companions: companions,
      folder: 'Annotations',
      suffix: 'Annotation',
    );
    for (final book in [_dune, 'Books/Emma.epub']) {
      File(p.join(root.path, book))
        ..parent.createSync(recursive: true)
        ..writeAsBytesSync([0]);
    }
    await indexer.fullScan(root.path);
  });

  tearDown(() async {
    await ops.writer.indexed;
    await db.close();
    await root.delete(recursive: true);
    await dbDir.delete(recursive: true);
  });

  String read(String path) => File(p.join(root.path, path)).readAsStringSync();

  Future<String> annotate(int page, [String comment = '']) async {
    final written = await companions.write(
      Annotation(
        path: _dune,
        place: PdfLocation(page: page),
        label: 'p. $page',
        comment: comment,
      ),
      folder: 'Annotations',
      suffix: 'Annotation',
      linkType: LinkType.wikilink,
    );
    return written.path;
  }

  bool exists(String path) => File(p.join(root.path, path)).existsSync();

  group('reading', () {
    test('a file with no companion says nothing, and none is made', () async {
      expect(await verdicts.read(_dune), FileVerdict.none);
      expect(Directory(p.join(root.path, 'Annotations')).existsSync(), isFalse);
      expect(await companions.of(_dune), isEmpty);
    });

    test('reads a companion written by hand, wherever it is', () async {
      await ops.createNote(
        parentPath: '',
        name: 'My reading',
        content:
            '---\nannotates: "[[Dune.pdf]]"\nrating: 5\n'
            'finished: 2026-11-30\n---\n\nSublime.\n',
      );
      final verdict = await verdicts.read(_dune);
      expect(verdict.rating, 5);
      expect(verdict.finished, DateTime(2026, 11, 30));
      expect(verdict.review, 'Sublime.');
    });

    test("another file's companion is not this file's", () async {
      await verdicts.setRating('Books/Emma.epub', 2);
      expect(await verdicts.read(_dune), FileVerdict.none);
    });

    test('with several companions, the first in path order answers', () async {
      await ops.createNote(
        parentPath: '',
        name: 'b',
        content: '---\nannotates: "[[Dune.pdf]]"\nrating: 1\n---\n',
      );
      await ops.createNote(
        parentPath: '',
        name: 'a',
        content: '---\nannotates: "[[Dune.pdf]]"\nrating: 3\n---\n',
      );
      expect((await verdicts.read(_dune)).rating, 3);
      await verdicts.setRating(_dune, 4);
      expect(read('a.md'), contains('rating: 4'));
      expect(read('b.md'), contains('rating: 1'));
    });
  });

  group('writing makes the companion as annotating does', () {
    test('a rating, in the annotations folder, named after the file', () async {
      final note = await verdicts.setRating(_dune, 4);
      expect(note, 'Annotations/Dune - Annotation.md');
      expect(
        read(note!),
        '---\nannotates: "[[Books/Dune.pdf]]"\nrating: 4\n---\n',
      );
      expect(await companions.of(_dune), [note]);
      expect((await verdicts.read(_dune)).rating, 4);
    });

    test('a finished day', () async {
      final note = await verdicts.setFinished(_dune, DateTime(2026, 12, 2));
      expect(read(note!), contains('finished: 2026-12-02\n'));
    });

    test('a review', () async {
      final note = await verdicts.setReview(_dune, 'Slow, then superb.');
      expect(
        read(note!),
        '---\nannotates: "[[Books/Dune.pdf]]"\n---\n\nSlow, then superb.\n',
      );
      expect((await verdicts.read(_dune)).review, 'Slow, then superb.');
    });

    test('the one annotating made is the one it writes to', () async {
      final note = await annotate(3, 'First.');
      expect(await verdicts.setRating(_dune, 5), note);
      expect(await companions.of(_dune), [note]);
      expect(
        Directory(p.join(root.path, 'Annotations')).listSync(),
        hasLength(1),
      );
    });

    test('and annotating after joins the note the verdict made', () async {
      final note = (await verdicts.setReview(_dune, 'Review.'))!;
      await verdicts.setRating(_dune, 2);
      expect(await annotate(8, 'Later.'), note);
      final text = read(note);
      expect(text.indexOf('Review.'), lessThan(text.indexOf('## p. 8')));
      final verdict = await verdicts.read(_dune);
      expect(verdict.review, 'Review.');
      expect(verdict.rating, 2);
    });

    test('clearing what is not there makes nothing', () async {
      expect(await verdicts.setRating(_dune, null), isNull);
      expect(await verdicts.setFinished(_dune, null), isNull);
      expect(await verdicts.setReview(_dune, '  \n'), isNull);
      expect(Directory(p.join(root.path, 'Annotations')).existsSync(), isFalse);
    });

    test('a rating out of range is refused', () async {
      expect(() => verdicts.setRating(_dune, 0), throwsRangeError);
      expect(() => verdicts.setRating(_dune, 6), throwsRangeError);
      expect(exists('Annotations'), isFalse);
    });
  });

  group('each part is written alone', () {
    late String note;
    const body =
        '\nOld review.\n\n## p. 3\n\n[[Books/Dune.pdf#page=3|p. 3]]\n\nSaid.\n\n'
        '> The spice.\n> — [[Books/Dune.pdf#page=9&highlight=green]]\n';
    String text({String extra = ''}) =>
        '---\n# mine\nannotates: "[[Dune.pdf]]"\n${extra}tags: [a, b]\n'
        '---\n$body';

    setUp(() async {
      note = (await ops.createNote(
        parentPath: '',
        name: 'Dune notes',
        content: text(),
      )).path;
    });

    test('the rating goes in the frontmatter and nowhere else', () async {
      await verdicts.setRating(_dune, 4);
      expect(
        read(note),
        text(extra: 'rating: 4\n')
            .replaceFirst('rating: 4\ntags: [a, b]', 'tags: [a, b]\nrating: 4'),
      );
      await verdicts.setRating(_dune, 2);
      expect(read(note), contains('rating: 2\n'));
      expect(read(note), isNot(contains('rating: 4')));
      await verdicts.setRating(_dune, null);
      expect(read(note), text());
    });

    test('the day goes in the frontmatter and nowhere else', () async {
      await verdicts.setFinished(_dune, DateTime(2026, 12, 2));
      expect(read(note), contains('finished: 2026-12-02\n'));
      expect(read(note).substring(read(note).indexOf('\n---\n') + 5), body);
      await verdicts.setFinished(_dune, null);
      expect(read(note), text());
    });

    test('the review replaces its block and nothing else', () async {
      await verdicts.setReview(_dune, 'A new review.\n\nIn two parts.');
      expect(
        read(note),
        text().replaceFirst(
          'Old review.\n',
          'A new review.\n\nIn two parts.\n',
        ),
      );
      await verdicts.setReview(_dune, '');
      final cleared = read(note);
      expect(cleared, contains('---\n\n## p. 3'));
      expect(cleared, isNot(contains('review')));
      expect(
        cleared.substring(cleared.indexOf('## p. 3')),
        body.substring(body.indexOf('## p. 3')),
      );
    });

    test('a review above a highlight with no annotation', () async {
      final file = (await ops.createNote(
        parentPath: '',
        name: 'Emma notes',
        content:
            '---\nannotates: "[[Emma.epub]]"\n---\n'
            '> Quoted.\n> — [[Books/Emma.epub#chapter=a.xhtml&line=2&highlight=blue]]\n',
      )).path;
      await verdicts.setReview('Books/Emma.epub', 'Witty.');
      expect(
        read(file),
        '---\nannotates: "[[Emma.epub]]"\n---\n\nWitty.\n\n'
        '> Quoted.\n> — [[Books/Emma.epub#chapter=a.xhtml&line=2&highlight=blue]]\n',
      );
    });

    test('the same write twice leaves the file as it was', () async {
      await verdicts.setRating(_dune, 3);
      final first = File(p.join(root.path, note)).lastModifiedSync();
      final bytes = read(note);
      await verdicts.setRating(_dune, 3);
      await verdicts.setReview(_dune, 'Old review.');
      expect(read(note), bytes);
      expect(File(p.join(root.path, note)).lastModifiedSync(), first);
    });

    test(
      'a value that does not read is not rewritten by another write',
      () async {
        final other = (await ops.createNote(
          parentPath: '',
          name: 'Emma notes',
          content:
              '---\nannotates: "[[Emma.epub]]"\nrating: five\n'
              'finished: soon\n---\n\nFine.\n',
        )).path;
        const emma = 'Books/Emma.epub';
        final verdict = await verdicts.read(emma);
        expect(verdict.rating, isNull);
        expect(verdict.finished, isNull);
        await verdicts.setReview(emma, 'Better.');
        expect(read(other), contains('rating: five\nfinished: soon\n'));
        await verdicts.setRating(emma, 3);
        expect(read(other), contains('rating: 3\nfinished: soon\n'));
        await verdicts.setFinished(emma, DateTime(2026, 12, 2));
        expect(read(other), contains('rating: 3\nfinished: 2026-12-02\n'));
        expect(read(other), contains('Better.'));
        // Cleared by name: the key goes, the other stays.
        await verdicts.setRating(emma, null);
        expect(read(other), isNot(contains('rating')));
        expect(read(other), contains('finished: 2026-12-02\n'));
      },
    );

    test('a note in CRLF stays in CRLF', () async {
      final crlf = (await ops.createNote(
        parentPath: '',
        name: 'Emma notes',
      )).path;
      File(p.join(root.path, crlf)).writeAsBytesSync(
        '---\r\nannotates: "[[Emma.epub]]"\r\n---\r\n\r\nOld.\r\n\r\n'
                '## p. 1\r\n\r\n[[Books/Emma.epub#chapter=a.xhtml&line=1|x]]\r\n'
            .codeUnits,
      );
      await ops.writer.indexed;
      await Indexer(db).fullScan(root.path);
      await verdicts.setRating('Books/Emma.epub', 5);
      await verdicts.setFinished('Books/Emma.epub', DateTime(2026, 1, 2));
      await verdicts.setReview('Books/Emma.epub', 'New.\n\nAnd more.');
      final text = read(crlf);
      expect(
        text,
        '---\r\nannotates: "[[Emma.epub]]"\r\nrating: 5\r\n'
        'finished: 2026-01-02\r\n---\r\n\r\nNew.\r\n\r\nAnd more.\r\n\r\n'
        '## p. 1\r\n\r\n[[Books/Emma.epub#chapter=a.xhtml&line=1|x]]\r\n',
      );
      expect(text.replaceAll('\r\n', ''), isNot(contains('\n')));
      final verdict = await verdicts.read('Books/Emma.epub');
      expect(verdict.rating, 5);
      expect(verdict.review, 'New.\n\nAnd more.');
    });
  });

  group('finishing', () {
    test(
      'sets the day when there is none, and keeps the one there is',
      () async {
        expect(
          await verdicts.finishIfUnset(_dune, DateTime(2026, 12, 2)),
          isTrue,
        );
        expect((await verdicts.read(_dune)).finished, DateTime(2026, 12, 2));
        expect(
          await verdicts.finishIfUnset(_dune, DateTime(2026, 12, 9)),
          isFalse,
        );
        expect((await verdicts.read(_dune)).finished, DateTime(2026, 12, 2));
      },
    );

    test('over a day that does not read, writes one', () async {
      await ops.createNote(
        parentPath: '',
        name: 'n',
        content: '---\nannotates: "[[Dune.pdf]]"\nfinished: soon\n---\n',
      );
      expect(
        await verdicts.finishIfUnset(_dune, DateTime(2026, 12, 2)),
        isTrue,
      );
      expect((await verdicts.read(_dune)).finished, DateTime(2026, 12, 2));
    });

    test('after the day was cleared, writes again', () async {
      await verdicts.finishIfUnset(_dune, DateTime(2026, 12, 2));
      await verdicts.setFinished(_dune, null);
      expect((await verdicts.read(_dune)).isRead, isFalse);
      expect(
        await verdicts.finishIfUnset(_dune, DateTime(2026, 12, 5)),
        isTrue,
      );
    });
  });
}
