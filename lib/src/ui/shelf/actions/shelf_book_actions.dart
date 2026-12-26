import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/epub/rewrite/epub_rewrite_result.dart';
import 'package:niman/src/export/export_files.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/shelf/book/local_book_batch.dart';
import 'package:niman/src/shelf/grid/shelf_item.dart';
import 'package:niman/src/shelf/grid/shelf_read_state.dart';
import 'package:niman/src/shelf/shelf_book.dart';
import 'package:niman/src/ui/shelf/actions/shelf_book_menu.dart';
import 'package:niman/src/ui/shelf/actions/shelf_book_saver.dart';
import 'package:niman/src/ui/shelf/actions/shelf_selection.dart';
import 'package:niman/src/ui/shelf/actions/shelf_selection_bar.dart';
import 'package:niman/src/ui/shelf/book/shelf_book_host.dart';
import 'package:niman/src/ui/shelf/rewrite/book_rewrite_flow.dart';
import 'package:niman/src/ui/shelf/rewrite/book_rewrite_words.dart';
import 'package:niman/src/ui/strings.dart';

/// What is done to the books of the Shelf from the page that lists them: the
/// menu of each, and the same things for the books of [selection] together.
///
/// One thing at a time: while one is under way [busy] says so and another is
/// not begun. Of one done to several, the books it failed for stay selected
/// and one message counts them; with none, the selection ends.
final class ShelfBookActions {
  /// The actions on the books of [session]'s library, in [selection];
  /// [batch] writes what is said of them, [open] opens a file in its reader,
  /// [details] a book's page, [editDetails] asks what a book is to say of
  /// itself and [setCover] for its cover. [host] is what the shell gives, and
  /// [context] where the menus and the dialogs open while [mounted].
  new({
    required this.selection,
    required this.session,
    required this.batch,
    required this.open,
    required this.details,
    required this.editDetails,
    required this.setCover,
    required this.host,
    required this.context,
    required this.mounted,
  });

  /// The books selected.
  final ShelfSelection selection;

  /// The open library.
  final LibrarySession session;

  /// What writes to its books; null while no library is open.
  final LocalBookBatch? Function() batch;

  /// Opens the file at a library-relative path in its reader.
  final ValueChanged<String> open;

  /// Opens a book's page.
  final ValueChanged<ShelfBook> details;

  /// Asks what a book is to say of itself, and writes it into the book.
  final ValueChanged<ShelfBook> editDetails;

  /// Asks for a picture for a book's cover, and writes it into the book.
  final ValueChanged<ShelfBook> setCover;

  /// What the shell gives.
  final ShelfBookHost? host;

  /// Where the menus and the dialogs open.
  final BuildContext Function() context;

  /// Whether [context] is still there.
  final bool Function() mounted;

  static const AppLogger _log = AppLogger(name: 'shelf');

  final ValueNotifier<bool> _busy = ValueNotifier<bool>(false);
  bool _disposed = false;

  /// Whether something is being done.
  ValueListenable<bool> get busy => _busy;

  /// Whether the library annotates: stars and read marks are given.
  bool get annotates => batch()?.annotates ?? false;

  /// Whether books can be deleted from here at all.
  bool get deletes => host?.delete != null;

  late final ShelfBookSaver _saver = ShelfBookSaver(
    session: session,
    saveFile: host?.saveFile ?? saveExportFileToDisk,
    pickFolder: host?.pickFolder ?? pickExportFolderFromDisk,
  );

  /// Takes a press on [item] that is the selection's: with `Ctrl` or `Cmd`
  /// it takes the book or lets it go, with `Shift` those from the last one to
  /// it, and in a selection a plain press does as `Ctrl`. False for one that
  /// opens the book.
  bool pressed(ShelfItem item) {
    final keys = HardwareKeyboard.instance;
    if (keys.isShiftPressed) {
      selection.extendTo(item.book.path);
    } else if (keys.isControlPressed ||
        keys.isMetaPressed ||
        selection.selecting) {
      selection.toggle(item.book.path);
    } else {
      return false;
    }
    return true;
  }

  /// A book held: its menu, or in a selection its mark, as in the tree.
  void held(ShelfItem item, {required Rect? anchor}) {
    if (selection.selecting) return selection.start(item.book.path);
    openMenu(item, anchor: anchor);
  }

  /// Opens the menu of [item], growing from [anchor], or that of the books
  /// selected when it is one of them. [atPointer] says a right click asked.
  void openMenu(
    ShelfItem item, {
    required Rect? anchor,
    bool atPointer = false,
  }) => unawaited(_openMenu(item, anchor, atPointer: atPointer));

  Future<void> _openMenu(
    ShelfItem item,
    Rect? anchor, {
    required bool atPointer,
  }) async {
    if (_busy.value) return;
    final path = item.book.path;
    final several = selection.contains(path);
    final rewritable = !several && canRewriteBook(item.book);
    final (trash, bar) = await (
      deletes ? _trash() : Future<bool?>.value(),
      (rewritable ? batch()?.rewriteBarOf(path) : null) ??
          Future<EpubNotRewritten?>.value(),
    ).wait;
    if (!_there) return;
    final choice = await showShelfBookMenu(
      context(),
      anchor: anchor,
      atPointer: atPointer,
      subject: several
          ? ShelfBookMenuSubject.selected(
              title: AppStrings.treeMarkedCount(selection.marks.length),
              annotates: annotates,
              trash: trash,
            )
          : ShelfBookMenuSubject.book(
              title: item.book.name,
              rating: item.rating,
              read: item.state == ShelfReadState.read,
              isRewritable: rewritable,
              offersIncognito: host?.readIncognito != null,
              rewriteBar: bar == null ? null : bookRewriteFailureWords(bar),
              annotates: annotates,
              trash: trash,
            ),
    );
    if (choice == null || !_there) return;
    switch (choice.action) {
      case ShelfBookAction.open:
        open(path);
      case ShelfBookAction.incognito:
        host?.readIncognito?.call(path);
      case ShelfBookAction.details:
        details(item.book);
      case ShelfBookAction.edit:
        editDetails(item.book);
      case ShelfBookAction.cover:
        setCover(item.book);
      case ShelfBookAction.select:
        selection.start(path);
      case _ when several:
        await runSelected(choice);
      case _:
        await _run(choice, [path]);
    }
  }

