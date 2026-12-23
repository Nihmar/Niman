/// How the reader reads a book's table of contents: the EPUB 3 navigation
/// document and the EPUB 2 NCX, each as a list of entries.
library;

import 'package:html/dom.dart' as dom;
import 'package:html/parser.dart' as html;
import 'package:niman/src/epub/edit/chapter_entities.dart';
import 'package:niman/src/epub/epub_path.dart';
import 'package:niman/src/markdown/from_html/xhtml_source.dart';
import 'package:path/path.dart' as p;
import 'package:xml/xml.dart';

/// A place in the book: a file of the zip, and an anchor in it ('' for its
/// start).
typedef EpubTarget = ({String file, String fragment});

/// One entry of the table of contents: what it is called, where it points,
/// and how deep it is nested (0 at the top).
typedef EpubTocEntry = ({
  String title,
  String file,
  String fragment,
  int depth,
});

/// [text] with one blank between its words and none around them: a title as
/// the contents show it.
String contentsTitle(String text) => text.replaceAll(_space, ' ').trim();

/// Where [href] points, as written in a file of the folder [dir].
EpubTarget contentsTarget(String dir, String href) {
  final hash = href.indexOf('#');
  return (
    file: epubPathOf(dir, href),
    fragment: hash < 0 ? '' : href.substring(hash + 1),
  );
}

/// Which of the `<nav>`s of a document, whose `epub:type`s are [types] in
/// their order, is the contents list: the one that says so, else the first
/// that does not say it is another list; -1 for none.
int contentsNavOf(List<String?> types) {
  final all = [
    for (final type in types)
      (type ?? '').split(_space).where((word) => word.isNotEmpty).toSet(),
  ];
  final toc = all.indexWhere((words) => words.contains('toc'));
  return toc >= 0
      ? toc
      : all.indexWhere((words) => !words.any(_otherLists.contains));
}

/// The lists of a navigation document that are not the contents.
const Set<String> _otherLists = {
  'landmarks',
  'page-list',
  'loa',
  'loi',
  'lot',
  'lov',
};

/// The contents of the navigation document [text], at [path] of the zip.
List<EpubTocEntry> navContents(String text, String path) {
  final document = html.parse(expandSelfClosed(_plainCdata(text)));
  final navs = document.getElementsByTagName('nav');
  final at = contentsNavOf([for (final nav in navs) nav.attributes[_type]]);
  final list = at < 0 ? null : navs[at].querySelector('ol');
  if (list == null) return const [];
  final dir = p.posix.dirname(path);
  final out = <EpubTocEntry>[];
  void walk(dom.Element ol, int depth) {
    for (final li in ol.children) {
      if (li.localName != 'li') continue;
      // The entry's own link or label: a part may be a `<span>` with no
      // link of its own, its chapters nested under it.
      final head =
          li.children
              .where(
                (child) => child.localName == 'a' || child.localName == 'span',
              )
              .firstOrNull ??
          // A link wrapped in another element, outside the nested list.
          li
              .querySelectorAll('a')
              .where((a) => !_insideList(a, li))
              .firstOrNull;
      final own = head?.localName == 'a' ? head?.attributes['href'] : null;
      final title = contentsTitle(head?.text ?? '');
      // No link of its own: it opens where its first chapter does.
      final href = own ?? li.querySelector('a[href]')?.attributes['href'];
      if (title.isNotEmpty && href != null) {
        out.add(_entry(dir, href, title, depth));
      }
      for (final nested in li.children) {
        if (nested.localName == 'ol') walk(nested, depth + 1);
      }
    }
  }

  walk(list, 0);
  return out;
}

/// The contents of the NCX [text], at [path] of the zip; none when it is not
/// XML.
List<EpubTocEntry> ncxContents(String text, String path) {
  final XmlDocument ncx;
  try {
    // Its own entities are XML's five, and books write HTML's.
    ncx = XmlDocument.parse(
      text,
      entityMapping: const XmlDefaultEntityMapping.html5(),
    );
  } on XmlException {
    return const [];
  }
  final map = ncx.descendantElements
      .where((element) => element.localName == 'navMap')
      .firstOrNull;
  if (map == null) return const [];
  final dir = p.posix.dirname(path);
  final out = <EpubTocEntry>[];
  void walk(XmlElement parent, int depth) {
    for (final point in parent.childElements) {
      if (point.localName != 'navPoint') continue;
      final title = contentsTitle(_child(point, 'navLabel')?.innerText ?? '');
      final src = _child(point, 'content')?.getAttribute('src');
      if (title.isNotEmpty && src != null) {
        out.add(_entry(dir, src, title, depth));
      }
      walk(point, depth + 1);
    }
  }

  walk(map, 0);
  return out;
}

const String _type = 'epub:type';
final RegExp _space = RegExp(r'\s+');
final RegExp _cdata = RegExp(r'<!\[CDATA\[(.*?)\]\]>', dotAll: true);

/// [text] with its CDATA sections written as text: the HTML parser takes one
/// for a comment, and a title in it would be none.
String _plainCdata(String text) => text.contains('<![CDATA[')
    ? text.replaceAllMapped(_cdata, (match) => escapeText(match[1]!))
    : text;

/// The first child of [element] named [local], whatever its prefix.
XmlElement? _child(XmlElement element, String local) => element.childElements
    .where((child) => child.localName == local)
    .firstOrNull;

/// Whether [element] sits in an `<ol>` nested inside [item].
bool _insideList(dom.Element element, dom.Element item) {
  for (var at = element.parent; at != null && at != item; at = at.parent) {
    if (at.localName == 'ol') return true;
  }
  return false;
}

EpubTocEntry _entry(String dir, String href, String title, int depth) {
  final target = contentsTarget(dir, href);
  return (
    title: title,
    file: target.file,
    fragment: target.fragment,
    depth: depth,
  );
}
