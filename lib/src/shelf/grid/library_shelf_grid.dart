/// The Shelf's grid over one library's index (#1523).
library;

import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/reading/reading_finished.dart';
import 'package:niman/src/shelf/grid/shelf_companion.dart';
import 'package:niman/src/shelf/grid/shelf_companion_texts.dart';
import 'package:niman/src/shelf/grid/shelf_counts.dart';
import 'package:niman/src/shelf/grid/shelf_facts.dart';
import 'package:niman/src/shelf/grid/shelf_facts_reader.dart';
import 'package:niman/src/shelf/grid/shelf_filter.dart';
import 'package:niman/src/shelf/grid/shelf_grid_source.dart';
import 'package:niman/src/shelf/grid/shelf_item.dart';
import 'package:niman/src/shelf/grid/shelf_name.dart';
import 'package:niman/src/shelf/grid/shelf_read_state.dart';
import 'package:niman/src/shelf/grid/shelf_sort.dart';
import 'package:niman/src/shelf/shelf_book.dart';
import 'package:niman/src/shelf/shelf_book_order.dart';
import 'package:niman/src/shelf/shelf_book_queries.dart';
import 'package:niman/src/shelf/shelf_book_where.dart';

/// Answers the grid from the index and the facts (`ShelfFactsReader`).
///
/// What the index holds of a book is filtered there. What its reader made of
/// it is in sets of ids, which are few, and the index is asked for those ids
/// or for the others. *Last read* and *rating* have books to put first, whose
/// order is the facts'; the rest follows by title, as a page of the index.
/// *Unread first* is three such pages, one for each read state.
final class LibraryShelfGrid implements ShelfGridSource {
  /// The grid of the library at `root` (absolute) over its index [db], which
  /// must have the books' tables.
  new({required String root, required IndexDatabase db})
    : _queries = ShelfBookQueries(db),
      _facts = ShelfFactsReader(root: root, db: db),
      _texts = ShelfCompanionTexts(root);

  final ShelfBookQueries _queries;
  final ShelfFactsReader _facts;
  final ShelfCompanionTexts _texts;

  /// The notes, the positions or the origins changed: they are read again.
  void forget() => _facts.forget();

  @override
  Future<ShelfGridPage> page({
    ShelfFilter filter = ShelfFilter.none,
    ShelfSort sort = ShelfSort.lastRead,
    bool? descending,
    ShelfGridCursor? after,
    int limit = 60,
  }) async {
    final sortDescending = descending ?? sort.descending;
    final flipped = sortDescending != sort.descending;
    final (:facts, :companions) = await _facts.read();
    final reading = facts.reading(readingFinished);
    final where = await _passing(filter, facts, companions, reading);
    final order = _order(sort, filter);
    if (sort == ShelfSort.unread) {
      final groups = [
        where.without({...reading, ...facts.finished}),
        where.within(reading),
        where.within(facts.finished),
      ];
      return await _grouped(
        flipped ? groups.reversed.toList() : groups,
        order: order,
        descending: _sqlDescending(sort, order, sortDescending),
        after: after,
        limit: limit,
        itemOf: (book) => facts.itemOf(book, reading),
      );
    }
    final ShelfBookWhere(:among, :except) = where;
    final rankedIds = switch (sort) {
      ShelfSort.lastRead => facts.opened,
      ShelfSort.rating => facts.rated,
      _ => const <int>[],
    };
    final first = [
      for (final id in flipped ? rankedIds.reversed : rankedIds)
        if ((among?.contains(id) ?? true) && !except.contains(id)) id,
    ];
    final items = <ShelfItem>[];
    var ranked = after?.ranked ?? 0;
    if (after?.rest == null && ranked < first.length) {
      final found = await _queries.ranked(
        first,
        where: where,
        from: ranked,
        limit: limit,
      );
      items.addAll([for (final row in found) facts.itemOf(row.book, reading)]);
      ranked = found.length < limit ? first.length : found.last.place + 1;
    }
    // A page filled by the books that come first still has the others after
    // it, or an empty page that says there is none.
    if (items.length == limit) {
      return ShelfGridPage(items, next: ShelfGridCursor(ranked: ranked));
    }
    // The books without what last-read or rating orders by stay last, by
    // title, whichever way the books that have it are turned.
    final restDescending =
        sort == ShelfSort.lastRead || sort == ShelfSort.rating
        ? order.descending
        : _sqlDescending(sort, order, sortDescending);
    final rest = await _queries.page(
      order: order,
      descending: restDescending,
      where: where.without(first.toSet()),
      counted: {
        for (final MapEntry(:key, :value) in facts.chapters.entries)
          key: value.of,
      },
      after: after?.rest,
      limit: limit - items.length,
    );
    items.addAll([for (final book in rest.books) facts.itemOf(book, reading)]);
    return ShelfGridPage(
      items,
      next: rest.next == null
          ? null
          : ShelfGridCursor(ranked: ranked, rest: rest.next),
    );
  }

