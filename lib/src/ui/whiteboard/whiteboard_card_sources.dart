/// Where a whiteboard's cards find their files (#1609): the one place that
/// turns a path written in a `.canvas` file into a file of the library.
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/links/embed_path.dart';
import 'package:niman/src/links/library_links.dart';
import 'package:niman/src/preview/math_cache.dart';
import 'package:niman/src/shelf/book_kind.dart';
import 'package:niman/src/shelf/covers/cover_request.dart';
import 'package:niman/src/shelf/shelf_book.dart';
import 'package:niman/src/ui/file_family.dart';
import 'package:niman/src/ui/file_icon.dart';
import 'package:niman/src/ui/link_preview/link_preview_body.dart';
import 'package:niman/src/ui/note_services.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_card_file.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_held.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_project.dart';
import 'package:niman/src/whiteboard/whiteboard_note_content.dart';
import 'package:niman/src/whiteboard/whiteboard_targets.dart';
import 'package:path/path.dart' as p;

/// The files of one open whiteboard, looked for as its cards come on screen.
///
/// What the cards of one frame ask for is asked of the index in one batch.
/// While a card is on screen it follows its file: the library's index
/// changing — a note edited, renamed, deleted, brought back — looks again.
/// The surface makes one and disposes of it.
final class WhiteboardCardSources {
  /// The sources of the whiteboard at library-relative [whiteboard], from
  /// what the library lends.
  new({
    required this.whiteboard,
    required this._services,
    this.kept = 128,
    this.held,
  }) : _links = _services.linkSource {
    _changes = _links?.changes.listen((_) => _lookAgain());
    if (_services.projects case final projects?) {
      project = WhiteboardProject(
        state: projects.state,
        whiteboard: whiteboard,
      );
    }
  }

  /// The whiteboard's library-relative path.
  final String whiteboard;

  /// How many files that no card shows any more are remembered, so that a
  /// card panned back into view is drawn at once.
  final int kept;

  /// The pictures already decoded, for a drawing of one frame; null on a
  /// surface, whose cards read theirs as they come on screen.
  final WhiteboardHeld? held;

  /// The project the whiteboard is in, in a library with projects (#1617).
  WhiteboardProject? project;

  final NoteServices _services;
  final LibraryLinks? _links;
  StreamSubscription<void>? _changes;

  /// The formulas of the cards, typeset once.
  final MathCache mathCache = MathCache();

  // In the order they were last asked for: the first is let go of first.
  final Map<(String, String), _Entry> _entries = {};
  final Set<_Entry> _waiting = {};
  bool _scheduled = false;
  bool _looking = false;
  Completer<void>? _idle;
  bool _disposed = false;

  static const AppLogger _log = AppLogger(name: 'whiteboard-cards');

  /// How many files are remembered now.
  @visibleForTesting
  int get remembered => _entries.length;

  /// The library's absolute root; null outside one.
  String? get root => _services.libraryRoot;

  /// Where a book's cover is asked for; null where there is no Shelf.
  BookCoverSource? get covers => _services.bookCovers;

  /// The file a card names as [written], followed while it is listened to.
  ///
  /// [content] asks for what a near card shows of it too, the note's text
  /// from [subpath] or the book; a far one only needs to know the file is
  /// there.
  ValueListenable<WhiteboardCardFile> fileOf(
    String written, {
    String? subpath,
    bool content = false,
  }) {
    final key = (written, subpath ?? '');
    final entry = _entries.remove(key) ?? _Entry(written, subpath);
    _entries[key] = entry;
    final wantsMore = content && !entry.content;
    entry.content = entry.content || content;
    if (_links == null) {
      if (!entry.asked) {
        entry
          ..asked = true
          ..value = WhiteboardCardFile.found(written);
      }
    } else if (!entry.asked || wantsMore) {
      entry.asked = true;
      _look(entry);
    }
    _forget();
    return entry;
  }

  /// The library-relative path of the file named as [written], looked for
  /// now; null when the library has none.
  Future<String?> pathOf(String written) async {
    final links = _links;
    if (links == null) return written;
    return (await _resolve({written}, links))[written];
  }

  /// The library-relative paths of the files named as [written], those the
  /// library has.
  Future<Set<String>> pathsOf(Set<String> written) async {
    final links = _links;
    if (links == null || written.isEmpty) return written;
    return {...(await _resolve(written, links)).values};
  }

  /// Looked for as the index does, so a card opens the file its link goes to.
  Future<Map<String, String>> _resolve(
    Set<String> written,
    LibraryLinks links,
  ) => resolveCanvasFiles(
    written,
    links,
    root: root,
    whiteboardPath: whiteboard,
  );

  /// The absolute path of the library-relative [path].
  String? absolute(String path) {
    final root = this.root;
    return root == null ? null : p.join(root, path);
  }

  /// The absolute path of the picture a text card embeds as [target].
  Future<String?> embedOf(String target) async {
    final root = this.root;
    if (root == null) return null;
    return await resolveEmbedPath(
      target,
      p.join(root, whiteboard),
      root,
      _links,
    );
  }

