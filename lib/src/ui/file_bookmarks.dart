/// What the bookmarks of a book (#1573) and of a PDF or a comic (#1574) have
/// in common: putting one and taking it away with **Undo**, and what the
/// panel's list does with them.
///
/// Where a bookmark is in the file, and which is on screen, is each reader's
/// own to say: `EpubBookmarks`, `PageBookmarks`.
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:niman/src/annotations/annotation.dart';
import 'package:niman/src/annotations/annotation_mark.dart';
import 'package:niman/src/annotations/annotation_mark_source.dart';
import 'package:niman/src/annotations/bookmark_notes.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/core/settings/library_settings.dart' show LinkType;
import 'package:niman/src/ui/bookmark_shortcut.dart';
import 'package:niman/src/ui/file_marks.dart';
import 'package:niman/src/ui/name_dialog.dart';
import 'package:niman/src/ui/place_link_button.dart';
import 'package:niman/src/ui/reader_contents/reader_bookmarks.dart';
import 'package:niman/src/ui/strings.dart';

/// The bookmarks of the file one pane reads.
abstract base class FileBookmarks extends ChangeNotifier
    implements ReaderBookmarks {
  /// The bookmarks among the file's [marks]; [context] is one inside the
  /// pane, where its snack bars show.
  new({required this.marks, required this.context});

  static const AppLogger _log = AppLogger(name: 'bookmarks');

  /// The marks of the file; null while it has none to have.
  final FileMarks? Function() marks;

  /// A context inside the pane.
  final BuildContext? Function() context;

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

  /// Whether files have bookmarks here: not in a library that does not
  /// annotate. A file from outside one is offered them, greyed, and why.
  bool get offered;

  /// Whether the file is in no library.
  @protected
  bool get outside;

  /// Why there are none for this file; null when there can be.
  String? get reason => outside ? AppStrings.bookmarkNeedsLibrary : null;

  /// Whether one can be put, or taken away, now.
  bool get ready;

  /// How the library writes links.
  @protected
  LinkType get linkType;

  /// How the pane's log names the file.
  @protected
  String get path;

  /// The place being read, as a bookmark; null when there is none to say.
  @protected
  Future<Annotation?> place();

  /// Reads where the bookmarks are, and which is on screen, and says it
  /// ([show]).
  @protected
  void read();

  /// The mark of the bookmark at [index].
  @protected
  AnnotationMark markAt(int index);

  /// What the bookmark at [index] is called.
  @protected
  String nameAt(int index);

  /// The link to the bookmark at [index].
  @protected
  PlaceToLink? linkAt(int index);

  /// The bookmarks are [rows], when they are others, and the one [on] screen.
  @protected
  void show(int on, {List<ReaderBookmark>? rows}) {
    if (rows != null) _rows = rows;
    _current.value = on;
    if (rows != null) notifyListeners();
  }

  /// The key's binding while the pane reads a file that can be bookmarked.
  Map<ShortcutActivator, VoidCallback> get keys => {
    if (ready) ?bookmarkShortcut(): () => unawaited(toggle()),
  };

  /// Follows the file: its marks changed, or the page moved. Asked while the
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
    if (!_disposed) read();
  }

  /// Takes away the first bookmark on screen, or, with none, puts one on the
  /// place being read.
  Future<void> toggle() async {
    final from = context();
    if (_busy || !ready || from == null) return;
    await _change(from, (source) async {
      // As the notes are now: one just written, or put back, counts.
      await marks()?.refresh();
      _follow();
      final on = _current.value;
      if (on != -1) return await source.removeBookmark(markAt(on));
      final bookmark = await place();
      if (bookmark != null) await source.addBookmark(bookmark);
      return null;
    });
  }

  @override
  Future<void> rename(BuildContext context, int index) async {
    final mark = markAt(index);
    final was = nameAt(index);
    final name = await showNameDialog(
      context,
      title: AppStrings.bookmarkRename,
      initial: was,
    );
    if (name == null || name.isEmpty || name == was || !context.mounted) return;
    await _change(context, (source) async {
      await source.renameBookmark(mark, name);
      return null;
    });
  }

  @override
  Future<void> copyLink(BuildContext context, int index) async {
    final link = linkAt(index);
    if (link != null) await copyPlaceLink(context, link, linkType);
  }

  @override
  Future<void> remove(BuildContext context, int index) {
    final mark = markAt(index);
    return _change(context, (source) => source.removeBookmark(mark));
  }

  /// Does [change] to the notes, one at a time, and shows the file as they are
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

  /// Undoes a removal, also once the file is closed.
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
    _log.warning('could not change a bookmark of $path: $error');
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
