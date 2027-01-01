/// A book turned a page at a time: the finger that drags the page, the taps on
/// its sides, the wheel and the keys, and the page sliding away.
///
/// The book under it is the read view it always is, moved to where the next
/// page starts ([ReadPages]): what slides away is a picture of the page left,
/// and the new page is already there under it.
library;

import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:niman/src/markdown/render/read_pages.dart';
import 'package:niman/src/ui/comic_paged_view.dart' show comicTurnDuration;
import 'package:niman/src/ui/comic_zoom.dart' show comicTurnDistance;

/// Turns a page, forward or back; false where there is none.
typedef EpubTurn = bool Function({required bool forward});

/// What the book drawn hands a page's hand: a tap on its text, a key that
/// turns the page, and what goes around its text to hear a finger
/// (`MarkdownReadView.pageHand`); with the pages it is turned in, and whether
/// it is the page facing the one that is turned.
typedef EpubPageHand = ({
  ReadPages? pages,
  bool facing,
  VoidCallback tap,
  EpubTurn? turn,
  Widget Function(Widget text)? around,
});

/// The page of a book, answering the hand that turns it.
final class EpubPagedView extends StatefulWidget {
  /// Shows what [builder] draws of the book.
  const new({
    required this.turn,
    required this.pages,
    required this.margin,
    required this.two,
    required this.onTurned,
    required this.onCenterTap,
    required this.builder,
    super.key,
  });

  /// Turns the page of the book drawn.
  final EpubTurn turn;

  /// The pages turned.
  final ReadPages pages;

  /// The room above and below the text.
  final double margin;

  /// Whether two pages are shown, where there is [roomForTwo].
  final bool two;

  /// The reader turned a page.
  final VoidCallback onTurned;

  /// The middle of the page was tapped.
  final VoidCallback onCenterTap;

  /// Draws the book in the hand given.
  final Widget Function(EpubPageHand hand) builder;

  /// The room two pages side by side are shown from: two phones'.
  static const double roomForTwo = 840;

  @override
  State<EpubPagedView> createState() => _EpubPagedViewState();
}

