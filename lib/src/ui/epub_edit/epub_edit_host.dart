/// What a book's pane keeps of its editing (#1535), so that the pane and its
/// state only wire it in: whether the book may be edited and why not, the
/// draft kept of it, the session while it is edited, and the editor over the
/// reader.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/annotations/epub_place_plan.dart';
import 'package:niman/src/core/disk_stamp.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/core/run_apart.dart';
import 'package:niman/src/epub/draft/epub_draft.dart';
import 'package:niman/src/epub/draft/epub_drafts.dart';
import 'package:niman/src/epub/edit/epub_edit_check.dart';
import 'package:niman/src/epub/edit/epub_edit_refusal.dart';
import 'package:niman/src/epub/editing/draft_reconcile.dart';
import 'package:niman/src/epub/editing/epub_edit_saver.dart';
import 'package:niman/src/epub/editing/epub_edit_session.dart';
import 'package:niman/src/epub/epub_document.dart';
import 'package:niman/src/epub/epub_look.dart';
import 'package:niman/src/markdown/render/read_selection.dart';
import 'package:niman/src/reading/book_location.dart';
import 'package:niman/src/reading/reading_positions.dart';
import 'package:niman/src/ui/epub_controls.dart';
import 'package:niman/src/ui/epub_edit/epub_edit_strip.dart';
import 'package:niman/src/ui/epub_edit/epub_edit_words.dart';
import 'package:niman/src/ui/epub_edit/epub_editor.dart';
import 'package:niman/src/ui/epub_edit/epub_review_flow.dart';
import 'package:niman/src/ui/epub_edit/epub_save_notes_strip.dart';
import 'package:niman/src/ui/epub_edit/replace/epub_replace_host.dart';
import 'package:niman/src/ui/epub_pane.dart';
import 'package:niman/src/ui/reader_contents/reader_contents.dart';
import 'package:niman/src/ui/selection_bar/selection_command.dart';
import 'package:niman/src/ui/shelf/rewrite/open_book_rewrite.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:path/path.dart' as p;

const AppLogger _log = AppLogger(name: 'epub-edit');

/// The edit command of a book: whether it can be pressed, and if not, why.
typedef EpubEditCommand = ({VoidCallback? run, String? reason});

/// The editing of the book at [path].
final class EpubEditHost extends ChangeNotifier with WidgetsBindingObserver {
  /// Edits the book [path] of the library [positions] is of; null when the
  /// book is outside any library, which cannot be edited.
  new({
    required this.pane,
    required this.controls,
    required this.phone,
    required this.showPlace,
    required this.reread,
    required this.topLine,
    required this.holdReading,
    required this.look,
  }) {
    controls.onEditingEnded = _backed;
    WidgetsBinding.instance.addObserver(this);
    _draftChanges = EpubDrafts.changes.listen((book) {
      if (book.root == positions?.root && book.path == positions?.keyOf(path)) {
        unawaited(_refresh());
      }
    });
  }

  late final StreamSubscription<void> _draftChanges;

