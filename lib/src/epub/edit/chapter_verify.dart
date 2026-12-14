/// The rule that makes a write-back safe (#1534): the chapter written is
/// converted again and compared, by what it says and not by how the
/// Markdown writes it, with what the user edited.
library;

import 'package:niman/src/epub/edit/chapter_md.dart';
import 'package:niman/src/epub/edit/chapter_md_canon.dart';
import 'package:niman/src/epub/edit/chapter_tokens.dart';

/// Where two documents first say something else.
typedef Mismatch = ({int line, String detail});

/// A reading in which a note is the words it says: so that two documents
/// that number their notes another way, or cite them in another order,
/// still agree.
MdReading readingByContent(MdDoc doc, Set<String> formulas) {
  final shape = MdReading.shape(doc, formulas: formulas);
  final memo = <String, String>{};
  return MdReading(
    doc,
    (label) => memo.putIfAbsent(label, () {
      final leaf = doc.notes[_normalize(label)];
      return 'note:${leaf == null ? '' : canonOfTokens(shape.tokens(leaf))}';
    }),
    formulas: formulas,
  );
}

String _normalize(String label) =>
    label.trim().replaceAll(RegExp(r'\s+'), ' ').toLowerCase();

/// The first place the edited document [edited] and the one written from it
/// say something else, or null when they say the same.
Mismatch? firstMismatch(MdDoc edited, MdDoc written, Set<String> formulas) {
  final a = readingByContent(edited, formulas);
  final b = readingByContent(written, formulas);
  final left = _entries(edited);
  final right = _entries(written);
  final n = left.main.length < right.main.length
      ? left.main.length
      : right.main.length;
  for (var i = 0; i < n; i++) {
    final x = left.main[i];
    final y = right.main[i];
    if (x.signature != y.signature) {
      return (line: x.line, detail: 'the structure around it is not the same');
    }
    final p = x.leaf;
    final q = y.leaf;
    if (p == null || q == null) continue;
    if (rawKey(p) == rawKey(q) &&
        !p.text.contains('[^') &&
        p.kind != MdKind.table) {
      continue;
    }
    if (a.shape(p) != b.shape(q)) {
      return (line: p.line, detail: 'it does not read back as it was edited');
    }
  }
  if (left.main.length != right.main.length) {
    final at = n < left.main.length
        ? left.main[n].line
        : (left.main.isEmpty ? 0 : left.main.last.line);
    return (line: at, detail: 'blocks were lost or made up');
  }
  final notes = [for (final e in left.notes) (a.shape(e.leaf!), e.line)];
  final others = [for (final e in right.notes) b.shape(e.leaf!)];
  if (notes.length != others.length) {
    return (
      line: notes.isEmpty ? 0 : notes.first.$2,
      detail: 'a note was lost or made up',
    );
  }
  final pool = [...others];
  for (final (shape, line) in notes) {
    if (!pool.remove(shape)) {
      return (
        line: line,
        detail: 'the note does not read back as it was edited',
      );
    }
  }
  return null;
}

typedef _Entry = ({String signature, int line, MdLeaf? leaf});

({List<_Entry> main, List<_Entry> notes}) _entries(MdDoc doc) {
  final main = <_Entry>[];
  final notes = <_Entry>[];
  void walk(MdNode node, List<_Entry> into) {
    switch (node) {
      case MdLeaf():
        into.add((
          signature: 'L:${node.kind.name}:${node.level}',
          line: node.line,
          leaf: node,
        ));
      case MdBox(kind: MdBoxKind.note):
        for (final child in node.children) {
          walk(child, notes);
        }
      case MdBox():
        final start = node.kind == MdBoxKind.list && node.ordered
            ? node.start
            : 0;
        into.add((
          signature: 'B:${node.kind.name}:${node.ordered}:$start',
          line: node.line,
          leaf: null,
        ));
        for (final child in node.children) {
          walk(child, into);
        }
        into.add((signature: 'E', line: node.line, leaf: null));
    }
  }

  for (final node in doc.nodes) {
    walk(node, main);
  }
  return (main: main, notes: notes);
}
