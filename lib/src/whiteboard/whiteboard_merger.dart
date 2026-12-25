/// The merge of two devices' whiteboards, step by step (#1613): the cards,
/// then the arrows, then their order, then one change of this device's file.
library;

import 'package:niman/src/diff/three_way.dart';
import 'package:niman/src/whiteboard/json_spans.dart';
import 'package:niman/src/whiteboard/whiteboard_document.dart';
import 'package:niman/src/whiteboard/whiteboard_ids.dart';
import 'package:niman/src/whiteboard/whiteboard_merge.dart';
import 'package:niman/src/whiteboard/whiteboard_merge_item.dart';
import 'package:niman/src/whiteboard/whiteboard_merge_order.dart';
import 'package:niman/src/whiteboard/whiteboard_merge_write.dart';
import 'package:niman/src/whiteboard/whiteboard_rewriting.dart';
import 'package:niman/src/whiteboard/whiteboard_twice.dart';

/// What a card is: its type and the fields the type asks for. A card that is
/// half a text and half a note is neither.
const Set<String> _content = {'type', 'text', 'file', 'subpath', 'url'};
const Set<String> _place = {'x', 'y'};
const Set<String> _size = {'width', 'height'};
const List<Set<String>> _nodeUnits = [_content, _place, _size];
const List<Set<String>> _edgeUnits = [
  {'fromNode', 'fromSide'},
  {'toNode', 'toSide'},
];

/// How far from its card a copy goes.
const double _copyGap = 24;

/// Merges three documents, none of which repeats an id.
final class WhiteboardMerger {
  /// The merge of [local] and [remote] over [base].
  new({required this.base, required this.local, required this.remote});

  /// The version both devices started from.
  final WhiteboardDocument base;

  /// This device's version, which the result is written over.
  final WhiteboardDocument local;

  /// The other device's version.
  final WhiteboardDocument remote;

  late final Map<String, MergeItem> _baseNodes = _items(base, 'nodes');
  late final Map<String, MergeItem> _localNodes = _items(local, 'nodes');
  late Map<String, MergeItem> _remoteNodes = _items(remote, 'nodes');
  late final Map<String, MergeItem> _baseEdges = _items(base, 'edges');
  late final Map<String, MergeItem> _localEdges = _items(local, 'edges');
  late Map<String, MergeItem> _remoteEdges = _items(remote, 'edges');

  /// Every id there is, in any of the files or given here.
  late final Set<String> _taken = {
    for (final items in [
      _baseNodes,
      _localNodes,
      _remoteNodes,
      _baseEdges,
      _localEdges,
      _remoteEdges,
    ])
      ...items.keys,
  };

  /// The other device's items that got a new id.
  final Set<String> _renamed = {};
  final List<WhiteboardTextConflict> _duplicated = [];

  /// The merged file, and the texts it has twice.
  ({WhiteboardDocument document, List<WhiteboardTextConflict> duplicated})
  merge() {
    _separateNodes();
    _separateEdges();
    final nodes = _mergeNodes();
    final edges = _mergeEdges(nodes);
    final document = rewriteWhiteboard(
      local,
      nodes: writtenItems(
        nodes,
        renamed: _renamed,
        order: mergedOrder(
          base: _baseNodes.keys.toList(),
          local: _localNodes.keys.toList(),
          remote: _remoteNodes.keys.toList(),
          kept: nodes.keys.toSet(),
        ),
        base: _baseNodes,
        local: _localNodes,
        remote: _remoteNodes,
      ),
      edges: writtenItems(
        edges,
        renamed: _renamed,
        order: mergedOrder(
          base: _baseEdges.keys.toList(),
          local: _localEdges.keys.toList(),
          remote: _remoteEdges.keys.toList(),
          kept: edges.keys.toSet(),
        ),
        base: _baseEdges,
        local: _localEdges,
        remote: _remoteEdges,
      ),
      root: _mergeRoot(),
    );
    return (document: document, duplicated: _duplicated);
  }

  /// Two cards that got the same id on the two devices are two cards: the
  /// other one gets a new id, and its arrows follow it.
  void _separateNodes() {
    final ids = <String, String>{};
    for (final MapEntry(key: id, value: theirs) in _remoteNodes.entries) {
      final ours = _localNodes[id];
      final clashes =
          _localEdges.containsKey(id) ||
          !_baseNodes.containsKey(id) &&
              ours != null &&
              !_sameCard(ours.fields, theirs.fields);
      if (clashes) ids[id] = _newIdFor(theirs);
    }
    if (ids.isEmpty) return;
    _renamed.addAll(ids.values);
    _remoteNodes = _withIds(_remoteNodes, ids);
    _remoteEdges = {
      for (final MapEntry(key: id, value: edge) in _remoteEdges.entries)
        id: edge.changed({
          for (final end in const ['fromNode', 'toNode'])
            end: rawField(ids[edge.string(end)] ?? edge.string(end)!),
        }),
    };
  }

