/// Wiki-target and Markdown-href resolution (design.md: links/resolver.dart).
///
/// Resolution runs against the index only — `note_stems` is a
/// `COLLATE NOCASE` keyed table, so a lookup is O(log n) and never walks
/// the tree. Resolution order (M3 plan): exact stem → unique? → path-prefix
/// filter (the target itself qualifies the stem) → the caller's ambiguous
/// picker.
library;

import 'package:niman/src/core/files.dart' show isMarkdownNote;
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/links/link_path.dart';

/// The normalized stem of a note file name: lowercased, with the `.md`
/// extension (case-insensitive) stripped. `My Note.md` → `my note`.
///
/// The indexer stores these in `note_stems` (source `file`) on
/// insert/rename/delete; the resolver looks them up with the same function,
/// so both sides agree on the text.
String noteStem(String name) {
  var n = name.toLowerCase();
  if (n.endsWith('.md')) n = n.substring(0, n.length - 3);
  return n;
}

/// The outcome of resolving a link target.
sealed class ResolveResult {
  /// Creates a result.
  const new();
}

/// The target is one note (exactly one candidate).
final class ResolvedNote extends ResolveResult {
  /// Creates a resolved result for [note], optionally with a heading
  /// anchor (`note.md#Heading`).
  const new({required this.note, this.heading});

  /// The resolved note row.
  final Note note;

  /// The anchor text after `#` (null when there is none).
  final String? heading;
}

/// The target is a heading anchor in the current note (`#Heading`).
final class LocalAnchor extends ResolveResult {
  /// Creates a local-anchor result for [heading].
  const new({required this.heading});

  /// The anchor text.
  final String heading;
}

/// The target matches more than one note; the caller shows a picker.
final class AmbiguousNote extends ResolveResult {
  /// Creates an ambiguous result with [candidates] (shortest path first).
  const new({required this.candidates});

  /// Candidate note rows.
  final List<Note> candidates;
}

/// No note matches the target (a dead link — M3 has no dead-link UI yet).
final class UnresolvedNote extends ResolveResult {
  /// Creates an unresolved result for the raw [target] text.
  const new({required this.target});

  /// The target as the user wrote it.
  final String target;
}

/// The link points outside the library (an http/https or other URL).
final class ExternalLink extends ResolveResult {
  /// Creates an external result for [url].
  const new({required this.url});

  /// The URL to open.
  final String url;
}

/// Resolves wiki targets (`[[…]]` target part) and markdown hrefs against
/// the note index — the source the UI talks to; [LinkResolver] is the
/// production implementation over drift, widget tests inject a fake.
abstract interface class LinkSource {
  /// Resolves a wiki target (the `[[…]]` content without brackets, e.g.
  /// `note`, `folder/note`, `note.md`).
  ///
  /// [from] is the library-relative path of the note the link is written
  /// in, when it is known: a `..` in the target walks from that note's
  /// folder (#491). A leading `/` is the library root whatever [from] is.
  Future<ResolveResult> resolveWiki(String target, {String? from});

  /// Resolves a markdown `[text](href)`.
  ///
  /// [from] is as for [resolveWiki]; here it also makes a plain relative
  /// path (`a.md`, `sub/a.md`) prefer the note beside the linking one, the
  /// way Markdown reads a path.
  Future<ResolveResult> resolveMarkdown(String href, {String? from});
}

/// One link to resolve in a batch ([LinkResolver.resolveQueries]): the
/// `target` as written, the library-relative path of the note it is written
/// in (`from`, null when unknown), and whether it is a Markdown href rather
/// than a wiki target.
typedef LinkQuery = ({String target, String? from, bool markdown});

/// Resolves many links at once, each with the note it is written in: the
/// batched side of [LinkResolver], for a reader that holds a few thousand
/// links (the tasks of `todo.txt`, #1152) and cannot ask for them one by one.
abstract interface class QueryResolver {
  /// Resolves [queries] in as few lookups as the index allows; the result is
  /// keyed by the query, one entry for each distinct one.
  Future<Map<LinkQuery, ResolveResult>> resolveQueries(
    Iterable<LinkQuery> queries,
  );
}

/// Resolves wiki targets (`[[…]]` target part) and markdown hrefs against
/// the note index. Not a DAO and not stateful: callers create one per use.
final class LinkResolver implements LinkSource, QueryResolver {
  /// Creates a resolver over the drift [IndexDatabase].
  const new(this._db);

