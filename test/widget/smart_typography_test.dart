// Smart typography as it is typed (#1469): quotes by the note's language, `--`,
// `---` and `...`, never in code or the properties, one undo gives the
// straight characters back, and nothing at all while the setting is off.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/markdown/edit/selection_model.dart';
import 'package:niman/src/markdown/edit/smart_typography.dart';
import 'package:niman/src/markdown/render/markdown_theme.dart';
import 'package:niman/src/markdown/render/source_view.dart';
import 'package:niman/src/markdown/source_buffer.dart';

import '../fakes/fake_embedder.dart';

const MarkdownTheme _theme = MarkdownTheme(
  body: TextStyle(fontSize: 14, height: 1.5, fontFamily: 'monospace'),
  heading1: TextStyle(fontSize: 25),
  heading2: TextStyle(fontSize: 21),
  heading3: TextStyle(fontSize: 18),
  heading4: TextStyle(fontSize: 16),
  heading5: TextStyle(fontSize: 14),
  heading6: TextStyle(fontSize: 13),
  code: TextStyle(fontSize: 14, fontFamily: 'monospace'),
  quote: TextStyle(fontSize: 14),
  tableCell: TextStyle(fontSize: 14),
  tableHeader: TextStyle(fontSize: 14),
  link: TextStyle(fontSize: 14),
  wikilink: TextStyle(fontSize: 14),
  tag: TextStyle(fontSize: 14),
  marker: TextStyle(fontSize: 14),
  codeHighlight: <String, TextStyle>{},
  rule: Color(0xFF888888),
  codeBackground: Color(0xFFEEEEEE),
  quoteBar: Color(0xFFCCCCCC),
  tableBorder: Color(0xFFCCCCCC),
  markerDim: Color(0xFF999999),
  blockSpacing: 10,
  listIndentPerLevel: 22,
  quoteIndentPerLevel: 12,
  codePadding: 8,
  quoteBarWidth: 3,
  ruleThickness: 1,
  tableCellPadding: EdgeInsets.all(4),
  lineHeight: 21,
);

