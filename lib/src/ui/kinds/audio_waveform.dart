/// A clip's waveform (#1478): its loudness along its length as bars, the part
/// played in the accent colour, tapped or dragged to seek, as the plain
/// progress track is.
library;

import 'package:flutter/material.dart';

/// The bars of [peaks], each 0 to 1.
final class AudioWaveform extends StatelessWidget {
  /// Draws [peaks], [value] (0 to 1) of the way played; a tap or a drag
  /// reports where, as a fraction, to [onSeek] when there is one.
  const new({
    required this.peaks,
    required this.value,
    required this.active,
    this.onSeek,
    this.range,
    super.key,
  });

  /// How tall a clip's waveform is.
  static const double height = 36;

  /// The loudness of each stretch of the clip, 0 to 1.
  final List<double> peaks;

  /// How far through the clip it is played.
  final double value;

  /// Whether this is the clip loaded in the player.
  final bool active;

  /// Seeks to a fraction of the clip; null where it cannot be.
  final ValueChanged<double>? onSeek;

  /// A stretch of the clip, as fractions, drawn in the accent colour with the
  /// rest dimmed instead of the part played (#1478): what a trim keeps.
  final ({double start, double end})? range;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        void seek(double dx) => onSeek?.call((dx / width).clamp(0.0, 1.0));
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: onSeek == null ? null : (d) => seek(d.localPosition.dx),
          onHorizontalDragUpdate: onSeek == null
              ? null
              : (d) => seek(d.localPosition.dx),
          child: SizedBox(
            height: height,
            width: width,
            child: CustomPaint(
              painter: _BarsPainter(
                peaks: peaks,
                value: active ? value.clamp(0.0, 1.0) : 0,
                range: range,
                played: colors.primary,
                rest: colors.outline,
              ),
            ),
          ),
        );
      },
    );
  }
}

final class _BarsPainter extends CustomPainter {
  const new({
    required this.peaks,
    required this.value,
    required this.played,
    required this.rest,
    required this.range,
  });

  final ({double start, double end})? range;
  final List<double> peaks;
  final double value;
  final Color played;
  final Color rest;

  @override
  void paint(Canvas canvas, Size size) {
    if (peaks.isEmpty) return;
    final slot = size.width / peaks.length;
    final bar = Paint()
      ..strokeCap = StrokeCap.round
      ..strokeWidth = (slot * 0.6).clamp(1.5, 4.0);
    final middle = size.height / 2;
    for (final (index, peak) in peaks.indexed) {
      final x = slot * (index + 0.5);
      // A silent stretch still shows as a dot, not as a gap.
      final half = (peak.clamp(0.0, 1.0) * middle).clamp(1.5, middle);
      final along = x / size.width;
      final kept = range;
      bar.color = kept == null
          ? (along <= value ? played : rest)
          : (along >= kept.start && along <= kept.end ? played : rest);
      canvas.drawLine(Offset(x, middle - half), Offset(x, middle + half), bar);
    }
  }

  @override
  bool shouldRepaint(_BarsPainter old) =>
      old.value != value ||
      old.range != range ||
      old.peaks != peaks ||
      old.played != played ||
      old.rest != rest;
}
