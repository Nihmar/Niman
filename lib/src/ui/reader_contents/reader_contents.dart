/// What a reader's contents hold, and where they are open: a book's and a
/// PDF's alike, so the two list and follow them the same way.
///
/// They have three shapes, and the room in the reader's own pane says which.
/// With room for it beside the text they are a panel there, which stays open
/// while the file is read. Without, a pointer has the same panel over the
/// text, closed by a pick, and a thumb a sheet from the bottom. A phone has
/// the sheet whichever way it is turned.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/ui/pointer_density.dart';
import 'package:niman/src/ui/reader_contents/reader_contents_sheet.dart';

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

/// The contents of the file one pane reads, and whether they show.
final class ReaderContents extends ChangeNotifier {
  /// Contents whose entries go where [onPick] takes them, by their index.
  ///
  /// [onLeave] gives the keyboard back to the text. [onMoves] is called
  /// before the panel takes room from the text or gives it back, in time to
  /// note the line being read.
  new({required this.onPick, required this.onLeave, this.onMoves});

  /// The panel's width.
  static const double width = 300;

  /// The least the text keeps beside the panel.
  static const double minTextWidth = 480;

  /// Whether the panel was left open beside the text: the next file opened
  /// starts the same way. For this run of the app, and only where the panel
  /// has room of its own: it never opens over a text by itself.
  static bool _leftOpen = false;

  /// Forgets how the panel was left, for a test.
  @visibleForTesting
  static void forget() => _leftOpen = false;

  /// Goes to the entry at an index.
  final ValueChanged<int> onPick;

  /// Gives the keyboard back to the text.
  final VoidCallback onLeave;

  /// The panel is about to change the text's width.
  final VoidCallback? onMoves;

  /// The entry being read, followed as the text moves; -1 before the first.
  final ValueNotifier<int> current = ValueNotifier<int>(-1);

  /// The entries, in the file's order.
  List<ReaderContentsEntry> get entries => _entries;
  List<ReaderContentsEntry> _entries = const [];

  bool _open = _leftOpen;
  bool _over = false;
  bool _room = false;
  bool _phone = false;
  bool _keyboard = false;

  /// Whether the panel shows beside the text.
  bool get beside => _room && _open && _entries.isNotEmpty;

  /// Whether it shows over the text.
  bool get over => !_room && _over && _entries.isNotEmpty;

  /// Takes the contents of the file now read, [at] being the entry read;
  /// empty while there are none. The pane, which builds itself anew with the
  /// file, is not told.
  void load(List<ReaderContentsEntry> entries, {int at = -1}) {
    _entries = entries;
    _over = false;
    current.value = at;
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

  /// The button: shows the panel or puts it away, or opens the sheet.
  Future<void> press(BuildContext context) async {
    if (beside || over) {
      close();
    } else if (_room) {
      onMoves?.call();
      _leftOpen = _open = true;
      _opened();
    } else if (!_phone && pointerDense(Theme.of(context))) {
      _over = true;
      _opened();
    } else {
      final listed = _entries;
      final index = await showReaderContentsSheet(context, listed, current);
      // Not where the pane has gone, or reads another file, meanwhile.
      if (index != null && identical(listed, _entries)) onPick(index);
    }
  }

  void _opened() {
    _keyboard = true;
    notifyListeners();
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
    _entries = const [];
    current.dispose();
    super.dispose();
  }
}
