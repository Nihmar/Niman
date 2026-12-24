/// The first lines of the notes a whiteboard's cards show (#1609), read once
/// each and kept for about a screenful of cards.
library;

import 'dart:async';

import 'package:niman/src/core/lru_cache.dart';
import 'package:niman/src/links/library_links.dart';
import 'package:niman/src/links/note_preview_text.dart';
import 'package:niman/src/whiteboard/whiteboard_document.dart';

/// The previews of one open whiteboard.
final class WhiteboardPreviews {
  /// Previews read through [source], null where there is no library.
  new({required this.source});

  /// What reads a note's first lines.
  final LibraryLinks? Function() source;

  final LruCache<String, Future<NotePreviewText?>> _kept = LruCache(256);
  final Set<String> _missing = {};

  /// How many times the previews were let go: what a card drawn from them
  /// compares.
  int get reading => _reading;
  int _reading = 0;

  /// The first lines of the note [node] shows, or null when it shows none.
  Future<NotePreviewText?>? of(WhiteboardNode node) {
    final path = node.file ?? '';
    final links = source();
    if (!node.isFile || !isNote(path) || links == null) return null;
    final kept = _kept[path];
    if (kept != null) return kept;
    final read = _kept[path] = links.previewText(path);
    unawaited(
      read.then(
        (text) => text == null ? _missing.add(path) : _missing.remove(path),
        onError: (_) => _missing.add(path),
      ),
    );
    return read;
  }

  /// Whether the note [node] shows was looked for and not found.
  bool isMissing(WhiteboardNode node) =>
      node.isFile && _missing.contains(node.file);

  /// Reads the notes again: they may have changed while another tab was in
  /// front.
  void clear() {
    _kept.clear();
    _missing.clear();
    _reading++;
  }

  /// Whether the file at [path] is a Markdown note.
  static bool isNote(String path) {
    final lower = path.toLowerCase();
    return lower.endsWith('.md') || lower.endsWith('.markdown');
  }
}
