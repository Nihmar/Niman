// The spelling pane's choice of the note's language (#1470).
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/spellcheck/editor_spell_check.dart';
import 'package:niman/src/spellcheck/spell_check_sheet.dart';
import 'package:niman/src/spellcheck/spell_checker.dart';
import 'package:niman/src/spellcheck/spell_language_row.dart';

Future<List<String?>> _pump(
  WidgetTester tester, {
  String? current,
  bool available = true,
}) async {
  final chosen = <String?>[];
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: SpellCheckSheet(
          docked: true,
          start: () =>
              EditorSpellCheck(createChecker: (_) => const NoopSpellChecker())
                  .startScan(
                    lineCount: 0,
                    lineAt: (_) => (text: '', skip: const <TextRange>[]),
                  ),
          suggest: (_) => const <String>[],
          apply: (issue, replacement) => true,
          available: available,
          language: SpellLanguageChoice(
            current: current,
            choices: () async => ['en-US', 'it-IT'],
            choose: chosen.add,
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  return chosen;
}

void main() {
  testWidgets('offers the languages the machine has, and the library', (
    tester,
  ) async {
    final chosen = await _pump(tester, available: false);
    await tester.tap(find.byKey(const Key('spell-language')));
    await tester.pumpAndSettle();
    expect(find.text('it-IT'), findsOneWidget);
    expect(find.text('en-US'), findsOneWidget);
    await tester.tap(find.text('it-IT').last);
    await tester.pumpAndSettle();
    expect(chosen, ['it-IT']);
  });

  testWidgets('says a language with no dictionary is not checked', (
    tester,
  ) async {
    await _pump(tester, current: 'fr', available: false);
    expect(find.byKey(const Key('spell-language-missing')), findsOneWidget);
    // The note's own language is in the menu, installed or not.
    await tester.tap(find.byKey(const Key('spell-language')));
    await tester.pumpAndSettle();
    expect(find.text('fr'), findsWidgets);
  });

  testWidgets('is quiet while the language is checked', (tester) async {
    await _pump(tester, current: 'it-IT');
    expect(find.byKey(const Key('spell-language-missing')), findsNothing);
  });
}
