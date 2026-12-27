/// One chapter of an EPUB, converted on its own: what lets a book's chapters
/// be converted several at a time, each knowing nothing of the others.
library;

import 'package:niman/src/epub/contents/contents_lists.dart';
import 'package:niman/src/epub/epub_archive.dart';
import 'package:niman/src/epub/epub_path.dart';
import 'package:niman/src/markdown/from_html/html_markdown.dart';
import 'package:path/path.dart' as p;

/// A chapter as it is read alone: its Markdown, the line of it each of its
/// `id`s is on, and the pictures and links it names, which its text holds by
/// their number *in the chapter* until [numberedIn] gives them the book's.
typedef EpubChapterRead = ({
  String file,
  String markdown,
  Map<String, int> anchors,
  List<String> pictures,
  List<EpubTarget> links,
});

/// Stands around a number of the chapter's own in its text, `p` or `l`
/// before it for a picture or a link: a noncharacter, which no page's text
/// has.
const String _mark = '\uFDE0';

/// The chapter [file] of [archive], converted; null when the zip does not
/// hold it, or it has no text.
EpubChapterRead? readEpubChapter(EpubArchive archive, String file) {
  final text = archive.text(file);
  if (text == null) return null;
  final dir = p.posix.dirname(file);
  final pictures = <String>[];
  final links = <EpubTarget>[];
  final converted = HtmlMarkdown(
    picture: (src) {
      final resolved = epubPathOf(dir, src);
      if (!archive.has(resolved)) return null;
      pictures.add(resolved);
      return '${_mark}p${pictures.length - 1}$_mark';
    },
    link: (href) {
      if (_scheme.hasMatch(href)) return href;
      final hash = href.indexOf('#');
      final target = hash < 0 ? href : href.substring(0, hash);
      links.add((
        file: target.isEmpty ? file : epubPathOf(dir, target),
        fragment: hash < 0 ? '' : href.substring(hash + 1),
      ));
      return '${_mark}l${links.length - 1}$_mark';
    },
  ).convert(text, xhtml: true);
  if (converted.markdown.trim().isEmpty) return null;
  return (
    file: file,
    markdown: converted.markdown,
    anchors: converted.anchors,
    pictures: pictures,
    links: links,
  );
}

/// The text of [chapter], each picture and link it names written as [picture]
/// and [link] name it, given its number in the chapter.
String numberedIn(
  EpubChapterRead chapter, {
  required String Function(int index) picture,
  required String Function(int index) link,
}) {
  if (chapter.pictures.isEmpty && chapter.links.isEmpty) {
    return chapter.markdown;
  }
  return chapter.markdown.replaceAllMapped(_number, (match) {
    final index = int.parse(match[2]!);
    return match[1] == 'p' ? picture(index) : link(index);
  });
}

final RegExp _number = RegExp('$_mark([pl])([0-9]+)$_mark');

/// An `http:`, `mailto:`… href, which leaves the book.
final RegExp _scheme = RegExp('^[A-Za-z][A-Za-z0-9+.-]*:');
