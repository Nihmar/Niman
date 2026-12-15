import 'package:niman/src/shelf/shelf_book.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:path/path.dart' as p;

/// What a library book's page says of the file (#1524), on one line: its
/// format, its series and place in it, where the file is when [withPath], and
/// where it came from.
///
/// The origin is the catalog's [origin] name; nothing when the book was added
/// by hand or its catalog is no longer known.
String localBookFacts(
  ShelfBook book, {
  required bool withPath,
  String? origin,
}) => [
  localBookFormat(book),
  ?_seriesOf(book),
  if (withPath) book.path,
  if (origin != null) AppStrings.catalogFromCatalog(origin),
].join(' \u00b7 ');

/// The file's own extension, upper-cased; the kind's name for one that has
/// none.
String localBookFormat(ShelfBook book) {
  final extension = p.extension(book.path);
  return extension.length > 1
      ? extension.substring(1).toUpperCase()
      : book.kind.name.toUpperCase();
}

String? _seriesOf(ShelfBook book) {
  final series = book.series;
  if (series == null || series.isEmpty) return null;
  final index = book.seriesIndex;
  return index == null || index.isEmpty ? series : '$series #$index';
}
