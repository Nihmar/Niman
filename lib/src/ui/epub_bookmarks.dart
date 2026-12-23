/// The bookmarks of the book a pane reads (#1573): which there are and which
/// is on screen, putting one where the reader is, and what the panel's list
/// does with them.
///
/// They are marks of the companion note, as a highlight is: read with the
/// others (`FileMarks`), placed with them (`EpubBlockMarksCache`), and written
/// through the same source.
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:niman/src/annotations/annotation.dart';
import 'package:niman/src/annotations/annotation_mark_source.dart';
import 'package:niman/src/annotations/bookmark_notes.dart';
import 'package:niman/src/annotations/bookmark_quote.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/epub/epub_document.dart';
import 'package:niman/src/epub/epub_marks.dart';
import 'package:niman/src/epub/epub_progress.dart';
import 'package:niman/src/markdown/drawn_text.dart';
import 'package:niman/src/reading/book_location.dart';
import 'package:niman/src/ui/bookmark_shortcut.dart';
import 'package:niman/src/ui/epub_pane.dart';
import 'package:niman/src/ui/epub_places.dart';
import 'package:niman/src/ui/file_marks.dart';
import 'package:niman/src/ui/name_dialog.dart';
import 'package:niman/src/ui/place_link_button.dart';
import 'package:niman/src/ui/reader_contents/reader_bookmarks.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:path/path.dart' as p;

/// The bookmarks of the book one pane reads.
final class EpubBookmarks extends ChangeNotifier implements ReaderBookmarks {
  /// The bookmarks of the book [pane] shows, whose places are [places] and
  /// whose marks are [marks], placed by [placed]. [goTo] shows a line of it,
  /// and [context] is one inside the pane, where its snack bars show.
  new({
    required this.pane,
    required this.places,
    required this.marks,
    required this.placed,
    required this.progress,
    required this.goTo,
    required this.context,
  });

  static const AppLogger _log = AppLogger(name: 'bookmarks');

  /// The pane, as it is now.
  final EpubPane Function() pane;

  /// The places of the book, as it is shown now.
  final EpubPlaces Function() places;

  /// The marks of the book; null while it has none to have.
  final FileMarks? Function() marks;

  /// Where the marks are in the text.
  final EpubBlockMarksCache placed;

  /// How far each line is into the book; null while it is read.
  final EpubProgress? Function() progress;

  /// Shows a line of the book.
  final ValueChanged<int> goTo;

  /// A context inside the pane.
  final BuildContext? Function() context;

  EpubDocument? _document;
  List<EpubBookmark> _found = const [];
  bool _busy = false;
  bool _following = false;
  bool _disposed = false;

  @override
  List<ReaderBookmark> get rows => _rows;
  List<ReaderBookmark> _rows = const [];

  @override
  ValueListenable<int> get current => _current;
  final ValueNotifier<int> _current = ValueNotifier<int>(-1);

  /// Whether a bookmark is on screen: what the button says.
  bool get here => _current.value != -1;

  /// Whether books have bookmarks here: not in a library that does not
  /// annotate. A book from outside one is offered them, greyed, and why.
  bool get offered => pane().marks != null || _outside;

  /// Why there are none for this book; null when there can be.
  String? get reason => _outside ? AppStrings.bookmarkNeedsLibrary : null;

  /// Whether one can be put, or taken away, now.
  bool get ready => marks() != null && places().document != null;

  bool get _outside {
    final of = pane();
    return of.positions?.keyOf(of.path) == null;
  }

  /// The lines bookmarked, for the page's ribbons; null for a book that has
  /// no bookmarks to have.
  Set<int>? get lines => marks() == null || places().document == null
      ? null
      : {for (final bookmark in _read(places().document!)) bookmark.line};

  /// The key's binding while the pane reads a book that can be bookmarked.
  Map<ShortcutActivator, VoidCallback> get keys => {
    if (ready) ?bookmarkShortcut(): () => unawaited(toggle()),
  };

  /// [page], the book, followed as its lines come on screen without a scroll:
  /// laid out for the first time, or in another width.
  Widget watch(Widget page) => NotificationListener<ScrollMetricsNotification>(
    onNotification: (_) {
      follow();
      return false;
    },
    child: page,
  );

  List<EpubBookmark> _read(EpubDocument document) =>
      placed.bookmarksOf(document, marks()?.marks ?? const []);

