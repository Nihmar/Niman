/// The edits a whiteboard makes to a `.canvas` file (#1608): each a text in
/// and a text out, changing only the spans it touches.
///
/// Every other byte of the file stays — order, spacing, line endings and
/// unknown fields and node types included. An edit that changes nothing
/// returns the same [String]. A node or edge that is not there, or that is
/// repeated, throws [WhiteboardEditException].
library;

import 'dart:convert';

import 'package:niman/src/whiteboard/json_spans.dart';
import 'package:niman/src/whiteboard/whiteboard_document.dart';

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

/// Adds [node] to the whiteboard [text], keeping every other byte.
String addNode(String text, WhiteboardNode node) {
  if (node.id.isEmpty) throw const WhiteboardEditException('empty id');
  _checkNodeFields(node.toJson());
  final document = _read(text);
  if (_allIds(document).contains(node.id)) {
    throw WhiteboardEditException('the id "${node.id}" is already taken');
  }
  return _addItem(text, 'nodes', _encode(node.toJson()));
}

/// Adds [edge] to the whiteboard [text], keeping every other byte.
String addEdge(String text, WhiteboardEdge edge) {
  if (edge.id.isEmpty) throw const WhiteboardEditException('empty id');
  _checkEdgeFields(edge.toJson());
  final document = _read(text);
  if (_allIds(document).contains(edge.id)) {
    throw WhiteboardEditException('the id "${edge.id}" is already taken');
  }
  return _addItem(text, 'edges', _encode(edge.toJson()));
}

/// Changes the fields of the node with [id] in [text].
///
/// A value that is null takes an optional field out; the required fields
/// (`id`, `type`, `x`, `y`, `width`, `height`) cannot be taken out. A field
/// the node did not have is added at the end of its object; a field it had
/// has only its value replaced. Unknown fields can be changed too.
String setNodeFields(String text, String id, Map<String, Object?> fields) {
  var result = text;
  for (final change in fields.entries) {
    final document = _read(result);
    final object = _nodeObject(result, id, document);
    if (change.value == null) {
      if (_requiredNodeKeys.contains(change.key)) {
        throw WhiteboardEditException('"${change.key}" cannot be taken out');
      }
      if (_typeRequiredKey(document.node(id)!.type) == change.key) {
        throw WhiteboardEditException(
          '"${change.key}" cannot be taken out of a ${document.node(id)!.type}',
        );
      }
    }
    result = _setObjectField(
      result,
      object,
      change.key,
      change.value,
      _encode(change.value),
    );
  }
  return result;
}

/// Changes the fields of the edge with [id] in [text], as [setNodeFields]
/// changes a node's.
String setEdgeFields(String text, String id, Map<String, Object?> fields) {
  var result = text;
  for (final change in fields.entries) {
    final document = _read(result);
    final object = _edgeObject(result, id, document);
    if (change.value == null) {
      if (_requiredEdgeKeys.contains(change.key)) {
        throw WhiteboardEditException('"${change.key}" cannot be taken out');
      }
    }
    result = _setObjectField(
      result,
      object,
      change.key,
      change.value,
      _encode(change.value),
    );
  }
  return result;
}

/// Moves the node [id] to [x], [y].
String moveNode(
  String text,
  String id, {
  required double x,
  required double y,
}) => setNodeFields(text, id, {'x': x, 'y': y});

/// Resizes the node [id] to [width] by [height].
String resizeNode(
  String text,
  String id, {
  required double width,
  required double height,
}) => setNodeFields(text, id, {'width': width, 'height': height});

/// Takes the node [id] out of [text], and every arrow that touched it.
String removeNode(String text, String id) {
  final document = _read(text);
  _requireUnique(document, id);
  if (document.node(id) == null) {
    throw WhiteboardEditException('there is no node "$id"');
  }
  final result = _removeItem(
    text,
    'nodes',
    'there is no node "$id"',
    (object) => _idMatches(object, id),
  );
  // The arrows to a node that is gone would point at nothing.
  return _removeEdgeItems(result, (object) {
    final from = object.member('fromNode')?.value;
    final to = object.member('toNode')?.value;
    return (from is JsonSpannedString && from.value == id) ||
        (to is JsonSpannedString && to.value == id);
  });
}

