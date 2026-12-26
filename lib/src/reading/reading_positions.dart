/// Where each book and PDF of a library was left (#281), in
/// `<library>/.niman/reading.json`: one entry per file, by its
/// library-relative path, holding its [BookLocation] and when it was
/// read there.
///
/// It is the library's, not the device's, and it syncs: a book left on
/// the phone opens on the desktop where the phone stopped. Two devices
/// reading two books never conflict, the sync merging the file entry by
/// entry, and the same book read on both keeps the later reading
/// (`mergeReadingJson`).
///
/// Nothing is cached: a pane reads the file when it opens a document and
/// writes it back as the reader moves, so a copy the sync just brought is
/// what the next open reads. The writes of one library run one after the
/// other, each reading the file afresh, so two panes never lose each
/// other's entry. The entries of books the library saw leave are dropped
/// (#367), on the deletion rather than on the next write: a write does not
/// stat the library, so a position the sync brought for a book whose file
/// has not arrived yet is not mistaken for a deleted one (#492).
///
/// An entry may also hold the `language` a PDF is looked up in, chosen in
/// the look-up panel (docs/records/dictionary.md, decision 10): a PDF says
/// none itself. It lives with the file's place because it is the file's,
/// follows it when it is moved or deleted, and syncs with it. A position
/// written later keeps it, and an entry holding only a language (a PDF
/// never moved) reads as no place.
///
/// A comic's entry (#1420) may hold the `comic` choice made for it, the mode,
/// direction and the rest, kept as the language is: it is the file's, a
/// position written later keeps it, and an entry holding only a choice reads
/// as no place. The choice has a time of its own, `at`, inside it: the sync
/// keeps the later one whichever place wins, and a choice cleared is kept as
/// a dated empty one, so the other device's older choice cannot bring it
/// back.
///
/// Writing a place that is the end of the file, where the one it replaces was
/// not, is an arrival (#1524): [ReadingPositions.arrivals] says so, once, for
/// whoever keeps the file's read state. The test is on what the file holds,
/// not on what a reader pane remembers, so a file opened already at its end,
/// or rested at again, is none, and neither is one the sync brought there.
library;

import 'dart:async';

import 'package:niman/src/comic/comic_choice.dart';
import 'package:niman/src/comic/comic_choice_store.dart';
import 'package:niman/src/core/files.dart';
import 'package:niman/src/core/library_state_file.dart';
import 'package:niman/src/reading/book_location.dart';
import 'package:niman/src/reading/incognito_reading.dart';
import 'package:niman/src/reading/position_store.dart';
import 'package:niman/src/reading/reading_chapter.dart';
import 'package:niman/src/reading/reading_finished.dart';
import 'package:path/path.dart' as p;

/// A file read in the library: where it is, when it was left, and how far
/// through it the reader was (0 to 1) when it said (#1473), and in which
/// chapter of a book.
typedef ReadingEntry = ({
  String path,
  DateTime at,
  double? progress,
  ReadingChapter? chapter,
});

/// A reader moved onto the end of the file at the library-relative `path`, in
/// the library at `root` (#1524).
typedef ReadingArrival = ({String root, String path});

/// The reading positions of the library at [root].
final class ReadingPositions implements PositionStore, ComicChoiceStore {
  /// The positions of the library whose absolute path is [root].
  const new(this.root);

  /// The library's absolute path.
  final String root;

  /// The file, library-relative: one of the sync's library state files.
  static const String filePath = '.niman/reading.json';

  /// The key an entry's time is kept under, beside its location's fields.
  static const String atKey = 'at';

  /// The key how far through the file the reader was is kept under (#1473).
  static const String progressKey = 'progress';

  /// The key the number of the book's chapter the reader was in is kept
  /// under; `chapter` is the file it is in ([EpubLocation]).
  static const String chapterNumberKey = 'chapterNumber';

  /// The key how many chapters the book has is kept under.
  static const String chaptersKey = 'chapters';

  /// The key a file's look-up language is kept under, in its entry.
  static const String languageKey = 'language';

  /// The key the choice made for a comic is kept under, in its entry.
  static const String comicKey = 'comic';

  static final StreamController<ReadingArrival> _arrived =
      StreamController<ReadingArrival>.broadcast();

