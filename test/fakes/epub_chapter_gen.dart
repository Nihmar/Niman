// Chapters of three kinds, generated: a clean EPUB 3, a Calibre soup of divs
// and spans, an old EPUB 2 with entities. The same seed gives the same
// chapter.
//
// XHTML is written in pieces, and a space between two would be a word
// of the book: its literals run on without one.
// ignore_for_file: missing_whitespace_between_adjacent_strings
import 'dart:math';

/// The look of a generated chapter.
enum ChapterStyle {
  /// EPUB 3: `p`, `ul`, notes as `aside`, `epub:type`.
  clean,

  /// What Calibre writes: divs with text, spans, `<br/>`, runs of text.
  calibre,

  /// EPUB 2: the XHTML 1.1 doctype, entities, `&nbsp;`.
  old,

  /// What the books of a shelf have inside a paragraph: white space just
  /// inside and around inlines, runs of one tag with a space between, empty
  /// inlines, line breaks and indentation, `&nbsp;` at the edges, an inline
  /// in an inline.
  scruffy,
}

const List<String> _words = [
  'la', 'notte', 'era', 'buia', 'e', 'il', 'vento', 'soffiava', 'piano', //
  'capitano', 'rideva', 'del', 'pericolo', 'che', 'correvano', 'tutti', 'mare',
  'nave', 'porto', 'luce', 'vela', 'onda', 'cielo', 'terra', 'uomo', 'donna',
  'casa', 'strada', 'fiume', 'monte', 'tempo', 'voce', 'mano', 'occhio',
];

/// A random run of words.
String words(Random rnd, int min, int max) => [
  for (var i = 0, n = min + rnd.nextInt(max - min + 1); i < n; i++)
    _words[rnd.nextInt(_words.length)],
].join(' ');

/// A paragraph's inside as books write it.
String scruffyInline(Random rnd, String text) {
  final parts = text.split(' ');
  String space() => switch (rnd.nextInt(12)) {
    0 => '\n    ',
    1 => '&nbsp;',
    2 => '  ',
    _ => ' ',
  };
  const wrappers = [
    ['<em>', '</em>'],
    ['<strong>', '</strong>'],
    ['<i class="c3">', '</i>'],
    ['<span class="smcap">', '</span>'],
    ['<span class="s"><em>', '</em></span>'],
    ['<em><span class="s">', '</span></em>'],
    ['<a href="c2.xhtml#t1">', '</a>'],
  ];
  final out = StringBuffer();
  var i = 0;
  // Where the white space goes: before the tag, after it, or both.
  var pending = rnd.nextInt(4) == 0 ? space() : '';
  while (i < parts.length) {
    final run = 1 + rnd.nextInt(4);
    final end = i + run > parts.length ? parts.length : i + run;
    final chunk = parts.sublist(i, end).join(' ');
    i = end;
    final last = i >= parts.length;
    final wrap = rnd.nextInt(3) == 0
        ? wrappers[rnd.nextInt(wrappers.length)]
        : null;
    final gap = last ? '' : space();
    final place = rnd.nextInt(4);
    out.write(pending);
    pending = '';
    if (wrap == null) {
      out.write(chunk);
      if (!last) pending = gap;
      continue;
    }
    // 0: space outside, 1: inside the end, 2: inside the start of the next
    // element, 3: both ends of the run inside.
    final lead = place == 3 && rnd.nextBool() ? space() : '';
    out.write('${wrap[0]}$lead$chunk');
    switch (place) {
      case 1 || 3:
        out.write('$gap${wrap[1]}');
      case 2:
        out.write(wrap[1]);
        if (!last) pending = gap;
      default:
        out.write(wrap[1]);
        if (!last) pending = gap;
    }
    if (rnd.nextInt(9) == 0) {
      out.write(rnd.nextBool() ? '<em></em>' : '<em> </em>');
    }
    if (rnd.nextInt(9) == 0) out.write('<a id="pg${rnd.nextInt(99999)}"/>');
  }
  out.write(pending.contains('\n') ? '' : pending);
  return out.toString();
}

