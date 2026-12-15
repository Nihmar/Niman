/// A comic's places (#1420), as a link and the pane's opening ask for them: a
/// place is a page of the comic, and in a stream how far down it.
library;

import 'package:niman/src/reading/book_location.dart';
import 'package:niman/src/reading/reading_positions.dart';
import 'package:niman/src/ui/place_link_button.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:path/path.dart' as p;

/// How far down its page a stream is set to show [place] (#1420): where the
/// place says, or, for a place that names an area, a little above the area.
double comicFractionOf(PdfLocation place) {
  final area = place.area;
  if (area == null || place.fraction > 0) return place.fraction;
  return ((area.top - _areaMargin) / 100).clamp(0, 1).toDouble();
}

/// What a stream shows above an area it is brought to, in percent of a page.
const double _areaMargin = 3;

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
    fraction: comicFractionOf(place).clamp(0, 1).toDouble(),
    area: place.area,
  );
}

/// The page [page] (from 1) of the comic at [path], as a place to link to;
/// null where the comic is outside a library, or no file, which have no place
/// to link to.
PlaceToLink? comicPlaceLink(
  String? path,
  ReadingPositions? positions,
  int page,
) {
  final key = path == null ? null : positions?.keyOf(path);
  if (path == null || key == null) return null;
  return (
    path: key,
    place: PdfLocation(page: page),
    label: AppStrings.pdfPageLabel(p.basenameWithoutExtension(path), page),
  );
}
