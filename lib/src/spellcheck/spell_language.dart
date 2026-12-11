/// Which dictionary checks a note written in a language (#1470).
///
/// A note names its language with `lang:` in its properties (`it`, `en-GB`,
/// `pt_BR`); the machine names its dictionaries its own way — hunspell's
/// `en_GB`, Windows' and Apple's language tags. These match the two.
library;

/// [code] as a language tag: the language in lower case, the region in upper
/// case, joined by a hyphen (`en_gb` is `en-GB`). An empty code is null.
String? languageTag(String code) {
  final parts = code.trim().split(RegExp('[-_]'));
  final language = parts.first.toLowerCase();
  if (language.isEmpty) return null;
  final rest = parts
      .skip(1)
      .where((part) => part.isNotEmpty)
      .map(
        (part) => part.length == 2
            ? part.toUpperCase()
            : '${part[0].toUpperCase()}${part.substring(1).toLowerCase()}',
      );
  return <String>[language, ...rest].join('-');
}

/// The dictionary of [available] that checks a note written in [language], or
/// null when none does.
///
/// A dictionary of the very tag (`en-GB` for `en_GB`) wins; else one of the
/// same language, `en_US` for `en`, taking one of [preferred] — the
/// library's chosen dictionaries — before another, and the first of the rest
/// in the order given.
String? dictionaryFor(
  String language,
  List<String> available, {
  List<String> preferred = const <String>[],
}) {
  final wanted = languageTag(language);
  if (wanted == null) return null;
  final primary = wanted.split('-').first;
  String? same;
  for (final name in [...preferred, ...available]) {
    final tag = languageTag(name);
    if (tag == null || !available.contains(name)) continue;
    if (tag == wanted) return name;
    if (same == null && tag.split('-').first == primary) same = name;
  }
  return same;
}
