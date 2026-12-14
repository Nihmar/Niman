import 'dart:async';

import 'package:niman/src/search/passage_needle.dart';
import 'package:niman/src/search/passage_set.dart';
import 'package:niman/src/search/search_repo.dart';

/// The passages of the hits on screen (#1505): read from each note once for
/// the words the results were searched for, and which rows have their other
/// passages open.
///
/// A row asks when it is built and is answered with the same read however
/// often it is built again — scrolled away and back, or the list redrawn —
/// so a rebuild never reads a note. The reads belong to the words: results
/// for other words drop them, and the reads of a query that is gone land
/// on rows that are gone. The index's changes drop them too: a note that was
/// rewritten is read again by the next run of the same query, not shown with
/// the count it had.
final class SearchPassageReads {
  /// Reads through the source [source] gives, when it has one.
  new({required this.source});

  /// The search source, or null while there is none.
  final SearchSource? Function() source;

  SearchSource? _heard;
  StreamSubscription<void>? _changes;
  List<PassageNeedle> _needles = const [];
  final Map<String, Future<PassageSet?>> _reads = {};
  final Set<String> _open = {};

  /// What the results on screen look for.
  List<PassageNeedle> get needles => _needles;

  /// Results landed for [needles]. A [fresh] result set — another query, not
  /// the same one run again — has every row closed; other words than the ones
  /// before drop what was read for them.
  void landed(List<PassageNeedle> needles, {required bool fresh}) {
    if (!_same(_needles, needles)) _reads.clear();
    _needles = needles;
    if (fresh) _open.clear();
  }

  /// The passages of [hit], read once for the words searched for; null when
  /// there are none to look for.
  Future<PassageSet?>? of(SearchHit hit) {
    final source = this.source();
    if (_needles.isEmpty || source == null) return null;
    _listen(source);
    final needles = _needles;
    return _reads.putIfAbsent(hit.path, () => source.passages(hit, needles));
  }

  /// The words to open the note of [hit] at: [terms], and the forms of them
  /// the note holds (#1508) — a note found by `casa` may only say `case`, and
  /// the words as typed would find nothing in it. The read is the row's own,
  /// started if the row was never built.
  Future<List<String>> openTerms(SearchHit hit, List<String> terms) async {
    final forms = (await of(hit))?.forms ?? const <String>[];
    if (forms.isEmpty) return terms;
    final known = {for (final term in terms) term.toLowerCase()};
    return [
      ...terms,
      for (final form in forms)
        if (known.add(form.toLowerCase())) form,
    ];
  }

  /// Forgets what was read, for notes that have been rewritten.
  void forget() => _reads.clear();

  /// Stops listening to the index.
  void dispose() => unawaited(_changes?.cancel());

  void _listen(SearchSource source) {
    if (identical(_heard, source)) return;
    unawaited(_changes?.cancel());
    _heard = source;
    _changes = source.changes.listen((_) => _reads.clear());
  }

  /// Whether the other passages of the note at [path] are open.
  bool isOpen(String path) => _open.contains(path);

  /// Opens or closes the other passages of the note at [path].
  void toggle(String path) {
    if (!_open.remove(path)) _open.add(path);
  }

  static bool _same(List<PassageNeedle> a, List<PassageNeedle> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i].text != b[i].text || a[i].mode != b[i].mode) return false;
    }
    return true;
  }
}
