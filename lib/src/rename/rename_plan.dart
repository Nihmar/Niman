/// What the rules make of the files' names, before any is changed.
library;

import 'package:meta/meta.dart';
import 'package:niman/src/core/files.dart';
import 'package:niman/src/rename/rename_file.dart';
import 'package:niman/src/rename/rename_rule.dart';

/// What becomes of a name another file has.
enum RenameTwins {
  /// It gets a number: `name 2`.
  number,

  /// The file keeps the name it has.
  leave,
}

/// All a plan is made from.
typedef RenameRequest = ({
  /// The files, in the order they are listed and numbered.
  List<RenameFile> files,

  /// The rules, from the first.
  List<RenameRule> rules,

  /// The paths not to rename.
  Set<String> skipped,

  /// The names typed by hand, by path: no rule touches those.
  Map<String, String> typed,
  RenameTwins twins,

  /// The names, with their extensions, of the other entries of each folder
  /// the files are in.
  Map<String, Set<String>> others,
});

/// One file of the plan.
@immutable
final class RenameRow {
  /// [file] becomes [name].
  const new(this.file, this.name, {required this.taken, required this.twin});

  /// The file as it is.
  final RenameFile file;

  /// The name it gets, without the extension.
  final String name;

  /// Whether it is among those to rename.
  final bool taken;

  /// Whether the name the rules gave it is another's.
  final bool twin;

  /// Whether its name changes.
  bool get changes => name != file.name;

  /// The part of [name] that is new, on whole words; empty when none is.
  ({int start, int end}) get changed {
    final (old, now) = (file.name, name);
    if (old == now) return (start: 0, end: 0);
    var start = 0;
    while (start < old.length &&
        start < now.length &&
        old.codeUnitAt(start) == now.codeUnitAt(start)) {
      start++;
    }
    var end = 0;
    while (end < old.length - start &&
        end < now.length - start &&
        old.codeUnitAt(old.length - 1 - end) ==
            now.codeUnitAt(now.length - 1 - end)) {
      end++;
    }
    // Back to where a word begins or ends, on both sides.
    bool within(int at) =>
        at > 0 && at < now.length && now[at - 1] != ' ' && now[at] != ' ';
    while (within(start)) {
      start--;
    }
    while (end > 0 && within(now.length - end)) {
      end--;
    }
    return (start: start, end: now.length - end);
  }
}

/// The names [request]'s rules give, no two of a folder the same.
List<RenameRow> planRenames(RenameRequest request) {
  final files = request.files;
  final rules = [
    for (final rule in request.rules)
      if (rule.on) rule,
  ];
  final wanted = List<String>.filled(files.length, '');
  var place = 0;
  for (final (index, file) in files.indexed) {
    if (request.skipped.contains(file.path)) {
      wanted[index] = file.name;
      continue;
    }
    final at = place++;
    var name = request.typed[file.path] ?? file.name;
    if (!request.typed.containsKey(file.path)) {
      for (final rule in rules) {
        name = rule.apply(name, file, at);
      }
    }
    // As it will be on disk. A name no rule touched is left alone, even one
    // this app would not have given.
    wanted[index] = name == file.name
        ? name
        : sanitizeName(name, fallback: file.name);
  }
  return _apart(request, wanted);
}

/// [wanted] with the names that fall together told apart.
List<RenameRow> _apart(RenameRequest request, List<String> wanted) {
  final files = request.files;
  final others = {
    for (final MapEntry(:key, :value) in request.others.entries)
      key: {for (final name in value) name.toLowerCase()},
  };
  final twins = List<bool>.filled(files.length, false);
  while (true) {
    final used = <String, Set<String>>{};
    Set<String> usedIn(RenameFile file) =>
        used[file.parent] ??= {...?others[file.parent]};
    String key(RenameFile file, String name) =>
        '$name${file.extension}'.toLowerCase();
    // The files that keep their name have it before anyone asks for one.
    for (final (index, file) in files.indexed) {
      if (wanted[index] == file.name) usedIn(file).add(key(file, file.name));
    }
    final rows = <RenameRow>[];
    var again = false;
    for (final (index, file) in files.indexed) {
      var name = wanted[index];
      if (name != file.name && !usedIn(file).add(key(file, name))) {
        twins[index] = true;
        if (request.twins == RenameTwins.leave) {
          // It keeps its name, which a file above may have been given: the
          // others are told again.
          wanted[index] = file.name;
          again = true;
          continue;
        }
        var number = 2;
        while (!usedIn(file).add(key(file, '$name $number'))) {
          number++;
        }
        name = '$name $number';
      }
      rows.add(
        RenameRow(
          file,
          name,
          taken: !request.skipped.contains(file.path),
          twin: twins[index],
        ),
      );
    }
    if (!again) return rows;
  }
}
