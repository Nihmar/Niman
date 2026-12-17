/// A comic archive, read in the note pane (#1420).
///
/// The archive is read by an isolate of its own (`ComicSession`), and its
/// pages are drawn as pictures, decoded at the size they are seen at: a page
/// at a time, turned by a tap on the screen's sides, a swipe or a key, or as
/// one long column scrolled like a note. How it reads — pages or stream, the
/// axis, the direction, spreads — is the library's look for its comics
/// (`ComicLooks`) under what the comic says of itself and what the reader
/// chose for it. It opens where it was left ([ReadingPositions]), or where
/// the link it was opened by points (`BookLocation.fromFragment`), and can be
/// read over the whole screen as a book can (#621). A page, or an area drawn
/// on it, is annotated in a library (`ComicAnnotating`), and the places that
/// were are marked.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/annotations/annotation.dart';
import 'package:niman/src/annotations/annotation_mark_source.dart';
import 'package:niman/src/comic/comic_source.dart';
import 'package:niman/src/core/settings/library_settings.dart' show LinkType;
import 'package:niman/src/editor/note_column.dart';
import 'package:niman/src/reading/outside_place.dart';
import 'package:niman/src/reading/reading_positions.dart';
import 'package:niman/src/reading/reading_tracker.dart';
import 'package:niman/src/ui/comic_look_target.dart';
import 'package:niman/src/ui/comic_pane_state.dart';
import 'package:niman/src/ui/file_tree_context.dart';
import 'package:niman/src/ui/full_screen.dart';
import 'package:niman/src/ui/ocr/ocr_file_actions.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

export 'package:niman/src/ui/comic_pane_state.dart' show ComicPaneState;

/// The folder of the app's cache the comics' pages are kept under.
Future<String> comicCacheDir() async =>
    p.join((await getApplicationCacheDirectory()).path, 'comic');

/// Opens the comic a pane reads when it is not a file: a catalog's, whose
/// pages come one by one.
typedef ComicOpener = Future<ComicSource> Function();

/// The comic at [path], an absolute path, read in the note pane; or, with
/// no file, the comic [opener] opens, called [name].
final class ComicPane extends StatefulWidget {
  /// Reads the comic at [path]; or the one [opener] opens, with a [name] to
  /// show for it, a comic that is no file of the device's (a catalog's pages
  /// one by one): it has no path for the system, for a link or for a note to
  /// point at, and the controls that would act on one are greyed, as they
  /// are for a comic outside any library.
  const new({
    this.path,
    this.opener,
    this.name,
    this.launcher = const OsLauncher(),
    this.column = const NoteColumn(),
    this.cacheDir = comicCacheDir,
    this.onEditLook,
    this.positions,
    this.outside,
    this.anchor,
    this.reloadToken = 0,
    this.linkType = LinkType.wikilink,
    this.onAnnotate,
    this.marks,
    this.ocr,
    this.fullScreen,
    super.key,
  }) : assert(
         (path != null) != (opener != null),
         'a comic is a file or is opened, not both',
       ),
       assert(path != null || name != null, 'a comic opened has a name');

  /// The comic's absolute path; null for a comic that is no file.
  final String? path;

  /// What opens the comic when it is no file.
  final ComicOpener? opener;

  /// What the comic is called, where it is not its file's name.
  final String? name;

  /// What names the comic on screen: [name], else its file's without the
  /// extension.
  String get title => name ?? p.basenameWithoutExtension(path!);

  /// The OS seam behind the button to the system's application.
  final OsLauncher launcher;

  /// The column a comic read as a stream is set in unless it has a width of
  /// its own (`ComicWidth`): the shell's note column, and a fresh library's
  /// where there is no library.
  final NoteColumn column;

  /// Where the comic's manifest and, for an archive that is costly to read
  /// from, its pages are kept: the app's cache, or a test's own folder.
  final Future<String> Function() cacheDir;

  /// Opens the sheet that sets how the comics look; null leaves its button
  /// on the row, disabled. It is handed the button's place on screen, for a
  /// pointer's menu to grow from, and the comic, whose own choices the sheet
  /// sets.
  final ComicLookRequest? onEditLook;

  /// Where the library keeps its reading positions, and the choice made for
  /// each comic; null keeps none, and the comic opens at its first page.
  final ReadingPositions? positions;

  /// Where a comic opened from outside any library keeps its place, on the
  /// device; null for a comic of a library. It is for the place and the
  /// choice alone: [positions] stays null there, and with it the links that
  /// point into a library.
  final OutsidePlace? outside;

  /// The fragment of the link the comic was opened by (#282), naming a page
  /// of it: `page=12`. It wins over where the comic was left.
  final String? anchor;

  /// Bumped when the same link is followed again, so the comic goes back to
  /// its page.
  final int reloadToken;

  /// How the library writes links, for the one to the page being read.
  final LinkType linkType;

  /// Annotates a page of the comic, or an area of it, in its companion note
  /// (#284); null offers no annotating.
  final void Function(Annotation annotation)? onAnnotate;

  /// Where the library's files were annotated (#285): the comic's pages and
  /// areas that were are marked; null marks nothing.
  final AnnotationMarkSource? marks;

  /// Whether text recognition is offered (#1479): its presence is what
  /// says so, the comic reads a page or an area with the app's own engine.
  final OcrFileActions? ocr;

  /// What holds the screen (#621): a comic's pane, over the shell with the
  /// system's bars or without them, or null. The shell holds it, to take the
  /// window there and to leave on Back; null offers no full screen, and a
  /// tap on the middle of the page only shows and hides the row, in place.
  final ValueNotifier<BookScreen?>? fullScreen;

  /// Follows the reader through the comic: in [outside] when it is given,
  /// else in the library's [positions].
  ReadingTracker readingTracker() => switch ((outside, path)) {
    (final place?, _) => ReadingTracker.keyed(place.store, place.key),
    (null, final path?) => ReadingTracker(positions, path),
    (null, null) => ReadingTracker.keyed(null, null),
  };

  @override
  State<ComicPane> createState() => ComicPaneState();
}
