/// One change of a whiteboard's file (#1608): any number of cards and arrows
/// changed, added, taken out and put in order, written in one pass and read
/// back once. Every other byte of the file stays.
library;

import 'package:niman/src/whiteboard/json_entries.dart';
import 'package:niman/src/whiteboard/json_raw.dart';
import 'package:niman/src/whiteboard/json_spans.dart';
import 'package:niman/src/whiteboard/whiteboard_document.dart';
import 'package:niman/src/whiteboard/whiteboard_items.dart';
import 'package:niman/src/whiteboard/whiteboard_style.dart';

/// An edit that cannot be made: an id that is not there or is written twice,
/// a required field left empty, or a malformed whiteboard.
final class WhiteboardEditException implements Exception {
  /// The failure [message].
  const new(this.message);

  /// What is wrong.
  final String message;

  @override
  String toString() => 'Whiteboard edit: $message';
}

/// A card or an arrow as it is to be written.
final class WhiteboardItem {
  /// The one at [index] of the file as it was, with [fields] changed (null
  /// takes a field out), or written as [source] in its place.
  const new kept(int this.index, [this.fields = const {}, this.source]);

  /// A new one of [fields], or written as [source].
  const new added(this.fields, {this.source}) : index = null;

  /// Where it was, or null for a new one.
  final int? index;

  /// What changes in it, or what it is.
  final Map<String, Object?> fields;

  /// The JSON of one that is already written, or null.
  final String? source;
}

/// [document] with its cards replaced by [nodes] and its arrows by [edges],
/// in the order given, and with the fields of [root] changed at its top
/// level; a list left out changes nothing. Answers [document] itself when
/// that is what it already says.
///
/// Throws [WhiteboardEditException] when what comes out would not be a
/// whiteboard, or would repeat an id that is not repeated now.
WhiteboardDocument rewriteWhiteboard(
  WhiteboardDocument document, {
  List<WhiteboardItem>? nodes,
  List<WhiteboardItem>? edges,
  Map<String, Object?> root = const {},
}) {
  final text = document.text;
  final object = document.root;
  final style = WhiteboardStyle.of(text, object);
  final values = <String, String>{};
  final arrays = <(String, List<WhiteboardItem>?, Set<String>)>[
    ('nodes', nodes, const {'x', 'y', 'width', 'height'}),
    ('edges', edges, const {}),
  ];
  for (final (key, items, whole) in arrays) {
    if (items == null) continue;
    final member = object.member(key)?.value;
    final array = member is JsonSpannedArray ? member : null;
    final next = _array(text, array, items, style, whole);
    if (next != null) values[key] = next;
  }
  for (final MapEntry(:key, :value) in root.entries) {
    if (value != null) values[key] = _encoded(value);
  }
  final removed = {
    for (final MapEntry(:key, :value) in root.entries)
      if (value == null) key,
  };
  final entries = _members(text, object, values, removed, style.rootMember);
  if (entries == null) return document;
  final out = StringBuffer(text.substring(0, object.start));
  writeJsonEntries(
    out,
    text,
    start: object.start,
    end: object.end,
    spans: memberSpans(object),
    entries: entries,
    gaps: style.rootGaps(object),
  );
  out.write(text.substring(object.end));
  final WhiteboardDocument result;
  try {
    result = WhiteboardDocument.parse(out.toString());
  } on WhiteboardParseException catch (error) {
    throw WhiteboardEditException('not a whiteboard any more: $error');
  }
  final repeated = result.duplicateIds.difference(document.duplicateIds);
  if (repeated.isNotEmpty) {
    throw WhiteboardEditException('the id "${repeated.first}" is taken');
  }
  return result;
}

