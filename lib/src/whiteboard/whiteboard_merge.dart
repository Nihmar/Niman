/// Merges two devices' whiteboards card by card (#1613).
///
/// The result is this device's file with the other side's edits applied, so
/// what nobody touched keeps its bytes. Cards and arrows are paired by id,
/// then field by field: one side's change wins, two different changes keep
/// this device's, a text changed two ways keeps both cards side by side,
/// and a card deleted on one side but changed or connected on the other
/// stays.
library;

import 'package:meta/meta.dart';
import 'package:niman/src/diff/three_way.dart';
import 'package:niman/src/whiteboard/whiteboard_document.dart';
import 'package:niman/src/whiteboard/whiteboard_edits.dart';

/// A text card both sides rewrote differently: this device's card stays and
/// a copy with the other text is put beside it ([copyId]).
@immutable
final class WhiteboardTextConflict {
  /// The conflict between [nodeId] and its new [copyId].
  const new({
    required this.nodeId,
    required this.copyId,
    required this.remoteText,
  });

  /// The card this device keeps.
  final String nodeId;

  /// The id of the copy holding the other device's text.
  final String copyId;

  /// The other device's text, as the copy carries it.
  final String remoteText;

  @override
  String toString() => 'text conflict on $nodeId (copy $copyId)';
}

/// What merging two whiteboards answered: [text], or why it refused.
@immutable
final class WhiteboardMergeResult {
  const new _({this.text, this.reason, this.duplicated = const []});

  /// The merged file.
  const new merged(
    String text, {
    List<WhiteboardTextConflict> duplicated = const [],
  }) : this._(text: text, duplicated: duplicated);

  /// Nothing merged, with [reason]; both files are left for the user.
  const new refused(String reason) : this._(reason: reason);

  /// The merged text, or null when it refused.
  final String? text;

  /// Why it refused, or null when it merged.
  final String? reason;

  /// The text cards kept twice.
  final List<WhiteboardTextConflict> duplicated;

  /// Whether it merged.
  bool get merged => text != null;

  /// Whether the merge changes [local], the file this device had.
  bool changesLocal(String local) => text != null && text != local;
}