  /// Follows the book: its marks changed, or the page moved. Asked while the
  /// widgets are being built, it waits for the frame to be done.
  void follow() {
    if (SchedulerBinding.instance.schedulerPhase !=
        SchedulerPhase.persistentCallbacks) {
      return _follow();
    }
    if (_following) return;
    _following = true;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      _following = false;
      _follow();
    });
  }

  void _follow() {
    if (_disposed) return;
    final document = places().document;
    final found = document == null ? const <EpubBookmark>[] : _read(document);
    final changed =
        !identical(document, _document) || !identical(found, _found);
    if (changed) {
      _document = document;
      _found = found;
      _rows = [
        if (document != null)
          for (final bookmark in found) _row(document, bookmark),
      ];
    }
    final seen = places().view?.visibleLines;
    _current.value = seen == null
        ? -1
        : found.indexWhere((b) => b.line >= seen.start && b.line < seen.end);
    if (changed) notifyListeners();
  }

  ReaderBookmark _row(EpubDocument document, EpubBookmark bookmark) {
    final entry = document.entryAt(bookmark.line);
    final chapter = entry == -1 ? null : document.contents[entry].title;
    final measure = progress();
    final share = measure == null || measure.isEmpty
        ? null
        : '${(measure.at(bookmark.line).inBook * 100).floor()}%';
    return ReaderBookmark(
      name: _nameOf(document, bookmark),
      words: bookmark.mark.quote,
      at: [?chapter, ?share].join(', '),
    );
  }

  /// A bookmark's name: its own, or the one it would be given.
  String _nameOf(EpubDocument document, EpubBookmark bookmark) =>
      switch (bookmark.mark.label?.trim()) {
        final label? when label.isNotEmpty => label,
        _ => _nameAt(document, bookmark.line),
      };

  /// What a place is called until the reader says otherwise: its chapter, or
  /// the book.
  String _nameAt(EpubDocument document, int line) {
    final entry = document.entryAt(line);
    return entry == -1
        ? p.basenameWithoutExtension(pane().path)
        : document.contents[entry].title;
  }

  /// Takes away the first bookmark on screen, or, with none, puts one on the
  /// paragraph being read.
  Future<void> toggle() async {
    final from = context();
    if (_busy || !ready || from == null) return;
    await _change(from, (source) async {
      // As the notes are now: one just written, or put back, counts.
      await marks()?.refresh();
      _follow();
      final on = _current.value;
      if (on != -1) return await source.removeBookmark(_found[on].mark);
      final bookmark = _atTop();
      if (bookmark != null) await source.addBookmark(bookmark);
      return null;
    });
  }

  /// The paragraph being read, as a bookmark: the first on screen with words,
  /// but for one mostly gone past the top. A page with none, a picture's, is
  /// marked by its place alone.
  Annotation? _atTop() {
    final at = places();
    final document = at.document;
    final view = at.view;
    final seen = view?.visibleLines;
    if (document == null || view == null || seen == null) return null;
    final top = view.topAnchor;
    final past = top == null ? 0 : top.line + top.fraction;
    final blocks = view.readBlocks(seen.start, seen.end).toList();
    ({int line, ({int start, int end, String quote}) words})? first;
    for (var i = 0; i < blocks.length; i++) {
      final (:line, :block) = blocks[i];
      final words = firstWordsOf(drawnTextOf(block));
      if (words == null) continue;
      final end = i + 1 < blocks.length ? blocks[i + 1].line : seen.end;
      final gone = past > (line + end) / 2;
      if (first == null || !gone) first = (line: line, words: words);
      if (!gone) break;
    }
    final line = first?.line ?? seen.start;
    final words = first?.words;
    final key = at.positions?.keyOf(at.path);
    final place = document.locationAt(line, 0);
    if (key == null || place == null) return null;
    return Annotation(
      path: key,
      place: EpubLocation(
        chapter: place.chapter,
        line: place.line,
        chars: words == null ? null : (start: words.start, end: words.end),
      ),
      label: _nameAt(document, line),
      quote: words?.quote ?? '',
      bookmark: true,
    );
  }

  @override
  void open(int index) => goTo(_found[index].line);

  @override
  Future<void> rename(BuildContext context, int index) async {
    final document = _document;
    if (document == null) return;
    final bookmark = _found[index];
    final was = _nameOf(document, bookmark);
    final name = await showNameDialog(
      context,
      title: AppStrings.bookmarkRename,
      initial: was,
    );
    if (name == null || name.isEmpty || name == was || !context.mounted) return;
    await _change(context, (source) async {
      await source.renameBookmark(bookmark.mark, name);
      return null;
    });
  }

  @override
  Future<void> copyLink(BuildContext context, int index) async {
    final document = _document;
    final path = marks()?.path;
    if (document == null || path == null) return;
    final bookmark = _found[index];
    final place = document.locationAt(bookmark.line, 0);
    if (place == null) return;
    await copyPlaceLink(context, (
      path: path,
      place: place,
      label:
          '${p.url.basenameWithoutExtension(path)}, '
          '${_nameOf(document, bookmark)}',
    ), pane().linkType);
  }

  @override
  Future<void> remove(BuildContext context, int index) {
    final mark = _found[index].mark;
    return _change(context, (source) => source.removeBookmark(mark));
  }

  /// Does [change] to the notes, one at a time, and shows the book as they are
  /// then. What it took out is offered back.
  Future<void> _change(
    BuildContext context,
    Future<RemovedBookmark?> Function(AnnotationMarkSource source) change,
  ) async {
    final of = marks();
    if (_busy || of == null) return;
    _busy = true;
    final messenger = ScaffoldMessenger.of(context);
    RemovedBookmark? removed;
    try {
      removed = await change(of.source);
    } on Object catch (error) {
      _failed(messenger, error);
    } finally {
      _busy = false;
      await of.refresh();
    }
    final taken = removed;
    if (taken == null || !messenger.mounted) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          key: const Key('bookmark-removed'),
          persist: false,
          content: Text(AppStrings.bookmarkRemoved),
          action: SnackBarAction(
            label: AppStrings.actionUndo,
            onPressed: () => unawaited(_putBack(messenger, of, taken)),
          ),
        ),
      );
  }

  /// Undoes a removal, also once the book is closed.
  Future<void> _putBack(
    ScaffoldMessengerState messenger,
    FileMarks of,
    RemovedBookmark removed,
  ) async {
    try {
      await of.source.putBackBookmark(removed);
    } on Object catch (error) {
      _failed(messenger, error);
    }
    await of.refresh();
  }

  void _failed(ScaffoldMessengerState messenger, Object error) {
    _log.warning('could not change a bookmark of ${pane().path}: $error');
    if (!messenger.mounted) return;
    messenger.showSnackBar(SnackBar(content: Text(AppStrings.bookmarkFailed)));
  }

  @override
  void dispose() {
    _disposed = true;
    _current.dispose();
    super.dispose();
  }
}
