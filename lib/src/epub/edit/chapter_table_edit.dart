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
      if (e.kind == AlignKind.removed || e.moved) e.oldIndex,
  };
  var changed = false;
  XEl? last;
  // The cells of the row [oldAt] of the table made those of the row [newAt].
  bool editRow(int oldAt, int newAt) {
    var did = false;
    final cells = rows[oldAt].children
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
      final edited = editInline(
        c,
        site,
        c.oldReading.cellTokens(o.rows[oldAt][i]),
        c.newReading.cellTokens(n.rows[newAt][i]),
        n.line + (newAt == 0 ? 0 : newAt + 1),
      );
      if (edited != null) did = true;
    }
    return did;
  }

  void removeRow(int at) {
    final row = rows[at];
    c.splices.removeBlock(row.start, row.end);
    _keepIds(c, row, rows, gone);
    changed = true;
  }

  void addRow(int at) {
    final template = rows[at > 0 && rows.length > 1 ? 1 : 0];
    final fresh = renderTableRow(c, template, [
      for (final cell in n.rows[at]) c.newReading.cellTokens(cell),
    ]);
    final place = last == null ? rows.first.start : last.end;
    c.splices.insert(
      place,
      last == null ? '$fresh${c.newline}' : '${c.newline}$fresh',
    );
    changed = true;
  }

  for (final entry in entries) {
    switch (entry.kind) {
      case AlignKind.kept || AlignKind.changed:
        final row = rows[entry.oldIndex];
        if (entry.moved && !c.fromSource) {
          removeRow(entry.oldIndex);
          addRow(entry.newIndex);
          continue;
        }
        if (entry.moved) {
          // A row that moved takes its own source, edited, where it goes.
          c
            ..usedSource = true
            ..carryIds(row.start, row.end);
          final moved = c.madeWithin(row.start, row.end, () {
            editRow(entry.oldIndex, entry.newIndex);
          });
          c.splices.removeBlock(row.start, row.end);
          final at = last == null ? rows.first.start : last.end;
          c.splices.insert(
            at,
            last == null ? '$moved${c.newline}' : '${c.newline}$moved',
          );
          changed = true;
          continue;
        }
        last = row;
        if (editRow(entry.oldIndex, entry.newIndex)) changed = true;
      case AlignKind.removed:
        removeRow(entry.oldIndex);
      case AlignKind.added:
        addRow(entry.newIndex);
    }
  }
  return changed;
}

/// The rows of [o] and [n] paired: in place when there are as many, else by
/// what they say, a row replaced being a row changed.
List<BlockAlign> _pairRows(MdLeaf o, MdLeaf n) {
  final entries = alignBlocks(
    [for (final r in o.rows) AlignBlock.of(r.join('\u0003'))],
    [for (final r in n.rows) AlignBlock.of(r.join('\u0003'))],
  );
  final out = <BlockAlign>[];
  var i = 0;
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
