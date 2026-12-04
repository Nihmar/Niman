// The key a comic outside a library is known by.
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/comic/comic_key.dart';
import 'package:niman/src/comic/comic_page.dart';

const _a = ComicPage(name: 'p1.png', size: 10, crc32: 1);
const _b = ComicPage(name: 'p2.png', size: 20, crc32: 2);

void main() {
  group('comic key', () {
    test('is a sha256 of the pages', () {
      expect(
        comicKey(const [_a, _b]),
        matches(RegExp(r'^sha256:[0-9a-f]{64}$')),
      );
    });

    test('is the same for the same pages', () {
      expect(comicKey(const [_a, _b]), comicKey([_a, _b]));
    });

    test('changes with a name, a size, a checksum or the order', () {
      final keys = {
        comicKey(const [_a, _b]),
        comicKey(const [_a, ComicPage(name: 'p3.png', size: 20, crc32: 2)]),
        comicKey(const [_a, ComicPage(name: 'p2.png', size: 21, crc32: 2)]),
        comicKey(const [_a, ComicPage(name: 'p2.png', size: 20, crc32: 3)]),
        comicKey(const [_b, _a]),
        comicKey(const [_a]),
      };
      expect(keys, hasLength(6));
    });

    test('a page without a checksum has a key of its own', () {
      expect(
        comicKey(const [ComicPage(name: 'p1.png', size: 10)]),
        isNot(comicKey(const [ComicPage(name: 'p1.png', size: 10, crc32: 0)])),
      );
    });
  });
}
