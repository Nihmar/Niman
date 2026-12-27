/// The order a state diagram is written in (#1585).
library;

import 'package:niman/src/diagrams/builder/arrow_draft.dart';
import 'package:niman/src/diagrams/builder/flowchart_draft.dart';
import 'package:niman/src/diagrams/builder/flowchart_order.dart';
import 'package:niman/src/diagrams/builder/group_draft.dart';
import 'package:niman/src/diagrams/builder/step_draft.dart';

/// Where everything of a state diagram is written, and its lists in that
/// order.
typedef StateOrder = ({
  List<FlowPlace> places,
  List<StepDraft> steps,
  List<ArrowDraft> arrows,
  List<GroupDraft> groups,
});

/// The order [chart], a state diagram, is written in.
///
/// A state is of the group it is first named in, a group is written once and
/// a `[*]` is the one of the group its arrow is written in, so the arrows of a
/// group stand in it and not where the list has them. The lists are therefore
/// put in the order written — a `FlowchartDraft` that is a state diagram
/// always has them so —, and that order is as near to the one they had as
/// those rules let it be.
///
/// A plain state has no line of its own where an arrow names it in its turn.
/// A start or an end no arrow names is nowhere to be written, and is dropped.
StateOrder stateOrder(FlowchartDraft chart) => _Order(chart).run();

/// What has an order of its own.
enum _Kind { step, arrow, note }

final class _Order {
  new(this.chart);

  final FlowchartDraft chart;

  late final Map<String, int> _stepAt = {
    for (final (i, step) in chart.steps.indexed) step.id: i,
  };
  late final Map<String, String?> _parents = {
    for (final group in chart.groups) group.id: group.parent,
  };

  /// The first of each kind in each group, however deep.
  late final Map<_Kind, Map<String, int>> _least = _leasts();

  final Set<String> _known = {};
  final List<FlowPlace> _places = [];
  final List<StepDraft> _steps = [];
  final List<StepDraft> _notes = [];
  final List<ArrowDraft> _arrows = [];
  final List<GroupDraft> _groups = [];

  StateOrder run() {
    _places.add((kind: FlowPlaceKind.header, index: 0, depth: 0));
    _write(null, 0);
    return (
      places: _places,
      steps: [..._steps, ..._notes],
      arrows: _arrows,
      groups: _groups,
    );
  }

  static bool _isNote(StepDraft step) => step.shape == StepShape.note;

  static bool _isTerminal(StepDraft step) =>
      step.shape == StepShape.start || step.shape == StepShape.end;

  /// Whether a mention does not say all of [step].
  static bool _needsLine(StepDraft step) =>
      step.shape != StepShape.rounded ||
      step.shownLabel != step.id ||
      step.kept.isNotEmpty;

  /// The group [id] stands in.
  String? _scopeOf(String id) =>
      _stepAt.containsKey(id) ? chart.steps[_stepAt[id]!].group : _parents[id];

  bool _holds(String group, String? inner) {
    var at = inner;
    while (at != null && at != group) {
      at = _parents[at];
    }
    return at == group;
  }

  /// The group [arrow] is written in: its start's or its end's, else the one
  /// it was written in, or the nearest round it that has both its ends.
  String? _scopeOfArrow(ArrowDraft arrow) {
    for (final id in [arrow.from, arrow.to]) {
      final at = _stepAt[id];
      if (at != null && _isTerminal(chart.steps[at])) {
        return chart.steps[at].group;
      }
    }
    var at = arrow.writtenIn;
    while (at != null &&
        !(_holds(at, _scopeOf(arrow.from)) && _holds(at, _scopeOf(arrow.to)))) {
      at = _parents[at];
    }
    return at;
  }

  late final List<String?> _arrowScopes = [
    for (final arrow in chart.arrows) _scopeOfArrow(arrow),
  ];

  Map<_Kind, Map<String, int>> _leasts() {
    final least = {for (final kind in _Kind.values) kind: <String, int>{}};
    void count(_Kind kind, int index, String? group) {
      for (var at = group; at != null; at = _parents[at]) {
        least[kind]!.putIfAbsent(at, () => index);
      }
    }

    for (final (i, step) in chart.steps.indexed) {
      count(_isNote(step) ? _Kind.note : _Kind.step, i, step.group);
    }
    for (final (i, group) in _arrowScopes.indexed) {
      count(_Kind.arrow, i, group);
    }
    return least;
  }

