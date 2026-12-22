import 'package:niman/src/epub/edit/epub_edit_refusal.dart';

/// Why a cover was not set.
enum EpubCoverProblem {
  /// The book's text has changes that are not in the book yet.
  unsavedChanges,

  /// The book may not be edited, or cannot be written back safely.
  refused,

  /// The book changed on disk while its cover was being set.
  changedOnDisk,

  /// The new book did not check out against the old.
  unverified,

  /// The file is read-only, or could not be written: no room, no permission.
  unwritable,

  /// Something not listed; it is in the log.
  unexpected,
}

/// What setting a cover came to.
sealed class EpubCoverResult {
  const new();
}

/// The book has the cover.
final class EpubCoverSet extends EpubCoverResult {
  /// Set; [trashed] says whether the book as it was is in the trash.
  const new({required this.trashed});

  /// Whether the book as it was is in the trash.
  final bool trashed;
}

/// The book is as it was.
final class EpubCoverFailed extends EpubCoverResult {
  /// Failed for [problem]; [refusal] is why the book may not be edited, when
  /// it was [EpubCoverProblem.refused], and [detail] is for the log.
  const new(this.problem, {this.refusal, this.detail = ''});

  /// Why.
  final EpubCoverProblem problem;

  /// Why the book may not be edited.
  final EpubEditRefusal? refusal;

  /// What exactly.
  final String detail;

  @override
  String toString() => 'EpubCoverFailed(${problem.name}): $detail';
}
