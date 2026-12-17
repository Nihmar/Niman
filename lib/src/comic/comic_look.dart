/// How the library's comics look and read (#1420): their own theme and
/// brightness, apart from the notes' and the books', the mode, the axis and
/// the direction they are read in, when two pages share a view, how wide a
/// stream is, and whether full screen keeps the clock and the battery in view.
///
/// Device settings of the library, kept per library as the books' look is:
/// a custom theme lives on the device that made it, and what suits a phone
/// held upright does not suit a desktop.
library;

import 'package:meta/meta.dart';
import 'package:niman/src/comic/comic_options.dart';
import 'package:niman/src/comic/comic_width.dart';
import 'package:niman/src/core/theme.dart';

/// How the comics look and read.
@immutable
final class ComicLook {
  /// A look; the defaults are a fresh library's: the app's colors, pages
  /// turned side to side, left to right, two to a view on a wide screen
  /// with the cover on its own.
  const new({
    this.theme,
    this.brightness,
    this.mode = ComicMode.pages,
    this.axis = ComicAxis.horizontal,
    this.direction = ComicDirection.leftToRight,
    this.spreads = ComicSpreads.wide,
    this.coverAlone = true,
    this.width = ComicWidth.automatic,
    this.showClock = false,
    this.showBattery = false,
  });

  /// Reads the keys out of the library's settings. A value that is
  /// missing or of the wrong type reads as the default.
  factory fromJson(Map<String, Object?> json) {
    final theme = json[themeKey];
    final brightness = json[brightnessKey];
    return ComicLook(
      theme: theme is String && theme.isNotEmpty ? theme : null,
      brightness: brightness is String
          ? AppBrightness.fromId(brightness)
          : null,
      mode: ComicMode.fromName(json[modeKey]),
      axis: ComicAxis.fromName(json[axisKey]),
      direction: ComicDirection.fromName(json[directionKey]),
      spreads: ComicSpreads.fromName(json[spreadsKey]),
      coverAlone: json[coverAloneKey] != false,
      width: ComicWidth.tryJson(json[widthKey]) ?? ComicWidth.automatic,
      showClock: json[showClockKey] == true,
      showBattery: json[showBatteryKey] == true,
    );
  }

  /// The settings keys.
  static const String themeKey = 'comicTheme';

  /// See [themeKey].
  static const String brightnessKey = 'comicBrightness';

  /// See [themeKey].
  static const String modeKey = 'comicMode';

  /// See [themeKey].
  static const String axisKey = 'comicAxis';

  /// See [themeKey].
  static const String directionKey = 'comicDirection';

  /// See [themeKey].
  static const String spreadsKey = 'comicSpreads';

  /// See [themeKey].
  static const String coverAloneKey = 'comicCoverAlone';

  /// See [themeKey].
  static const String widthKey = 'comicWidth';

  /// See [themeKey].
  static const String showClockKey = 'comicShowClock';

  /// See [themeKey].
  static const String showBatteryKey = 'comicShowBattery';

  /// Every key, for the settings' known and device key lists.
  static const Set<String> keys = {
    themeKey,
    brightnessKey,
    modeKey,
    axisKey,
    directionKey,
    spreadsKey,
    coverAloneKey,
    widthKey,
    showClockKey,
    showBatteryKey,
  };

  /// The id of the theme the comics wear (`AppTheme.id`), or null for the
  /// app's.
  final String? theme;

  /// How bright the comics are, or null for as bright as the app.
  final AppBrightness? brightness;

  /// Pages turned one view at a time, or one column scrolled.
  final ComicMode mode;

  /// The axis the pages turn along.
  final ComicAxis axis;

  /// The direction the comics are read in, unless one says otherwise.
  final ComicDirection direction;

  /// When two pages share a view.
  final ComicSpreads spreads;

  /// Whether the first page, the cover, stands on its own when pages are
  /// paired: the pairs then fall as the printed book's do.
  final bool coverAlone;

  /// How wide the pages of a stream are.
  final ComicWidth width;

  /// Whether full screen shows the time of day over the comic: the system
  /// status bar is gone there, and with it the clock.
  final bool showClock;

  /// Whether full screen shows the battery over the comic, beside the
  /// clock; a device without one, or one that cannot read it, leaves it
  /// out.
  final bool showBattery;

  /// A copy with the given fields replaced; [clearTheme] and
  /// [clearBrightness] put those back to the app's.
  ComicLook copyWith({
    String? theme,
    bool clearTheme = false,
    AppBrightness? brightness,
    bool clearBrightness = false,
    ComicMode? mode,
    ComicAxis? axis,
    ComicDirection? direction,
    ComicSpreads? spreads,
    bool? coverAlone,
    ComicWidth? width,
    bool? showClock,
    bool? showBattery,
  }) => ComicLook(
    theme: clearTheme ? null : theme ?? this.theme,
    brightness: clearBrightness ? null : brightness ?? this.brightness,
    mode: mode ?? this.mode,
    axis: axis ?? this.axis,
    direction: direction ?? this.direction,
    spreads: spreads ?? this.spreads,
    coverAlone: coverAlone ?? this.coverAlone,
    width: width ?? this.width,
    showClock: showClock ?? this.showClock,
    showBattery: showBattery ?? this.showBattery,
  );

  /// The keys as the settings hold them; the app's theme and brightness
  /// are left out.
  Map<String, Object?> toJson() => {
    if (theme != null) themeKey: theme,
    if (brightness != null) brightnessKey: brightness!.id,
    modeKey: mode.name,
    axisKey: axis.name,
    directionKey: direction.name,
    spreadsKey: spreads.name,
    coverAloneKey: coverAlone,
    widthKey: width.toJson(),
    showClockKey: showClock,
    showBatteryKey: showBattery,
  };

  @override
  bool operator ==(Object other) =>
      other is ComicLook &&
      other.theme == theme &&
      other.brightness == brightness &&
      other.mode == mode &&
      other.axis == axis &&
      other.direction == direction &&
      other.spreads == spreads &&
      other.coverAlone == coverAlone &&
      other.width == width &&
      other.showClock == showClock &&
      other.showBattery == showBattery;

  @override
  int get hashCode => Object.hash(
    theme,
    brightness,
    mode,
    axis,
    direction,
    spreads,
    coverAlone,
    width,
    showClock,
    showBattery,
  );
}