  final IndexDatabase _db;

  /// The links [resolveQueries] works on before it lets a frame by.
  static const int _batch = 500;

  @override
  Future<ResolveResult> resolveWiki(String target, {String? from}) {
    return _resolvePath(
      target,
      LinkPaths.read(target, from: from, beside: false),
      from: from,
    );
  }

  @override
  Future<ResolveResult> resolveMarkdown(String href, {String? from}) {
    final h = href.trim();
    if (h.isEmpty) return Future.value(UnresolvedNote(target: href));
    if (LinkPaths.hasScheme(h)) return Future.value(ExternalLink(url: h));
    if (h.startsWith('#')) {
      return Future.value(LocalAnchor(heading: LinkPaths.localHeading(h)));
    }
    final read = LinkPaths.markdownTarget(h);
    // A file: a note, or one that is not (a PDF, a book, a picture).
    if (read == null) return Future.value(UnresolvedNote(target: h));
    return _resolvePath(
      _written(read),
      LinkPaths.readPath(
        read.path,
        fragment: read.fragment,
        from: from,
        beside: true,
      ),
      from: from,
    );
  }

  /// A Markdown target as one text, for a result to name what was asked:
  /// the path, then `#` and the fragment. Only for naming — it is never
  /// read back, the two parts are kept apart to resolve.
  static String _written(MarkdownTarget target) => target.fragment == null
      ? target.path
      : '${target.path}#${target.fragment}';

  /// Resolves a path-style target: exact stem first (indexed, O(log n)),
  /// then the same-stem candidates filtered by the target's own path
  /// prefix — the "shortest unique path prefix" rule — so `[[a/note]]`
  /// beats `[[note]]` when both `a/note.md` and `b/note.md` exist.
  ///
  /// [raw] is the target as asked, to name it in an unresolved result; [spec]
  /// is it read ([LinkPaths.read]), null when it names nothing. A
  /// `#fragment` (markdown hrefs) is already split off and rides along on
  /// the result.
  Future<ResolveResult> _resolvePath(
    String raw,
    LinkSpec? spec, {
    String? from,
  }) async {
    if (LinkPaths.clean(raw).isEmpty) return UnresolvedNote(target: raw);
    if (spec == null) return UnresolvedNote(target: raw);
    final t = spec.t;
    if (t.isEmpty) {
      return LocalAnchor(heading: spec.heading ?? '');
    }
    final stem = _lastSegment(t);
    final stems = await (_db.select(
      _db.noteStems,
    )..where((s) => s.stem.isIn(LinkPaths.stemVariants(stem)))).get();
    if (stems.isEmpty) return UnresolvedNote(target: raw);
    final ids = <int>{for (final s in stems) s.noteId};
    final notes = await (_db.select(
      _db.notes,
    )..where((n) => n.id.isIn(ids))).get();
    final outcome = _resolveFromCandidates(raw: raw, spec: spec, notes: notes);
    return outcome is AmbiguousNote
        ? _beside(spec, from, {
                for (final n in notes) n.path.toLowerCase(): n,
              }) ??
              outcome
        : outcome;
  }

  /// Resolves many targets in a few queries (the indexer's content pass:
  /// one stems lookup for every distinct last segment, one notes lookup,
  /// then the same per-target rules — exact stem → unique? → path-prefix
  /// filter → ambiguous — applied in Dart). Same results as calling
  /// [resolveWiki] per target, at a fraction of the query count.
  ///
  /// Every target is read as written in the note at [from] (null when not
  /// known), as a Markdown href when [markdown] is set; the result is keyed
  /// by the target. Links from several notes go through [resolveQueries].
  Future<Map<String, ResolveResult>> resolveBatch(
    Iterable<String> targets, {
    String? from,
    bool markdown = false,
  }) async {
    final queries = [
      for (final t in targets) (target: t, from: from, markdown: markdown),
    ];
    final resolved = await resolveQueries(queries);
    return {for (final q in queries) q.target: resolved[q]!};
  }

  /// [query] read into what it names, null when it names nothing.
  ///
  /// A Markdown href is read as opening it reads it: percent-decoded, its
  /// path and its fragment kept apart.
  static LinkSpec? _specOf(LinkQuery query) {
    final written = query.target;
    if (query.markdown) {
      final read = LinkPaths.markdownTarget(written.trim());
      return read == null || LinkPaths.clean(read.path).isEmpty
          ? null
          : LinkPaths.readPath(
              read.path,
              fragment: read.fragment,
              from: query.from,
              beside: true,
            );
    }
    return LinkPaths.clean(written).isEmpty
        ? null
        : LinkPaths.read(written, from: query.from, beside: false);
  }

