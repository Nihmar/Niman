/// What can be done to a contents list: each takes the list as it is and
/// gives it changed.
///
/// A list is its entries in order, each with its level. The first is at the
/// top and none is more than one deeper than the one before: what is given
/// back always is so, and what cannot be done gives the list back as it is.
library;

import 'dart:math' as math;

import 'package:niman/src/epub/contents/contents_entry.dart';

/// Whether [entries] nest as a contents list may.
bool nestsWell(List<ContentsEntry> entries) {
  var before = -1;
  for (final entry in entries) {
    if (entry.level < 0 || entry.level > before + 1) return false;
    before = entry.level;
  }
  return true;
}

/// The end of the entry at [index] with what is nested in it.
int branchEnd(List<ContentsEntry> entries, int index) {
  final level = entries[index].level;
  var end = index + 1;
  while (end < entries.length && entries[end].level > level) {
    end++;
  }
  return end;
}

/// The entry the one at [index] is nested in; -1 for none.
int parentOf(List<ContentsEntry> entries, int index) {
  final level = entries[index].level;
  for (var i = index - 1; i >= 0; i--) {
    if (entries[i].level < level) return i;
  }
  return -1;
}

/// [entries] with the one at [index] titled [title].
List<ContentsEntry> renamed(
  List<ContentsEntry> entries,
  int index,
  String title,
) => [...entries]..[index] = entries[index].titled(title);

/// [entries] without the one at [index]: what was nested in it stays, one
/// level up.
List<ContentsEntry> removed(List<ContentsEntry> entries, int index) => [
  ...entries.take(index),
  ..._shifted(entries, index + 1, branchEnd(entries, index), -1),
  ...entries.skip(branchEnd(entries, index)),
];

/// Whether the entry at [index] can go one level in: under the one before it
/// at its own level.
bool canIndent(List<ContentsEntry> entries, int index) =>
    index > 0 && entries[index].level <= entries[index - 1].level;

/// Whether the entry at [index] can go one level out.
bool canOutdent(List<ContentsEntry> entries, int index) =>
    entries[index].level > 0;

/// [entries] with the one at [index], and what is nested in it, one level in.
List<ContentsEntry> indented(List<ContentsEntry> entries, int index) =>
    canIndent(entries, index) ? _shiftedAt(entries, index, 1) : entries;

/// [entries] with the one at [index], and what is nested in it, one level
/// out.
List<ContentsEntry> outdented(List<ContentsEntry> entries, int index) =>
    canOutdent(entries, index) ? _shiftedAt(entries, index, -1) : entries;

/// [entries] with the one at [index], and what is nested in it, before the
/// one now at [to] (the end, for their number). It keeps its level where its
/// new place allows it, and is never put over an entry nested in another.
List<ContentsEntry> moved(List<ContentsEntry> entries, int index, int to) {
  final end = branchEnd(entries, index);
  if (to >= index && to <= end) return entries;
  final branch = entries.sublist(index, end);
  final rest = [...entries.take(index), ...entries.skip(end)];
  final at = to > index ? to - branch.length : to;
  final level = levelBetween(rest, at, branch.first.level);
  final by = level - branch.first.level;
  return [
    ...rest.take(at),
    for (final entry in branch) entry.at(entry.level + by),
    ...rest.skip(at),
  ];
}

/// The level nearest to [wanted] an entry put before the one at [at] can
/// have, with the ones after it staying nested as they are.
int levelBetween(List<ContentsEntry> entries, int at, int wanted) {
  final least = at < entries.length ? entries[at].level : 0;
  final most = at == 0 ? 0 : entries[at - 1].level + 1;
  return wanted.clamp(least, math.max(least, most));
}

/// Where the entry at [index] goes one step up, for [moved]: before the one
/// before it at its level, or before the one it is nested in when it is the
/// first there. Null when it is the first of all.
int? stepUp(List<ContentsEntry> entries, int index) {
  if (index == 0) return null;
  final level = entries[index].level;
  var at = index - 1;
  while (entries[at].level > level) {
    at--;
  }
  return at;
}

/// Where the entry at [index] goes one step down, for [moved]: after the next
/// at its level with what that holds, or first in the entry that follows when
/// it is the last there. Null when nothing follows it.
int? stepDown(List<ContentsEntry> entries, int index) {
  final next = branchEnd(entries, index);
  if (next == entries.length) return null;
  return entries[next].level == entries[index].level
      ? branchEnd(entries, next)
      : next + 1;
}

/// [entries] with [entry] before the one at [at], at the level nearest to its
/// own that keeps the list nested well: what follows may come to be nested in
/// it.
List<ContentsEntry> inserted(
  List<ContentsEntry> entries,
  int at,
  ContentsEntry entry,
) {
  final least = at < entries.length ? math.max(0, entries[at].level - 1) : 0;
  final most = at == 0 ? 0 : entries[at - 1].level + 1;
  return [
    ...entries.take(at),
    entry.at(entry.level.clamp(least, math.max(least, most))),
    ...entries.skip(at),
  ];
}

List<ContentsEntry> _shiftedAt(List<ContentsEntry> entries, int at, int by) => [
  ...entries.take(at),
  ..._shifted(entries, at, branchEnd(entries, at), by),
  ...entries.skip(branchEnd(entries, at)),
];

Iterable<ContentsEntry> _shifted(
  List<ContentsEntry> entries,
  int from,
  int to,
  int by,
) => entries.getRange(from, to).map((entry) => entry.at(entry.level + by));
