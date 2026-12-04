// A comic's place is a PDF's (#1420): a page, and how far down it; a link may
// name an area of the page, in percent of it, which no position holds.
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/reading/book_location.dart';

void main() {
  PdfLocation? read(String fragment) {
    final place = BookLocation.fromFragment(fragment);
    return place is PdfLocation ? place : null;
  }

  const area = (left: 52.0, top: 27.0, right: 96.0, bottom: 50.0);

  test('a page names an area of itself', () {
    expect(
      read('page=12&area=52,27,96,50'),
      const PdfLocation(page: 12, area: area),
    );
  });

  test('an area is written whole, and read back as it was', () {
    const place = PdfLocation(page: 12, area: area);
    expect(place.toFragment(), 'page=12&area=52,27,96,50');
    expect(read(place.toFragment()), place);
  });

  test('an area keeps one decimal, and drops a zero one', () {
    const place = PdfLocation(
      page: 3,
      area: (left: 0.5, top: 10.0, right: 99.9, bottom: 100.0),
    );
    expect(place.toFragment(), 'page=3&area=0.5,10,99.9,100');
    expect(read(place.toFragment()), place);
    expect(read('page=3&area=10.04,20.06,30.26,40.0')?.area, (
      left: 10.0,
      top: 20.1,
      right: 30.3,
      bottom: 40.0,
    ));
  });

  test('is read among other keys, the case and the spaces of a key aside', () {
    expect(read('height=400&Page=2&AREA=1,2,3,4')?.area, (
      left: 1.0,
      top: 2.0,
      right: 3.0,
      bottom: 4.0,
    ));
    expect(read('page=2&area=1%2C2%2C3%2C4')?.area?.right, 3.0);
  });

  test('that is not an area is passed over, the page kept', () {
    for (final bad in [
      'area=',
      'area=1,2,3',
      'area=1,2,3,4,5',
      'area=a,b,c,d',
      'area=-1,2,3,4',
      'area=1,2,101,4',
      'area=NaN,2,3,4',
      'area=Infinity,2,3,4',
      'area=50,2,40,4',
      'area=50,2,50,4',
      'area=1,20,3,20',
      'area=1,20,3,10',
    ]) {
      expect(read('page=7&$bad'), const PdfLocation(page: 7), reason: bad);
    }
  });

  test('without a page, an area is no place', () {
    expect(BookLocation.fromFragment('area=1,2,3,4'), isNull);
    expect(read('page=0&area=1,2,3,4'), isNull);
  });

  test('goes with a passage, and is told apart from a page without', () {
    const place = PdfLocation(page: 4, chars: (start: 1, end: 9), area: area);
    expect(place.toFragment(), 'page=4&chars=1-9&area=52,27,96,50');
    expect(read(place.toFragment()), place);
    expect(
      place == const PdfLocation(page: 4, chars: (start: 1, end: 9)),
      isFalse,
    );
    expect(
      const PdfLocation(page: 4, area: area).hashCode,
      isNot(const PdfLocation(page: 4).hashCode),
    );
  });

  test('is not in the JSON: a position has no area', () {
    const place = PdfLocation(page: 5, fraction: 0.5, area: area);
    expect(place.toJson(), {'page': 5, 'fraction': 0.5});
    expect(
      BookLocation.fromJson(place.toJson()),
      const PdfLocation(page: 5, fraction: 0.5),
    );
  });

  test('does not change what a position is near', () {
    const here = PdfLocation(page: 5, fraction: 0.5, area: area);
    expect(here.isNear(const PdfLocation(page: 5, fraction: 0.51)), isTrue);
  });
}
