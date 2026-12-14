/// The pages of a query of filters in Search (#1037, #1502).
///
/// A filter most notes pass (`type:note`, `status:`) names a million notes
/// at a million-note library: a list nobody scrolls, and a million rows and
/// hits in memory. So a query without words reads a page at a time, in the
/// order asked for, from a cursor on the last note it has shown, and knows
/// the real count from the index — the way the tag list caps what opening
/// one reads.
library;

import 'package:niman/src/search/query/search_order.dart';
import 'package:niman/src/search/query/search_query.dart';
import 'package:niman/src/search/search_repo.dart';

/// One query's pages: where it stands and how to read the next one.
final class QueryPager {
  /// The pages of [query] over [_source], in [order].
  new(this._source, this.query, {this.order = SearchOrder.relevance});

  final SearchSource _source;

  /// The query paged.
  final SearchQuery query;

  /// The order the notes are listed in.
  final SearchOrder order;

  /// How many notes a page holds.
  static const int pageSize = 500;

  SearchHit? _after;
  int _total = 0;
  int _read = 0;
  bool _counted = false;
  int? _id;

  /// How many notes the query lists in all, once [loadTotal] has read it;
  /// what has been read until then.
  int get total => _counted ? _total : _read;

  /// Whether notes remain past the pages read.
  bool get hasMore => !_counted || _read < _total;

  /// The first page. The notes are not counted: a short page is the whole
  /// list, and a full one is counted by [loadTotal], off the way of the
  /// list.
  Future<List<SearchHit>> first({int? id}) async {
    _id = id;
    final page = await _page(id);
    if (page.length < pageSize) {
      _total = page.length;
      _counted = true;
    }
    return page;
  }

  /// Counts the notes the query lists, when the first page was full: the
  /// only time the count can differ from the page's length. True when it
  /// changed what is known. The count is asked in the query's own turn: one
  /// that a newer query superseded never runs, and answers nothing.
  Future<bool> loadTotal() async {
    if (_counted) return false;
    final id = _id;
    final total = await _source.count(query, id: id);
    if (total == null || (id != null && !_source.isCurrent(id))) return false;
    _total = total;
    _counted = true;
    return true;
  }

  /// The page after the last one read; none when the list has ended.
  Future<List<SearchHit>> next() async {
    if (!hasMore) return const [];
    final page = await _page(null);
    // A list that shrank under the reader, or whose count is not in yet,
    // ends where a short page says it does.
    if (page.length < pageSize) {
      _total = _read;
      _counted = true;
    }
    return page;
  }

  Future<List<SearchHit>> _page(int? id) async {
    final notes = await _source.search(
      query,
      id: id,
      limit: pageSize,
      order: order,
      after: _after,
    );
    if (notes.isNotEmpty) _after = notes.last;
    _read += notes.length;
    return notes;
  }
}
