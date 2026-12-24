/// The fields of a card or an arrow in a merge (#1613), and which of two
/// devices' changes to them stays.
library;

import 'package:niman/src/whiteboard/json_raw.dart';
import 'package:niman/src/whiteboard/json_spans.dart';
import 'package:niman/src/whiteboard/whiteboard_items.dart';

/// The fields of one item, by name. A field that is not there has no entry,
/// and one written as `null` has: they are not the same file.
typedef MergeFields = Map<String, JsonRaw>;

/// A card or an arrow of one device's file.
final class MergeItem {
  /// The item at [index] of its array: [fields], written as [source].
  const new(this.index, this.fields, this.source);

  /// The item [value] is, at [index] of its array, in the file [text].
  factory of(String text, JsonSpannedObject value, int index) => MergeItem(
    index,
    fieldsOf(text, value),
    text.substring(value.start, value.end),
  );

  /// Where it is in its array.
  final int index;

  /// Its fields.
  final MergeFields fields;

  /// Its JSON.
  final String source;

  /// The string in the field [key], or null.
  String? string(String key) => switch (fields[key]?.value) {
    final String value => value,
    _ => null,
  };

  /// The number in the field [key]; every place and size is one.
  double number(String key) => (fields[key]!.value! as num).toDouble();

  /// This item with [changes] over its fields.
  MergeItem changed(MergeFields changes) =>
      MergeItem(index, {...fields, ...changes}, source);
}

/// The members of [object], in the file [text]; the last of a repeated one.
MergeFields fieldsOf(String text, JsonSpannedObject object) => {
  for (final member in object.members)
    member.key: JsonRaw(
      text.substring(member.value.start, member.value.end),
      jsonValueOf(member.value),
    ),
};

/// [value] as a field.
JsonRaw rawField(Object value) => JsonRaw(encodeJson(value), value);

/// Whether [a] and [b] say the same in the fields [keys].
bool sameFields(MergeFields? a, MergeFields? b, Iterable<String> keys) {
  for (final key in keys) {
    final one = a?[key];
    final other = b?[key];
    if ((one == null) != (other == null)) return false;
    if (one != null && !sameJson(one.value, other!.value)) return false;
  }
  return true;
}

/// Whether [a] and [b] say the same in every field.
bool sameItem(MergeFields a, MergeFields b) =>
    sameFields(a, b, {...a.keys, ...b.keys});

/// Fields that are one value: a place taken half from one device and half
/// from the other is where neither of them put the card.
List<Set<String>> unitsOf(Iterable<String> keys, List<Set<String>> together) =>
    [
      ...together,
      for (final key in keys)
        if (!together.any((unit) => unit.contains(key))) {key},
    ];

/// Which side's [unit] stays: the one that changed it, and this device's
/// when both did.
bool takesRemote(
  Set<String> unit, {
  required MergeFields? base,
  required MergeFields local,
  required MergeFields remote,
}) {
  if (sameFields(local, remote, unit)) return false;
  // Added on both devices: what only the other one says is kept.
  if (base == null) return !unit.any(local.containsKey);
  return sameFields(local, base, unit);
}
