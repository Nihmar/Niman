import 'dart:typed_data';

import 'package:niman/src/epub/cover/epub_cover_markup.dart';
import 'package:niman/src/epub/cover/epub_cover_picture.dart';
import 'package:niman/src/epub/edit/chapter_encoding.dart';
import 'package:niman/src/epub/edit/chapter_entities.dart';
import 'package:niman/src/epub/edit/chapter_markup.dart';
import 'package:niman/src/epub/edit/chapter_markup_parser.dart';
import 'package:niman/src/epub/edit/chapter_splice.dart';
import 'package:niman/src/epub/epub_text_bytes.dart';
import 'package:niman/src/epub/package/markup_edits.dart';
import 'package:path/path.dart' as p;

/// A page of a book that may be the one its cover is shown on, and the
/// pictures it draws.
final class CoverPage {
  new _(this.path, this._encoding, this._document, this._pictures);

  /// The page at [path] of the zip, whose file is [bytes]; null when it is
  /// not well-formed, and so is not edited.
  static CoverPage? read(String path, Uint8List bytes) {
    final XDoc document;
    try {
      document = parseChapterMarkup(decodeEpubText(bytes));
    } on ChapterMarkupError {
      return null;
    }
    final dir = p.posix.dirname(path);
    return CoverPage._(path, ChapterEncoding.of(bytes), document, [
      for (final element in document.elements)
        for (final name in _drawn[localNameOf(element)] ?? const <String>[])
          if (element.attribute(name) case final attribute?)
            if (targetOf(attribute, dir) case final target?)
              (element: element, attribute: attribute, target: target),
    ]);
  }

  /// Its path in the zip.
  final String path;

  final ChapterEncoding _encoding;
  final XDoc _document;
  final List<({XEl element, XAttr attribute, String target})> _pictures;

  /// The attributes of each element that name the picture it draws.
  static const Map<String, List<String>> _drawn = {
    'img': ['src'],
    'image': ['xlink:href', 'href'],
    'object': ['data'],
  };

  /// The only picture of the page, as a path in the zip; null when it draws
  /// none, or more than one.
  String? get onlyPicture {
    final targets = {for (final picture in _pictures) picture.target};
    return targets.length == 1 ? targets.single : null;
  }

  /// Whether the page draws the picture at [path].
  bool shows(String path) => _pictures.any((picture) => picture.target == path);

  /// Whether the page has words of its own: a title drawn for no one, in an
  /// SVG, is none.
  bool get hasText {
    bool words(XNode node) => switch (node) {
      XText() => decodeEntities(
        _document.source.substring(node.start, node.end),
      ).trim().isNotEmpty,
      XCdata() => true,
      XOther() => false,
      XEl() => !_silent.contains(localNameOf(node)) && node.children.any(words),
    };
    final body = _document.body;
    return body == null || words(body);
  }

  static const Set<String> _silent = {'title', 'desc', 'style', 'script'};

  /// The page's text without its references to [pictures]: what is left to
  /// say whether it names them in another way.
  String without(Set<String> pictures) {
    final edits = Splices();
    for (final (:attribute, :target, element: _) in _pictures) {
      if (!pictures.contains(target)) continue;
      edits.remove(attribute.valueStart, attribute.valueEnd);
    }
    return edits.applyTo(_document.source);
  }

  /// The page with [cover], at [to] of the zip, where it draws one of
  /// [pictures], as its file's bytes; null when nothing changes.
  Uint8List? showing(Set<String> pictures, String to, EpubCoverPicture cover) {
    final edits = Splices();
    final dir = p.posix.dirname(path);
    for (final (:element, :attribute, :target) in _pictures) {
      if (!pictures.contains(target)) continue;
      if (target != to) {
        setAttribute(edits, element, attribute.name, hrefTo(to, dir));
      }
      // An `<image>` with both names of its reference is measured once.
      if (_pictures.firstWhere((p) => p.element == element).attribute ==
          attribute) {
        _measure(edits, element, cover);
      }
    }
    return edits.isEmpty
        ? null
        : _encoding.encode(edits.applyTo(_document.source));
  }

  /// Gives [element] the new picture's shape where the old one's was
  /// written, in pixels, so the new one is not drawn stretched to it.
  void _measure(Splices edits, XEl element, EpubCoverPicture cover) {
    final width = _pixels(element, 'width');
    final height = _pixels(element, 'height');
    if (width == null || height == null) return;
    if (localNameOf(element) != 'image') {
      // The width the page gives its picture stays.
      final tall = (width * cover.height / cover.width).round();
      setAttribute(edits, element, 'height', '$tall');
      return;
    }
    // The wrapper Calibre and Sigil write: a drawing of the picture's size
    // that fills the page.
    final drawing = element.parent;
    final box = drawing?.attribute('viewBox');
    if (drawing == null || box == null) return;
    final sides = [
      for (final word in box.value.trim().split(_separator))
        double.tryParse(word),
    ];
    if (sides.length != 4 ||
        sides[0] != 0 ||
        sides[1] != 0 ||
        sides[2] != width ||
        sides[3] != height) {
      return;
    }
    setAttribute(
      edits,
      drawing,
      'viewBox',
      '0 0 ${cover.width} ${cover.height}',
    );
    setAttribute(edits, element, 'width', '${cover.width}');
    setAttribute(edits, element, 'height', '${cover.height}');
  }

  double? _pixels(XEl element, String name) {
    final value = element.attr(name)?.trim();
    if (value == null) return null;
    final number = double.tryParse(
      value.endsWith('px') ? value.substring(0, value.length - 2) : value,
    );
    return number == null || number <= 0 ? null : number;
  }

  static final RegExp _separator = RegExp(r'[\s,]+');
}

/// The pages the navigation document [bytes], at [path] of the zip, calls the
/// cover in its landmarks (`epub:type="cover"`).
List<String> landmarkCovers(String path, Uint8List bytes) {
  final XDoc document;
  try {
    document = parseChapterMarkup(decodeEpubText(bytes));
  } on ChapterMarkupError {
    return const [];
  }
  final dir = p.posix.dirname(path);
  return [
    for (final element in document.elements)
      if (localNameOf(element) == 'a' &&
          (element.attr('epub:type') ?? '')
              .split(CoverPage._separator)
              .contains('cover'))
        if (element.attribute('href') case final href?) ?targetOf(href, dir),
  ];
}
