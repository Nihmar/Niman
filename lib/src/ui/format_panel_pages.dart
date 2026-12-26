import 'package:flutter/material.dart';
import 'package:niman/src/ui/format_panel_page_physics.dart';
import 'package:niman/src/ui/format_panel_tab.dart';
import 'package:niman/src/ui/note_format_panel_state.dart';

/// The format panel's sections as pages that a finger turns (#1413).
///
/// A page is narrower than the panel, so the edge of the one beside it is in
/// sight: that is what says there is more. Where the pages are goes to
/// [NoteFormatPanelState.position] frame by frame, which moves the tabs' pill;
/// a tab pressed brings its page by the same movement, and so does the edge
/// of a page: a tap there turns to it, and runs nothing seen by a sliver.
///
/// The strips the system keeps for its own gestures are left to it: a drag
/// from the edge of the screen is Back, and does not move the page under it.
final class FormatPanelPages extends StatefulWidget {
  /// The pages of [state]'s tabs in a panel [width] wide, each built by
  /// [page]. Another width needs another one: key it by the width.
  const new({
    required this.state,
    required this.width,
    required this.page,
    super.key,
  });

  /// The tab on show, and where the pages are.
  final NoteFormatPanelState state;

  /// The panel's width.
  final double width;

  /// Builds a tab's page.
  final Widget Function(FormatPanelTab tab) page;

  /// The space around the pages, and between two of them.
  static const double padding = 12;
  static const double _gap = 8;

  /// What a page leaves of the panel's width: the padding, the gap and the
  /// edge of the next page.
  static const double _rest = 44;

  /// How long a pressed tab takes to bring its page.
  static const Duration turn = Duration(milliseconds: 260);

  @override
  State<FormatPanelPages> createState() => _FormatPanelPagesState();
}

final class _FormatPanelPagesState extends State<FormatPanelPages> {
  late final double _page = widget.width - FormatPanelPages._rest;

  /// From one page's place to the next one's: the pages stand at even steps
  /// from the start of the strip to its end.
  late final double _step = () {
    final count = FormatPanelTab.values.length;
    final strip =
        count * _page +
        (count - 1) * FormatPanelPages._gap +
        2 * FormatPanelPages.padding;
    return (strip - widget.width) / (count - 1);
  }();

  late final ScrollController _controller = ScrollController(
    initialScrollOffset: _tab.index * _step,
  );

  /// The tab the pages are at, or on their way to.
  late FormatPanelTab _tab = widget.state.tab;

  int _fingers = 0;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_moved);
    widget.state.addListener(_selected);
    // The tabs are built by now, and may not be told during the build.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _moved();
    });
  }

  @override
  void dispose() {
    widget.state.removeListener(_selected);
    _controller.dispose();
    super.dispose();
  }

  void _moved() => widget.state.position.value = (_controller.offset / _step)
      .clamp(0, FormatPanelTab.values.length - 1);

  /// A tab was pressed: its page comes.
  void _selected() {
    if (widget.state.tab == _tab) return;
    setState(() => _tab = widget.state.tab);
    _turnTo(_tab);
  }

  void _turnTo(FormatPanelTab tab) {
    final offset = tab.index * _step;
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.jumpTo(offset);
    } else {
      _controller.animateTo(
        offset,
        duration: FormatPanelPages.turn,
        curve: Curves.easeOutCubic,
      );
    }
  }

  /// The pages came to rest: the tab is the one they show. Something other
  /// than a finger may leave them between two — a screen reader scrolls by a
  /// share of the view — and then they go on to the nearest.
  bool _rested(ScrollEndNotification notification) {
    if (notification.metrics.axis != Axis.horizontal) return false;
    final at = notification.metrics.pixels / _step;
    final tab = FormatPanelTab
        .values[at.round().clamp(0, FormatPanelTab.values.length - 1)];
    if (tab != _tab) setState(() => _tab = tab);
    widget.state.select(_tab);
    if ((at - _tab.index).abs() > 0.01 && _fingers == 0) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _fingers == 0) _turnTo(_tab);
      });
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final edges = MediaQuery.systemGestureInsetsOf(context);
    return Listener(
      onPointerDown: (_) => _fingers++,
      onPointerUp: (_) => _fingers--,
      onPointerCancel: (_) => _fingers--,
      child: Stack(
        children: [
          NotificationListener<ScrollEndNotification>(
            onNotification: _rested,
            child: SingleChildScrollView(
              key: const Key('format-panel-pages'),
              controller: _controller,
              scrollDirection: Axis.horizontal,
              physics: FormatPanelPagePhysics(step: _step),
              padding: const EdgeInsets.all(FormatPanelPages.padding),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final tab in FormatPanelTab.values) ...[
                    if (tab.index > 0)
                      const SizedBox(width: FormatPanelPages._gap),
                    SizedBox(width: _page, child: _sheet(tab)),
                  ],
                ],
              ),
            ),
          ),
          if (edges.left > 0) _edge(left: 0, width: edges.left),
          if (edges.right > 0) _edge(right: 0, width: edges.right),
        ],
      ),
    );
  }

  /// The page of [tab]. The ones beside the page on show are seen, not used: a
  /// screen reader gets to them by the tabs.
  Widget _sheet(FormatPanelTab tab) {
    final aside = tab != _tab;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      onTap: aside ? () => widget.state.select(tab) : null,
      child: IgnorePointer(
        ignoring: aside,
        child: ExcludeSemantics(excluding: aside, child: widget.page(tab)),
      ),
    );
  }

  /// A strip that takes the drags starting on it and does nothing with them.
  /// A tap goes through to the tile.
  Widget _edge({required double width, double? left, double? right}) =>
      Positioned(
        left: left,
        right: right,
        top: 0,
        bottom: 0,
        width: width,
        child: GestureDetector(
          behavior: HitTestBehavior.translucent,
          excludeFromSemantics: true,
          onHorizontalDragStart: (_) {},
        ),
      );
}
