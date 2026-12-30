/// The text of the EPUBs a search shows rows of (#1510): converted at most two
/// at a time, never for a query that is gone, and the parts of the last few
/// books kept.
///
/// An EPUB's text is its conversion, which takes seconds for a long book and
/// a core while it runs; a word typed letter by letter asks the rows of every
/// book at every letter. So the conversions wait for a turn (and are not
/// started if the query that asked has been typed over meanwhile), a book that
/// is being converted is converted once for whoever asks, and what was made is
/// kept in memory within a bound in bytes, by the file's path, size and time:
/// a file that changed is another entry, and the old one is let go of.
library;

import 'dart:async';
import 'dart:collection';
import 'dart:io';

import 'package:niman/src/core/run_apart.dart';
import 'package:niman/src/search/books/epub_parts.dart';

/// How many conversions may run at once.
const int epubConversionsAtOnce = 2;

/// How many bytes of part texts are kept, counted as two a character: the
/// text of some fifty novels. A text in Latin letters takes half of it.
const int epubTextCacheBytes = 48 * 1024 * 1024;

/// The parts of one converted book as the cache keeps them.
typedef _Entry = ({
  int size,
  int modified,
  List<BookPartText> parts,
  int bytes,
});

/// Converts the EPUBs of the rows, within the limits above.
final class EpubTexts {
  /// Converts books with [convert] (the isolate's work), at most [limit] at a
  /// time, keeping at most [maxBytes] of what they made.
  new({
    this.limit = epubConversionsAtOnce,
    this.maxBytes = epubTextCacheBytes,
    Future<List<BookPartText>> Function(String abs, String cacheDir)? convert,
  }) : _convert = convert ?? _inIsolate;

  /// How many conversions run at once.
  final int limit;

  /// The most bytes of text kept.
  final int maxBytes;

  final Future<List<BookPartText>> Function(String abs, String cacheDir)
  _convert;

  static Future<List<BookPartText>> _inIsolate(String abs, String cacheDir) =>
      runApart(() => readEpubPartsHere(abs, cacheDir).parts);

  // Least recently used first.
  final LinkedHashMap<String, _Entry> _kept = LinkedHashMap();
  final Map<String, Future<List<BookPartText>>> _making = {};
  final Queue<Completer<void>> _waiting = Queue();
  int _running = 0;
  int _bytes = 0;

  /// How many conversions were started, for the measurements.
  int started = 0;

  /// The bytes of text kept.
  int get keptBytes => _bytes;

  /// The parts of the book at [abs] ([cacheDir] is where the reader keeps its
  /// conversions, [stat] the file as it is now); null when [wanted] says no one
  /// wants them any more before the conversion begins.
  Future<List<BookPartText>?> parts(
    String abs,
    String cacheDir, {
    required FileStat stat,
    bool Function()? wanted,
  }) async {
    final modified = stat.modified.microsecondsSinceEpoch;
    if (_fresh(abs, stat) case final parts?) return parts;
    final key = '$abs\n${stat.size}\n$modified';
    final making = _making[key];
    if (making != null) return await making;
    if (!(wanted?.call() ?? true)) return null;
    if (_running >= limit) {
      final turn = Completer<void>();
      _waiting.add(turn);
      await turn.future;
    } else {
      _running++;
    }
    try {
      // The turn came: the query may have gone while it waited.
      if (!(wanted?.call() ?? true)) return null;
      // Another row of the same book may have made it while this one waited,
      // or be making it.
      if (_fresh(abs, stat) case final parts?) return parts;
      if (_making[key] case final other?) return await other;
      started++;
      final made = _convert(abs, cacheDir);
      _making[key] = made;
      try {
        final parts = await made;
        _keep(abs, stat.size, modified, parts);
        return parts;
      } finally {
        unawaited(_making.remove(key)?.then<void>((_) {}, onError: (_) {}));
      }
    } finally {
      if (_waiting.isNotEmpty) {
        _waiting.removeFirst().complete();
      } else {
        _running--;
      }
    }
  }

  /// The parts kept of the book at [abs] if they are of the file [stat] is
  /// of, the most recently used from now on; what is kept of another file is
  /// let go of.
  List<BookPartText>? _fresh(String abs, FileStat stat) {
    final kept = _kept[abs];
    if (kept == null) return null;
    forget(abs);
    if (kept.size != stat.size ||
        kept.modified != stat.modified.microsecondsSinceEpoch) {
      return null;
    }
    _kept[abs] = kept;
    _bytes += kept.bytes;
    return kept.parts;
  }

  void _keep(String abs, int size, int modified, List<BookPartText> parts) {
    var bytes = 0;
    for (final part in parts) {
      bytes += part.text.length * 2;
    }
    // The file may have changed while it was converted, and both be made.
    forget(abs);
    // A book bigger than the bound is not kept at all.
    if (bytes > maxBytes) return;
    _kept[abs] = (size: size, modified: modified, parts: parts, bytes: bytes);
    _bytes += bytes;
    while (_bytes > maxBytes && _kept.length > 1) {
      final oldest = _kept.keys.first;
      _bytes -= _kept.remove(oldest)!.bytes;
    }
  }

  /// Lets go of what is kept of the book at [abs]: it was read again.
  void forget(String abs) {
    final kept = _kept.remove(abs);
    if (kept != null) _bytes -= kept.bytes;
  }
}
