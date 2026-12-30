/// The Dart entry of the iOS background refresh (#1490).
///
/// The runner's `BGAppRefreshTask` starts a headless engine at
/// [reminderTopUpMain] (`ios/Runner/ReminderTopUp.swift`); it tops the
/// reminders up and tells the task it is done over `niman/topup`, so the
/// system can suspend the app again.
library;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:niman/src/library/library_seals.dart';
import 'package:niman/src/todo/reminder_top_up.dart';

/// Runs one top-up for the library the foreground recorded, then reports.
@pragma('vm:entry-point')
Future<void> reminderTopUpMain() async {
  WidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('niman/topup');
  try {
    final target = await createReminderTopUpStore(
      isAndroid: false,
      isApple: true,
    ).read();
    if (target != null &&
        await LibrarySeals.shared.admitQuietly(target.library)) {
      await topUpReminders(target);
    }
  } finally {
    await channel.invokeMethod<void>('done');
  }
}