final class _EpubPagedViewState extends State<EpubPagedView>
    with SingleTickerProviderStateMixin {
  final GlobalKey _page = GlobalKey();

  /// How far the page left has slid away, from 0 to 1.
  late final AnimationController _slide = AnimationController(
    vsync: this,
    duration: comicTurnDuration,
  );

  /// The picture of the page left, while it slides away, and which way.
  ui.Image? _leaving;
  bool _forward = true;

  /// Whether what is on screen is drawn: not between a turn and its frame.
  bool _drawn = true;

  /// Counts the pages left, for a slide that ends late to leave the next be.
  int _left = 0;

  double _dragged = 0;
  bool _dragging = false;
  int _pointers = 0;
  Offset _down = Offset.zero;

  /// How far the wheel turned without turning a page yet, and the rest after
  /// a page it turned: a flick of a free wheel is one page.
  double _wheel = 0;
  Timer? _resting;

  /// How far a wheel turns for a page: a notch is more on every platform.
  static const double _wheelTurn = 30;
  static const Duration _wheelRest = Duration(milliseconds: 180);

  /// The speed a drag let go at turns the page with, however short it was.
  static const double _flick = 300;

  @override
  void dispose() {
    _resting?.cancel();
    _slide.dispose();
    _leaving?.dispose();
    super.dispose();
  }

  /// Turns the page and slides the one left away.
  bool _turn({required bool forward}) {
    if (!_leave(forward: forward)) return false;
    widget.onTurned();
    if (_leaving != null) unawaited(_away());
    return true;
  }

  /// Turns the page under a picture of the one left, when there is one to be
  /// taken and the reader has not asked for less motion.
  bool _leave({required bool forward}) {
    final picture = MediaQuery.disableAnimationsOf(context) ? null : _picture();
    if (!widget.turn(forward: forward)) {
      picture?.dispose();
      return false;
    }
    _drawn = false;
    WidgetsBinding.instance.addPostFrameCallback((_) => _drawn = true);
    _slide.value = 0;
    setState(() {
      _left++;
      _leaving?.dispose();
      _leaving = picture;
      _forward = forward;
    });
    return true;
  }

  ui.Image? _picture() {
    final page = _page.currentContext?.findRenderObject();
    if (!_drawn || page is! RenderRepaintBoundary || !page.hasSize) return null;
    var dirty = false;
    assert(() {
      dirty = page.debugNeedsPaint;
      return true;
    }(), 'only a debug build knows');
    return dirty
        ? null
        : page.toImageSync(pixelRatio: MediaQuery.devicePixelRatioOf(context));
  }

  /// Slides the page left out of the way, or — [back] — over the new one again,
  /// which is then taken back.
  Future<void> _away({bool back = false}) async {
    final left = _left;
    await _slide.animateTo(back ? 0 : 1, curve: Curves.easeOut);
    if (!mounted || left != _left) return;
    if (back) widget.pages.takeBack();
    setState(() {
      _leaving?.dispose();
      _leaving = null;
    });
  }

  void _dragStart(DragStartDetails details) {
    _dragged = 0;
    _dragging = false;
  }

  void _dragUpdate(DragUpdateDetails details) {
    // Two fingers are a pinch.
    if (_pointers >= 2) return;
    _dragged += details.delta.dx;
    if (_dragged == 0) return;
    if (!_dragging) {
      _dragging = _leave(forward: _dragged < 0);
      if (!_dragging) return;
    }
    final along = _forward ? -_dragged : _dragged;
    _slide.value = (along / math.max(1, context.size!.width)).clamp(0, 1);
  }

  void _dragEnd([DragEndDetails? details]) {
    if (!_dragging) return;
    _dragging = false;
    final along = _forward ? -_dragged : _dragged;
    final speed = (details?.primaryVelocity ?? 0) * (_forward ? -1 : 1);
    final turned =
        details != null &&
        speed > -_flick &&
        (speed > _flick || along >= comicTurnDistance);
    if (turned) widget.onTurned();
    if (_leaving != null) {
      unawaited(_away(back: !turned));
    } else if (!turned) {
      widget.pages.takeBack();
    }
  }

  /// A trackpad's scroll up or down, which has no wheel's notches.
  void _scrolled(DragEndDetails details) {
    final speed = details.primaryVelocity ?? 0;
    if (_dragged.abs() < comicTurnDistance && speed.abs() < _flick) return;
    _turn(forward: _dragged < 0);
  }

  void _tapped(Offset at) {
    final box = context.findRenderObject()! as RenderBox;
    final across = box.globalToLocal(at).dx / box.size.width;
    if (across >= 1 / 3 && across <= 2 / 3) {
      widget.onCenterTap();
    } else {
      _turn(forward: across > 1 / 3);
    }
  }

  void _signal(PointerSignalEvent event) {
    if (event is! PointerScrollEvent ||
        HardwareKeyboard.instance.isControlPressed) {
      return;
    }
    GestureBinding.instance.pointerSignalResolver.register(event, (_) {
      if (_resting != null) return;
      _wheel += event.scrollDelta.dy + event.scrollDelta.dx;
      if (_wheel.abs() < _wheelTurn) return;
      final forward = _wheel > 0;
      _wheel = 0;
      _resting = Timer(_wheelRest, () => _resting = null);
      _turn(forward: forward);
    });
  }

  /// The drags that turn the page: heard on its text and, around it, on its
  /// margins.
  late final Map<Type, GestureRecognizerFactory> _drags = {
    // Not a mouse, whose drag selects.
    HorizontalDragGestureRecognizer:
        GestureRecognizerFactoryWithHandlers<HorizontalDragGestureRecognizer>(
          () => HorizontalDragGestureRecognizer(
            supportedDevices: const {
              PointerDeviceKind.touch,
              PointerDeviceKind.stylus,
              PointerDeviceKind.invertedStylus,
              PointerDeviceKind.trackpad,
            },
          ),
          (drag) => drag
            ..onStart = _dragStart
            ..onUpdate = _dragUpdate
            ..onEnd = _dragEnd
            ..onCancel = _dragEnd,
        ),
    VerticalDragGestureRecognizer:
        GestureRecognizerFactoryWithHandlers<VerticalDragGestureRecognizer>(
          () => VerticalDragGestureRecognizer(
            supportedDevices: const {PointerDeviceKind.trackpad},
          ),
          (drag) => drag
            ..onStart = _dragStart
            ..onUpdate = ((details) => _dragged += details.delta.dy)
            ..onEnd = _scrolled,
        ),
  };

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => _drawPage(
      context,
      constraints.maxHeight,
      widget.margin,
      two: constraints.maxWidth >= EpubPagedView.roomForTwo && widget.two,
    ),
  );

  /// The book, and with [two] the page after it on its right.
  Widget _pages({required bool two}) {
    final pages = widget.pages;
    final right = pages.right = two
        ? pages.right ?? ReadPages.facing(pages)
        : null;
    right?.openings = pages.openings;
    Widget page(ReadPages turned) => widget.builder((
      pages: turned,
      facing: turned != pages,
      tap: () => _tapped(_down),
      turn: _turn,
      around: (text) => RawGestureDetector(gestures: _drags, child: text),
    ));
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(child: page(pages)),
        if (right != null)
          Expanded(
            child: ValueListenableBuilder(
              valueListenable: right.filled,
              // Laid out while it is blank, to be there when it is not.
              builder: (context, filled, book) => ExcludeSemantics(
                excluding: !filled,
                child: IgnorePointer(
                  ignoring: !filled,
                  child: Opacity(opacity: filled ? 1 : 0, child: book),
                ),
              ),
              child: page(right),
            ),
          ),
      ],
    );
  }

  /// The page, [height] tall, with [margin] above and below its text.
  Widget _drawPage(
    BuildContext context,
    double height,
    double margin, {
    required bool two,
  }) => Listener(
    onPointerDown: (event) {
      _pointers++;
      _down = event.position;
    },
    onPointerUp: (_) => _pointers = math.max(0, _pointers - 1),
    onPointerCancel: (_) => _pointers = math.max(0, _pointers - 1),
    onPointerSignal: _signal,
    child: RawGestureDetector(
      behavior: HitTestBehavior.opaque,
      gestures: {
        TapGestureRecognizer:
            GestureRecognizerFactoryWithHandlers<TapGestureRecognizer>(
              TapGestureRecognizer.new,
              (tap) =>
                  tap.onTapUp = (details) => _tapped(details.globalPosition),
            ),
        ..._drags,
      },
      child: ClipRect(
        child: Stack(
          fit: StackFit.expand,
          children: [
            RepaintBoundary(
              key: _page,
              child: ColoredBox(
                color: Theme.of(context).colorScheme.surface,
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: margin),
                  // A picture is no taller than the page.
                  child: MediaQuery(
                    data: MediaQuery.of(context).copyWith(
                      size: Size(
                        MediaQuery.sizeOf(context).width,
                        math.min(
                          MediaQuery.sizeOf(context).height,
                          2 * math.max(0, height - 2 * margin),
                        ),
                      ),
                    ),
                    child: _pages(two: two),
                  ),
                ),
              ),
            ),
            if (_leaving case final picture?)
              AnimatedBuilder(
                animation: _slide,
                builder: (context, child) => FractionalTranslation(
                  translation: Offset(
                    _forward ? -_slide.value : _slide.value,
                    0,
                  ),
                  child: child,
                ),
                child: IgnorePointer(
                  child: ExcludeSemantics(
                    child: DecoratedBox(
                      decoration: const BoxDecoration(
                        boxShadow: [
                          BoxShadow(color: Color(0x40000000), blurRadius: 8),
                        ],
                      ),
                      child: RawImage(image: picture, fit: BoxFit.fill),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}
