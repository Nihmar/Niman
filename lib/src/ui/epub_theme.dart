/// The theme a book is read in (#280): the library's look for its books
/// ([EpubLooks]) over the app's own.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/core/app_theme.dart';
import 'package:niman/src/core/text_scale.dart';
import 'package:niman/src/core/theme.dart';
import 'package:niman/src/editor/note_column.dart';
import 'package:niman/src/epub/epub_hyphens.dart';
import 'package:niman/src/epub/epub_look.dart';
import 'package:niman/src/epub/epub_looks.dart';
import 'package:niman/src/epub/epub_spacing.dart';
import 'package:niman/src/markdown/render/prose_setting.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/theme/palettes.dart';

/// The family [font] is drawn in, and the ones tried after it: a platform
/// names its serif and its monospace its own way (Windows has no `serif`
/// alias), so the common faces follow.
({String? family, List<String>? fallback}) epubFontFamily(EpubFont font) =>
    switch (font) {
      EpubFont.literata => (family: 'Literata', fallback: null),
      EpubFont.serif => (
        family: 'serif',
        fallback: const ['Noto Serif', 'DejaVu Serif', 'Georgia'],
      ),
      // The app's own face: nothing to name.
      EpubFont.sans => (family: null, fallback: null),
      EpubFont.mono => (
        family: 'monospace',
        fallback: const ['Consolas', 'DejaVu Sans Mono', 'Roboto Mono'],
      ),
    };

/// Whether [font] is drawn at any weight: the one the app ships is, and a
/// platform's own has a regular and a bold.
bool epubHasWeights(EpubFont font) => font == EpubFont.literata;

/// What [font] reads as in the sheet.
String epubFontLabel(EpubFont font) => switch (font) {
  EpubFont.literata => 'Literata',
  EpubFont.serif => AppStrings.epubFontSerif,
  EpubFont.sans => AppStrings.epubFontSans,
  EpubFont.mono => AppStrings.epubFontMono,
};

/// The theme a book is read in at [context]: the books' theme, or the
/// app's, at the books' brightness, or the app's, in the books' face and
/// spacing. Its words are divided by the rules of its [language], where they
/// are to be and it has them.
///
/// The app's own theme is kept as it is when the books ask for nothing
/// else, so a book on the app's colors is on exactly the note's.
ThemeData epubThemeOf(
  BuildContext context, {
  required EpubLook look,
  String? language,
}) {
  final base = _spaced(epubPanelThemeOf(context), look, language);
  final face = epubFontFamily(look.font);
  if (face.family == null) return base;
  return base.copyWith(
    textTheme: base.textTheme.apply(
      fontFamily: face.family,
      fontFamilyFallback: face.fallback,
    ),
  );
}

/// [theme] with the books' spacing, or as it is when they have the notes'.
ThemeData _spaced(ThemeData theme, EpubLook look, String? language) {
  final spacing = look.spacing;
  final setting = ProseSetting(
    lineHeight: spacing.of(EpubMeasure.lines),
    blankLines: spacing.of(EpubMeasure.paragraphs),
    letterSpacing: spacing.of(EpubMeasure.letters),
    wordSpacing: spacing.of(EpubMeasure.words),
    justify: spacing.isOn(EpubToggle.justify),
    indent: spacing.of(EpubMeasure.indent),
    hyphenator: spacing.isOn(EpubToggle.hyphenate)
        ? EpubHyphens.instance.of(language)
        : null,
    weight: epubHasWeights(look.font)
        ? spacing.of(EpubMeasure.weight).round()
        : 400,
  );
  return setting == const ProseSetting()
      ? theme
      : theme.copyWith(extensions: [...theme.extensions.values, setting]);
}

/// The room at the sides of a book's text beyond the notes' own
/// ([NoteColumn.textInset]).
double epubSideInset(EpubLook look) =>
    look.spacing.of(EpubMeasure.margin) - NoteColumn.textInset;

/// The column a book is set in: as wide as it was asked to be, or [notes],
/// the notes' own.
NoteColumn epubColumn(EpubLook look, NoteColumn notes) =>
    switch (look.spacing[EpubMeasure.column]) {
      final width? => NoteColumn(width: width),
      null => notes,
    };

/// The colours a book is read in at [context], in the app's own face: for a
/// list beside the book's text, which is the app's and not the book's.
ThemeData epubPanelThemeOf(BuildContext context) {
  final app = Theme.of(context);
  final look = EpubLooks.look;
  final named = EpubLooks.theme;
  final brightness = switch (look.brightness) {
    null => app.brightness,
    AppBrightness.day => Brightness.light,
    AppBrightness.night => Brightness.dark,
    AppBrightness.system => MediaQuery.platformBrightnessOf(context),
  };
  return named == null && brightness == app.brightness
      ? app
      : buildAppTheme(named ?? AppThemes.effective, brightness);
}

/// The scaler a book's text is read at: the platform's, times the books'
/// size — the interface slider taken back off, as a note's is.
TextScaler epubTextScalerOf(BuildContext context, EpubLook look) =>
    ComposedTextScaler(platformTextScalerOf(context), look.textScale);
