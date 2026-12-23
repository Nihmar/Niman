/// A JSON Canvas 1.0 file read for a whiteboard (#1608).
///
/// The document keeps the decoded nodes and edges; the text itself stays the
/// source of truth and an edit rewrites only the spans it touches. A file
/// that is not JSON Canvas is refused with the reason and its place, so it
/// opens as text and nothing writes over it.
library;

import 'dart:convert';
import 'dart:io';

import 'package:niman/src/core/isolate_gauge.dart';
import 'package:niman/src/whiteboard/json_spans.dart';
import 'package:path/path.dart' as p;

/// One node of a whiteboard.
final class WhiteboardNode {
  /// A node as the file says it is.
  const new({
    required this.id,
    required this.type,
    required this.x,
    required this.y,
    required this.width,
    required this.height,
    this.color,
    this.text,
    this.file,
    this.subpath,
    this.url,
    this.label,
    this.background,
    this.backgroundStyle,
    this.extra = const <String, Object?>{},
  });

  /// Its id, unique among the whiteboard's nodes.
  final String id;

  /// `text`, `file`, `link`, `group`, or a type a later version knows.
  final String type;

  /// Where its top left corner is, in whiteboard units.
  final double x;

  /// Where its top left corner is, in whiteboard units.
  final double y;

  /// Its width, in whiteboard units.
  final double width;

  /// Its height, in whiteboard units.
  final double height;

  /// Its colour: `1` to `6` or `#RRGGBB`.
  final String? color;

  /// The Markdown of a text node.
  final String? text;

  /// The library-relative file of a file node.
  final String? file;

  /// A heading or block in a file node (`#Heading`).
  final String? subpath;

  /// The address of a link node.
  final String? url;

  /// The name of a group node.
  final String? label;

  /// The picture of a group node.
  final String? background;

  /// How a group's background is fitted: `cover`, `ratio` or `repeat`.
  final String? backgroundStyle;

  /// Fields JSON Canvas 1.0 does not name, kept as they were read.
  final Map<String, Object?> extra;

  /// Whether this is a group.
  bool get isGroup => type == 'group';

  /// Whether this is a text card.
  bool get isText => type == 'text';

  /// Whether this is a file card.
  bool get isFile => type == 'file';

  /// Whether this is a link card.
  bool get isLink => type == 'link';

  /// The node as JSON Canvas writes it, unknown fields included.
  Map<String, Object?> toJson() => {
    'id': id,
    'type': type,
    'x': x,
    'y': y,
    'width': width,
    'height': height,
    if (color != null) 'color': color,
    if (text != null) 'text': text,
    if (file != null) 'file': file,
    if (subpath != null) 'subpath': subpath,
    if (url != null) 'url': url,
    if (label != null) 'label': label,
    if (background != null) 'background': background,
    if (backgroundStyle != null) 'backgroundStyle': backgroundStyle,
    ...extra,
  };
}

/// One arrow of a whiteboard.
final class WhiteboardEdge {
  /// An edge as the file says it is.
  const new({
    required this.id,
    required this.fromNode,
    required this.toNode,
    this.fromSide,
    this.fromEnd,
    this.toSide,
    this.toEnd,
    this.color,
    this.label,
    this.extra = const <String, Object?>{},
  });

  /// Its id, unique among the whiteboard's edges.
  final String id;

  /// The id of the node it starts at.
  final String fromNode;

  /// The id of the node it ends at.
  final String toNode;

  /// The side it leaves: `top`, `right`, `bottom` or `left`.
  final String? fromSide;

  /// The side it enters: `top`, `right`, `bottom` or `left`.
  final String? toSide;

  /// The end it leaves from: `none` or `arrow`.
  final String? fromEnd;

  /// The end it points to: `none` or `arrow`.
  final String? toEnd;

  /// Its colour: `1` to `6` or `#RRGGBB`.
  final String? color;

  /// The words written on it.
  final String? label;

  /// Fields JSON Canvas 1.0 does not name, kept as they were read.
  final Map<String, Object?> extra;

  /// The edge as JSON Canvas writes it, unknown fields included.
  Map<String, Object?> toJson() => {
    'id': id,
    'fromNode': fromNode,
    'fromSide': ?fromSide,
    'fromEnd': ?fromEnd,
    'toNode': toNode,
    'toSide': ?toSide,
    'toEnd': ?toEnd,
    if (color != null) 'color': color,
    if (label != null) 'label': label,
    ...extra,
  };
}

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

/// A whiteboard read from a `.canvas` file.
final class WhiteboardDocument {
  /// The document read from [text].
  new _(this.text, this.nodes, this.edges, this.rootExtra, this.duplicateIds);

