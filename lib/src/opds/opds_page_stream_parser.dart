/// Reading OPDS-PSE out of an entry (#1526).
library;

import 'package:niman/src/opds/opds_namespaces.dart';
import 'package:niman/src/opds/opds_page_stream.dart';
import 'package:niman/src/opds/opds_xml.dart';
import 'package:xml/xml.dart';

/// Turns the stream link of an `<entry>` into an [OpdsPageTemplate].
///
/// The Page Streaming Extension (1.0 to 1.2,
/// https://github.com/anansi-project/opds-pse) adds one acquisition-like link
/// to an entry: `rel="http://vaemendis.net/opds-pse/stream"`, whose `href`
/// has a `{pageNumber}` (counted from 0) and may have a `{maxWidth}`, and
/// whose `pse:count` is how many pages there are. 1.1 added `pse:lastRead`
/// (counted from 1) and 1.2 `pse:lastReadDate`, which nothing here needs.
///
/// A link with no usable count, or an address with no `{pageNumber}`, is no
/// stream: the entry is read as if it had none. Servers differ in how they
/// write the rest — the namespace's prefix, a missing `type` — so the rest
/// is not held against them.
abstract final class OpdsPageStreamParser {
  /// The relation of the stream link.
  static const String rel = 'http://vaemendis.net/opds-pse/stream';

  /// The first stream link of [entry] that can be used, its address
  /// resolving against [base]; null when it has none.
  static OpdsPageTemplate? parse(XmlElement entry, Uri base) {
    for (final link in entry.atoms('link')) {
      if (link.attribute('rel')?.trim() != rel) continue;
      final template = link.attribute('href')?.trim();
      if (template == null || !template.contains(OpdsPageTemplate.pageHole)) {
        continue;
      }
      final count = _number(link, 'count');
      if (count == null || count <= 0) continue;
      return OpdsPageTemplate(
        template: template,
        base: base,
        count: count,
        lastRead: _number(link, 'lastRead'),
      );
    }
    return null;
  }

  static int? _number(XmlElement link, String name) =>
      int.tryParse(link.attribute(name, OpdsNamespaces.pse)?.trim() ?? '');
}
