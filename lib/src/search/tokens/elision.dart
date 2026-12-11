/// The elided article or pronoun in front of an apostrophe (`l'amico`).
library;

/// [word] without its leading elision: what follows the apostrophe when the
/// text before it is one of [prefixes]. The index never hands a stemmer an
/// apostrophe (its tokenizer splits there, so `l'amico` is `l` and `amico`),
/// but the Snowball algorithms define the step and their vocabularies hold
/// such words.
String stripElision(String word, Set<String> prefixes) {
  final at = word.indexOf("'");
  if (at <= 0 || at >= word.length - 1) return word;
  return prefixes.contains(word.substring(0, at))
      ? word.substring(at + 1)
      : word;
}
