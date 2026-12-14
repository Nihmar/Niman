/// Vocabulary questions answered on the calling isolate (#1503, #1504).
library;

import 'dart:async';

import 'package:niman/src/search/vocab/vocabulary_job.dart';
import 'package:niman/src/search/vocab/vocabulary_request.dart';
import 'package:niman/src/search/vocab/vocabulary_runner.dart';
import 'package:sqlite3/common.dart' show CommonDatabase;

/// Answers on the calling isolate, from a connection the caller owns: for a
/// caller that already holds one off the UI isolate, and for tests.
final class InlineVocabulary implements VocabularyRunner {
  /// Questions answered from [db].
  const new(this.db);

  /// The connection the questions are answered from.
  final CommonDatabase db;

  @override
  VocabularyJob<T> start<T>(VocabularyRequest<T> request) {
    var cancelled = false;
    final result = request.run(db, () => cancelled);
    unawaited(result.then<void>((_) {}, onError: (_) {}));
    return VocabularyJob<T>(result, onCancel: () => cancelled = true);
  }
}
