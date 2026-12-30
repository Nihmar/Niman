// Encrypting a library on this device, from the settings to the password
// asked at the next opening, on real files.

import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/core/sealed/device_folders.dart';
import 'package:niman/src/core/sealed/sealed_files.dart';
import 'package:niman/src/db/app_database.dart';
import 'package:niman/src/library/library_seals.dart';
import 'package:niman/src/library/library_state.dart';
import 'package:niman/src/ui/seal/seal_settings.dart';
import 'package:niman/src/ui/seal/unlock_library_screen.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:path/path.dart' as p;

import '../fakes/fake_sync_secret_store.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  /// Lets the real files be worked on until [done].
  Future<void> until(WidgetTester tester, bool Function() done) async {
    for (var tries = 0; !done(); tries++) {
      if (tries == 1500) fail('it never came');
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pump(const Duration(milliseconds: 20));
    }
    await tester.pump(const Duration(milliseconds: 400));
  }

  Future<void> tap(WidgetTester tester, String key) async {
    final found = find.byKey(Key(key));
    await until(tester, () => found.evaluate().isNotEmpty);
    await tester.ensureVisible(found);
    await tester.pump();
    await tester.tap(found);
    await tester.pump(const Duration(milliseconds: 400));
  }

  Future<void> type(WidgetTester tester, String key, String text) =>
      tester.enterText(find.byKey(Key(key)), text);

  testWidgets('a password, the files, locked, opened, and given back', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(390, 844)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final base = Directory.systemTemp.createTempSync('niman-seal-ui-');
    final root = p.join(base.path, 'Notes');
    File(p.join(root, 'a.md'))
      ..createSync(recursive: true)
      ..writeAsStringSync('one\n');
    final folders = (
      DeviceFolders.support,
      DeviceFolders.cache,
      DeviceFolders.plain,
    );
    DeviceFolders.support = () async => p.join(base.path, 'support');
    DeviceFolders.plain = DeviceFolders.support;
    DeviceFolders.cache = () async => p.join(base.path, 'cache');
    final system = <String, String>{};
    LibrarySeals.shared = LibrarySeals((
      read: (key) async => system[key],
      write: (key, value) async => system[key] = value,
      delete: (key) async => system.remove(key),
    ));
    final session = LibraryController(
      () async => AppDatabase(NativeDatabase.memory()),
      indexDbFactory: defaultIndexDatabase,
      indexFileOf: libraryIndexFile,
      syncSecrets: FakeSyncSecretStore(),
    );
    addTearDown(() {
      DeviceFolders.support = folders.$1;
      DeviceFolders.cache = folders.$2;
      DeviceFolders.plain = folders.$3;
      LibrarySeals.shared = LibrarySeals();
      SealedFiles.roots = const [];
      DeviceFolders.sealedLibrary = null;
      base.deleteSync(recursive: true);
    });

    await tester.pumpWidget(
      ProviderScope(child: MaterialApp(home: _Home(session))),
    );
    unawaited(session.open(root, create: false));
    final start = find.byKey(const Key('seal-start'));
    await until(tester, () => start.evaluate().isNotEmpty);

    await type(tester, 'seal-password', 'short');
    await tap(tester, 'seal-start');
    expect(find.text(AppStrings.sealShort), findsOneWidget);
    await type(tester, 'seal-password', 'a long password');
    await type(tester, 'seal-again', 'another');
    await tap(tester, 'seal-start');
    expect(find.text(AppStrings.sealDiffer), findsOneWidget);
    await type(tester, 'seal-again', 'a long password');
    await tap(tester, 'seal-start');
    final encrypted = find.text(AppStrings.sealDone);
    await until(tester, () => encrypted.evaluate().isNotEmpty);
    await tap(tester, 'seal-done');
    expect(rawFile(p.join(root, 'a.md')).existsSync(), isFalse);
    expect(rawFile(p.join(root, 'a.md.sealed')).existsSync(), isTrue);

    // Asked again, with another password.
    await tap(tester, 'seal-change');
    await type(tester, 'seal-dialog-password', 'a long password');
    await type(tester, 'seal-dialog-new', 'a new password');
    await type(tester, 'seal-dialog-again', 'a new password');
    await tap(tester, 'seal-dialog-go');
    final changed = find.text(AppStrings.sealChanged);
    await until(tester, () => changed.evaluate().isNotEmpty);
    await tap(tester, 'seal-lock');
    final password = find.byKey(const Key('unlock-password'));
    await until(tester, () => password.evaluate().isNotEmpty);
    expect(SealedFiles.roots, isEmpty);
    await type(tester, 'unlock-password', 'a long password');
    await tap(tester, 'unlock-open');
    final wrong = find.text(AppStrings.sealWrong);
    await until(tester, () => wrong.evaluate().isNotEmpty);
    await type(tester, 'unlock-password', 'a new password');
    await tap(tester, 'unlock-keep');
    await tap(tester, 'unlock-open');
    final stop = find.byKey(const Key('seal-stop'));
    await until(tester, () => stop.evaluate().isNotEmpty);
    expect(system, hasLength(1));

    await tap(tester, 'seal-stop');
    await type(tester, 'seal-dialog-password', 'a new password');
    await tap(tester, 'seal-dialog-go');
    final given = find.text(AppStrings.sealUndone);
    await until(tester, () => given.evaluate().isNotEmpty);
    await tap(tester, 'seal-done');
    expect(rawFile(p.join(root, 'a.md')).readAsStringSync(), 'one\n');
    expect(system, isEmpty);

    var closed = false;
    unawaited(session.dispose().whenComplete(() => closed = true));
    await until(tester, () => closed);
    await tester.pumpWidget(const SizedBox());
    // The warnings of the jobs that would have been late.
    await tester.pump(const Duration(minutes: 1));
  });
}

/// The app's home, as far as this goes: the library's settings, or its
/// password.
final class _Home extends StatefulWidget {
  const new(this.session);

  final LibraryController session;

  @override
  State<_Home> createState() => _HomeState();
}

final class _HomeState extends State<_Home> {
  late final StreamSubscription<void> _events = widget.session.events.listen(
    (_) => setState(() {}),
  );

  @override
  void initState() {
    super.initState();
    _events.resume();
  }

  @override
  void dispose() {
    unawaited(_events.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: LibrarySeals.shared.asks,
    builder: (context, locked, _) => switch (widget.session.phase) {
      LibraryPhase.ready => Scaffold(
        body: SafeArea(
          child: SingleChildScrollView(
            key: ValueKey(DeviceFolders.sealedLibrary),
            child: SealSettings(controller: widget.session),
          ),
        ),
      ),
      LibraryPhase.none when locked != null => UnlockLibraryScreen(
        controller: widget.session,
        root: locked,
      ),
      _ => const SizedBox(),
    },
  );
}
