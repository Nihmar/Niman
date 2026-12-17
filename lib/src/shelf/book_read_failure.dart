/// What a read of a book file can say besides its details (#1522).
///
/// Details with nothing in them are no failure: a PDF that wants a password
/// is a file read that has none to give.
library;

/// A file that was not read.
sealed class BookReadFailure implements Exception {
  /// A failure for [why], which is for the log.
  const new(this.why);

  /// What went wrong.
  final String why;

  @override
  String toString() => 'BookReadFailure($why)';
}

/// A file that cannot be read now but may be later: another program holds it,
/// it is not all there yet, the read could not start. Nothing is recorded of
/// it and it is tried again.
final class BookBusy extends BookReadFailure {
  /// A file busy for [why].
  const new(super.why);
}

/// A file that cannot be read at all as it is: not what its name says,
/// damaged, refused. It is recorded as failed and not tried again until it
/// changes.
final class BookUnreadable extends BookReadFailure {
  /// A file unreadable for [why].
  const new(super.why);
}
