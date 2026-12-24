/// The notes that link to a note and what each says (#842), over the index.
library;

import 'package:meta/meta.dart' show visibleForTesting;
import 'package:niman/src/core/lru_cache.dart';
import 'package:niman/src/db/dao.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/links/index_changes.dart';
import 'package:niman/src/links/link_spot_slices.dart';
import 'package:niman/src/links/mentions.dart';
import 'package:niman/src/links/resolver.dart';
import 'package:niman/src/whiteboard/whiteboard_mentions.dart';
import 'package:niman/src/whiteboard/whiteboard_path.dart';

/// Lists who links to a note and reads what they say.
abstract interface class MentionSource implements IndexChanges {
  /// The notes that link to the note at library-relative [path] (#842): who
  /// names it, by a link or an embed, a page at a time in path order — the
  /// page after the cursor [after] (null for the first). Empty when the note
  /// is not in the index; [Referrers.next] says where the next page starts.
  Future<Referrers> referrersOf(String path, {int? after});

  /// What the note at [referrerPath] says about the note at [path]: the line
  /// around its first mention, and whether that is an embed.
  /// Read from the referrer's text when asked, once for each revision of it;
  /// [Mention.unread] when the text no longer names the note.
  Future<Mention> mentionIn(String referrerPath, String path);
}

/// [MentionSource] over the `note_links` edges and the referrers' files.
final class MentionReader implements MentionSource {
  /// Reads the edges of [_db], finds mentions with [_resolver] in the links
  /// [_readSpots] gives for a slice of a note, and in what [_readWhiteboard]
  /// gives of a whiteboard of the library at [_root] (both off the UI isolate;
  /// null reads none), and forwards the library's [_changes].
  new(
    this._db,
    this._resolver, {
    this._readSpots,
    this._readWhiteboard,
    this._root,
    this._changes,
  });

  final IndexDatabase _db;
  final LinkResolver _resolver;
  final Future<SpotSlice?> Function(String path, SpotCursor from)? _readSpots;
  final Future<List<WhiteboardSpot>?> Function(String path)? _readWhiteboard;
  final String? _root;
  final Stream<void>? _changes;

  /// How many mentions are kept: a list scrolled through a long way, once
  /// each, and no more than this many.
  static const int kept = 256;

  /// How much of a referrer is read looking for its first mention (#1040):
  /// past it the row says the mention is further down rather than reading a
  /// novel-length note to its end for one line.
  static const int byteBudget = 8 * 1024 * 1024;

  /// How many referrers one page of the notes that link to a note holds.
  static const int referrersShown = 200;

  /// The mentions read, by the referrer, the note it names and the
  /// referrer's revision (its mtime and size, as the index records it).
  final LruCache<(int, int, DateTime, int), Mention> _mentions =
      LruCache<(int, int, DateTime, int), Mention>(kept);

  /// How many mentions are kept now, for the test that holds the cache to
  /// [kept].
  @visibleForTesting
  int get held => _mentions.length;

  @override
  Stream<void> get changes => _changes ?? const Stream<void>.empty();

  @override
  Future<Referrers> referrersOf(String path, {int? after}) async {
    final dao = NoteDao(_db);
    final target = await dao.find(path);
    if (target == null) return Referrers.none;
    final found = await dao.referrers.page(
      target.id,
      limit: referrersShown,
      after: after ?? 0,
    );
    return Referrers([
      for (final r in found.items)
        Referrer(path: r.path, modified: r.modified, size: r.size),
    ], next: found.next);
  }

  @override
  Future<Mention> mentionIn(String referrerPath, String path) async {
    try {
      return await _mentionIn(referrerPath, path);
    } on Object {
      // The index closed under the question (the library is going): the row
      // is left unread rather than the error reaching the frame that drew
      // it.
      return Mention.unread;
    }
  }

  Future<Mention> _mentionIn(String referrerPath, String path) async {
    final read = _readSpots;
    final dao = NoteDao(_db);
    final referrer = await dao.find(referrerPath);
    final target = await dao.find(path);
    if (referrer == null || target == null) return Mention.unread;
    final key = (referrer.id, target.id, referrer.modified, referrer.size);
    final kept = _mentions[key];
    if (kept != null) return kept;
    final Mention? mention;
    if (isWhiteboardPath(referrerPath)) {
      final spots = await _readWhiteboard?.call(referrerPath);
      if (spots == null) return Mention.unread;
      mention = await whiteboardMentionOf(
        spots,
        whiteboardPath: referrerPath,
        targetId: target.id,
        resolver: _resolver,
        root: _root,
      );
    } else {
      if (read == null) return Mention.unread;
      mention = await _firstMention(read, referrerPath, target.id);
    }
    if (mention != null) _mentions[key] = mention;
    return mention ?? Mention.unread;
  }

  /// The first mention of the note [targetId] in [referrerPath], read a
  /// slice at a time and no further than [byteBudget] (#1040); null when a
  /// slice could not be read.
  Future<Mention?> _firstMention(
    Future<SpotSlice?> Function(String path, SpotCursor from) read,
    String referrerPath,
    int targetId,
  ) async {
    var cursor = spotCursorStart;
    while (true) {
      final slice = await read(referrerPath, cursor);
      if (slice == null) return null;
      final found = await _firstNaming(slice.spots, referrerPath, targetId);
      if (found != null) {
        return Mention(context: found.context, embed: found.embed);
      }
      final next = slice.next;
      if (next == null) return Mention.unread;
      if (next.offset >= byteBudget) return Mention.furtherDown;
      cursor = next;
    }
  }

  /// The spot among [spots] to show for the note [targetId]: the first link
  /// that resolves to it, else the first embed that does; null when none.
  Future<LinkSpot?> _firstNaming(
    List<LinkSpot> spots,
    String referrerPath,
    int targetId,
  ) async {
    if (spots.isEmpty) return null;
    final resolved = await _resolver.resolveQueries({
      for (final spot in spots)
        (target: spot.target, from: referrerPath, markdown: spot.markdown),
    });
    final named = <LinkSpot>[
      for (final spot in spots)
        if (resolved[(
              target: spot.target,
              from: referrerPath,
              markdown: spot.markdown,
            )]
            case ResolvedNote(:final note) when note.id == targetId)
          spot,
    ];
    if (named.isEmpty) return null;
    // A link shows the referrer before an embed does.
    return named.firstWhere((s) => !s.embed, orElse: () => named.first);
  }
}