  /// Does [choice] to the books selected.
  Future<void> runSelected(ShelfBookChoice choice) async {
    final failed = await _run(choice, selection.marks.toList());
    if (failed == null || _disposed) return;
    selection.marks.keepOnly(failed.toSet());
  }

  /// Deletes the book at [path] from its own page, as its menu does. Whether
  /// it went: false when the user turned back, or it could not go.
  Future<bool> deleteBook(String path) async {
    const choice = (action: ShelfBookAction.delete, stars: null);
    final left = await _run(choice, [path]);
    return left != null && left.isEmpty;
  }

  Future<List<String>?> _run(ShelfBookChoice choice, List<String> paths) async {
    if (_busy.value || paths.isEmpty || !_there) return null;
    _busy.value = true;
    try {
      return await _do(choice, paths);
    } finally {
      if (!_disposed) _busy.value = false;
    }
  }

  /// Does [choice] to [paths] and says how it went. The paths it was not done
  /// to, or null when the user turned back.
  Future<List<String>?> _do(ShelfBookChoice choice, List<String> paths) async {
    switch (choice.action) {
      case ShelfBookAction.rate:
        return await _write(
          paths,
          (batch) => batch.rateAll(paths, choice.stars),
        );
      case ShelfBookAction.markRead || ShelfBookAction.markUnread:
        final read = choice.action == ShelfBookAction.markRead;
        return await _write(
          paths,
          (batch) => batch.markAllRead(paths, read: read),
        );
      case ShelfBookAction.save:
        final saved = await _saver.save(paths);
        if (saved == null) return null;
        _say([
          if (saved.place case final place?) AppStrings.exportDone(place),
          ?_failure(saved.failed, paths, one: AppStrings.shellActionFailed),
        ], barStays: saved.failed.isNotEmpty);
        return saved.failed;
      case ShelfBookAction.delete:
        return await _delete(paths);
      case ShelfBookAction.open ||
          ShelfBookAction.incognito ||
          ShelfBookAction.details ||
          ShelfBookAction.edit ||
          ShelfBookAction.cover ||
          ShelfBookAction.select:
        return null;
    }
  }

  Future<List<String>> _write(
    List<String> paths,
    Future<List<String>> Function(LocalBookBatch batch) write,
  ) async {
    final books = batch();
    var failed = paths;
    try {
      if (books != null) failed = await write(books);
    } on Object catch (error) {
      _log.warning('the notes of the books could not be written: $error');
    }
    _say([
      ?_failure(failed, paths, one: AppStrings.shelfVerdictFailed),
    ], barStays: true);
    return failed;
  }

  static String? _failure(
    List<String> failed,
    List<String> paths, {
    required String one,
  }) => failed.isEmpty
      ? null
      : paths.length == 1
      ? one
      : AppStrings.shelfBatchFailed(failed.length, paths.length);

  /// Moves [paths] to the trash as the tree does, several once asked for all
  /// of them. Never for good: with the library's trash off, nothing goes.
  Future<List<String>?> _delete(List<String> paths) async {
    final delete = host?.delete;
    if (delete == null) return null;
    if (!await _trash()) {
      _say([AppStrings.shelfTrashOff], barStays: true);
      return null;
    }
    if (!_there) return null;
    if (paths.length > 1 && !await _confirmed(paths.length)) return null;
    if (!_there) return null;
    // One refresh for all of them. One alone may ask about its notes, and
    // nothing is held back while a question is up.
    final shelf = paths.length > 1 ? session.librarySettings.shelf : null;
    Future<void> run() => delete(context(), paths);
    await (shelf == null ? run() : shelf.quietly(run));
    final gone = await session.tree.missingPaths(paths);
    return [
      for (final path in paths)
        if (!gone.contains(path)) path,
    ];
  }

  Future<bool> _confirmed(int count) async =>
      await showDialog<bool>(
        context: context(),
        builder: (context) => AlertDialog(
          title: Text(AppStrings.syncMassTrashTitle(count)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(AppStrings.actionCancel),
            ),
            FilledButton(
              key: const Key('shelf-delete-confirm'),
              onPressed: () => Navigator.pop(context, true),
              child: Text(AppStrings.syncMassTrashConfirm),
            ),
          ],
        ),
      ) ??
      false;

  Future<bool> _trash() async => await session.ops?.trashEnabled ?? false;

  bool get _there => !_disposed && mounted();

  /// Says [lines]; above the selection's bar when [barStays], for it to be
  /// used meanwhile.
  void _say(List<String> lines, {required bool barStays}) {
    if (lines.isEmpty || !_there) return;
    final context = this.context();
    final content = Text(lines.join('\n'));
    ScaffoldMessenger.maybeOf(context)?.showSnackBar(
      barStays && selection.selecting
          ? SnackBar(
              behavior: SnackBarBehavior.floating,
              margin: EdgeInsets.fromLTRB(
                16,
                0,
                16,
                // The narrow page's bar, the taller one.
                ShelfSelectionBar.heightFor(context, 0) + 8,
              ),
              content: content,
            )
          : SnackBar(content: content),
    );
  }

  /// Lets go of what is under way.
  void dispose() {
    _disposed = true;
    _busy.dispose();
  }
}
