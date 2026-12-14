/// What a book's pane keeps of its editing (#1535), so that the pane and its
/// state only wire it in: whether the book may be edited and why not, the
/// draft kept of it, the session while it is edited, and the editor over the
/// reader.
library;

import 'dart:async';
import 'dart:isolate';

import 'package:flutter/material.dart';
import 'package:niman/src/core/disk_stamp.dart';
import 'package:niman/src/editor/note_column.dart';
import 'package:niman/src/epub/draft/epub_draft.dart';
import 'package:niman/src/epub/draft/epub_drafts.dart';
import 'package:niman/src/epub/edit/epub_edit_check.dart';
import 'package:niman/src/epub/edit/epub_edit_refusal.dart';
import 'package:niman/src/epub/editing/epub_edit_session.dart';
import 'package:niman/src/epub/epub_document.dart';
import 'package:niman/src/markdown/render/read_selection.dart';
import 'package:niman/src/reading/reading_positions.dart';
import 'package:niman/src/spellcheck/editor_spell_check.dart';
import 'package:niman/src/ui/epub_controls.dart';
import 'package:niman/src/ui/epub_edit/epub_edit_strip.dart';
import 'package:niman/src/ui/epub_edit/epub_edit_words.dart';
import 'package:niman/src/ui/epub_edit/epub_editor.dart';
import 'package:niman/src/ui/strings.dart';

/// The edit command of a book: whether it can be pressed, and if not, why.
typedef EpubEditCommand = ({VoidCallback? run, String? reason});

/// The editing of the book at [path].
final class EpubEditHost extends ChangeNotifier {
  /// Edits the book [path] of the library [positions] is of; null when the
  /// book is outside any library, which cannot be edited.
  new({
    required this.path,
    required this.positions,
    required this.controls,
    required this.cacheDir,
    required this.phone,
    required this.showPlace,
    required this.reread,
    required this.topLine,
    this.drafts = const EpubDrafts.device(),
    this.spellCheck,
    this.column = NoteColumn.off,
  }) {
    controls.onEditingEnded = _backed;
  }

  /// The book's absolute path.
  final String path;

  /// The library's reading positions, whose root the book is in.
  final ReadingPositions? positions;

  /// The pane's controls and the screen.
  final EpubControls controls;

  /// Where the pictures are extracted.
  final Future<String> Function() cacheDir;

  /// Whether the window is a phone's: the editor then has the whole screen.
  final bool Function() phone;

  /// Takes the reader to a line of a chapter: its path in the zip, and the
  /// line.
  final void Function(String file, int line) showPlace;

  /// Reads the book again: it changed on disk since it was read.
  final VoidCallback reread;

  /// The line of the book's text at the top of the reader.
  final int Function() topLine;

  /// Where the draft is kept.
  final EpubDrafts drafts;

  /// The app's spelling.
  final EditorSpellCheck? spellCheck;

  /// The note column the text is set in.
  final NoteColumn column;

  String? _cacheDir;
  EpubDocument? _document;
  DiskStamp? _readStamp;
  EpubEditSession? _session;
  EpubEditRefusal? _refusal;
  bool _checked = false;
  bool _editing = false;
  EpubEditStart? _start;
  int _attached = 0;
  bool _disposed = false;

  /// Whether the book is being edited.
  bool get editing => _editing;

  /// The session of the book, once it has one.
  EpubEditSession? get session => _session;

  /// Starts for [document], once it is read: the check, the stamp and the
  /// draft.
  void attach(EpubDocument document) {
    reset();
    _document = document;
    unawaited(_start0(document, ++_attached));
  }

  Future<void> _start0(EpubDocument document, int attached) async {
    final stamp = await DiskStamp.ofAsync(path);
    final refusal = positions == null
        ? null
        : await Isolate.run(() => epubEditRefusalOf(path));
    final key = positions?.keyOf(path);
    _cacheDir = await cacheDir();
    final saved = key == null || refusal != null
        ? null
        : await drafts.read(positions!.root, key);
    if (_disposed || attached != _attached) return;
    _readStamp = stamp;
    _refusal = refusal;
    _checked = true;
    if (saved != null) _session = _newSession(document, saved);
    notifyListeners();
  }

  EpubEditSession _newSession(EpubDocument document, [EpubDraft? draft]) =>
      EpubEditSession(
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
      ?..removeListener(notifyListeners)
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
    return (run: () => unawaited(begin()), reason: null);
  }

  /// The menu entry of a selection: Edit from here, where the book can be
  /// edited.
  ReadSelectionAction? selectionAction() {
    if (command.run == null) return null;
    return ReadSelectionAction(
      label: AppStrings.epubEditFromHere,
      onPressed: (selection) =>
          unawaited(begin(line: selection.line, column: selection.start)),
    );
  }

  /// Opens the editor on the line [line] of the book's text; without one, in
  /// the first chapter the draft changed, else where the reader is.
  Future<void> begin({int? line, int column = 0}) async {
    final document = _document;
    if (document == null || command.run == null || _editing) return;
    final now = await DiskStamp.ofAsync(path);
    final known = _readStamp;
    if (_disposed) return;
    if (known != null && !known.sameAs(now)) {
      reread();
      return;
    }
    final session = _session ??= _newSession(document);
    final changed = session.draft?.chapters.keys.toSet() ?? const <String>{};
    final first = [
      for (final chapter in document.chapters)
        if (changed.contains(chapter.file)) chapter.file,
    ].firstOrNull;
    final EpubEditStart start;
    if (line == null && first != null) {
      start = (file: first, line: 0, column: 0);
    } else {
      final place = document.locationAt(line ?? topLine(), 0);
      if (place == null) return;
      start = (file: place.chapter, line: place.line, column: column);
    }
    _start = start;
    _editing = true;
    controls.beginEditing(cover: phone());
    notifyListeners();
  }

  /// Back to the reader, at [line] of [file].
  void leave(String file, int line) {
    if (!_editing) return;
    _editing = false;
    controls.endEditing();
    unawaited(_session?.settle());
    showPlace(file, line);
    notifyListeners();
  }

  void _backed() {
    // Back took the screen: the editing is over, where the caret was.
    final start = _start;
    _editing = false;
    unawaited(_session?.settle());
    if (start != null) showPlace(start.file, start.line);
    notifyListeners();
  }

  /// The strip over the reader while there are changes not saved.
  Widget? strip() {
    final session = _session;
    if (_editing || session == null || !session.hasChanges) return null;
    return EpubEditStrip(
      count: session.changedParagraphs,
      merged: session.draft?.merged ?? false,
      onContinue: () => unawaited(begin()),
      onDiscard: () => unawaited(session.discard()),
    );
  }

  /// [reader] with the editor over it while the book is edited. The reader
  /// stays where it is, under, so that leaving puts the reader back as it was.
  Widget wrap(Widget reader) {
    final session = _session;
    final document = _document;
    final start = _start;
    if (!_editing || session == null || document == null || start == null) {
      return reader;
    }
    return Stack(
      children: [
        Offstage(child: reader),
        Positioned.fill(
          child: EpubEditor(
            session: session,
            document: document,
            start: start,
            column: column,
            spellCheck: spellCheck,
            onLeave: leave,
          ),
        ),
      ],
    );
  }
}
