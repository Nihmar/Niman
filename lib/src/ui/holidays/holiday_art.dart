/// A holiday's drawing on the screen.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:niman/src/core/language.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/holidays/holiday.dart';
import 'package:niman/src/holidays/holiday_dates.dart';
import 'package:niman/src/holidays/holiday_drawing.dart';
import 'package:niman/src/ui/holidays/holiday_colors.dart';
import 'package:niman/src/ui/holidays/holiday_decorations.dart';

/// The file of [holiday]'s frieze in [language].
String holidayFriezeFile(Holiday holiday, AppLanguage language) =>
    hasRedEggs(holiday, language)
    ? 'easter_orthodox_frieze'
    : '${holiday.id}_frieze';

/// The part [window] of the drawing [name], in the drawing's own units, side
/// by side over the width it is given; every other copy [mirrored], for a
/// ground to go on without a step.
///
/// Decorative: a pointer goes through it and a screen reader does not say it.
final class HolidayArt extends StatefulWidget {
  /// Draws [name]; it [moves] once a day.
  const new({
    required this.name,
    required this.window,
    required this.scale,
    this.mirrored = false,
    this.moves = false,
    super.key,
  });

  /// The drawing's file, without its extension.
  final String name;

  /// What of it is shown.
  final Rect window;

  /// The size of one of its units.
  final double scale;

  /// Whether every other copy is turned over.
  final bool mirrored;

  /// Whether it moves, the first time it is on screen in a day.
  final bool moves;

  @override
  State<HolidayArt> createState() => _HolidayArtState();
}

final class _HolidayArtState extends State<HolidayArt>
    with SingleTickerProviderStateMixin {
  static const _log = AppLogger(name: 'holidays');

  late final AnimationController _clock = AnimationController(
    vsync: this,
    // Past the last part to stop, in every drawing.
    duration: const Duration(seconds: 3),
    value: 1,
  );

  List<HolidayPart>? _parts;
  (String, Map<String, Color>)? _asked;
  bool _reading = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    unawaited(_read());
    _start();
  }

  @override
  void didUpdateWidget(HolidayArt old) {
    super.didUpdateWidget(old);
    if (old.name != widget.name) {
      _drop();
      unawaited(_read());
    }
  }

  @override
  void dispose() {
    _drop();
    _clock.dispose();
    super.dispose();
  }

  void _drop() {
    for (final part in _parts ?? const <HolidayPart>[]) {
      part.picture.dispose();
    }
    _parts = null;
  }

  /// Reads the drawing in the colors of now. One at a time: a theme changes
  /// over many frames, and only the last of them is worth a drawing.
  Future<void> _read() async {
    if (_reading) return;
    final name = widget.name;
    final colors = holidayColors(Theme.of(context).colorScheme);
    if (_asked case (final had, final hadColors)?
        when had == name && mapEquals(hadColors, colors)) {
      return;
    }
    _asked = (name, colors);
    _reading = true;
    var parts = const <HolidayPart>[];
    try {
      parts = await loadHolidayDrawing(name, colors);
    } on Object catch (e, stack) {
      // A Home without its drawing is a Home.
      _log.error('no drawing $name: $e\n$stack');
    }
    _reading = false;
    if (!mounted || name != widget.name) {
      for (final part in parts) {
        part.picture.dispose();
      }
      if (mounted) unawaited(_read());
      return;
    }
    setState(() {
      _drop();
      _parts = parts;
    });
    _start();
    unawaited(_read());
  }

  /// Moves once, when it is drawn and on screen.
  void _start() {
    final onScreen = TickerMode.valuesOf(context).enabled;
    if (!onScreen || !widget.moves || _parts == null) return;
    if (_clock.isAnimating || !HolidayDecorations.moves) return;
    if (MediaQuery.disableAnimationsOf(context)) return;
    unawaited(_play());
  }

  Future<void> _play() async {
    try {
      await _clock.forward(from: 0);
    } on TickerCanceled {
      return;
    }
    await HolidayDecorations.moved();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: ExcludeSemantics(
      child: RepaintBoundary(
        child: CustomPaint(
          size: Size.infinite,
          painter: _HolidayPainter(
            parts: _parts ?? const [],
            window: widget.window,
            scale: widget.scale,
            mirrored: widget.mirrored,
            clock: _clock,
          ),
        ),
      ),
    ),
  );
}

