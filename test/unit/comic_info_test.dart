// What a comic's ComicInfo.xml says, and what the reader takes from it and
// from the shape of the pages (the hints).
// ignore_for_file: missing_whitespace_between_adjacent_strings
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/comic/comic_detect.dart';
import 'package:niman/src/comic/comic_hints.dart';
import 'package:niman/src/comic/comic_info.dart';
import 'package:niman/src/comic/comic_manga.dart';
import 'package:niman/src/comic/comic_manifest.dart';
import 'package:niman/src/comic/picture_size.dart';

import '../fakes/comic_builder.dart';

ComicInfo _info(String body) => ComicInfo.parse(testComicInfo(body))!;

List<PictureSize?> _tall(int count) =>
    List.filled(count, (width: 800, height: 3000));

void main() {
  group('ComicInfo.xml', () {
    test('reads the fields and the marked pages', () {
      final info = _info(
        '<Title> Ch. 1 </Title><Series>Saga</Series><Number>12.5</Number>'
        '<Manga>YesAndRightToLeft</Manga><Format>Digital</Format>'
        '<Pages>'
        '<Page Image="0" Type="FrontCover"/>'
        '<Page Image="1"/>'
        '<Page Image="4" DoublePage="True"/>'
        '<Page Image="7" DoublePage="false" Type="Story"/>'
        '<Page Image="x" DoublePage="True"/>'
        '</Pages>',
      );
      expect(info.title, 'Ch. 1');
      expect(info.series, 'Saga');
      expect(info.number, '12.5');
      expect(info.manga, ComicManga.yesAndRightToLeft);
      expect(info.format, 'Digital');
      expect(info.doublePages, {4});
      expect(info.frontCovers, {0});
    });

    test('a field that is empty or missing is null', () {
      final info = _info('<Title>  </Title><Series/>');
      expect(info.title, isNull);
      expect(info.series, isNull);
      expect(info.number, isNull);
      expect(info.format, isNull);
      expect(info.manga, ComicManga.unknown);
      expect(info.doublePages, isEmpty);
    });

    test('Manga is read in any case and anything else is unknown', () {
      expect(_info('<Manga>Yes</Manga>').manga, ComicManga.yes);
      expect(_info('<Manga>yes</Manga>').manga, ComicManga.yes);
      expect(_info('<Manga>No</Manga>').manga, ComicManga.no);
      expect(_info('<Manga>Unknown</Manga>').manga, ComicManga.unknown);
      expect(_info('<Manga>Sometimes</Manga>').manga, ComicManga.unknown);
    });

    test('text that is not a ComicInfo document is null', () {
      expect(ComicInfo.parse('not xml at all <'), isNull);
      expect(ComicInfo.parse('<Other><Title>x</Title></Other>'), isNull);
      expect(ComicInfo.parse(''), isNull);
    });

    test('reads who wrote it and the language it is in', () {
      final info = _info(
        '<Writer>Brian K. Vaughan, Fiona Staples</Writer>'
        '<LanguageISO>en</LanguageISO>',
      );
      expect(info.writer, 'Brian K. Vaughan, Fiona Staples');
      expect(info.languageIso, 'en');
      expect(ComicInfo.fromJson(info.toJson()), info);
      expect(_info('<Title>T</Title>').writer, isNull);
    });

    test(
      'a manifest kept before the writer and the language is still read',
      () {
        final manifest = ComicManifest(
          pages: const [],
          sizes: const [],
          key: 'k',
          costly: false,
          info: _info('<Writer>W</Writer>'),
        );
        final kept = manifest.toJson();
        expect(ComicManifest.fromJson(kept)?.info?.writer, 'W');
        // The comics already in the cache are not gone through again for two
        // fields the reader does not use.
        final info = Map<String, Object?>.of(
          kept['info']! as Map<String, Object?>,
        )..remove('writer');
        final before = ComicManifest.fromJson({...kept, 'info': info});
        expect(before, isNotNull);
        expect(before!.info?.writer, isNull);
      },
    );

    test('keeps what it has through JSON', () {
      final info = _info(
        '<Title>T</Title><Manga>Yes</Manga><Format>Web</Format>'
        '<Year>2012</Year><Publisher>P</Publisher><Summary>S</Summary>'
        '<Pages><Page Image="2" DoublePage="True" Type="FrontCover"/></Pages>',
      );
      expect(ComicInfo.fromJson(info.toJson()), info);
      expect((info.year, info.publisher, info.summary), (2012, 'P', 'S'));
      expect(_info('<Year>-1</Year>').year, isNull);
      expect(ComicInfo.fromJson(const ComicInfo().toJson()), const ComicInfo());
      expect(ComicInfo.fromJson('nope'), isNull);
    });
  });

  group('hints', () {
    test('Manga right to left asks for right to left, and so does Yes', () {
      expect(
        comicHintsOf(_info('<Manga>YesAndRightToLeft</Manga>'), const []),
        const ComicHints(rightToLeft: true),
      );
      expect(
        comicHintsOf(_info('<Manga>Yes</Manga>'), const []),
        const ComicHints(rightToLeft: true),
      );
    });

    test('Manga No, Unknown and nothing ask for nothing', () {
      for (final info in [_info('<Manga>No</Manga>'), _info(''), null]) {
        expect(comicHintsOf(info, const []), const ComicHints());
      }
    });

    test('a webtoon or a web comic by its format is a stream', () {
      for (final format in [
        'Webtoon',
        'my WEBTOON',
        'Web Comic',
        'web comic',
      ]) {
        expect(
          comicHintsOf(_info('<Format>$format</Format>'), const []).stream,
          isTrue,
          reason: format,
        );
      }
      expect(
        comicHintsOf(_info('<Format>Web</Format>'), const []).stream,
        isNull,
      );
    });

    test('pages that are mostly tall are a stream', () {
      expect(comicHintsOf(null, _tall(3)).stream, isTrue);
      // Pages past the tenth are not looked at, measured or not.
      expect(comicHintsOf(null, [..._tall(10), null]).stream, isTrue);
    });

    test('a page of the first ten not measured yet holds the hint back', () {
      expect(comicHintsOf(null, [null, ..._tall(5)]).stream, isNull);
      expect(
        comicHintsOf(null, [..._tall(5), null, ..._tall(5)]).stream,
        isNull,
      );
    });

    test('pages that are not tall enough, too few or in the minority are '
        'not', () {
      expect(comicHintsOf(null, _tall(2)).stream, isNull);
      const upright = (width: 800, height: 1200);
      expect(
        comicHintsOf(null, [..._tall(3), ...List.filled(4, upright)]).stream,
        isNull,
      );
      expect(comicHintsOf(null, const [null, null, null]).stream, isNull);
      expect(comicHintsOf(null, const []).stream, isNull);
    });

    test('only the first ten pages are looked at', () {
      const upright = (width: 800, height: 1200);
      final sizes = [..._tall(3), ...List.filled(7, upright), ..._tall(50)];
      expect(comicHintsOf(null, sizes).stream, isNull);
    });
  });
}
