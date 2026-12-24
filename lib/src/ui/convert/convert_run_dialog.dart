/// What a conversion shows while it runs (#1548): the bar, "12 of 40", the
/// file in hand, and a Stop that keeps what is finished. On a desktop it is
/// the fixed-size card in the corner that holds nothing (#712), on a phone the
/// fixed progress sheet.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:niman/src/convert/convert_runner.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:path/path.dart' as p;

/// The progress of one run.
final class ConvertRunDialog extends StatefulWidget {
  /// Follows [runner], until [done]; a modal sheet [closeOnDone] pops itself,
  /// a card is taken down by its host.
  const new({
    required this.runner,
    required this.done,
    this.closeOnDone = true,
    super.key,
  });

  /// The run.
  final ConvertRunner runner;

  /// Completes when the run is over.
  final Future<void> done;

  /// Whether the sheet closes itself when the run ends.
  final bool closeOnDone;

  @override
  State<ConvertRunDialog> createState() => _ConvertRunDialogState();
}

final class _ConvertRunDialogState extends State<ConvertRunDialog> {
  @override
  void initState() {
    super.initState();
    unawaited(_watch());
  }

  Future<void> _watch() async {
    try {
      await widget.done;
    } on Object {
      // The flow says what went wrong.
    }
    if (mounted && widget.closeOnDone) _close();
  }

  /// Closes this sheet's own route. The report is put up the moment the run
  /// ends, which can be before this hears of it: it is then on top, and a plain
  /// pop would close it instead.
  void _close() {
    final route = ModalRoute.of(context);
    if (route == null || route.isCurrent) {
      Navigator.of(context).pop();
    } else {
      Navigator.of(context).removeRoute(route);
    }
  }

  // Back does not close it: a run that goes on with no sheet on screen has no
  // Stop. The sheet closes itself when the work ends.
  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !widget.closeOnDone,
    child: ValueListenableBuilder<ConvertProgress>(
      valueListenable: widget.runner.progress,
      builder: (context, progress, _) => _ProgressPanel(
        progress: progress,
        card: !widget.closeOnDone,
        onStop: progress.stopping
            ? null
            : () => unawaited(widget.runner.stop()),
      ),
    ),
  );
}

/// One fixed-size progress panel, shared by the desktop card and the phone
/// sheet: no intrinsic width, fixed-height slots, and room kept for the
/// `Stopping…` label.
final class _ProgressPanel extends StatelessWidget {
  const new({required this.progress, required this.card, required this.onStop});

  final ConvertProgress progress;
  final bool card;
  final VoidCallback? onStop;

  static const double _cardWidth = 360;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final scaler = MediaQuery.textScalerOf(context);
    double slot(double font, double minimum) =>
        math.max(minimum, scaler.scale(font) * 1.45);
    // On the phone's sheet the button is a finger's.
    final headHeight = slot(16, card ? 32 : 48);
    final statusHeight = slot(14, 20);
    final fileHeight = slot(12, 18);
    // "n of m" says something only past one file; for one, the name of the
    // file in hand is under the bar.
    final text = progress.paused
        ? AppStrings.convertPaused
        : !progress.several
        ? (progress.current.isEmpty ? AppStrings.convertPreparing : null)
        : progress.done == 0 && progress.current.isEmpty
        ? AppStrings.convertPreparing
        : AppStrings.convertProgress(progress.done, progress.total);
    final content = Padding(
      padding: EdgeInsets.fromLTRB(18, card ? 16 : 14, 18, card ? 14 : 18),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: headHeight,
            child: LayoutBuilder(
              builder: (context, box) => Row(
                children: [
                  Expanded(
                    child: Text(
                      AppStrings.convertStart,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      minWidth: 84,
                      maxWidth: math.max(84, box.maxWidth * 0.75),
                    ),
                    child: _StopButton(
                      stopping: progress.stopping,
                      height: headHeight,
                      onStop: onStop,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              key: const Key('convert-bar'),
              value: progress.fraction,
              minHeight: 6,
              backgroundColor: scheme.outlineVariant,
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: statusHeight,
            child: text == null
                ? null
                : Semantics(
                    liveRegion: true,
                    child: Text(
                      text,
                      key: const Key('convert-count'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
          ),
          const SizedBox(height: 3),
          SizedBox(
            height: fileHeight,
            child: progress.current.isEmpty
                ? null
                : Text(
                    p.posix.basename(progress.current.replaceAll(r'\', '/')),
                    key: const Key('convert-current'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
          ),
        ],
      ),
    );
    if (!card) {
      return Material(
        key: const Key('convert-progress'),
        color: scheme.surface,
        child: SafeArea(top: false, child: content),
      );
    }
    return ConstrainedBox(
      constraints: const BoxConstraints.tightFor(width: _cardWidth),
      child: Material(
        key: const Key('convert-progress'),
        color: scheme.surface,
        elevation: 6,
        surfaceTintColor: Colors.transparent,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: scheme.outlineVariant),
        ),
        child: content,
      ),
    );
  }
}

/// Stop, as wide as the longer of its two labels, so that the panel does not
/// move when one takes the other's place, in whatever language.
final class _StopButton extends StatelessWidget {
  const new({
    required this.stopping,
    required this.height,
    required this.onStop,
  });

  final bool stopping;
  final double height;
  final VoidCallback? onStop;

  @override
  Widget build(BuildContext context) => TextButton(
    key: const Key('convert-stop'),
    onPressed: onStop,
    style: TextButton.styleFrom(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      minimumSize: Size(84, height),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    ),
    child: IndexedStack(
      alignment: Alignment.center,
      index: stopping ? 1 : 0,
      children: [
        for (final label in [
          AppStrings.convertStop,
          AppStrings.convertStopping,
        ])
          Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
      ],
    ),
  );
}
