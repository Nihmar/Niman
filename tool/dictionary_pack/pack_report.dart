// What a build measured of a pack: the numbers the sizes in the settings and
// the bar for an own edition (docs/records/dictionary.md, "The packs") are set
// from. The pipeline reports them; it does not decide the bar.

/// An own edition's pack set against what the English edition has for the same
/// language.
final class EnglishComparison {
  /// The numbers of one comparison.
  const new({
    required this.englishHeadwords,
    required this.englishSenses,
    required this.sharedHeadwords,
    required this.sharedOwnSenses,
    required this.sharedEnglishSenses,
    required this.formsFromEnglish,
    required this.englishLemmas,
    required this.fallbackHeadwords,
    required this.mergedLemmas,
  });

  /// The headwords the English edition has for the language.
  final int englishHeadwords;

  /// The senses it has for them.
  final int englishSenses;

  /// The headwords both editions have.
  final int sharedHeadwords;

  /// On those, the senses of the own edition...
  final int sharedOwnSenses;

  /// ... and of the English one.
  final int sharedEnglishSenses;

  /// The forms the own edition's pack gained from the English one.
  final int formsFromEnglish;

  /// The headwords the English edition has an entry for that is not an
  /// inflection page (a lemma).
  final int englishLemmas;

  /// The entries the pack took from the English edition, for words its own
  /// edition lacks.
  final int fallbackHeadwords;

  /// Of the English lemmas, those the merged pack has, from either edition.
  final int mergedLemmas;

  /// The share of the English edition's headwords the own edition has.
  double get coverage =>
      englishHeadwords == 0 ? 0 : sharedHeadwords / englishHeadwords;

  /// The share of the English edition's lemmas the merged pack has.
  double get mergedCoverage =>
      englishLemmas == 0 ? 0 : mergedLemmas / englishLemmas;

  /// The own edition's senses for each of the shared headwords, against the
  /// English edition's.
  double get senseRatio =>
      sharedEnglishSenses == 0 ? 0 : sharedOwnSenses / sharedEnglishSenses;

  /// The JSON form.
  Map<String, Object?> toJson() => {
    'englishHeadwords': englishHeadwords,
    'englishSenses': englishSenses,
    'sharedHeadwords': sharedHeadwords,
    'coverage': _round(coverage),
    'sharedOwnSenses': sharedOwnSenses,
    'sharedEnglishSenses': sharedEnglishSenses,
    'senseRatio': _round(senseRatio),
    'formsFromEnglish': formsFromEnglish,
    'englishLemmas': englishLemmas,
    'fallbackHeadwords': fallbackHeadwords,
    'mergedLemmas': mergedLemmas,
    'mergedCoverage': _round(mergedCoverage),
  };
}

/// The size of one entry in the `.dict`, by headword.
typedef EntrySize = ({String headword, int bytes});

/// What one pack holds and weighs.
final class PackReport {
  /// The report of the pack [id].
  new({
    required this.id,
    required this.languages,
    required this.definitions,
    required this.source,
    required this.headwords,
    required this.inflectionHeadwords,
    required this.sourceEntries,
    required this.senses,
    required this.formsListed,
    required this.synRecords,
    required this.entryBytesMax,
    required this.largestEntries,
    required this.skipped,
    required this.fileSizes,
    this.formsLeftOut = const {},
    this.comparison,
  });

  /// `niman-it`.
  final String id;

  /// The app languages it serves.
  final List<String> languages;

  /// The language of its glosses.
  final String definitions;

  /// The Wiktionary editions it was built from.
  final String source;

  /// The `.idx` entries.
  final int headwords;

  /// Of them, those with a section that is a form or spelling of another.
  final int inflectionHeadwords;

  /// The wiktextract entries kept (a headword has one per part of speech).
  final int sourceEntries;

  /// The senses in the pack.
  final int senses;

  /// The forms the entries list (at most a dozen each, for display).
  final int formsListed;

  /// The `.syn` records: every form that leads to a lemma.
  final int synRecords;

  /// The size of the biggest entry in the `.dict`, in bytes.
  final int entryBytesMax;

  /// The few biggest entries, the biggest first: what to look at when a pack
  /// outgrows what dictzip holds.
  final List<EntrySize> largestEntries;

  /// The source entries left out, by reason.
  final Map<String, int> skipped;