final class _HolidayPainter extends CustomPainter {
  new({
    required this.parts,
    required this.window,
    required this.scale,
    required this.mirrored,
    required this.clock,
  }) : super(repaint: clock);

  final List<HolidayPart> parts;
  final Rect window;
  final double scale;
  final bool mirrored;
  final AnimationController clock;

  @override
  void paint(Canvas canvas, Size size) {
    final seconds = clock.isCompleted
        ? double.infinity
        : clock.value * clock.duration!.inMilliseconds / 1000;
    final width = window.width * scale;
    canvas.clipRect(Offset.zero & size);
    // Half a pixel less, or a rounding draws a copy no one sees.
    for (var i = 0; i * width < size.width - 0.5; i++) {
      canvas
        ..save()
        ..translate(i * width, 0);
      if (mirrored && i.isOdd) {
        canvas
          ..translate(width, 0)
          ..scale(-1, 1);
      }
      canvas
        ..scale(scale)
        ..clipRect(Offset.zero & window.size)
        ..translate(-window.left, -window.top);
      for (final part in parts) {
        _paintPart(canvas, part, seconds);
      }
      canvas.restore();
    }
  }

  void _paintPart(Canvas canvas, HolidayPart part, double seconds) {
    final motion = part.motion;
    final at = motion == null
        ? 1.0
        : ((seconds - part.delay) / motion.seconds).clamp(0.0, 1.0);
    if (motion == null || at == 1) {
      canvas.drawPicture(part.picture);
      return;
    }
    final eased = Curves.easeOut.transform(at);
    final left = 1 - eased;
    var opacity = 1.0;
    canvas
      ..save()
      ..translate(part.origin.dx, part.origin.dy);
    switch (motion) {
      case HolidayMotion.lit:
        opacity = 0.12 + 0.88 * eased;
      case HolidayMotion.drop:
        opacity = eased;
        canvas.translate(0, -18 * left);
      case HolidayMotion.sway:
        canvas.rotate(_swing(at, const [16, -10, 5, 0]));
      case HolidayMotion.burst:
        opacity = eased;
        canvas.scale(0.05 + 0.95 * eased);
      case HolidayMotion.roll:
        canvas.rotate(_swing(at, const [-26, 14, -6, 0]));
      case HolidayMotion.grow:
        canvas.scale(1, 0.02 + 0.98 * eased);
      case HolidayMotion.fly:
        canvas.translate(-260 * left, 40 * left);
      case HolidayMotion.snow:
        opacity = eased;
        canvas.translate(10 * left, -150 * left);
    }
    canvas.translate(-part.origin.dx, -part.origin.dy);
    if (opacity < 1) {
      canvas
        ..saveLayer(null, Paint()..color = Color.fromRGBO(0, 0, 0, opacity))
        ..drawPicture(part.picture)
        ..restore();
    } else {
      canvas.drawPicture(part.picture);
    }
    canvas.restore();
  }

  /// The angle in radians [at] a swing through [degrees], one third each.
  static double _swing(double at, List<double> degrees) {
    final step = math.min(at * 3, 2.999);
    final i = step.floor();
    final eased = Curves.easeInOut.transform(step - i);
    return (degrees[i] + (degrees[i + 1] - degrees[i]) * eased) * math.pi / 180;
  }

  @override
  bool shouldRepaint(_HolidayPainter old) =>
      parts != old.parts ||
      window != old.window ||
      scale != old.scale ||
      mirrored != old.mirrored;
}
