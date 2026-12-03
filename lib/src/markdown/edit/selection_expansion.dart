import 'package:niman/src/markdown/edit/selection_ladder.dart';
import 'package:niman/src/markdown/edit/selection_model.dart';

/// Expand selection and Shrink selection (#1398): the ladder climbed one
/// step at a time, and the steps kept so that shrinking walks back down the
/// same way.
///
/// What was selected before each step is remembered while the selection is
/// still the one the last step made and the note has not changed; any other
/// move starts the climb again, and Shrink then has nowhere to go back to.
final class SelectionExpansion {
  /// A climb over the ladder [_ladder] makes for the note as it is now, at
  /// the revision [_revision] reads.
  new(this._ladder, this._revision);

  final SelectionLadder Function() _ladder;
  final int Function() _revision;

  /// The selections the climb went through, the one on screen last.
  final List<SelectionModel> _steps = <SelectionModel>[];
  int _stepsRevision = -1;

  /// The selection one step up from [selection], or null when it is the
  /// note's whole.
  SelectionModel? expand(SelectionModel selection) {
    _keep(selection);
    final next = _ladder().expand(selection);
    if (next != null) _steps.add(next);
    return next;
  }

  /// The selection [selection] was expanded from, or null when it was not
  /// made by Expand.
  SelectionModel? shrink(SelectionModel selection) {
    _keep(selection);
    if (_steps.length < 2) return null;
    _steps.removeLast();
    return _steps.last;
  }

  /// Starts the steps over from [selection] unless it is where they ended.
  void _keep(SelectionModel selection) {
    final revision = _revision();
    if (_steps.isNotEmpty &&
        _steps.last == selection &&
        _stepsRevision == revision) {
      return;
    }
    _steps
      ..clear()
      ..add(selection);
    _stepsRevision = revision;
  }
}
