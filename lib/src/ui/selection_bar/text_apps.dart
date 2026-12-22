import 'dart:async';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/core/resume_observer.dart';
import 'package:niman/src/ui/selection_bar/text_app.dart';
import 'package:niman/src/ui/selection_bar/text_app_pins.dart';
import 'package:niman/src/ui/selection_bar/text_app_source.dart';
import 'package:path_provider/path_provider.dart';

/// The apps a selection can be handed to, and which of them are pinned.
///
/// Listed the first time a selection's bar shows, and kept for the process:
/// asking the system for every app's name and icon takes a while. Back from
/// another app the list may be old — one installed, one removed — so the next
/// bar has it read again, the old one standing in meanwhile.
final class TextApps extends ChangeNotifier {
  /// The apps [_source] lists, their pins kept in [_pins].
  new(this._source, this._pins);

  /// This device's apps; null where the system has none to list, which is
  /// everywhere but Android.
  ///
  /// A variable, for a test to give its own.
  static TextApps? platform = Platform.isAndroid
      ? TextApps(
          const ChannelTextAppSource(),
          FileTextAppPins(
            () async => (await getApplicationSupportDirectory()).path,
          ),
        )
      : null;

  static const AppLogger _log = AppLogger(name: 'text-apps');

  final TextAppSource _source;
  final TextAppPins _pins;

  List<TextApp> _apps = const [];
  List<String> _pinned = const [];
  bool _pinsRead = false;
  Future<void>? _first;
  bool _stale = true;
  ResumeObserver? _resumed;

  /// Every app, by name.
  List<TextApp> get apps => _apps;

  /// The pinned ones that are installed, oldest pin first.
  List<TextApp> get pinned => [
    for (final id in _pinned)
      for (final app in _apps)
        if (app.id == id) app,
  ];

  /// Whether [app] is pinned.
  bool isPinned(TextApp app) => _pinned.contains(app.id);

  /// Has the list read, if it was not since the app was last away. Completes
  /// once there is one to show.
  Future<void> prepare() {
    if (_resumed == null) {
      final observer = _resumed = ResumeObserver(() => _stale = true);
      WidgetsBinding.instance.addObserver(observer);
    }
    if (!_stale) return _first ?? Future<void>.value();
    _stale = false;
    final read = _read();
    return _first ??= read;
  }

  Future<void> _read() async {
    try {
      if (!_pinsRead) {
        _pinned = await _pins.read();
        _pinsRead = true;
      }
      final found = toldApart(await _source.list());
      _apps = List.unmodifiable(found);
      notifyListeners();
    } on Object catch (error) {
      _log.warning('the apps that take text could not be listed: $error');
      _stale = true;
      _first = null;
    }
  }

  /// Pins [app], after the ones pinned already, or unpins it.
  Future<void> toggle(TextApp app) {
    _pinned = [
      for (final id in _pinned)
        if (id != app.id) id,
      if (!isPinned(app)) app.id,
    ];
    notifyListeners();
    return _pins.write(_pinned);
  }

  /// Hands [text] to [app]; false when it did not take it, and then the list
  /// is read again.
  Future<bool> open(TextApp app, String text) async {
    final opened = await _source.open(app, text);
    if (!opened) {
      _stale = true;
      unawaited(prepare());
    }
    return opened;
  }

  @override
  void dispose() {
    if (_resumed case final observer?) {
      WidgetsBinding.instance.removeObserver(observer);
    }
    super.dispose();
  }
}
