/// A comic's progress line (#1420): "Page 12 of 48 · 25%", over a track that
/// is the comic's scrubber, a tap or a drag on it going to that page.
///
/// It takes the shapes of a book's (`EpubProgressShape`): two lines on a
/// phone; on a wider pane the comic's name over the label, and the track
/// across the room the row's buttons leave; and, with the row hidden, a
/// hairline at the bottom whose tap brings the row back. The track fills
/// from the right when the comic is read from right to left, and a tap on
/// it counts from there. A wide line has a tick for each bookmark (#1575),
/// where the track fills to on its page, and a tap near one goes there.
///
/// To a screen reader the line is adjustable (#1440): it says how far in a
/// percentage, and increase and decrease turn forward and back by
/// [ComicProgressLine.adjustStep] pages, through the same jump a drag ends in.
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:niman/src/ui/bookmark_ticks.dart';
import 'package:niman/src/ui/epub_progress_line.dart'
    show EpubProgressLine, EpubProgressShape;
import 'package:niman/src/ui/page_bookmarks.dart';
import 'package:niman/src/ui/strings.dart';

/// The pages in view, counted from 0: one, or the two of a spread.
typedef ComicHere = ({int first, int last});

/// The progress line of a comic.
final class ComicProgressLine extends StatefulWidget {
  /// The line over a comic of [pageCount] pages, following [here].
  const new({
    required this.pageCount,
    required this.here,
    required this.rightToLeft,
    this.onJump,
    this.onScrub,
    this.onControls,
    this.bookmarks,
    this.shape = EpubProgressShape.inline,
    this.heading,
    super.key,
  });

  /// The height of the track a finger is given to scrub on.
  static const double scrubHeight = 20;

  /// The height of the track under the hairline's label.
  static const double hairlineTrack = 2;

  /// How many pages the comic has.
  final int pageCount;

  /// The pages in view, as the reader turns.
  final ValueListenable<ComicHere> here;

  /// Whether the comic is read from right to left, which fills the track
  /// from the right.
  final bool rightToLeft;

  /// Goes to a page (from 0) a tap or a drag on the track chose; null leaves
  /// the track as it is.
  final ValueChanged<int>? onJump;

  /// Hears a drag along the track begin (true) and end (false), so that what
  /// holds the line shown keeps it so until the finger lets go (#1437).
  final ValueChanged<bool>? onScrub;

  /// Shows the controls, which a tap on the hairline does; null leaves it
  /// inert.
  final VoidCallback? onControls;

  /// The comic's bookmarks, ticks on a wide line's track; null for none.
  final PageBookmarks? bookmarks;

  /// How the line is laid out.
  final EpubProgressShape shape;

  /// The comic's name, over the label in the [EpubProgressShape.inline]
  /// shape; the other shapes leave it to the app bar.
  final String? heading;

  /// The most pages a comic has for an increase or a decrease to turn one.
  static const int pageStepPages = 50;

  /// How many pages an increase or a decrease of a screen reader turns in a
  /// comic of [pageCount] pages: one, as a reader of a comic turns them —
  /// until the comic is a long strip, where one page at a time would take
  /// hundreds of gestures to cross it, and a tenth of it is turned instead.
  static int adjustStep(int pageCount) =>
      pageCount <= pageStepPages ? 1 : pageCount ~/ 10;

  /// What the line says for [here] in a comic of [pageCount] pages.
  static String label(ComicHere here, int pageCount) {
    final percent = percentOf(here.last, pageCount);
    return here.first == here.last
        ? AppStrings.comicPageOf(here.first + 1, pageCount, percent)
        : AppStrings.comicPagesOf(
            here.first + 1,
            here.last + 1,
            pageCount,
            percent,
          );
  }

  /// How far the reader is, as a whole percentage: the last page in view
  /// over all of them, so that 100 is the last page.
  static int percentOf(int last, int pageCount) =>
      pageCount <= 0 ? 0 : ((last + 1) / pageCount * 100).round().clamp(0, 100);

