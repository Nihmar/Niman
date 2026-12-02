/// What this device keeps of the books opened from outside any library
/// (#281): where each was left, and how they look, in
/// `<application support>/outside-books.json`.
///
/// A book opened from another app is read without joining a library, so it
/// has no `<library>/.niman/reading.json` and no library look. This is device
/// state, like the dictionary packs: not an index, and never synced. The file
/// is one object, `{"look": {...}, "positions": {"<book key>": {...}}}`, each
/// position a `BookLocation` and the `at` it was written. Only the 200 latest
/// are kept.
///
/// Read and written as the library's state files are (`LibraryStateFile`):
/// nothing cached, every change one job on a background isolate that reads
/// the file afresh, the jobs one after the other, the write atomic. A file
/// that is missing or does not read is the defaults, never an error.
library;

import 'package:niman/src/core/library_state_file.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/epub/epub_look.dart';
import 'package:niman/src/reading/book_location.dart';
import 'package:niman/src/reading/position_store.dart';
import 'package:path_provider/path_provider.dart';

/// The folder the device's own state lives in.
Future<String> _supportDirectory() async =>
    (await getApplicationSupportDirectory()).path;

/// The books opened from outside any library, on this device.
final class OutsideBooks implements PositionStore {
  /// The state kept in the folder [rootDir] gives: a test's own.
  const new(this.rootDir);

  /// The state kept in the application support folder.
  const new device() : this(_supportDirectory);

  /// The folder the file is in.
  final Future<String> Function() rootDir;

  /// The file's name.
  static const String fileName = 'outside-books.json';

  /// The most positions kept: past it the oldest by their time go.
  static const int maxPositions = 200;

  /// The key the positions are kept under in the file.
  static const String positionsKey = 'positions';

  /// The key the look is kept under in the file.
  static const String lookKey = 'look';

  /// The key an entry's time is kept under, beside its location's fields.
  static const String atKey = 'at';

  static const AppLogger _log = AppLogger(name: 'outside-books');

  Future<LibraryStateFile?> _file() async {
    try {
      return LibraryStateFile(await rootDir(), fileName);
    } on Object catch (error) {
      _log.warning('no folder to keep the outside books in: $error');
      return null;
    }
  }

  @override
  Future<BookLocation?> read(String key) async {
    final positions = await _entry(positionsKey);
    return BookLocation.fromJson(positions is Map ? positions[key] : null);
  }

  /// Records that the book under [key] was left at [location], now or [at].
  /// Never throws: a write that fails is logged.
  @override
  Future<void> write(String key, BookLocation location, {DateTime? at}) async {
    final file = await _file();
    if (file == null) return;
    final entry = {
      ...location.toJson(),
      atKey: (at ?? DateTime.now()).toUtc().toIso8601String(),
    };
    await file.update((entries) => _put(entries, key, entry));
  }

  /// The look kept for the books, or null when none was.
  Future<EpubLook?> storedLook() async {
    final look = await _entry(lookKey);
    if (look is! Map) return null;
    return EpubLook.fromJson({
      for (final entry in look.entries) entry.key.toString(): entry.value,
    });
  }

  /// The look kept for the books, or the defaults when none was.
  Future<EpubLook> look() async => await storedLook() ?? const EpubLook();

  /// Keeps [look] as the books' look. Never throws.
  Future<void> writeLook(EpubLook look) async {
    final file = await _file();
    if (file == null) return;
    final json = look.toJson();
    await file.update((entries) {
      entries[lookKey] = json;
      return true;
    });
  }

  Future<Object?> _entry(String name) async {
    final file = await _file();
    if (file == null) return null;
    try {
      return (await file.read([name]))[name];
    } on Object catch (error) {
      _log.warning('the outside books do not read: $error');
      return null;
    }
  }

  /// Puts [entry] under [key] among the positions of [entries], and drops the
  /// oldest past [maxPositions]: the one just written is never among them.
  static bool _put(
    Map<String, Object?> entries,
    String key,
    Map<String, Object?> entry,
  ) {
    final held = entries[positionsKey];
    final positions = <String, Object?>{
      if (held is Map)
        for (final old in held.entries) old.key.toString(): old.value,
    }..remove(key);
    positions[key] = entry;
    final surplus = positions.length - maxPositions;
    if (surplus > 0) {
      final oldest =
          [
            for (final (index, old) in positions.entries.indexed)
              if (old.key != key)
                (index: index, key: old.key, at: _at(old.value)),
          ]..sort((a, b) {
            final byTime = a.at.compareTo(b.at);
            return byTime != 0 ? byTime : a.index.compareTo(b.index);
          });
      oldest.take(surplus).forEach((old) => positions.remove(old.key));
    }
    entries[positionsKey] = positions;
    return true;
  }

  /// When an entry was written; the start of time for one that says none.
  static DateTime _at(Object? entry) {
    final at = entry is Map ? entry[atKey] : null;
    return (at is String ? DateTime.tryParse(at) : null) ??
        DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);
  }
}
