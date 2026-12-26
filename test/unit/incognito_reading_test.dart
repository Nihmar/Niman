// Reading in incognito: the reader is followed as ever, and nothing of where
// they get to is written, read as finished or counted.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/activity/activity_feed.dart';
import 'package:niman/src/reading/book_location.dart';
import 'package:niman/src/reading/incognito_reading.dart';
import 'package:niman/src/reading/reading_positions.dart';
import 'package:niman/src/reading/reading_tracker.dart';
import 'package:path/path.dart' as p;

void main() {
  final mode = IncognitoReading.shared;
  late Directory root;
  late ReadingPositions positions;
  late ReadingId book;
  setUp(() async {
    root = Directory.systemTemp.createTempSync('niman_incognito_');
    positions = ReadingPositions(root.path);
    book = (root: root.path, key: 'a.pdf');
    await positions.write(
      'a.pdf',
      const PdfLocation(page: 3),
      at: DateTime.utc(2026),
      progress: 0.3,
    );
  });
  tearDown(() {
    mode.keepOnly(root.path, const {});
    root.deleteSync(recursive: true);
  });

  String kept() =>
      File(p.join(root.path, ReadingPositions.filePath)).readAsStringSync();

  Future<ReadingTracker> opened() async {
    final tracker = ReadingTracker(positions, p.join(root.path, 'a.pdf'));
    return tracker..placed(await tracker.read());
  }

  /// Once every write asked for before it has landed: they queue on the file.
  Future<void> landed() => positions.setLanguage('other.pdf', 'en');

  test('leaves the place, its time, the progress and the end alone', () async {
    final arrived = <ReadingArrival>[];
    final arrivals = ReadingPositions.arrivals.listen(arrived.add);
    addTearDown(arrivals.cancel);
    final told = <ActivityEvent>[];
    final tracker = await opened();
    final events = ActivityFeed.events.listen(told.add);
    addTearDown(events.cancel);
    mode.start(book);
    tracker
      ..moved(const PdfLocation(page: 7), progress: 0.7)
      ..flush()
      ..moved(const PdfLocation(page: 10), progress: 1)
      ..told(aloud: true)
      ..flush();
    await landed();
    await pumpEventQueue();
    final entry = (await positions.entries()).single;
    expect(await positions.read('a.pdf'), const PdfLocation(page: 3));
    expect(entry.progress, 0.3);
    expect(kept(), contains('2026-01-01T00:00:00.000Z'));
    expect(arrived, isEmpty);
    // What was read before is closed, and no more is counted.
    expect(told, [isA<ReaderLeft>()]);
  });

  test('a view made again finds where the reader had got to; read normally '
      'it is where it was left', () async {
    mode.start(book);
    (await opened())
      ..moved(const PdfLocation(page: 7), progress: 0.7)
      ..flush();
    expect(await (await opened()).read(), const PdfLocation(page: 7));
    mode.end(book);
    expect(await (await opened()).read(), const PdfLocation(page: 3));
  });

  test('the place reached before it was turned on is written', () async {
    final tracker = await opened()
      ..moved(const PdfLocation(page: 5), progress: 0.5);
    mode.start(book);
    tracker
      ..moved(const PdfLocation(page: 7), progress: 0.7)
      ..flush();
    await landed();
    expect(await positions.read('a.pdf'), const PdfLocation(page: 5));
  });

  test('turned off here, this is the place from then on', () async {
    final tracker = await opened();
    mode.start(book);
    tracker.moved(const PdfLocation(page: 7), progress: 0.7);
    expect(await tracker.strayed(), isTrue);
    tracker.stayHere(keep: true);
    expect(mode.isOn(book), isFalse);
    await landed();
    expect((await positions.entries()).single.progress, 0.7);
    tracker
      ..moved(const PdfLocation(page: 8), progress: 0.8)
      ..flush();
    await landed();
    expect(await positions.read('a.pdf'), const PdfLocation(page: 8));
  });

  test('turned off with the way back, the view goes there unwritten', () async {
    final tracker = await opened();
    mode.start(book);
    tracker.moved(const PdfLocation(page: 7), progress: 0.7);
    final left = await tracker.goBack();
    expect(left, const PdfLocation(page: 3));
    // The view on its way back.
    tracker
      ..moved(const PdfLocation(page: 5))
      ..placed(left)
      ..moved(const PdfLocation(page: 3))
      ..flush();
    await landed();
    expect(kept(), contains('2026-01-01T00:00:00.000Z'));
    tracker
      ..moved(const PdfLocation(page: 4), progress: 0.4)
      ..flush();
    await landed();
    expect(await positions.read('a.pdf'), const PdfLocation(page: 4));
  });

  test('back where it was left, there is nothing to ask', () async {
    final tracker = await opened();
    mode.start(book);
    expect(await tracker.strayed(), isFalse);
    tracker
      ..moved(const PdfLocation(page: 7))
      ..flush()
      ..moved(const PdfLocation(page: 3));
    expect(await tracker.strayed(), isFalse);
  });

  test('ended under a view still open, its last move is not written', () async {
    final tracker = await opened();
    mode.start(book);
    tracker.moved(const PdfLocation(page: 7));
    mode.keepOnly(root.path, const {});
    tracker
      ..moved(const PdfLocation(page: 8))
      ..flush();
    await landed();
    expect(await positions.read('a.pdf'), const PdfLocation(page: 3));
  });

  test('read again from its start, it is read normally', () async {
    final tracker = await opened();
    mode.start(book);
    tracker.moved(const PdfLocation(page: 7));
    final restarts = ReadingPositions.restarts.listen(
      (_) => tracker.startedOver(const PdfLocation(page: 1)),
    );
    addTearDown(restarts.cancel);
    await positions.startOver('a.pdf');
    await pumpEventQueue();
    expect(mode.isOn(book), isFalse);
    expect(await positions.read('a.pdf'), isNull);
    tracker
      ..moved(const PdfLocation(page: 2))
      ..flush();
    await landed();
    expect(await positions.read('a.pdf'), const PdfLocation(page: 2));
  });

  test('follows a file renamed and a folder moved, in its library', () {
    const here = PdfLocation(page: 7);
    ReadingId at(String key, [String? of]) => (root: of ?? root.path, key: key);
    addTearDown(() => mode.keepOnly('/other', const {}));
    mode
      ..start(at('books/a.pdf'))
      ..hold(at('books/a.pdf'), (location: here, progress: 0.7, chapter: null))
      ..start(at('books.pdf'))
      ..start(at('books/a.pdf', '/other'))
      ..moved(root.path, 'books', 'read')
      ..moved(root.path, 'books.pdf', 'b.pdf');
    expect(mode.held(at('read/a.pdf'))?.location, here);
    expect(mode.isOn(at('books/a.pdf')), isFalse);
    expect(mode.isOn(at('b.pdf')), isTrue);
    expect(mode.isOn(at('books/a.pdf', '/other')), isTrue);
  });
}
