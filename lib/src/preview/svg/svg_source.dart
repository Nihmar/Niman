/// What an SVG file is made to say before it is drawn.
library;

import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:xml/xml.dart';

/// The most elements a drawing may come to with each `<use>` counted as what
/// it repeats. A file of a few lines can ask for billions of them by using
/// a group of uses of a group of uses, and nothing could stop the painting
/// once begun; a dense map has some tens of thousands.
const int maxSvgElements = 200000;

/// Whether [bytes] may be an SVG: text that opens a tag and has an `<svg` near
/// its start. [preparedSvg] has the last word.
bool looksLikeSvg(Uint8List bytes) {
  final head = latin1
      .decode(Uint8List.sublistView(bytes, 0, math.min(bytes.length, 4096)))
      .replaceFirst('\u00EF\u00BB\u00BF', '')
      .trimLeft();
  return head.startsWith('<') && _root.hasMatch(head);
}

final RegExp _root = RegExp(r'<(\w+:)?svg[\s>/]');

/// The SVG [source], with what the drawing library does not read said in a way
/// it does:
///
/// - a colour written `light-dark(a, b)` (draw.io) is its light one, and a
///   `var(--name, b)` its fallback;
/// - a side missing, or in percent of a page there is not, is told by the
///   `viewBox`.
///
/// Throws a [FormatException] for what is no SVG, or would draw more than
/// [maxSvgElements].
String preparedSvg(String source) {
  final document = XmlDocument.parse(source);
  final root = document.rootElement;
  if (root.name.local != 'svg') throw const FormatException('not an SVG');
  if (_Weight(root).of(root) > maxSvgElements) {
    throw const FormatException('an SVG of too many elements');
  }
  _measure(root);
  for (final node in root.descendants) {
    if (node is XmlText || node is XmlCDATA) {
      final parent = node.parentElement;
      if (parent?.name.local != 'style') continue;
      final plain = plainSvgColors(node.value!);
      if (plain == node.value) continue;
      if (node is XmlText) node.value = plain;
      if (node is XmlCDATA) node.value = plain;
    }
  }
  for (final element in [root, ...root.descendantElements]) {
    for (final attribute in element.attributes) {
      attribute.value = plainSvgColors(attribute.value);
    }
  }
  return document.toXmlString();
}

/// [value], an attribute or a style sheet, with each `light-dark()` and each
/// `var()` that has a fallback replaced by the value it stands for.
String plainSvgColors(String value) {
  var out = value;
  // Each turn takes one call away, from the last so that an inner one goes
  // before what holds it.
  var from = out.length;
  while (from > 0) {
    final at = math.max(
      out.lastIndexOf('light-dark(', from - 1),
      out.lastIndexOf('var(', from - 1),
    );
    if (at < 0) break;
    from = at;
    final open = out.indexOf('(', at);
    final (:arguments, :end) = _arguments(out, open);
    if (end < 0 || arguments.length < 2) continue;
    final chosen = out.startsWith('var(', at)
        ? arguments.skip(1).join(',')
        : arguments.first;
    out = out.replaceRange(at, end, chosen.trim());
  }
  return out;
}

/// The arguments of the call whose parenthesis opens at [open], and where the
/// call ends; -1 when it does not.
({List<String> arguments, int end}) _arguments(String text, int open) {
  final arguments = <String>[];
  var depth = 0;
  var start = open + 1;
  for (var at = open; at < text.length; at++) {
    switch (text[at]) {
      case '(':
        depth++;
      case ',' when depth == 1:
        arguments.add(text.substring(start, at));
        start = at + 1;
      case ')':
        depth--;
        if (depth > 0) continue;
        arguments.add(text.substring(start, at));
        return (arguments: arguments, end: at + 1);
    }
  }
  return (arguments: arguments, end: -1);
}

/// Gives [root] both its sides, or neither when its `viewBox` says them.
void _measure(XmlElement root) {
  double? side(String name) {
    final written = root.getAttribute(name)?.trim();
    return written == null || written.endsWith('%')
        ? null
        : double.tryParse(written.replaceFirst(RegExp(r'[a-z]+$'), ''));
  }

  final (width, height) = (side('width'), side('height'));
  if (width != null && height != null) return;
  final box = [
    for (final part in (root.getAttribute('viewBox') ?? '').split(
      RegExp(r'[\s,]+'),
    ))
      ?double.tryParse(part),
  ];
  if (box.length == 4 && box[2] > 0 && box[3] > 0) {
    // The unit of the one that is written is the other's too.
    final unit = RegExp(r'[a-z]*$');
    if (width != null) {
      final of = unit.stringMatch(root.getAttribute('width')!.trim());
      root.setAttribute('height', '${width * box[3] / box[2]}$of');
      return;
    }
    if (height != null) {
      final of = unit.stringMatch(root.getAttribute('height')!.trim());
      root.setAttribute('width', '${height * box[2] / box[3]}$of');
      return;
    }
  }
  root
    ..removeAttribute('width')
    ..removeAttribute('height');
}

/// Counts what each element comes to when it is drawn.
final class _Weight {
  new(XmlElement root)
    : _named = {
        for (final element in root.descendantElements)
          ?element.getAttribute('id'): element,
      };

  final Map<String, XmlElement> _named;
  final Map<XmlElement, int> _known = Map.identity();

  static final RegExp _reference = RegExp(r'''url\(\s*["']?#([^)"']+)''');

  /// The elements [element] draws, itself included, up to one more than
  /// [maxSvgElements].
  int of(XmlElement element) {
    final known = _known[element];
    if (known != null) return known;
    // What uses itself is drawn once, as the library does.
    _known[element] = 0;
    var weight = 1;
    void add(XmlElement? other) {
      if (other == null || weight > maxSvgElements) return;
      weight = math.min(weight + of(other), maxSvgElements + 1);
    }

    element.childElements.forEach(add);
    for (final attribute in element.attributes) {
      final value = attribute.value;
      if (attribute.name.local == 'href' && value.startsWith('#')) {
        add(_named[value.substring(1)]);
      } else if (value.contains('url(')) {
        for (final match in _reference.allMatches(value)) {
          add(_named[match[1]!.trim()]);
        }
      }
    }
    return _known[element] = weight;
  }
}
