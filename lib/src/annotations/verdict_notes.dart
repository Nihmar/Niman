/// A file's rating, finished day and review, read from and written to its
/// companion note (#1524).
///
/// The note is found and made as annotating does (`CompanionNotes`): the
/// first companion in path order, and a new one in the annotations folder
/// when the file has none and something is written. Reading never makes one.
/// Each part is written alone: the rating and the day are lines of the
/// frontmatter (`edit.dart`), the review is the body's first block
/// (`review_block.dart`), and everything else in the note is left as it was.
///
/// The open editors save their notes first, for one holding the companion not
/// to write its copy back over a change made here: that is the caller's.
library;

import 'package:niman/src/annotations/companion_notes.dart';
import 'package:niman/src/annotations/file_verdict.dart';
import 'package:niman/src/annotations/review_block.dart';
import 'package:niman/src/core/run_apart.dart';
import 'package:niman/src/frontmatter/edit.dart';
import 'package:niman/src/markdown/note_load.dart';

/// The verdicts of the open library's files.
final class VerdictNotes {
  /// Verdicts kept in [companions]' notes; a note made goes in [folder],
  /// named after its file and [suffix].
  const new({
    required this.companions,
    required this.folder,
    required this.suffix,
  });

  /// Finds, makes and writes the companions.
  final CompanionNotes companions;

  /// The folder a new companion is made in, as `CompanionNotes.write` takes
  /// it.
  final String folder;

  /// What a new companion's name ends in, after the file's.
  final String suffix;

  /// These with every file's companion looked up once, for a run of writes to
  /// many files (`CompanionNotes.lookedUp`).
  Future<VerdictNotes> lookedUp() async => VerdictNotes(
    companions: await companions.lookedUp(),
    folder: folder,
    suffix: suffix,
  );

  /// What the companion of the file at library-relative [path] says of it;
  /// [FileVerdict.none] when it has none.
  Future<FileVerdict> read(String path) async {
    final notes = await companions.of(path);
    return notes.isEmpty ? FileVerdict.none : await readIn(notes.first);
  }

  /// What the companion note at [note], library-relative, says: for a caller
  /// that has the file's companions already (`CompanionNotes.of`).
  Future<FileVerdict> readIn(String note) async {
    final text = normalizedLineEndings(await companions.ops.readNote(note));
    return await runApart(() => FileVerdict.parse(text));
  }

  /// Rates the file at [path] [rating] stars, 1 to 5, or takes its rating
  /// away when null. Resolves to the companion written, or null when there
  /// is none and none was made.
  Future<String?> setRating(String path, int? rating) {
    if (rating != null &&
        (rating < FileVerdict.minRating || rating > FileVerdict.maxRating)) {
      throw RangeError.range(
        rating,
        FileVerdict.minRating,
        FileVerdict.maxRating,
        'rating',
      );
    }
    return _setKey(path, FileVerdict.ratingKey, rating?.toString());
  }

  /// Gives the file at [path] [day] as the day it was read, or takes the day
  /// away when null. Resolves as [setRating] does.
  Future<String?> setFinished(String path, DateTime? day) => _setKey(
    path,
    FileVerdict.finishedKey,
    day == null ? null : FileVerdict.dayText(day),
  );

  /// Gives the day the file at [path] was read as [day] when it has none,
  /// and leaves the one it has: a value that does not read counts as none.
  /// Says whether it wrote.
  Future<bool> finishIfUnset(String path, DateTime day) async {
    final text = FileVerdict.dayText(day);
    var wrote = false;
    await companions.edit(
      path,
      change: (note) async {
        if ((await runApart(() => FileVerdict.parse(note))).isRead) {
          wrote = false;
          return note;
        }
        wrote = true;
        return await runApart(
          () => setFrontmatterKey(note, FileVerdict.finishedKey, text),
        );
      },
      create: (head) {
        wrote = true;
        return setFrontmatterKey(head, FileVerdict.finishedKey, text);
      },
      folder: folder,
      suffix: suffix,
    );
    return wrote;
  }

  /// Writes [review] as the first block of the companion of the file at
  /// [path], in place of the one it has; an empty one takes it away. Resolves
  /// as [setRating] does.
  Future<String?> setReview(String path, String review) => companions.edit(
    path,
    change: (note) => runApart(() => withReview(note, review)),
    create: (head) {
      final made = withReview(head, review);
      return made == head ? null : made;
    },
    folder: folder,
    suffix: suffix,
  );

  Future<String?> _setKey(String path, String key, String? value) =>
      companions.edit(
        path,
        change: (note) => runApart(
          () => value == null
              ? removeFrontmatterKey(note, key)
              : setFrontmatterKey(note, key, value),
        ),
        create: (head) =>
            value == null ? null : setFrontmatterKey(head, key, value),
        folder: folder,
        suffix: suffix,
      );
}
