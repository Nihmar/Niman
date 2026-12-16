// T-PP-09 (revised): hunspell through FFI drives the editor's underline.
// The engine is exercised live where the system has it, and the document
// state is exercised with a fake so the logic runs everywhere.
// On a Mac: hunspell is looked for in other places.
import 'dart:async';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/core/memory_reclaim.dart';
import 'package:niman/src/editor/highlighting.dart';
import 'package:niman/src/markdown/source_buffer.dart';
import 'package:niman/src/spellcheck/editor_spell_check.dart';
import 'package:niman/src/spellcheck/hunspell_spell_checker.dart';
import 'package:niman/src/spellcheck/personal_dictionary.dart';
import 'package:niman/src/spellcheck/spell_checker.dart';
import 'package:path/path.dart' as p;

/// Whether the machine has the Italian dictionary (installed separately).
final bool _hasItalian = discoverDictionaries().containsKey('it_IT');

/// Whether the host actually has hunspell + a dictionary; decided once so a
/// bare machine simply skips the live test.
final bool _hasHunspell = () {
  final checker = HunspellSpellChecker.open();
  if (checker == null) return false;
  checker.dispose();
  return true;
}();

void main() {
  group('dictionary discovery', () {
    test('prefers the locale, then falls back to any pair', () {
      final dir = Directory.systemTemp.createTempSync('niman-spell');
      addTearDown(() => dir.deleteSync(recursive: true));
      for (final name in ['en_US', 'it_IT']) {
        File(p.join(dir.path, '$name.aff')).writeAsStringSync('SET UTF-8');
        File(p.join(dir.path, '$name.dic')).writeAsStringSync('1\nword');
      }

      final it = discoverDictionary(locale: 'it_IT.UTF-8', dirs: [dir.path]);
      expect(it?.dic, endsWith('it_IT.dic'));
      // No French dictionary: the first available pair still serves.
      expect(discoverDictionary(locale: 'fr_FR', dirs: [dir.path]), isNotNull);
      expect(
        discoverDictionary(locale: 'en_GB', dirs: ['/nonexistent']),
        isNull,
      );
    });
  });

  group('dictionary choice', () {
    test('lists every pair and keeps directory priority', () {
      final first = Directory.systemTemp.createTempSync('niman-spell-a');
      final second = Directory.systemTemp.createTempSync('niman-spell-b');
      addTearDown(() {
        first.deleteSync(recursive: true);
        second.deleteSync(recursive: true);
      });
      for (final dir in [first, second]) {
        for (final name in ['en_US', 'it_IT']) {
          File(p.join(dir.path, '$name.aff')).writeAsStringSync('SET UTF-8');
          File(p.join(dir.path, '$name.dic')).writeAsStringSync('1\nword');
        }
      }

      final found = discoverDictionaries(dirs: [first.path, second.path]);
      expect(found.keys, containsAll(['en_US', 'it_IT']));
      expect(found['it_IT']!.dic, startsWith(first.path));
    });

    test('setDictionaries swaps the engines, clears and notifies once', () {
      final check = EditorSpellCheck(
        createChecker: (_) => _FakeChecker({'wrold'}),
      );
      var notified = 0;
      check.addListener(() => notified++);

      // Setup and read are separate assertions on purpose.
      // ignore: cascade_invocations
      check.setDictionaries(['it_IT', 'en_US']);
      expect(check.dictionaries, ['it_IT', 'en_US']);
      expect(notified, 1);

      check.setDictionaries(['it_IT', 'en_US']);
      expect(notified, 1, reason: 'the same names are a no-op');

      // Blank and duplicate names are dropped, the order is kept.
      check.setDictionaries(['en_US', ' ', 'en_US', 'it_IT']);
      expect(check.dictionaries, ['en_US', 'it_IT']);
      expect(notified, 2);
    });
  });

  group('MultiSpellChecker', () {
    test('accepts a word any engine knows and merges suggestions', () {
      final multi = MultiSpellChecker([
        _FakeChecker(
          {'hello', 'x'},
          suggestions: const {
            'x': ['alpha'],
          },
        ),
        _FakeChecker(
          {'ciao', 'x'},
          suggestions: const {
            'x': ['beta', 'alpha'],
          },
        ),
      ]);
      expect(multi.available, isTrue);
      // 'hello' is wrong to the first engine but right to the second.
      expect(multi.isCorrect('hello'), isTrue);
      expect(multi.isCorrect('ciao'), isTrue);
      // Wrong to both engines.
      expect(multi.isCorrect('x'), isFalse);
      expect(multi.suggest('x'), ['alpha', 'beta']);
    });

    test('with no available engine accepts every word', () {
      final multi = MultiSpellChecker([
        const NoopSpellChecker(),
        const NoopSpellChecker(),
      ]);
      expect(multi.available, isFalse);
      expect(multi.isCorrect('anything'), isTrue);
      expect(multi.suggest('anything'), isEmpty);
    });
  });

  group('skip ranges', () {
    test('cover code, math and links, but not prose tokens', () {
      expect(spellSkipRanges([const Token(TokenKind.codeInline, 6, 12)]), [
        const TextRange(start: 6, end: 12),
      ]);
      expect(spellSkipRanges([const Token(TokenKind.mathInline, 0, 3)]), [
        const TextRange(start: 0, end: 3),
      ]);
      expect(spellSkipRanges([const Token(TokenKind.bold, 0, 4)]), isEmpty);
    });
  });

  group('editor spell state', () {
    test('underlines only the misspelled words', () {
      final check = EditorSpellCheck(
        createChecker: (_) => _FakeChecker({'wrold'}),
      );
      expect(check.rangesFor(0, 'hello wrold', skip: const []), [
        const TextRange(start: 6, end: 11),
      ]);
    });

    test('accepts a word any of the chosen dictionaries knows', () {
      final check = EditorSpellCheck(
        dictionaries: const ['it_IT', 'en_US'],
        createChecker: (dictionary) => switch (dictionary) {
          'it_IT' => _FakeChecker({'hello', 'hola'}),
          _ => _FakeChecker({'ciao', 'hola'}),
        },
      );
      // 'ciao' is wrong to en_US but right to it_IT; 'hello' the reverse.
      expect(check.rangesFor(0, 'ciao hello', skip: const []), isEmpty);
      // 'hola' is wrong to both, so it is underlined.
      expect(check.rangesFor(1, 'hola', skip: const []), [
        const TextRange(start: 0, end: 4),
      ]);
    });

    test('the memory of checked lines stays within its cap (#1052)', () {
      final check = EditorSpellCheck(
        createChecker: (_) => _FakeChecker({'wrold'}),
      );
      // A note scrolled from top to bottom: every line is asked about once.
      for (var index = 0; index < 100000; index++) {
        check.rangesFor(index, 'hello wrold line $index', skip: const []);
      }
      expect(check.linesChecked, 100000);
      expect(check.linesHeld, lessThanOrEqualTo(4096));
      expect(check.linesHeld, greaterThan(1000), reason: 'a window is kept');
    });

    test('long lines are held to a budget of characters too (#1052)', () {
      final check = EditorSpellCheck(
        createChecker: (_) => _FakeChecker({'wrold'}),
      );
      final long = 'hello ' * 100000; // 600 000 characters
      for (var index = 0; index < 20; index++) {
        check.rangesFor(index, '$long$index', skip: const []);
      }
      expect(check.linesHeld, lessThan(8));
    });

    test('reclaim lets the word verdicts go, the next ask recomputes them', () {
      final engine = _FakeChecker({'wrold'});
      final check = EditorSpellCheck(createChecker: (_) => engine);
      expect(check.isMisspelled('wrold'), isTrue);
      expect(check.isMisspelled('wrold'), isTrue);
      expect(engine.verdicts, 1, reason: 'the second ask was a lookup');
      var notified = 0;
      check.addListener(() => notified++);

      MemoryReclaim.reclaimAll();

      expect(check.isMisspelled('wrold'), isTrue, reason: 'the same verdict');
      expect(engine.verdicts, 2, reason: 'asked of the engine again');
      expect(notified, 0, reason: 'the editor is not told to scan again');
    });

    test('reclaim keeps the lines checked', () {
      final engine = _FakeChecker({'wrold'});
      final check = EditorSpellCheck(createChecker: (_) => engine);
      final before = check.rangesFor(0, 'hello wrold', skip: const []);

      MemoryReclaim.reclaimAll();

      expect(check.rangesFor(0, 'hello wrold', skip: const []), before);
      expect(check.linesChecked, 1, reason: 'a lookup, not a check');
    });

    test('a line pushed down by an edit is still answered (#1052)', () {
      final check = EditorSpellCheck(
        createChecker: (_) => _FakeChecker({'wrold'}),
      );
      final first = check.rangesFor(5, 'hello wrold', skip: const []);
      expect(check.linesChecked, 1);
      // An Enter above: the same line, now at index 6.
      final shifted = check.rangesFor(6, 'hello wrold', skip: const []);
      expect(check.linesChecked, 1, reason: 'a lookup, not a check');
      expect(shifted, first);
    });

    test('the lines read last are the ones kept (#1052)', () {
      final check = EditorSpellCheck(
        createChecker: (_) => _FakeChecker({'wrold'}),
      );
      for (var index = 0; index < 5000; index++) {
        // The line at the top is read again and again, as the one under the
        // caret is.
        check
          ..rangesFor(0, 'kept wrold', skip: const [])
          ..rangesFor(index + 1, 'other wrold $index', skip: const []);
      }
      final before = check.linesChecked;
      check.rangesFor(0, 'kept wrold', skip: const []);
      expect(check.linesChecked, before, reason: 'it was never evicted');
    });

    test('the same line with another skip is another question (#373)', () {
      final check = EditorSpellCheck(
        createChecker: (_) => _FakeChecker({'wrold'}),
      );
      final skip = spellSkipRanges([const Token(TokenKind.codeInline, 6, 13)]);
      check.rangesFor(0, 'wrold `wrold`', skip: const []);
      final skipped = check.rangesFor(0, 'wrold `wrold`', skip: skip);
      expect(check.linesChecked, 2);
      expect(skipped, [const TextRange(start: 0, end: 5)]);
    });

    test('skipped code is not checked', () {
      final check = EditorSpellCheck(
        createChecker: (_) => _FakeChecker({'wrold', 'code'}),
      );
      final skip = spellSkipRanges([const Token(TokenKind.codeInline, 6, 12)]);
      expect(check.rangesFor(0, 'wrold `code`', skip: skip), [
        const TextRange(start: 0, end: 5),
      ]);
    });

    test(
      'a line asked about before its skip is known is asked again (#373)',
      () {
        final check = EditorSpellCheck(
          createChecker: (_) => _FakeChecker({'wrold', 'code'}),
        );
        const line = 'wrold `code`';
        // The ask a big note makes while its styler is still reading the line:
        // no tokens, so nothing to skip, so the code span is a word too.
        expect(check.rangesFor(0, line, skip: const <TextRange>[]), [
          const TextRange(start: 0, end: 5),
          const TextRange(start: 7, end: 11),
        ]);
        // The tokens arrive: the code span is not prose, and the skip-free
        // answer must not be the line's for good.
        final skip = spellSkipRanges([
          const Token(TokenKind.codeInline, 6, 12),
        ]);
        expect(check.rangesFor(0, line, skip: skip), [
          const TextRange(start: 0, end: 5),
        ]);
        // And the other way round: the skipped answer does not stand for an
        // ask with nothing to skip either.
        expect(
          check.rangesFor(0, line, skip: const <TextRange>[]),
          hasLength(2),
        );
      },
    );

    test('camel-case identifiers are left alone', () {
      final check = EditorSpellCheck(
        createChecker: (_) => _FakeChecker({'fooBar'}),
      );
      expect(check.rangesFor(0, 'fooBar', skip: const []), isEmpty);
    });

    test('a disabled checker underlines nothing', () {
      final check = EditorSpellCheck(
        createChecker: (_) => _FakeChecker({'wrold'}),
      );
      // Setup and read are separate assertions on purpose.
      // ignore: cascade_invocations
      check.setEnabled(enabled: false);
      expect(check.rangesFor(0, 'wrold', skip: const []), isEmpty);
      expect(check.available, isFalse);
    });

    test('a pass lists the note issues; suggestions come per word', () async {
      var suggests = 0;
      final check = EditorSpellCheck(
        createChecker: (_) => _FakeChecker(
          {'wrold'},
          suggestions: const {
            'wrold': ['world', 'would'],
          },
          onSuggest: () => suggests++,
        ),
      );
      const lines = <String>['hello wrold', 'wrold again'];
      final scan = check.startScan(
        lineCount: lines.length,
        lineAt: (i) => (text: lines[i], skip: const <TextRange>[]),
      );
      await scan.run();
      expect(scan.done, isTrue);
      expect(scan.capped, isFalse);
      expect(scan.linesDone, 2);
      final issue = scan.issues.first;
      expect(issue.word, 'wrold');
      expect(issue.line, 0);
      expect(issue.start, 6);
      expect(issue.end, 11);
      expect(issue.lineText, 'hello wrold');
      // The pass makes none of hunspell's slow suggestions (#61).
      expect(suggests, 0);
      expect(check.suggestionsFor('wrold'), ['world', 'would']);
      expect(check.suggestionsFor('wrold'), ['world', 'would']);
      expect(suggests, 1, reason: 'cached per word');
    });

    test('a pass stops at the cap, and says so', () async {
      final check = EditorSpellCheck(
        createChecker: (_) => _FakeChecker({'wrold'}),
      );
      final scan = check.startScan(
        lineCount: EditorSpellCheck.maxIssues + 50,
        lineAt: (_) => (text: 'wrold', skip: const <TextRange>[]),
      );
      await scan.run();
      expect(scan.issues, hasLength(EditorSpellCheck.maxIssues));
      expect(scan.capped, isTrue);
      expect(scan.done, isTrue);
    });

    test('a long pass hands the frame back between slices, and a cancelled '
        'one stops', () async {
      final check = EditorSpellCheck(
        // Every word costs 2 ms, as a cold hunspell verdict can.
        createChecker: (_) => _FakeChecker({'wrold'}, cost: 2),
      );
      final scan = check.startScan(
        lineCount: 40,
        // A new word per line, so no verdict comes from the cache.
        lineAt: (i) =>
            (text: '${_letters(i)} wrold', skip: const <TextRange>[]),
      );
      var notices = 0;
      scan.addListener(() => notices++);
      final running = scan.run();
      // Other work gets a turn before the pass is over.
      var turns = 0;
      while (!scan.done) {
        turns++;
        await Future<void>.delayed(Duration.zero);
      }
      await running;
      expect(turns, greaterThan(1));
      expect(notices, greaterThan(2));

      final stopped = check.startScan(
        lineCount: 40,
        lineAt: (i) => (text: _letters(i + 1000), skip: const <TextRange>[]),
      );
      final going = stopped.run();
      await Future<void>.delayed(Duration.zero);
      stopped.cancel();
      await going;
      expect(stopped.linesDone, lessThan(40));
      expect(stopped.done, isFalse);
    });

    test('a pass stops when the text it started on is edited (#958)', () async {
      final check = EditorSpellCheck(
        createChecker: (_) => _FakeChecker({'wrold'}, cost: 2),
      );
      // The docked review leaves the note editable: the lines are read
      // from the live buffer, as the note's commands read them.
      final buffer = SourceBuffer.fromText(
        [for (var i = 0; i < 40; i++) '${_letters(i)} wrold'].join('\n'),
      );
      final revision = buffer.revision;
      final scan = check.startScan(
        lineCount: buffer.lineCount,
        lineAt: (i) => (text: buffer.lineAt(i), skip: const <TextRange>[]),
        current: () => buffer.revision == revision,
      );
      final running = scan.run();
      // The first slice ran in this turn and stopped well before line 40.
      expect(scan.done, isFalse);
      expect(scan.linesDone, lessThan(10));
      // Most of the note is deleted while the pass waits for its next turn.
      buffer.delete(buffer.offsetOfLine(5), buffer.length);
      expect(buffer.lineCount, lessThan(scan.lineCount));
      // No line past the end is read, and the pass says it is out of date.
      await running;
      expect(scan.stale, isTrue);
      expect(scan.done, isFalse);
    });

    test('a pass across a dictionary change caches no verdict of the old '
        'engine', () async {
      // The old engine is released when the dictionaries change, and a
      // released handle calls every word correct: a pass still asking it
      // would store "correct" in the new engine's cache.
      final check = EditorSpellCheck(
        createChecker: (_) => _FakeChecker({'wrold'}, cost: 2),
      );
      final scan = check.startScan(
        lineCount: 40,
        lineAt: (i) =>
            (text: '${_letters(i)} wrold', skip: const <TextRange>[]),
      );
      // The first slice runs in this turn and hands the frame back well
      // before the 40th line: every word costs 2 ms, a slice 8.
      final running = scan.run();
      expect(scan.done, isFalse);
      check.setDictionaries(['en_US']);
      await running;

      expect(check.isMisspelled('wrold'), isTrue);
      // The pass is the new engine's, from the first line.
      expect(scan.linesDone, 40);
      expect(scan.issues, hasLength(40));
      expect(
        scan.issues.map((issue) => issue.line),
        List.generate(40, (i) => i),
      );
    });

    test('a pass waits for the engine the latest choice loads', () async {
      final first = Completer<List<SpellChecker>>();
      final second = Completer<List<SpellChecker>>();
      final check = EditorSpellCheck(
        loadCheckers: (names) => names.isEmpty ? first.future : second.future,
      );
      addTearDown(check.dispose);
      final scan = check.startScan(
        lineCount: 1,
        lineAt: (_) => (text: 'hello wrold', skip: const <TextRange>[]),
      );
      // The panel opens while the first load runs, and the choice changes
      // before it lands: the load the pass waits on is nobody's by then.
      final running = scan.run();
      check.setDictionaries(['en_US']);
      first.complete([_FakeChecker(const {})]);
      await pumpEventQueue();
      expect(scan.done, isFalse, reason: 'the current engine is not there');

      second.complete([
        _FakeChecker({'wrold'}),
      ]);
      await running;
      expect(scan.done, isTrue);
      expect(scan.issues.map((issue) => issue.word), ['wrold']);
    });

    // #1202: off, nothing is checked, so nothing of it is kept.
    test('switched off, the engines and verdicts are let go', () async {
      final engines = <_FakeChecker>[];
      final check = EditorSpellCheck(
        createChecker: (_) {
          final engine = _FakeChecker({'wrold'});
          engines.add(engine);
          return engine;
        },
      );
      addTearDown(check.dispose);
      const skip = <TextRange>[];
      expect(check.rangesFor(0, 'wrold', skip: skip), isNotEmpty);

      check.setEnabled(enabled: false);
      expect(engines.single.disposed, isTrue);
      expect(check.available, isFalse);
      expect(check.offered, isTrue, reason: 'the row to switch it back on');

      check.setEnabled(enabled: true);
      expect(engines, hasLength(2), reason: 'on loads the engines again');
      expect(engines.last.disposed, isFalse);
      expect(check.rangesFor(0, 'wrold', skip: skip), [
        const TextRange(start: 0, end: 5),
      ]);
    });

    test(
      'switched off while it loads, the load says it is offered and goes',
      () async {
        final load = Completer<List<SpellChecker>>();
        final check = EditorSpellCheck(loadCheckers: (_) => load.future);
        addTearDown(check.dispose);
        check.setEnabled(enabled: false);

        final engine = _FakeChecker({'wrold'});
        load.complete([engine]);
        await check.engineReady;
        await pumpEventQueue();

        expect(check.offered, isTrue);
        expect(engine.disposed, isTrue);
        expect(check.available, isFalse);
      },
    );

    test('reset forgets the cached lines', () {
      final check = EditorSpellCheck(
        createChecker: (_) => _FakeChecker({'wrold'}),
      );
      const skip = <TextRange>[];
      check.rangesFor(0, 'wrold', skip: skip);
      // Priming and reset are separate statements on purpose.
      // ignore: cascade_invocations
      check.reset();
      // Still recomputed (and still correct) after the reset.
      expect(check.rangesFor(0, 'wrold', skip: skip), [
        const TextRange(start: 0, end: 5),
      ]);
    });
  });

  group('personal dictionary (issue #60)', () {
    Future<PersonalDictionary> open() {
      final dir = Directory.systemTemp.createTempSync('niman-spell-dict');
      addTearDown(() => dir.deleteSync(recursive: true));
      return PersonalDictionary.open(dir.path);
    }

    test('the personal words pass whatever the engine says', () async {
      final dictionary = await open();
      await dictionary.add('helo');
      final check = EditorSpellCheck(
        createChecker: (_) => _FakeChecker({'helo', 'wrold'}),
        dictionary: dictionary,
      );
      // The engine flags 'helo', the dictionary vetoes it.
      expect(check.isMisspelled('helo'), isFalse);
      expect(check.rangesFor(0, 'helo wrold', skip: const []), [
        const TextRange(start: 5, end: 10),
      ]);
    });

    test('adding a word from the menu clears its underline', () async {
      final dictionary = await open();
      final check = EditorSpellCheck(
        createChecker: (_) => _FakeChecker({'wrold'}),
        dictionary: dictionary,
      );
      expect(check.isMisspelled('wrold'), isTrue);
      await check.addToDictionary('wrold');
      expect(dictionary.contains('wrold'), isTrue);
      expect(check.isMisspelled('wrold'), isFalse);
      expect(check.rangesFor(0, 'wrold', skip: const []), isEmpty);
    });

    test(
      'with no dictionary the verdict is unchanged and add is a no-op',
      () async {
        final check = EditorSpellCheck(
          createChecker: (_) => _FakeChecker({'wrold'}),
        );
        expect(check.isMisspelled('wrold'), isTrue);
        await check.addToDictionary('wrold');
        expect(check.isMisspelled('wrold'), isTrue);
      },
    );

    test('isMisspelled follows the underline gates', () async {
      final dictionary = await open();
      final check = EditorSpellCheck(
        createChecker: (_) => _FakeChecker({'wrold'}),
        dictionary: dictionary,
      );
      expect(check.isMisspelled('wrold'), isTrue);
      // A dictionary word is not a misspelling.
      await check.addToDictionary('wrold');
      expect(check.isMisspelled('wrold'), isFalse);
      // A one-letter run and a camel-case word are not checkable.
      expect(check.isMisspelled('a'), isFalse);
      expect(check.isMisspelled('fooBar'), isFalse);
      // A disabled checker flags nothing.
      check.setEnabled(enabled: false);
      expect(check.isMisspelled('wrold'), isFalse);
      // An unavailable engine flags nothing.
      final unavailable = EditorSpellCheck(
        createChecker: (_) => const NoopSpellChecker(),
        dictionary: dictionary,
      );
      expect(unavailable.isMisspelled('wrold'), isFalse);
    });

    test('setPersonalDictionary swaps the words and notifies', () async {
      final check = EditorSpellCheck(
        createChecker: (_) => _FakeChecker({'alpha'}),
      );
      var notified = 0;
      check.addListener(() => notified++);
      final first = await open();
      await first.add('alpha');
      check.setPersonalDictionary(first);
      expect(notified, 1);
      expect(check.personalDictionary, first);
      expect(check.isMisspelled('alpha'), isFalse);
      // The same dictionary is a no-op.
      check.setPersonalDictionary(first);
      expect(notified, 1);
      final second = await open();
      check.setPersonalDictionary(second);
      expect(notified, 2);
      expect(check.personalDictionary, second);
      // 'alpha' is no longer a personal word.
      expect(check.isMisspelled('alpha'), isTrue);
    });

    test('spellWordAt finds the word under the caret', () {
      const text = 'the quick zebra';
      expect(spellWordAt(text, 0), 'the');
      expect(spellWordAt(text, 2), 'the');
      expect(spellWordAt(text, 3), 'the', reason: 'the caret at the end');
      expect(spellWordAt(text, 4), 'quick', reason: 'the caret at the start');
      expect(spellWordAt(text, text.length), 'zebra');
      expect(spellWordAt(text, -1), isNull);
      expect(spellWordAt(text, text.length + 1), isNull);
    });

    test('spellWordForSelection names the word the selection sits in', () {
      const text = 'the quick zebra';
      expect(spellWordForSelection(text, 2, 2), 'the', reason: 'caret');
      expect(spellWordForSelection(text, 0, 3), 'the', reason: 'whole word');
      expect(spellWordForSelection(text, 1, 3), 'the', reason: 'partial');
      expect(spellWordForSelection(text, 4, 9), 'quick');
      expect(spellWordForSelection(text, 0, 9), isNull, reason: 'two words');
      expect(spellWordForSelection(text, -1, 0), isNull);
      expect(spellWordForSelection(text, 0, text.length + 1), isNull);
    });

    test(
      'the menu item appears only for a flagged word and acts on it',
      () async {
        final dictionary = await open();
        final check = EditorSpellCheck(
          createChecker: (_) => _FakeChecker({'wrold'}),
          dictionary: dictionary,
        );
        var dismissed = 0;
        final item = addToDictionaryItem(
          spell: check,
          text: 'hello wrold',
          start: 6,
          end: 11,
          onDismiss: () => dismissed++,
        );
        expect(item, isNotNull);
        final entry = item!;
        // A caret in whitespace offers nothing.
        expect(
          addToDictionaryItem(
            spell: check,
            text: 'hello wrold',
            start: 5,
            end: 5,
            onDismiss: () => dismissed++,
          ),
          isNull,
        );
        // A correct word offers nothing.
        expect(
          addToDictionaryItem(
            spell: check,
            text: 'hello wrold',
            start: 2,
            end: 2,
            onDismiss: () => dismissed++,
          ),
          isNull,
        );
        // Two words selected offer nothing.
        expect(
          addToDictionaryItem(
            spell: check,
            text: 'hello wrold',
            start: 0,
            end: 11,
            onDismiss: () => dismissed++,
          ),
          isNull,
        );
        // The entry adds the word and closes the menu.
        entry.onPressed?.call();
        expect(dismissed, 1);
        await _settle();
        expect(dictionary.contains('wrold'), isTrue);
        expect(check.isMisspelled('wrold'), isFalse);
      },
    );

    test('without a dictionary the menu offers nothing', () {
      final check = EditorSpellCheck(
        createChecker: (_) => _FakeChecker({'wrold'}),
      );
      expect(
        addToDictionaryItem(
          spell: check,
          text: 'wrold',
          start: 0,
          end: 5,
          onDismiss: () {},
        ),
        isNull,
      );
    });
  });

  test('the system hunspell checks and suggests', () {
    final checker = HunspellSpellChecker.open();
    addTearDown(checker!.dispose);
    expect(checker.available, isTrue);
    expect(checker.isCorrect('hello'), isTrue);
    expect(checker.isCorrect('helo'), isFalse);
    expect(checker.suggest('helo'), contains('hello'));
  }, skip: _hasHunspell ? null : 'hunspell or a dictionary is not installed');

  test('the real engine finds a real typo', () async {
    final check = EditorSpellCheck();
    addTearDown(check.dispose);
    // The dictionary is loaded on an isolate of its own (#453): the first
    // pass is the one that marks the typo, and it is the one that waits.
    await check.engineReady;
    const line = 'hello wrold';
    final ranges = check.rangesFor(0, line, skip: const <TextRange>[]);
    expect(ranges.map((r) => r.textInside(line)), ['wrold']);
  }, skip: _hasHunspell ? null : 'hunspell or a dictionary is not installed');

  test('the dictionary is loaded off the isolate that asks', () async {
    final check = EditorSpellCheck();
    addTearDown(check.dispose);
    // #453: the frame that first asks a note for its ranges used to be the
    // frame that parsed the dictionary — the whole load, synchronously, the
    // moment `available` was read. Nothing is loaded in the turn the state
    // is built, and an ask that arrives before the load lands is answered
    // "nothing yet" rather than with a stall.
    expect(
      check.available,
      isFalse,
      reason: 'the load has not run on this isolate',
    );
    expect(
      check.rangesFor(0, 'hello wrold', skip: const <TextRange>[]),
      isEmpty,
    );
    // The load lands, the state says so, and the same ask answers with the
    // typo — the editor re-asks because of the notification, not because
    // anything waited.
    await check.engineReady;
    expect(check.available, isTrue);
    expect(check.rangesFor(0, 'hello wrold', skip: const <TextRange>[]), [
      const TextRange(start: 6, end: 11),
    ]);
  }, skip: _hasHunspell ? null : 'hunspell or a dictionary is not installed');

  test(
    'a panel pass waits for the load instead of calling the note clean',
    () async {
      final check = EditorSpellCheck();
      addTearDown(check.dispose);
      // The panel is opened the moment the app is up (#453): a pass over the
      // note read before the dictionary was there would find nothing wrong
      // with it, and the panel would say so for good.
      final scan = check.startScan(
        lineCount: 1,
        lineAt: (_) => (text: 'hello wrold', skip: const <TextRange>[]),
      );
      addTearDown(scan.dispose);
      await scan.run();
      expect(scan.done, isTrue);
      expect(scan.issues.map((issue) => issue.word), ['wrold']);
    },
    skip: _hasHunspell ? null : 'hunspell or a dictionary is not installed',
  );

  test('the Italian dictionary checks Italian', () {
    final checker = HunspellSpellChecker.open(dictionary: 'it_IT');
    addTearDown(checker!.dispose);
    expect(checker.isCorrect('ciao'), isTrue);
    expect(checker.isCorrect('qwertyuiop'), isFalse);
  }, skip: _hasItalian ? null : 'it_IT is not installed');

  test('the no-op reports unavailable and accepts every word', () {
    const checker = NoopSpellChecker();
    expect(checker.available, isFalse);
    expect(checker.isCorrect('anything'), isTrue);
    expect(checker.suggest('anything'), isEmpty);
  });
}

