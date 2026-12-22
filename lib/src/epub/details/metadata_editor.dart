import 'dart:typed_data';

import 'package:niman/src/epub/edit/chapter_entities.dart';
import 'package:niman/src/epub/edit/chapter_markup.dart';
import 'package:niman/src/epub/edit/chapter_splice.dart';
import 'package:niman/src/epub/epub_archive.dart';
import 'package:niman/src/epub/package/markup_edits.dart';
import 'package:niman/src/epub/package/package_document.dart';
import 'package:niman/src/epub/package/package_metadata.dart';
import 'package:xml/xml.dart';

/// The edits made in a package document's metadata: a text changed, a
/// refinement given or taken away, an element put in or taken out. What is
/// not named by one stays byte for byte.
final class MetadataEditor {
  new _(this._package, this.metadata, this._places);

  /// An editor of [package], whose metadata read as [metadata], of the
  /// document [opf] it is the text of.
  ///
  /// Throws an [EpubRefused] when the two do not agree on what is where.
  factory of(
    PackageDocument package,
    XmlDocument opf,
    PackageMetadata metadata,
  ) {
    final places = <XmlElement, XEl>{};
    final read = opf.descendantElements.iterator;
    for (final place in package.document.elements) {
      if (!read.moveNext() || read.current.name.qualified != place.name) {
        throw EpubRefused(
          EpubRefusal.notABook,
          '"${package.path}" reads two ways at ${place.start}',
        );
      }
      places[read.current] = place;
    }
    return MetadataEditor._(package, metadata, places);
  }

  final PackageDocument _package;

  /// What the document says.
  final PackageMetadata metadata;

  final Map<XmlElement, XEl> _places;
  final Set<XmlElement> _gone = {};
  final Map<XmlElement, String> _ids = {};

  /// The edits of the elements that are written somewhere else in the end,
  /// which are made in their own text.
  final Map<XmlElement, Splices> _apart = {};

  /// Whether the document is EPUB 3, which refines an element with others.
  bool get isEpub3 => _package.isEpub3;

  String get _source => _package.document.source;

  Splices _editsOf(XmlElement element) => _apart[element] ?? _package.edits;

  /// Writes [text] as what [element] says.
  void setText(XmlElement element, String text) {
    final place = _places[element]!;
    final edits = _editsOf(element);
    if (place.selfClosed) {
      edits.replace(
        place.end - 2,
        place.end,
        '>${escapeText(text)}</${place.name}>',
      );
    } else {
      edits.replace(place.openEnd, place.closeStart, escapeText(text));
    }
  }

  /// Gives [element] the attribute [name], written as it is here.
  void setAttributeOf(XmlElement element, String name, String value) =>
      setAttribute(_editsOf(element), _places[element]!, name, value);

  /// Takes the attribute [name] out of [element].
  void removeAttributeOf(XmlElement element, String name) =>
      removeAttribute(_editsOf(element), _places[element]!, name);

  /// Takes [element] out, with all that refines it.
  void remove(XmlElement element) {
    if (!_gone.add(element)) return;
    final place = _places[element]!;
    _package.edits.removeBlock(place.start, place.end);
    metadata.refining(element).forEach(remove);
  }

  /// Writes [markup], one element or more, in the place of [element], whose
  /// refinements go with it.
  void replace(XmlElement element, List<String> markup) {
    _gone.add(element);
    final place = _places[element]!;
    _package.edits.replace(
      place.start,
      place.end,
      markup.join(_package.indentOf(place)),
    );
    metadata.refining(element).forEach(remove);
  }

  /// Gives [element] the refinement [property] that says [value], with
  /// [scheme] when it is a new one; takes it away when [value] is empty.
  void refine(
    XmlElement element,
    String property,
    String value, {
    String? scheme,
  }) {
    final now = metadata.refining(element, property).firstOrNull;
    if (value.isEmpty) {
      if (now != null) remove(now);
    } else if (now != null) {
      if (PackageMetadata.textOf(now) != value) setText(now, value);
    } else {
      _insertAfter(
        metadata
                .refining(element)
                .where((e) => !_gone.contains(e))
                .lastOrNull ??
            element,
        refinement(idOf(element, property), property, value, scheme: scheme),
      );
    }
  }

  /// The id of [element], which is given one when it has none: [base], or
  /// [base] with a number.
  String idOf(XmlElement element, String base) {
    final has = element.getAttribute('id')?.trim() ?? '';
    if (has.isNotEmpty) return has;
    return _ids[element] ??= () {
      final id = newId(base);
      setAttributeOf(element, 'id', id);
      return id;
    }();
  }

  /// An id nothing of the document has.
  String newId(String base) => _package.freeId(base);

  /// The markup of a `<meta>` that says [property] of the element [id].
  String refinement(
    String id,
    String property,
    String value, {
    String? scheme,
  }) =>
      '<$_meta refines="#$id" property="$property"'
      '${scheme == null ? '' : ' scheme="$scheme"'}>'
      '${escapeText(value)}</$_meta>';

  /// The markup of a `<meta>` that says [property] of the book.
  String property(String property, String value, {String? id}) =>
      '<$_meta property="$property"${id == null ? '' : ' id="$id"'}>'
      '${escapeText(value)}</$_meta>';

  /// The markup of a `<meta name>`, as EPUB 2 writes them.
  String namedMeta(String name, String value) =>
      '<$_meta name="$name" content="${quotedAttribute(value)}"/>';

