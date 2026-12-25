/// What is being worked on in a whiteboard (#1610): the cards or the arrow
/// selected, the text being written, the card an arrow is being drawn from.
library;

import 'package:flutter/foundation.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_arrow_shape.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_scene.dart';

/// An arrow waiting for its second card.
typedef WhiteboardConnection = ({
  /// The card it leaves.
  String from,

  /// The side it leaves, or null for the nearest.
  WhiteboardSide? side,

  /// The card the keyboard has reached, which Enter takes.
  String? target,
});

/// The selection of one surface.
///
/// Cards are selected together, an arrow alone. One card is the current one,
/// where the keyboard is: Tab moves it, and leaves behind the ones kept with
/// Space.
final class WhiteboardSelection extends ChangeNotifier {
  Set<String> _kept = const {};
  String? _current;
  String? _arrow;
  String? _editing;
  WhiteboardConnection? _connecting;
  Set<String> _nodes = const {};
  bool _choosing = false;

  /// The ids of the selected cards and groups.
  Set<String> get nodes => _nodes;

  /// The card the keyboard is on, or null.
  String? get current => _current;

  /// The id of the selected arrow, or null.
  String? get arrow => _arrow;

  /// The text card being written, or null.
  String? get editing => _editing;

  /// The arrow waiting for its second card, or null.
  WhiteboardConnection? get connecting => _connecting;

  /// The one card selected, or null for none or several.
  String? get single => _nodes.length == 1 ? _nodes.first : null;

  /// Whether each tap chooses one more card, or lets it go: what a finger has
  /// in place of a key held down.
  bool get choosing => _choosing;

  /// Whether several cards are being picked, so that Tab passes over the
  /// arrows.
  bool get picking => _kept.isNotEmpty;

  /// Whether nothing is selected.
  bool get isEmpty => _nodes.isEmpty && _arrow == null;

  void _set({
    Set<String> kept = const {},
    String? current,
    String? arrow,
    bool choosing = false,
  }) {
    final nodes = {...kept, ?current};
    final goesOn = choosing && nodes.isNotEmpty;
    if (setEquals(nodes, _nodes) &&
        setEquals(kept, _kept) &&
        current == _current &&
        arrow == _arrow &&
        goesOn == _choosing) {
      return;
    }
    _kept = Set.unmodifiable(kept);
    _current = current;
    _arrow = arrow;
    _nodes = Set.unmodifiable(nodes);
    _choosing = goesOn;
    notifyListeners();
  }

  /// Selects the card [id] alone.
  void select(String id) => _set(current: id);

  /// Selects [ids] together.
  void selectAll(Iterable<String> ids) {
    final all = ids.toSet();
    _set(kept: all, current: all.contains(_current) ? _current : null);
  }

  /// Chooses [id] with what is selected, and goes on choosing.
  void hold(String id) => _set(kept: _nodes, current: id, choosing: true);

  /// Takes [id] in, or lets it go when it was selected.
  void toggle(String id) {
    if (!_nodes.contains(id)) {
      return _set(kept: _nodes, current: id, choosing: _choosing);
    }
    final left = {..._nodes}..remove(id);
    _set(
      kept: left,
      current: id == _current ? left.lastOrNull : _current,
      choosing: _choosing,
    );
  }

  /// Moves the keyboard to the card [id], the ones kept staying selected.
  void walkTo(String id) => _set(kept: _kept, current: id);

  /// Keeps the current card selected as the keyboard moves on, or lets it go.
  void keepCurrent() {
    final current = _current;
    if (current == null) return;
    final kept = {..._kept};
    if (!kept.remove(current)) kept.add(current);
    _set(kept: kept, current: current);
  }

  /// Selects the arrow [id] alone.
  void selectArrow(String id) => _set(arrow: id);

  /// Selects nothing.
  void clear() => _set();

  /// Starts writing in the text card [id], which is selected alone.
  void edit(String id) {
    _connecting = null;
    _editing = id;
    _set(current: id);
    notifyListeners();
  }

  /// Ends the writing.
  void stopEditing() {
    if (_editing == null) return;
    _editing = null;
    notifyListeners();
  }

  /// Waits for the card an arrow from [from] leads to.
  void connect(String from, {WhiteboardSide? side}) {
    _editing = null;
    _connecting = (from: from, side: side, target: null);
    _set(current: from);
    notifyListeners();
  }

  /// Offers [target] as the card the arrow leads to.
  void aim(String target) {
    final connecting = _connecting;
    if (connecting == null || connecting.target == target) return;
    _connecting = (
      from: connecting.from,
      side: connecting.side,
      target: target,
    );
    notifyListeners();
  }

  /// Stops waiting for the second card.
  void stopConnecting() {
    if (_connecting == null) return;
    _connecting = null;
    notifyListeners();
  }

  /// Lets go of what [scene] no longer has: the document was read again, or
  /// an undo took it away.
  void retain(WhiteboardScene scene) {
    bool there(String? id) => id != null && scene.nodes.containsKey(id);
    final editing = _editing;
    final stopped = editing != null && !(scene.nodes[editing]?.isText ?? false);
    if (stopped) _editing = null;
    final connecting = _connecting;
    final dropped = connecting != null && !there(connecting.from);
    if (dropped) {
      _connecting = null;
    } else if (connecting != null &&
        connecting.target != null &&
        !there(connecting.target)) {
      _connecting = (
        from: connecting.from,
        side: connecting.side,
        target: null,
      );
    }
    final arrow = _arrow;
    _set(
      kept: {
        for (final id in _kept)
          if (there(id)) id,
      },
      current: there(_current) ? _current : null,
      arrow: arrow != null && scene.arrow(arrow) != null ? arrow : null,
      choosing: _choosing,
    );
    if (stopped || dropped) notifyListeners();
  }
}
