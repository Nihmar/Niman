/// What the library keeps about a file by its path, when the file gives way to
/// an identical one (#1582), or a book to the same book in another file.
library;

import 'dart:convert';

import 'package:niman/src/core/library_state_file.dart';
import 'package:niman/src/epub/draft/epub_drafts.dart';
import 'package:niman/src/opds/download/book_origin.dart';
import 'package:niman/src/opds/download/book_origins.dart';
import 'package:niman/src/reading/reading_positions.dart';
import 'package:niman/src/reading/reading_progress.dart';
import 'package:niman/src/shelf/book_kind.dart';

/// The records of one copy as they were, and which of them the file kept took.
typedef CarriedRecords = ({
  String copy,
  Object? reading,
  bool readingCarried,
  BookOrigin? origin,
  bool originCarried,
  int? draftCarried,
});

/// Carries where a book was left, where it came from and its unsaved changes
/// from a copy to the file kept, as a rename would, when that one has none of
/// its own: else its own stand.
///
/// The review states are of notes alone, and the bookmarks are in the notes
/// about the book, whose links are rewritten.
final class MergedRecords {
  /// The records of the library at [root].
  const new({required this.root, this.drafts = const EpubDrafts.device()});

  /// The library's absolute path.
  final String root;

  /// The unsaved changes to the books, on this device.
  final EpubDrafts drafts;

  /// Carries the records of [copy] to [kept], before the copy goes: once it is
  /// gone the library forgets them. With the two not the [same] content, a
  /// place goes only to a book of the same kind: one in an EPUB says nothing
  /// of a PDF; and the unsaved changes stay ([hasDraft]).
  Future<CarriedRecords> carry(
    String copy,
    String kept, {
    bool same = true,
  }) async {
    final places = ReadingPositions(root);
    final held = await LibraryStateFile(
      root,
      ReadingPositions.filePath,
    ).read([copy, kept]);
    final reading = held[copy];
    final carriesReading =
        reading != null &&
        held[kept] == null &&
        (same || BookKind.of(copy) == BookKind.of(kept));
    if (carriesReading) {
      await places.moved(copy, kept);
      ReadingProgress.written.value++;
    }

    final origins = BookOrigins(root);
    final origin = await origins.originOf(copy);
    final carriesOrigin =
        origin != null && await origins.originOf(kept) == null;
    if (carriesOrigin) await origins.moved(copy, kept);

    int? draft;
    if (same && await hasDraft(copy) && await drafts.read(root, kept) == null) {
      await drafts.moved(root, copy, kept);
      draft = drafts.revisionOf(root, kept);
    }
    return (
      copy: copy,
      reading: reading,
      readingCarried: carriesReading,
      origin: origin,
      originCarried: carriesOrigin,
      draftCarried: draft,
    );
  }

  /// Whether the book at [path] has changes that are not saved.
  Future<bool> hasDraft(String path) async =>
      BookKind.of(path) == BookKind.epub &&
      await drafts.read(root, path) != null;

  /// Gives the copy its records back; [kept] loses what it took, unless it has
  /// changed since.
  Future<void> giveBack(CarriedRecords records, String kept) async {
    final (
      :copy,
      :reading,
      :readingCarried,
      :origin,
      :originCarried,
      :draftCarried,
    ) = records;
    if (reading != null) {
      await LibraryStateFile(
        root,
        ReadingPositions.filePath,
      ).update(_returned(copy, reading, readingCarried ? kept : null));
      ReadingProgress.written.value++;
    }
    if (origin != null) {
      final origins = BookOrigins(root);
      if (originCarried && await origins.originOf(kept) == origin) {
        await origins.moved(kept, copy);
      } else if (await origins.originOf(copy) == null) {
        await origins.record(copy, origin);
      }
    }
    if (draftCarried != null && drafts.revisionOf(root, kept) == draftCarried) {
      await drafts.moved(root, kept, copy);
    }
  }

  // Static, so that what the isolate is given holds plain values alone.
  static StateChange _returned(String copy, Object entry, String? from) =>
      (entries) {
        if (from != null && jsonEncode(entries[from]) == jsonEncode(entry)) {
          entries.remove(from);
        }
        entries[copy] ??= entry;
        return true;
      };
}
