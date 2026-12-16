// What a chapter's elements may hold, checked on what a write-back wrote
// (#1534): a list holds items, a definition list terms and meanings, a table
// rows, a paragraph no block, a figure one caption at either end. The
// contents list is the same bytes it was.
import 'package:niman/src/epub/edit/chapter_markup.dart';
import 'package:niman/src/epub/edit/chapter_markup_parser.dart';
import 'package:niman/src/epub/edit/chapter_rules.dart';

/// What each kind of element may hold.
const Map<String, Set<String>> _holds = {
  'ul': {'li', 'script', 'template'},
  'ol': {'li', 'script', 'template'},
  'dl': {'dt', 'dd', 'div', 'script', 'template'},
  'table': {
    'caption',
    'colgroup',
    'thead',
    'tbody',
    'tfoot',
    'tr',
    'script',
    'template',
  },
  'thead': {'tr', 'script', 'template'},
  'tbody': {'tr', 'script', 'template'},
  'tfoot': {'tr', 'script', 'template'},
  'tr': {'td', 'th', 'script', 'template'},
};

/// The ways [xhtml] holds what it should not, each as `parent>child`, or
/// `parent#text` for words where there should be none.
List<String> structureProblems(String xhtml) {
  final doc = parseChapterMarkup(xhtml);
  final out = <String>[];
  for (final element in doc.elements) {
    final name = element.local;
    final allowed = _holds[name];
    if (allowed != null) {
      for (final child in element.children) {
        if (child is XEl && !allowed.contains(child.local)) {
          out.add('$name>${child.local}');
        } else if (child is XText &&
            xhtml.substring(child.start, child.end).trim().isNotEmpty) {
          out.add('$name#text');
        }
      }
    }
    if (name == 'p' || headingTags.contains(name)) {
      for (final child in element.children) {
        if (child is XEl && blockTags.contains(child.local)) {
          out.add('$name>${child.local}');
        }
      }
    }
    if (name == 'figure') {
      final parts = element.children.whereType<XEl>().toList();
      for (var i = 0; i < parts.length; i++) {
        if (parts[i].local == 'figcaption' && i != 0 && i != parts.length - 1) {
          out.add('figure>figcaption-inside');
        }
      }
    }
  }
  return out;
}

/// The bytes of every `<nav>` of [xhtml].
List<String> navigation(String xhtml) {
  final doc = parseChapterMarkup(xhtml);
  return [
    for (final e in doc.elements)
      if (e.local == 'nav') xhtml.substring(e.start, e.end),
  ];
}
