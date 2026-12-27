/// A book's progress line (#1275): how far into the chapter, how far into
/// the book, or the reading time left, a tap moving to the next view.
///
/// One button, labelled with what it shows and, as its hint, what a tap
/// shows next, so TalkBack and a keyboard reach it as any other. On a
/// phone it fills the room the book's row leaves between its buttons, its
/// label over a thin track; on a tablet and a desktop it is the row's first
/// two zones — the book's name over the label, then the track across the
/// room the buttons leave — and a pointer resting on it shows the three
/// measures at once. While the row is hidden it is a hairline at the
/// bottom of the book, and a tap on it brings the row back.
///
/// The track is a scrubber: a drag along it goes through the chapter — or
/// the book, in the book's view — the text following the finger. The
/// chapter is the one the drag started in, so its end is never the next
/// one's start. A tap stays what it was, the next view or the controls: a
/// tap that lost the reader's place would be too easy to make. But a wide
/// line has a tick for each bookmark (#1575), and a tap near one goes there.
///
/// To a screen reader the line is adjustable (#1440), as the track is
/// scrubbable to a finger: it says how far in a percentage, and increase and
/// decrease go forward and back by [EpubProgressLine.adjustStep] of what the
/// track covers, by the way a drag goes.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:niman/src/epub/epub_document.dart';
import 'package:niman/src/epub/epub_looks.dart';
import 'package:niman/src/epub/epub_progress.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/markdown/render/scroll_anchor.dart';
import 'package:niman/src/ui/bookmark_ticks.dart';
import 'package:niman/src/ui/epub_bookmarks.dart';
import 'package:niman/src/ui/strings.dart';

/// Where the reader is, as the line shows it: the chapter's title and the
/// measures, and the contents entry it is under, by its index (-1 before the
/// first).
typedef EpubProgressHere = ({String title, EpubProgressAt at, int entry});

/// Where the reader of [document] is, its [progress] measured with the
/// top of the view at [top], or at the book's end when [atEnd].
EpubProgressHere epubProgressHere(
  EpubDocument document,
  EpubProgress progress,
  ScrollAnchor? top, {
  bool atEnd = false,
}) {
  final line = atEnd ? progress.counts.lines : top?.line ?? 0;
  final at = atEnd ? progress.at(line) : progress.at(line, top?.fraction ?? 0);
  final entry = document.entryAt(line);
  return (
    title: entry == -1
        ? AppStrings.convertChapterName.replaceAll('{n}', '${at.chapter}')
        : document.contents[entry].title,
    at: at,
    entry: entry,
  );
}

/// Whether a view that [scroll]s can go no further: the book's end.
bool epubScrolledToEnd(ScrollController scroll) =>
    scroll.hasClients &&
    scroll.position.maxScrollExtent > 0 &&
    scroll.position.extentAfter == 0;

/// Keeps [view] as what the books' progress line shows in [session]'s
/// library, the rest of their look as it was.
Future<void> keepEpubProgressView(
  LibrarySession session,
  EpubProgressView view,
) async {
  final look = await session.librarySettings.epubLook;
  await session.librarySettings.setEpubLook(look.copyWith(progress: view));
}

/// Shows [view] on every open book at once, before it is kept.
void showEpubProgressView(EpubProgressView view) =>
    EpubLooks.preview(EpubLooks.look.copyWith(progress: view));

/// A book's or a comic's progress line in [shape], naming the book with
/// [heading] where the shape has room for it: what a row asks the pane for.
typedef EpubProgressBuilder = Widget Function({
  required EpubProgressShape shape,
  String? heading,
});

/// How the progress line is laid out.
enum EpubProgressShape {
  /// Two lines, the label over the track, as high as the row it sits in: a
  /// phone's.
  compact,

  /// One row across a tablet's or a desktop's pane: the book's name over
  /// the label, then the track taking the room left, the three dots at its
  /// end.
  inline,

  /// The book's row hidden: a small centred label over a thin track, as
  /// high as little as it can be. A tap shows the controls, not the next
  /// view.
  hairline,
}

/// A place in the book a drag on the track goes to: a line, and how far
/// into it.
typedef EpubProgressPlace = ({int line, double fraction});

