/// The comic's pages in the layout it is read in (#1420), which follows what
/// the pages' sizes turn out to say as they are measured.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/comic/comic_choice.dart';
import 'package:niman/src/comic/comic_detect.dart';
import 'package:niman/src/comic/comic_layout.dart';
import 'package:niman/src/comic/comic_looks.dart';
import 'package:niman/src/comic/comic_source.dart';
import 'package:niman/src/comic/comic_spreads.dart';
import 'package:niman/src/comic/comic_width.dart';
import 'package:niman/src/comic/picture_size.dart';
import 'package:niman/src/editor/note_column.dart';
import 'package:niman/src/ui/comic_annotating.dart';
import 'package:niman/src/ui/comic_on_black.dart';
import 'package:niman/src/ui/comic_reading.dart';

/// How [session] is read: the comics' look, under what the comic says of
/// itself from its [sizes] so far, under what the reader [choice] says.
ComicLayout comicLayoutOf(
  ComicSource session,
  List<PictureSize?> sizes,
  ComicChoice choice,
) => ComicLayout.resolve(
  ComicLooks.look,
  comicHintsOf(session.info, sizes),
  choice,
);

/// The pages of [session], on the ground a comic is read on.
final class ComicBody extends StatelessWidget {
  /// Shows [session] as [choice] and the look have it read, on [page] (from
  /// 0) and [fraction] of the way down it.
  const new({
    required this.session,
    required this.choice,
    required this.column,
    required this.immersive,
    required this.page,
    required this.fraction,
    required this.onPlace,
    required this.onWidth,
    required this.onTap,
    required this.focusNode,
    required this.readerKey,
    required this.annotating,
    super.key,
  });

  /// The comic.
  final ComicSource session;

  /// What the reader chose for it.
  final ComicChoice choice;

  /// The column a stream is set in unless it has a width of its own.
  final NoteColumn column;

  /// Whether the comic is read in full screen, on black.
  final bool immersive;

  /// The page the view opens on, counted from 0.
  final int page;

  /// How far down [page] the view opens, in a stream.
  final double fraction;

  /// The reader moved.
  final ValueChanged<ComicReadingPlace> onPlace;

  /// The reader set the width of the pages, in a stream.
  final ValueChanged<ComicWidth> onWidth;

  /// The reader tapped where nothing turns the page.
  final VoidCallback onTap;

  /// What holds the keyboard while the comic is read.
  final FocusNode focusNode;

  /// The key of the reading, so the pane can ask it to go to a page.
  final GlobalKey<ComicReadingState> readerKey;

  /// What annotates the comic: the area drawn on its pages, the marks.
  final ComicAnnotating annotating;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: session.sizes,
    builder: (context, sizes, _) {
      final layout = comicLayoutOf(session, sizes, choice);
      return LayoutBuilder(
        builder: (context, box) => ColoredBox(
          color: immersive ? comicBlack : Theme.of(context).colorScheme.surface,
          child: ComicReading(
            key: readerKey,
            session: session,
            layout: layout,
            views: comicViews(
              pageCount: session.pageCount,
              layout: layout,
              // Two pages side by side want a screen that is wider than tall.
              wide: box.maxWidth >= box.maxHeight,
              sizes: sizes,
              doublePages: session.info?.doublePages ?? const {},
            ),
            column: column,
            initialPage: page,
            initialFraction: fraction,
            onPlace: onPlace,
            onWidth: onWidth,
            onTap: onTap,
            focusNode: focusNode,
            annotating: annotating,
          ),
        ),
      );
    },
  );
}
