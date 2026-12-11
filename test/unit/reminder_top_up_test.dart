// #1490: the reminders' background top-up — the target the native job hands
// Dart, the state the foreground records for it, and the reconciliation it
// runs from the files alone.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/core/settings/features.dart';
import 'package:niman/src/core/settings/library_config.dart';
import 'package:niman/src/core/settings/library_features.dart';
import 'package:niman/src/todo/reminder_top_up.dart';
import 'package:niman/src/todo/todo_controller.dart';
import 'package:path/path.dart' as p;

import '../fakes/fake_library_session.dart';
import '../fakes/fake_reminder_service.dart';

final class _MemoryStore implements ReminderTopUpStore {
  final List<ReminderTopUpTarget?> recorded = [];

  @override
  Future<void> record(ReminderTopUpTarget? target) async =>
      recorded.add(target);

  @override
  Future<ReminderTopUpTarget?> read() async => recorded.lastOrNull;
}

void main() {
  group('the target', () {
    test('reads the URI the native job builds', () {
      final target = parseReminderTopUpUri(
        Uri.parse(
          'niman://reminders-topup?library=%2Fstorage%2FWork+notes&lg=it',
        ),
      );
      expect(target, (library: '/storage/Work notes', language: 'it'));
    });

    test('a URI with no library, or another host, names nothing', () {
      expect(parseReminderTopUpUri(null), isNull);
      expect(
        parseReminderTopUpUri(Uri.parse('niman://reminders-topup')),
        isNull,
      );
      expect(
        parseReminderTopUpUri(Uri.parse('niman://reminders-topup?library=')),
        isNull,
      );
      expect(
        parseReminderTopUpUri(Uri.parse('niman://todo-refresh?library=/x')),
        isNull,
      );
      expect(
        parseReminderTopUpUri(Uri.parse('https://reminders-topup?library=/x')),
        isNull,
      );
    });

    test('a URI with no language names the library alone', () {
      final target = parseReminderTopUpUri(
        Uri.parse('niman://reminders-topup?library=%2Fl'),
      );
      expect(target, (library: '/l', language: null));
    });

    test('the state the foreground records is what the native side reads', () {
      expect(
        encodeReminderTopUp((library: '/l', language: 'de')),
        '{"library":"/l","language":"de"}',
      );
      expect(
        encodeReminderTopUp((library: '/l', language: null)),
        '{"library":"/l"}',
      );
    });
  });

  group('the store', () {
    test('keeps nothing where no job runs', () async {
      final store = createReminderTopUpStore(isAndroid: false, isApple: false);
      await store.record((library: '/l', language: null));
      expect(await store.read(), isNull);
    });
  });

  group('topUpReminders', () {
    late Directory root;
    final now = DateTime(2026, 12, 11, 9);

    setUp(() {
      root = Directory.systemTemp.createTempSync('niman_topup_');
      addTearDown(() => root.deleteSync(recursive: true));
    });

    Future<LibraryConfig> config(String _) async => LibraryConfig.defaults;

    test('reconciles the wanted set the files hold', () async {
      File(p.join(root.path, 'todo.txt')).writeAsStringSync(
        'call the plumber rem:2026-12-12T10:00\n'
        'a task with no reminder\n'
        'long gone rem:2026-12-01T10:00\n',
      );
      final service = FakeReminderService();
      final done = await topUpReminders(
        (library: root.path, language: null),
        service: service,
        readConfig: config,
        clock: () => now,
      );
      expect(done, isTrue);
      expect(service.reconciled, hasLength(1));
      final wanted = service.reconciled.single.values.single;
      expect(wanted.title, 'call the plumber');
      expect(wanted.when, DateTime(2026, 12, 12, 10));
    });

    test('a library that is gone leaves the alarms as they are', () async {
      final service = FakeReminderService();
      final done = await topUpReminders(
        (library: p.join(root.path, 'gone'), language: null),
        service: service,
        readConfig: config,
        clock: () => now,
      );
      expect(done, isFalse);
      expect(service.reconciled, isEmpty);
    });

    test('a library with no files wants nothing, and says so', () async {
      final service = FakeReminderService();
      final done = await topUpReminders(
        (library: root.path, language: null),
        service: service,
        readConfig: config,
        clock: () => now,
      );
      expect(done, isTrue);
      expect(service.reconciled.single, isEmpty);
    });

    test('a feature that is off wants none of its reminders', () async {
      File(p.join(root.path, 'todo.txt'))
          .writeAsStringSync('call the plumber rem:2026-12-12T10:00\n');
      final service = FakeReminderService();
      await topUpReminders(
        (library: root.path, language: null),
        service: service,
        readConfig: (_) async => LibraryConfig.defaults.copyWith(
          features: const Features().withSwitch(LibraryFeature.todo, on: false),
        ),
        clock: () => now,
      );
      expect(service.reconciled.single, isEmpty);
    });

    test('a failure is reported, not thrown', () async {
      final service = FakeReminderService()..failReconcile = true;
      File(p.join(root.path, 'todo.txt')).writeAsStringSync('x\n');
      final done = await topUpReminders(
        (library: root.path, language: null),
        service: service,
        readConfig: config,
        clock: () => now,
      );
      expect(done, isFalse);
    });
  });

  group('the foreground', () {
    late Directory root;
    late FakeLibrarySession session;
    late TodoController controller;
    final store = _MemoryStore();
    final reminders = FakeReminderService();

    setUp(() async {
      root = await Directory.systemTemp.createTemp('niman_topup_fg_');
      session = FakeLibrarySession();
      await session.open(root.path, create: false);
      store.recorded.clear();
      reminders.reconciled.clear();
    });

    tearDown(() async {
      controller.dispose();
      await session.dispose();
      if (root.existsSync()) await root.delete(recursive: true);
    });

    Future<void> open(String todo) async {
      File(p.join(root.path, 'todo.txt')).writeAsStringSync(todo);
      controller = TodoController(
        session: session,
        clock: () => DateTime(2026, 9, 7),
        refreshDebounce: const Duration(milliseconds: 1),
        reminders: reminders,
        topUp: store,
      );
      await controller.open();
      for (var i = 0; i < 100 && store.recorded.isEmpty; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 10));
      }
    }

    test('records the library once a reminder is wanted', () async {
      await open('call rem:2026-09-08T10:30\n');
      expect(store.recorded.last?.library, root.path);
    });

    test('forgets it when nothing is wanted', () async {
      await open('plain task\n');
      expect(store.recorded.last, isNull);
      expect(store.recorded, isNotEmpty);
    });
  });
}
