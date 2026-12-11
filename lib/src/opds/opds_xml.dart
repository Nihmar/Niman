/// Reading Atom and OPDS elements the way servers write them.
library;

import 'package:niman/src/opds/opds_namespaces.dart';
import 'package:xml/xml.dart';

/// Lookups by local name, tolerant of the namespace slips real servers
/// make: .NET's `XmlSerializer` puts `xmlns=""` on Kavita's Atom elements,
/// and Jellyfin writes `<language>` with no namespace at all.
extension OpdsXmlElement on XmlElement {
  /// The child elements called [local] in Atom's namespace, or in none.
  Iterable<XmlElement> atoms(String local) => childElements.where(
    (e) => e.localName == local && _in(e, const [OpdsNamespaces.atom]),
  );

  /// The first Atom child called [local].
  XmlElement? atom(String local) {
    for (final child in atoms(local)) {
      return child;
    }
    return null;
  }

  /// The trimmed text of the first Atom child called [local], or null when
  /// it is missing or empty.
  String? atomText(String local) => _text(atom(local));

  /// The first child called [local] in one of [namespaces], or in none.
  XmlElement? term(String local, List<String> namespaces) {
    for (final child in childElements) {
      if (child.localName == local && _in(child, namespaces)) return child;
    }
    return null;
  }

  /// The trimmed text of [term], or null.
  String? termText(String local, List<String> namespaces) =>
      _text(term(local, namespaces));

  /// The value of the attribute called [local], in [namespace] or with no
  /// namespace.
  String? attribute(String local, [String? namespace]) {
    for (final attribute in attributes) {
      if (attribute.localName != local) continue;
      // An attribute with no prefix has no namespace, whatever the default
      // namespace of its element is.
      if (attribute.name.prefix == null ||
          (namespace != null && attribute.name.namespaceUri == namespace)) {
        return attribute.value;
      }
    }
    return null;
  }

  static bool _in(XmlElement e, List<String> namespaces) {
    final uri = e.name.namespaceUri;
    return uri == null || uri.isEmpty || namespaces.contains(uri);
  }

  static String? _text(XmlElement? e) {
    final text = e?.innerText.trim();
    return text == null || text.isEmpty ? null : text;
  }
}

/// The date [text] writes, or null: RFC 3339, or a bare date. A time with no
/// zone (Kavita and .NET servers write them) is taken as UTC, so the same
/// feed reads the same on every device.
DateTime? parseOpdsDate(String? text) {
  final value = text?.trim() ?? '';
  if (value.isEmpty) return null;
  final zoned = RegExp(r'(Z|[+-]\d{2}:?\d{2})$', caseSensitive: false);
  final bare = RegExp(r'^\d{4}-\d{2}-\d{2}$');
  final withZone = bare.hasMatch(value) || zoned.hasMatch(value)
      ? value
      : '${value}Z';
  return DateTime.tryParse(
    bare.hasMatch(value) ? '${value}T00:00:00Z' : withZone,
  );
}