  void _separateEdges() {
    final ids = <String, String>{};
    for (final MapEntry(key: id, value: theirs) in _remoteEdges.entries) {
      final ours = _localEdges[id];
      final clashes =
          _localNodes.containsKey(id) ||
          !_baseEdges.containsKey(id) &&
              ours != null &&
              !sameItem(ours.fields, theirs.fields);
      if (clashes) ids[id] = _newIdFor(theirs);
    }
    if (ids.isEmpty) return;
    _renamed.addAll(ids.values);
    _remoteEdges = _withIds(_remoteEdges, ids);
  }

  String _newIdFor(MergeItem item) {
    final id = derivedWhiteboardId(item.source, _taken);
    _taken.add(id);
    return id;
  }

  Map<String, MergeItem> _mergeNodes() {
    final changedHere = _touched(_localNodes, _baseNodes, _localEdges);
    final changedThere = _touched(_remoteNodes, _baseNodes, _remoteEdges);
    final merged = <String, MergeItem>{};
    for (final id in {..._localNodes.keys, ..._remoteNodes.keys}) {
      final was = _baseNodes[id];
      final ours = _localNodes[id];
      final theirs = _remoteNodes[id];
      if (ours != null && theirs != null) {
        merged[id] = _mergeNode(id, was, ours, theirs, merged);
      } else if (ours != null) {
        // Deleted there: it stays when this device changed or joined it.
        if (was == null || changedHere.contains(id)) merged[id] = ours;
      } else if (was == null || changedThere.contains(id)) {
        merged[id] = theirs!;
      }
    }
    return merged;
  }

  MergeItem _mergeNode(
    String id,
    MergeItem? was,
    MergeItem ours,
    MergeItem theirs,
    Map<String, MergeItem> merged,
  ) {
    final fields = _mergeFields(was, ours, theirs, _nodeUnits);
    final rewritten =
        was != null &&
        !sameFields(ours.fields, theirs.fields, _content) &&
        !sameFields(ours.fields, was.fields, _content) &&
        !sameFields(theirs.fields, was.fields, _content);
    if (!rewritten) return MergeItem(ours.index, fields, ours.source);
    final (:kept, :lost) = _mergeContent(was, ours, theirs);
    fields
      ..removeWhere((key, _) => _content.contains(key))
      ..addAll(kept);
    final card = MergeItem(ours.index, fields, ours.source);
    if (lost != null) {
      final text = lost['text']!.value! as String;
      final copyId = whiteboardCopyId(id, text, _taken);
      _taken.add(copyId);
      merged[copyId] = MergeItem(-1, {
        'id': rawField(copyId),
        ...lost,
        // Beside the card where it ended up, not where one device had it.
        'x': rawField(
          (card.number('x') + card.number('width') + _copyGap).roundToDouble(),
        ),
        for (final MapEntry(:key, :value) in fields.entries)
          if (key != 'id' && key != 'x' && !_content.contains(key)) key: value,
      }, '');
      _duplicated.add(
        WhiteboardTextConflict(
          nodeId: id,
          copyId: copyId,
          text: text,
          copyIsOurs: text == ours.string('text'),
        ),
      );
    }
    return card;
  }

  /// What a card is when both devices changed it: `kept` is for the card,
  /// and `lost` for a copy when a text would go otherwise.
  ({MergeFields kept, MergeFields? lost}) _mergeContent(
    MergeItem was,
    MergeItem ours,
    MergeItem theirs,
  ) {
    final here = _contentOf(ours);
    final there = _contentOf(theirs);
    final before = was.string('text') ?? '';
    final mine = ours.string('text') ?? '';
    final other = theirs.string('text') ?? '';
    // A text that is empty, or as it was, is not lost with the card's change.
    bool wrote(String text) => text.trim().isNotEmpty && text != before;
    final isText = ours.string('type') == 'text';
    if (isText && theirs.string('type') == 'text') {
      // Emptied on one device and rewritten on the other: rewritten.
      if (mine.trim().isEmpty) return (kept: there, lost: null);
      if (other.trim().isEmpty) return (kept: here, lost: null);
      if (mine == other) return (kept: here, lost: null);
      final merge = mergeThreeWay(before, mine, other);
      if (merge.clean) {
        return (kept: {...here, 'text': rawField(merge.text())}, lost: null);
      }
      return (kept: here, lost: there);
    }
    // Turned into a note on one device while the other wrote: the card is
    // the note, and what was written stays beside it.
    if (isText) return (kept: there, lost: wrote(mine) ? here : null);
    return (kept: here, lost: other != mine && wrote(other) ? there : null);
  }

