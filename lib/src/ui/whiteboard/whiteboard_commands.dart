/// What can be done to a whiteboard's cards and arrows (#1610), one step of
/// undo each: no widget and no dialog, only what is selected and the file's
/// text.
library;

import 'dart:ui' show Offset, Rect, Size;

import 'package:niman/src/core/logging.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_arrow_shape.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_clipboard.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_edit_ops.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_grid.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_scene.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_selection.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_session.dart';
import 'package:niman/src/whiteboard/whiteboard_document.dart';
import 'package:niman/src/whiteboard/whiteboard_editing.dart';
import 'package:niman/src/whiteboard/whiteboard_edits.dart';

/// The edits of one open whiteboard.
final class WhiteboardCommands {
  /// Edits [session], the cards of [scene], as [selection] has them.
  new({required this.session, required this.scene, required this.selection});

  static const _log = AppLogger(name: 'whiteboard');

  /// The open file.
  final WhiteboardSession session;

  /// The cards as the file has them now.
  final WhiteboardScene? Function() scene;

  /// What is selected.
  final WhiteboardSelection selection;

  /// The cards whose text became a note while this whiteboard was open.
  final Set<String> _turned = {};

  /// Changes the file's text; false when nothing came of it.
  bool _edit(String Function(String text) change, {bool remember = true}) {
    final text = session.text;
    if (text == null || session.document == null) return false;
    try {
      final next = change(text);
      if (next == text) return false;
      session.edit(next, remember: remember);
      return true;
    } on WhiteboardEditException catch (error) {
      // A card that repeats an id, or that went meanwhile: left as it is.
      _log.warning('edit refused: ${error.message}');
      return false;
    }
  }

  /// [ids] with what the groups among them hold: what moves together.
  Set<String> carried(Iterable<String> ids) {
    final scene = this.scene();
    if (scene == null) return const {};
    return {
      for (final id in ids)
        if (scene.nodes[id] case final node?) ...[
          id,
          if (node.isGroup)
            for (final member in scene.outline.membersOf(id)) member.id,
        ],
    };
  }

  /// Moves exactly the cards [ids] by [by].
  void move(Set<String> ids, Offset by, {bool remember = true}) {
    final scene = this.scene();
    if (scene == null || by == Offset.zero) return;
    _edit(
      (text) => moveWhiteboardNodes(text, {
        for (final id in ids)
          if (scene.nodes[id] case final node?)
            id: Offset(node.x + by.dx, node.y + by.dy),
      }),
      remember: remember,
    );
  }

  /// Moves what is selected by [by], the groups with what they hold.
  void moveSelected(Offset by, {bool remember = true}) =>
      move(carried(selection.nodes), by, remember: remember);

  /// Gives the card [id] the place and the size of [box].
  void setBox(String id, Rect box) => _edit(
    (text) => setWhiteboardNodes(text, {
      id: {
        'x': box.left,
        'y': box.top,
        'width': box.width,
        'height': box.height,
      },
    }),
  );

  /// Removes what is selected: the cards with their arrows, or the arrow. What
  /// a removed group held stays.
  void deleteSelected() {
    if (selection.arrow case final arrow?) {
      _edit((text) => removeEdge(text, arrow));
    } else {
      final ids = selection.nodes;
      _edit((text) => deleteWhiteboardNodes(text, ids));
    }
  }

  /// Removes the card [id] with its arrows.
  void delete(String id) => _edit((text) => deleteWhiteboardNodes(text, {id}));

  /// Gives what is selected [color], or takes its colour away with null.
  void setColor(String? color) {
    if (selection.arrow case final arrow?) {
      _edit((text) => setEdgeFields(text, arrow, {'color': color}));
    } else {
      _edit(
        (text) => setWhiteboardNodes(text, {
          for (final id in selection.nodes) id: {'color': color},
        }),
      );
    }
  }

