/// The word index of the notes: its columns, and what each weighs (#1507).
///
/// One place for both, so that the table is created with the columns the
/// ranking weighs and every `bm25` call of the app — the search, its ranking,
/// the unlinked mentions — uses the same weights.
library;

/// The columns of `notes_fts`, in the order the weights below name them.
///
/// `title` is the search title (frontmatter `title`, else the file name),
/// `aliases` the frontmatter aliases, `headings` the text of the headings,
/// `tags` the tags as words, and `body` the note's text.
const List<String> notesFtsColumns = [
  'title',
  'aliases',
  'headings',
  'tags',
  'body',
];

/// What a word weighs in each of [notesFtsColumns]: a word in a title counts
/// ten times what it counts in the body.
const List<double> notesFtsWeights = [10, 8, 4, 3, 1];

/// The `bm25` expression over `notes_fts`, lower the better, weighted by
/// [notesFtsWeights].
final String notesBm25 =
    'bm25(notes_fts, '
    '${notesFtsWeights.map((w) => w.toStringAsFixed(1)).join(', ')})';

/// The statement that makes `notes_fts`.
///
/// Contentless (`content=''`): the table is the index of the words and
/// holds no copy of the text they came from, which the notes on disk already
/// hold. `contentless_delete=1` lets a note's row be deleted by its rowid
/// alone, which a rewrite of the note does.
///
/// `prefix='2 3 4'` keeps the documents of every two-, three- and
/// four-letter prefix in the index itself (#1039): `co*` is read off one
/// list instead of merged from the lists of every term that starts with it,
/// which is what the first keystrokes of a word cost on a library with a
/// large vocabulary. The file grows by those lists.
final String createNotesFts =
    'CREATE VIRTUAL TABLE IF NOT EXISTS notes_fts USING '
    "fts5(${notesFtsColumns.join(', ')}, content = '', "
    'contentless_delete = 1, '
    "tokenize = 'unicode61 remove_diacritics 2', prefix = '2 3 4')";

/// The columns of `stems_fts` (#1508): the stems of `title`, `headings` and
/// `body` — only those that differ from their word, which the exact columns
/// hold already.
const List<String> stemsFtsColumns = [
  'title_stem',
  'headings_stem',
  'body_stem',
];

/// What a stem weighs in each of [stemsFtsColumns]: two fifths of the exact
/// column it stems, so a note with the word itself, which has both, still
/// ranks above one that has only another form.
const List<double> stemsFtsWeights = [4, 1.5, 0.4];

/// The `bm25` expression over `stems_fts`, weighted by [stemsFtsWeights].
final String stemsBm25 =
    'bm25(stems_fts, '
    '${stemsFtsWeights.map((w) => w.toStringAsFixed(1)).join(', ')})';

/// The statement that makes `stems_fts`: contentless like `notes_fts`, with
/// no prefix index (a stem is looked up whole) and `detail = full`, the
/// default, because `bm25` of a table without positions is 0 for every row.
final String createStemsFts =
    'CREATE VIRTUAL TABLE IF NOT EXISTS stems_fts USING '
    "fts5(${stemsFtsColumns.join(', ')}, content = '', "
    'contentless_delete = 1, '
    "tokenize = 'unicode61 remove_diacritics 2')";
