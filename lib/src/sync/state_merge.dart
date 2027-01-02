/// Merges for the library state files (`libraryStateFiles`): two JSON
/// objects, where a line merge could break the syntax and a whole-file
/// "newest wins" drops whatever the older side changed, and the personal
/// dictionary, a set of words.
///
/// Pure: the engine reads both sides and the base, and writes the result.
library;

import 'dart:convert';

import 'package:niman/src/sync/activity_merge.dart';

/// `.niman/settings.json` merged key by key over [base], the content both
/// sides last agreed on (null when there is none).
///
/// A key only one side changed (added, edited or removed) takes that
/// side; a key both changed differently takes the side whose file is
/// newer ([localNewer]). Without a base nothing says which side changed
/// a key, so a key one side has and the other lacks is kept, and a key
/// both have with different values takes the newer side.
///
/// Returns the merged file text (two-space indent, final newline, local
/// key order first), or null when a side does not parse as a JSON object
/// — then only the whole file can be chosen.
String? mergeSettingsJson({
  required String? base,
  required String local,
  required String remote,
  required bool localNewer,
}) {
  final l = _object(local);
  final r = _object(remote);
  if (l == null || r == null) return null;
  final b = base == null ? null : _object(base);
  final merged = <String, Object?>{};
  for (final key in {...l.keys, ...r.keys}) {
    final pick = _pick(
      key,
      local: l,
      remote: r,
      base: b,
      localNewer: localNewer,
    );
    if (key == 'catalogs') {
      final catalogs = _mergeCatalogs(l[key], r[key], b?[key], localNewer);
      if (catalogs != null) {
        if (catalogs.isNotEmpty) merged[key] = catalogs;
        continue;
      }
    }
    if (key == 'activity') {
      final choice = _mergeActivityChoice(l[key], r[key], b, localNewer);
      if (choice != null) {
        merged[key] = choice;
        continue;
      }
    }
    if (pick.present) merged[key] = pick.value;
  }
  return _encode(merged);
}

/// The `activity` of `.niman/settings.json` (#1576), the answer that turns
/// the record on, merged kind by kind over [base]'s: two devices that answer
/// the same on two days agree ([mergeActivityChoice]).
Map<String, Object?>? _mergeActivityChoice(
  Object? local,
  Object? remote,
  Map<String, Object?>? base,
  bool localNewer,
) {
  Map<String, Object?> on(Object? choice) => {
    for (final MapEntry(:key, :value) in _entries(choice).entries)
      key: value is Map ? value['on'] : value,
  };
  return mergeActivityChoice(
    local,
    remote,
    (kind) => _pick(
      kind,
      local: on(local),
      remote: on(remote),
      base: base == null ? null : on(base['activity']),
      localNewer: localNewer,
    ).value,
  );
}

/// The `catalogs` of `.niman/settings.json` (#1520) merged catalog by
/// catalog, and inside one field by field, over [base]'s: two devices that
/// add a catalog each, or rename one while the other changes its address,
/// keep both, where the key as a whole would be a conflict. A side without
/// the key is a side without catalogs.
///
/// Null when a value is neither absent nor an object: the key is then
/// merged as any other.
Map<String, Object?>? _mergeCatalogs(
  Object? local,
  Object? remote,
  Object? base,
  bool localNewer,
) {
  if ((local != null && local is! Map) || (remote != null && remote is! Map)) {
    return null;
  }
  final l = _entries(local);
  final r = _entries(remote);
  final b = base is Map ? _entries(base) : null;
  final merged = <String, Object?>{};
  for (final id in {...l.keys, ...r.keys}) {
    final pick = _pick(
      id,
      local: l,
      remote: r,
      base: b,
      localNewer: localNewer,
    );
    if (!pick.present) continue;
    final mine = l[id];
    final theirs = r[id];
    merged[id] =
        mine is Map &&
            theirs is Map &&
            !_same((present: true, value: mine), (present: true, value: theirs))
        ? _mergeFields(mine, theirs, b?[id], localNewer)
        : pick.value;
  }
  return merged;
}

/// One catalog changed on both sides, merged field by field.
Map<String, Object?> _mergeFields(
  Map<Object?, Object?> local,
  Map<Object?, Object?> remote,
  Object? base,
  bool localNewer,
) {
  final l = _entries(local);
  final r = _entries(remote);
  final b = base is Map ? _entries(base) : null;
  final merged = <String, Object?>{};
  for (final field in {...l.keys, ...r.keys}) {
    final pick = _pick(
      field,
      local: l,
      remote: r,
      base: b,
      localNewer: localNewer,
    );
    if (pick.present) merged[field] = pick.value;
  }
  return merged;
}

