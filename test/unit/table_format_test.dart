// #1407: Format table. A table written however it was is written again with
// every column as wide as its widest cell — held against a slow version that
// builds the lines from the cells themselves, on random tables — and writing
// it twice changes nothing, what the cells say never changes, and the pipes
// stand under one another.
import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/markdown/table/cell_width.dart';
import 'package:niman/src/markdown/table/markdown_table.dart';

/// [lines] formatted: the lines Format table writes, or null for no table.
List<String>? _format(List<String> lines) =>
    MarkdownTable.parse(lines)?.formatted().toLines();

/// The lines for [header] and [body] by the book, written without the table
/// model: widths from the widest cell, each cell padded by its alignment.
List<String> _slow(
  List<String> header,
  List<List<String>> body,
  List<TableAlign> aligns, {
  String indent = '',
}) {
  final columns = aligns.length;
  final widths = [
    for (var c = 0; c < columns; c++)
      [
        3,
        cellWidth(header[c]),
        for (final row in body) cellWidth(row[c]),
      ].reduce(max),
  ];
  String pad(String text, int c) {
    final room = widths[c] - cellWidth(text);
    switch (aligns[c]) {
      case TableAlign.right:
        return '${' ' * room}$text';
      case TableAlign.center:
        final left = room ~/ 2;
        return '${' ' * left}$text${' ' * (room - left)}';
      case TableAlign.none || TableAlign.left:
        return '$text${' ' * room}';
    }
  }

  String dashes(int c) {
    final w = widths[c];
    switch (aligns[c]) {
      case TableAlign.none:
        return '-' * w;
      case TableAlign.left:
        return ':${'-' * (w - 1)}';
      case TableAlign.right:
        return '${'-' * (w - 1)}:';
      case TableAlign.center:
        return ':${'-' * (w - 2)}:';
    }
  }

  String row(List<String> cells) {
    final padded = [for (var c = 0; c < columns; c++) pad(cells[c], c)];
    return '$indent| ${padded.join(' | ')} |';
  }

  return [
    row(header),
    '$indent| ${[for (var c = 0; c < columns; c++) dashes(c)].join(' | ')} |',
    for (final cells in body) row(cells),
  ];
}

/// The display column of every unescaped pipe of [line].
List<int> _pipes(String line) {
  final out = <int>[];
  var column = 0;
  final clusters = line.characters.toList();
  for (var i = 0; i < clusters.length; i++) {
    final c = clusters[i];
    if (c == '|' && (i == 0 || clusters[i - 1] != r'\')) out.add(column);
    column += cellWidth(c);
  }
  return out;
}

const _cells = [
  '',
  'a',
  'Apples',
  'x y',
  '**bold**',
  '漢字',
  '한글',
  '😀',
  'e\u0301te\u0301',
  'ｱｲｳ',
  '👨\u200D👩\u200D👧',
  r'x\|y',
  'ＡＢ',
  '1,50',
  'a漢b😀',
];

const Map<TableAlign, List<String>> _delimiters = {
  TableAlign.none: ['---', '----', '-----------'],
  TableAlign.left: [':--', ':---', ':----------'],
  TableAlign.right: ['--:', '---:', '----------:'],
  TableAlign.center: [':-:', ':---:', ':---------:'],
};

void main() {
  test('pads a loose table by its widest cell, by its alignment', () {
    expect(
      _format([
        '| Name | Qty |',
        '| :-- | --: |',
        '| Apples | 3 |',
        '| Pear | 12 |',
      ]),
      [
        '| Name   | Qty |',
        '| :----- | --: |',
        '| Apples |   3 |',
        '| Pear   |  12 |',
      ],
    );
  });

  test('a centred column puts the spare space after the text first', () {
    expect(_format(['| a | b |', '| :-: | :-: |', '| xxxx | y |']), [
      '|  a   |  b  |',
      '| :--: | :-: |',
      '| xxxx |  y  |',
    ]);
  });

  test('a table with no outer pipes gets them, an indent is kept', () {
    expect(_format(['  a | b', '  --- | ---', '  c | d']), [
      '  | a   | b   |',
      '  | --- | --- |',
      '  | c   | d   |',
    ]);
  });

  test('a short row is filled, a long one widens the table', () {
    expect(_format(['| a | b |', '| - | - |', '| c |']), [
      '| a   | b   |',
      '| --- | --- |',
      '| c   |     |',
    ]);
    expect(_format(['| a |', '| - |', '| c | d |']), [
      '| a   |     |',
      '| --- | --- |',
      '| c   | d   |',
    ]);
  });

  test('what is not a table is left', () {
    expect(_format(['| a |', 'no delimiter']), isNull);
    expect(_format(['only one line']), isNull);
  });

  test('on random tables: as the slow version writes them, idempotent, the '
      'cells kept, the pipes under one another', () {
    final random = Random(1407);
    for (var round = 0; round < 400; round++) {
      final columns = 1 + random.nextInt(5);
      final rows = random.nextInt(6);
      final aligns = [
        for (var c = 0; c < columns; c++)
          TableAlign.values[random.nextInt(TableAlign.values.length)],
      ];
      final outer = columns == 1 || random.nextBool();
      String cell() => _cells[random.nextInt(_cells.length)];
      List<String> rowOf() => [
        for (var c = 0; c < columns; c++)
          // With no outer pipes a row's first and last cells cannot be empty:
          // an empty one would read as the row's edge.
          if (!outer && (c == 0 || c == columns - 1)) 'z${cell()}' else cell(),
      ];
      final header = rowOf();
      final body = [for (var r = 0; r < rows; r++) rowOf()];
      final indent = random.nextBool() ? '' : '  ';

      String spaced(String text) {
        final before = ' ' * (1 + random.nextInt(3));
        final after = ' ' * (1 + random.nextInt(3));
        return '$before$text$after';
      }

      String line(List<String> cells) {
        final inner = cells.map(spaced).join('|');
        return outer ? '$indent|$inner|' : '$indent${inner.trim()}';
      }

      final source = [
        line(header),
        line([
          for (var c = 0; c < columns; c++)
            _delimiters[aligns[c]]![random.nextInt(3)],
        ]),
        for (final cells in body) line(cells),
      ];
      final reason = source.join('\n');

      final formatted = _format(source);
      expect(formatted, isNotNull, reason: reason);
      expect(
        formatted,
        _slow(header, body, aligns, indent: indent),
        reason: reason,
      );

      // Written again, nothing changes.
      expect(_format(formatted!), formatted, reason: reason);

      // The cells are the ones there were, trimmed.
      final back = MarkdownTable.parse(formatted)!;
      expect(back.header, header, reason: reason);
      expect(back.rows, body, reason: reason);
      expect(back.aligns, aligns, reason: reason);

      // Every pipe of every row on the same display column.
      final pipes = _pipes(formatted.first);
      for (final l in formatted) {
        expect(
          _pipes(l),
          pipes,
          reason: '$reason\n->\n${formatted.join('\n')}',
        );
      }
    }
  });
}
