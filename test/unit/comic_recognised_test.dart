// What a comic is recognised as (#1420): the reasons behind its hints, which
// the look sheet names.
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/comic/comic_detect.dart';
import 'package:niman/src/comic/comic_hints.dart';
import 'package:niman/src/comic/comic_info.dart';
import 'package:niman/src/comic/comic_recognised.dart';
import 'package:niman/src/comic/picture_size.dart';

ComicInfo _info(String body) =>
    ComicInfo.parse('<ComicInfo>$body</ComicInfo>')!;

List<PictureSize?> _tall(int count) =>
    List.filled(count, (width: 100, height: 400));

void main() {
  test('a manga is what its ComicInfo says, Yes or YesAndRightToLeft', () {
    for (final value in ['Yes', 'YesAndRightToLeft']) {
      expect(comicRecognisedOf(_info('<Manga>$value</Manga>'), const []), {
        ComicRecognised.manga,
      });
    }
    expect(comicRecognisedOf(_info('<Manga>No</Manga>'), const []), isEmpty);
    expect(comicRecognisedOf(null, const []), isEmpty);
  });

  test('a webtoon is what its Format names', () {
    expect(comicRecognisedOf(_info('<Format>Webtoon</Format>'), const []), {
      ComicRecognised.webtoon,
    });
    expect(comicRecognisedOf(_info('<Format>Web Comic</Format>'), const []), {
      ComicRecognised.webtoon,
    });
  });

  test('strips are what long pages say, when the ComicInfo says nothing', () {
    expect(comicRecognisedOf(null, _tall(3)), {ComicRecognised.strips});
    expect(comicRecognisedOf(null, _tall(2)), isEmpty);
    // A Format that names a webtoon is the reason, not the pages' shape.
    expect(comicRecognisedOf(_info('<Format>Webtoon</Format>'), _tall(5)), {
      ComicRecognised.webtoon,
    });
  });

  test('strips are judged from the first ten pages, once all are known', () {
    const tall = (width: 100, height: 400);
    const wide = (width: 400, height: 100);
    // Ten pages measured, the later ones not yet: enough to judge.
    expect(comicRecognisedOf(null, [...List.filled(10, tall), null, null]), {
      ComicRecognised.strips,
    });
    // A page of the ten not measured yet: no hint, whatever the others say.
    expect(
      comicRecognisedOf(null, [
        tall,
        tall,
        tall,
        null,
        ...List.filled(8, tall),
      ]),
      isEmpty,
    );
    expect(
      comicRecognisedOf(null, [tall, tall, tall, tall, null, wide, wide]),
      isEmpty,
    );
    // Sizes known out of order, beyond the first ten: they do not count.
    expect(
      comicRecognisedOf(null, [
        ...List.filled(10, wide),
        ...List.filled(5, tall),
      ]),
      isEmpty,
    );
    // A comic of fewer pages is judged from all of them.
    expect(comicRecognisedOf(null, [wide, tall, tall, tall]), {
      ComicRecognised.strips,
    });
    expect(comicRecognisedOf(null, [wide, tall, tall, wide]), isEmpty);
  });

  test('a manga that is a webtoon is both', () {
    expect(
      comicRecognisedOf(
        _info('<Manga>Yes</Manga><Format>Webtoon</Format>'),
        const [],
      ),
      {ComicRecognised.manga, ComicRecognised.webtoon},
    );
  });

  test('the hints follow from what is recognised', () {
    expect(
      comicHintsOf(_info('<Manga>Yes</Manga>'), _tall(3)),
      const ComicHints(rightToLeft: true, stream: true),
    );
    expect(comicHintsOf(null, const []), const ComicHints());
  });
}