  void _write(String? scope, int depth) {
    final steps = <int>[];
    final notes = <int>[];
    for (final (i, step) in chart.steps.indexed) {
      if (step.group == scope) (_isNote(step) ? notes : steps).add(i);
    }
    final arrows = [
      for (final (i, group) in _arrowScopes.indexed)
        if (group == scope) i,
    ];
    final groups = [
      for (final (i, group) in chart.groups.indexed)
        if (group.parent == scope) i,
    ];

    int first(_Kind kind, int group) =>
        _least[kind]![chart.groups[group].id] ?? 1 << 40;
    // What comes in a group not written yet is before it.
    bool waits(_Kind kind, int index) =>
        groups.any((group) => first(kind, group) < index);

    void step(int index) {
      final own = chart.steps[index];
      steps.remove(index);
      if (_known.add(own.id)) _steps.add(own);
      _places.add((kind: FlowPlaceKind.step, index: index, depth: depth));
    }

    void note(int index) {
      notes.remove(index);
      _notes.add(chart.steps[index]);
      _places.add((kind: FlowPlaceKind.step, index: index, depth: depth));
    }

    void arrow(int index) {
      arrows.remove(index);
      final own = chart.arrows[index];
      _arrows.add(own);
      _places.add((kind: FlowPlaceKind.arrow, index: index, depth: depth));
      for (final id in [own.from, own.to]) {
        final at = _stepAt[id];
        if (!_known.add(id) || at == null) continue;
        final named = chart.steps[at];
        steps.remove(at);
        _steps.add(named);
        if (!_isTerminal(named) && _needsLine(named)) {
          _places.add((kind: FlowPlaceKind.step, index: at, depth: depth));
        }
      }
    }

    void open(int index) {
      groups.remove(index);
      final group = chart.groups[index];
      _known.add(group.id);
      _groups.add(group);
      _places.add((kind: FlowPlaceKind.open, index: index, depth: depth));
      _write(group.id, depth + 1);
      _places.add((kind: FlowPlaceKind.close, index: index, depth: depth));
    }

    // Whether what [index] names is known, or named here in its turn.
    bool namesInTurn(int index) {
      final own = chart.arrows[index];
      var next = 0;
      final named = <String>{};
      for (final id in [own.from, own.to]) {
        if (_known.contains(id) || !named.add(id)) continue;
        final at = _stepAt[id];
        if (at == null) {
          if (_parents[id] != scope) return false;
        } else {
          if (next >= steps.length || steps[next] != at) return false;
          if (waits(_Kind.step, at)) return false;
          next++;
        }
      }
      return true;
    }

    bool isTerminal(int index) => _isTerminal(chart.steps[index]);

    while (true) {
      final head = steps.firstOrNull;
      final canStep =
          head != null && !isTerminal(head) && !waits(_Kind.step, head);
      if (canStep && _needsLine(chart.steps[head])) {
        step(head);
        continue;
      }
      if (notes.firstOrNull case final next?
          when _known.contains(chart.steps[next].noteOn) &&
              !waits(_Kind.note, next)) {
        note(next);
        continue;
      }
      if (arrows.firstOrNull case final next?
          when !waits(_Kind.arrow, next) && namesInTurn(next)) {
        arrow(next);
        continue;
      }
      if (canStep) {
        step(head);
        continue;
      }
      final ready = groups.indexWhere(
        (group) =>
            !steps.any((i) => i < first(_Kind.step, group)) &&
            !arrows.any((i) => i < first(_Kind.arrow, group)) &&
            !notes.any((i) => i < first(_Kind.note, group)),
      );
      if (ready >= 0) {
        open(groups[ready]);
        continue;
      }
      // An edit asked for an order that cannot be written: the states come
      // first, then the groups, and the lists follow.
      final state = steps.indexWhere((i) => !isTerminal(i));
      if (state >= 0) {
        step(steps[state]);
      } else if (groups.isNotEmpty) {
        open(groups.first);
      } else if (arrows.isNotEmpty) {
        arrow(arrows.first);
      } else if (notes.isNotEmpty) {
        note(notes.first);
      } else {
        return;
      }
    }
  }
}
