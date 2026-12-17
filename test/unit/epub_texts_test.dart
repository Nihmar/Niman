// The conversions behind the rows of the books' group (#1510): at most two at
// a time, none for a query that is gone, one for a book however many rows ask,
// and the last few books kept within a bound in bytes by the file's path, size
// and time. Nothing waits for a time to pass: the conversions are held by the
// test, which waits for their starts.
import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/search/books/epub_parts.dart';
import 'package:niman/src/search/books/epub_texts.dart';
import 'package:path/path.dart' as p;

List<BookPartText> _parts(String text) => [
  (place: 'chapter=a&line=0', label: 'A', text: text),
];

/// Completes when [done] is true, now or when [source] next notifies.
Future<void> when(Listenable source, bool Function() done) {
  if (done()) return Future<void>.value();
  final completer = Completer<void>();
  void check() {
    if (!completer.isCompleted && done()) {
      source.removeListener(check);
      completer.complete();
    }
  }

  source.addListener(check);
  return completer.future.timeout(const Duration(minutes: 2));
}

/// A converter the test holds: every call waits for its gate.
final class _Held {
  final List<String> calls = [];
  final List<Completer<void>> gates = [];
  final ValueNotifier<int> started = ValueNotifier(0);
  int _running = 0;
  int mostAtOnce = 0;

  Future<List<BookPartText>> convert(String abs, String cache) async {
    calls.add(p.basename(abs));
    _running++;
    if (_running > mostAtOnce) mostAtOnce = _running;
    final gate = Completer<void>();
    gates.add(gate);
    started.value = calls.length;
    await gate.future;
    _running--;
    return _parts('words ${p.basename(abs)}');
  }

  /// Lets the [n]-th conversion (from 0) end, once it has started.
  Future<void> release(int n) async {
    await when(started, () => started.value > n);
    gates[n].complete();
  }
}

