/// Reading a link object of an OPDS 2.0 document.
library;

import 'package:niman/src/opds/opds_json.dart';
import 'package:niman/src/opds/opds_link.dart';

/// Turns the link objects of a feed or a publication into [OpdsLink]s.
abstract final class OpdsJsonLinkParser {
  /// The link [json] describes, its `href` resolved against [base], or null
  /// when it is no link object or has no usable address.
  ///
  /// A `rel` that is a list becomes the relations separated by spaces, the
  /// way an Atom link writes several.
  static OpdsLink? parse(Object? json, Uri base) {
    final object = OpdsJson.map(json);
    final href = OpdsJson.text(object?['href']);
    if (object == null || href == null) return null;
    final Uri url;
    try {
      url = base.resolve(href);
    } on FormatException {
      return null;
    }
    final rel = OpdsJson.texts(object['rel']).join(' ');
    return OpdsLink(
      href: href,
      url: url,
      rel: rel.isEmpty ? null : rel,
      type: OpdsJson.text(object['type']),
      title: OpdsJson.text(object['title']),
      length: OpdsJson.integer(object['length']),
    );
  }

  /// The links in the list [json], those that are none left out.
  static List<OpdsLink> all(Object? json, Uri base) => [
    for (final link in OpdsJson.list(json)) ?parse(link, base),
  ];
}
