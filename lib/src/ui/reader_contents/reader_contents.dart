/// What a reader's panel holds, and where it is open: a book's and a PDF's
/// contents, a book's bookmarks (#1573) and the pages of a PDF or a comic, so
/// that they are listed and followed the same way.
///
/// The panel has three shapes, and the room in the reader's own pane says
/// which. With room for it beside the text it is a panel there, which stays
/// open while the file is read. Without, a pointer has the same panel over
/// the text, closed by a pick, and a thumb a sheet from the bottom. A phone
/// has the sheet whichever way it is turned. What it shows is one of three
/// parts. The contents and the pages have a button each: the button of the
/// other swaps it, and the button of the one that shows puts the panel away.
/// The bookmarks share the contents' button, and a switch at the panel's head
/// goes from the ones to the others.
library;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:niman/src/ui/pointer_density.dart';
import 'package:niman/src/ui/reader_contents/reader_bookmarks.dart';
import 'package:niman/src/ui/reader_contents/reader_contents_sheet.dart';
import 'package:niman/src/ui/reader_contents/reader_pages.dart';
import 'package:niman/src/ui/reader_contents/reader_pages_sheet.dart';

/// What the reader's panel shows.
enum ReaderPanelPart {
  /// The entries of the file's outline, listed.
  contents,

  /// The places the reader keeps in the file, listed.
  bookmarks,

  /// The pages as a grid of thumbnails.
  pages,
}

/// One entry: its [title], how deep it is nested (0 at the top), where it
/// begins as its row says it — a percentage of the book, a page — and
/// whether there is a place to go to.
@immutable
final class ReaderContentsEntry {
  /// An entry.
  const new({
    required this.title,
    this.depth = 0,
    this.at = '',
    this.enabled = true,
  });

  /// The entry's title.
  final String title;

  /// How many entries it sits under.
  final int depth;

  /// Where it begins, as the end of its row says it; empty for nothing.
  final String at;

  /// Whether a pick goes somewhere.
  final bool enabled;
}

/// The editing of a file's contents: what it does, null with the reason why
/// it cannot be done now.
typedef ReaderContentsEdit = ({VoidCallback? run, String? reason});

/// What a button shows of an editing: each build has a `run` of its own.
extension ReaderContentsEditShown on ReaderContentsEdit? {
  /// Whether there is one, whether it can be done, and why not.
  (bool, bool, String?) get shown =>
      (this != null, this?.run != null, this?.reason);
}

/// The panel of the file one pane reads: its contents and its pages, and
/// whether, and which, they show.
final class ReaderContents extends ChangeNotifier {
  /// A panel whose contents go where [onPick] takes them, by their index.
  ///
  /// [onLeave] gives the keyboard back to the text. [onMoves] is called
  /// before the panel takes room from the text or gives it back, in time to
  /// note the line being read.
  new({required this.onPick, required this.onLeave, this.onMoves});

  /// The panel's width.
  static const double width = 300;

  /// The least the text keeps beside the panel.
  static const double minTextWidth = 480;

  /// Whether the panel was left open beside the text, and with which part:
  /// the next file opened starts the same way. For this run of the app, and
  /// only where the panel has room of its own: it never opens over a text by
  /// itself. Null until the reader has opened or shut one, and then the
  /// window's right column says it (see [fit]).
  static bool? _leftOpen;
  static ReaderPanelPart _leftPart = ReaderPanelPart.contents;

  /// Forgets how the panel was left, for a test.
  @visibleForTesting
  static void forget() {
    _leftOpen = null;
    _leftPart = ReaderPanelPart.contents;
  }

  /// Goes to the entry at an index.
  final ValueChanged<int> onPick;

  /// Gives the keyboard back to the text.
  final VoidCallback onLeave;

  /// The panel is about to change the text's width.
  final VoidCallback? onMoves;

  /// The entry being read, followed as the text moves; -1 before the first.
  final ValueNotifier<int> current = ValueNotifier<int>(-1);

