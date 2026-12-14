/// A question about the index's vocabulary (#1503, #1504): plain data, so
/// it can be sent to an isolate and answered there from a connection to the
/// index.
library;

import 'package:sqlite3/common.dart' show CommonDatabase;

/// Asks whether the job has been cancelled, between the slices of a walk.
typedef VocabularyCancelCheck = bool Function();

/// A question about the vocabulary.
abstract base class VocabularyRequest<T> {
  /// A question.
  const new();

  /// The answer, read from [db]: a connection to the library's index. The
  /// answer is plain data too. A walk of any length is made of slices, and
  /// stops between two of them — with a `VocabularyCancelled` — when
  /// [cancelled] says so; the event loop gets its turn now and then, which
  /// is what lets a cancellation reach the isolate.
  Future<T> run(CommonDatabase db, VocabularyCancelCheck cancelled);
}