  /// The last segment of the read path [t]: the stem a note answers to.
  static String _lastSegment(String t) =>
      t.contains('/') ? t.substring(t.lastIndexOf('/') + 1) : t;

  /// The stems in `note_stems` a note has to carry for [query] to resolve to
  /// it — what [resolveQueries] looks the link up by — or none for a link
  /// that no note can ever answer (an anchor, a path that climbs out of the
  /// library). The index of dangling links keys on them (#974).
  static Set<String> stemsOf(LinkQuery query) {
    final spec = _specOf(query);
    if (spec == null || spec.t.isEmpty) return const <String>{};
    return LinkPaths.stemVariants(_lastSegment(spec.t));
  }

  /// Resolves many links, each with the note it is written in, in as few
  /// queries as [resolveBatch]: one stems lookup per distinct last segment,
  /// one notes lookup, then the per-link rules in Dart (#491).
  ///
  /// With [filesOnly] a note is no candidate: what asks can only name a file
  /// (a picture in HTML, a property, #1579), and a `map.png.md` beside
  /// `map.png` is not a second one.
  @override
  Future<Map<LinkQuery, ResolveResult>> resolveQueries(
    Iterable<LinkQuery> queries, {
    bool filesOnly = false,
  }) async {
    final out = <LinkQuery, ResolveResult>{};
    final byStem = <String, List<(LinkQuery, LinkSpec)>>{};
    // Reading the targets and choosing among the notes is work of the UI
    // isolate, so a long batch, a project's own two thousand links, lets a
    // frame by between one part of it and the next.
    var worked = 0;
    for (final query in queries) {
      if (out.containsKey(query)) continue;
      if (++worked % _batch == 0) await Future<void>.delayed(Duration.zero);
      final spec = _specOf(query);
      if (spec == null) {
        out[query] = UnresolvedNote(target: query.target);
        continue;
      }
      if (spec.t.isEmpty) {
        out[query] = LocalAnchor(heading: spec.heading ?? '');
        continue;
      }
      (byStem[_lastSegment(spec.t)] ??= <(LinkQuery, LinkSpec)>[]).add((
        query,
        spec,
      ));
    }
    // One lookup of the stems of every group, and one of the notes they
    // name, each in chunks the statement can bind (#1036): the statements
    // do not grow with the number of distinct targets, as a pair per target
    // did — a note with five hundred links was a thousand round trips on
    // the index's one connection.
    final variants = <String, Set<String>>{
      for (final stem in byStem.keys)
        stem: {for (final v in LinkPaths.stemVariants(stem)) v.toLowerCase()},
    };
    final idsByStem = <String, Set<int>>{};
    for (final chunk in _chunks({for (final v in variants.values) ...v})) {
      final rows = await (_db.select(
        _db.noteStems,
      )..where((s) => s.stem.isIn(chunk))).get();
      for (final row in rows) {
        (idsByStem[row.stem.toLowerCase()] ??= <int>{}).add(row.noteId);
      }
    }
    final notesById = <int, Note>{};
    for (final chunk in _chunks({for (final ids in idsByStem.values) ...ids})) {
      final rows = await (_db.select(
        _db.notes,
      )..where((n) => n.id.isIn(chunk))).get();
      for (final note in rows) {
        if (filesOnly && isMarkdownNote(note.name)) continue;
        notesById[note.id] = note;
      }
    }
    for (final MapEntry(key: stem, value: group) in byStem.entries) {
      final ids = <int>{for (final v in variants[stem]!) ...?idsByStem[v]};
      // The same name asked by many notes is answered once: a `cover.jpg` in
      // ten thousand folders is as many candidates to sort.
      final answers = <(String, LinkSpec), ResolveResult>{};
      late final byPath = <String, Note>{
        for (final note in [for (final id in ids) ?notesById[id]])
          note.path.toLowerCase(): note,
      };
      for (final (query, spec) in group) {
        if (++worked % _batch == 0) await Future<void>.delayed(Duration.zero);
        final answer = answers.putIfAbsent((query.target, spec), () {
          // The rules sort the candidates in place: each its own list.
          final notes = [for (final id in ids) ?notesById[id]];
          return notes.isEmpty
              ? UnresolvedNote(target: query.target)
              : _resolveFromCandidates(
                  raw: query.target,
                  spec: spec,
                  notes: notes,
                );
        });
        out[query] = answer is AmbiguousNote
            ? _beside(spec, query.from, byPath) ?? answer
            : answer;
      }
    }
    return out;
  }