/// The progress line of a book.
final class EpubProgressLine extends StatefulWidget {
  /// The line over [progress], following [here].
  const new({
    required this.progress,
    required this.here,
    required this.view,
    this.onView,
    this.onControls,
    this.onSeek,
    this.onScrub,
    this.bookmarks,
    this.shape = EpubProgressShape.inline,
    this.heading,
    super.key,
  });

  /// The book's progress, for the ticks of its chapters.
  final EpubProgress progress;

  /// Where the reader is, as the book scrolls.
  final ValueListenable<EpubProgressHere> here;

  /// What the line shows.
  final EpubProgressView view;

  /// Moves to another view; null leaves the line as it is.
  final ValueChanged<EpubProgressView>? onView;

  /// Shows the controls, which a tap on the hairline does; null leaves it
  /// inert. The other shapes move to another view instead.
  final VoidCallback? onControls;

  /// Goes to a place a drag along the track chose; null leaves the track
  /// as it is.
  final ValueChanged<EpubProgressPlace>? onSeek;

  /// Hears a drag along the track begin (true) and end (false), so that what
  /// holds the line shown keeps it so until the finger lets go (#1437).
  final ValueChanged<bool>? onScrub;

  /// The book's bookmarks, ticks on a wide line's track; null for none.
  final EpubBookmarks? bookmarks;

  /// How the line is laid out.
  final EpubProgressShape shape;

  /// The book's name, over the label in the [EpubProgressShape.inline]
  /// shape; the other shapes leave it to the app bar.
  final String? heading;

  /// The height of the compact line, a thumb's.
  static const double height = kMinInteractiveDimension;

  /// The height of the track under the hairline's label.
  static const double hairlineTrack = 2;

  /// The most the name and the label take of a wide row: the track has the
  /// rest.
  static const double headingWidth = 260;

  /// The width the name and the label take of a wide line [width] across:
  /// [headingWidth], or two fifths of a narrower one, so the track never
  /// shrinks to nothing.
  static double headingWidthIn(double width) =>
      math.min(headingWidth, width * 2 / 5);

  /// The height of the track a finger is given to scrub on, in the row.
  static const double scrubHeight = 20;

  /// How far along the track an increase or a decrease of a screen reader
  /// goes: a tenth.
  static const double adjustStep = 0.1;

  /// What [view] says at [here].
  static String label(EpubProgressHere here, EpubProgressView view) {
    final at = here.at;
    return switch (view) {
      EpubProgressView.chapter => '${here.title}${_chapterPercent(at)}',
      EpubProgressView.book => AppStrings.epubProgressBook(
        _percent(at.inBook),
        at.chapter,
        at.chapters,
      ),
      EpubProgressView.time => AppStrings.epubProgressTime(
        _time(at.chapterMinutes),
        _time(at.bookMinutes),
      ),
    };
  }

  /// How far into the chapter, after its title: what the line never
  /// shortens.
  static String _chapterPercent(EpubProgressAt at) =>
      ' · ${_percent(at.inChapter)}%';

  /// A fraction as a whole percentage, 100 only at the very end.
  static int _percent(double fraction) =>
      (fraction * 100).floor().clamp(0, 100);

  static String _time(int minutes) =>
      AppStrings.readingTimeValue(minutes ~/ 60, minutes % 60);

  /// What a tap shows next.
  static String _hint(EpubProgressView view) => switch (view.next) {
    EpubProgressView.chapter => AppStrings.epubProgressShowChapter,
    EpubProgressView.book => AppStrings.epubProgressShowBook,
    EpubProgressView.time => AppStrings.epubProgressShowTime,
  };

  @override
  State<EpubProgressLine> createState() => _EpubProgressLineState();
}

final class _EpubProgressLineState extends State<EpubProgressLine> {
  /// How far along the track the finger is while it drags, which is what
  /// the track fills to until it lets go.
  double? _scrubbing;

  /// The chapter (from 1) the drag started in.
  int _chapter = 1;

  EpubProgress get progress => widget.progress;
  EpubProgressView get view => widget.view;
  EpubProgressShape get shape => widget.shape;

