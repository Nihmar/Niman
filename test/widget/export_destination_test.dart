// Where an export goes (#24): the dialog's two choices, the folder the
// library one goes into, and what each way out answers.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/ui/export_destination.dart';
import 'package:niman/src/ui/strings.dart';

void main() {
  late ExportDestination? answer;
  late bool answered;
  late List<String> asked;
  late String? picked;

  setUp(() {
    answer = null;
    answered = false;
    asked = <String>[];
    picked = null;
  });

  Future<void> openDialog(WidgetTester tester, {String folder = 'Docs'}) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            key: const Key('open'),
            onPressed: () async {
              answer = await showExportDestinationDialog(
                context,
                what: 'Export "Note" as PDF',
                folder: folder,
                pickFolder: (current) async {
                  asked.add(current);
                  return picked;
                },
              );
              answered = true;
            },
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('open')));
    await tester.pumpAndSettle();
  }

  testWidgets('it names what is exported and starts outside the app', (
    tester,
  ) async {
    await openDialog(tester);

    expect(find.byKey(const Key('export-destination-dialog')), findsOne);
    expect(find.text('Export "Note" as PDF'), findsOne);
    expect(find.text(AppStrings.exportDestinationOutside), findsOne);
    expect(find.text(AppStrings.exportDestinationLibrary), findsOne);

    await tester.tap(find.byKey(const Key('export-destination-start')));
    await tester.pumpAndSettle();
    expect(answer, isA<ExportOutside>());
  });

  testWidgets('the folder is for the library only', (tester) async {
    await openDialog(tester);

    ListTile folder() => tester.widget<ListTile>(
      find.descendant(
        of: find.byKey(const Key('export-destination-folder')),
        matching: find.byType(ListTile),
      ),
    );
    expect(folder().enabled, isFalse);
    // A tap on the greyed row asks nothing.
    await tester.tap(find.byKey(const Key('export-destination-folder')));
    await tester.pumpAndSettle();
    expect(asked, isEmpty);

    await tester.tap(find.byKey(const Key('export-destination-library')));
    await tester.pumpAndSettle();
    expect(folder().enabled, isTrue);
    expect(find.text('Docs'), findsOne);
  });

  testWidgets('into the library answers the folder it started in', (
    tester,
  ) async {
    await openDialog(tester);
    await tester.tap(find.byKey(const Key('export-destination-library')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('export-destination-start')));
    await tester.pumpAndSettle();

    expect(answer, isA<ExportIntoLibrary>());
    expect((answer! as ExportIntoLibrary).folder, 'Docs');
  });

  testWidgets('the picker starts from the folder shown and replaces it', (
    tester,
  ) async {
    picked = 'Docs/Reports';
    await openDialog(tester);
    await tester.tap(find.byKey(const Key('export-destination-library')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('export-destination-folder')));
    await tester.pumpAndSettle();

    expect(asked, ['Docs']);
    expect(find.text('Docs/Reports'), findsOne);
    await tester.tap(find.byKey(const Key('export-destination-start')));
    await tester.pumpAndSettle();
    expect((answer! as ExportIntoLibrary).folder, 'Docs/Reports');
  });

  testWidgets('a dismissed picker keeps the folder', (tester) async {
    picked = null;
    await openDialog(tester);
    await tester.tap(find.byKey(const Key('export-destination-library')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('export-destination-folder')));
    await tester.pumpAndSettle();

    expect(asked, ['Docs']);
    expect(find.text('Docs'), findsOne);
  });

  testWidgets('the top of the library reads as the library root', (
    tester,
  ) async {
    await openDialog(tester, folder: '');
    await tester.tap(find.byKey(const Key('export-destination-library')));
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.libraryRoot), findsOne);
    await tester.tap(find.byKey(const Key('export-destination-start')));
    await tester.pumpAndSettle();
    expect((answer! as ExportIntoLibrary).folder, '');
  });

  testWidgets('choosing outside again after the library goes outside', (
    tester,
  ) async {
    await openDialog(tester);
    await tester.tap(find.byKey(const Key('export-destination-library')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('export-destination-outside')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('export-destination-start')));
    await tester.pumpAndSettle();

    expect(answer, isA<ExportOutside>());
  });

  testWidgets('Cancel answers nothing', (tester) async {
    await openDialog(tester);
    await tester.tap(find.byKey(const Key('export-destination-library')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('export-destination-cancel')));
    await tester.pumpAndSettle();

    expect(answered, isTrue);
    expect(answer, isNull);
    expect(find.byKey(const Key('export-destination-dialog')), findsNothing);
  });
}
