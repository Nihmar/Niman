// What the tests of a chapter edited as Markdown (#1534) share: a chapter
// from its XHTML, a write-back, and what every write-back must keep true.
//
// XHTML is written in pieces, and a space between two would be a word
// of the book: its literals run on without one.
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/epub/edit/chapter_align.dart';
import 'package:niman/src/epub/edit/chapter_align_markdown.dart';
import 'package:niman/src/epub/edit/chapter_md.dart';
import 'package:niman/src/epub/edit/chapter_site.dart';
import 'package:niman/src/epub/edit/chapter_source.dart';
import 'package:niman/src/epub/edit/chapter_write.dart';

import 'epub_chapter_page.dart';
import 'epub_chapter_structure.dart';

export 'epub_chapter_page.dart';

/// [source] written back with [edited], checked: the chapter written is
/// well-formed, reads again as it says it does, keeps every `id`, and
/// every block the edit did not touch is the same bytes.
ChapterWriteBack writeChecked(
  EpubChapterSource source,
  String edited, {
  Set<String> movedIds = const {},
  Set<String> lostIds = const {},
}) {
  final result = writeBackChapter(source, edited);
  // The way round is a net, not a way: it must not hide a fault.
  expect(result.fellBack, isFalse, reason: 'written from its own source');
  final again = chapterOf(result.xhtml, bytes: result.bytes);
  expect(again.markdown, result.markdown, reason: 'the bytes read as the text');
  final ids = RegExp(r'\sid="([^"]*)"');
  for (final id in ids.allMatches(source.xhtml)) {
    if (lostIds.contains(id[1])) continue;
    expect(
      result.xhtml.contains('id="${id[1]}"'),
      isTrue,
      reason: 'the id ${id[1]} is kept',
    );
  }
  // An id a block took out left comes back as an anchor in the block next
  // to it.
  String strip(String text) {
    var out = text;
    for (final id in movedIds) {
      out = out.replaceAll('<a id="$id"/>', '');
    }
    return out;
  }

  final written = strip(result.xhtml);
  // What an element holds is as valid as it was, and the contents list is
  // not touched.
  final problems = <String, int>{};
  for (final p in structureProblems(source.xhtml)) {
    problems[p] = (problems[p] ?? 0) + 1;
  }
  for (final p in structureProblems(result.xhtml)) {
    problems[p] = (problems[p] ?? 0) - 1;
  }
  expect(
    problems.entries.where((e) => e.value < 0),
    isEmpty,
    reason: 'what an element holds is valid',
  );
  for (final nav in navigation(source.xhtml)) {
    expect(
      result.xhtml,
      contains(nav),
      reason: 'the contents list is as it was',
    );
  }
  final alignment = alignChapterMarkdown(source.markdown, edited);
  for (final entry in alignment.entries) {
    if (entry.kind != AlignKind.kept || entry.moved) continue;
    final leaf = source.document.leaves[entry.oldIndex];
    final site = leaf.site;
    if (site == null ||
        leaf.kind == MdKind.item ||
        site.kind == SiteKind.note) {
      continue;
    }
    final bytes = strip(source.xhtml.substring(site.start, site.end));
    expect(
      written.contains(bytes),
      isTrue,
      reason: 'the untouched block ${leaf.line} keeps its bytes: $bytes',
    );
  }
  return result;
}

/// What [result] changed in [source]'s XHTML, from the first byte that
/// differs to the last: `[old] -> [new]`.
String difference(EpubChapterSource source, ChapterWriteBack result) {
  final a = source.xhtml;
  final b = result.xhtml;
  var head = 0;
  while (head < a.length && head < b.length && a[head] == b[head]) {
    head++;
  }
  var tail = 0;
  while (tail < a.length - head &&
      tail < b.length - head &&
      a[a.length - 1 - tail] == b[b.length - 1 - tail]) {
    tail++;
  }
  return '[${a.substring(head, a.length - tail)}] -> '
      '[${b.substring(head, b.length - tail)}]';
}