/// Merges [local] and [remote] over the version both sides started from
/// ([base]).
///
/// Without [base], or when a side is not a whiteboard or repeats an `id`,
/// nothing merges ([WhiteboardMergeResult.refused]).
WhiteboardMergeResult mergeWhiteboards({
  required String? base,
  required String local,
  required String remote,
}) {
  if (base == null) {
    return const WhiteboardMergeResult.refused('no common version');
  }
  final parsed = <String, WhiteboardDocument>{};
  for (final (name, text) in [
    ('base', base),
    ('local', local),
    ('remote', remote),
  ]) {
    try {
      parsed[name] = WhiteboardDocument.parse(text);
    } on WhiteboardParseException catch (error) {
      return WhiteboardMergeResult.refused('$name does not parse: $error');
    }
  }
  final baseDoc = parsed['base']!;
  final localDoc = parsed['local']!;
  final remoteDoc = parsed['remote']!;
  for (final (name, doc) in [
    ('base', baseDoc),
    ('local', localDoc),
    ('remote', remoteDoc),
  ]) {
    if (doc.hasRepeatedIds) {
      return WhiteboardMergeResult.refused('$name repeats an id');
    }
  }
  final baseNodes = {for (final node in baseDoc.nodes) node.id: node};
  final localNodes = {for (final node in localDoc.nodes) node.id: node};
  final remoteNodes = {for (final node in remoteDoc.nodes) node.id: node};
  final baseEdges = {for (final edge in baseDoc.edges) edge.id: edge};
  final localEdges = {for (final edge in localDoc.edges) edge.id: edge};
  final remoteEdges = {for (final edge in remoteDoc.edges) edge.id: edge};

  final takenIds = <String>{
    ...baseNodes.keys,
    ...localNodes.keys,
    ...remoteNodes.keys,
    ...baseEdges.keys,
    ...localEdges.keys,
    ...remoteEdges.keys,
  };
  final mergedNodes = <String, Map<String, Object?>>{};
  final duplicated = <WhiteboardTextConflict>[];
  final localChangedNodes = _changedNodes(localNodes, baseNodes);
  final remoteChangedNodes = _changedNodes(remoteNodes, baseNodes);
  final localEdgesTouching = _connected(localEdges, baseEdges, localNodes);
  final remoteEdgesTouching = _connected(remoteEdges, baseEdges, remoteNodes);
  final order = <String>[
    ...localNodes.keys,
    for (final id in remoteNodes.keys)
      if (!localNodes.containsKey(id)) id,
  ];
  for (final id in order) {
    final b = baseNodes[id];
    final l = localNodes[id];
    final r = remoteNodes[id];
    if (l != null && r != null) {
      final baseFields = b == null ? null : _nodeFields(b);
      final merged = _mergeFields(
        baseFields,
        _nodeFields(l),
        _nodeFields(r),
        type: l.type,
        onTextConflict: (remoteText) {
          final copyId = _freshId('$id-remote', takenIds);
          final copy = <String, Object?>{
            ..._nodeFields(l),
            'id': copyId,
            'text': remoteText,
            'x': l.x + l.width + 24,
          };
          mergedNodes[copyId] = copy;
          duplicated.add(
            WhiteboardTextConflict(
              nodeId: id,
              copyId: copyId,
              remoteText: remoteText,
            ),
          );
        },
      );
      mergedNodes[id] = merged;
      continue;
    }
    if (l != null && r == null) {
      if (b == null) {
        // Added here only.
        mergedNodes[id] = _nodeFields(l);
        continue;
      }
      // Remote deleted it. It stays if this device changed or connected it.
      if (localChangedNodes.contains(id) || localEdgesTouching.contains(id)) {
        mergedNodes[id] = _nodeFields(l);
      }
      continue;
    }
    if (l == null && r != null) {
      if (b == null) {
        // Added on the other device only.
        mergedNodes[id] = _nodeFields(r);
        continue;
      }
      // This device deleted it. It stays if the other changed or connected it.
      if (remoteChangedNodes.contains(id) || remoteEdgesTouching.contains(id)) {
        mergedNodes[id] = _nodeFields(r);
      }
      continue;
    }
    // Neither side has it. A node in the base only was deleted on both.
  }

  final mergedEdges = <String, Map<String, Object?>>{};
  final edgeOrder = <String>[
    ...localEdges.keys,
    for (final id in remoteEdges.keys)
      if (!localEdges.containsKey(id)) id,
  ];
  for (final id in edgeOrder) {
    final b = baseEdges[id];
    final l = localEdges[id];
    final r = remoteEdges[id];
    if (l != null && r != null) {
      mergedEdges[id] = _mergeFields(
        b == null ? null : _edgeFields(b),
        _edgeFields(l),
        _edgeFields(r),
      );
      continue;
    }
    if (l != null) {
      if (b == null) {
        mergedEdges[id] = _edgeFields(l);
        continue;
      }
      // Remote deleted the arrow; it stays only if this device changed it.
      if (!_fieldsEqual(_edgeFields(b), _edgeFields(l))) {
        mergedEdges[id] = _edgeFields(l);
      }
      continue;
    }
    if (r != null) {
      if (b == null) {
        mergedEdges[id] = _edgeFields(r);
        continue;
      }
      // This device deleted the arrow; it stays only if the other changed it.
      if (!_fieldsEqual(_edgeFields(b), _edgeFields(r))) {
        mergedEdges[id] = _edgeFields(r);
      }
    }
  }

  // Apply to this device's file: what nobody touched keeps its bytes.
  var text = local;
  for (final id in localEdges.keys) {
    if (!mergedEdges.containsKey(id)) {
      text = removeEdge(text, id);
    }
  }
  for (final id in localNodes.keys) {
    if (!mergedNodes.containsKey(id)) {
      text = removeNode(text, id);
    }
  }
  for (final entry in mergedNodes.entries) {
    final id = entry.key;
    final fields = entry.value;
    if (localNodes.containsKey(id)) {
      final diff = _fieldChanges(_nodeFields(localNodes[id]!), fields);
      if (diff.isNotEmpty) {
        text = setNodeFields(text, id, diff);
      }
    } else {
      text = addNode(text, _nodeFromFields(fields));
    }
  }
  for (final entry in mergedEdges.entries) {
    final id = entry.key;
    final fields = entry.value;
    if (localEdges.containsKey(id)) {
      final diff = _fieldChanges(_edgeFields(localEdges[id]!), fields);
      if (diff.isNotEmpty) {
        try {
          text = setEdgeFields(text, id, diff);
        } on WhiteboardEditException {
          // An arrow whose endpoints did not survive is still kept.
        }
      }
    } else {
      try {
        text = addEdge(text, _edgeFromFields(fields));
      } on WhiteboardEditException {
        // A dangling arrow has no place in a valid file.
      }
    }
  }
  return WhiteboardMergeResult.merged(text, duplicated: duplicated);
}

Set<String> _changedNodes(
  Map<String, WhiteboardNode> side,
  Map<String, WhiteboardNode> base,
) => {
  for (final entry in side.entries)
    if (!_fieldsEqual(
      _nodeFields(entry.value),
      base[entry.key] == null
          ? const <String, Object?>{}
          : _nodeFields(base[entry.key]!),
    ))
      entry.key,
};

/// The nodes a side connected differently from the base: a new arrow
/// touching it, or one whose fields it changed.
Set<String> _connected(
  Map<String, WhiteboardEdge> edges,
  Map<String, WhiteboardEdge> baseEdges,
  Map<String, WhiteboardNode> nodes,
) {
  final touched = <String>{};
  for (final entry in edges.entries) {
    final base = baseEdges[entry.key];
    final changed =
        base == null ||
        !_fieldsEqual(_edgeFields(base), _edgeFields(entry.value));
    if (!changed) continue;
    touched
      ..add(entry.value.fromNode)
      ..add(entry.value.toNode);
  }
  return {
    for (final id in touched)
      if (nodes.containsKey(id)) id,
  };
}

