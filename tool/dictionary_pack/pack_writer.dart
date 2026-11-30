// Writes a pack from the sorted entries: one merge, so a headword's entries
// from every part of speech meet, and the English edition's forms (for a pack
// built from its own edition) are met in the same walk.
//
// Nothing here holds the language: the entries arrive from an external sort,
// the forms leave for another, and the only per-headword memory is the group
// being written.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as p;

import 'dictzip_writer.dart';
import 'entry_html.dart';
import 'entry_records.dart';
import 'external_sorter.dart';
import 'largest_entries.dart';
import 'pack_collectors.dart';
import 'pack_groups.dart';
import 'pack_ifo.dart';
import 'pack_languages.dart';
import 'pack_report.dart';
import 'principal_forms.dart';
import 'record_io.dart';
import 'source_entry.dart';
import 'star_dict_order.dart';

/// What [writePack] is given besides the entries.
typedef PackSetup = ({
  PackLanguage language,
  String definitions,
  String source,
  Directory outDir,
  Directory workDir,
  SpillBudget budget,
  String date,
  bool dictzip,
  int dictLimit,
});

/// Writes the pack of [setup] into `setup.outDir` and returns its report.
/// [facts] is what the English edition says of the language, sorted by
/// lemma, for an own edition's pack; [skipped] the entries and
/// [formsLeftOut] the forms the parsers left out.
PackReport writePack(
  PackSetup setup,
  EntryCollector collector, {
  Iterable<SortRecord>? facts,
  Map<String, int> skipped = const {},
  Map<String, int> formsLeftOut = const {},
}) {
  final id = setup.language.id;
  setup.outDir.createSync(recursive: true);
  File file(String extension) =>
      File(p.join(setup.outDir.path, '$id.$extension'));
  final dict = BufferedFileWriter(file('dict'));
  final idx = BufferedFileWriter(file('idx'));
  final keys = File(p.join(setup.workDir.path, '$id.keys'));
  final keyWriter = BufferedFileWriter(keys);
  final syn = ExternalSorter(setup.workDir, '$id.syn', setup.budget);
  final cursor = facts == null ? null : FactCursor(facts);

  var headwords = 0;
  var inflectionHeadwords = 0;
  var senses = 0;
  var formsListed = 0;
  var entryBytesMax = 0;
  final largest = LargestEntries();
  var formsFromEnglish = 0;
  var sharedHeadwords = 0;
  var sharedOwnSenses = 0;
  var sharedEnglishSenses = 0;
  var fallbackHeadwords = 0;
  var mergedLemmas = 0;

  for (final group in packGroups(collector.sorter.drain(), cursor)) {
    final headword = utf8.decode(group.key);
    final sections = <String>[];
    final formOf = <String>{};
    final spans = <String, (String, String)>{};
    var groupSenses = 0;
    for (final record in group.records) {
      final part = decodeEntryPart(record.value);
      sections.add(part.section);
      formOf.addAll(part.formOf);
      groupSenses += part.senses;
      for (final line in part.forms) {
        final tab = line.indexOf('\t');
        spans.putIfAbsent(
          line,
          () => (line.substring(0, tab), line.substring(tab + 1)),
        );
      }
    }
    // The own edition's entry wins; the English edition's stands in only for
    // a headword the own edition lacks, and only its lemma entries do.
    final fallback = [...group.facts.whereType<EnglishSection>()];
    final isFallback = group.records.isEmpty;
    if (isFallback && fallback.isEmpty) continue;
    if (cursor != null) {
      final known = {for (final (_, form) in spans.values) form};
      var english = 0;
      var hasEnglishHeadword = false;
      for (final fact in group.facts) {
        switch (fact) {
          case EnglishHeadword(:final senses):
            hasEnglishHeadword = true;
            english += senses;
          case EnglishForm(:final form, :final tags):
            if (form != headword && known.add(form)) {
              spans['$tags\t$form'] = (tags, form);
              if (!isFallback) formsFromEnglish++;
            }
          case EnglishSection():
        }
      }
      if (isFallback) {
        for (final section in fallback) {
          sections.add(section.section);
          formOf.addAll(section.formOf);
          groupSenses += section.senses;
        }
        fallbackHeadwords++;
      } else if (hasEnglishHeadword) {
        sharedHeadwords++;
        sharedOwnSenses += groupSenses;
        sharedEnglishSenses += english;
      }
      if (fallback.isNotEmpty) mergedLemmas++;
    }

    // The entry lists a few of the forms; the `.syn` below gets all of them.
    final listed = selectListedForms(spans.values);
    final html = utf8.encode(
      renderEntry(headword, sections, [
        for (final (tags, form) in listed)
          renderForm(form, tags.isEmpty ? const [] : tags.split(' ')),
      ], definitions: isFallback ? fallbackLanguage : null),
    );
    largest.add(headword, html.length);
    if (html.length > entryBytesMax) entryBytesMax = html.length;
    final end = dict.position + html.length;
    if (end > 0xffffffff) {
      throw StateError('$id.dict outgrows 32-bit offsets at "$headword".');
    }
    if (setup.dictzip && end > setup.dictLimit) {
      throw PackTooLarge(
        id,
        headword,
        end,
        setup.dictLimit,
        largest.describe(),
      );
    }
    idx
      ..write(group.key)
      ..write(const [0])
      ..writeUint32(dict.position)
      ..writeUint32(html.length);
    dict.write(html);
    // The lemmas the entry names itself, for the join below.
    keyWriter.writeRecord(
      group.key,
      Uint8List.fromList(utf8.encode(formOf.join('\n'))),
    );
    // A record's value is its lemma's index, then the lemma, which the join
    // compares with what the form's own entry names.
    final index = Uint8List.fromList([
      ...(ByteData(4)..setUint32(0, headwords)).buffer.asUint8List(),
      ...group.key,
    ]);
    for (final form in {for (final (_, form) in spans.values) form}) {
      final bytes = utf8.encode(form);
      if (form != headword && bytes.length <= maxHeadwordBytes) {
        syn.add(Uint8List.fromList(bytes), index);
      }
    }
    headwords++;
    senses += groupSenses;
    formsListed += listed.length;
    if (sections.any((s) => s.contains('class="form-of"'))) {
      inflectionHeadwords++;
    }
  }
  dict.close();
  idx.close();
  keyWriter.close();

  final synRecords = _writeSyn(syn, keys, file('syn'));
  keys.deleteSync();
  final idxSize = file('idx').lengthSync();
  writeIfo(file('ifo'), (
    language: setup.language,
    definitions: setup.definitions,
    fallback: cursor == null ? null : fallbackLanguage,
    source: setup.source,
    wordCount: headwords,
    synWordCount: synRecords,
    idxFileSize: idxSize,
    date: setup.date,
  ));
  final sizes = <String, int>{
    'ifo': file('ifo').lengthSync(),
    'idx': idxSize,
    'syn': file('syn').lengthSync(),
    'dict': file('dict').lengthSync(),
  };
  if (setup.dictzip) {
    final packed = file('dict.dz');
    writeDictzip(file('dict'), packed, name: '$id.dict');
    file('dict').deleteSync();
    sizes['dict.dz'] = packed.lengthSync();
  }
  return PackReport(
    id: id,
    languages: setup.language.languages,
    definitions: setup.definitions,
    source: setup.source,
    headwords: headwords,
    inflectionHeadwords: inflectionHeadwords,
    sourceEntries: collector.entries,
    senses: senses,
    formsListed: formsListed,
    synRecords: synRecords,
    entryBytesMax: entryBytesMax,
    largestEntries: largest.entries,
    skipped: skipped,
    formsLeftOut: formsLeftOut,
    fileSizes: sizes,
    comparison: cursor == null
        ? null
        : EnglishComparison(
            englishHeadwords: cursor.headwords,
            englishSenses: cursor.senses,
            sharedHeadwords: sharedHeadwords,
            sharedOwnSenses: sharedOwnSenses,
            sharedEnglishSenses: sharedEnglishSenses,
            formsFromEnglish: formsFromEnglish,
            englishLemmas: cursor.lemmas,
            fallbackHeadwords: fallbackHeadwords,
            mergedLemmas: mergedLemmas,
          ),
  );
}

