/// The folders of the library as the `in:` filter reads them (#1502).
library;

import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/search/index_fold.dart';
import 'package:niman/src/search/query/search_query.dart';

/// The folder rows of an index, folded as the word index folds, for the
/// folders typed in `in:`: any case of a folder's name finds it (`Projects`,
/// `projects`, `Été`, `ete`).
///
/// With [cached] the rows are read once, over the folder rows alone —
/// `is_dir = 1` through `notes_dir_path`, a few thousand rows at a million
/// notes — and kept until [invalidate], which the index's change events call:
/// a query with `in:` does not read every folder again.
final class FolderIndex {
  /// The folders of [_db]; kept between queries when [cached].
  new(this._db, {this.cached = false});

  final IndexDatabase _db;

  /// Whether the folders are kept between queries.
  final bool cached;

  Map<String, List<String>>? _byFold;
  int _generation = 0;

  /// Forgets the folders kept: the index has changed.
  void invalidate() {
    _generation++;
    _byFold = null;
  }

  /// The folders typed in the `in:` filters of [query], as the library has
  /// them; a folder the library has no row for maps to none.
  Future<Map<String, List<String>>> resolve(SearchQuery query) async {
    final typed = {
      for (final filter in query.filters)
        if (filter.kind == FilterKind.folder) filter.value,
    };
    if (typed.isEmpty) return const {};
    final byFold = _byFold ?? await _read();
    return {
      for (final name in typed) name: byFold[foldForIndex(name)] ?? const [],
    };
  }

  Future<Map<String, List<String>>> _read() async {
    final generation = _generation;
    final rows = await _db
        .customSelect('SELECT path FROM notes WHERE is_dir = 1')
        .get();
    final byFold = <String, List<String>>{};
    for (final row in rows) {
      final path = row.read<String>('path');
      byFold.putIfAbsent(foldForIndex(path), () => []).add(path);
    }
    // A change that came while the rows were read leaves them old.
    if (cached && generation == _generation) _byFold = byFold;
    return byFold;
  }
}
