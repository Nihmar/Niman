/// What a comic's view is made of on screen (#1420): a page, or two side by
/// side as an open book shows them.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/comic/comic_session.dart';
import 'package:niman/src/comic/comic_view.dart';
import 'package:niman/src/preview/decode_bound.dart';
import 'package:niman/src/ui/comic_page_image.dart';

/// The image of page [page] (from 0) of [session] for a box of [box] logical
/// pixels at [ratio] device pixels each, decoded [scale] times deeper than the
/// box asks, which a zoom does. A side of the box that is not finite has no
/// bound.
///
/// What a picture draws with and what a neighbour is prefetched with, so that
/// the second finds the first's decode in the image cache.
ComicPageImage comicPageImage(
  ComicSession session,
  int page,
  Size box,
  double ratio, {
  int scale = 1,
}) => ComicPageImage(
  session,
  page,
  width: box.width.isFinite ? decodeBound(box.width * scale, ratio) : 0,
  height: box.height.isFinite ? decodeBound(box.height * scale, ratio) : 0,
);

/// What is drawn over the page [page] (from 0), which sits in its box
/// [alignment] says: its marks, and the area being drawn on it (#1420).
typedef ComicLayerBuilder = Widget Function(int page, Alignment alignment);

/// One page, fitted inside the box it is given.
final class ComicPicture extends StatelessWidget {
  /// The page [page] (from 0) of [session], inside a box of [box] logical
  /// pixels, held to [alignment] when the page does not fill it, with the
  /// [layer] over it.
  const new({
    required this.session,
    required this.page,
    required this.box,
    this.scale = 1,
    this.alignment = Alignment.center,
    this.layer,
    super.key,
  });

  /// The comic.
  final ComicSession session;

  /// The page, counted from 0.
  final int page;

  /// The box the page is fitted in, in logical pixels.
  final Size box;

  /// How much deeper than the box the page is decoded, for a zoom.
  final int scale;

  /// Where the page sits in the box when it does not fill it.
  final Alignment alignment;

  /// What is drawn over the page, in the same box; null for nothing.
  final ComicLayerBuilder? layer;

  @override
  Widget build(BuildContext context) {
    final picture = Image(
      image: comicPageImage(
        session,
        page,
        box,
        MediaQuery.devicePixelRatioOf(context),
        scale: scale,
      ),
      fit: BoxFit.contain,
      alignment: alignment,
      // A deeper decode keeps the frame it has until the sharper one lands.
      gaplessPlayback: true,
      frameBuilder: (context, child, frame, synchronous) =>
          synchronous || frame != null ? child : const SizedBox.expand(),
      errorBuilder: (context, error, stack) => Center(
        child: Icon(
          Icons.broken_image_outlined,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    );
    final over = layer;
    if (over == null) return picture;
    return Stack(
      fit: StackFit.expand,
      children: [picture, over(page, alignment)],
    );
  }
}

/// A view of a comic: its page, or its two pages side by side, the first of
/// the pair on the right when the comic is read right to left.
final class ComicViewPictures extends StatelessWidget {
  /// Draws [view] of [session], filling the room it is given.
  const new({
    required this.session,
    required this.view,
    required this.rightToLeft,
    this.scale = 1,
    this.layer,
    super.key,
  });

  /// The comic.
  final ComicSession session;

  /// The pages to draw.
  final ComicView view;

  /// What is drawn over each page; null for nothing.
  final ComicLayerBuilder? layer;

  /// Whether the comic is read from right to left, which mirrors a pair.
  final bool rightToLeft;

  /// How much deeper than the room the pages are decoded, for a zoom.
  final int scale;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final box = constraints.biggest;
      final second = view.second;
      if (second == null) {
        return ComicPicture(
          session: session,
          page: view.first,
          box: box,
          scale: scale,
          layer: layer,
        );
      }
      final half = Size(box.width / 2, box.height);
      final left = rightToLeft ? second : view.first;
      final right = rightToLeft ? view.first : second;
      // Left to right whatever the app's text direction: the spread's order
      // is the comic's own.
      return Row(
        textDirection: TextDirection.ltr,
        children: [
          Expanded(
            child: ComicPicture(
              session: session,
              page: left,
              box: half,
              scale: scale,
              alignment: Alignment.centerRight,
              layer: layer,
            ),
          ),
          Expanded(
            child: ComicPicture(
              session: session,
              page: right,
              box: half,
              scale: scale,
              alignment: Alignment.centerLeft,
              layer: layer,
            ),
          ),
        ],
      );
    },
  );
}
