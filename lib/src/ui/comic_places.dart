/// A comic's places (#1420), as a link and the pane's opening ask for them: a
/// place is a page of the comic, and in a stream how far down it.
library;

import 'package:niman/src/reading/book_location.dart';
import 'package:niman/src/reading/reading_positions.dart';
import 'package:niman/src/ui/place_link_button.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:path/path.dart' as p;

/// Where a comic of [pageCount] pages opens: the [linked] page, else where it
/// was [saved], else its first, held to the comic's pages.
PdfLocation comicStartOf(
  int pageCount,
  PdfLocation? linked,
  BookLocation? saved,
) {
  final place = linked ?? (saved is PdfLocation ? saved : null);
  if (place == null) return const PdfLocation(page: 1);
  return PdfLocation(
    page: place.page.clamp(1, pageCount),
    fraction: place.fraction.clamp(0, 1).toDouble(),
  );
}

/// The page [page] (from 1) of the comic at [path], as a place to link to;
/// null where the comic is outside a library, which has no place to link to.
PlaceToLink? comicPlaceLink(
  String path,
  ReadingPositions? positions,
  int page,
) {
  final key = positions?.keyOf(path);
  if (key == null) return null;
  return (
    path: key,
    place: PdfLocation(page: page),
    label: AppStrings.pdfPageLabel(p.basenameWithoutExtension(path), page),
  );
}
