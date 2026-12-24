// #1581: which files are really unused. Each way a file can be used, or named,
// without an edge in the index keeps it from being offered as unused: from the
// list where it is a use, under *Check first* where it is only its name.
import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/attachments/attachment.dart';
import 'package:niman/src/attachments/attachment_kind.dart';
import 'package:niman/src/attachments/attachment_queries.dart';
import 'package:niman/src/attachments/unused/attachment_mention.dart';
import 'package:niman/src/attachments/unused/text_names.dart';
import 'package:niman/src/attachments/unused/unicode_forms.dart';
import 'package:niman/src/attachments/unused/unused_attachments.dart';
import 'package:niman/src/core/settings/library_config_repo.dart';
import 'package:niman/src/db/app_database.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/db/indexer.dart';
import 'package:niman/src/library/library_state.dart';
import 'package:niman/src/search/tokens/index_bounds.dart';
import 'package:path/path.dart' as p;

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late Directory root;
  late IndexDatabase db;
  late LibraryConfigRepo config;
  late UnusedAttachments unused;
  var settled = true;

  setUp(() async {
    root = await Directory.current.createTemp('niman_unused_');
    db = IndexDatabase(NativeDatabase.memory());
    config = LibraryConfigRepo(root.path);
    settled = true;
    unused = UnusedAttachments(
      root: root.path,
      db: db,
      config: config,
      settled: () async => settled,
    );
  });

  tearDown(() async {
    unused.dispose();
    await db.close();
    await root.delete(recursive: true);
  });

  /// Writes a file an hour ago: one of this very second is read again.
  Future<File> write(String path, [Object content = 'x']) async {
    final file = File(p.joinAll([root.path, ...path.split('/')]));
    await file.parent.create(recursive: true);
    await (content is String
        ? file.writeAsString(content)
        : file.writeAsBytes(content as List<int>));
    await file.setLastModified(
      DateTime.now().subtract(const Duration(hours: 1)),
    );
    return file;
  }

  Future<void> index() => Indexer(db).fullScan(root.path);

  Future<Set<String>> outside() async {
    final files = await unused.outside();
    expect(files.complete, isTrue);
    final all = await AttachmentQueries(db).everyOne();
    final byPath = await AttachmentQueries(db)
        .byPaths([for (final file in all) file.path]);
    return {
      for (final file in byPath.values)
        if (files.ids.contains(file.id)) file.path,
    };
  }

  Future<Map<String, AttachmentMention>> mentions(List<String> paths) async {
    final files = await AttachmentQueries(db).byPaths(paths);
    expect(files.keys, unorderedEquals(paths));
    final found = await unused.mentions([...files.values]);
    expect(found.complete, isTrue);
    return found.byPath;
  }

  /// Whether the file [name] is mentioned by a note that says [text], and by
  /// a page of the web that does.
  Future<void> expectNamed(
    String name,
    String text, {
    bool named = true,
  }) async {
    await write(name);
    await write('Note.md', text);
    await index();
    expect(
      await mentions([name]),
      named ? {name: const AttachmentMention.inText('Note.md')} : isEmpty,
      reason: 'in a note: $text',
    );
    await write('Note.md', 'Nothing.');
    await write('page.html', text);
    await index();
    expect(
      await mentions([name]),
      named ? {name: const AttachmentMention.inText('page.html')} : isEmpty,
      reason: 'in a page: $text',
    );
  }

  group('a use outside the notes', () {
    test('in the tasks and the events, as a link or in words', () async {
      for (final name in [
        'a.png', 'b c.png', 'dé.png', 'e.pdf.txt', 'stem.png', 'free.png', //
      ]) {
        await write('pics/$name');
      }
      await write('todo.txt', 'Print ![[A.png]] +home\n(A) see my b c.png now');
      await write('done.txt', 'x 2026-01-01 [scan](pics/d%C3%A9.png)');
      await write('calendar.txt', '2026-01-01 read pics/e.pdf.txt, [[stem]]');
      await index();
      expect(await outside(), {
        'pics/a.png', 'pics/b c.png', 'pics/dé.png', 'pics/e.pdf.txt', //
        'pics/stem.png',
      });
    });

    test('on the Home of the library and on that of the device', () async {
      await write('cover.png');
      await write('plan.svg');
      await write('free.png');
      await write(
        '.niman/home.json',
        jsonEncode({
          'tiles': [
            {
              'kind': 'some later tile',
              'picture': {'path': 'pics/cover.png'},
            },
          ],
        }),
      );
      await config.update(
        (it) => it.copyWith(
          deviceHome: {
            'tiles': [
              {'action': 'open', 'path': 'plan.svg'},
            ],
          },
        ),
      );
      await index();
      expect(await outside(), {'cover.png', 'plan.svg'});
      // A hand edit that does not read keeps what it names.
      await write('.niman/home.json', '{"tiles": [{"path": "free.png"},,]}');
      expect(await outside(), {'free.png', 'plan.svg'});
    });

    test('in a note in the trash, its folder trashed whole or not', () async {
      final uses = {
        'embed.png': '![[Embed.png]]',
        'stem.jpg': '![[stem]]',
        'md x.png': '![](old/md%20x.png)',
        'html.png': '<img width="1" src="html.png">',
        'film.mp4': '<video controls src="film.mp4"></video>',
        'poster.png': '<video poster=poster.png></video>',
        'voice.mp3': "<audio><source src='rec/voice.mp3'></audio>",
        'page.txt': '<a href="page.txt#top">page</a>',
        'code.png': '    ![[code.png]]',
        'ref.png': '![pic][1]\n\n[1]: ref.png',
      };
      for (final name in [...uses.keys, 'prop.png', 'free.png']) {
        await write('here/$name');
      }
      await write('.trash/One.md', uses.values.join('\n\n'));
      await write(
        '.trash/Folder/In/Two.md',
        '---\ncover: prop.png\n---\nText.',
      );
      await write('.trash/free.png');
      await write('.trash/.niman-trash.json', '{"a": "free.png"}');
      await index();
      expect(await outside(), {
        for (final name in [...uses.keys, 'prop.png']) 'here/$name',
      });
    });

    test('reads the trash again only when it changed', () async {
      await write('a.png');
      await write('b.png');
      final note = await write('.trash/One.md', '![[a.png]]');
      await write('.trash/Two.md', 'Text.');
      await index();
      expect(await outside(), {'a.png'});
      final reads = unused.textsRead;
      expect(await outside(), {'a.png'});
      expect(unused.textsRead, reads);
      await note.writeAsString('![[b.png]] now');
      expect(await outside(), {'b.png'});
      expect(unused.textsRead, reads + 1);
      await note.delete();
      expect(await outside(), isEmpty);
    });

    test('what cannot be read is said', () async {
      await write('a.png');
      await index();
      // A folder where the file should be: every system refuses to read it.
      await Directory(p.join(root.path, '.niman', 'home.json'))
          .create(recursive: true);
      expect((await unused.outside()).complete, isFalse);
      final verdict = await unused.check(['a.png']);
      expect(verdict.complete, isFalse);
    });
  });

  group('a mention, in a note and in another text', () {
    final written = {
      'as it is': ('my photo.png', 'I took my photo.png there.'),
      'in another case': ('Photo.PNG', 'see PHOTO.png'),
      'escaped as an address': ('my photo.png', 'x/my%20photo.png'),
      'escaped whole': (
        'my photo (1).png',
        'https://x.org/?u=pics%2Fmy%20photo%20%281%29.png',
      ),
      'with some of it escaped': ('a (b) & c.png', 'a%20(b)%20%26%20c.png'),
      'accents escaped': ('città.png', 'citt%C3%A0.png'),
      'accents escaped in Latin-1': ('città.png', 'citt%E0.png'),
      'accents apart': ('città.png', 'here: citta\u0300.png'),
      'accents apart on disk': ('citta\u0300.png', 'here: città.png'),
      'in a page': ('a & b.png', '<x y="a &amp; b.png">'),
      'an apostrophe in a page': ("l'uva.png", 'l&#39;uva.png'),
      'letters as references': ('città.png', 'citt&agrave;.png'),
      'letters as numbers': ('città.png', 'citt&#224;.png'),
      'in JSON': ('città.png', r'"citt\u00e0.png"'),
      'after a line of code': ('photo.png', r'"a\nphoto.png"'),
      'with a Windows path': ('photo.png', r'C:\Pics\photo.png'),
      'with # and brackets': ('a #1 [x]^.png', 'see a #1 [x]^.png'),
      'in Cyrillic': ('Мой файл.png', 'Вот мой файл.png'),
      'in Cyrillic, apart': ('Мой файл.png', decomposed('Вот мой файл.png')),
      'in Chinese, glued': ('照片.png', '这是我的照片.png在这里'),
      'in Korean, apart': (decomposed('사진.png'), '내 사진.png'),
      'in Japanese, apart': ('ガゾウ.png', decomposed('このガゾウ.png')),
      'an old ideogram': ('\u{F900}.png', '\u8C48.png'),
      'in curly quotes': ('photo.png', '\u201Cphoto.png\u201D'),
      'its folder and its stem': ('My Pics/my photo.png', 'My Pics/my photo'),
      'folder and stem, glued': ('图/照片.png', '图/照片在这里'),
      'no extension': ('LICENSE', 'Read the LICENSE.'),
      'only an emoji': ('\u{1F389}.png', 'see \u{1F389}.png'),
      'only an emoji, escaped': ('\u{1F389}.png', '%F0%9F%8E%89.png'),
      'only signs': ('+++.png', 'see +++.png'),
    };
    for (final MapEntry(key: how, value: (name, text)) in written.entries) {
      test(how, () => expectNamed(name, text));
    }

    test('a word equal to the stem is none', () async {
      await expectNamed('photo.png', 'I took a photo.', named: false);
    });

    test('another name that ends the same is none', () async {
      await write('hoto.png');
      await write('Note.md', 'photo.png');
      await write('page.html', 'photo.png');
      await index();
      expect(await mentions(['hoto.png']), isEmpty);
    });

    test('an emoji other than the one named is none', () async {
      await expectNamed('\u{1F389}.png', 'see \u{1F600}.png', named: false);
    });

    test('a name no Windows folder can have', () async {
      const name = 'a "b": c?.png';
      final file = Attachment(
        id: 0,
        path: name,
        kind: AttachmentKind.image,
        isBook: false,
        uses: 0,
        size: 1,
        modified: DateTime(2026),
      );
      Future<Map<String, AttachmentMention>> found() async =>
          (await unused.mentions([file])).byPath;
      for (final text in [name, 'a &quot;b&quot;: c?.png', 'a "b": c%3F.png']) {
        await write('Note.md', text);
        await write('page.html');
        await index();
        expect(await found(), {
          name: const AttachmentMention.inText('Note.md'),
        });
        await write('Note.md');
        await write('page.html', text);
        await index();
        expect(await found(), {
          name: const AttachmentMention.inText('page.html'),
        });
      }
    });

    test('a name with nothing to look for is not told', () async {
      await write('\u{1F389}');
      await index();
      expect(await mentions(['\u{1F389}']), {
        '\u{1F389}': const AttachmentMention.unsure(),
      });
    });
  });

  group('a mention in a note', () {
    test('in its properties, its code and its HTML', () async {
      for (final name in ['a', 'b', 'c', 'd', 'e', 'f']) {
        await write('pics/$name.png');
      }
      await write('A.md', '---\nabout: |\n  one\n  the a.png of it\n---\n');
      await write('B.md', '```\nopen b.png\n```');
      await write('C.md', '<video src="c.png"></video>');
      await write('D.md', '---\ncover: D\n---\n');
      await write('E.md', '---\ncover: pics/e\n---\n');
      await write('F.md', '---\ntitle: f\ntags: [f]\n---\nThe letter f.');
      await index();
      expect(
        await mentions([for (final it in 'abcdef'.split('')) 'pics/$it.png']),
        {
          for (final it in 'abcde'.split(''))
            'pics/$it.png': AttachmentMention.inText('${it.toUpperCase()}.md'),
        },
      );
    });

    test('a link to the name without its extension', () async {
      await write('photo.png');
      await write('più.png');
      await write('Note.md', '[[Photo]] and ![[Pi\u00F9|x]]');
      await index();
      expect(await mentions(['photo.png', 'più.png']), {
        'photo.png': const AttachmentMention.inText('Note.md'),
        'più.png': const AttachmentMention.inText('Note.md'),
      });
    });

    test('a name two files have, an edge of neither', () async {
      await write('a/photo.png');
      await write('b/photo.png');
      await write('Note.md', '![[photo.png]]');
      await index();
      final files = await AttachmentQueries(db).byPaths([
        'a/photo.png', 'b/photo.png', //
      ]);
      expect([for (final file in files.values) file.uses], [0, 0]);
      expect(await mentions(['a/photo.png', 'b/photo.png']), {
        'a/photo.png': const AttachmentMention.inText('Note.md'),
        'b/photo.png': const AttachmentMention.inText('Note.md'),
      });
    });

    test('at the end of a note of megabytes', () async {
      await write('photo.png');
      await write('Note.md', '${'word and word\n' * 200000}photo.png');
      await index();
      expect(await mentions(['photo.png']), {
        'photo.png': const AttachmentMention.inText('Note.md'),
      });
    });

    test('too long for its ideograms to be parted', () async {
      await write('照片.png');
      final filler = 'word and word\n' * (maxBigramBytes ~/ 14 + 1);
      await write('Note.md', '$filler这是我的照片.png');
      await index();
      expect(await mentions(['照片.png']), {
        '照片.png': const AttachmentMention.inText('Note.md'),
      });
    });

    test('the index has no words of', () async {
      await write('photo.png');
      await write('Note.md', 'the photo.png');
      await index();
      await db.customStatement('DELETE FROM notes_fts');
      expect(await mentions(['photo.png']), {
        'photo.png': const AttachmentMention.inText('Note.md'),
      });
    });

    test('in the trash, in words', () async {
      await write('photo.png');
      await write('.trash/Note.md', 'the photo.png');
      await index();
      expect(await outside(), isEmpty);
      expect(await mentions(['photo.png']), {
        'photo.png': const AttachmentMention.inTrash(),
      });
    });
  });

  group('the other texts', () {
    test('of every kind, those of a kind unknown too', () async {
      const texts = {
        'a.canvas': r'{"nodes":[{"type":"file","file":"pics\/a.png"}]}',
        'b.css': 'x { background: url(pics/b.png) }',
        'c.svg': '<image href="c.png"/>',
        'd.csv': 'id,file\n1,d.png\n2,z.png',
        'e.yaml': 'file: e.png',
        'f.unheard': 'f.png',
      };
      for (final MapEntry(key: name, value: text) in texts.entries) {
        await write(name, text);
        await write('pics/${name[0]}.png');
      }
      await write('wide.txt', [0xFF, 0xFE, ...utf16('g.png')]);
      await write('unmarked.txt', utf16('see h.png'));
      await write('pics/g.png');
      await write('pics/h.png');
      await write('packed.zip', 'i.png');
      await write('packed.unheard', [0, 1, ...utf8.encode('i.png')]);
      await write('pics/i.png');
      await index();
      expect(
        await mentions([
          for (final it in 'abcdefghi'.split('')) 'pics/$it.png',
        ]),
        {
          for (final name in texts.keys)
            'pics/${name[0]}.png': AttachmentMention.inText(name),
          'pics/g.png': const AttachmentMention.inText('wide.txt'),
          'pics/h.png': const AttachmentMention.inText('unmarked.txt'),
        },
      );
    });

    test('a text does not mention itself', () async {
      await write('a.csv', 'a.csv');
      await index();
      expect(await mentions(['a.csv']), isEmpty);
    });

    test('are read once, and again when they changed', () async {
      await write('photo.png');
      final text = await write('a.csv', 'one');
      await write('b.csv', 'y');
      await index();
      expect(await mentions(['photo.png']), isEmpty);
      final reads = unused.textsRead;
      expect(await mentions(['photo.png']), isEmpty);
      expect(unused.textsRead, reads);
      await text.writeAsString('now photo.png');
      // The list trusts the index, the check looks at the disk.
      expect(await mentions(['photo.png']), isEmpty);
      final verdict = await unused.check(['photo.png']);
      expect(verdict.mentioned, {
        'photo.png': const AttachmentMention.inText('a.csv'),
      });
      expect(unused.textsRead, reads + 1);
      await index();
      expect(await mentions(['photo.png']), {
        'photo.png': const AttachmentMention.inText('a.csv'),
      });
    });

    test('a name cut by the end of a piece is found', () {
      final reader = TextNamesReader()
        ..add('${'word ' * 5000}my%2')
        ..add('0photo.png and more');
      expect(reader.names.mayName(SoughtName('my photo.png')), isTrue);
      expect(reader.names.mayName(SoughtName('other.png')), isFalse);
    });
  });

  group('the check before a removal', () {
    test('tells the unused, the used and the mentioned', () async {
      for (final name in ['free', 'edge', 'task', 'named']) {
        await write('$name.png');
      }
      await write('book.epub');
      await write('Note.md', '![[edge.png]] and named.png');
      await write('todo.txt', 'task.png');
      await index();
      final verdict = await unused.check([
        'free.png', 'edge.png', 'task.png', 'named.png', 'book.epub', //
        'gone.png',
      ]);
      expect(verdict.complete, isTrue);
      expect([for (final file in verdict.unused) file.path], ['free.png']);
      expect(verdict.used, ['edge.png', 'task.png', 'book.epub', 'gone.png']);
      expect(verdict.mentioned, {
        'named.png': const AttachmentMention.inText('Note.md'),
      });
    });

    test('is not complete while the index is behind', () async {
      await write('free.png');
      await write('Note.md', 'Text.');
      await index();
      expect((await unused.check(['free.png'])).complete, isTrue);
      settled = false;
      expect((await unused.check(['free.png'])).complete, isFalse);
      settled = true;
      // A walk that did not end left the edges of a note waiting.
      await db.customStatement(
        'INSERT INTO pending_links (note_id, target, kind) '
        "VALUES (1, 'x', 'wiki')",
      );
      expect((await unused.check(['free.png'])).complete, isFalse);
      await db.customStatement('DELETE FROM pending_links');
      expect((await unused.check(['free.png'])).complete, isTrue);
      unused.dispose();
      expect((await unused.check(['free.png'])).complete, isFalse);
    });

    test('sees what was just saved in a real session', () async {
      final library = Directory(p.join(root.path, 'library'));
      for (final name in ['edge.png', 'named.png', 'free.png']) {
        await write('library/$name');
      }
      await write('library/Note.md', 'Nothing.');
      late IndexDatabase indexed;
      final controller = LibraryController(
        () async =>
            AppDatabase(NativeDatabase(File(p.join(root.path, 'app.db')))),
        indexDbFactory: (_) async => indexed = IndexDatabase(
          NativeDatabase(File(p.join(root.path, 'index.db'))),
        ),
        indexFileOf: (_) async => File(p.join(root.path, 'index.db')),
        rescanInterval: const Duration(hours: 1),
      );
      addTearDown(controller.dispose);
      await controller.open(library.path, create: false);
      final engine = UnusedAttachments(
        root: library.path,
        db: indexed,
        config: LibraryConfigRepo(library.path),
        settled: () async {
          await controller.ops!.writer.indexed;
          return true;
        },
      );
      addTearDown(engine.dispose);
      const paths = ['edge.png', 'named.png', 'free.png'];
      // The library is whole when its notes are read too.
      await controller.rescanNow();
      expect((await engine.check(paths)).unused, hasLength(3));
      // Long enough for its reading to wait until it is quiet.
      await controller.ops!.saveNote(
        'Note.md',
        '${'word and word\n' * 100000}![[edge.png]] named.png',
      );
      final verdict = await engine.check(paths);
      expect(verdict.complete, isTrue);
      expect([for (final file in verdict.unused) file.path], ['free.png']);
      expect(verdict.used, ['edge.png']);
      expect(verdict.mentioned.keys, ['named.png']);
      await controller.close();
    });
  });
}

/// [text] in little-endian UTF-16, with no mark.
List<int> utf16(String text) => [
  for (final unit in text.codeUnits) ...[unit & 0xFF, unit >> 8],
];