/// A generated chapter, as XHTML text, of [blocks] blocks of text.
String generateChapter(Random rnd, ChapterStyle style, {int blocks = 14}) {
  final body = StringBuffer();
  final notes = StringBuffer();
  var note = 0;
  var page = 100;
  String inline(String text) {
    final parts = text.split(' ');
    final out = <String>[];
    for (final word in parts) {
      switch (rnd.nextInt(style == ChapterStyle.calibre ? 14 : 18)) {
        case 0:
          out.add(
            style == ChapterStyle.calibre
                ? '<i class="calibre3">$word</i>'
                : '<em>$word</em>',
          );
        case 1:
          out.add(
            style == ChapterStyle.calibre
                ? '<b class="calibre4">$word</b>'
                : '<strong>$word</strong>',
          );
        case 2:
          out.add(
            style == ChapterStyle.old
                ? '$word&nbsp;'
                : '<span class="x">$word</span>',
          );
        case 3:
          out.add('$word<a id="page_${page++}"/>');
        case 4:
          out.add('<a href="c2.xhtml#t${rnd.nextInt(5)}">$word</a>');
        case 5 when style == ChapterStyle.old:
          out.add('$word&#8217;s &eacute;');
        case 6 when style == ChapterStyle.calibre:
          out.add('<span class="smcap">$word</span> ');
        case 7 when rnd.nextInt(3) == 0:
          out.add('<sup>$word</sup>');
        default:
          out.add(word);
      }
    }
    var text2 = out.join(' ');
    if (rnd.nextInt(6) == 0) {
      note++;
      final marker = style == ChapterStyle.clean
          ? '<a epub:type="noteref" href="#fn$note" id="r$note">$note</a>'
          : '<a href="#fn$note" id="r$note"><sup>$note</sup></a>';
      text2 += marker;
      final inside = 'Nota $note: ${words(rnd, 2, 6)}.';
      notes.write(
        style == ChapterStyle.clean
            ? '<aside id="fn$note" epub:type="footnote"><p>$inside <a href="#r$note">&#8617;</a></p></aside>\n'
            : '<div class="footnote"><p id="fn$note">$inside</p></div>\n',
      );
    }
    return text2;
  }

  if (style == ChapterStyle.clean && rnd.nextInt(3) > 0) {
    // The contents list, as books put it in the spine.
    body.write(
      '<nav epub:type="toc" id="toc"><h1>Contents</h1><ol>\n'
      '<li><a href="c1.xhtml">${words(rnd, 1, 3)}</a></li>\n'
      '<li><a href="c2.xhtml">${words(rnd, 1, 3)}</a><ol>'
      '<li><a href="c2.xhtml#t1">${words(rnd, 1, 3)}</a></li></ol></li>\n'
      '</ol></nav>\n',
    );
  }
  for (var i = 0; i < blocks; i++) {
    final kind = rnd.nextInt(14);
    final text = inline(words(rnd, 4, 22));
    switch (style) {
      case ChapterStyle.clean:
        switch (kind) {
          case 0 || 1:
            body.write('<h2 id="h$i">${words(rnd, 1, 4)}</h2>\n');
          case 2:
            body.write(
              '<ul>\n<li>${inline(words(rnd, 2, 5))}</li>\n'
              '<li>${inline(words(rnd, 2, 5))}<ul><li>${words(rnd, 1, 3)}</li></ul></li>\n</ul>\n',
            );
          case 3:
            body.write(
              '<ol start="3">\n<li><p>${inline(words(rnd, 2, 5))}</p></li>\n'
              '<li><p>${inline(words(rnd, 2, 5))}</p></li>\n</ol>\n',
            );
          case 4:
            body.write(
              '<blockquote>\n<p>$text</p>\n<p>${inline(words(rnd, 3, 8))}</p>\n</blockquote>\n',
            );
          case 5:
            body.write(
              '<table>\n<tr><th>${words(rnd, 1, 2)}</th><th>${words(rnd, 1, 2)}</th></tr>\n'
              '<tr><td>${inline(words(rnd, 1, 3))}</td><td>${words(rnd, 1, 3)}</td></tr>\n</table>\n',
            );
          case 6:
            body.write('<p class="first">$text</p>\n');
          case 7:
            body.write(
              '<figure><img src="a.png" alt="${words(rnd, 1, 2)}"/>'
              '<figcaption>${words(rnd, 2, 5)}</figcaption></figure>\n',
            );
          default:
            body.write('<p>$text</p>\n');
        }
      case ChapterStyle.calibre:
        switch (kind) {
          case 0:
            body.write(
              '<h2 class="calibre5"><span>${words(rnd, 1, 3)}</span></h2>\n',
            );
          case 1 || 2:
            body.write('<div class="calibre2">$text</div>\n');
          case 3:
            body.write(
              '<div class="calibre1"><div class="calibre2">$text</div></div>\n',
            );
          case 4:
            body.write('text between blocks ${words(rnd, 2, 5)}\n');
          case 5:
            body.write(
              '<div class="calibre6">${words(rnd, 2, 4)}<br/><br/>${words(rnd, 2, 4)}</div>\n',
            );
          case 6:
            body.write('<p class="calibre7">$text<br class="calibre8"/></p>\n');
          case 7:
            body.write('<div class="calibre1"></div>\n');
          default:
            body.write('<p class="calibre2">$text</p>\n');
        }
      case ChapterStyle.scruffy:
        final inside = scruffyInline(rnd, words(rnd, 4, 22));
        switch (kind) {
          case 0:
            body.write('<h2 id="h$i">${words(rnd, 1, 4)}</h2>\n');
          case 1:
            body.write(
              '<ul>\n<li id="i$i">$inside</li>\n<li>${scruffyInline(rnd, words(rnd, 3, 8))}</li>\n</ul>\n',
            );
          case 2:
            body.write(
              '<blockquote>\n<p>$inside</p>\n<p>${scruffyInline(rnd, words(rnd, 3, 8))}</p>\n</blockquote>\n',
            );
          case 3 || 4:
            body.write('<p class="indent" id="p$i">\n  $inside\n</p>\n');
          default:
            body.write('<p class="indent">$inside</p>\n');
        }
      case ChapterStyle.old:
        switch (kind) {
          case 0:
            body.write('<h3 class="title">${words(rnd, 1, 3)}</h3>\n');
          case 1:
            body.write('<dl><dt>${words(rnd, 1, 2)}</dt><dd>$text</dd></dl>\n');
          case 2:
            body.write('<p class="indent">&#171;$text&#187;</p>\n');
          case 3:
            body.write('<p class="center"><br />$text</p>\n');
          default:
            body.write('<p class="indent">$text</p>\n');
        }
    }
  }
  final wrapped = notes.isEmpty
      ? ''
      : style == ChapterStyle.clean
      ? '<section epub:type="footnotes">\n$notes</section>\n'
      : '$notes';
  switch (style) {
    case ChapterStyle.clean:
      return '<?xml version="1.0" encoding="utf-8"?>\n<!DOCTYPE html>\n'
          '<html xmlns="http://www.w3.org/1999/xhtml" '
          'xmlns:epub="http://www.idpf.org/2007/ops" xml:lang="it">\n'
          '<head><meta charset="utf-8"/><title>Capitolo</title></head>\n'
          '<body>\n$body$wrapped</body>\n</html>\n';
    case ChapterStyle.calibre:
      return "<?xml version='1.0' encoding='utf-8'?>\n"
          '<html xmlns="http://www.w3.org/1999/xhtml" lang="it">\n'
          '<head><title>Capitolo</title>'
          '<link rel="stylesheet" type="text/css" href="stylesheet.css"/></head>\n'
          '<body class="calibre">\n$body$wrapped</body>\n</html>\n';
    case ChapterStyle.scruffy:
      return '<?xml version="1.0" encoding="utf-8"?>\n'
          '<html xmlns="http://www.w3.org/1999/xhtml" lang="it">\n'
          '<head><title>Capitolo</title></head>\n'
          '<body>\n$body$wrapped</body>\n</html>\n';
    case ChapterStyle.old:
      return '<?xml version="1.0" encoding="utf-8"?>\r\n'
          '<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.1//EN" '
          '"http://www.w3.org/TR/xhtml11/DTD/xhtml11.dtd">\r\n'
          '<html xmlns="http://www.w3.org/1999/xhtml">\r\n'
          '<head><title>Capitolo</title></head>\r\n'
          '<body>\r\n${body.toString().replaceAll('\n', '\r\n')}'
          '${wrapped.replaceAll('\n', '\r\n')}</body>\r\n</html>\r\n';
  }
}
