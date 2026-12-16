import 'package:niman/src/epub/edit/epub_edit_refusal.dart';

/// A save of a book that did not happen; the book on disk is as it was and
/// no temp file is left beside it. [detail] is for the log.
sealed class EpubSaveFailure implements Exception {
  const new(this.detail);

  /// What exactly.
  final String detail;
}

/// The book may not be edited ([reason]), or its zip cannot be written back
/// safely.
final class EpubEditRefused extends EpubSaveFailure {
  /// Refuses for [reason].
  const new(this.reason, super.detail);

  /// Why.
  final EpubEditRefusal reason;

  @override
  String toString() => 'EpubEditRefused(${reason.name}): $detail';
}

/// The file at the book's path is not the one that was opened: a sync or
/// another program replaced it since.
final class EpubChangedOnDisk extends EpubSaveFailure {
  /// The book at [path] changed.
  const new(String path) : super('"$path" is not the file that was opened');

  @override
  String toString() => 'EpubChangedOnDisk: $detail';
}

/// The new file was written and did not check out: it is not the old book
/// with the changes and nothing else.
final class EpubSaveUnverified extends EpubSaveFailure {
  /// The written file failed its check, for [detail].
  const new(super.detail);

  @override
  String toString() => 'EpubSaveUnverified: $detail';
}
