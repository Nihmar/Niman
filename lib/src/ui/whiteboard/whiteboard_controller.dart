/// One open whiteboard, without its widget (#1609, #1610): the file's cards,
/// where they are looked at, what is selected and what a press, a tap or a
/// gesture does to them.
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_arrow_shape.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_commands.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_gestures.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_handles.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_labels.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_preview.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_scene.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_selection.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_session.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_viewport.dart';
import 'package:niman/src/whiteboard/whiteboard_document.dart';

/// The state of one surface; it tells when the cards change.
final class WhiteboardController extends ChangeNotifier
    implements WhiteboardGestureHost {
  /// The surface of [session], looked at through [viewport]. A second tap on a
  /// card or an arrow asks [onActivate], two on nothing [onAddText].
  new({
    required this.session,
    required this.viewport,
    required this.onActivate,
    required this.onAddText,
  }) {
    session.addListener(_read);
    _read();
  }

  /// The open file.
  final WhiteboardSession session;

  /// Where the surface is looked at.
  final WhiteboardViewport viewport;

  /// Opens or edits what is selected.
  final VoidCallback onActivate;

  /// Adds a text card at a point of the whiteboard.
  final ValueChanged<Offset> onAddText;

  /// What is selected.
  final WhiteboardSelection selection = WhiteboardSelection();

  /// What a gesture shows before it is let go.
  final WhiteboardPreview preview = WhiteboardPreview();

  /// The words the painters draw.
  final WhiteboardLabels labels = WhiteboardLabels();

  /// What can be done to the cards.
  late final WhiteboardCommands commands = WhiteboardCommands(
    session: session,
    scene: () => _scene,
    selection: selection,
  );

  /// The pointers.
  late final WhiteboardGestures gestures = WhiteboardGestures(
    viewport: viewport,
    preview: preview,
    host: this,
  );

  WhiteboardScene? _scene;

  /// The cards as the file has them, or null while it is read or when it
  /// cannot be.
  WhiteboardScene? get scene => _scene;

  /// How near an arrow a tap has to be, by what taps.
  static double _reachOf(PointerDeviceKind kind) => _finger(kind) ? 22 : 10;

  static bool _finger(PointerDeviceKind kind) =>
      kind == PointerDeviceKind.touch || kind == PointerDeviceKind.stylus;

  void _read() {
    final document = session.document;
    if (document == null || identical(document, _scene?.document)) {
      // The file, the steps or the reason it is not read have changed.
      return notifyListeners();
    }
    final scene = _scene = WhiteboardScene(document);
    // A card under a gesture that went takes the gesture with it.
    final held = {...preview.moving, ?preview.resizing, ?preview.pull?.from};
    if (!held.every(scene.nodes.containsKey)) gestures.cancel();
    selection.retain(scene);
    notifyListeners();
  }

  @override
  void dispose() {
    _secondTap?.cancel();
    session.removeListener(_read);
    selection.dispose();
    preview.dispose();
    labels.dispose();
    super.dispose();
  }

  // What the pointers ask.

  @override
  bool get free => HardwareKeyboard.instance.isAltPressed;

  @override
  bool isSelected(String id) => selection.nodes.contains(id);

  @override
  WhiteboardPress pressAt(Offset at, PointerDeviceKind kind) {
    final scene = _scene;
    // While an arrow waits for its card nothing is moved by mistake.
    if (scene == null || selection.connecting != null) {
      return const PressSurface();
    }
    if (writesAt(at)) return const PressEditor();
    if (scene.nodes[selection.single] case final node?
        when selection.editing == null && !selection.choosing) {
      final handle = whiteboardHandleAt(
        node,
        viewport.rectToScreen(whiteboardRectOf(node)),
        at,
        reach: _reachOf(kind),
      );
      if (handle != null) return handle;
    }
    final node = scene.nodeAt(viewport.toWorld(at));
    return node == null ? const PressSurface() : PressNode(node.id);
  }

  /// Whether the text being written is under the pixel [at].
  bool writesAt(Offset at) {
    final node = _scene?.nodes[selection.editing];
    return node != null &&
        whiteboardRectOf(node).contains(viewport.toWorld(at));
  }

  @override
  void grab(String id) => selection.select(id);

  @override
  void held(String id) {
    unawaited(HapticFeedback.mediumImpact());
    selection
      ..stopEditing()
      ..hold(id);
  }

  @override
  ({Set<String> ids, Offset origin}) grabbed(String id) {
    final node = _scene?.nodes[id];
    return (
      ids: commands.carried(selection.nodes),
      origin: node == null ? Offset.zero : Offset(node.x, node.y),
    );
  }

  @override
  ({String id, Rect box})? targetAt(Offset world, {required String from}) {
    final node = _scene?.nodeAt(world);
    return node == null || node.id == from
        ? null
        : (id: node.id, box: whiteboardRectOf(node));
  }

  @override
  void moved(Set<String> ids, Offset by) => commands.move(ids, by);

  @override
  void resized(String id, Rect box) => commands.setBox(id, box);

  @override
  void connected(
    String from,
    WhiteboardSide fromSide,
    String to,
    WhiteboardSide toSide,
  ) => commands.connect(from, to, fromSide: fromSide, toSide: toSide);

  // Taps.

  /// Running while a second tap on the same place would add a card.
  Timer? _secondTap;
  Offset _firstTap = Offset.zero;

  /// A tap on the card or the group [id]: it selects, with Shift or Ctrl along
  /// with the others; on the one selected it opens it.
  void tapNode(String id) {
    final connecting = selection.connecting;
    if (connecting != null) return finishConnecting(id);
    if (selection.editing == id) return;
    selection.stopEditing();
    final keys = HardwareKeyboard.instance;
    if (selection.choosing ||
        keys.isShiftPressed ||
        keys.isControlPressed ||
        keys.isMetaPressed) {
      return selection.toggle(id);
    }
    if (selection.single == id) return onActivate();
    selection.select(id);
  }

  /// A tap at the pixel [at] that no card took: on an arrow, on the bare area
  /// of a group, or on nothing.
  void tapSurface(Offset at) {
    final scene = _scene;
    if (scene == null) return;
    final world = viewport.toWorld(at);
    // From afar the cards are only painted.
    if (scene.cardAt(world) case final card?) return tapNode(card.id);
    final group = scene.groupAt(world);
    if (selection.connecting != null) {
      return group == null
          ? selection.stopConnecting()
          : finishConnecting(group.id);
    }
    if (_twice(at)) return onAddText(world);
    final arrow = scene.arrowAt(world, _reachOf(gestures.kind) / viewport.zoom);
    if (arrow != null) {
      selection.stopEditing();
      if (selection.arrow == arrow.edge.id) return onActivate();
      return selection.selectArrow(arrow.edge.id);
    }
    if (group == null) {
      selection
        ..stopEditing()
        ..clear();
      return;
    }
    // The bare area of the selected group stays what it is: only its name is
    // opened by a second tap.
    if (selection.single == group.id &&
        !selection.choosing &&
        !_onName(group, at)) {
      return;
    }
    tapNode(group.id);
  }

  /// The strip along the top of a group, where its name is.
  bool _onName(WhiteboardNode group, Offset at) =>
      at.dy - viewport.toScreen(Offset(group.x, group.y)).dy <=
      32 * viewport.zoom.clamp(0.5, 1.5);

  /// Whether the tap at [at] follows closely another one there.
  bool _twice(Offset at) {
    final second =
        (_secondTap?.isActive ?? false) &&
        (at - _firstTap).distance <= kDoubleTapSlop;
    _secondTap?.cancel();
    if (second) return true;
    _firstTap = at;
    _secondTap = Timer(kDoubleTapTimeout, () {});
    return false;
  }

  // Arrows drawn without dragging.

  /// Joins the card the arrow waits from to [id]; on the same card it stops
  /// waiting.
  void finishConnecting(String id) {
    final connecting = selection.connecting;
    if (connecting == null) return;
    selection.stopConnecting();
    if (connecting.from == id) return;
    commands.connect(connecting.from, id, fromSide: connecting.side);
  }

  /// Starts an arrow from the selected card, or gives it up.
  void toggleConnecting() {
    if (selection.connecting != null) return selection.stopConnecting();
    final from = selection.current ?? selection.single;
    if (from != null) selection.connect(from);
  }

  // Writing in a card.

  bool _firstChange = true;

  /// Starts writing in the text card [id], near enough to read it; not in one
  /// whose text could not be written.
  void startWriting(String id) {
    final node = _scene?.nodes[id];
    if (node == null || !node.isText || commands.refuses([id])) return;
    final box = whiteboardRectOf(node);
    if (viewport.distance != WhiteboardDistance.near) {
      viewport.zoomTo(1, at: viewport.rectToScreen(box).center);
    }
    viewport.reveal(box);
    _firstChange = true;
    selection.edit(id);
  }

  /// Keeps what is written in [id]: one step of undo for each sitting.
  void write(String id, String text) {
    commands.write(id, text, remember: _firstChange);
    _firstChange = false;
  }

  /// Selects the card [id] and puts it in the middle.
  void goTo(String id) {
    final node = _scene?.nodes[id];
    if (node == null) return;
    selection
      ..stopEditing()
      ..stopConnecting()
      ..select(id);
    viewport.centerOn(whiteboardRectOf(node));
  }

  /// Moves the surface as little as shows what the keyboard reached.
  void reveal() {
    final scene = _scene;
    if (scene == null) return;
    if (selection.arrow case final arrow?) {
      final shape = scene.arrow(arrow)?.shape;
      if (shape != null) viewport.reveal(shape.bounds);
      return;
    }
    final id = selection.connecting?.target ?? selection.current;
    if (scene.nodes[id] case final node?) {
      viewport.reveal(whiteboardRectOf(node));
    }
  }
}
