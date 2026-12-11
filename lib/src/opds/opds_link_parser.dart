/// Reading a `<link>` element.
library;

import 'package:niman/src/opds/opds_link.dart';
import 'package:niman/src/opds/opds_xml.dart';
import 'package:xml/xml.dart';

/// Turns `<link>` elements into [OpdsLink]s.
abstract final class OpdsLinkParser {
  /// The link [element] describes, its `href` resolved against [base], or
  /// null when it has no usable address.
  static OpdsLink? parse(XmlElement element, Uri base) {
    final href = element.attribute('href')?.trim();
    if (href == null || href.isEmpty) return null;
    final Uri url;
    try {
      url = base.resolve(href);
    } on FormatException {
      return null;
    }
    return OpdsLink(
      href: href,
      url: url,
      rel: _blankToNull(element.attribute('rel')),
      type: _blankToNull(element.attribute('type')),
      title: _blankToNull(element.attribute('title')),
      length: int.tryParse(element.attribute('length') ?? ''),
    );
  }

  /// The links among the Atom `<link>` children of [element].
  static List<OpdsLink> all(XmlElement element, Uri base) => [
    for (final link in element.atoms('link')) ?parse(link, base),
  ];

  static String? _blankToNull(String? text) {
    final trimmed = text?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }
}
