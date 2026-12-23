/// What a block of the Markdown says, as one string (#1534): the same for
/// the same text and formatting however the Markdown writes it — `*x*` and
/// `_x_`, two spaces and one — so that what the user did not change reads
/// as it did.
library;

import 'package:niman/src/epub/edit/chapter_md.dart';
import 'package:niman/src/epub/edit/chapter_new_inline.dart';
import 'package:niman/src/epub/edit/chapter_tokens.dart';
import 'package:niman/src/markdown/inline/link_references.dart';

/// A document read by one way of naming what its notes are.
final class MdReading {
  /// A reading of [doc], where [noteKey] names a reference to a note and
  /// [formulas] are the formulas the chapter draws.
  const new(this.doc, this.noteKey, {this.formulas = const <String>{}});

  /// A reading in which every note reference is the same: what two blocks
  /// that differ only in which note they cite have in common.
  new shape(MdDoc doc, {Set<String> formulas = const <String>{}})
    : this(doc, _anyNote, formulas: formulas);

  /// The document.
  final MdDoc doc;

  /// How a note's reference is named.
  final NoteKeyOf noteKey;

  /// The keys of the formulas the chapter draws.
  final Set<String> formulas;

  static String _anyNote(String label) => 'note';

  /// The tokens of [leaf]'s words.
  List<Tok> tokens(MdLeaf leaf) => markdownTokens(
    leaf.text,
    notes: doc.notes.keys.toSet(),
    noteKey: (label) {
      final key = LinkReferences.normalize(label);
      return doc.notes.containsKey(key) ? noteKey(label) : 'note:none';
    },
    formulas: formulas,
    line: leaf.kind == MdKind.heading,
  );

  /// The tokens of a table's cell [text].
  List<Tok> cellTokens(String text) => markdownTokens(
    text,
    notes: doc.notes.keys.toSet(),
    noteKey: noteKey,
    formulas: formulas,
    line: true,
  );

  /// What [leaf]'s words say, whatever block they are in: a paragraph, an
  /// item and a heading with one text have one body.
  String body(MdLeaf leaf) => switch (leaf.kind) {
    MdKind.paragraph ||
    MdKind.heading ||
    MdKind.item => canonOfTokens(tokens(leaf)),
    _ => shape(leaf),
  };

  /// What [leaf] says.
  String shape(MdLeaf leaf) {
    switch (leaf.kind) {
      case MdKind.paragraph:
        return 'p|${canonOfTokens(tokens(leaf))}';
      case MdKind.heading:
        return 'h${leaf.level}|${canonOfTokens(tokens(leaf))}';
      case MdKind.item:
        return 'li|${leaf.task}|${canonOfTokens(tokens(leaf))}';
      case MdKind.note:
        return 'n|${canonOfTokens(tokens(leaf))}';
      case MdKind.table:
        final rows = [
          for (final row in leaf.rows)
            [for (final cell in row) canonOfTokens(cellTokens(cell))]
                .join('\u0003'),
        ];
        return 't|${leaf.aligns.join(',')}|${rows.join('\u0004')}';
      case MdKind.code:
        return 'c|${leaf.raw}';
      case MdKind.rule:
        return 'r';
      case MdKind.opaque:
        return 'o|${leaf.raw}';
    }
  }
}

/// What [leaf] writes, for a first match: the same text, the same block. Two
/// notes can say the same, and each is the one of its label.
String rawKey(MdLeaf leaf) => switch (leaf.kind) {
  MdKind.table => 't|${leaf.aligns.join(',')}|${_cells(leaf)}',
  MdKind.code || MdKind.opaque => '${leaf.kind.name}|${leaf.raw}',
  MdKind.rule => 'r',
  MdKind.note => 'note|${leaf.label}|${leaf.text}',
  _ => '${leaf.kind.name}|${leaf.level}|${leaf.task}|${leaf.text}',
};

String _cells(MdLeaf leaf) =>
    leaf.rows.map((row) => row.join('\u0003')).join('\u0004');

/// The words of [leaf], for telling which block is which when they changed.
String wordsOfLeaf(MdLeaf leaf) => switch (leaf.kind) {
  MdKind.table => leaf.rows.expand((row) => row).join(' '),
  MdKind.code || MdKind.opaque => leaf.raw,
  _ => leaf.text,
};
