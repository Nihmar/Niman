/// Reads the whiteboards waiting in the queue (#1612, #1614).
library;

import 'package:niman/src/core/logging.dart';
import 'package:niman/src/db/dao.dart';
import 'package:niman/src/db/index_content_store.dart';
import 'package:niman/src/db/index_work.dart';
import 'package:niman/src/db/whiteboard_queue.dart';
import 'package:niman/src/whiteboard/whiteboard_links.dart';

/// The links, the words and the tags of the library's whiteboards.
///
/// They are read a few at a time, on another isolate and outside the index's
/// mutex, which only the writing takes: a library with hundreds of them to
/// read holds up no save.
final class WhiteboardLinkIndex {
  /// Creates the reader over the content store [_store], which writes the
  /// rows, taking its steps in [_work].
  new(this._store, this._dao, this._work);

  static const _log = AppLogger(name: 'indexer');

  /// The most whiteboards read at once, and the most bytes of them: past
  /// either, the rest go in the next batch.
  static const int _batch = 32;
  static const int _batchBytes = 2 * 1024 * 1024;

  final IndexContentStore _store;
  final NoteDao _dao;
  final IndexWork _work;

  WhiteboardQueue get _queue => _store.dangling.whiteboards;

  /// Makes the queue where the index file is from before it.
  Future<void> ensure() => _work.step(_queue.ensure);

  /// Reads the whiteboards that wait, or those of [only], each once, and
  /// answers whether it wrote any. One that could not be read
  /// waits for the next time.
  ///
  /// Not from inside a step of the index: it takes its own.
  Future<bool> refresh(String root, {Iterable<String>? only}) async {
    final waiting = await _work.step(() => _queue.waiting(only: only));
    var wrote = false;
    for (var at = 0; at < waiting.length && !_work.stopping;) {
      final batch = _batchFrom(waiting, at);
      at += batch.length;
      final read = await readWhiteboardContents(
        root,
        batch,
        _store.stemLanguages,
      );
      if (_work.stopping) break;
      wrote |= await _work.step(() => _write(root, batch, read));
    }
    return wrote;
  }

  static List<String> _batchFrom(List<WaitingWhiteboard> waiting, int at) {
    final batch = <String>[];
    var bytes = 0;
    for (final whiteboard in waiting.skip(at).take(_batch)) {
      bytes += whiteboard.size;
      if (batch.isNotEmpty && bytes > _batchBytes) break;
      batch.add(whiteboard.path);
    }
    return batch;
  }

  /// Writes what was [read] of [paths]. One that is not waiting any more was
  /// read by another write meanwhile, a later text of it: it is left alone.
  Future<bool> _write(
    String root,
    List<String> paths,
    List<WhiteboardContent?> read,
  ) async {
    final still = {
      for (final whiteboard in await _queue.waiting(only: paths))
        whiteboard.path,
    };
    var wrote = false;
    for (final (i, path) in paths.indexed) {
      final content = read[i];
      if (content == null) {
        _log.debug('whiteboard "$path" could not be read: it waits');
        continue;
      }
      if (!still.contains(path)) continue;
      final row = await _dao.find(path);
      if (row == null) continue;
      await _store.writeWhiteboard(row, content, root: root);
      await _queue.read(row.id);
      wrote = true;
    }
    return wrote;
  }
}
