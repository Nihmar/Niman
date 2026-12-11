// What the vocabulary engines cost on a large index (#1503, #1504): the
// Contains piece expanded into terms, and the "did you mean" suggestions,
// over a synthetic index of millions of distinct terms.
//
// Same shape as the other benchmarks of this repository: the numbers are
// printed, a **backstop** is asserted on any host, and the design's ceiling
// is asserted only by a run that asks for it —
// `NIMAN_PERF=1 flutter test test/perf/vocabulary_scale_test.dart` (which
// also builds a bigger index: about 4 million terms, 300 MB, a minute).
// ignore_for_file: avoid_print
import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/search/vocab/contains_expander.dart';
import 'package:niman/src/search/vocab/contains_plan.dart';
import 'package:niman/src/search/vocab/isolate_vocabulary.dart';
import 'package:niman/src/search/vocab/vocabulary_requests.dart';
import 'package:niman/src/search/vocab/word_suggester.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart' as sqlite;

/// Whether this run is the one that holds the design's ceilings.
final bool _referenceHost = Platform.environment['NIMAN_PERF'] == '1';

/// Notes of the index, and the terms only each of them holds.
///
/// `NIMAN_PERF_NOTES`, `NIMAN_PERF_OWN` and `NIMAN_PERF_SHARED` set another
/// size (`NIMAN_PERF_NOTES=1000000 NIMAN_PERF_OWN=4` is a million notes of
/// about 7 million terms); the ceilings below are for the sizes of the two
/// defaults only, and a run of another size prints.
int _size(String name, int fallback) =>
    int.tryParse(Platform.environment[name] ?? '') ?? fallback;

final int _notes = _size('NIMAN_PERF_NOTES', _referenceHost ? 30000 : 8000);
final int _ownTerms = _size('NIMAN_PERF_OWN', 140);
final int _sharedTerms = _size('NIMAN_PERF_SHARED', 100);
final bool _holdsCeilings =
    _referenceHost &&
    [
      'NIMAN_PERF_NOTES',
      'NIMAN_PERF_OWN',
      'NIMAN_PERF_SHARED',
    ].every((name) => !Platform.environment.containsKey(name));

/// Real words planted in the notes, so a typo has something to be near.
const Map<String, int> _planted = {
  'receive': 3,
  'receipt': 11,
  'recipe': 13,
  'believe': 5,
  'separate': 7,
  'necessary': 17,
  'calendar': 4,
  'meeting': 2,
  'weather': 19,
};

/// The word number [i]: the same every time it is asked for, so a word that
/// many notes draw is one term.
String _word(int i) {
  const consonants = 'bcdfglmnprstvz';
  const vowels = 'aeiou';
  var x = i;
  final b = StringBuffer();
  for (var k = 0; k < 2 + i % 4; k++) {
    b.write(consonants[x % consonants.length]);
    x ~/= consonants.length;
    b.write(vowels[x % vowels.length]);
    x ~/= vowels.length;
    if ((i ~/ 7 + k) % 3 == 0) {
      b.write(consonants[(i + k * 5) % consonants.length]);
    }
  }
  // The number makes every word its own term.
  return '$b${i.toRadixString(36)}';
}

