/// A holiday's drawing as its file has it: an SVG whose colors follow the
/// theme, and whose parts say how they move.
///
/// A color of the theme is written `var(--name)`. A child of the root with
/// `data-motion` moves once, `data-delay` seconds after the start, about the
/// point `data-origin` where it turns or grows; the rest stands still.
library;

import 'dart:ui';

import 'package:flutter/services.dart';
import 'package:jovial_svg/jovial_svg.dart';
import 'package:niman/src/core/run_apart.dart';
import 'package:xml/xml.dart';

/// How a part of a drawing arrives at its place.
enum HolidayMotion {
  /// Lights up.
  lit(0.5),

  /// Comes down from above.
  drop(0.5),

  /// Swings and stops.
  sway(1.6),

  /// Opens from its middle.
  burst(0.8),

  /// Rocks and stops.
  roll(1.3),

  /// Grows from the ground.
  grow(0.7),

  /// Flies in from the side.
  fly(1.7),

  /// Falls, as snow does.
  snow(1.7);

  new(this.seconds);

  /// How long it takes.
  final double seconds;
}

/// A piece of a drawing, drawn over the ones before it.
final class HolidayPart {
  /// The piece that [picture] draws.
  const new(
    this.picture, {
    this.motion,
    this.delay = 0,
    this.origin = Offset.zero,
  });

  /// Draws it, in the drawing's own units.
  final Picture picture;

  /// How it moves, or null when it stands still.
  final HolidayMotion? motion;

  /// When it starts to move, in seconds.
  final double delay;

  /// What it turns about.
  final Offset origin;
}

/// A piece as it comes from the isolate that read the file.
typedef HolidayPartRead = ({
  Uint8List compiled,
  String? motion,
  double delay,
  double x,
  double y,
});

/// The drawing in the asset [name], in [colors] by their name in the file.
Future<List<HolidayPart>> loadHolidayDrawing(
  String name,
  Map<String, Color> colors,
) async {
  final svg = await rootBundle.loadString(
    'assets/holidays/$name.svg',
    cache: false,
  );
  final named = {
    for (final MapEntry(:key, :value) in colors.entries) key: _hex(value),
  };
  final read = await runApart(() => readHolidayDrawing(svg, named));
  return [
    for (final part in read)
      HolidayPart(
        _record(part.compiled),
        motion: switch (part.motion) {
          final motion? => HolidayMotion.values.byName(motion),
          null => null,
        },
        delay: part.delay,
        origin: Offset(part.x, part.y),
      ),
  ];
}

/// The pieces of [svg], what stands still between two that move as one.
List<HolidayPartRead> readHolidayDrawing(
  String svg,
  Map<String, String> colors,
) {
  final root = XmlDocument.parse(
    svg.replaceAllMapped(
      RegExp(r'var\(--(\w+)\)'),
      // Every name is the painter's to give: one it does not is a mistake.
      (match) => colors[match[1]]!,
    ),
  ).rootElement;
  final box = root.getAttribute('viewBox');
  final parts = <HolidayPartRead>[];
  final still = StringBuffer();

  Uint8List compile(String body) => ScalableImage.fromSvgString(
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="$box">$body</svg>',
    compact: true,
    warnF: (_) {},
  ).toSIBytes();
  void flush() {
    if (still.isEmpty) return;
    parts.add((
      compiled: compile('$still'),
      motion: null,
      delay: 0,
      x: 0,
      y: 0,
    ));
    still.clear();
  }

  for (final child in root.childElements) {
    final motion = child.getAttribute('data-motion');
    if (motion == null) {
      still.write(child.toXmlString());
      continue;
    }
    flush();
    final origin = child.getAttribute('data-origin')?.split(' ');
    parts.add((
      compiled: compile(child.toXmlString()),
      motion: motion,
      delay: double.parse(child.getAttribute('data-delay') ?? '0'),
      x: double.parse(origin?.first ?? '0'),
      y: double.parse(origin?.last ?? '0'),
    ));
  }
  flush();
  return parts;
}

Picture _record(Uint8List compiled) {
  final recorder = PictureRecorder();
  ScalableImage.fromSIBytes(compiled).paint(Canvas(recorder));
  return recorder.endRecording();
}

String _hex(Color color) =>
    '#${(color.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';
