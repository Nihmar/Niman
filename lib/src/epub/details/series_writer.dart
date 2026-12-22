/// Writing a book's series into its package document.
library;

import 'package:niman/src/epub/details/epub_details_read.dart';
import 'package:niman/src/epub/details/metadata_editor.dart';

/// Puts the book [editor] edits in the series [name], at [place] of it when
/// it is not empty; in none when [name] is empty.
///
/// EPUB 3 says a series as a collection, and Calibre in two metas of its
/// own, which are all EPUB 2 has: a book that has both has both changed.
void writeSeries(MetadataEditor editor, String name, String place) {
  final metadata = editor.metadata;
  final collection = metadata.seriesCollection;
  final calibre = metadata.metasNamed(_calibreSeries).isNotEmpty;
  if (name.isEmpty) {
    if (collection != null) editor.remove(collection);
    _named(editor, _calibreSeries, '');
    _named(editor, _calibreIndex, '');
    return;
  }
  if (collection != null) {
    if (metadata.series?.name != name) {
      editor
        ..setText(collection, name)
        ..refine(collection, 'file-as', '');
    }
    final now = metadata.refinedText(collection, 'group-position');
    if (epubSeriesPlace(now) != place) {
      editor.refine(collection, 'group-position', place);
    }
  } else if (editor.isEpub3) {
    final id = editor.newId('series');
    editor.insertMeta([
      editor.property('belongs-to-collection', name, id: id),
      editor.refinement(id, 'collection-type', 'series'),
      if (place.isNotEmpty) editor.refinement(id, 'group-position', place),
    ]);
  }
  if (calibre || (collection == null && !editor.isEpub3)) {
    _named(editor, _calibreSeries, name);
    // `3.0`, when the place is still the third, stays as it is written.
    if (epubSeriesPlace(metadata.namedMeta(_calibreIndex)) != place) {
      _named(editor, _calibreIndex, place);
    }
  }
}

/// Has the one `<meta name="[name]">` say [value]; takes it out when it is
/// empty.
void _named(MetadataEditor editor, String name, String value) {
  final now = editor.metadata.metasNamed(name);
  if (value.isEmpty) {
    now.forEach(editor.remove);
  } else if (now.isEmpty) {
    editor.insertMeta([editor.namedMeta(name, value)]);
  } else {
    for (final meta in now) {
      editor.setAttributeOf(meta, 'content', value);
    }
  }
}

const String _calibreSeries = 'calibre:series';
const String _calibreIndex = 'calibre:series_index';
