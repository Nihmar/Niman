import 'package:flutter/material.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/ui/strings.dart';

/// Runs the shell's actions one at a time (issue #4): one asked for while
/// another is under way is dropped, and one that fails says so in a snack
/// bar.
final class ShellGuard {
  /// A guard that says what failed in the snack bar of [context], while the
  /// shell is [mounted].
  new({required this.context, required this.mounted});

  /// The shell's context.
  final BuildContext Function() context;

  /// Whether the shell is still on screen.
  final bool Function() mounted;

  bool _busy = false;

  /// Runs [action], unless one is running.
  Future<void> run(Future<void> Function() action) async {
    // Pure reentrancy flag (no UI reads it): no setState around it, so a
    // guarded action rebuilds once for its own state instead of three
    // times around the transition it animates.
    if (_busy) return;
    _busy = true;
    try {
      await action();
    } on Object catch (error) {
      const AppLogger(name: 'shell').error('guarded action failed: $error');
      if (mounted()) {
        ScaffoldMessenger.of(
          context(),
        ).showSnackBar(SnackBar(content: Text(AppStrings.shellActionFailed)));
      }
    } finally {
      _busy = false;
    }
  }
}
