import 'package:niman/src/epub/edit/chapter_markup.dart';

/// A file the package document lists.
final class PackageItem {
  /// The item [element], whose file is at [path] of the zip.
  const new(this.element, this.path);

  /// Its element.
  final XEl element;

  /// Its file, as a path in the zip.
  final String path;

  /// Its id, empty when it has none.
  String get id => element.id;

  /// Its media type, in lower case.
  String get mediaType =>
      (element.attr('media-type') ?? '').trim().toLowerCase();

  /// What EPUB 3 says of it: `nav`, `cover-image`.
  List<String> get properties => (element.attr('properties') ?? '')
      .split(blank)
      .where((property) => property.isNotEmpty)
      .toList();

  /// Whether it is a picture.
  bool get isPicture => mediaType.startsWith('image/');

  /// What stands between the properties of an item.
  static final RegExp blank = RegExp(r'\s+');
}
