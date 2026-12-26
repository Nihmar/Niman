/// How much an SVG has to draw.
library;

import 'dart:math' as math;

import 'package:xml/xml.dart';

/// The most elements a drawing may come to with each `<use>` counted as what
/// it repeats. A file of a few lines can ask for billions of them by using
/// a group of uses of a group of uses, and nothing could stop the painting
/// once begun; a dense map has some tens of thousands.
const int maxSvgElements = 200000;

/// Counts what each element comes to when it is drawn.
final class SvgWeight {
  /// Counts in the document of [root].
  new(XmlElement root)
    : _named = {
        for (final element in root.descendantElements)
          ?element.getAttribute('id'): element,
      };

  final Map<String, XmlElement> _named;
  final Map<XmlElement, int> _known = Map.identity();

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
      } else {
        svgReferences(value).forEach((id) => add(_named[id]));
      }
    }
    return _known[element] = weight;
  }
}

/// The ids [value], an attribute or a style sheet, names as `url(#id)`.
Iterable<String> svgReferences(String value) => value.contains('url(')
    ? _reference.allMatches(value).map((match) => match[1]!.trim())
    : const [];

final RegExp _reference = RegExp(r'''url\(\s*["']?#([^)"']+)''');