/// Takes the arrow [id] out of [text].
String removeEdge(String text, String id) {
  final document = _read(text);
  _requireUnique(document, id);
  if (document.edge(id) == null) {
    throw WhiteboardEditException('there is no edge "$id"');
  }
  return _removeItem(
    text,
    'edges',
    'there is no edge "$id"',
    (object) => _idMatches(object, id),
  );
}

bool _idMatches(JsonSpannedObject object, String id) {
  final member = object.member('id');
  return member?.value is JsonSpannedString &&
      (member!.value as JsonSpannedString).value == id;
}

/// Brings the node [id] to the front (on top) of [text], or sends it to the
/// back when [front] is false.
String orderNode(String text, String id, {bool front = true}) =>
    _orderItem(text, 'nodes', id, front: front);

/// Brings the arrow [id] to the front of [text], or sends it to the back
/// when [front] is false.
String orderEdge(String text, String id, {bool front = true}) =>
    _orderItem(text, 'edges', id, front: front);

/// The node in [text] with [id], or null; throws when the id is repeated.
WhiteboardNode? nodeOf(String text, String id) {
  final document = WhiteboardDocument.parse(text);
  if (document.duplicateIds.contains(id)) {
    throw WhiteboardEditException('the id "$id" is repeated');
  }
  return document.node(id);
}

/// The edge in [text] with [id], or null; throws when the id is repeated.
WhiteboardEdge? edgeOf(String text, String id) {
  final document = WhiteboardDocument.parse(text);
  if (document.duplicateIds.contains(id)) {
    throw WhiteboardEditException('the id "$id" is repeated');
  }
  return document.edge(id);
}

const Set<String> _requiredNodeKeys = {
  'id',
  'type',
  'x',
  'y',
  'width',
  'height',
};

const Set<String> _requiredEdgeKeys = {'id', 'fromNode', 'toNode'};

String? _typeRequiredKey(String type) => switch (type) {
  'text' => 'text',
  'file' => 'file',
  'link' => 'url',
  _ => null,
};

WhiteboardDocument _read(String text) {
  try {
    return WhiteboardDocument.parse(text);
  } on WhiteboardParseException catch (error) {
    throw WhiteboardEditException('the file is not a whiteboard: $error');
  }
}

Set<String> _allIds(WhiteboardDocument document) => {
  for (final node in document.nodes) node.id,
  for (final edge in document.edges) edge.id,
};

void _checkNodeFields(Map<String, Object?> fields) {
  for (final key in _requiredNodeKeys) {
    if (fields[key] == null) {
      throw WhiteboardEditException('a node needs "$key"');
    }
  }
  final type = fields['type'];
  final required = type is String ? _typeRequiredKey(type) : null;
  if (required != null && fields[required] == null) {
    throw WhiteboardEditException('a $type card needs "$required"');
  }
}

void _checkEdgeFields(Map<String, Object?> fields) {
  for (final key in _requiredEdgeKeys) {
    if (fields[key] == null) {
      throw WhiteboardEditException('an edge needs "$key"');
    }
  }
}

/// The object of the node [id] in [text], parsed from its spans.
JsonSpannedObject _nodeObject(
  String text,
  String id,
  WhiteboardDocument document,
) {
  _requireUnique(document, id);
  final array = _array(text, 'nodes');
  final object = _findObject(array, 'id', id);
  if (object == null) {
    throw WhiteboardEditException('there is no node "$id"');
  }
  return object;
}

JsonSpannedObject _edgeObject(
  String text,
  String id,
  WhiteboardDocument document,
) {
  _requireUnique(document, id);
  final array = _array(text, 'edges');
  final object = _findObject(array, 'id', id);
  if (object == null) {
    throw WhiteboardEditException('there is no edge "$id"');
  }
  return object;
}

void _requireUnique(WhiteboardDocument document, String id) {
  if (document.duplicateIds.contains(id)) {
    throw WhiteboardEditException('the id "$id" is repeated');
  }
}

JsonSpannedObject _root(String text) {
  final root = parseJsonSpans(text);
  if (root is! JsonSpannedObject) {
    throw const WhiteboardEditException('the document is not an object');
  }
  return root;
}

JsonSpannedArray? _maybeArray(String text, String key) {
  final member = _root(text).member(key);
  if (member == null) return null;
  final value = member.value;
  if (value is! JsonSpannedArray) {
    throw WhiteboardEditException('"$key" is not an array');
  }
  return value;
}

