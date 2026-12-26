/// Reads the whiteboards waiting in the queue (#1612, #1614).
library;

import 'package:niman/src/core/logging.dart';
import 'package:niman/src/db/dao.dart';
import 'package:niman/src/db/index_content_store.dart';
import 'package:niman/src/db/index_work.dart';
import 'package:niman/src/db/whiteboard_queue.dart';
import 'package:niman/src/search/tokens/stem_language.dart';
import 'package:niman/src/whiteboard/whiteboard_links.dart';

/// The links, the words and the tags of the library's whiteboards.
///
/// They are read a few at a time, on another isolate and outside the index's
/// mutex, which only the writing takes: a library with hundreds of them to
/// read holds up no save.
final class WhiteboardLinkIndex {
  /// Creates the reader over the content store [_store], which writes the
  /// rows, taking its steps in [_work]. [_read] reads the files.
  new(
    this._store,
    this._dao,
    this._work, {
    this._read = readWhiteboardContents,
  });

  static const _log = AppLogger(name: 'indexer');

  /// The most whiteboards read at once, and the most bytes of them: past
  /// either, the rest go in the next batch.
  static const int _batch = 32;
  static const int _batchBytes = 2 * 1024 * 1024;

  final IndexContentStore _store;
  final NoteDao _dao;
  final IndexWork _work;
  final Future<List<WhiteboardContent?>> Function(
    String root,
    List<String> paths, [
    Set<StemLanguage> library,
  ])
  _read;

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
      final mark = await _work.step(
        () => _queue.take([for (final whiteboard in batch) whiteboard.id]),
      );
      final read = await _read(root, [
        for (final whiteboard in batch) whiteboard.path,
      ], _store.stemLanguages);
      if (_work.stopping) break;
      wrote |= await _work.step(() => _write(root, batch, read, mark));
    }
    return wrote;
  }

  static List<WaitingWhiteboard> _batchFrom(
    List<WaitingWhiteboard> waiting,
    int at,
  ) {
    final batch = <WaitingWhiteboard>[];
    var bytes = 0;
    for (final whiteboard in waiting.skip(at).take(_batch)) {
      bytes += whiteboard.size;
      if (batch.isNotEmpty && bytes > _batchBytes) break;
      batch.add(whiteboard);
    }
    return batch;
  }

  /// Writes what was [read] of [batch] under [mark]. One that has lost it
  /// changed meanwhile, or was read by another: what was read here may be the
  /// text of before, and it is left alone.
  Future<bool> _write(
    String root,
    List<WaitingWhiteboard> batch,
    List<WhiteboardContent?> read,
    int mark,
  ) async {
    final still = await _queue.taken(mark);
    var wrote = false;
    for (final (i, (:id, :path, size: _)) in batch.indexed) {
      final content = read[i];
      if (content == null) {
        _log.debug('whiteboard "$path" could not be read: it waits');
        continue;
      }
      if (!still.contains(id)) continue;
      final row = await _dao.find(path);
      if (row == null) continue;
      await _store.writeWhiteboard(row, content, root: root);
      await _queue.read(row.id);
      wrote = true;
    }
    return wrote;
  }
}
