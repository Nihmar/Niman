/// What a paragraph the editor added is dressed in (#1534): the element and
/// the class the chapter's own paragraphs have.
library;

import 'package:niman/src/epub/edit/chapter_md.dart';
import 'package:niman/src/epub/edit/chapter_write_context.dart';

/// An element's name and its start tag, with no `id`.
typedef Dress = ({String name, String open});

final RegExp _id = RegExp('\\s+id\\s*=\\s*("[^"]*"|\'[^\']*\')');

/// The words of a class that a paragraph of one kind of its own has.
final RegExp firstLike = RegExp(
  'first|drop|initial|lettrine|opening|lead|noindent|chapter-?start|incipit',
  caseSensitive: false,
);

/// [tag], a start tag, without its `id`.
String bareTag(String tag) => tag.replaceAll(_id, '');

/// The dresses of the chapter's paragraphs.
final class DressBook {
  /// A book of [c]'s chapter.
  new(this.c);

  /// The write-back.
  final WriteContext c;

  late final Map<String, int> _counts = () {
    final out = <String, int>{};
    for (final leaf in c.old.leaves) {
      final d = _of(leaf);
      if (d != null) out.update(d.open, (n) => n + 1, ifAbsent: () => 1);
    }
    return out;
  }();

  late final Dress? _common = () {
    Dress? best;
    var most = 0;
    for (final leaf in c.old.leaves) {
      final d = _of(leaf);
      if (d == null || firstLike.hasMatch(d.open)) continue;
      final n = _counts[d.open]!;
      if (n > most && (n > 1 || _counts.length == 1)) {
        best = d;
        most = n;
      }
    }
    return best;
  }();

  Dress? _of(MdLeaf leaf) {
    final element = leaf.site?.element;
    if (leaf.kind != MdKind.paragraph || element == null) return null;
    if (leaf.site!.isRun || leaf.lock != null) return null;
    if (element.local != 'p' && element.local != 'div') return null;
    return (
      name: element.name,
      open: bareTag(c.text.substring(element.start, element.openEnd)),
    );
  }

  /// The dress of the paragraph the editor added: that of the block it was
  /// split from; else that of the blocks of its kind on both sides when
  /// they agree, or the one there is; else the one the chapter's paragraphs
  /// mostly have. Never one of its own: a first paragraph's, a singular one.
  Dress paragraph({MdLeaf? split, MdLeaf? before, MdLeaf? next}) {
    final from = split == null ? null : _of(split);
    if (from != null && !firstLike.hasMatch(from.open)) return from;
    bool fit(Dress? d) =>
        d != null && !firstLike.hasMatch(d.open) && (_counts[d.open] ?? 0) > 1;
    final a = before == null ? null : _of(before);
    final b = next == null ? null : _of(next);
    if (fit(a) && fit(b) && a!.open == b!.open) return a;
    if (fit(a) && b == null) return a!;
    if (fit(b) && a == null) return b!;
    return _common ?? (name: 'p', open: '<p>');
  }
}
