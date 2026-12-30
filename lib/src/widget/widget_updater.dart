/// Pushes home-screen widget snapshots to the launcher (issue 6).
///
/// The native provider only reads `SharedPreferences`: pushing saves the
/// instance payload and asks the launcher to refresh that provider.
/// Pushes for one instance serialize — a second push landing mid-flight
/// replaces the pending one instead of racing it — and each instance
/// carries its own key, so two widgets for two libraries update
/// independently.
library;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:home_widget/home_widget.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/core/sealed/device_folders.dart';
import 'package:niman/src/widget/widget_configs.dart';
import 'package:niman/src/widget/widget_payload.dart';

/// Saves [data] under [id] in the widget storage.
typedef SaveWidgetData = Future<bool?> Function(String id, String? data);

/// Asks the launcher to refresh [androidName]'s widgets.
typedef UpdateWidgets = Future<bool?> Function({
  required String androidName,
  required String qualifiedAndroidName,
});

/// The launcher-facing widget pusher for the app session.
final widgetUpdaterProvider = Provider<WidgetUpdater>((ref) {
  return WidgetUpdater();
});

/// The launcher-facing widget pusher (issue 6).
///
/// The platform callbacks default to the `home_widget` plugin; tests
/// inject fakes.
final class WidgetUpdater {
  /// Creates the updater; [saveData]/[updateWidgets] are injected in
  /// tests.
  new({SaveWidgetData? saveData, UpdateWidgets? updateWidgets})
    : _saveData = saveData ?? _pluginSave,
      _updateWidgets = updateWidgets ?? _pluginUpdate;

  final SaveWidgetData _saveData;
  final UpdateWidgets _updateWidgets;

  /// Instances with a push in flight.
  final Set<String> _busy = <String>{};

  /// The latest payload waiting per busy instance (a newer push replaces
  /// an older one: the launcher only ever shows the newest; null clears).
  final Map<String, String?> _pending = <String, String?>{};

  /// Pushes [payload] to [androidWidgetId]'s widget of [provider] and
  /// refreshes it.
  Future<void> push({
    required WidgetProvider provider,
    required int androidWidgetId,
    required String payload,
  }) {
    return _pushKeyed(
      widgetPayloadKey(provider, androidWidgetId),
      provider,
      payload,
    );
  }

  /// Clears [androidWidgetId]'s widget of [provider] (called when its
  /// configuration is removed) and refreshes it.
  Future<void> clear({
    required WidgetProvider provider,
    required int androidWidgetId,
  }) {
    return _pushKeyed(
      widgetPayloadKey(provider, androidWidgetId),
      provider,
      null,
    );
  }

  /// Saves [payload] (null clears) under [key] and refreshes [provider],
  /// serializing concurrent pushes for the same key.
  Future<void> _pushKeyed(
    String key,
    WidgetProvider provider,
    String? payload,
  ) async {
    if (_busy.contains(key)) {
      _pending[key] = payload;
      return;
    }
    _busy.add(key);
    try {
      // What is handed over is kept in the clear: nothing of an encrypted
      // library is.
      final secret = DeviceFolders.sealedLibrary != null;
      var current = secret ? null : payload;
      while (true) {
        final saved = await _saveData(key, current);
        final updated = await _updateWidgets(
          androidName: widgetProviderAndroidName(provider),
          qualifiedAndroidName: widgetProviderQualifiedName(provider),
        );
        if (saved == false || updated == false) {
          const AppLogger(
            name: 'widgets',
          ).warning('push $key not delivered (saved=$saved updated=$updated)');
        }
        if (!_pending.containsKey(key)) return;
        final next = _pending.remove(key);
        current = secret ? null : next;
      }
    } finally {
      _busy.remove(key);
    }
  }

  /// Saves through the `home_widget` plugin (a silent no-op where the
  /// plugin is missing — desktops and tests without a host channel).
  static Future<bool?> _pluginSave(String id, String? data) async {
    try {
      return await HomeWidget.saveWidgetData<String>(id, data);
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  /// Refreshes through the `home_widget` plugin (same no-op rule).
  static Future<bool?> _pluginUpdate({
    required String androidName,
    required String qualifiedAndroidName,
  }) async {
    try {
      return await HomeWidget.updateWidget(
        androidName: androidName,
        qualifiedAndroidName: qualifiedAndroidName,
      );
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }
}