  /// The place [along] the track stands for: into the drag's chapter, or
  /// into the book in the book's view.
  EpubProgressPlace _placeAt(double along) => view == EpubProgressView.book
      ? progress.placeInBook(along)
      : progress.placeInChapter(_chapter, along);

  void _start(double dx, double width) {
    _chapter = widget.here.value.at.chapter;
    widget.onScrub?.call(true);
    _scrub(dx, width);
  }

  void _scrub(double dx, double width) {
    final along = width <= 0 ? 0.0 : (dx / width).clamp(0.0, 1.0);
    setState(() => _scrubbing = along);
    widget.onSeek?.call(_placeAt(along));
  }

  /// A screen reader's increase or decrease: a step along the track from
  /// where the reader is, to the place a drag there would go to.
  void _adjust(int direction) {
    final at = widget.here.value.at;
    _chapter = at.chapter;
    final along = (_along(at) + direction * EpubProgressLine.adjustStep).clamp(
      0.0,
      1.0,
    );
    widget.onSeek?.call(_placeAt(along));
  }

  /// How far along the track the reader is.
  double _along(EpubProgressAt at) =>
      view == EpubProgressView.book ? at.inBook : at.inChapter;

  /// The bookmarks on what the track covers: the book, or the chapter read.
  List<BookmarkTick> _bookmarkTicks(EpubProgressHere here) {
    final chapter = _scrubbing == null ? here.at.chapter : _chapter;
    return [
      for (final (index, line)
          in (widget.bookmarks?.rowLines ?? const []).indexed)
        if (progress.at(line) case final at
            when view == EpubProgressView.book || at.chapter == chapter)
          (at: _along(at).clamp(0.0, 1.0), index: index),
    ];
  }

  void _release() {
    setState(() => _scrubbing = null);
    widget.onScrub?.call(false);
  }

  @override
  void dispose() {
    // A line that goes in the middle of a drag ends it: nothing else will.
    if (_scrubbing != null) widget.onScrub?.call(false);
    super.dispose();
  }

