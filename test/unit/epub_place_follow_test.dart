// A book's edited chapter followed in its notes and where it was left
// (#1536): companions, decks, other notes through the index's edges, the
// reading position, and what is not touched.
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/annotations/annotation.dart';
import 'package:niman/src/annotations/companion_notes.dart';
import 'package:niman/src/annotations/epub_place_follow.dart';
import 'package:niman/src/annotations/verdict_notes.dart';
import 'package:niman/src/core/settings/library_config_repo.dart';
import 'package:niman/src/core/settings/library_settings.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/db/indexer.dart';
import 'package:niman/src/epub/edit/epub_moves.dart';
import 'package:niman/src/epub/edit/epub_moves_blocks.dart';
import 'package:niman/src/flashcards/deck.dart';
import 'package:niman/src/frontmatter/fields.dart';
import 'package:niman/src/library/note_ops.dart';
import 'package:niman/src/links/mention_reader.dart';
import 'package:niman/src/links/resolver.dart';
import 'package:niman/src/markdown/render/mark_highlight.dart';
import 'package:niman/src/reading/book_location.dart';
import 'package:niman/src/reading/reading_positions.dart';
import 'package:path/path.dart' as p;

const String _book = 'Books/Dune.epub';
const String _chapter = 'OEBPS/ch1.xhtml';
const String _a = 'The first paragraph says nothing of interest to anyone.';
const String _b = 'Second, a long sentence about quokkas and other marsupials.';
const String _c = 'Third has the walrus, the carpenter and some oysters.';
const String _words = 'long sentence about quokkas';

String _md(List<String> paragraphs) => '${paragraphs.join('\n\n')}\n';

