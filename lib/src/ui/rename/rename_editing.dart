/// A rename by rules as it is being made: the files, the rules or the examples
/// they are named by, and the names those give.
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/db/rename_dao.dart';
import 'package:niman/src/rename/rename_example.dart';
import 'package:niman/src/rename/rename_file.dart';
import 'package:niman/src/rename/rename_plan.dart';
import 'package:niman/src/rename/rename_planner.dart';
import 'package:niman/src/rename/rename_recipe.dart';
import 'package:niman/src/rename/rename_rule.dart';
import 'package:niman/src/rename/rename_run.dart';
import 'package:niman/src/rename/rename_steps.dart';

/// A rule in the list, told from another alike by its `id`.
typedef ListedRule = ({int id, RenameRule rule});

/// Does the `work` it is given, handing it what renames one entry, with the
/// app's other flows held.
/// `linking` is how many notes link to the files, to ask about them once.
/// False when it could not start.
typedef RenameWork = Future<bool> Function(
  Future<void> Function(RenameEntry rename) work, {
  required int linking,
});

/// Where the rename is.
enum RenameStage {
  /// The names are being chosen.
  choosing,

  /// The files are being renamed, or given back their names.
  running,

  /// Done, and still to undo or to leave.
  done,
}

/// The rename being made.
final class RenameEditing extends ChangeNotifier {
  /// Renames the files [found] through a [RenameWork]. [linksFollow] is false
  /// when the library leaves the links as written.
  new(RenameFiles found, this._work, {this.linksFollow = true})
    : files = found.files,
      _others = found.others {
    useBuiltIn(BuiltInRecipe.dateFirst);
  }

  /// Whether links follow a file whose name changes.
  final bool linksFollow;

  /// The files, in the order they are numbered.
  final List<RenameFile> files;

  final Map<String, Set<String>> _others;
  final RenameWork _work;
  final RenamePlanner _planner = RenamePlanner();

  /// The rules, from the first.
  List<ListedRule> get rules => _rules;
  List<ListedRule> _rules = const [];
  int _lastId = 0;

  /// The recipe the rules began as: a [BuiltInRecipe], a [RenameRecipe], or
  /// null for none of them.
  Object? get recipe => _recipe;
  Object? _recipe;

  /// What becomes of a name another file has.
  RenameTwins get twins => _twins;
  RenameTwins _twins = RenameTwins.number;

  final Set<String> _skipped = {};

  /// Whether the names come from examples and not from the rules listed.
  bool get byExample => _byExample;
  bool _byExample = false;

  /// The names written by hand, by the file's place in [files].
  Map<int, String> get examples => _examples;
  final Map<int, String> _examples = {};

  /// The rules the examples say; null when none gives them.
  List<RenameRule>? get found => _found;
  List<RenameRule>? _found = const [];

  /// The names, one for each of [files].
  List<RenameRow> get rows => _rows;
  List<RenameRow> _rows = const [];

  /// Whether a rule's expression takes too long to be used.
  bool get tooSlow => _tooSlow;
  bool _tooSlow = false;

  /// Whether [rows] are of the rules as they are now.
  bool _current = false;

  /// Where the rename is.
  RenameStage get stage => _stage;
  RenameStage _stage = RenameStage.choosing;

  /// How many files are done, and of how many, while it runs.
  ({int done, int total}) get progress => _progress;
  ({int done, int total}) _progress = (done: 0, total: 0);

  RenameRun? _run;
  bool _stopping = false;
  bool _disposed = false;

  /// How many files were renamed, and could not be.
  ({int renamed, int failed}) get result => _result;
  ({int renamed, int failed}) _result = (renamed: 0, failed: 0);

  /// Whether the names were just given back.
  bool get undone => _undone;
  bool _undone = false;

  /// How many files change their name.
  int get changing => _changing;
  int _changing = 0;

  /// How many links to those will follow.
  int get links => _links;
  int _links = 0;

  /// The notes those are in.
  Set<int> _linking = const {};

  /// Whether [apply] has anything to do.
  bool get canApply =>
      _stage == RenameStage.choosing && _current && _changing > 0;

  /// Whether [undo] has.
  bool get canUndo => _stage == RenameStage.done && (_run?.canUndo ?? false);

  /// Whether the file at [index] is among those to rename.
  bool takes(int index) => !_skipped.contains(files[index].path);

  void _changed() {
    if (_disposed || _stage != RenameStage.choosing) return;
    _undone = false;
    unawaited(_plan());
  }

  Future<void> _plan() async {
    _current = false;
    if (_byExample) {
      var place = 0;
      _found = rulesFromExamples([
        for (final (index, file) in files.indexed)
          if (takes(index))
            if ((place++, _examples[index]) case (final at, final wanted?))
              (file: file, place: at, wanted: wanted),
      ]);
    }
    final found = _found;
    final request = (
      files: files,
      rules: _byExample
          ? found ?? const <RenameRule>[]
          : [for (final listed in _rules) listed.rule],
      skipped: {..._skipped},
      typed: {
        // A name no rule gives is its file's alone.
        if (_byExample && found == null)
          for (final MapEntry(:key, :value) in _examples.entries)
            files[key].path: value,
      },
      twins: _twins,
      others: _others,
    );
    notifyListeners();
    try {
      final rows = await _planner.plan(request);
      // A newer one took its place.
      if (rows == null || _disposed) return;
      _tooSlow = false;
      _rows = rows;
      _current = true;
      _count();
    } on TimeoutException {
      if (_disposed) return;
      _tooSlow = true;
    } on Object catch (error) {
      const AppLogger(name: 'rename').error('no plan: $error');
      return;
    }
    notifyListeners();
  }