  /// The page being read, from 0, followed as the text moves.
  final ValueNotifier<int> page = ValueNotifier<int>(0);

  /// The entries, in the file's order.
  List<ReaderContentsEntry> get entries => _entries;
  List<ReaderContentsEntry> _entries = const [];

  /// The pages, once there are some to show.
  ReaderPages? get pages => _pages;
  ReaderPages? _pages;

  /// The editing of the contents, offered at their head; null for a file that
  /// has none. A build sets it, so the listeners are told after the frame, and
  /// only of what they show.
  ReaderContentsEdit? get edit => _edit;
  ReaderContentsEdit? _edit;
  set edit(ReaderContentsEdit? edit) {
    final was = _edit.shown;
    _edit = edit;
    if (edit.shown != was) _announce();
  }

  /// The file's bookmarks; null for one that has none to have. A build sets
  /// them, so the listeners are told after the frame.
  ReaderBookmarks? get bookmarks => _bookmarks;
  ReaderBookmarks? _bookmarks;
  set bookmarks(ReaderBookmarks? bookmarks) {
    if (identical(bookmarks, _bookmarks)) return;
    _bookmarks?.removeListener(_onBookmarks);
    _bookmarks = bookmarks?..addListener(_onBookmarks);
    _marked = bookmarks?.rows.isNotEmpty ?? false;
    _announce();
  }

  /// Whether there is a switch between the contents and the bookmarks: not in a
  /// file with no contents, and none to be given, as a comic.
  bool get switches =>
      _bookmarks != null && (_entries.isNotEmpty || _edit != null);

  /// Whether the file has any bookmark.
  bool _marked = false;

  void _onBookmarks() {
    final marked = _bookmarks?.rows.isNotEmpty ?? false;
    if (marked == _marked) return;
    // The last one taken away leaves the list open where it was open.
    if (showing == ReaderPanelPart.bookmarks) _asked = showing!;
    _marked = marked;
    _announce();
  }

  /// Whether contents that have no entry were asked for, to be given some.
  bool _emptyAsked = false;

  bool? _open = _leftOpen;
  bool _unasked = false;
  bool _awaited = false;
  bool _over = false;
  bool _room = false;
  bool _phone = false;
  bool _keyboard = false;
  ReaderPanelPart _asked = _leftPart;

  bool _has(ReaderPanelPart part) => switch (part) {
    ReaderPanelPart.contents =>
      _entries.isNotEmpty ||
          (_emptyAsked && (_edit?.run != null || _bookmarks != null)),
    // An empty list is shown to who asks for it, not in place of another.
    ReaderPanelPart.bookmarks =>
      _bookmarks != null && (_marked || _asked == ReaderPanelPart.bookmarks),
    ReaderPanelPart.pages => (_pages?.count ?? 0) > 0,
  };

  /// Whether the button of [part] has something to show: contents with no
  /// entry are, where the file can be given some, or has bookmarks beside
  /// them.
  bool canShow(ReaderPanelPart part) => switch (part) {
    ReaderPanelPart.contents =>
      _has(part) || _edit?.run != null || _bookmarks != null,
    ReaderPanelPart.bookmarks => _bookmarks != null,
    ReaderPanelPart.pages => _has(part),
  };

  /// The part the panel shows when it is open: the one last asked for, or
  /// another where the file has not the one asked for; null with none.
  ReaderPanelPart? get _part {
    for (final part in [_asked, ...ReaderPanelPart.values]) {
      if (_has(part)) return part;
    }
    return null;
  }

  /// Whether there is anything the panel could show. Contents with no entry
  /// count only while they are asked for: the window's button of the side
  /// panel is not to give them.
  bool get offers => _part != null;

  /// Whether the panel is open where it has room: as the reader left it, or,
  /// before a word from them, with the window's column, for a file that has
  /// contents. Pages alone wait to be asked for.
  bool get _wanted =>
      _open ??
      (_unasked &&
          (_leftOpen ?? true) &&
          (_awaited || _has(ReaderPanelPart.contents)));

  /// Whether the panel shows beside the text.
  bool get beside => _room && _wanted && _part != null;

