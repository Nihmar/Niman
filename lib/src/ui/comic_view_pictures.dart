/// A view of a comic (#1420): its page, or its two pages side by side as an
/// open book shows them.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/comic/comic_session.dart';
import 'package:niman/src/comic/comic_view.dart';
import 'package:niman/src/ui/comic_picture.dart';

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
