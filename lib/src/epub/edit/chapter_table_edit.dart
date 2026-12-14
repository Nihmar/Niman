/// A table edited cell by cell (#1534): the cells whose words changed, rows
/// added and rows taken out. Its columns stay.
library;

import 'package:niman/src/epub/edit/chapter_align.dart';
import 'package:niman/src/epub/edit/chapter_changes.dart';
import 'package:niman/src/epub/edit/chapter_entities.dart';
import 'package:niman/src/epub/edit/chapter_failure.dart';
import 'package:niman/src/epub/edit/chapter_markup.dart';
import 'package:niman/src/epub/edit/chapter_md.dart';
import 'package:niman/src/epub/edit/chapter_render.dart';
import 'package:niman/src/epub/edit/chapter_site.dart';
import 'package:niman/src/epub/edit/chapter_words_edit.dart';
import 'package:niman/src/epub/edit/chapter_write_context.dart';

/// Makes the table [o] the table [n]; whether it changed.
bool editTable(WriteContext c, MdLeaf o, MdLeaf n) {
  final table = o.site!.element!;
  if (n.aligns.any((a) => a.isNotEmpty) || o.aligns.any((a) => a.isNotEmpty)) {
    if (n.aligns.join() != o.aligns.join()) {
      throw c.fail(
        ChapterFailureReason.tableAlignment,
        n.line,
        'a table cannot say how its columns are aligned',
      );
    }
  }
  if (n.rows.first.length != o.rows.first.length) {
    throw c.fail(
      ChapterFailureReason.tableColumns,
      n.line,
      'the columns of a table cannot be added or taken out',
    );
  }
  final rows = table.descendants.where((e) => e.local == 'tr').toList();
  final entries = _pairRows(o, n);
  final gone = {
    for (final e in entries)
      if (e.kind == AlignKind.removed) e.oldIndex,
  };
  var changed = false;
  XEl? last;
  for (final entry in entries) {
    switch (entry.kind) {
      case AlignKind.kept || AlignKind.changed:
        final row = rows[entry.oldIndex];
        last = row;
        final cells = row.children
            .whereType<XEl>()
            .where((e) => e.local == 'td' || e.local == 'th')
            .toList();
        for (var i = 0; i < cells.length; i++) {
          final cell = cells[i];
          final site = Site(
            SiteKind.paragraph,
            start: cell.start,
            end: cell.end,
            element: cell,
            content: cell.children,
            contentStart: cell.openEnd,
            contentEnd: cell.closeStart,
            line: true,
          );
          final row0 = entry.newIndex;
          final edited = editInline(
            c,
            site,
            c.oldReading.cellTokens(o.rows[entry.oldIndex][i]),
            c.newReading.cellTokens(n.rows[row0][i]),
            n.line + (row0 == 0 ? 0 : row0 + 1),
          );
          if (edited != null) changed = true;
        }
      case AlignKind.removed:
        final row = rows[entry.oldIndex];
        c.splices.removeBlock(row.start, row.end);
        _keepIds(c, row, rows, gone);
        changed = true;
      case AlignKind.added:
        final template = rows[entry.newIndex > 0 && rows.length > 1 ? 1 : 0];
        final fresh = renderTableRow(c, template, [
          for (final cell in n.rows[entry.newIndex])
            c.newReading.cellTokens(cell),
        ]);
        final at = last == null ? rows.first.start : last.end;
        c.splices.insert(
          at,
          last == null ? '$fresh${c.newline}' : '${c.newline}$fresh',
        );
        changed = true;
    }
  }
  return changed;
}

/// The rows of [o] and [n] paired: in place when there are as many, else by
/// what they say, a row replaced being a row changed.
List<BlockAlign> _pairRows(MdLeaf o, MdLeaf n) {
  if (o.rows.length == n.rows.length) {
    return [
      for (var i = 0; i < n.rows.length; i++)
        BlockAlign(AlignKind.changed, i, i),
    ];
  }
  var entries = alignBlocks(
    [for (final r in o.rows) AlignBlock.of(r.join('\u0003'))],
    [for (final r in n.rows) AlignBlock.of(r.join('\u0003'))],
  );
  final out = <BlockAlign>[];
  var i = 0;
  // A row that moved is a row taken out and a row added.
  entries = [
    for (final e in entries)
      if (e.moved) ...[
        BlockAlign(AlignKind.removed, e.oldIndex, -1),
        BlockAlign(AlignKind.added, -1, e.newIndex),
      ] else
        e,
  ];
  while (i < entries.length) {
    if (entries[i].kind != AlignKind.removed &&
        entries[i].kind != AlignKind.added) {
      out.add(entries[i++]);
      continue;
    }
    var end = i;
    while (end < entries.length &&
        (entries[end].kind == AlignKind.removed ||
            entries[end].kind == AlignKind.added)) {
      end++;
    }
    final run = entries.sublist(i, end);
    final gone = run.where((e) => e.kind == AlignKind.removed).toList();
    final fresh = run.where((e) => e.kind == AlignKind.added).toList();
    if (gone.length == fresh.length) {
      for (var k = 0; k < gone.length; k++) {
        out.add(
          BlockAlign(AlignKind.changed, gone[k].oldIndex, fresh[k].newIndex),
        );
      }
    } else {
      out.addAll(run);
    }
    i = end;
  }
  return out;
}

/// The ids in a row taken out go to the first cell of a row that stays.
void _keepIds(WriteContext c, XEl row, List<XEl> rows, Set<int> gone) {
  final ids = [
    for (final e in row.descendants)
      if (e.id.isNotEmpty) e.id,
  ];
  if (ids.isEmpty) return;
  final index = rows.indexOf(row);
  XEl? home;
  for (var k = index + 1; k < rows.length && home == null; k++) {
    if (!gone.contains(k)) home = rows[k];
  }
  for (var k = index - 1; k >= 0 && home == null; k--) {
    if (!gone.contains(k)) home = rows[k];
  }
  final cell = home?.children
      .whereType<XEl>()
      .where((e) => e.local == 'td' || e.local == 'th')
      .firstOrNull;
  if (cell == null) return;
  c.splices.insert(
    cell.openEnd,
    [for (final id in ids) '<a id="${escapeAttribute(id)}"/>'].join(),
  );
}

/// The kind of change a table's is.
const ChapterChangeKind tableChange = ChapterChangeKind.changed;
