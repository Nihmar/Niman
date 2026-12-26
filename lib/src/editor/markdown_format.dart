/// Tidying a note's Markdown (#227), the corrector #72's rules included.
///
/// A note is a file someone writes by hand, and hands wander: a list
/// item wrapped over two lines without indentation, three blank lines
/// where one would do, a heading with no space after its hashes, spaces
/// left at the end of a line. Every one of those is valid Markdown and
/// every one of them reads worse than it should — the wrapped item is
/// why a checklist opened in the WYSIWYG as a list that started counting
/// again halfway down (0.0.8 test round).
///
/// This is the tidying, and it is deliberately a small one. It works on
/// the note's own lines rather than re-rendering a parsed tree, because
/// a formatter that rewrites what it did not understand is a formatter
/// that loses things: the code inside a fence, tables, math, frontmatter
/// and HTML pass through untouched, and so does the prose inside a
/// paragraph, but for the line breaks between its lines — no rewrapping
/// at a width, nothing that would make a diff of a note unreadable.
///
/// What it does:
///
/// * a line that continues a list item is indented to that item's text,
///   so the item stays one item — or, with [LintRule.joinWrappedItems],
///   joined to the line above, the item's paragraph on one line (#549);
/// * with [LintRule.joinParagraphLines], any other paragraph wrapped over
///   several lines is written on one the same way, a hard break kept;
/// * with [LintRule.splitParagraphLines], which wins over joining but for
///   a quote's lines, each line of a paragraph outside a list and a quote
///   becomes a paragraph of its own, a blank line before it;
/// * with [LintRule.hardBreaksAsParagraphs], off unless a library turns
///   it on, so does a line under a hard break, the break dropped;
/// * a heading gets exactly one space after its hashes (`#Title`, which
///   is a paragraph and not a heading at all, is left alone: tidying is
///   not the place to change what a line means);
/// * blocks are set apart by exactly one blank line — runs of blank lines
///   collapse to one, a heading gets one where it had none, and the
///   trailing ones go;
/// * trailing spaces go, except the ones that mean a line break, kept as
///   exactly two — and dropped at the end of a block, where they break
///   nothing;
/// * the note ends with exactly one newline.
///
/// Those always run. The rules #72 added are switches ([LintRule]):
/// between them, a list comes back tight — no blank lines between its
/// items, one space after the marker — its task boxes canonical (`[ ]`,
/// `[x]`), and a fence gets its language and its closing fence, its two
/// fence lines being all of it the tidying reads. All of them are on by
/// default; passing `rules` leaves out the ones a library turned off.
///
/// Formatting twice changes nothing the second time, which the tests
/// hold for every case they cover.
library;

import 'package:niman/src/core/text_work.dart';
import 'package:niman/src/lint/fence_fixes.dart';
import 'package:niman/src/lint/line_join.dart';
import 'package:niman/src/lint/line_split.dart';
import 'package:niman/src/lint/lint_rule.dart';
import 'package:niman/src/lint/list_fixes.dart';
import 'package:niman/src/markdown/block.dart';
import 'package:niman/src/markdown/block_scanner.dart';
import 'package:niman/src/markdown/source_buffer.dart';

/// The line separator the app normalizes to.
const String _newline = '\n';

/// A heading's hashes, however they are spaced from the text.
final RegExp _heading = RegExp(r'^(\s{0,3})(#{1,6})[ \t]*(\S.*)?$');

/// [formatMarkdown] for a command on a note of any length: off the UI isolate
/// when it is a long one, a novel being a tenth of a second.
Future<String> tidiedOffUi(String source, Set<LintRule>? rules) =>
    overText(source.length, () => formatMarkdown(source, rules: rules));

/// Tidies [source]; an empty note stays empty.
///
/// [rules] are the #72 rules to apply; null applies the ones a library
/// runs until it chooses ([LintRule.defaults]).
String formatMarkdown(String source, {Set<LintRule>? rules}) {
  final on = rules ?? LintRule.defaults;
  if (source.trim().isEmpty) return source.isEmpty ? source : _newline;
  // Splitting a paragraph's lines wins over joining them, but for a
  // quote's, which stay together.
  final join = on.contains(LintRule.joinParagraphLines);
  final split = on.contains(LintRule.splitParagraphLines);
  final joined = joinWrappedLines(
    source,
    inItems: on.contains(LintRule.joinWrappedItems),
    outside: join && !split,
    inQuotes: join,
  );
  final hard = on.contains(LintRule.hardBreaksAsParagraphs);
  final text = split || hard
      ? splitParagraphLines(joined, soft: split, hard: hard)
      : joined;
  final out = <String>[];
  _Unit? last;
  for (final block in _units(text)) {
    // Frontmatter, fences, tables, math, HTML: kept verbatim. The one
    // exception is the trailing blank lines a block carries, which the
    // joining below decides instead.
    final lines = block.lines;
    final tidied = switch (block.kind) {
      _Unit.opaque || _Unit.div => lines,
      _Unit.fence => tidyFence(
        lines,
        language: on.contains(LintRule.fenceLanguage),
        closing: on.contains(LintRule.closingFence),
      ),
      _Unit.list => tidyList(
        normalizeTaskBoxes(
          lines.map(_trimEnd).toList(),
          enabled: on.contains(LintRule.taskMarker),
        ),
        spacing: on.contains(LintRule.listSpacing),
        tight: on.contains(LintRule.tightLists),
      ),
      _Unit.heading => _headings(lines),
      _Unit.prose => lines.map(_trimEnd).toList(),
    };
    final body = _withoutTrailingBlanks(tidied);
    if (body.isEmpty) continue;
    // A break on the last line of a block breaks nothing.
    if (block.kind != _Unit.opaque &&
        block.kind != _Unit.fence &&
        block.kind != _Unit.div) {
      body[body.length - 1] = body.last.trimRight();
    }
    if (out.isNotEmpty) {
      // A div's fence line (#729) keeps the blank lines written beside it,
      // none or many: the layout of the columns is the writer's.
      final fenced = block.kind == _Unit.div || last == _Unit.div;
      for (var gap = 0; gap < (fenced ? block.blanks : 1); gap++) {
        out.add('');
      }
    }
    out.addAll(body);
    last = block.kind;
  }
  return '${out.join(_newline)}$_newline';
}

