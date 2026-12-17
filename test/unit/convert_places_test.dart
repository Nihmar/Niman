// Where the results are, said in few places (#1548).
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/convert/convert_places.dart';
import 'package:niman/src/convert/convert_report.dart';
import 'package:path/path.dart' as p;

void main() {
  final root = p.absolute('lib-root');
  String at(String rel) => p.join(root, rel);

  List<ConvertLanding> books(int count, {String Function(int n)? folder}) => [
    for (var n = 0; n < count; n++)
      ConvertLanding(
        at(p.join(folder?.call(n) ?? 'Books', 'Book $n')),
        isFolder: true,
      ),
  ];

  group('the places named', () {
    test('a few are named one by one', () {
      final landings = books(3);
      expect(convertPlaces(landings), landings);
    });

    test('forty books in one folder are that folder', () {
      final places = convertPlaces(books(40));
      expect(places.map((place) => place.path), [at('Books')]);
      expect(places.single.isFolder, isTrue);
    });

    test('files are in the folder that holds them, not above it', () {
      final pdfs = [
        for (var n = 0; n < 5; n++)
          ConvertLanding(at(p.join('Out', 'Pages', 'p$n.pdf'))),
      ];
      expect(convertPlaces(pdfs).map((place) => place.path), [
        at(p.join('Out', 'Pages')),
      ]);
    });

    test('books in a few folders are those folders', () {
      final places = convertPlaces(books(40, folder: (n) => 'Shelf ${n % 3}'));
      expect(places.map((place) => place.path).toSet(), {
        at('Shelf 0'),
        at('Shelf 1'),
        at('Shelf 2'),
      });
    });

    test('books in many folders are the folder they share', () {
      final places = convertPlaces(
        books(40, folder: (n) => p.join('Shelves', 'Shelf $n')),
      );
      expect(places.map((place) => place.path), [at('Shelves')]);
    });
  });

  group('the folder the tree shows', () {
    test('the folder of the one result', () {
      expect(convertRevealFolder(books(1), root), 'Books/Book 0');
      expect(
        convertRevealFolder([ConvertLanding(at('Out/a.pdf'))], root),
        'Out',
      );
    });

    test('the one all of them share, else the library', () {
      expect(convertRevealFolder(books(40), root), 'Books');
      expect(
        convertRevealFolder(
          books(5, folder: (n) => p.join('Shelves', 'Shelf $n')),
          root,
        ),
        'Shelves',
      );
      expect(
        convertRevealFolder([
          ConvertLanding(at('A/a.pdf')),
          ConvertLanding(at('B/b.pdf')),
        ], root),
        '',
      );
    });

    test('nothing when the results are outside the library', () {
      expect(
        convertRevealFolder([
          ConvertLanding(p.absolute('elsewhere/a.pdf')),
        ], root),
        isNull,
      );
    });

    test('the library itself', () {
      expect(
        convertRevealFolder([ConvertLanding(root, isFolder: true)], root),
        '',
      );
    });
  });
}
