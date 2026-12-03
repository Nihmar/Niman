/// Whether the software keyboard is up (#1266), told only when it comes
/// or goes: the window's insets change on every frame of its animation,
/// and nothing that listens here rebuilds for those.
library;

import 'dart:ui' show FlutterView;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Calls [onChanged] when the keyboard comes up or goes down.
final class SoftKeyboardWatch extends StatefulWidget {
  /// Watches the window [child] is in. A keyboard that is [held] — the format
  /// panel stands in its place (#1413) — counts as up.
  const new({
    required this.onChanged,
    required this.child,
    this.held,
    super.key,
  });

  /// Told whether the keyboard is up, on each change.
  final ValueChanged<bool> onChanged;

  /// Whether something stands in for the keyboard, its insets gone.
  final ValueListenable<bool>? held;

  /// What the watch wraps, untouched.
  final Widget child;

  @override
  State<SoftKeyboardWatch> createState() => _SoftKeyboardWatchState();
}

final class _SoftKeyboardWatchState extends State<SoftKeyboardWatch>
    with WidgetsBindingObserver {
  bool _up = false;
  FlutterView? _view;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    widget.held?.addListener(_check);
    WidgetsBinding.instance.addPostFrameCallback((_) => _check());
  }

  @override
  void didUpdateWidget(SoftKeyboardWatch oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.held == oldWidget.held) return;
    oldWidget.held?.removeListener(_check);
    widget.held?.addListener(_check);
    WidgetsBinding.instance.addPostFrameCallback((_) => _check());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _view = View.of(context);
  }

  @override
  void dispose() {
    widget.held?.removeListener(_check);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeMetrics() => _check();

  void _check() {
    final view = _view;
    if (!mounted || view == null) return;
    final up = view.viewInsets.bottom > 0 || (widget.held?.value ?? false);
    if (up == _up) return;
    _up = up;
    widget.onChanged(up);
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