  /// The page (from 0) a point [dx] along a track [width] wide stands for.
  static int pageAt(
    double dx,
    double width,
    int pageCount, {
    required bool rightToLeft,
  }) {
    if (pageCount <= 1 || width <= 0) return 0;
    final along = (dx / width).clamp(0, 1).toDouble();
    return ((rightToLeft ? 1 - along : along) * (pageCount - 1)).round();
  }

  @override
  State<ComicProgressLine> createState() => _ComicProgressLineState();
}

final class _ComicProgressLineState extends State<ComicProgressLine> {
  /// The page the finger is over while it drags along the track, which is
  /// what the line shows until it lets go.
  int? _scrubbing;

  /// A screen reader's increase or decrease: the pages in view moved by a
  /// step, to the page a drag there would end on. Forward is toward the
  /// comic's end, whichever way it is read.
  int _stepFrom(ComicHere here, int direction) {
    final step = ComicProgressLine.adjustStep(widget.pageCount);
    final from = direction > 0 ? here.last : here.first;
    return (from + direction * step).clamp(0, widget.pageCount - 1);
  }

  void _adjust(int direction) {
    if (widget.pageCount <= 0) return;
    widget.onJump?.call(_stepFrom(widget.here.value, direction));
  }

  void _scrub(double dx, double width) {
    if (_scrubbing == null) widget.onScrub?.call(true);
    setState(
      () => _scrubbing = ComicProgressLine.pageAt(
        dx,
        width,
        widget.pageCount,
        rightToLeft: widget.rightToLeft,
      ),
    );
  }

  /// The bookmarks along the track.
  List<BookmarkTick> get _bookmarkTicks {
    final count = widget.pageCount;
    return [
      for (final (index, page)
          in (widget.bookmarks?.rowPages ?? const []).indexed)
        if (count > 0)
          (
            at: widget.rightToLeft ? 1 - page / count : page / count,
            index: index,
          ),
    ];
  }

  void _release() {
    final page = _scrubbing;
    setState(() => _scrubbing = null);
    widget.onScrub?.call(false);
    if (page != null) widget.onJump?.call(page);
  }

  void _cancel() {
    setState(() => _scrubbing = null);
    widget.onScrub?.call(false);
  }

