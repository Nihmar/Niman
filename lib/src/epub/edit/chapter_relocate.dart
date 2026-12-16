/// A block that moved takes its own source along (#1534): its element, its
/// classes, its entities, its `id`s, edited if its words changed too. Where
/// the place it goes to asks for another kind of element — an item out of
/// its list, a paragraph into a list — the inside goes, with its own tags,
/// into the element that place has.
library;

import 'package:niman/src/epub/edit/chapter_failure.dart';
import 'package:niman/src/epub/edit/chapter_leaf_edit.dart';
import 'package:niman/src/epub/edit/chapter_markup.dart';
import 'package:niman/src/epub/edit/chapter_md.dart';
import 'package:niman/src/epub/edit/chapter_words_edit.dart';
import 'package:niman/src/epub/edit/chapter_write_context.dart';
import 'package:niman/src/epub/edit/chapter_write_shapes.dart';

/// Whether the block [o] says what [n] says.
bool _same(WriteContext c, MdLeaf o, MdLeaf n) =>
    c.oldReading.shape(o) == c.newReading.shape(n);

/// Refuses to change a block that is read-only; a block that is only moved is
/// not changed.
void _mayChange(WriteContext c, MdLeaf o, MdLeaf n) {
  if (o.lock != null) {
    throw c.fail(
      ChapterFailureReason.readOnly,
      n.line,
      'the block is read-only: ${o.lock}',
      lock: o.lock,
    );
  }
}

/// The source of the block [o], which moved to where [n] is, as it goes
/// there: its element with what it holds, or null when the element of the
/// place it goes to is not the one it has.
String? relocatedElement(WriteContext c, MdLeaf o, MdLeaf n) {
  final site = o.site!;
  final element = site.element;
  if (element == null) return null;
  final words = {MdKind.paragraph, MdKind.heading};
  if (o.kind == MdKind.item || o.kind == MdKind.note) return null;
  if (words.contains(o.kind) != words.contains(n.kind)) return null;
  c.carryIds(element.start, element.end);
  final same = _same(c, o, n);
  if (same) return c.text.substring(element.start, element.end);
  _mayChange(c, o, n);
  return c.madeWithin(element.start, element.end, () {
    editLeaf(c, o, n, site);
  });
}

/// The words of the block [o], which moved to where [n] is, from its own
/// source and edited if they changed: what goes inside the element of the
/// place it goes to.
String relocatedInside(WriteContext c, MdLeaf o, MdLeaf n) {
  final site = o.site!;
  c.carryIds(site.contentStart, site.contentEnd);
  final same = _same(c, o, n);
  if (!same) _mayChange(c, o, n);
  final item = o.kind == MdKind.item;
  final box = site.element?.descendants.where(
    (e) => e.local == 'input' && e.attr('type') == 'checkbox',
  );
  return c.madeWithin(site.contentStart, site.contentEnd, () {
    if (item && n.kind != MdKind.item || (item && n.task == null)) {
      // A box belongs to an item.
      for (final input in box ?? const <XEl>[]) {
        c.splices.remove(input.start, input.end);
      }
    } else if (item) {
      taskEdit(c, o, n, site);
    }
    if (!same) {
      editInline(
        c,
        site,
        c.oldReading.tokens(o),
        c.newReading.tokens(n),
        n.line,
        breaksToSpaces: o.kind == MdKind.heading && n.kind != MdKind.heading,
      );
    }
  });
}

/// The `id` of the element of [o], when it has one: it goes with the block.
String? relocatedId(WriteContext c, MdLeaf o) {
  final id = o.site?.element?.id ?? '';
  if (id.isEmpty) return null;
  c.carried.add(id);
  return id;
}
