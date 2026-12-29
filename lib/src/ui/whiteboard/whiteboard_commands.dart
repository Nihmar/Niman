/// What can be done to a whiteboard's cards and arrows (#1610), one step of
/// undo each: no widget and no dialog, only what is selected and the file's
/// text.
library;

import 'dart:ui' show Offset, Rect, Size;

import 'package:niman/src/core/logging.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_arrow_shape.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_clipboard.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_grid.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_notice.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_scene.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_selection.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_session.dart';
import 'package:niman/src/whiteboard/whiteboard_document.dart';
import 'package:niman/src/whiteboard/whiteboard_editing.dart';
import 'package:niman/src/whiteboard/whiteboard_edits.dart';
import 'package:niman/src/whiteboard/whiteboard_ids.dart';
import 'package:niman/src/whiteboard/whiteboard_merge.dart';
import 'package:niman/src/whiteboard/whiteboard_merges.dart';
import 'package:niman/src/whiteboard/whiteboard_twice.dart';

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

  /// Whether one of [ids] is an id the file repeats, which is said: an edit
  /// leaves such a card as it is, not knowing which of them is meant.
  bool refuses(Iterable<String> ids) {
    final repeated = session.document?.duplicateIds ?? const {};
    if (!ids.any(repeated.contains)) return false;
    session.onNotice?.call(WhiteboardNotice.idTwice);
    return true;
  }

  /// Changes the file's text, where it is about the cards or the arrow [of];
  /// false when nothing came of it.
  bool _edit(
    String Function(String text) change, {
    Iterable<String> of = const [],
    bool remember = true,
  }) {
    final text = session.text;
    if (text == null || session.document == null) return false;
    refuses(of);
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
      of: ids,
      remember: remember,
    );
  }

  /// Moves what is selected by [by], the groups with what they hold.
  void moveSelected(Offset by, {bool remember = true}) =>
      move(carried(selection.nodes), by, remember: remember);

  /// Gives the card [id] the place and the size of [box].
  void setBox(String id, Rect box) => _edit(
    (text) => setNodesFields(text, {
      id: {
        'x': box.left,
        'y': box.top,
        'width': box.width,
        'height': box.height,
      },
    }),
    of: [id],
  );

  /// Removes what is selected: the cards with their arrows, or the arrow. What
  /// a removed group held stays.
  void deleteSelected() {
    if (selection.arrow case final arrow?) {
      _edit((text) => removeEdge(text, arrow), of: [arrow]);
    } else {
      final ids = selection.nodes;
      _edit((text) => deleteWhiteboardNodes(text, ids), of: ids);
    }
  }

  /// Removes the selected cards with their arrows, and what a group among them
  /// holds: what [copied] took.
  void cutSelected() {
    final ids = carried(selection.nodes);
    _edit((text) => deleteWhiteboardNodes(text, ids), of: ids);
  }

  /// Removes the card [id] with its arrows.
  void delete(String id) =>
      _edit((text) => deleteWhiteboardNodes(text, {id}), of: [id]);

  /// Gives what is selected [color], or takes its colour away with null.
  void setColor(String? color) {
    if (selection.arrow case final arrow?) {
      _edit(
        (text) => setEdgeFields(text, arrow, {'color': color}),
        of: [arrow],
      );
    } else {
      _edit(
        (text) => setNodesFields(text, {
          for (final id in selection.nodes) id: {'color': color},
        }),
        of: selection.nodes,
      );
    }
  }

  /// Puts the selected cards on top of the others, or under them, their order
  /// among themselves kept.
  void stackSelected({required bool top}) {
    final ids = selection.nodes;
    _edit((text) => orderNodes(text, ids, front: top), of: ids);
  }

  /// Names the group [id]; an empty name leaves it without one.
  void nameGroup(String id, String name) => _edit(
    (text) => setNodesFields(text, {
      id: {'label': _named(name)},
    }),
    of: [id],
  );

  /// Writes [label] on the arrow [id]; an empty one takes it away.
  void labelArrow(String id, String label) => _edit(
    (text) => setEdgeFields(text, id, {'label': _named(label)}),
    of: [id],
  );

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
      of: [id],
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
    final document = session.document;
    if (document?.node(from) == null || document?.node(to) == null) return;
    final id = newWhiteboardId(_taken());
    final done = _edit(
      (text) => addEdge(
        text,
        WhiteboardEdge(
          id: id,
          fromNode: from,
          toNode: to,
          fromSide: fromSide?.name,
          toSide: toSide?.name,
        ),
      ),
    );
    if (done) selection.selectArrow(id);
  }

  /// Writes [value] in the text card [id]; the first change of a sitting is
  /// the one undo goes back to.
  void write(String id, String value, {required bool remember}) => _edit(
    (text) => setNodesFields(text, {
      id: {'text': value},
    }),
    of: [id],
    remember: remember,
  );

  /// Writes [value] in the text card [id], written over what the card had in
  /// [opened], the file's text at that time: what changed since is merged with
  /// it, as another device's edit is, and a text that cannot be is kept too.
  void writeOver(String opened, String id, String value) {
    final now = session.text;
    if (now == null || now == opened) return write(id, value, remember: true);
    _edit((text) {
      final mine = setNodesFields(opened, {
        id: {'text': value},
      });
      final merge = mergeWhiteboards(base: opened, local: mine, remote: text);
      final both = merge.text;
      if (both == null) {
        return setNodesFields(text, {
          id: {'text': value},
        });
      }
      if (merge.duplicated.isNotEmpty) {
        WhiteboardMerges.keep(
          session.path,
          merge,
          base: opened,
          ours: mine,
          theirs: text,
        );
        session.onNotice?.call(WhiteboardNotice.textKeptTwice);
      }
      return both;
    }, of: [id]);
  }

  /// The ids the file has, which a new card or arrow cannot have.
  Set<String> _taken() => {
    for (final node in session.document?.nodes ?? const <WhiteboardNode>[])
      node.id,
    for (final edge in session.document?.edges ?? const <WhiteboardEdge>[])
      edge.id,
  };

  /// The corners the cards have: two in the same place would look like one.
  Set<Offset> _corners() => {
    for (final node in session.document?.nodes ?? const <WhiteboardNode>[])
      Offset(node.x, node.y),
  };

  /// Adds a card with [node]'s fields [size] large, its middle near [center],
  /// and selects it: its id, or null when it could not be added.
  String? add(
    WhiteboardNode Function(String id, Offset corner) node, {
    required Size size,
    required Offset center,
  }) => addAll([node], size: size, center: center).firstOrNull;

  /// Adds a card for each of [nodes], one under the other from [center] down,
  /// as one step, and selects them.
  List<String> addAll(
    List<WhiteboardNode Function(String id, Offset corner)> nodes, {
    required Size size,
    required Offset center,
  }) {
    final taken = _taken();
    final corners = _corners();
    var corner = snapPoint(center - size.center(Offset.zero));
    final cards = <WhiteboardNode>[];
    for (final node in nodes) {
      while (!corners.add(corner)) {
        corner += const Offset(whiteboardGrid, whiteboardGrid);
      }
      final id = newWhiteboardId(taken);
      taken.add(id);
      cards.add(node(id, corner));
      corner += Offset(0, snapToGrid(size.height) + whiteboardGrid);
    }
    if (!_edit((text) => addItems(text, nodes: cards))) return const [];
    final added = [for (final card in cards) card.id];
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
    final id = newWhiteboardId(_taken());
    final done = _edit(
      (text) => addNode(
        text,
        WhiteboardNode(
          id: id,
          type: 'group',
          x: box.left,
          y: box.top,
          width: box.width,
          height: box.height,
          label: _named(name),
        ),
      ),
    );
    if (done) selection.select(id);
  }

  /// Moves the card [id] to the middle of the group [group], or, with null,
  /// beside the groups it is in, in no other.
  void moveInto(String id, String? group) {
    final scene = this.scene();
    final node = scene?.nodes[id];
    if (scene == null || node == null) return;
    final box = whiteboardRectOf(node);
    if (group == null) {
      final around = scene.outline.groupsAround(id);
      if (around.isEmpty) return;
      Offset beside(WhiteboardNode group) =>
          Offset(group.x + group.width + 48, group.y + 48);
      var to = beside(around.first);
      // The place beside a group may be in the next one: past each once.
      final others = [...scene.groups];
      while (true) {
        final middle = to + box.size.center(Offset.zero);
        final at = others.indexWhere(
          (group) => whiteboardRectOf(group).inflate(1).contains(middle),
        );
        if (at < 0) break;
        final group = others.removeAt(at);
        to = Offset(group.x + group.width + 48, to.dy);
      }
      return move(carried([id]), to - box.topLeft);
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
    final corners = _corners();
    var by = dragStep(bounds.topLeft, center - bounds.center, free: false);
    while (corners.contains(bounds.topLeft + by)) {
      by += const Offset(whiteboardGrid, whiteboardGrid);
    }
    final taken = _taken();
    String fresh() {
      final id = newWhiteboardId(taken);
      taken.add(id);
      return id;
    }

    final names = {for (final node in cards.nodes) node.id: fresh()};
    final done = _edit(
      (text) => addItems(
        text,
        nodes: [
          for (final node in cards.nodes)
            whiteboardNodeAs(node, id: names[node.id]!, by: by),
        ],
        edges: [
          for (final edge in cards.edges)
            if ((names[edge.fromNode], names[edge.toNode]) case (
              final from?,
              final to?,
            ))
              whiteboardEdgeAs(edge, id: fresh(), from: from, to: to),
        ],
      ),
    );
    if (done) selection.selectAll(names.values);
  }

  /// Makes the text card [id] the card of the note at [path], in the same
  /// place, with the same arrows.
  void turnIntoFile(String id, String path) {
    final done = _edit(
      (text) => setNodesFields(text, {
        id: {'file': path, 'type': 'file', 'text': null},
      }),
      of: [id],
    );
    if (done) _turned.add(id);
  }

  /// Shows another file on the card [id].
  void setFile(String id, String path) => _edit(
    (text) => setNodesFields(text, {
      id: {'file': path},
    }),
    of: [id],
  );

  /// Settles the texts kept twice as [choices] says, by the copy's id.
  void settleTexts(Map<String, WhiteboardTextChoice> choices) =>
      _edit((text) => settleWhiteboardTexts(text, choices));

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