  /// Puts the selected cards on top of the others, or under them, their order
  /// among themselves kept.
  void stackSelected({required bool top}) {
    final scene = this.scene();
    if (scene == null) return;
    final ids = [
      for (final node in scene.document.nodes)
        if (selection.nodes.contains(node.id)) node.id,
    ];
    _edit(
      (text) => (top ? ids : ids.reversed).fold(
        text,
        (text, id) => stackWhiteboardNode(text, id, top: top),
      ),
    );
  }

  /// Names the group [id]; an empty name leaves it without one.
  void nameGroup(String id, String name) => _edit(
    (text) => setWhiteboardNodes(text, {
      id: {'label': _named(name)},
    }),
  );

  /// Writes [label] on the arrow [id]; an empty one takes it away.
  void labelArrow(String id, String label) =>
      _edit((text) => setEdgeFields(text, id, {'label': _named(label)}));

  static String? _named(String name) {
    final trimmed = name.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  /// Puts a head at the start or at the end of the arrow [id], or takes it
  /// away. What JSON Canvas takes for granted is not written.
  void toggleHead(String id, {required bool start}) {
    final shape = scene()?.arrow(id)?.shape;
    if (shape == null) return;
    _edit(
      (text) => setEdgeFields(
        text,
        id,
        start
            ? {'fromEnd': shape.fromHead ? null : 'arrow'}
            : {'toEnd': shape.toHead ? 'none' : null},
      ),
    );
  }

  /// Joins two cards with an arrow, and selects it: its label comes next. A
  /// side not given is left out of the file, and is the nearest.
  void connect(
    String from,
    String to, {
    WhiteboardSide? fromSide,
    WhiteboardSide? toSide,
  }) {
    if (from == to) return;
    String? id;
    final done = _edit((text) {
      final document = WhiteboardDocument.parse(text);
      if (document.node(from) == null || document.node(to) == null) {
        return text;
      }
      id = freshWhiteboardId(document, 'edge');
      return addEdge(
        text,
        WhiteboardEdge(
          id: id!,
          fromNode: from,
          toNode: to,
          fromSide: fromSide?.name,
          toSide: toSide?.name,
        ),
      );
    });
    if (done) selection.selectArrow(id!);
  }

  /// Writes [value] in the text card [id]; the first change of a sitting is
  /// the one undo goes back to.
  void write(String id, String value, {required bool remember}) => _edit(
    (text) => setWhiteboardNodes(text, {
      id: {'text': value},
    }),
    remember: remember,
  );

  /// Adds a card with [node]'s fields [size] large, its middle near [center],
  /// and selects it: its id, or null when it could not be added.
  String? add(
    WhiteboardNode Function(String id, Offset corner) node, {
    required Size size,
    required Offset center,
    String prefix = 'card',
  }) => addAll([node], size: size, center: center, prefix: prefix).firstOrNull;

  /// Adds a card for each of [nodes], one under the other from [center] down,
  /// as one step, and selects them.
  List<String> addAll(
    List<WhiteboardNode Function(String id, Offset corner)> nodes, {
    required Size size,
    required Offset center,
    String prefix = 'card',
  }) {
    final added = <String>[];
    final done = _edit((text) {
      var next = text;
      var corner = snapPoint(center - size.center(Offset.zero));
      for (final node in nodes) {
        final document = WhiteboardDocument.parse(next);
        // Two cards added in the same place would look like one.
        while (document.nodes.any(
          (n) => n.x == corner.dx && n.y == corner.dy,
        )) {
          corner += const Offset(whiteboardGrid, whiteboardGrid);
        }
        final id = freshWhiteboardId(document, prefix);
        next = addNode(next, node(id, corner));
        added.add(id);
        corner += Offset(0, snapToGrid(size.height) + whiteboardGrid);
      }
      return next;
    });
    if (!done) return const [];
    selection.selectAll(added);
    if (added.length == 1) selection.select(added.single);
    return added;
  }

  /// Puts a group named [name] around the selected cards, or an empty one with
  /// its middle at [center].
  void group(String name, {required Offset center}) {
    final scene = this.scene();
    if (scene == null) return;
    final around = WhiteboardScene.boundsOf([
      for (final id in selection.nodes) ?scene.nodes[id],
    ]);
    final box = around == null
        ? snapPoint(center - const Offset(192, 128)) & const Size(384, 256)
        : snapAround(around.inflate(whiteboardGrid));
    String? id;
    final done = _edit((text) {
      id = freshWhiteboardId(WhiteboardDocument.parse(text), 'group');
      return addNode(
        text,
        WhiteboardNode(
          id: id!,
          type: 'group',
          x: box.left,
          y: box.top,
          width: box.width,
          height: box.height,
          label: _named(name),
        ),
      );
    });
    if (done) selection.select(id!);
  }

  /// Moves the card [id] to the middle of the group [group], or, with null,
  /// beside the one it is in.
  void moveInto(String id, String? group) {
    final scene = this.scene();
    final node = scene?.nodes[id];
    if (scene == null || node == null) return;
    final box = whiteboardRectOf(node);
    if (group == null) {
      final from = scene.outline.groupOf(node.id);
      if (from == null) return;
      final beside = Offset(from.x + from.width + 48, from.y + 48);
      return move(carried([id]), beside - box.topLeft);
    }
    final into = scene.nodes[group];
    if (into == null) return;
    move(
      carried([id]),
      dragStep(
        box.topLeft,
        whiteboardRectOf(into).center - box.center,
        free: false,
      ),
    );
  }

  /// The selected cards and the arrows between them, for the clipboard; null
  /// with none selected.
  String? copied() {
    final scene = this.scene();
    if (scene == null || selection.nodes.isEmpty) return null;
    return whiteboardCardsText(scene, carried(selection.nodes));
  }

  /// Adds [cards], copied from a whiteboard, with their middle at [center],
  /// and selects them.
  void paste(WhiteboardDocument cards, {required Offset center}) {
    final bounds = WhiteboardScene.boundsOf(cards.nodes);
    if (bounds == null) return;
    final names = <String, String>{};
    final done = _edit((text) {
      final before = WhiteboardDocument.parse(text);
      var by = dragStep(bounds.topLeft, center - bounds.center, free: false);
      while (before.nodes.any((n) => Offset(n.x, n.y) == bounds.topLeft + by)) {
        by += const Offset(whiteboardGrid, whiteboardGrid);
      }
      var next = text;
      for (final node in cards.nodes) {
        final id = freshWhiteboardId(WhiteboardDocument.parse(next), node.type);
        names[node.id] = id;
        next = addNode(next, whiteboardNodeAs(node, id: id, by: by));
      }
      for (final edge in cards.edges) {
        final (from, to) = (names[edge.fromNode], names[edge.toNode]);
        if (from == null || to == null) continue;
        final id = freshWhiteboardId(WhiteboardDocument.parse(next), 'edge');
        next = addEdge(
          next,
          whiteboardEdgeAs(edge, id: id, from: from, to: to),
        );
      }
      return next;
    });
    if (done) selection.selectAll(names.values);
  }

  /// Makes the text card [id] the card of the note at [path], in the same
  /// place, with the same arrows.
  void turnIntoFile(String id, String path) {
    final done = _edit(
      (text) => setWhiteboardNodes(text, {
        id: {'file': path, 'type': 'file', 'text': null},
      }),
    );
    if (done) _turned.add(id);
  }

  /// Shows another file on the card [id].
  void setFile(String id, String path) => _edit(
    (text) => setWhiteboardNodes(text, {
      id: {'file': path},
    }),
  );

  /// Takes back the last edit: true when it was a text made a note, whose note
  /// stays in the library.
  bool undo() {
    if (!session.canUndo) return false;
    final notes = {
      for (final id in _turned)
        if (session.document?.node(id)?.isFile ?? false) id,
    };
    session.undo();
    return notes.any((id) => session.document?.node(id)?.isText ?? false);
  }

  /// Repeats the edit taken back last.
  void redo() => session.redo();
}