  /// Whether its place beside the text is kept while the file is read: what
  /// it will show is not known yet.
  bool get awaited => _room && _wanted && _awaited && _part == null;

  /// Whether it shows over the text.
  bool get over => !_room && _over && _part != null;

  /// What the panel shows, beside the text or over it; null while it does
  /// not.
  ReaderPanelPart? get showing => beside || over ? _part : null;

  /// Takes the contents of the file now read, [at] being the entry read;
  /// empty while there are none. The pane, which builds itself anew with the
  /// file, is not told; whoever else listens is, once the frame is done.
  void load(List<ReaderContentsEntry> entries, {int at = -1}) {
    _awaited = false;
    _emptyAsked = false;
    _entries = entries;
    if (_asked != ReaderPanelPart.pages) _over = false;
    _read(at);
    _announce();
  }

  /// The file is being read, and its contents come with it: until [load], or
  /// for good when it cannot be read, there are none.
  void expect({required bool coming}) {
    if (coming) load(const []);
    if (_awaited == coming) return;
    _awaited = coming;
    _announce();
  }

  /// Sets the entry read. A pane that reads another file does it as it is
  /// updated, in a build, and the list that listens cannot be told then: it
  /// is, once the frame is done, and the list is made anew for the entries
  /// meanwhile.
  void _read(int at) {
    final asked = ++_reads;
    if (SchedulerBinding.instance.schedulerPhase !=
        SchedulerPhase.persistentCallbacks) {
      current.value = at;
      return;
    }
    SchedulerBinding.instance
      ..addPostFrameCallback((_) {
        if (!_disposed && asked == _reads) current.value = at;
      })
      ..ensureVisualUpdate();
  }

  int _reads = 0;

  /// Takes the pages of the file now read; null while it has none.
  void loadPages(ReaderPages? pages) {
    _pages = pages;
    if (_asked == ReaderPanelPart.pages) _over = false;
    _announce();
  }

  bool _announcing = false;
  bool _disposed = false;

  /// Tells the listeners that there is, or is not, something to show, after
  /// the frame: it is taken while a widget is being built.
  void _announce() {
    if (_announcing) return;
    _announcing = true;
    SchedulerBinding.instance
      ..addPostFrameCallback((_) {
        _announcing = false;
        if (!_disposed) notifyListeners();
      })
      ..ensureVisualUpdate();
  }

  /// The pane is laid out [across] wide, on a [phone] or not: called as it
  /// builds, before anything asks where the panel is. [unasked] says the
  /// window's right column is open and the panel's: it opens there with the
  /// file, until the reader says otherwise.
  void fit(double across, {required bool phone, bool unasked = false}) {
    _phone = phone;
    _room = !phone && across >= width + minTextWidth;
    if (unasked != _unasked) {
      final before = _wanted;
      _unasked = unasked;
      // Those who asked before the shell did are told.
      if (_wanted != before) _announce();
    }
    // Asked for over the text, it is not back there when a window made wide
    // is made narrow.
    if (_room) _over = false;
  }

  /// The button of [part]: shows the panel with it, swaps what the panel
  /// shows for it, puts the panel away when it is what shows, or opens the
  /// sheet.
  Future<void> press(
    BuildContext context, {
    ReaderPanelPart part = ReaderPanelPart.contents,
  }) async {
    if (!canShow(part)) return;
    final shown = showing;
    if (part == ReaderPanelPart.contents) {
      // The bookmarks are behind the same button: put away with it, and what
      // it brings for a file that has no contents and can be given none.
      if (shown == ReaderPanelPart.bookmarks) return close();
      if (_bookmarks != null &&
          (_asked == ReaderPanelPart.bookmarks ||
              (_entries.isEmpty && _edit?.run == null))) {
        return await press(context, part: ReaderPanelPart.bookmarks);
      }
      _emptyAsked = _entries.isEmpty;
    }
    if (shown == part) {
      close();
    } else if (shown != null) {
      _ask(part);
      _opened();
    } else if (_room) {
      onMoves?.call();
      _leftOpen = _open = true;
      _ask(part);
      _opened();
    } else if (!_phone && pointerDense(Theme.of(context))) {
      _over = true;
      _ask(part);
      _opened();
    } else {
      await _sheet(context, part);
    }
  }