/// [value]'s entries with their keys as text; none for anything that is not
/// an object.
Map<String, Object?> _entries(Object? value) => value is Map
    ? {for (final e in value.entries) e.key.toString(): e.value}
    : const {};

/// `.niman/reading.json` (#281) merged book by book over [base], as
/// [mergeSettingsJson] merges keys, except where both sides moved on in
/// the same book: there the later reading wins, by the entries' own
/// times, not the whole file's — the file is written for every book
/// read, so its date says nothing of any one of them.
///
/// A PDF's look-up `language` (the dictionary's, chosen in its panel) is
/// not a place and has no time of its own, so it does not follow the later
/// reading: the entry that wins keeps its own, and takes the other side's
/// when it has none. A language chosen on one device and a page turned on
/// the other both land.
///
/// The `comic` choice made for a comic (#1420) has a time of its own, `at`
/// inside it, and does not follow the later reading either: the later choice
/// of the two sides wins, whichever side's place does. A choice cleared is a
/// choice with only that time, so it outdates an older one on the other side;
/// a choice with no time, written before there was one, is the epoch.
///
/// Returns null when a side does not parse as a JSON object.
String? mergeReadingJson({
  required String? base,
  required String local,
  required String remote,
}) {
  final l = _object(local);
  final r = _object(remote);
  if (l == null || r == null) return null;
  final b = base == null ? null : _object(base);
  final merged = <String, Object?>{};
  for (final key in {...l.keys, ...r.keys}) {
    final pick = _pick(
      key,
      local: l,
      remote: r,
      base: b,
      localNewer: !_readAt(r[key]).isAfter(_readAt(l[key])),
    );
    if (pick.present) {
      merged[key] = _withKept(pick.value, [l[key], r[key]]);
    }
  }
  return _encode(merged);
}

/// `.niman/books.json` (#1521) merged book by book over [base], as
/// [mergeSettingsJson] merges keys: a book only one side changed (added,
/// moved away, dropped) takes that side, and where both changed the same one
/// the later `at`, the time the file was taken from its catalog, wins. Two
/// devices that download two books never conflict. The books that are no
/// duplicates (`.niman/book-duplicates.json`) merge by the same rule.
///
/// Returns null when a side does not parse as a JSON object.
String? mergeBooksJson({
  required String? base,
  required String local,
  required String remote,
}) {
  final l = _object(local);
  final r = _object(remote);
  if (l == null || r == null) return null;
  final b = base == null ? null : _object(base);
  final merged = <String, Object?>{};
  for (final key in {...l.keys, ...r.keys}) {
    final pick = _pick(
      key,
      local: l,
      remote: r,
      base: b,
      localNewer: !_readAt(r[key]).isAfter(_readAt(l[key])),
    );
    if (pick.present) merged[key] = pick.value;
  }
  return _encode(merged);
}

/// [entry] with the `language` the first of [others] that has one holds,
/// when it has none itself, and the later `comic` choice of [entry] and
/// [others].
Object? _withKept(Object? entry, List<Object?> others) {
  if (entry is! Map) return entry;
  var kept = entry;
  if (_languageOf(entry) == null) {
    for (final other in others) {
      if (_languageOf(other) case final language?) {
        kept = {...kept, 'language': language};
        break;
      }
    }
  }
  Map<Object?, Object?>? latest;
  for (final side in [entry, ...others]) {
    final comic = side is Map ? side['comic'] : null;
    if (comic is! Map || comic.isEmpty) continue;
    if (latest == null || _choiceAt(comic).isAfter(_choiceAt(latest))) {
      latest = comic;
    }
  }
  return latest == null ? kept : {...kept, 'comic': latest};
}

/// The language [entry] holds; null when it has none.
String? _languageOf(Object? entry) {
  final value = entry is Map ? entry['language'] : null;
  return value is String && value.isNotEmpty ? value : null;
}

/// When a comic choice was made; the epoch for one that does not say.
DateTime _choiceAt(Map<Object?, Object?> choice) =>
    DateTime.tryParse('${choice['at']}') ?? DateTime.utc(1970);

/// When a reading entry was written; the epoch for one that does not say.
DateTime _readAt(Object? entry) =>
    (entry is Map ? DateTime.tryParse('${entry['at']}') : null) ??
    DateTime.utc(1970);

