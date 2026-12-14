/// Which languages a note is stemmed in, and how the set of them is named
/// (#1508).
library;

import 'package:niman/src/search/tokens/stem_language.dart';

/// The languages with a stemmer among the library's [dictionaries] (the
/// spell-check dictionaries chosen in Settings: `it_IT`, `en_US`), in the
/// order of [StemLanguage]. With none chosen it is the language of
/// [systemLocale], as the spell checker's own default is.
Set<StemLanguage> libraryStemLanguages(
  List<String> dictionaries, {
  required String systemLocale,
}) {
  final tags = dictionaries.isEmpty ? [systemLocale] : dictionaries;
  final found = <StemLanguage>{
    for (final tag in tags) ?StemLanguage.fromTag(tag),
  };
  return {
    for (final language in StemLanguage.values)
      if (found.contains(language)) language,
  };
}

/// The languages a note whose text says it is written in [noteTag] (`lang:`)
/// is stemmed in: its own, when it has one — none when that language has no
/// stemmer, and not the library's — else the library's [library].
List<StemLanguage> stemLanguagesOfNote(
  String? noteTag,
  Set<StemLanguage> library,
) {
  if (noteTag == null) return library.toList();
  final own = StemLanguage.fromTag(noteTag);
  return own == null ? const [] : [own];
}

/// A name for a set of stem languages that changes exactly when the stemmers
/// do: their codes in order, comma-separated; empty for none. What the index
/// stores to know the language set its stems were made with.
String stemSignature(Iterable<StemLanguage> languages) {
  final codes = [for (final language in languages) language.code]..sort();
  return codes.join(',');
}
