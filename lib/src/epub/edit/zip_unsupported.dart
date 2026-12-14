/// Why a zip cannot be written back as it is.
enum ZipProblem {
  /// Not a zip at all: no end-of-directory record where a zip has it.
  notAZip,

  /// The directory and the records do not agree, or run past the file.
  damaged,

  /// Zip64: a size, an offset or a count too big for the classic fields.
  zip64,

  /// A zip in several pieces.
  multiDisk,

  /// An entry encrypted by the zip itself (not the book's own encryption).
  encrypted,

  /// Two entries with the same name: a reader and a writer could pick
  /// different ones.
  duplicateName,

  /// Bytes before the first record (a self-extractor's stub, say): every
  /// offset in the file counts from somewhere else.
  prefixed,

  /// The directory, or an entry asked for, is too big to hold.
  tooLarge,

  /// An entry stored in a way this writer does not read (neither stored nor
  /// deflated).
  method,
}

/// A zip this writer will not touch, and why. [detail] is for the log.
final class ZipUnsupported implements Exception {
  /// Refuses a zip for [problem].
  const new(this.problem, this.detail);

  /// Why.
  final ZipProblem problem;

  /// What exactly.
  final String detail;

  @override
  String toString() => 'ZipUnsupported(${problem.name}): $detail';
}

/// A replacement named an entry the zip does not hold, or one that cannot
/// be replaced (`mimetype`, a folder).
final class ZipEntryNotReplaceable implements Exception {
  /// [name] cannot be replaced, for [reason].
  const new(this.name, this.reason);

  /// The entry's name, as given.
  final String name;

  /// Why.
  final String reason;

  @override
  String toString() => 'ZipEntryNotReplaceable("$name"): $reason';
}