JsonSpannedArray _array(String text, String key) {
  final array = _maybeArray(text, key);
  if (array == null) {
    throw WhiteboardEditException('the whiteboard has no "$key"');
  }
  return array;
}

JsonSpannedObject? _findObject(JsonSpannedArray array, String key, String id) {
  for (final item in array.items) {
    if (item is! JsonSpannedObject) continue;
    final member = item.member(key);
    if (member?.value case final JsonSpannedString value
        when value.value == id) {
      return item;
    }
  }
  return null;
}

/// Sets, adds or removes the [key] of [object] in [text].
String _setObjectField(
  String text,
  JsonSpannedObject object,
  String key,
  Object? value,
  String encoded,
) {
  final member = object.member(key);
  if (member == null) {
    if (value == null) return text;
    return _insertMember(text, object, key, encoded);
  }
  if (value == null) return _removeMember(text, object, member);
  if (_sameValue(member.value, value)) return text;
  return text.replaceRange(member.value.start, member.value.end, encoded);
}

bool _sameValue(JsonSpanned span, Object? value) => switch (span) {
  JsonSpannedString() => span.value == value,
  JsonSpannedNumber() => value is num && span.value == value,
  JsonSpannedBool() => value is bool && span.value == value,
  JsonSpannedNull() => value == null,
  JsonSpannedArray() =>
    value is List && _encode(_valueOf(span)) == _encode(value),
  JsonSpannedObject() =>
    value is Map && _encode(_valueOf(span)) == _encode(value),
};

String _removeMember(String text, JsonSpannedObject object, JsonMember member) {
  final members = object.members;
  final index = members.indexOf(member);
  if (index < 0) throw const WhiteboardEditException('field is not there');
  if (members.length == 1) {
    return text.replaceRange(member.keyStart, member.value.end, '');
  }
  if (index < members.length - 1) {
    return text.replaceRange(member.keyStart, members[index + 1].keyStart, '');
  }
  return text.replaceRange(members[index - 1].value.end, member.value.end, '');
}

String _insertMember(
  String text,
  JsonSpannedObject object,
  String key,
  String encoded,
) {
  final members = object.members;
  if (members.isEmpty) {
    final field = '${_encode(key)}: $encoded';
    final inner = text.substring(object.start + 1, object.end - 1);
    if (inner.contains('\n')) {
      final indent = _closingIndent(text, object.end - 1);
      return text.replaceRange(
        object.start + 1,
        object.start + 1,
        '\n$indent  $field',
      );
    }
    return text.replaceRange(
      object.start + 1,
      object.start + 1,
      inner.trim().isEmpty ? field : ' $field',
    );
  }
  final last = members.last;
  final gap = text.substring(last.keyEnd, last.value.start);
  final field = '${_encode(key)}$gap$encoded';
  final multiLine = text.substring(object.start, last.keyStart).contains('\n');
  if (multiLine) {
    final indent = _lineIndent(text, last.keyStart);
    return text.replaceRange(
      last.value.end,
      last.value.end,
      ',\n$indent$field',
    );
  }
  return text.replaceRange(last.value.end, last.value.end, ', $field');
}

String _addItem(String text, String key, String encoded) {
  final array = _maybeArray(text, key);
  if (array == null) {
    final root = _root(text);
    return _insertMember(text, root, key, '[$encoded]');
  }
  if (array.items.isEmpty) {
    final inner = text.substring(array.start + 1, array.end - 1);
    if (inner.contains('\n')) {
      final indent = _closingIndent(text, array.end - 1);
      return text.replaceRange(
        array.start + 1,
        array.start + 1,
        '\n$indent  $encoded',
      );
    }
    return text.replaceRange(
      array.start + 1,
      array.start + 1,
      inner.trim().isEmpty ? encoded : ' $encoded',
    );
  }
  final last = array.items.last;
  final multiLine = text.substring(array.start, last.start).contains('\n');
  if (multiLine) {
    final indent = _lineIndent(text, last.start);
    return text.replaceRange(last.end, last.end, ',\n$indent$encoded');
  }
  return text.replaceRange(last.end, last.end, ', $encoded');
}

