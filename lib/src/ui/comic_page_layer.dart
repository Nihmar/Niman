/// What lies over a comic's page (#1420): where it was annotated, the area a
/// link pointed at, and the area the reader draws.
///
/// The layer takes the rectangle the page really fills inside the box it is
/// given, from the page's size, and works in fractions of it, so what is
/// drawn stays on the page as the page is zoomed. A touch draws an area from a
/// long press, a mouse by a drag — Shift and a drag when the page is zoomed,
/// since a plain drag then moves it.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/comic/comic_session.dart';
import 'package:niman/src/ui/comic_areas.dart';
import 'package:niman/src/ui/comic_page_marks.dart';
import 'package:niman/src/ui/comic_page_surface.dart';

/// The layer over page [page] (from 0) of [session], whose picture sits in its
/// box as [alignment] says.
final class ComicPageLayer extends StatelessWidget {
  /// Draws what [areas] holds for [page]; [onMarks] opens what a mark stands
  /// for; [draws] says whether the reader may draw an area here at all.
  const new({
    required this.session,
    required this.page,
    required this.alignment,
    required this.areas,
    required this.onMarks,
    required this.draws,
    super.key,
  });

  /// The comic, whose pages' sizes place the layer.
  final ComicSession session;

  /// The page, counted from 0.
  final int page;

  /// Where the page sits in its box.
  final Alignment alignment;

  /// The areas and marks of the comic.
  final ComicAreas areas;

  /// What a tap on a mark does.
  final ComicOpenMarks onMarks;

  /// Whether an area can be drawn: where the comic is in a library that
  /// annotates.
  final bool draws;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: session.sizes,
    builder: (context, sizes, _) {
      final size = page < sizes.length ? sizes[page] : null;
      // Until the page's size is known there is no page to lay over.
      if (size == null) return const SizedBox.shrink();
      return LayoutBuilder(
        builder: (context, box) {
          final fitted = applyBoxFit(
            BoxFit.contain,
            Size(size.width.toDouble(), size.height.toDouble()),
            box.biggest,
          );
          final rect = alignment.inscribe(
            fitted.destination,
            Offset.zero & box.biggest,
          );
          return Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fromRect(
                rect: rect,
                child: ComicPageSurface(
                  key: ValueKey(page),
                  page: page,
                  size: rect.size,
                  areas: areas,
                  onMarks: onMarks,
                  draws: draws,
                ),
              ),
            ],
          );
        },
      );
    },
  );
}
