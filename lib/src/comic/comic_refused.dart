/// A file that is not a comic this app can read (#1420).
library;

/// Why a file could not be read as a comic.
enum ComicRefusal {
  /// Not an archive of a format this reads, or one that is corrupt.
  notAComic,

  /// An archive without a page in it.
  noPages,

  /// Its pages are encrypted: there is nothing readable to show.
  protected,

  /// It holds more pages, or pages larger, than a comic can.
  tooLarge,
}

/// A file that is not a comic this app can read, and why. A
/// [FormatException], as the book reader's refusals are.
final class ComicRefused extends FormatException {
  /// Refuses a comic for [reason]; [detail] is for the log.
  const new(this.reason, String detail) : super(detail);

  /// Why.
  final ComicRefusal reason;

  /// What exactly, for the log.
  String get detail => message;

  @override
  String toString() => 'ComicRefused(${reason.name}): $message';
}