  @override
  void dispose() {
    // A line that goes in the middle of a drag ends it: nothing else will,
    // and not while the tree is being torn down.
    final onScrub = widget.onScrub;
    if (_scrubbing != null && onScrub != null) {
      scheduleMicrotask(() => onScrub(false));
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([widget.here, widget.bookmarks]),
    builder: (context, _) {
      final here = widget.here.value;
      final shown = _scrubbing == null
          ? here
          : (first: _scrubbing!, last: _scrubbing!);
      final text = ComicProgressLine.label(shown, widget.pageCount);
      final fill = widget.pageCount <= 0
          ? 0.0
          : (shown.last + 1) / widget.pageCount;
      final hairline = widget.shape == EpubProgressShape.hairline;
      final onTap = hairline ? widget.onControls : null;
      final adjustable = widget.onJump != null && widget.pageCount > 0;
      String percentAt(int direction) {
        final page = _stepFrom(shown, direction);
        return '${ComicProgressLine.percentOf(page, widget.pageCount)}%';
      }

      final line = Semantics(
        container: true,
        label: text,
        hint: hairline
            ? AppStrings.epubShowControlsHint
            : AppStrings.comicProgressHint,
        value: adjustable
            ? '${ComicProgressLine.percentOf(shown.last, widget.pageCount)}%'
            : null,
        increasedValue: adjustable ? percentAt(1) : null,
        decreasedValue: adjustable ? percentAt(-1) : null,
        onIncrease: adjustable ? () => _adjust(1) : null,
        onDecrease: adjustable ? () => _adjust(-1) : null,
        excludeSemantics: true,
        onTap: onTap,
        child: switch (widget.shape) {
          EpubProgressShape.compact => _compact(context, text, fill),
          EpubProgressShape.inline => _inline(context, text, fill),
          EpubProgressShape.hairline => InkWell(
            key: const Key('comic-progress'),
            onTap: onTap,
            child: _hairline(context, text, fill),
          ),
        },
      );
      if (hairline) return line;
      return KeyedSubtree(key: const Key('comic-progress'), child: line);
    },
  );

  Widget _compact(BuildContext context, String text, double fill) => SizedBox(
    height: kMinInteractiveDimension,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: _text(context, text),
          ),
          const SizedBox(height: 2),
          _scrubber(fill),
        ],
      ),
    ),
  );

  Widget _inline(BuildContext context, String text, double fill) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: LayoutBuilder(
        builder: (context, box) => Row(
          children: [
            SizedBox(
              width: EpubProgressLine.headingWidthIn(box.maxWidth),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (widget.heading case final heading?)
                    Text(
                      heading,
                      key: const Key('comic-progress-heading'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                  _text(
                    context,
                    text,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 24),
            Expanded(
              child: BookmarkTicks(
                ticks: _bookmarkTicks,
                onOpen: (index) => widget.bookmarks?.open(index),
                child: _scrubber(fill),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _hairline(BuildContext context, String text, double fill) {
    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 2),
          child: Center(
            child: _text(
              context,
              text,
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ),
        _track(context, fill, height: ComicProgressLine.hairlineTrack),
      ],
    );
  }

  Widget _text(BuildContext context, String text, {TextStyle? style}) {
    final theme = Theme.of(context);
    return Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style:
          style ??
          theme.textTheme.labelMedium?.copyWith(
            color: theme.colorScheme.onSurface,
          ),
    );
  }

  /// The track with a finger's height around it: a tap on it goes to the page
  /// it stands for, and a drag along it shows the pages as it passes them.
  Widget _scrubber(double fill) => LayoutBuilder(
    builder: (context, box) => GestureDetector(
      key: const Key('comic-scrubber'),
      behavior: HitTestBehavior.opaque,
      onTapUp: widget.onJump == null
          ? null
          : (details) => widget.onJump?.call(
              ComicProgressLine.pageAt(
                details.localPosition.dx,
                box.maxWidth,
                widget.pageCount,
                rightToLeft: widget.rightToLeft,
              ),
            ),
      onHorizontalDragStart: widget.onJump == null
          ? null
          : (details) => _scrub(details.localPosition.dx, box.maxWidth),
      onHorizontalDragUpdate: widget.onJump == null
          ? null
          : (details) => _scrub(details.localPosition.dx, box.maxWidth),
      onHorizontalDragEnd: widget.onJump == null ? null : (_) => _release(),
      onHorizontalDragCancel: widget.onJump == null ? null : _cancel,
      child: SizedBox(
        height: ComicProgressLine.scrubHeight,
        child: Center(child: _track(context, fill)),
      ),
    ),
  );

  Widget _track(BuildContext context, double fill, {double height = 4}) {
    final colors = Theme.of(context).colorScheme;
    return ClipRRect(
      borderRadius: BorderRadius.circular(2),
      child: SizedBox(
        key: const Key('comic-progress-track'),
        height: height,
        width: double.infinity,
        child: LayoutBuilder(
          builder: (context, box) => Stack(
            children: [
              Positioned.fill(
                child: ColoredBox(color: colors.surfaceContainerHighest),
              ),
              Positioned(
                key: const Key('comic-progress-fill'),
                left: widget.rightToLeft ? null : 0,
                right: widget.rightToLeft ? 0 : null,
                top: 0,
                bottom: 0,
                width: box.maxWidth * fill.clamp(0, 1),
                child: ColoredBox(color: colors.primary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
