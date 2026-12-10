/// Adding a book or a comic opened from outside any library to the library
/// that is open (#281, #1420): what gives it annotations, marks and links to a
/// place, which one outside a library cannot have.
///
/// It asks the folder the file goes in (the library's own folder picker, on
/// the attachments folder to start with), copies the file there under its
/// name, writes the place the book was left at into the library's
/// `reading.json` — so it opens where it was being read, and, for a comic,
/// as it was chosen to be read — and, once the outside screen is closed, opens
/// it in the library's pane. The library
/// finds the new file as it finds any file put in its folders.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/comic/comic_choice_store.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/core/settings/library_settings.dart'
    show defaultAttachmentsFolder;
import 'package:niman/src/library/book_into_library.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/reading/outside_place.dart';
import 'package:niman/src/reading/reading_positions.dart';
import 'package:niman/src/ui/library_folder_tile.dart';
import 'package:niman/src/ui/outside_book.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:path/path.dart' as p;

/// Copies a book into a library folder: [addBookToLibrary], or a test's own.
typedef BookCopier = Future<BookAdded> Function({
  required String libraryRoot,
  required String folder,
  required String source,
  required String fileName,
});

/// The adding of outside books to one library.
final class OutsideBookAdd {
  /// Adds into the library [root] gives (null: none is open), starting the
  /// question on the folder [defaultFolder] gives and asking it through
  /// [pickFolder]; [open] opens a book by its library-relative path, and
  /// [wrote] tells the library's index of the file copied in.
  const new({
    required this.root,
    required this.defaultFolder,
    required this.pickFolder,
    required this.open,
    this.wrote,
    this.copy = addBookToLibrary,
  });

  /// Adds into [session]'s library, whose picker asks the folder, and starts
  /// on its attachments folder: where the library puts the files it is
  /// handed that are not notes.
  new forSession(LibrarySession session, {required void Function(String) open})
    : this(
        root: () => session.root,
        defaultFolder: () async =>
            await session.ops?.attachmentsFolder ?? defaultAttachmentsFolder,
        pickFolder: (context, current) => pickLibraryFolder(
          context,
          session,
          current: current,
          title: AppStrings.convertInto,
        ),
        open: open,
        wrote: (root, path) => session.wrote(root: root, files: [path]),
      );

  /// The open library's absolute path, or null.
  final String? Function() root;

  /// The folder the question starts on, library-relative.
  final Future<String> Function() defaultFolder;

  /// Asks for a folder, from the library-relative `current`; null when
  /// dismissed.
  final Future<String?> Function(BuildContext context, String current)
  pickFolder;

  /// Opens the book at a library-relative path.
  final void Function(String path) open;

  /// Tells the index of the library at the given root of the book copied
  /// in, by absolute path: it is copied behind the ops' back, and the
  /// watcher alone may not see it (Android's shared storage), which left it
  /// out of the tree until a re-index. Told of a book found already in the
  /// library too: the first copy may have been missed, and the book would
  /// stay out of the tree (#1431); a book the index has costs it one stat.
  /// Null tells nothing.
  final Future<void> Function(String root, String path)? wrote;

  /// What copies the file.
  final BookCopier copy;

  static const AppLogger _log = AppLogger(name: 'outside-book');

  /// Adds [book] to the library: an [AddOutsideBook]. Answers what opens it
  /// once the outside screen is closed; null when the question is dismissed
  /// or the copy fails, which is said on a snackbar.
  Future<VoidCallback?> add(
    BuildContext context,
    OutsideBookRequest book,
    OutsidePlace? place,
  ) async {
    final messenger = ScaffoldMessenger.maybeOf(context);
    final libraryRoot = root();
    if (libraryRoot == null) return null;
    final start = await defaultFolder();
    if (!context.mounted) return null;
    final folder = await pickFolder(context, start);
    if (folder == null || root() != libraryRoot) return null;
    final fileName = bookFileName(book.path, book.name);
    final BookAdded added;
    try {
      added = await copy(
        libraryRoot: libraryRoot,
        folder: folder,
        source: book.path,
        fileName: fileName,
      );
    } on Object catch (error) {
      _log.warning('could not add $fileName to the library: $error');
      messenger
        ?..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            key: const Key('outside-book-add-failed'),
            content: Text(AppStrings.addBookFailed(fileName)),
          ),
        );
      return null;
    }
    _log.info(
      added.reused
          ? 'added $fileName: already in the library at ${added.path}'
          : 'added $fileName to the library at ${added.path}',
    );
    await wrote?.call(
      libraryRoot,
      p.joinAll([libraryRoot, ...added.path.split('/')]),
    );
    await _carryPlace(libraryRoot, added.path, place);
    return () {
      if (root() == libraryRoot) open(added.path);
    };
  }

  /// Writes where the book was left outside the library as its place in the
  /// library, read now: the reader has had the folder question to rest in,
  /// so what the pane keeps as they move is on the device by now. A comic
  /// takes the choice made for it too. What cannot be carried costs the place
  /// or the choice, not the book.
  Future<void> _carryPlace(
    String libraryRoot,
    String path,
    OutsidePlace? place,
  ) async {
    if (place == null) return;
    try {
      final positions = ReadingPositions(libraryRoot);
      final location = await place.store.read(place.key);
      if (location != null) await positions.write(path, location);
      // Only a comic has a choice to carry.
      final Object store = place.store;
      if (store is! ComicChoiceStore) return;
      final choice = await store.comicChoice(place.key);
      if (!choice.isEmpty) await positions.setComicChoice(path, choice);
    } on Object catch (error) {
      _log.warning('the place of $path was not carried: $error');
    }
  }
}
