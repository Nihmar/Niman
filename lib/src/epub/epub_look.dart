/// How the library's books look (#280): their own theme, brightness, font,
/// text size and spacing, apart from the notes', which view their progress line
/// shows (#1275), and whether full screen keeps the clock and the battery
/// in view.
///
/// Device settings of the library, kept per library as the note text size
/// is: a size picked on a phone means nothing on a desktop, and a custom
/// theme lives on the device that made it.
library;

import 'package:meta/meta.dart';
import 'package:niman/src/core/settings/library_config.dart';
import 'package:niman/src/core/theme.dart';
import 'package:niman/src/epub/epub_progress.dart';
import 'package:niman/src/epub/epub_spacing.dart';

/// The typefaces a book can be set in.
enum EpubFont {
  /// Literata, the reading face the app ships (SIL OFL): the same on every
  /// platform.
  literata,

  /// The platform's serif.
  serif,

  /// The app's own face, the one the notes are read in.
  sans,

  /// The platform's monospace.
  mono;

  /// The font with this [name]; anything unknown is [literata].
  static EpubFont fromName(Object? name) {
    for (final font in values) {
      if (font.name == name) return font;
    }
    return literata;
  }
}

/// How the books look.
@immutable
final class EpubLook {
  /// A look; the defaults are a fresh library's: the app's colors, Literata
  /// at the shipped size.
  const new({
    this.theme,
    this.brightness,
    this.font = EpubFont.literata,
    this.textScale = defaultTextScale,
    this.spacing = const EpubSpacing(),
    this.progress = EpubProgressView.chapter,
    this.showClock = false,
    this.showBattery = false,
  });

  /// Reads the keys out of the library's settings. A value that is
  /// missing or of the wrong type reads as the default, a size out of range
  /// as the nearest end of it.
  factory fromJson(Map<String, Object?> json) {
    final theme = json[themeKey];
    final brightness = json[brightnessKey];
    return EpubLook(
      theme: theme is String && theme.isNotEmpty ? theme : null,
      brightness: brightness is String
          ? AppBrightness.fromId(brightness)
          : null,
      font: EpubFont.fromName(json[fontKey]),
      textScale: normalizeBookTextScale(json[textScaleKey]),
      spacing: EpubSpacing.fromJson(json),
      progress: EpubProgressView.fromName(json[progressKey]),
      showClock: json[showClockKey] == true,
      showBattery: json[showBatteryKey] == true,
    );
  }

  /// The settings keys.
  static const String themeKey = 'epubTheme';

  /// See [themeKey].
  static const String brightnessKey = 'epubBrightness';

  /// See [themeKey].
  static const String fontKey = 'epubFont';

  /// See [themeKey].
  static const String textScaleKey = 'epubTextScale';

  /// See [themeKey].
  static const String progressKey = 'epubProgress';

  /// See [themeKey].
  static const String showClockKey = 'epubShowClock';

  /// See [themeKey].
  static const String showBatteryKey = 'epubShowBattery';

  /// Every key, for the settings' known and device key lists.
  static const Set<String> keys = {
    themeKey,
    brightnessKey,
    fontKey,
    textScaleKey,
    ...EpubSpacing.keys,
    progressKey,
    showClockKey,
    showBatteryKey,
  };

  /// The id of the theme the books wear (`AppTheme.id`), or null for the
  /// app's.
  final String? theme;

  /// How bright the books are, or null for as bright as the app.
  final AppBrightness? brightness;

  /// The face the books are set in.
  final EpubFont font;

  /// The books' text size, as a multiplier of the shipped one.
  final double textScale;

  /// How the text is spaced and set.
  final EpubSpacing spacing;

  /// What the progress line shows: the next book opens on the view last
  /// picked.
  final EpubProgressView progress;

  /// Whether full screen shows the time of day over the book: the system
  /// status bar is gone there, and with it the clock.
  final bool showClock;

  /// Whether full screen shows the battery over the book, beside the
  /// clock; a device without one, or one that cannot read it, leaves it
  /// out.
  final bool showBattery;

  /// A copy with the given fields replaced; [clearTheme] and
  /// [clearBrightness] put those back to the app's.
  EpubLook copyWith({
    String? theme,
    bool clearTheme = false,
    AppBrightness? brightness,
    bool clearBrightness = false,
    EpubFont? font,
    double? textScale,
    EpubSpacing? spacing,
    EpubProgressView? progress,
    bool? showClock,
    bool? showBattery,
  }) => EpubLook(
    theme: clearTheme ? null : theme ?? this.theme,
    brightness: clearBrightness ? null : brightness ?? this.brightness,
    font: font ?? this.font,
    textScale: textScale ?? this.textScale,
    spacing: spacing ?? this.spacing,
    progress: progress ?? this.progress,
    showClock: showClock ?? this.showClock,
    showBattery: showBattery ?? this.showBattery,
  );

  /// The keys as the settings hold them; the app's theme and brightness
  /// are left out.
  Map<String, Object?> toJson() => {
    if (theme != null) themeKey: theme,
    if (brightness != null) brightnessKey: brightness!.id,
    fontKey: font.name,
    textScaleKey: textScale,
    ...spacing.toJson(),
    progressKey: progress.name,
    showClockKey: showClock,
    showBatteryKey: showBattery,
  };

  @override
  bool operator ==(Object other) =>
      other is EpubLook &&
      other.theme == theme &&
      other.brightness == brightness &&
      other.font == font &&
      other.textScale == textScale &&
      other.spacing == spacing &&
      other.progress == progress &&
      other.showClock == showClock &&
      other.showBattery == showBattery;

  @override
  int get hashCode => Object.hash(
    theme,
    brightness,
    font,
    textScale,
    spacing,
    progress,
    showClock,
    showBattery,
  );
}
