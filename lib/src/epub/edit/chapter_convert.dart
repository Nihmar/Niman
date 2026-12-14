/// The conversion of a chapter the editor shows (#1534): the reader's, but
/// for the targets of its links and pictures, which are what the chapter
/// wrote.
library;

import 'package:niman/src/markdown/from_html/html_markdown.dart';

/// The converter of an edited chapter.
///
/// A picture the book has is `![alt](<src>)` and a link `[text](<href>)`,
/// each as the XHTML wrote it; one the book does not have is left out, as
/// the reader leaves it. Nothing else differs from the reader's text, so
/// line `n` here is line `n` there.
HtmlMarkdown chapterConverter(bool Function(String src) pictureInBook) =>
    HtmlMarkdown(
      picture: (src) => pictureInBook(src) ? escapeTarget(src) : null,
      link: escapeTarget,
      embed: (target, alt) => '![$alt](<$target>)',
    );

/// [target] as the inside of `<…>` in a Markdown destination: what would
/// close it, or end its line, escaped.
String escapeTarget(String target) {
  if (!_special.hasMatch(target)) return target;
  return target.replaceAllMapped(
    _special,
    (m) => switch (m[0]!) {
      '\n' => '%0A',
      '\r' => '%0D',
      final c => '\\$c',
    },
  );
}

final RegExp _special = RegExp(r'[\\<>\n\r]|&(?=#?\w+;)');
