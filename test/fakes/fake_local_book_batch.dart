import 'dart:async';

import 'package:niman/src/epub/rewrite/epub_rewrite_result.dart';
import 'package:niman/src/shelf/book/local_book_batch.dart';

/// Writes to many books that only note what was asked.
final class FakeLocalBookBatch implements LocalBookBatch {
  new();

  @override
  bool annotates = true;

  /// What was asked, in order: `rate:3 a,b`, `read:true a,b`.
  final List<String> calls = [];

  /// The paths a write fails for.
  final Set<String> fails = {};

  /// Held, a write waits for it.
  Completer<void>? hold;

  /// Why a book would not take a change, by its path.
  final Map<String, EpubNotRewritten> bars = {};

  @override
  Future<EpubNotRewritten?> rewriteBarOf(String path) async => bars[path];

  @override
  Future<List<String>> rateAll(List<String> paths, int? stars) =>
      _write('rate:$stars', paths);

  @override
  Future<List<String>> markAllRead(List<String> paths, {required bool read}) =>
      _write('read:$read', paths);

  Future<List<String>> _write(String call, List<String> paths) async {
    calls.add('$call ${paths.join(',')}');
    await hold?.future;
    return [
      for (final path in paths)
        if (fails.contains(path)) path,
    ];
  }
}
