import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/epub/contents/contents_chapter.dart';
import 'package:niman/src/epub/contents/contents_find.dart';
import 'package:niman/src/epub/contents/contents_order.dart';
import 'package:niman/src/epub/rewrite/epub_rewrite.dart';
import 'package:niman/src/epub/rewrite/epub_rewrite_result.dart';
import 'package:niman/src/ui/epub_edit/contents/contents_desk.dart';
import 'package:niman/src/ui/epub_edit/contents/contents_draft.dart';
import 'package:niman/src/ui/shelf/rewrite/book_rewrite_words.dart';
import 'package:niman/src/ui/strings.dart';

/// What the editor of a book's contents does: reads them, finds places of
/// the text for new entries, and writes them.
final class EditContentsController extends ChangeNotifier {
  /// Edits the contents of the book [desk] has.
  new(this.desk) {
    unawaited(_open());
  }

  static const AppLogger _log = AppLogger(name: 'epub-contents');

  /// The book.
  final ContentsDesk desk;

  ContentsDraft? _draft;
  String? _error;
  String? _notice;
  bool _saving = false;
  bool _finding = false;
  bool _disposed = false;

  /// What is known of the book's chapters, by their files.
  final Map<String, ContentsChapter> _chapters = {};

  /// The list; null until the book was read, and for good when it cannot be
  /// edited.
  ContentsDraft? get draft => _draft;

  /// What went wrong last, in words.
  String? get error => _error;

  /// What there is to know of the entry put in last.
  String? get notice => _notice;

  /// Whether the book is being written.
  bool get isSaving => _saving;

  /// Whether places of the text are being looked for.
  bool get isFinding => _finding;

  /// Whether something was changed.
  bool get isChanged => _draft?.isChanged ?? false;

  /// Whether the book can be written now: with what was changed, or with its
  /// two lists made to say the same.
  bool get canSave => switch (_draft) {
    final draft? =>
      !_saving &&
          draft.entries.isNotEmpty &&
          (draft.isChanged || draft.book.differs),
    null => false,
  };

  Future<void> _open() async {
    final loaded = await desk.load();
    if (_disposed) return;
    if (loaded.contents case final contents?) {
      _draft = ContentsDraft(contents)..addListener(notifyListeners);
    } else {
      _error = bookRewriteFailureWords(loaded.failed!);
    }
    notifyListeners();
  }

  /// Puts an entry at the place being read, its title to be typed.
  Future<void> addHere() async {
    final draft = _draft!;
    final here = await _find(() => desk.here(draft.book.navigation));
    if (here == null) return;
    _chapters[here.spot.file] = here.chapter;
    if (here.onlyStart) _notice = AppStrings.epubContentsOnlyStart;
    draft.add([here.spot], _chapters, rename: true);
  }

  /// The headings of the text no entry opens at, chapter by chapter; null
  /// when they could not be read.
  Future<List<ChapterHeadings>?> findHeadings() async {
    final all = await _find<List<ChapterHeadings>>(desk.headings);
    final draft = _draft;
    if (all == null || draft == null) return null;
    for (final chapter in all) {
      _chapters[chapter.file] = chapter.chapter;
    }
    final order = ContentsOrder(draft.book.spine, _chapters);
    final free = order.notIn(draft.entries, [
      for (final chapter in all) ...chapter.headings,
    ]).toSet();
    return [
      for (final chapter in all)
        if (chapter.headings.any(free.contains))
          (
            file: chapter.file,
            chapter: chapter.chapter,
            headings: chapter.headings.where(free.contains).toList(),
            onlyStart: chapter.onlyStart,
          ),
    ];
  }

  /// Says [words] of what was asked last.
  void say(String words) {
    _notice = words;
    notifyListeners();
  }

  /// Puts an entry at each of [spots], which [findHeadings] found.
  void addHeadings(List<ContentsSpot> spots) => _draft?.add(spots, _chapters);

  /// What [find] finds in the book; null when it could not, with the reason
  /// in [error].
  Future<T?> _find<T>(Future<T?> Function() find) async {
    if (_finding || _saving) return null;
    _finding = true;
    _error = _notice = null;
    notifyListeners();
    T? found;
    try {
      found = await find();
      if (found == null) {
        _error = AppStrings.epubRewriteChangedOnDisk;
      }
    } on Object catch (error) {
      _log.warning('the text was not read: $error');
      _error = bookRewriteFailureWords(epubNotRewritten(error));
    }
    if (_disposed) return null;
    _finding = false;
    notifyListeners();
    return found;
  }

  /// Writes the list into the book; what it came to when the book has it, and
  /// null when it has not, with the reason in [error].
  ///
  /// A book that changed since it was read is read again: the next try is on
  /// it as it is, with what was done here.
  Future<EpubRewritten?> save() async {
    final draft = _draft?..endRename();
    if (draft == null || !canSave) return null;
    _saving = true;
    _error = _notice = null;
    notifyListeners();
    final now = draft.entries;
    final result = await desk.apply((was: draft.book, now: now));
    if (result is EpubNotRewritten) {
      _log.warning('contents not saved: ${result.problem.name}');
      if (result.problem == EpubRewriteProblem.changedOnDisk && !_disposed) {
        await _rebase(draft);
      }
      _error = bookRewriteFailureWords(result);
    }
    _saving = false;
    if (!_disposed) notifyListeners();
    return result is EpubRewritten ? result : null;
  }

  Future<void> _rebase(ContentsDraft draft) async {
    final fresh = (await desk.load()).contents;
    if (fresh == null || _disposed) return;
    try {
      final now = await desk.relocated(draft.entries);
      if (_disposed) return;
      _chapters.clear();
      draft.rebase(fresh, now);
    } on Object catch (error) {
      _log.warning('the new book was not read: $error');
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _draft?.dispose();
    super.dispose();
  }
}
