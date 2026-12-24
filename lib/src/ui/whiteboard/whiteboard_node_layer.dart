/// The cards of a whiteboard, or its groups, laid out at their own size and
/// painted where the view has them (#1609).
///
/// Only the ones in view and a margin around it are built, and a pan inside
/// that margin builds nothing: the same cards are painted elsewhere. What they
/// show is worked out a few at a time, a frame laying out only so much text.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_card.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_preview.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_scene.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_viewport.dart';
import 'package:niman/src/whiteboard/whiteboard_document.dart';

/// Draws one card at the detail asked.
typedef WhiteboardNodeBuilder = Widget Function(
  WhiteboardNode node,
  WhiteboardCardDetail detail,
);

/// The cards or the groups of a scene that are in view.
final class WhiteboardNodeLayer extends StatefulWidget {
  /// The cards of [scene], or its [groups], each drawn by [builder].
  const new({
    required this.scene,
    required this.viewport,
    required this.preview,
    required this.groups,
    required this.builder,
    required this.look,
    this.always = const {},
    this.atOnce = false,
    super.key,
  });

  /// The whiteboard.
  final WhiteboardScene scene;

  /// Where it is looked at.
  final WhiteboardViewport viewport;

  /// Where a gesture has the cards.
  final WhiteboardPreview preview;

  /// Whether to lay out the groups, which the arrows go over, or the cards.
  final bool groups;

  /// Draws a card.
  final WhiteboardNodeBuilder builder;

  /// What a card's drawing depends on besides the card and its detail: while
  /// it is equal, the card is not built again.
  final Object? Function(WhiteboardNode node) look;

  /// The cards built whatever the zoom, and shown whole at once: the one being
  /// written.
  final Set<String> always;

  /// Whether every card is whole in the first frame: for a drawing that has
  /// one frame only.
  final bool atOnce;

  @override
  State<WhiteboardNodeLayer> createState() => _WhiteboardNodeLayerState();
}

typedef _Built = ({WhiteboardCardDetail detail, Object? look, Widget widget});

final class _WhiteboardNodeLayerState extends State<WhiteboardNodeLayer> {
  /// How many cards get their text in one frame, and how many their title.
  static const int _fullsAFrame = 4;
  static const int _titlesAFrame = 24;

  Rect _covered = Rect.zero;
  WhiteboardDistance? _distance;
  Map<WhiteboardNode, _Built> _built = Map.identity();
  final Map<String, WhiteboardCardDetail> _ready = {};
  bool _waiting = false;

  @override
  void initState() {
    super.initState();
    widget.viewport.addListener(_viewed);
    widget.preview.addListener(_previewed);
  }

  @override
  void didUpdateWidget(WhiteboardNodeLayer old) {
    super.didUpdateWidget(old);
    if (old.viewport != widget.viewport) {
      old.viewport.removeListener(_viewed);
      widget.viewport.addListener(_viewed);
    }
    if (old.preview != widget.preview) {
      old.preview.removeListener(_previewed);
      widget.preview.addListener(_previewed);
    }
    if (old.scene != widget.scene) {
      _ready.removeWhere((id, _) => !widget.scene.nodes.containsKey(id));
    }
  }

  @override
  void dispose() {
    widget.viewport.removeListener(_viewed);
    widget.preview.removeListener(_previewed);
    super.dispose();
  }

  void _viewed() {
    final world = widget.viewport.world;
    final same =
        widget.viewport.distance == _distance &&
        _covered.contains(world.topLeft) &&
        _covered.contains(world.bottomRight) &&
        _covered.width < world.width * 3;
    if (!same) setState(() {});
  }

  String? _resizing;

  /// A card resized is laid out again; cards moved are only painted elsewhere.
  void _previewed() {
    final resizing = widget.preview.resizing;
    if (resizing != null || resizing != _resizing) {
      setState(() => _resizing = resizing);
    }
  }

  /// The detail [node] is shown at, given the one the zoom asks for.
  WhiteboardCardDetail _detailOf(
    WhiteboardNode node,
    WhiteboardCardDetail wanted,
  ) {
    if (widget.always.contains(node.id)) return WhiteboardCardDetail.full;
    if (widget.atOnce) return wanted;
    final ready = _ready[node.id] ?? WhiteboardCardDetail.patch;
    // The enum goes from the most to the least.
    return ready.index > wanted.index ? ready : wanted;
  }

