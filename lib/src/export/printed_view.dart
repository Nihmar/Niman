/// A `view` block as an export prints it (#1599): what it shows at the moment
/// of the export, as plain words.
library;

import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:meta/meta.dart';
import 'package:niman/src/export/html_text.dart';
import 'package:niman/src/export/printed_fence.dart';

/// One value of a row: what it says, and the picture it names as a PNG as small
/// as a table wants it, null for one that names none there is.
typedef PrintedViewCell = ({String text, Uint8List? picture});

/// The notes with one value of the field a block groups by: what it is called,
/// null for a block that has no groups, how many they are, and what each has of
/// the block's fields.
typedef PrintedViewGroup = ({
  String? name,
  int count,
  List<List<PrintedViewCell>> rows,
});

/// What an exported page prints for a `view` fence instead of its source.
@immutable
final class PrintedView implements PrintedFence {
  /// A block printed as [head] over its [groups]; with [problems] it has none,
  /// and [empty] says a block that has none found nothing.
  const new({
    required this.head,
    this.labels = const [],
    this.groups = const [],
    this.problems = const [],
    this.empty,
    this.counts = false,
  });

  /// `Scenes · not Done · 9`.
  final String head;

  /// What the fields are called; none for a list that needs no head.
  final List<String> labels;

  /// The notes. A board's columns come one under the other: a page is no wider
  /// than itself.
  final List<PrintedViewGroup> groups;

  /// What could not be read, a line each.
  final List<String> problems;

  /// What a block that found nothing says; null when it found something.
  final String? empty;

  /// Whether only how many they are is told, and not which.
  final bool counts;

  /// The pictures in it.
  Iterable<Uint8List> get pictures => [
    for (final group in groups)
      for (final row in group.rows)
        for (final cell in row) ?cell.picture,
  ];

  static String _cell(PrintedViewCell cell) => switch (cell.picture) {
    final png? =>
      '<img src="data:image/png;base64,${base64Encode(png)}" '
          'alt="${escapeAttribute(cell.text)}" '
          'style="max-width:8em;max-height:8em" />',
    null => escapeHtml(cell.text),
  };

  @override
  String toHtml() {
    final failed = problems.isNotEmpty;
    final parts = head.split(' · ');
    final rest = parts.skip(1).map((part) => ' · ${escapeHtml(part)}').join();
    final out = StringBuffer()
      ..write('<div class="todo-block${failed ? ' todo-failed' : ''}">')
      ..write(
        '<p class="todo-head"><strong>${escapeHtml(parts.first)}</strong>',
      )
      ..write('$rest</p>');
    if (failed) {
      out.write('<ul class="todo-problems">');
      for (final problem in problems) {
        out.write('<li>${escapeHtml(problem)}</li>');
      }
      out.write('</ul>');
    } else if (empty case final empty?) {
      out.write('<p class="todo-empty">${escapeHtml(empty)}</p>');
    } else if (counts) {
      out.write('<table><tbody>');
      for (final group in groups) {
        out.write(
          '<tr><td>${escapeHtml(group.name ?? '')}</td>'
          '<td>${group.count}</td></tr>',
        );
      }
      out.write('</tbody></table>');
    } else {
      out.write('<table>');
      if (labels.isNotEmpty) {
        out.write('<thead><tr>');
        for (final label in labels) {
          out.write('<th>${escapeHtml(label)}</th>');
        }
        out.write('</tr></thead>');
      }
      out.write('<tbody>');
      for (final group in groups) {
        if (group.name case final name?) {
          out.write(
            '<tr><th colspan="${math.max(1, labels.length)}">'
            '${escapeHtml('$name · ${group.count}')}</th></tr>',
          );
        }
        for (final row in group.rows) {
          out.write('<tr>');
          for (final cell in row) {
            out.write('<td>${_cell(cell)}</td>');
          }
          out.write('</tr>');
        }
      }
      out.write('</tbody></table>');
    }
    out.write('</div>');
    return out.toString();
  }
}
