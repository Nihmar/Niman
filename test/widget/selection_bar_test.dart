// The thumb's bar over a selection (docs/design/selection-bar): what it
// offers with and without a library, where it stands, its More sheet, the
// other apps and their pins, and the PDF viewer's.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/annotations/annotation.dart';
import 'package:niman/src/markdown/render/mark_highlight.dart';
import 'package:niman/src/reading/book_location.dart';
import 'package:niman/src/ui/pdf_look_up.dart';
import 'package:niman/src/ui/pdf_selection_bar.dart';
import 'package:niman/src/ui/selection_bar/selection_bar.dart';
import 'package:niman/src/ui/selection_bar/selection_command.dart';
import 'package:niman/src/ui/selection_bar/selection_offer.dart';
import 'package:niman/src/ui/selection_bar/text_apps.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:pdfrx/pdfrx.dart';

import '../fakes/fake_text_apps.dart';

const Key _bar = Key('selection-bar');

/// What was done on the selection, by name.
final List<String> _done = [];

SelectionCommand _command(SelectionCommandKind kind, String label) =>
    SelectionCommand(kind: kind, label: label, run: () => _done.add(kind.name));

/// A book's offer: in a library or not, read aloud or not.
SelectionOffer _offer({
  bool library = true,
  bool aloud = true,
  String lookUp = 'Look up',
  String text = 'lantern',
}) => SelectionOffer(
  commands: [
    // In no order: the kinds place them.
    _command(SelectionCommandKind.selectAll, 'Select all'),
    _command(SelectionCommandKind.copyLink, 'Copy link'),
    if (aloud) _command(SelectionCommandKind.listen, 'Listen'),
    _command(SelectionCommandKind.copy, 'Copy'),
    _command(SelectionCommandKind.lookUp, lookUp),
    if (library) _command(SelectionCommandKind.annotate, 'Annotate'),
  ],
  highlight: library
      ? (
          last: () async => HighlightColour.green,
          run: (colour) => _done.add('highlight ${colour.id}'),
        )
      : null,
  text: () async => text,
  done: () => _done.add('done'),
);

Future<void> _pump(
  WidgetTester tester, {
  SelectionOffer? offer,
  Size size = const Size(390, 844),
  double textScale = 1,
  Rect selection = const Rect.fromLTRB(100, 400, 160, 424),
  EdgeInsets safe = EdgeInsets.zero,
}) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(
          size: size,
          padding: safe,
          textScaler: TextScaler.linear(textScale),
        ),
        child: Scaffold(
          body: SelectionBar(
            offer: offer ?? _offer(),
            above: selection.topCenter,
            below: selection.bottomCenter,
            gapAbove: 10,
            gapBelow: 30,
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _more(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('selection-bar-more')));
  await tester.pumpAndSettle();
}

/// The titles of the sheet's rows, top down.
List<String> _rows(WidgetTester tester) => [
  for (final tile in tester.widgetList<ListTile>(find.byType(ListTile)))
    (tile.title! as Text).data!,
];

