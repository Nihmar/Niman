/// The screen a conversion, an import or a re-index shows things over (#1548):
/// where it was asked from while that is there, the app's own when it is not.
library;

import 'package:flutter/material.dart';

/// A run goes on for minutes, under a card, after the settings window, the
/// book's sheet or the pane it was started from has been closed. What it still
/// has to say — the report, its failures, Retry — is shown over the root
/// navigator then, which lives as long as the app does.
final class ConvertUi {
  /// The screen of [origin], and the root navigator's behind it.
  new(BuildContext origin)
    : _origin = origin,
      _root = Navigator.of(origin, rootNavigator: true).context;

  final BuildContext _origin;
  final BuildContext _root;

  /// The context to show something over now: the caller's while it is still
  /// there, the root navigator's after.
  BuildContext get now => _origin.mounted ? _origin : _root;

  /// Shows something over [now] with [show]; null when there is nothing to
  /// show it over — the app itself is gone.
  Future<T?> over<T>(Future<T> Function(BuildContext context) show) async {
    final here = now;
    if (!here.mounted) return null;
    return await show(here);
  }

  /// Says [message] in a snack bar, over [now].
  void say(String message) {
    if (!alive) return;
    ScaffoldMessenger.maybeOf(now)
        ?.showSnackBar(SnackBar(content: Text(message)));
  }

  /// Whether there is anything to show over: the app itself is gone when the
  /// root navigator is.
  bool get alive => now.mounted;
}
