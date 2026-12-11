// A PDF's outline as the flat contents its sheet lists (#1472): every
// entry in reading order with its depth and its page, the one a page is
// under found.
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/ui/pdf_contents.dart';
import 'package:pdfrx/pdfrx.dart';

PdfOutlineNode node(
  String title,
  int? page, [
  List<PdfOutlineNode> children = const [],
]) => PdfOutlineNode(
  title: title,
  dest: page == null ? null : PdfDest(page, PdfDestCommand.xyz, null),
  children: children,
);

void main() {
  final outline = [
    node('Part one', 1, [
      node('Chapter 1', 3, [node('Section 1.1', 4)]),
      node('Chapter 2', 9),
    ]),
    node('Part two', 20),
  ];

  test('flattens the outline in reading order, each with its depth', () {
    final entries = pdfContents(outline);
    expect(entries.map((e) => e.title), [
      'Part one',
      'Chapter 1',
      'Section 1.1',
      'Chapter 2',
      'Part two',
    ]);
    expect(entries.map((e) => e.depth), [0, 1, 2, 1, 0]);
    expect(entries.map((e) => e.page), [1, 3, 4, 9, 20]);
  });

  test('an entry that goes to no page keeps its place and has none', () {
    final entries = pdfContents([node('Cover', null), node('Body', 0)]);
    expect(entries.map((e) => e.title), ['Cover', 'Body']);
    expect(entries.map((e) => e.page), [null, null]);
  });

  test('an entry without a title is left out, its own entries kept', () {
    final entries = pdfContents([
      node('  ', 1, [node('Inside', 2)]),
    ]);
    expect(entries.single.title, 'Inside');
    expect(entries.single.depth, 1);
  });

  test('the entry a page is under is the last that starts before it', () {
    final entries = pdfContents(outline);
    expect(pdfContentsEntryAt(entries, 1), 0);
    expect(pdfContentsEntryAt(entries, 3), 1);
    expect(pdfContentsEntryAt(entries, 8), 2);
    expect(pdfContentsEntryAt(entries, 9), 3);
    expect(pdfContentsEntryAt(entries, 100), 4);
  });

  test('a page before the first entry is under none', () {
    final entries = pdfContents([node('Chapter', 5)]);
    expect(pdfContentsEntryAt(entries, 2), isNull);
    expect(pdfContentsEntryAt(const [], 1), isNull);
  });
}
