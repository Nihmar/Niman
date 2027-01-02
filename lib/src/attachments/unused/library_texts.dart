import 'package:niman/src/attachments/unused/name_needle.dart';
import 'package:niman/src/attachments/unused/read_text.dart';
import 'package:niman/src/attachments/unused/text_reading.dart';
import 'package:niman/src/core/logging.dart';

/// A text to read, with the size and the second the index has for it.
typedef IndexedText = ({String path, int size, int modified});

/// The texts read, by library-relative path, and whether each that is there
/// could be: what one that could not has in it is not known.
typedef TextsRead = ({Map<String, ReadText> texts, bool complete});

/// The texts of one library that the word index does not hold, each read once
/// and again only when it changed (#1581).
///
/// One for whoever asks: the tasks and the notes in the trash are uses for
/// one question and mentions for the other.
final class LibraryTexts {
  /// The texts of the library at [_root], its absolute path.
  new(this._root);

  final String _root;

  static const AppLogger _log = AppLogger(name: 'niman.attachments');

  final Map<String, ReadText> _read = {};

  /// What the index had for each when it was read.
  final Map<String, IndexedText> _indexed = {};

  Map<String, ReadText> _trashed = {};
  final Set<String> _failed = {};
  Future<void> _last = Future.value();
  bool _disposed = false;

  /// How many texts were read off the disk.
  int get reads => _reads;
  int _reads = 0;

  /// Reads [files], but those the index says are what they were; [fresh] asks
  /// the disk instead, which knows of a change before the index does.
  ///
  /// With a [needle] only the name it is of is looked for: a text not read yet
  /// that has it not is left out, and what is read of the others is not kept,
  /// for it is not all of their names.
  Future<TextsRead> read(
    List<IndexedText> files, {
    bool fresh = false,
    NameNeedle? needle,
  }) => _inTurn(() async {
    final asked = {
      for (final file in files)
        if (fresh ||
            !_read.containsKey(file.path) ||
            _indexed[file.path] != file)
          file.path: _stampOf(_read[file.path]),
    };
    final reading = asked.isEmpty
        ? null
        : await readTexts(_root, asked, needle: needle);
    if (reading != null) {
      _note(reading);
      for (final file in files) {
        if (reading.read[file.path] case final text? when needle == null) {
          _read[file.path] = text;
        } else if (asked.containsKey(file.path) &&
            !reading.same.contains(file.path)) {
          _read.remove(file.path);
        }
        if (_read[file.path]?.settled ?? false) {
          _indexed[file.path] = file;
        } else {
          _indexed.remove(file.path);
        }
      }
    }
    return (
      texts: {
        for (final file in files)
          file.path: ?reading?.read[file.path] ?? _read[file.path],
      },
      complete: reading?.failed.isEmpty ?? true,
    );
  });

  /// Reads the texts in the trash, [needle] as in [read].
  Future<TextsRead> trashed({NameNeedle? needle}) => _inTurn(() async {
    final reading = await readTrashedTexts(_root, {
      for (final MapEntry(:key, :value) in _trashed.entries)
        key: ?_stampOf(value),
    }, needle: needle);
    _note(reading);
    final same = {for (final path in reading.same) path: _trashed[path]!};
    final texts = {...same, ...reading.read};
    _trashed = needle == null ? texts : same;
    return (texts: texts, complete: reading.failed.isEmpty);
  });

  /// Forgets what was read, and reads no more.
  void dispose() {
    _disposed = true;
    _read.clear();
    _indexed.clear();
    _trashed = {};
  }

  static TextStamp? _stampOf(ReadText? text) => text == null || !text.settled
      ? null
      : (size: text.size, modified: text.modified);

  void _note(TextsReading reading) {
    _reads += reading.read.length;
    // Once for each: the question is asked again at every page.
    for (final MapEntry(key: path, value: why) in reading.failed.entries) {
      if (!_failed.add(path)) continue;
      _log.warning('could not look for names in $path: $why');
    }
  }

  /// One reading at a time: two that overlap would read the same texts.
  Future<TextsRead> _inTurn(Future<TextsRead> Function() read) {
    final result = _last.then((_) async {
      if (_disposed) {
        return (texts: const <String, ReadText>{}, complete: false);
      }
      return await read();
    });
    _last = result.then((_) {}, onError: (_) {});
    return result;
  }
}
