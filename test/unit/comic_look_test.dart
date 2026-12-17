// How the comics look and read (#1420): device settings of the library, read
// the settings file's way — a value nobody can read is the default.
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/comic/comic_look.dart';
import 'package:niman/src/comic/comic_options.dart';
import 'package:niman/src/comic/comic_width.dart';
import 'package:niman/src/core/settings/library_config.dart';
import 'package:niman/src/core/theme.dart';

void main() {
  test('a fresh library reads its comics as a book, in the app colors', () {
    const look = ComicLook();
    expect(LibraryConfig.defaults.comicLook, look);
    expect(look.theme, isNull);
    expect(look.brightness, isNull);
    expect(look.mode, ComicMode.pages);
    expect(look.axis, ComicAxis.horizontal);
    expect(look.direction, ComicDirection.leftToRight);
    expect(look.spreads, ComicSpreads.wide);
    expect(look.coverAlone, isTrue);
    expect(look.width, ComicWidth.automatic);
    expect(look.showClock, isFalse);
    expect(look.showBattery, isFalse);
  });

  test('a look goes to the settings and back', () {
    const look = ComicLook(
      theme: 'custom:abc',
      brightness: AppBrightness.night,
      mode: ComicMode.stream,
      axis: ComicAxis.vertical,
      direction: ComicDirection.rightToLeft,
      spreads: ComicSpreads.always,
      coverAlone: false,
      width: ComicWidth.window,
      showClock: true,
      showBattery: true,
    );
    expect(look.toJson(), {
      'comicTheme': 'custom:abc',
      'comicBrightness': 'night',
      'comicMode': 'stream',
      'comicAxis': 'vertical',
      'comicDirection': 'rightToLeft',
      'comicSpreads': 'always',
      'comicCoverAlone': false,
      'comicWidth': 'window',
      'comicShowClock': true,
      'comicShowBattery': true,
    });
    expect(ComicLook.fromJson(look.toJson()), look);
    expect(ComicLook.fromJson(look.toJson()).hashCode, look.hashCode);
    final config = LibraryConfig.defaults.copyWith(comicLook: look);
    expect(LibraryConfig.fromJsonMap(config.toJsonMap()), config);
  });

  test('every enum value goes through its name', () {
    for (final mode in ComicMode.values) {
      for (final axis in ComicAxis.values) {
        for (final direction in ComicDirection.values) {
          for (final spreads in ComicSpreads.values) {
            final look = ComicLook(
              mode: mode,
              axis: axis,
              direction: direction,
              spreads: spreads,
            );
            expect(ComicLook.fromJson(look.toJson()), look);
          }
        }
      }
    }
  });

  test('the app theme and brightness are left out of the settings', () {
    final json = const ComicLook().toJson();
    expect(json.containsKey(ComicLook.themeKey), isFalse);
    expect(json.containsKey(ComicLook.brightnessKey), isFalse);
  });

  test('what cannot be read is the default', () {
    final look = ComicLook.fromJson(const {
      ComicLook.themeKey: 7,
      ComicLook.brightnessKey: 'dusk',
      ComicLook.modeKey: 'scroll',
      ComicLook.axisKey: 3,
      ComicLook.directionKey: 'up',
      ComicLook.spreadsKey: null,
      ComicLook.coverAloneKey: 'no',
      ComicLook.widthKey: 'wide',
      ComicLook.showClockKey: 'yes',
      ComicLook.showBatteryKey: 1,
    });
    expect(look.theme, isNull);
    // An unknown brightness is the system's, as the app's own is.
    expect(look.brightness, AppBrightness.system);
    expect(look.mode, ComicMode.pages);
    expect(look.axis, ComicAxis.horizontal);
    expect(look.direction, ComicDirection.leftToRight);
    expect(look.spreads, ComicSpreads.wide);
    expect(look.coverAlone, isTrue);
    expect(look.showClock, isFalse);
    expect(look.showBattery, isFalse);
    expect(ComicLook.fromJson(const {}), const ComicLook());
  });

  test('an empty theme is the app theme', () {
    expect(ComicLook.fromJson(const {ComicLook.themeKey: ''}).theme, isNull);
  });

  test('clearing the theme and brightness puts back the app ones', () {
    const look = ComicLook(theme: 'gruvbox', brightness: AppBrightness.day);
    final cleared = look.copyWith(clearTheme: true, clearBrightness: true);
    expect(cleared.theme, isNull);
    expect(cleared.brightness, isNull);
    expect(look.copyWith(mode: ComicMode.stream).theme, 'gruvbox');
  });

  test('the look stays on the device, apart from the settings file', () {
    final config = LibraryConfig.defaults.copyWith(
      comicLook: const ComicLook(
        theme: 'gruvbox',
        direction: ComicDirection.rightToLeft,
      ),
    );
    for (final key in ComicLook.keys) {
      expect(LibraryConfig.deviceKeys, contains(key));
      expect(config.libraryJsonMap().containsKey(key), isFalse);
    }
    expect(config.deviceJsonMap()[ComicLook.themeKey], 'gruvbox');
    expect(config.deviceJsonMap()[ComicLook.directionKey], 'rightToLeft');
  });
}
