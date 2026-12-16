// Where a reader's contents open: the entry being read a third of the way
// down, the list's ends never leaving room they could fill, and only the
// rows around it measured.
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/ui/reader_contents/reader_contents_place.dart';

void main() {
  ReaderContentsPlace place(
    int row, {
    int count = 60,
    double viewport = 300,
    double Function(int row)? heightOf,
  }) => readerContentsPlace(
    count: count,
    row: row,
    viewport: viewport,
    heightOf: heightOf ?? (_) => 30,
  );

  test('in the middle, the row has the ones before it above', () {
    // A lead of 90: three rows.
    expect(place(30), (first: 27, offset: 0));
  });

  test('near the start, the list is at its start', () {
    expect(place(0), (first: 0, offset: 0));
    expect(place(2), (first: 0, offset: 0));
  });

  test('near the end, the last row is at the bottom', () {
    expect(place(59), (first: 50, offset: 0));
    expect(place(59, viewport: 290), (first: 50, offset: 10));
  });

  test('a list shorter than the view is at its start', () {
    expect(place(3, count: 5), (first: 0, offset: 0));
  });

  test('a row that is not there is the first, and no rows are none', () {
    expect(place(-1), (first: 0, offset: 0));
    expect(place(0, count: 0), (first: 0, offset: 0));
  });

  test('rows of their own heights', () {
    // Two lines every other row: 45 + 30 fit the lead, the next does not.
    expect(place(31, heightOf: (row) => row.isEven ? 45 : 30), (
      first: 29,
      offset: 0,
    ));
  });

  test('ten thousand rows are not measured to open at one', () {
    final measured = <int>{};
    place(
      5000,
      count: 10000,
      heightOf: (row) {
        measured.add(row);
        return 30;
      },
    );
    expect(measured.length, lessThan(20));
  });
}