  /// [child] taking a drag along it as a drag along the track, its width
  /// the track's.
  Widget _scrubbable(Widget child) {
    if (widget.onSeek == null) return child;
    return LayoutBuilder(
      builder: (context, box) => GestureDetector(
        key: const Key('epub-progress-scrubber'),
        behavior: HitTestBehavior.opaque,
        onHorizontalDragStart: (details) =>
            _start(details.localPosition.dx, box.maxWidth),
        onHorizontalDragUpdate: (details) =>
            _scrub(details.localPosition.dx, box.maxWidth),
        onHorizontalDragEnd: (_) => _release(),
        onHorizontalDragCancel: _release,
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([widget.here, widget.bookmarks]),
    builder: (context, _) {
      final here = widget.here.value;
      final text = EpubProgressLine.label(here, view);
      final at = here.at;
      final fill = _scrubbing ?? _along(at);
      final ticks = view == EpubProgressView.book
          ? progress.chapterTicks
          : const <double>[];
      final hairline = shape == EpubProgressShape.hairline;
      final onView = widget.onView;
      final onTap = hairline
          ? widget.onControls
          : onView == null
          ? null
          : () => onView(view.next);
      final adjustable = widget.onSeek != null;
      String percentAt(int direction) {
        final along = _along(at) + direction * EpubProgressLine.adjustStep;
        return '${EpubProgressLine._percent(along)}%';
      }

      final line = Semantics(
        container: true,
        button: true,
        label: text,
        hint: hairline
            ? AppStrings.epubShowControlsHint
            : EpubProgressLine._hint(view),
        value: adjustable ? percentAt(0) : null,
        increasedValue: adjustable ? percentAt(1) : null,
        decreasedValue: adjustable ? percentAt(-1) : null,
        onIncrease: adjustable ? () => _adjust(1) : null,
        onDecrease: adjustable ? () => _adjust(-1) : null,
        excludeSemantics: true,
        onTap: onTap,
        child: InkWell(
          key: const Key('epub-progress'),
          borderRadius: hairline ? null : BorderRadius.circular(8),
          onTap: onTap,
          child: switch (shape) {
            EpubProgressShape.compact => _compact(context, here, fill, ticks),
            EpubProgressShape.inline => _inline(context, here, fill, ticks),
            EpubProgressShape.hairline => _hairline(context, here, fill, ticks),
          },
        ),
      );
      // The hairline is the way back to the controls: no tooltip over it.
      if (hairline) return line;
      return Tooltip(
        message: [
          for (final view in EpubProgressView.values)
            EpubProgressLine.label(here, view),
        ].join('\n'),
        excludeFromSemantics: true,
        child: line,
      );
    },
  );

  Widget _compact(
    BuildContext context,
    EpubProgressHere here,
    double fill,
    List<double> ticks,
  ) => SizedBox(
    height: EpubProgressLine.height,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            children: [
              Expanded(child: _text(context, here)),
              const SizedBox(width: 8),
              _dots(context),
            ],
          ),
          const SizedBox(height: 2),
          _scrubber(context, fill, ticks),
        ],
      ),
    ),
  );

  Widget _hairline(
    BuildContext context,
    EpubProgressHere here,
    double fill,
    List<double> ticks,
  ) => _scrubbable(
    Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 2),
          child: Center(
            child: _text(
              context,
              here,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ),
        _track(context, fill, ticks, height: EpubProgressLine.hairlineTrack),
      ],
    ),
  );

  Widget _inline(
    BuildContext context,
    EpubProgressHere here,
    double fill,
    List<double> ticks,
  ) {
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
                      key: const Key('epub-progress-heading'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                  _text(
                    context,
                    here,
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
                ticks: _bookmarkTicks(here),
                onOpen: (index) => widget.bookmarks?.open(index),
                child: _scrubber(context, fill, ticks),
              ),
            ),
            const SizedBox(width: 12),
            _dots(context),
          ],
        ),
      ),
    );
  }

  /// What [view] says at [here], on one line. In the chapter's view the
  /// title gives way to the room and the percentage does not: two texts.
  Widget _text(
    BuildContext context,
    EpubProgressHere here, {
    TextStyle? style,
  }) {
    final theme = Theme.of(context);
    style ??= theme.textTheme.labelMedium?.copyWith(
      color: theme.colorScheme.onSurface,
    );
    if (view != EpubProgressView.chapter) {
      return Text(
        EpubProgressLine.label(here, view),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: style,
      );
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: Text(
            here.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: style,
          ),
        ),
        Text(
          EpubProgressLine._chapterPercent(here.at),
          maxLines: 1,
          softWrap: false,
          style: style,
        ),
      ],
    );
  }

  /// The three views, the one shown filled.
  Widget _dots(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final each in EpubProgressView.values)
          Container(
            width: 6,
            height: 6,
            margin: const EdgeInsets.symmetric(horizontal: 2),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: each == view ? colors.primary : colors.outlineVariant,
            ),
          ),
      ],
    );
  }

  /// The track with a finger's height around it, in the row: a drag along
  /// it goes through the text as it passes.
  Widget _scrubber(BuildContext context, double fill, List<double> ticks) =>
      _scrubbable(
        SizedBox(
          height: EpubProgressLine.scrubHeight,
          child: Center(child: _track(context, fill, ticks)),
        ),
      );

  /// How far, a tick at every chapter's start on the book's.
  Widget _track(
    BuildContext context,
    double fill,
    List<double> ticks, {
    double height = 4,
  }) {
    final colors = Theme.of(context).colorScheme;
    return ClipRRect(
      borderRadius: BorderRadius.circular(2),
      child: SizedBox(
        height: height,
        child: LayoutBuilder(
          builder: (context, box) => Stack(
            children: [
              Positioned.fill(
                child: ColoredBox(color: colors.surfaceContainerHighest),
              ),
              Positioned(
                left: 0,
                top: 0,
                bottom: 0,
                width: box.maxWidth * fill.clamp(0, 1),
                child: ColoredBox(color: colors.primary),
              ),
              for (final tick in ticks)
                Positioned(
                  left: box.maxWidth * tick,
                  top: 0,
                  bottom: 0,
                  width: 1,
                  child: ColoredBox(color: colors.surface),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