  void _raise(List<WhiteboardNode> nodes, WhiteboardCardDetail wanted) {
    if (widget.atOnce || _waiting) return;
    if (wanted == WhiteboardCardDetail.patch) return;
    final behind = [
      for (final node in nodes)
        if ((_ready[node.id] ?? WhiteboardCardDetail.patch).index >
            wanted.index)
          node.id,
    ];
    if (behind.isEmpty) return;
    _waiting = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _waiting = false;
      if (!mounted) return;
      setState(() {
        final untitled = behind.where((id) => !_ready.containsKey(id));
        final titled = behind.where(_ready.containsKey);
        // Titles first, so that every card says what it is.
        if (untitled.isNotEmpty) {
          for (final id in untitled.take(_titlesAFrame).toList()) {
            _ready[id] = WhiteboardCardDetail.title;
          }
        } else {
          for (final id in titled.take(_fullsAFrame).toList()) {
            _ready[id] = WhiteboardCardDetail.full;
          }
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final world = widget.viewport.world;
    _distance = widget.viewport.distance;
    _covered = world.inflate(world.longestSide * 0.25);
    final wanted = switch (_distance!) {
      WhiteboardDistance.near => WhiteboardCardDetail.full,
      WhiteboardDistance.midway => WhiteboardCardDetail.title,
      WhiteboardDistance.far => WhiteboardCardDetail.patch,
    };
    final far = _distance == WhiteboardDistance.far;
    final nodes = [
      // From afar the cards are patches, which a painter draws.
      if (!far && widget.groups) ...widget.scene.groupsIn(_covered),
      if (!far && !widget.groups) ...widget.scene.cardsIn(_covered),
    ];
    for (final id in {...widget.always, ...widget.preview.moving}) {
      final node = widget.scene.nodes[id];
      if (node == null || nodes.contains(node)) continue;
      if (far && !widget.always.contains(id)) continue;
      if (node.isGroup != widget.groups) continue;
      nodes.add(node);
    }
    _raise(nodes, wanted);
    final built = Map<WhiteboardNode, _Built>.identity();
    final repeated = widget.scene.document.duplicateIds;
    final children = <Widget>[];
    for (final node in nodes) {
      final detail = _detailOf(node, wanted);
      final look = widget.look(node);
      var kept = _built[node];
      if (kept == null || kept.detail != detail || kept.look != look) {
        kept = (
          detail: detail,
          look: look,
          widget: KeyedSubtree(
            key: ValueKey(
              repeated.contains(node.id)
                  ? 'placed-${node.id}-${widget.scene.placeOf(node)}'
                  : 'placed-${node.id}',
            ),
            child: widget.builder(node, detail),
          ),
        );
      }
      built[node] = kept;
      children.add(kept.widget);
    }
    _built = built;
    return Flow(
      clipBehavior: Clip.none,
      delegate: _Places(nodes, widget.viewport, widget.preview),
      children: children,
    );
  }
}

/// Puts each card where the view has it.
final class _Places extends FlowDelegate {
  new(this.nodes, this.viewport, this.preview)
    : super(repaint: Listenable.merge([viewport, preview]));

  final List<WhiteboardNode> nodes;
  final WhiteboardViewport viewport;
  final WhiteboardPreview preview;

  @override
  BoxConstraints getConstraintsForChild(int i, BoxConstraints constraints) {
    final size = preview.rectOf(nodes[i]).size;
    // A file may say anything: a card is at least there.
    return BoxConstraints.tightFor(
      width: size.width < 1 ? 1 : size.width,
      height: size.height < 1 ? 1 : size.height,
    );
  }

  @override
  void paintChildren(FlowPaintingContext context) {
    final shown = viewport.world.inflate(24 / viewport.zoom);
    for (var i = 0; i < nodes.length; i++) {
      final box = preview.rectOf(nodes[i]);
      if (!box.overlaps(shown)) continue;
      final at = viewport.toScreen(box.topLeft);
      context.paintChild(
        i,
        transform: Matrix4.identity()
          ..setEntry(0, 0, viewport.zoom)
          ..setEntry(1, 1, viewport.zoom)
          ..setTranslationRaw(at.dx, at.dy, 0),
      );
    }
  }

  @override
  bool shouldRelayout(_Places old) => true;

  @override
  bool shouldRepaint(_Places old) => true;
}
