// Where an export says it landed (#24): the folder it was written into is
// shown in the tree only while that library is still the one open, and a
// file written into the library open now is told to its index.
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/ui/export_delivery.dart';
import 'package:niman/src/ui/export_destination.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:path/path.dart' as p;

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
      wrote: (_, _) async {},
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

  group('a file written into the library is told to its index', () {
    late Directory library;
    late List<String> told;
    setUp(() {
      library = Directory.systemTemp.createTempSync('niman_export_landing_');
      Directory(p.join(library.path, 'Docs')).createSync();
      told = [];
    });
    tearDown(() => library.deleteSync(recursive: true));

    ExportDelivery delivery({required String? open, String? saved}) =>
        ExportDelivery(
          saveExportFile: ({
            required name,
            required bytes,
            required mimeType,
            required dialogTitle,
            initialDirectory,
          }) async => saved,
          pickExportFolder: ({required dialogTitle, initialDirectory}) async =>
              null,
          wide: () => true,
          reveal: (_) {},
          openRoot: () => open,
          wrote: (root, path) async => told.add(path),
        );

    test("a folder's export published in the library", () async {
      final exports = delivery(open: library.path);
      final target = (await exports.treeTarget(
        const ExportIntoLibrary('Docs'),
        name: 'Docs',
        extension: 'zip',
        root: library.path,
      ))!;
      File(target.path).writeAsBytesSync([1, 2, 3]);
      final landing = await exports.publishTree(target, root: library.path);
      expect(told, [landing.path]);
      expect(p.isWithin(p.join(library.path, 'Docs'), landing.path!), isTrue);
    });

    test('nothing is told when another library is open now', () async {
      final exports = delivery(open: p.join(library.path, '..', 'other'));
      final target = (await exports.treeTarget(
        const ExportIntoLibrary('Docs'),
        name: 'Docs',
        extension: 'zip',
        root: library.path,
      ))!;
      File(target.path).writeAsBytesSync([1, 2, 3]);
      await exports.publishTree(target, root: library.path);
      expect(told, isEmpty);
    });

    testWidgets('a note exported into the library, and one the save dialog '
        'put there', (tester) async {
      final saved = p.join(library.path, 'Docs', 'picked.pdf');
      final exports = delivery(open: library.path, saved: saved);
      late BuildContext context;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (inner) {
                context = inner;
                return const SizedBox();
              },
            ),
          ),
        ),
      );
      final built = (
        payload: (
          name: 'note.md',
          bytes: Uint8List.fromList([35, 32, 65]),
          mimeType: 'text/markdown',
        ),
        selectable: true,
        engineFailure: null,
      );
      await tester.runAsync(
        () => exports.deliverNote(
          context,
          built,
          const ExportIntoLibrary('Docs'),
          root: library.path,
        ),
      );
      expect(told, [p.join(library.path, 'Docs', 'note.md')]);
      await tester.runAsync(
        () => exports.deliverNote(
          context,
          built,
          const ExportOutside(),
          root: library.path,
        ),
      );
      expect(told.last, saved, reason: 'the dialog pointed into the library');
      await tester.pump(const Duration(seconds: 10));
    });
  });
}