  /// The markup of the Dublin Core element [local] that says [text], with
  /// the [attributes] of the package's own that are not empty, by their
  /// names without a prefix.
  String dublinCore(
    String local,
    String text, {
    String? id,
    Map<String, String> attributes = const {},
  }) {
    final prefix = _prefixOf(_dublinCore);
    final name = switch (prefix) {
      null => 'dc:$local',
      '' => local,
      _ => '$prefix:$local',
    };
    final given = {
      for (final MapEntry(:key, :value) in attributes.entries)
        if (value.isNotEmpty) key: value,
    };
    final opf = _prefixOf(_opf, attribute: true);
    final out = StringBuffer('<$name');
    if (prefix == null) out.write(' xmlns:dc="$_dublinCore"');
    if (opf == null && given.isNotEmpty) out.write(' xmlns:opf="$_opf"');
    if (id != null) out.write(' id="$id"');
    for (final MapEntry(:key, :value) in given.entries) {
      out.write(' ${opf ?? 'opf'}:$key="${quotedAttribute(value)}"');
    }
    return (out..write('>${escapeText(text)}</$name>')).toString();
  }

  /// Gives [element] the attribute [local] of the package's own (`file-as`,
  /// `role`), as it is written there when it is.
  void setOwnAttribute(XmlElement element, String local, String value) {
    final now = PackageMetadata.attributeOf(element, local);
    if (now != null) {
      setAttributeOf(element, now.name.qualified, value);
      return;
    }
    final prefix = _prefixOf(_opf, attribute: true, scope: element);
    if (prefix == null) setAttributeOf(element, 'xmlns:opf', _opf);
    setAttributeOf(element, '${prefix ?? 'opf'}:$local', value);
  }

  /// Puts [markup] after [element].
  void _insertAfter(XmlElement element, String markup) {
    final place = _places[element]!;
    _package.edits.insert(place.end, '${_package.indentOf(place)}$markup');
  }

  /// Puts [markup], one element or more, after [element].
  void insertAllAfter(XmlElement element, List<String> markup) {
    for (final one in markup) {
      _insertAfter(element, one);
    }
  }

  /// Puts [markup], one element or more, before [element].
  void insertAllBefore(XmlElement element, List<String> markup) {
    final place = _places[element]!;
    for (final one in markup) {
      _package.edits.insert(place.start, '$one${_package.indentOf(place)}');
    }
  }

  /// Puts [markup], one element or more, among the Dublin Core elements:
  /// after the last that stays.
  void insertDublinCore(List<String> markup) =>
      _insertAtEnd(markup, dublinCore: true);

  /// Puts [markup], one element or more, at the end of the metadata.
  void insertMeta(List<String> markup) =>
      _insertAtEnd(markup, dublinCore: false);

  void _insertAtEnd(List<String> markup, {required bool dublinCore}) {
    XmlElement? last;
    for (final element in _places.keys) {
      if (_gone.contains(element) || !_isTerm(element, dublinCore)) continue;
      last = element;
    }
    if (last != null) {
      insertAllAfter(last, markup);
    } else if (dublinCore && _hasMeta) {
      _insertAtEnd(markup, dublinCore: false);
    } else {
      final open = _places[metadata.element]!.openEnd;
      for (final one in markup) {
        _package.edits.insert(open, one);
      }
    }
  }

  bool get _hasMeta => metadata.named('meta').any((e) => !_gone.contains(e));

  bool _isTerm(XmlElement element, bool dublinCore) {
    final local = element.localName.toLowerCase();
    return metadata.named(local).contains(element) &&
        (!dublinCore || (local != 'meta' && local != 'link'));
  }

  /// Writes [elements] in the places of one another: the first of [order]
  /// in the place of the first, and so on. Both are the same elements, and
  /// [elements] is in the document's order.
  void reorder(List<XmlElement> elements, List<XmlElement> order) {
    for (final (i, element) in order.indexed) {
      final slot = _places[elements[i]]!;
      final place = _places[element]!;
      final text = _apart
          .remove(element)!
          .applyWithin(_source, place.start, place.end);
      _package.edits.replace(slot.start, slot.end, text);
    }
  }

  /// Keeps the edits of [elements] apart until [reorder] writes them.
  void setApart(List<XmlElement> elements) {
    for (final element in elements) {
      _apart[element] = Splices();
    }
  }

  /// The document's bytes with the edits made; null when there is none.
  Uint8List? get written => _package.written;

  String get _meta => '${prefixOf(_places[metadata.element]!)}meta';

  /// The prefix [uri] goes by where a new element of the metadata is
  /// written, or on [scope]: empty for the default namespace, which an
  /// [attribute] cannot be in; null when it has none.
  String? _prefixOf(String uri, {bool attribute = false, XmlElement? scope}) {
    final seen = <String>{};
    XmlNode? at = scope ?? metadata.element;
    while (at is XmlElement) {
      for (final declared in at.attributes) {
        final prefix = switch (declared.name) {
          XmlName(prefix: 'xmlns', :final local) => local,
          XmlName(prefix: null, local: 'xmlns') => '',
          _ => null,
        };
        if (prefix == null || !seen.add(prefix)) continue;
        if (declared.value == uri && !(attribute && prefix.isEmpty)) {
          return prefix;
        }
      }
      at = at.parent;
    }
    return null;
  }

  static const String _dublinCore = 'http://purl.org/dc/elements/1.1/';
  static const String _opf = 'http://www.idpf.org/2007/opf';
}
