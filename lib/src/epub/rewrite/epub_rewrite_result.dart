import 'package:niman/src/epub/edit/epub_edit_refusal.dart';

/// Why a book was not written again.
enum EpubRewriteProblem {
  /// The book's text has changes that are not in the book yet.
  unsavedChanges,

  /// The book may not be edited, or cannot be written back safely.
  refused,

  /// The book changed on disk in the meantime.
  changedOnDisk,

  /// The book's contents list is in a file that is not well-formed: a reader
  /// makes what it can of it, but it cannot be edited in place.
  contentsDamaged,

  /// The new book did not check out against the old, or does not say what it
  /// was to say.
  unverified,

  /// The file is read-only, or could not be written: no room, no permission.
  unwritable,

  /// Something not listed; it is in the log.
  unexpected,
}

/// What writing a change into a book came to.
sealed class EpubRewriteResult {
  const new();
}

/// The book has the change.
final class EpubRewritten extends EpubRewriteResult {
  /// Written; [trashed] says whether the book as it was is in the trash.
  const new({required this.trashed});

  /// Whether the book as it was is in the trash.
  final bool trashed;
}

/// The book is as it was.
final class EpubNotRewritten extends EpubRewriteResult {
  /// Not written for [problem]; [refusal] is why the book may not be edited,
  /// when it was [EpubRewriteProblem.refused], and [detail] is for the log.
  const new(this.problem, {this.refusal, this.detail = ''});

  /// Why.
  final EpubRewriteProblem problem;

  /// Why the book may not be edited.
  final EpubEditRefusal? refusal;

  /// What exactly.
  final String detail;

  @override
  String toString() => 'EpubNotRewritten(${problem.name}): $detail';
}
