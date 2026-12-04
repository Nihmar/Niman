/// A place in a book or a PDF (#281): where the reader was left, and what
/// links into a document and annotations point with.
///
/// Said in the document's own terms, never in pixels or in lines of the
/// whole book: a PDF by its page, an EPUB by its chapter and a line of that
/// chapter. The book is Markdown converted from its XHTML, so a change to
/// the conversion moves its lines; kept per chapter, such a change moves
/// the place within one chapter at most.
///
/// A link names a place in its `#fragment` (#282), `key=value` pairs
/// joined by `&`: `[[Dune.pdf#page=34]]`, the form Obsidian and PDF
/// readers use, and `[[Dune.epub#chapter=OEBPS/ch5.xhtml&line=12]]`,
/// Niman's own, there being no common one for books (Obsidian reads no
/// EPUB, and an EPUB CFI addresses the XHTML the reader does not keep).
/// Keys a place does not know are passed over: `#page=3&height=400`, an
/// Obsidian embed's, is page 3.
///
/// A page of a comic (#1420) may name an area of it,
/// `page=12&area=52,27,96,50`: the left, top, right and bottom edges, in
/// percent of the page. An area is something a link or a mark points at,
/// never a place a reader is left at, so it is not in the JSON.
library;

import 'package:meta/meta.dart';
import 'package:niman/src/core/percent.dart';

/// An area of a page, in percent of its width and height (0 to 100, at most
/// one decimal), the left and top edges before the right and bottom ones.
typedef PageArea = ({double left, double top, double right, double bottom});

/// Where a reader is in a document.
@immutable
sealed class BookLocation {
  const new();

  /// The location [json] spells, or null when it spells none: a missing
  /// field, a wrong type, a page before the first.
  static BookLocation? fromJson(Object? json) {
    if (json is! Map) return null;
    final fraction = _fraction(json['fraction']);
    final page = json['page'];
    if (page is int) {
      return page < 1 ? null : PdfLocation(page: page, fraction: fraction);
    }
    final chapter = json['chapter'];
    final line = json['line'];
    if (chapter is String && chapter.isNotEmpty && line is int && line >= 0) {
      return EpubLocation(chapter: chapter, line: line, fraction: fraction);
    }
    return null;
  }

  /// The place a link's [fragment] names (without its `#`), or null when
  /// it names none: a heading, say.
  static BookLocation? fromFragment(String fragment) {
    final values = <String, String>{};
    for (final pair in fragment.split('&')) {
      final equals = pair.indexOf('=');
      if (equals <= 0) continue;
      values[pair.substring(0, equals).trim().toLowerCase()] = percentDecoded(
        pair.substring(equals + 1).trim(),
      );
    }
    final page = int.tryParse(values['page'] ?? '');
    if (page != null) {
      return page < 1
          ? null
          : PdfLocation(
              page: page,
              chars: _range(values['chars']),
              area: _area(values['area']),
            );
    }
    final chapter = values['chapter'];
    if (chapter == null || chapter.isEmpty) return null;
    final line = int.tryParse(values['line'] ?? '') ?? 0;
    return EpubLocation(
      chapter: chapter,
      line: line < 0 ? 0 : line,
      chars: _range(values['chars']),
    );
  }

  /// The character range `chars=120-180` spells, or null.
  static ({int start, int end})? _range(String? value) {
    final match = RegExp(r'^(\d+)-(\d+)$').firstMatch(value ?? '');
    if (match == null) return null;
    final start = int.parse(match[1]!);
    final end = int.parse(match[2]!);
    return end < start ? null : (start: start, end: end);
  }

  /// The area `area=52,27,96,50` spells, or null: four numbers from 0 to
  /// 100, the right edge past the left and the bottom past the top, kept to
  /// one decimal.
  static PageArea? _area(String? value) {
    final parts = (value ?? '').split(',');
    if (parts.length != 4) return null;
    final edges = <double>[];
    for (final part in parts) {
      final edge = double.tryParse(part.trim());
      if (edge == null || !edge.isFinite || edge < 0 || edge > 100) return null;
      edges.add((edge * 10).round() / 10);
    }
    if (edges[2] <= edges[0] || edges[3] <= edges[1]) return null;
    return (left: edges[0], top: edges[1], right: edges[2], bottom: edges[3]);
  }

  /// [area] as `52,27,96,50`: each edge to one decimal, left off when whole.
  static String _areaText(PageArea area) =>
      [area.left, area.top, area.right, area.bottom].map(_percent).join(',');

  static String _percent(double edge) {
    final text = edge.toStringAsFixed(1);
    return text.endsWith('.0') ? text.substring(0, text.length - 2) : text;
  }

