/// The open library's watch: the changes the OS reports under its folder,
/// and the ones the app itself made there behind the ops' back
/// (`LibrarySession.wrote`), run through one queue to the index (#1062).
library;

import 'dart:async';

import 'package:niman/src/library/file_watcher.dart';
import 'package:niman/src/library/watch_batch_queue.dart';

/// The watch of one open library.
final class LibraryWatch {
  /// Watches [root], its changes coalesced over [debounce] and read from
  /// [source] (the OS's watch when null), each batch handed to [apply] one
  /// at a time.
  new({
    required String root,
    required Duration debounce,
    required Future<void> Function(WatchBatch batch) apply,
    WatchSource? source,
  }) : _watcher = FileWatcher(root, debounce: debounce, source: source),
       _batches = WatchBatchQueue(apply);

  final FileWatcher _watcher;

  /// One batch in flight, the ones that arrive meanwhile merged.
  final WatchBatchQueue _batches;

  /// Whether the OS's watch is up: the periodic walk is paced by it.
  bool get healthy => _watcher.healthy;

  /// Starts hearing the OS.
  Future<void> start() async {
    _watcher.events.listen((batch) => unawaited(_batches.add(batch)));
    await _watcher.start();
  }

  /// Hands the index the [files] and the [folders] the app wrote, absolute
  /// paths, as the watcher would have: a folder the index has no row for is
  /// read whole by its resync. Completes once the batch they joined is
  /// applied.
  Future<void> wrote({
    List<String> files = const [],
    List<String> folders = const [],
  }) {
    if (files.isEmpty && folders.isEmpty) return Future<void>.value();
    return _batches.add(WatchBatch(paths: files, resyncDirs: folders));
  }

  /// Drops what is waiting, takes no more, and stops the OS's watch: an
  /// unstopped one keeps its recursive watch alive for the whole process,
  /// and every reopen would add another.
  Future<void> stop() async {
    _batches.close();
    await _watcher.stop();
  }
}
