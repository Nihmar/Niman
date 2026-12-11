// A library-wide replace in Contains mode and with a regular expression
// (#1463): the pattern on its own, and the runner over a real index + disk.
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/db/indexer.dart';
import 'package:niman/src/search/replace.dart';
import 'package:path/path.dart' as p;

void main() {
  group('ReplacePattern', () {
    test('contains replaces inside words, whatever the case', () {
      final pattern = ReplacePattern('cat', mode: ReplaceMode.contains);
      expect(pattern.replaceIn('cat catalog Concatenate', 'dog'), (
        3,
        'dog dogalog Condogenate',
      ));
      final exact = ReplacePattern(
        'cat',
        mode: ReplaceMode.contains,
        caseSensitive: true,
      );
      expect(exact.replaceIn('cat Cat', 'dog'), (1, 'dog Cat'));
    });

    test('contains takes the term literally', () {
      final pattern = ReplacePattern('a.b(c)', mode: ReplaceMode.contains);
      expect(pattern.replaceIn('a.b(c) axb(c)', 'X'), (1, 'X axb(c)'));
    });

    test('a regular expression puts its groups in the replacement', () {
      final pattern = ReplacePattern(r'(\w+)@(\w+)', mode: ReplaceMode.regex);
      expect(pattern.replaceIn('ann@home and bob@work', r'$2:$1 $$'), (
        2,
        r'home:ann $ and work:bob $',
      ));
    });

    test('a regular expression is read one line at a time', () {
      final pattern = ReplacePattern('^- ', mode: ReplaceMode.regex);
      expect(pattern.replaceIn('- a\n- b\nc - d\n', '* '), (
        2,
        '* a\n* b\nc - d\n',
      ));
      // The terminators stay as they were, CRLF included.
      expect(pattern.replaceIn('- a\r\n- b\r\n', '* '), (2, '* a\r\n* b\r\n'));
      final end = ReplacePattern(r'\s+$', mode: ReplaceMode.regex);
      expect(end.replaceIn('a  \nb\t\n', ''), (2, 'a\nb\n'));
    });

    test("the matches say where, in the text's own offsets", () {
      final pattern = ReplacePattern('o+', mode: ReplaceMode.regex);
      expect(pattern.matches('foo\nbook'), [(1, 3), (5, 7)]);
    });

    test('an expression that does not parse says why and matches nothing', () {
      final pattern = ReplacePattern('(', mode: ReplaceMode.regex);
      expect(pattern.error, isNotNull);
      expect(pattern.isEmpty, isTrue);
      expect(pattern.replaceIn('(a)', 'x'), (0, '(a)'));
    });

    test('an expression that can match no text replaces nothing', () {
      for (final term in ['x*', '^', r'\b', r'\s*', r'a?', r'$', '(?:)']) {
        final pattern = ReplacePattern(term, mode: ReplaceMode.regex);
        expect(pattern.matchesNothing, isTrue, reason: term);
        expect(pattern.isEmpty, isTrue, reason: term);
        expect(pattern.error, isNull, reason: term);
        expect(pattern.replaceIn('xx a\nb', '-'), (0, 'xx a\nb'), reason: term);
        expect(pattern.matches('xx a'), isEmpty, reason: term);
      }
      // One that matches text is fine, as is a lookahead the probes miss:
      // it never writes at an empty match.
      expect(
        ReplacePattern(r'x+', mode: ReplaceMode.regex).matchesNothing,
        isFalse,
      );
      final look = ReplacePattern('(?=x)', mode: ReplaceMode.regex);
      expect(look.replaceIn('axb', '-'), (0, 'axb'));
    });

    test('an empty term matches nothing in any mode', () {
      for (final mode in ReplaceMode.values) {
        expect(ReplacePattern('', mode: mode).isEmpty, isTrue);
      }
    });
  });

  group('ReplaceRunner', () {
    late Directory root;
    late IndexDatabase db;
    late ReplaceRunner replace;

    File file(String rel) => File(p.join(root.path, rel));

    setUp(() async {
      root = await Directory.current.createTemp('niman_replace_modes_');
      db = IndexDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      await file('a.md').writeAsString('cat catalog concatenate\n');
      await file('b.md').writeAsString('- one\n- two\nkeep - this\n');
      await file('c.md').writeAsString('nothing here\n');
      await file('pic.png').writeAsBytes([1, 2, 3]);
      await Indexer(db).fullScan(root.path);
      replace = ReplaceRunner(db, root.path);
    });

    tearDown(() async {
      await root.delete(recursive: true);
    });

    test(
      'contains previews and replaces inside words, in every note',
      () async {
        final preview = await replace.previewMatches(
          'cat',
          caseSensitive: false,
          mode: ReplaceMode.contains,
        );
        expect({for (final n in preview) n.path: n.occurrences}, {'a.md': 3});
        final report = await replace.replaceAll(
          term: 'cat',
          replacement: 'dog',
          caseSensitive: false,
          mode: ReplaceMode.contains,
        );
        expect(report.notesChanged, 1);
        expect(report.occurrences, 3);
        expect(await file('a.md').readAsString(), 'dog dogalog condogenate\n');
        // Words mode, by the same term, would have left two of them.
      },
    );

    test('a regular expression replaces across notes, groups in', () async {
      final report = await replace.replaceAll(
        term: r'^- (\w+)',
        replacement: r'* [$1]',
        caseSensitive: false,
        mode: ReplaceMode.regex,
      );
      expect(report.notesChanged, 1);
      expect(report.occurrences, 2);
      expect(
        await file('b.md').readAsString(),
        '* [one]\n* [two]\nkeep - this\n',
      );
      expect(await file('c.md').readAsString(), 'nothing here\n');
    });

    test('an invalid expression previews and replaces nothing', () async {
      expect(
        await replace.previewMatches(
          '(',
          caseSensitive: false,
          mode: ReplaceMode.regex,
        ),
        isEmpty,
      );
      final report = await replace.replaceAll(
        term: '(',
        replacement: 'x',
        caseSensitive: false,
        mode: ReplaceMode.regex,
      );
      expect(report.notesChanged, 0);
      expect(await file('b.md').readAsString(), '- one\n- two\nkeep - this\n');
    });

    test(
      'the notes can be given: the replace asks no index for them',
      () async {
        final report = await replace.replaceNotes(
          ['c.md'],
          term: 'here',
          replacement: 'there',
          caseSensitive: false,
          mode: ReplaceMode.contains,
        );
        expect(report.notesChanged, 1);
        expect(await file('c.md').readAsString(), 'nothing there\n');
        expect(await file('a.md').readAsString(), 'cat catalog concatenate\n');
      },
    );

    test('skip and only hold in the new modes', () async {
      final report = await replace.replaceAll(
        term: 'o',
        replacement: '0',
        caseSensitive: true,
        mode: ReplaceMode.contains,
        skip: {'b.md'},
      );
      expect(report.skipped, ['b.md']);
      expect(await file('b.md').readAsString(), '- one\n- two\nkeep - this\n');
      expect(await file('c.md').readAsString(), 'n0thing here\n');
    });
  });
}
