/// What a note puts into the columns of the word index (#1507): its title,
/// aliases, headings, tags and text, each as the text its column is fed.
///
/// Made where the note is parsed, on the read isolate, so the writer on the
/// main isolate only binds the strings it is handed.
library;

import 'package:niman/src/editor/outline.dart';

/// The text of each column of `notes_fts` for one note (`notes_fts.dart`).
final class IndexColumns {
  /// Creates the columns.
  const new({
    required this.title,
    required this.aliases,
    required this.headings,
    required this.tags,
    required this.body,
  });

  /// The columns of a note from what the parse found in it.
  factory of({
    required String title,
    required List<String> aliases,
    required List<OutlineEntry> headings,
    required Iterable<String> tags,
    required String text,
  }) => IndexColumns(
    title: title,
    aliases: aliases.join('\n'),
    headings: [for (final heading in headings) heading.text].join('\n'),
    // A tag in the frontmatter and in the text is one word of the column; a
    // nested one (`a/b`) is two, as the tokenizer splits it.
    tags: tags.toSet().join(' '),
    body: text,
  );

  /// The search title: the frontmatter title, else the file name.
  final String title;

  /// The frontmatter aliases, one to a line.
  final String aliases;

  /// The text of the headings, one to a line.
  final String headings;

  /// The note's tags, frontmatter and inline.
  final String tags;

  /// The note's text, headings included.
  final String body;
}
