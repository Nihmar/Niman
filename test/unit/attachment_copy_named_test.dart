// #1582: whether a text still names a copy, once every link of it was rewritten
// to name the identical file that is kept. The two often have one name, and
// then the path written with it says which is meant.
import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/attachments/attachment_queries.dart';
import 'package:niman/src/attachments/unused/name_needle.dart';
import 'package:niman/src/attachments/unused/unicode_forms.dart';
import 'package:niman/src/attachments/unused/unused_attachments.dart';
import 'package:niman/src/core/settings/library_config_repo.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/db/indexer.dart';
import 'package:path/path.dart' as p;

void main() {
  late Directory root;
  late IndexDatabase db;
  late UnusedAttachments unused;
  var settled = true;

  setUp(() async {
    root = await Directory.current.createTemp('niman_copy_named_');
    db = IndexDatabase(NativeDatabase.memory());
    settled = true;
    unused = UnusedAttachments(
      root: root.path,
      db: db,
      config: LibraryConfigRepo(root.path),
      settled: () async => settled,
    );
  });

  tearDown(() async {
    unused.dispose();
    await db.close();
    await root.delete(recursive: true);
  });

  Future<File> write(String path, [String content = 'x']) async {
    final file = File(p.joinAll([root.path, ...path.split('/')]));
    await file.parent.create(recursive: true);
    return await file.writeAsString(content);
  }

  /// Whether the copy at [copy] is named, the file at [kept] taking its place,
  /// in a library with [texts].
  Future<bool> named(
    String copy,
    Map<String, String> texts, {
    String kept = 'assets/photo.png',
  }) async {
    await write(copy);
    await write(kept);
    for (final MapEntry(key: path, value: text) in texts.entries) {
      await write(path, text);
    }
    await Indexer(db).fullScan(root.path);
    return await unused.stillNamed(copy, instead: kept);
  }

  const copy = 'Trip/photo.png';

  group('of one name, it is not named', () {
    final others = {
      'by nothing': <String, String>{},
      'by a note rewritten to the whole path of the one kept': {
        'Note.md': '![[assets/photo.png]] and ![x](assets/photo.png)',
      },
      'by such a note beside it': {
        'Trip/Note.md': '![[assets/photo.png]]\n![](../assets/photo.png)',
      },
      'by a bare name elsewhere': {
        'Note.md': 'see photo.png and <video src="photo.png">',
        'Notes/page.html': '<img src="photo.png">',
        '.trash/Old.md': '![[photo.png]]',
        '.trash/.niman-trash.json': '{"Old.md":{"originalPath":"In/Old.md"}}',
      },
      'by a path to another folder of that name': {
        'Note.md': 'see Round/Trip/photo.png, My-Trip/photo.png',
        'Notes/page.html': '<img src="./Trip/x/../photo.jpg">',
      },
      'by an address of the web': {
        'Note.md': 'https://example.org/Trip/photo.png',
      },
      'by its folder and another extension': {'Note.md': 'Trip/photo.jpg'},
      'by the same words apart': {'Note.md': 'The trip: a photo.'},
    };
    for (final MapEntry(key: how, value: texts) in others.entries) {
      test(how, () async => expect(await named(copy, texts), isFalse));
    }

    test('the one kept in a folder whose name ends the same', () async {
      expect(
        await named(copy, {
          'Note.md': '![[My Trip/photo.png]] ![](My%20Trip/photo.png)',
        }, kept: 'My Trip/photo.png'),
        isFalse,
      );
    });

    test('the copy at the root, the one kept in a folder', () async {
      expect(
        await named('photo.png', {
          'In/Note.md': '![[assets/photo.png]] photo.png',
          'Note.md': '![[assets/photo.png]]',
        }),
        isFalse,
      );
    });

    test('the one kept at the root', () async {
      expect(
        await named(copy, {
          'Note.md': '![[photo.png]]',
          'In/Note.md': '![](../photo.png)',
        }, kept: 'photo.png'),
        isFalse,
      );
    });

    test('by the end of a path both have', () async {
      expect(
        await named('A/Trip/photo.png', {
          'Note.md': 'Trip/photo.png',
        }, kept: 'B/Trip/photo.png'),
        isFalse,
      );
    });
  });

  group('of one name, it is named', () {
    final uses = {
      'by its path in a sentence': {'Note.md': 'It is in Trip/photo.png.'},
      'by its path in a video': {
        'Note.md': '<video src="Trip/photo.png"></video>',
      },
      'by its path from the root': {'In/Note.md': '<a href="/Trip/photo.png">'},
      'by its path, escaped': {'page.html': '<img src="Trip%2Fphoto.png">'},
      'by its path in emphasis': {'Note.md': 'see _Trip/photo.png_'},
      'in a canvas': {'a.canvas': r'{"file":"Trip\/photo.png"}'},
      'with a path of Windows': {'Note.md': r'open Trip\photo.png'},
      'from the folder of the text': {
        'In/Deep/page.html': '<img src="../.././Trip/photo.png">',
      },
      'by a bare name beside it': {'Trip/page.html': '<img src="photo.png">'},
      'by ./ beside it': {'Trip/Note.md': 'see ./photo.png'},
      'in a property of many lines': {
        'Note.md': '---\nabout: |\n  one\n  Trip/photo.png\n---\n',
      },
      'by a property without the extension': {
        'Note.md': '---\ncover: Trip/photo\n---\n',
      },
      'by a link without the extension': {'Note.md': '![[Trip/photo]]'},
      'by such a link beside it': {'Trip/Note.md': '![[photo]]'},
      'in another case': {'Note.md': 'trip/PHOTO.png'},
      'in the trash': {'.trash/Old.md': 'Trip/photo.png'},
      'in the trash, from where the note was': {
        '.trash/Old.md': '![](../Trip/photo.png)',
        '.trash/.niman-trash.json': '{"Old.md":{"originalPath":"In/Old.md"}}',
      },
      'in the trash, by a note that was beside it': {
        '.trash/Trip/Old.md': 'photo.png',
        '.trash/.niman-trash.json': '{"Trip":{"originalPath":"Trip"}}',
      },
      'in the trash, by a note from nobody knows where': {
        '.trash/Old.md': 'photo.png',
      },
      'after the one kept': {
        'Note.md': '![[assets/photo.png]] was Trip/photo.png',
      },
    };
    for (final MapEntry(key: how, value: texts) in uses.entries) {
      test(how, () async => expect(await named(copy, texts), isTrue));
    }

    test('by its whole path on this device', () async {
      final whole = p.join(root.path, 'Trip', 'photo.png');
      expect(await named(copy, {'Note.md': 'at $whole'}), isTrue);
      expect(
        await named(copy, {'Note.md': whole.replaceAll('Trip', 'assets')}),
        isFalse,
      );
    });

    test('by the end of its path', () async {
      expect(
        await named('A/My Trip/photo.png', {
          'Note.md': 'see My Trip/photo.png',
        }),
        isTrue,
      );
    });

    test('with its marks apart', () async {
      expect(
        await named('Città/più.png', {
          'Note.md': decomposed('see Città/più.png'),
        }, kept: 'assets/più.png'),
        isTrue,
      );
    });

    test('a name with no word of the index', () async {
      expect(
        await named('Trip/\u{1F389}.png', {
          'Note.md': 'see Trip/\u{1F389}.png',
        }, kept: 'assets/\u{1F389}.png'),
        isTrue,
      );
      expect(
        await named('Trip/\u{1F389}.png', {
          'Note.md': 'see assets/\u{1F389}.png',
        }, kept: 'assets/\u{1F389}.png'),
        isFalse,
      );
    });
  });

  test('of another name, it is named by its name alone', () async {
    expect(await named('Trip/other.png', {}), isFalse);
    expect(await named('Trip/other.png', {'Note.md': 'other.png'}), isTrue);
    expect(
      await named('Trip/other.png', {
        'Note.md': 'Text.',
        '.trash/Old.md': 'other.png',
      }),
      isTrue,
    );
    // The same name in the other case, or in the other form of Unicode.
    expect(
      await named(copy, {
        'Note.md': '![[assets/Photo.PNG]]',
        '.trash/Old.md': 'Text.',
      }, kept: 'assets/Photo.PNG'),
      isFalse,
    );
  });

  test('is named when it cannot be told', () async {
    expect(await named(copy, {'Note.md': 'Text.'}), isFalse);
    settled = false;
    expect(await unused.stillNamed(copy, instead: 'assets/photo.png'), isTrue);
    settled = true;
    expect(await unused.stillNamed('gone.png', instead: 'photo.png'), isTrue);
    unused.dispose();
    expect(await unused.stillNamed(copy, instead: 'assets/photo.png'), isTrue);
  });

  test('a text without the name is not read for its names', () async {
    expect(
      await named('Trip/IMG_2041.png', {
        'a.html': 'nothing of it: img 204',
        'b.html': '<video src="Trip/img_2041.png">',
        '.trash/Old.md': 'Text.',
      }),
      isTrue,
    );
    expect(unused.textsRead, 1);
  });

  test('a name is found wherever it is, in whatever bytes', () async {
    const name = 'Trip/Été holiday.png';
    final letters = List.filled((1 << 20) - 8, 'x').join();
    for (final bytes in [
      // Over the end of the first piece read.
      utf8.encode('$letters été%20HOLIDAY.png'),
      [
        0xFF,
        0xFE,
        for (final unit in 'Été holiday.png'.codeUnits) ...[
          unit & 0xFF,
          unit >> 8,
        ],
      ],
      latin1.encode('Été holiday.png'),
      utf8.encode('E\u0301te\u0301 holiday.png'),
    ]) {
      await File(p.join(root.path, 'a.html')).writeAsBytes(bytes);
      expect(await named(name, {}), isTrue);
    }
    await File(p.join(root.path, 'a.html')).writeAsString('$letters holida');
    expect(await named(name, {}), isFalse);
  });

  group('a title of common words', () {
    const title = "Books/The Power of Seven (Été) & l'an.epub";
    const kept = 'Books/Seven.epub';
    final filler = List.filled(3000, 'the power of a seven').join(' ');
    final edge = List.filled((1 << 20) - 20, 'x').join();

    test('is not in a text that has the words apart', () async {
      expect(
        await named(title, {
          'a.html': filler,
          'b.html': 'The Power. $filler Of. $filler Seven, \u00E9t\u00E9 an',
        }, kept: kept),
        isFalse,
      );
      expect(unused.textsRead, 0);
    });

    for (final (how, text) in [
      ('as it is', "see The Power of Seven (Été) & l'an.epub"),
      ('in the other case', "see the power OF seven (été) & L'AN.EPUB"),
      (
        'with the marks apart',
        "The Power of Seven (E\u0301te\u0301) & l'an.epub",
      ),
      (
        'in an address',
        'src="The%20Power%20of%20Seven%20%28%C3%89t%C3%A9%29'
            '%20%26%20l%27an.epub"',
      ),
      (
        'in an address of an old program',
        'The%20Power%20of%20Seven%20(%C9t%E9)%20%26%20l%27an.epub',
      ),
      (
        'in the address of a form',
        'The+Power+of+Seven+(%C3%89t%C3%A9)+%26+l%27an.epub',
      ),
      (
        'in a page',
        'The&#32;Power of Seven (&Eacute;t&eacute;) &amp; l&#x27;an.epub',
      ),
      (
        'in an address in a page',
        'The&#37;20Power&#37;20of&#37;20Seven&#37;20(&#37;C3&#37;89t'
            '&#37;C3&#37;A9)&#37;20&#37;26&#37;20l&#37;27an.epub',
      ),
      (
        'in code',
        r'"The Power of Seven (\u00C9t\u00E9) \u0026 l\u0027an.epub"',
      ),
      ('by a link with no extension', "[[The Power of Seven (Été) & l'an]]"),
    ]) {
      test('is found $how, wherever it is', () async {
        for (final page in [text, '$filler $text $filler', '$edge $text']) {
          expect(await named(title, {'a.html': page}, kept: kept), isTrue);
        }
      });
    }

    test('is found in a property of a note in the trash', () async {
      expect(
        await named('Books/The Power of Seven.epub', {
          '.trash/Old.md': '---\nbook: The Power\n  of Seven\n---\n$filler',
        }, kept: kept),
        isTrue,
      );
    });

    test('and what was read for it is not all the names of a text', () async {
      await write('Books/Emma.epub');
      expect(
        await named(title, {
          'a.html': "The Power of Seven (Été) & l'an.epub $filler Emma.epub",
        }, kept: kept),
        isTrue,
      );
      final emma = await AttachmentQueries(db).byPaths(['Books/Emma.epub']);
      final found = await unused.mentions([...emma.values]);
      expect(found.byPath.keys, ['Books/Emma.epub']);
    });
  });

  test('what is looked for first are the runs no escape changes', () {
    String? runs(String path) => switch (needleOf(path)) {
      (:final runs, :final between) => '$runs $between',
      null => null,
    };
    expect(runs('a/IMG_2041 - x.png'), '[img, 2041, x] [1, 3]');
    expect(runs('a/caffe\u0300 al bar.png'), '[caff, al, bar] [2, 1]');
    expect(runs('a/\u{1F389}.png'), isNull);
    // With no extension its words are looked for, wherever they are.
    expect(runs('a/the licence'), '[licence] []');
  });

  test('sees a text changed since it was asked', () async {
    final hourAgo = DateTime.now().subtract(const Duration(hours: 1));
    expect(await named(copy, {'a.json': '"assets/photo.png"'}), isFalse);
    final text = File(p.join(root.path, 'a.json'));
    await text.setLastModified(hourAgo);
    expect(await unused.stillNamed(copy, instead: 'assets/photo.png'), isFalse);
    await text.writeAsString(jsonEncode('assets/photo.png Trip/photo.png'));
    expect(await unused.stillNamed(copy, instead: 'assets/photo.png'), isTrue);
  });
}