/// A heading block: one space between the hashes and the text.
List<String> _headings(List<String> lines) => [
  for (final raw in lines)
    if (_heading.firstMatch(_trimEnd(raw)) case final match?)
      '${match.group(1)}${match.group(2)} ${match.group(3) ?? ''}'.trimRight()
    else
      _trimEnd(raw),
];

/// [line] without its trailing spaces — except the two that mean a line
/// break, which are a mark like any other and are kept as exactly two.
String _trimEnd(String line) {
  final trimmed = line.trimRight();
  if (trimmed.isEmpty) return '';
  final spaces = line.length - trimmed.length;
  return spaces >= 2 ? '$trimmed  ' : trimmed;
}

List<String> _withoutTrailingBlanks(List<String> lines) {
  final out = [...lines];
  while (out.isNotEmpty && out.last.trim().isEmpty) {
    out.removeLast();
  }
  while (out.isNotEmpty && out.first.trim().isEmpty) {
    out.removeAt(0);
  }
  return out;
}

/// What a stretch of the note is, to the tidying.
enum _Unit {
  /// Kept as written: frontmatter, math, HTML, indented code, a table.
  opaque,

  /// A fenced code block: its fences and the code between them.
  fence,

  /// A list, its items and the lines that go on them, blank lines between
  /// items included.
  list,

  /// A heading.
  heading,

  /// Anything else: a paragraph, a quote, a rule.
  prose,

  /// A fenced div's fence line (#729): kept as written, and the blank lines
  /// around it too.
  div,
}

/// [source] cut into the stretches the tidying treats as one, read by the
/// engine's own block scanner: a block apiece, but a list whole across the
/// blank lines between its items, and blank lines left out — each unit
/// counting the ones before it.
List<({_Unit kind, List<String> lines, int blanks})> _units(String source) {
  final buffer = SourceBuffer.fromText(source);
  final blocks = BlockScanner(buffer).index.blocks;
  final units = <({_Unit kind, List<String> lines, int blanks})>[];
  var blanks = 0;
  List<String> linesOf(Block block) => [
    for (var line = block.startLine; line < block.endLine; line++)
      buffer.lineAt(line),
  ];
  for (var at = 0; at < blocks.length; at++) {
    final block = blocks[at];
    if (block.kind == BlockKind.blank) {
      blanks += block.lineCount;
      continue;
    }
    if (block.kind == BlockKind.listItem) {
      final lines = linesOf(block);
      // The list goes on over blank lines as long as another item follows —
      // or a block inside one of its items: a paragraph after a blank line,
      // a fence, the code an item's marker opened. Cut out as a unit of its
      // own, such a block was set apart by blank lines, and blank lines in
      // an item's code are code.
      while (at + 1 < blocks.length) {
        var next = at + 1;
        final gap = <String>[];
        while (next < blocks.length && blocks[next].kind == BlockKind.blank) {
          gap.addAll(linesOf(blocks[next]));
          next++;
        }
        if (next >= blocks.length ||
            (blocks[next].kind != BlockKind.listItem &&
                blocks[next].listDepth < 0)) {
          break;
        }
        lines
          ..addAll(gap)
          ..addAll(linesOf(blocks[next]));
        at = next;
      }
      units.add((kind: _Unit.list, lines: lines, blanks: blanks));
      blanks = 0;
      continue;
    }
    final kind = switch (block.kind) {
      BlockKind.frontmatter ||
      BlockKind.indentedCode ||
      BlockKind.math ||
      BlockKind.html ||
      BlockKind.table => _Unit.opaque,
      BlockKind.fencedCode => _Unit.fence,
      BlockKind.heading => _Unit.heading,
      BlockKind.div => _Unit.div,
      _ => _Unit.prose,
    };
    units.add((kind: kind, lines: linesOf(block), blanks: blanks));
    blanks = 0;
  }
  return units;
}
