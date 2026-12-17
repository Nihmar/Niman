/// What a reader's panel holds, and where it is open: a book's and a PDF's
/// contents and the pages of a PDF or a comic, so that they are listed and
/// followed the same way.
///
/// The panel has three shapes, and the room in the reader's own pane says
/// which. With room for it beside the text it is a panel there, which stays
/// open while the file is read. Without, a pointer has the same panel over
/// the text, closed by a pick, and a thumb a sheet from the bottom. A phone
/// has the sheet whichever way it is turned. What it shows is one of two
/// parts, the contents or the pages: the button of the other swaps it, and
/// the button of the one that shows puts the panel away.
library;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:niman/src/ui/pointer_density.dart';
import 'package:niman/src/ui/reader_contents/reader_contents_sheet.dart';
import 'package:niman/src/ui/reader_contents/reader_pages.dart';
import 'package:niman/src/ui/reader_contents/reader_pages_sheet.dart';

/// What the reader's panel shows.
enum ReaderPanelPart {
  /// The entries of the file's outline, listed.
  contents,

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
  /// itself.
  static bool _leftOpen = false;
  static ReaderPanelPart _leftPart = ReaderPanelPart.contents;

  /// Forgets how the panel was left, for a test.
  @visibleForTesting
  static void forget() {
    _leftOpen = false;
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

  bool _open = _leftOpen;
  bool _over = false;
  bool _room = false;
  bool _phone = false;
  bool _keyboard = false;
  ReaderPanelPart _asked = _leftPart;

  bool _has(ReaderPanelPart part) => switch (part) {
    ReaderPanelPart.contents => _entries.isNotEmpty,
    ReaderPanelPart.pages => (_pages?.count ?? 0) > 0,
  };

  /// The part the panel shows when it is open: the one last asked for, or
  /// the other where the file has not the one asked for; null with none.
  ReaderPanelPart? get _part {
    for (final part in [_asked, ...ReaderPanelPart.values]) {
      if (_has(part)) return part;
    }
    return null;
  }

  /// Whether the panel shows beside the text.
  bool get beside => _room && _open && _part != null;

  /// Whether it shows over the text.
  bool get over => !_room && _over && _part != null;

  /// What the panel shows, beside the text or over it; null while it does
  /// not.
  ReaderPanelPart? get showing => beside || over ? _part : null;

  /// Takes the contents of the file now read, [at] being the entry read;
  /// empty while there are none. The pane, which builds itself anew with the
  /// file, is not told; whoever else listens is, once the frame is done.
  void load(List<ReaderContentsEntry> entries, {int at = -1}) {
    _entries = entries;
    if (_asked == ReaderPanelPart.contents) _over = false;
    _read(at);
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
  /// builds, before anything asks where the panel is.
  void fit(double across, {required bool phone}) {
    _phone = phone;
    _room = !phone && across >= width + minTextWidth;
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
    if (!_has(part)) return;
    if (showing == part) {
      close();
    } else if (showing != null) {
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

  /// The pages' button: [press] for the pages.
  Future<void> pressPages(BuildContext context) =>
      press(context, part: ReaderPanelPart.pages);

  void _ask(ReaderPanelPart part) => _leftPart = _asked = part;

  Future<void> _sheet(BuildContext context, ReaderPanelPart part) async {
    switch (part) {
      case ReaderPanelPart.contents:
        final listed = _entries;
        final index = await showReaderContentsSheet(context, listed, current);
        // Not where the pane has gone, or reads another file, meanwhile.
        if (index != null && identical(listed, _entries)) onPick(index);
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
    if (beside) {
      onMoves?.call();
      _leftOpen = _open = false;
    }
    _over = false;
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
    _pages = null;
    current.dispose();
    page.dispose();
    super.dispose();
  }
}