Map<String, Object?> _mergeFields(
  Map<String, Object?>? base,
  Map<String, Object?> local,
  Map<String, Object?> remote, {
  String? type,
  void Function(String remoteText)? onTextConflict,
}) {
  final keys = <String>{...?base?.keys, ...local.keys, ...remote.keys}.toList()
    ..sort();
  final out = <String, Object?>{};
  for (final key in keys) {
    final b = base?[key];
    final l = local[key];
    final r = remote[key];
    if (_deepEquals(l, r)) {
      if (l != null) out[key] = l;
      continue;
    }
    if (base == null) {
      if (l == null && r != null) {
        out[key] = r;
        continue;
      }
    } else if (_deepEquals(l, b)) {
      // Only the other side changed it.
      if (r != null) out[key] = r;
      continue;
    } else if (_deepEquals(r, b)) {
      // Only this device changed it.
      if (l != null) out[key] = l;
      continue;
    }
    // Both changed it differently. A text card's text merges as lines, or
    // keeps both cards; every other field keeps this device's.
    if (key == 'text' && type == 'text' && l is String && r is String) {
      final merge = mergeThreeWay(b is String ? b : '', l, r);
      if (merge.clean) {
        out[key] = merge.text();
        continue;
      }
      out[key] = l;
      onTextConflict?.call(r);
      continue;
    }
    if (l != null) out[key] = l;
  }
  // Fields this device removed and the other did not touch are gone.
  return out;
}

Map<String, Object?> _fieldChanges(
  Map<String, Object?> local,
  Map<String, Object?> merged,
) {
  final diff = <String, Object?>{};
  final keys = {...local.keys, ...merged.keys};
  for (final key in keys) {
    final l = local[key];
    final m = merged[key];
    if (_deepEquals(l, m)) continue;
    if (m == null && !merged.containsKey(key)) {
      diff[key] = null;
    } else {
      diff[key] = m;
    }
  }
  return diff;
}

Map<String, Object?> _nodeFields(WhiteboardNode node) => node.toJson();

Map<String, Object?> _edgeFields(WhiteboardEdge edge) => edge.toJson();

bool _fieldsEqual(Map<String, Object?> a, Map<String, Object?> b) {
  if (a.length != b.length) return false;
  for (final entry in a.entries) {
    if (!b.containsKey(entry.key)) return false;
    if (!_deepEquals(entry.value, b[entry.key])) return false;
  }
  return true;
}

bool _deepEquals(Object? a, Object? b) {
  if (identical(a, b)) return true;
  if (a is num && b is num) return a == b;
  if (a is List && b is List) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (!_deepEquals(a[i], b[i])) return false;
    }
    return true;
  }
  if (a is Map && b is Map) {
    if (a.length != b.length) return false;
    for (final entry in a.entries) {
      if (!b.containsKey(entry.key)) return false;
      if (!_deepEquals(entry.value, b[entry.key])) return false;
    }
    return true;
  }
  return a == b;
}

String _freshId(String base, Set<String> taken) {
  var candidate = base;
  var n = 2;
  while (taken.contains(candidate)) {
    candidate = '$base-$n';
    n++;
  }
  taken.add(candidate);
  return candidate;
}

const Set<String> _nodeKeys = {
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

const Set<String> _edgeKeys = {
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

WhiteboardNode _nodeFromFields(Map<String, Object?> fields) => WhiteboardNode(
  id: fields['id']! as String,
  type: fields['type']! as String,
  x: (fields['x']! as num).toDouble(),
  y: (fields['y']! as num).toDouble(),
  width: (fields['width']! as num).toDouble(),
  height: (fields['height']! as num).toDouble(),
  color: fields['color'] as String?,
  text: fields['text'] as String?,
  file: fields['file'] as String?,
  subpath: fields['subpath'] as String?,
  url: fields['url'] as String?,
  label: fields['label'] as String?,
  background: fields['background'] as String?,
  backgroundStyle: fields['backgroundStyle'] as String?,
  extra: {
    for (final entry in fields.entries)
      if (!_nodeKeys.contains(entry.key)) entry.key: entry.value,
  },
);

WhiteboardEdge _edgeFromFields(Map<String, Object?> fields) => WhiteboardEdge(
  id: fields['id']! as String,
  fromNode: fields['fromNode']! as String,
  toNode: fields['toNode']! as String,
  fromSide: fields['fromSide'] as String?,
  fromEnd: fields['fromEnd'] as String?,
  toSide: fields['toSide'] as String?,
  toEnd: fields['toEnd'] as String?,
  color: fields['color'] as String?,
  label: fields['label'] as String?,
  extra: {
    for (final entry in fields.entries)
      if (!_edgeKeys.contains(entry.key)) entry.key: entry.value,
  },
);