/// `.niman/review.json` (#533) merged card by card over [base], the
/// content both sides last agreed on (null when there is none), as
/// [mergeReadingJson] merges book by book: a card only one side changed
/// (graded, added or dropped) takes that side, and where both graded it
/// the later review wins, by the entries' own `at`, not the file's. So
/// two devices studying two decks, or one deck on two days, never
/// conflict.
///
/// A card both sides graded since the base keeps the earlier of their
/// `first` dates (the day it was first shown, which counts toward the day's
/// limit of new cards). A card only one side changed is that side's whole,
/// `first` included: a deck reset and studied again is new on that day.
///
/// A card suspended or buried (#1484) has its hold apart from its review: of
/// the two sides that both changed a card, the later review is kept whole
/// and the hold is the one with the later `held`, so a card suspended on one
/// device and graded on the other keeps both.
///
/// A note is the map of its cards: a note one side lacks is a side with no
/// cards, so a card present on one side only is kept when the other never
/// had it (the base lacks it, or there is no base), and dropped when the
/// other side dropped it (the note was deleted or reset) and this side
/// did not review it since. A note left with no card is left out.
///
/// Returns null when a side does not parse as a JSON object.
String? mergeReviewJson({
  required String? base,
  required String local,
  required String remote,
}) {
  final l = _object(local);
  final r = _object(remote);
  if (l == null || r == null) return null;
  final b = base == null ? null : _object(base);
  final merged = <String, Object?>{};
  for (final note in {...l.keys, ...r.keys}) {
    final mine = _cards(l[note]);
    final theirs = _cards(r[note]);
    final agreed = b == null ? null : _cards(b[note]);
    final cards = <String, Object?>{};
    for (final key in {...mine.keys, ...theirs.keys}) {
      final pick = _pick(
        key,
        local: mine,
        remote: theirs,
        base: agreed,
        localNewer: !_readAt(theirs[key]).isAfter(_readAt(mine[key])),
      );
      if (!pick.present) continue;
      // The earlier `first` is for a card both sides changed since the base.
      // A side that left it as it was has nothing to say on it: the other
      // side's card wins whole, or a reset deck re-graded here would take its
      // old `first` back from a device that never saw the reset.
      final both =
          mine.containsKey(key) &&
          theirs.containsKey(key) &&
          _changedSince(agreed, key, mine) &&
          _changedSince(agreed, key, theirs);
      cards[key] = both
          ? _withLatestHold(
              _withEarliestFirst(pick.value, mine[key], theirs[key]),
              mine[key],
              theirs[key],
            )
          : pick.value;
    }
    if (cards.isNotEmpty) merged[note] = cards;
  }
  return _encode(merged);
}

/// Whether [side] has the card [key] other than the base [agreed] had it;
/// without a base nothing says it did not.
bool _changedSince(
  Map<String, Object?>? agreed,
  String key,
  Map<String, Object?> side,
) =>
    agreed == null ||
    !_same(
      (present: true, value: side[key]),
      (present: agreed.containsKey(key), value: agreed[key]),
    );

/// The card [picked] with the earlier of the two sides' `first` dates: a
/// card first graded on two devices was first graded on the earlier day,
/// whichever review is the later. ISO dates compare as text.
Object? _withEarliestFirst(Object? picked, Object? mine, Object? theirs) {
  if (picked is! Map) return picked;
  final firsts = [
    for (final card in [mine, theirs])
      if (card is Map && card['first'] is String) card['first']! as String,
  ]..sort();
  if (firsts.isEmpty || picked['first'] == firsts.first) return picked;
  return {...picked, 'first': firsts.first};
}

/// The keys of a card that say it is suspended or buried (#1484): the hold,
/// merged apart from the review, by its own time `held`.
const List<String> _holdKeys = ['suspended', 'buried', 'held'];

/// The card [picked], the later review of the two sides, with the hold of
/// the side that changed it last: a card suspended on one device and
/// graded on the other keeps both. A side with no `held` has not held the
/// card, and is the epoch; a tie leaves the picked card's own.
Object? _withLatestHold(Object? picked, Object? mine, Object? theirs) {
  if (picked is! Map || mine is! Map || theirs is! Map) return picked;
  final local = _heldAt(mine);
  final remote = _heldAt(theirs);
  final Map<Object?, Object?> side;
  if (local.isAfter(remote)) {
    side = mine;
  } else if (remote.isAfter(local)) {
    side = theirs;
  } else {
    return picked;
  }
  return {
    for (final entry in picked.entries)
      if (!_holdKeys.contains(entry.key)) entry.key: entry.value,
    for (final key in _holdKeys)
      if (side.containsKey(key)) key: side[key],
  };
}

