/// A vocabulary question being answered (#1503, #1504).
library;

/// A question being answered: its [result], and a way to drop it.
final class VocabularyJob<T> {
  /// A job whose answer comes from [result]; [_onCancel] stops the work.
  new(this.result, {this._onCancel});

  /// A job already answered.
  new done(T value) : result = Future<T>.value(value), _onCancel = null;

  /// The answer; fails with a `VocabularyCancelled` when the job was
  /// cancelled before it was answered.
  final Future<T> result;

  final void Function()? _onCancel;

  /// Drops the question: [result] fails at once, and the work stops as soon
  /// as it can.
  void cancel() => _onCancel?.call();
}