void main() {
  late Directory dir;
  setUp(() => dir = Directory.systemTemp.createTempSync('niman_epub_texts_'));
  tearDown(() => dir.deleteSync(recursive: true));

  File book(String name, [String content = 'x']) =>
      File(p.join(dir.path, name))..writeAsStringSync(content);

  test(
    'at most two books are converted at once, the others wait their turn',
    () async {
      final h = _Held();
      final texts = EpubTexts(convert: h.convert);
      final asks = <Future<List<BookPartText>?>>[];
      for (var i = 0; i < 5; i++) {
        final file = book('b$i.epub');
        asks.add(texts.parts(file.path, '', stat: await file.stat()));
      }
      // Two have begun, and the other three wait: no more could.
      expect(h.calls, ['b0.epub', 'b1.epub']);
      // Each ending hands its turn to the next in line.
      for (var i = 0; i < 5; i++) {
        await h.release(i);
      }
      final all = await Future.wait(asks);
      expect(all.every((parts) => parts != null), isTrue);
      expect(h.calls, ['b0.epub', 'b1.epub', 'b2.epub', 'b3.epub', 'b4.epub']);
      expect(h.mostAtOnce, 2);
      expect(texts.started, 5);
    },
  );

  test('a query that is gone by the time of its turn never starts its '
      'conversion', () async {
    final h = _Held();
    final texts = EpubTexts(convert: h.convert);
    final files = [for (var i = 0; i < 5; i++) book('b$i.epub')];
    var wanted = true;
    final a = texts.parts(files[0].path, '', stat: await files[0].stat());
    final b = texts.parts(files[1].path, '', stat: await files[1].stat());
    // Both slots are taken: these two wait, for a query typed over meanwhile.
    final c = texts.parts(
      files[2].path,
      '',
      stat: await files[2].stat(),
      wanted: () => wanted,
    );
    final d = texts.parts(
      files[3].path,
      '',
      stat: await files[3].stat(),
      wanted: () => wanted,
    );
    wanted = false;
    await h.release(0);
    await h.release(1);
    await Future.wait([a, b]);
    expect(await c, isNull);
    expect(await d, isNull);
    expect(h.calls, ['b0.epub', 'b1.epub']);
    expect(texts.started, 2);
    // A query that is already gone does not even queue.
    expect(
      await texts.parts(
        files[4].path,
        '',
        stat: await files[4].stat(),
        wanted: () => false,
      ),
      isNull,
    );
    expect(texts.started, 2);
  });

  test('a book asked for by several rows is converted once', () async {
    final h = _Held();
    final texts = EpubTexts(convert: h.convert);
    final file = book('same.epub');
    final stat = await file.stat();
    final asks = [
      for (var i = 0; i < 4; i++) texts.parts(file.path, '', stat: stat),
    ];
    await h.release(0);
    final all = await Future.wait(asks);
    expect(h.calls, ['same.epub']);
    expect(
      all.every((parts) => parts!.single.text == 'words same.epub'),
      isTrue,
    );
    // And once made it is kept: the next ask converts nothing.
    await texts.parts(file.path, '', stat: stat);
    expect(h.calls, hasLength(1));
  });

  test('what is kept is keyed by path, size and time, and a changed file is '
      'converted again', () async {
    final h = _Held();
    final texts = EpubTexts(convert: h.convert);
    final file = book('kept.epub', 'one');
    final first = texts.parts(file.path, '', stat: await file.stat());
    await h.release(0);
    await first;
    final kept = texts.keptBytes;
    expect(kept, greaterThan(0));
    // The file changed: another entry, and the old one is let go of.
    file.writeAsStringSync('another length');
    final again = texts.parts(file.path, '', stat: await file.stat());
    await h.release(1);
    await again;
    expect(h.calls, ['kept.epub', 'kept.epub']);
    expect(texts.keptBytes, kept);
  });

  test('a file that changes while it is converted is counted once', () async {
    final h = _Held();
    final texts = EpubTexts(convert: h.convert);
    final file = book('saved.epub', 'one');
    final before = texts.parts(file.path, '', stat: await file.stat());
    file.writeAsStringSync('another length');
    final after = texts.parts(file.path, '', stat: await file.stat());
    await h.release(0);
    await before;
    final kept = texts.keptBytes;
    await h.release(1);
    await after;
    expect(h.calls, hasLength(2));
    expect(texts.keptBytes, kept);
  });

  test(
    'a book made while a row waited for its turn is not made again',
    () async {
      final h = _Held();
      final texts = EpubTexts(convert: h.convert);
      final others = [
        for (final name in ['a.epub', 'b.epub'])
          texts.parts(book(name).path, '', stat: await book(name).stat()),
      ];
      final same = book('same.epub');
      final stat = await same.stat();
      final rows = [
        for (var i = 0; i < 2; i++) texts.parts(same.path, '', stat: stat),
      ];
      await h.release(0);
      await h.release(2);
      expect(await rows.first, isNotNull);
      expect(await rows.last, isNotNull);
      await h.release(1);
      await Future.wait(others);
      expect(h.calls, ['a.epub', 'b.epub', 'same.epub']);
    },
  );

  test('the bound is in bytes: the oldest book goes first, and a book bigger '
      'than the bound is not kept', () async {
    // 'words b0.epub' is 13 characters, 26 bytes; the bound holds two.
    final h = _Held();
    final texts = EpubTexts(convert: h.convert, maxBytes: 60);
    final files = {
      for (final name in ['b0.epub', 'b1.epub', 'b2.epub']) name: book(name),
    };
    var made = 0;
    Future<void> ask(String name) async {
      final file = files[name]!;
      final pending = texts.parts(file.path, '', stat: await file.stat());
      await h.release(made++);
      await pending;
    }

    await ask('b0.epub');
    await ask('b1.epub');
    expect(texts.keptBytes, lessThanOrEqualTo(60));
    await ask('b2.epub');
    expect(texts.keptBytes, lessThanOrEqualTo(60));
    // b0 was the oldest: asked again it is converted; b2 is not.
    final calls = h.calls.length;
    final b2 = files['b2.epub']!;
    await texts.parts(b2.path, '', stat: await b2.stat());
    expect(h.calls.length, calls);
    final b0 = files['b0.epub']!;
    final pending = texts.parts(b0.path, '', stat: await b0.stat());
    expect(h.calls.length, calls + 1);
    await h.release(made++);
    await pending;

    final big = EpubTexts(
      maxBytes: 10,
      convert: (abs, cache) async => _parts('a text of some length'),
    );
    final file = book('big.epub');
    await big.parts(file.path, '', stat: await file.stat());
    expect(big.keptBytes, 0);
    await big.parts(file.path, '', stat: await file.stat());
    expect(big.started, 2, reason: 'too big to keep: converted each time');
  });

  test('forgetting a book frees what was kept of it and of no other', () async {
    final h = _Held();
    final texts = EpubTexts(convert: h.convert);
    final a = book('a.epub');
    final b = book('b.epub');
    var made = 0;
    for (final file in [a, b]) {
      final pending = texts.parts(file.path, '', stat: await file.stat());
      await h.release(made++);
      await pending;
    }
    final both = texts.keptBytes;
    texts.forget(a.path);
    expect(texts.keptBytes, both ~/ 2);
    final calls = h.calls.length;
    await texts.parts(b.path, '', stat: await b.stat());
    expect(h.calls.length, calls);
  });
}
