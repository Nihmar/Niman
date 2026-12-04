/// A comic read a view at a time (#1420): its pages turned along an axis, in
/// the comic's direction, each view zoomable.
///
/// One entry of the page view per view of the comic (`comicViews`): a page, or
/// two as an open book shows them. The views change as the pages' sizes
/// arrive, and the page being read is kept across the change. The views
/// around the one on screen are decoded ahead: two forward, one back.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:niman/src/comic/comic_session.dart';
import 'package:niman/src/comic/comic_spreads.dart';
import 'package:niman/src/comic/comic_view.dart';
import 'package:niman/src/ui/comic_areas.dart';
import 'package:niman/src/ui/comic_picture.dart';
import 'package:niman/src/ui/comic_view_pictures.dart';
import 'package:niman/src/ui/comic_zoom.dart';

/// How long a turn by tap or key takes.
const Duration comicTurnDuration = Duration(milliseconds: 220);

/// The pages of [session] in [views], turned one view at a time.
final class ComicPagedView extends StatefulWidget {
  /// Shows [views] of [session], on the view that has the page
  /// [initialPage] (from 0).
  const new({
    required this.session,
    required this.views,
    required this.initialPage,
    required this.horizontal,
    required this.rightToLeft,
    required this.onView,
    required this.onCenterTap,
    required this.areas,
    required this.layer,
    super.key,
  });

  /// The comic.
  final ComicSession session;

  /// What is shown, in reading order.
  final List<ComicView> views;

  /// The page the view opens on, counted from 0.
  final int initialPage;

  /// Whether the pages turn sideways rather than up and down.
  final bool horizontal;

  /// Whether the comic is read from right to left: sideways, the first view
  /// is on the right, and a pair is mirrored.
  final bool rightToLeft;

  /// The view on screen changed, by a turn or a jump.
  final ValueChanged<ComicView> onView;

  /// The middle third of the view was tapped.
  final VoidCallback onCenterTap;

  /// The area drawn on a page, which a tap elsewhere puts away and a new
  /// view leaves behind (#1420).
  final ComicAreas areas;

  /// What is drawn over each page: its marks and the area.
  final ComicLayerBuilder layer;

  @override
  State<ComicPagedView> createState() => ComicPagedViewState();
}

/// The state of the paged view: what the pane asks of it, and a test.
final class ComicPagedViewState extends State<ComicPagedView> {
  late PageController _controller;
  late int _index;
  int _generation = 0;
  bool _zoomed = false;
  int _pointers = 0;
  Size? _box;
  double _ratio = 1;

  /// The view on screen, as an index of the views.
  int get index => _index;

  /// The view on screen.
  ComicView get view => widget.views[_index];

  /// Whether the pages turn the way the sides of the screen are tapped: a
  /// turn sideways to the left is a turn forward when read right to left.
  bool get _leftIsForward => widget.horizontal && widget.rightToLeft;

  @override
  void initState() {
    super.initState();
    _index = comicViewOf(widget.views, widget.initialPage) ?? 0;
    _controller = PageController(initialPage: _index);
    _prefetchAfterFrame();
  }

  @override
  void didUpdateWidget(ComicPagedView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (listEquals(oldWidget.views, widget.views)) return;
    // The views moved under the reader — a wide page found later splits a
    // pair — so the page being read is the thing to keep.
    final page = oldWidget.views.isEmpty
        ? widget.initialPage
        : oldWidget.views[_index.clamp(0, oldWidget.views.length - 1)].first;
    final index = comicViewOf(widget.views, page) ?? 0;
    if (index != _index) {
      _index = index;
      final old = _controller;
      _controller = PageController(initialPage: index);
      _generation++;
      WidgetsBinding.instance.addPostFrameCallback((_) => old.dispose());
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // What the view shows may have changed with the views, though the
      // page did not: the pane says so on its line.
      if (mounted && _index < widget.views.length) {
        widget.onView(widget.views[_index]);
      }
    });
    _prefetchAfterFrame();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Turns [by] views forward in reading order, or back when negative;
  /// false when there is nowhere to turn to.
  bool turn(int by) {
    final target = (_index + by).clamp(0, widget.views.length - 1);
    return goTo(target);
  }

  /// Goes to the view at [target], animated; false when it is the view on
  /// screen.
  bool goTo(int target) {
    if (target == _index || !_controller.hasClients) return false;
    _controller.animateToPage(
      target,
      duration: comicTurnDuration,
      curve: Curves.easeOut,
    );
    return true;
  }

