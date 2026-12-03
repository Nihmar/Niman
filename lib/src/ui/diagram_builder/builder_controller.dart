import 'package:flutter/foundation.dart';
import 'package:niman/src/diagrams/builder/diagram_draft.dart';

/// What the diagram builder is editing (#1415): the draft, which of its
/// steps or participants is selected, and whether it differs from where it
/// started.
///
/// The forms and the preview share one; each edit replaces the draft, and
/// every listener redraws.
final class DiagramBuilderController extends ChangeNotifier {
  /// A controller that starts from [initial].
  new(this.initial) : _draft = initial;

  /// The draft the builder opened with.
  final DiagramDraft initial;

  DiagramDraft _draft;

  /// The draft as it is now.
  DiagramDraft get draft => _draft;

  String? _selected;

  /// The id of the selected step or participant, or null.
  String? get selected => _selected;

  int _revealTick = 0;

  /// Counts the selections that ask the form to bring their row into view:
  /// a tap on the preview does, a tap on a row does not.
  int get revealTick => _revealTick;

  /// Whether the draft differs from the one the builder opened with.
  bool get isDirty => _draft != initial;

  /// Takes [next] as the draft; [select] then selects that id, and
  /// [reveal] asks the form to show its row.
  void update(DiagramDraft next, {String? select, bool reveal = false}) {
    _draft = next;
    if (select != null) _selected = select;
    if (reveal) _revealTick++;
    notifyListeners();
  }

  /// Selects [id], or nothing for null.
  void select(String? id, {bool reveal = false}) {
    if (id == _selected && !reveal) return;
    _selected = id;
    if (reveal) _revealTick++;
    notifyListeners();
  }
}
