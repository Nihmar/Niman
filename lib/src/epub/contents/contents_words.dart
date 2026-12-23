/// The title an entry gets from the text it opens at.
library;

import 'package:niman/src/epub/contents/contents_lists.dart';
import 'package:niman/src/epub/edit/chapter_entities.dart';
import 'package:niman/src/epub/edit/chapter_markup.dart';
import 'package:niman/src/epub/edit/chapter_md.dart';
import 'package:niman/src/epub/edit/chapter_source.dart';
import 'package:niman/src/epub/editing/review_text.dart';

/// The most a title taken from a paragraph has of it.
const int _mostLetters = 60;

/// The words of [block], of the chapter [source]: all of a heading's, the
/// first of any other. A picture's are its description. Empty when it has
/// none.
String wordsOfBlock(EpubChapterSource source, MdLeaf block) {
  final content = block.site?.content ?? const <XNode>[];
  final all = contentsTitle(
    content.isEmpty
        ? reviewPlain(block.text).replaceAll(_noteMark, '')
        : content.map((node) => _wordsOf(source, node)).join(),
  );
  if (block.kind == MdKind.heading || all.length <= _mostLetters) return all;
  final cut = all.lastIndexOf(' ', _mostLetters);
  final short = cut > 0
      ? all.substring(0, cut)
      : String.fromCharCodes(all.runes.take(_mostLetters));
  return '$short…';
}

String _wordsOf(EpubChapterSource source, XNode node) {
  switch (node) {
    case XText():
      return decodeEntities(source.xhtml.substring(node.start, node.end));
    case XCdata() || XOther():
      return '';
    case XEl():
      // The mark of a note is not a word of the text it is in.
      if (node.local == 'a' && source.notes?.cites(node) != null) return '';
      if (const {'br', 'img', 'image'}.contains(node.local)) {
        return ' ${node.attr('alt') ?? ''} ';
      }
      if (const {'rt', 'rp', 'script', 'style'}.contains(node.local)) return '';
      return node.children.map((child) => _wordsOf(source, child)).join();
  }
}

final RegExp _noteMark = RegExp(r'\[\^[^\]]*\]');
