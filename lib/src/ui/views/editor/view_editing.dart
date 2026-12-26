import 'package:flutter/foundation.dart';
import 'package:niman/src/ui/diagram_builder/builder_history.dart';
import 'package:niman/src/views/view_block.dart';
import 'package:niman/src/views/view_choices.dart';
import 'package:niman/src/views/view_draft.dart';
import 'package:niman/src/views/view_fields.dart';
import 'package:niman/src/views/view_find.dart';

/// A block as the editor has it: its lines, and what it looks for taken apart,
/// which has the conditions still to finish that the lines leave out.
typedef _Step = ({ViewDraft draft, ViewFind find});

/// The `view` block the editor is making, and the way back.
final class ViewEditing extends ChangeNotifier implements EditHistory {
  /// Starts from the block [source], made of [choices].
  factory(String source, ViewChoices choices) {
    final draft = ViewDraft.read(source);
    return ViewEditing._(choices, source, (
      draft: draft,
      find: ViewFind.read(draft['find'] ?? '', fieldKeys: choices.fieldKeys),
    ));
  }

  new _(this.choices, this._opened, this._now);

  /// What a block here can be made of.
  final ViewChoices choices;

  final String _opened;
  _Step _now;
  final List<_Step> _undo = [];
  final List<_Step> _redo = [];
  Object? _typing;

  /// The body of the fence, as it is now.
  String get source => _now.draft.source;

  /// The block it is.
  ViewBlock get block => _now.draft.block;

  /// What it looks for.
  ViewFind get find => _now.find;

  /// The line [key], as written; null without one.
  String? operator [](String key) => _now.draft[key];

  /// What the fields are called, those of the kinds looked for first.
  ViewFields get named => choices.named(find.kinds);

  /// Whether the text would change: a wrong line of the block it opened with
  /// is not in it any more.
  bool get isDirty =>
      source != ViewDraft.read(_opened).source ||
      ViewBlock.parse(_opened).errors.isNotEmpty;

  @override
  bool get canUndo => _undo.isNotEmpty;

  @override
  bool get canRedo => _redo.isNotEmpty;

  /// Says [value] in the line [key], or takes the line off with none.
  void set(String key, String? value) =>
      _step((draft: _now.draft.set(key, value), find: _now.find));

  /// Shows the notes as [show].
  void show(ViewShow show) => _step((
    draft: _now.draft.set('show', show == ViewShow.table ? null : show.name),
    find: _now.find,
  ));

  /// Shows [fields] of each note, in order.
  void showFields(List<String> fields) => set('fields', fields.join(', '));

  /// Looks for [find]. [typing] names the field it was typed in: what is typed
  /// in one, one letter after the other, is one step.
  void look(ViewFind find, {Object? typing}) => _step((
    draft: _now.draft.set('find', find.text(choices.fieldKeys)),
    find: find,
  ), typing: typing);

  void _step(_Step next, {Object? typing}) {
    if (typing == null || typing != _typing) _undo.add(_now);
    _typing = typing;
    _redo.clear();
    _now = next;
    notifyListeners();
  }

  @override
  void undo() => _go(_undo, _redo);

  @override
  void redo() => _go(_redo, _undo);

  void _go(List<_Step> from, List<_Step> to) {
    if (from.isEmpty) return;
    _typing = null;
    to.add(_now);
    _now = from.removeLast();
    notifyListeners();
  }
}
