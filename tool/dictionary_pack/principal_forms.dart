// Which of a headword's forms an entry lists. The `forms` division is a short
// display list: the full set of forms is in the `.syn`, one record each, and
// that is what makes a form findable. An inflection table (a Finnish noun has
// hundreds of forms) written into every entry made a pack's `.dict` too big
// for dictzip, and far too big a download.

/// The most forms an entry lists.
const int maxListedForms = 12;

/// The most tags a listed form carries. A form with more is a cell deep in a
/// table (`first-person singular present indicative active`); it is left out
/// of the list and not cut short, since a shortened tag list says something
/// else. It stays in the `.syn`.
const int maxFormTags = 4;

/// The tags that name a principal part, wiktextract's own vocabulary and no
/// language's: a form all of whose tags are here is one a dictionary prints.
///  * the number, gender and degree a noun or an adjective is given in
///    (`plural`, `feminine`, `comparative`);
///  * a verb's parts (`infinitive`, `participle`, `gerund`, `supine`, with
///    `past` and `present`) and English's third person;
///  * the base case and the genitive (`nominative`, `absolutive` for Basque,
///    `genitive`), and the definiteness of Danish or Basque;
///  * the other script of a spelling (`Latin`, `Cyrillic`, `romanization`).
const Set<String> principalTags = {
  'singular',
  'plural',
  'dual',
  'masculine',
  'feminine',
  'neuter',
  'common',
  'comparative',
  'superlative',
  'infinitive',
  'participle',
  'gerund',
  'supine',
  'past',
  'present',
  'third-person',
  'nominative',
  'absolutive',
  'genitive',
  'definite',
  'indefinite',
  'Latin',
  'Cyrillic',
  'romanization',
};

/// A form as the pipeline carries it: its tags (space-separated) and text.
typedef FormLine = (String tags, String form);

/// The forms an entry lists out of all of a headword's [forms], at most
/// [maxListedForms].
///
/// 1. The principal ones first: those whose tags are all in
///    [principalTags], the shortest tag lists first (`plural` before
///    `feminine plural`), in the source's order between equals. A form with
///    no tags is an alternative spelling and counts as one.
/// 2. Then the others, in the source's order.
///
/// A form the source lists under several tag combinations appears once, under
/// the best-ranked one, since the list is for the text. A form with more than
/// [maxFormTags] tags is never listed.
List<FormLine> selectListedForms(Iterable<FormLine> forms) {
  // The first of each text, in the source's order; a principal form with
  // fewer tags replaces one with more.
  final principal = <String, (int, int, FormLine)>{};
  final others = <String, FormLine>{};
  var at = 0;
  for (final line in forms) {
    final (tags, form) = line;
    final names = tags.isEmpty ? const <String>[] : tags.split(' ');
    final order = at++;
    if (names.length > maxFormTags) continue;
    if (names.every(principalTags.contains)) {
      final held = principal[form];
      if (held == null || names.length < held.$1) {
        principal[form] = (names.length, order, line);
      }
    } else {
      others.putIfAbsent(form, () => line);
    }
  }
  final ranked = principal.values.toList()
    ..sort((a, b) {
      final byTags = a.$1.compareTo(b.$1);
      return byTags != 0 ? byTags : a.$2.compareTo(b.$2);
    });
  final listed = <FormLine>[
    for (final (_, _, line) in ranked.take(maxListedForms)) line,
  ];
  for (final entry in others.entries) {
    if (listed.length >= maxListedForms) break;
    if (!principal.containsKey(entry.key)) listed.add(entry.value);
  }
  return listed;
}
