// A diagram saved as an image: asked where it goes as a note's export is,
// then written outside the app through the save dialog, or into a folder of
// the library.

import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/diagrams/diagram_image.dart';
import 'package:niman/src/diagrams/diagram_result.dart';
import 'package:niman/src/diagrams/diagram_style.dart';
import 'package:niman/src/markdown/render/diagram_save_scope.dart';
import 'package:niman/src/ui/diagram_export_flow.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:path/path.dart' as p;

import '../fakes/fake_export_seams.dart';

/// One call of the save dialog.
typedef _Asked = ({
  String name,
  Uint8List bytes,
  String mimeType,
  String? initialDirectory,
});

Finder _key(String key) => find.byKey(Key(key));

/// Lets real time pass and the fake clock's work run, turn about, until
/// [done]: the picture is drawn and encoded, and the file written, for real.
Future<void> _settleUntil(WidgetTester tester, bool Function() done) async {
  for (var i = 0; i < 300 && !done(); i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 10)),
    );
    await tester.pump();
  }
  expect(done(), isTrue, reason: 'the flow did not finish');
  await tester.pumpAndSettle();
}

DiagramSaveRequest _request(DiagramImageFormat format) {
  const style = DiagramStyle();
  final result = resolveDiagram('flowchart LR\n  A --> B', style);
  final drawing = (result as DiagramReady).drawing;
  return (
    drawing: drawing,
    style: style,
    background: const Color(0xFFFFFFFF),
    format: format,
    source: 'flowchart LR\n  A --> B',
    fenceLine: 3,
  );
}

void main() {
  late Directory root;
  late List<_Asked> asked;
  late List<String> revealed;
  late List<String> told;

  setUp(() {
    root = Directory.systemTemp.createTempSync('niman-diagram-');
    Directory(p.join(root.path, 'Plans')).createSync();
    asked = [];
    revealed = [];
    told = [];
  });

  tearDown(() => root.deleteSync(recursive: true));

  // The shell's context, and whether the tab the button is on is open.
  late BuildContext shell;
  late ValueNotifier<bool> tabOpen;

  Future<void> start(
    WidgetTester tester,
    DiagramImageFormat format, {
    Future<String?> Function(String root)? startFolder,
  }) async {
    final flow = DiagramExportFlow(
      root: () => root.path,
      context: () => shell,
      seams: fakeExportSeams(
        save:
            ({
              required name,
              required bytes,
              required mimeType,
              required dialogTitle,
              initialDirectory,
            }) async {
              asked.add((
                name: name,
                bytes: bytes,
                mimeType: mimeType,
                initialDirectory: initialDirectory,
              ));
              return '/picked/$name';
            },
      ),
      reveal: revealed.add,
      pickFolder: (context, current) async => current,
      startFolder: startFolder ?? (root) async => root,
      wrote: (path) async => told.add(path),
    );
    tabOpen = ValueNotifier(true);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) {
              shell = context;
              return ValueListenableBuilder<bool>(
                valueListenable: tabOpen,
                builder: (context, open, _) => open
                    ? TextButton(
                        key: const Key('save'),
                        onPressed: () => unawaited(
                          flow.save(
                            notePath: p.join(root.path, 'Plans', 'Week.md'),
                            stem: 'Week - Diagram 2',
                            request: _request(format),
                          ),
                        ),
                        child: const Text('save'),
                      )
                    : const SizedBox(),
              );
            },
          ),
        ),
      ),
    );
    await tester.tap(_key('save'));
    await tester.pumpAndSettle();
  }

  testWidgets('outside the app: the save dialog gets the picture', (
    tester,
  ) async {
    await start(tester, DiagramImageFormat.png);
    expect(
      find.text(
        AppStrings.exportDestinationWhat('PNG', 'Week - Diagram 2.png'),
      ),
      findsOneWidget,
    );
    await tester.tap(_key('export-destination-start'));
    await _settleUntil(tester, () => asked.isNotEmpty);

    final call = asked.single;
    expect(call.name, 'Week - Diagram 2.png');
    expect(call.mimeType, 'image/png');
    expect(call.bytes.sublist(1, 4), 'PNG'.codeUnits);
    expect(call.initialDirectory, root.path);
    expect(
      find.text(AppStrings.exportDone('/picked/Week - Diagram 2.png')),
      findsOneWidget,
    );
    expect(told, isEmpty);
  });

  testWidgets('into the library: the file beside its note', (tester) async {
    await start(tester, DiagramImageFormat.svg);
    await tester.tap(_key('export-destination-library'));
    await tester.pump();
    await tester.tap(_key('export-destination-start'));
    final file = File(p.join(root.path, 'Plans', 'Week - Diagram 2.svg'));
    await _settleUntil(tester, () => revealed.isNotEmpty);

    expect(asked, isEmpty);
    expect(file.readAsStringSync(), startsWith('<svg '));
    expect(revealed, ['Plans']);
    expect(told, [file.path]);
    expect(
      find.text(AppStrings.exportDone('Plans/Week - Diagram 2.svg')),
      findsOneWidget,
    );
  });

  testWidgets('the question dismissed: nothing is written', (tester) async {
    await start(tester, DiagramImageFormat.jpg);
    await tester.tap(_key('export-destination-cancel'));
    await tester.pumpAndSettle();

    expect(asked, isEmpty);
    expect(Directory(p.join(root.path, 'Plans')).listSync(), isEmpty);
  });

  testWidgets('a folder the dialog cannot open at is said, not lost', (
    tester,
  ) async {
    await start(
      tester,
      DiagramImageFormat.png,
      startFolder: (root) async => throw StateError('no folder'),
    );
    await tester.tap(_key('export-destination-start'));
    await tester.pump();
    final failure = AppStrings.exportFailed(StateError('no folder'));
    for (var i = 0; i < 300 && find.text(failure).evaluate().isEmpty; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pump();
    }

    expect(find.text(failure), findsOneWidget);
    expect(asked, isEmpty);
  });

  testWidgets('the tab closed once the place is chosen: still saved', (
    tester,
  ) async {
    await start(tester, DiagramImageFormat.png);
    await tester.tap(_key('export-destination-start'));
    await tester.pump();
    tabOpen.value = false;
    await tester.pump();
    await _settleUntil(tester, () => asked.isNotEmpty);

    expect(asked.single.name, 'Week - Diagram 2.png');
    expect(
      find.text(AppStrings.exportDone('/picked/Week - Diagram 2.png')),
      findsOneWidget,
    );
  });
}