  void _count() {
    _changing = 0;
    _links = 0;
    _linking = {};
    for (final row in _rows) {
      if (!row.changes) continue;
      _changing++;
      if (!linksFollow) continue;
      _links += row.file.linkedBy.length;
      _linking.addAll(row.file.linkedBy);
    }
  }

  // The rules.

  /// Starts again from [recipe].
  void useBuiltIn(BuiltInRecipe recipe) => _use(recipe, recipe.rules);

  /// Starts again from a recipe of the user's.
  void useRecipe(RenameRecipe recipe) => _use(recipe, recipe.rules);

  void _use(Object? recipe, List<RenameRule> rules) {
    _recipe = recipe;
    _rules = [for (final rule in rules) (id: ++_lastId, rule: rule)];
    _changed();
  }

  /// Puts [rule] after the others; answers its id.
  int add(RenameRule rule) {
    _rules = [..._rules, (id: ++_lastId, rule: rule)];
    _changed();
    return _lastId;
  }

  /// Puts [rule] in the place of the one at [index].
  void replace(int index, RenameRule rule) {
    _rules = [..._rules]..[index] = (id: _rules[index].id, rule: rule);
    _changed();
  }

  /// Takes out the rule at [index].
  void remove(int index) {
    _rules = [..._rules]..removeAt(index);
    _changed();
  }

  /// Moves the rule at [index] one place up or down.
  void move(int index, {required bool up}) {
    final to = index + (up ? -1 : 1);
    if (to < 0 || to >= _rules.length) return;
    final rules = [..._rules];
    rules.insert(to, rules.removeAt(index));
    _rules = rules;
    _changed();
  }

  /// The rules under [name], which they are now the recipe of.
  RenameRecipe asRecipe(String name) {
    final recipe = RenameRecipe(name, [
      for (final listed in _rules) listed.rule,
    ]);
    _recipe = recipe;
    notifyListeners();
    return recipe;
  }

  /// The recipe chosen is no longer one: the rules stay.
  void forgetRecipe() {
    _recipe = null;
    notifyListeners();
  }

  /// Chooses what becomes of a name another file has.
  set twins(RenameTwins twins) {
    _twins = twins;
    _changed();
  }

  /// Takes or leaves out the file at [index].
  void take(int index, {required bool take}) {
    final path = files[index].path;
    take ? _skipped.remove(path) : _skipped.add(path);
    _changed();
  }

  // The examples.

  /// Names by example, or by the rules listed.
  set byExample(bool byExample) {
    _byExample = byExample;
    if (byExample && _examples.isEmpty) addExample();
    _changed();
  }

  /// Makes the file at [index] an example, or the first that is not one:
  /// its name as it is now is there to be written over.
  void addExample([int? index]) {
    final at =
        index ??
        [
          for (var i = 0; i < files.length; i++)
            if (takes(i) && !_examples.containsKey(i)) i,
        ].firstOrNull;
    if (at == null || _examples.containsKey(at)) return;
    _examples[at] = _byExample && at < _rows.length && _examples.isNotEmpty
        ? _rows[at].name
        : files[at].name;
    _changed();
  }

  /// Whether there is another file to show how it is named.
  bool get canAddExample => _examples.length < files.length;

  /// The file at [index] is to be named [name].
  void showExample(int index, String name) {
    _examples[index] = name;
    _changed();
  }

  /// The file at [index] is an example no more.
  void dropExample(int index) {
    _examples.remove(index);
    _changed();
  }

  /// Takes the rules the examples say as the ones listed.
  void editFound() {
    final found = _found;
    if (found == null) return;
    _byExample = false;
    _use(null, found);
  }

  // The rename.

  /// Renames the files.
  Future<void> apply() async {
    if (!canApply) return;
    final steps = renameSteps(_rows);
    _stopping = false;
    _stage = RenameStage.running;
    _progress = (done: 0, total: _changing);
    notifyListeners();
    final ran = await _work((rename) async {
      final run = _run = RenameRun(rename);
      _result = await run.carryOut(
        steps,
        progress: _told,
        stopped: () => _stopping,
      );
    }, linking: _linking.length);
    _stage = ran ? RenameStage.done : RenameStage.choosing;
    if (!_disposed) notifyListeners();
  }

  /// Stops after the file being renamed.
  void stop() {
    _stopping = true;
    notifyListeners();
  }

  /// Whether [stop] was asked.
  bool get stopping => _stopping;

  /// Gives the files back the names they had.
  Future<void> undo() async {
    final run = _run;
    if (!canUndo || run == null) return;
    _stage = RenameStage.running;
    // Every name it gave back is one less to fear for: it is not stopped.
    _stopping = true;
    _progress = (done: 0, total: run.undoable);
    notifyListeners();
    int? stuck;
    await _work((rename) async {
      stuck = await run.undo(progress: _told);
    }, linking: 0);
    if (stuck == 0) {
      _stage = RenameStage.choosing;
      _undone = true;
      _run = null;
    } else {
      _stage = RenameStage.done;
      // Null when it could not start: all is as it was.
      if (stuck != null) _result = (renamed: stuck!, failed: stuck!);
    }
    if (!_disposed) notifyListeners();
  }

  void _told(int done) {
    _progress = (done: done, total: _progress.total);
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _planner.close();
    super.dispose();
  }
}
