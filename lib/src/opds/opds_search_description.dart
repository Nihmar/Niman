/// An OpenSearch description document.
library;

import 'package:meta/meta.dart';
import 'package:niman/src/opds/opds_failure.dart';
import 'package:niman/src/opds/opds_search_template.dart';
import 'package:xml/xml.dart';

/// What a catalog's `rel="search"` description says: the URL templates it
/// searches with, as OpenSearch 1.1 describes them.
@immutable
final class OpdsSearchDescription {
  /// A description naming [shortName] with these [templates].
  const new({required this.shortName, required this.templates});

  /// Reads the description document [xml].
  ///
  /// Elements are matched by local name: servers disagree on the namespace
  /// of the children (.NET's serializer leaves them in none).
  factory parse(String xml) {
    final XmlDocument document;
    try {
      document = XmlDocument.parse(xml);
    } on XmlException catch (e) {
      throw OpdsParseFailure('the search description is not XML: ${e.message}');
    }
    final root = document.rootElement;
    if (root.localName != 'OpenSearchDescription') {
      throw const OpdsParseFailure('not an OpenSearch description');
    }
    String? shortName;
    final templates = <OpdsSearchTemplate>[];
    for (final child in root.childElements) {
      if (child.localName == 'ShortName') {
        shortName = child.innerText.trim();
      } else if (child.localName == 'Url') {
        final template = child.getAttribute('template');
        final rel = child.getAttribute('rel') ?? 'results';
        if (template == null || !rel.split(' ').contains('results')) continue;
        templates.add(
          OpdsSearchTemplate(template, type: child.getAttribute('type')),
        );
      }
    }
    return OpdsSearchDescription(
      shortName: shortName ?? '',
      templates: templates,
    );
  }

  /// The description's short name.
  final String shortName;

  /// Every result template, in the document's order.
  final List<OpdsSearchTemplate> templates;

  /// The template to search a catalog with: one that answers with an Atom
  /// feed (an HTML page or OPDS 2.0 JSON is no use here) and takes the
  /// search terms, the OPDS catalog profile before a bare Atom type.
  OpdsSearchTemplate? get best {
    OpdsSearchTemplate? found;
    var foundScore = 0;
    for (final template in templates) {
      final type = (template.type ?? '').toLowerCase();
      if (!type.startsWith('application/atom+xml') ||
          !template.hasSearchTerms) {
        continue;
      }
      final score = type.contains('opds-catalog') ? 2 : 1;
      if (score > foundScore) {
        found = template;
        foundScore = score;
      }
    }
    return found;
  }
}
