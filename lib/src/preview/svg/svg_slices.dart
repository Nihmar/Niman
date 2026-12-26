/// A large SVG as several smaller ones, to be drawn one over the other.
library;

import 'dart:math' as math;

import 'package:niman/src/preview/svg/svg_weight.dart';
import 'package:xml/xml.dart';

/// How much of a drawing is drawn at once: an element is one, and as much
/// again for every 64 characters of its path. The library draws in one go, on
/// the UI isolate, at about a microsecond each.
const int svgSliceWeight = 4000;

/// [document], prepared to be drawn, as the drawings that make it when each is
/// drawn over the ones before: what is drawn is shared out in its order, and
/// each has the size, the style sheet and the definitions of the whole.
///
/// The whole alone when it is small, and when parts of it would not come to
/// the same: a size told by what is drawn, an element another one repeats.
List<String> svgSlices(XmlDocument document, {int weight = svgSliceWeight}) =>
    _Slicer(document, weight).slices() ?? [document.toXmlString()];

/// What draws nothing where it stands, and may be named by what does.
const Set<String> _definitions = {
  'defs', 'style', 'symbol', 'linearGradient', 'radialGradient', //
  'clipPath', 'mask', 'marker', 'pattern', 'filter',
};

/// What makes a group one picture before it is laid on the others.
const Set<String> _joining = {'opacity', 'mask', 'filter', 'mix-blend-mode'};

final RegExp _joiningStyle = RegExp(
  r'(?<![\w-])(?:opacity|mask|filter|mix-blend-mode)\s*:',
);

/// A rule of a style sheet that a group may be under with no class.
final RegExp _broadRule = RegExp(r'(?:^|[\s,}])(?:g|svg|\*|#[\w-]+)\s*[,{]');

final class _Slicer {
  new(this._document, this._weight);

  final XmlDocument _document;
  final int _weight;

  late final XmlElement _root = _document.rootElement;
  late final SvgWeight _elements = SvgWeight(_root);

  /// The style sheets, one after the other.
  late final String _sheet = [
    for (final element in _root.descendantElements)
      if (element.name.local == 'style') element.innerText,
  ].join('\n');
  late final bool _sheetJoins = _joiningStyle.hasMatch(_sheet);

  /// The slice of each element that is drawn whole.
  final Map<XmlElement, int> _place = Map.identity();

  /// The groups shared out: the slices they are in, and whether there are
  /// definitions in them, which every slice needs.
  final Map<XmlElement, ({int first, int last, bool defines})> _groups =
      Map.identity();

  int _slice = 0;
  int _filled = 0;
  int _full = 0;

  List<String>? slices() {
    if (!_hasSize || !_splits(_root)) return null;
    if (_sheetJoins && _broadRule.hasMatch(_sheet)) return null;
    // Each slice carries the definitions: as many as they are worth.
    var shared = 0;
    for (final element in _root.descendantElements) {
      if (_definitions.contains(element.name.local) &&
          !_definitions.contains(element.parentElement?.name.local)) {
        shared += _weigh(element);
      }
    }
    _full = math.max(_weight, shared);
    _share(_root);
    if (_slice == 0 || _namesWhatIsDrawn) return null;
    final prolog = [
      for (final node in _document.children)
        if (node is! XmlElement) node.toXmlString(),
    ].join();
    return [
      for (var at = 0; at <= _slice; at++)
        '$prolog${_only(_root, at).toXmlString()}',
    ];
  }

  /// Whether the drawing says its own size; what is drawn does otherwise.
  bool get _hasSize =>
      (_root.getAttribute('width') != null &&
          _root.getAttribute('height') != null) ||
      (_root.getAttribute('viewBox') ?? '')
              .split(RegExp(r'[\s,]+'))
              .where((part) => double.tryParse(part) != null)
              .length ==
          4;

  /// Whether what is in the group [element] may be drawn a part at a time.
  bool _splits(XmlElement element) {
    for (final attribute in element.attributes) {
      final name = attribute.name.local;
      if (_joining.contains(name) && double.tryParse(attribute.value) != 1) {
        return false;
      }
      if (name == 'style' && _joiningStyle.hasMatch(attribute.value)) {
        return false;
      }
      if (name == 'class' && _sheetJoins) return false;
    }
    return true;
  }

  int _weigh(XmlElement element) {
    var letters = 0;
    for (final it in [element, ...element.descendantElements]) {
      letters +=
          (it.getAttribute('d') ?? it.getAttribute('points') ?? '').length;
    }
    return _elements.of(element) + letters ~/ 64;
  }

  /// Shares out what is in [group]; says whether there are definitions in it.
  bool _share(XmlElement group) {
    int? first;
    var defines = false;
    for (final element in group.childElements) {
      if (_definitions.contains(element.name.local)) {
        defines = true;
        continue;
      }
      if (element.name.local == 'g' && _splits(element)) {
        defines = _share(element) || defines;
        first ??= _groups[element]!.first;
        continue;
      }
      final weight = _weigh(element);
      if (_filled > 0 && _filled + weight > _full) {
        _slice++;
        _filled = 0;
      }
      _filled += weight;
      _place[element] = _slice;
      first ??= _slice;
    }
    _groups[group] = (first: first ?? _slice, last: _slice, defines: defines);
    return defines;
  }

  /// Whether an element names one that is in some slices and not in others.
  bool get _namesWhatIsDrawn {
    final drawn = <String>{};
    void add(XmlElement element) {
      if (element.getAttribute('id') case final id?) drawn.add(id);
    }

    _groups.keys.forEach(add);
    for (final element in _place.keys) {
      add(element);
      element.descendantElements.forEach(add);
    }
    if (svgReferences(_sheet).any(drawn.contains)) return true;
    for (final element in _root.descendantElements) {
      for (final attribute in element.attributes) {
        final value = attribute.value;
        if (attribute.name.local == 'href' && value.startsWith('#')
            ? drawn.contains(value.substring(1))
            : svgReferences(value).any(drawn.contains)) {
          return true;
        }
      }
    }
    return false;
  }

  /// The group [group] with what slice [at] draws of it, and its definitions.
  XmlElement _only(XmlElement group, int at) => XmlElement(
    group.name,
    [for (final attribute in group.attributes) attribute.copy()],
    [
      for (final child in group.childElements)
        if (_place[child] case final slice?) ...[
          if (slice == at) child.copy(),
        ] else if (_groups[child] case final inside?) ...[
          if (inside.defines || inside.first <= at && at <= inside.last)
            _only(child, at),
        ] else
          child.copy(),
    ],
  );
}
