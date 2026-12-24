/// The nodes and edges of a JSON Canvas 1.0 file, read from its spans
/// (#1608): each field checked, and what is wrong said with its place.
library;

import 'package:niman/src/whiteboard/json_spans.dart';
import 'package:niman/src/whiteboard/whiteboard_edge.dart';
import 'package:niman/src/whiteboard/whiteboard_node.dart';

/// Why a whiteboard file could not be read.
final class WhiteboardParseException implements Exception {
  /// The failure at [offset] (or line [line], column [column]).
  const new(this.message, this.offset, this.line, this.column);

  /// What is wrong.
  final String message;

  /// Offset in the file's text.
  final int offset;

  /// One-based line of [offset].
  final int line;

  /// One-based column of [offset].
  final int column;

  @override
  String toString() => 'line $line, column $column: $message';
}

/// The node [value] is, at [path] of the document [text].
WhiteboardNode whiteboardNodeOf(JsonSpanned value, String text, String path) {
  final object = _object(value, text, path);
  String requiredText(String key) => _requiredString(object, key, text, path);
  final id = requiredText('id');
  if (id.isEmpty) throw _field(text, object, 'id', 'must not be empty', path);
  final type = requiredText('type');
  if (type.isEmpty) {
    throw _field(text, object, 'type', 'must not be empty', path);
  }
  double number(String key) => _requiredNumber(object, key, text, path);
  final x = number('x');
  final y = number('y');
  final width = number('width');
  final height = number('height');
  final color = _optionalString(object, 'color', text, path);
  final subpath = _optionalString(object, 'subpath', text, path);
  final textValue = _optionalString(object, 'text', text, path);
  final file = _optionalString(object, 'file', text, path);
  final url = _optionalString(object, 'url', text, path);
  final label = _optionalString(object, 'label', text, path);
  final background = _optionalString(object, 'background', text, path);
  final backgroundStyle = _optionalString(
    object,
    'backgroundStyle',
    text,
    path,
  );
  switch (type) {
    case 'text':
      if (textValue == null) {
        throw _field(text, object, 'text', 'is required for a text card', path);
      }
    case 'file':
      if (file == null) {
        throw _field(text, object, 'file', 'is required for a file card', path);
      }
    case 'link':
      if (url == null) {
        throw _field(text, object, 'url', 'is required for a link card', path);
      }
    case 'group':
      break;
  }
  final known = {
    'id',
    'type',
    'x',
    'y',
    'width',
    'height',
    'color',
    'text',
    'file',
    'subpath',
    'url',
    'label',
    'background',
    'backgroundStyle',
  };
  final extra = <String, Object?>{};
  for (final member in object.members) {
    if (known.contains(member.key)) continue;
    extra[member.key] = jsonValueOf(member.value);
  }
  return WhiteboardNode(
    id: id,
    type: type,
    x: x,
    y: y,
    width: width,
    height: height,
    color: color,
    text: textValue,
    file: file,
    subpath: subpath,
    url: url,
    label: label,
    background: background,
    backgroundStyle: backgroundStyle,
    extra: Map.unmodifiable(extra),
  );
}

/// The edge [value] is, at [path] of the document [text].
WhiteboardEdge whiteboardEdgeOf(JsonSpanned value, String text, String path) {
  final object = _object(value, text, path);
  String requiredText(String key) => _requiredString(object, key, text, path);
  final id = requiredText('id');
  if (id.isEmpty) throw _field(text, object, 'id', 'must not be empty', path);
  final fromNode = requiredText('fromNode');
  final toNode = requiredText('toNode');
  final fromSide = _optionalString(object, 'fromSide', text, path);
  final fromEnd = _optionalString(object, 'fromEnd', text, path);
  final toSide = _optionalString(object, 'toSide', text, path);
  final toEnd = _optionalString(object, 'toEnd', text, path);
  final color = _optionalString(object, 'color', text, path);
  final label = _optionalString(object, 'label', text, path);
  final known = {
    'id',
    'fromNode',
    'fromSide',
    'fromEnd',
    'toNode',
    'toSide',
    'toEnd',
    'color',
    'label',
  };
  final extra = <String, Object?>{};
  for (final member in object.members) {
    if (known.contains(member.key)) continue;
    extra[member.key] = jsonValueOf(member.value);
  }
  return WhiteboardEdge(
    id: id,
    fromNode: fromNode,
    toNode: toNode,
    fromSide: fromSide,
    fromEnd: fromEnd,
    toSide: toSide,
    toEnd: toEnd,
    color: color,
    label: label,
    extra: Map.unmodifiable(extra),
  );
}

JsonSpannedObject _object(JsonSpanned value, String text, String path) {
  if (value is JsonSpannedObject) return value;
  throw whiteboardFailure(text, '$path must be an object', value.start);
}

/// [value] as an array, or a failure that names [path].
JsonSpannedArray whiteboardArrayOf(
  JsonSpanned value,
  String text,
  String path,
) {
  if (value is JsonSpannedArray) return value;
  throw whiteboardFailure(text, '$path must be an array', value.start);
}

String _requiredString(
  JsonSpannedObject object,
  String key,
  String text,
  String path,
) {
  final member = object.member(key);
  if (member == null) {
    throw whiteboardFailure(text, '$path is missing "$key"', object.start);
  }
  final value = member.value;
  if (value is JsonSpannedString) return value.value;
  throw whiteboardFailure(text, '$path.$key must be a string', value.start);
}

double _requiredNumber(
  JsonSpannedObject object,
  String key,
  String text,
  String path,
) {
  final member = object.member(key);
  if (member == null) {
    throw whiteboardFailure(text, '$path is missing "$key"', object.start);
  }
  final value = member.value;
  if (value is JsonSpannedNumber) return value.value.toDouble();
  throw whiteboardFailure(text, '$path.$key must be a number', value.start);
}

String? _optionalString(
  JsonSpannedObject object,
  String key,
  String text,
  String path,
) {
  final member = object.member(key);
  if (member == null) return null;
  final value = member.value;
  if (value is JsonSpannedString) return value.value;
  // Written, and nothing: as good as left out.
  if (value is JsonSpannedNull) return null;
  throw whiteboardFailure(text, '$path.$key must be a string', value.start);
}

WhiteboardParseException _field(
  String text,
  JsonSpannedObject object,
  String key,
  String message,
  String path,
) {
  final member = object.member(key);
  return whiteboardFailure(
    text,
    '$path.$key $message',
    member?.keyStart ?? object.start,
  );
}

/// The decoded value of [value].
Object? jsonValueOf(JsonSpanned value) => switch (value) {
  JsonSpannedObject() => <String, Object?>{
    for (final member in value.members) member.key: jsonValueOf(member.value),
  },
  JsonSpannedArray() => <Object?>[
    for (final item in value.items) jsonValueOf(item),
  ],
  JsonSpannedString() => value.value,
  JsonSpannedNumber() => value.value,
  JsonSpannedBool() => value.value,
  JsonSpannedNull() => null,
};

/// The failure [message] at [offset] of [text], with its line and column.
WhiteboardParseException whiteboardFailure(
  String text,
  String message,
  int offset,
) {
  var line = 1;
  var column = 1;
  final end = offset.clamp(0, text.length);
  for (var i = 0; i < end; i++) {
    if (text.codeUnitAt(i) == 0x0A) {
      line++;
      column = 1;
    } else {
      column++;
    }
  }
  return WhiteboardParseException(message, end, line, column);
}
