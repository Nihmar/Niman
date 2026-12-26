import 'package:flutter/foundation.dart';
import 'package:niman/src/diagrams/builder/diagram_draft.dart';
import 'package:niman/src/diagrams/builder/draft_part.dart';
import 'package:niman/src/diagrams/builder/draft_part_text.dart';
import 'package:niman/src/ui/diagram_builder/builder_history.dart';

/// A draft of the history, with what was selected in it.
typedef _Moment = ({DiagramDraft draft, DraftPart? part});

/// What the diagram builder is editing (#1415): the draft, which of its
/// parts is selected, whether it differs from where it started, and the way
/// back (#1583).
///
/// The forms and the preview share one; each edit replaces the draft, and
/// every listener redraws. The replaced draft is the undo step: drafts are
/// values, so the history is a list of them.
final class DiagramBuilderController extends ChangeNotifier
    implements EditHistory {
  /// A controller that starts from [initial].
  new(this.initial) : _draft = initial;

  /// The draft the builder opened with.
  final DiagramDraft initial;

  DiagramDraft _draft;

  /// The draft as it is now.
  DiagramDraft get draft => _draft;

  DraftPart? _part;

  /// The selected part, or null.
  DraftPart? get part => _part;

  /// The id of the selected step or participant, or null.
  String? get selected => switch (_part) {
    DraftBox(:final id) => id,
    _ => null,
  };

  int _revealTick = 0;

  /// Counts the selections that ask the form to bring their row into view:
  /// a tap on the preview does, a tap on a row does not.
  int get revealTick => _revealTick;

  final List<_Moment> _undo = [];
  final List<_Moment> _redo = [];

  /// The field being typed in, while its edits are one step.
  Object? _typing;

  /// The selected part's text as it was when it was opened on the drawing,
  /// or null while it is not.
  String? _textBefore;

  /// Whether the selected part's text is open on the drawing.
  bool get isEditingText => _textBefore != null;

  /// Whether there is an edit to undo.
  @override
  bool get canUndo => _undo.isNotEmpty;

  /// Whether there is an undone edit to put back.
  @override
  bool get canRedo => _redo.isNotEmpty;

  /// Whether the draft differs from the one the builder opened with.
  bool get isDirty => _draft != initial;

  /// Takes [next] as the draft, as one undo step; [select] then selects
  /// that part, and [reveal] asks the form to show its row. Without
  /// [select] the selection follows its part, and goes with it.
  ///
  /// [typing] names the field the edit was typed in: the edits typed in one
  /// field, one after the other, are one step, until [seal].
  void update(
    DiagramDraft next, {
    DraftPart? select,
    bool reveal = false,
    Object? typing,
  }) {
    if (next != _draft) {
      if (typing == null || typing != _typing) {
        _undo.add((draft: _draft, part: _part));
      }
      _typing = typing;
      _redo.clear();
      // Typed back to where the step began: there is nothing to undo.
      if (_undo.last.draft == next) {
        _undo.removeLast();
        _typing = null;
      }
    }
    final part = _part;
    final now = part == null ? null : followPart(part, _draft, next);
    _part = select ?? now;
    if (_part != now || now == null) _textBefore = null;
    _draft = next;
    if (reveal) _revealTick++;
    notifyListeners();
  }

  /// Ends the step being typed: what is typed next is a step of its own.
  void seal() => _typing = null;

  /// Selects [part], or nothing for null.
  void select(DraftPart? part, {bool reveal = false}) {
    if (part == _part && !reveal) return;
    if (part != _part) {
      seal();
      _textBefore = null;
    }
    _part = part;
    if (reveal) _revealTick++;
    notifyListeners();
  }

  /// Opens the selected part's text on the drawing.
  void editText() {
    final part = _part;
    final text = part == null ? null : draftPartText(_draft, part);
    if (text == null || isEditingText) return;
    seal();
    _textBefore = text;
    notifyListeners();
  }

  /// Closes the text open on the drawing; with [restore] it is again what
  /// it was when it was opened, and there is no step to undo.
  void endText({bool restore = false}) {
    final before = _textBefore;
    final part = _part;
    if (before == null) return;
    _textBefore = null;
    if (restore && part != null) {
      update(withDraftPartText(_draft, part, before), typing: part);
    }
    seal();
    notifyListeners();
  }

  /// Puts back the draft before the last step, and what was selected in it.
  @override
  void undo() => _step(_undo, _redo);

  /// Puts back the last step undone.
  @override
  void redo() => _step(_redo, _undo);

  void _step(List<_Moment> from, List<_Moment> to) {
    if (from.isEmpty) return;
    seal();
    _textBefore = null;
    to.add((draft: _draft, part: _part));
    final moment = from.removeLast();
    _draft = moment.draft;
    _part = moment.part;
    notifyListeners();
  }
}
