/// What a comic's view is made of on screen (#1420): a page, or two side by
/// side as an open book shows them.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/comic/comic_source.dart';
import 'package:niman/src/opds/opds_failure.dart';
import 'package:niman/src/preview/decode_bound.dart';
import 'package:niman/src/ui/comic_page_failure.dart';
import 'package:niman/src/ui/comic_page_image.dart';

/// The image of page [page] (from 0) of [session] for a box of [box] logical
/// pixels at [ratio] device pixels each, decoded [scale] times deeper than the
/// box asks, which a zoom does. A side of the box that is not finite has no
/// bound.
///
/// What a picture draws with and what a neighbour is prefetched with, so that
/// the second finds the first's decode in the image cache.
ComicPageImage comicPageImage(
  ComicSource session,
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
///
/// A page that cannot be had says why where it should be, with **Retry**
/// asking for that page alone, when the source tells why (`OpdsFailure`, a
/// catalog's answer); any other failure is a broken-picture icon, as it was.
final class ComicPicture extends StatefulWidget {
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
  final ComicSource session;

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
  State<ComicPicture> createState() => _ComicPictureState();
}

final class _ComicPictureState extends State<ComicPicture> {
  /// Which ask for the page this is: **Retry** makes it the next, so the
  /// picture is asked for afresh.
  int _attempt = 0;

  void _retry(ComicPageImage image) {
    unawaited(image.evict());
    setState(() => _attempt++);
  }

  @override
  Widget build(BuildContext context) {
    final image = comicPageImage(
      widget.session,
      widget.page,
      widget.box,
      MediaQuery.devicePixelRatioOf(context),
      scale: widget.scale,
    );
    // The whole box from the start: nothing has a size before its first frame.
    final picture = SizedBox.expand(
      child: Image(
        key: ValueKey(_attempt),
        image: image,
        fit: BoxFit.contain,
        alignment: widget.alignment,
        // A decode at another size keeps the frame it has until it lands.
        gaplessPlayback: true,
        errorBuilder: (context, error, stack) => switch (error) {
          final OpdsFailure failure => ComicPageFailure(
            failure: failure,
            onRetry: () => _retry(image),
          ),
          _ => Center(
            child: Icon(
              Icons.broken_image_outlined,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        },
      ),
    );
    final over = widget.layer;
    if (over == null) return picture;
    return Stack(
      fit: StackFit.expand,
      children: [picture, over(widget.page, widget.alignment)],
    );
  }
}
