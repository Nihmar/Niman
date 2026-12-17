// How wide a comic's column is: by itself, as the reader set it, or the
// whole window; how it is kept for one comic and for all, and what the wheel
// with Control held makes of it.
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/comic/comic_choice.dart';
import 'package:niman/src/comic/comic_hints.dart';
import 'package:niman/src/comic/comic_layout.dart';
import 'package:niman/src/comic/comic_look.dart';
import 'package:niman/src/comic/comic_width.dart';
import 'package:niman/src/core/settings/library_config.dart';
import 'package:niman/src/ui/comic_stream_width.dart';

void main() {
  test('a fresh library’s comics have their own column', () {
    expect(const ComicLook().width, ComicWidth.automatic);
    expect(ComicLook.fromJson(const {}).width, ComicWidth.automatic);
    expect(const ComicChoice().width, isNull);
  });

  test('is the column, the width set or the window, never wider than it', () {
    double width(
      ComicWidth width,
      double viewport, {
      double? automatic = 700,
    }) => width.within(viewport, automatic: automatic);
    expect(width(ComicWidth.automatic, 1920), 700);
    expect(width(ComicWidth.automatic, 1920, automatic: null), 1920);
    expect(width(ComicWidth.custom(800), 1920), 800);
    expect(width(ComicWidth.window, 1920), 1920);
    for (final each in [
      ComicWidth.automatic,
      ComicWidth.custom(800),
      ComicWidth.window,
    ]) {
      expect(width(each, 390), 390, reason: 'a phone is filled');
    }
  });

  test('a width set is whole pixels, and not a sliver', () {
    expect(ComicWidth.custom(812.4), ComicWidth.custom(812));
    expect(ComicWidth.custom(12).pixels, minComicWidth);
  });

  test('is kept for all the comics and for one, and read back', () {
    for (final width in [
      ComicWidth.automatic,
      ComicWidth.custom(800),
      ComicWidth.window,
    ]) {
      final look = ComicLook(width: width);
      expect(ComicLook.fromJson(look.toJson()), look);
      final config = LibraryConfig.defaults.copyWith(comicLook: look);
      expect(LibraryConfig.fromJsonMap(config.toJsonMap()), config);
      final choice = ComicChoice(width: width);
      expect(ComicChoice.fromJson(choice.toJson()), choice);
      expect(choice.isEmpty, isFalse);
      expect(choice.copyWith(clearWidth: true).isEmpty, isTrue);
    }
    expect(ComicChoice(width: ComicWidth.custom(800)).toJson(), {'width': 800});
    for (final json in <Object?>['wide', -3, 0, double.nan, true, null]) {
      expect(ComicWidth.tryJson(json), isNull, reason: '$json');
    }
  });

  test('the comic’s own comes before the library’s', () {
    final look = ComicLook(width: ComicWidth.custom(900));
    ComicWidth width(ComicChoice choice) =>
        ComicLayout.resolve(look, const ComicHints(), choice).width;
    expect(width(const ComicChoice()), ComicWidth.custom(900));
    expect(
      width(const ComicChoice(width: ComicWidth.automatic)),
      ComicWidth.automatic,
    );
  });

  group('the wheel with Control held', () {
    ComicWheeled wheeled(
      double factor, {
      double column = 700,
      double? drawn,
      double viewport = 1200,
    }) => comicWheeled(
      column: column,
      drawn: drawn ?? column,
      viewport: viewport,
      factor: factor,
    );

    test('sets the width, up to the window’s', () {
      expect(wheeled(1.2).width, ComicWidth.custom(840));
      expect(wheeled(1.2).zoom, 1);
      expect(wheeled(0.8).width, ComicWidth.custom(560));
      expect(wheeled(0.1).width, ComicWidth.custom(minComicWidth));
    });

    test('past the window zooms, and the width is the window’s', () {
      final past = wheeled(2);
      expect(past.width, ComicWidth.window);
      expect(past.drawn, 1400);
      expect(past.zoom, closeTo(1400 / 1200, 1e-9));
      expect(wheeled(100).zoom, comicStreamMaxZoom);
    });

    test('leaves the width alone where the window is full already', () {
      // 900 set, in a pane of 600: the zoom is the pane's, the 900 stays for
      // a window that has room for it.
      final past = wheeled(1.5, column: 600, viewport: 600);
      expect(past.width, isNull);
      expect(past.drawn, 900);
      // On its way back it rests at the window's width.
      final back = wheeled(0.5, column: 600, drawn: 900, viewport: 600);
      expect(back, (width: null, zoom: 1, drawn: 600));
    });

    test('has no narrower column to set on a phone', () {
      final narrower = wheeled(0.5, column: 390, viewport: 390);
      expect(narrower, (width: null, zoom: 1, drawn: 390));
    });
  });
}
