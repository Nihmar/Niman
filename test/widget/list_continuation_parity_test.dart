// A numbered item with a nested list and a continuation paragraph is laid
// out alike in `live` and in the read view (#1497).
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/markdown/edit/selection_model.dart';
import 'package:niman/src/markdown/read_parser.dart';
import 'package:niman/src/markdown/render/markdown_read_view.dart';
import 'package:niman/src/markdown/render/markdown_theme.dart';
import 'package:niman/src/markdown/source_buffer.dart';
import 'package:niman/src/markdown/surface.dart';
import 'package:niman/src/preview/math_cache.dart';

const _note = '''
caret

1. **First item.** Text:
   - nested one
   - nested two

   Continuation paragraph of the first item, long enough to wrap.
2. **Second item**, with `code` and a [link](a.md).
''';

Future<void> _pump(
  WidgetTester tester, {
  required bool read,
  String note = _note,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (context) => read
              ? MarkdownReadView(
                  buffer: SourceBuffer.fromText(note),
                  parser: ReadParser(),
                  mathCache: MathCache(),
                )
              : MarkdownSurface(
                  buffer: SourceBuffer.fromText(note),
                  mode: MarkdownSurfaceMode.live,
                  theme: markdownThemeOf(context),
                  selection: const SelectionModel.at(0),
                  showLineNumbers: false,
                  mathCache: MathCache(),
                ),
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump();
}

Offset _glyph(WidgetTester tester, String word) {
  for (final p in tester.renderObjectList<RenderParagraph>(
    find.byType(RichText),
  )) {
    final at = p.text.toPlainText().indexOf(word);
    if (at < 0) continue;
    final box = p
        .getBoxesForSelection(
          TextSelection(baseOffset: at, extentOffset: at + 1),
        )
        .first;
    return p.localToGlobal(Offset(box.left, box.top));
  }
  throw StateError('"$word" is not on screen');
}

void main() {
  testWidgets('continuation paragraph and second item stand alike', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(900, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    const words = ['First item', 'nested one', 'Continuation', 'Second item'];
    Future<List<Offset>> places({required bool read}) async {
      await _pump(tester, read: read);
      final origin = _glyph(tester, 'caret');
      final out = [for (final w in words) _glyph(tester, w) - origin];
      return out;
    }

    final live = await places(read: false);
    final read = await places(read: true);
    for (var i = 0; i < words.length; i++) {
      // A numbered item's text stands up to two hundredths of a pixel right
      // in `live`, by the width of its hidden marker.
      expect(read[i].dx, closeTo(live[i].dx, 0.05), reason: words[i]);
      expect(read[i].dy, closeTo(live[i].dy, 0.01), reason: words[i]);
    }
    // The paragraph is the item's: under its text, left of the nested list.
    expect(live[2].dx, closeTo(live[0].dx, 0.05));
    expect(live[2].dx, lessThan(live[1].dx));
    expect(live[3].dx, closeTo(live[0].dx, 0.05));
  });

  for (final read in [false, true]) {
    testWidgets('inline code is monospace in ${read ? 'read' : 'live'}', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(900, 700);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await _pump(tester, read: read);
      final paragraph = tester
          .renderObjectList<RenderParagraph>(find.byType(RichText))
          .firstWhere((p) => p.text.toPlainText().contains('Second item'));
      final at = paragraph.text.toPlainText().indexOf('code') + 1;
      final span = paragraph.text.getSpanForPosition(TextPosition(offset: at));
      expect((span! as TextSpan).style?.fontFamily, 'monospace');
    });
  }

  testWidgets('every block of an item after a blank line stands as in read', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(900, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    const note = '''
caret

1. first item

   ```
   zcode
   ```

   > zquote

   | zhead | b |
   |---|---|
   | zcell | 2 |

   <div>zhtml</div>

   - znested

   zlast paragraph
2. zsecond
''';
    const words = [
      'first item',
      'zcode',
      'zquote',
      'zhead',
      'zcell',
      'zhtml',
      'znested',
      'zlast',
      'zsecond',
    ];
    Future<List<Offset>> places({required bool read}) async {
      await _pump(tester, read: read, note: note);
      final origin = _glyph(tester, 'caret');
      return [for (final w in words) _glyph(tester, w) - origin];
    }

    final live = await places(read: false);
    final read = await places(read: true);
    for (var i = 0; i < words.length; i++) {
      expect(read[i].dx, closeTo(live[i].dx, 0.05), reason: words[i]);
      expect(read[i].dy, closeTo(live[i].dy, 0.05), reason: words[i]);
    }
  });
}