  /// The files a reader moved onto the end of, as they were written down
  /// (#1524): the progress crossing [readingFinished] from below it. Only a
  /// library's files are here; a book opened from outside any library keeps
  /// its place elsewhere (`OutsideBooks`) and never arrives.
  static Stream<ReadingArrival> get arrivals => _arrived.stream;

  static final StreamController<ReadingArrival> _restarted =
      StreamController<ReadingArrival>.broadcast(sync: true);

  /// The files to be read again from the start ([startOver]), told before the
  /// place is taken away: a reader that has the file open goes to its start,
  /// and lets go of the place it had not written down yet.
  static Stream<ReadingArrival> get restarts => _restarted.stream;

  /// Whether [file] is the one at [path], an absolute path.
  bool isFile(ReadingArrival file, String path) =>
      file.root == root && file.path == keyOf(path);

  LibraryStateFile get _state => LibraryStateFile(root, filePath);

  /// The library-relative key of [path], an absolute path; null when it
  /// is not inside the library.
  String? keyOf(String path) =>
      p.isWithin(root, path) ? relPath(path, root) : null;

  /// Where the file at [path], library-relative, was left; null when it
  /// never was, or the entry does not read.
  @override
  Future<BookLocation?> read(String path) async =>
      BookLocation.fromJson((await _state.read([path]))[path]);

  /// Records that the file at [path], library-relative, was left at
  /// [location], now or [at], [progress] of the way through it (#1473), in
  /// [chapter] of a book.
  @override
  Future<void> write(
    String path,
    BookLocation location, {
    DateTime? at,
    double? progress,
    ReadingChapter? chapter,
  }) async {
    final entry = {
      ...location.toJson(),
      atKey: (at ?? DateTime.now()).toUtc().toIso8601String(),
      ...progressJson(progress),
      chapterNumberKey: ?chapter?.at,
      chaptersKey: ?chapter?.of,
    };
    // What the file held, asked only when this place could be an arrival: the
    // write that replaces it is the one that tells it apart.
    final arriving = (progressOf(entry) ?? 0) >= readingFinished;
    final before = arriving
        ? progressOf((await _state.read([path]))[path])
        : null;
    final wrote = await _state.update((entries) {
      // The language and the comic's choice are not a place: they stay.
      final language = _languageOf(entries[path]);
      final comic = _comicOf(entries[path]);
      entries[path] = {...entry, languageKey: ?language, comicKey: ?comic};
      return true;
    });
    if (wrote && arriving && (before ?? 0) < readingFinished) {
      _arrived.add((root: root, path: path));
    }
  }

  /// Moves where the file at [path], library-relative, was left to what
  /// [move] makes of it, which says null to leave it (#1536): a book whose
  /// text was edited is left at the same words. Says whether the place moved.
  ///
  /// Nothing else about the entry changes: not when it was read, not how far
  /// through the file the reader was, the language or the comic's choice. So
  /// it is never an arrival at the end ([arrivals]), and the file does not
  /// turn finished, or unread, by being edited. [move] runs on a background
  /// isolate: it captures plain values only.
  Future<bool> relocate(
    String path,
    BookLocation? Function(BookLocation place) move,
  ) {
    return _state.update((entries) {
      final entry = entries[path];
      final place = BookLocation.fromJson(entry);
      if (entry is! Map || place == null) return false;
      final moved = move(place);
      if (moved == null || moved == place) return false;
      entries[path] = {...entry.cast<String, Object?>(), ...moved.toJson()};
      return true;
    });
  }

  /// Forgets where the file at [path], library-relative, was left: it is read
  /// again from its start. What stays is dated now, for the sync to take it
  /// over a place another device wrote before; the language and the comic's
  /// choice are not a place, and are kept. Whoever asks then bumps
  /// `ReadingProgress.written`, as after a place written.
  ///
  /// It is a reading to keep: a file read in incognito is not any more.
  Future<void> startOver(String path) async {
    _restarted.add((root: root, path: path));
    IncognitoReading.shared.end((root: root, key: path));
    final now = DateTime.now().toUtc().toIso8601String();
    await _state.update((entries) {
      final entry = entries[path];
      if (BookLocation.fromJson(entry) == null) return false;
      entries[path] = {
        atKey: now,
        languageKey: ?_languageOf(entry),
        comicKey: ?_comicOf(entry),
      };
      return true;
    });
  }