  /// The books of each of [groups] in turn, in [order] inside it.
  Future<ShelfGridPage> _grouped(
    List<ShelfBookWhere> groups, {
    required ShelfBookOrder order,
    required bool descending,
    required ShelfGridCursor? after,
    required int limit,
    required ShelfItem Function(ShelfBook book) itemOf,
  }) async {
    final items = <ShelfItem>[];
    var group = after?.group ?? 0;
    var rest = after?.rest;
    while (group < groups.length && items.length < limit) {
      final page = await _queries.page(
        order: order,
        descending: descending,
        where: groups[group],
        after: rest,
        limit: limit - items.length,
      );
      items.addAll(page.books.map(itemOf));
      rest = page.next;
      if (rest == null) group++;
    }
    return ShelfGridPage(
      items,
      next: group == groups.length
          ? null
          : ShelfGridCursor(group: group, rest: rest),
    );
  }

  /// The books [ids] that there are, by id, with what their notes say.
  Future<
    Map<int, ({ShelfItem item, bool noted, bool reviewed, bool annotated})>
  >
  detailed(List<int> ids) async {
    if (ids.isEmpty) return const {};
    final (:facts, :companions) = await _facts.read();
    final reading = facts.reading(readingFinished);
    final texts = await _texts.of(companions);
    final found = await _queries.ranked(ids, limit: ids.length);
    final noted = {for (final note in companions) note.book};
    return {
      for (final (place: _, :book) in found)
        book.id: (
          item: facts.itemOf(book, reading),
          noted: noted.contains(book.id),
          reviewed: texts.reviewed.contains(book.id),
          annotated: texts.annotated.contains(book.id),
        ),
    };
  }

  @override
  Future<List<String>> paths({ShelfFilter filter = ShelfFilter.none}) async {
    final (:facts, :companions) = await _facts.read();
    final reading = facts.reading(readingFinished);
    return await _queries.paths(
      where: await _passing(filter, facts, companions, reading),
    );
  }

  /// The books that pass [filter]: what the index holds of them, and the sets
  /// of ids [facts] and the texts of their [companions] make of the rest.
  Future<ShelfBookWhere> _passing(
    ShelfFilter filter,
    ShelfFacts facts,
    List<ShelfCompanion> companions,
    Set<int> reading,
  ) async {
    var (:among, :except) = facts.narrow(filter, reading);
    if (filter.reviewed || filter.annotated) {
      final texts = await _texts.of(companions);
      for (final ids in [
        if (filter.reviewed) texts.reviewed,
        if (filter.annotated) texts.annotated,
      ]) {
        among = among?.intersection(ids) ?? ids.difference(except);
      }
    }
    return ShelfBookWhere(
      kind: filter.kind,
      author: filter.author?.key,
      series: filter.series?.key,
      text: filter.text,
      among: among,
      except: except,
    );
  }

  static ShelfBookOrder _order(ShelfSort sort, ShelfFilter filter) =>
      switch (sort) {
        ShelfSort.author => ShelfBookOrder.author,
        ShelfSort.added => ShelfBookOrder.added,
        ShelfSort.year => ShelfBookOrder.year,
        ShelfSort.chapters => ShelfBookOrder.chapters,
        ShelfSort.title ||
        ShelfSort.lastRead ||
        ShelfSort.unread ||
        ShelfSort.rating =>
          // The volumes of one series read in their order.
          filter.series == null ? ShelfBookOrder.title : ShelfBookOrder.series,
      };

  /// The direction the index is read in: [descending] as the user asked,
  /// made to the order's own key, which is stored negated for year and
  /// chapters so that the latest and the most come first while read forwards.
  static bool _sqlDescending(
    ShelfSort sort,
    ShelfBookOrder order,
    bool descending,
  ) => descending == sort.descending ? order.descending : !order.descending;

  @override
  Future<ShelfCounts> counts() async {
    final (:facts, companions: _) = await _facts.read();
    final kinds = await _queries.counts();
    final all = kinds.values.fold(0, (sum, count) => sum + count);
    final read = facts.finished.length;
    final reading = facts.reading(readingFinished).length;
    return ShelfCounts(
      kinds: kinds,
      states: {
        ShelfReadState.reading: reading,
        ShelfReadState.read: read,
        // Counted one moment apart, a book may be gone in between.
        ShelfReadState.unread: (all - read - reading).clamp(0, all),
      },
    );
  }

  @override
  Future<List<ShelfName>> authors({String matching = '', int limit = 200}) =>
      _queries.authors(matching: matching, limit: limit);

  @override
  Future<List<ShelfName>> series({String matching = '', int limit = 200}) =>
      _queries.series(matching: matching, limit: limit);
}