void main() {
  setUp(_done.clear);

  group('what it offers', () {
    testWidgets('a book of a library has the colours, Annotate and the four '
        'commands', (tester) async {
      await _pump(tester);
      final colours = [
        for (final colour in HighlightColour.values)
          tester.getCenter(find.byKey(Key('selection-colour-${colour.id}'))),
      ];
      final annotate = tester.getCenter(
        find.byKey(const Key('selection-bar-annotate')),
      );
      for (final colour in colours) {
        expect(colour.dy, annotate.dy);
        expect(colour.dx, lessThan(annotate.dx));
      }
      final names = ['lookUp', 'copy', 'listen', 'more'];
      final row = [
        for (final name in names)
          tester.getCenter(find.byKey(Key('selection-bar-$name'))),
      ];
      expect(row.map((at) => at.dy).toSet(), hasLength(1));
      expect(
        row.map((at) => at.dx).toList(),
        orderedEquals(row.map((at) => at.dx).toList()..sort()),
      );
      expect(row.first.dy, greaterThan(annotate.dy));
      expect(find.text('Copy link'), findsNothing, reason: 'behind More');
    });

    testWidgets('a book outside a library, not read aloud, has no first row, '
        'and what is left shares the room', (tester) async {
      await _pump(tester, offer: _offer(library: false, aloud: false));
      expect(find.byKey(const Key('selection-colour-yellow')), findsNothing);
      expect(find.byKey(const Key('selection-bar-annotate')), findsNothing);
      expect(find.byKey(const Key('selection-bar-listen')), findsNothing);
      final widths = {
        for (final name in ['lookUp', 'copy', 'more'])
          tester.getSize(find.byKey(Key('selection-bar-$name'))).width,
      };
      expect(widths, hasLength(1));
      expect(tester.getSize(find.byKey(_bar)).width, lessThan(342));
    });

    testWidgets('a dot highlights in its colour, the last one ringed and '
        'read out as chosen', (tester) async {
      final semantics = tester.ensureSemantics();
      await _pump(tester);
      expect(
        tester.getSemantics(find.bySemanticsLabel(AppStrings.highlightInGreen)),
        isSemantics(isButton: true, isSelected: true, hasTapAction: true),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel(AppStrings.highlightInPink)),
        isSemantics(isButton: true, isSelected: false, hasTapAction: true),
      );
      final pink = find.byKey(const Key('selection-colour-pink'));
      expect(tester.getSize(pink), const Size.square(44));
      await tester.tap(pink);
      expect(_done, ['highlight pink']);
      semantics.dispose();
    });

    testWidgets('a command runs by its button', (tester) async {
      await _pump(tester);
      await tester.tap(find.text('Annotate'));
      await tester.tap(find.text('Look up'));
      expect(_done, ['annotate', 'lookUp']);
    });
  });

  group('where it stands', () {
    /// The bar whole on the screen, inside [safe], and off [selection].
    void placed(
      WidgetTester tester, {
      required Size size,
      required Rect selection,
      EdgeInsets safe = EdgeInsets.zero,
    }) {
      expect(tester.takeException(), isNull);
      final bar = tester.getRect(find.byKey(_bar));
      final room = safe.deflateRect(Offset.zero & size);
      expect(room.expandToInclude(bar), room, reason: '$bar in $room');
      expect(bar.overlaps(selection), isFalse, reason: '$bar on $selection');
    }

    testWidgets('above the words', (tester) async {
      const selection = Rect.fromLTRB(100, 400, 160, 424);
      await _pump(tester);
      placed(tester, size: const Size(390, 844), selection: selection);
      final bar = tester.getRect(find.byKey(_bar));
      expect(bar.bottom, selection.top - 10);
      expect(bar.width, 342);
    });

    testWidgets('below them and their handles, where there is no room above', (
      tester,
    ) async {
      const selection = Rect.fromLTRB(300, 60, 380, 84);
      const safe = EdgeInsets.only(top: 40);
      await _pump(tester, selection: selection, safe: safe);
      placed(
        tester,
        size: const Size(390, 844),
        selection: selection,
        safe: safe,
      );
      expect(tester.getRect(find.byKey(_bar)).top, selection.bottom + 30);
    });

    testWidgets('on the screen still, with a page of words selected', (
      tester,
    ) async {
      await _pump(tester, selection: const Rect.fromLTRB(0, 20, 390, 800));
      placed(tester, size: const Size(390, 844), selection: Rect.zero);
    });

    testWidgets('in a narrow window, with large text and long names: rows are '
        'added, no word is cut', (tester) async {
      const size = Size(320, 640);
      for (final selection in const [
        Rect.fromLTRB(0, 560, 30, 584),
        Rect.fromLTRB(290, 40, 320, 64),
      ]) {
        await _pump(
          tester,
          size: size,
          textScale: 2,
          selection: selection,
          // The test font's letters are as wide as they are high: twice a
          // real one's.
          offer: _offer(lookUp: 'Meaning of'),
        );
        placed(tester, size: size, selection: selection);
        for (final name in ['Annotate', 'Meaning of', 'Listen']) {
          final paragraph = tester.renderObject<RenderBox>(find.text(name));
          expect(
            paragraph.size.width,
            greaterThanOrEqualTo(
              paragraph.getMinIntrinsicWidth(double.infinity) - 0.01,
            ),
            reason: name,
          );
        }
        expect(
          tester.getCenter(find.text('Listen')).dy,
          greaterThan(tester.getCenter(find.text('Meaning of')).dy),
        );
      }
    });
  });

  group('More', () {
    testWidgets('quotes the words on one line, over the commands in their '
        'order', (tester) async {
      await _pump(tester, offer: _offer(text: 'the lantern\n\nstill  lit'));
      await _more(tester);
      final quote = tester.widget<Text>(
        find.byKey(const Key('selection-more-quote')),
      );
      expect(quote.data, '“the lantern still lit”');
      expect(quote.maxLines, 1);
      expect(_rows(tester), ['Copy link', 'Select all']);
      expect(find.text(AppStrings.otherApps), findsNothing);
    });

    testWidgets('a command chosen runs once the sheet is gone', (tester) async {
      await _pump(tester);
      await _more(tester);
      await tester.tap(find.text('Copy link'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('selection-more')), findsNothing);
      expect(_done, ['copyLink']);
    });

    testWidgets('the bar steps aside for the sheet, and is back when it is '
        'closed on nothing', (tester) async {
      await _pump(tester);
      final before = tester.getRect(find.byKey(_bar));
      await _more(tester);
      expect(find.byKey(_bar).hitTestable(), findsNothing);
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('selection-more')), findsNothing);
      expect(find.byKey(_bar).hitTestable(), findsOneWidget);
      expect(tester.getRect(find.byKey(_bar)), before);
      expect(_done, isEmpty, reason: 'the selection stays');
    });

    testWidgets('two taps open one sheet', (tester) async {
      final text = Completer<String>();
      final book = _offer();
      await _pump(
        tester,
        offer: SelectionOffer(
          commands: book.commands,
          text: () => text.future,
          done: () {},
        ),
      );
      await tester.tap(find.byKey(const Key('selection-bar-more')));
      await tester.tap(find.byKey(const Key('selection-bar-more')));
      text.complete('lantern');
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('selection-more')), findsOneWidget);
    });
  });

  group('Other apps', () {
    late FakeTextAppSource source;
    late MemoryTextAppPins pins;
    setUp(() {
      source = FakeTextAppSource([
        textApp('com.translate', 'Translate'),
        textApp('com.assistant', 'Assistant'),
        textApp('com.notes', 'Notebook'),
      ]);
      pins = MemoryTextAppPins();
      TextApps.platform = TextApps(source, pins);
    });
    tearDown(() {
      TextApps.platform?.dispose();
      TextApps.platform = null;
    });

    Finder pin(String package) =>
        find.byKey(Key('other-app-pin-$package/$package.Main'));

    Future<void> openApps(WidgetTester tester) async {
      await _more(tester);
      await tester.tap(find.byKey(const Key('selection-other-apps')));
      await tester.pumpAndSettle();
    }

    testWidgets('come last in More, with how many there are', (tester) async {
      await _pump(tester);
      await _more(tester);
      expect(_rows(tester), ['Copy link', 'Select all', AppStrings.otherApps]);
      expect(find.text(AppStrings.otherAppsCount(3)), findsOneWidget);
    });

    testWidgets('are listed by name, with a way back to More', (tester) async {
      await _pump(tester);
      await openApps(tester);
      expect(_rows(tester), ['Assistant', 'Notebook', 'Translate']);
      expect(find.text(AppStrings.otherAppsAll), findsOneWidget);
      expect(find.text(AppStrings.otherAppsPinned), findsNothing);
      await tester.tap(find.byKey(const Key('other-apps-back')));
      await tester.pumpAndSettle();
      expect(find.text('Copy link'), findsOneWidget);
      // The system's Back goes the same way before it closes the sheet.
      await tester.tap(find.byKey(const Key('selection-other-apps')));
      await tester.pumpAndSettle();
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Copy link'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Copy link'), findsNothing);
    });

    testWidgets('a pin stays where it is tapped, and next time leads the '
        'list and stands in More', (tester) async {
      await _pump(tester);
      await openApps(tester);
      final row = tester.getTopLeft(find.text('Translate'));
      await tester.tap(pin('com.translate'));
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(find.text('Translate')), row);
      expect(
        tester.widget<IconButton>(pin('com.translate')).isSelected,
        isTrue,
      );
      expect(pins.ids, ['com.translate/com.translate.Main']);
      await tester.tap(find.byKey(const Key('other-apps-back')));
      await tester.pumpAndSettle();
      expect(_rows(tester), [
        'Copy link',
        'Select all',
        'Translate',
        AppStrings.otherApps,
      ]);
      await tester.tap(find.byKey(const Key('selection-other-apps')));
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.otherAppsPinned), findsOneWidget);
      expect(_rows(tester), ['Translate', 'Assistant', 'Notebook']);
    });

    testWidgets('one tapped is handed the words, and the selection goes', (
      tester,
    ) async {
      await _pump(tester);
      await openApps(tester);
      await tester.tap(find.text('Notebook'));
      await tester.pumpAndSettle();
      expect(source.opened, [
        (app: 'com.notes/com.notes.Main', text: 'lantern'),
      ]);
      expect(_done, ['done']);
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('one that is gone says so', (tester) async {
      await _pump(tester);
      await openApps(tester);
      source.apps.removeWhere((app) => app.package == 'com.notes');
      await tester.tap(find.text('Notebook'));
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.otherAppsFailed('Notebook')), findsOneWidget);
    });

    testWidgets('fit a narrow window with large text', (tester) async {
      source.apps.addAll([
        for (var i = 0; i < 20; i++)
          textApp('com.app$i', 'An application with a long name $i'),
      ]);
      await _pump(tester, size: const Size(320, 640), textScale: 2);
      await openApps(tester);
      expect(tester.takeException(), isNull);
    });
  });

  group("a PDF's", () {
    late _Selection selection;
    late List<String> did;
    var dismissed = 0;
    setUp(() {
      selection = _Selection('lantern');
      did = [];
      dismissed = 0;
    });

    const passage = Annotation(
      path: 'a.pdf',
      place: PdfLocation(page: 1),
      label: 'a',
      quote: 'lantern',
    );

    Future<void> pump(WidgetTester tester, {bool library = true}) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: _PdfHost(
              builder: (context, owner) => pdfSelectionBar(
                context,
                PdfViewerContextMenuBuilderParams(
                  isTextSelectionEnabled: true,
                  anchorA: const Offset(300, 300),
                  anchorB: const Offset(340, 360),
                  textSelectionDelegate: selection,
                  dismissContextMenu: () => dismissed++,
                  contextMenuFor: PdfViewerPart.selectedText,
                ),
                actions: (
                  passage: (_) async => selection.cleared ? null : passage,
                  annotate: library ? (_) => did.add('annotate') : null,
                  copyLink: library ? (_) => did.add('link') : null,
                  highlight: library
                      ? (_, colour) => did.add('highlight ${colour.id}')
                      : null,
                  lastColour: library
                      ? () async => HighlightColour.yellow
                      : null,
                ),
                lookUp: PdfLookUp(
                  owner: owner,
                  path: 'a.pdf',
                  positions: null,
                  passage: (_) async => passage,
                  annotate: (_) {},
                ),
              )!,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('has the colours: the passage is read, then let go', (
      tester,
    ) async {
      await pump(tester);
      final bar = tester.getRect(find.byKey(_bar));
      expect(bar.bottom, 300 - 8, reason: 'over the first handle');
      expect(bar.center.dx, 320);
      expect(find.byKey(const Key('selection-bar-listen')), findsNothing);
      await tester.tap(find.byKey(const Key('selection-colour-blue')));
      await tester.pumpAndSettle();
      expect(did, ['highlight blue']);
      expect(selection.cleared, isTrue);
      expect(dismissed, 1);
    });

    testWidgets('outside a library has looking up and copying, and no link', (
      tester,
    ) async {
      await pump(tester, library: false);
      expect(find.byKey(const Key('selection-colour-blue')), findsNothing);
      expect(find.byKey(const Key('selection-bar-annotate')), findsNothing);
      expect(find.byKey(const Key('selection-bar-lookUp')), findsOneWidget);
      expect(find.byKey(const Key('selection-bar-copy')), findsOneWidget);
      await _more(tester);
      expect(find.text(AppStrings.copyPlaceLink), findsNothing);
      expect(find.byKey(const Key('selection-more-selectAll')), findsOneWidget);
    });

    for (final allowed in [true, false]) {
      testWidgets('text is ${allowed ? '' : 'not '}handed to other apps where '
          'copying is ${allowed ? 'allowed' : 'forbidden'}', (tester) async {
        final apps = TextApps.platform = TextApps(
          FakeTextAppSource([textApp('com.translate', 'Translate')]),
          MemoryTextAppPins(),
        );
        addTearDown(() {
          TextApps.platform = null;
          apps.dispose();
        });
        selection.isCopyAllowed = allowed;
        await pump(tester);
        expect(
          find.byKey(const Key('selection-bar-copy')),
          allowed ? findsOneWidget : findsNothing,
        );
        await _more(tester);
        expect(
          find.byKey(const Key('selection-other-apps')),
          allowed ? findsOneWidget : findsNothing,
        );
      });
    }
  });
}

/// A selection of [text] in a PDF, as the viewer would hand it.
final class _Selection implements PdfTextSelectionDelegate {
  new(this.text);

  final String text;
  bool cleared = false;

  @override
  bool get hasSelectedText => text.isNotEmpty;

  @override
  bool isCopyAllowed = true;

  @override
  bool get isSelectingAllText => false;

  @override
  Future<String> getSelectedText() async => text;

  @override
  Future<void> clearTextSelection() async => cleared = true;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// A widget whose state owns the look-up, as the PDF's does.
final class _PdfHost extends StatefulWidget {
  const new({required this.builder});

  final Widget Function(BuildContext context, State owner) builder;

  @override
  State<_PdfHost> createState() => _PdfHostState();
}

final class _PdfHostState extends State<_PdfHost> {
  @override
  Widget build(BuildContext context) =>
      Stack(children: [widget.builder(context, this)]);
}