  /// Reads [text] as JSON Canvas 1.0.
  ///
  /// Throws [WhiteboardParseException] when the text is not JSON, is not an
  /// object, or a node or edge is missing a required field or has one of
  /// the wrong type.
  factory parse(String text) {
    final JsonSpanned root;
    try {
      root = parseJsonSpans(text);
    } on JsonSpanException catch (error) {
      throw _at(text, error.message, error.offset);
    }
    if (root is! JsonSpannedObject) {
      throw _at(text, 'the document must be a JSON object', root.start);
    }
    final nodes = <WhiteboardNode>[];
    final edges = <WhiteboardEdge>[];
    final rawNodes = root.member('nodes');
    if (rawNodes != null) {
      final array = _array(rawNodes.value, text, 'nodes');
      for (var i = 0; i < array.items.length; i++) {
        nodes.add(_node(array.items[i], text, 'nodes[$i]'));
      }
    }
    final rawEdges = root.member('edges');
    if (rawEdges != null) {
      final array = _array(rawEdges.value, text, 'edges');
      for (var i = 0; i < array.items.length; i++) {
        edges.add(_edge(array.items[i], text, 'edges[$i]'));
      }
    }
    final rootExtra = <String, Object?>{};
    for (final member in root.members) {
      if (member.key == 'nodes' || member.key == 'edges') continue;
      rootExtra[member.key] = _valueOf(member.value);
    }
    final seen = <String>{};
    final duplicates = <String>{};
    for (final id in [
      for (final node in nodes) node.id,
      for (final edge in edges) edge.id,
    ]) {
      if (!seen.add(id)) duplicates.add(id);
    }
    return WhiteboardDocument._(
      text,
      List.unmodifiable(nodes),
      List.unmodifiable(edges),
      Map.unmodifiable(rootExtra),
      Set.unmodifiable(duplicates),
    );
  }

  /// The file's text.
  final String text;

  /// The nodes, in file order.
  final List<WhiteboardNode> nodes;

  /// The arrows, in file order.
  final List<WhiteboardEdge> edges;

  /// Top-level fields other than `nodes` and `edges`.
  final Map<String, Object?> rootExtra;

  /// Ids that appear more than once among nodes and edges.
  final Set<String> duplicateIds;

  /// A node with [id], or null.
  WhiteboardNode? node(String id) {
    for (final node in nodes) {
      if (node.id == id) return node;
    }
    return null;
  }

  /// An edge with [id], or null.
  WhiteboardEdge? edge(String id) {
    for (final edge in edges) {
      if (edge.id == id) return edge;
    }
    return null;
  }

  /// Whether a node or edge repeats an id.
  bool get hasRepeatedIds => duplicateIds.isNotEmpty;
}

/// Reads a `.canvas` file at [path], off the UI isolate.
///
/// A file that cannot be decoded or parsed answers its reason; nothing is
/// written.
Future<WhiteboardRead> readWhiteboard(String path) =>
    IsolateGauge.run(() async {
      final String text;
      try {
        final bytes = await File(path).readAsBytes();
        text = utf8.decode(bytes);
      } on FileSystemException catch (error) {
        return WhiteboardRead.failed('the file could not be read: $error');
      } on FormatException {
        return const WhiteboardRead.failed('the file is not UTF-8');
      }
      try {
        return WhiteboardRead.read(WhiteboardDocument.parse(text));
      } on WhiteboardParseException catch (error) {
        return WhiteboardRead.failed(error.toString(), text: text);
      }
    }, 'whiteboard "${p.basename(path)}"');

/// What reading a whiteboard file answered.
sealed class WhiteboardRead {
  const new();

  /// The document read.
  const factory read(WhiteboardDocument document) = WhiteboardLoaded;

  /// Why it is not a whiteboard, with its text when it was read.
  const factory failed(String reason, {String? text}) = WhiteboardUnreadable;
}

/// A whiteboard that was read.
final class WhiteboardLoaded extends WhiteboardRead {
  /// The loaded [document].
  const new(this.document);

  /// The document.
  final WhiteboardDocument document;
}

/// A file that is not JSON Canvas, shown as text.
final class WhiteboardUnreadable extends WhiteboardRead {
  /// The failure [reason], with the file's [text] when it was read.
  const new(this.reason, {this.text});

  /// What is wrong, for the text view and its history.
  final String reason;

  /// The file's text, shown as it is, or null when it could not be read.
  final String? text;
}

WhiteboardNode _node(JsonSpanned value, String text, String path) {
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
    extra[member.key] = _valueOf(member.value);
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

WhiteboardEdge _edge(JsonSpanned value, String text, String path) {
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
    extra[member.key] = _valueOf(member.value);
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
  throw _at(text, '$path must be an object', value.start);
}

JsonSpannedArray _array(JsonSpanned value, String text, String path) {
  if (value is JsonSpannedArray) return value;
  throw _at(text, '$path must be an array', value.start);
}

String _requiredString(
  JsonSpannedObject object,
  String key,
  String text,
  String path,
) {
  final member = object.member(key);
  if (member == null) {
    throw _at(text, '$path is missing "$key"', object.start);
  }
  final value = member.value;
  if (value is JsonSpannedString) return value.value;
  throw _at(text, '$path.$key must be a string', value.start);
}

double _requiredNumber(
  JsonSpannedObject object,
  String key,
  String text,
  String path,
) {
  final member = object.member(key);
  if (member == null) {
    throw _at(text, '$path is missing "$key"', object.start);
  }
  final value = member.value;
  if (value is JsonSpannedNumber) return value.value.toDouble();
  throw _at(text, '$path.$key must be a number', value.start);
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
  throw _at(text, '$path.$key must be a string', value.start);
}

WhiteboardParseException _field(
  String text,
  JsonSpannedObject object,
  String key,
  String message,
  String path,
) {
  final member = object.member(key);
  return _at(text, '$path.$key $message', member?.keyStart ?? object.start);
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

WhiteboardParseException _at(String text, String message, int offset) {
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