  /// The side panel's button, whose column the panel has: puts away what
  /// shows, or shows what there is.
  Future<void> toggle(BuildContext context) async {
    if (showing != null || awaited) {
      close();
    } else if (_part case final part?) {
      await press(context, part: part);
    }
  }

  /// The switch at the panel's head: lists [part] in the place of the other.
  void swap(ReaderPanelPart part) {
    if (part == showing) return;
    if (part == ReaderPanelPart.contents) _emptyAsked = _entries.isEmpty;
    _ask(part);
    _opened();
  }

  /// The pages' button: [press] for the pages.
  Future<void> pressPages(BuildContext context) =>
      press(context, part: ReaderPanelPart.pages);

  void _ask(ReaderPanelPart part) => _leftPart = _asked = part;

  Future<void> _sheet(BuildContext context, ReaderPanelPart part) async {
    switch (part) {
      case ReaderPanelPart.contents || ReaderPanelPart.bookmarks:
        final listed = _entries;
        final picked = await showReaderContentsSheet(
          context,
          listed,
          current,
          edit: _edit,
          bookmarks: _bookmarks,
          switches: switches,
          part: part,
          onPart: _ask,
        );
        // Not where the pane has gone, or reads another file, meanwhile.
        if (picked == null || !identical(listed, _entries)) return;
        if (picked.part == ReaderPanelPart.bookmarks) {
          _bookmarks?.open(picked.index);
        } else {
          onPick(picked.index);
        }
      case ReaderPanelPart.pages:
        final listed = _pages!;
        final target = await showReaderPagesSheet(context, listed, page);
        if (target != null && identical(listed, _pages)) listed.onPick(target);
    }
  }

  void _opened() {
    _keyboard = true;
    notifyListeners();
    // The grid has no keys of its own beside the text, where the reader keeps
    // the keyboard: what held it before, the contents' filter, is gone with
    // its view.
    if (_part == ReaderPanelPart.pages && beside) {
      SchedulerBinding.instance.addPostFrameCallback((_) {
        if (!_disposed && showing == ReaderPanelPart.pages) onLeave();
      });
    }
  }

  /// Whether the panel now being built was just asked for, and takes the
  /// keyboard: true once for each time it was.
  bool takeKeyboard() {
    final take = _keyboard;
    _keyboard = false;
    return take;
  }

  /// Puts the panel away, and the keyboard back in the text.
  void close() {
    if (beside || awaited) {
      onMoves?.call();
      _leftOpen = _open = false;
    }
    _over = _emptyAsked = false;
    onLeave();
    notifyListeners();
  }

  /// An entry was picked in the panel: over the text it has done its work.
  /// Beside it the panel stays, and keeps the keyboard when the pick was
  /// made [byKey], for the next one.
  void pick(int index, {required bool byKey}) {
    onPick(index);
    _picked(byKey: byKey);
  }

  /// A bookmark was picked, as an entry is ([pick]).
  void pickBookmark(int index, {required bool byKey}) {
    _bookmarks?.open(index);
    _picked(byKey: byKey);
  }

  /// A page was picked in the grid, which a click does and no key.
  void pickPage(int target) {
    _pages?.onPick(target);
    _picked(byKey: false);
  }

  void _picked({required bool byKey}) {
    if (over) {
      close();
    } else if (!byKey) {
      onLeave();
    }
  }

  /// Esc in the panel: beside the text it stays, and the text has the
  /// keyboard; over the text it goes.
  void leave() => over ? close() : onLeave();

  @override
  void dispose() {
    _disposed = true;
    _entries = const [];
    _bookmarks?.removeListener(_onBookmarks);
    _bookmarks = null;
    _pages = null;
    current.dispose();
    page.dispose();
    super.dispose();
  }
}
