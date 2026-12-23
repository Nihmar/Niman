/// The order an EPUB's files are read in, as its package document says.
library;

import 'package:niman/src/epub/epub_path.dart';
import 'package:path/path.dart' as p;
import 'package:xml/xml.dart';

/// The files of the spine of [opf], the package document at [opfPath], in
/// reading order: their paths in the zip, whether it holds them or not. A
/// file listed twice is there twice.
List<String> epubSpineOf(XmlDocument opf, String opfPath) {
  final dir = p.posix.dirname(opfPath);
  final hrefs = <String, String>{};
  final order = <String?>[];
  for (final element in opf.descendantElements) {
    if (element.localName == 'item') {
      final id = element.getAttribute('id');
      final href = element.getAttribute('href');
      if (id != null && href != null) hrefs[id] = href;
    } else if (element.localName == 'itemref') {
      order.add(element.getAttribute('idref'));
    }
  }
  return [
    for (final id in order)
      if (hrefs[id] case final href?) epubPathOf(dir, href),
  ];
}