/// Writes the `.syn` from the sorted form records and returns how many records
/// it holds. A form that is also a headword keeps its record, since its own
/// entry may say nothing of this lemma (*ancora* is an adverb, and a form of
/// *ancorare*); it is left out only when that entry already names the lemma in
/// a form-of paragraph, which the panel makes a look-up. [keys] lists the
/// headwords in order, each with the lemmas its entry names.
int _writeSyn(ExternalSorter syn, File keys, File target) {
  final out = BufferedFileWriter(target);
  final headwords = BufferedFileReader(keys);
  var head = headwords.readRecord();
  SortRecord? previous;
  var count = 0;
  for (final record in syn.drain()) {
    if (previous != null && compareRecords(previous, record) == 0) {
      continue;
    }
    previous = record;
    while (head != null && compareStarDictKeys(head.key, record.key) < 0) {
      head = headwords.readRecord();
    }
    if (head != null && compareStarDictKeys(head.key, record.key) == 0) {
      final named = utf8.decode(head.value).split('\n');
      final lemma = utf8.decode(Uint8List.sublistView(record.value, 4));
      if (named.contains(lemma)) continue;
    }
    out
      ..write(record.key)
      ..write(const [0])
      ..write(Uint8List.sublistView(record.value, 0, 4));
    count++;
  }
  headwords.close();
  out.close();
  return count;
}
