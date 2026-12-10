/// The [DiagramTarget] that emits an SVG document (#530).
///
/// It is the export's half of the one drawing: the same renderer walks the
/// same layout and writes `<polygon>`, `<path>`, `<line>` and `<text>`
/// instead of painting them.
library;

import 'package:flutter/painting.dart';
import 'package:niman/src/diagrams/diagram_target.dart';

/// The control characters XML 1.0 does not allow, tab and line ends aside.
final RegExp _notXml = RegExp('[\x00-\x08\x0B\x0C\x0E-\x1F]');

/// Writes a diagram as an SVG string.
final class SvgDiagramTarget implements DiagramTarget {
  /// Creates a target for a drawing of [width] by [height], with [margin]
  /// round it on every side, over [background] when there is one: an
  /// export's page has its own, a file saved alone has none but this.
  new({
    required this.width,
    required this.height,
    this.fontFamily,
    double margin = 0,
    Color? background,
  }) {
    final w = width + 2 * margin;
    final h = height + 2 * margin;
    // `0 - margin`, not `-margin`: no margin is written `0`, never `-0`.
    final origin = _n(0 - margin);
    _buffer.write(
      '<svg xmlns="http://www.w3.org/2000/svg" '
      'width="${_n(w)}" height="${_n(h)}" '
      'viewBox="$origin $origin ${_n(w)} ${_n(h)}">',
    );
    if (background != null) {
      _buffer.write(
        '<rect x="$origin" y="$origin" '
        'width="${_n(w)}" height="${_n(h)}"${_paint('fill', background)}/>',
      );
    }
  }

  /// The drawing's width.
  final double width;

  /// The drawing's height.
  final double height;

  /// The typeface labels are written in, or null for the reader's.
  final String? fontFamily;

  final StringBuffer _buffer = StringBuffer();

  /// Closes the document and returns it.
  String finish() {
    _buffer.write('</svg>');
    return _buffer.toString();
  }

  @override
  void polygon(
    List<Offset> points, {
    Color? fill,
    Color? stroke,
    double strokeWidth = 1,
  }) {
    if (points.length < 2) return;
    final data = points.map((p) => '${_n(p.dx)},${_n(p.dy)}').join(' ');
    _buffer
      ..write('<polygon points="$data"')
      ..write(fill == null ? ' fill="none"' : _paint('fill', fill));
    if (stroke != null) {
      _buffer
        ..write(_paint('stroke', stroke))
        ..write(' stroke-width="${_n(strokeWidth)}"')
        ..write(' stroke-linejoin="round"');
    }
    _buffer.write('/>');
  }

  @override
  void cubic(
    Offset from,
    Offset control1,
    Offset control2,
    Offset to, {
    required Color color,
    double strokeWidth = 1,
    bool dashed = false,
  }) {
    final path =
        'M ${_n(from.dx)} ${_n(from.dy)} '
        'C ${_n(control1.dx)} ${_n(control1.dy)} '
        '${_n(control2.dx)} ${_n(control2.dy)} '
        '${_n(to.dx)} ${_n(to.dy)}';
    _stroke(path, color, strokeWidth, dashed);
  }

  @override
  void curve(
    List<Offset> points, {
    required Color color,
    double strokeWidth = 1,
    bool dashed = false,
  }) {
    if (points.length < 4) return;
    final path = StringBuffer(
      'M ${_n(points.first.dx)} ${_n(points.first.dy)}',
    );
    for (var i = 1; i + 2 < points.length; i += 3) {
      path.write(
        ' C ${_n(points[i].dx)} ${_n(points[i].dy)} '
        '${_n(points[i + 1].dx)} ${_n(points[i + 1].dy)} '
        '${_n(points[i + 2].dx)} ${_n(points[i + 2].dy)}',
      );
    }
    _stroke(path.toString(), color, strokeWidth, dashed);
  }

  @override
  void line(
    Offset from,
    Offset to, {
    required Color color,
    double strokeWidth = 1,
    bool dashed = false,
  }) {
    final path = 'M ${_n(from.dx)} ${_n(from.dy)} L ${_n(to.dx)} ${_n(to.dy)}';
    _stroke(path, color, strokeWidth, dashed);
  }

  @override
  void text(
    List<String> lines,
    Rect box, {
    required Color color,
    required double fontSize,
    bool alignLeft = false,
    FontWeight weight = FontWeight.normal,
  }) {
    if (lines.isEmpty) return;
    final lineHeight = fontSize * 1.25;
    final anchor = alignLeft ? 'start' : 'middle';
    final x = alignLeft ? box.left : box.center.dx;
    final firstY =
        box.center.dy - (lines.length - 1) / 2 * lineHeight + fontSize * 0.35;
    _buffer
      ..write('<text x="${_n(x)}" y="${_n(firstY)}"')
      ..write(' text-anchor="$anchor"')
      ..write(' font-size="${_n(fontSize)}"')
      ..write(' font-weight="${weight.value}"')
      ..write(_paint('fill', color));
    if (fontFamily != null) {
      _buffer.write(' font-family="${_escape(fontFamily!)}"');
    }
    _buffer.write('>');
    for (var i = 0; i < lines.length; i++) {
      if (i == 0) {
        _buffer.write(_escape(lines[i]));
      } else {
        _buffer.write(
          '<tspan x="${_n(x)}" dy="${_n(lineHeight)}">'
          '${_escape(lines[i])}</tspan>',
        );
      }
    }
    _buffer.write('</text>');
  }

  void _stroke(String path, Color color, double width, bool dashed) {
    _buffer
      ..write('<path d="$path" fill="none"')
      ..write(_paint('stroke', color))
      ..write(' stroke-width="${_n(width)}"')
      ..write(' stroke-linecap="round"');
    if (dashed) _buffer.write(' stroke-dasharray="6 4"');
    _buffer.write('/>');
  }

  /// ` [attribute]="#rrggbb"`, then ` [attribute]-opacity` for a colour that
  /// is not opaque (a transparent one included): SVG 1.1 has no `rgba()`,
  /// which Inkscape, Office and gallery apps do not read in an attribute.
  static String _paint(String attribute, Color color) {
    final argb = color.toARGB32();
    final hex = (argb & 0xFFFFFF).toRadixString(16).padLeft(6, '0');
    final alpha = (argb >> 24) & 0xFF;
    final paint = ' $attribute="#$hex"';
    if (alpha == 0xFF) return paint;
    return '$paint $attribute-opacity="${_n(alpha / 255)}"';
  }

  static String _n(double value) {
    final rounded = value.toStringAsFixed(2);
    return rounded.replaceFirst(RegExp(r'\.?0+$'), '');
  }

  /// [text] as XML character data: the markup characters escaped, and the
  /// control characters XML has no place for dropped.
  static String _escape(String text) => text
      .replaceAll(_notXml, '')
      .replaceAll('&', '&amp;')
      .replaceAll('<', '&lt;')
      .replaceAll('>', '&gt;')
      .replaceAll('"', '&quot;');
}
