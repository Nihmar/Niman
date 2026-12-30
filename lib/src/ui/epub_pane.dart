/// An EPUB, read in the note pane (#280).
///
/// The book is read into Markdown off the UI isolate ([openEpub]) and drawn
/// by the note's own read view, in the note column, with a look of its own:
/// the library's theme, brightness, face and text size for its books
/// ([EpubLooks]), set from the Aa button on the row below. Its pictures
/// come from the app's cache, its own links jump within it, and its table
/// of contents is a button on that row too. It opens where it was left
/// ([ReadingPositions]), or where the link it was opened by points
/// ([BookLocation.fromFragment]). Its paragraphs are annotated in a
/// companion note (#284), and marked where they were (#285). It can be
/// read over the whole screen (#621). Its text zooms as a note's does, by
/// a pinch or the zoom keys, on the books' size (`EpubTextZoom`).
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/annotations/annotation.dart';
import 'package:niman/src/annotations/annotation_mark_source.dart';
import 'package:niman/src/core/settings/library_settings.dart' show LinkType;
import 'package:niman/src/editor/note_column.dart';
import 'package:niman/src/epub/draft/epub_drafts.dart';
import 'package:niman/src/epub/editing/epub_edit_saver.dart';
import 'package:niman/src/epub/epub_book_looks.dart';
import 'package:niman/src/epub/epub_cache_dir.dart';
import 'package:niman/src/epub/epub_document.dart';
import 'package:niman/src/epub/epub_looks.dart';
import 'package:niman/src/epub/epub_progress.dart';
import 'package:niman/src/reading/book_location.dart';
import 'package:niman/src/reading/outside_place.dart';
import 'package:niman/src/reading/reading_positions.dart';
import 'package:niman/src/reading/reading_tracker.dart';
import 'package:niman/src/spellcheck/editor_spell_check.dart';
import 'package:niman/src/ui/epub_look_target.dart';
import 'package:niman/src/ui/epub_pane_state.dart';
import 'package:niman/src/ui/epub_read_aloud_engine.dart';
import 'package:niman/src/ui/file_tree_context.dart';
import 'package:niman/src/ui/full_screen.dart';
import 'package:niman/src/ui/shelf/rewrite/open_book_rewrite.dart';

export 'package:niman/src/epub/epub_cache_dir.dart' show epubCacheDir;
export 'package:niman/src/ui/epub_pane_state.dart' show EpubPaneState;

/// The EPUB at [path], an absolute path, read in the note pane.
final class EpubPane extends StatefulWidget {
  /// Reads the book at [path].
  const new({
    required this.path,
    this.launcher = const OsLauncher(),
    this.column = NoteColumn.off,
    this.cacheDir = epubCacheDir,
    this.onEditLook,
    this.onTextScale,
    this.onProgressView,
    this.positions,
    this.outside,
    this.anchor,
    this.find,
    this.reloadToken = 0,
    this.linkType = LinkType.wikilink,
    this.onAnnotate,
    this.onConvert,
    this.onRewrite,
    this.marks,
    this.fullScreen,
    this.readAloud,
    this.spellCheck,
    this.drafts = const EpubDrafts.device(),
    this.looks = const EpubBookLooks.device(),
    this.saveSeams,
    this.fileChanges,
    super.key,
  });

  /// The book's absolute path.
  final String path;

  /// The OS seam behind the button to the system's application.
  final OsLauncher launcher;

  /// The shell's note column, which the book is set in like a note.
  final NoteColumn column;

  /// Where the books' pictures are extracted: the app's cache, or a test's
  /// own folder.
  final Future<String> Function() cacheDir;

  /// Opens the sheet that sets how the books look; null leaves its button
  /// on the row, disabled. It is handed the button's place on screen, for
  /// a pointer's menu to grow from.
  final EpubLookRequest? onEditLook;

  /// Keeps the books' text size a pinch or a zoom key reached (#538), the
  /// size the look sheet sets; null leaves the text unzoomed by either.
  final ValueChanged<double>? onTextScale;

  /// Keeps the view a tap on the progress line moved to (#1275); null
  /// leaves the line on the view it shows.
  final ValueChanged<EpubProgressView>? onProgressView;

  /// Where the library keeps its reading positions; null keeps none, and
  /// the book opens at its start.
  final ReadingPositions? positions;

  /// Where a book opened from outside any library keeps its place, on the
  /// device; null for a book of a library. It is for the place alone:
  /// [positions] stays null there, and with it the links, marks and
  /// annotations that point into a library.
  final OutsidePlace? outside;

  /// The fragment of the link the book was opened by (#282), naming a place
  /// in it: `chapter=OEBPS/ch5.xhtml&line=12`. It wins over where the book
  /// was left.
  final String? anchor;

  /// The words a hit of the library search found at [anchor] (#1510): the find
  /// bar opens on the first, and the first hit at or after the place is the
  /// current one. Taken once for each list handed.
  final List<String>? find;

  /// Bumped when the same link is followed again, so the book goes back to
  /// its place.
  final int reloadToken;

  /// How the library writes links, for the one to the place being read.
  final LinkType linkType;

  /// Annotates a paragraph of the book in its companion note (#284); null
  /// offers no annotating.
  final void Function(Annotation annotation)? onAnnotate;

  /// Converts the book into notes (#1138); offered once it is read.
  final VoidCallback? onConvert;

  /// Edits the book's details or sets its cover (#1538); null offers neither.
  final ValueChanged<BookRewrite>? onRewrite;

  /// Where the library's files were annotated (#285): the paragraphs a
  /// companion note points at are marked, and a tap opens the note. Null
  /// marks nothing.
  final AnnotationMarkSource? marks;

  /// What holds the screen (#621): a book's pane, over the shell with the
  /// system's bars or without them, or null. The shell holds it, to take the
  /// window there and to leave on Back; null offers no full screen, and a
  /// tap on the text only shows and hides the row, in place.
  final ValueNotifier<BookScreen?>? fullScreen;

  /// The engine the book is read aloud with (#1276); null for the
  /// platform's, which only Android has for now — elsewhere there is no
  /// control to read aloud.
  final ReadAloudEngine? readAloud;

  /// The app's spelling, for the editor of the book's text (#1535); null
  /// checks nothing.
  final EditorSpellCheck? spellCheck;

  /// Where the changes made to the book and not saved are kept, on this
  /// device (#1535).
  final EpubDrafts drafts;

  /// What the library gives a save of the book's text (#1535); null leaves
  /// Save of the editor greyed.
  final Future<EpubSaveSeams?> Function()? saveSeams;

  /// The library-relative paths of files changed from outside the app — a
  /// sync — so a book that changed is read again (#1535); null follows none.
  final Stream<Set<String>>? fileChanges;

  /// Follows the reader through the book: in [outside] when it is given,
  /// else in the library's [positions].
  ReadingTracker readingTracker() => switch (outside) {
    final place? => ReadingTracker.keyed(place.store, place.key),
    null => ReadingTracker(positions, path),
  };

  /// Where the looks of single books are kept.
  final EpubBookLooks looks;

  /// The key the book's own look is kept under; null for a book that is
  /// nowhere its place would be kept either.
  String? get lookKey => switch ((outside, positions, positions?.keyOf(path))) {
    (final place?, _, _) => place.key,
    (_, final positions?, final key?) => EpubBookLooks.keyOf(
      positions.root,
      key,
    ),
    _ => null,
  };

  @override
  State<EpubPane> createState() => EpubPaneState();
}
