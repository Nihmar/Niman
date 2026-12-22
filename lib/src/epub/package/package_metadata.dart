import 'package:niman/src/epub/epub_creator.dart';
import 'package:xml/xml.dart';

/// What a package document says of its book, element by element: which one
/// of several is the title, the date, the series. The one reading of it:
/// what shows a book and what edits it go by the same.
final class PackageMetadata {
  new _(this.element, this._all);

  /// The metadata of the package document [opf]; null when it has none.
  static PackageMetadata? of(XmlDocument opf) {
    final metadata = opf.descendantElements
        .where((element) => element.localName == 'metadata')
        .firstOrNull;
    if (metadata == null) return null;
    final all = <String, List<XmlElement>>{};
    void walk(XmlElement parent) {
      for (final child in parent.childElements) {
        final name = child.localName.toLowerCase();
        if (_terms.contains(name)) {
          (all[name] ??= []).add(child);
        } else {
          // `<dc-metadata>` and `<x-metadata>`, of the first EPUBs.
          walk(child);
        }
      }
    }

    walk(metadata);
    return PackageMetadata._(metadata, all);
  }

  /// The `<metadata>`.
  final XmlElement element;

  final Map<String, List<XmlElement>> _all;

  /// Every element named [local] (`title`, `creator`, `meta`), in order.
  List<XmlElement> named(String local) => _all[local] ?? const [];

  /// The words of [element], one blank between each.
  static String textOf(XmlElement element) => cleanText(element.innerText);

  /// [text] with one blank between its words and none around them.
  static String cleanText(String text) => text.replaceAll(_space, ' ').trim();

  /// What every element named [local] says, the ones that say nothing left
  /// out.
  List<String> texts(String local) => [
    for (final element in named(local))
      if (textOf(element) case final text when text.isNotEmpty) text,
  ];

  /// The first element named [local] that says something, else the first:
  /// where that is read, and written.
  XmlElement? first(String local) => _saying([named(local)]);

  /// The book's title: the one refined as the main one, else the first that
  /// is not refined as another kind of title, a subtitle say, else the first.
  late final XmlElement? title = () {
    final titles = named('title');
    String? type(XmlElement title) =>
        refinedText(title, 'title-type')?.toLowerCase();
    return _saying([
      titles.where((title) => type(title) == 'main'),
      titles.where((title) => type(title) == null),
      titles,
    ]);
  }();

  /// The date it was published on: the one that says so, else the one that
  /// does not say what it is the date of. A book that dates only its making
  /// or its changes has none.
  late final XmlElement? published = () {
    final dates = named('date');
    String? event(XmlElement date) => attribute(date, 'event')?.toLowerCase();
    return _saying([
      dates.where((date) => event(date) == 'publication'),
      dates.where((date) => event(date) == 'original-publication'),
      dates.where((date) => event(date) == null),
    ]);
  }();

  /// The creators the book names, in order, with what each says.
  late final List<({XmlElement element, EpubCreator creator})> creators = [
    for (final element in named('creator'))
      if (textOf(element) case final name when name.isNotEmpty)
        (
          element: element,
          creator: EpubCreator(
            name,
            fileAs:
                attribute(element, 'file-as') ??
                refinedText(element, 'file-as'),
            role: attribute(element, 'role') ?? _role(element),
          ),
        ),
  ];

  /// The collection that is the series (EPUB 3); null when the book is in
  /// none, or says its series the way Calibre does and no collection says it
  /// is one.
  late final XmlElement? seriesCollection = () {
    final collections = [
      for (final meta in named('meta'))
        if (meta.getAttribute('property') == 'belongs-to-collection' &&
            meta.getAttribute('refines') == null &&
            textOf(meta).isNotEmpty)
          meta,
    ];
    String? type(XmlElement meta) =>
        refinedText(meta, 'collection-type')?.toLowerCase();
    return collections.where((meta) => type(meta) == 'series').firstOrNull ??
        collections.where((meta) => type(meta) == null).firstOrNull ??
        (namedMeta('calibre:series') == null ? collections.firstOrNull : null);
  }();

  /// The series and the book's place in it; null when it is in none.
  late final ({String name, String? index})? series = () {
    if (seriesCollection case final collection?) {
      return (
        name: textOf(collection),
        index: refinedText(collection, 'group-position'),
      );
    }
    final name = namedMeta('calibre:series');
    if (name == null) return null;
    return (name: name, index: namedMeta('calibre:series_index'));
  }();

  /// Every `<meta name="[name]">`.
  List<XmlElement> metasNamed(String name) => [
    for (final meta in named('meta'))
      if (meta.getAttribute('name') == name) meta,
  ];

  /// What `<meta name="[name]" content="…">` says; null when nothing.
  String? namedMeta(String name) =>
      metasNamed(name)
          .map((meta) => cleanText(meta.getAttribute('content') ?? ''))
          .where((text) => text.isNotEmpty)
          .firstOrNull;

  /// What refines [element] (`<meta refines="#id">`, `<link refines>`), of
  /// [property] alone when it is given.
  List<XmlElement> refining(XmlElement element, [String? property]) {
    final id = element.getAttribute('id')?.trim() ?? '';
    if (id.isEmpty) return const [];
    return [
      for (final other in [...named('meta'), ...named('link')])
        if (other.getAttribute('refines')?.trim() == '#$id')
          if (property == null || other.getAttribute('property') == property)
            other,
    ];
  }

  /// What the refinement [property] of [element] says; null when nothing.
  String? refinedText(XmlElement element, String property) =>
      _refinedTexts(element, property).firstOrNull;

  /// The attribute of [element] whose name, without its prefix, is [local].
  static XmlAttribute? attributeOf(XmlElement element, String local) => element
      .attributes
      .where((attribute) => attribute.name.local == local)
      .firstOrNull;

  /// What the attribute [local] of [element] says; null when nothing.
  static String? attribute(XmlElement element, String local) {
    final text = cleanText(attributeOf(element, local)?.value ?? '');
    return text.isEmpty ? null : text;
  }

  /// Who has several parts is an author when one of them is.
  String? _role(XmlElement creator) {
    final roles = _refinedTexts(creator, 'role');
    return roles
            .where((role) => EpubCreator('', role: role).isAuthor)
            .firstOrNull ??
        roles.firstOrNull;
  }

  Iterable<String> _refinedTexts(XmlElement element, String property) =>
      refining(element, property).map(textOf).where((text) => text.isNotEmpty);

  /// The first element that says something, of the first of [groups] that has
  /// one; the first of all when none does.
  static XmlElement? _saying(List<Iterable<XmlElement>> groups) {
    final all = groups.expand((group) => group);
    return all.where((element) => textOf(element).isNotEmpty).firstOrNull ??
        all.firstOrNull;
  }

  /// The names read: the terms of Dublin Core, and the package's own.
  static const Set<String> _terms = {
    'title',
    'creator',
    'subject',
    'description',
    'publisher',
    'contributor',
    'date',
    'type',
    'format',
    'identifier',
    'source',
    'language',
    'relation',
    'coverage',
    'rights',
    'meta',
    'link',
  };

  static final RegExp _space = RegExp(r'\s+');
}