void main() {
  late Directory root;
  late Directory dbDir;
  late IndexDatabase db;
  late NoteOps ops;
  late Indexer indexer;
  late EpubPlaceFollow follow;
  late ReadingPositions positions;
  late CompanionNotes companions;

  final before = _md([_a, _b, _c]);
  final after = _md(['A new paragraph above.', _a, _b, _c]);
  late Map<String, ChapterMoves> moves;

  setUp(() async {
    root = await Directory.current.createTemp('niman_follow_');
    dbDir = await Directory.current.createTemp('niman_follow_db_');
    db = IndexDatabase(NativeDatabase(File(p.join(dbDir.path, 'test.sqlite'))));
    indexer = Indexer(db);
    ops = NoteOps(
      root: root.path,
      db: db,
      indexer: indexer,
      config: LibraryConfigRepo(root.path),
    );
    positions = ReadingPositions(root.path);
    final resolver = LinkResolver(db);
    follow = EpubPlaceFollow(
      ops: ops,
      fields: FieldRepo(db),
      links: resolver,
      mentions: MentionReader(db, resolver),
      positions: positions,
    );
    companions = CompanionNotes(
      fields: FieldRepo(db),
      links: resolver,
      ops: ops,
    );
    for (final file in [_book, 'Books/Other.epub']) {
      File(p.join(root.path, file))
        ..parent.createSync(recursive: true)
        ..writeAsBytesSync([0]);
    }
    await indexer.fullScan(root.path);
    moves = {_chapter: ChapterMoves.between(before, after)};
  });

  tearDown(() async {
    await ops.writer.indexed;
    await db.close();
    await root.delete(recursive: true);
    await dbDir.delete(recursive: true);
  });

  Annotation passage(String words, {String comment = '', String? file}) {
    final block = drawnBlocksOf(before)
        .firstWhere((b) => b.text.contains(words));
    final at = block.text.indexOf(words);
    return Annotation(
      path: file ?? _book,
      place: EpubLocation(
        chapter: _chapter,
        line: block.startLine,
        chars: (start: at, end: at + words.length),
      ),
      label: 'Dune, One',
      quote: words,
      comment: comment,
    );
  }

  Future<void> annotate(Annotation a) => companions.write(
    a,
    folder: 'Annotations',
    suffix: 'Annotation',
    linkType: LinkType.wikilink,
  );

  String read(String path) => File(p.join(root.path, path)).readAsStringSync();

  Future<String> note(String name, String content) async {
    final made = await ops.createNote(
      parentPath: '',
      name: name,
      content: content,
    );
    await ops.writer.indexed;
    return made.path;
  }

  test('a companion, a deck and a note follow, the rest stays', () async {
    await annotate(
      passage(_words, comment: 'Mentions long sentence about quokkas.'),
    );
    await annotate(
      passage('walrus, the carpenter').highlighted(HighlightColour.green),
    );
    const link =
        '[[Books/Dune.epub#chapter=OEBPS/ch1.xhtml&line=2&chars=10-37|Dune, One]]';
    final deck = await note(
      'Dune cards',
      '---\ntype: flashcard\ndeck: Books\n---\n\n'
          'Where? ==$_words== — $link\n',
    );
    final other = await note('Thoughts', 'Read $link today.\n');
    final unrelated = await note(
      'Other',
      'Read [[Books/Other.epub#chapter=OEBPS/ch1.xhtml&line=2]].\n',
    );
    final plain = await note('Plain', 'No links; $_words\n');
    final companionPath = (await companions.of(_book)).single;
    final untouched = {unrelated: read(unrelated), plain: read(plain)};
    final cardsBefore = [for (final c in Deck.read(read(deck)).cards) c.key];

    final plan = await follow.plan(_book, moves);
    expect(
      plan.notes.map((n) => n.path),
      unorderedEquals([companionPath, deck, other]),
    );
    expect(plan.changing, (
      highlights: 1,
      annotations: 1,
      bookmarks: 0,
      links: 2,
    ));
    expect(plan.lost, isEmpty);
    expect(plan.pending, containsAll([companionPath, deck, other]));
    final report = await plan.apply();

    expect(report.complete, isTrue);
    expect(report.updated, unorderedEquals([companionPath, deck, other]));
    expect(read(companionPath), contains('line=4'));
    expect(
      read(companionPath),
      contains('Mentions long sentence about quokkas.'),
    );
    expect(read(deck), contains('line=4&chars=10-37'));
    expect(read(deck), contains('==$_words=='));
    expect(read(other), contains('line=4&chars=10-37'));
    for (final MapEntry(:key, :value) in untouched.entries) {
      expect(read(key), value);
    }
    // A card is told apart by its question, not by a link.
    expect([for (final c in Deck.read(read(deck)).cards) c.key], cardsBefore);
    expect(plan.pending, isEmpty);
  });

  test('what a companion carries besides marks is the bytes it was', () async {
    await annotate(passage(_words));
    final path = (await companions.of(_book)).single;
    final verdict = VerdictNotes(
      companions: companions,
      folder: 'Annotations',
      suffix: 'Annotation',
    );
    await verdict.setRating(_book, 4);
    await verdict.setReview(_book, 'A review of long sentence about quokkas.');
    await ops.writer.indexed;
    final text = read(path);
    final plan = await follow.plan(_book, moves);
    await plan.apply();
    final now = read(path);
    expect(now.replaceAll('line=4', 'line=2'), text);
    expect(now, contains('rating: 4'));
    expect(now, contains('A review of long sentence about quokkas.'));
  });

  test('a CRLF companion stays CRLF, and a note that needs nothing is not '
      'written', () async {
    await annotate(passage(_words));
    final path = (await companions.of(_book)).single;
    File(p.join(root.path, path))
        .writeAsStringSync(read(path).replaceAll('\n', '\r\n'));
    await indexer.fullScan(root.path);
    // A note linking to a chapter that did not change.
    final steady = await note(
      'Steady',
      'See [[Books/Dune.epub#chapter=OEBPS/ch9.xhtml&line=2]].\n',
    );
    final stamp = File(p.join(root.path, steady)).lastModifiedSync();
    final plan = await follow.plan(_book, moves);
    final report = await plan.apply();
    final written = File(p.join(root.path, path)).readAsStringSync();
    expect(written, contains('line=4'));
    expect(written.replaceAll('\r\n', ''), isNot(contains('\n')));
    expect(report.updated, [path]);
    expect(File(p.join(root.path, steady)).lastModifiedSync(), stamp);
  });

  test('a passage that is gone keeps its quote and its link', () async {
    await annotate(passage(_words));
    final path = (await companions.of(_book)).single;
    final text = read(path);
    final gone = {
      _chapter: ChapterMoves.between(before, _md([_a, _c])),
    };
    final plan = await follow.plan(_book, gone);
    expect(plan.lost, hasLength(1));
    expect(plan.lost.single.quote, _words);
    expect(plan.changing, (
      highlights: 0,
      annotations: 0,
      bookmarks: 0,
      links: 0,
    ));
    final report = await plan.apply();
    expect(report.updated, isEmpty);
    expect(read(path), text);
  });

  test('a bookmark whose words are gone is not lost (#1573)', () async {
    final place = passage('Second, a long').place;
    await annotate(
      Annotation(
        path: _book,
        place: place,
        label: 'Marsupials',
        quote: 'Second, a long',
        bookmark: true,
      ),
    );
    final path = (await companions.of(_book)).single;
    final gone = {
      _chapter: ChapterMoves.between(before, _md([_a, _c])),
    };
    final plan = await follow.plan(_book, gone);
    expect(plan.lost, isEmpty);
    expect(plan.changing, (
      highlights: 0,
      annotations: 0,
      bookmarks: 1,
      links: 0,
    ));
    expect((await plan.apply()).updated, [path]);
    final mark = (await companions.marksOf(_book)).single;
    expect(mark.isBookmark, isTrue);
    expect(mark.label, 'Marsupials');
    expect(_c, startsWith(mark.quote));
    final written = read(path);
    expect((await (await follow.plan(_book, gone)).apply()).updated, isEmpty);
    expect(read(path), written);
  });

  test('applied twice, nothing moves twice; a note that failed is done '
      'when asked again', () async {
    await annotate(passage(_words));
    final first = (await companions.of(_book)).single;
    const link =
        '[[Books/Dune.epub#chapter=OEBPS/ch1.xhtml&line=2&chars=10-37|Dune]]';
    final fragile = await note('Fragile', 'Read $link.\n');
    final sturdy = await note('Sturdy', 'Read $link.\n');
    final plan = await follow.plan(_book, moves);
    // The note goes away under the plan.
    final gone = File(p.join(root.path, fragile));
    final content = gone.readAsStringSync();
    gone.deleteSync();
    final report = await plan.apply();
    expect(report.complete, isFalse);
    expect(report.failed, [fragile]);
    expect(report.updated, containsAll([first, sturdy]));
    expect(plan.pending, [fragile]);
    final settled = read(sturdy);
    expect(settled, contains('line=4'));
    gone.writeAsStringSync(content);
    final again = await plan.apply();
    expect(again.complete, isTrue);
    expect(again.updated, [fragile]);
    expect(read(fragile), contains('line=4&chars=10-37'));
    expect(read(sturdy), settled);
    // A plan made anew over notes already followed finds the marks by
    // their words and moves none.
    final later = await follow.plan(_book, moves);
    expect(later.changing.highlights + later.changing.annotations, 0);
  });

  test('the reading position follows, and is no arrival', () async {
    final at = drawnBlocksOf(before).last.startLine;
    await positions.write(
      _book,
      EpubLocation(chapter: _chapter, line: at, fraction: 0.3),
      at: DateTime.utc(2026, 12, 2),
      progress: 0.4,
    );
    final arrived = <ReadingArrival>[];
    final listening = ReadingPositions.arrivals.listen(arrived.add);
    addTearDown(listening.cancel);
    final plan = await follow.plan(_book, moves);
    expect(
      plan.position!.to,
      EpubLocation(chapter: _chapter, line: at + 2, fraction: 0.3),
    );
    final report = await plan.apply();
    expect(report.positionMoved, isTrue);
    expect(
      await positions.read(_book),
      EpubLocation(chapter: _chapter, line: at + 2, fraction: 0.3),
    );
    final entry = (await positions.entries()).single;
    expect(entry.progress, 0.4);
    expect(entry.at, DateTime.utc(2026, 12, 2));
    await Future<void>.delayed(Duration.zero);
    expect(arrived, isEmpty);
  });

  test('a book none of whose chapters changed plans nothing', () async {
    await annotate(passage(_words));
    final plan = await follow.plan(_book, {
      _chapter: ChapterMoves.between(before, before),
    });
    expect(plan.notes, isEmpty);
    expect(plan.pending, isEmpty);
  });

  test('a note that opens with the link is followed', () async {
    const link =
        '[[Books/Dune.epub#chapter=OEBPS/ch1.xhtml&line=2&chars=10-37|Dune]]';
    final first = await note('Opens', '$link is where it starts.\n');
    final plan = await follow.plan(_book, moves);
    expect(plan.unread, isEmpty);
    expect(plan.notes.map((n) => n.path), [first]);
    await plan.apply();
    expect(read(first), startsWith('[[Books/Dune.epub#chapter=OEBPS/ch1'));
    expect(read(first), contains('line=4&chars=10-37|Dune]] is where'));
  });

  test('a note that cannot be read is in the plan, and tried again', () async {
    const link =
        '[[Books/Dune.epub#chapter=OEBPS/ch1.xhtml&line=2&chars=10-37|Dune]]';
    final lost = await note('Locked', 'Read $link.\n');
    final other = await note('Fine', 'Read $link.\n');
    final file = File(p.join(root.path, lost));
    final content = file.readAsStringSync();
    file.deleteSync();
    final plan = await follow.plan(_book, moves);
    expect(plan.unread, [lost]);
    expect(plan.notes.map((n) => n.path), [other]);
    expect(plan.pending, containsAll([lost, other]));
    final failed = await plan.apply();
    expect(failed.failed, [lost]);
    expect(failed.complete, isFalse);
    expect(plan.unread, [lost]);
    file.writeAsStringSync(content);
    final again = await plan.apply();
    expect(again.complete, isTrue);
    expect(again.updated, [lost]);
    expect(plan.unread, isEmpty);
    expect(read(lost), contains('line=4&chars=10-37'));
    expect(read(other), contains('line=4&chars=10-37'));
  });

  test('a quote the user touched is counted apart and left', () async {
    final edited = {
      _chapter: ChapterMoves.between(
        before,
        _md([
          _a,
          _b.replaceFirst('sentence about', 'sentence almost entirely about'),
          _c,
        ]),
      ),
    };
    await annotate(passage(_words, comment: 'Mine.'));
    final path = (await companions.of(_book)).single;
    File(p.join(root.path, path)).writeAsStringSync(
      read(path).replaceFirst(
        '> $_words\n',
        '> [!quote] A title\n> $_words\n> and my comment\n',
      ),
    );
    await indexer.fullScan(root.path);
    final text = read(path);
    final plan = await follow.plan(_book, edited);
    expect(plan.quotesKept, 1);
    expect(plan.changing.annotations, 1);
    await plan.apply();
    final now = read(path);
    expect(now, contains('> [!quote] A title\n> $_words\n> and my comment\n'));
    expect(now, isNot(text));
    expect((await follow.plan(_book, edited)).changing.annotations, 0);
  });
}
