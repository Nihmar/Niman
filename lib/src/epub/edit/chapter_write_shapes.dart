/// Changes of a block that are not in its words (#1534): its kind, a list's
/// first number, a task's box.
library;

import 'package:niman/src/epub/edit/chapter_boxes.dart';
import 'package:niman/src/epub/edit/chapter_changes.dart';
import 'package:niman/src/epub/edit/chapter_failure.dart';
import 'package:niman/src/epub/edit/chapter_markup.dart';
import 'package:niman/src/epub/edit/chapter_md.dart';
import 'package:niman/src/epub/edit/chapter_site.dart';
import 'package:niman/src/epub/edit/chapter_write_context.dart';

/// A paragraph made a heading, a heading another level, or a heading a
/// paragraph: the element is renamed, its attributes and what is in it kept.
/// Null when the kind is the same.
ChapterChangeKind? retag(WriteContext c, MdLeaf o, MdLeaf n, Site site) {
  if (o.kind == n.kind && o.level == n.level) return null;
  final element = site.element;
  if (o.kind == MdKind.item || o.kind == MdKind.note || element == null) {
    throw c.fail(
      ChapterFailureReason.unsupported,
      n.line,
      'this block cannot become another kind of block',
    );
  }
  final name = n.kind == MdKind.heading ? 'h${n.level}' : 'p';
  final tag = element.start + 1;
  c.splices
    ..replace(tag, tag + element.name.length, name)
    ..replace(element.closeStart + 2, element.end - 1, name);
  return ChapterChangeKind.reformatted;
}

/// A task ticked or unticked: the `checked` of its box. Null when it is as
/// it was.
ChapterChangeKind? taskEdit(WriteContext c, MdLeaf o, MdLeaf n, Site site) {
  if (o.kind != MdKind.item || o.task == n.task) return null;
  final box = site.element?.descendants
      .where((e) => e.local == 'input' && e.attr('type') == 'checkbox')
      .firstOrNull;
  if (o.task == null || n.task == null || box == null) {
    throw c.fail(
      ChapterFailureReason.unsupported,
      n.line,
      'a box cannot be added to an item or taken off it',
    );
  }
  final tag = c.text.substring(box.start, box.openEnd);
  final checked = box.attribute('checked');
  if (n.task!) {
    if (checked == null) {
      final at = box.start + 1 + box.name.length;
      c.splices.insert(at, ' checked="checked"');
    }
  } else if (checked != null) {
    c.splices.remove(checked.start - 1, checked.end);
  }
  return tag.isEmpty ? null : ChapterChangeKind.reformatted;
}

/// The attributes of the lists that are in both: where an ordered one counts
/// from.
void planBoxes(WriteContext c) {
  void visit(MdNode node) {
    if (node is! MdBox) return;
    final old = c.pairing.oldBoxOfNew[node];
    if (old != null &&
        node.kind == MdBoxKind.list &&
        node.ordered &&
        old.start != node.start) {
      final element = boxElement(old);
      if (element != null) _setStart(c, element, node.start);
    }
    node.children.forEach(visit);
  }

  c.edited.nodes.forEach(visit);
}

void _setStart(WriteContext c, XEl list, int start) {
  final attribute = list.attribute('start');
  if (start == 1) {
    if (attribute != null) c.splices.remove(attribute.start - 1, attribute.end);
  } else if (attribute != null) {
    c.splices.replace(attribute.valueStart, attribute.valueEnd, '$start');
  } else {
    c.splices.insert(list.start + 1 + list.name.length, ' start="$start"');
  }
}