String _removeItem(
  String text,
  String key,
  String notFound,
  bool Function(JsonSpannedObject object) matches,
) {
  final array = _maybeArray(text, key);
  if (array == null) throw WhiteboardEditException(notFound);
  var index = -1;
  for (var i = 0; i < array.items.length; i++) {
    final item = array.items[i];
    if (item is JsonSpannedObject && matches(item)) {
      index = i;
      break;
    }
  }
  if (index < 0) throw WhiteboardEditException(notFound);
  return _removeArrayItem(text, array, index);
}

String _removeEdgeItems(
  String text,
  bool Function(JsonSpannedObject object) matches,
) {
  var result = text;
  while (true) {
    final array = _maybeArray(result, 'edges');
    if (array == null) break;
    var index = -1;
    for (var i = 0; i < array.items.length; i++) {
      final item = array.items[i];
      if (item is JsonSpannedObject && matches(item)) {
        index = i;
        break;
      }
    }
    if (index < 0) break;
    result = _removeArrayItem(result, array, index);
  }
  return result;
}

String _removeArrayItem(String text, JsonSpannedArray array, int index) {
  final items = array.items;
  if (items.length == 1) {
    return text.replaceRange(items[0].start, items[0].end, '');
  }
  if (index < items.length - 1) {
    return text.replaceRange(items[index].start, items[index + 1].start, '');
  }
  return text.replaceRange(items[index - 1].end, items[index].end, '');
}

String _orderItem(String text, String key, String id, {required bool front}) {
  final array = _array(text, key);
  final object = _findObject(array, 'id', id);
  if (object == null) throw WhiteboardEditException('there is no "$id"');
  final items = array.items;
  final index = items.indexOf(object);
  if (items.length < 2) return text;
  if (!front && index == 0) return text;
  if (front && index == items.length - 1) return text;
  final order = [for (var i = 0; i < items.length; i++) i]..removeAt(index);
  // The nodes of a file go from the one at the back to the one on top
  // (JSON Canvas 1.0): the front is the last place.
  if (front) {
    order.add(index);
  } else {
    order.insert(0, index);
  }
  final itemTexts = [
    for (final item in items) text.substring(item.start, item.end),
  ];
  final separators = [
    for (var i = 0; i < items.length - 1; i++)
      text.substring(items[i].end, items[i + 1].start),
  ];
  final buffer = StringBuffer(text.substring(0, array.start + 1))
    ..write(text.substring(array.start + 1, items.first.start));
  for (var i = 0; i < order.length; i++) {
    buffer.write(itemTexts[order[i]]);
    if (i < order.length - 1) buffer.write(separators[i]);
  }
  buffer
    ..write(text.substring(items.last.end, array.end - 1))
    ..write(text.substring(array.end - 1));
  return buffer.toString();
}

String _lineIndent(String text, int offset) {
  final lineStart = text.lastIndexOf('\n', offset > 0 ? offset - 1 : 0);
  final from = lineStart < 0 ? 0 : lineStart + 1;
  var end = from;
  while (end < offset &&
      (text.codeUnitAt(end) == 0x20 || text.codeUnitAt(end) == 0x09)) {
    end++;
  }
  return text.substring(from, end);
}

String _closingIndent(String text, int closingBrace) {
  final lineStart = text.lastIndexOf(
    '\n',
    closingBrace > 0 ? closingBrace - 1 : 0,
  );
  if (lineStart < 0) return '';
  var end = lineStart + 1;
  while (end < closingBrace &&
      (text.codeUnitAt(end) == 0x20 || text.codeUnitAt(end) == 0x09)) {
    end++;
  }
  return text.substring(lineStart + 1, end);
}

String _encode(Object? value) {
  if (value is double && value.isFinite && value == value.truncateToDouble()) {
    return value.toInt().toString();
  }
  return jsonEncode(value);
}

Object? _valueOf(JsonSpanned value) => switch (value) {
  JsonSpannedObject() => <String, Object?>{
    for (final member in value.members) member.key: _valueOf(member.value),
  },
  JsonSpannedArray() => <Object?>[
    for (final item in value.items) _valueOf(item),
  ],
  JsonSpannedString() => value.value,
  JsonSpannedNumber() => value.value,
  JsonSpannedBool() => value.value,
  JsonSpannedNull() => null,
};