/// When a card's hold last changed; the epoch for one never held.
DateTime _heldAt(Map<Object?, Object?> card) =>
    DateTime.tryParse('${card['held']}') ?? DateTime.utc(1970);

/// A note's cards of a review file; none for an entry that is no object.
Map<String, Object?> _cards(Object? note) => note is Map
    ? {for (final card in note.entries) card.key.toString(): card.value}
    : <String, Object?>{};

/// `.niman/counters.json` merged: every counter is the highest either
/// side reached, so a number a template already handed out on one device
/// is never handed out again on the other.
///
/// Counters only grow, so no base is needed. Returns null when a side
/// does not parse as a JSON object.
String? mergeCountersJson({required String local, required String remote}) {
  final l = _object(local);
  final r = _object(remote);
  if (l == null || r == null) return null;
  final merged = <String, Object?>{};
  for (final key in {...l.keys, ...r.keys}) {
    final a = l[key];
    final b = r[key];
    merged[key] = switch ((a, b)) {
      (final int x, final int y) => x > y ? x : y,
      (final int x, _) => x,
      (_, final int y) => y,
      _ => a ?? b,
    };
  }
  return _encode(merged);
}

/// `.niman/activity.json` (#1576) merged entry by entry over [base], the
/// content both sides last agreed on (null when there is none): each device
/// writes its own entries, and both sides' are in ([mergeActivityEntries]).
///
/// Null when a side does not parse as a JSON object.
String? mergeActivityJson({
  required String? base,
  required String local,
  required String remote,
}) {
  final l = _object(local);
  final r = _object(remote);
  if (l == null || r == null) return null;
  return _encode(
    mergeActivityEntries(
      base: base == null ? null : _object(base),
      local: l,
      remote: r,
    ),
  );
}

/// `.niman/dictionary.txt` merged word by word over [base], the list both
/// sides last agreed on (null when there is none): a word either side
/// added is in, a word either side removed is out. Without a base it is
/// the union.
///
/// Words compare case-insensitively, as the spell check reads them; the
/// form kept is this device's, else the server's. Returns one word per
/// line, local order first, with a final newline (empty for no words).
String mergeWordList({
  required String? base,
  required String local,
  required String remote,
}) {
  List<String> words(String text) => [
    for (final line in text.split('\n'))
      if (line.trim().isNotEmpty) line.trim(),
  ];
  final l = words(local);
  final r = words(remote);
  final inBase = {for (final w in words(base ?? '')) w.toLowerCase()};
  final inRemote = {for (final w in r) w.toLowerCase()};
  final seen = <String>{};
  final merged = [
    for (final w in l)
      if ((inRemote.contains(w.toLowerCase()) ||
              !inBase.contains(w.toLowerCase())) &&
          seen.add(w.toLowerCase()))
        w,
    for (final w in r)
      if (!inBase.contains(w.toLowerCase()) && seen.add(w.toLowerCase())) w,
  ];
  return merged.isEmpty ? '' : '${merged.join('\n')}\n';
}

/// One key's value in the merge; `present` false drops the key.
({bool present, Object? value}) _pick(
  String key, {
  required Map<String, Object?> local,
  required Map<String, Object?> remote,
  required Map<String, Object?>? base,
  required bool localNewer,
}) {
  final inLocal = local.containsKey(key);
  final inRemote = remote.containsKey(key);
  final mine = (present: inLocal, value: local[key]);
  final theirs = (present: inRemote, value: remote[key]);
  if (_same(mine, theirs)) return mine;
  if (base != null) {
    final agreed = (present: base.containsKey(key), value: base[key]);
    if (_same(mine, agreed)) return theirs;
    if (_same(theirs, agreed)) return mine;
  } else {
    if (!inRemote) return mine;
    if (!inLocal) return theirs;
  }
  return localNewer ? mine : theirs;
}

bool _same(
  ({bool present, Object? value}) a,
  ({bool present, Object? value}) b,
) =>
    a.present == b.present &&
    (!a.present || jsonEncode(a.value) == jsonEncode(b.value));

Map<String, Object?>? _object(String text) {
  try {
    final decoded = jsonDecode(text);
    if (decoded is! Map) return null;
    return {
      for (final entry in decoded.entries) entry.key.toString(): entry.value,
    };
  } on FormatException {
    return null;
  }
}

String _encode(Map<String, Object?> json) =>
    '${const JsonEncoder.withIndent('  ').convert(json)}\n';