/// Pumps the event loop: the dictionary write is real disk I/O.
Future<void> _settle() async {
  for (var i = 0; i < 10; i++) {
    await Future<void>.delayed(const Duration(milliseconds: 10));
  }
}

/// [n] spelled in letters, one word per number: `wbca` for 120.
String _letters(int n) {
  final letters = [
    for (final digit in '$n'.split('')) 'abcdefghij'[int.parse(digit)],
  ];
  return 'w${letters.join()}';
}

/// A checker whose misspellings are the words in [wrong].
final class _FakeChecker implements SpellChecker {
  new(
    this.wrong, {
    this.suggestions = const <String, List<String>>{},
    this.cost = 0,
    this.onSuggest,
  });

  final Set<String> wrong;
  final Map<String, List<String>> suggestions;

  /// Milliseconds each verdict keeps the isolate busy.
  final int cost;
  final void Function()? onSuggest;

  /// Whether [dispose] ran: like hunspell's released handle, the checker
  /// then calls every word correct.
  bool disposed = false;

  /// How many verdicts the engine was asked for.
  int verdicts = 0;

  @override
  bool get available => true;

  @override
  bool isCorrect(String word) {
    verdicts++;
    if (disposed) return true;
    if (cost > 0) {
      final clock = Stopwatch()..start();
      while (clock.elapsedMilliseconds < cost) {}
    }
    return !wrong.contains(word);
  }

  @override
  List<String> suggest(String word) {
    onSuggest?.call();
    return suggestions[word] ?? const <String>[];
  }

  @override
  void dispose() => disposed = true;
}
