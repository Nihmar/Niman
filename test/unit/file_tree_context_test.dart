// Issue #76: the tree row's "show in file manager" / "open in default
// app" entries. The launcher is faked — the real one opens a window on
// the host — so what is covered here is the policy around it: the
// existence check, which call each action makes, and the outcomes the
// shell turns into a snackbar.
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/ui/file_tree_context.dart';
import 'package:path/path.dart' as p;

/// Records what it was asked to do, and answers [answer].
final class _FakeLauncher extends OsLauncher {
  new({this.answer = true});

  final bool answer;
  final List<String> opened = [];
  final List<String> revealed = [];
  final List<String> folders = [];

  @override
  Future<bool> openFile(String path) async {
    opened.add(path);
    return answer;
  }

  @override
  Future<bool> openFolder(String path) async {
    folders.add(path);
    return answer;
  }

  @override
  Future<bool> revealFile(String path) async {
    revealed.add(path);
    return answer;
  }
}

void main() {
  late Directory dir;
  late String note;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('niman_tree_ctx_');
    note = p.join(dir.path, 'Note.md');
    await File(note).writeAsString('# Note\n');
  });

  tearDown(() async {
    if (dir.existsSync()) await dir.delete(recursive: true);
  });

  test('open in default app hands the file to the launcher', () async {
    final launcher = _FakeLauncher();

    final outcome = await runTreeContextAction(
      note,
      TreeContextAction.openInDefaultApp,
      launcher: launcher,
    );

    expect(outcome, TreeContextOutcome.opened);
    expect(launcher.opened, [note]);
    expect(launcher.revealed, isEmpty);
  });

  test('open in file manager reveals the file instead', () async {
    final launcher = _FakeLauncher();

    final outcome = await runTreeContextAction(
      note,
      TreeContextAction.openInFileManager,
      launcher: launcher,
    );

    expect(outcome, TreeContextOutcome.opened);
    expect(launcher.revealed, [note]);
    expect(launcher.opened, isEmpty);
  });

  test(
    'a note whose file is gone reports missing, launcher untouched',
    () async {
      final launcher = _FakeLauncher();
      await File(note).delete();

      final outcome = await runTreeContextAction(
        note,
        TreeContextAction.openInDefaultApp,
        launcher: launcher,
      );

      expect(outcome, TreeContextOutcome.missing);
      expect(launcher.opened, isEmpty);
      expect(launcher.revealed, isEmpty);
    },
  );

  test('a folder is shown in the file manager, not reported missing', () async {
    final folder = p.join(dir.path, 'Books');
    await Directory(folder).create();
    final launcher = _FakeLauncher();

    final outcome = await runTreeContextAction(
      folder,
      TreeContextAction.openInFileManager,
      launcher: launcher,
    );

    expect(outcome, TreeContextOutcome.opened);
    expect(launcher.revealed, [folder]);
  });

  test('open in default app on a folder opens the folder itself, '
      'not the file route (#1453)', () async {
    final folder = p.join(dir.path, 'Books');
    await Directory(folder).create();
    final launcher = _FakeLauncher();

    final outcome = await runTreeContextAction(
      folder,
      TreeContextAction.openInDefaultApp,
      launcher: launcher,
    );

    expect(outcome, TreeContextOutcome.opened);
    expect(launcher.folders, [folder]);
    expect(launcher.opened, isEmpty);
    expect(launcher.revealed, isEmpty);
  });

  test('a folder is opened outside the app on the desktops only', () {
    expect(supportsOpenFolder, isTrue, reason: 'the test host is a desktop');
  });

  test('a folder gone from disk reports missing', () async {
    final launcher = _FakeLauncher();

    final outcome = await runTreeContextAction(
      p.join(dir.path, 'Gone'),
      TreeContextAction.openInFileManager,
      launcher: launcher,
    );

    expect(outcome, TreeContextOutcome.missing);
    expect(launcher.revealed, isEmpty);
  });

  test('a launcher that refuses the file reports failed', () async {
    final launcher = _FakeLauncher(answer: false);

    final outcome = await runTreeContextAction(
      note,
      TreeContextAction.openInFileManager,
      launcher: launcher,
    );

    expect(outcome, TreeContextOutcome.failed);
    expect(launcher.revealed, [note]);
  });

  test('the actions are offered on the desktop, where the test runs', () {
    expect(supportsTreeContextActions, isTrue);
    expect(supportsOpenInDefaultApp, isTrue);
  });

  group('Android hand-off (#1109)', () {
    // The bridge is Kotlin; what is held here is the call across it and
    // what each answer becomes.
    const channel = MethodChannel('test/open');
    final calls = <MethodCall>[];

    void answer(Future<Object?> Function(MethodCall call) handler) {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) {
            calls.add(call);
            return handler(call);
          });
    }

    setUpAll(TestWidgetsFlutterBinding.ensureInitialized);
    setUp(calls.clear);
    tearDown(
      () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null),
    );

    test('the path crosses to the bridge, its answer is the outcome', () async {
      answer((_) async => true);
      expect(await openFileOnAndroid(note, channel: channel), isTrue);
      expect(calls.single.method, 'openFile');
      expect(calls.single.arguments, {'path': note});

      answer((_) async => false);
      expect(await openFileOnAndroid(note, channel: channel), isFalse);
    });

    test('a bridge that fails or is missing is a file not opened', () async {
      answer((_) async => throw PlatformException(code: 'boom'));
      expect(await openFileOnAndroid(note, channel: channel), isFalse);

      answer((_) async => throw MissingPluginException());
      expect(await openFileOnAndroid(note, channel: channel), isFalse);

      answer((_) async => null);
      expect(await openFileOnAndroid(note, channel: channel), isFalse);
    });
  });

  test('a folder is opened by the command of the system (#1453)', () {
    final linux = folderOpenCommand('linux', '/lib/Books');
    expect(linux.$1, 'xdg-open');
    expect(linux.$2, ['/lib/Books']);
    final mac = folderOpenCommand('macos', '/lib/Books');
    expect(mac.$1, 'open');
    expect(mac.$2, ['/lib/Books']);
    final windows = folderOpenCommand('windows', 'C:/lib/My Books');
    expect(windows.$1, 'explorer');
    expect(windows.$2, [r'C:\lib\My Books']);
  });

  test('the Windows switch and path are separate, backslashed arguments', () {
    // `/select,` and the path as one token is quoted whole as soon as the
    // path has a space, and explorer stops reading the switch: the file is
    // not revealed (#510).
    expect(windowsRevealArgs(r'C:\lib\assets\image.png'), [
      '/select,',
      r'C:\lib\assets\image.png',
    ]);
    expect(windowsRevealArgs(r'C:\lib\My Notes\image.png'), [
      '/select,',
      r'C:\lib\My Notes\image.png',
    ]);
    expect(windowsRevealArgs('C:/lib/My Notes/image.png'), [
      '/select,',
      r'C:\lib\My Notes\image.png',
    ], reason: 'a joined path keeps forward slashes; explorer takes backslash');
  });
}
