import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show PredictiveBackEvent;

/// A page over another inside one route — the phone's open note over the
/// places — that follows Android's back gesture: it shrinks under the finger
/// and shows what Back goes to. Between two routes Flutter does this itself.
///
/// Letting the gesture go is the system's Back, which the [PopScope] around
/// answers as it always does: this only draws. A Back from a button, and every
/// other platform, never reaches it.
final class PredictiveBackStack extends StatefulWidget {
  /// [over] on [under]; [follows] while [over] is there to go back from, and
  /// [hidesUnder] while it covers [under] whole.
  const new({
    required this.follows,
    required this.hidesUnder,
    required this.under,
    required this.over,
    super.key,
  });

  /// Whether a back gesture is this page's.
  final bool follows;

  /// Whether [under] is out of sight, so neither laid out nor painted.
  final bool hidesUnder;

  /// What Back goes to.
  final Widget under;

  /// The page Back leaves.
  final Widget over;

  @override
  State<PredictiveBackStack> createState() => _PredictiveBackStackState();
}

final class _PredictiveBackStackState extends State<PredictiveBackStack>
    with WidgetsBindingObserver {
  /// How far the gesture is, 0 to 1.
  final ValueNotifier<double> _progress = ValueNotifier<double>(0);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didUpdateWidget(PredictiveBackStack oldWidget) {
    super.didUpdateWidget(oldWidget);
    // A page that goes keeps the size the finger left it at while it fades;
    // the next one starts whole.
    if (widget.follows && !oldWidget.follows) _progress.value = 0;
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _progress.dispose();
    super.dispose();
  }

  @override
  bool handleStartBackGesture(PredictiveBackEvent backEvent) =>
      !backEvent.isButtonEvent &&
      widget.follows &&
      // Under a sheet or a dialog, Back is theirs.
      (ModalRoute.of(context)?.isCurrent ?? true);

  @override
  void handleUpdateBackGestureProgress(PredictiveBackEvent backEvent) =>
      _progress.value = backEvent.progress;

  @override
  void handleCancelBackGesture() => _progress.value = 0;

  @override
  void handleCommitBackGesture() => unawaited(_back());

  Future<void> _back() async {
    await Navigator.of(context).maybePop();
    // The page may have had something of its own to close, and stay.
    if (mounted && widget.follows) _progress.value = 0;
  }

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      ValueListenableBuilder(
        valueListenable: _progress,
        builder: (context, progress, child) => Offstage(
          key: const ValueKey('tab-shell-offstage'),
          offstage: widget.hidesUnder && progress == 0,
          child: child,
        ),
        child: widget.under,
      ),
      ValueListenableBuilder(
        valueListenable: _progress,
        builder: (context, progress, child) => Transform.scale(
          scale: 1 - 0.1 * progress,
          child: ClipRRect(
            clipBehavior: progress == 0 ? Clip.none : Clip.antiAlias,
            borderRadius: BorderRadius.circular(28),
            child: child,
          ),
        ),
        child: widget.over,
      ),
    ],
  );
}