  /// The app is going away, or out of sight: what was written is kept now,
  /// not after the rest.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) unawaited(_session?.settle());
  }

  /// The book's pane, as it is now.
  final EpubPane Function() pane;

  /// The pane's controls and the screen.
  final EpubControls controls;

  /// Whether the window is a phone's: the editor then has the whole screen.
  final bool Function() phone;

  /// Takes the reader to a line of a chapter: its path in the zip, and the
  /// line.
  final void Function(String file, int line) showPlace;

  /// Reads the book again: it changed on disk since it was read. Completes
  /// once the new document is the pane's.
  final Future<void> Function() reread;

  /// The line of the book's text at the top of the reader.
  final int Function() topLine;

  /// The look the book is drawn in, its text being edited too.
  final EpubLook Function() look;

  /// Writes down where the reader is, now: a save is about to move it.
  final VoidCallback holdReading;

  /// The book's absolute path.
  String get path => pane().path;

  /// The library's reading positions; null outside any library.
  ReadingPositions? get positions => pane().positions;

  /// Where the draft is kept.
  EpubDrafts get drafts => pane().drafts;

  String? _cacheDir;
  EpubDocument? _document;
  DiskStamp? _readStamp;
  EpubEditSession? _session;
  EpubEditRefusal? _refusal;
  bool _checked = false;
  bool _editing = false;
  EpubEditStart? _start;
  bool _saving = false;
  String? _attachedPath;
  int _revision = 0;
  bool _refreshing = false;
  bool _refreshAgain = false;
  bool _checking = false;
  bool _again = false;
  StreamSubscription<Set<String>>? _changes;
  EpubSaved? _pending;
  EpubSaveSeams? _seams;
  int _attached = 0;
  Future<void> _ready = Future<void>.value();
  bool _disposed = false;

  /// Whether the book is being edited.
  bool get editing => _editing;

  /// The session of the book, once it has one.
  EpubEditSession? get session => _session;

  /// The book as the reader has it, once it is read.
  EpubDocument? get document => _document;

  /// The file the reader read.
  DiskStamp? get stamp => _readStamp;

  /// The replace in the whole book (#1537).
  late final EpubReplaceHost replace = EpubReplaceHost(this);

  /// Starts for [document], once it is read: the check, the stamp and the
  /// draft.
  void attach(EpubDocument document) {
    reset();
    // What a save left to do is of that book, not of the next one.
    if (_attachedPath != path) _pending = null;
    _attachedPath = path;
    _document = document;
    _ready = _start0(document, ++_attached);
    unawaited(_ready);
  }

  Future<void> _start0(EpubDocument document, int attached) async {
    final file = path;
    final stamp = await DiskStamp.vouchedAsync(file);
    final refusal = positions == null
        ? null
        : await runApart(() => epubEditRefusalOf(file));
    unawaited(drafts.cleanOnce());
    final key = positions?.keyOf(path);
    _cacheDir = await pane().cacheDir();
    final read = key == null || refusal != null
        ? null
        : await drafts.readRevised(positions!.root, key);
    var saved = read?.draft;
    var revision = read?.revision ?? 0;
    if (saved != null) {
      // A save that died after publishing the book left a draft the book
      // already holds: it goes by itself.
      final reconciled = await reconcileDraft(file, saved);
      if (!identical(reconciled, saved)) {
        revision = await drafts.write(reconciled);
        saved = reconciled.isEmpty ? null : reconciled;
      }
    }
    if (_disposed || attached != _attached) return;
    _readStamp = stamp;
    _refusal = refusal;
    _checked = true;
    _revision = revision;
    if (saved != null) _session = _newSession(document, saved, _revision);
    notifyListeners();
  }

  EpubEditSession _newSession(
    EpubDocument document, [
    EpubDraft? draft,
    int revision = 0,
  ]) => EpubEditSession(
    revision: revision,
    path: path,
    root: positions!.root,
    relativePath: positions!.keyOf(path)!,
    chapters: [for (final chapter in document.chapters) chapter.file],
    cacheDir: _cacheDir ?? '',
    drafts: drafts,
    draft: draft,
    expected: _readStamp,
  )..addListener(notifyListeners);

  /// Forgets the book: another is read, or the same again.
  void reset() {
    _session
      ?..editing = false
      ..removeListener(notifyListeners)
      ..dispose();
    _session = null;
    _document = null;
    _checked = false;
    _refusal = null;
    if (_editing) {
      _editing = false;
      controls.endEditing();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    replace.dispose();
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_changes?.cancel());
    unawaited(_draftChanges.cancel());
    controls.onEditingEnded = null;
    reset();
    super.dispose();
  }

  /// What the Edit command of the book is: pressable, or greyed with why.
  EpubEditCommand get command {
    if (positions == null) {
      return (run: null, reason: AppStrings.epubEditNeedsLibrary);
    }
    if (_document == null || !_checked) {
      return (run: null, reason: AppStrings.epubEditChecking);
    }
    final refusal = _refusal;
    if (refusal != null) return (run: null, reason: epubRefusalWords(refusal));
    final root = positions!.root;
    final key = positions!.keyOf(path);
    if (key != null &&
        EpubEditSession.editedElsewhere(root, key, mine: _session)) {
      return (run: null, reason: AppStrings.epubEditElsewhere);
    }
    return (run: () => unawaited(begin()), reason: null);
  }

  /// Why the book cannot be written again with a change that is not of its
  /// text; null when it can. What keeps the text from being edited keeps this
  /// too, and so does a text that is edited, or not saved into the book yet:
  /// its draft is of the file as it is.
  String? get rewriteBar =>
      command.reason ??
      (_editing || (_session?.hasChanges ?? false)
          ? AppStrings.epubRewriteUnsaved
          : null);

  /// The command that has [run] write the book again: pressable, or greyed
  /// with why; null where there is no [run].
  BookRewriteCommand? rewriteOf(ValueChanged<BookRewrite>? run) {
    if (run == null) return null;
    final reason = rewriteBar;
    return (run: reason == null ? run : null, reason: reason);
  }

  /// The menu entry of a selection: Edit from here, where the book can be
  /// edited.
  ReadSelectionAction? selectionAction() {
    if (command.run == null) return null;
    return ReadSelectionAction(
      kind: SelectionCommandKind.edit,
      label: AppStrings.epubEditFromHere,
      onPressed: (selection) =>
          unawaited(begin(line: selection.line, column: selection.start)),
    );
  }

  /// Opens the editor on the line [line] of the book's text; without one, in
  /// the first chapter the draft changed, else where the reader is.
  ///
  /// A book that changed on disk since it was read is read again first, and
  /// the editor opens there, at the same chapter and line.
  Future<void> begin({int? line, int column = 0, bool again = false}) async {
    final document = _document;
    if (document == null || command.run == null || _editing) return;
    final start = _startOf(document, line, column);
    if (start == null) return;
    final now = await DiskStamp.ofAsync(path);
    final known = _readStamp;
    if (_disposed) return;
    if (known != null && !known.sameAs(now)) {
      if (again) return;
      await reread();
      await _ready;
      if (!_disposed) {
        await _open(start, notice: AppStrings.epubEditBookChanged);
      }
      return;
    }
    await _open(start);
  }

  EpubEditStart? _startOf(EpubDocument document, int? line, int column) {
    final changed = _session?.draft?.chapters.keys.toSet() ?? const <String>{};
    final first = [
      for (final chapter in document.chapters)
        if (changed.contains(chapter.file)) chapter.file,
    ].firstOrNull;
    if (line == null && first != null) {
      return (file: first, line: 0, column: 0, notice: null, edited: false);
    }
    final place = document.locationAt(line ?? topLine(), 0);
    if (place == null) return null;
    return (
      file: place.chapter,
      line: place.line,
      column: column,
      notice: null,
      edited: false,
    );
  }

  Future<void> _open(EpubEditStart start, {String? notice}) async {
    if (_document == null || _editing || command.run == null) return;
    // A draft another pane wrote since this one read it is the draft, not
    // what this one holds.
    await _refreshIfBehind();
    final document = _document;
    if (document == null || _editing || command.run == null || _disposed) {
      return;
    }
    (_session ??= _newSession(document, null, _revision)).editing = true;
    _start = (
      file: start.file,
      line: start.line,
      column: start.column,
      notice: notice,
      edited: start.edited,
    );
    _editing = true;
    controls.beginEditing(cover: phone());
    notifyListeners();
  }

  /// The session, held as being edited so that the replace can change the
  /// book's text, or why it cannot be; [release] lets go of it. The book is
  /// not read again meanwhile, whatever changes on disk.
  Future<({EpubEditSession? session, String? reason})> claim() async {
    ({EpubEditSession? session, String? reason}) no(String? why) =>
        (session: null, reason: why);
    if (_saving || command.run == null) return no(command.reason);
    if (!_editing) {
      final known = _readStamp;
      if (known != null && !await known.matchesAsync(path)) {
        if (_disposed) return no(null);
        holdReading();
        await reread();
        return no(AppStrings.epubEditBookChanged);
      }
      await _refreshIfBehind();
    }
    final document = _document;
    if (_disposed || _saving || document == null || command.run == null) {
      return no(_disposed ? null : command.reason);
    }
    _saving = true;
    final session = (_session ??= _newSession(document, null, _revision))
      ..editing = true;
    return (session: session, reason: null);
  }

  /// Lets go of what [claim] held.
  void release() {
    _saving = false;
    if (_disposed) return;
    if (!_editing) _session?.editing = false;
    unawaited(changedOnDisk());
  }

  /// The editor on the first of the [places] a replace changed, lines of the
  /// edited text by chapter, saying [notice]: in the chapter it is on, when
  /// that is one of them.
  Future<void> showReplaced(Map<String, int> places, String notice) async {
    if (_disposed || places.isEmpty) return;
    final here = _editing ? _session?.where?.call().file : null;
    final file = places.containsKey(here) ? here! : places.keys.first;
    final line = places[file]!;
    if (_editing) {
      _session?.goTo?.call(file, line, notice: notice);
      return;
    }
    await _open((
      file: file,
      line: line,
      column: 0,
      notice: null,
      edited: true,
    ), notice: notice);
  }

  /// Whether another session wrote the draft since this one read it.
  Future<bool> _behind() async {
    final key = positions?.keyOf(path);
    if (key == null || _document == null) return false;
    final session = _session;
    if (session != null) return await session.isBehind();
    return _revision != drafts.revisionOf(positions!.root, key);
  }

  /// Makes the session anew from the draft on disk, when it is behind it.
  Future<void> _refreshIfBehind() async {
    if (_editing || !await _behind() || _disposed || _editing) return;
    final document = _document;
    final key = positions?.keyOf(path);
    if (document == null || key == null) return;
    final read = await drafts.readRevised(positions!.root, key);
    if (_disposed || _editing || _document != document) return;
    _session
      ?..editing = false
      ..removeListener(notifyListeners)
      ..dispose();
    _revision = read.revision;
    _session = read.draft == null
        ? null
        : _newSession(document, read.draft, read.revision);
    notifyListeners();
  }

  /// Follows a draft that was written: by this pane's own session, which then
  /// knows it, or by another pane's, and then it is read.
  Future<void> _refresh() async {
    _refreshAgain = true;
    if (_refreshing) return;
    _refreshing = true;
    try {
      while (_refreshAgain && !_disposed) {
        _refreshAgain = false;
        await _refreshIfBehind();
      }
    } finally {
      _refreshing = false;
    }
  }

  /// Throws the draft away, from the strip or the editor's Cancel: not while
  /// another pane edits the book, and not what this session only thinks the
  /// draft is. Whether it did.
  Future<bool> discard() async {
    final session = _session;
    final key = positions?.keyOf(path);
    if (session == null || key == null) return false;
    if (EpubEditSession.editedElsewhere(positions!.root, key, mine: session)) {
      return false;
    }
    if (await session.isBehind()) {
      await _refreshIfBehind();
      return false;
    }
    await session.discard();
    return true;
  }

  /// Back to the reader, at [line] of [file].
  void leave(String file, int line) {
    if (!_editing) return;
    _editing = false;
    _session?.editing = false;
    controls.endEditing();
    unawaited(_session?.settle());
    showPlace(file, line);
    notifyListeners();
  }

  void _backed() {
    // Back took the screen: the editing is over, where the caret was.
    final session = _session;
    final where = session?.where?.call();
    _editing = false;
    session?.editing = false;
    unawaited(session?.settle());
    if (where != null) {
      showPlace(where.file, where.line);
    } else if (_start case final start?) {
      showPlace(start.file, start.line);
    }
    notifyListeners();
  }

  /// The strip over the reader: notes the last save did not bring up to the
  /// book, else changes not saved yet.
  Widget? strip() {
    if (_pending?.plan case final plan?) {
      return EpubSaveNotesStrip(
        count: plan.pending.length,
        onTryAgain: () => unawaited(_tryNotesAgain()),
      );
    }
    final session = _session;
    if (_editing || session == null || !session.hasChanges) return null;
    return EpubEditStrip(
      count: session.changedParagraphs,
      merged: session.draft?.merged ?? false,
      onContinue: () => unawaited(begin()),
      onDiscard: () => unawaited(discard()),
    );
  }

  Future<void> _tryNotesAgain() async {
    final saved = _pending;
    final plan = saved?.plan;
    if (saved == null || plan == null) return;
    EpubFollowReport? report;
    try {
      report = await plan.apply(flushOpen: _seams?.flushOpen);
    } on Object catch (error, stack) {
      _log.error('following the notes failed again: $error\n$stack');
    }
    if (_disposed) return;
    _pending = plan.pending.isEmpty && (report?.complete ?? false)
        ? null
        : EpubSaved(trashed: saved.trashed, plan: plan, report: report);
    notifyListeners();
  }

  /// Where the reader is: the chapter and the line of its text at the top;
  /// null until the book is read.
  EpubLocation? get placeRead => _document?.locationAt(topLine(), 0);

  /// A chapter's name: the contents entry that opens it, else its file.
  String titleOf(String file) {
    final document = _document;
    if (document != null) {
      for (final entry in document.contents) {
        if (document.locationAt(entry.line, 0)?.chapter == file) {
          return entry.title;
        }
      }
    }
    return p.basenameWithoutExtension(file);
  }

  /// Opens the review of the changes, and saves when the writer says so.
  Future<void> save(BuildContext context) async {
    final session = _session;
    final document = _document;
    if (session == null || document == null || _saving || !_editing) return;
    final seams = _seams = await pane().saveSeams?.call();
    if (seams == null || !context.mounted) return;
    _saving = true;
    final messenger = ScaffoldMessenger.maybeOf(context);
    final wide = MediaQuery.sizeOf(context).width >= 700;
    try {
      holdReading();
      await session.settle();
      if (!context.mounted) return;
      final outcome = await showEpubReview(
        context,
        session: session,
        seams: seams,
        bookTitle: document.title,
        titleOf: titleOf,
        wide: wide,
      );
      if (_disposed) return;
      switch (outcome) {
        case EpubReviewBack():
          break;
        case EpubReviewGoTo(:final file, :final line):
          session.goTo?.call(file, line);
        case EpubReviewDiscarded():
          final where = session.where?.call();
          if (where != null) leave(where.file, where.line);
        case EpubReviewChangedOnDisk():
          await _reopen(AppStrings.epubSaveChanged);
        case EpubReviewSaved(:final result):
          await _saved(result, messenger);
      }
    } finally {
      _saving = false;
      // Another copy of the book may have come while the review was open.
      unawaited(changedOnDisk());
    }
  }

  /// The book is saved: the editor goes, the reader reads the new book where
  /// the reader was, and what is still to do is said.
  Future<void> _saved(
    EpubSaved result,
    ScaffoldMessengerState? messenger,
  ) async {
    if (_disposed) return;
    _editing = false;
    _session?.editing = false;
    controls.endEditing();
    _pending = result.complete ? null : result;
    await reread();
    if (_disposed) return;
    notifyListeners();
    if (result.complete) {
      messenger?.showSnackBar(SnackBar(content: Text(AppStrings.epubSaved)));
    }
  }

  /// The book changed on disk while it was edited: the draft goes through the
  /// merge on the new book, and the editor opens again where it was, with
  /// [notice].
  Future<void> _reopen(String notice) async {
    final session = _session;
    final where = session?.where?.call();
    final start = _start;
    _editing = false;
    session?.editing = false;
    controls.endEditing();
    await session?.settle();
    await reread();
    await _ready;
    if (_disposed) return;
    await _open((
      file: where?.file ?? start?.file ?? '',
      line: where?.line ?? start?.line ?? 0,
      column: 0,
      notice: null,
      edited: false,
    ), notice: notice);
  }

  /// Follows [changes], the files changed from outside — absolute paths,
  /// the app's own writes among them: when this book is one, and its file is
  /// not the one that was read, it is read again.
  void follow(Stream<Set<String>>? changes) {
    unawaited(_changes?.cancel());
    _changes = changes?.listen((paths) {
      if (paths.any((changed) => p.equals(changed, path))) {
        unawaited(changedOnDisk());
      }
    });
  }

  /// The book may have changed on disk while it was read or edited, from
  /// outside — a sync. Unless the file is the one that was read, it is read
  /// again where the reader is; while it is edited, the draft goes through
  /// the merge and the editor opens again.
  Future<void> changedOnDisk() async {
    final stamp = _readStamp;
    if (_saving || _disposed || stamp == null) return;
    if (_checking) {
      _again = true;
      return;
    }
    _checking = true;
    try {
      if (await stamp.matchesAsync(path)) return;
      if (_disposed || _saving || !identical(stamp, _readStamp)) return;
      if (_editing) {
        await _reopen(AppStrings.epubEditBookChanged);
      } else {
        holdReading();
        await reread();
      }
    } finally {
      _checking = false;
      if (_again) {
        _again = false;
        unawaited(changedOnDisk());
      }
    }
  }

  /// [reader] with the editor over it while the book is edited. The reader
  /// stays where it is, under, so that leaving puts the reader back as it was.
  /// The editor lists the same [contents], and the replace in the whole book
  /// goes over either.
  Widget wrap(Widget reader, List<ReaderContentsEntry> contents) =>
      replace.wrap(_edited(reader, contents));

  Widget _edited(Widget reader, List<ReaderContentsEntry> contents) {
    final session = _session;
    final document = _document;
    final start = _start;
    if (!_editing || session == null || document == null || start == null) {
      return reader;
    }
    return Stack(
      fit: StackFit.expand,
      children: [
        Offstage(child: reader),
        Positioned.fill(
          child: EpubEditor(
            session: session,
            document: document,
            contents: contents,
            start: start,
            column: pane().column,
            look: look(),
            spellCheck: pane().spellCheck,
            onLeave: leave,
            onSave: (context) => unawaited(save(context)),
            onDiscard: discard,
            onReplace: replace.open,
          ),
        ),
      ],
    );
  }
}
