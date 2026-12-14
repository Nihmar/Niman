/// What the converter (`HtmlMarkdown`) does with each element, as the
/// write-back needs to know it (#1534): which elements are blocks, which
/// are notes, what an inline element means.
///
/// This restates the converter's own rules, to find where to look; it is
/// never trusted: the chapter is converted again after the write-back and
/// compared with what was edited.
library;

import 'package:niman/src/epub/edit/chapter_entities.dart';
import 'package:niman/src/epub/edit/chapter_markup.dart';
import 'package:niman/src/epub/edit/chapter_tokens.dart';

/// The tags the converter treats as blocks.
const Set<String> blockTags = {
  'p', 'h1', 'h2', 'h3', 'h4', 'h5', 'h6', 'blockquote', 'ul', 'ol', 'pre', //
  'hr', 'table', 'div', 'section', 'article', 'aside', 'header', 'footer',
  'nav', 'main', 'figure', 'figcaption', 'dl', 'dt', 'dd', 'address',
  'details', 'summary',
};

/// The tags the converter walks for blocks and runs of text: what is in
/// them is a paragraph of its own where no block holds it.
const Set<String> containerTags = {
  'body', 'blockquote', 'div', 'section', 'article', 'aside', 'header', //
  'footer', 'nav', 'main', 'figure', 'figcaption', 'dl', 'dd', 'address',
  'details', 'summary',
};

/// The headings.
const Set<String> headingTags = {'h1', 'h2', 'h3', 'h4', 'h5', 'h6'};

/// Inline elements that only dress their text: kept or dropped with it.
const Set<String> dressTags = {
  'a', 'abbr', 'acronym', 'b', 'bdi', 'bdo', 'big', 'cite', 'code', 'data',
  'del', 'dfn', 'em', 'font', 'i', 'ins', 'kbd', 'mark', 'q', 's', 'samp',
  'small', 'span', 'strike', 'strong', 'sub', 'sup', 'time', 'tt', 'u', 'var',
  'wbr', 'label', //
};

/// The formatting [element] gives its text, as the converter writes it.
int formatOf(XEl element) => switch (element.local) {
  'em' || 'i' || 'cite' || 'dfn' || 'var' => fmtItalic,
  'strong' || 'b' => fmtBold,
  's' || 'del' || 'strike' => fmtStrike,
  'mark' => fmtMark,
  'sup' => fmtSup,
  'sub' => fmtSub,
  'code' || 'kbd' || 'samp' || 'tt' => fmtCode,
  _ => 0,
};

/// Whether the character [c] is white space for the converter: what `\s`
/// reads as one.
bool isBlank(int c) =>
    c == 0x20 ||
    (c >= 0x09 && c <= 0x0D) ||
    c == 0xA0 ||
    c == 0x1680 ||
    (c >= 0x2000 && c <= 0x200A) ||
    c == 0x2028 ||
    c == 0x2029 ||
    c == 0x202F ||
    c == 0x205F ||
    c == 0x3000 ||
    c == 0xFEFF;

/// The text under [node], references read.
String textOf(XNode node, String source) {
  switch (node) {
    case XText():
      return decodeEntities(source.substring(node.start, node.end));
    case XCdata() || XOther():
      return '';
    case XEl():
      final out = StringBuffer();
      for (final child in node.children) {
        out.write(textOf(child, source));
      }
      return out.toString();
  }
}

/// Whether [node] has anything the converter writes: a character that is not
/// white space, or a picture.
bool hasVisible(XNode node, String source) {
  switch (node) {
    case XText():
      return textOf(node, source).runes.any((c) => !isBlank(c));
    case XCdata() || XOther():
      return false;
    case XEl():
      if (const {'img', 'image', 'svg'}.contains(node.local)) return true;
      if (const {'script', 'style', 'head'}.contains(node.local)) return false;
      return node.children.any((child) => hasVisible(child, source));
  }
}

/// The notes of a chapter, as the converter finds them: a note is an
/// element with an `id` that says it is one, or an item of a list that
/// says it holds them.
final class NoteRules {
  /// The notes among the elements of [doc].
  new(XDoc doc) {
    final containers = <XEl>[];
    for (final element in doc.elements) {
      if (_isContainer(element)) {
        containers.add(element);
      } else if (_isDefinition(element) && element.id.isNotEmpty) {
        definitions.putIfAbsent(element.id, () => element);
      }
    }
    for (final container in containers) {
      for (final item in container.descendants) {
        if (item.local == 'li' && item.id.isNotEmpty) {
          definitions.putIfAbsent(item.id, () => item);
        }
      }
    }
    for (final definition in definitions.values) {
      for (final link in definition.descendants) {
        if (link.local == 'a' && _isBacklink(link, doc.source)) {
          backlinks.add(link);
        }
      }
    }
  }

  /// The notes by their `id`.
  final Map<String, XEl> definitions = <String, XEl>{};

  /// The links from a note back to where it is cited.
  final Set<XEl> backlinks = <XEl>{};

  /// The note [link] cites: its `id`; null when it cites none.
  String? cites(XEl link) {
    if (definitions.isEmpty || backlinks.contains(link)) return null;
    final href = link.attr('href') ?? '';
    if (!href.startsWith('#') || href.length < 2) return null;
    final id = _decoded(href.substring(1));
    return definitions.containsKey(id) ? id : null;
  }

  static String _decoded(String id) {
    try {
      return Uri.decodeComponent(id);
    } on FormatException {
      return id;
    }
  }

  static bool _isContainer(XEl element) {
    if (!const {
      'section',
      'div',
      'aside',
      'ol',
      'ul',
    }.contains(element.local)) {
      return false;
    }
    final classes = element.classes;
    return classes.contains('footnotes') ||
        classes.contains('footnote') ||
        classes.contains('endnotes') ||
        _words(
          element,
          'role',
        ).any(const {'doc-endnotes', 'doc-footnotes'}.contains) ||
        _words(
          element,
          'epub:type',
        ).any(const {'footnotes', 'endnotes'}.contains);
  }

  static bool _isDefinition(XEl element) =>
      _words(
        element,
        'role',
      ).any(const {'doc-footnote', 'doc-endnote'}.contains) ||
      _words(element, 'epub:type').any(const {'footnote', 'endnote'}.contains);

  static bool _isBacklink(XEl link, String source) {
    if (_words(link, 'role').contains('doc-backlink') ||
        link.attr('data-footnote-backref') != null ||
        _backClass.hasMatch(link.attr('class') ?? '')) {
      return true;
    }
    final text = textOf(link, source).replaceAll('︎', '').trim();
    return const {'↩', '↑', '⏎', '⤶', '⮌'}.contains(text);
  }

  static Iterable<String> _words(XEl element, String name) =>
      (element.attr(name) ?? '').split(RegExp(r'\s+'));

  static final RegExp _backClass = RegExp(
    'footnote-?back|backref|reversefootnote',
  );
}
