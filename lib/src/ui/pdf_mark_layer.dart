/// The marks drawn over a PDF's pages where it was annotated (#285) or
/// highlighted (#626): a passage tinted as a highlighter marks it — a
/// highlight in its colour, an annotation in yellow and underlined, over
/// any highlight — a page annotated as a whole pinned at its corner. A tap
/// opens the annotation, or asks which when marks share the words.
///
/// A passage is where its link says, `chars=120-180` of the page's text:
/// its rectangles come from that text, read once per marked page of the
/// document and kept — a highlight recoloured is drawn again at once, not
/// after its page is read anew. A passage whose page no longer has those
/// characters, and a mark on a page annotated whole, are pinned instead.
///
/// A bookmark (#1574) is a ribbon at the page's edge, beside its words, or at
/// the page's top with none; a tap on it opens nothing.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:niman/src/annotations/annotation_mark.dart';
import 'package:niman/src/markdown/render/mark_highlight.dart';
import 'package:niman/src/markdown/render/ribboned_block.dart'
    show BookmarkRibbon;
import 'package:niman/src/reading/book_location.dart';
import 'package:niman/src/ui/action_sheet.dart';
import 'package:pdfrx/pdfrx.dart';

/// The rectangles of characters [start]..[end] of [text], one per run of
/// text they cover: a passage over three lines is three.
List<PdfRect> passageRects(PdfPageText text, int start, int end) {
  final last = math.min(end, text.charRects.length);
  return [
    for (final fragment in text.fragments)
      if (math.max(start, fragment.index) < math.min(last, fragment.end))
        text.charRects.boundingRect(
          start: math.max(start, fragment.index),
          end: math.min(last, fragment.end),
        ),
  ];
}

/// How wide a ribbon is, of its page: in the margin, whatever the zoom.
const double _ribbonShare = 0.03;

/// The marks over the pages of one PDF.
final class PdfMarkLayer {
  /// Each passage mark's rectangles, in its page's coordinates.
  final Map<AnnotationMark, List<PdfRect>> _rects = {};

  /// The text of the pages read so far, of [_document].
  final Map<int, PdfPageText> _texts = {};
  PdfDocument? _document;

  /// How far down their page marks begin, from 0 to 1, by mark.
  final Map<AnnotationMark, double> _shares = {};

  /// How far down its page the words of [mark] begin, from 0 to 1; null while
  /// they are not found, and for a mark that names none.
  double? shareOf(AnnotationMark mark) => _shares[mark];

  /// The text of [page] (from 1) of [document], read once for as long as the
  /// document is the same; null for a page there is not.
  ///
  /// The viewer loads the pages a few at a time, and one not loaded yet would
  /// read as empty: it is waited for. Null when the document closes first.
  Future<PdfPageText?> textOf(PdfDocument document, int page) async {
    if (!identical(document, _document)) {
      _document = document;
      _texts.clear();
    }
    if (page > document.pages.length) return null;
    final texts = _texts;
    if (texts[page] case final text?) return text;
    final loaded = await document.pages[page - 1].waitForLoaded();
    if (loaded == null) return null;
    return texts[page] ??= await loaded.loadStructuredText();
  }

  /// Reads where [marks]' passages are in [document]: first those on pages
  /// already loaded, which [found] is told of when others are left, then the
  /// rest.
  Future<void> load(
    PdfDocument document,
    List<AnnotationMark> marks, {
    VoidCallback? found,
  }) async {
    final load = ++_loads;
    final rects = <AnnotationMark, List<PdfRect>>{};
    final shares = <AnnotationMark, double>{};
    final late = <(AnnotationMark, int, ({int start, int end}))>[];
    Future<void> place(
      AnnotationMark mark,
      int page,
      ({int start, int end}) chars,
    ) async {
      final text = await textOf(document, page);
      if (text == null) return;
      final passage = passageRects(text, chars.start, chars.end);
      if (passage.isEmpty) return;
      rects[mark] = passage;
      shares[mark] = passage.first
          .toRect(
            page: document.pages[page - 1],
            scaledPageSize: const Size(1, 1),
          )
          .top
          .clamp(0.0, 1.0);
    }

    void keep() {
      if (load != _loads) return;
      _rects
        ..clear()
        ..addAll(rects);
      _shares
        ..clear()
        ..addAll(shares);
    }

    for (final mark in marks) {
      if (mark.place case PdfLocation(:final page, chars: final chars?)
          when page <= document.pages.length) {
        if (document.pages[page - 1].isLoaded) {
          await place(mark, page, chars);
        } else {
          late.add((mark, page, chars));
        }
      }
    }
    keep();
    if (late.isEmpty) return;
    if (load == _loads) found?.call();
    for (final (mark, page, chars) in late) {
      await place(mark, page, chars);
    }
    keep();
  }

