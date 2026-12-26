/// The days Niman decorates its Home for.
library;

import 'package:niman/src/core/language.dart';

/// A day with drawings of its own. Every one has a frieze; a [big] one has a
/// scene too, and moves once a day.
enum Holiday {
  /// New Year's Eve and Day.
  newYear('new_year', big: true),

  /// Saint Valentine's.
  valentine('valentine'),

  /// Easter, Western or Orthodox by the language.
  easter('easter', big: true),

  /// World Book Day.
  bookDay('book_day'),

  /// Halloween.
  halloween('halloween', big: true),

  /// Christmas, on 25 December or 7 January by the language.
  christmas('christmas', big: true),

  /// The Befana, or the Three Kings.
  epiphany('epiphany', languages: _epiphany),

  /// The Lunar New Year.
  lunarNewYear('lunar_new_year', languages: {AppLanguage.chinese}),

  /// Carnival, to Shrove Tuesday.
  carnival('carnival', languages: _carnival),

  /// Mărțișor, Martenitsa: the red and white thread of 1 March.
  firstMarch('first_march', languages: _firstMarch),

  /// Midsummer.
  midsummer('midsummer', languages: _midsummer),

  /// Diwali.
  diwali('diwali', languages: {AppLanguage.hindi}),

  /// Saint Nicholas.
  saintNicholas('saint_nicholas', languages: _saintNicholas);

  new(this.id, {this.big = false, this.languages});

  /// Its name in the settings and in the drawings' files.
  final String id;

  /// Whether it has a scene, which moves once a day.
  final bool big;

  /// The languages it belongs to; null for a day of everyone.
  final Set<AppLanguage>? languages;

  /// Whether it is decorated in [language] until the user says otherwise.
  bool startsOn(AppLanguage language) => switch (this) {
    christmas => !_neitherByDefault.contains(language),
    easter =>
      !_neitherByDefault.contains(language) && language != AppLanguage.japanese,
    _ => languages?.contains(language) ?? true,
  };
}

/// The languages whose readers mostly keep neither Christmas nor Easter.
const Set<AppLanguage> _neitherByDefault = {
  AppLanguage.turkish,
  AppLanguage.bosnian,
  AppLanguage.hindi,
  AppLanguage.chinese,
};

const Set<AppLanguage> _epiphany = {
  AppLanguage.italian,
  AppLanguage.spanish,
  AppLanguage.catalan,
  AppLanguage.galician,
  AppLanguage.basque,
};

const Set<AppLanguage> _carnival = {
  AppLanguage.italian,
  AppLanguage.spanish,
  AppLanguage.portuguese,
  AppLanguage.catalan,
  AppLanguage.galician,
  AppLanguage.basque,
  AppLanguage.french,
  AppLanguage.german,
  AppLanguage.dutch,
  AppLanguage.croatian,
  AppLanguage.slovenian,
  AppLanguage.hungarian,
};

const Set<AppLanguage> _firstMarch = {
  AppLanguage.romanian,
  AppLanguage.bulgarian,
  AppLanguage.macedonian,
};

const Set<AppLanguage> _midsummer = {
  AppLanguage.swedish,
  AppLanguage.finnish,
  AppLanguage.norwegian,
  AppLanguage.danish,
  AppLanguage.estonian,
  AppLanguage.latvian,
  AppLanguage.lithuanian,
};

const Set<AppLanguage> _saintNicholas = {
  AppLanguage.dutch,
  AppLanguage.czech,
  AppLanguage.german,
  AppLanguage.hungarian,
  AppLanguage.polish,
  AppLanguage.romanian,
  AppLanguage.slovak,
  AppLanguage.slovenian,
  AppLanguage.croatian,
  AppLanguage.ukrainian,
};
