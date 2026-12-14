/// What a vocabulary job fails with when it was cancelled (#1503, #1504).
library;

/// A job that was cancelled before it had an answer.
final class VocabularyCancelled implements Exception {
  /// A cancelled job.
  const new();

  @override
  String toString() => 'The vocabulary question was cancelled';
}
