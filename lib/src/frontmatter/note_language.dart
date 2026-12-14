/// The language a note says it is written in (#1476): its `lang:` property.
library;

import 'package:niman/src/frontmatter/parser.dart';

/// The language tag of the note whose text is [text] (`it`, `pt-BR`), from
/// its `lang:` property; null when it has none or what it holds is no tag.
///
/// A small reader of its own: the note's language is only asked of a note
/// about to be read aloud, once, and the tag goes to the voice as it is, with
/// `_` turned into `-`.
String? noteLanguage(String text) => languageTagOf(parseFrontmatter(text));

/// The language tag of a note whose frontmatter is [head], as
/// [noteLanguage] reads it.
String? languageTagOf(Frontmatter? head) {
  final value = head?.first('lang')?.trim();
  if (value == null) return null;
  final tag = value.replaceAll('_', '-');
  return _tag.hasMatch(tag) ? tag : null;
}

final RegExp _tag = RegExp(r'^[A-Za-z]{2,3}(-[A-Za-z0-9]{2,8})*$');
