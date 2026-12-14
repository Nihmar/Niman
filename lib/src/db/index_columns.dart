/// What a note puts into the columns of the word index (#1507) and of the stem
/// table (#1508): its title, aliases, headings, tags and text, and the stems of
/// three of them, each as the text its column is fed.
///
/// Made where the note is parsed, on the read isolate, so the writer on the
/// main isolate only binds the strings it is handed.
library;

import 'package:niman/src/editor/outline.dart';
import 'package:niman/src/search/tokens/cjk_bigrams.dart';
import 'package:niman/src/search/tokens/index_bounds.dart';
import 'package:niman/src/search/tokens/stem_columns.dart';
import 'package:niman/src/search/tokens/stem_language.dart';
import 'package:niman/src/search/tokens/stem_languages.dart';

/// The stems of a note that differ from their words, by column of
/// `stems_fts`.
final class StemColumns {
  /// Creates the columns.
  const new({required this.title, required this.headings, required this.body});

  /// The stems of the title.
  final String title;

  /// The stems of the headings.
  final String headings;

  /// The stems of the text.
  final String body;

  /// Whether no word of the note has a stem that differs from it.
  bool get isEmpty => title.isEmpty && headings.isEmpty && body.isEmpty;
}

/// The text of each column of `notes_fts` for one note (`notes_fts.dart`), and
/// of `stems_fts` when the note has stems.
final class IndexColumns {
  /// Creates the columns.
  const new({
    required this.title,
    required this.aliases,
    required this.headings,
    required this.tags,
    required this.body,
    this.stems,
    this.signature = '',
  });

  /// The columns of a note from what the parse found in it.
  ///
  /// The note is stemmed in its own language, [noteTag] (`lang:`), when it
  /// has one, else in the [library]'s; a note of more than [maxStemmedBytes]
  /// bytes, [bytes], has no stems. Each run of CJK characters is written as
  /// its bigrams (`cjkIndexText`), so that a word inside a sentence is a term:
  /// in every column, with that column's weight, unless the note is of more
  /// than [maxBigramBytes] bytes, where it stays the one token the tokenizer
  /// reads it as.
  factory of({
    required String title,
    required List<String> aliases,
    required List<OutlineEntry> headings,
    required Iterable<String> tags,
    required String text,
    Set<StemLanguage> library = const {},
    String? noteTag,
    int bytes = 0,
  }) {
    final headingsText = [for (final heading in headings) heading.text]
        .join('\n');
    final languages = bytes > maxStemmedBytes
        ? const <StemLanguage>[]
        : stemLanguagesOfNote(noteTag, library);
    StemColumns? stems;
    if (languages.isNotEmpty) {
      final stemmers = [
        for (final language in languages) language.createStemmer(),
      ];
      final made = StemColumns(
        title: differingStemText(title, stemmers),
        headings: differingStemText(headingsText, stemmers),
        body: differingStemText(text, stemmers),
      );
      if (!made.isEmpty) stems = made;
    }
    final cut = bytes > maxBigramBytes ? _same : cjkIndexText;
    return IndexColumns(
      title: cut(title),
      aliases: cut(aliases.join('\n')),
      headings: cut(headingsText),
      // A tag in the frontmatter and in the text is one word of the column; a
      // nested one (`a/b`) is two, as the tokenizer splits it.
      tags: cut(tags.toSet().join(' ')),
      body: cut(text),
      stems: stems,
      signature: stemSignature(library),
    );
  }

  static String _same(String text) => text;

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

  /// The stems that differ from their words, or null when the note has none
  /// to write: no language to stem it in, too big, or nothing inflected.
  final StemColumns? stems;

  /// The set of library languages ([stemSignature]) the note was read with:
  /// what the store compares with the languages in effect when it writes.
  final String signature;
}
