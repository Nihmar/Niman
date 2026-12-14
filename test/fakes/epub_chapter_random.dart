// Random edits of a chapter's Markdown, as a user at the editor makes them:
// words changed, added and taken out, emphasis, links, paragraphs and items
// added, removed, split, joined and swapped.
import 'dart:math';

import 'package:niman/src/epub/edit/chapter_source.dart';

import 'epub_chapter_gen.dart';

final RegExp _plain = RegExp(r'^\p{L}{2,}$', unicode: true);
final RegExp _prefix = RegExp(
  r'^(\s*(?:>\s*)*(?:(?:[-*+]|\d+\.)\s+)?(?:#{1,6}\s+)?(?:\[\^\w+\]:\s+)?)',
);

/// [source]'s Markdown with one to six random edits, and what they were.
({String markdown, List<String> log}) randomEdits(
  Random rnd,
  EpubChapterSource source,
) {
  if (rnd.nextInt(4) == 0) {
    final moved = _move(rnd, source);
    if (moved != null) return moved;
  }
  final lines = source.markdown.split('\n');
  final blocks = [
    for (final b in source.blocks)
      if (b.editable &&
          b.kind != ChapterBlockKind.code &&
          b.kind != ChapterBlockKind.rule)
        b,
  ]..shuffle(rnd);
  final editable = {
    for (final b in source.blocks)
      if (b.editable && b.kind == ChapterBlockKind.paragraph) b.firstLine,
  };
  final labels = [
    for (final m in RegExp(
      r'^\[\^(\d+)\]:',
      multiLine: true,
    ).allMatches(source.markdown))
      m[1]!,
  ];
  final log = <String>[];
  final count = 1 + rnd.nextInt(6);
  final picked = blocks.take(count).toList()
    ..sort((a, b) => b.firstLine.compareTo(a.firstLine));
  for (final block in picked) {
    final first = block.firstLine;
    final last = block.lastLine;
    final line = lines[first];
    if (block.kind == ChapterBlockKind.table) {
      _table(rnd, lines, first, last, log);
      continue;
    }
    final prefix = _prefix.firstMatch(line)![1]!;
    final text = line.substring(prefix.length);
    final isNote = block.kind == ChapterBlockKind.note;
    final words = text.split(' ');
    final at = words.indexWhere(_plain.hasMatch);
    final plainWords = [
      for (var i = 0; i < words.length; i++)
        if (_plain.hasMatch(words[i])) i,
    ];
    void put(String edited, String what) {
      lines[first] = '$prefix$edited';
      log.add('$what @$first');
    }

    switch (rnd.nextInt(14)) {
      case 0 when at >= 0:
        final i = plainWords[rnd.nextInt(plainWords.length)];
        words[i] = 'cambiata${rnd.nextInt(99)}';
        put(words.join(' '), 'word');
      case 1 when at >= 0:
        final i = plainWords[rnd.nextInt(plainWords.length)];
        words.insert(i, words_(rnd));
        put(words.join(' '), 'insert');
      case 2 when plainWords.length > 3 && last == first:
        words.removeAt(plainWords[rnd.nextInt(plainWords.length)]);
        put(words.join(' '), 'delete');
      case 3 when prefix.isEmpty || block.kind == ChapterBlockKind.item:
        // A paragraph before: an item before an item.
        final marker = block.kind == ChapterBlockKind.item
            ? prefix.replaceFirst(RegExp(r'\d+\.'), '1.')
            : '';
        lines.insertAll(first, ['$marker${words_(rnd)} nuovo.', '']);
        log.add('add @$first');
      case 4 when !isNote && block.kind != ChapterBlockKind.heading:
        if (RegExp(r'^\s*>').hasMatch(line) || last != first) break;
        lines.removeRange(first, (last + 2).clamp(0, lines.length));
        log.add('remove @$first');
      case 5 || 6 || 7 when at >= 0:
        final i = plainWords[rnd.nextInt(plainWords.length)];
        const dress = [
          '**%**',
          '*%*',
          '`%`',
          '~~%~~',
          '==%==',
          '[%](<c3.xhtml#z>)',
          '<sup>%</sup>',
        ];
        words[i] = dress[rnd.nextInt(dress.length)].replaceFirst('%', words[i]);
        put(words.join(' '), 'dress');
      case 8
          when prefix.isEmpty &&
              at >= 0 &&
              plainWords.length > 3 &&
              last == first:
        final cut = plainWords[plainWords.length ~/ 2];
        final head = words.sublist(0, cut).join(' ');
        final tail = words.sublist(cut).join(' ');
        // Cut between words, not inside a run of emphasis or a link.
        if (!_balanced(head) || !_balanced(tail)) break;
        lines[first] = head;
        lines.insertAll(first + 1, ['', tail]);
        log.add('split @$first');
      case 9
          when prefix.isEmpty &&
              block.kind == ChapterBlockKind.paragraph &&
              first + 2 < lines.length &&
              lines[first + 1].isEmpty &&
              _prefix.firstMatch(lines[first + 2])![1]!.isEmpty &&
              editable.contains(first + 2) &&
              !picked.any((b) => b.firstLine == first + 2) &&
              !lines[first + 2].startsWith('|') &&
              last == first:
        lines
          ..[first] = '${lines[first]} ${lines[first + 2]}'
          ..removeRange(first + 1, first + 3);
        // A join of two paragraphs side by side is written from their own
        // source; others, across a definition list, from the Markdown.
        log.add('${_sideBySide(source, first) ? 'join' : 'merge'} @$first');
      case 10
          when words.any(
            (w) => w.startsWith('**') && w.endsWith('**') && w.length > 4,
          ):
        final i = words.indexWhere(
          (w) => w.startsWith('**') && w.endsWith('**') && w.length > 4,
        );
        words[i] = words[i].substring(2, words[i].length - 2);
        put(words.join(' '), 'undress');
      case 11 when at >= 0 && last == first && !text.contains(r'\'):
        final i = plainWords[rnd.nextInt(plainWords.length)];
        words[i] = '${words[i]}\\\n${words_(rnd)}';
        // A hard break: a line of its own, so the block now covers two.
        lines[first] = '$prefix${words.join(' ')}'.split('\n').first;
        lines.insert(first + 1, words.join(' ').split('\n').last);
        log.add('break @$first');
      case 12 when text.contains(RegExp(r'\[\^\d+\]')):
        put(text.replaceFirst(RegExp(r'\[\^\d+\]'), ''), 'unref');
      case 13 when labels.isNotEmpty && last == first && !isNote:
        final label = labels[rnd.nextInt(labels.length)];
        put('$text[^$label]', 'ref');
      default:
        break;
    }
  }
  return (markdown: lines.join('\n'), log: log);
}

/// Whether the paragraph at [line] and the one after it are two `p` or
/// `div` with nothing but white space between them.
bool _sideBySide(EpubChapterSource source, int line) {
  final blocks = source.blocks;
  final at = blocks.indexWhere((b) => b.firstLine == line);
  if (at < 0 || at + 1 >= blocks.length) return false;
  final a = blocks[at];
  final b = blocks[at + 1];
  final x = source.xhtml;
  // A hard break at the joint is read as the characters the Markdown says.
  return RegExp(r'^<(p|div)[\s>]').hasMatch(x.substring(a.sourceStart)) &&
      RegExp(r'^<(p|div)[\s>]').hasMatch(x.substring(b.sourceStart)) &&
      !x.substring(a.sourceStart, a.sourceEnd).contains('<br') &&
      !x.substring(b.sourceStart, b.sourceEnd).contains('<br') &&
      x.substring(a.sourceEnd, b.sourceStart).trim().isEmpty;
}

/// Whether no emphasis, link, code or `<sup>` opens in [text] and stays
/// open.
bool _balanced(String text) {
  int count(String what) => what.allMatches(text).length;
  final strong = '**'.allMatches(text).length;
  return strong.isEven &&
      (count('*') - 2 * strong).isEven &&
      count('[') == count(']') &&
      count('`').isEven &&
      count('<sup>') == count('</sup>');
}

/// A cell of a table changed, or a row added or taken out.
void _table(
  Random rnd,
  List<String> lines,
  int first,
  int last,
  List<String> log,
) {
  final body = [for (var i = first + 2; i <= last; i++) i];
  switch (rnd.nextInt(3)) {
    case 0 when body.isNotEmpty:
      final at = body[rnd.nextInt(body.length)];
      final cells = lines[at].split('|');
      final cell = 1 + rnd.nextInt(cells.length - 2);
      cells[cell] = ' ${words_(rnd)} ';
      lines[at] = cells.join('|');
      log.add('cell @$at');
    case 1:
      final cells = lines[first].split('|').length - 2;
      lines.insert(
        last + 1,
        '|${[for (var i = 0; i < cells; i++) ' ${words_(rnd)} '].join('|')}|',
      );
      log.add('row @$last');
    case 2 when body.length > 1:
      lines.removeAt(body[rnd.nextInt(body.length)]);
      log.add('unrow @$first');
    default:
      break;
  }
}

/// Some words.
String words_(Random rnd) => words(rnd, 1, 3);

/// A block cut and pasted elsewhere, sometimes edited, sometimes as another
/// kind of block: a paragraph or an item out of its place, into a quote, a
/// list or between paragraphs.
({String markdown, List<String> log})? _move(
  Random rnd,
  EpubChapterSource source,
) {
  final lines = source.markdown.split('\n');
  bool whole(ChapterBlock b) =>
      b.editable &&
      b.firstLine == b.lastLine &&
      (b.kind == ChapterBlockKind.paragraph ||
          b.kind == ChapterBlockKind.item ||
          b.kind == ChapterBlockKind.heading);
  final cut = [
    for (final b in source.blocks)
      if (whole(b)) b,
  ];
  final places = [
    for (final b in source.blocks)
      if (b.editable &&
          b.kind == ChapterBlockKind.paragraph &&
          _prefix.firstMatch(lines[b.firstLine])![1]!.isEmpty &&
          b.firstLine == b.lastLine)
        b,
  ];
  if (cut.isEmpty || places.length < 2) return null;
  final from = cut[rnd.nextInt(cut.length)];
  final to = places[rnd.nextInt(places.length)];
  if (to.firstLine == from.firstLine) return null;
  final line = lines[from.firstLine];
  final prefix = _prefix.firstMatch(line)![1]!;
  var text = line
      .substring(prefix.length)
      .replaceFirst(RegExp(r'^\[[ xX]\]\s'), '');
  if (from.kind == ChapterBlockKind.heading) {
    text = line.substring(prefix.length);
  }
  final words = text.split(' ');
  final plain = [
    for (var i = 0; i < words.length; i++)
      if (_plain.hasMatch(words[i])) i,
  ];
  if (plain.isNotEmpty && rnd.nextBool()) {
    words[plain[rnd.nextInt(plain.length)]] = 'cambiata${rnd.nextInt(99)}';
    text = words.join(' ');
  }
  final form = rnd.nextInt(3);
  final pasted = switch (form) {
    0 => text,
    1 => '> $text',
    _ => '- $text',
  };
  // The cut first when it is below the place, else the paste.
  void cutIt() {
    final end = (from.lastLine + 2).clamp(0, lines.length);
    lines.removeRange(from.firstLine, end);
  }

  void pasteIt() => lines.insertAll(to.lastLine + 1, ['', pasted]);
  if (from.firstLine > to.firstLine) {
    cutIt();
    pasteIt();
  } else {
    pasteIt();
    cutIt();
  }
  return (
    markdown: lines.join('\n'),
    log: ['move @${from.firstLine} -> ${to.lastLine} as $form'],
  );
}