  /// The forms left out of the entries and the `.syn`, by reason: a
  /// possessive suffix or a clitic (`form_filter.dart`).
  final Map<String, int> formsLeftOut;

  /// The size in bytes of each file, by extension (`ifo`, `idx`, `syn`,
  /// `dict`, `dict.dz`), and of the `tar.gz` once it is made.
  final Map<String, int> fileSizes;

  /// Against the English edition, for an own edition.
  final EnglishComparison? comparison;

  /// The senses a headword has on average.
  double get sensesPerHeadword => headwords == 0 ? 0 : senses / headwords;

  /// The size of an entry in the `.dict` on average, in bytes.
  double get entryBytesMean =>
      headwords == 0 ? 0 : (fileSizes['dict'] ?? 0) / headwords;

  /// The JSON form.
  Map<String, Object?> toJson() => {
    'id': id,
    'languages': languages,
    'definitions': definitions,
    'source': source,
    'headwords': headwords,
    'inflectionHeadwords': inflectionHeadwords,
    'sourceEntries': sourceEntries,
    'senses': senses,
    'sensesPerHeadword': _round(sensesPerHeadword),
    'formsListed': formsListed,
    'synRecords': synRecords,
    'entryBytesMean': _round(entryBytesMean),
    'entryBytesMax': entryBytesMax,
    'largestEntries': [
      for (final e in largestEntries)
        {'headword': e.headword, 'bytes': e.bytes},
    ],
    'skipped': skipped,
    'formsLeftOut': formsLeftOut,
    'fileSizes': fileSizes,
    if (comparison case final c?)
      'english': {
        ...c.toJson(),
        'ownHeadwords': headwords - c.fallbackHeadwords,
      },
  };

  /// The readable lines of the report.
  String summary() {
    final out = StringBuffer()
      ..writeln('$id  (${languages.join(', ')}; definitions: $definitions)')
      ..writeln('  source           $source')
      ..writeln(
        '  headwords        $headwords '
        '($inflectionHeadwords are an inflected form or spelling)',
      )
      ..writeln(
        '  senses           $senses '
        '(${sensesPerHeadword.toStringAsFixed(2)} per headword)',
      )
      ..writeln('  forms listed     $formsListed (in the entries)')
      ..writeln('  .syn records     $synRecords (every form)')
      ..writeln(
        '  entry size       mean ${entryBytesMean.toStringAsFixed(0)}, '
        'max $entryBytesMax bytes',
      );
    if (largestEntries.isNotEmpty) {
      final biggest = largestEntries.map((e) => '${e.headword} ${e.bytes}');
      out.writeln('  largest entries  ${biggest.join(', ')}');
    }
    fileSizes.forEach(
      (name, size) => out.writeln('  ${'.$name'.padRight(15)}  $size bytes'),
    );
    if (skipped.isNotEmpty) {
      final left = skipped.entries.map((e) => '${e.key}: ${e.value}');
      out.writeln('  left out         ${left.join(', ')}');
    }
    if (formsLeftOut.isNotEmpty) {
      final left = formsLeftOut.entries.map((e) => '${e.key}: ${e.value}');
      out.writeln('  forms left out   ${left.join(', ')}');
    }
    final c = comparison;
    if (c != null) {
      out
        ..writeln('  against the English edition:')
        ..writeln(
          '    english headwords  ${c.englishHeadwords} '
          '(${c.englishSenses} senses)',
        )
        ..writeln(
          '    shared headwords   ${c.sharedHeadwords} '
          '(coverage ${(c.coverage * 100).toStringAsFixed(1)}%)',
        )
        ..writeln(
          '    senses on shared   own ${c.sharedOwnSenses} vs '
          'english ${c.sharedEnglishSenses} '
          '(ratio ${c.senseRatio.toStringAsFixed(2)})',
        )
        ..writeln('    forms from english ${c.formsFromEnglish}')
        ..writeln(
          '    entries            own ${headwords - c.fallbackHeadwords}, '
          'fallback from english ${c.fallbackHeadwords}',
        )
        ..writeln(
          '    merged coverage    ${c.mergedLemmas} of ${c.englishLemmas} '
          'english lemmas (${(c.mergedCoverage * 100).toStringAsFixed(1)}%)',
        );
    }
    return out.toString();
  }
}

double _round(double value) => (value * 10000).round() / 10000;
