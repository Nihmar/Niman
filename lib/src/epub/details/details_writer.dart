/// Writing what changed of a book's details into its package document.
library;

import 'package:niman/src/core/plain_text.dart';
import 'package:niman/src/epub/details/authors_writer.dart';
import 'package:niman/src/epub/details/epub_details.dart';
import 'package:niman/src/epub/details/epub_details_field.dart';
import 'package:niman/src/epub/details/metadata_editor.dart';
import 'package:niman/src/epub/details/series_writer.dart';
import 'package:niman/src/epub/edit/chapter_entities.dart';
import 'package:niman/src/epub/package/package_document.dart';
import 'package:niman/src/epub/package/package_metadata.dart';

/// Has the book [editor] edits, which says [was], say [now]: only the fields
/// that differ are written. [at] is when, which an EPUB 3 says of itself.
void writeDetails(
  MetadataEditor editor,
  EpubDetails was,
  EpubDetails now,
  DateTime at,
) {
  final changed = now.changedFrom(was);
  if (changed.isEmpty) return;
  // What goes, first: nothing is then put in beside it.
  if (changed.contains(EpubDetailsField.subjects)) {
    _dropSubjects(editor, now.subjects);
  }
  const nothing = EpubDetails();
  for (final field in changed.where((field) => now.says(field, nothing))) {
    _write(editor, field, was, now);
  }
  for (final field in changed.where((field) => !now.says(field, nothing))) {
    _write(editor, field, was, now);
  }
  if (editor.isEpub3) _modified(editor, at);
}

void _write(
  MetadataEditor editor,
  EpubDetailsField field,
  EpubDetails was,
  EpubDetails now,
) {
  switch (field) {
    case EpubDetailsField.title:
      _title(editor, now.title);
    case EpubDetailsField.authors:
      writeAuthors(editor, was.authors, now.authors);
    case EpubDetailsField.series:
      writeSeries(editor, now.series, now.seriesIndex);
    case EpubDetailsField.year:
      _year(editor, now.year);
    case EpubDetailsField.publisher:
      _plain(editor, 'publisher', now.publisher);
    case EpubDetailsField.language:
      _language(editor, now.language);
    case EpubDetailsField.description:
      _plain(editor, 'description', _writtenDescription(now.description));
    case EpubDetailsField.subjects:
      _addSubjects(editor, now.subjects);
  }
}

/// The title, without what sorted the old one.
void _title(MetadataEditor editor, String title) {
  final now = editor.metadata.title;
  if (now == null) {
    editor.insertDublinCore([editor.dublinCore('title', title)]);
    return;
  }
  editor
    ..setText(now, title)
    ..refine(now, 'file-as', '');
  if (PackageMetadata.attributeOf(now, 'file-as') case final attribute?) {
    editor.removeAttributeOf(now, attribute.name.qualified);
  }
  editor.metadata.metasNamed('calibre:title_sort').forEach(editor.remove);
}

/// The year in the place of the whole date: the month and the day were of
/// another year.
void _year(MetadataEditor editor, int? year) {
  final now = editor.metadata.published;
  if (year == null) {
    if (now != null) editor.remove(now);
    return;
  }
  final written = '$year'.padLeft(4, '0');
  if (now != null) {
    editor.setText(now, written);
    return;
  }
  // Beside dates of something else, EPUB 2 says what this one is of.
  final told = !editor.isEpub3 && editor.metadata.named('date').isNotEmpty;
  editor.insertDublinCore([
    editor.dublinCore(
      'date',
      written,
      attributes: {'event': told ? 'publication' : ''},
    ),
  ]);
}

/// The first element [local], and the others left alone.
void _plain(MetadataEditor editor, String local, String text) {
  final now = editor.metadata.first(local);
  if (text.isEmpty) {
    if (now != null) editor.remove(now);
  } else if (now != null) {
    editor.setText(now, text);
  } else {
    editor.insertDublinCore([editor.dublinCore(local, text)]);
  }
}

/// A book has to say a language: one that is not known has a code too.
void _language(MetadataEditor editor, String language) {
  final others = editor.metadata.texts('language').length > 1;
  _plain(
    editor,
    'language',
    language.isEmpty && !others ? EpubDetails.undefinedLanguage : language,
  );
}

/// [text] as a reader of books reads it back: text that has a tag in it, as
/// a book about HTML may, would be taken for markup, and is written as such.
String _writtenDescription(String text) => looksLikeHtml(text)
    ? '<p>${escapeText(text).replaceAll('\n', '<br/>')}</p>'
    : text;

/// Takes out the subjects not in [subjects].
void _dropSubjects(MetadataEditor editor, List<String> subjects) {
  for (final element in editor.metadata.named('subject')) {
    final text = PackageMetadata.textOf(element);
    if (text.isNotEmpty && !subjects.contains(text)) editor.remove(element);
  }
}

/// Adds those of [subjects] the book has not, after the last it keeps.
void _addSubjects(MetadataEditor editor, List<String> subjects) {
  final kept = [
    for (final element in editor.metadata.named('subject'))
      if (subjects.contains(PackageMetadata.textOf(element))) element,
  ];
  final has = kept.map(PackageMetadata.textOf).toSet();
  final added = [
    for (final subject in subjects)
      if (!has.contains(subject)) editor.dublinCore('subject', subject),
  ];
  if (kept.isNotEmpty) {
    editor.insertAllAfter(kept.last, added);
  } else {
    editor.insertDublinCore(added);
  }
}

/// When the book was changed, which an EPUB 3 has to say.
void _modified(MetadataEditor editor, DateTime at) {
  final text = packageTime(at);
  final now = editor.metadata
      .named('meta')
      .where(
        (meta) =>
            meta.getAttribute('property') == modifiedProperty &&
            meta.getAttribute('refines') == null,
      )
      .firstOrNull;
  if (now != null) {
    editor.setText(now, text);
  } else {
    editor.insertMeta([editor.property(modifiedProperty, text)]);
  }
}