  Map<String, MergeItem> _mergeEdges(Map<String, MergeItem> nodes) {
    final merged = <String, MergeItem>{};
    for (final id in {..._localEdges.keys, ..._remoteEdges.keys}) {
      final was = _baseEdges[id];
      final ours = _localEdges[id];
      final theirs = _remoteEdges[id];
      if (ours != null && theirs != null) {
        merged[id] = MergeItem(
          ours.index,
          _mergeFields(was, ours, theirs, _edgeUnits),
          ours.source,
        );
        continue;
      }
      final only = ours ?? theirs!;
      if (was == null ||
          !sameItem(was.fields, only.fields) ||
          // It went with a card that stays after all.
          _wentWithCard(only, ours == null ? _localNodes : _remoteNodes)) {
        merged[id] = only;
      }
    }
    // An arrow to a card that is gone points at nothing, unless it already
    // did on this device.
    merged.removeWhere((id, edge) {
      for (final end in const ['fromNode', 'toNode']) {
        final node = edge.string(end);
        if (nodes.containsKey(node)) continue;
        final before = _localEdges[id];
        if (before?.string(end) != node || _localNodes.containsKey(node)) {
          return true;
        }
      }
      return false;
    });
    return merged;
  }

  /// Whether [edge] has an end that is not among [nodes], the cards of the
  /// device that deleted it.
  static bool _wentWithCard(MergeItem edge, Map<String, MergeItem> nodes) =>
      !nodes.containsKey(edge.string('fromNode')) ||
      !nodes.containsKey(edge.string('toNode'));

  Map<String, Object?> _mergeRoot() {
    final was = _rootFields(base);
    final ours = _rootFields(local);
    final theirs = _rootFields(remote);
    return {
      for (final key in {...ours.keys, ...theirs.keys})
        if (takesRemote({key}, base: was, local: ours, remote: theirs))
          key: theirs[key],
    };
  }

  static MergeFields _rootFields(WhiteboardDocument document) =>
      fieldsOf(document.text, document.root)
        ..remove('nodes')
        ..remove('edges');

  static MergeFields _mergeFields(
    MergeItem? was,
    MergeItem ours,
    MergeItem theirs,
    List<Set<String>> together,
  ) {
    final fields = {...ours.fields};
    final keys = {...ours.fields.keys, ...theirs.fields.keys}..remove('id');
    for (final unit in unitsOf(keys, together)) {
      final theirsStay = takesRemote(
        unit,
        base: was?.fields,
        local: ours.fields,
        remote: theirs.fields,
      );
      if (!theirsStay) continue;
      for (final key in unit) {
        final value = theirs.fields[key];
        if (value == null) {
          fields.remove(key);
        } else {
          fields[key] = value;
        }
      }
    }
    return fields;
  }

  static MergeFields _contentOf(MergeItem item) => {
    for (final key in _content) key: ?item.fields[key],
  };

  /// Whether two cards added with one id are the same card: what they hold
  /// says so. A group holds the ground it covers.
  static bool _sameCard(MergeFields ours, MergeFields theirs) =>
      sameFields(ours, theirs, {..._content, 'label'}) &&
      (ours['type']?.value != 'group' ||
          sameFields(ours, theirs, {..._place, ..._size}));

  /// The [nodes] a device changed or added, or joined with an arrow of its
  /// own: they stay when the other device deleted them.
  Set<String> _touched(
    Map<String, MergeItem> nodes,
    Map<String, MergeItem> baseNodes,
    Map<String, MergeItem> edges,
  ) {
    bool changed(MergeItem? was, MergeItem now) =>
        was == null || !sameItem(was.fields, now.fields);
    return {
      for (final MapEntry(key: id, value: node) in nodes.entries)
        if (changed(baseNodes[id], node)) id,
      for (final MapEntry(key: id, value: edge) in edges.entries)
        if (changed(_baseEdges[id], edge)) ...[
          ?edge.string('fromNode'),
          ?edge.string('toNode'),
        ],
    };
  }

  static Map<String, MergeItem> _items(
    WhiteboardDocument document,
    String key,
  ) {
    final array = document.root.member(key)?.value;
    if (array is! JsonSpannedArray) return {};
    return {
      for (final (at, value) in array.items.indexed)
        if (MergeItem.of(document.text, value as JsonSpannedObject, at)
            case final item)
          item.string('id')!: item,
    };
  }

  static Map<String, MergeItem> _withIds(
    Map<String, MergeItem> items,
    Map<String, String> ids,
  ) => {
    for (final MapEntry(key: id, value: item) in items.entries)
      if (ids[id] case final renamed?)
        renamed: item.changed({'id': rawField(renamed)})
      else
        id: item,
  };
}
