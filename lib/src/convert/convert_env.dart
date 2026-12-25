/// What the steps of a run need from the app (#1548), handed over once: the
/// library, the settings read before the run, and the few things only the UI
/// isolate can do. Nothing here is a screen.
library;

import 'dart:typed_data';

import 'package:niman/src/convert/note_file_builder.dart';
import 'package:niman/src/core/settings/library_settings.dart' show LinkType;
import 'package:niman/src/export/export_files.dart';
import 'package:niman/src/import/book/book_plan.dart';

/// The app, as a run sees it.
final class ConvertEnv {
  /// A run in the library at [root].
  const new({
    required this.root,
    required this.libraryName,
    required this.language,
    required this.words,
    required this.builder,
    required this.engine,
    required this.attachments,
    required this.linkType,
    required this.readNote,
    required this.readNoteBytes,
    required this.wrote,
    required this.indexMade,
    required this.saveFile,
    required this.startFolder,
    this.outsideFolder,
    this.book,
  });

  /// The library's root, absolute.
  final String root;

  /// What the library is called, for the folder or zip it becomes.
  final String libraryName;

  /// The language of a page's text.
  final String language;

  /// The words a book's or page's notes are written with.
  final BookWords words;

  /// Makes a single note a file.
  final NoteFileBuilder builder;

  /// The print engine of a desktop; null where the system WebView prints, or
  /// where nothing is printed.
  final String? engine;

  /// The library's attachments folder, library-relative.
  final String attachments;

  /// How a converted page's links are written.
  final LinkType linkType;

  /// Reads the note at a library-relative path, as it stands.
  final Future<String> Function(String path) readNote;

  /// Reads the note's bytes.
  final Future<Uint8List> Function(String path) readNoteBytes;

  /// Tells the index of files written in the library, absolute paths.
  final Future<void> Function(List<String> files) wrote;

  /// Tells the index of what a book's or page's conversion made.
  final Future<void> Function({
    required String made,
    required bool note,
    String? attachments,
  })
  indexMade;

  /// Saves one file where the user picks.
  final SaveExportFile saveFile;

  /// Where the system's dialogs open, or null.
  final String? startFolder;

  /// The place outside the app that was picked for the run's loose files and
  /// zips; null when nothing goes there.
  final String? outsideFolder;

  /// The book the run's one note is, when it is the Manuscript of a project
  /// (#1594): converted in the note's place, as the note at its `at`.
  final ConvertBook? book;
}

/// A book converted in the place of the note at `note`: `text`, whose links are
/// written against the note at `at`, which names the file too.
typedef ConvertBook = ({String note, String at, String text});