  /// Shows the view that has the page [page] (from 0), without animating.
  void showPage(int page) {
    final target = comicViewOf(widget.views, page);
    if (target == null || target == _index || !_controller.hasClients) return;
    _controller.jumpToPage(target);
  }

  void _onPageChanged(int index) {
    if (index >= widget.views.length) return;
    setState(() {
      _index = index;
      _zoomed = false;
    });
    widget.areas.clear();
    widget.onView(widget.views[index]);
    _prefetch();
  }

  void _pointer({required bool down}) {
    final before = _pointers;
    _pointers = math.max(0, _pointers + (down ? 1 : -1));
    // Two fingers are a pinch: the pages do not turn under them.
    if ((before >= 2) != (_pointers >= 2)) setState(() {});
  }

  void _onTap(Offset position, Size size) {
    // A tap away from the area drawn only drops it.
    if (widget.areas.clear()) return;
    final at = widget.horizontal
        ? position.dx / size.width
        : position.dy / size.height;
    if (at >= 1 / 3 && at <= 2 / 3) {
      widget.onCenterTap();
    } else {
      final start = at < 1 / 3;
      turn(start == _leftIsForward ? 1 : -1);
    }
  }

  void _onOverscroll(Offset over) {
    final past = widget.horizontal ? over.dx : over.dy;
    if (past.abs() < comicTurnDistance) return;
    // The finger went right or down: the way back, or to the left.
    final towardStart = past > 0;
    turn(towardStart == _leftIsForward ? 1 : -1);
  }

  /// The box a page of [view] is drawn in, inside a box of [box].
  Size _pageBox(ComicView view, Size box) =>
      view.isPair ? Size(box.width / 2, box.height) : box;

  void _prefetchAfterFrame() =>
      WidgetsBinding.instance.addPostFrameCallback((_) => _prefetch());

  void _prefetch() {
    final box = _box;
    if (!mounted || box == null) return;
    for (final at in [_index - 1, _index + 1, _index + 2]) {
      if (at < 0 || at >= widget.views.length) continue;
      final next = widget.views[at];
      for (final page in next.pages) {
        unawaited(
          precacheImage(
            comicPageImage(widget.session, page, _pageBox(next, box), _ratio),
            context,
            // A page that cannot be read says so when it is shown.
            onError: (error, stack) {},
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    _ratio = MediaQuery.devicePixelRatioOf(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final first = _box == null;
        _box = constraints.biggest;
        if (first) _prefetchAfterFrame();
        return Listener(
          behavior: HitTestBehavior.translucent,
          onPointerDown: (_) => _pointer(down: true),
          onPointerUp: (_) => _pointer(down: false),
          onPointerCancel: (_) => _pointer(down: false),
          child: ScrollConfiguration(
            behavior: ScrollConfiguration.of(context).copyWith(
              // A finger, a pen or a trackpad drags the pages. A mouse does
              // not: its drag draws an area (#1420), and it turns them by
              // the wheel, the keys, a click on a side and the scrubber. No
              // scrollbar runs beside them.
              dragDevices: const {
                PointerDeviceKind.touch,
                PointerDeviceKind.stylus,
                PointerDeviceKind.invertedStylus,
                PointerDeviceKind.trackpad,
                PointerDeviceKind.unknown,
              },
              scrollbars: false,
            ),
            child: PageView.builder(
              key: ValueKey(_generation),
              controller: _controller,
              scrollDirection: widget.horizontal
                  ? Axis.horizontal
                  : Axis.vertical,
              reverse: widget.horizontal && widget.rightToLeft,
              // A zoomed page is dragged, not turned: the zoom hands the turn
              // over by itself at the page's edge.
              physics: _zoomed || _pointers >= 2
                  ? const NeverScrollableScrollPhysics()
                  : const PageScrollPhysics(),
              itemCount: widget.views.length,
              onPageChanged: _onPageChanged,
              itemBuilder: (context, at) => ComicZoom(
                key: ValueKey((_generation, at)),
                active: at == _index,
                onZoomed: (zoomed) => setState(() => _zoomed = zoomed),
                onTap: _onTap,
                onTurn: turn,
                onOverscroll: _onOverscroll,
                builder: (context, scale) => ComicViewPictures(
                  session: widget.session,
                  view: widget.views[at],
                  rightToLeft: widget.rightToLeft,
                  scale: scale,
                  layer: widget.layer,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
