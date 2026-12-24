/// The merged cards and arrows as changes of this device's file (#1613), with
/// the bytes of whoever wrote them.
library;

import 'package:niman/src/whiteboard/whiteboard_merge_item.dart';
import 'package:niman/src/whiteboard/whiteboard_rewriting.dart';

/// [merged] in [order], the items that are not in it last: the copies go on
/// top, where they are seen.
///
/// An item of [local] keeps its bytes but for what changes in it. One this
/// device never touched, or does not have, is written as [remote] wrote it,
/// unless it, or a card it joins, is among the [renamed].
List<WhiteboardItem> writtenItems(
  Map<String, MergeItem> merged, {
  required List<String> order,
  required Map<String, MergeItem> base,
  required Map<String, MergeItem> local,
  required Map<String, MergeItem> remote,
  required Set<String> renamed,
}) {
  final placed = order.toSet();
  final out = <WhiteboardItem>[];
  for (final id in [
    ...order,
    for (final id in merged.keys)
      if (!placed.contains(id)) id,
  ]) {
    final item = merged[id]!;
    final ours = local[id];
    final theirs = remote[id];
    final source = theirs == null ? null : _sourceOf(theirs, renamed);
    if (ours == null) {
      // A copy is in neither file.
      out.add(WhiteboardItem.added(item.fields, source: source));
      continue;
    }
    final untouched = ours.source == base[id]?.source && ours.source != source;
    out.add(
      WhiteboardItem.kept(ours.index, {
        for (final key in {...ours.fields.keys, ...item.fields.keys})
          if (!identical(ours.fields[key], item.fields[key]))
            key: item.fields[key],
      }, untouched ? source : null),
    );
  }
  return out;
}

/// The bytes the other device wrote [item] with, when they can go in this
/// file as they are: on more lines they have the other file's indentation.
String? _sourceOf(MergeItem item, Set<String> renamed) =>
    item.source.contains('\n') ||
        const [
          'id',
          'fromNode',
          'toNode',
        ].any((key) => renamed.contains(item.string(key)))
    ? null
    : item.source;