void main() {
  late Directory tmp;
  late File indexFile;
  late IsolateVocabulary isolate;
  var terms = 0;

  void say(String what) => print('vocabulary: $what');

  Future<int> timed(String what, Future<void> Function() work) async {
    final clock = Stopwatch()..start();
    await work();
    final ms = clock.elapsedMilliseconds;
    say('$what: $ms ms');
    return ms;
  }

  /// The longest stretch the calling isolate went without a turn of its
  /// event loop while [work] ran: what the UI would have felt.
  Future<int> longestStall(Future<void> Function() work) async {
    var longest = 0;
    var last = Stopwatch()..start();
    final ticker = Timer.periodic(const Duration(milliseconds: 2), (_) {
      longest = math.max(longest, last.elapsedMilliseconds);
      last = Stopwatch()..start();
    });
    await work();
    ticker.cancel();
    return longest;
  }

  setUpAll(() async {
    tmp = Directory.systemTemp.createTempSync('niman_vocab_scale_');
    indexFile = File(p.join(tmp.path, 'index.db'));
    final db = IndexDatabase(
      NativeDatabase(indexFile, setup: indexDatabaseSetup),
    );
    final random = math.Random(7);
    final clock = Stopwatch()..start();
    var next = 0;
    for (var from = 1; from <= _notes; from += 500) {
      await db.transaction(() async {
        for (var id = from; id < from + 500 && id <= _notes; id++) {
          final body = StringBuffer();
          for (var k = 0; k < _ownTerms; k++) {
            body.write('${_word(next++)} ');
          }
          // Words many notes share: the head of a skewed draw.
          for (var k = 0; k < _sharedTerms; k++) {
            final pick = (math.pow(random.nextDouble(), 3) * next).floor();
            body.write('${_word(pick)} ');
          }
          for (final MapEntry(:key, :value) in _planted.entries) {
            if (id % value == 0) body.write('$key ');
          }
          await db.customStatement(
            'INSERT INTO notes_fts (rowid, title, body) VALUES (?, ?, ?)',
            [id, 'Note $id', body.toString()],
          );
        }
      });
    }
    await db.close();
    terms = next;
    say(
      'built $_notes notes, about $terms terms, '
      '${(indexFile.lengthSync() / (1024 * 1024)).round()} MB '
      'in ${clock.elapsedMilliseconds} ms',
    );
    isolate = IsolateVocabulary(indexFile.path);
  });

  tearDownAll(() async {
    // A cancelled walk lets go of the file at the end of its slice.
    for (var attempt = 0; ; attempt++) {
      try {
        tmp.deleteSync(recursive: true);
        return;
      } on FileSystemException {
        if (attempt == 100) rethrow;
        await Future<void>.delayed(const Duration(milliseconds: 100));
      }
    }
  });

  test('how many terms and postings a full walk of the vocabulary reads', () {
    final read = sqlite.sqlite3.open(
      indexFile.path,
      mode: sqlite.OpenMode.readOnly,
    );
    addTearDown(read.close);
    ensureVocabulary(read);
    final clock = Stopwatch()..start();
    final row = read
        .select('SELECT count(*) AS n, sum(doc) AS docs FROM $vocabularyTable')
        .single;
    say(
      'a full walk reads ${row['n']} terms and ${row['docs']} postings '
      'in ${clock.elapsedMilliseconds} ms',
    );
    expect(row['n'] as int, greaterThan(terms ~/ 2));
    expect(clock.elapsedMilliseconds, lessThan(60000), reason: 'backstop');
  });

  group('Contains expansion', () {
    Future<ContainsPlan> expand(String piece, {int maxTerms = 500}) {
      // A fresh expander: nothing kept from the piece before.
      return ContainsExpander(isolate, maxTerms: maxTerms).expand(piece).plan;
    }

    test('a piece that is in no term walks every term', () async {
      late ContainsPlan answer;
      final ms = await timed(
        'a piece no term holds (on an isolate, opened and asked)',
        () async => answer = await expand('qqxjk'),
      );
      expect((answer as ContainsExpansion).isEmpty, isTrue);
      expect(ms, lessThan(60000), reason: 'backstop');
      if (_holdsCeilings) expect(ms, lessThan(_notes > 10000 ? 4000 : 1500));
    });

    test('a piece in a few terms walks every term', () async {
      late ContainsPlan answer;
      final ms = await timed(
        'a piece in a few terms',
        () async => answer = await expand('cessar'),
      );
      expect((answer as ContainsExpansion).termCount, inInclusiveRange(1, 500));
      expect(ms, lessThan(60000), reason: 'backstop');
      if (_holdsCeilings) expect(ms, lessThan(_notes > 10000 ? 4000 : 1500));
    });

    test('a piece in many terms stops at the cap', () async {
      late ContainsPlan answer;
      final ms = await timed(
        'a piece in too many terms',
        () async => answer = await expand('ba'),
      );
      expect(answer, isA<ContainsFallback>());
      expect(ms, lessThan(60000), reason: 'backstop');
      if (_holdsCeilings) expect(ms, lessThan(500));
    });

    test('a piece across two words is the suffix terms of the first', () async {
      late ContainsPlan answer;
      final ms = await timed('a piece across two words', () async {
        answer = await expand('vaz bu');
      });
      expect(answer, isNot(isNull));
      expect(ms, lessThan(60000), reason: 'backstop');
    });

    test('a piece typed on is answered from the terms kept', () async {
      // A cap no piece reaches: it is the kept terms that are tried.
      final expander = ContainsExpander(isolate, maxTerms: 1000000);
      await expander.expand('zuva').plan;
      final ms = await timed('the same piece, one letter more', () async {
        await expander.expand('zuvaz').plan;
      });
      expect(ms, lessThan(500), reason: 'no new walk');
    });

    test('the calling isolate is not held while the walk runs', () async {
      final stall = await longestStall(() async {
        await expand('qqxjk');
      });
      say('the longest the calling isolate went without a turn: $stall ms');
      expect(stall, lessThan(2000), reason: 'backstop');
      if (_holdsCeilings) expect(stall, lessThan(100));
    });

    test('no slice of the walk is long: that is how soon it can stop', () {
      final read = sqlite.sqlite3.open(
        indexFile.path,
        mode: sqlite.OpenMode.readOnly,
      );
      addTearDown(read.close);
      ensureVocabulary(read);
      final statement = read.prepare(
        'SELECT term FROM $vocabularyTable '
        'WHERE term >= ?1 AND term < ?2 AND instr(term, ?3) > 0 LIMIT 501',
      );
      addTearDown(statement.close);
      var longest = 0;
      var longestSlice = '';
      final total = Stopwatch()..start();
      for (final (from, to) in vocabularySlices) {
        final clock = Stopwatch()..start();
        statement.select([from, to, 'qqxjk']);
        if (clock.elapsedMicroseconds > longest) {
          longest = clock.elapsedMicroseconds;
          longestSlice = '$from..';
        }
      }
      say(
        '${vocabularySlices.length} slices in ${total.elapsedMilliseconds} ms; '
        'the longest, $longestSlice, ${longest ~/ 1000} ms',
      );
      expect(longest ~/ 1000, lessThan(5000), reason: 'backstop');
      if (_holdsCeilings) expect(longest ~/ 1000, lessThan(100));
    });

    test('a cancelled walk is answered at once', () async {
      final lookup = ContainsExpander(isolate).expand('qqxjk');
      await Future<void>.delayed(const Duration(milliseconds: 20));
      final clock = Stopwatch()..start();
      lookup.cancel();
      final answer = await lookup.plan;
      say('cancelled: answered in ${clock.elapsedMilliseconds} ms');
      // Not a piece to read the notes for: the walk was dropped.
      expect(
        (answer as ContainsFallback).reason,
        ContainsFallbackReason.cancelled,
      );
      expect(clock.elapsedMilliseconds, lessThan(200));
    });
  });

  group('suggestions', () {
    Future<void> suggest(String typed, String expected) async {
      late List<String> found;
      final ms = await timed('"$typed" -> "$expected"', () async {
        final job = WordSuggester(isolate).suggest(typed);
        found = [for (final s in await job.result) s.term];
      });
      expect(found, contains(expected));
      expect(ms, lessThan(60000), reason: 'backstop');
      if (_holdsCeilings) expect(ms, lessThan(_notes > 10000 ? 2500 : 1000));
    }

    test('a swap, a missing letter, a doubled one', () async {
      await suggest('recieve', 'receive');
      await suggest('beleive', 'believe');
      await suggest('seperate', 'separate');
      await suggest('neccessary', 'necessary');
      await suggest('calender', 'calendar');
      await suggest('meetign', 'meeting');
      await suggest('wether', 'weather');
    });

    test('the nearest comes first, then the one most notes hold', () async {
      final found = await WordSuggester(isolate).suggest('recipt').result;
      say('recipt -> ${found.take(3).join(', ')}');
      expect(found.first.term, 'receipt');
    });

    test('the calling isolate is not held', () async {
      final stall = await longestStall(() async {
        await WordSuggester(isolate).suggest('recieve').result;
      });
      say('suggestion: the longest stall of the calling isolate: $stall ms');
      expect(stall, lessThan(2000), reason: 'backstop');
      if (_holdsCeilings) expect(stall, lessThan(100));
    });
  });
}
