/// Writing a book's authors into its package document.
library;

import 'package:niman/src/epub/details/epub_author.dart';
import 'package:niman/src/epub/details/metadata_editor.dart';
import 'package:niman/src/epub/package/package_metadata.dart';
import 'package:xml/xml.dart';

/// Makes the authors [was] of the book [editor] edits into [now].
///
/// An author who stays keeps the element that names them, with its id and
/// its role; when the order is another, the authors take the places of one
/// another, and the translator between two of them stays between. One taken
/// out goes with what refines it, and one put in comes after the author
/// before them.
void writeAuthors(
  MetadataEditor editor,
  List<EpubAuthor> was,
  List<EpubAuthor> now,
) {
  final creators = editor.metadata.creators;
  XmlElement elementOf(EpubAuthor author) => creators[author.place!].element;
  final before = {for (final author in was) author.place!: author};
  final kept = [
    for (final author in now)
      if (author.place != null) author,
  ];
  final order = kept.map(elementOf).toList();
  final slots = (kept.map((author) => author.place!).toList()..sort())
      .map((place) => creators[place].element)
      .toList();
  final removed = [
    for (final author in was)
      if (!kept.any((stays) => stays.place == author.place)) elementOf(author),
  ];
  final moved = [
    for (final (i, element) in order.indexed)
      if (!identical(element, slots[i])) element,
  ].isNotEmpty;

  if (moved) editor.setApart(order);
  for (final author in kept) {
    final element = elementOf(author);
    final old = before[author.place]!;
    if (old.name != author.name) editor.setText(element, author.name);
    if (old.fileAs != author.fileAs) _fileAs(editor, element, author.fileAs);
  }
  if (moved) {
    _moveSequence(editor, slots, order);
    editor.reorder(slots, order);
  }

  // The new ones, by how many of those who stay come before them.
  final added = <int, List<String>>{};
  var place = 0;
  for (final author in now) {
    if (author.place != null) {
      place++;
    } else {
      (added[place] ??= []).addAll(_markup(editor, author));
    }
  }
  final first = added.remove(0);
  if (first != null) {
    if (slots.isNotEmpty) {
      editor.insertAllBefore(slots.first, first);
    } else if (removed.isNotEmpty) {
      editor.replace(removed.removeAt(0), first);
    } else if (editor.metadata.title case final title?) {
      editor.insertAllAfter(title, first);
    } else {
      editor.insertDublinCore(first);
    }
  }
  for (final MapEntry(key: count, value: markup) in added.entries) {
    editor.insertAllAfter(slots[count - 1], markup);
  }
  removed.forEach(editor.remove);
}

/// The markup of [author], who the book has not: what names them, then what
/// refines it.
List<String> _markup(MetadataEditor editor, EpubAuthor author) {
  if (!editor.isEpub3) {
    return [
      editor.dublinCore(
        'creator',
        author.name,
        attributes: {'role': _author, 'file-as': author.fileAs},
      ),
    ];
  }
  final id = editor.newId('creator');
  return [
    editor.dublinCore('creator', author.name, id: id),
    editor.refinement(id, 'role', _author, scheme: 'marc:relators'),
    if (author.fileAs.isNotEmpty)
      editor.refinement(id, 'file-as', author.fileAs),
  ];
}

/// Has [element] sorted as [name], where the book says it: an attribute, a
/// refinement, or both.
void _fileAs(MetadataEditor editor, XmlElement element, String name) {
  final attribute = PackageMetadata.attributeOf(element, 'file-as');
  final refined = editor.metadata.refining(element, 'file-as').isNotEmpty;
  if (attribute != null) {
    if (name.isEmpty) {
      editor.removeAttributeOf(element, attribute.name.qualified);
    } else {
      editor.setOwnAttribute(element, 'file-as', name);
    }
  }
  if (refined || (attribute == null && editor.isEpub3)) {
    editor.refine(element, 'file-as', name);
  } else if (attribute == null && name.isNotEmpty) {
    editor.setOwnAttribute(element, 'file-as', name);
  }
}

/// The order some books also number their creators in stays with the places,
/// not with who was in them.
void _moveSequence(
  MetadataEditor editor,
  List<XmlElement> slots,
  List<XmlElement> order,
) {
  const property = 'display-seq';
  final numbers = [
    for (final slot in slots) editor.metadata.refinedText(slot, property) ?? '',
  ];
  for (final (i, element) in order.indexed) {
    editor.refine(element, property, numbers[i]);
  }
}

const String _author = 'aut';