  /// Every file read in the library, the latest first: its path, when it was
  /// left and how far through it the reader was, when it said (#1473). An
  /// entry that is no place (it holds only a language or a choice) is left
  /// out.
  Future<List<ReadingEntry>> entries() async {
    final all = await _state.readAll();
    return [
      for (final MapEntry(:key, :value) in all.entries) ?_entryOf(key, value),
    ]..sort((a, b) => b.at.compareTo(a.at));
  }

  /// Where the file at [path], library-relative, was left, as [entries] has
  /// it; null when it never was, or the entry is no place.
  Future<ReadingEntry?> entryOf(String path) async =>
      _entryOf(path, (await _state.read([path]))[path]);

  static ReadingEntry? _entryOf(String path, Object? value) {
    if (BookLocation.fromJson(value) == null || value is! Map) return null;
    final at = DateTime.tryParse('${value[atKey]}');
    if (at == null) return null;
    return (
      path: path,
      at: at,
      progress: progressOf(value),
      chapter: _chapterOf(value),
    );
  }

  static ReadingChapter? _chapterOf(Map<Object?, Object?> entry) => switch ((
    entry[chapterNumberKey],
    entry[chaptersKey],
  )) {
    (final int at, final int of) when at >= 1 && at <= of => (at: at, of: of),
    _ => null,
  };

  /// How far through the file an entry says the reader was, 0 to 1; null
  /// when it does not say.
  static double? progressOf(Object? entry) {
    final value = entry is Map ? entry[progressKey] : null;
    return value is num && value.isFinite
        ? value.toDouble().clamp(0.0, 1.0)
        : null;
  }

  /// The entry fields for [progress]: none when the reader does not know.
  static Map<String, Object?> progressJson(double? progress) => {
    if (progress != null && progress.isFinite)
      progressKey: (progress.clamp(0.0, 1.0) * 1000).round() / 1000,
  };

  /// The language the file at [path], library-relative, is looked up in,
  /// as it was chosen; null when none was.
  Future<String?> language(String path) async =>
      _languageOf((await _state.read([path]))[path]);

  /// Records that the file at [path], library-relative, is looked up in
  /// [language]. The place and its time are left as they are: choosing a
  /// language is not reading, and must not outdate the place another
  /// device wrote.
  Future<void> setLanguage(String path, String language) {
    return _state.update((entries) {
      final entry = entries[path];
      if (_languageOf(entry) == language) return false;
      entries[path] = {
        if (entry is Map) ...entry.cast<String, Object?>(),
        languageKey: language,
      };
      return true;
    });
  }

  /// What was chosen for the comic at [path], library-relative; an empty
  /// choice when nothing was.
  @override
  Future<ComicChoice> comicChoice(String path) async =>
      ComicChoice.fromJson(_comicOf((await _state.read([path]))[path]));

  /// Keeps [choice] for the comic at [path], library-relative, dated now; an
  /// empty one is kept as a dated empty choice, not taken away, so the sync
  /// can tell it from a choice never made. The place and its time are left
  /// as they are: choosing is not reading, and must not outdate the place
  /// another device wrote.
  @override
  Future<void> setComicChoice(String path, ComicChoice choice) {
    return _state.update((entries) {
      final entry = entries[path];
      if (ComicChoice.fromJson(_comicOf(entry)) == choice) return false;
      entries[path] = {
        if (entry is Map) ...entry.cast<String, Object?>(),
        comicKey: {
          ...choice.toJson(),
          atKey: DateTime.now().toUtc().toIso8601String(),
        },
      };
      return true;
    });
  }

  /// The choice an entry holds as it is written, its time included; null
  /// when it has none.
  static Map<String, Object?>? _comicOf(Object? entry) {
    final comic = entry is Map ? entry[comicKey] : null;
    return comic is Map && comic.isNotEmpty
        ? comic.cast<String, Object?>()
        : null;
  }

  static String? _languageOf(Object? entry) {
    final language = entry is Map ? entry[languageKey] : null;
    return language is String && language.isNotEmpty ? language : null;
  }

  /// Carries the entries of [from] to [to], both library-relative: a file
  /// renamed or moved, or a folder and every file under it.
  Future<void> moved(String from, String to) => _state.moved(from, to);

  /// Drops the entries of [paths], library-relative, and of the books under
  /// them: the files the library saw leave (#492). See
  /// [LibraryStateFile.removed] for why only an observed deletion drops an
  /// entry.
  Future<void> removed(Iterable<String> paths) => _state.removed(paths);
}
