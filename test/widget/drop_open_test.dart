// Issue #75 in the app: what is dropped on the window reaches the same
// flows a launch does. A Markdown file opens as #77 opens one; a folder
// of the library is shown in the tree; a folder from elsewhere is offered
// for import and shown once it is in; with no library open, a folder
// opens as one; and what cannot be opened is named.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/app.dart';
import 'package:niman/src/core/launch_requests.dart';
import 'package:niman/src/library/library_state.dart';
import 'package:niman/src/todo/todo_source.dart';
import 'package:niman/src/ui/drop_target.dart';
import 'package:niman/src/ui/window_controller.dart';
import 'package:path/path.dart' as p;

import '../fakes/fake_library_session.dart';
import '../fakes/fake_todo_source.dart';
import '../fakes/fake_window_controller.dart';
import '../fakes/shell_harness.dart';

void main() {
  late FakeLibrarySession controller;
  late FakeFilePicker filePicker;
  late LaunchRequests requests;

  setUp(() {
    controller = FakeLibrarySession();
    filePicker = useFakeFilePicker();
    requests = LaunchRequests();
  });

  Future<void> pumpApp(WidgetTester tester) async {
    setSurfaceSize(tester, const Size(1400, 900));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          librarySessionProvider.overrideWithValue(controller),
          todoSourceFactoryProvider.overrideWithValue((_) => FakeTodoSource()),
          windowControllerProvider.overrideWithValue(
            FakeWindowController(customTitleBar: true),
          ),
          launchRequestsProvider.overrideWithValue(requests),
        ],
        child: const NimanApp(),
      ),
    );
    await settle(tester);
  }

  void drop(WidgetTester tester, List<String> paths, {Set<String>? dirs}) =>
      deliverDrop(
        sortDrop(paths, isFolder: (path) => dirs?.contains(path) ?? false),
        requests,
        ScaffoldMessenger.of(tester.element(find.byType(Scaffold).first)),
      );

  final outside = find.byKey(const Key('outside-file-bar'));

  /// Drops [folder], from outside the library, and waits for the offer to
  /// import it: the folder is scanned on a background isolate first, real
  /// disk work that a loaded runner takes its time over.
  Future<void> dropOutsideFolder(WidgetTester tester, String folder) async {
    final offer = find.byKey(const Key('import-folder'));
    drop(tester, [folder], dirs: {folder});
    for (var i = 0; i < 250 && offer.evaluate().isEmpty; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump();
    }
    await settle(tester);
  }

  testWidgets('a Markdown file opens on its own; the rest is named', (
    tester,
  ) async {
    await pumpApp(tester);
    await openLibrary(tester, filePicker);
    drop(tester, ['/elsewhere/a.md', '/elsewhere/photo.png']);
    await settle(tester);
    expect(outside, findsOne);
    expect(find.textContaining('photo.png'), findsOne);
  });

  testWidgets('a web page nobody can be asked about is named, as any file '
      'nothing opens is', (tester) async {
    await pumpApp(tester);
    drop(tester, ['/elsewhere/page.html']);
    await settle(tester);
    expect(find.textContaining('page.html'), findsOne);
  });

  testWidgets('a web page dropped on a library is asked about, not '
      'attached unasked (#1293)', (tester) async {
    await pumpApp(tester);
    await openLibrary(tester, filePicker);
    drop(tester, ['/elsewhere/page.html', '/elsewhere/photo.png']);
    await settle(tester);
    // With no note open: the dialog, its attaching choices disabled.
    expect(find.byKey(const Key('html-drop-dialog')), findsOne);
    expect(
      tester
          .widget<ListTile>(find.byKey(const Key('html-drop-attach')))
          .enabled,
      isFalse,
    );
    expect(find.textContaining('photo.png'), findsOne);
    await tester.tap(find.byKey(const Key('html-drop-cancel')));
    await settle(tester);
    expect(find.byKey(const Key('html-drop-dialog')), findsNothing);
  });

  testWidgets('a folder of the library is shown in the tree', (tester) async {
    await pumpApp(tester);
    await openLibrary(tester, filePicker);
    await controller.createFolder(parentPath: '', name: 'Work');
    await controller.createFolder(parentPath: 'Work', name: 'Plans');
    await settle(tester);
    final path = '${controller.root}/Work/Plans';
    drop(tester, [path], dirs: {path});
    await settle(tester);
    // Its parent opened on the way to it.
    expect(noteRow('Plans'), findsOne);
  });

  testWidgets('a folder from elsewhere is offered for import, copied in, '
      'and left to the watcher', (tester) async {
    final tmp = Directory.systemTemp.createTempSync('niman-drop');
    addTearDown(() => tmp.deleteSync(recursive: true));
    final drafts = Directory(p.join(tmp.path, 'Drafts'))..createSync();
    File(p.join(drafts.path, 'one.md')).writeAsStringSync('# One');
    await pumpApp(tester);
    await openLibrary(tester, filePicker, parent: tmp.path);

    await dropOutsideFolder(tester, drafts.path);
    expect(find.byKey(const Key('import-folder')), findsOne);

    await tester.tap(find.byKey(const Key('import-folder-yes')));
    // The copy is real disk work on a background isolate: let it run, a
    // frame at a time.
    final copied = File(p.join(controller.root!, 'Drafts', 'one.md'));
    final notice = find.textContaining('Imported into Drafts');
    // Until the notice is up, not only the file: the copy's last write
    // lands before the isolate answers, and a loaded runner saw the file
    // with the answer still on its way.
    for (var i = 0; i < 250 && notice.evaluate().isEmpty; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump();
    }
    await settle(tester);
    expect(copied.existsSync(), isTrue);
    // The import no longer blocks the frame on a full rescan (#382): what
    // landed is left to the watcher, so no rescan is asked for here.
    expect(controller.rescans, 0);
    expect(notice, findsOne);
  });

  testWidgets('declined, the import writes nothing', (tester) async {
    final tmp = Directory.systemTemp.createTempSync('niman-drop');
    addTearDown(() => tmp.deleteSync(recursive: true));
    final drafts = Directory(p.join(tmp.path, 'Drafts'))..createSync();
    File(p.join(drafts.path, 'one.md')).writeAsStringSync('# One');
    await pumpApp(tester);
    await openLibrary(tester, filePicker, parent: tmp.path);
    await dropOutsideFolder(tester, drafts.path);
    await tester.tap(find.text('Cancel'));
    await settle(tester);
    expect(Directory(p.join(controller.root!, 'Drafts')).existsSync(), isFalse);
  });

  testWidgets('with no library open, a folder opens as one', (tester) async {
    await pumpApp(tester);
    drop(tester, ['/some/notes'], dirs: {'/some/notes'});
    await settle(tester);
    expect(controller.root, '/some/notes');
    expect(noteTree(), findsOne);
  });
}
