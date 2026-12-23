// A file's highlights and annotations gathered by chapter or page (#1474):
// what a mark says of its passage and its comment, the Markdown the
// gathering makes, and the section it is kept as in the companion note.
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/annotations/annotation_gather.dart';
import 'package:niman/src/annotations/annotation_mark.dart';
import 'package:niman/src/core/settings/library_settings.dart' show LinkType;
import 'package:niman/src/reading/book_location.dart';

void main() {
  const note =
      '---\n'
      'annotates: "[[Books/Dune.pdf]]"\n'
      '---\n'
      '\n'
      '## Dune, p. 12\n'
      '\n'
      '> The spice must flow.\n'
      '> — [[Books/Dune.pdf#page=12&chars=4-9|Dune, p. 12]]\n'
      '\n'
      'Remember this.\n'
      '\n'
      '> Fear is the mind-killer.\n'
      '> — [[Books/Dune.pdf#page=3&chars=10-20&highlight=green|Dune, p. 3]]\n'
      '\n'
      '## Page 40\n'
      '\n'
      '[[Books/Dune.pdf#page=40|Page 40]]\n';

  group('what a mark says', () {
    test('an annotation has its passage and its comment', () {
      final first = annotationLinksIn(note).first;
      expect(first.highlight, isNull);
      expect(first.passage, 'The spice must flow.');
      expect(first.comment, 'Remember this.');
    });

    test('a highlight after it is not its comment', () {
      final links = annotationLinksIn(note);
      expect(links[0].comment, 'Remember this.');
      expect(links[1].highlight, isNotNull);
      expect(links[1].passage, 'Fear is the mind-killer.');
      expect(links[1].comment, isEmpty);
    });

    test('a page annotated whole has no passage and no comment', () {
      final last = annotationLinksIn(note).last;
      expect(last.passage, isEmpty);
      expect(last.comment, isEmpty);
    });
  });

  group('the gathering', () {
    List<AnnotationMark> marks() => [
      for (final link in annotationLinksIn(note))
        AnnotationMark(
          note: 'Annotations/Dune - Annotation.md',
          offset: link.offset,
          place: link.place,
          label: link.label,
          highlight: link.highlight,
          passage: link.passage,
          comment: link.comment,
        ),
    ];

    GatherGroup byTen(BookLocation place) {
      final page = (place as PdfLocation).page;
      final from = page ~/ 10 * 10;
      return (order: from, title: 'Pages $from-${from + 9}', position: page);
    }

    String gather() => gatherMarks(
      path: 'Books/Dune.pdf',
      marks: marks(),
      groupOf: byTen,
      linkType: LinkType.wikilink,
      heading: 'Highlights',
      unlabelled: 'Highlight',
    );

    test("lists the groups in the file's order, not the note's", () {
      final text = gather();
      expect(
        text,
        '$gatheredStart\n'
        '\n'
        '## Highlights\n'
        '\n'
        '### Pages 0-9\n'
        '\n'
        '> Fear is the mind-killer.\n'
        '> — [[Books/Dune.pdf#page=3&chars=10-20|Dune, p. 3]]\n'
        '\n'
        '### Pages 10-19\n'
        '\n'
        '> The spice must flow.\n'
        '> — [[Books/Dune.pdf#page=12&chars=4-9|Dune, p. 12]]\n'
        '\n'
        'Remember this.\n'
        '\n'
        '### Pages 40-49\n'
        '\n'
        '[[Books/Dune.pdf#page=40|Page 40]]\n'
        '\n'
        '$gatheredEnd',
      );
    });

    test('writes Markdown links when the library does', () {
      final text = gatherMarks(
        path: 'Books/Dune.pdf',
        marks: marks(),
        groupOf: byTen,
        linkType: LinkType.markdown,
        heading: 'Highlights',
        unlabelled: 'Highlight',
      );
      expect(text, contains('[Dune, p. 12](Books/Dune.pdf#page=12&chars=4-9)'));
    });

    test('orders the marks of a group by place, then by characters', () {
      final text = gatherMarks(
        path: 'a.pdf',
        marks: [
          for (final (i, chars) in [(30, 40), (5, 9), (12, 20)].indexed)
            AnnotationMark(
              note: 'n.md',
              offset: i,
              place: PdfLocation(
                page: 2,
                chars: (start: chars.$1, end: chars.$2),
              ),
              passage: 'passage ${chars.$1}',
            ),
        ],
        groupOf: (place) => (order: 0, title: 'All', position: 2),
        linkType: LinkType.wikilink,
        heading: 'H',
        unlabelled: 'u',
      );
      expect(
        [for (final m in RegExp(r'passage \d+').allMatches(text)) m[0]],
        ['passage 5', 'passage 12', 'passage 30'],
      );
    });

    test('leaves the bookmarks out (#1573)', () {
      const bookmark = AnnotationMark(
        note: 'Annotations/Dune - Annotation.md',
        offset: 0,
        end: 10,
        place: PdfLocation(page: 12),
        label: 'Spice',
        quote: 'The spice',
        bookmark: true,
      );
      String gathered(List<AnnotationMark> marks) => gatherMarks(
        path: 'Books/Dune.pdf',
        marks: marks,
        groupOf: byTen,
        linkType: LinkType.wikilink,
        heading: 'Highlights',
        unlabelled: 'Highlight',
      );
      expect(gathered([bookmark]), isEmpty);
      expect(gathered([...marks(), bookmark]), gathered(marks()));
    });

    test('is empty with nothing to gather', () {
      expect(
        gatherMarks(
          path: 'a.pdf',
          marks: const [],
          groupOf: byTen,
          linkType: LinkType.wikilink,
          heading: 'H',
          unlabelled: 'u',
        ),
        isEmpty,
      );
    });
  });

  group('the section in the note', () {
    const section = '$gatheredStart\n\n## Highlights\n\n$gatheredEnd';

    test('is added at the end of a note that has none', () {
      expect(withGatheredSection('Text.\n', section), 'Text.\n\n$section\n');
    });

    test('takes the place of the one the note has', () {
      final once = withGatheredSection('Top.\n', section);
      const newer = '$gatheredStart\n\n## Highlights\n\nMore.\n\n$gatheredEnd';
      final twice = withGatheredSection('$once\nBottom.\n', newer);
      expect(twice, 'Top.\n\n$newer\n\nBottom.\n');
      expect(gatheredRegions(twice), hasLength(1));
    });

    test('an opening with no closing is no section, and what follows is '
        "the reader's (#1474)", () {
      const stray =
          '## Mine\n\n'
          '$gatheredStart\n\n'
          'My own text.\n\n'
          '> Kept.\n'
          '> — [[Books/Dune.pdf#page=7&chars=1-5|Dune, p. 7]]\n';
      expect(gatheredRegions(stray), isEmpty);
      // Another gathering is added at the end; nothing of the text is lost.
      final again = withGatheredSection(stray, section);
      expect(again, startsWith(stray.trimRight()));
      expect(again, endsWith('$section\n'));
      expect(again, contains('My own text.'));
      expect(gatheredRegions(again), hasLength(1));
      // The marks after the stray opening are still marks.
      expect(annotationLinksIn(again), hasLength(1));
      // And a second gathering replaces the closed one, not the text.
      final twice = withGatheredSection(again, section);
      expect(twice, again);
    });

    test('a closed section after a stray opening is the only section', () {
      const text =
          '$gatheredStart\n\nMine.\n\n'
          '$gatheredStart\n\nOld.\n\n$gatheredEnd\n\nAfter.\n';
      final regions = gatheredRegions(text);
      expect(regions, hasLength(1));
      final replaced = withGatheredSection(text, section);
      expect(replaced, contains('Mine.'));
      expect(replaced, contains('After.'));
      expect(replaced, isNot(contains('Old.')));
    });

    test('its links are not marks, and its place is not an annotation', () {
      final gathered = gatherMarks(
        path: 'Books/Dune.pdf',
        marks: [
          const AnnotationMark(
            note: 'n.md',
            offset: 0,
            place: PdfLocation(page: 3),
            passage: 'A passage.',
          ),
        ],
        groupOf: (place) => (order: 0, title: 'Part', position: 3),
        linkType: LinkType.wikilink,
        heading: 'Highlights',
        unlabelled: 'u',
      );
      final kept = withGatheredSection(note, gathered);
      // The three marks of the note, not a fourth from the section.
      expect(annotationLinksIn(kept), hasLength(3));
      expect(kept, contains('[[Books/Dune.pdf#page=3|u]]'));
    });
  });
}
