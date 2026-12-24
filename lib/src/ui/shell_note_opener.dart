import 'package:flutter/widgets.dart';
import 'package:niman/src/core/frame_log.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/ui/shell_navigation.dart';
import 'package:niman/src/ui/shell_selection.dart';
import 'package:niman/src/ui/shell_shown_note.dart';
import 'package:niman/src/ui/shell_workspace.dart';
import 'package:niman/src/whiteboard/whiteboard_path.dart';

/// The one way the shell opens a note, whoever asks (#709, #710): a link,
/// a search, the journal, a note just made. A row of the tree has its own
/// ways beside it, in `ShellTreeOpen`.
final class ShellNoteOpener {
  /// Opens notes in [selection], and in a tab of [workspace] when one of
  /// their own is asked for.
  new({
    required this.selection,
    required this.workspace,
    required this.shown,
    required this.wide,
    required this.panesShowNotes,
  });

  /// What is selected: a note opened is.
  final ShellSelection selection;

  /// The panes and their tabs.
  final ShellWorkspace workspace;

  /// The note on screen, which the one opened takes the place of.
  final ShellShownNote shown;

  /// Whether the shell is the wide one.
  final bool Function() wide;

  /// Whether a note opened now would land in a pane the user can see.
  final bool Function() panesShowNotes;

  /// Shows the note at [path] (library-relative). It selects the note,
  /// keeps the tab it was opened from for the way back and, on a wide
  /// window, brings Files forward — the only slot a note shows in there —
  /// so a note opened from the Home, the Todo list or the search does not
  /// open out of sight behind it.
  ///
  /// [anchor] is a heading to land on, [caret] a template `{{cursor}}`
  /// offset (#53), [find] the words a search matched (#1045), [preview]
  /// opens the note in its preview (a template's `open` directive, #51).
  /// [followsLink] counts a link followed: a PDF or a book goes back to the
  /// link's place (#282). [newTab] gives it a tab of its own on a wide
  /// window; a phone's notes all stay open as it is. [fromJournal] is an
  /// entry the journal's flow opens: with the Journal the place on a wide
  /// window, it opens in the Journal, which stays the place; any other note
  /// ends that.
  void open(
    String path, {
    String? anchor,
    int? caret,
    List<String>? find,
    bool preview = false,
    bool followsLink = false,
    bool newTab = false,
    bool fromJournal = false,
  }) {
    // A note opened right now shows only its preview: the IME has no
    // target and must go before the transition, or its resize lands
    // mid-fade.
    if (shown.preview) FocusManager.instance.primaryFocus?.unfocus();
    final wide = this.wide();
    final nav = selection.nav;
    final inJournal = fromJournal && wide && nav.tab == ShellTab.journal;
    if (wide) nav.openedNote(path, inJournal: inJournal);
    selection.open(
      path,
      request: OpenRequest(anchor: anchor, caret: caret, find: find),
      preview: preview,
      followsLink: followsLink,
      bringFiles: wide && !panesShowNotes(),
    );
    // After the selection, which would otherwise take the note for one
    // reopened and read it twice.
    if (wide && (newTab || inJournal)) workspace.show(path, newTab: newTab);
  }

  /// Opens the note a step through the history goes to: in the Journal when
  /// it is one of the entries opened there.
  void fromHistory(String path) =>
      selection.nav.holdsEntry(path) ? entry(path) : fromSearch(path);

  /// Opens the entry the journal's flow asks for: in the Journal when it is
  /// the place on a wide window ([open]'s `fromJournal`).
  void entry(
    String path, {
    int? caret,
    bool newTab = false,
    bool followsLink = false,
  }) => open(
    path,
    caret: caret,
    newTab: newTab,
    followsLink: followsLink,
    fromJournal: true,
  );

  /// Opens the note a link leads to, at [anchor] when it names a heading.
  void fromLink(String path, [String? anchor]) {
    const AppLogger(name: 'links').debug(
      'shell open request: $path anchor=${anchor == null ? '-' : '"$anchor"'} '
      '(current tab ${selection.nav.tab.name})',
    );
    open(path, anchor: anchor, followsLink: true);
  }

  /// Opens a search result at [path]: phone — the note takes the screen,
  /// back returns to the search tab; wide — the rail flips to Files and the
  /// detail pane shows it alongside the tree (the search body would
  /// otherwise hide the selection).
  ///
  /// With the [terms] it matched (#1045) the note shows the first of them
  /// it holds, selected, with the find bar marking the rest. A book or a PDF
  /// opens at [anchor], the place of the hit (#1510), and a whiteboard on that
  /// card (#1614), again if it is on screen already.
  void fromSearch(String path, [List<String>? terms, String? anchor]) {
    open(
      path,
      anchor: anchor,
      find: terms,
      followsLink: anchor != null && isWhiteboardPath(path),
    );
    logNextFrame('shell', 'search result open first frame');
  }

  /// Opens a note a flow just filed (#51): preview per its template's
  /// `open` directive, caret per its `{{cursor}}`.
  void filed({
    required String path,
    required bool preview,
    required int? caret,
  }) => open(path, preview: preview, caret: caret);
}
