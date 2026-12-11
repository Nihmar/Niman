/// Topping the reminders up in the background (#1490).
///
/// The OS holds a bounded number of alarms (about 400 on Android, 64 on
/// iOS), so a library over the cap keeps only the soonest of them, and the
/// window moves on only when the app runs and reconciles. This is the other
/// half: a periodic job — WorkManager on Android, a background app refresh
/// on Apple — runs the same reconciliation with the app closed, so the
/// window slides on without anyone opening Niman.
///
/// The job runs no UI and no session: it reads what the files hold, as the
/// widgets' background ops do. [ReminderTopUpStore] is how the foreground
/// leaves it the one thing it cannot find out for itself, the library the
/// alarms belong to.
library;

import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:home_widget/home_widget.dart';
import 'package:niman/src/calendar/calendar_store.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/core/settings/library_config.dart';
import 'package:niman/src/core/settings/library_features.dart';
import 'package:niman/src/todo/reminders.dart';
import 'package:niman/src/todo/todo_store.dart';
import 'package:niman/src/widget/widget_todo_payload.dart';

/// The URI host the native Android job hands the background callback.
const String reminderTopUpHost = 'reminders-topup';

/// The key of the job's state in the widget storage (Android).
const String reminderTopUpKey = 'reminders_topup';

/// What the job needs to run: the library whose reminders it tops up and the
/// app's language, which the notification texts are written in.
typedef ReminderTopUpTarget = ({String library, String? language});

/// The state as JSON, for the native side to build its URI from.
String encodeReminderTopUp(ReminderTopUpTarget target) =>
    jsonEncode({'library': target.library, 'language': ?target.language});

/// The target a `niman://reminders-topup?library=&lg=` URI names, or null when
/// it names no library.
ReminderTopUpTarget? parseReminderTopUpUri(Uri? uri) {
  if (uri == null || uri.scheme != 'niman' || uri.host != reminderTopUpHost) {
    return null;
  }
  final library = uri.queryParameters['library'];
  if (library == null || library.isEmpty) return null;
  final language = uri.queryParameters[widgetLanguageParam];
  return (
    library: library,
    language: language == null || language.isEmpty ? null : language,
  );
}

/// Where the foreground keeps the job's target between runs.
abstract interface class ReminderTopUpStore {
  /// Records [target] as the library to top up, or forgets it when null:
  /// nothing is wanted, so the job has nothing to do.
  Future<void> record(ReminderTopUpTarget? target);

  /// The recorded target, or null.
  Future<ReminderTopUpTarget?> read();
}

/// The store of the platform: the widget storage on Android, the app's own
/// preferences over `niman/topup` on Apple, nothing elsewhere (the desktops'
/// reminders are timers of the running app).
ReminderTopUpStore createReminderTopUpStore({bool? isAndroid, bool? isApple}) {
  if (isAndroid ?? Platform.isAndroid) return const _AndroidTopUpStore();
  if (isApple ?? Platform.isIOS) return const _AppleTopUpStore();
  return const NoReminderTopUpStore();
}

/// A store that keeps nothing.
final class NoReminderTopUpStore implements ReminderTopUpStore {
  /// Creates the store.
  const new();

  @override
  Future<void> record(ReminderTopUpTarget? target) async {}

  @override
  Future<ReminderTopUpTarget?> read() async => null;
}

ReminderTopUpTarget? _decode(Object? raw) {
  if (raw is! String || raw.isEmpty) return null;
  try {
    final map = jsonDecode(raw);
    if (map is! Map) return null;
    final library = map['library'];
    final language = map['language'];
    if (library is! String || library.isEmpty) return null;
    return (
      library: library,
      language: language is String && language.isNotEmpty ? language : null,
    );
  } on FormatException {
    return null;
  }
}

final class _AndroidTopUpStore implements ReminderTopUpStore {
  const new();

  @override
  Future<void> record(ReminderTopUpTarget? target) async {
    try {
      await HomeWidget.saveWidgetData<String>(
        reminderTopUpKey,
        target == null ? null : encodeReminderTopUp(target),
      );
    } on MissingPluginException {
      // No host handler (tests).
    } on PlatformException catch (error) {
      const AppLogger(name: 'todo').warning('top-up not recorded ($error)');
    }
  }

  @override
  Future<ReminderTopUpTarget?> read() async {
    try {
      return _decode(await HomeWidget.getWidgetData<String>(reminderTopUpKey));
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }
}

final class _AppleTopUpStore implements ReminderTopUpStore {
  const new();

  static const MethodChannel _channel = MethodChannel('niman/topup');

  @override
  Future<void> record(ReminderTopUpTarget? target) async {
    try {
      await _channel.invokeMethod<void>(
        'record',
        target == null ? null : encodeReminderTopUp(target),
      );
    } on MissingPluginException {
      // No host handler (tests).
    } on PlatformException catch (error) {
      const AppLogger(name: 'todo').warning('top-up not recorded ($error)');
    }
  }

  @override
  Future<ReminderTopUpTarget?> read() async {
    try {
      return _decode(await _channel.invokeMethod<String>('read'));
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }
}

/// Reconciles the reminders of [target]'s library with its files, as the
/// foreground controller does at every start and resume.
///
/// The wanted set is the same: the tasks' `rem:` and the calendar's, each
/// only while its feature is on, the texts in the app's language
/// (the target's language). A library that is gone or a file that
/// cannot be read leaves the alarms as they are — a reconcile with nothing
/// loaded would cancel them all — and answers false. The service, the stores,
/// the config and the clock are injected in tests.
Future<bool> topUpReminders(
  ReminderTopUpTarget target, {
  ReminderService? service,
  TodoStore Function({required String root})? todoFactory,
  CalendarStore Function({required String root})? calendarFactory,
  Future<LibraryConfig> Function(String root)? readConfig,
  DateTime Function()? clock,
}) async {
  const log = AppLogger(name: 'todo');
  final reminders = service ?? createReminderService();
  try {
    if (!await Directory(target.library).exists()) {
      log.info('reminders top-up: library gone, alarms left as they are');
      return false;
    }
    final config = await (readConfig ?? _readConfig)(target.library);
    applyWidgetLanguage(target.language);
    final now = (clock ?? DateTime.now)();
    final features = config.features;
    final todos = features.isOn(LibraryFeature.todo)
        ? await (todoFactory ?? TodoStore.new)(root: target.library).load()
        : null;
    final calendar = features.isOn(LibraryFeature.calendar)
        ? await (calendarFactory ?? CalendarStore.new)(root: target.library)
              .load()
        : null;
    final wanted = <int, TodoReminder>{
      if (todos != null)
        ...wantedReminders(todos, now, showTokens: config.reminderShowTokens),
      if (calendar != null)
        ...calendarWantedReminders(
          calendar,
          now,
          showTokens: config.reminderShowTokens,
        ),
    };
    await reminders.reconcile(wanted);
    log.info('reminders top-up: ${wanted.length} wanted');
    return true;
  } on Object catch (error) {
    log.warning('reminders top-up failed ($error)');
    return false;
  } finally {
    if (service == null) await reminders.dispose();
  }
}

Future<LibraryConfig> _readConfig(String root) =>
    LibraryConfigStore(root).read();