  int _loads = 0;

  /// The marks over [page], drawn at [pageRect]'s scale; [onTap] opens
  /// the marks tapped, handed where on screen the tap landed.
  List<Widget> overlays(
    BuildContext context,
    Rect pageRect,
    PdfPage page,
    List<AnnotationMark> marks, {
    required void Function(List<AnnotationMark> marks, Rect? at) onTap,
  }) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final pinned = <AnnotationMark>[];
    final out = <Widget>[];
    // Highlights first, so an annotation on the same words is drawn over
    // them, and takes the tap.
    final ordered = [
      for (final mark in marks)
        if (mark.isHighlight) mark,
      for (final mark in marks)
        if (!mark.isHighlight && !mark.isBookmark) mark,
    ];
    for (final mark in ordered) {
      if (mark.place case PdfLocation(page: final number)
          when number == page.pageNumber) {
        final rects = _rects[mark];
        if (rects == null) {
          pinned.add(mark);
          continue;
        }
        final highlight = mark.highlight;
        for (final rect in rects) {
          Widget box = ColoredBox(
            color: highlight?.tint(dark: dark) ?? markHighlightFor(dark: dark),
          );
          if (highlight == null) {
            box = CustomPaint(
              foregroundPainter: _Underline(annotationUnderlineFor(dark: dark)),
              child: box,
            );
          }
          out.add(
            Positioned.fromRect(
              rect: rect.toRect(page: page, scaledPageSize: pageRect.size),
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapUp: (details) => onTap(
                  _marksAt(mark, rects, marks),
                  menuAnchorAt(details.globalPosition),
                ),
                child: box,
              ),
            ),
          );
        }
      }
    }
    for (final mark in marks) {
      if (!mark.isBookmark) continue;
      if (mark.place case PdfLocation(page: final number)
          when number == page.pageNumber) {
        final width = pageRect.width * _ribbonShare;
        out.add(
          Positioned(
            left: width / 3,
            top: pageRect.height * (_shares[mark] ?? 0),
            width: width,
            height: width * 1.5,
            child: const BookmarkRibbon(),
          ),
        );
      }
    }
    if (pinned.isNotEmpty) {
      out.add(
        Positioned(
          top: 4,
          right: 4,
          child: Builder(
            builder: (context) => IconButton.filledTonal(
              key: Key('pdf-page-mark-${page.pageNumber}'),
              icon: const Icon(Icons.sticky_note_2_outlined),
              onPressed: () => onTap(pinned, menuAnchorOf(context)),
            ),
          ),
        ),
      );
    }
    return out;
  }

  /// [mark], tapped where it covers [rects], and every other of [marks]
  /// covering the same words: a highlight and an annotation of one
  /// passage are both asked about (#626).
  List<AnnotationMark> _marksAt(
    AnnotationMark mark,
    List<PdfRect> rects,
    List<AnnotationMark> marks,
  ) => [
    mark,
    for (final other in marks)
      if (other != mark &&
          !other.isBookmark &&
          (_rects[other] ?? const <PdfRect>[]).any(
            (theirs) => rects.any((ours) => ours.overlaps(theirs)),
          ))
        other,
  ];
}

/// The dotted line under an annotated passage: a note is behind it.
final class _Underline extends CustomPainter {
  const new(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) => paintDottedUnderline(
    canvas,
    Offset.zero & Size(size.width, size.height - 2),
    color,
  );

  @override
  bool shouldRepaint(_Underline old) => old.color != color;
}
