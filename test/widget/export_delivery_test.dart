// Where an export says it landed (#24): the folder it was written into is
// shown in the tree only while that library is still the one open.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/ui/export_delivery.dart';
import 'package:niman/src/ui/strings.dart';

void main() {
  late List<String> revealed;

  setUp(() => revealed = <String>[]);

  Future<void> land(
    WidgetTester tester, {
    required String? open,
    String written = '/libs/one',
  }) async {
    final delivery = ExportDelivery(
      saveExportFile: ({
        required name,
        required bytes,
        required mimeType,
        required dialogTitle,
        initialDirectory,
      }) async => null,
      pickExportFolder: ({required dialogTitle, initialDirectory}) async =>
          null,
      wide: () => true,
      reveal: revealed.add,
      openRoot: () => open,
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              key: const Key('land'),
              onPressed: () => delivery.showLanded(context, (
                place: 'Docs/note.pdf',
                path: '$written/Docs/note.pdf',
                folder: 'Docs',
                root: written,
              )),
              child: const Text('land'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('land')));
    await tester.pump();
  }

  testWidgets('the folder is shown while its library is the one open', (
    tester,
  ) async {
    await land(tester, open: '/libs/one');

    expect(revealed, ['Docs']);
    expect(find.text(AppStrings.exportDone('Docs/note.pdf')), findsOne);
  });

  testWidgets('another library open: the banner, and no reveal', (
    tester,
  ) async {
    await land(tester, open: '/libs/two');

    expect(revealed, isEmpty);
    expect(find.text(AppStrings.exportDone('Docs/note.pdf')), findsOne);
  });

  testWidgets('the library closed: no reveal either', (tester) async {
    await land(tester, open: null);

    expect(revealed, isEmpty);
  });
}