  /// The place as a link's fragment (without its `#`), which
  /// [fromFragment] reads back: to its line or page, not into it.
  String toFragment();

  /// [value] with what would end the fragment, or the link around it,
  /// escaped: a chapter's name may hold a space, a `#`, a `&`…
  static String _escape(String value) => value.replaceAllMapped(
    _unsafe,
    (m) => '%${m[0]!.codeUnitAt(0).toRadixString(16).toUpperCase()}',
  );

  /// What [_escape] escapes: printable ASCII, each two hex digits.
  static final RegExp _unsafe = RegExp('[%\x20#&=|\\[\\]()<>^]');

  /// The location as JSON, which [fromJson] reads back.
  Map<String, Object?> toJson();

  /// Whether this is where [other] is, give or take a view settling on
  /// it.
  bool isNear(BookLocation? other);

  static double _fraction(Object? value) =>
      value is num ? value.toDouble().clamp(0.0, 1.0) : 0.0;
}

/// A place in a PDF: its page, and how far down it the view's top is; or,
/// for a passage (#284), its characters in the page's text. A comic's page
/// is a place of the same kind (#1420), and may name an [area] of itself.
final class PdfLocation extends BookLocation {
  /// The place [fraction] of the way down [page], counted from 1, or the
  /// passage [chars] of it, or the [area] of it.
  const new({required this.page, this.fraction = 0, this.chars, this.area});

  /// The page, the first being 1.
  final int page;

  /// How far down the page: 0 at its top, 1 at its bottom.
  final double fraction;

  /// A passage: the range of its characters in the page's text, the end
  /// excluded; null for the page, or a place on it.
  final ({int start, int end})? chars;

  /// An area of the page, for a link or a mark to point at; null for the
  /// page, or a place on it. Never kept as a position, so not in
  /// [toJson].
  final PageArea? area;

  @override
  Map<String, Object?> toJson() => {'page': page, 'fraction': fraction};

  @override
  String toFragment() {
    final place = switch (chars) {
      (:final start, :final end) => 'page=$page&chars=$start-$end',
      null => 'page=$page',
    };
    return area == null
        ? place
        : '$place&area=${BookLocation._areaText(area!)}';
  }

  @override
  bool isNear(BookLocation? other) =>
      other is PdfLocation &&
      other.page == page &&
      (other.fraction - fraction).abs() < 0.02;

  @override
  bool operator ==(Object other) =>
      other is PdfLocation &&
      other.page == page &&
      other.fraction == fraction &&
      other.chars == chars &&
      other.area == area;

  @override
  int get hashCode => Object.hash(page, fraction, chars, area);

  @override
  String toString() => 'PdfLocation($page, $fraction, $chars, $area)';
}

/// A place in an EPUB: a chapter, a line of the chapter's text, and how far
/// into that line; or, for a passage (#283), its characters in the text of
/// the paragraph opening on that line.
final class EpubLocation extends BookLocation {
  /// The place [fraction] into [line] of [chapter], or the passage [chars]
  /// of the paragraph there.
  const new({
    required this.chapter,
    required this.line,
    this.fraction = 0,
    this.chars,
  });

  /// The chapter: its path in the book's archive, as the spine names it.
  final String chapter;

  /// The line of the chapter's text, the first being 0.
  final int line;

  /// How far into the line, a block's lines sharing its height: 0 at its
  /// top, towards 1 at its bottom.
  final double fraction;

  /// A passage: the range of its characters in the paragraph's text as a
  /// reader sees it, the end excluded; null for the paragraph, or a place.
  final ({int start, int end})? chars;

  @override
  Map<String, Object?> toJson() => {
    'chapter': chapter,
    'line': line,
    'fraction': fraction,
  };

  @override
  String toFragment() {
    final place = 'chapter=${BookLocation._escape(chapter)}&line=$line';
    return switch (chars) {
      (:final start, :final end) => '$place&chars=$start-$end',
      null => place,
    };
  }

  @override
  bool isNear(BookLocation? other) =>
      other is EpubLocation &&
      other.chapter == chapter &&
      other.line == line &&
      (other.fraction - fraction).abs() < 0.05;

  @override
  bool operator ==(Object other) =>
      other is EpubLocation &&
      other.chapter == chapter &&
      other.line == line &&
      other.fraction == fraction &&
      other.chars == chars;

  @override
  int get hashCode => Object.hash(chapter, line, fraction, chars);

  @override
  String toString() => 'EpubLocation($chapter, $line, $fraction, $chars)';
}
