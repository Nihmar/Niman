// Flashcards of a book's highlights (#1485): the deck made beside the book's
// companion, the cards written, none made twice, and the highlight's menu.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/annotations/annotation.dart';
import 'package:niman/src/annotations/annotation_mark.dart';
import 'package:niman/src/core/settings/library_settings.dart';
import 'package:niman/src/markdown/render/mark_highlight.dart';
import 'package:niman/src/reading/book_location.dart';
import 'package:niman/src/ui/highlight_menu.dart';
import 'package:niman/src/ui/shell_annotation_flow.dart';
import 'package:niman/src/ui/unsaved_notes.dart';

import '../fakes/fake_library_session.dart';

void main() {
  late FakeLibrarySession session;
  late UnsavedTracker unsaved;
  late ShellAnnotationFlow flow;

  setUp(() async {
    session = FakeLibrarySession();
    await session.open('/library', create: true);
    // The folder the companion is in.
    expect((await session.ensureFolder('Annotations')).isDir, isTrue);
    unsaved = UnsavedTracker();
    flow = ShellAnnotationFlow(
      controller: session,
      unsaved: unsaved,
      linkType: () => LinkType.wikilink,
      onWritten: () {},
      onOpen: (_, _) {},
    );
  });
  tearDown(() => unsaved.dispose());

  const note = 'Annotations/Dune - Annotation.md';
  const deck = 'Annotations/Dune.md';
  const spice = Annotation(
    path: 'Books/Dune.pdf',
    place: PdfLocation(page: 34, chars: (start: 5, end: 25)),
    label: 'Dune, p. 34',
    quote: 'The spice must flow.',
  );
  const fear = Annotation(
    path: 'Books/Dune.pdf',
    place: PdfLocation(page: 40, chars: (start: 1, end: 9)),
    label: 'Dune, p. 40',
    quote: 'Fear is the mind-killer.',
  );

  /// The highlight mark of [annotation], as the companion holds it: the fake
  /// keeps no index, so a second highlight would make a companion of its own.
  AnnotationMark mark(Annotation annotation) => AnnotationMark(
    note: note,
    offset: 0,
    place: annotation.place,
    highlight: HighlightColour.yellow,
    quote: annotation.quote,
    label: annotation.label,
  );

  Future<void> make(WidgetTester tester, List<AnnotationMark> toMake) async {
    tester.view.physicalSize = const Size(600, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () =>
                  flow.makeCards(context, 'Books/Dune.pdf', toMake),
              child: const Text('go'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();
  }

  testWidgets('a deck is made beside the companion, named for the book', (
    tester,
  ) async {
    await make(tester, [mark(spice), mark(fear)]);
    expect(find.byKey(const Key('highlight-cards-dialog')), findsOneWidget);
    await tester.tap(find.byKey(const Key('highlight-cards-make')));
    await tester.pumpAndSettle();

    final text = session.contentOf(deck)!;
    expect(text, startsWith('---\ntype: flashcard\ndeck: Books\n---\n'));
    expect(
      text,
      contains(
        '==The spice must flow.== — '
        '[[Books/Dune.pdf#page=34&chars=5-25|Dune, p. 34]]',
      ),
    );
    expect(text, contains('==Fear is the mind-killer.== — '));
    expect(
      find.text('Cards made: 2 · already there: 0 · Dune'),
      findsOneWidget,
    );
  });

  testWidgets('the category the dialog was given is the deck: of the note', (
    tester,
  ) async {
    await make(tester, [mark(spice)]);
    await tester.enterText(
      find.byKey(const Key('highlight-cards-category')),
      'Lingue/Inglese',
    );
    await tester.tap(find.byKey(const Key('highlight-cards-make')));
    await tester.pumpAndSettle();
    expect(session.contentOf(deck), contains('deck: Lingue/Inglese\n'));
  });

  testWidgets('a second time makes no card twice, and keeps the deck', (
    tester,
  ) async {
    await make(tester, [mark(spice)]);
    await tester.tap(find.byKey(const Key('highlight-cards-make')));
    await tester.pumpAndSettle();
    final first = session.contentOf(deck);
    // The first message goes before the second can show.
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    await make(tester, [mark(spice), mark(fear)]);
    await tester.tap(find.byKey(const Key('highlight-cards-make')));
    await tester.pumpAndSettle();
    final text = session.contentOf(deck)!;
    expect('==The spice'.allMatches(text).length, 1);
    expect('==Fear is'.allMatches(text).length, 1);
    expect(text, startsWith(first!.trimRight()));
    expect(
      find.text('Cards made: 1 · already there: 1 · Dune'),
      findsOneWidget,
    );
  });

  testWidgets('what was said under an annotation is the clue', (tester) async {
    await make(tester, const [
      AnnotationMark(
        note: note,
        offset: 0,
        place: PdfLocation(page: 34),
        quote: 'The spice must flow.',
        comment: 'Why it matters',
        label: 'Dune, p. 34',
      ),
    ]);
    await tester.tap(find.byKey(const Key('highlight-cards-make')));
    await tester.pumpAndSettle();
    expect(
      session.contentOf(deck),
      contains('Why it matters: ==The spice must flow.== — '),
    );
  });

  testWidgets('a book with nothing to make cards of says so', (tester) async {
    await make(tester, const []);
    expect(find.text('No highlight to make cards from'), findsOneWidget);
    expect(session.contentOf(deck), isNull);
  });

  testWidgets('cancelled, nothing is written', (tester) async {
    await make(tester, [mark(spice)]);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(session.contentOf(deck), isNull);
  });

  testWidgets('a highlight offers a flashcard from its menu', (tester) async {
    tester.view.physicalSize = const Size(600, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showHighlightMenu(
                context,
                mark(spice),
                flow,
                path: 'Books/Dune.pdf',
                linkType: LinkType.wikilink,
              ),
              child: const Text('menu'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('highlight-card')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('highlight-cards-make')));
    await tester.pumpAndSettle();
    expect(session.contentOf(deck), contains('==The spice must flow.=='));
  });
}
