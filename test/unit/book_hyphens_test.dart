// The one function that joins the words a PDF page cuts at a line's end
// (#1510), for the index and for the excerpt.
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/search/books/book_hyphens.dart';

void main() {
  test('a word cut at the end of a line is joined', () {
    expect(joinHyphenated('un esem-\npio di testo'), 'un esempio di testo');
    expect(joinHyphenated('un esem-\r\n  pio'), 'un esempio');
    expect(joinHyphenated('esem\u00AD\npio'), 'esempio');
    expect(joinHyphenated('perch\u00E9-\n\u00E0'), 'perch\u00E9\u00E0');
  });

  test("a hyphen that is the writer's own stays", () {
    expect(joinHyphenated('Nord-\nEst'), 'Nord-\nEst');
    expect(joinHyphenated('1990-\n2000'), '1990-\n2000');
    expect(joinHyphenated('a - b\nc'), 'a - b\nc');
    expect(joinHyphenated('italo-americano e\nvia'), 'italo-americano e\nvia');
    expect(joinHyphenated('--\nabc'), '--\nabc');
  });

  test('lines that do not end in a cut word are kept', () {
    const text = 'one\ntwo\n\nthree';
    expect(joinHyphenated(text), text);
    expect(identical(joinHyphenated(text), text), isTrue);
  });

  test('several cuts in a page, in two scripts', () {
    expect(
      joinHyphenated('inter-\nnazionale e гео-\nграфия, ok-\nay'),
      'internazionale e география, okay',
    );
  });
}
