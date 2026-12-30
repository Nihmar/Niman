// An open note written together with another device (lib/src/ui/note_live.dart),
// over the real server (server/): the other's letters and caret, the undo
// that stays the writer's own, and a note that may only be read.
import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/sync/server/server_certificates.dart';
import 'package:niman/src/sync/server/server_entry.dart';
import 'package:niman/src/sync/server/server_link.dart';
import 'package:niman/src/ui/note_editor_handle.dart';
import 'package:niman/src/ui/note_editor_options.dart';
import 'package:niman/src/ui/note_services.dart';
import 'package:niman/src/ui/note_view.dart';
import 'package:niman/src/ui/strings.dart';

import '../support/live_test_editor.dart';
import '../support/sync_server_rig.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  setUp(() => HttpOverrides.global = null);
  tearDownAll(SyncServerRig.clean);

  late SyncServerRig rig;
  late SyncServerDevice a;
  late SyncServerDevice b;

  /// Two people with `a.md`, the second as [role], both syncing.
  Future<void> start(ServerRole role) async {
    const entry = ServerEntry(label: 'test');
    rig = await SyncServerRig.start();
    a = await SyncServerDevice.create('a');
    final owner = await entry.setup(rig.url, code: rig.code, name: 'Ada');
    a.account = owner;
    final space = await a.client.createSpace('Notes');
    await a.connect(owner, space);
    a.write('a.md', 'one\ntwo\n');
    await a.sync();
    b = await SyncServerDevice.create('b');
    final link = ServerLink.parse('${await a.client.invite(space, role)}')!;
    await b.connect(
      await entry.join(await entry.open(link), name: 'Bob'),
      space,
    );
    await b.sync();
    for (final one in [a, b]) {
      final service = await one.start();
      await SyncServerDevice.until(() => service.server.connected);
    }
    // The note runs on the test's clock, a sync does not: from here on this
    // device syncs only when asked to.
    await b.engine.idle;
    b.service!.scheduler.dispose();
  }

  Future<void> stop() async {
    for (final one in [a, b]) {
      one.client.close();
      await one.close();
    }
    await rig.close();
  }

  /// Lets the real server and the note's own timers go on until [done].
  Future<void> until(WidgetTester tester, bool Function() done) async {
    for (var tries = 0; !done(); tries++) {
      if (tries == 1000) fail('it never came');
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pump(const Duration(milliseconds: 20));
    }
  }

  Widget app(SyncServerDevice device) => MaterialApp(
    home: Scaffold(
      body: NoteView(
        options: const NoteEditorOptions(
          showLineNumbers: true,
          autofocusEditor: false,
        ),
        path: device.file('a.md').path,
        services: NoteServices(
          libraryRoot: device.path,
          server: device.service!.server,
          writeNote: (path, content) async {
            device.write('a.md', content);
          },
        ),
      ),
    ),
  );

  NoteEditorHandle handle(WidgetTester tester) =>
      tester.state<State<NoteView>>(find.byType(NoteView)) as NoteEditorHandle;

  String shown(WidgetTester tester) => handle(tester).editorParts.text.text;

  testWidgets('the letters of the other come in, and undo is one’s own', (
    tester,
  ) async {
    await tester.runAsync(() => start(ServerRole.editor));
    await tester.pumpWidget(app(b));
    await until(tester, () => shown(tester) == 'one\ntwo\n');
    late LiveTestEditor ada;
    await tester.runAsync(() async => ada = LiveTestEditor(a, 'a.md'));
    await until(
      tester,
      () => find.byKey(const Key('live-people')).evaluate().isNotEmpty,
    );

    await tester.runAsync(() async => ada.type('one', ' by Ada'));
    await until(tester, () => shown(tester) == 'one by Ada\ntwo\n');
    final note = tester.state<State<NoteView>>(
      find.byType(NoteView),
    ) as NoteEditorHandle;
    note.editorParts.session.surface!.replaceRange(0, 0, 'Bob: ');
    await until(tester, () => ada.text == 'Bob: one by Ada\ntwo\n');
    expect(find.byTooltip(AppStrings.srvLiveWith('Ada')), findsOneWidget);
    expect(find.text('A'), findsOneWidget);

    note.editorParts.session.surface!.undo();
    await until(tester, () => ada.text == 'one by Ada\ntwo\n');
    expect(shown(tester), ada.text);

    // Left: the other is told.
    await tester.pumpWidget(const SizedBox());
    await until(tester, () => !ada.live.others);
    await tester.runAsync(ada.close);
    await tester.runAsync(stop);
  }, skip: SyncServerRig.skip != null);

  testWidgets('a note to read only is read as it is written', (tester) async {
    await tester.runAsync(() => start(ServerRole.reader));
    await tester.pumpWidget(app(b));
    await until(tester, () => shown(tester) == 'one\ntwo\n');
    await until(
      tester,
      () => find.byKey(const Key('live-read-only')).evaluate().isNotEmpty,
    );
    final note = tester.state<State<NoteView>>(
      find.byType(NoteView),
    ) as NoteEditorHandle;
    note.editorParts.session.surface!.replaceRange(0, 0, 'no');
    await tester.pump();
    expect(shown(tester), 'one\ntwo\n');
    expect(find.text(AppStrings.srvReadOnly), findsOneWidget);

    late LiveTestEditor ada;
    await tester.runAsync(() async => ada = LiveTestEditor(a, 'a.md'));
    await until(tester, () => ada.live.others);
    await tester.runAsync(() async => ada.type('one', ' more'));
    await until(tester, () => shown(tester) == 'one more\ntwo\n');
    expect(note.editorParts.saves.dirty, isFalse);
    // The other leaves: the file, which came meanwhile, is what is shown.
    await tester.runAsync(ada.close);
    await until(tester, () => !note.editorParts.live.ownsText);
    await tester.runAsync(() async {
      while (b.read('a.md') != 'one more\ntwo\n') {
        await b.sync();
      }
    });
    await until(tester, () => shown(tester) == 'one more\ntwo\n');
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 4));
    await tester.runAsync(stop);
  }, skip: SyncServerRig.skip != null);
}