  /// [values] in lists a `WHERE … IN (…)` can bind: SQLite binds 999
  /// variables by default.
  static Iterable<List<T>> _chunks<T>(Set<T> values) sync* {
    const size = 500;
    final all = values.toList();
    for (var i = 0; i < all.length; i += size) {
      yield all.sublist(i, i + size > all.length ? all.length : i + size);
    }
  }

  /// Of several files a name or a path [spec] fits, the one beside the note at
  /// [from], which is the one drawn there (`resolveEmbedPath`, #1579); null
  /// when it is none of [byPath], its candidates by lowercased path. Never a
  /// note: which of two notes a name means is asked.
  static ResolvedNote? _beside(
    LinkSpec spec,
    String? from,
    Map<String, Note> byPath,
  ) {
    final folder = LinkPaths.folderOf(from);
    if (spec.exact || folder == null) return null;
    final note = byPath[[...folder, spec.t].join('/')];
    return note == null
        ? null
        : ResolvedNote(note: note, heading: spec.heading);
  }

  /// The pure resolution tail over gathered candidates: same rules for the
  /// single-target and batched paths.
  ResolveResult _resolveFromCandidates({
    required String raw,
    required LinkSpec spec,
    required List<Note> notes,
  }) {
    final (:t, :heading, :exact, :near, :noted) = spec;
    // Shortest path first (a bare `[[note]]` picks the closest name); ties
    // in length are alphabetical.
    notes.sort((a, b) {
      final byLen = a.path.length.compareTo(b.path.length);
      return byLen != 0 ? byLen : a.path.compareTo(b.path);
    });
    // `map.png` is the file of that name before it is the note
    // `map.png.md`, and the other way round with `.md` written out (#1579).
    List<Note> fitting(String target, {bool exact = false}) {
      final all = [
        for (final n in notes)
          if (LinkPaths.pathMatches(n.path, target, exact: exact)) n,
      ];
      final meant = [
        for (final n in all)
          if (isMarkdownNote(n.name) == noted) n,
      ];
      return meant.isEmpty ? all : meant;
    }

    // A Markdown path is the note beside the linking one when there is one.
    if (near != null) {
      final beside = fitting(near, exact: true);
      if (beside.isNotEmpty) {
        return ResolvedNote(note: beside.first, heading: heading);
      }
    }
    // A leading `/` or a `..` names one path, whole: there is no tail, and
    // no bare stem for the shortcut below to hand to an unrelated note
    // (#330).
    if (exact) {
      final named = fitting(t, exact: true);
      if (named.isEmpty) return UnresolvedNote(target: raw);
      return named.length == 1
          ? ResolvedNote(note: named.single, heading: heading)
          : AmbiguousNote(candidates: named);
    }
    // A bare stem with one candidate resolves to it; a target that names a
    // path still has to name it — with a single candidate the shortcut used
    // to hand back the only note there was, so a stale `[[a/note]]` opened
    // an unrelated `xa/note.md` (#330).
    if (notes.length == 1 && !t.contains('/')) {
      return ResolvedNote(note: notes.single, heading: heading);
    }
    // Same-stem candidates: qualify by the target's path prefix.
    final qualified = fitting(t);
    if (qualified.length == 1) {
      return ResolvedNote(note: qualified.single, heading: heading);
    }
    if (qualified.length > 1) {
      // A file named by its whole path from the root is that one, as it is
      // drawn (`resolveEmbedPath`): others only end the same way (#1579).
      final whole = <Note>[
        for (final n in qualified)
          if (n.path.toLowerCase() == t) n,
      ];
      return whole.length == 1
          ? ResolvedNote(note: whole.single, heading: heading)
          : AmbiguousNote(candidates: qualified);
    }
    // A path-qualified target that matches no note is a dead link; a bare
    // stem target still gets the picker over all of its candidates.
    return t.contains('/')
        ? UnresolvedNote(target: raw)
        : AmbiguousNote(candidates: notes);
  }
}