/// The array of [items] in place of [array], or null when it is the same.
String? _array(
  String text,
  JsonSpannedArray? array,
  List<WhiteboardItem> items,
  WhiteboardStyle style,
  Set<String> whole,
) {
  final was = array?.items ?? const <JsonSpanned>[];
  var same = items.length == was.length;
  final entries = <JsonEntry>[];
  for (final (at, item) in items.indexed) {
    final index = item.index;
    if (index == null) {
      same = false;
      entries.add(
        JsonEntry.added(
          item.source ??
              style.item({
                for (final MapEntry(:key, :value) in item.fields.entries)
                  key: whole.contains(key) ? _whole(value) : _finite(value),
              }, array),
        ),
      );
      continue;
    }
    final next =
        item.source ??
        _object(text, was[index] as JsonSpannedObject, item.fields, whole);
    if (next != null || index != at) same = false;
    entries.add(JsonEntry.kept(index, next));
  }
  if (same) return null;
  final out = StringBuffer();
  if (array == null) {
    writeJsonEntries(
      out,
      '[]',
      start: 0,
      end: 2,
      spans: const [],
      entries: entries,
      gaps: style.arrayGaps(null),
    );
  } else {
    writeJsonEntries(
      out,
      text,
      start: array.start,
      end: array.end,
      spans: itemSpans(array),
      entries: entries,
      gaps: style.arrayGaps(array),
    );
  }
  return out.toString();
}

/// [object] with [fields] changed, or null when they say what it says. The
/// numbers of the fields in [whole] are written without a fraction.
String? _object(
  String text,
  JsonSpannedObject object,
  Map<String, Object?> fields,
  Set<String> whole,
) {
  if (fields.isEmpty) return null;
  final values = <String, String>{};
  final removed = <String>{};
  for (final MapEntry(:key, :value) in fields.entries) {
    if (value == null) {
      removed.add(key);
      continue;
    }
    final now = object.member(key)?.value;
    if (now != null) {
      final was = jsonValueOf(now);
      // Compared before it is rounded too: a number nobody changed is not
      // written again, whatever it looks like.
      if (sameJson(was, value is JsonRaw ? value.value : value)) continue;
      if (whole.contains(key) && sameJson(was, _whole(value))) continue;
    }
    values[key] = _encoded(whole.contains(key) ? _whole(value) : value);
  }
  final last = object.members.last;
  final colon = text.substring(last.keyEnd, last.value.start);
  final entries = _members(
    text,
    object,
    values,
    removed,
    (key, value) => '${encodeJson(key)}$colon$value',
  );
  if (entries == null) return null;
  final spans = memberSpans(object);
  final open = text.substring(object.start + 1, spans.first.start);
  final out = StringBuffer();
  writeJsonEntries(
    out,
    text,
    start: object.start,
    end: object.end,
    spans: spans,
    entries: entries,
    gaps: (
      open: open,
      between: spans.length > 1
          ? text.substring(spans[spans.length - 2].end, spans.last.start)
          : ',$open',
      close: '',
    ),
  );
  return out.toString();
}

/// The members of [object] with [values] in place and [removed] gone, new
/// ones last; null when nothing changes.
List<JsonEntry>? _members(
  String text,
  JsonSpannedObject object,
  Map<String, String> values,
  Set<String> removed,
  String Function(String key, String value) write,
) {
  var same = true;
  final entries = <JsonEntry>[];
  final left = {...values};
  for (final (at, member) in object.members.indexed) {
    // Every one of a repeated key, or the one before would come back.
    if (removed.contains(member.key)) {
      same = false;
      continue;
    }
    final value = identical(object.member(member.key), member)
        ? left.remove(member.key)
        : null;
    if (value == null) {
      entries.add(JsonEntry.kept(at));
      continue;
    }
    same = false;
    entries.add(
      JsonEntry.kept(
        at,
        '${text.substring(member.keyStart, member.value.start)}$value',
      ),
    );
  }
  for (final MapEntry(:key, :value) in left.entries) {
    same = false;
    entries.add(JsonEntry.added(write(key, value)));
  }
  return same ? null : entries;
}

/// A place or a size as it is written: JSON Canvas has whole numbers.
Object? _whole(Object? value) =>
    value is double && value.isFinite ? value.roundToDouble() : _finite(value);

Object? _finite(Object? value) => value is double && !value.isFinite
    ? throw WhiteboardEditException('$value is not a JSON number')
    : value;

String _encoded(Object? value) => encodeJson(_finite(value));
