// The folds of a note open in a tab (#1396): handed in with the place the note
// is left at, put back when it opens again — on the lines that still say the
// same — and unfolded by Go to heading when the heading is inside one.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/markdown/fold_anchor.dart';
import 'package:niman/src/markdown/render/fold_command.dart';
import 'package:niman/src/markdown/render/source_view.dart';
import 'package:niman/src/ui/note_editor_options.dart';
import 'package:niman/src/ui/note_services.dart';
import 'package:niman/src/ui/note_view.dart';
import 'package:niman/src/ui/note_view_handle.dart';
import 'package:niman/src/workspace/note_memento.dart';

const String _text = '''
# Uno
intro

- alpha
  - alpha one
  - alpha two
- beta

```dart
void main() {}
```

## Due
text
more text
## Tre
end''';

Widget _note(
  Key key, {
  String text = _text,
  NoteMemento? memento,
  void Function(String, NoteMemento)? onMemento,
  bool active = true,
  bool live = false,
}) => MaterialApp(
  home: Scaffold(
    body: NoteView(
      key: key,
      path: '/n/a.md',
      options: const NoteEditorOptions(
        showLineNumbers: true,
        autofocusEditor: false,
        linkPreview: false,
      ),
      services: NoteServices(
        readNote: (_) async => text,
        writeNote: (_, _) async {},
      ),
      active: active,
      initialMemento: memento,
      onMemento: onMemento,
      showWysiwyg: live,
    ),
  ),
);

MarkdownSourceViewState _source(WidgetTester tester) =>
    tester.state<MarkdownSourceViewState>(find.byType(MarkdownSourceView));

void main() {
  late GlobalKey<State<NoteView>> key;

  setUp(() => key = GlobalKey<State<NoteView>>());

  NoteViewHandle handle() => key.currentState! as NoteViewHandle;

  testWidgets('a fold is handed in with the place, a moment after it', (
    tester,
  ) async {
    NoteMemento? handed;
    await tester.pumpWidget(
      _note(key, onMemento: (_, memento) => handed = memento),
    );
    await tester.pumpAndSettle();
    _source(tester).toggleFold(8);
    await tester.pump(const Duration(seconds: 2));
    expect(handed?.folds, [const FoldAnchor(line: 8, text: '```dart')]);
    handle().runFoldCommand(FoldCommand.unfoldAll);
    await tester.pump(const Duration(seconds: 2));
    expect(handed?.folds, isEmpty);
  });

  testWidgets('and handed in as the tab goes behind another', (tester) async {
    NoteMemento? handed;
    void keep(String _, NoteMemento memento) => handed = memento;
    await tester.pumpWidget(_note(key, onMemento: keep));
    await tester.pumpAndSettle();
    _source(tester)
      ..toggleFold(3)
      ..toggleFold(12);
    await tester.pumpWidget(_note(key, onMemento: keep, active: false));
    expect(handed?.folds?.map((fold) => fold.line), [3, 12]);
  });

  for (final live in [false, true]) {
    testWidgets('a memento puts the folds back (${live ? 'live' : 'source'})', (
      tester,
    ) async {
      await tester.pumpWidget(
        _note(
          key,
          live: live,
          memento: const NoteMemento(
            folds: [
              FoldAnchor(line: 3, text: '- alpha'),
              FoldAnchor(line: 8, text: '```dart'),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      final source = _source(tester);
      expect(source.isFolded(3), isTrue);
      expect(source.isFolded(8), isTrue);
      expect(
        find.textContaining('alpha two', findRichText: true),
        findsNothing,
      );
      expect(
        find.textContaining('void main', findRichText: true),
        findsNothing,
      );
    });
  }

  testWidgets('a note changed outside gets its folds on the lines they moved '
      'to, and loses the ones that are gone', (tester) async {
    // Two lines now stand above the fence, and the `- alpha` item is gone.
    const changed = '# Uno\nintro\n\nnew\nlines\n\n```dart\ncode\n```\n';
    await tester.pumpWidget(
      _note(
        key,
        text: changed,
        memento: const NoteMemento(
          folds: [
            FoldAnchor(line: 3, text: '- alpha'),
            FoldAnchor(line: 8, text: '```dart'),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();
    final source = _source(tester);
    expect(source.foldAnchors, [const FoldAnchor(line: 6, text: '```dart')]);
    expect(source.isFolded(6), isTrue);
  });

  testWidgets('Go to heading unfolds the section the heading is in', (
    tester,
  ) async {
    await tester.pumpWidget(_note(key));
    await tester.pumpAndSettle();
    final source = _source(tester)..toggleFold(0);
    await tester.pump();
    expect(find.textContaining('more text', findRichText: true), findsNothing);
    handle().goToHeading(15);
    await tester.pumpAndSettle();
    expect(source.isFolded(0), isFalse);
    expect(find.textContaining('more text', findRichText: true), findsWidgets);
    expect(source.widget.buffer.lineOf(source.selection.extent), 15);
    // A step lands on a heading inside a fold the same way.
    source
      ..toggleFold(0)
      ..placeCaret(0);
    await tester.pump();
    handle().stepHeading(1);
    await tester.pumpAndSettle();
    expect(source.isFolded(0), isFalse);
    expect(source.widget.buffer.lineOf(source.selection.extent), 12);
  });

  testWidgets('the caret landing in a folded range unfolds it', (tester) async {
    await tester.pumpWidget(_note(key));
    await tester.pumpAndSettle();
    final source = _source(tester)..toggleFold(8);
    await tester.pump();
    expect(source.isFolded(8), isTrue);
    handle().goToLine((line: 10, column: null));
    await tester.pumpAndSettle();
    expect(source.isFolded(8), isFalse);
  });
}