/// A source view over [text], the caret at [caret] (its end by default), and
/// the platform typing into it.
Future<(SourceBuffer, FakeEmbedder)> _pump(
  WidgetTester tester,
  String text, {
  bool smart = true,
  String? language,
  int? caret,
  bool live = false,
}) async {
  final buffer = SourceBuffer.fromText(text);
  final platform = FakeEmbedder(tester, EmbedderProfile.windows)..install();
  tester.view.physicalSize = const Size(600, 400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: MarkdownSourceView(
          buffer: buffer,
          look: SourceLook(
            theme: _theme,
            showLineNumbers: false,
            hideMarkers: live,
          ),
          behaviour: SourceBehaviour(
            smartTypography: smart,
            typographyLanguage: language,
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.tapAt(const Offset(300, 18));
  await tester.pump();
  tester
      .state<MarkdownSourceViewState>(find.byType(MarkdownSourceView))
      .placeCaret(caret ?? buffer.length);
  await tester.pump();
  return (buffer, platform);
}

void main() {
  group('the marks of a language', () {
    test('English, the default, and the others by their code', () {
      expect(QuoteMarks.of(null).open, '“');
      expect(QuoteMarks.of('en-GB').close, '”');
      expect(QuoteMarks.of('de').open, '„');
      expect(QuoteMarks.of('de').close, '“');
      expect(QuoteMarks.of('it_IT').open, '«');
      expect(QuoteMarks.of('fr').innerOpen, '‹');
      expect(QuoteMarks.of('pl').close, '”');
      expect(QuoteMarks.of('sv').open, '”');
      expect(QuoteMarks.of('ja').open, '「');
      expect(QuoteMarks.of('xx').open, '“');
    });
  });

  group('the apostrophe', () {
    for (final language in ['en', 'it', 'de', 'fr', 'pl', 'da', 'ja']) {
      test('is ’ in $language, not a closing single quote', () {
        final buffer = SourceBuffer.fromText("l'dont");
        final quote = SmartTypography(language).quote(buffer, 1, "'");
        expect(quote.mark, '’');
        expect(quote.opens, isFalse);
      });
    }

    test('a single quote that opens is the language’s own mark', () {
      final buffer = SourceBuffer.fromText(' x');
      expect(SmartTypography('de').quote(buffer, 1, "'").mark, '‚');
      expect(SmartTypography('fr').quote(buffer, 1, "'").mark, '‹');
    });
  });

  for (final live in [false, true]) {
    group(live ? 'live' : 'source', () {
      testWidgets('quotes, apostrophes, dashes and an ellipsis', (
        tester,
      ) async {
        final (buffer, platform) = await _pump(tester, '', live: live);
        await platform.type('He said "hi" and \'it\' don\'t -- ok --- yes...');
        expect(buffer.text, 'He said “hi” and ‘it’ don’t – ok — yes…');
        expect(platform.text, buffer.text);
      });

      testWidgets('German quotes for a German note', (tester) async {
        final (buffer, platform) = await _pump(
          tester,
          '',
          language: 'de',
          live: live,
        );
        await platform.type('Er sagte "hallo" ok');
        expect(buffer.text, 'Er sagte „hallo“ ok');
      });

      testWidgets('guillemets for an Italian one', (tester) async {
        final (buffer, platform) = await _pump(
          tester,
          '',
          language: 'it',
          live: live,
        );
        await platform.type('Disse "ciao" ok');
        expect(buffer.text, 'Disse «ciao» ok');
      });

      testWidgets('one undo gives `--` back as it was typed', (tester) async {
        final (buffer, platform) = await _pump(tester, 'a ', live: live);
        await platform.type('--');
        expect(buffer.text, 'a –');
        tester
            .state<MarkdownSourceViewState>(find.byType(MarkdownSourceView))
            .undo();
        await tester.pump();
        expect(buffer.text, 'a --');
      });

      testWidgets('a thematic break stays', (tester) async {
        final (buffer, platform) = await _pump(tester, '', live: live);
        await platform.type('---');
        expect(buffer.text, '---');
      });

      testWidgets("a table's delimiter row stays", (tester) async {
        final (buffer, platform) = await _pump(tester, '|', live: live);
        await platform.type('---|---|');
        expect(buffer.text, '|---|---|');
      });

      testWidgets('an HTML comment stays', (tester) async {
        final (buffer, platform) = await _pump(tester, '', live: live);
        await platform.type('<!-- note -->');
        expect(buffer.text, '<!-- note -->');
      });

      testWidgets('an unclosed wikilink is as typed', (tester) async {
        // No closing `]]` and no token: what pairing off, or a paste, leaves.
        final (buffer, platform) = await _pump(tester, 'see [[my', live: live);
        await platform.type('--note "x" ...');
        expect(buffer.text, 'see [[my--note "x" ...');
      });

      testWidgets('a link address being typed is as typed', (tester) async {
        final (buffer, platform) = await _pump(
          tester,
          '[a](http://x.org/a',
          live: live,
        );
        await platform.type('--b');
        expect(buffer.text, '[a](http://x.org/a--b');
      });

      testWidgets('prose after a closed wikilink is smart again', (
        tester,
      ) async {
        final (buffer, platform) = await _pump(tester, '', live: live);
        await platform.type('[[note]] a -- b');
        expect(buffer.text, contains('[[note]] a – b'));
      });

      testWidgets('code is as typed', (tester) async {
        final (buffer, platform) = await _pump(
          tester,
          '```\n\n```\n',
          caret: 4,
          live: live,
        );
        await platform.type('say "a" -- b...');
        expect(buffer.text, '```\nsay "a" -- b...\n```\n');
      });

      testWidgets('inline code is as typed', (tester) async {
        final (buffer, platform) = await _pump(
          tester,
          'a `x` b',
          caret: 4,
          live: live,
        );
        await platform.type('"--"');
        expect(buffer.text, contains('"--"'));
      });

      testWidgets('the properties are as typed', (tester) async {
        final (buffer, platform) = await _pump(
          tester,
          '---\ntitle: \n---\n',
          caret: 11,
          live: live,
        );
        await platform.type('"a" -- b');
        expect(buffer.text, '---\ntitle: "a" -- b\n---\n');
      });

      testWidgets('a quote over a selection wraps it in the marks', (
        tester,
      ) async {
        final (buffer, platform) = await _pump(tester, 'say ok\n', live: live);
        tester
            .state<MarkdownSourceViewState>(find.byType(MarkdownSourceView))
            .select(const SelectionModel(anchor: 4, extent: 6));
        await tester.pump();
        await platform.type('"');
        expect(buffer.text, 'say “ok”\n');
      });

      testWidgets('nothing changes while it is off', (tester) async {
        final (buffer, platform) = await _pump(tester, '', smart: false);
        await platform.type('He said "hi" -- ok... don\'t');
        expect(buffer.text, 'He said "hi" -- ok... don\'t');
      });
    });
  }
}