  /// Lets go of the library: nothing is looked for any more.
  void dispose() {
    _disposed = true;
    unawaited(_changes?.cancel());
    _waiting.clear();
    for (final entry in _entries.values) {
      // One still drawn is let go of by its card.
      if (!entry.watched) entry.dispose();
    }
    _entries.clear();
    mathCache.dispose();
    // A card still drawn stops listening after this.
    final project = this.project;
    if (project != null) scheduleMicrotask(project.dispose);
  }

  /// Completes when every file asked for so far has been looked for and read.
  Future<void> settled() async {
    await project?.settled;
    while ((_scheduled || _looking) && !_disposed) {
      await (_idle ??= Completer<void>()).future;
    }
  }

  void _forget() {
    if (_entries.length <= kept) return;
    final idle = [
      for (final MapEntry(:key, :value) in _entries.entries)
        if (!value.watched && !_waiting.contains(value)) key,
    ];
    // The last ones were asked for by the frame being built, and are not
    // listened to yet.
    if (idle.length > kept) {
      idle.take(idle.length - kept).forEach(_entries.remove);
    }
  }

  void _lookAgain() {
    if (_disposed) return;
    _entries.removeWhere((_, entry) {
      if (entry.watched) return false;
      // Asked anew when it comes back on screen.
      return !_waiting.contains(entry);
    });
    _entries.values.forEach(_look);
  }

  void _look(_Entry entry) {
    _waiting.add(entry);
    if (_scheduled || _looking) return;
    _scheduled = true;
    // Once the frame asking has asked for all of its cards.
    scheduleMicrotask(() {
      _scheduled = false;
      unawaited(_lookForAll());
    });
  }

  Future<void> _lookForAll() async {
    final links = _links;
    if (links == null || _looking) return;
    _looking = true;
    try {
      while (_waiting.isNotEmpty && !_disposed) {
        final batch = _waiting.toList();
        _waiting.clear();
        await _lookFor(batch, links);
      }
    } finally {
      _looking = false;
      _idle?.complete();
      _idle = null;
    }
  }

  Future<void> _lookFor(List<_Entry> batch, LibraryLinks links) async {
    final Map<String, String> found;
    try {
      found = await _resolve({for (final entry in batch) entry.written}, links);
    } on Object catch (error) {
      // The library closed under the question: what is shown stays.
      _log.warning('card files not looked for: $error');
      return;
    }
    if (_disposed) return;
    final read = <Future<void>>[];
    for (final entry in batch) {
      final path = found[entry.written];
      if (path == null) {
        entry
          ..text = null
          ..value = const WhiteboardCardFile.missing();
        continue;
      }
      // What was read of it stays on screen until it is read again.
      final before = entry.value;
      entry.value = before.path == path
          ? before
          : WhiteboardCardFile.found(path);
      if (entry.content) read.add(_read(entry, path, links));
    }
    await Future.wait(read);
  }

  Future<void> _read(_Entry entry, String path, LibraryLinks links) async {
    try {
      if (fileFamilyOf(path) == FileFamily.note) {
        final text = (await links.previewText(path))?.text ?? '';
        if (_disposed) return;
        if (entry.text == text && entry.value.path == path) {
          if (entry.value.note != null) return;
        }
        entry
          ..text = text
          ..value = WhiteboardCardFile.found(
            path,
            note: WhiteboardNoteContent.of(
              text,
              path: path,
              startLine: anchorLineOf(text, _anchorOf(entry.subpath)),
            ),
          );
      } else if (BookKind.of(path) != null) {
        final book = await _services.bookAt?.call(path);
        if (_disposed || book == null) return;
        final before = entry.value.book;
        if (before != null && _same(before, book)) return;
        entry.value = WhiteboardCardFile.found(path, book: book);
      }
    } on Object catch (error) {
      _log.warning('card file not read: $error');
    }
  }

  static bool _same(ShelfBook a, ShelfBook b) =>
      a.id == b.id &&
      a.path == b.path &&
      a.fingerprint == b.fingerprint &&
      a.title == b.title &&
      listEquals(a.authors, b.authors);

  /// The anchor of a card's `subpath`, which is written with its `#`.
  static String? _anchorOf(String? subpath) {
    final written = subpath?.trim() ?? '';
    if (written.isEmpty) return null;
    return written.startsWith('#') ? written.substring(1) : written;
  }
}

/// One file asked for, and the cards that follow it.
final class _Entry extends ValueNotifier<WhiteboardCardFile> {
  new(this.written, this.subpath) : super(const WhiteboardCardFile.looking());

  final String written;
  final String? subpath;

  /// Whether it was looked for.
  bool asked = false;

  /// Whether a card near enough to show what is in it asked for it.
  bool content = false;

  /// The note's text as last read, not read into a card again when the same.
  String? text;

  bool get watched => hasListeners;
}
