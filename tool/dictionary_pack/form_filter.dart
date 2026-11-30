// The forms a pack leaves out: those that are a headword with a possessive
// suffix or a clitic stuck on. An agglutinative language lists every
// combination (Finnish *talossani*, "in my house", *talossanikin*...), and
// wiktextract's tables write them all out: about 108 forms a headword, the
// Finnish `.syn` alone 597 MB, 27 million records. A reader still finds
// *talossa* and *talo*: the case, number, person, tense, mood, voice,
// participle and infinitive forms stay.
//
// The tag names are wiktextract's (`src/wiktextract/tags.py`, checked
// 2026-11-30):
//  * `possessive` is in `valid_tags` ("Possession (marks who possesses)"),
//    and `title_contains_global_map` in `extractor/en/inflection.py` adds it
//    to every cell of a table whose title says "possessive" (the Finnish,
//    Hungarian and Turkish possessive tables);
//  * `singular-possessive` and `plural-possessive` ("käymisesi vs.
//    käymistenne") are the same table's headers for the possessor's number;
//  * `clitic`, `enclitic` and `proclitic` are in `valid_tags` as `misc`;
//    `inflection.py` adds `clitic` to a form it splits off a parenthesis.
//
// A table can also tag a possessive pronoun or determiner (English *my*,
// *mine*, from "possessive determiner" and "possessive pronoun"): they carry
// `determiner`, `pronoun`, `with-noun`, `without-noun` or
// `possessive-substantive` beside it, and they are words, not suffixed forms.

/// Why a form is left out of a pack.
enum FormLeftOut {
  /// The form has a possessive suffix.
  possessiveSuffix('possessive suffix'),

  /// The form has a clitic.
  clitic('clitic');

  new(this.label);

  /// What the report calls it.
  final String label;
}

const Set<String> _possessiveTags = {
  'possessive',
  'singular-possessive',
  'plural-possessive',
};

const Set<String> _cliticTags = {'clitic', 'enclitic', 'proclitic'};

const Set<String> _notASuffixTags = {
  'determiner',
  'pronoun',
  'with-noun',
  'without-noun',
  'possessive-substantive',
};

/// Why the form with [tags] is left out, or null when it stays. A form with
/// both a possessive suffix and a clitic counts as the clitic.
FormLeftOut? formLeftOut(Iterable<String> tags) {
  var possessive = false;
  var notASuffix = false;
  for (final tag in tags) {
    final lower = tag.toLowerCase();
    if (_cliticTags.contains(lower)) return FormLeftOut.clitic;
    possessive = possessive || _possessiveTags.contains(lower);
    notASuffix = notASuffix || _notASuffixTags.contains(lower);
  }
  return possessive && !notASuffix ? FormLeftOut.possessiveSuffix : null;
}

/// Counts of the forms left out, by [FormLeftOut.label].
typedef FormsLeftOut = Map<String, int>;

/// Adds [other]'s counts to [total].
void addFormsLeftOut(FormsLeftOut total, FormsLeftOut other) {
  other.forEach((label, count) {
    total[label] = (total[label] ?? 0) + count;
  });
}
