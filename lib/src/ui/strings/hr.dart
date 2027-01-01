// The Croatian strings.
//
// One class per locale file; see `base.dart` for the contract and
// `strings.dart` for the facade the app calls.
// ignore_for_file: public_member_api_docs, unnecessary_library_directive
library;

import 'package:niman/src/holidays/holiday.dart';
import 'package:niman/src/ui/strings/base.dart';

final class CroatianStrings extends Strings {
  const new();

  @override
  List<String> get monthNames => const [
    'siječanj',
    'veljača',
    'ožujak',
    'travanj',
    'svibanj',
    'lipanj',
    'srpanj',
    'kolovoz',
    'rujan',
    'listopad',
    'studeni',
    'prosinac',
  ];
  @override
  List<String> get monthNamesShort => const [
    'sij',
    'velj',
    'ožu',
    'tra',
    'svi',
    'lip',
    'srp',
    'kol',
    'ruj',
    'lis',
    'stu',
    'pro',
  ];
  @override
  List<String> get weekdayNames => const [
    'ponedjeljak',
    'utorak',
    'srijeda',
    'četvrtak',
    'petak',
    'subota',
    'nedjelja',
  ];
  @override
  List<String> get weekdayNamesShort => const [
    'pon',
    'uto',
    'sri',
    'čet',
    'pet',
    'sub',
    'ned',
  ];

  // Settings: editor toggles.
  @override
  String get trashTitle => 'Korpa';
  @override
  String get trashOpenTitle => 'Otvori korpu';
  @override
  String get trashUseTitle => 'Koristi korpu';
  @override
  String get trashSubtitle => 'Ako je isključeno, brisanje je trajno';
  @override
  String get trashAutoEmptyTitle => 'Automatsko pražnjenje korpe';
  @override
  String get trashAutoEmptySubtitle =>
      'Starija brisanja nestaju zauvijek pri otvaranju biblioteke';
  @override
  String trashAutoEmptyValue(int days) => days == 0
      ? 'Nikad'
      : switch ((days % 10, days % 100)) {
          (1, != 11) => '$days dan',
          _ => '$days dana',
        };
  @override
  String get debugLogsTitle => 'Dijagnostički dnevnik';
  @override
  String get debugLogsSubtitle =>
      'Pohranjuje događaje aplikacije u memo bufers';
  @override
  String get lineNumbersTitle => 'Brojevi redaka';
  @override
  String get lineNumbersSubtitle =>
      'Prikaži stupac s brojevima redaka u uređivaču napomene';
  @override
  String get readableLineLengthTitle => 'Čitljiva duljina retka';
  @override
  String get readableLineLengthSubtitle =>
      'Drži tekst bilješke u centriranom stupcu umjesto preko cijele širine '
      'prozora';
  @override
  String get noteColumnWidthTitle => 'Širina stupca';
  @override
  String get noteColumnWidthSubtitle =>
      'Koliko je širok stupac bilješke; 100% je zadano';
  @override
  String get keyboardOnOpenTitle => 'Tipkovnica pri otvaranju';
  @override
  String get keyboardOnOpenSubtitle =>
      'Prikazuje tipkovnicu čim se bilješka otvori. Ako je isključeno, na '
      'prvi dodir.';
  @override
  String get editorKindSource => 'Markdown izvor';
  @override
  String get editorKindWysiwyg => 'WYSIWYG';
  @override
  String get editorKindSourceSubtitle =>
      'Tekst sa svojim znakovima, kao što su # i **';
  @override
  String get editorKindWysiwygSubtitle =>
      'Formatirani tekst, uređuje se izravno';
  @override
  String get editorKindLastOn => 'Barem jedan uređivač mora ostati uključen';
  @override
  String get settingsFolderToCreate => 'za stvoriti';
  @override
  String get settingsFolderOnUse =>
      'Mapa koja nedostaje stvara se kad prvi put zatreba.';
  @override
  String get settingsFolderIsFile => 'Postoji datoteka s tim imenom';
  @override
  String get settingsFolderUnreadable => 'Ne može se pročitati';
  @override
  String get settingsSearchHint => 'Pretraži postavke';
  @override
  String settingsSearchResults(int count) =>
      count == 1 ? '1 pronađena postavka' : '$count pronađenih postavki';
  @override
  String get settingsSearchNothing =>
      'Nijedna postavka nema to ime. Pokušajte s kraćom riječi ili otvorite:';
  @override
  String get settingsSearchFeaturesHint => 'Sve što se može uključiti';
  @override
  String get settingsWordsThemes =>
      'tamno, svijetlo, tamna tema, noćni način, noć, boje';
  @override
  String get settingsWordsTextSize =>
      'veliki tekst, mali tekst, zum, povećanje, veća slova';
  @override
  String get settingsWordsSpelling =>
      'pravopis, tipfeleri, pogreške, greške, crvena crta';
  @override
  String get settingsWordsSync =>
      'sigurnosna kopija, oblak, lozinka, račun, drugi uređaji';
  @override
  String get settingsWordsShortcuts => 'tipke, kombinacije tipki, tipkovnica';
  @override
  String get settingsWordsFolders =>
      'putanja, lokacija, gdje se spremaju datoteke';
  @override
  String get settingsWordsClock => 'sat, koliko je sati';
  @override
  String get settingsWordsTray => 'smanji, pozadina, ikona, gumb za zatvaranje';
  @override
  String get settingsWordsFeatures =>
      'predložak postavki, uključi, isključi, sakrij, pojednostavi';
  @override
  String get settingsWordsAbout =>
      'o aplikaciji, verzija, informacije, pomoć, prijavi problem';
  @override
  String get settingsWordsProperties => 'metapodaci, zaglavlje, polja';
  @override
  String get settingsWordsOcr => 'skeniranje, fotografija, tekst sa slika';
  @override
  String get settingsWordsTranscription =>
      'glas, diktiranje, govor u tekst, snimka';
  @override
  String get settingsWordsTrash =>
      'vrati, obrisane bilješke, stare verzije, oporavak';
  @override
  String get settingsWordsReminders => 'obavijesti, upozorenja, alarm';
  @override
  String get settingsWordsNavigation =>
      'donja traka, kartice, izbornik, početna stranica';
  @override
  String get settingsWordsStudy =>
      'kartice za učenje, ponavljanje s razmakom, špilovi, ponavljanje';
  @override
  String get settingsWordsIndex =>
      'popravi, bilješke koje nedostaju, pretraga ne pronalazi';
  @override
  String get settingsWordsDictionaries =>
      'značenje, definicija, potraži riječ, rječnik';
  @override
  String get settingsToggleOn => 'Uključeno';
  @override
  String get settingsToggleOff => 'Isključeno';
  @override
  String settingTurnOnFirst(String setting) => 'Najprije uključite „$setting”';
  @override
  String get switchToWysiwygTooltip => 'Prebaci na WYSIWYG uređivač';
  @override
  String get switchToSourceTooltip => 'Prebaci na Markdown izvor';
  @override
  String get switchToSourceLabel => 'Izvor';
  @override
  String get switchToWysiwygLabel => 'WYSIWYG';
  @override
  // Settings: the section headings the list is grouped under.
  @override
  String get settingsSectionAppearance => 'Izgled i čitanje';
  @override
  String get settingsSectionEditor => 'Uređivač';
  @override
  String get settingsEditorLook => 'Izgled uređivača';
  @override
  String get settingsEditorTidy => 'Slaganje Markdowna';
  @override
  String get settingsSectionReminders => 'Podsjetnici';
  @override
  String get keyboardShortcutsTitle => 'Tipkovnički prečaci';

  // Settings home (issue #104): the groups the areas sit under.
  @override
  String get settingsGroupApp => 'App';
  @override
  String settingsGroupLibrary(String name) => 'Biblioteka $name';
  @override
  String get settingsGroupLibraryHint => 'važi samo za ovu biblioteku';
  @override
  String get settingsGroupAppHint => 'važi za sve biblioteke';
  @override
  String get settingsAreaGeneral => 'Općenito';
  @override
  String settingsGeneralHint({required bool tray}) =>
      tray ? 'Jezik, traka obavijesti, ažuriranja' : 'Jezik, ažuriranja';
  @override
  String get settingsAreaHelp => 'Pomoć i info';
  @override
  String get settingsHelpHint =>
      'Naredbe, podsjetnik za Markdown, dnevnik promjena, dijagnostika';
  @override
  String get settingsAppearanceHint => 'Tekst, knjige, stripovi';
  @override
  String get settingsSectionDiagnostics => 'Dijagnostika';
  @override
  String get settingsAreaJournal => 'Dnevnik i kalendar';
  @override
  String get settingsJournalHint => 'Unosi, događaji, podsjetnici';
  @override
  String get settingsAreaIndex => 'Indeks i pretraga';
  @override
  String get settingsIndexHint => 'PDF-ovi i knjige, popravak indeksa';
  @override
  String get settingsSectionSearchMisses => 'Ako pretraga ne pronađe bilješku';
  @override
  String get reindexSubtitle =>
      'Ponovno čita bilješke s diska. Prvo pokušajte ovo.';
  @override
  String get rebuildIndexSubtitle => 'Počinje od nule. Bilješke se ne diraju.';
  @override
  String get settingsAreaTransfer => 'Uvoz, pretvorba, izvoz';
  @override
  String get settingsSectionImport => 'Uvoz';
  @override
  String get settingsSectionConvert => 'Pretvorba';
  @override
  String get settingsSectionCalendars => 'Kalendari';
  @override
  String get settingsScopeDevice => 'samo na ovom uređaju';
  @override
  String get settingsScopeLibrary => 'za ovu biblioteku, na svim uređajima';

  // Settings home rows.
  @override
  String get settingsAreaFolders => 'Direktorijs i putanje';
  @override
  String get settingsAreaTrashHistory => 'Korpa i hronologija';
  @override
  String get settingsAreaKeyboardDisabled =>
      'Potrebna je povezana fizička tipkovnica';
  @override
  String get settingsSectionUpdates => 'Ažuriranja';
  @override
  String get autoUpdateTitle => 'Automatska ažuriranja';
  @override
  String get autoUpdateSubtitle =>
      'Provjerava GitHub Releases pri pokretanju i svakih 6 sati';
  @override
  String get checkForUpdatesTitle => 'Provjeri ažuriranja';
  @override
  String updateAvailableMessage(Object version) => 'Dostupan je Niman $version';
  @override
  String get updateUpToDate => 'Niman je ažuran';
  @override
  String get updateNoneFound => 'Nova verzija još nije pronađena';
  @override
  String get updateCheckFailed => 'Provjera ažuriranja nije uspjela';
  @override
  String get updateInstallerStarted => 'Instalacijski program pokrenut';
  @override
  String updateDownloading(Object percent) => 'Preuzimanje… $percent %';
  @override
  String get updateLater => 'Kasnije';
  @override
  String get updateInstallPermissionTitle => 'Dopustite instalaciju ažuriranja';
  @override
  String get updateInstallPermissionBody =>
      'Android pita jednom prije nego što Niman smije instalirati svoja '
      'ažuriranja. Uključite „Dopusti iz ovog izvora” za Niman i vratite se: '
      'instalacija se nastavlja.';
  @override
  String get updateOpenSettings => 'Otvori postavke';
  @override
  String get updateInstallerFailed => 'Instalacijski program se nije otvorio';
  @override
  String get updateInstallPermissionMissing =>
      'Ažuriranje se ne može instalirati dok Niman nema dopuštenje za '
      'instaliranje aplikacija. Preuzeta datoteka je sačuvana: '
      '„Preuzmi“ je instalira bez ponovnog preuzimanja.';
  @override
  String get updateReleasePage => 'Stranica izdanja';
  @override
  String get updateTestingBuild =>
      'Testne verzije se ne ažuriraju same: sljedeću instalirajte ručno.';
  @override
  String get updateFromAppStore => 'App Store ažurira Niman.';
  @override
  String get updateFromReleasePage =>
      'Na računalu se Niman ne ažurira sam: preuzmite novu verziju s '
      'GitHuba i instalirajte je kao i ovu.';
  @override
  String get settingsSpellCheckTitle => 'Kontrola pravopisa';
  @override
  String get settingsSpellCheckSubtitle =>
      'Podcrtava pravopisne greške tijekom pisanja.';
  @override
  String get spellCheckDictionaryTitle => 'Rječnik';
  @override
  String get spellCheckDictionarySystem => 'Podrazumijevano sustava';
  @override
  String get spellCheckDictionaryChoiceTitle => 'Odabir rječnika';
  @override
  String get spellCheckDictionaryChoiceSubtitle =>
      'Odaberi sve jezike u kojima je biblioteka napisana. Riječ prolazi '
      'ako je neki od odabranih rječnika prepoznaje; bez odabira, odlučuje '
      'jezik sustava.';
  @override
  String get spellCheckNoDictionaries =>
      'Na ovom sustavu nisu pronađeni rječnici.';

  // Spelling review (T-PP-09).
  @override
  String get spellCheckTooltip => 'Kontrola pravopisa';
  @override
  String get spellCheckTitle => 'Pravopis';
  @override
  String get spellCheckEmpty => 'Nema pravopisnih grešaka.';
  @override
  String get spellLanguageLabel => 'Jezik bilješke';
  @override
  String get spellLanguageAuto => 'Jezici biblioteke';
  @override
  String get spellLanguageMissing =>
      'Nema rječnika za ovaj jezik: bilješka se ne provjerava.';
  @override
  String get spellCheckUnavailable =>
      'hunspell nije instaliran na ovom sustavu.';
  @override
  String get spellCheckNoSuggestions => 'Nema prijedloga';
  @override
  String spellCheckCount(int count) => '$count za provjeru';
  @override
  String spellCheckLine(int line) => 'redak $line';
  @override
  String get addWordToDictionary => 'Dodaj u rječnik';
  @override
  String get spellCheckIgnore => 'Zanemari';

  @override
  String indentWidthValue(int spaces) => '$spaces razmaka';

  // Settings: theme (T-M6-05).
  @override
  String get themeBrightnessTitle => 'Svijetlost';
  @override
  String get themeBrightnessSubtitle => 'Svijetlo, tamno ili postavka uređaja';
  @override
  String get themeBrightnessSystem => 'Sustav';
  @override
  String get themeBrightnessDay => 'Svijetlo';
  @override
  String get themeBrightnessNight => 'Tamno';
  @override
  String get themeTitle => 'Tema';
  @override
  String get themePaletteSystem => 'Sustav';
  // Settings: the themes page (issue #269).
  @override
  String get settingsSectionThemes => 'Teme';
  @override
  String get themesInUse => 'U upotrebi';
  // Settings: making, renaming, deleting (issue #269).
  @override
  String get themeNewTitle => 'Nova tema';
  @override
  String get themeNewName => 'Naziv';
  @override
  String get themeNewStartFrom => 'Početak od';
  @override
  String get themeNewRandom => 'Slučajne boje';
  @override
  String get themeNameTaken => 'Tema s tim nazivom već postoji';
  @override
  String themeDeleteBody(String name) =>
      'Izbrisati „$name“? Njegove boje nestaju zauvijek.';
  @override
  String get themeDuplicate => 'Dupliciraj';
  @override
  String get themeMenuTooltip => 'Radnje za temu';
  // Settings: the theme editor (issue #269).
  @override
  String get themeEdit => 'Uredi';
  @override
  String get themeEditorTitle => 'Uredi temu';
  @override
  String get themeEditorChrome => 'Sučelje';
  @override
  String get themeEditorMarkdown => 'Markdown';
  @override
  String get themeEditorTaskLists => 'Popisi zadaća (todo.txt)';
  @override
  String get themeEditorCalendar => 'Kalendar';
  @override
  String get calendarNewEvent => 'Novi događaj';
  @override
  String get calendarAdd => 'Dodaj';
  @override
  String get calendarEndOptional => 'Kraj (neobavezno)';
  @override
  String get calendarRemindMe => 'Podsjeti me';
  @override
  String calendarRemindBefore(int minutes) => '$minutes min prije';
  @override
  String get calendarLinePreview => 'Redak, kako će biti zapisan';
  @override
  String get calendarAddEvent => 'Dodaj događaj';
  @override
  String get calendarOpenInFile => 'Otvori u calendar.txt';
  @override
  String calendarReminderAt(String time) => 'Podsjetnik u $time';
  @override
  String get calendarEndsNever => 'Nikad ne završava';
  @override
  String calendarEndsOn(String date) => 'Završava $date';
  @override
  String get calendarSkipAction => 'Preskoči';
  @override
  String get calendarScopeEditTitle => 'Uredi događaj koji se ponavlja';
  @override
  String get calendarScopeDeleteTitle => 'Obriši događaj koji se ponavlja';
  @override
  String get calendarScopeThis => 'Ovaj događaj';
  @override
  String get calendarScopeFollowing => 'Ovaj i sljedeći događaji';
  @override
  String get calendarScopeAll => 'Svi događaji';
  @override
  String get calendarEventDay => 'Dan';
  @override
  String get journalCalendarTitle => 'Kalendar';
  @override
  String get journalCalendarNewTabTitle => 'Otvaraj unose u novoj kartici';
  @override
  String get journalCalendarNewTabSubtitle =>
      'Unos otvoren iz kalendara dobiva vlastitu karticu umjesto da '
      'zauzme mjesto otvorene bilješke. Na telefonu sve bilješke ionako '
      'ostaju otvorene.';
  @override
  String get journalEventTimesTitle => 'Vremena događaja';
  @override
  String get journalEventTimesSubtitle =>
      'Kako su zapisana u datoteci ili kao sat u vašoj zoni';
  @override
  String get journalEventTimesWritten => 'Kako su zapisana';
  @override
  String get journalEventTimesClock => 'Sat';
  @override
  String get themeEditorRolesHint =>
      'Svaka boja nosi ime koje koristi izvezena datoteka';
  @override
  String get themeEditorDiscardTitle => 'Odbaci izmjene';
  @override
  String get themeEditorDiscardBody =>
      'Boje koje ste promijenili nisu spremljene';
  @override
  String get themeEditorDiscard => 'Odbaci';
  @override
  String get themeEditorBadColor => 'Koristi #RRGGBB';
  // Settings: moving a theme in and out (issue #269).
  @override
  String get themeExport => 'Izvezi';
  @override
  String themeExportDone(String where) => 'Tema izvezena u $where';
  @override
  String themeFileFailed(String error) =>
      'Temu nije bilo moguće prenijeti: $error';
  @override
  String get themeImport => 'Uvezi';
  @override
  String get themeImportInvalid => 'Ta datoteka nije Niman tema';
  @override
  String themeImportVersion(int version) =>
      'Ova tema je iz novijeg Nimana (verzija $version)';
  @override
  String themeImportBadRole(String role) => 'Datoteka ne daje boju za „$role“';

  // Settings: text size (T-M6-12).
  @override
  String get uiTextScaleTitle => 'Veličina teksta sučelja';
  @override
  String get uiTextScaleSubtitle =>
      'Stablo, kartice i dijalozi; iznad postavke sustava';
  @override
  String get noteTextScaleTitle => 'Veličina teksta napomene';
  @override
  String get noteTextScaleSubtitle => 'Uređivač i pregled su uvijek usklađeni';
  @override
  String get sourceFontTitle => 'Font izvornog uređivača';
  @override
  String get sourceFontSubtitle =>
      'Pismo kojim je složeno izvorno okno; pregled zadržava pismo bilješke';
  @override
  String get sourceFontMonospace => 'Neproporcionalno';
  @override
  String get sourceFontSansSerif => 'Bez serifa';
  @override
  String get sourceFontSerif => 'Sa serifima';
  @override
  String get epubLookTitle => 'Izgled knjiga';
  @override
  String get epubLookSubtitle =>
      'Tema, font i veličina teksta EPUB knjiga, odvojeno od bilježaka';
  @override
  String get epubSameAsApp => 'Kao aplikacija';
  @override
  String get epubFontTitle => 'Font';
  @override
  String get epubFontSerif => 'Serifni';
  @override
  String get epubFontSans => 'Bez serifa';
  @override
  String get epubFontMono => 'Monospace';
  @override
  String get epubTextSizeTitle => 'Veličina teksta';
  @override
  String get epubScopeThis => 'Ova knjiga';
  @override
  String get epubScopeAll => 'Sve knjige';
  @override
  String get epubScopeThisHint => 'Promjene ovdje vrijede samo za ovu knjigu';
  @override
  String get epubScopeAllHint => 'Za knjige bez vlastitih odabira';
  @override
  String get epubUseSharedLook => 'Koristi vrijednosti svih knjiga';
  @override
  String get epubThemeForAll => 'Ova kartica vrijedi za sve knjige';
  @override
  String get epubTwoPagesTitle => 'Dvije stranice na širokom zaslonu';
  @override
  String get epubHyphenateTitle => 'Rastavljanje riječi';
  @override
  String get epubHyphenateMissing => 'Nije dostupno za jezik ove knjige';
  @override
  String get epubIndentTitle => 'Uvlaka prvog retka';
  @override
  String get epubWeightTitle => 'Debljina teksta';
  @override
  String get epubWeightOnlyLiterata => 'Samo uz Literatu';
  @override
  String get epubTabText => 'Tekst';
  @override
  String get epubTabParagraphs => 'Odlomci';
  @override
  String get epubTabPage => 'Stranica';
  @override
  String get epubLetterSpacingTitle => 'Razmak između slova';
  @override
  String get epubWordSpacingTitle => 'Razmak između riječi';
  @override
  String get epubLineSpacingTitle => 'Prored';
  @override
  String get epubParagraphSpacingTitle => 'Razmak između odlomaka';
  @override
  String get epubMarginTitle => 'Margine';
  @override
  String get epubColumnAsNotes => 'Kao bilješke';
  @override
  String get epubJustifyTitle => 'Obostrano poravnanje';
  @override
  String get epubSpacingNone => 'Nema';
  @override
  String get epubResetTab => 'Vrati ovu karticu na zadano';
  @override
  String get epubColumnFull => 'Tekst već ispunjava zaslon';

  // Books: reading progress (#1275).
  @override
  String epubProgressBook(int percent, int chapter, int chapters) =>
      '$percent % knjige · poglavlje $chapter od $chapters';
  @override
  String epubProgressTime(String chapter, String book) =>
      'Poglavlje ≈ $chapter · Knjiga ≈ $book';
  @override
  String readingTimeValue(int hours, int minutes) =>
      hours == 0 ? '$minutes min' : '$hours h $minutes min';
  @override
  String get epubProgressShowBook => 'Prikaži napredak u knjizi';
  @override
  String get epubProgressShowTime => 'Prikaži preostalo vrijeme';
  @override
  String get epubProgressShowChapter => 'Prikaži napredak u poglavlju';
  @override
  String get epubMoreTooltip => 'Više za ovu knjigu';

  @override
  String get epubEditAction => 'Uredi tekst';

  @override
  String get epubEditFromHere => 'Uredi odavde';

  @override
  String get epubEditPreviousChapter => 'Prethodno poglavlje';

  @override
  String get epubEditNextChapter => 'Sljedeće poglavlje';

  @override
  String get epubEditChecking => 'Provjera može li se ova knjiga uređivati…';

  @override
  String get epubEditNeedsLibrary =>
      'Dodajte knjigu u knjižnicu da biste je uređivali.';

  @override
  String get epubEditProtected =>
      'Ova je knjiga zaštićena (DRM): ne može se uređivati.';

  @override
  String get epubEditSigned =>
      'Ovu je knjigu potpisao izdavač: izmjena bi narušila potpis.';

  @override
  String get epubEditUnsupportedZip =>
      'Datoteka ove knjige izgrađena je tako da se ne može sigurno ponovno '
      'zapisati.';

  @override
  String get epubEditNotABook => 'Ova datoteka nije EPUB knjiga.';

  @override
  String get epubEditUnreadable =>
      'Ova se knjiga nije mogla pročitati radi provjere.';

  @override
  String epubEditLocked(String reason) => 'Samo za čitanje: $reason';

  @override
  String epubEditChapterLocked(String reason) =>
      'Ovo se poglavlje ne može uređivati: $reason';

  @override
  String epubEditChanged(int count) => count == 0
      ? 'Nema izmjena'
      : count % 10 == 1 && count % 100 != 11
      ? 'Izmijenjeno: $count odlomak'
      : count % 10 >= 2 &&
            count % 10 <= 4 &&
            (count % 100 < 12 || count % 100 > 14)
      ? 'Izmijenjeno: $count odlomka'
      : 'Izmijenjeno: $count odlomaka';

  @override
  String get epubEditDraftKept => 'Nacrt je spremljen na ovom uređaju';

  @override
  String epubEditStrip(int count) => count % 10 == 1 && count % 100 != 11
      ? 'Nespremljeno: $count odlomak'
      : count % 10 >= 2 &&
            count % 10 <= 4 &&
            (count % 100 < 12 || count % 100 > 14)
      ? 'Nespremljeno: $count odlomka'
      : 'Nespremljeno: $count odlomaka';

  @override
  String get epubEditStripMerged =>
      'Knjiga je izmijenjena nakon što ste napisali ove izmjene. Primijenjene '
      'su ponovno tamo gdje je tekst isti.';

  @override
  String get epubEditContinue => 'Nastavi uređivati';

  @override
  String get epubEditDiscard => 'Odbaci';

  @override
  String get epubEditDiscardTitle => 'Odbaciti izmjene?';

  @override
  String get epubEditDiscardBody =>
      'Nespremljene izmjene ove knjige bit će izgubljene. To se ne može '
      'poništiti.';

  @override
  String epubEditUnplacedBanner(int count) =>
      count % 10 == 1 && count % 100 != 11
      ? '$count vaš odlomak nije se mogao smjestiti u izmijenjenu knjigu'
      : count % 10 >= 2 &&
            count % 10 <= 4 &&
            (count % 100 < 12 || count % 100 > 14)
      ? '$count vaša odlomka nisu se mogla smjestiti u izmijenjenu knjigu'
      : '$count vaših odlomaka nije se moglo smjestiti u izmijenjenu knjigu';

  @override
  String get epubEditShow => 'Prikaži';

  @override
  String get epubEditUnplacedTitle => 'Odlomci koji se nisu mogli smjestiti';

  @override
  String get epubEditUnplacedBody =>
      'Knjiga je izmijenjena nakon što ste ih napisali. Čuvaju se ovdje dok '
      'ih ne smjestite na pravo mjesto ili ih odbacite.';

  @override
  String get epubEditCopy => 'Kopiraj';

  @override
  String get epubEditDismiss => 'Odbaci';

  @override
  String get epubEditBookChanged =>
      'Knjiga je izmijenjena na disku otkad je otvorena. Ponovno se čita.';

  @override
  String get epubEditLoadFailed =>
      'Ovo se poglavlje nije moglo otvoriti za uređivanje.';

  @override
  String epubEditEditorLabel(String chapter) => 'Uređivanje: $chapter';

  @override
  String get epubEditLineBreak => 'Prijelom retka u odlomku';

  @override
  String get epubEditNewParagraph => 'Novi odlomak';

  @override
  String get epubEditLeaveTitle => 'Izaći s nespremljenim izmjenama?';

  @override
  String get epubEditLeaveBody =>
      'Vaše izmjene još nisu spremljene u knjigu. Zadržite ih kao nacrt na '
      'ovom uređaju da biste nastavili kasnije ili ih odbacite: to se ne može '
      'poništiti.';

  @override
  String get epubEditLeaveKeep => 'Zadrži nacrt i izađi';

  @override
  String get epubEditPreviousChange => 'Prethodna izmjena';

  @override
  String get epubEditNextChange => 'Sljedeća izmjena';

  @override
  String get epubEditNoChangeToShow =>
      'U tekstu nema što prikazati: preostale izmjene su odlomci koje ste '
      'uklonili.';

  @override
  String get epubEditReadTooltip =>
      'Natrag na čitanje. Vaše izmjene ostaju kao nacrt na ovom uređaju.';

  @override
  String get epubEditSaveTooltip =>
      'Pregledajte izmjene, pa ih spremite u knjigu';

  @override
  String get epubEditCancelTooltip =>
      'Izlaz iz uređivača. Ako ima izmjena, vi birate što će se s njima '
      'dogoditi.';

  @override
  String get epubReplaceTitle => 'Zamijeni u knjizi';

  @override
  String epubReplaceFound(int hits, int chapters) =>
      'Rezultati: $hits · poglavlja: $chapters';

  @override
  String epubReplaceChosen(int count) => 'odabrano: $count';

  @override
  String get epubReplaceChooseAll => 'Odaberi sve rezultate';

  @override
  String get epubReplaceScope =>
      'Pretražuju se naslovi, odlomci, stavke popisa, citati i fusnote; '
      'tablice i kôd ne.';

  @override
  String epubReplaceButton(int count) => 'Zamijeni odabrane ($count)';

  @override
  String epubReplaceRow(String before, String after) =>
      '„$before” postaje „$after”';

  @override
  String epubReplaceDone(int count) => 'Zamijenjeno: $count.';

  @override
  String epubReplaceLeft(int count) => 'Nije zamijenjeno: $count';

  @override
  String get epubReplaceWhyLocked => 'u tekstu koji se ne može uređivati';

  @override
  String get epubReplaceWhyChanged => 'tekst se u međuvremenu promijenio';

  @override
  String get epubReplaceWhyEmpties => 'od odlomka ne bi ostalo ništa';

  @override
  String get epubReplaceWhyLink => 'poveznica bi ostala bez teksta';

  @override
  String get epubReplaceWhyUnwritable => 'riječi se ondje ne mogu upisati';

  @override
  String get epubReplaceWhyUnopened => 'poglavlje se nije moglo otvoriti';

  @override
  String get epubLockBytes =>
      'njegov se tekst ne može upisati natrag bajt po bajt';

  @override
  String get epubLockNotXml => 'poglavlje nije ispravno oblikovano';

  @override
  String get epubLockNoBody => 'poglavlje nema tijelo';

  @override
  String get epubLockNotTraced =>
      'njegovo se mjesto u knjizi nije moglo pronaći';

  @override
  String get epubLockSeveralElements =>
      'sastoji se od nekoliko elemenata knjige';

  @override
  String get epubLockMergedCells => 'tablica sa spojenim ćelijama';

  @override
  String get epubLockNestedTable => 'tablica unutar tablice';

  @override
  String get epubLockUnevenRows =>
      'tablica čiji redovi imaju različit broj ćelija';

  @override
  String get epubLockSvg => 'vektorski crtež';

  @override
  String get epubLockFormula => 'formula';

  @override
  String get epubLockForeign => 'sadrži element koji tekst ne može zadržati';

  @override
  String get epubLockMissingPicture => 'slika koje knjiga nema';

  @override
  String get epubLockCode => 'kôd';

  @override
  String get epubLockTerm => 'pojam iz popisa definicija';

  @override
  String get epubLockCallout => 'istaknuti okvir ili dijagram';

  @override
  String get epubLockTextAfterList => 'riječi iza ugniježđenog popisa';

  @override
  String get epubLockFrontMatter => 'frontmatter';

  @override
  String get epubLockHtmlBlock => 'HTML blok';

  @override
  String get epubLockLinkDefinition => 'definicija veze';

  @override
  String get epubLockColumns => 'stupci';

  @override
  String get epubLockAppBlock => 'blok koji knjiga ne može sadržavati';

  @override
  String get epubLockContents => 'sadržaj knjige';

  @override
  String epubFailNotStorable(String what) =>
      'Knjiga ne može pohraniti ovo: $what.';

  @override
  String get epubFailNoteAdded =>
      'Fusnota se ne može dodati: fusnote poglavlja pripadaju knjizi.';

  @override
  String get epubFailNoteStillCited =>
      'Tekst fusnote uklonjen je dok ga poglavlje još navodi.';

  @override
  String get epubFailDanglingNote =>
      'Postoji upućivanje na fusnotu koja ne postoji.';

  @override
  String get epubFailTableColumns =>
      'Stupci tablice ne mogu se dodavati ni uklanjati.';

  @override
  String get epubFailTableAlignment =>
      'Stupcima tablice ne može se zadati poravnanje.';

  @override
  String get epubFailTaskBox =>
      'Stavci popisa ne može se dodati potvrdni okvir niti ukloniti.';

  @override
  String get epubFailKindChange =>
      'Blok se ne može pretvoriti u blok ove vrste.';

  @override
  String get epubFailNoPlace => 'U poglavlju nema mjesta za ovaj blok.';

  @override
  String get epubFailFormatting =>
      'Oblikovanje ovog odlomka ne može se promijeniti.';

  @override
  String get epubFailRunsMerge =>
      'Uklanjanjem bi se tekst s obje strane spojio u jedan odlomak.';

  @override
  String get epubFailItemShape =>
      'Stavka popisa ili fusnota može sadržavati samo jedan blok.';

  @override
  String get epubFailEmptyChapter => 'Poglavlje bi ostalo bez teksta.';

  @override
  String get epubFailUnreadable =>
      'Blok knjige nije se mogao sigurno pročitati.';

  @override
  String get epubFailMismatch =>
      'Poglavlje se ne bi pročitalo onako kako je napisano.';

  @override
  String get epubFailMalformed => 'Poglavlje ne bi bilo ispravno oblikovano.';

  @override
  String get epubEditElsewhere => 'Ova se knjiga uređuje na drugom mjestu.';

  @override
  String epubReviewTitleIn(int count, String book) =>
      count % 10 == 1 && count % 100 != 11
      ? 'U „$book” izmijenjeno: $count odlomak'
      : count % 10 >= 2 &&
            count % 10 <= 4 &&
            (count % 100 < 12 || count % 100 > 14)
      ? 'U „$book” izmijenjeno: $count odlomka'
      : 'U „$book” izmijenjeno: $count odlomaka';

  @override
  String get epubReviewWorking => 'Čitanje vaših izmjena…';

  @override
  String get epubReviewKindChanged => 'Izmijenjeno';

  @override
  String get epubReviewKindReformatted => 'Izmijenjeno oblikovanje';

  @override
  String get epubReviewKindAdded => 'Dodano';

  @override
  String get epubReviewKindRemoved => 'Uklonjeno';

  @override
  String get epubReviewKindMoved => 'Premješteno';

  @override
  String get epubReviewBefore => 'Prije';

  @override
  String get epubReviewAfter => 'Poslije';

  @override
  String get epubReviewUndo => 'Poništi ovu izmjenu';

  @override
  String epubReviewHintFollow(int count) => count % 10 == 1 && count % 100 != 11
      ? 'Ažurira se $count oznaka u vašim bilješkama'
      : count % 10 >= 2 &&
            count % 10 <= 4 &&
            (count % 100 < 12 || count % 100 > 14)
      ? 'Ažuriraju se $count oznake u vašim bilješkama'
      : 'Ažurira se $count oznaka u vašim bilješkama';

  @override
  String epubReviewHintLost(int count) => count % 10 == 1 && count % 100 != 11
      ? '$count oznaka ostaje u svojoj bilješci, ali u knjizi za nju više '
            'nema mjesta'
      : count % 10 >= 2 &&
            count % 10 <= 4 &&
            (count % 100 < 12 || count % 100 > 14)
      ? '$count oznake ostaju u svojim bilješkama, ali u knjizi za njih više '
            'nema mjesta'
      : '$count oznaka ostaje u svojim bilješkama, ali u knjizi za njih više '
            'nema mjesta';

  @override
  String epubReviewHighlights(int count) => count % 10 == 1 && count % 100 != 11
      ? '$count istaknuti dio prati tekst'
      : count % 10 >= 2 &&
            count % 10 <= 4 &&
            (count % 100 < 12 || count % 100 > 14)
      ? '$count istaknuta dijela prate tekst'
      : '$count istaknutih dijelova prati tekst';

  @override
  String epubReviewAnnotations(int count) =>
      count % 10 == 1 && count % 100 != 11
      ? '$count anotacija prati tekst'
      : count % 10 >= 2 &&
            count % 10 <= 4 &&
            (count % 100 < 12 || count % 100 > 14)
      ? '$count anotacije prate tekst'
      : '$count anotacija prati tekst';

  @override
  String epubReviewBookmarks(int count) => count % 10 == 1 && count % 100 != 11
      ? '$count oznaka prati tekst'
      : count % 10 >= 2 &&
            count % 10 <= 4 &&
            (count % 100 < 12 || count % 100 > 14)
      ? '$count oznake prate tekst'
      : '$count oznaka prati tekst';

  @override
  String epubReviewLinks(int count) => count % 10 == 1 && count % 100 != 11
      ? 'Ažurira se $count veza prema ovoj knjizi'
      : count % 10 >= 2 &&
            count % 10 <= 4 &&
            (count % 100 < 12 || count % 100 > 14)
      ? 'Ažuriraju se $count veze prema ovoj knjizi'
      : 'Ažurira se $count veza prema ovoj knjizi';

  @override
  String epubReviewLost(int count) => count % 10 == 1 && count % 100 != 11
      ? '$count odlomak više nema mjesta u knjizi. Njegovo isticanje ostaje u '
            'bilješci.'
      : count % 10 >= 2 &&
            count % 10 <= 4 &&
            (count % 100 < 12 || count % 100 > 14)
      ? '$count odlomka više nemaju mjesta u knjizi. Njihova isticanja ostaju '
            'u bilješkama.'
      : '$count odlomaka više nema mjesta u knjizi. Njihova isticanja ostaju '
            'u bilješkama.';

  @override
  String epubReviewLostItem(String note, String quote) => '$note: „$quote”';

  @override
  String epubReviewQuotesKept(int count) => count % 10 == 1 && count % 100 != 11
      ? '$count citat koji ste izmijenili u bilješkama ostavlja se kakav jest.'
      : count % 10 >= 2 &&
            count % 10 <= 4 &&
            (count % 100 < 12 || count % 100 > 14)
      ? '$count citata koje ste izmijenili u bilješkama ostavljaju se kakvi '
            'jesu.'
      : '$count citata koje ste izmijenili u bilješkama ostavlja se kako jest.';

  @override
  String epubReviewUnread(int count) => count % 10 == 1 && count % 100 != 11
      ? '$count bilješku nije bilo moguće pročitati. Pokušat će se ponovno '
            'pri spremanju.'
      : count % 10 >= 2 &&
            count % 10 <= 4 &&
            (count % 100 < 12 || count % 100 > 14)
      ? '$count bilješke nije bilo moguće pročitati. Pokušat će se ponovno '
            'pri spremanju.'
      : '$count bilješki nije bilo moguće pročitati. Pokušat će se ponovno '
            'pri spremanju.';

  @override
  String get epubReviewTrash =>
      'Knjiga onakva kakva je bila ide u korpu, odakle je možete vratiti.';

  @override
  String epubReviewSyncSize(String size) =>
      'Sinkronizacija će ponovno poslati cijelu datoteku ($size).';

  @override
  String get epubReviewNoTrash =>
      'Korpa je isključena: nema puta natrag do knjige onakve kakva je bila.';

  @override
  String get epubReviewNoTrashConfirm => 'Spremi bez povratka';

  @override
  String get epubReviewCannot => 'Ovaj se odlomak ne može upisati';

  @override
  String get epubReviewGoTo => 'Idi na odlomak';

  @override
  String get epubReviewSave => 'Spremi u knjigu';

  @override
  String get epubReviewDiscardAll => 'Odbaci sve';

  @override
  String get epubReviewKeepWriting => 'Nastavi pisati';

  @override
  String get epubCoverMenu => 'Postavi naslovnicu…';

  @override
  String get epubCoverTitle => 'Postavi naslovnicu';

  @override
  String get epubCoverCurrent => 'Trenutačna naslovnica';

  @override
  String get epubCoverNew => 'Nova naslovnica';

  @override
  String get epubCoverChoose => 'Odaberi sliku…';

  @override
  String get epubCoverFromLibrary => 'Iz knjižnice…';

  @override
  String get epubCoverPaste => 'Zalijepi sliku';

  @override
  String get epubCoverLink => 'Adresa slike';

  @override
  String get epubCoverClipboardEmpty => 'U međuspremniku nema slike.';

  @override
  String get epubCoverNotAPicture =>
      'Ovo nije slika koju Niman može pročitati.';

  @override
  String get epubCoverTooLarge => 'Ova je slika prevelika.';

  @override
  String get epubRewriteUnsaved =>
      'Ova se knjiga uređuje ili ima nespremljene izmjene. Spremite ih ili '
      'odbacite, a zatim pokušajte ponovno.';

  @override
  String get epubRewriteChangedOnDisk =>
      'Knjiga se u međuvremenu promijenila na disku i ništa nije zapisano. '
      'Pokušajte ponovno.';

  @override
  String get epubCoverSet => 'Naslovnica je postavljena.';

  @override
  String get epubCoverSetTrash =>
      'Naslovnica je postavljena. Knjiga onakva kakva je bila nalazi se u '
      'smeću.';

  @override
  String get epubDetailsMenu => 'Uredi pojedinosti…';

  @override
  String get epubDetailsTitle => 'Uredi pojedinosti';

  @override
  String get epubDetailsTitleMissing => 'Knjiga mora imati naslov.';

  @override
  String get epubDetailsAddAuthor => 'Dodaj autora';

  @override
  String get epubDetailsSortedAs => 'Razvrstano kao';

  @override
  String get epubDetailsNumber => 'Broj';

  @override
  String get epubDetailsNumberWrong => 'Upišite broj, na primjer 3 ili 2.5.';

  @override
  String get epubDetailsYear => 'Godina';

  @override
  String get epubDetailsYearWrong =>
      'Upišite godinu brojkama, na primjer 1923.';

  @override
  String get epubDetailsPublisher => 'Izdavač';

  @override
  String get epubDetailsLanguageWrong =>
      'Upišite kôd jezika, na primjer hr, en ili pt-BR.';

  @override
  String epubDetailsIdentifier(String id) => 'Identifikator: $id';

  @override
  String get epubDetailsSubjects => 'Teme';

  @override
  String get epubDetailsAddSubject => 'Dodaj temu';

  @override
  String get epubDetailsDescriptionNote =>
      'Ovaj opis ima oblikovanje koje se gubi ako ga promijenite.';

  @override
  String get epubDetailsSavedTrash =>
      'Spremljeno u knjigu. Knjiga onakva kakva je bila nalazi se u smeću.';

  @override
  String get epubContentsDamaged =>
      'Sadržaj ove knjige nalazi se u datoteci s pogreškama i ne može se '
      'uređivati.';

  @override
  String get epubContentsEdit => 'Uredi sadržaj';

  @override
  String get epubContentsNone => 'Ova knjiga nema sadržaj.';

  @override
  String get epubContentsAddHere => 'Dodaj stavku ovdje';

  @override
  String get epubContentsFind => 'Pronađi naslove u tekstu';

  @override
  String get epubContentsNoHeadings =>
      'U tekstu nema naslova kojih već nema u sadržaju.';

  @override
  String get epubContentsNote =>
      'Uklanjanje stavke ne uklanja poglavlje: tekst, istaknuti dijelovi i '
      'poveznice ostaju gdje jesu.';

  @override
  String get epubContentsNotShown =>
      'Ne prikazuje se pri čitanju: nema naslov ili nema što otvoriti.';

  @override
  String get epubContentsFromText => 'Iz teksta';

  @override
  String get epubContentsDiffers =>
      'Ova knjiga ima dva sadržaja, za novije i za starije čitače, i ne '
      'slažu se. Nakon spremanja bit će isti.';

  @override
  String get epubContentsOnlyStart =>
      'U ovom se poglavlju ništa ne može označiti, pa stavka otvara njegov '
      'početak.';

  @override
  String get epubContentsEmpty => 'Sadržaj mora imati barem jednu stavku.';

  @override
  String epubContentsLevel(int level) => 'Razina $level';

  @override
  String get shelfDescriptionMore => 'Prikaži više';

  @override
  String get shelfDescriptionLess => 'Prikaži manje';

  @override
  String get epubReviewUnplacedNote => 'Nije smješteno: ostaje u vašem nacrtu';

  @override
  String get epubReviewEmpty => 'Nema ničega za spremanje.';

  @override
  String get epubReviewBroken => 'Izmjene se nisu mogle pregledati.';

  @override
  String get epubReviewBrokenChanged =>
      'Knjiga je izmijenjena na disku. Vratite se u uređivač: knjiga će se '
      'ponovno pročitati.';

  @override
  String get epubSaving => 'Spremanje…';

  @override
  String get epubSaved => 'Spremljeno u knjigu.';

  @override
  String get epubSaveChanged =>
      'Knjiga je izmijenjena na disku dok ste pisali. Vaše su izmjene '
      'primijenjene na njezin novi tekst: pregledajte ih i ponovno spremite.';

  @override
  String get epubSaveUnverified =>
      'Nova se knjiga nije podudarala sa starom, pa ništa nije promijenjeno.';

  @override
  String get epubSaveRefused =>
      'Ova se knjiga više ne može uređivati, pa ništa nije promijenjeno.';

  @override
  String get epubSaveUnwritable =>
      'Knjigu nije bilo moguće zapisati: nema mjesta ili dopuštenja. Ništa '
      'nije promijenjeno.';

  @override
  String get epubSaveStale =>
      'Tekst se promijenio dok su se izmjene provjeravale. Pregledajte ih i '
      'ponovno spremite.';

  @override
  String epubSavedNotesFailed(int count) => count % 10 == 1 && count % 100 != 11
      ? 'Knjiga je spremljena, ali $count bilješku nije bilo moguće ažurirati.'
      : count % 10 >= 2 &&
            count % 10 <= 4 &&
            (count % 100 < 12 || count % 100 > 14)
      ? 'Knjiga je spremljena, ali $count bilješke nije bilo moguće ažurirati.'
      : 'Knjiga je spremljena, ali $count bilješki nije bilo moguće ažurirati.';

  @override
  String get epubSaveTryAgain => 'Pokušaj ponovno';

  @override
  String get epubSaveUnexpected =>
      'Knjigu nije bilo moguće spremiti. Ništa nije promijenjeno; pojedinosti '
      'su u zapisniku.';

  @override
  String get epubShowControlsHint => 'Prikaži kontrole';
  @override
  String get epubStatusClockTitle => 'Vrijeme na cijelom zaslonu';
  @override
  String get epubStatusBatteryTitle => 'Baterija na cijelom zaslonu';
  @override
  String get epubStatusSubtitle => 'Dok čitate knjigu na cijelom zaslonu';

  // Books: read aloud (#1276).
  @override
  String get readAloud => 'Čitaj naglas';
  @override
  String get readAloudFromHere => 'Čitaj naglas odavde';
  @override
  String get readAloudStop => 'Zaustavi čitanje';
  @override
  String get readAloudPrevious => 'Prethodni odlomak';
  @override
  String get readAloudNext => 'Sljedeći odlomak';
  @override
  String get readAloudPause => 'Pauza';
  @override
  String get readAloudResume => 'Nastavi';
  @override
  String readAloudSpeed(String speed) => 'Brzina $speed';
  @override
  String get readAloudSpeedTitle => 'Brzina';
  @override
  String get readAloudVoice => 'Glas';
  @override
  String get readAloudVoiceTitle => 'Glas i brzina';
  @override
  String readAloudVoiceNumber(int n) => 'Glas $n';
  @override
  String get readAloudDefault => 'Zadani glas';
  @override
  String get readAloudLanguage => 'Jezik';
  @override
  String get readAloudFromBook => 'iz knjige';
  @override
  String get readAloudOnDevice => 'na uređaju';
  @override
  String get readAloudNeedsNetwork => 'treba mrežu';
  @override
  String readAloudListen(String voice) => 'Poslušaj: $voice';
  @override
  String get readAloudSettings => 'Postavke pretvaranja teksta u govor';
  @override
  String get readAloudBackToVoice => 'Natrag na glas';
  @override
  String readAloudWhere(String chapter, int paragraph, int paragraphs) =>
      '$chapter · odlomak $paragraph od $paragraphs';
  @override
  String get readAloudPaused => 'Pauzirano';
  @override
  String get readAloudDeviceVoice => 'glas uređaja';
  @override
  String readAloudNoVoiceTitle(String language) =>
      'Nema glasa za jezik $language';
  @override
  String readAloudNoVoiceBody(String language) =>
      'Ova je knjiga na jeziku $language, ali uređaj nema glas za njega. '
      'Možete ga instalirati u sustavnim postavkama pretvaranja teksta u govor '
      'ili knjigu čitati zadanim glasom.';
  @override
  String get readAloudUseDefault => 'Koristi zadani glas';
  @override
  String get readAloudInstallVoice => 'Instaliraj glas';
  @override
  String get readAloudSample => 'Ovako čita ovaj glas.';
  @override
  String get readAloudChannel => 'Čitanje naglas';

  // Settings: preview mode.
  // Settings: editor formatting.
  @override
  String get linkTypeTitle => 'Format veze';
  @override
  String get linkTypeSubtitle => 'Što gumb veze upisuje u uređivač';
  @override
  String get linkTypeWikilink => 'Wikipoveza';
  @override
  String get linkTypeMarkdown => 'Markdown';
  @override
  String get linkUpdateTitle =>
      'Ažuriraj veze nakon preimenovanja ili premještanja';
  @override
  String get linkUpdateSubtitle =>
      'Što se događa s vezama na napomenu ili mapu koja je preimenovana ili '
      'premještena';
  @override
  String get linkUpdateAutomatic => 'Automatski';
  @override
  String get linkUpdateAsk => 'Pitaj svaki put';
  @override
  String get linkUpdateNever => 'Nikada';
  @override
  String get linkUpdateAskTitle => 'Ažurirati veze?';
  @override
  String linkUpdateAskBody(int notes) =>
      'Napomene koje upućuju na premješteno: $notes. Ažurirati njihove veze?';
  @override
  String get linkUpdateConfirm => 'Ažuriraj';
  @override
  String get linkUpdateKeep => 'Ostavi kako jest';
  @override
  String get newItemLocationTitle => 'Nove napomene i mape idu u';
  @override
  String get newItemLocationRoot => 'Korijen biblioteke';
  @override
  String get newItemLocationOpenNote => 'Direktorij otvorene napomene';
  @override
  String get indentWidthTitle => 'Širina uvlačenja';
  @override
  String get indentWidthSubtitle =>
      'Broj razmaka dodanih po razini uvlačenja u uređivaču';

  // Settings: language (T-L10N-04).
  @override
  String get languageTitle => 'Jezik';
  @override
  String get languageSubtitle => 'Jezik vlastitog teksta aplikacije';
  @override
  String get languageSystem => 'Sustav';
  @override
  String get weekStartTitle => 'Prvi dan u tjednu';
  @override
  String get weekStartSubtitle =>
      'Kojim danom kalendari počinju tjedan. Zadano sustavni; dan odabran '
      'ovdje vrijedi na svakom uređaju knjižnice.';
  @override
  String get weekStartSystem => 'Sustav';

  // List note kind (T-TK-02).
  @override
  String get listAddHint => 'Dodaj stavku';
  @override
  String get listAddTooltip => 'Dodaj stavku';
  @override
  String get listEmpty => 'Još nema stavaka';
  @override
  String get listDragHandleLabel => 'Promijeni redoslijed stavke';
  @override
  String get shoppingListName => 'Popis za kupnju';
  @override
  String get checklistName => 'Kontrolni popis';
  @override
  String get shoppingQuantityLabel => 'Količina';

  // Audio note kind (issue #56).
  @override
  String get audioEmpty => 'Još nema snimaka';
  @override
  String get audioRecord => 'Snimi';
  @override
  String get audioStop => 'Zaustavi';
  @override
  String get audioPlay => 'Reproduciraj';
  @override
  String get audioDelete => 'Obriši snimku';
  @override
  String get audioImport => 'Uvezi audiodatoteku';
  @override
  String get audioRecording => 'Snimanje…';
  @override
  String get audioPermissionDenied =>
      'Dopuštenje za mikrofon je odbijeno — potrebno je za snimanje.';
  @override
  String get newAudioNoteTitle => 'Nova glasovna napomena';
  @override
  String get newAudioNoteDefault => 'Moja snimka';
  @override
  String get showAudioTooltip => 'Prikaži snimke';
  @override
  String get audioMessageHint => 'Napiši napomenu…';
  @override
  String get audioSend => 'Pošalji';
  @override
  String get audioRename => 'Preimenuj snimku';
  @override
  String get audioDescriptionHint => 'Opiši ovu snimku…';
  @override
  String get audioEditDescription => 'Uredi opis';
  @override
  String get audioCopyDescription => 'Kopiraj opis';
  @override
  String get audioDescriptionCopied => 'Opis kopiran';
  @override
  String get audioDeleteNote => 'Obriši napomenu';
  @override
  String get audioEditNote => 'Uredi napomenu';
  @override
  String get audioPause => 'Pauza';
  @override
  String get audioSpeed => 'Brzina reprodukcije';
  @override
  String get audioEditTitle => 'Uredi naslov';
  @override
  String get audioTitleHint => 'Naslov ove snimke…';
  @override
  String audioUntitled(int n) => 'Snimka $n';
  @override
  String get audioMoreActions => 'Više radnji';
  @override
  String get audioDiscardRecording => 'Odbaci snimku';
  @override
  String get audioPauseRecording => 'Pauziraj snimanje';
  @override
  String get audioResumeRecording => 'Nastavi snimanje';
  @override
  String get audioRecordingPaused => 'Pauzirano';
  @override
  String get audioSavingRecording => 'Spremanje…';

  @override
  String get audioSlideUpToLock => 'Povucite prema gore za zaključavanje';
  @override
  String get audioPlayFailed => 'Audio se nije mogao pustiti';

  // Launcher quick actions (T-SC-02), in the order they are published.
  @override
  String get shortcutQuickNote => 'Brza napomena';
  @override
  String get trayOpen => 'Otvori Niman';
  @override
  String get trayQuit => 'Izađi';
  @override
  String get closeToTrayTitle => 'Zatvori u traku obavijesti';
  @override
  String get closeToTraySubtitle =>
      '× prozora skriva Niman i ostavlja ga pokrenutim, pa podsjetnici još '
      'dolaze. Izlazi se iz izbornika ikone.';
  @override
  String get shortcutNewTodo => 'Nova zadaća';
  @override
  String get shortcutNewNote => 'Nova napomena';
  @override
  String get shortcutNewList => 'Novi popis';
  @override
  String get shortcutNewAudio => 'Nova glasovna napomena';
  @override
  String get shortcutToggleSidebar => 'Prikaži ili sakrij filter';
  @override
  String get shortcutCloseTab => 'Zatvori trenutačnu bilješku';
  @override
  String get shortcutReopenTab => 'Ponovno otvori zatvorenu karticu';
  @override
  String get shortcutNextTab => 'Sljedeća otvorena bilješka';
  @override
  String get shortcutPreviousTab => 'Prethodna otvorena bilješka';
  @override
  String get shortcutNoteBack => 'Natrag';
  @override
  String get shortcutNoteForward => 'Naprijed';
  @override
  String get shortcutEditorSection => 'U uređivaču';
  @override
  String get shortcutFormatSection => 'Oblikovanje';
  @override
  String get shortcutCursorSection => 'Kursor i odabir';
  @override
  String get cursorWordLeft => 'Riječ ulijevo';
  @override
  String get cursorWordRight => 'Riječ udesno';
  @override
  String get cursorRowStart => 'Početak prikazanog retka';
  @override
  String get cursorRowEnd => 'Kraj prikazanog retka';
  @override
  String get cursorLineStart => 'Početak retka';
  @override
  String get cursorLineEnd => 'Kraj retka';
  @override
  String get cursorNoteStart => 'Početak bilješke';
  @override
  String get cursorNoteEnd => 'Kraj bilješke';
  @override
  String get cursorParagraphUp => 'Prethodni odlomak';
  @override
  String get cursorParagraphDown => 'Sljedeći odlomak';
  @override
  String get cursorPageUp => 'Stranica gore';
  @override
  String get cursorPageDown => 'Stranica dolje';
  @override
  String get cursorDeleteWordBefore => 'Izbriši riječ prije';
  @override
  String get cursorDeleteWordAfter => 'Izbriši riječ poslije';
  @override
  String get cursorDeleteToLineStart => 'Izbriši do početka retka';
  @override
  String get cursorDeleteToLineEnd => 'Izbriši do kraja retka';
  @override
  String cursorSelect(String what) => 'Odaberi: $what';
  @override
  String get shortcutFind => 'Traži';
  @override
  String get shortcutReplace => 'Traži i zamijeni';
  @override
  String get shortcutSavingNote =>
      'Promjene se automatski spremaju, pa ne postoji prečac za spremanje.';

  // Editor status bar.
  @override
  String get noteStatusLoading => 'Učitavanje…';
  @override
  String get noteStatusSaving => 'Spremanje…';
  @override
  String get noteStatusUnsaved => 'Nespremljeno';
  @override
  String get noteStatusSaved => 'Spremljeno';
  @override
  String get noteStatusError => 'Greška';
  @override
  String get noteStatusSaveFailed => 'Nije spremljeno · pokušaj ponovno';
  @override
  String get noteSaveFailedSnack =>
      'Bilješka se nije mogla spremiti. Niman će pokušati ponovno.';
  @override
  String get noteStatusGone => 'Nema na disku · spremi ponovo';
  @override
  String get noteGoneSnack =>
      'Ove bilješke više nema na disku. Njezin tekst ostaje ovdje — '
      'dodirnite status da je ponovo spremite.';
  @override
  String noteHeldSaveFailed(String name) =>
      'Nije moguće spremiti „$name”. Njezin tekst ostaje u memoriji.';
  @override
  String get noteChangedOnDisk =>
      'Drugi program promijenio je ovu bilješku. Ta je verzija sačuvana u '
      'povijesti.';
  @override
  String get noteNotText =>
      'Ova datoteka nije tekstualna bilješka, pa je '
      'Niman ne može prikazati ovdje.';
  @override
  String get noteReadAsWindows1252 =>
      'Ova datoteka nije u UTF-8, pa je pročitana kao Windows-1252. Pri '
      'spremanju bit će zapisana u UTF-8.';
  @override
  String get noteLoadFailed => 'Ova se bilješka nije mogla otvoriti.';
  @override
  String get noteLoadMissing => 'Datoteke ove bilješke više nema na disku.';
  @override
  String get noteLoadDenied => 'Niman nema dopuštenje za čitanje ove bilješke.';
  @override
  String get noteLoadLocked =>
      'Drugi program koristi ovu bilješku. Pokušajte ponovno za trenutak.';
  @override
  String wordCount(int count) =>
      count % 10 == 1 && count % 100 != 11 ? '$count riječ' : '$count riječi';
  @override
  String wordGoalTooltip(int count, int goal) => 'Cilj riječi: $count / $goal';
  @override
  String get outlineTooltip => 'Struktura';
  @override
  String get outlineNoHeadings => 'Nema naslova';
  @override
  String get outlineNoTitle => '(bez naslova)';

  // Editor toolbar: one name per button.
  @override
  String get toolbarBold => 'Podebljano';
  @override
  String get toolbarItalic => 'Kurziv';
  @override
  String get toolbarStrikethrough => 'Prekrižano';

  @override
  String get toolbarHighlight => 'Istaknuto';
  @override
  String get toolbarSuperscript => 'Gornji indeks';
  @override
  String get toolbarUnderline => 'Podvučeno';
  @override
  String get toolbarLink => 'Veza';
  @override
  String get toolbarCode => 'Kodni blok';
  @override
  String get toolbarImage => 'Umetni sliku';
  @override
  String get toolbarTable => 'Tablica';

  @override
  String get toolbarColumns => 'Stupci';

  @override
  String get columnsLeft => 'Lijevi stupac';

  @override
  String get columnsRight => 'Desni stupac';
  @override
  String get tableRow => 'Redak';
  @override
  String get tableColumn => 'Stupac';
  @override
  String get tableAddRowAbove => 'Umetni redak iznad';
  @override
  String get tableAddRowBelow => 'Umetni redak ispod';
  @override
  String get tableMoveRowUp => 'Pomakni redak gore';
  @override
  String get tableMoveRowDown => 'Pomakni redak dolje';
  @override
  String get tableDuplicateRow => 'Dupliciraj redak';
  @override
  String get tableDeleteRow => 'Izbriši redak';
  @override
  String get tableAddColumnLeft => 'Umetni stupac lijevo';
  @override
  String get tableAddColumnRight => 'Umetni stupac desno';
  @override
  String get tableMoveColumnLeft => 'Pomakni stupac lijevo';
  @override
  String get tableMoveColumnRight => 'Pomakni stupac desno';
  @override
  String get tableAlignLeft => 'Poravnaj lijevo';
  @override
  String get tableAlignCenter => 'Centriraj';
  @override
  String get tableAlignRight => 'Poravnaj desno';
  @override
  String get tableDuplicateColumn => 'Dupliciraj stupac';
  @override
  String get tableDeleteColumn => 'Izbriši stupac';
  @override
  String get tableSortAscending => 'Poredaj po stupcu (A → Ž)';
  @override
  String get tableSortDescending => 'Poredaj po stupcu (Ž → A)';
  @override
  String get tableAddRow => 'Dodaj redak';
  @override
  String get tableAddColumn => 'Dodaj stupac';
  @override
  String get cheatsheetTitle => 'Podsjetnik za Markdown';
  @override
  String get cheatsheetCopy => 'Kopiraj';
  @override
  String get cheatsheetCopied => 'Kopirano';
  @override
  String get copyCode => 'Kopiraj kôd';
  @override
  String get codeCopied => 'Kôd kopiran';
  @override
  String get cheatsheetInsert => 'Umetni u bilješku';
  @override
  String get cheatHeadings => 'Naslovi';
  @override
  String get cheatEmphasis => 'Podebljano, kurziv, precrtano';
  @override
  String get cheatHtmlFormats => 'Podcrtano, eksponent, indeks';
  @override
  String get cheatLists => 'Popisi';
  @override
  String get cheatChecklists => 'Kontrolni popisi';
  @override
  String get cheatQuotes => 'Citati';

  @override
  String get cheatCallouts => 'Istaknuti blokovi';
  @override
  String get cheatLinks => 'Poveznice';
  @override
  String get cheatWikilinks => 'Poveznice na bilješke';
  @override
  String get cheatEmbeds => 'Slike i ugradnje';
  @override
  String get cheatTags => 'Oznake';
  @override
  String get cheatInlineCode => 'Kôd u rečenici';
  @override
  String get cheatCodeBlocks => 'Blokovi kôda';
  @override
  String get cheatMath => 'Matematika';
  @override
  String get cheatTables => 'Tablice';

  @override
  String get cheatColumns => 'Stupci';
  @override
  String get cheatFootnotes => 'Fusnote';
  @override
  String get cheatRule => 'Vodoravna crta';
  @override
  String get cheatFrontmatter => 'Frontmatter';
  @override
  String get cheatEpubMetadata => 'EPUB metapodaci';
  @override
  String get cheatTemplates => 'Rezervirana mjesta predložaka';
  @override
  String get menuAddLink => 'Dodaj poveznicu';
  @override
  String get menuAddExternalLink => 'Dodaj vanjsku poveznicu';
  @override
  String get menuOpenLink => 'Otvori poveznicu';
  @override
  String get menuCopyLink => 'Kopiraj poveznicu';
  @override
  String get menuFormat => 'Oblik';
  @override
  String get menuParagraph => 'Odlomak';
  @override
  String get menuInsert => 'Umetni';
  @override
  String get menuBody => 'Obični tekst';
  @override
  String get formatSubscript => 'Indeks';
  @override
  String get formatInlineCode => 'Kôd';
  @override
  String get insertFootnote => 'Fusnota';
  @override
  String get insertCallout => 'Istaknuti blok';
  @override
  String get insertRule => 'Vodoravna crta';
  @override
  String get insertCodeBlock => 'Blok kôda';
  @override
  String get insertMathBlock => 'Matematički blok';
  @override
  String get menuHeadingWord => 'Naslov';
  @override
  String get toolbarHeading => 'Naslov';
  @override
  String get toolbarList => 'Popis';
  @override
  String get toolbarOrderedList => 'Brojčani popis';
  @override
  String get toolbarChecklist => 'Kontrolni popis';
  @override
  String get toolbarQuote => 'Citat';
  @override
  String get toolbarIndent => 'Uvlačenje';
  @override
  String get toolbarOutdent => 'Ukloni uvlačenje';

  // Editor tools (#136): the Tools button, the sheet it opens, and
  // the list count that is the first tool in it.
  @override
  String get toolbarTools => 'Alati';
  @override
  String get formatPanelOpen => 'Ploča za oblikovanje';
  @override
  String get toolbarInlineMath => 'Formula u retku';
  @override
  String get toolbarEmbedNote => 'Ugradi bilješku';
  @override
  String get formatPanelBack => 'Natrag na tipkovnicu';
  @override
  String get formatPanelBody => 'Tekst';
  @override
  String get formatPanelImage => 'Slika';
  @override
  String get formatPanelNoImage =>
      'Izvan knjižnice nema mjesta na koje bi se slika kopirala';
  @override
  String get editorToolsTitle => 'Alati uređivača';
  @override
  String get toolCountListTitle => 'Prebroji popis';
  @override
  String get toolCountListSubtitle =>
      'Zbraja ono što retci navode, kao popis s kvačicama';
  @override
  String get toolCountListNeedsList => 'Ova bilješka nema popis za brojanje';
  @override
  String get tallySourceLabel => 'Popis';
  @override
  String get tallyCutLabel => 'Čitaj svaki redak kao';
  @override
  String get tallyCutDash => 'Ime - vrijednosti';
  @override
  String get tallyCutColon => 'Ime: vrijednosti';
  @override
  String get tallyCutCommas => 'Vrijednosti odvojene zarezom';
  @override
  String get tallyCutWhole => 'Cijeli redak kao jedna vrijednost';
  @override
  String get tallySortLabel => 'Redoslijed';
  @override
  String get tallySortCount => 'Najviše prvo';
  @override
  String get tallySortAlphabetical => 'Abecedno';
  @override
  String get tallySortFirstSeen => 'Kako su navedeni';
  @override
  String get tallyInsert => 'Umetni';
  @override
  String get tallyUpdate => 'Ažuriraj';
  @override
  String get tallyNothingToCount => 'Ovdje nema što brojati';
  @override
  String get headingDialogTitle => 'Razina naslova';

  // Toolbar settings (T-TB-05).
  @override
  String get toolbarSettingsTitle => 'Traka alata uređivača';
  @override
  String get toolbarSettingsHint =>
      'Povuci da promijeniš redoslijed; oko prikazuje ili sakriva gumb.';
  @override
  String get toolbarShowButton => 'Prikaži';
  @override
  String get toolbarHideButton => 'Sakrij';
  @override
  String get toolbarResetOrder => 'Vrati podrazumijevano';

  // Preview switch (phone mode).
  @override
  String get showPreviewTooltip => 'Prikaži pregled';
  @override
  String get showEditorTooltip => 'Prikaži uređivač';
  @override
  String get noteModeEdit => 'Uređivanje';
  @override
  String get noteModeRead => 'Čitanje';
  // Raw-HTML table fallback.

  // Search (T-M3-05).
  @override
  String get searchHint => 'Traži po napomenama';
  @override
  String get searchModeWords => 'Riječi';
  @override
  String get searchModeContains => 'Sadrži';
  @override
  String get searchEmptyHint =>
      'Upišite za pretraživanje knjižnice. Dodajte filtre, npr. #oznaka, '
      'in:mapa ili status:draft; gumb ? prikazuje sintaksu';
  @override
  String get searchTooShortHint => 'Upiši najmanje 2 znaka';
  @override
  String get searchBooksTitle => 'Pretraži PDF-ove i knjige';
  @override
  String get searchBooksSubtitle =>
      'U pozadini čita tekst PDF-ova i EPUB-ova iz biblioteke kako bi '
      'ga pretraga mogla pronaći. Traje od nekoliko minuta do '
      'nekoliko sati, a riječi se čuvaju u datoteci samo na ovom '
      'uređaju.';
  @override
  String searchBooksProgress(int done, int total) =>
      'Pročitane knjige: $done / $total';
  @override
  String searchBooksUnreadable(int count) => 'Nije moguće pročitati: $count';
  @override
  String get searchBooksNone => 'U biblioteci nema PDF-ova ni EPUB-ova';
  @override
  String get searchNoMatches => 'Nema rezultata';
  @override
  String get searchLoadMore => 'Prikaži više';
  @override
  String get searchFiltersTooltip => 'Filtri';
  @override
  String get searchFilterTag => 'Oznaka';
  @override
  String get searchFilterFolder => 'Mapa';
  @override
  String get searchFilterModifiedSince => 'Promijenjeno od';
  @override
  String get searchFilterModifiedBefore => 'Promijenjeno prije';
  @override
  String get searchFilterCreatedSince => 'Stvoreno od';
  @override
  String get searchFilterCreatedBefore => 'Stvoreno prije';
  @override
  String get searchFilterHasLinks => 'Ima poveznice';
  @override
  String get searchFilterHasTasks => 'Ima otvorene zadatke';
  @override
  String get searchFilterType => 'Vrsta bilješke';
  @override
  String get searchFilterLinksTo => 'Povezuje na';
  @override
  String get searchOrderRelevance => 'Relevantnost';
  @override
  String get searchHelpTitle => 'Sintaksa pretraživanja';
  @override
  String get searchHelpWords => 'Obje riječi; zadnja i kao početak riječi';
  @override
  String get searchHelpPhrase => 'Točna fraza';
  @override
  String get searchHelpNot => 'Bez riječi';
  @override
  String get searchHelpOr => 'Jedno ili drugo (OR velikim slovima)';
  @override
  String get searchHelpTag => 'Ima oznaku';
  @override
  String get searchHelpField => 'Polje frontmatter (vrijedi i status = draft)';
  @override
  String get searchHelpFolder => 'Unutar mape';
  @override
  String get searchHelpDates =>
      'Promijenjeno ili stvoreno: godina, mjesec ili dan, uz > < >= <=';
  @override
  String get searchHelpCompare =>
      'bilješke prema broju ili datumu u svojstvu, i 18..30';
  @override
  String get searchHelpSort =>
      'redoslijedom svojstva; s minusom najprije najveće';
  @override
  String get searchHelpLinks => 'Ima poveznicu na drugu bilješku';
  @override
  String get searchHelpType => 'Bilješke te vrste';
  @override
  String get searchHelpLinksTo => 'Bilješke koje povezuju na bilješku';
  @override
  String get searchHelpNotes =>
      'OR spaja dvije riječi ili dva filtra; između riječi i filtra to je samo '
      'riječ OR.';
  @override
  String get searchInFolderAction => 'Traži u ovoj mapi';
  @override
  String get searchRecentTitle => 'Nedavna pretraživanja';
  @override
  String get searchSavedTitle => 'Spremljena pretraživanja';
  @override
  String get searchRemoveRecent => 'Ukloni iz nedavnih pretraživanja';
  @override
  String get searchSaveQuery => 'Spremi ovo pretraživanje';
  @override
  String get searchUnsaveQuery => 'Ukloni iz spremljenih pretraživanja';
  @override
  String get searchSavedMoveToTop => 'Premjesti na vrh';
  @override
  String get searchStop => 'Zaustavi';
  @override
  String searchScanning(int scanned, int total) =>
      'Pretraživanje… $scanned od $total bilješki';
  @override
  String searchShowingFirst(int shown, int total) => 'Prvih $shown od $total';
  @override
  String searchTasksAndEvents(int count) => 'Zadaci i događaji · $count';
  @override
  String searchInBooks(int count) => 'U knjigama · $count';
  @override
  String searchBookPage(String page) => 'Stranica $page';
  @override
  String searchNotes(int count) => 'Bilješke · $count';
  @override
  String searchMatches(int count) => 'Podudaranja: $count';
  @override
  String searchMatchesAtLeast(int count) => 'Podudaranja: $count+';
  @override
  String get searchMatchesFurther => 'Podudaranja dalje';
  @override
  String get searchLookingInIndex => 'Pretraživanje riječi u indeksu…';
  @override
  String get searchInsideWords =>
      'Nema cijelih riječi — prikazana su podudaranja unutar riječi';
  @override
  String get searchNoWholeWords => 'Nema cijelih riječi';
  @override
  String get searchInsideWordsScan => 'Traži unutar riječi (čita sve bilješke)';
  @override
  String searchDidYouMean(String text) => 'Jeste li mislili $text?';
  @override
  String searchGoal(String scope) => 'Cilj: $scope';

  // Replace (T-M3-10).
  @override
  String get replaceTooltip => 'Zamijeni…';
  @override
  String get replaceInNoteAction => 'Zamijeni u ovoj napomeni…';
  @override
  String get replaceInThisNote => 'Zamijeni u ovoj napomeni';
  @override
  String get replaceWithLabel => 'Zamijeni s';
  @override
  String get replaceCaseSensitive => 'Razlikuj velika i mala slova';
  @override
  String get replaceWholeWordsHint =>
      'zamjenjuju se samo točni rezultati cijelih riječi';
  @override
  String get replaceConfirm => 'Zamijeni';
  @override
  String get replaceCancel => 'Zatvori';
  @override
  String get replaceUnavailable => 'Zamjena trenutno nije dostupna';

  // Replace in Contains mode and with a regular expression (#1463).
  @override
  String get replaceContainsHint =>
      'zamjenjuje se svako pojavljivanje teksta, i unutar riječi';
  @override
  String get replaceRegexHint =>
      r'izraz se čita redak po redak; $1 umeće grupu';
  @override
  String replaceRegexInvalid(String message) => 'Nevažeći izraz: $message';

  @override
  String get replaceRegexEmpty =>
      'Izraz se može poklapati s praznim tekstom i zamjenjivao bi posvuda: '
      'neka se poklapa s nekim tekstom';
  @override
  String replaceScopeCapped(int count) =>
      'u prvih $count pronađenih bilješki: pregled staje ondje, zamjena '
      'obuhvaća svaku bilješku';
  // Editor find & replace.
  @override
  String get findInNoteTooltip => 'Traži po napomeni';
  @override
  String get editorFindHint => 'Traži';
  @override
  String get editorReplaceHint => 'Zamijeni';
  @override
  String get editorFindCaseTooltip => 'Razlikuj velika i mala slova';
  @override
  String get editorFindWholeWordTooltip => 'Cijele riječi';
  @override
  String get editorFindRegexTooltip => 'Regularni izraz';
  @override
  String get editorFindInSelectionTooltip => 'U odabiru';
  @override
  String get editorFindPreserveCaseTooltip => 'Sačuvaj velika i mala slova';
  @override
  String get editorFindInvalidPattern => 'Neispravan uzorak';
  @override
  String get editorFindPreviousTooltip => 'Prethodni rezultat';
  @override
  String get editorFindNextTooltip => 'Sljedeći rezultat';
  @override
  String get editorFindCloseTooltip => 'Zatvori pretragu';
  @override
  String get readerFindListTooltip => 'Sva podudaranja';
  @override
  String get readerContentsFilter => 'Filtriraj naslove';
  @override
  String get editorFindReplaceModeTooltip => 'Način zamjene';
  @override
  String get editorReplaceOneTooltip => 'Zamijeni ovaj rezultat';
  @override
  String get editorReplaceAllTooltip => 'Zamijeni sve rezultate';

  // Tags (T-M3-06).
  @override
  String get openTagsTooltip => 'Oznake';
  @override
  String get tagsTitle => 'Oznake';
  @override
  String get tagsEmpty =>
      'Još nema oznake — dodaj #oznaku ili oznake u frontmatter';
  @override
  String get tagsBackTooltip => 'Natrag na pretragu';
  @override
  String get tagsNotesEmpty => 'Nema napomene s ovom oznakom';
  @override
  String tagsNotesCapped(int limit) =>
      'Prikazuju se samo prve $limit — pretraži oznaku za ograničenje';

  // Renaming and merging a tag (#1459).
  @override
  String get tagRenameTitle => 'Preimenuj oznaku';
  @override
  String get tagRenameField => 'Novo ime';
  @override
  String tagRenameCount(int notes) => 'Bit će prepisano bilješki: $notes';
  @override
  String tagRenameMerge(String tag) =>
      '#$tag već postoji: obje oznake bit će spojene';
  @override
  String get tagRenameMergeAction => 'Spoji';
  @override
  String get tagRenameInvalid =>
      'Oznaka se sastoji od slova, znamenki, _ i -, s / između dijelova';
  @override
  String tagRenameDone(String tag, int notes) =>
      'Preimenovano u #$tag u bilješkama: $notes';
  @override
  String tagRenameFailed(int failed) => ' (nije bilo moguće zapisati: $failed)';

  // Following a renamed heading in the links to it (#1460).
  @override
  String headingLinksOffer(String from, String to, int notes) =>
      'Naslov "$from" sada je "$to": ažurirati poveznice u bilješkama: $notes?';
  @override
  String headingLinksOfferMany(int headings, int notes) =>
      'Preimenovani naslovi ($headings): ažurirati poveznice u bilješkama: '
      '$notes?';
  @override
  String get headingLinksUpdate => 'Ažuriraj poveznice';
  @override
  String headingLinksDone(int notes) =>
      'Poveznice ažurirane u bilješkama: $notes';

  // Unlinked mentions of a note (#1461).
  @override
  String get unlinkedMentionsTitle => 'Spominjanja bez poveznice';
  @override
  String get unlinkedMentionsEmpty =>
      'Nijedna druga bilješka ne spominje ovu bez poveznice';
  @override
  String get unlinkedMentionsLink => 'Poveži';

  // Link navigation (T-M3-07).
  @override
  String get unresolvedLinkTitle => 'Veza nije pronađena';
  @override
  String get headingNotFoundTitle => 'Naslov nije pronađen';
  @override
  String get blockNotFoundTitle => 'Blok nije pronađen';
  @override
  String get ambiguousLinkTitle => 'Više napomena odgovara';
  @override
  String get linksToNoteTitle => 'Poveznice na ovu napomenu';
  @override
  String get linksToNoteEmpty => 'Nijedna napomena još ne vodi ovamo';
  @override
  String get linksToNoteEmbed => 'ugrađena';
  @override
  String get linksToNoteFurther => 'Spomenuto dalje dolje';
  @override
  String linksUpdating(int done, int total) =>
      'Ažuriranje veza: $done od $total';
  @override
  String get openLinkFailed => 'Veza se nije mogla otvoriti';

  // Dead-link note creation (issue #78).
  @override
  String get missingNoteDialogTitle => 'Napomena ne postoji';
  @override
  String missingNoteDialogBody(String path) => 'Kreirati „$path“?';

  // Task lists (T-TD-04).
  @override
  String get todoDone => 'Završene';

  // Filter row + sheet (T-TDM-03).
  @override
  String get todoAllDates => 'Svi datumi';
  @override
  String get todoFilter => 'Filtriraj';
  @override
  String get todoNoTokens => 'Nema tokena na ovom popisu';
  @override
  String get todoEmptyOpen => 'Još nema otvorenih zadaća';
  @override
  String get todoEmptyFiltered => 'Nema zadaća koje odgovaraju';
  @override
  String get todoTitle => 'Zadaci';
  @override
  String get todoAddTooltip => 'Dodaj zadaću';

  // The todo.txt format help (T-TD-08).
  @override
  String get todoHelpTitle => 'todo.txt format';
  @override
  String get todoHelpTooltip => 'Informacije o formatu';
  @override
  String get todoHelpIntro =>
      'Tvoji zadaci su obična tekstualna datoteka, jedan zadatak po retku. '
      'Niman piše sintaksu za tebe, ali ništa ne sakriva: možeš uređivati '
      'datoteku u bilo kojem uređivaču i Niman će je ponovno pročitati.';
  @override
  String get todoHelpFilesTitle => 'Dvije datoteke';
  @override
  String get todoHelpFilesBody =>
      'Otvoreni zadaci žive u todo.txt-u na korijenu biblioteke. Završiš '
      'li jedan, redak se premješta u done.txt, tako da todo.txt ostane '
      'kratak. Završeni redak koji ponovno dođe u todo.txt, Niman arhivira '
      'sljedećem čitanju datoteka.';
  @override
  String get todoHelpLineTitle => 'Anatomija retka';
  @override
  String get todoHelpLineBody =>
      'Sve što je prije opisa je opcionalno i mora doći u ovom '
      'redoslijedu:';
  @override
  String get todoHelpDoneBody =>
      'Označava zadatak kao završen. Niman ga dodaje kada označiš okviricu.';
  @override
  String get todoHelpPriority => '(A) do (Z)';
  @override
  String get todoHelpPriorityBody =>
      'Prioritet. A je najviši. Prikazuje se kao grb u popisu.';
  @override
  String get todoHelpDatesBody =>
      'Rok, a zatim datum izrade. Sa jednim datumom, to je datum izrade, '
      'osim ako redak ne počinje s x.';
  @override
  String get todoHelpTokensTitle => 'Projekti, konteksti i oznake';
  @override
  String get todoHelpTokensBody =>
      'Bilo koja riječ u opisu s bilo kojim od ovih prefikxa postaje '
      'filtrirajuća oznaka. Ništa nije unaprijed definirano: token postoji '
      'dok ga pišeš.';
  @override
  String get todoHelpProjectBody =>
      'Komu projektu zadatak pripada, npr. +kuchinja ili +posao.';
  @override
  String get todoHelpContextBody =>
      'Gdje ga radiš ili kako, npr. @kod kuće ili @susretanja.';
  @override
  String get todoHelpHashtagBody =>
      'Slobodna oznaka za ono što prve dvije ne pokrivaju.';
  @override
  String get todoHelpTagsTitle => 'Datumi i podsjetnici';
  @override
  String get todoHelpTagsBody =>
      'Ove su ključ:vrijednost oznake. Niman ih piše iz dijaloga zadatka i '
      'čita ih bilo gdje se pojave na retku.';
  @override
  String get todoHelpDueBody => 'Rok. Upravlja bojom grba i filterima datuma.';
  @override
  String get todoHelpRemBody =>
      'Kada bi se trebalo poslati obavještenje, u tvojoj vremenskoj zoni. '
      'Okida se kada je zaslon ugašen i aplikacija zatvorena.';
  @override
  String get todoHelpRemDesktop =>
      'Na računaru Niman mora raditi kada dođe vrijeme: podsjetnik se '
      'prikazuje dok je aplikacija otvorena, a ništa se ne okida kada je '
      'zatvorena.';
  @override
  String get todoHelpOtherBody =>
      'Čuva se točno kao što je napisano, tako da oznake drugih todo.txt '
      'aplikacija prežive putovanje. Niman ih ne koristi, rec: included: '
      'ponavljajući se zadatak se još ne ponavlja.';
  @override
  String get todoHelpEditTitle => 'Uređivanje izvan Nimana';
  @override
  String get todoHelpEditBody =>
      'Zadatak koji ne diraš ponovno se piše bajt po bajt, uključujući '
      'čudne razmake. Uređivanjem retka, Niman ponovno piše samo taj redak u '
      'njegovu kanonskom obliku i ostavlja ostatak datoteke netaknutim.';

  // Task dialog (T-TD-06).
  @override
  String get todoAddTitle => 'Dodaj zadaću';
  @override
  String get todoEditTitle => 'Uredi zadatak';
  @override
  String get todoDescriptionHint => 'Opis';
  @override
  String get todoCancel => 'Odustani';
  @override
  String get todoSave => 'Spremi';
  @override
  String get todoEditAction => 'Uredi';
  @override
  String get todoDeleteAction => 'Obriši';
  @override
  String get todoSetDue => 'Postavi rok';
  @override
  String get todoDueTomorrow => 'Sutra';
  @override
  String get todoDueNextWeek => 'Za tjedan dana';
  @override
  String get todoPickDate => 'Odaberi datum…';
  @override
  String get todoQuickAddHint => 'Dodaj zadatak — +projekt @kontekst due:';

  // Task filters (T-TD-05).
  @override
  String get todoDueOverdue => 'Isteklo';
  @override
  String get todoDueToday => 'Danas';
  @override
  String get todoDueNext7 => 'Sljedećih 7 dana';
  @override
  String get todoDueNoDate => 'Bez datuma';
  @override
  String get todoSectionLater => 'Kasnije';
  @override
  String todoSectionPriority(String letter) => 'Prioritet $letter';
  @override
  String get todoSectionNoPriority => 'Bez prioriteta';
  @override
  String get todoClearFilters => 'Očisti';
  @override
  String todoFilteredCount(int shown, int total) => '$shown od $total';
  @override
  String todoFilterActive(int count) => 'Filtriraj · $count';
  @override
  String todoDoneOn(String date) => 'Završeno $date';
  @override
  String get todoRowDue => 'Rok';
  @override
  String get todoRowDueToday => 'Rok danas';
  @override
  String get todoSortTooltip => 'Sortiraj';
  @override
  String get todoSortDue => 'Datum roka';
  @override
  String get todoSortPriority => 'Prioritet';
  @override
  String get todoSortCreation => 'Datum izrade';

  // Task dialog pickers (T-TD-06).
  @override
  String get todoNoPriorityShort => 'Nema';
  @override
  String get todoMorePriorities => 'Više…';
  @override
  String get todoPriorityTitle => 'Prioritet';
  @override
  String get todoNoDueDate => 'Bez roka';
  @override
  String get todoNoReminder => 'Bez podsjetnika';
  @override
  String get todoAddProject => '+ Projekt';
  @override
  String get todoAddContext => '@ Kontekst';
  @override
  String get todoAddHashtag => '# Oznaka';
  @override
  String get todoColumnProjects => 'Projekti';
  @override
  String get todoColumnContexts => 'Konteksti';
  @override
  String get todoColumnTags => 'Oznake';

  // Task reminders (T-TD-07).
  @override
  String get todoReminderChannel => 'Podsjetnici za zadatke';
  @override
  String get todoReminderChannelDescription =>
      'Zakazane obavještenja za zadatke s podsjetničkim vremenom.';
  @override
  String get todoReminderBody => 'Podsjetnik za zadatak';
  @override
  String get todoReminderFallbackTitle => 'Podsjetnik za zadatak';
  @override
  String get todoReminderBlocked =>
      'Obavještenja su isključena, tako da se podsjetnici neće prikazati.';
  @override
  String get todoReminderBattery =>
      'Optimizacija baterije je aktivna za Niman. Sustav može obustaviti '
      'aplikaciju i izgubiti čekajuće podsjetnike.';
  @override
  String get todoReminderInexact =>
      'Ovaj uređaj ne podržava točne alarme, pa podsjetnik može doći '
      'nekoliko minuta kasnije kada je zaslon ugašen.';
  @override
  String get reminderShowTokensTitle => 'Oznake u obavještenjima podsjetnika';
  @override
  String get reminderShowTokensSubtitle =>
      'Zadržava +projekt, @kontekst i #oznaku u obavijesti. Ako je '
      'isključeno, samo tekst zadatka.';
  @override
  String get todoReminderFixAction => 'Otvori postavke';
  @override
  String get todoReminderDismissAction => 'Odbaci';
  @override
  String get todoReminderDue => 'Rok';

  // Actions and buttons shared by the dialogs (T-L10N-06).
  @override
  String get actionOk => 'U redu';
  @override
  String get actionCancel => 'Odustani';
  @override
  String get actionDownload => 'Preuzmi';
  @override
  String get actionCreate => 'Kreiraj';
  @override
  String get actionNew => 'Novo';
  @override
  String get actionSave => 'Spremi';
  @override
  String get actionClear => 'Očisti';
  @override
  String get actionChoose => 'Odaberi';
  @override
  String get actionDelete => 'Obriši';
  @override
  String get actionRename => 'Preimenuj';
  @override
  String get renameNameInvalid =>
      'Naziv sadrži znak koji datotečni sustav odbija.';
  @override
  String renameNameTaken(String name) => 'Ova mapa već sadrži „$name”.';
  @override
  String get actionMove => 'Premjesti';
  @override
  String get actionDuplicate => 'Dupliciraj';
  @override
  String get saveAndClose => 'Spremi i zatvori';
  @override
  String get closeUnsavedTitle => 'Nespremljene promjene';
  @override
  String closeUnsavedBody(List<String> names) {
    if (names.length == 1) {
      return '„${names.first}” ima nespremljene promjene. '
          'Spremiti ih prije zatvaranja?';
    }
    return '${names.length} napomena ima nespremljene promjene. '
        'Spremiti ih prije zatvaranja?';
  }

  @override
  String get closeSaveFailed =>
      'Spremanje nije uspjelo; napomena ostaje otvorena.';
  @override
  String get actionRestore => 'Vrati';
  @override
  String get actionEmpty => 'Isprazni';

  // The shell: app bar, tabs and tree actions.
  @override
  String get hideSidebarTooltip => 'Sakrij bočni panel';
  @override
  String get showSidebarTooltip => 'Prikaži bočni panel';
  @override
  String get windowMinimizeTooltip => 'Minimiziraj';
  @override
  String get windowMaximizeTooltip => 'Maksimiziraj';
  @override
  String get windowRestoreTooltip => 'Vrati';
  @override
  String get windowCloseTooltip => 'Zatvori';
  @override
  String get tabFiles => 'Bilješke';
  @override
  String get tabSearch => 'Pretraga';
  @override
  String get tabSettings => 'Postavke';
  @override
  String get quickNoteTitle => 'Brza napomena';
  @override
  String get treeEmpty => 'Još nema napomena';
  @override
  String get railHidePlace => 'Sakrij iz trake';
  @override
  String get emptyLibraryTitle => 'Ovdje još nema ničega';
  @override
  String get emptyLibraryBody =>
      'Svaka napomena je Markdown datoteka u mapi koju ste odabrali.';
  @override
  String get emptyLibraryWrite => 'Napiši prvu napomenu';
  @override
  String get emptyLibraryWriteHint => 'Daj joj ime i počni pisati';
  @override
  String get emptyLibraryImportFolderHint => 'Može i Obsidian trezor';
  @override
  String get emptyLibraryImportNotion => 'Uvezi iz Notiona';
  @override
  String get emptyLibraryImportNotionHint => 'Iz izvezene datoteke';
  @override
  String get selectANote => 'Odaberi napomenu';
  @override
  String get showListTooltip => 'Prikaži popis';
  @override
  String get editRawTooltip => 'Uredi sirovo';

  @override
  String get sortLastModified => 'Posljednja izmjena';

  @override
  String get sortDateCreated => 'Datum stvaranja';

  @override
  String get sortSize => 'Veličina';

  @override
  String get sortAscending => 'Rastuće';

  @override
  String get sortDescending => 'Opadajuće';
  @override
  String get viewList => 'Popis';
  @override
  String get viewGrid => 'Mreža';
  @override
  String get viewGroup => 'Prikaz';
  @override
  String get folderUpTooltip => 'Gore (Alt+Gore)';
  @override
  String get breadcrumbMoreTooltip => 'Više mapa';
  @override
  String get libraryCrumb => 'Knjižnica';
  @override
  String folderEmpty(String name) => 'U $name još nema ničega';
  @override
  String get folderEmptyHint => 'Dodirnite + za stvaranje bilješke ili mape.';
  @override
  String get newNoteTitle => 'Nova napomena';
  @override
  String get newItemTooltip => 'Novo';
  @override
  String get closeMenuTooltip => 'Zatvori';
  @override
  String get shellActionFailed => 'Radnja nije dovršena';
  @override
  String get newFolderTitle => 'Novi direktorij';
  @override
  String get newNoteSameFolder => 'Nova bilješka u istoj mapi';
  @override
  String get newFromTemplateSameFolder => 'Nova iz predloška u istoj mapi';
  @override
  String trashOriginalPath(String path) => 'bilo u $path';
  @override
  String get trashOriginalRoot => 'bilo je u korijenu biblioteke';
  @override
  String trashItemCount(int count) => count == 1 ? '1 stavka' : '$count stavki';
  @override
  String get newNoteHere => 'Nova napomena ovdje';
  @override
  String get newAudioNoteHere => 'Nova glasovna napomena ovdje';
  @override
  String get newSlidesHere => 'Nova prezentacija ovdje';
  @override
  String get newFlashcardsHere => 'Nove kartice ovdje';
  @override
  String get newFolderHere => 'Novi direktorij ovdje';
  @override
  String get newListNoteTitle => 'Nova popisna napomena';
  @override
  String get newListNoteDefault => 'Moj popis';
  @override
  String get setAsQuickNote => 'Postavi kao brzu napomenu';
  @override
  String get currentQuickNote => 'Trenutna brza napomena';
  @override
  String pinnedSectionCount(int count) => 'Prikvačeno · $count';
  @override
  String get templateFolderTitle => 'Direktorij predlošaka';
  @override
  String get newFromTemplateTitle => 'Novo iz predloška';
  @override
  String get newFromTemplateHere => 'Novo iz predloška ovdje';
  @override
  String get templateOpenFailed => 'Predložak se nije mogao otvoriti';
  @override
  String get templateFormTitle => 'Popuni predložak';
  @override
  String get templateFormBacklink => 'Povezano s';
  @override
  String get templateFormNoNote => 'Bez napomene';
  @override
  String get templateFormPickNote => 'Odaberi napomenu';

  // The template placeholder reference (T-TPL-08).
  @override
  String get templateHelpTitle => 'Zamjenski znaci predloška';
  @override
  String get templateHelpSubtitle =>
      'Datum, naslov i ostale vrijednosti za popuniti';
  @override
  String get quickNoteSubtitle => 'Bilješka koju otvara kartica brze bilješke';
  @override
  String get listFolderSubtitle => 'Novi popisi zadataka';
  @override
  String get templateFolderSubtitle => 'Izvor za „Novo iz predloška“';
  @override
  String get attachmentsFolderSubtitle => 'Slike i zvuk umetnuti u bilješku';
  @override
  String get templateHelpIntro =>
      'Predložak je obična napomena s rupama. Kreiranjem napomene iz njega '
      'kopira se tekst i popunjavaju rupe.';
  @override
  String get templateHelpUnknown =>
      'Zamjenski znak koji Niman ne poznaje ostaje točno kao što je '
      'napisan, tako da se tipkastička greška uočava u napomeni, a ne da '
      'tiho slomi redak.';
  @override
  String get templateHelpValuesTitle => 'Vrijednosti';
  @override
  String get templateHelpTitleBody =>
      'Ime pod kojim bi napomena trebala biti kreirana.';
  @override
  String get templateHelpDateBody =>
      'Danas i trenutno vrijeme. Oboje prihvaćaju format: '
      '{{date:DD.MM.YYYY}}.';
  @override
  String get templateHelpNowBody => 'Datum i vrijeme zajedno.';
  @override
  String get templateHelpUuidBody =>
      'Novi identifikator, različit na svakoj upotrebi.';
  @override
  String get templateHelpCounterBody =>
      'Broj koji se broji po imenu, čuva se između pokretanja: prva '
      'napomena piše 1, sljedeća 2. Isto ime u napomeni piše isti broj; '
      'spoji s |pad:3.';
  @override
  String get templateHelpCursorBody =>
      'Postavi pokazivač ovdje kada se napomena kreira; oznaka se ne '
      'upisuje. Prvi zamjenski znak pobjeđuje, bez filtera, samo nove '
      'napomene — i tipkovnica se otvara i kada je autofokus isključen.';
  @override
  String get templateHelpDatesTitle => 'Pisanje datuma';
  @override
  String get templateHelpDatesBody =>
      'Ovi označavaju dijelove datuma u formatu. Sve ostalo je doslovno, '
      'uključujući tekst u jednostrukim navodnicima. Imena mjeseci i dana u '
      'tjednu prate jezik aplikacije.';
  @override
  String get templateHelpYear => 'godina: 2026, 26';
  @override
  String get templateHelpMonth => 'mjesec: 03, 3, ožujak, ožu';
  @override
  String get templateHelpDay => 'dan: 09, 9, ponedjeljak, pon';
  @override
  String get templateHelpTime => 'sati, minute, sekunde';
  @override
  String get templateHelpWeek => 'ISO tjedan i kvartal: 11, 11, 1';
  @override
  String get templateHelpFiltersTitle => 'Filteri';
  @override
  String get templateHelpFiltersBody =>
      'Vrijednosti mogu slijediti filteri, primjenjuju se slijeva udesno.';
  @override
  String get templateHelpCaseBody =>
      'Velika slova, mala slova i prvo slovo svake riječi — riječ koju si '
      'napisao velikim slovima ostaje takva.';
  @override
  String get templateHelpSlugBody =>
      'Vezi oblik teksta, da se izgradi wikipoveza.';
  @override
  String get templateHelpPadBody =>
      'Izreži krajeve; ispunjavanje nulama do željene širine; alternativa '
      'kada je vrijednost prazna.';
  @override
  String get templateHelpShiftBody =>
      'Pomakni datum za dane, tjedne, mjeseci ili godine — idući tjedan '
      'konferencija, prošlog mjeseca datoteka.';
  @override
  String get templateHelpSnapBody =>
      'Prikvaci datum na početak ili kraj tjedna, mjeseca ili godine.';
  @override
  String get templateHelpAskTitle => 'Pitamo te nešto';
  @override
  String get templateHelpAskBody =>
      'Prije kreiranja napomene prikazuje se obrazac, jedno polje po '
      'pitanju — i jedno za povratnu vezu, ako predložak traži. Isto ime '
      'dvaput je pitanje, a njegov odgovor popunjava sve pojave — i '
      'direktorij i ime datoteke.';
  @override
  String get templateHelpAskFieldBody =>
      'Polje za upis; tekst nakon dvije dvotočke je početak.';
  @override
  String get templateHelpChoiceBody => 'Odabir iz popisa, odvojen zarezom.';
  @override
  String get templateHelpWhereTitle => 'Kamo napomena dolazi';
  @override
  String get templateHelpWhereBody =>
      'Ovo nije tekst: to su upute koje žive u niman: bloku predloškovog '
      'frontmattera. Blok se izvrši i obriše, tako da se nikad ne prikazuje '
      'u napomeni. Vrijednost može sadržavati zamjenske znake.';
  @override
  String get templateHelpFolderBody =>
      'Direktorij u koji se napomena kreira, kreira se ako ne postoji. Bez '
      'njega, napomena dolazi odakle si bio.';
  @override
  String get templateHelpFilenameBody =>
      'Kako se napomena imenuje. Predložak koji to navede, ne pita za ime.';
  @override
  String get templateHelpAppendBody =>
      'Dodaje u napomenu ako već postoji, umjesto da kreira drugu. Tako '
      'mjesec sastanaka postane jedna datoteka.';
  @override
  String get templateHelpOpenBody =>
      'Što se događa kada napomena postoji: uređivač (podrazumijevano), '
      'pregled ili ništa — napomena se arhivira i ostaješ odakle si bio.';
  @override
  String get templateHelpAroundTitle => 'Odakle je došao';
  @override
  String get templateHelpParentBody =>
      'Napomena koju odabereš u obrascu, ponuđena na zaslonu; upiši '
      '[[{{parent}}]] za povratnu vezu.';
  @override
  String get templateHelpFolderValueBody =>
      'Direktorij u kojem napomena dolazi.';
  @override
  String get templateHelpProjectBody =>
      'Mapa projekta u kojem nastaje bilješka; prazna izvan projekta.';
  @override
  String get templateHelpClipboardBody =>
      'Što je na međuspremniku i izbor u uređivaču kada se napomena odande '
      'pokrenula.';
  @override
  String get templateHelpIncludeTitle => 'Ponovna upotreba dijela';
  @override
  String get templateHelpIncludeBody =>
      'Umetni drugi predložak, tako da deset predložaka može podijeliti '
      'jedan kontrolni popis. Pretražuje se prvo u direktoriju predložaka, '
      '.md može se izostaviti. Njegova vlastita pitanja idu u isti obrazac.';
  @override
  String get templateHelpExampleTitle => 'Sve na jednom mjestu';

  // What an {{include:…}} that could not be pasted leaves behind (T-TPL-06).
  @override
  String includeMissing(String path) => '⚠ ne postoji predložak „$path”';
  @override
  String includeCycle(String path) => '⚠ „$path” uključuje sam sebe';
  @override
  String includeTooDeep(String path) =>
      '⚠ „$path” je previše duboko ugniježđen';
  @override
  String get frontmatterTitle => 'Svojstva';
  @override
  String get frontmatterPanelTitle => 'Ploča sa svojstvima';
  @override
  String get frontmatterPanelSubtitle =>
      'Prikazuje svojstva bilješke iznad nje. Zatvorena dok je ne '
      'otvorite.';

  @override
  String get frontmatterPanelInSourceTitle =>
      'Ploča svojstava u izvornom načinu';
  @override
  String get frontmatterPanelInSourceSubtitle =>
      'Prikaži je i iznad izvornog teksta, gdje se blok frontmatter '
      'već vidi.';

  @override
  String get convertHtmlOnPasteTitle => 'Pretvori HTML pri lijepljenju';

  @override
  String get convertHtmlOnPasteSubtitle =>
      'Tekst kopiran s web-stranice zalijepi se kao Markdown. Naredba '
      '„Zalijepi kao Markdown“ tada lijepi običan tekst.';
  @override
  String get smartTypographyTitle => 'Pametna tipografija';
  @override
  String get smartTypographySubtitle =>
      'Tijekom tipkanja ravni navodnici postaju tipografski prema '
      'jeziku bilješke, -- postaje polucrta, --- crta, a ... tri '
      'točkice. Nikad u kodu, formulama ili svojstvima.';
  @override
  String get frontmatterShowRaw => 'Sirovi YAML';
  @override
  String get frontmatterShowFields => 'Polja';
  @override
  String get frontmatterAddField => 'Dodaj svojstvo';
  @override
  String get frontmatterNewField => 'Novo svojstvo';
  @override
  String get frontmatterEditField => 'Uredi svojstvo';
  @override
  String get frontmatterKeyLabel => 'Ključ';
  @override
  String get frontmatterValueLabel => 'Vrijednost';
  @override
  String get frontmatterTypeLabel => 'Tip';
  @override
  String get frontmatterListHint => 'Odvoji stavke zarezima';
  @override
  String get frontmatterRemoveField => 'Ukloni svojstvo';
  @override
  String get frontmatterNoFields => 'Nema svojstava';
  @override
  String get frontmatterKeyUnavailable =>
      'Ovo svojstvo već postoji i ne može se ovdje uređivati.';
  @override
  String get frontmatterTypeText => 'tekst';
  @override
  String get frontmatterTypeNumber => 'broj';
  @override
  String get frontmatterTypeDate => 'datum';
  @override
  String get frontmatterTypeBoolean => 'logičko';
  @override
  String get frontmatterTypeList => 'lista';
  @override
  String frontmatterInvalid(String reason) =>
      'Frontmatter nije pročitiv: $reason';
  @override
  String templateFrontmatterInvalid(String template, String reason) =>
      'Frontmatter „$template” predloška nije pročitiv, pa direktorij i '
      'ime datoteke nisu ništa učinili: $reason';
  @override
  String get templatePickerTitle => 'Odabir predloška';
  @override
  String templatePickerEmpty(String folder) =>
      'Još nema predložaka. Stavi napomenu u $folder/ i bit će predložak.';

  // Tree actions.
  @override
  String get actionPin => 'Prikvaci';
  @override
  String get actionUnpin => 'Odkvaci';
  @override
  String get pinToWidget => 'Zakači u widget';
  @override
  String get pinnedForWidget =>
      'Zakačeno: sada postavite widget Bilješke na početni ekran';
  @override
  String get pinWidgetUnavailable =>
      'Widgeti početnog ekrana dostupni su na Androidu';

  @override
  String get widgetOffTodo => 'Zadaci su isključeni u ovoj biblioteci';
  @override
  String get widgetOffStudy => 'Učenje je isključeno u ovoj biblioteci';
  @override
  String get widgetOffWidgets =>
      'Widgeti početnog ekrana isključeni su u ovoj biblioteci';
  @override
  String get widgetOpenFeatures => 'Otvori značajke';

  // Handing a note's file to the OS (issue #76).
  @override
  String get openInFileManager => 'Prikaži u upravitelju datoteka';
  @override
  String get openInDefaultApp => 'Otvori u zadanoj aplikaciji';
  @override
  String get newTab => 'Nova kartica';
  @override
  String get launcherRecent => 'Nedavne bilješke';
  @override
  String get openNotesTooltip => 'Otvorene bilješke';
  @override
  String get closeTabTooltip => 'Zatvori';
  @override
  String get openInNewTab => 'Otvori u novoj kartici';
  @override
  String get splitRight => 'Podijeli desno';
  @override
  String get splitDown => 'Podijeli dolje';
  @override
  String get moveToOtherPane => 'Premjesti u drugo okno';
  @override
  String get openBeside => 'Otvori sa strane';
  @override
  String get actionOpen => 'Otvori';
  @override
  String get revealInTree => 'Prikaži u stablu';
  @override
  String get closeAllNotes => 'Zatvori sve';
  @override
  String get tabCloseOthers => 'Zatvori ostale';
  @override
  String get tabCloseToRight => 'Zatvori desno';
  @override
  String get copyPathAction => 'Kopiraj putanju';
  @override
  String get copyAsWikilinkAction => 'Kopiraj kao wikipovezu';
  @override
  String get sidePanelTooltip => 'Prikaži ili sakrij bočnu ploču';
  @override
  String get historyAllVersions => 'Sve verzije';
  @override
  String get commandPaletteTitle => 'Paleta naredbi';
  @override
  String get goToNoteTitle => 'Idi na bilješku';
  @override
  String get paletteGroupNote => 'Bilješka';
  @override
  String get paletteGroupEditor => 'Uređivač';
  @override
  String get paletteGroupView => 'Prikaz';
  @override
  String get paletteGroupLibrary => 'Knjižnica';
  @override
  String get paletteGroupGoTo => 'Idi na';
  @override
  String get appMenuTooltip => 'Izbornik';
  @override
  String get appMenuHelp => 'Pomoć';
  @override
  String get macMenuWindow => 'Prozor';
  @override
  String get paletteGroupJournal => 'Dnevnik';
  @override
  String get journalToday => 'Današnji unos';
  @override
  String get journalPrevious => 'Prethodni unos';
  @override
  String get journalNext => 'Sljedeći unos';
  @override
  String get commandNeedJournalEntry => 'Treba otvoren unos dnevnika';
  @override
  String journalCreateAsk(String day) => 'Za $day još nema unosa. Stvoriti ga?';
  @override
  String journalTemplateMissing(String path) =>
      'Predložak dnevnika $path nije se mogao pročitati: unos je stvoren bez '
      'njega.';
  @override
  String get journalIntro =>
      'Jedna bilješka dnevno, stvorena iz predloška kad taj dan otvoriš prvi '
      'put. Ove postavke putuju s knjižnicom.';
  @override
  String get journalFolderTitle => 'Mapa dnevnika';
  @override
  String get journalFolderSubtitle => 'Kamo idu unosi';
  @override
  String get journalEntryNameTitle => 'Naziv unosa';
  @override
  String get journalEntryNameSubtitle =>
      'YYYY, MM ili M, DD ili D za datum; / stvara mapu; tekst u '
      "'navodnicima' ostaje kakav jest";
  @override
  String journalEntryNamePreview(String path) => 'Današnji unos: $path';
  @override
  String get journalEntryNameInvalid =>
      'Treba YYYY, mjesec (MM ili M) i dan (DD ili D), i ništa što naziv '
      'datoteke ne smije sadržavati';
  @override
  String get journalTemplateTitle => 'Predložak';
  @override
  String get journalTemplateSubtitle => 'Čime počinje novi unos';
  @override
  String get journalTemplateNone => 'Nijedan: naslov s datumom';
  @override
  String get journalDayStartTitle => 'Novi dan počinje u';
  @override
  String get journalDayStartSubtitle =>
      'Kasno liježeš? U 04:00 noć ostaje na prethodnom danu';
  @override
  String get journalRecent => 'Nedavno';
  @override
  String journalStreak(int days) => 'Niz u danima: $days';
  @override
  String get journalOnThisDay => 'Na današnji dan';
  @override
  String get journalWeeklyReview => 'Tjedni pregled';
  @override
  String get journalTasksDone => 'Dovršeni zadaci';
  @override
  String get journalWeekEmpty => 'Ništa ovaj tjedan';
  @override
  String get journalNoEntry => 'Nema unosa za ovaj dan';
  @override
  String get journalOpenEntry => 'Otvori';
  @override
  String get journalNewEntry => 'Novi unos u dnevnik';
  @override
  String get journalShowCalendar => 'Prikaži kalendar';
  @override
  String get journalFabToday => 'Današnji unos u dnevnik';
  @override
  String get journalEvents => 'Događaji';
  @override
  String get journalDayEntry => 'Unos dana';
  @override
  String get journalDayTasks => 'Zadaće dana';
  @override
  String journalWeek(int week) => 'Tjedan $week';
  @override
  String journalDueOn(String day) => 'Rok $day';
  @override
  String get commandsTitle => 'Naredbe';
  @override
  String get commandsIntro =>
      'Paleta naredbi nudi samo naredbe koje se mogu pokrenuti tamo gdje '
      'jeste. Ovdje su sve, i kada se koja prikazuje.';
  @override
  String get commandsKeysNote =>
      'Ovdje se ništa ne mijenja. Tipke su one postavljene u odjeljku '
      '„Tipkovnički prečaci” i prate svaku promjenu napravljenu ondje.';
  @override
  String get commandsOpenShortcuts =>
      'Promijeni tipke u odjeljku „Tipkovnički prečaci”';
  @override
  String get commandsChangeKeyTooltip =>
      'Promijeni u odjeljku „Tipkovnički prečaci”';
  @override
  String get commandsSubtitle => 'Što paleta naredbi može pokrenuti, i kada';
  @override
  String get keyboardShortcutsSubtitle => 'Promijeni tipke svake naredbe';
  @override
  String get commandNeedNone => 'Uvijek dostupno';
  @override
  String get commandNeedOpenNote => 'Potrebna je otvorena bilješka';
  @override
  String get commandNeedTextNote => 'Potrebna je otvorena tekstualna bilješka';
  @override
  String get commandNeedProseNote => 'Potrebna je prozna bilješka';
  @override
  String get commandNeedWideWindow => 'Samo u širokom prozoru';
  @override
  String get commandNeedDesktop => 'Samo na računalu';
  @override
  String get commandNeedNotInZen => 'Ne u Zen načinu';
  @override
  String get commandNeedZenRoom => 'Računalo, s bilješkom otvorenom u kartici';
  @override
  String get commandNeedPreview =>
      'S uključenim pregledom, na tekstualnoj bilješci';
  @override
  String get commandNeedTwoEditors => 'S oba uključena uređivača';
  @override
  String get searchBoxLabel => 'Traži ili pokreni';
  @override
  String get searchCloseTooltip => 'Zatvori pretragu';
  @override
  String get paletteAll => 'Sve';
  @override
  String get paletteShowAllBeside => 'Prikaži sve rezultate sa strane';
  @override
  String get paletteShowAll => 'Prikaži sve rezultate';
  @override
  String paletteNewNote(String text) => 'Nova napomena „$text“';
  @override
  String get paletteFilterFooter => 'tab filtrira';
  @override
  String get paletteHint => 'Traži bilješke, zadatke i naredbe';
  @override
  String get paletteNoResults => 'Nema rezultata';
  @override
  String get paletteCommands => 'Naredbe';
  @override
  String get paletteNotes => 'Bilješke';
  @override
  String get paletteFooter =>
      '↑↓ za kretanje · ↵ za odabir · esc za zatvaranje';
  @override
  String get paletteFooterTouch =>
      'Dodirnite za pokretanje · pribadača drži na vrhu';
  @override
  String get palettePinned => 'Prikvačeno';
  @override
  String get palettePin => 'Prikvači';
  @override
  String get paletteUnpin => 'Otkvači';
  @override
  String get palettePinFooter => 'alt+P prikvači';
  @override
  String get spellCheckScanning => 'Provjera bilješke…';
  @override
  String get spellCheckAgain => 'Provjeri ponovno';
  @override
  String spellCheckCapped(int count) =>
      'Prikazano je prvih $count: ispravite neke, zatim ponovno provjerite '
      'za ostale';
  @override
  String get dropHint =>
      'Ispustite Markdown datoteke da ih otvorite ili mapu da je uvezete';
  @override
  String get dropNothing =>
      'Radna površina nije predala nijednu datoteku pri tom ispuštanju.';
  @override
  String get importFolderAction => 'Uvezi';
  @override
  String get notionImportTitle => 'Uvezi Notion izvoz';
  @override
  String get notionImportFailed => 'Notion izvoz se nije mogao uvesti';
  @override
  String get icsImportTitle => 'Uvezi događaje iz .ics datoteke';
  @override
  String get icsExportTitle => 'Izvezi događaje kao .ics datoteku';
  @override
  String icsImported(int count) => 'Uvezeni događaji: $count';
  @override
  String icsDuplicates(int count) => 'Već u kalendaru: $count';
  @override
  String icsExpanded(int events, int lines) =>
      'Ponavljajući događaji ispisani dan po dan: $events, kao $lines događaja';
  @override
  String icsUnsupported(int count) =>
      'Ponavljajući događaji samo prvog dana: $count';
  @override
  String icsSkipped(int count) => 'Izostavljeno: $count';
  @override
  String get icsImportFailed => 'Ta se datoteka nije mogla uvesti';
  @override
  String icsExported(int count) => 'Izvezeni događaji: $count';
  @override
  String get icsExportAll => 'Svi događaji';
  @override
  String get icsExportRange => 'Odaberi raspon…';
  @override
  String get icsExportQuestion => 'Koje događaje izvesti?';
  @override
  String dropRejected(String names) =>
      'Ovdje se otvaraju samo Markdown datoteke, EPUB knjige i mape: $names';
  @override
  String importFolderTitle(String name) => 'Uvesti „$name”?';
  @override
  String importFolderBody(int count) =>
      'Njezine Markdown datoteke ($count) kopiraju se u novu mapu knjižnice. '
      'Ispuštena mapa ostaje kakva jest.';
  @override
  String importFolderDone(String folder) => 'Uvezeno u $folder';
  @override
  String importFolderEmpty(String name) => 'Nema Markdown datoteka u $name';
  @override
  String get importFolderSettingsTitle => 'Uvezi mapu';
  @override
  String importFolderBodyPages(int notes, int pages) =>
      'Njezine Markdown datoteke ($notes) kopiraju se, a web stranice ($pages) '
      'pretvaraju u bilješke, u novu mapu knjižnice. Izvorna mapa ostaje kakva '
      'jest.';
  @override
  String get importFolderTooLarge => 'Ova je mapa prevelika za uvoz';
  @override
  String get importFolderFailed => 'Mapu nije bilo moguće uvesti';
  @override
  String get importFolderReading => 'Čitanje mape…';
  @override
  String importFolderSkipped(String folder, int count) =>
      'Uvezeno u $folder (izostavljene datoteke: $count)';
  @override
  String get epubConvertCommand => 'Pretvori EPUB u Markdown…';
  @override
  String get epubConvertSettingsTitle => 'Pretvori EPUB u Markdown';
  @override
  String get epubConvertReading => 'Čitanje knjige…';
  @override
  String get convertPerChapter => 'Jedna bilješka po poglavlju';
  @override
  String convertPerChapterDetail(int notes, int folders) =>
      'Bilješke: $notes · mape: $folders';
  @override
  String get convertOneNote => 'Jedna bilješka';
  @override
  String get convertOneNoteDetail => 'Cijela knjiga u jednoj bilješci';
  @override
  String get convertInto => 'U';
  @override
  String get convertTargetNote => 'Markdown napomena';
  @override
  String get convertStart => 'Pretvori';
  @override
  String convertProgress(int done, int total) => 'Zapisivanje $done od $total';
  @override
  String convertDone(String made, int notes, int pictures) =>
      'Pretvoreno u $made (bilješke: $notes, slike: $pictures)';
  @override
  String get epubConvertProtected =>
      'Ova je knjiga zaštićena (DRM): njezin se tekst ne može pretvoriti';
  @override
  String epubConvertNotABook(String name) => '„$name” nije čitljiv EPUB';
  @override
  String get epubConvertTooLarge => 'Ova je knjiga prevelika za pretvaranje';
  @override
  String get addBookToLibrary => 'Dodaj u biblioteku';
  @override
  String addBookFailed(String name) => 'Nije moguće dodati $name u biblioteku';
  @override
  String get convertChapterName => 'Poglavlje {n}';
  @override
  String get convertOpening => 'Uvodne stranice';
  @override
  String get convertContents => 'Sadržaj';
  @override
  String get epubConvertPickTitle => 'Odaberite EPUB za pretvaranje';
  @override
  String get htmlConvertCommand => 'Pretvori HTML u Markdown…';
  @override
  String get htmlConvertSettingsTitle => 'Pretvori HTML datoteku u Markdown';
  @override
  String get htmlConvertPickTitle => 'Odaberite HTML datoteku za pretvaranje';
  @override
  String get htmlConvertReading => 'Čitanje stranice…';
  @override
  String htmlConvertMany(int count) => 'HTML datoteke: $count';
  @override
  String htmlConvertUnreadable(String name) => '„$name” nije moguće pročitati';
  @override
  String get htmlConvertTooLarge => 'Ova je stranica prevelika za pretvaranje';
  @override
  String get htmlConvertCharset =>
      'Kodiranje teksta ove stranice nije podržano';
  @override
  String get htmlDropTitle => 'Što učiniti s ispuštenim HTML-om?';
  @override
  String get htmlDropConvertDetail =>
      'Napravi bilješku od stranice, zajedno sa slikama';
  @override
  String get htmlDropAttach => 'Priloži';
  @override
  String get htmlDropAttachDetail =>
      'Zadrži datoteku uz otvorenu bilješku, onakvu kakva jest';
  @override
  String get htmlDropBoth => 'Priloži i pretvori';
  @override
  String get htmlDropBothDetail =>
      'Zadrži datoteku uz otvorenu bilješku i napravi bilješku od stranice';
  @override
  String get htmlDropNeedsNote =>
      'Za prilaganje u knjižnici mora biti otvorena bilješka';
  @override
  String get openFileTitle => 'Otvori datoteku';
  @override
  String get outsideFileNote =>
      'Izvan knjižnice: sprema se gdje jest, bez indeksa, bez povijesti, '
      'poveznice se ne prate';
  @override
  String get typewriterOn => 'Uključi način pisaćeg stroja';
  @override
  String get typewriterOff => 'Isključi način pisaćeg stroja';
  @override
  String get typewriterTitle => 'Način pisaćeg stroja';
  @override
  String get formatNoteTitle => 'Posloži Markdown';
  @override
  String get formatNoteDone => 'Bilješka je posložena.';
  @override
  String get exportTitle => 'Izvezi';

  // Where an export goes: outside the app or into the library.
  @override
  String get exportDestinationOutside => 'Izvan aplikacije';
  @override
  String get exportDestinationOutsideDetail =>
      'Sprema se gdje odaberete, sustavskim dijalogom';
  @override
  String get exportDestinationLibrary => 'U biblioteku';
  @override
  String get exportDestinationLibraryDetail =>
      'Zapisuje se u mapu ove biblioteke';
  @override
  String exportDestinationWhat(String format, String name) =>
      'Izvezi „$name“ kao $format';

  // Settings: export (#1285).
  @override
  String get settingsSectionExport => 'Izvoz';
  @override
  String get pdfPaperTitle => 'Papir za PDF';
  @override
  String get pdfPaperSubtitle =>
      'List na koji se ispisuje izvezeni PDF, za sve biblioteke';
  @override
  String get exportFormatMarkdown => 'Markdown';
  @override
  String get exportFormatHtml => 'HTML';
  @override
  String exportDone(String place) => 'Izvezeno u $place';
  @override
  String exportFailed(Object error) => 'Izvoz nije uspio: $error';
  @override
  String get exportSelectionName => 'Odabir';
  @override
  String get exportLibraryTitle => 'Izvezi knjižnicu…';
  @override
  String get exportNoteTitle => 'Izvezi bilješku…';
  @override
  String get exportNoteOpenOne => 'Otvorite bilješku da biste je izvezli';
  @override
  String get exportFormatPdf => 'PDF';

  @override
  String get exportFormatEpub => 'EPUB';

  @override
  String get exportEpubNoMetadataTitle => 'Knjiga bez metapodataka';
  @override
  String get exportEpubNoIndex =>
      'Ova mapa nema index.md u korijenu. Knjiga će nositi naziv mape '
      'i bez autora, naslovnice ili serije.';
  @override
  String get exportEpubNoFrontmatter =>
      'index.md nema frontmatter. Knjiga će nositi naziv mape i bez '
      'autora, naslovnice ili serije.';
  @override
  String get exportAnyway => 'Ipak izvezi';
  @override
  String get exportPdfPicture =>
      'PDF je slika stranica; instalirajte preglednik za tekst koji se može '
      'označiti.';

  @override
  String exportPdfEngineFailed(Object reason) =>
      'PDF motor nije uspio ($reason): bilješka je nacrtana kao '
      'slika.';

  @override
  String get exportPdfNoEngineTitle => 'PDF kao slika';

  @override
  String get exportPdfNoEngine =>
      'Na ovom računalu nije pronađen preglednik. Bilješka se crta '
      'kao slika stranica: tekst se ne može označiti ni '
      'pretraživati, a duga bilješka traje dulje.';
  @override
  String get lintFixAll => 'Ispravi sve';
  @override
  String get lintTooLong => 'Ova je bilješka predugačka za provjeru ovdje.';
  @override
  String get formatNoteAlreadyTidy => 'Bilješka je već bila posložena.';
  @override
  String get lintRulesTitle => 'Markdown pravila';
  @override
  String get lintRulesSubtitle =>
      'Što uređivanje rješava: prazni reci u popisima, oznake zadataka, '
      'razmaci nakon markera i blokovi koda.';
  @override
  String get lintRulesReset => 'Vrati na zadano';
  @override
  String lintRulesValue(int on, int all) =>
      on >= all ? 'Sva $all' : '$on od $all';
  @override
  String get lintRuleTightLists => 'Zbijeni popisi';
  @override
  String get lintRuleTaskMarker => 'Oznake zadataka';
  @override
  String get lintRuleListSpacing => 'Razmaci u popisima';
  @override
  String get lintRuleClosingFence => 'Zatvaranje koda';
  @override
  String get lintRuleFenceLanguage => 'Jezik koda';
  @override
  String get lintRuleJoinWrappedItems => 'Spoji prelomljene stavke popisa';
  @override
  String get lintRuleJoinParagraphLines => 'Spoji prelomljene odlomke';
  @override
  String get lintRuleSplitParagraphLines => 'Razdvoji retke u odlomke';
  @override
  String get lintRuleHardBreaksAsParagraphs =>
      'Pretvori prisilne prijelome retka u odlomke';
  @override
  String get tidyOnCloseTitle => 'Posloži Markdown pri zatvaranju';
  @override
  String get tidyOnCloseSubtitle =>
      'Kad zatvorite bilješku koju ste uređivali, njezin se Markdown '
      'posloži kao naredbom „Posloži Markdown“. Bilješke veće od 4 MB '
      'ostaju kakve jesu.';
  @override
  String get typewriterSubtitle =>
      'Redak koji pišete ostaje u sredini uređivača';
  @override
  String get zenMode => 'Zen način';
  @override
  String get zoomIn => 'Povećaj';
  @override
  String get zoomOut => 'Smanji';
  @override
  String get zoomReset => 'Vrati veličinu';
  @override
  String get zenModeEnter => 'Uđi u zen način';
  @override
  String get zenModeLeave => 'Izađi iz zen načina';
  @override
  String get keySpace => 'Razmaknica';
  @override
  String get keyEnter => 'Enter';
  @override
  String get keyTab => 'Tab';
  @override
  String get keyEscape => 'Esc';
  @override
  String get keyBackspace => 'Backspace';
  @override
  String get keyDelete => 'Delete';
  @override
  String get keyArrowUp => 'Gore';
  @override
  String get keyArrowDown => 'Dolje';
  @override
  String get keyArrowLeft => 'Lijevo';
  @override
  String get keyArrowRight => 'Desno';
  @override
  String get keyHome => 'Home';
  @override
  String get keyEnd => 'End';
  @override
  String get keyPageUp => 'Page Up';
  @override
  String get keyPageDown => 'Page Down';
  @override
  String get keyInsert => 'Insert';
  @override
  String get shortcutNone => 'Bez prečaca';
  @override
  String get shortcutRestoreDefaults => 'Vrati zadano';
  @override
  String get shortcutRestoreDefaultsConfirm =>
      'Vratiti sve prečace kako ih Niman isporučuje?';
  @override
  String get shortcutRevert => 'Vrati na zadano';
  @override
  String get shortcutClear => 'Ukloni prečac';
  @override
  String get shortcutCapturePrompt =>
      'Pritisnite tipke. I Esc i Tab se bilježe: izlaz je Odustani.';
  @override
  String get shortcutCaptureNeedsModifier =>
      'Dodajte Ctrl, Alt ili Meta: sama tipka služi za pisanje.';
  @override
  String get shortcutMove => 'Premjesti';
  @override
  String get shortcutUseAnyway => 'Ipak upotrijebi';
  @override
  String get shortcutUndo => 'Poništi';
  @override
  String get shortcutRedo => 'Ponovi';
  @override
  String shortcutCaptureTitle(String command) => 'Tipke za $command';
  @override
  String shortcutConflict(String keys, String other) =>
      '$keys već pripada $other. Premjestiti ovamo? $other ostaje bez prečaca.';
  @override
  String shortcutTakesEditorKey(String keys, String what) =>
      '$keys je i $what u tekstnim poljima i uređivaču. Ondje će ga preuzeti '
      'vaša naredba.';
  @override
  String shortcutCursorTakesEditorKey(String keys, String what) =>
      '$keys je i $what u tekstnim poljima i uređivaču. Ondje će ga preuzeti '
      'ova tipka kursora.';
  @override
  String get openFileMissing => 'Datoteka ove napomene nije na disku';
  @override
  String get openFileFailed =>
      'Ovu napomenu nije bilo moguće otvoriti izvan Nimana';
  @override
  String get attachmentUnreadable => 'Ova se datoteka nije mogla prikazati.';
  @override
  String get attachmentMissing => 'Ova datoteka nije na disku.';
  @override
  String get attachmentOpenFailed =>
      'Ovu datoteku nije bilo moguće otvoriti izvan Nimana.';
  @override
  String get pictureEditAction => 'Rotiraj i izreži';
  @override
  String get pictureRotateLeft => 'Rotiraj ulijevo';
  @override
  String get pictureRotateRight => 'Rotiraj udesno';
  @override
  String get pictureSaveCopy => 'Spremi kao kopiju';
  @override
  String get pictureReplace => 'Zamijeni original';
  @override
  String pictureSaved(String name) => 'Spremljeno kao $name';
  @override
  String get pictureReplaced => 'Zamijenjeno. Stara slika je u smeću.';
  @override
  String get pictureEditFailed => 'Slika se nije mogla spremiti.';
  @override
  String get copyPlaceLink => 'Kopiraj poveznicu na ovo mjesto';
  @override
  String get placeLinkCopied => 'Poveznica je kopirana';
  @override
  String pdfPageLabel(String name, int page) => '$name, str. $page';
  @override
  String get annotationsFolderTitle => 'Mapa za anotacije';
  @override
  String get annotationsFolderSubtitle =>
      'Bilješke koje anotiraju PDF ili knjigu';
  @override
  String get captureFolderTitle => 'Mapa za web-isječke';
  @override
  String get captureFolderSubtitle =>
      'Web-stranice i citati spremljeni kao nove bilješke';

  // Settings: export folder (#1286).
  @override
  String get exportOpensInTitle => 'Mapa za izvoz';
  @override
  String get exportOpensInSubtitle =>
      'Gdje se otvara dijalog za spremanje izvoza';
  @override
  String get exportOpensInSystem => 'Gdje ga otvori sustav';
  @override
  String get exportOpensInLibrary => 'Mapa ove biblioteke';
  @override
  String get annotationNoteSuffix => 'Anotacija';
  @override
  String get annotateAction => 'Anotiraj';
  @override
  String get annotationCommentHint => 'Vaš komentar';
  @override
  String get annotationSaved => 'Anotacija spremljena';
  @override
  String get annotationOpenNote => 'Otvori bilješku';
  @override
  String get annotationFailed => 'Anotaciju nije moguće spremiti';

  @override
  String get bookmarks => 'Knjižne oznake';

  @override
  String get bookmark => 'Knjižna oznaka';

  @override
  String get bookmarkAdd => 'Postavi oznaku ovdje';

  @override
  String get bookmarkRemove => 'Ukloni oznaku';

  @override
  String get bookmarkRemoved => 'Oznaka je uklonjena';

  @override
  String get bookmarkFailed => 'Oznaku nije moguće spremiti';

  @override
  String get bookmarkNeedsLibrary =>
      'Dodajte u knjižnicu da biste čuvali oznake.';

  // Reading in incognito.
  @override
  String get incognitoRead => 'Čitaj u anonimnom načinu';

  @override
  String get incognitoStop => 'Isključi anonimni način';

  @override
  String get incognitoOn => 'Anonimni način: mjesto čitanja ne sprema se';

  @override
  String get incognitoTurnOff => 'Isključi';

  @override
  String get incognitoAsk =>
      'Vratiti se na spremljeno mjesto ili nastaviti odavde? Nastavkom ovo '
      'postaje spremljeno mjesto.';

  @override
  String get incognitoGoBack => 'Natrag na spremljeno mjesto';

  @override
  String get incognitoGoOn => 'Nastavi odavde';

  @override
  String get bookmarksFilter => 'Filtriraj oznake';

  @override
  String get bookmarksEmpty =>
      'Još nema oznaka. Gumb za oznaku čuva mjesto koje čitate.';

  @override
  String get bookmarkRename => 'Preimenuj oznaku';

  @override
  String get movedToTrash => 'Premješteno u korpu';
  @override
  String get movedMessage => 'Premješteno';
  @override
  String treeMarkedCount(int count) => 'Odabrano: $count';
  @override
  String get holidaysTitle => 'Blagdani';
  @override
  String get holidaysShownTitle => 'Blagdanski ukrasi';
  @override
  String get holidaysShownSubtitle =>
      'Crtež na početnoj stranici na blagdane, nikada u bilješkama';
  @override
  String get holidaysMotionTitle => 'Animacija';
  @override
  String get holidaysMotionSubtitle => 'Jednom dnevno, kraće od tri sekunde';
  @override
  String get holidaysDaysTitle => 'Dani';
  @override
  String get holidaysDaysSubtitle =>
      'Na početku oni tvojeg jezika, biraj jedan po jedan';
  @override
  String holidaysDaysValue(int on, int all) => '$on od $all';
  @override
  String get holidaysForEveryone => 'Za sve';
  @override
  String get holidaysForLanguage => 'Za tvoj jezik';
  @override
  String get holidaysOthers => 'Ostali';
  @override
  String holidayName(Holiday holiday) => switch (holiday) {
    Holiday.newYear => 'Nova godina',
    Holiday.valentine => 'Valentinovo',
    Holiday.easter => 'Uskrs',
    Holiday.bookDay => 'Svjetski dan knjige',
    Holiday.halloween => 'Halloween',
    Holiday.christmas => 'Božić',
    Holiday.epiphany => 'Sveta tri kralja',
    Holiday.lunarNewYear => 'Lunarna nova godina',
    Holiday.carnival => 'Karneval',
    Holiday.firstMarch => 'Prvi ožujka (Mărțișor)',
    Holiday.midsummer => 'Ivanje',
    Holiday.diwali => 'Diwali',
    Holiday.saintNicholas => 'Sveti Nikola',
  };
  @override
  String get treeBoxesTitle => 'Potvrdni okviri uvijek vidljivi';
  @override
  String get treeBoxesSubtitle =>
      'Potvrdni okvir na kraju svakog retka popisa datoteka označava ga '
      'klikom; otvaranje bilješke zadržava oznake. Samo na računalu.';
  @override
  String get selectRowAction => 'Odaberi';
  @override
  String get selectAllInFolderAction => 'Odaberi sve datoteke u mapi';
  @override
  String get deselectInFolderAction => 'Poništi odabir datoteka u mapi';
  @override
  String get selectionCloseTooltip => 'Poništi odabir svega';
  @override
  String get deletedMessage => 'Obrisano';
  @override
  String deleteForeverConfirm(String name) => '$name se trajno briše';

  @override
  String deleteNotesToo(int count) => 'Izbriši i povezane bilješke ($count)';

  @override
  String get deleteFileOnly => 'Izbriši samo datoteku';
  @override
  String get chooseDestination => 'Odaberi odredište';
  @override
  String get libraryRoot => 'Korijen biblioteke';
  @override
  String moveTitle(String name) => 'Premjesti $name';
  @override
  String headingLevelLabel(int level) => 'Naslov razine $level';

  // Quick note tab and picker.
  @override
  String get quickNoteEmpty =>
      'Još nema brze napomene. Odaberi postojeću napomenu ili kreiraj — '
      'brza napomena će se otvoriti ovdje.';
  @override
  String get quickNoteChooseAction => 'Odaberi napomenu…';
  @override
  String get quickNoteCreateAction => 'Kreiraj novu napomenu…';
  @override
  String get quickNoteNewTitle => 'Nova brza napomena';
  @override
  String get quickNotePickerTitle => 'Odabir brze napomene';

  // Folder picker (T-TK-07).
  @override
  String get folderPickerNewFolder => 'Novi direktorij';
  @override
  String get folderPickerEmpty => 'Još nema direktorija';
  @override
  String get folderPickerFilter => 'Filtriraj direktorije';
  @override
  String get listFolderTitle => 'Direktorij popisa';
  @override
  String get attachmentsFolderTitle => 'Direktorij privitaka';

  // Trash (M1).
  @override
  String get trashEmpty => 'Korpa je prazna';
  @override
  String get trashFilterHint => 'Filtriraj po imenu';
  @override
  String get trashNoMatches => 'Nema podudaranja';
  @override
  String get trashEmptyAction => 'Isprazni korpu';
  @override
  String get trashEmptyConfirm =>
      'Ovo trajno briše sve što je u korpi, uključujući elemente koje Niman '
      'nije smjestio.';
  @override
  String trashDeleteConfirm(String name) =>
      '$name se trajno briše (bez vraćanja)';
  @override
  String get trashDeletePermanently => 'Trajno obriši';
  @override
  String get trashActionFailed => 'Napomena se nije mogla vratiti ni izbrisati';
  @override
  String get trashEmptyFailed => 'Korpa se nije mogla isprazniti';

  // The open/create library screen.
  @override
  String get openLibraryIntro =>
      'Otvori direktorij Markdown napomena kao biblioteku';
  @override
  String get openLibraryExisting => 'Otvori postojeću';
  @override
  String get openLibraryCreate => 'Kreiraj novu';
  @override
  String get openLibraryCreateTitle => 'Kreiraj novu biblioteku';
  @override
  String get openLibraryFolderName => 'Ime direktorija';
  @override
  String get openLibraryChooseFolder => 'Odaberi direktorij biblioteke';
  @override
  String get openLibraryNoneInDocuments =>
      'Ovdje još nema knjižnice: izradite je.';
  @override
  String get openLibraryChooseParent =>
      'Odaberi direktorij u kojem će se kreirati biblioteka';
  @override
  String get openLibraryUnsupported =>
      'Ovaj direktorij nije podržan. Odaberi direktorij iz pohrane '
      'uređaja.';
  @override
  String get indexingTitle => 'Indeksiranje…';
  @override
  String get indexingPartial =>
      'Indeksiranje je u tijeku: rezultati mogu biti nepotpuni.';
  @override
  String indexingCount(int done, int total) => '$done / $total napomena';

  // The known-library list on the home screen (T-ML-05, T-ML-07).
  @override
  String get knownLibrariesTitle => 'Tvoje biblioteke';
  @override
  String get libraryUnreachable => 'Nedostupna';
  @override
  String get libraryOpenedToday => 'Otvoreno danas';
  @override
  String get libraryOpenedYesterday => 'Otvoreno jučer';
  @override
  String libraryOpenedDaysAgo(int days) => 'Otvoreno prije $days dana';
  @override
  String libraryOpenedOn(DateTime when) {
    final d = when.day.toString().padLeft(2, '0');
    final m = when.month.toString().padLeft(2, '0');
    return 'Otvoreno ${when.year}-$m-$d';
  }

  @override
  String get libraryOpenNow => 'Otvoreno sada';
  @override
  String get switchLibraryTitle => 'Promijeni biblioteku';
  @override
  String get libraryForget => 'Zaboravi';
  @override
  String libraryForgetTitle(String name) => 'Zaboraviti „$name”?';
  @override
  String get libraryForgetExplained =>
      'Nestaje s ovog popisa. Direktorij, napomene i postavke biblioteke '
      'ostaju netaknuti, a ponovno otvaranje vraća na mjesto.';

  @override
  String get libraryForgetOpenExplained =>
      'Ova je knjižnica sada otvorena: prvo se zatvara, a zatim nestaje s '
      'popisa. Mapa, bilješke i postavke knjižnice u njoj ostaju netaknute, '
      'a ponovno otvaranje vraća je natrag.';

  // Android storage access.
  @override
  String get storageAccessAction => 'Odobri pristup datotekama';
  @override
  String get storageAccessNeeded =>
      'Niman ne može čitati tvoje napomene bez „Pristup svim datotekama”. '
      'Odobri ga za otvaranje biblioteke.';
  @override
  String get storageAccessExplained =>
      'Niman čita tvoje napomene kao obične datoteke, pa Android mora dati '
      'pristup svim datotekama. Ništa se ne šalje, a čita se samo direktorij '
      'odabrane biblioteke.';
  @override
  String folderAccessDenied(Object error) =>
      'Sustav nije odobrio pristup direktoriju: $error';
  @override
  String folderPickFailed(Object error) =>
      'Odabir direktorija nije uspio: $error';

  // Settings screen rows and messages.
  @override
  String get libraryPathTitle => 'Putanje biblioteke';
  @override
  String get reindexTitle => 'Ponovno indeksiraj odmah';
  @override
  String get reindexDone => 'Ponovno indeksiranje završeno';
  @override
  String get reindexFailed => 'Biblioteka se nije mogla ponovno pročitati';
  @override
  String get closeLibraryTitle => 'Zatvori biblioteku';
  @override
  String get exportLogTitle => 'Izvezi dijagnostički dnevnik';
  @override
  String get exportLogSubtitle =>
      'Spremi zabilježene događaje u datoteku koju odabereš';
  @override
  String get exportLogEmpty => 'Bufers dijagnostičkog dnevnika je prazan';
  @override
  String get quickNoteUnset => 'Nije postavljeno';
  @override
  String exportLogDone(Object target) =>
      'Dijagnostički dnevnik izvezen u $target';
  @override
  String exportLogFailed(Object error) => 'Izvoz nije uspio: $error';

  // Replace results (T-M3-10).
  @override
  String replaceNoMatch(String term) =>
      'Nema točnog rezultata cijele riječi za „$term”';
  @override
  String replaceDone(int occurrences, String term, int notes) =>
      'Zamijenjeno $occurrences pojava „$term” u $notes napomena';
  @override
  String replaceSkipped(int skipped) =>
      ' ($skipped otvorenih napomena izostavljeno)';
  @override
  String replacePreviewEmpty(String term, String? only) =>
      'Nema točnog rezultata cijele riječi za „$term”'
      '${only == null ? '' : ' u $only'}';
  @override
  String get replaceScopeWholeLibrary => 'cijela biblioteka';
  @override
  String replaceScopeNote(String note) => 'u $note';
  @override
  String replaceScopeNotes(int count) => count % 10 == 1 && count % 100 != 11
      ? 'u $count napomeni'
      : count % 10 >= 2 &&
            count % 10 <= 4 &&
            (count % 100 < 12 || count % 100 > 14)
      ? 'u $count napomene'
      : 'u $count napomena';
  @override
  String replaceWriteFailed(int count) => count % 10 == 1 && count % 100 != 11
      ? ' ($count napomena nije zapisana)'
      : count % 10 >= 2 &&
            count % 10 <= 4 &&
            (count % 100 < 12 || count % 100 > 14)
      ? ' ($count napomene nisu zapisane)'
      : ' ($count napomena nije zapisano)';

  // About (issue #80).
  @override
  String get versionTitle => 'Verzija';
  @override
  String get changelogTitle => 'Dnevnik promjena';
  @override
  String get changelogEmpty => 'Nema dostupnih zapisa u dnevniku';
  @override
  String get changelogProjectsNotice =>
      'Projekti su u intenzivnom razvoju: način na koji rade još se može '
      'promijeniti u budućim ažuriranjima.';

  @override
  String changelogWhatsNew(String version) => 'Novo u verziji $version';

  // Note history (issues #13, #55, #67).
  @override
  String get noteHistoryTitle => 'Povijest';
  @override
  String get noteMenuTooltip => 'Radnje s napomenom';
  @override
  String get historyCurrentVersion => 'Trenutna verzija';
  @override
  String get historyCurrentSubtitle => 'Napomena kakva je sada';
  @override
  String get historyToday => 'Danas';
  @override
  String get historyYesterday => 'Jučer';
  @override
  String get historyReasonSession => 'prije uređivanja';
  @override
  String get historyReasonInterval => 'tijekom uređivanja';
  @override
  String get historyReasonRestore => 'prije vraćanja';
  @override
  String get historyReasonSync => 'prije sinkronizacije';
  @override
  String get historyReasonReplace => 'prije zamjene';
  @override
  String get historyReasonExternal => 'promijenjeno izvan Nimana';
  @override
  String get historyReasonUnknown => 'pronađena';
  @override
  String get historySyncBase => 'osnova sinkronizacije';
  @override
  String get historyEmpty =>
      'Još nema verzija. Niman sprema jednu kad počneš uređivati napomenu, '
      'a zatim najviše jednu svakih nekoliko minuta dok pišeš.';
  @override
  String historyKept(int kept, int limit) =>
      'Spremljene verzije: $kept od $limit';
  @override
  String get historyBaseKept =>
      'Osnova sinkronizacije čuva se i iznad ograničenja.';
  @override
  String get historyOff =>
      'Povijest je isključena za ovu biblioteku '
      '(Postavke, Korpa i hronologija).';
  @override
  String get historyKeepAction => 'Zadrži ovu verziju…';
  @override
  String get historyKeepTitle => 'Zadrži verziju kao';
  @override
  String historyKeptDone(String name) => 'Zadržano kao "$name"';
  @override
  String get historyReasonKept => 'zadržano ručno';
  @override
  String get historyKeptRelease => 'Prestani zadržavati';
  @override
  String get historyCompareTooltip => 'Usporedi dvije verzije';
  @override
  String get historyCompareAction => 'Usporedi';
  @override
  String get historyComparePick => 'Odaberite dvije verzije za usporedbu';
  @override
  String get historyCompareVersionsSubtitle =>
      'Što se promijenilo od starije do novije verzije';
  @override
  String get historyLoadFailed => 'Povijest se nije mogla pročitati';
  @override
  String get historyCompareSubtitle => 'U usporedbi s trenutnom verzijom';
  @override
  String get historyTabChanges => 'Promjene';
  @override
  String get historyTabVersion => 'Verzija';
  @override
  String get historyNoChanges => 'Isti tekst kao trenutna verzija.';
  @override
  String get historyRestoreAction => 'Vrati ovu verziju';
  @override
  String historyRestoreConfirmTitle(String when) =>
      'Vratiti verziju spremljenu $when?';
  @override
  String get historyRestoreConfirmBody =>
      'Trenutni tekst najprije se sprema u povijest, pa se uvijek možeš '
      'vratiti.';
  @override
  String get historyRestoreConfirm => 'Vrati';
  @override
  String historyRestored(String when) => 'Vraćena verzija spremljena $when';
  @override
  String get historyRestoreFailed => 'Verzija se nije mogla vratiti';
  @override
  String get actionUndo => 'Poništi';
  @override
  String diffLineRange(int start, int end) => 'Retci $start–$end';
  @override
  String diffLineSingle(int line) => 'Redak $line';
  @override
  String diffUnchanged(int count) => switch ((count % 10, count % 100)) {
    (1, != 11) => '$count nepromijenjen redak',
    (2 || 3 || 4, < 12 || > 14) => '$count nepromijenjena retka',
    _ => '$count nepromijenjenih redaka',
  };
  @override
  String get historyTakeHunk => 'Vrati ovdje';
  @override
  String historyRestoreSelectedAction(int count) =>
      count == 1 ? 'Vrati 1 promjenu' : 'Vrati $count promjena';
  @override
  String get historyRestoreSelectedConfirmBody =>
      'Odabrane promjene vraćaju se na tekst ove verzije. Bilješka u trenutnom '
      'obliku prvo se čuva kao verzija, pa ovo možeš poništiti.';
  @override
  String get historyNoteChangedReloaded =>
      'Bilješka se promijenila dok si bio ovdje — usporedba je osvježena.';
  @override
  String get historyVersionsTitle => 'Broj čuvanih verzija';
  @override
  String get historyVersionsSubtitle => 'Za svaku bilješku';
  @override
  String historyVersionsValue(int count) => count == 0 ? 'Nijedna' : '$count';
  @override
  String get historyIntervalTitle => 'Nova verzija najviše svakih';
  @override
  String get historyIntervalSubtitle =>
      'Dok pišeš; početak uređivanja napomene uvijek sprema jednu';
  @override
  String get historyIntervalOff => 'Ne čuva se nijedna verzija';
  @override
  String historyIntervalValue(int minutes) => '$minutes min';
  @override
  String get settingsSectionTranscription => 'Transkripcija';
  @override
  String get transcriptionModelTitle => 'Model';
  @override
  String get transcriptionModelNone => 'Nijedan';
  @override
  String get transcriptionLanguageTitle => 'Jezik';
  @override
  String get transcriptionLanguageSubtitle =>
      'Jezik kojim se govori u tvojim snimkama. Odabrati ga je točnije nego '
      'ga prepoznavati.';
  @override
  String transcriptionLanguageApp(String language) =>
      'Kao aplikacija ($language)';
  @override
  String get transcriptionLanguageDetect => 'Prepoznaj automatski';
  @override
  String get transcriptionModelsTitle => 'Modeli transkripcije';
  @override
  String transcriptionModelsUsed(String size) => 'Zauzeto $size';
  @override
  String get transcriptionModelsInstalled => 'Preuzeti';
  @override
  String get transcriptionModelsDownloading => 'Preuzimanje';
  @override
  String get transcriptionModelsAvailable => 'Dostupni';
  @override
  String get transcriptionModelsFooter =>
      'Modeli ostaju u pohrani aplikacije na ovom uređaju. Ne kopiraju se u '
      'biblioteku i ne sinkroniziraju se.';
  @override
  String get transcriptionModelDefault => 'Zadano';
  @override
  String get transcriptionModelSlow => 'Spor';
  @override
  String get transcriptionModelHintTiny => 'Najbrži, najmanje točan';
  @override
  String get transcriptionModelHintBase => 'Dobar omjer brzine i točnosti';
  @override
  String get transcriptionModelHintSmall => 'Točniji, oko 3× sporiji';
  @override
  String get transcriptionModelHintMedium => 'Vrlo točan, spor na telefonu';
  @override
  String get transcriptionModelHintLarge => 'Najtočniji, treba puno memorije';
  @override
  String transcriptionModelDeleteTitle(String model) =>
      'Izbrisati model $model?';
  @override
  String transcriptionModelDeleteBody(String size) =>
      'Oslobodit će se $size. Model možeš kasnije ponovno preuzeti.';
  @override
  String get downloadFailed =>
      'Preuzimanje nije uspjelo. Provjeri vezu i pokušaj ponovno.';
  @override
  String get actionRetry => 'Pokušaj ponovno';
  @override
  String get decimalSeparator => ',';
  @override
  String get downloadRetrying => 'Veza je prekinuta, ponovni pokušaj…';
  @override
  String downloadPaused(String progress) => 'Pauzirano na $progress';
  @override
  String get actionResume => 'Nastavi';
  @override
  String get audioTranscribe => 'Transkribiraj';
  @override
  String get audioTrim => 'Skrati';
  @override
  String get audioTrimWavOnly => 'Mogu se skratiti samo WAV isječci';
  @override
  String get audioTrimFailed => 'Isječak se nije mogao skratiti.';
  @override
  String get audioTrimReplaced => 'Zamijenjeno. Stari isječak je u smeću.';
  @override
  String get audioTranscriptNote => 'Spremi transkript kao bilješku';
  @override
  String audioTranscriptNoteExists(String name) =>
      '$name već postoji. Zamijeniti?';
  @override
  String get audioTranscriptNoteFailed => 'Bilješka se nije mogla spremiti.';
  @override
  String get audioTranscribeUnsupported => 'Na ovom uređaju samo WAV snimke';
  @override
  String get transcriptionQueued => 'U redu čekanja';
  @override
  String get transcriptionPreparing => 'Priprema zvuka…';
  @override
  String transcriptionRunning(int percent) => 'Transkripcija… $percent %';
  @override
  String transcriptionWaitingForModel(String model, int percent) =>
      'Preuzimanje modela $model · $percent %';
  @override
  String get transcriptionSaved => 'Transkripcija je dodana u opis';
  @override
  String get transcriptionNoSpeech => 'U ovoj snimci nije prepoznat govor';
  @override
  String get transcriptionFailed => 'Transkripcija nije uspjela';
  @override
  String get transcriptionPickModelTitle => 'Odaberi model';
  @override
  String get transcriptionPickModelBody =>
      'Transkripcija se izvodi na ovom uređaju i snimka se nikad ne šalje. '
      'Model se preuzima samo jednom.';
  @override
  String get transcriptionPickModelAction => 'Preuzmi i transkribiraj';
  @override
  String get transcriptionModelRecommended => 'Preporučeno';
  @override
  String get transcriptionExistingTitle => 'Ova snimka već ima opis';
  @override
  String get transcriptionExistingBody =>
      'Zamijeniti ga transkripcijom ili dodati transkripciju ispod?';
  @override
  String get transcriptionAppend => 'Dodaj ispod';
  @override
  String get transcriptionReplace => 'Zamijeni';
  @override
  String get settingsSectionSync => 'Sinkronizacija';
  @override
  String get syncNotConfigured => 'Nije postavljeno za ovu biblioteku';
  @override
  String get syncNeverSynced => 'Nikad sinkronizirano';
  @override
  String syncLastSynced(String when) => 'Sinkronizirano: $when';
  @override
  String get syncRunning => 'Sinkronizacija…';
  @override
  String syncScreenSubtitle(String library) => 'Biblioteka $library';
  @override
  String get syncUrlLabel => 'Adresa direktorija';
  @override
  String get syncUrlRequired => 'Unesite adresu poslužitelja';
  @override
  String get syncUrlHint =>
      'Direktorij mora postojati. Kopiraj adresu kako je '
      'prikazuje poslužitelj.';
  @override
  String get syncBackendWebdav => 'WebDAV poslužitelj';
  @override
  String get syncBackendFolder => 'Lokalna mapa';
  @override
  String get syncFolderLabel => 'Mapa';
  @override
  String get syncFolderChoose => 'Odaberi mapu…';
  @override
  String get syncFolderHint =>
      'Mapa na ovom uređaju koju drugi alat drži sinkroniziranom — Syncthing, '
      'Dropbox, OneDrive, Google Drive. Biblioteka se s njom sinkronizira kao '
      's poslužiteljem.';
  @override
  String get syncFolderRequired => 'Najprije odaberite mapu';
  @override
  String get syncHttpWarning =>
      'Nešifrirana veza: u redu preko VPN-a ili u lokalnoj mreži.';
  @override
  String get syncUserLabel => 'Korisnik';
  @override
  String get syncUserHint =>
      'Ostavi prazno ako poslužitelj ne traži vjerodajnice.';
  @override
  String get syncPasswordLabel => 'Lozinka';
  @override
  String get syncPasswordHint =>
      'Čuva se u spremištu ključeva ovog uređaja, nikad u '
      'datotekama biblioteke.';
  @override
  String get syncPasswordKeepHint =>
      'Ostavi prazno da zadržiš spremljenu lozinku.';
  @override
  String get syncShowPassword => 'Prikaži lozinku';
  @override
  String get syncHidePassword => 'Sakrij lozinku';
  @override
  String get syncTestAction => 'Testiraj vezu';
  @override
  String get syncTesting => 'Testiranje…';
  @override
  String get syncRetargetWarning =>
      'S novom adresom ili korisnikom sljedeća sinkronizacija '
      'počinje ispočetka, kao prva sinkronizacija.';
  @override
  String get syncTestOk => 'Veza radi';
  @override
  String get syncModeFull => 'Potpuni način';
  @override
  String get syncModeCompatible => 'Kompatibilni način';
  @override
  String syncTestOkSubtitle(String mode, int ms) => '$mode · $ms ms';
  @override
  String get syncCapBasic => 'Čitanje, pisanje i brisanje';
  @override
  String get syncCapEtags => 'Otisci datoteka (ETag)';
  @override
  String get syncCapNoEtags => 'Nema otisaka datoteka (ETag)';
  @override
  String get syncCapNoEtagsDetail =>
      'Uspoređujem veličinu i datum; u slučaju sumnje ponovno '
      'preuzimam';
  @override
  String get syncCapGuarded => 'Zaštićeno pisanje';
  @override
  String get syncCapUnguarded => 'Nezaštićeno pisanje';
  @override
  String get syncCapUnguardedDetail =>
      'Provjeravam datoteku na poslužitelju neposredno prije '
      'pisanja';
  @override
  String get syncCapMove => 'Preimenovanje bez ponovnog slanja';
  @override
  String get syncCapNoMove => 'Nema preimenovanja na poslužitelju';
  @override
  String get syncCapNoMoveDetail =>
      'Preimenovanje postaje brisanje i novo slanje';
  @override
  String get syncCompatibleNote =>
      'U kompatibilnom načinu sinkronizacija radi isto, uz '
      'nekoliko zahtjeva više.';
  @override
  String get syncTestInvalidUrl => 'Adresa nije valjana';
  @override
  String get syncTestInvalidUrlHint =>
      'Upiši adresu http:// ili https://, bez korisnika i '
      'lozinke u njoj.';
  @override
  String get syncTestOffline => 'Poslužitelj nije dostupan';
  @override
  String get syncTestOfflineHint =>
      'Je li VPN uključen? Adresa 10.x ili 192.168.x radi samo '
      'iz iste mreže.';
  @override
  String get syncTestAuth => 'Korisnik ili lozinka odbijeni';
  @override
  String get syncTestAuthHint => 'Provjeri ih pa testiraj ponovno.';
  @override
  String get syncTestNotFound => 'Direktorij ne postoji';
  @override
  String get syncTestNotFoundHint =>
      'Kreiraj ga na poslužitelju ili ispravi adresu.';
  @override
  String get syncTestUnsupported => 'Nije WebDAV direktorij';
  @override
  String get syncTestUnsupportedHint =>
      'Poslužitelj odgovara, ali ne kao WebDAV.';
  @override
  String get syncTestFailed => 'Test nije uspio';
  @override
  String get syncSaveFailed =>
      'Postavke nisu spremljene: lozinku ovdje nije bilo moguće spremiti.';
  @override
  String get syncTestCertificate => 'Certifikat nije pouzdan';
  @override
  String get syncTestCertificateHint =>
      'Certifikat se ne može provjeriti. Vjeruj mu samo ako se njegov otisak '
      'podudara s onim koji prikazuje poslužitelj.';
  @override
  String get syncCertTrustTitle => 'Vjerovati ovom certifikatu?';
  @override
  String syncCertTrustBody(String host, String fingerprint) =>
      'Certifikat za $host se ne može provjeriti.\n\nSHA-256 '
      'otisak:\n$fingerprint\n\nVjeruj mu samo ako je to certifikat koji '
      'očekuješ. Niman prihvaća samo ovaj certifikat za ovo odredište i '
      'nijedan drugi.';
  @override
  String get syncCertTrustAction => 'Vjeruj ovom certifikatu';
  @override
  String get syncCertTrustedTitle => 'Certifikat pouzdan';
  @override
  String syncCertTrustedSubtitle(String fingerprint) => 'SHA-256 $fingerprint';
  @override
  String get syncCertForgetTitle => 'Zaboraviti ovaj certifikat?';
  @override
  String get syncCertForgetBody =>
      'Ovo odredište ponovno se provjerava prema spremištu certifikata uređaja '
      'i samopotpisani certifikat morat će se još jednom potvrditi. Ništa se '
      'drugo ne mijenja.';
  @override
  String get syncCertForgetAction => 'Zaboravi';
  @override
  String get syncNowAction => 'Sinkroniziraj sada';
  @override
  String get syncSectionServer => 'Poslužitelj';
  @override
  String get syncServerRow => 'Adresa, korisnik i lozinka';
  @override
  String get syncRetestTitle => 'Ponovno testiraj poslužitelj';
  @override
  String syncProbedAgo(String when) => 'Zadnji test: $when';
  @override
  String get syncDisconnectTitle => 'Odspoji ovu biblioteku';
  @override
  String get syncDisconnectSubtitle =>
      'Datoteke ostaju ovdje i na poslužitelju';
  @override
  String get syncDisconnectConfirmTitle => 'Odspojiti sinkronizaciju?';
  @override
  String get syncDisconnectConfirmBody =>
      'Ova se biblioteka prestaje sinkronizirati na ovom '
      'uređaju. Nijedna datoteka se ne briše, ni ovdje ni na '
      'poslužitelju. Ako je ponovno povežeš, prva sinkronizacija '
      'počinje ispočetka.';
  @override
  String get syncDisconnectConfirm => 'Odspoji';
  @override
  String get syncFirstTitle => 'Prva sinkronizacija';
  @override
  String get syncFirstIntro =>
      'Biblioteka je uspoređena s direktorijem na poslužitelju:';
  @override
  String get syncFirstUpload => 'Za slanje';
  @override
  String get syncFirstDownload => 'Za preuzimanje';
  @override
  String get syncFirstBoth => 'Na obje strane';
  @override
  String get syncFirstBothHint =>
      'Iste: bez prijenosa. Različite: za rješavanje';
  @override
  String get syncFirstNoDelete =>
      'Prva sinkronizacija ništa ne briše, ni ovdje ni na '
      'poslužitelju.';
  @override
  String get syncStartAction => 'Pokreni';
  @override
  String syncMassTrashTitle(int count) => count % 10 == 1 && count % 100 != 11
      ? 'Premjestiti $count datoteku u korpu?'
      : count % 10 >= 2 &&
            count % 10 <= 4 &&
            (count % 100 < 12 || count % 100 > 14)
      ? 'Premjestiti $count datoteke u korpu?'
      : 'Premjestiti $count datoteka u korpu?';
  @override
  String syncMassTrashBody(int count, int total) =>
      'Sinkronizirane datoteke kojih nema na poslužitelju: '
      '$count od $total. Obično to znači pogrešnu adresu, disk '
      'NAS-a koji nije montiran ili direktorij ispražnjen '
      'greškom.';
  @override
  String get syncMassTrashHint =>
      'Ako si ih stvarno obrisao na drugom uređaju, potvrdi: '
      'ovdje idu u korpu.';
  @override
  String get syncMassTrashConfirm => 'Premjesti u korpu';
  @override
  String syncMassDeleteTitle(int count) => count % 10 == 1 && count % 100 != 11
      ? 'Obrisati $count datoteku s poslužitelja?'
      : count % 10 >= 2 &&
            count % 10 <= 4 &&
            (count % 100 < 12 || count % 100 > 14)
      ? 'Obrisati $count datoteke s poslužitelja?'
      : 'Obrisati $count datoteka s poslužitelja?';
  @override
  String syncMassDeleteBody(int count, int total) =>
      'Sinkronizirane datoteke kojih ovdje nema: $count od '
      '$total. Ako ih nisi obrisao, odustani i provjeri '
      'direktorij biblioteke.';
  @override
  String get syncMassDeleteConfirm => 'Obriši s poslužitelja';
  @override
  String get syncStageConnecting => 'Povezivanje s poslužiteljem…';
  @override
  String get syncStageComparing => 'Usporedba s poslužiteljem…';
  @override
  String syncStageApplying(int done, int total) =>
      'Sinkronizacija · $done od $total';
  @override
  String get syncStatusWarnings => 'Sinkronizirano s upozorenjima';
  @override
  String syncConflictsHeader(int count) =>
      'Promijenjeno ovdje i na poslužitelju · $count';
  @override
  String get syncConflictHint => 'Nijedna verzija nije dirana';
  @override
  String get syncResolveAction => 'Riješi';
  @override
  String syncFailuresHeader(int count) => 'Nije sinkronizirano · $count';
  @override
  String get syncFailuresHint => 'Novi pokušaj pri sljedećoj sinkronizaciji';
  @override
  String get syncAbortAuth => 'Poslužitelj je odbio lozinku';
  @override
  String get syncAbortMissingPassword => 'Nema spremljene lozinke';
  @override
  String get syncAbortOffline => 'Poslužitelj nije dostupan';
  @override
  String get syncAbortRemoteMissing =>
      'Direktorij na poslužitelju više ne postoji';
  @override
  String get syncAbortUnsupported => 'Poslužitelj više ne radi kao WebDAV';
  @override
  String get syncAbortFailed => 'Sinkronizacija nije uspjela';
  @override
  String get syncAbortNotConfirmed => 'Sinkronizacija otkazana';
  @override
  String get syncAbortNothingTouched =>
      'Nijedna datoteka nije dirana. Tvoje promjene ostaju ovdje '
      'do sljedeće uspješne sinkronizacije.';
  @override
  String syncLastSuccess(String when) =>
      'Zadnja uspješna sinkronizacija: $when';
  @override
  String get syncNoSuccessYet => 'Još nema uspješne sinkronizacije';
  @override
  String get syncUpdatePasswordAction => 'Ažuriraj lozinku';
  @override
  String get syncRetryAction => 'Pokušaj ponovno';
  @override
  String get syncOpenSettingsAction => 'Postavke';
  @override
  String syncTrashedSnack(int count) => count % 10 == 1 && count % 100 != 11
      ? 'Sinkronizirano · $count datoteka obrisana drugdje je u '
            'korpi'
      : count % 10 >= 2 &&
            count % 10 <= 4 &&
            (count % 100 < 12 || count % 100 > 14)
      ? 'Sinkronizirano · $count datoteke obrisane drugdje su u '
            'korpi'
      : 'Sinkronizirano · $count datoteka obrisanih drugdje je u '
            'korpi';
  @override
  String syncConflictsSnack(int count) => count % 10 == 1 && count % 100 != 11
      ? 'Sinkronizirano · $count sukob za rješavanje'
      : 'Sinkronizirano · $count sukoba za rješavanje';
  @override
  String get syncShowAction => 'Prikaži';
  @override
  String get syncConflictTitle => 'Riješi sukob';
  @override
  String get syncConflictBinary =>
      'Nije tekstualna datoteka: odaberi koju kopiju zadržati.';
  @override
  String get syncConflictKeepNote =>
      'Kopija koju ne zadržiš ostaje u povijesti napomene.';
  @override
  String get syncKeepLocal => 'Zadrži s ovog uređaja';
  @override
  String get syncKeepRemote => 'Zadrži s poslužitelja';
  @override
  String get syncConflictLoadFailed => 'Nije moguće pročitati obje verzije';
  @override
  String get syncResolveFailed => 'Sukob nije moguće riješiti';
  @override
  String get syncResolved => 'Sukob riješen';
  @override
  String get syncConflictMoved =>
      'Jedna se od verzija u međuvremenu promijenila: sukob je ponovno '
      'učitan, odaberite ponovno.';
  @override
  String get syncSectionWhen => 'Kada sinkronizirati';
  @override
  String get syncAutoTitle => 'Automatski';
  @override
  String get syncAutoSubtitle =>
      'Nakon uređivanja, pri otvaranju i u razmacima';
  @override
  String get syncIntervalTitle => 'Provjeri poslužitelj svakih';
  @override
  String get syncIntervalSubtitle => 'Samo dok je aplikacija otvorena';
  @override
  String get syncIntervalDialogBody =>
      'Da vidiš promjene napravljene na drugim uređajima dok je aplikacija '
      'otvorena. Uz „Nikad”, samo nakon uređivanja i pri otvaranju.';
  @override
  String syncIntervalMinutes(int count) => switch ((count % 10, count % 100)) {
    (1, != 11) => '$count minuta',
    (2 || 3 || 4, < 12 || > 14) => '$count minute',
    _ => '$count minuta',
  };
  @override
  String get syncIntervalNever => 'Nikad';
  @override
  String get syncWifiOnlyTitle => 'Samo Wi-Fi';
  @override
  String get syncWifiOnlySubtitle =>
      'Na mobilnim podacima sinkroniziraj samo ručno';
  @override
  String syncPendingChanges(int count) => switch ((count % 10, count % 100)) {
    (1, != 11) => '$count promjena čeka',
    (2 || 3 || 4, < 12 || > 14) => '$count promjene čekaju',
    _ => '$count promjena čeka',
  };
  @override
  String syncRetryIn(String wait) => 'novi pokušaj za $wait';
  @override
  String syncWaitSeconds(int seconds) => '$seconds s';
  @override
  String syncWaitMinutes(int minutes) => '$minutes min';
  @override
  String get syncWaitingForWifi => 'Čeka se Wi-Fi';
  @override
  String get syncWaitingForNetwork => 'Čeka se veza';
  @override
  String get syncMobileDataHint =>
      '„Sinkroniziraj sada” ipak koristi mobilne podatke.';
  @override
  String get syncQueueKeptHint =>
      'Promjene ostaju ovdje, čak i ako zatvoriš aplikaciju, i same odlaze '
      'kada poslužitelj odgovori.';
  @override
  String get syncAutoPaused => 'Automatska sinkronizacija je pauzirana';
  @override
  String get syncPausedAuthHint =>
      'Nastavlja se kada ažuriraš lozinku ili sinkroniziraš ručno.';
  @override
  String get syncPausedServerHint =>
      'Nastavlja se kada ispraviš adresu ili sinkroniziraš ručno.';
  @override
  String get syncPausedConfirmHint =>
      '„Sinkroniziraj sada” pokazuje što bi bilo uklonjeno i prvo pita.';
  @override
  String get syncNeedsConfirmation => 'Čeka tvoju potvrdu';
  @override
  String get syncMergeIntro =>
      'Izmjene koje se ne preklapaju već su spojene; gdje se preklapaju, '
      'odaberi što zadržati.';
  @override
  String get syncMergeClean =>
      'Dvije se verzije spajaju same: ništa se ne preklapa.';
  @override
  String get syncMergeNoBase =>
      'Nema zajedničke verzije za spajanje: gdje god se dvije kopije '
      'razlikuju, biraš ti.';
  @override
  String syncMergeOverlap(int index, int total) =>
      'Preklapanje $index od $total';
  @override
  String get syncMergeFromLocal => 'S ovog uređaja';
  @override
  String get syncMergeFromRemote => 'S poslužitelja';
  @override
  String get syncMergeRemovedLines => 'Uklonjeni retci';
  @override
  String get syncMergeAbsentLines => 'Nema u ovoj kopiji';
  @override
  String get syncMergeKeepLocal => 'Moji';
  @override
  String get syncMergeKeepRemote => 'Poslužitelj';
  @override
  String get syncMergeKeepBoth => 'Oba';
  @override
  String get syncMergeSave => 'Spremi spajanje';
  @override
  String get syncMergeKeepWhole => 'Ili zadrži jednu cijelu kopiju';

  // The welcome deck and the guided tour (#308).

  @override
  String get welcomeSkip => 'Preskoči';
  @override
  String get welcomeNext => 'Dalje';
  @override
  String get welcomeBack => 'Natrag';
  @override
  String get welcomeStart => 'Počni pisati';
  @override
  String get welcomeClose => 'Zatvori';
  @override
  String get welcomeNotesTitle => 'Tvoje su bilješke datoteke';
  @override
  String get welcomeNotesBody =>
      'Jedna bilješka je jedna .md datoteka, u mapama koje odabereš. Bez '
      'računa i bez našeg formata: tvoje su i bez Nimana, a '
      'sinkroniziraju se s tvojim poslužiteljem.';
  @override
  String get welcomeModesTitle => 'Piši kako ti odgovara';
  @override
  String get welcomeModesBody =>
      'Gledaj bilješku oblikovanu već dok pišeš ili piši njezin '
      'Markdown. S [[ povezuješ drugu bilješku; formule i dijagrami '
      'crtaju se sami.';
  @override
  String get welcomeKindsTitle => 'Bilješka može biti i više';
  @override
  String get welcomeKindsBody =>
      'Popis za kupnju, ploča, špil kartica, prezentacija. Mijenja se '
      'samo prikaz: datoteka ostaje bilješka.';
  @override
  String get welcomeWorkTitle => 'Prihvati se nečeg velikog';
  @override
  String get welcomeWorkBody =>
      'Projekt drži na okupu roman, tečaj, završni rad ili softver. Na '
      'ploči raspoređuješ bilješke i slike i povezuješ ih strelicama.';
  @override
  String get welcomeReadTitle => 'Čitaj i uči';
  @override
  String get welcomeReadBody =>
      'PDF-ovi, knjige i stripovi otvaraju se ondje gdje je čitanje '
      'stalo. Ono što istakneš ide u bilješku i može postati kartice za '
      'ponavljanje.';
  @override
  String get welcomeDaysTitle => 'Drži dane na oku';
  @override
  String get welcomeDaysBody =>
      'Zadaci s rokovima i podsjetnicima, bilješka na dan u dnevniku, '
      'događaji u kalendaru. Početna skuplja ono što ti danas treba.';
  @override
  String get welcomeQuestionTitle => 'Jesi li već pisao Markdown?';
  @override
  String get welcomeQuestionNote =>
      'Ovo samo određuje kako aplikacija kreće. Svaki uređivač '
      'možeš uključiti ili isključiti u Postavke → Uređivač bilo '
      'kada.';
  @override
  String get welcomeAnswerNone => 'Nikad';
  @override
  String get welcomeAnswerNoneHint =>
      'Živi uređivač, a Markdown izvor se ne nudi dok ga ne '
      'uključiš.';
  @override
  String get welcomeAnswerSome => 'Malo';
  @override
  String get welcomeAnswerSomeHint =>
      'Živi uređivač otvara bilješke; Markdown izvor je jedan '
      'prekidač dalje.';
  @override
  String get welcomeAnswerFluent => 'Stalno';
  @override
  String get welcomeAnswerFluentHint =>
      'Markdown izvor, kako aplikacija dolazi.';
  @override
  String get welcomeTourOffer => 'Pokaži mi aplikaciju';
  @override
  String get welcomeTourOfferNote =>
      'Obilazak počinje kad je tvoja prva biblioteka otvorena, i '
      'pokazuje na prave kontrole.';
  @override
  String get welcomeDeckCommand => 'Što Niman zna';
  @override
  String get welcomeTourCommand => 'Kreni u obilazak';
  @override
  String get tourDone => 'Gotovo';
  @override
  String get tourOfferTitle => 'Da te provedem?';
  @override
  String get tourOfferBody =>
      'Nekoliko koraka kroz aplikaciju, pokazujući na prave '
      'kontrole. Možeš stati na bilo kojem koraku i kasnije '
      'nastaviti iz palete naredbi.';
  @override
  String get tourOfferYes => 'Pokaži mi';
  @override
  String get tourOfferNo => 'Ne sada';
  @override
  String get tourTreeTitle => 'Tvoja biblioteka';
  @override
  String get tourTreeBody =>
      'Ovo je mapa koju si odabrao, mapa po mapa. Sve što učiniš '
      'datoteci izvan Nimana pojavljuje se ovdje čim stigne.';
  @override
  String get tourCreateTitle => 'Stvori bilješku';
  @override
  String get tourCreateBody =>
      'Bilješke, popisi, glasovne bilješke, predlošci, direktoriji i brza '
      'napomena počinju ovdje.';
  @override
  String get tourNoteTitle => 'Jedna bilješka odjednom';
  @override
  String get tourNoteBody =>
      'Bilješka na zaslonu; one koje si otvorio ostaju u karticama '
      'iznad, a drugi se okvir može otvoriti pokraj u širokom '
      'prozoru.';
  @override
  String get tourModesTitle => 'Tri načina pisanja';
  @override
  String get tourModesBody =>
      'Piši Markdown izvor, piši ga onako kako se čita, ili ga '
      'čitaj — ovaj je prekidač po bilješci, a postavka biblioteke '
      'odlučuje što se otvara.';
  @override
  String get tourToolbarTitle => 'Alatna traka';
  @override
  String get tourToolbarBody =>
      'Oblikovanje u retku u kojem jesi, i iste radnje desnim '
      'klikom. Svaka konstrukcija koju Niman čita je u šalabahteru.';
  @override
  String get tourCheatsheetTitle => 'Svaka konstrukcija, zapisana pokraj';
  @override
  String get tourCheatsheetBody =>
      'Ovo je šalabahter. Svaki se primjer može kopirati, a Umetni '
      'ga stavlja u bilješku koju imaš otvorenu.';
  @override
  String get tourCheatsheetOpen => 'Otvori ga';
  @override
  String get tourDockTitle => 'Obris, oznake, povijest';
  @override
  String get tourDockBody =>
      'Obris bilješke, njezine oznake i prošle verzije, pokraj. Na '
      'telefonu izbornik bilješke otvara iste tri.';
  @override
  String get tourLibraryTitle => 'Izbornik biblioteke';
  @override
  String get tourLibraryBody =>
      'Tvoja biblioteka ima ime na vrhu trake. Njezin izbornik otvara '
      'drugu biblioteku, prikazuje sinkronizaciju, uvozi direktorij i '
      'zatvara ovu.';
  @override
  String get tourPlacesBody =>
      'Početna, Bilješke, Zadaci, Dnevnik, Knjige, Učenje, Projekti i '
      'Statistika, svako sa svojim imenom. Desni klik na jedno otvara '
      'njegov izbornik: otvori ga uz bilješke ili ga sakrij iz trake.';
  @override
  String get tourBarBody =>
      'Četiri mjesta koja najviše koristiš; biraju se u Postavke → '
      'Navigacija. Ostala su pod Više.';
  @override
  String get tourColumnTitle => 'Stupac za svako mjesto';
  @override
  String get tourColumnBody =>
      'Uz bilješke svako mjesto ima svoj stupac: stablo Bilješki, prikaze '
      'Zadataka, mjesec Dnevnika, police Knjiga, špilove Učenja. Pritisak '
      'na mjesto na kojem si prikazuje ga ili skriva.';
  @override
  String get tourSearchBody =>
      'Bilješke, zadaci, naredbe i postavke u jednoj pretrazi: upiši da '
      'skočiš na jedno od njih ili ga pokreneš.';
  @override
  String get tourCreatePhoneBody =>
      'Plus otvara list Novo: bilješku, zadatak, događaj, današnji unos u '
      'dnevnik i ostalo. Zadržan radi ono čemu je mjesto namijenjeno.';
  @override
  String get tourMoreBody =>
      'Mjesta koja traka izostavlja, zatim biblioteka — promjena, '
      'sinkronizacija, uvoz, korpa — i Postavke.';
  @override
  String get tourNotePhoneBody =>
      'Bilješka na zaslonu. Otvorene bilješke ostaju otvorene: broj na '
      'njezinoj traci otvara njihov popis.';
  @override
  String welcomePageOf(int page, int of) => '$page od $of';

  // Cascading a checklist tick (#326).

  @override
  String get cascadeChecklistTitle => 'Označi ugniježđene kućice';
  @override
  String get cascadeChecklistSubtitle =>
      'Označavanje kućice označava i one ugniježđene ispod. '
      'Odznačavanje ih ostavlja kakve jesu.';
  @override
  String get linkPreviewTitle => 'Pregled poveznica';
  @override
  String get linkPreviewSubtitle =>
      'Zadržite pokazivač iznad poveznice u prikazu čitanja ili držite Ctrl '
      '(⌘ na Macu) iznad nje u uredniku da biste u maloj kartici vidjeli '
      'napomenu na koju vodi. Na zaslonu osjetljivom na dodir dugo '
      'pritisnite poveznicu u prikazu čitanja.';
  @override
  String get linkPreviewOpen => 'Otvori';

  // Rebuilding the index file (#368).

  @override
  String get rebuildIndexTitle => 'Ponovno izgradi indeks';

  // What the template checker says in the editor (T-TPL-09).

  @override
  String templateHintDidYouMean(String fix) => 'Jeste li mislili $fix?';
  @override
  String get templateHintNoFix =>
      'Nema predloženog ispravka — tekst ostaje kako je napisan.';
  @override
  String get templateHintFixAction => 'Ispravi';
  @override
  String get templateHintDismissAction => 'Odbaci';
  @override
  String templateProblems(int count) => count % 10 == 1 && count % 100 != 11
      ? '$count problem u ovom predlošku'
      : '$count problema u ovom predlošku';
  // The wikilink panel (#475) and the two book forms it offers after `#`.

  @override
  String wikilinkHeadingsIn(String named) => 'Naslovi u $named';
  @override
  String wikilinkBlocksIn(String named) => 'Blokovi u $named';
  @override
  String get wikilinkHeadingsEverywhere => 'Naslovi u cijeloj knjižnici';
  @override
  String get wikilinkBlocksEverywhere => 'Blokovi u cijeloj knjižnici';
  @override
  String wikilinkPlacesIn(String named) => 'Mjesta u $named';
  @override
  String get wikilinkThisNote => 'ova napomena';
  @override
  String wikilinkNoMatchHeading(String query) =>
      'Nijedan naslov se ne podudara s „$query”.';
  @override
  String wikilinkNoMatchBlock(String query) =>
      'Nijedan blok se ne podudara s „$query”.';
  @override
  String wikilinkNoMatchNote(String query) =>
      'Nijedna napomena se ne podudara s „$query”.';
  @override
  String wikilinkNoMatchFile(String query) =>
      'Nijedna datoteka ne odgovara „$query”.';
  @override
  String get wikilinkNoHeading => 'ova napomena nema naslov s tim imenom';
  @override
  String get wikilinkNoBlock => 'ova napomena nema blok s tim ID-om';
  @override
  String get wikilinkNoHeadingAnywhere =>
      'nijedna napomena u knjižnici nema takav naslov';
  @override
  String get wikilinkNoBlockAnywhere =>
      'nijedna napomena u knjižnici nema blok s tim ID-om';
  @override
  String get wikilinkNoNote => 'ništa u knjižnici nema to ime ni alias';
  @override
  String wikilinkAlias(String alias) => 'alias $alias';
  @override
  String get wikilinkBookNote =>
      'Stranica se odabire, ne imenuje iz popisa: upišite njezin broj.';
  @override
  String get wikilinkFooterMove => 'pomakni';
  @override
  String get wikilinkFooterOr => 'ili';
  @override
  String get wikilinkFooterInsert => 'umetni';
  @override
  String get wikilinkFooterClose => 'zatvori';
  @override
  String get suggesterPageHint => 'upišite broj';
  @override
  String get suggesterChapterHint => 'imenujte datoteku u knjizi';

  // What the template checker found, as the hint writes it (T-TPL-09).

  @override
  String get templateProblemUnclosedBraces =>
      'otvorene vitičaste zagrade bez zatvaranja: ništa ne zatvara ovaj '
      'zamjenski znak';
  @override
  String get templateProblemEmptyPlaceholder =>
      'prazan zamjenski znak: nema imena među vitičastim zagradama';
  @override
  String templateProblemUnknownPlaceholder(String name) =>
      'nepoznat zamjenski znak „$name”';
  @override
  String templateProblemAskNoLabel(String name) =>
      '„$name” nema oznaku: ništa ne pita, a zamjenski znak ostaje na mjestu';
  @override
  String templateProblemCounterNoName(String name) =>
      '„$name” nema ime: ništa ne broji, a zamjenski znak ostaje na mjestu';
  @override
  String templateProblemCursorFilters(String name) =>
      '„$name” ne prima filtre: pokazivač se ne postavlja, a zamjenski znak '
      'ostaje na mjestu';
  @override
  String get templateProblemUnclosedQuote =>
      'nezatvoren navodnik u formatu datuma: sve nakon njega čita se kao '
      'običan '
      'tekst';
  @override
  String templateProblemUnknownDateToken(String token) =>
      'nepoznat token datuma „$token”';
  @override
  String get templateProblemEmptyFilter =>
      'prazan filtar: nema imena nakon „|”';
  @override
  String templateProblemDateMove(String filter, String formats) =>
      '„$filter” pomiče datum: pomak primaju samo $formats, i to samo prije '
      'bilo kojeg drugog filtra';
  @override
  String templateProblemNotADateMove(String filter) =>
      '„$filter” nije pomak datuma: pomak su broj i jedinica, kao „+7d” ili '
      '„-1w”';
  @override
  String templateProblemSnapUnit(String filter, String units, String unit) =>
      '„$filter” prikvačuje na $units, a ne na „$unit”';
  @override
  String templateProblemPadWidth(String filter, String argument) =>
      '„$filter” treba broj za svoju širinu, a „$argument” to nije';
  @override
  String templateProblemUnknownFilter(String name) => 'nepoznat filtar „$name”';
  @override
  String get diagramTitle => 'Dijagram';

  @override
  String get fullScreen => 'Cijeli zaslon';
  @override
  String get commandInsertDiagram => 'Umetni dijagram…';

  @override
  String get toolbarDiagram => 'Dijagram';

  @override
  String diagramAllKinds(int count) => 'Svih $count vrsta';

  @override
  String get diagramCommonKinds => 'Uobičajene vrste';

  @override
  String diagramOpensBuilder(String kind) => '$kind, otvara alat za izradu';

  @override
  String diagramInsertsStarter(String kind) => '$kind, umeće predložak';

  @override
  String get diagramKindFlowchart => 'Dijagram toka';

  @override
  String get diagramHintFlowchart => 'Koraci i odluke';

  @override
  String get diagramKindSequence => 'Dijagram slijeda';

  @override
  String get diagramHintSequence => 'Poruke redom';

  @override
  String get diagramKindPie => 'Kružni dijagram';

  @override
  String get diagramHintPie => 'Udjeli cjeline';

  @override
  String get diagramKindGantt => 'Gantt';

  @override
  String get diagramHintGantt => 'Zadaci po datumima';

  @override
  String get diagramKindMindMap => 'Mentalna mapa';

  @override
  String get diagramHintMindMap => 'Ideje oko korijena';

  @override
  String get diagramKindTimeline => 'Vremenska crta';

  @override
  String get diagramHintTimeline => 'Događaji redom';

  @override
  String get diagramKindClass => 'Dijagram klasa';

  @override
  String get diagramHintClass => 'Tipovi i odnosi';

  @override
  String get diagramKindState => 'Dijagram stanja';

  @override
  String get diagramHintState => 'Stanja i prijelazi';

  @override
  String get diagramKindEr => 'ER dijagram';

  @override
  String get diagramHintEr => 'Entiteti i odnosi';

  @override
  String get diagramKindC4 => 'C4';

  @override
  String get diagramHintC4 => 'Ljudi i sustavi';

  @override
  String get diagramKindRequirement => 'Zahtjevi';

  @override
  String get diagramHintRequirement => 'Potrebe i ispunjenje';

  @override
  String get diagramKindJourney => 'Korisnički put';

  @override
  String get diagramHintJourney => 'Tijek jednog zadatka';

  @override
  String get diagramKindGitGraph => 'Git graf';

  @override
  String get diagramHintGitGraph => 'Grane i commitovi';

  @override
  String get diagramKindKanban => 'Kanban';

  @override
  String get diagramHintKanban => 'Kartice u stupcima';

  @override
  String get diagramKindQuadrant => 'Kvadrant';

  @override
  String get diagramHintQuadrant => 'Točke na dvije osi';

  @override
  String get diagramKindXyChart => 'XY dijagram';

  @override
  String get diagramHintXyChart => 'Stupci i linije';

  @override
  String get diagramKindSankey => 'Sankey';

  @override
  String get diagramHintSankey => 'Tokovi između čvorova';

  @override
  String get diagramKindBlock => 'Blokovi';

  @override
  String get diagramHintBlock => 'Blokovi u rešetki';

  @override
  String get diagramKindPacket => 'Paket';

  @override
  String get diagramHintPacket => 'Polja po bitovima';

  @override
  String get diagramKindRadar => 'Radar';

  @override
  String get diagramHintRadar => 'Krivulje preko osi';

  @override
  String get diagramKindTreemap => 'Treemap';

  @override
  String get diagramHintTreemap => 'Stablo kao površine';

  @override
  String get diagramKindArchitecture => 'Arhitektura';

  @override
  String get diagramHintArchitecture => 'Servisi i veze';

  @override
  String get commandExpandSelection => 'Proširi odabir';

  @override
  String get commandShrinkSelection => 'Suzi odabir';

  @override
  String get commandGoToHeading => 'Idi na naslov';

  @override
  String get commandGoToLine => 'Idi na redak';

  @override
  String get commandNextHeading => 'Sljedeći naslov';

  @override
  String get commandPreviousHeading => 'Prethodni naslov';

  @override
  String get commandToggleFold => 'Sažmi ili proširi';

  @override
  String get commandFoldAll => 'Sažmi sve';

  @override
  String get commandUnfoldAll => 'Proširi sve';

  @override
  String goToLineHint(int line, int lines) =>
      'Redak $line od $lines. Upišite broj retka ili redak:stupac.';

  @override
  String get commandInsertTemplate => 'Umetni predložak';
  @override
  String get commandInsertColumns => 'Umetni stupce';

  @override
  String get commandInsertEisenhower => 'Umetni Eisenhowerovu matricu';

  @override
  String get eisenhowerMatrix => 'Eisenhowerova matrica';

  @override
  String get commandInsertMindMap => 'Umetni mentalnu mapu';

  @override
  String get commandConvertListToMindMap => 'Pretvori popis u mentalnu mapu';
  @override
  String get commandMoveLineUp => 'Pomakni redak gore';
  @override
  String get commandMoveLineDown => 'Pomakni redak dolje';
  @override
  String get commandDuplicateLineUp => 'Dupliciraj redak prema gore';
  @override
  String get commandDuplicateLineDown => 'Dupliciraj redak prema dolje';
  @override
  String get commandDeleteLine => 'Izbriši redak';
  @override
  String get commandInsertLineBelow => 'Umetni redak ispod';
  @override
  String get commandInsertLineAbove => 'Umetni redak iznad';
  @override
  String get commandSelectLine => 'Odaberi redak';

  @override
  String get commandFormatTable => 'Formatiraj tablicu';
  @override
  String get commandGoToMatchingBracket => 'Idi na odgovarajuću zagradu';
  @override
  String get commandToggleComment => 'Uključi/isključi komentar';
  @override
  String get commandJoinLines => 'Spoji retke';
  @override
  String get commandUpperCase => 'Pretvori u velika slova';
  @override
  String get commandLowerCase => 'Pretvori u mala slova';
  @override
  String get commandTitleCase => 'Pretvori u velika početna slova';
  @override
  String get commandSortLinesAscending => 'Sortiraj retke uzlazno';
  @override
  String get commandSortLinesDescending => 'Sortiraj retke silazno';
  @override
  String get toolMindMapSubtitle =>
      'Zamjenjuje popis na pokazivaču mentalnom mapom';

  @override
  String get toolMindMapNeedsList => 'Pokazivač nije na popisu';

  @override
  String get toolEisenhowerSubtitle => 'Mreža hitnih i važnih zadataka';

  @override
  String get eisenhowerUrgent => 'Hitno';

  @override
  String get eisenhowerNotUrgent => 'Nije hitno';

  @override
  String get eisenhowerImportant => 'Važno';

  @override
  String get eisenhowerNotImportant => 'Nije važno';

  @override
  String get toolNeedsEditor => 'Bilješka nije otvorena u uređivaču';

  @override
  String ocrEngineName(String version) => 'Tesseract $version';

  @override
  String get settingsSectionTextRecognition => 'Prepoznavanje teksta';

  @override
  String get ocrIntro =>
      'Čita tekst skeniranih PDF-ova i slika u bilješku pokraj '
      'njih. Sve radi na ovom uređaju: pogon i svaki jezik '
      'preuzimaju se jednom, kad prvi put zatrebaju.';

  @override
  String get ocrEngineTitle => 'Pogon';

  @override
  String get ocrEngineSystem => 'Biblioteka sustava';

  @override
  String get ocrEngineBundled => 'Uključen u aplikaciju';

  @override
  String get ocrEngineUnavailable => 'Nema pogona za ovaj uređaj';

  @override
  String get ocrEngineDeleteTitle => 'Izbrisati pogon?';

  @override
  String get ocrQualityTitle => 'Kvaliteta';

  @override
  String get ocrQualityFast => 'Brza';

  @override
  String get ocrQualityBest => 'Najbolja';

  @override
  String get ocrQualityHint =>
      'Brza: 1–4 MB po jeziku, hitra na svakom uređaju. Najbolja: '
      '10–15 MB po jeziku, bolja na teškim skenovima, dva do tri '
      'puta sporija. Svaka kvaliteta ima svoje jezike.';

  @override
  String get ocrLanguageTitle => 'Zadani jezik';

  @override
  String get ocrAlsoTitle => 'Drugi jezik';

  @override
  String get ocrAlsoSubtitle => 'Za stranice na kojima se miješaju dva jezika';

  @override
  String get ocrAlsoNone => 'Nijedan';

  @override
  String ocrOnDevice(String size) => 'Na ovom uređaju · $size';

  @override
  String get ocrOtherLanguages => 'Ostali jezici';

  @override
  String ocrSearchLanguages(int count) => 'Pretraži $count jezika';

  @override
  String get ocrLanguageDefault => 'Zadani';

  @override
  String ocrLanguageDeleteTitle(String language) => 'Izbrisati $language?';

  @override
  String ocrDeleteBody(String size) =>
      'Oslobodit će se $size. Datoteka će se ponovno preuzeti kad '
      'je prepoznavanje teksta zatreba.';

  @override
  String get ocrRecognizeAction => 'Prepoznaj tekst';

  @override
  String get ocrPagesTitle => 'Stranice';

  @override
  String ocrPagesAll(int count) => 'Sve ($count)';

  @override
  String ocrPagesThis(int page) => 'Ova stranica ($page)';

  @override
  String get ocrPagesFrom => 'Od';

  @override
  String get ocrPagesTo => 'do';

  @override
  String get ocrSavedAs => 'Sprema se kao';

  @override
  String get ocrSavedAsHint =>
      'Bilješka pokraj datoteke, jedan odjeljak po stranici. '
      'Pretraživanje je pronalazi kao svaku bilješku.';

  @override
  String get ocrPdfHasText =>
      'Ovaj PDF već sadrži tekst: možda ga ne treba prepoznavati.';

  @override
  String ocrNeedsDownload(String size) => 'Najprije preuzimanje od $size';

  @override
  String get ocrNeedsDownloadHint => 'Samo jednom: zatim radi izvanmrežno.';

  @override
  String get ocrDownloadAndRecognize => 'Preuzmi i prepoznaj';

  @override
  String ocrRecognizing(int page, int total) =>
      'Prepoznavanje str. $page od $total';

  @override
  String get ocrPreparing => 'Preuzima se ono što treba prepoznavanju…';

  @override
  String ocrRecognized(int words) => 'Tekst prepoznat · riječi: $words';

  @override
  String get ocrOpenText => 'Otvori tekst';

  @override
  String get ocrFailed => 'Prepoznavanje teksta nije uspjelo';

  @override
  String get commandNeedOcrFile => 'Treba PDF ili slika na zaslonu';

  @override
  String get ocrTextTitle => 'Tekst';

  @override
  String get ocrScanTitle => 'Sken';

  @override
  String get ocrOpenAsNote => 'Otvori kao bilješku';

  @override
  String get ocrShowText => 'Prikaži tekst';

  @override
  String get ocrHideText => 'Sakrij tekst';

  @override
  String get ocrCopyText => 'Kopiraj';
  @override
  String get ocrAreaTitle => 'Prepoznati tekst';
  @override
  String get ocrAreaAction => 'Tekst područja';
  @override
  String get ocrAreaNothing => 'Tekst nije pronađen.';

  @override
  String ocrLostPlaces(int page, int lines) =>
      'str. $page: retci bez mjesta na skenu: $lines. Bilješke se '
      'ondje vežu uz cijelu stranicu.';

  @override
  String ocrRecognizeAgain(int page) => 'Ponovno prepoznaj str. $page';

  @override
  String get captureWebPage => 'Spremi web-stranicu';

  @override
  String get capturePageField => 'Stranica';

  @override
  String get captureFromClipboard => 'Preuzeto iz međuspremnika.';

  @override
  String get captureInvalidUrl => 'Web-adresa počinje s http:// ili https://.';

  @override
  String get captureRead => 'Pročitaj';

  @override
  String get captureDownloading => 'Preuzimanje…';

  @override
  String captureDownloaded(String size) => 'Preuzeto · $size';

  @override
  String captureFewWords(int words) => 'Pronađeno samo riječi: $words';

  @override
  String get captureRunningBrowser => 'Stranica se pokreće u pregledniku…';

  @override
  String get captureBrowserPrivacy =>
      'Preglednik radi skriveno, s vlastitim profilom koji se poslije briše: '
      'vaš preglednik i njegove prijave ostaju netaknuti.';

  @override
  String get captureReadInBrowser =>
      'Pročitano nakon pokretanja stranice u pregledniku';

  @override
  String get captureNoArticle =>
      'Članak nije pronađen: napomena zadržava naslov, opis i poveznicu.';

  @override
  String get captureTitleField => 'Naslov';

  @override
  String get captureFolderField => 'Mapa';

  @override
  String get captureAddTag => 'Dodaj oznaku';

  @override
  String get capturePreview => 'Pregled';

  @override
  String captureWordsMinutes(int words, int minutes) =>
      'Riječi: $words · $minutes min';

  @override
  String captureDownloadPictures(int count, String folder) =>
      'Preuzmi slike ($count) u $folder/';

  @override
  String get captureRemoved => 'Uklonjeno';

  @override
  String captureRemovedCode(int scripts, int styles) =>
      'Skripte: $scripts, stilovi: $styles';

  @override
  String get captureRemovedMenu => 'Navigacijski izbornik';

  @override
  String get captureRemovedBanner => 'Natpis o kolačićima';

  @override
  String captureRemovedAround(int words) => 'Ostatak stranice · riječi: $words';

  @override
  String get captureSaveNote => 'Spremi napomenu';

  @override
  String get captureSaving => 'Spremanje…';

  @override
  String captureUnreadableNotice(String url) =>
      'Niman nije mogao pročitati ovu stranicu: tekst prikazuje tek nakon '
      'prijave ili skripte koju nije mogao pokrenuti. [Otvorite '
      'poveznicu](<$url>) da je pročitate.';

  @override
  String get captureFailScheme =>
      'Mogu se spremiti samo http i https stranice.';

  @override
  String get captureFailRedirects => 'Stranica preusmjerava previše puta.';

  @override
  String get captureFailTimeout => 'Stranica nije odgovorila na vrijeme.';

  @override
  String get captureFailTooLarge => 'Stranica je veća od 10 MB.';

  @override
  String get captureFailNotHtml =>
      'Ovo nije web-stranica: datoteka, PDF ili slika.';

  @override
  String captureFailStatus(String code) =>
      'Web-mjesto odgovorilo je pogreškom ($code).';

  @override
  String get captureFailNetwork => 'Stranica nije dostupna: provjerite vezu.';

  @override
  String get captureDropHint => 'Ispustite za spremanje ove stranice';

  @override
  String get captureDropDetail => 'S njom se otvara prozor za spremanje.';

  @override
  String get captureSaveToNiman => 'Spremi u Niman';

  @override
  String get captureBackgroundHint =>
      'Vraćate se u preglednik; obavijest će javiti kad napomena bude spremna.';

  @override
  String get captureAppendToNote => 'Dodaj napomeni';

  @override
  String get captureAppend => 'Dodaj';

  @override
  String captureReadingHost(String host) => 'Čitanje stranice $host…';

  @override
  String captureSavedTitle(String title) => 'Spremljeno: $title';

  @override
  String captureSavedBody(String folder, int words, int images) =>
      '$folder · riječi: $words · slika: $images';

  @override
  String get captureSavedUnreadable => 'Spremljeno bez članka';

  @override
  String captureUnreadableBody(String host) =>
      '$host nije moguće pročitati: zadržani su naslov, opis i poveznica';

  @override
  String captureQuoteAdded(String note) => 'Citat dodan u $note';

  @override
  String captureQuoteFrom(String title) => 'iz „$title”';

  @override
  String captureFailedTitle(String host) => 'Nije moguće spremiti $host';

  @override
  String get captureShowFolder => 'Prikaži mapu';

  @override
  String get captureOpen => 'Otvori';

  @override
  String get captureQuote => 'Citat';

  @override
  String captureNewNoteIn(String folder) => 'Nova napomena u $folder';

  @override
  String captureDownloadPicturesTo(String folder) => 'Preuzmi slike u $folder/';

  @override
  String get highlightAction => 'Istakni';

  @override
  String get highlightMark => 'Isticanje';
  @override
  String get gatherHighlightsAction => 'Prikupi istaknuto';
  @override
  String get gatherHighlightsEmpty =>
      'Još ništa nije istaknuto ni komentirano.';
  @override
  String get gatherHighlightsKeep => 'Zadrži u bilješci s komentarima';
  @override
  String get gatherHighlightsKept => 'Zadržano u bilješci s komentarima.';
  @override
  String get gatherHighlightsHeading => 'Istaknuto';

  @override
  String get highlightRemove => 'Ukloni isticanje';

  @override
  String get highlightFailed => 'Isticanje nije moguće spremiti';

  @override
  String get highlightYellow => 'Žuta';

  @override
  String get highlightGreen => 'Zelena';

  @override
  String get highlightBlue => 'Plava';

  @override
  String get highlightPink => 'Ružičasta';

  @override
  String get selectionListen => 'Slušaj';

  @override
  String get highlightInYellow => 'Istakni žutom';

  @override
  String get highlightInGreen => 'Istakni zelenom';

  @override
  String get highlightInBlue => 'Istakni plavom';

  @override
  String get highlightInPink => 'Istakni ružičastom';

  @override
  String get otherApps => 'Druge aplikacije';

  @override
  String otherAppsCount(int count) =>
      'Prevoditelji, asistenti, pretraživanje · $count';

  @override
  String get otherAppsPinned => 'Prikvačene';

  @override
  String get otherAppsAll => 'Sve';

  @override
  String get otherAppsPinHint =>
      'Pribadača stavlja aplikaciju na prvi list, iznad „Druge aplikacije”.';

  @override
  String otherAppsFailed(String app) => '$app nije mogla preuzeti tekst';

  @override
  String get otherAppsBack => 'Natrag na Više';

  @override
  String get highlightCopy => 'Kopiraj';

  @override
  String get pasteAsMarkdown => 'Zalijepi kao Markdown';

  @override
  String get pastedAsTable => 'Zalijepljeno kao tablica';

  @override
  String get pastedAsLink => 'Zalijepljeno kao veza';

  @override
  String get pasteAsText => 'Zalijepi kao tekst';

  @override
  String attachFailed(String name) => 'Nije moguće priložiti $name';

  @override
  String get pastedAsMarkdown => 'Zalijepljeno kao Markdown';

  @override
  String pastedAsMarkdownWithLink(String host) =>
      'Zalijepljeno kao Markdown · s poveznicom na $host';

  @override
  String get settingsAreaNavigation => 'Navigacija';

  @override
  String get navigationIntro =>
      'Povucite mjesto kamo želite; skriveno ostaje u paleti naredbi. Na '
      'računalu stupac slijeva prikazuje sva osim skrivenih, ovim '
      'redoslijedom.';

  @override
  String get navigationScopeLibrary => 'Ova knjižnica';

  @override
  String get navigationScopeDevice => 'Samo na ovom uređaju';

  @override
  String get tabMore => 'Više';
  @override
  String get navigationPhoneBar => 'Traka telefona';
  @override
  String get navigationSectionBar => 'U traci';
  @override
  String get navigationSectionMore => 'Pod „Više“';
  @override
  String get navigationSectionHidden => 'Skrivena';
  @override
  String get navigationNothingHidden => 'Ništa nije skriveno';
  @override
  String get navigationMoveToBar => 'Premjesti u traku';
  @override
  String get navigationMoveUnderMore => 'Premjesti pod „Više“';
  @override
  String get navigationBarFull =>
      'U traku stanu četiri mjesta: prvo jedno izvadite';
  @override
  String get navigationLastInBar => 'Jedno mjesto uvijek ostaje u traci';
  @override
  String navigationNotInBar(String place) => '$place ne može biti u traci';
  @override
  String backToPlace(String place) => 'natrag na $place';
  @override
  String get morePlaces => 'Mjesta';
  @override
  String get moreImportConvert => 'Uvoz i pretvorba';
  @override
  String moreSyncConflicts(int count) =>
      count == 1 ? '1 sukob' : '$count sukoba';
  @override
  String get navigationAlwaysShown => 'Uvijek prikazano';
  @override
  String get featuresTitle => 'Značajke';
  @override
  String get featureOffInFeatures => 'Isključeno u Značajkama';
  @override
  String get featureOffInLibrary => 'Isključeno u ovoj biblioteci';
  @override
  String featureOffInLibraryNamed(String feature) =>
      'Isključeno u ovoj biblioteci: $feature';
  @override
  String get featureNameSearch => 'Pretraga';
  @override
  String get featureNameQuickNote => 'Brza napomena';
  @override
  String get featureNameTemplates => 'Predlošci';
  @override
  String get featureNameCapture => 'Spremanje web-stranica';
  @override
  String get featureNameTodo => 'Zadaci i podsjetnici';
  @override
  String get featureNameJournal => 'Dnevnik';
  @override
  String get featureNameCalendar => 'Kalendar';
  @override
  String get featureNameLists => 'Popisi';
  @override
  String get featureNameShopping => 'Popisi za kupnju';
  @override
  String get featureNameAudio => 'Glasovne napomene';
  @override
  String get featureNameTranscription => 'Transkripcija';
  @override
  String get featureNameSlides => 'Prezentacije';
  @override
  String get featureNameFlashcards => 'Kartice i učenje';
  @override
  String get featureNameReaders => 'Čitači PDF-a, EPUB-a i stripova';
  @override
  String get featureNameAnnotations => 'Anotacije';
  @override
  String get featureNameOcr => 'Prepoznavanje teksta';
  @override
  String get featureNameHome => 'Početna';
  @override
  String get featureNameWidgets => 'Widgeti početnog zaslona';
  @override
  String get featuresDescription =>
      'Što ova biblioteka koristi. Isključivanje ne briše ništa iz vaših '
      'datoteka.';
  @override
  String get featuresPresetLabel => 'Predložak';
  @override
  String get featurePresetEverything => 'Sve';
  @override
  String get featurePresetWriting => 'Pisanje';
  @override
  String get featurePresetNotesOnly => 'Samo bilješke';
  @override
  String get featurePresetTasks => 'Zadaci i dnevnik';
  @override
  String get featurePresetCustom => 'Prilagođeno';
  @override
  String get featurePresetEverythingHint => 'cijela aplikacija';
  @override
  String get featurePresetWritingHint =>
      'bilješke, pretraga, predlošci, čitači';
  @override
  String get featurePresetNotesOnlyHint => 'bilješke, pretraga, poveznice';
  @override
  String get featurePresetTasksHint => 'zadaci, dnevnik, kalendar, Početna';
  @override
  String get featuresSectionFinding => 'Traženje i pisanje';
  @override
  String get featuresSectionPlanning => 'Planiranje';
  @override
  String get featuresSectionKinds => 'Vrste bilješki';
  @override
  String get featuresSectionReading => 'Čitanje';
  @override
  String get featuresSectionAround => 'Oko aplikacije';
  @override
  String featureNeeds(String feature) => 'Zahtijeva: $feature';
  @override
  String get featureAboutSearch => 'Pronalazi riječi u svim bilješkama';
  @override
  String get featureAboutQuickNote => 'Jedna bilješka uvijek pri ruci';
  @override
  String get featureAboutTemplates => 'Nove bilješke koje su već popunjene';
  @override
  String get featureAboutCapture => 'Sprema web-stranice i citate kao bilješke';
  @override
  String get featureAboutTodo =>
      'Stvari za obaviti u todo.txt, s podsjetnicima';
  @override
  String get featureAboutJournal => 'Jedna bilješka dnevno';
  @override
  String get featureAboutCalendar => 'Događaji u calendar.txt, s podsjetnicima';
  @override
  String get featureAboutLists => 'Bilješke sa stavkama za označavanje';
  @override
  String get featureAboutShopping => 'Što kupiti i koliko';
  @override
  String get featureAboutAudio => 'Glasovne snimke u bilješci';
  @override
  String get featureAboutTranscription => 'Pretvara glasovne snimke u tekst';
  @override
  String get featureAboutSlides => 'Bilješke prikazane kao prezentacija';
  @override
  String get featureAboutFlashcards =>
      'Kartice s pitanjem i odgovorom, za učenje napamet';
  @override
  String get featureAboutKanban =>
      'Kartice koje prelaze iz stupca u stupac kako posao napreduje';
  @override
  String get featureAboutReaders =>
      'Otvara PDF-ove, knjige i stripove u Nimanu';
  @override
  String get featureAboutAnnotations =>
      'Isticanja i komentari na ono što čitate';
  @override
  String get featureAboutCatalogs =>
      'Pronalazi i preuzima knjige iz mrežnih kataloga';
  @override
  String get featureAboutOcr => 'Čita tekst sa slika i skeniranih stranica';
  @override
  String get featureAboutHome => 'Početna stranica s pločicama koje odaberete';
  @override
  String get featureAboutWidgets =>
      'Vaši zadaci i bilješke na početnom zaslonu telefona';
  @override
  String get featureOffSearch =>
      'Isključeno: nema zaslona ni naredbi za pretragu';
  @override
  String get featureOffQuickNote =>
      'Isključeno: dijeljeni tekst ide umjesto toga u: Uvezi';
  @override
  String get featureOffTemplates =>
      'Isključeno: nove bilješke i unosi dnevnika počinju sa zadanim početkom';
  @override
  String get featureOffCapture =>
      'Isključeno: nema spremanja stranica; poveznice ostaju obične poveznice';
  @override
  String get featureOffTodo =>
      'Isključeno: todo.txt ostaje obična datoteka; nema podsjetnika';
  @override
  String get featureOffJournal => 'Isključeno: unosi ostaju obične bilješke';
  @override
  String get featureOffCalendar =>
      'Isključeno: calendar.txt ostaje obična datoteka; nema podsjetnika za '
      'događaje';
  @override
  String get featureOffKind => 'Isključeno: otvaraju se kao obične bilješke';
  @override
  String get featureOffTranscription =>
      'Isključeno: nema radnje prepisivanja; glasovne bilješke i dalje se '
      'mogu snimati i reproducirati';
  @override
  String get featureOffReaders =>
      'Isključeno: otvaraju se u sistemskoj aplikaciji';
  @override
  String get featureOffAnnotations =>
      'Isključeno: nema isticanja ni oznaka; već napravljene bilješke ostaju';
  @override
  String get featureOffOcr =>
      'Isključeno: nema skeniranja; već pročitani tekst ostaje';
  @override
  String get featureOffHome => 'Isključeno: nema zaslona ni pločica Početna';
  @override
  String get featureOffWidgets =>
      'Isključeno: widgeti pokazuju da je ovo isključeno';
  @override
  String get featuresIntroTitle => 'Odaberite što ova biblioteka koristi';
  @override
  String get featuresIntroBody =>
      'Niman vam sada omogućuje da odaberete što ova biblioteka koristi. Sve '
      'je uključeno; isključite ono što vam ne treba. To možete promijeniti '
      'kasnije u: Postavke → Značajke.';
  @override
  String get featuresIntroDone => 'Gotovo';
  @override
  String get featuresCreatedTitle => 'Čemu služi ova biblioteka?';
  @override
  String get featuresCreatedBody =>
      'Odaberite početak. Postavlja samo prekidače u nastavku; bilo koji '
      'možete promijeniti, sada ili kasnije u: Postavke → Značajke.';
  @override
  String get featuresShowIntroTitle => 'Ponovno prikaži ovaj uvod';
  @override
  String get featuresShowIntroBody =>
      'Kartica koja objašnjava ovaj zaslon. Ne mijenja nijedan prekidač.';
  @override
  String get featuresShowIntroAction => 'Prikaži';
  @override
  String featuresRemindersCancelled(int count) =>
      'Otkazani podsjetnici: $count';
  @override
  String get navigationStart => 'Otvara se na';
  @override
  String navigationStartHidden(String hidden, String start) =>
      '$hidden je skriveno: aplikacija se otvara na $start.';

  @override
  String get newSlidesTitle => 'Nova prezentacija';

  @override
  String get newSlidesDefault => 'Moja prezentacija';

  @override
  String get showSlidesTooltip => 'Prikaži slajdove';

  @override
  String get slidesPresent => 'Prezentiraj';

  @override
  String get slidesPresenterView => 'Prikaz izlagača';

  @override
  String get slidesMarkdownPreview => 'Pretpregled Markdowna';

  @override
  String get slidesExportPdf => 'Izvezi slajdove kao PDF';

  @override
  String get slidesSpeakerNotes => 'Bilješke izlagača';

  @override
  String get slidesOverview => 'Pregled';

  @override
  String get slidesNotes => 'Bilješke';

  @override
  String get slidesExit => 'Izlaz';

  @override
  String get slidesPrevious => 'Prethodni';

  @override
  String get slidesNext => 'Sljedeći';

  @override
  String get slidesNow => 'Sada';

  @override
  String get slidesElapsed => 'Proteklo';

  @override
  String get slidesSlideOnly => 'Samo slajd';

  @override
  String get slidesPause => 'Pauza';

  @override
  String get slidesRestart => 'Počni ispočetka';

  @override
  String get slidesSwipeToExit => 'Povucite prema dolje za izlaz';

  @override
  String get slidesMarkdown => 'Markdown';

  @override
  String get commandNeedSlidesNote => 'Potrebna je otvorena prezentacija';

  @override
  String get slidesTemplateSecond => 'Drugi slajd';

  @override
  String get slidesTemplatePoint => 'Točka';

  @override
  String get slidesTemplateNote => 'što ovdje reći — vidite samo vi.';

  @override
  String get tabHome => 'Početna';

  @override
  String get homeTileActions => 'Radnje';

  @override
  String get homeTileJournalToday => 'Današnji dnevnik';

  @override
  String get homeTileTasksDue => 'Zadaci s rokom';

  @override
  String get homeTileRecent => 'Nedavno izmijenjeno';
  @override
  String get homeTileContinueReading => 'Nastavi čitati';

  @override
  String get homeTilePinned => 'Prikvačeno';

  @override
  String get homeTileJournalCalendar => 'Kalendar dnevnika';

  @override
  String get homeTileTopTags => 'Najčešće oznake';

  @override
  String get homeTileRandomNote => 'Nasumična bilješka';

  @override
  String get homeTileSearch => 'Spremljeno pretraživanje';

  @override
  String get homeJournalEmpty => 'Danas još ništa nije napisano.';

  @override
  String get homeJournalWrite => 'Napiši današnji unos';

  @override
  String get homeTasksEmpty => 'Nema otvorenih zadataka.';
  @override
  String get homeTileEventsToday => 'Današnji događaji';
  @override
  String get homeEventsEmpty => 'Danas nema događaja';

  @override
  String get homeNotesEmpty => 'Još nema bilješki.';
  @override
  String get homeReadingEmpty =>
      'Još nije započeta nijedna knjiga, strip ili PDF.';

  @override
  String get homePinnedEmpty => 'Prikvači bilješku i pojavit će se ovdje.';

  @override
  String get homeTagsEmpty => 'Još nema oznaka.';

  @override
  String get homeSearchEmpty => 'Nema rezultata.';

  @override
  String get homeSearchNoQuery => 'Još nema upita.';

  @override
  String get homeRandomAnother => 'Druga';

  @override
  String get homeEdit => 'Uredi početnu';

  @override
  String get homeEditDone => 'Gotovo';

  @override
  String get homeReset => 'Vrati';

  @override
  String get homeResetTitle => 'Vratiti početnu?';

  @override
  String get homeResetBody => 'Sve pločice vraćaju se na zadanu početnu.';

  @override
  String get homeUseLibraryTitle => 'Koristiti početnu knjižnice?';

  @override
  String get homeUseLibraryBody =>
      'Vlastita početna ovog uređaja se odbacuje, a ovdje se ponovno '
      'prikazuje početna knjižnice.';

  @override
  String get homeUseLibraryConfirm => 'Odbaci';

  @override
  String get homeAddTiles => 'Dodaj pločice';

  @override
  String get homeHiddenTiles => 'Skriveno';

  @override
  String get homeTileOnHome => 'Na početnoj';

  @override
  String get homeTileHide => 'Sakrij';

  @override
  String get homeTileShow => 'Prikaži';

  @override
  String get homeTileMove => 'Pomakni i promijeni veličinu';

  @override
  String get homeMoveLeft => 'Pomakni lijevo';

  @override
  String get homeMoveRight => 'Pomakni desno';

  @override
  String get homeMoveUp => 'Pomakni gore';

  @override
  String get homeMoveDown => 'Pomakni dolje';

  @override
  String get homeWider => 'Šire';

  @override
  String get homeNarrower => 'Uže';

  @override
  String get homeTaller => 'Više';

  @override
  String get homeShorter => 'Niže';

  @override
  String get homeTileSettings => 'Postavke pločice';

  @override
  String get homeSearchName => 'Naziv';

  @override
  String get homeSearchQuery => 'Upit';

  @override
  String get homeSearchQueryHint => 'Riječi ili ključ = vrijednost';

  @override
  String get homeGridHint =>
      'Povucite pločicu da je pomaknete, a njezin kut da promijenite '
      'veličinu.';

  @override
  String get homeColumnHint =>
      'Zadržite pločicu, pa je povucite da je pomaknete. Povucite njezin '
      'kut da promijenite veličinu.';

  @override
  String get homeActionAdd => 'Dodaj radnju';

  @override
  String get homeActionAsk => 'Pitaj';

  @override
  String get homeActionAskHint => 'Pita se kad se pritisne gumb';

  @override
  String get homeActionCaptureFolder => 'Mapa za snimke';

  @override
  String get homeActionDefaultFolder => 'Kamo idu nove napomene';

  @override
  String get homeActionContext => 'Kontekst';

  @override
  String get homeActionEdit => 'Uredi radnju';

  @override
  String get homeActionFieldAdd => 'Dodaj polje';

  @override
  String get homeActionFieldKey => 'Ključ frontmattera';

  @override
  String get homeActionFields => 'Polja';

  @override
  String get homeActionFixed => 'Fiksno';

  @override
  String get homeActionFixedHint => 'Tekst ili {{date}}';

  @override
  String get homeActionFolder => 'Mapa';

  @override
  String get homeActionIcon => 'Ikona';

  @override
  String get homeActionKind => 'Radi';

  @override
  String get homeActionKindOpenNote => 'Otvori bilješku';

  @override
  String get homeActionLabel => 'Oznaka';

  @override
  String get homeActionNoNote => 'Nije odabrana bilješka';

  @override
  String get homeActionNote => 'Bilješka';

  @override
  String get homeActionNoTemplate => 'Nijedan: prazna bilješka';

  @override
  String get homeActionNoteName => 'Naziv';

  @override
  String get homeActionOpenAfter => 'Otvori nakon stvaranja';

  @override
  String get homeActionProject => 'Projekt';

  @override
  String get homeActionTemplate => 'Predložak';

  @override
  String homeActionMissing(String path) => '$path više nije u knjižnici';

  @override
  String get flashcardsName => 'Kartice';
  @override
  String get newFlashcardsTitle => 'Nove kartice';
  @override
  String get newFlashcardsDefault => 'Moje kartice';
  @override
  String get showFlashcardsTooltip => 'Prikaži kartice';
  @override
  String get flashcardsNoCategory => 'Bez kategorije';
  @override
  String flashcardsDueCount(int count) => 'Za ponavljanje: $count';
  @override
  String flashcardsNewCount(int count) => 'Nove: $count';
  @override
  String flashcardsCardCount(int count) => 'Kartica: $count';
  @override
  String flashcardsStudyCount(int count) => 'Uči: $count';
  @override
  String flashcardsStudyCards(int count) => 'Uči kartica: $count';
  @override
  String get flashcardsStudyDeck => 'Uči ovaj špil';
  @override
  String get flashcardsAddCard => 'Dodaj karticu';
  @override
  String get flashcardsQuestion => 'Pitanje';
  @override
  String get flashcardsAnswer => 'Odgovor';
  @override
  String get flashcardsNextColumn => 'Sljedeća';
  @override
  String get flashcardsDue => 'Za ponavljanje';
  @override
  String get flashcardsNew => 'Nova';
  @override
  String flashcardsInDays(int count) => count == 1 ? 'za 1 dan' : 'za $count d';
  @override
  String flashcardsInMonths(int count) =>
      count == 1 ? 'za 1 mjesec' : 'za $count mj.';
  @override
  String flashcardsInYears(int count) =>
      count == 1 ? 'za 1 godinu' : 'za $count god.';
  @override
  String get flashcardsRepeated => 'Ponovljeno';
  @override
  String get flashcardsRepeatedTip =>
      'Ovo se pitanje u špilu pojavljuje više puta';
  @override
  String get flashcardsEmpty => 'Još nema kartica';
  @override
  String get flashcardsEditCard => 'Uredi karticu';
  @override
  String get highlightCardsAction => 'Napravi karticu';
  @override
  String get highlightCardsCommand =>
      'Napravi kartice od istaknutog u ovoj knjizi…';
  @override
  String get highlightCardsTitle => 'Kartice od istaknutog';
  @override
  String get highlightCardsCategory => 'Kategorija špila';
  @override
  String get highlightCardsExisting => 'Postojeći špil…';
  @override
  String highlightCardsDone(int made, int already, String deck) =>
      'Napravljeno kartica: $made · već postoje: $already · $deck';
  @override
  String get highlightCardsNotDeck => 'Ta bilješka nije špil kartica';
  @override
  String get highlightCardsNone => 'Nema istaknutog za kartice';
  @override
  String get flashcardsSuspend => 'Suspendiraj karticu';
  @override
  String get flashcardsResume => 'Nastavi karticu';
  @override
  String get flashcardsBury => 'Odgodi do sutra';
  @override
  String get flashcardsSuspended => 'Suspendirana';
  @override
  String get flashcardsBuried => 'Odgođena';
  @override
  String get flashcardsLeech => 'Teška';
  @override
  String get flashcardsSentence => 'Rečenica';
  @override
  String get flashcardsEditNote =>
      'Napredak ostaje dok se pitanje ne promijeni. Niman ovu karticu '
      'prepisuje u bilješci.';
  @override
  String flashcardsKindRows(int count) => 'Redaka tablice: $count';
  @override
  String flashcardsKindLines(int count) => 'Redaka „::“: $count';
  @override
  String flashcardsKindClozes(int count) => 'Praznina: $count';
  @override
  String get flashcardsEditMarkdown => 'Uredi kao Markdown';
  @override
  String get flashcardsColumnsTitle => 'Stupci pitanja i odgovora';
  @override
  String get flashcardsQuestionColumn => 'Stupac pitanja';
  @override
  String get flashcardsAnswerColumn => 'Stupac odgovora';
  @override
  String get flashcardsColumnsNone =>
      'Nijedna tablica u ovoj bilješci nema više od dva stupca.';
  @override
  String get flashcardsResetAction => 'Poništi ponavljanje ovog špila';
  @override
  String get flashcardsResetTitle => 'Poništiti ponavljanje?';
  @override
  String get flashcardsResetBody =>
      'Svaka kartica u špilu opet postaje nova. Bilješka se ne mijenja.';
  @override
  String get flashcardsResetConfirm => 'Poništi';
  @override
  String get commandNeedFlashcardNote => 'Traži otvorenu bilješku s karticama';

  @override
  String get flashcardsCardsLabel => 'Kartice';
  @override
  String get flashcardsShowAnswer => 'Prikaži odgovor';
  @override
  String get flashcardsGradeAgain => 'Ponovno';
  @override
  String get flashcardsGradeHard => 'Teško';
  @override
  String get flashcardsGradeGood => 'Dobro';
  @override
  String get flashcardsGradeEasy => 'Lako';
  @override
  String get flashcardsToday => 'danas';
  @override
  String get flashcardsTomorrow => 'sutra';
  @override
  String flashcardsReviewTitle(String deck) => 'Učenje · $deck';
  @override
  String flashcardsAgainCount(int count) => 'Ponovno: $count';
  @override
  String get flashcardsDoneToday => 'Gotovo za danas';
  @override
  String flashcardsReviewedCount(int count) => 'Ponovljeno: $count';
  @override
  String flashcardsMinutes(int count) => '$count min';
  @override
  String flashcardsNextOn(String when) => 'Sljedeće: $when';
  @override
  String get flashcardsNothingScheduled => 'Nema zakazanih kartica';
  @override
  String get flashcardsNextDeck => 'Sljedeći špil';
  @override
  String get flashcardsBackToDeck => 'Natrag na špil';
  @override
  String get flashcardsEndReview => 'Završi ponavljanje';
  @override
  String get tabStudy => 'Učenje';
  @override
  String get studyEmpty => 'Još nema špilova';
  @override
  String get studyEmptyHint => 'Bilješka s type: flashcard je špil kartica.';
  @override
  String get studyStatsTitle => 'Statistika';
  @override
  String get studyStatsForecast => 'Za ponavljanje u sljedećih 14 dana';
  @override
  String get studyStatsReviewed =>
      'Kartice zadnji put ponovljene u proteklih 14 dana';
  @override
  String studyStatsRetention(int percent) => 'Zapamćeno: $percent%';
  @override
  String studyStatsStreak(int days) => 'Niz u danima: $days';
  @override
  String get studyStatsToday => 'Danas';
  @override
  String get statisticsWeek => 'Tjedan';
  @override
  String get statisticsMonth => 'Mjesec';
  @override
  String get statisticsYear => 'Godina';
  @override
  String get statisticsTasks => 'Obavljeni zadaci';
  @override
  String get statisticsJournal => 'Dani u dnevniku';
  @override
  String get statisticsBooks => 'Pročitane knjige';
  @override
  String get statisticsReading => 'Vrijeme čitanja';
  @override
  String get statisticsStudy => 'Vrijeme učenja';
  @override
  String get statisticsCards => 'Ponovljene kartice';
  @override
  String get statisticsWords => 'Napisane riječi';
  @override
  String get statisticsNotes => 'Stvorene napomene';
  @override
  String statisticsSince(String date) => 'od $date';
  @override
  String statisticsHours(int hours) => '$hours h';
  @override
  String get statisticsFromFiles =>
      'Zadaci, dani u dnevniku i pročitane knjige broje se iz vaših '
      'datoteka, dokle god one sežu.';
  @override
  String get statisticsFromRecord =>
      'Ostali se brojevi broje od dana kada je bilježenje uključeno.';
  @override
  String get statisticsNothing => 'Ništa ovog dana';
  @override
  String statisticsActiveDays(int days) => 'Aktivni dani: $days';
  @override
  String get statisticsLess => 'Manje';
  @override
  String get statisticsMore => 'Više';
  @override
  String get statisticsRecorded => 'Što se bilježi';
  @override
  String get statisticsAskTitle =>
      'Bilježiti vašu aktivnost u ovoj biblioteci?';
  @override
  String get statisticsAskBody =>
      'Niman zadatke, dane u dnevniku i pročitane knjige već broji iz '
      'vaših datoteka. Ovo može brojiti tek od sada:';
  @override
  String get statisticsReadingHint =>
      'Minute na dan, u knjigama, PDF-ovima i stripovima';
  @override
  String get statisticsStudyHint => 'Minute i kartice na dan';
  @override
  String get statisticsWordsHint =>
      'Napisane riječi i stvorene napomene na dan, u svim napomenama';
  @override
  String get statisticsAskPrivacy =>
      'Čuvaju se samo dnevni zbrojevi, u mapi biblioteke: bez naslova '
      'i bez teksta. Sinkroniziraju se s bibliotekom. U dijeljenoj '
      'biblioteci to su zbrojevi svih zajedno, bez imena.';
  @override
  String get statisticsRecord => 'Bilježi';
  @override
  String get statisticsPrevious => 'Prethodno razdoblje';
  @override
  String get statisticsNext => 'Sljedeće razdoblje';
  @override
  String get homeTileActivity => 'Aktivnost';
  @override
  String get statisticsThisWeek => 'Ovaj tjedan';
  @override
  String get studyStatsRecorded => 'Kartice ponovljene u proteklih 14 dana';
  @override
  String get statisticsGoals => 'Ciljevi';
  @override
  String get statisticsGoalsHint =>
      'Prikazani na stranici Statistika i na pločici Aktivnost. Bez obavijesti';
  @override
  String get statisticsGoalBooks => 'Knjiga u godini';
  @override
  String get statisticsGoalMinutes => 'Minuta čitanja na dan';
  @override
  String statisticsBooksIn(String year) => 'Knjige u $year.';
  @override
  String get statisticsReadToday => 'Čitanje danas';
  @override
  String statisticsOf(String done, String goal) => '$done od $goal';
  @override
  String get statisticsGoalNeedsReading =>
      'Potrebno je bilježenje vremena čitanja';
  @override
  String get featureAboutStatistics =>
      'Obavljeni zadaci, dani u dnevniku, pročitane knjige te vrijeme '
      'i riječi koje dopustite brojiti';
  @override
  String get featureOffStatistics =>
      'Isključeno: nema stranice i ništa se ne bilježi. Zabilježeno '
      'ostaje';
  @override
  String get settingsWordsStatistics =>
      'aktivnost, praćenje, vrijeme čitanja, riječi, privatnost';
  @override
  String get settingsNewCardsPerDay => 'Novih kartica dnevno';
  @override
  String get settingsNewCardsPerDayHint =>
      'Po špilu. 0 ne prikazuje nove kartice.';
  @override
  String get settingsSuspendLeeches => 'Suspendiraj teške kartice';
  @override
  String settingsSuspendLeechesHint(int lapses) =>
      'Kartica koju ste zaboravili $lapses puta više se ne pojavljuje.';
  @override
  String get settingsStudyStartOver => 'Počni ispočetka';
  @override
  String get settingsResetAllReviews => 'Poništi sva ponavljanja';
  @override
  String get resetAllReviewsTitle => 'Poništiti sva ponavljanja?';
  @override
  String get resetAllReviewsBody =>
      'Svaka kartica svakog špila ponovno postaje nova. Nijedna bilješka se '
      'ne mijenja.';
  @override
  String get makeFlashcardsTitle => 'Izradi kartice';
  @override
  String get makeFlashcardsDeck => 'Špil';
  @override
  String get makeFlashcardsDeckHint =>
      'Kategorije odvojene s /. Prazno: Bez kategorije.';
  @override
  String get makeFlashcardsWrites => 'Upisuje se u frontmatter';
  @override
  String makeFlashcardsAction(int count) => 'Izradi kartica: $count';
  @override
  String get makeFlashcardsNone =>
      'Ova bilješka nema tablicu, redak :: ni isticanje od kojih bi nastale '
      'kartice.';
  @override
  String get commandNeedPlainNote => 'Traži otvorenu bilješku bez vrste';
  @override
  String get commandNeedEditorOpen => 'Zahtijeva bilješku otvorenu u uređivaču';
  @override
  String get studyNothingToday => 'Danas nema ništa za učenje';
  @override
  String get featureNameKanban => 'Kanban ploče';
  @override
  String get newKanbanHere => 'Nova kanban ploča ovdje';
  @override
  String get newKanbanTitle => 'Nova kanban ploča';
  @override
  String get newKanbanDefault => 'Moja ploča';
  @override
  String get featureNameWhiteboards => 'Ploče';
  @override
  String get featureAboutWhiteboards => 'Slobodna površina kartica i strelica';
  @override
  String get featureNameProjects => 'Projekti';
  @override
  String get featureAboutProjects =>
      'Romani i drugi radovi s vlastitim vrstama bilješki';
  @override
  String get novelType => 'Roman';
  @override
  String get novelManuscript => 'Rukopis';
  @override
  String get novelScenes => 'Prizori';
  @override
  String get novelCharacters => 'Likovi';
  @override
  String get novelWorld => 'Svijet';
  @override
  String get novelScene => 'Prizor';
  @override
  String get novelCharacter => 'Lik';
  @override
  String get novelPlace => 'Mjesto';
  @override
  String get novelEvent => 'Događaj';
  @override
  String get newProjectTitle => 'Novi projekt';
  @override
  String get projectMakeFolder => 'Pretvori ovu mapu u projekt';
  @override
  String get projectFolderTaken => 'Ovdje već postoji nešto s tim imenom';
  @override
  String get projectTypeEmpty => 'Prazan';
  @override
  String get projectTypeEmptyAbout => 'Bilješka projekta i ništa drugo';
  @override
  String get projectTypeNovelAbout =>
      'Scene, likovi, mjesta, događaji i rukopis';
  @override
  String get courseType => 'Tečaj';
  @override
  String get projectTypeCourseAbout => 'Lekcije, zadaci, teme i materijali';
  @override
  String get researchType => 'Istraživanje';
  @override
  String get projectTypeResearchAbout => 'Pitanja, izvori, pokusi i nacrti';
  @override
  String get thesisType => 'Završni rad';
  @override
  String get projectTypeThesisAbout => 'Pitanja, izvori, pokusi i rukopis';
  @override
  String get softwareType => 'Softver';
  @override
  String get projectTypeSoftwareAbout => 'Odluke, verzije, poslovi i problemi';
  @override
  String get softwareBody => 'Što program radi, i za koga.';
  @override
  String get softwareDecision => 'Odluka';
  @override
  String get softwareDecisions => 'Odluke';
  @override
  String get softwareVersions => 'Verzije';
  @override
  String get softwareWork => 'Posao';
  @override
  String get softwareWorks => 'Poslovi';
  @override
  String get softwareProblem => 'Problem';
  @override
  String get softwareProblems => 'Problemi';
  @override
  String get softwareTaken => 'Donesena dana';
  @override
  String get softwareWhy => 'Zašto';
  @override
  String get softwareProposed => 'Predložena';
  @override
  String get softwareInForce => 'Na snazi';
  @override
  String get softwareSuperseded => 'Nadiđena';
  @override
  String get softwareReplaces => 'Zamjenjuje';
  @override
  String get softwareReleaseDay => 'Dan izlaska';
  @override
  String get softwarePlanned => 'Planirana';
  @override
  String get softwareReleased => 'Izdana';
  @override
  String get softwareSeverity => 'Ozbiljnost';
  @override
  String get softwareSevere => 'Ozbiljan';
  @override
  String get softwareMedium => 'Srednji';
  @override
  String get softwareMinor => 'Lakši';
  @override
  String get softwareOpen => 'Otvoren';
  @override
  String get softwareSolved => 'Riješen';
  @override
  String get softwareRejected => 'Odbačene mogućnosti';
  @override
  String get softwareNews => 'Novosti';
  @override
  String get softwareRepeat => 'Kako ga ponoviti';
  @override
  String get softwareCause => 'Uzrok';
  @override
  String get softwareOpenProblems => 'Otvoreni problemi';
  @override
  String get softwareDecided => 'Odluke na snazi';
  @override
  String get softwareUnexplained => 'Odluke bez razloga';
  @override
  String get researchBody => 'Što želiš saznati, i zašto.';
  @override
  String get researchQuestions => 'Pitanja';
  @override
  String get researchSource => 'Izvor';
  @override
  String get researchSources => 'Izvori';
  @override
  String get researchExperiment => 'Pokus';
  @override
  String get researchExperiments => 'Pokusi';
  @override
  String get researchDraft => 'Nacrt';
  @override
  String get researchDrafts => 'Nacrti';
  @override
  String get researchOpen => 'Otvoreno';
  @override
  String get researchPartly => 'Djelomično';
  @override
  String get researchSettled => 'Riješeno';
  @override
  String get researchAnswer => 'Dosadašnji odgovor';
  @override
  String get researchAgainst => 'Proturječi';
  @override
  String get researchToRead => 'Za čitanje';
  @override
  String get researchRead => 'Pročitan';
  @override
  String get researchStart => 'Početak';
  @override
  String get researchEnd => 'Kraj';
  @override
  String get researchToPrepare => 'Za pripremu';
  @override
  String get researchConcluded => 'Zaključen';
  @override
  String get researchResult => 'Rezultat';
  @override
  String get researchCited => 'Citirani izvori';
  @override
  String get researchToWrite => 'Za pisanje';
  @override
  String get researchWriting => 'U pisanju';
  @override
  String get researchRevising => 'U reviziji';
  @override
  String get researchFinished => 'Dovršen';
  @override
  String get researchMethod => 'Metoda';
  @override
  String get researchObservations => 'Opažanja';
  @override
  String get researchUnderWay => 'Pokusi u tijeku';
  @override
  String get researchOpposing => 'Proturječni izvori';
  @override
  String get researchUnasked => 'Pokusi bez pitanja';
  @override
  String get courseBody => 'O čemu je tečaj.';
  @override
  String get courseProgress => 'Napredak';
  @override
  String get courseNext => 'Sljedeći zadaci';
  @override
  String get courseReview => 'Za ponavljanje';
  @override
  String get courseLesson => 'Lekcija';
  @override
  String get courseLessons => 'Lekcije';
  @override
  String get courseAssignment => 'Zadatak';
  @override
  String get courseAssignments => 'Zadaci';
  @override
  String get courseTopic => 'Tema';
  @override
  String get courseTopics => 'Teme';
  @override
  String get courseMaterial => 'Materijal';
  @override
  String get courseMaterials => 'Materijali';
  @override
  String get courseDue => 'Rok';
  @override
  String get courseToAttend => 'Predstoji';
  @override
  String get courseAttended => 'Odslušana';
  @override
  String get courseReviewed => 'Ponovljena';
  @override
  String get courseDoing => 'U tijeku';
  @override
  String get courseHandedIn => 'Predan';
  @override
  String get courseGrade => 'Ocjena';
  @override
  String get courseUnderstood => 'Shvaćeno';
  @override
  String get courseNo => 'Ne';
  @override
  String get coursePartly => 'Djelomično';
  @override
  String get courseYes => 'Da';
  @override
  String get courseNeeds => 'Prvo treba';
  @override
  String get projectTypeOwnAbout => 'Iz tvojih predložaka';
  @override
  String get projectWillCreate => 'Bit će stvoreno';
  @override
  String projectWordsOf(int words, int goal) => '$words od $goal riječi';
  @override
  String get projectsEmpty => 'Još nema projekata';
  @override
  String get projectsEmptyHint =>
      'Projekt drži na okupu bilješke jednog rada: roman sa scenama, likovima '
      'i mjestima';
  @override
  String get projectsFolderTitle => 'Mapa za projekte';
  @override
  String get projectsFolderSubtitle => 'Novi projekti';
  @override
  String sheetNoTemplate(String kind) =>
      'Vrsta projekta nema predložak za „$kind”';
  @override
  String get sheetBrokenTemplate =>
      'Polja ove vrste bilješke ne mogu se pročitati iz predloška';
  @override
  String get sheetOpenTemplate => 'Otvori predložak';
  @override
  String get manuscriptColumns => 'Stupci';
  @override
  String get manuscriptList => 'Popis';
  @override
  String get manuscriptOrder => 'Poredaj po';
  @override
  String get manuscriptGroup => 'Grupiraj po';
  @override
  String get manuscriptNoGroup => 'Bez grupa';
  @override
  String get manuscriptChapter => 'Poglavlje';
  @override
  String get manuscriptWords => 'Riječi';
  @override
  String get manuscriptAddChapter => 'Dodaj poglavlje';
  @override
  String get manuscriptChapterHint => 'Naslov poglavlja';
  @override
  String get manuscriptDeleteChapter => 'Izbriši poglavlje';
  @override
  String get manuscriptTakeOut => 'Izvadi iz knjige';
  @override
  String get manuscriptNotPlaced => 'Neraspoređene';
  @override
  String get manuscriptNotPlacedAbout =>
      'Bilješke projekta koje ne navodi nijedno poglavlje';
  @override
  String get showManuscriptTooltip => 'Prikaži rukopis';
  @override
  String get whiteboardFromProject => 'Iz projekta';
  @override
  String get whiteboardOnlyAbsent => 'Samo ono čega ovdje nema';
  @override
  String get whiteboardTurnInto => 'Pretvori u';
  @override
  String get whiteboardPlainNote => 'Obična napomena';
  @override
  String get whiteboardLayOutScenes => 'Rasporedi po poglavljima';
  @override
  String get overviewLast => 'Nastavi odavde';
  @override
  String get overviewChecks => 'Za srediti';
  @override
  String get overviewCustomise => 'Prilagodi';
  @override
  String get overviewAddPanel => 'Dodaj okvir';
  @override
  String get overviewFromNotes => 'Iz bilješki projekta';
  @override
  String get overviewFromScratch => 'Od nule';
  @override
  String get overviewOwnView => 'Tvoj prikaz';
  @override
  String get overviewOwnText => 'Tekst';
  @override
  String get overviewPresent => 'Već je tu';
  @override
  String get overviewStandard => 'Vrati na standardni';
  @override
  String get overviewHalf => 'Pola širine';
  @override
  String get overviewFull => 'Cijela širina';
  @override
  String get viewEdit => 'Uredi prikaz';
  @override
  String get viewInsert => 'Prikaz bilješki';
  @override
  String get viewHow => 'Kako ih prikazati';
  @override
  String get viewParts => 'Gotovi dijelovi';
  @override
  String get viewCounts => 'Brojevi';
  @override
  String get viewHintTable =>
      'Redak za svaku bilješku, stupac za svako svojstvo';
  @override
  String get viewHintCards => 'Kartica za svaku bilješku, sa slikom ako je ima';
  @override
  String get viewHintColumns =>
      'Ploča: kartica premještena u drugi stupac mijenja svoju bilješku';
  @override
  String get viewHintCounts => 'Koliko bilješki ima svaku vrijednost';
  @override
  String get viewHintProgress => 'Napisane riječi u odnosu na cilj';
  @override
  String get viewHintProjects => 'Projekti koji su njegov dio';
  @override
  String get viewHintChapters => 'Poglavlja, s njihovim riječima';
  @override
  String get viewHintTimeline => 'Što se događa, redom kojim se događa';
  @override
  String get viewHintChecks => 'Što je ostalo za srediti';
  @override
  String get viewWhich => 'Koje bilješke';
  @override
  String get viewWhichHint =>
      'Jedna vrsta ili više; bez odabira, bilješke svih vrsta';
  @override
  String get viewAddCondition => 'Dodaj uvjet';
  @override
  String get viewIs => 'je';
  @override
  String get viewIsNot => 'nije';
  @override
  String get viewHas => 'postoji';
  @override
  String get viewLacks => 'nedostaje';
  @override
  String get viewRest => 'Druge riječi za traženje';
  @override
  String get viewRestHint =>
      'Kao u polju za pretraživanje: #tag, modified:2026-11, rating:>=4';
  @override
  String get viewWhere => 'Gdje tražiti';
  @override
  String get viewHere => 'Ovaj projekt';
  @override
  String get viewEverywhere => 'Cijela knjižnica';
  @override
  String get viewSees => 'Što prikazati od svake bilješke';
  @override
  String get viewSeesHint => 'Ovim redom; povuci za premještanje';
  @override
  String get viewOrder => 'Grupiraj i poredaj';
  @override
  String get viewNoGroup => 'Bez grupa';
  @override
  String get viewNoSort => 'Kako ih pretraga nađe';
  @override
  String get viewMost => 'Najviše';
  @override
  String get viewGroupHint =>
      'Jedan naslov, stupac ili broj za svaku vrijednost';
  @override
  String get viewShowText => 'Prikaži tekst u bilješci';
  @override
  String get viewFix => 'Ispravi u uređivaču';
  @override
  String get formatPanelNoView => 'Izvan knjižnice nema bilješki za prikaz';
  @override
  String get viewNoProject => 'Ova bilješka nije ni u jednom projektu.';
  @override
  String get projectTypesTitle => 'Vrste projekata';
  @override
  String get projectTypesAbout =>
      'Već napisane bilješke ne prepisuju se: svojstvo uklonjeno ovdje ostaje '
      'u njima.';
  @override
  String get projectOverview => 'Pregled';
  @override
  String get typeOverviewAbout =>
      'Svaki novi projekt ove vrste počinje s ovim okvirima. Postojeći '
      'projekti ostaju kakvi jesu.';
  @override
  String get typeOverviewNotesOf => 'S bilješkama projekta';
  @override
  String get kindNewAbout =>
      'Vrsta bilješke ima svoja svojstva, kao što scena ima status. Dodaješ ih '
      'poslije.';
  @override
  String get kindOne => 'Jedna se zove';
  @override
  String get kindOneHint => 'Naziv gumba koji je stvara.';
  @override
  String get kindMany => 'Više njih se zove';
  @override
  String get kindManyHint => 'Naziv njihove mape i njihova okvira.';
  @override
  String get kindInOverview => 'Prikaži ih u pregledu';
  @override
  String get kindInOverviewHint => 'Okvir u novim projektima ove vrste.';
  @override
  String get kindInProjects => 'I u projektima koje već imaš';
  @override
  String get kindInProjectsHint => 'Okvir ide na kraj njihova pregleda.';
  @override
  String get fieldNameHint => 'Ono što čitaš na kartici bilješke.';
  @override
  String get fieldTextHint => 'Nekoliko riječi, kako ih napišeš.';
  @override
  String get fieldNumberHint => 'Broj, za usporedbu i sortiranje.';
  @override
  String get fieldDateHint => 'Dan iz kalendara.';
  @override
  String get fieldStoryDateHint => 'Dan priče, u njezinu kalendaru.';
  @override
  String get fieldBooleanHint => 'Da ili ne, s kućicom za označavanje.';
  @override
  String get fieldPictureHint => 'Slika iz knjižnice, prikazana na kartici.';
  @override
  String get fieldFileHint => 'Datoteka iz knjižnice, otvara se s kartice.';
  @override
  String get fieldChoiceHint =>
      'Za status, ulogu, prioritet: uvijek iste vrijednosti, za brojanje i '
      'stupce.';
  @override
  String get fieldLinkHint => 'Druga bilješka, na jedan dodir.';
  @override
  String get fieldLinksHint => 'Više bilješki, svaka na jedan dodir.';
  @override
  String get fieldChoicesHint => 'Stupci i brojanja slijede ovaj redoslijed.';
  @override
  String get fieldChoiceAdd => 'Dodaj vrijednost';
  @override
  String get fieldListHint => 'Uz naslov, na popisu bilješki.';
  @override
  String get fieldTimelineHint => 'Na kartici svog dana: potreban je datum.';
  @override
  String get fieldWhiteboardHint => 'Ispod naslova, kad je bilješka na ploči.';
  @override
  String get fieldSheetHint => 'Na kartici bilješke uvijek se vidi.';
  @override
  String get fieldExample => 'Kako izgleda u bilješci';
  @override
  String get fieldWritten => 'Kako je zapisano u bilješci';
  @override
  String get typeIntro => 'Što je vrsta projekta?';
  @override
  String get typeIntroOverview => 'Okviri s kojima se otvara novi projekt.';
  @override
  String get typeIntroKinds => 'Vrste bilješki';
  @override
  String get typeIntroKindsHint => 'Scene, likovi, mjesta: one koje trebaš.';
  @override
  String get typeIntroFieldsHint => 'Što o svakoj bilježiš i gdje se vidi.';
  @override
  String get guideOpen => 'Otvori vodič';
  @override
  String get projectKindAdd => 'Dodaj vrstu bilješke';
  @override
  String get projectTypeNews => 'Novo u vrsti aplikacije';
  @override
  String get projectTypeNewsAbout =>
      'Ova je vrsta kopija. Označeno joj se dodaje, a ništa se drugo ne '
      'mijenja.';
  @override
  String get fieldStoryDate => 'datum u priči';
  @override
  String get fieldPicture => 'slika';
  @override
  String get fieldFile => 'datoteka';
  @override
  String get fileFromDevice => 'S ovog uređaja…';
  @override
  String get fieldChoice => 'izbor';
  @override
  String get fieldLink => 'poveznica na bilješku';
  @override
  String get fieldLinks => 'poveznice na bilješke';
  @override
  String get fieldChoices => 'Vrijednosti, jedna po retku';
  @override
  String get fieldLinkAny => 'Bilo koja bilješka';
  @override
  String get fieldShownIn => 'Prikazuje se i u';
  @override
  String get fieldRenameNotes => 'Preimenovati ga i u bilješkama?';
  @override
  String get projectPartOf => 'Dio projekta';
  @override
  String get overviewMisplaced => 'Dio samog sebe ili projekta kojeg nema';
  @override
  String get overviewLoose => 'Bilješke izvan poglavlja';
  @override
  String get overviewAlone => 'Likovi bez prizora';
  @override
  String get manuscriptSceneTitles => 'Naslovi bilješki';
  @override
  String get manuscriptGone => 'Bilješke kojih više nema';
  @override
  String get storyRealCalendar => 'Stvarni kalendar';
  @override
  String get storyNewCalendar => 'Novi kalendar';
  @override
  String get storyMainCalendar => 'Glavni kalendar';
  @override
  String get storyMakeMain => 'Postavi kao glavni kalendar';
  @override
  String get storyOtherCalendar =>
      'Način čitanja i upisivanja datuma: bilješke zadržavaju datum glavnog '
      'kalendara.';
  @override
  String get storyMonths => 'Mjeseci';
  @override
  String get storyAddMonth => 'Dodaj mjesec';
  @override
  String get storyMonthBroken => 'Nedostaje broj dana';
  @override
  String get storyDays => 'Dani';
  @override
  String get storyLeapDays => 'Prijestupni dani';
  @override
  String get storyLeapEvery => 'Svakih koliko godina';
  @override
  String get storyWeek => 'Dani u tjednu';
  @override
  String get storyEra => 'Nakon godine';
  @override
  String get storyEraBefore => 'Prije prve godine';
  @override
  String get storyFirstDay => 'Njegov prvi dan pada na';
  @override
  String get storySharedDay => 'Navedi zajednički dan';
  @override
  String get storySameDays => 'Isti dani u oba';
  @override
  String get storyTime => 'Vrijeme';
  @override
  String get storyOutside => 'Datumi kojih kalendar nema';
  @override
  String get storyDatesMoved => 'Ovi bi datumi značili drugi dan';
  @override
  String get storyDatesLeave => 'Ostavi datume';
  @override
  String get storyDatesMove => 'Pomakni datume';
  @override
  String get timelineTitle => 'Vremenska crta';
  @override
  String get timelineChronology => 'Kronologija';
  @override
  String get timelinePlot => 'Radnja';
  @override
  String get timelineCompact => 'Sažeto';
  @override
  String get timelineToScale => 'U mjerilu';
  @override
  String get timelineOutOfOrder => 'Ispričano izvan redoslijeda';
  @override
  String get timelineNoDate => 'Bez datuma';
  @override
  String get timelineAbout =>
      'Dajte bilješci datum i bit će ovdje, redom kojim se stvari događaju.';
  @override
  String get timelineChanged =>
      'Nije učinjeno: bilješka se promijenila. Pokušajte ponovno.';
  @override
  String get timelineBoth => 'Kronologija i radnja';
  @override
  String get timelinePresent => 'Prisutan';
  @override
  String get timelineTwice => 'U dva prizora istodobno';
  @override
  String get timelineSetTime => 'Postavi vrijeme';
  @override
  String get timelineRows => 'Redci…';
  @override
  String get timelineAllRows => 'Svi';
  @override
  String get novelUntil => 'Do';
  @override
  String get novelWhen => 'Kada';
  @override
  String get novelPov => 'Točka gledišta';
  @override
  String get novelStatus => 'Stanje';
  @override
  String get novelPortrait => 'Portret';
  @override
  String get novelRole => 'Uloga';
  @override
  String get novelAge => 'Dob';
  @override
  String get novelBorn => 'Rođenje';
  @override
  String get novelHome => 'Živi u';
  @override
  String get novelWants => 'Želi';
  @override
  String get novelFears => 'Boji se';
  @override
  String get novelTies => 'Veze';
  @override
  String get novelPicture => 'Slika';
  @override
  String get novelIdea => 'Ideja';
  @override
  String get novelDraft => 'Skica';
  @override
  String get novelRevision => 'Revizija';
  @override
  String get novelDone => 'Gotovo';
  @override
  String get novelProtagonist => 'Protagonist';
  @override
  String get novelAlly => 'Saveznik';
  @override
  String get novelAntagonist => 'Antagonist';
  @override
  String get novelSpeaks => 'Kako govori';
  @override
  String get novelChanges => 'Što se mijenja';
  @override
  String templateProblemFieldEmpty(String name) =>
      '„$name” treba svoje postavke ispod sebe, na primjer label: Ime';
  @override
  String templateProblemFieldKind(String name, String kinds) =>
      'nepoznata vrsta polja „$name”; vrste su: $kinds';
  @override
  String templateProblemFieldSetting(String name, String settings) =>
      'nepoznata postavka „$name”; polje ima: $settings';
  @override
  String get templateProblemFieldChoice =>
      'choice: treba popis, na primjer [a, b]';
  @override
  String get newWhiteboardHere => 'Nova ploča ovdje';
  @override
  String get newWhiteboardTitle => 'Nova ploča';
  @override
  String get newWhiteboardDefault => 'Moja ploča';
  @override
  String get whiteboardChangedSize => 'Promijenjena veličina';
  @override
  String get whiteboardChangedText => 'Tekst promijenjen';
  @override
  String get whiteboardChangedColor => 'Boja promijenjena';
  @override
  String get whiteboardChangedName => 'Preimenovano';
  @override
  String get whiteboardChangedFile => 'Druga datoteka';
  @override
  String get whiteboardChangedPart => 'Drugi dio datoteke';
  @override
  String get whiteboardChangedAddress => 'Druga adresa';
  @override
  String get whiteboardChangedBackground => 'Pozadina promijenjena';
  @override
  String get whiteboardChangedKind => 'Druga vrsta kartice';
  @override
  String get whiteboardChangedOther => 'Promijenjeni drugi detalji';
  @override
  String get whiteboardChangedLabel => 'Oznaka promijenjena';
  @override
  String get whiteboardChangedCards => 'Između drugih kartica';
  @override
  String get whiteboardChangedEnds => 'Promijenjene strane ili krajevi';
  @override
  String get whiteboardEmpty => 'Ova ploča je prazna.';
  @override
  String get whiteboardUnreadable => 'Ovu ploču nije bilo moguće pročitati.';
  @override
  String whiteboardKeptTwice(String name) =>
      '„$name”: tekst je promijenjen na dva mjesta. Zadržana su oba, jedan '
      'pokraj drugoga.';
  @override
  String get whiteboardChangedOnDisk =>
      'Drugi je program promijenio ovu ploču. Ta je verzija sačuvana u '
      'povijesti.';
  @override
  String get whiteboardSaveFailed =>
      'Ploču nije bilo moguće spremiti. Niman će pokušati ponovno.';
  @override
  String get whiteboardGone =>
      'Ove ploče više nema na disku. Njezin sadržaj ostaje ovdje.';
  @override
  String get whiteboardSaveAgain => 'Spremi ponovno';
  @override
  String get whiteboardAddText => 'Dodaj tekstnu karticu';
  @override
  String get whiteboardFit => 'Prilagodi zaslonu';
  @override
  String get whiteboardCards => 'Kartice';
  @override
  String get whiteboardArrows => 'Strelice';
  @override
  String get whiteboardTurnUndoNotice =>
      'Kartica je opet tekst; napomena ostaje u knjižnici.';
  @override
  String get whiteboardIdTwice =>
      'Nije promijenjeno: druga kartica ili strelica u datoteci ima isti id.';
  @override
  String get whiteboardOutsideGroups => 'Izvan grupa';
  @override
  String get whiteboardNoteMissing => 'Napomena nije pronađena';
  @override
  String get whiteboardLookFor => 'Potraži je';
  @override
  String whiteboardInGroup(String group) => 'U grupi: $group';
  @override
  String whiteboardArrowTo(String names) => 'Strelica prema: $names';
  @override
  String whiteboardArrowFrom(String names) => 'Strelica od: $names';
  @override
  String whiteboardArrowBoth(String names) => 'Strelica u oba smjera: $names';
  @override
  String whiteboardArrowLine(String names) => 'Crta do: $names';
  @override
  String get whiteboardConnectCard => 'Poveži s drugom karticom';
  @override
  String get whiteboardMoveToGroup => 'Premjesti u drugu grupu';
  @override
  String get whiteboardAddToGroup => 'Dodaj karticu ovdje';
  @override
  String get whiteboardAddHere => 'Dodaj na sredinu zaslona';
  @override
  String get whiteboardAddLibraryNote => 'Napomena ili datoteka iz knjižnice';
  @override
  String get whiteboardAddSystemFile => 'Slika ili datoteka';
  @override
  String get whiteboardAddFromLibrary => 'Dodaj napomenu ili datoteku';
  @override
  String get whiteboardFindFile => 'Traži napomene i datoteke';
  @override
  String get whiteboardAlreadyHere => 'Već je na ovoj ploči';
  @override
  String get whiteboardEditText => 'Uredi tekst';
  @override
  String get whiteboardFileMissing => 'Datoteka nije pronađena';
  @override
  String get whiteboardKindText => 'Tekst';
  @override
  String get whiteboardKindNote => 'Napomena';
  @override
  String get whiteboardKindPicture => 'Slika';
  @override
  String get whiteboardKindBook => 'Knjiga';
  @override
  String get whiteboardKindPdf => 'PDF';
  @override
  String get whiteboardKindComic => 'Strip';
  @override
  String get whiteboardKindAudio => 'Audio';
  @override
  String get whiteboardKindVideo => 'Video';
  @override
  String get whiteboardKindWhiteboard => 'Ploča';
  @override
  String get whiteboardKindFile => 'Datoteka';
  @override
  String get whiteboardKindPage => 'Web-stranica';
  @override
  String get whiteboardKindGroup => 'Grupa';
  @override
  String get whiteboardKindOther => 'Kartica';
  @override
  String get whiteboardEmptyText => 'Prazan tekst';
  @override
  String get whiteboardUnnamedGroup => 'Grupa bez naziva';
  @override
  String get whiteboardOpenAddressTitle => 'Otvoriti drugom aplikacijom?';
  @override
  String get whiteboardOpenAddressBody =>
      'Ova adresa nije web-stranica. Otvorit će je druga aplikacija:';
  @override
  String get whiteboardConnectPrompt => 'Dodirnite karticu do koje vodi';
  @override
  String get whiteboardAddCard => 'Dodaj';
  @override
  String get whiteboardGroupName => 'Naziv grupe';
  @override
  String get whiteboardArrowLabel => 'Oznaka strelice';
  @override
  String whiteboardArrowFromTo(String from, String to) =>
      'Strelica: „$from” → „$to”';
  @override
  String get whiteboardArrowHeadStart => 'Vrh na početku';
  @override
  String get whiteboardArrowHeadEnd => 'Vrh na kraju';
  @override
  String get whiteboardConnect => 'Poveži';
  @override
  String whiteboardConnectFrom(String name) => 'Od: „$name”';
  @override
  String get whiteboardBringToFront => 'Stavi ispred';
  @override
  String get whiteboardSendToBack => 'Stavi iza';
  @override
  String get whiteboardTurnIntoNote => 'Pretvori u napomenu';
  @override
  String get whiteboardCopyCards => 'Kopiraj kartice';
  @override
  String get whiteboardPaste => 'Zalijepi';
  @override
  String get whiteboardColorCyan => 'Cijan';
  @override
  String get whiteboardChooseText => 'Odaberi tekst';
  @override
  String whiteboardTextsTwice(int count) => 'Tekstovi sačuvani dvaput: $count';
  @override
  String whiteboardChosen(int count) => 'Odabrano: $count';
  @override
  String get whiteboardFirstText => 'Prvi tekst';
  @override
  String get whiteboardSecondText => 'Drugi tekst';
  @override
  String get whiteboardMergedAlready => 'Već spojeno';
  @override
  String get whiteboardFromElsewhere => 'S drugog mjesta';
  @override
  String get whiteboardExportPdf => 'Izvezi kao PDF';
  @override
  String get whiteboardZoomTo100 => 'Zumiraj na 100 %';
  @override
  String get whiteboardNameNewNote => 'Naziv napomene';
  @override
  String get whiteboardWebAddress => 'Adresa stranice';
  @override
  String get whiteboardSelectionLabel => 'Što je odabrano';
  @override
  String get kanbanColumnTodo => 'Za napraviti';
  @override
  String get kanbanColumnDoing => 'U tijeku';
  @override
  String get kanbanColumnDone => 'Gotovo';
  @override
  String get showKanbanTooltip => 'Prikaži ploču';
  @override
  String get kanbanAddCard => 'Dodaj karticu';
  @override
  String get kanbanAddColumn => 'Dodaj stupac';
  @override
  String get kanbanCardHint => 'Naslov kartice';
  @override
  String get kanbanColumnHint => 'Naziv stupca';
  @override
  String get kanbanCardActions => 'Radnje kartice';
  @override
  String get kanbanColumnActions => 'Radnje stupca';
  @override
  String get kanbanDeleteColumn => 'Izbriši stupac';
  @override
  String get kanbanMoveLeft => 'Premjesti ulijevo';
  @override
  String get kanbanMoveRight => 'Premjesti udesno';
  @override
  String get kanbanMoveUp => 'Premjesti gore';
  @override
  String get kanbanMoveDown => 'Premjesti dolje';
  @override
  String kanbanCardLabel(int position, int total, String column) =>
      'Kartica $position od $total, stupac $column';
  @override
  String kanbanMovedTo(String column, int position, int total) =>
      'Premješteno u $column, mjesto $position od $total';
  @override
  String get kanbanMoveTo => 'Premjesti u…';
  @override
  String get kanbanLongPressHint => 'Dugo pritisnite karticu da je premjestite';
  @override
  String get kanbanEmptyColumn => 'Nema kartica u ovom stupcu';
  @override
  String get kanbanEditCard => 'Uredi karticu';
  @override
  String get kanbanSetLimit => 'Postavi ograničenje kartica…';
  @override
  String get kanbanClearLimit => 'Ukloni ograničenje';
  @override
  String get kanbanLimitHint => 'Najviše kartica u stupcu';
  @override
  String get kanbanCollapseColumn => 'Sažmi stupac';
  @override
  String get kanbanExpandColumn => 'Proširi stupac';
  @override
  String get kanbanUnsorted => 'Bez stupca';
  @override
  String get kanbanQueryNoColumns =>
      'Dodajte popis columns: u frontmatter kako biste odredili stupce ploče.';
  @override
  String kanbanQueryEmpty(String tag) =>
      'Nijedna bilješka još nema oznaku #$tag';
  @override
  String taskLinkOpenTooltip(String path) => 'Otvori $path';
  @override
  String get tasksForNoteTitle => 'Zadaće za ovu napomenu';
  @override
  String get tasksForNoteEmpty => 'Nijedna zadaća ne vodi na ovu napomenu';
  @override
  String get tasksForNoteNew => 'Nova zadaća';
  @override
  String get tasksForNoteNewHere => 'Nova zadaća za ovu napomenu';
  @override
  String get moveToTasks => 'Premjesti u zadaće';
  @override
  String get moveToTasksConfirm => 'Premjesti';
  @override
  String get movedToTasksOne => 'Premješteno u zadaće';
  @override
  String movedToTasks(int n) => 'Premješteno u zadaće: $n';
  @override
  String get moveToTasksHasSubItems => 'Ima podstavke — prvo premjestite njih';
  @override
  String get moveToTasksNeedsItem => 'Postavite pokazivač na stavku s kvačicom';
  @override
  String get moveToTasksSubtitle =>
      'Pretvara stavke s kvačicom u zadaće i uklanja ih iz napomene';
  @override
  String get todoBlockTitle => 'Zadaci';
  @override
  String get todoBlockLinkedHere => 'povezano s ovom bilješkom';
  @override
  String todoBlockLinkedTo(String note) => 'povezano s $note';
  @override
  String todoBlockProject(String name) => 'projekt $name';
  @override
  String todoBlockContext(String name) => 'kontekst $name';
  @override
  String todoBlockTag(String name) => 'oznaka $name';
  @override
  String viewNot(String what) => 'nije $what';
  @override
  String viewWith(String what) => 's poljem „$what”';
  @override
  String viewWithout(String what) => 'bez polja „$what”';
  @override
  String get todoBlockDueOverdue => 'zakašnjelo';
  @override
  String get todoBlockDueToday => 'rok danas';
  @override
  String todoBlockDueWithin(int days) => 'rok u idućih $days dana';
  @override
  String todoBlockDueOn(String date) => 'rok $date';
  @override
  String todoBlockDueBetween(String from, String to) => 'rok od $from do $to';
  @override
  String todoBlockPriority(String range) => 'prioritet $range';
  @override
  String get todoBlockDoneOnly => 'završeno';
  @override
  String get todoBlockOpenAndDone => 'otvoreno i završeno';
  @override
  String get todoBlockSortPriority => 'po prioritetu';
  @override
  String get todoBlockSortFile => 'redom iz datoteke';
  @override
  String todoBlockUnknownKey(String key) => 'Nepoznat ključ $key';
  @override
  String todoBlockUnknownKeySuggest(String key, String suggestion) =>
      'Nepoznat ključ $key — mislili ste $suggestion?';
  @override
  String todoBlockBadValue(String key, String value, String expected) =>
      'Ne mogu pročitati “$value” za $key. Očekuje se: $expected';
  @override
  String todoBlockMissingValue(String key) => '$key traži vrijednost';
  @override
  String get todoBlockNoColon => 'Očekuje se “ključ: vrijednost”';
  @override
  String todoBlockRepeatedKey(String key) => '$key je naveden dvaput';
  @override
  String todoBlockLine(int n) => 'Redak $n bloka';
  @override
  String todoBlockNoNote(String name) => 'Nijedna bilješka ne odgovara $name';
  @override
  String todoBlockSeveralNotes(String name) => 'Više bilješki odgovara $name';

  // Recurring tasks (#1189): a rule in words, and the Repeat row.
  @override
  String recurDays(int n) => n == 1 ? 'svaki dan' : 'svakih $n dana';
  @override
  String recurWeeks(int n) => n == 1
      ? 'svaki tjedan'
      : (n % 10 >= 2 && n % 10 <= 4 && !(n % 100 >= 12 && n % 100 <= 14))
      ? 'svaka $n tjedna'
      : 'svakih $n tjedana';
  @override
  String recurMonths(int n) => n == 1
      ? 'svaki mjesec'
      : (n % 10 >= 2 && n % 10 <= 4 && !(n % 100 >= 12 && n % 100 <= 14))
      ? 'svaka $n mjeseca'
      : 'svakih $n mjeseci';
  @override
  String recurYears(int n) => n == 1
      ? 'svake godine'
      : (n % 10 >= 2 && n % 10 <= 4 && !(n % 100 >= 12 && n % 100 <= 14))
      ? 'svake $n godine'
      : 'svakih $n godina';
  @override
  String recurBusinessDays(int n) =>
      n == 1 ? 'svaki radni dan' : 'svakih $n radnih dana';
  @override
  String recurOnWeekdays(String rule, String days) => '$rule: $days';
  @override
  String recurNthWeekday(String rule, int nth, int weekday) {
    final i = nth == -1 ? 4 : nth - 1;
    final ord = (const <int>{3, 6, 7}.contains(weekday)
        ? const ['1.', '2.', '3.', '4.', 'posljednja']
        : const ['1.', '2.', '3.', '4.', 'posljednji'])[i];
    return '$rule, $ord ${weekdayNames[weekday - 1]}';
  }

  @override
  String recurFromDue(String rule) => '$rule, od roka';
  @override
  String get todoRepeat => 'Ponavljanje';
  @override
  String get todoRepeatNever => 'Nikad';
  @override
  String get todoRepeatCustom => 'Prilagođeno…';
  @override
  String get recurEvery => 'Svakih';
  @override
  String get recurUnitDays => 'Dani';
  @override
  String get recurUnitWeeks => 'Tjedni';
  @override
  String get recurUnitMonths => 'Mjeseci';
  @override
  String get recurUnitYears => 'Godine';
  @override
  String get recurFromDueDate => 'Od roka';
  @override
  String get recurFromCompletion => 'Od dovršetka';

  @override
  String get settingsSectionDictionaries => 'Rječnici';

  @override
  String get dictionariesIntro =>
      'Značenja se traže u rječnicima pohranjenima na ovom uređaju, po jedan '
      'za svaki jezik. Pretraživanje nikad ne ide na mrežu.';

  @override
  String get dictionariesInstalled => 'Instalirani';

  @override
  String get dictionariesDownload => 'Preuzmi rječnik';

  @override
  String get dictionariesSearchHint => 'Traži jezik';

  @override
  String get dictionariesNoneInstalled =>
      'Još nije instaliran nijedan rječnik.';

  @override
  String get dictionariesUnavailable => 'Još nema rječnika za preuzimanje.';

  @override
  String get dictionariesNoMatch => 'Nijedan jezik ne odgovara pretrazi.';

  @override
  String get dictionariesAllInstalled =>
      'Svi dostupni rječnici su instalirani.';

  @override
  String dictionaryDefinitions(String language) => 'Definicije: $language';

  @override
  String dictionaryServes(String languages) => 'Za: $languages';

  @override
  String dictionaryDeleteTitle(String language) =>
      'Izbrisati rječnik $language?';

  @override
  String dictionaryDeleteBody(String size) =>
      'Oslobađa $size. Možete ga ponovno preuzeti.';

  @override
  String get dictionaryUnpacking => 'Raspakiravanje…';

  @override
  String dictionaryIndexing(int percent) => 'Izrada indeksa… $percent %';

  @override
  String dictionaryUnusable(String reason) => 'Ne može se koristiti: $reason';

  @override
  String dictionaryRemoveFailed(String language, String reason) =>
      'Rječnik $language nije bilo moguće izbrisati: $reason';

  @override
  String get dictionaryPdfLanguageTitle => 'Jezik PDF-a';

  @override
  String get dictionaryPdfLanguageNote =>
      'PDF ne kaže kojim je jezikom pisan pa se koristi prvi jezik provjere '
      'pravopisa biblioteke dok ga ne promijenite u ploči značenja. Odabir '
      'se pamti za tu datoteku.';

  @override
  String get dictionaryNotice =>
      'Rječnici su u mapi podataka aplikacije, ne u biblioteci: ne '
      'sinkroniziraju se i nisu bilješke. Indeks rječnika sam se ponovno '
      'izgradi ako se izbriše.';

  @override
  String get dictionaryLicense =>
      'Tekstovi iz Wiktionaryja, CC BY-SA 4.0 i GFDL, izdvojeni alatom '
      'wiktextract.';

  @override
  String dictionaryIndexFailed(String reason) =>
      'Indeks nije bilo moguće izraditi: $reason';

  // Look up (#1383).
  @override
  String get lookUpAction => 'Značenje';

  @override
  String get lookUpSelectWord => 'Označite riječ da vidite njezino značenje';

  @override
  String get lookUpCopy => 'Kopiraj definiciju';

  @override
  String get lookUpAnnotate => 'Dodaj definiciju kao bilješku';

  @override
  String get lookUpLanguageTitle => 'Traži u';

  @override
  String get lookUpBack => 'Natrag na prethodno traženje';

  @override
  String lookUpFromForm(String form) => 'Iz oblika „$form“';

  @override
  String lookUpFromFormTags(String form, String tags) =>
      'Iz oblika „$form“, $tags';

  @override
  String lookUpFormOf(String tags, String lemma) => '$tags od „$lemma“';

  @override
  String lookUpFormOfPlain(String lemma) => 'Oblik riječi „$lemma“';

  @override
  String get lookUpForms => 'Oblici';

  @override
  String lookUpAlsoSpelled(String spelling) => 'Piše se i „$spelling“';

  @override
  String get lookUpDefinitionEnglish => 'Definicija na engleskom';

  @override
  String get lookUpDidYouMean => 'Možda misliš';

  @override
  String get lookUpNearby => 'Obližnje natuknice';

  @override
  String lookUpNoDefinition(String language) => '$language · nema definicije';

  @override
  String lookUpNotFound(String language) =>
      'Rječnik za $language nema natuknicu za ovo, ni oblik iz kojeg bi se '
      'izvela.';

  @override
  String lookUpNoPack(String language) =>
      'Na ovom uređaju nema rječnika za $language.';

  @override
  String lookUpDownloadPack(String language, String size) =>
      'Preuzmi $language · $size';

  @override
  String get lookUpOrChangeLanguage => 'ili promijeni jezik';

  @override
  String lookUpNoPackOffered(String language) =>
      'Rječnik za $language još nije dostupan za preuzimanje.';

  @override
  String lookUpUnavailable(String language) =>
      'Rječnik za $language nije moguće koristiti.';

  @override
  String get lookUpOpenSettings => 'Otvori rječnike u postavkama';

  @override
  Map<String, String> get lookUpGrammar => const {
    'noun': 'imenica',
    'name': 'vlastita imenica',
    'verb': 'glagol',
    'adj': 'pridjev',
    'adv': 'prilog',
    'pron': 'zamjenica',
    'det': 'determinativ',
    'prep': 'prijedlog',
    'postp': 'postpozicija',
    'conj': 'veznik',
    'intj': 'uzvik',
    'num': 'broj',
    'article': 'član',
    'particle': 'čestica',
    'prefix': 'prefiks',
    'suffix': 'sufiks',
    'phrase': 'fraza',
    'proverb': 'poslovica',
    'abbrev': 'kratica',
    'contraction': 'kontrakcija',
    'masculine': 'muški rod',
    'feminine': 'ženski rod',
    'neuter': 'srednji rod',
    'common': 'zajednički rod',
    'singular': 'jednina',
    'plural': 'množina',
    'dual': 'dual',
    'first-person': 'prvo lice',
    'second-person': 'drugo lice',
    'third-person': 'treće lice',
    'present': 'prezent',
    'past': 'prošlo vrijeme',
    'future': 'buduće vrijeme',
    'imperfect': 'imperfekt',
    'preterite': 'preterit',
    'participle': 'particip',
    'infinitive': 'infinitiv',
    'gerund': 'gerund',
    'indicative': 'indikativ',
    'subjunctive': 'konjunktiv',
    'conditional': 'kondicional',
    'imperative': 'imperativ',
    'comparative': 'komparativ',
    'superlative': 'superlativ',
    'diminutive': 'deminutiv',
    'nominative': 'nominativ',
    'accusative': 'akuzativ',
    'genitive': 'genitiv',
    'dative': 'dativ',
    'definite': 'određeni',
    'indefinite': 'neodređeni',
    'active': 'aktiv',
    'passive': 'pasiv',
    'alternative': 'alternativni oblik',
  };

  @override
  String get shortcutReaderSection => 'Čitanje knjiga i PDF-ova';

  @override
  String get diagramBuilderTitleFlowchart => 'Novi dijagram toka';
  @override
  String get diagramBuilderTitleSequence => 'Novi dijagram slijeda';
  @override
  String get diagramBuilderTitlePie => 'Novi kružni dijagram';
  @override
  String get diagramBuilderTitleMindMap => 'Nova mentalna mapa';
  @override
  String get diagramBuilderEditTitleMindMap => 'Uredi mentalnu mapu';
  @override
  String diagramBuilderSummaryMindMap(int topics) =>
      'Mentalna mapa. Teme: $topics.';
  @override
  String get diagramBuilderAddTopicUnder => 'Dodaj temu ispod ove';
  @override
  String get diagramBuilderAddTopicBeside => 'Dodaj temu pokraj ove';
  @override
  String get diagramBuilderDeleteTopicTitle => 'Obrisati ovu temu?';
  @override
  String diagramBuilderDeleteTopicBody(int count) =>
      'Brisanjem se brišu i teme ispod nje: $count.';
  @override
  String get diagramBuilderShapePlain => 'Bez obrisa';
  @override
  String get diagramBuilderShapeCloud => 'Oblak';
  @override
  String get diagramBuilderShapeBang => 'Prasak';
  @override
  String get diagramBuilderTitleGantt => 'Novi gantogram';
  @override
  String get diagramBuilderEditTitleGantt => 'Uredi gantogram';
  @override
  String diagramBuilderSummaryGantt(int tasks) => 'Gantogram. Zadaci: $tasks.';
  @override
  String get diagramBuilderEmptyGantt => 'Dodaj zadatak da vidiš gantogram.';
  @override
  String get diagramBuilderAddTask => 'Zadatak';
  @override
  String get diagramBuilderAddTaskAfter => 'Dodaj zadatak iza ovoga';
  @override
  String get diagramBuilderTaskStarts => 'Počinje';
  @override
  String get diagramBuilderTaskEnds => 'Završava';
  @override
  String get diagramBuilderTaskPrevious => 'Kad završi prethodni';
  @override
  String get diagramBuilderTaskOnDate => 'Na datum';
  @override
  String diagramBuilderTaskUntil(String name) => 'Do početka: $name';
  @override
  String get diagramBuilderTaskLasts => 'Traje';
  @override
  String get diagramBuilderTaskHours => 'Sati';
  @override
  String get diagramBuilderTaskMinutes => 'Minute';
  @override
  String diagramBuilderTaskDateInvalid(String format) =>
      'Napiši ga kao $format';
  @override
  String get diagramBuilderTaskProgress => 'Napredak';
  @override
  String get diagramBuilderTaskPlanned => 'Planirano';
  @override
  String get diagramBuilderTaskActive => 'U tijeku';
  @override
  String get diagramBuilderTaskDone => 'Gotovo';
  @override
  String get diagramBuilderTaskCritical => 'Kritično';
  @override
  String get diagramBuilderTaskMilestone => 'Prekretnica';
  @override
  String get diagramBuilderDaysOff => 'Neradni dani';
  @override
  String get diagramBuilderDayOff => 'Datum';
  @override
  String get diagramBuilderAxisFormat => 'Datumi na osi';
  @override
  String get diagramBuilderTitleTimeline => 'Nova vremenska crta';
  @override
  String get diagramBuilderEditTitleTimeline => 'Uredi vremensku crtu';
  @override
  String diagramBuilderSummaryTimeline(int periods, int events) =>
      'Vremenska crta. Razdoblja: $periods. Događaji: $events.';
  @override
  String get diagramBuilderEmptyTimeline =>
      'Dodaj razdoblje da vidiš vremensku crtu.';
  @override
  String get diagramBuilderAddPeriod => 'Razdoblje';
  @override
  String get diagramBuilderDeletePeriodTitle => 'Obrisati ovo razdoblje?';
  @override
  String diagramBuilderDeletePeriodBody(int count) =>
      'Brisanjem se brišu i njegovi događaji: $count.';
  @override
  String get diagramBuilderTitleState => 'Novi dijagram stanja';
  @override
  String get diagramBuilderEditTitleState => 'Uredi dijagram stanja';
  @override
  String diagramBuilderSummaryState(int states, int arrows) =>
      'Dijagram stanja. Stanja: $states. Strelice: $arrows.';
  @override
  String get diagramBuilderEmptyState => 'Dodaj stanje da vidiš dijagram.';
  @override
  String diagramBuilderStatesTab(int count) => 'Stanja $count';
  @override
  String get diagramBuilderAddState => 'Stanje';
  @override
  String get diagramBuilderAddStateAfter => 'Dodaj stanje iza ovoga';
  @override
  String get diagramBuilderAddStateBeside => 'Dodaj stanje pokraj ovoga';
  @override
  String get diagramBuilderShapeStart => 'Početak';
  @override
  String get diagramBuilderShapeEnd => 'Kraj';
  @override
  String get diagramBuilderShapeFork => 'Grananje ili spajanje';
  @override
  String get diagramBuilderNoStates => 'Još nema stanja. Dodaj ga ispod.';
  @override
  String get diagramBuilderNoStateArrows =>
      'Još nema strelica. Spoji dva stanja gumbom Strelica.';
  @override
  String get diagramBuilderDeleteStateTitle => 'Obrisati ovo stanje?';
  @override
  String diagramBuilderGroupStates(int count) => 'Stanja u njoj: $count';
  @override
  String get diagramBuilderNoStateGroups =>
      'Još nema grupa. Grupa je stanje koje sadrži druga.';
  @override
  String diagramBuilderNoteOn(String name) => 'Bilješka uz: $name';
  @override
  String get diagramBuilderClose => 'Zatvori';
  @override
  String get diagramBuilderInsert => 'Umetni';
  @override
  String get diagramBuilderDiscardTitle => 'Odbaciti ovaj dijagram?';
  @override
  String get diagramBuilderDiscardBody =>
      'Ono što je ovdje napravljeno još nije u bilješci.';
  @override
  String get diagramBuilderDiscard => 'Odbaci';
  @override
  String get diagramBuilderKeepEditing => 'Nastavi uređivati';
  @override
  String get diagramBuilderPreviewCaption =>
      'Nacrtao Niman, onako kako će izgledati u bilješci';
  @override
  String get diagramBuilderMermaidText => 'Mermaid tekst';
  @override
  String get diagramBuilderFit => 'Prilagodi prikazu';
  @override
  String diagramBuilderSummaryFlowchart(int steps, int arrows) =>
      'Dijagram toka. Koraci: $steps. Strelice: $arrows.';
  @override
  String diagramBuilderSummarySequence(int participants, int items) =>
      'Dijagram slijeda. Sudionici: $participants. Poruke i napomene: $items.';
  @override
  String diagramBuilderSummaryPie(int slices) =>
      'Kružni dijagram. Isječci: $slices.';
  @override
  String get diagramBuilderEmptyFlowchart =>
      'Dodaj korak da vidiš dijagram toka.';
  @override
  String get diagramBuilderEmptySequence =>
      'Dodaj sudionika da vidiš dijagram.';
  @override
  String get diagramBuilderEmptyPie =>
      'Dodaj isječak s vrijednošću većom od nule da vidiš kružni dijagram.';
  @override
  String get diagramBuilderCannotDraw => 'Ovo se još ne može nacrtati.';
  @override
  String get diagramBuilderMore => 'Više radnji';
  @override
  String get diagramBuilderDragHandle => 'Povuci za promjenu redoslijeda';
  @override
  String get diagramBuilderLabel => 'Oznaka';
  @override
  String get diagramBuilderText => 'Tekst';
  @override
  String get diagramBuilderFrom => 'Od';
  @override
  String get diagramBuilderTo => 'Do';
  @override
  String get diagramBuilderTitle => 'Naslov';
  @override
  String get diagramBuilderShowValues => 'Prikaži vrijednosti';
  @override
  String get diagramBuilderSlices => 'Isječci';
  @override
  String diagramBuilderTotal(String total) => 'Ukupno $total';
  @override
  String get diagramBuilderAddSlice => 'Isječak';
  @override
  String get diagramBuilderValue => 'Vrijednost';
  @override
  String get diagramBuilderValueDown => 'Smanji vrijednost';
  @override
  String get diagramBuilderValueUp => 'Povećaj vrijednost';
  @override
  String get diagramBuilderValueInvalid => 'Unesi broj veći od nule';
  @override
  String get diagramBuilderDirection => 'Smjer';
  @override
  String get diagramBuilderDirectionDown => 'Dolje';
  @override
  String get diagramBuilderDirectionRight => 'Desno';
  @override
  String get diagramBuilderDirectionUp => 'Gore';
  @override
  String get diagramBuilderDirectionLeft => 'Lijevo';
  @override
  String diagramBuilderStepsTab(int count) => 'Koraci $count';
  @override
  String diagramBuilderArrowsTab(int count) => 'Strelice $count';
  @override
  String get diagramBuilderAddStep => 'Korak';
  @override
  String get diagramBuilderAddChoice => 'Odluka';
  @override
  String get diagramBuilderAddArrow => 'Strelica';
  @override
  String get diagramBuilderShape => 'Oblik';
  @override
  String get diagramBuilderShapeBox => 'Okvir';
  @override
  String get diagramBuilderShapeRounded => 'Zaobljeni okvir';
  @override
  String get diagramBuilderShapePill => 'Kapsula';
  @override
  String get diagramBuilderShapeChoice => 'Odluka';
  @override
  String get diagramBuilderShapeCircle => 'Krug';
  @override
  String get diagramBuilderNoSteps => 'Još nema koraka. Dodaj jedan ispod.';
  @override
  String get diagramBuilderNoArrows =>
      'Još nema strelica. Spoji dva koraka gumbom Strelica.';
  @override
  String get diagramBuilderDeleteStepTitle => 'Obrisati ovaj korak?';
  @override
  String diagramBuilderDeleteStepBody(int arrows) =>
      'Brisanjem se brišu i strelice povezane s njim: $arrows.';
  @override
  String get diagramBuilderEdit => 'Uredi';
  @override
  String get diagramBuilderNewArrow => 'Nova strelica';
  @override
  String get diagramBuilderEditArrow => 'Uredi strelicu';
  @override
  String get diagramBuilderSwap => 'Zamijeni Od i Do';
  @override
  String get diagramBuilderLine => 'Crta';
  @override
  String get diagramBuilderLineSolid => 'Puna';
  @override
  String get diagramBuilderLineDotted => 'Točkasta';
  @override
  String get diagramBuilderLineThick => 'Debela';
  @override
  String get diagramBuilderLineHidden => 'Skrivena';
  @override
  String get diagramBuilderEnds => 'Krajevi';
  @override
  String get diagramBuilderEndsArrow => 'Strelica';
  @override
  String get diagramBuilderEndsBoth => 'Oba smjera';
  @override
  String get diagramBuilderEndsNone => 'Nijedan';
  @override
  String get diagramBuilderEndsCircle => 'Krug';
  @override
  String get diagramBuilderEndsCross => 'Križić';
  @override
  String get diagramBuilderArrowAdd => 'Dodaj strelicu';
  @override
  String get diagramBuilderArrowSave => 'Spremi';
  @override
  String get diagramBuilderAddAfter => 'Dodaj korak iza ovoga';
  @override
  String get diagramBuilderAddBeside => 'Dodaj korak pokraj ovoga';

  @override
  String get diagramBuilderDrawingTab => 'Crtež';

  @override
  String get diagramBuilderListTab => 'Popis';

  @override
  String get diagramBuilderDragToConnect => 'Povucite za povezivanje';

  @override
  String get diagramBuilderAddParticipantAfter => 'Dodaj sudionika iza ovoga';
  @override
  String get diagramBuilderShapeDoubleCircle => 'Dvostruki krug';
  @override
  String get diagramBuilderShapeSubroutine => 'Potproces';
  @override
  String get diagramBuilderShapeDatabase => 'Baza podataka';
  @override
  String get diagramBuilderShapeHexagon => 'Šesterokut';
  @override
  String get diagramBuilderShapeFlag => 'Zastava';
  @override
  String get diagramBuilderShapeParallelogram => 'Paralelogram nagnut udesno';
  @override
  String get diagramBuilderShapeParallelogramAlt =>
      'Paralelogram nagnut ulijevo';
  @override
  String get diagramBuilderShapeTrapezoid => 'Trapez';
  @override
  String get diagramBuilderShapeTrapezoidAlt => 'Obrnuti trapez';
  @override
  String get diagramBuilderColour => 'Boja';
  @override
  String get diagramBuilderColourNone => 'Nijedna';
  @override
  String get diagramBuilderColourGrey => 'Siva';
  @override
  String get diagramBuilderColourRed => 'Crvena';
  @override
  String get diagramBuilderColourOrange => 'Narančasta';
  @override
  String get diagramBuilderColourYellow => 'Žuta';
  @override
  String get diagramBuilderColourGreen => 'Zelena';
  @override
  String get diagramBuilderColourTeal => 'Modrozelena';
  @override
  String get diagramBuilderColourBlue => 'Plava';
  @override
  String get diagramBuilderColourPurple => 'Ljubičasta';
  @override
  String get diagramBuilderColourOther => 'Druga…';
  @override
  String get diagramBuilderColourCustom => 'Prilagođena';
  @override
  String diagramBuilderColourClass(String name) => 'Klasa: $name';
  @override
  String diagramBuilderGroupsTab(int count) => 'Grupe $count';
  @override
  String get diagramBuilderGroup => 'Grupa';
  @override
  String get diagramBuilderGroupNone => 'Bez grupe';
  @override
  String get diagramBuilderGroupNew => 'Nova grupa';
  @override
  String diagramBuilderGroupSteps(int count) => 'Koraci u njoj: $count';
  @override
  String get diagramBuilderNoGroups =>
      'Još nema grupa. Grupa je okvir s naslovom oko nekoliko koraka.';
  @override
  String get diagramBuilderDirectionAsChart => 'Kao dijagram';
  @override
  String get diagramBuilderRemoveGroupTitle => 'Ukloniti ovu grupu?';
  @override
  String diagramBuilderRemoveGroupBody(int arrows) =>
      'Njezin sadržaj ostaje. Brišu se i strelice povezane s grupom: $arrows.';
  @override
  String get diagramBuilderEmptyGroupTitle => 'Izbrisati neke strelice?';
  @override
  String diagramBuilderEmptyGroupBody(int arrows) =>
      'Strelica ne može dodirivati praznu grupu ni spajati grupu s onim što '
      'je u njoj. Strelica za brisanje: $arrows.';
  @override
  String get diagramBuilderKept => 'Zadržano kako je zapisano';
  @override
  String diagramBuilderKeptAfter(String name) => 'Iza: $name';
  @override
  String get diagramBuilderKeptAtStart => 'Na početku';
  @override
  String get diagramBuilderBlock => 'Blok';
  @override
  String get diagramBuilderBlockAlt => 'Alternative';
  @override
  String get diagramBuilderBlockOpt => 'Neobavezno';
  @override
  String get diagramBuilderBlockLoop => 'Petlja';
  @override
  String get diagramBuilderBlockPar => 'Paralelno';
  @override
  String get diagramBuilderBlockCritical => 'Kritično';
  @override
  String get diagramBuilderBlockBreak => 'Prekid';
  @override
  String get diagramBuilderBlockRect => 'Obojena pozadina';
  @override
  String get diagramBuilderBlockSection => 'Odjeljak';
  @override
  String get diagramBuilderBlockAddSection => 'Dodaj odjeljak';
  @override
  String diagramBuilderBlockEnd(String block) => 'Kraj bloka: $block';
  @override
  String get diagramBuilderBlockWrap => 'Stavi u blok';
  @override
  String get diagramBuilderActivationStart => 'Postaje aktivan';
  @override
  String get diagramBuilderActivationEnd => 'Više nije aktivan';
  @override
  String get diagramBuilderActivity => 'Aktivnost';
  @override
  String get diagramBuilderActivityNone => 'Bez promjene';
  @override
  String get diagramBuilderActivityReceiver => 'Primatelj postaje aktivan';
  @override
  String get diagramBuilderActivitySender => 'Pošiljatelj više nije aktivan';
  @override
  String get diagramBuilderActivityStray =>
      'Ovdje nije bio aktivan, pa druge Mermaid aplikacije odbijaju ovaj '
      'dijagram.';
  @override
  String get diagramBuilderNumbering => 'Brojevi poruka';
  @override
  String get diagramBuilderNumberingOn => 'Prikazani odavde';
  @override
  String get diagramBuilderNumberingOff => 'Skriveni odavde';
  @override
  String get diagramBuilderNumberingStart => 'Prvi broj';
  @override
  String get diagramBuilderNumberingStep => 'Povećanje';
  @override
  String get diagramBuilderBox => 'Okvir';
  @override
  String get diagramBuilderBoxNone => 'Bez okvira';
  @override
  String get diagramBuilderBoxNew => 'Novi okvir';
  @override
  String get diagramBuilderParticipants => 'Tko sudjeluje';
  @override
  String get diagramBuilderParticipant => 'Sudionik';
  @override
  String get diagramBuilderActor => 'Aktor';
  @override
  String get diagramBuilderName => 'Naziv';
  @override
  String get diagramBuilderMoveLeft => 'Pomakni ulijevo';
  @override
  String get diagramBuilderMoveRight => 'Pomakni udesno';
  @override
  String get diagramBuilderRemoveParticipantTitle => 'Ukloniti ovog sudionika?';
  @override
  String diagramBuilderRemoveParticipantBody(int count) =>
      'Uklanjanjem se uklanjaju i poruke i napomene koje ga spominju: $count.';
  @override
  String get diagramBuilderRemove => 'Ukloni';
  @override
  String get diagramBuilderMessages => 'Poruke, redom';
  @override
  String get diagramBuilderNoMessages => 'Još nema poruka.';
  @override
  String get diagramBuilderAddMessage => 'Poruka';
  @override
  String get diagramBuilderAddNote => 'Napomena';
  @override
  String get diagramBuilderReply => 'Odgovor';
  @override
  String get diagramBuilderMessageKind => 'Stil strelice';
  @override
  String get diagramBuilderMsgRequest => 'Zahtjev';
  @override
  String get diagramBuilderMsgLine => 'Crta';
  @override
  String get diagramBuilderMsgDashedLine => 'Isprekidana crta';
  @override
  String get diagramBuilderMsgCross => 'Križić';
  @override
  String get diagramBuilderMsgDashedCross => 'Isprekidani križić';
  @override
  String get diagramBuilderMsgAsync => 'Asinkrono';
  @override
  String get diagramBuilderMsgDashedAsync => 'Isprekidano asinkrono';
  @override
  String get diagramBuilderNotePlacement => 'Gdje';
  @override
  String get diagramBuilderNoteLeft => 'Lijevo od';
  @override
  String get diagramBuilderNoteRight => 'Desno od';
  @override
  String get diagramBuilderNoteOver => 'Iznad';
  @override
  String get diagramBuilderNoteAcross => 'Preko do';
  @override
  String get diagramBuilderNoteAcrossNone => 'Samo jedan';

  @override
  String get diagramBuilderEditTitleFlowchart => 'Uredi dijagram toka';
  @override
  String get diagramBuilderEditTitleSequence => 'Uredi dijagram slijeda';
  @override
  String get diagramBuilderEditTitlePie => 'Uredi kružni dijagram';
  @override
  String get diagramBuilderSave => 'Spremi';
  @override
  String get diagramEdit => 'Uredi dijagram';
  @override
  String get diagramEditAsText => 'Uredi kao tekst';
  @override
  String get diagramSaveImage => 'Spremi kao sliku';
  @override
  String get diagramRefusedTitle => 'Ovaj se dijagram ne može ovdje urediti';
  @override
  String diagramRefusedLine(int line, String reason) => 'Redak $line: $reason';
  @override
  String get diagramRefusedTooLarge =>
      'Ovaj dijagram ima previše redaka da bi se ovdje ugodno uređivao. Uredi '
      'ga kao tekst.';
  @override
  String get diagramRefusedNested =>
      'Ovaj se dijagram nalazi unutar citata ili popisa, gdje ga uređivač ne '
      'može dosegnuti. Uredi ga kao tekst.';
  @override
  String get diagramChangedTitle => 'Dijagram je promijenjen';
  @override
  String get diagramChangedBody =>
      'Dijagram u bilješci nije onaj koji je otvoren: u međuvremenu je '
      'promijenjen. Spremanje bi prepisalo tu promjenu.';
  @override
  String get diagramChangedAddBelow => 'Dodaj ispod kao novi dijagram';
  @override
  String get diagramIssueComment =>
      'Sadrži komentar (redak koji počinje s %%).';
  @override
  String get diagramIssueDirective => 'Sadrži direktivu %%{ }%%.';
  @override
  String get diagramIssueFrontMatter => 'Sadrži front matter blok (---).';
  @override
  String get diagramIssueStyling =>
      'Sadrži redak stila koji uređivač ne može povezati s onim što stilizira '
      '(class ili linkStyle).';
  @override
  String get diagramIssueSubgraph =>
      'Sadrži subgraph koji uređivač ne može zadržati: s već korištenim '
      'nazivom, prazan sa strelicom prema njemu ili smjer izvan svakog '
      'subgraph.';
  @override
  String get diagramIssueBlock =>
      'Sadrži else, and, option ili end koji ne odgovara svojem bloku.';
  @override
  String get diagramIssueGroup =>
      'Sadrži box koji je prazan ili u kojem nisu samo sudionici jedan do '
      'drugoga.';
  @override
  String get diagramIssueLifeline =>
      'Sudionik se usput stvara ili uništava (create ili destroy).';
  @override
  String get diagramIssueMetadata =>
      'Sadrži tekst za pristupačnost koji uređivač ne zadržava.';
  @override
  String get diagramIssueEdge =>
      'Strelica je zapisana u stilu koji uređivač ne nudi.';
  @override
  String get diagramIssueRepeatedDefinition =>
      'Nešto je definirano dvaput, na dva različita načina.';
  @override
  String get diagramIssueMessageArrow =>
      'Poruka koristi strelicu koju uređivač ne nudi.';
  @override
  String get diagramIssueNotePlacement =>
      'Napomena je postavljena na sudionike na način koji uređivač ne nudi.';
  @override
  String get diagramIssueIdentifier =>
      'Identifikator se ne može zadržati kakav jest.';
  @override
  String get diagramIssueValue =>
      'Isječak ima vrijednost koja nije veća od nule.';
  @override
  String get diagramIssueUnknownStatement => 'Uređivač ne poznaje ovu naredbu.';
  @override
  String get diagramIssueSyntaxError => 'Mermaid ne može pročitati ovaj redak.';
  @override
  String get diagramIssueWrongKind => 'Za ovu vrstu dijagrama nema obrasca.';
  @override
  String get diagramIssueNotEquivalent =>
      'Uređivač nije mogao zapisati ovaj dijagram natrag točno onako kako je '
      'nacrtan.';
  @override
  String get commandNeedDiagramAtCaret =>
      'Zahtijeva kursor u kružnom dijagramu, dijagramu toka ili dijagramu '
      'slijeda';
  @override
  String get commandNeedReadsAloud => 'Treba uređaj koji može čitati naglas';

  // Comics (#1420).
  @override
  String comicPageOf(int page, int pages, int percent) =>
      'Stranica $page od $pages · $percent %';
  @override
  String comicPagesOf(int first, int last, int pages, int percent) =>
      'Stranice $first–$last od $pages · $percent %';
  @override
  String get comicLookTitle => 'Izgled stripova';
  @override
  String get comicMoreTooltip => 'Više za ovaj strip';
  @override
  String get comicProgressHint =>
      'Dodirnite ili povucite za odlazak na stranicu';
  @override
  String get comicAppliesTo => 'Vrijedi za';
  @override
  String get comicScopeThis => 'Ovaj strip';
  @override
  String get comicScopeLibrary => 'Svi stripovi u ovoj biblioteci';
  @override
  String get comicScopeDevice => 'Svi stripovi otvoreni izvana';
  @override
  String comicScopeThisHint(String name) =>
      '$name: ovi izbori vrijede samo ovdje.';
  @override
  String get comicScopeLibraryHint =>
      'Polazište svakog stripa u ovoj biblioteci.';
  @override
  String get comicScopeDeviceHint =>
      'Polazište svakog stripa otvorenog izvan biblioteke, na ovom uređaju.';
  @override
  String get comicModeTitle => 'Čitanje';
  @override
  String get comicModePages => 'Jedna stranica odjednom';
  @override
  String get comicModeStream => 'Neprekinut tok';
  @override
  String get comicWidthTitle => 'Širina stranica';
  @override
  String get comicWidthAutomatic => 'Automatski';
  @override
  String get comicWidthCustom => 'Prilagođeno';
  @override
  String get comicWidthWindow => 'Cijeli prozor';
  @override
  String get comicWidthHint => 'Na užem zaslonu stranice ga ispunjavaju.';
  @override
  String get comicAxisTitle => 'Stranice se okreću';
  @override
  String get comicAxisHorizontal => 'Vodoravno';
  @override
  String get comicAxisVertical => 'Okomito';
  @override
  String get comicDirectionTitle => 'Smjer';
  @override
  String get comicDirectionLtr => 'S lijeva na desno';
  @override
  String get comicDirectionRtl => 'S desna na lijevo';
  @override
  String get comicSpreadsTitle => 'Dvostrani prikaz';
  @override
  String get comicSpreadsNever => 'Nikad';
  @override
  String get comicSpreadsWide => 'Na širokom zaslonu';
  @override
  String get comicSpreadsAlways => 'Uvijek';
  @override
  String get comicCoverAloneTitle => 'Naslovnica sama';
  @override
  String get comicCoverAloneHint =>
      'Pomiče parove za jednu stranicu ako se dvostrane stranice ne poklapaju.';
  @override
  String get comicRecognisedManga => 'Prepoznat kao manga prema ComicInfo';
  @override
  String get comicRecognisedWebtoon => 'Prepoznat kao webtoon';
  @override
  String get comicRecognisedStrips => 'Njegove stranice su dugačke trake';
  @override
  String get comicUseLibraryLook => 'Koristi izgled biblioteke';
  @override
  String get comicUseDeviceLook => 'Koristi izgled stripova otvorenih izvana';
  @override
  String get comicLookSubtitle => 'Stranice ili tok, smjer, tema';
  @override
  String comicPageLabel(int page) => 'Stranica $page';
  @override
  String get comicCopyAreaLink => 'Kopiraj poveznicu na ovo područje';
  @override
  String get annotationPictureHint =>
      'Slika ide u bilješku, spremljena u direktorij '
      'privitaka, s poveznicom natrag ovamo.';
  @override
  String get annotationPictureFailed =>
      'Za ovu anotaciju nije bilo moguće izraditi sliku.';

  // Shelf and catalogs (#1523).
  @override
  String get shelfCatalogs => 'Katalozi';
  @override
  String get shelfYourLibrary => 'vaša knjižnica';
  @override
  String get featureOffCatalogs => 'Isključeno: samo knjige same knjižnice';
  @override
  String get shelfAddCatalog => 'Dodaj katalog';
  @override
  String get shelfNoCatalogs =>
      'Još nema kataloga. Dodajte jedan da biste pregledali njegove knjige.';
  @override
  String get catalogEdit => 'Uredi';
  @override
  String get catalogEditTitle => 'Uređivanje kataloga';
  @override
  String get catalogRemove => 'Ukloni';
  @override
  String catalogRemoveTitle(String name) => 'Ukloniti „$name“?';
  @override
  String get catalogRemoveBody =>
      'Katalog se uklanja iz knjižnice na svim uređajima, a njegova lozinka s '
      'ovog. Već preuzete knjige ostaju.';
  @override
  String get catalogAddressLabel => 'Adresa kataloga';
  @override
  String get catalogName => 'Naziv';
  @override
  String get catalogPasswordNote =>
      'Lozinka ostaje na ovom uređaju, u sigurnoj pohrani sustava. Naziv, '
      'adresa i korisnik kataloga putuju s knjižnicom: drugi uređaji traže '
      'samo lozinku.';
  @override
  String get catalogTry => 'Isprobaj';
  @override
  String get catalogAdd => 'Dodaj';
  @override
  String get catalogPlainWarning =>
      'Adresa je http://: lozinka i knjige putuju nešifrirano. Na kućnoj '
      'mreži ili preko VPN-a to je u redu.';
  @override
  String catalogFound(String title) => 'OPDS katalog „$title“.';
  @override
  String catalogFoundAccount(String title) =>
      'OPDS katalog „$title“. Traži korisnika i lozinku.';
  @override
  String get catalogNeedsCredentials => 'Katalog traži korisnika i lozinku.';
  @override
  String get catalogCredentialsRefused =>
      'Katalog nije prihvatio ovog korisnika i lozinku.';
  @override
  String get catalogNotOpds => 'Adresa odgovara, ali ne OPDS katalogom.';
  @override
  String get catalogNotFound => 'Na ovoj adresi nema ničega.';
  @override
  String get catalogUnreachable => 'Katalog nije dostupan.';
  @override
  String get catalogAddressEmpty => 'Upišite adresu kataloga.';
  @override
  String get catalogAddressScheme =>
      'Adresa mora počinjati s http:// ili https://.';
  @override
  String get catalogAddressCredentials =>
      'Ne stavljajte korisnika i lozinku u adresu: za njih postoje zasebna '
      'polja.';
  @override
  String get catalogAddressInvalid => 'Ovo nije web adresa.';
  @override
  String catalogPasswordTitle(String name) => 'Lozinka za „$name“';
  @override
  String catalogPasswordPrompt(String user) =>
      'Ovaj uređaj još nema lozinku za $user. Ostat će ovdje, u sigurnoj '
      'pohrani sustava.';
  @override
  String get catalogEnterPassword => 'Unesi lozinku';
  @override
  String get catalogBack => 'Natrag';
  @override
  String get catalogSearchHint => 'Pretraži katalog';
  @override
  String get catalogEmpty => 'Ovdje nema ničega.';
  @override
  String get catalogMoreFailed => 'Sljedeća stranica nije učitana.';
  @override
  String get catalogStateDrm => 'Zaštićeno DRM-om: Niman ne može otvoriti';
  @override
  String get catalogStateNoFormat => 'Nema formata koji Niman može otvoriti';
  @override
  String catalogDownloading(String percent) => 'Preuzimanje $percent%';
  @override
  String get catalogDownloadingUnknown => 'Preuzimanje…';
  @override
  String get catalogFormats => 'Format';
  @override
  String get catalogFormatNoOpen => 'ne otvara se u Nimanu';
  @override
  String catalogFromCatalog(String name) => 'Iz kataloga $name';
  @override
  String get catalogDownloadIntoLibrary => 'Preuzmi u knjižnicu';
  @override
  String get tabShelf => 'Knjige';
  @override
  String get shelfInLibrary => 'U knjižnici';
  @override
  String shelfFromCatalog(String name) => 'iz $name';
  @override
  String get shelfFromACatalog => 'iz kataloga';
  @override
  String get shelfReading => 'U čitanju';
  @override
  String get shelfAll => 'Sve';
  @override
  String get shelfFound => 'Pronađene';
  @override
  String get shelfUnread => 'Nepročitane';
  @override
  String get shelfRead => 'Pročitane';
  @override
  String get shelfComics => 'Stripovi';
  @override
  String get shelfKind => 'Format';
  @override
  String get shelfState => 'Stanje čitanja';
  @override
  String get shelfRating => 'Ocjena';
  @override
  String get shelfRatingAny => 'Bilo koja ocjena';
  @override
  String get shelfRated => 'Ocijenjene';
  @override
  String get shelfUnrated => 'Bez ocjene';
  @override
  String shelfStarsAtLeast(int stars) => '$stars zvjezdice ili više';
  @override
  String shelfStars(int stars) => '$stars od 5 zvjezdica';

  @override
  String shelfChapters(int count) => '$count pogl.';
  @override
  String get shelfWithReview => 'S recenzijom';
  @override
  String get shelfWithHighlights => 'S istaknutim dijelovima';
  @override
  String get shelfOrigin => 'Podrijetlo';
  @override
  String get shelfOriginAny => 'Bilo koje podrijetlo';
  @override
  String get shelfInFolderOnly => 'Samo u mapi';
  @override
  String get shelfAuthor => 'Autor';
  @override
  String get shelfAuthorAny => 'Bilo koji autor';
  @override
  String get shelfSeries => 'Serija';
  @override
  String get shelfSeriesAny => 'Bilo koja serija';
  @override
  String get shelfFindName => 'Pronađi ime';
  @override
  String get shelfYourRating => 'Vaša ocjena';
  @override
  String get shelfRatingHint =>
      'Ponovno dodirnite odabranu zvjezdicu da uklonite ocjenu';
  @override
  String get shelfReview => 'Recenzija';
  @override
  String get shelfReviewHint => 'Što mislite o njoj?';
  @override
  String get shelfReviewWhere =>
      'Čuva se na početku bilješke s anotacijama knjige';
  @override
  String shelfReadOn(String date) => 'Pročitano $date';
  @override
  String get shelfMarkRead => 'Označi kao pročitano';
  @override
  String get shelfMarkUnread => 'Označi kao nepročitano';
  @override
  String get shelfReadAgain => 'Čitaj ponovno od početka';
  @override
  String get shelfBookDetails => 'O knjizi';
  @override
  String get shelfVerdictFailed => 'Bilješku knjige nije bilo moguće zapisati';
  @override
  String get shelfSaveCopy => 'Spremi kopiju…';
  @override
  String shelfBatchFailed(int failed, int total) =>
      'Nije uspjelo za $failed od $total knjiga';
  @override
  String get shelfTrashOff =>
      'Korpa je isključena: knjiga izbrisana ovdje ne bi se mogla vratiti';
  @override
  String get shelfOpenPlace => 'Otvori mjesto';
  @override
  String get shelfSearch => 'Pretraži knjige';
  @override
  String get shelfSearchHint => 'Naslov ili autor';
  @override
  String get shelfSort => 'Poredaj po';
  @override
  String get shelfSortLastRead => 'Zadnje čitanje';
  @override
  String get shelfSortUnread => 'Prvo nepročitane';
  @override
  String get shelfSortTitle => 'Naslov';
  @override
  String get shelfSortAdded => 'Datum dodavanja';
  @override
  String get shelfSortChapters => 'Poglavlja';
  @override
  String get shelfFilters => 'Filtri';
  @override
  String get shelfClearFilters => 'Očisti filtre';
  @override
  String get shelfNoBooks =>
      'Još nema knjiga. Ovdje se pojavljuju EPUB-ovi, PDF-ovi i stripovi iz '
      'knjižnice.';
  @override
  String get shelfNoMatch => 'Nijedna knjiga ne odgovara ovim filtrima.';
  @override
  String get shelfLoadFailed => 'Knjige nije bilo moguće pročitati.';
  @override
  String get catalogStorageFull => 'Na uređaju nema više slobodnog prostora.';
  @override
  String get catalogStorageFailed => 'U mapu knjižnice nije moguće pisati.';
  @override
  String get catalogDownloadNotBook => 'Katalog nije poslao knjigu.';
  @override
  String catalogDownloadFailed(String title, String reason) =>
      '„$title“ nije preuzeta. $reason';
  @override
  String get booksFolderDefault => 'Knjige';
  @override
  String get unknownAuthorFolder => 'Nepoznat autor';
  @override
  String get catalogDownloadFolderTitle => 'Mapa za preuzete knjige';
  @override
  String get catalogDownloadFolderHint =>
      'Knjige idu ovdje, jedna mapa po autoru.';
  @override
  String get catalogReadOnline => 'Čitaj na mreži';
  @override
  String get catalogPageNotPicture => 'Katalog nije poslao sliku.';
  @override
  String get catalogPagesNotListed =>
      'Katalog nije poslao popis stranica ovog stripa.';
  @override
  String get catalogPublicTitle => 'Javni katalozi';
  @override
  String get catalogPublicAdded => 'Dodano';
  @override
  String get catalogPublicGutenberg =>
      'Besplatne knjige u javnoj domeni, na mnogim jezicima';
  @override
  String get catalogPublicTextos =>
      'Besplatna klasična književnost na španjolskom';
  @override
  String get catalogPublicWolneLektury =>
      'Besplatna poljska književnost i školska lektira';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertFormat => 'Format';
  @override
  String get convertHow => 'Kako';
  @override
  String get convertWhere => 'Gdje';
  @override
  String get convertHowBooks => 'Kako, za knjige';
  @override
  String get convertHowFile => 'Jedna datoteka po bilješci';
  @override
  String get convertHowFileDetail => 'Podmape ostaju kakve jesu';
  @override
  String get convertHowBook => 'Jedna knjiga';
  @override
  String get convertHowBookDetail => 'Svaka bilješka je poglavlje';
  @override
  String get convertHowZip => 'Sve u jednom zipu';
  @override
  String get convertHowZipDetail => 'Jedna datoteka za slanje';
  @override
  String get convertHowOnePdf => 'Jedan PDF';
  @override
  String get convertHowOnePdfDetail =>
      'Svaka bilješka na novoj stranici, prvo sadržaj';
  @override
  String get convertReasonPdfTooLarge =>
      'Bilješke su prevelike za jedan PDF. Napravite zip.';
  @override
  String get convertPerChapterBooks => 'Mapa za svaku knjigu';
  @override
  String get convertWhereOutsideFiles =>
      'U novu mapu, na mjesto koje odaberete';
  @override
  String get convertWhereOutsideMixed =>
      'Samo datoteke bilješki; knjige i web-stranice postaju bilješke u '
      'biblioteci';
  @override
  String convertWhereLibraryAt(String folder) =>
      'U $folder · dodirnite za promjenu';
  @override
  String get convertWhereBeside => 'Pokraj originala';
  @override
  String get convertWhereBesideDetail => 'Svaki rezultat pokraj svoje datoteke';
  @override
  String convertLeftOut(String names) =>
      'Nema se što pretvoriti, preskočeno: $names';
  @override
  String convertKindNotes(int n) => 'Bilješke: $n';
  @override
  String convertKindBooks(int n) => 'Knjige: $n';
  @override
  String convertKindPages(int n) => 'Web-stranice: $n';
  @override
  String get convertOriginalsStay => 'Originali ostaju gdje jesu.';
  @override
  String get convertCounting => 'Brojanje bilješki…';
  @override
  String get convertNoNotes => 'Ovdje nema bilješke za pretvaranje.';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertReasonUnreadable => 'Datoteku nije bilo moguće pročitati.';
  @override
  String get convertReasonPrint => 'Stranicu nije bilo moguće ispisati.';
  @override
  String get convertReasonOther => 'Nešto je pošlo po zlu s ovom datotekom.';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertStop => 'Zaustavi';
  @override
  String get convertStopping => 'Zaustavljanje…';
  @override
  String get convertPaused => 'Pauzirano dok je aplikacija u pozadini';
  @override
  String get convertPreparing => 'Priprema…';
  @override
  String get convertBusy => 'Druga je pretvorba već u tijeku.';
  @override
  String get convertReportDone => 'Pretvorba završena';
  @override
  String get convertReportProblems => 'Neke datoteke nisu pretvorene';
  @override
  String get convertReportStopped => 'Pretvorba zaustavljena';
  @override
  String get convertReportNone => 'Ništa nije pretvoreno';
  @override
  String convertReportConverted(int n) => 'Pretvoreno: $n';
  @override
  String convertReportIn(String place) => 'U $place';
  @override
  String convertReportFailed(int n) => 'Nije pretvoreno: $n';
  @override
  String convertReportNotReached(int n) => 'Nije stiglo na red: $n';
  @override
  String get convertReportDiskFull => 'Disk je pun, pa ostatak nije pretvoren.';
  @override
  String get convertReportNoEngine =>
      'PDF pisač je nestao, pa ostatak nije pretvoren.';
  @override
  String get convertClose => 'Zatvori';
  @override
  String get convertNeedsLibrary =>
      'Otvorite biblioteku za pretvaranje datoteka.';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String convertFailed(Object error) => 'Pretvorba nije uspjela: $error';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertCommand => 'Pretvori…';
  @override
  String get convertLibraryCommand => 'Pretvori knjižnicu…';
  @override
  String get convertBookCommand => 'Pretvori knjigu…';
  @override
  String get convertPageCommand => 'Pretvori web-stranicu…';

  // The attachment manager (#1580).
  @override
  String get attachmentsTitle => 'Privitci';
  @override
  String get attachmentsManage => 'Upravljaj privitcima';
  @override
  String get attachmentsManageSubtitle =>
      'Sve datoteke biblioteke, s veličinom i bilješkama koje ih koriste';
  @override
  String attachmentsSummary(int count, String size) =>
      count % 10 == 1 && count % 100 != 11
      ? '$count datoteka, $size'
      : count % 10 >= 2 &&
            count % 10 <= 4 &&
            (count % 100 < 12 || count % 100 > 14)
      ? '$count datoteke, $size'
      : '$count datoteka, $size';
  @override
  String get attachmentsNone => 'Još nema privitaka';
  @override
  String get attachmentsImages => 'Slike';
  @override
  String get attachmentsAudio => 'Zvuk';
  @override
  String get attachmentsDocuments => 'Dokumenti';
  @override
  String get attachmentsOther => 'Ostalo';
  @override
  String get attachmentsUnused => 'Nekorištene';
  @override
  String get attachmentsDuplicates => 'Duplikati';
  @override
  String attachmentUsedIn(int notes) => notes % 10 == 1 && notes % 100 != 11
      ? 'Koristi se u $notes bilješci'
      : notes % 10 >= 2 &&
            notes % 10 <= 4 &&
            (notes % 100 < 12 || notes % 100 > 14)
      ? 'Koristi se u $notes bilješke'
      : 'Koristi se u $notes bilješki';
  @override
  String attachmentNotes(int notes) => notes % 10 == 1 && notes % 100 != 11
      ? '$notes bilješka'
      : notes % 10 >= 2 &&
            notes % 10 <= 4 &&
            (notes % 100 < 12 || notes % 100 > 14)
      ? '$notes bilješke'
      : '$notes bilješki';
  @override
  String get attachmentNotUsed => 'Ne koristi se';
  @override
  String attachmentsUnusedSummary(int count, String size) =>
      count % 10 == 1 && count % 100 != 11
      ? '$count nekorištena datoteka, $size'
      : count % 10 >= 2 &&
            count % 10 <= 4 &&
            (count % 100 < 12 || count % 100 > 14)
      ? '$count nekorištene datoteke, $size'
      : '$count nekorištenih datoteka, $size';
  @override
  String get attachmentsUnusedNone => 'Sve se datoteke koriste';
  @override
  String get attachmentsUnusedWait =>
      'Biblioteka se još čita. Nekorištene datoteke pojavit će se kad '
      'čitanje završi.';
  @override
  String get attachmentsUnusedBooks =>
      'Knjige, PDF-ovi i stripovi ovdje se nikad ne prikazuju.';
  @override
  String get attachmentNoUse => 'Uporaba nije pronađena';
  @override
  String get attachmentsCheckFirst => 'Prvo provjeri';
  @override
  String get attachmentsCheckFirstHint =>
      'Nijedna poveznica ne vodi ovamo, ali je naziv u tekstu neke bilješke.';
  @override
  String attachmentNamedIn(String note) => 'Spominje se u $note';
  @override
  String get attachmentNamedInTrash => 'Spominje se u bilješci u korpi';
  @override
  String attachmentsTrashed(int count) => 'Premješteno u korpu: $count';
  @override
  String attachmentsDeleteTitle(int count, String size) =>
      count % 10 == 1 && count % 100 != 11
      ? 'Trajno obrisati $count datoteku ($size)?'
      : count % 10 >= 2 &&
            count % 10 <= 4 &&
            (count % 100 < 12 || count % 100 > 14)
      ? 'Trajno obrisati $count datoteke ($size)?'
      : 'Trajno obrisati $count datoteka ($size)?';
  @override
  String get attachmentsDeleteBody =>
      'Korpa je isključena u ovoj biblioteci, pa se datoteke ne mogu '
      'vratiti. Starije verzije bilješki ne provjeravaju se: neka ih možda '
      'još spominje.';
  @override
  String attachmentsKept(int count) => 'Zadržano jer se koristi: $count';
  @override
  String get attachmentsNotSaved =>
      'Otvorena bilješka nije se mogla spremiti, pa ništa nije premješteno.';
  @override
  String attachmentsDuplicatesSummary(int groups, String size) =>
      groups % 10 == 1 && groups % 100 != 11
      ? '$groups grupa, može se osloboditi $size'
      : groups % 10 >= 2 &&
            groups % 10 <= 4 &&
            (groups % 100 < 12 || groups % 100 > 14)
      ? '$groups grupe, može se osloboditi $size'
      : '$groups grupa, može se osloboditi $size';
  @override
  String get attachmentsDuplicatesHint =>
      'Datoteke iste veličine čitaju se i uspoređuju.';
  @override
  String get attachmentsDuplicatesFind => 'Pronađi duplikate';
  @override
  String attachmentsDuplicatesReading(int done, int total) =>
      'Čitanje datoteka: $done od $total';
  @override
  String get attachmentsDuplicatesNone => 'Nijedna se datoteka ne ponavlja';
  @override
  String attachmentIdentical(int count, String size) =>
      'Istovjetne datoteke: $count, svaka po $size';
  @override
  String get attachmentKeepOne => 'Zadrži jednu';
  @override
  String get attachmentsKeepOneHint =>
      'Bilješke koje koriste druge kopije vodit će na onu koju zadržiš, a '
      'kopije idu u korpu.';
  @override
  String get attachmentsStayTitle => 'Neke kopije ostaju';
  @override
  String get attachmentUsedElsewhere => 'Koristi se izvan bilješki';
  @override
  String get attachmentNameUnsure => 'Naziv se ne može tražiti';
  @override
  String get attachmentsUnusedUnread =>
      'Nisu se sve datoteke mogle pročitati, pa se ne može reći koje su '
      'nekorištene. Ništa nije premješteno.';
  @override
  String attachmentFrees(String size) => 'Oslobađa $size';
  @override
  String get attachmentStayLink =>
      'Poveznica na datoteku nije se mogla promijeniti';
  @override
  String get attachmentStayNamed => 'Naziv je još u nekom tekstu';
  @override
  String get attachmentStayChanged => 'Ovo više nije ista datoteka';
  @override
  String get attachmentStayFile => 'Datoteka se nije mogla premjestiti';
  @override
  String attachmentsUndoLeft(int count) => 'Nije moguće vratiti: $count';
  @override
  String attachmentsUnread(int count) => 'Nije moguće pročitati: $count';

  @override
  String get renameRulesTitle => 'Preimenuj po pravilima';

  @override
  String get renameRulesHint => 'Pravila se primjenjuju odozgo prema dolje.';

  @override
  String get renameRulesRecipe => 'Recept';

  @override
  String get renameRulesRecipeDateFirst => 'Datum na početku';

  @override
  String get renameRulesRecipeNumbered => 'Numerirano redom';

  @override
  String get renameRulesRecipeAuthorFirst => 'Autor na početku';

  @override
  String get renameRulesRecipeNone => 'Bez pravila';

  @override
  String get renameRulesRecipeSave => 'Spremi kao recept';

  @override
  String get renameRulesRecipeDelete => 'Izbriši recept';

  @override
  String get renameRulesRuleClean => 'Očisti';

  @override
  String get renameRulesRuleDate => 'Datum';

  @override
  String get renameRulesRuleCase => 'Velika slova';

  @override
  String get renameRulesRuleNumber => 'Numeriranje';

  @override
  String get renameRulesCleanUnderscores => 'Podvlake u razmake';

  @override
  String get renameRulesCleanSpaces => 'Suvišni razmaci';

  @override
  String get renameRulesCleanCopies => '„(1)” kod kopija';

  @override
  String get renameRulesCleanAccents => 'Naglasci';

  @override
  String get renameRulesDateFormat => 'Napiši ga ovako';

  @override
  String get renameRulesDateNone => 'Ukloni ga';

  @override
  String get renameRulesPlace => 'Gdje';

  @override
  String get renameRulesPlaceStart => 'Na početku';

  @override
  String get renameRulesPlaceEnd => 'Na kraju';

  @override
  String get renameRulesPlaceStay => 'Gdje je';

  @override
  String get renameRulesCaseSentence => 'Prvo slovo veliko';

  @override
  String get renameRulesCaseTitle => 'Svaka Riječ Velikim';

  @override
  String get renameRulesCaseLower => 'sve malim slovima';

  @override
  String get renameRulesCaseUpper => 'SVE VELIKIM SLOVIMA';

  @override
  String get renameRulesFindBroken => 'Izraz nije potpun: pravilo čeka.';

  @override
  String get renameRulesTooSlow => 'Izraz traje predugo: promijenite ga.';

  @override
  String get renameRulesNumberFrom => 'Počni od';

  @override
  String get renameRulesNumberDigits => 'Znamenke';

  @override
  String get renameRulesTwins => 'Ako bi dvije datoteke imale isti naziv';

  @override
  String get renameRulesTwinsNumber => 'Dodaj 2, 3…';

  @override
  String get renameRulesTwinsLeave => 'Zadrži stari naziv';

  @override
  String get renameRulesTwinNumbered => 'Naziv zauzet: numerirano';

  @override
  String get renameRulesTwinLeft => 'Naziv zauzet: ostaje isti';

  @override
  String renameRulesLinksFollow(int count) =>
      'Poveznice koje će slijediti: $count';

  @override
  String get renameRulesNothing => 'Nijedan se naziv ne mijenja';

  @override
  String renameRulesDone(int count) => 'Preimenovano: $count';

  @override
  String get renameRulesUndoAll => 'Poništi sve';

  @override
  String get renameRulesUndone => 'Nazivi su opet kao prije.';

  @override
  String get renameRulesRules => 'Pravila';

  @override
  String get renameRulesExample => 'Prema primjeru';

  @override
  String get renameRulesExampleHint =>
      'Napišite jedan naziv kako ga želite: Niman pronalazi pravila koja '
      'ga daju.';

  @override
  String get renameRulesExampleAnother => 'Još jedan primjer';

  @override
  String get renameRulesExampleFound => 'Pronađena pravila';

  @override
  String get renameRulesExampleNone =>
      'Nijedno pravilo ne daje ovaj naziv: vrijedi samo za ovu datoteku.';

  @override
  String get renameRulesExampleEdit => 'Uredi pravila';

  @override
  String get renameRulesEmpty =>
      'Nema pravila: odaberite recept ili dodajte pravilo.';

  // The sync server and the encryption on the device.
  @override
  String get srvBackend => 'Niman poslužitelj';
  @override
  String get srvPreview =>
      'Niman poslužitelj je nov: radi, ali se još isprobava. Vaše datoteke '
      'kao i uvijek ostaju na svakom uređaju; imajte njihovu sigurnosnu '
      'kopiju.';
  @override
  String get srvAddress => 'Adresa ili poveznica';
  @override
  String get srvAddressAbout =>
      'Adresa vašeg poslužitelja ili poveznica koju ste dobili: pozivnica ili '
      'poveznica izrađena na drugom vašem uređaju.';
  @override
  String get srvContinue => 'Nastavi';
  @override
  String get srvSetupAbout =>
      'Ovaj poslužitelj je nov. Pri pokretanju je ispisao kôd za '
      'postavljanje: tko ga unese, postaje vlasnik poslužitelja.';
  @override
  String get srvSetupCode => 'Kôd za postavljanje';
  @override
  String get srvYourName => 'Vaše ime, kako ga vide drugi';
  @override
  String get srvRecoverAbout =>
      'Ovaj se poslužitelj već koristi. Za ulazak s ovim uređajem izradite '
      'poveznicu na drugom svojem uređaju (Sinkronizacija, „Vaši uređaji”, '
      '„Dodaj uređaj”) ili ovdje unesite kôd za oporavak.';
  @override
  String srvInvited(String from, String title) =>
      '$from dijeli „$title” s vama';
  @override
  String get srvJoinMerges =>
      'Ono što je u ovoj biblioteci i ono što je na poslužitelju postaje '
      'jedno. Ništa se ne briše: gdje se datoteka razlikuje, birate vi.';
  @override
  String get srvChooseLibrary => 'Koja biblioteka';
  @override
  String get srvNewLibrary => 'Ova biblioteka, nova na poslužitelju';
  @override
  String srvCopiedLibrary(String path) =>
      'Kopija biblioteke kakva je bila: $path';
  @override
  String get srvRecoveryTitle => 'Kôd za oporavak';
  @override
  String get srvRecoveryBody =>
      'Vaše su napomene šifrirane i poslužitelj ih ne može otvoriti. Ako '
      'izgubite sve uređaje, ovaj je kôd jedini put natrag. Zapišite ga na '
      'papir; tko ga ima, može čitati sve.';
  @override
  String get srvRecoveryKept => 'Kôd je zapisan';
  @override
  String get srvRecoveryAbout => 'Jedini put natrag ako izgubite sve uređaje';
  @override
  String get srvRecoveryMissing =>
      'Još nije zapisan: bez njega s uređajima gubite i ono što je na '
      'poslužitelju';
  @override
  String get srvLinkQr => 'Poveznica kao QR kôd';
  @override
  String get srvRoleOwner => 'Vlasnik';
  @override
  String get srvRoleOwnerAbout => 'Čita, piše i odlučuje tko još sudjeluje';
  @override
  String get srvRoleEditor => 'Može pisati';
  @override
  String get srvRoleEditorAbout => 'Čita i mijenja sve';
  @override
  String get srvRoleReader => 'Može čitati';
  @override
  String get srvRoleReaderAbout => 'Čita i ne može ništa promijeniti';
  @override
  String get srvPeople => 'Osobe';
  @override
  String srvYou(String name) => '$name (vi)';
  @override
  String get srvThroughLibrary => 'iz biblioteke';
  @override
  String get srvInvite => 'Pozovi nekoga';
  @override
  String get srvInviteAbout => 'Poveznica za jednu osobu, vrijedi tri dana';
  @override
  String get srvInviteRole => 'Što ta osoba smije?';
  @override
  String srvInviteTitle(String title) => 'Pozivnica za „$title”';
  @override
  String get srvInviteBody =>
      'Pošaljite ovu poveznicu jednoj osobi: radi jednom, u roku od tri dana. '
      'Zalijepi se u Niman, Sinkronizacija, Niman poslužitelj.';
  @override
  String get srvChangeRole => 'Promijeni što ta osoba smije';
  @override
  String srvRemovePersonTitle(String name) => 'Ukloniti $name?';
  @override
  String get srvRemovePersonBody =>
      'Od sada ta osoba ne prima ništa novo. Ono što već ima na svojim '
      'uređajima ostaje ondje.';
  @override
  String get srvLeave => 'Napusti ovu biblioteku';
  @override
  String get srvLeaveAbout =>
      'Više se ne sinkronizira s ovim uređajem. Vaše datoteke ovdje ostaju.';
  @override
  String get srvDevices => 'Vaši uređaji';
  @override
  String get srvDevicesAbout => 'Dodajte još jedan ili uklonite izgubljeni';
  @override
  String get srvThisDevice => 'Ovaj uređaj';
  @override
  String get srvUnnamedDevice => 'Uređaj bez imena';
  @override
  String srvSeen(String when) => 'Zadnji put ovdje: $when';
  @override
  String get srvAddDevice => 'Dodaj uređaj';
  @override
  String get srvAddDeviceAbout =>
      'Poveznica za drugi vaš uređaj, vrijedi pola sata';
  @override
  String get srvAddDeviceBody =>
      'Otvorite Niman na drugom uređaju, Sinkronizacija, Niman poslužitelj, i '
      'zalijepite ovu poveznicu ili usmjerite kameru na nju. Daje pristup '
      'svemu što imate na poslužitelju: ne šaljite je nikome.';
  @override
  String get srvRemoveDevice => 'Ukloni ovaj uređaj';
  @override
  String get srvRemoveDeviceBody =>
      'Više se ne može sinkronizirati, a vaši se ključevi mijenjaju. Dobivate '
      'novi kôd za oporavak: stari prestaje vrijediti.';
  @override
  String get srvConnected => 'Povezano';
  @override
  String get srvNotConnected => 'Nije povezano';
  @override
  String get srvSharedFolder => 'Dijeljeni direktorij';
  @override
  String get srvSharedNote => 'Dijeljena napomena';
  @override
  String get srvShareAction => 'Dijeli…';
  @override
  String get srvShare => 'Dijeli';
  @override
  String srvShareTitle(String name) => 'Dijeliti „$name”?';
  @override
  String get srvShareFolderBody =>
      'Ostaje gdje jest u vašoj biblioteci, sa svime što sadrži. Zatim '
      'pozivate osobe, svaku da čita ili da piše.';
  @override
  String get srvShareNoteBody =>
      'Ostaje gdje jest u vašoj biblioteci, a slike koje prikazuje idu s '
      'njom. Zatim pozivate osobe, svaku da čita ili da piše.';
  @override
  String get srvUnshare => 'Prestani dijeliti';
  @override
  String get srvUnshareAbout =>
      'Svi ostali gube pristup; ono što već imaju na svojim uređajima ostaje '
      'ondje. U vašoj se biblioteci ništa ne mijenja.';
  @override
  String get srvPage => 'Stranica poslužitelja';
  @override
  String get srvPageAbout =>
      'Stanje, statistika i postavke poslužitelja, u pregledniku';
  @override
  String get srvLiveTitle => 'Zajedničko pisanje uživo';
  @override
  String get srvLiveAbout =>
      'Kad je napomena otvorena na dva mjesta, svatko vidi slova i pokazivač '
      'onog drugog';
  @override
  String srvLiveWith(String names) => 'Sada ovdje: $names';
  @override
  String get srvReadOnly => 'Ovu napomenu možete čitati, ne i mijenjati';
  @override
  String get srvPlainTitle => 'Čitljiva kopija na poslužitelju';
  @override
  String get srvPlainAbout =>
      'Poslužitelj zapisuje datoteke i u direktorij, za otvaranje i '
      'sigurnosno kopiranje. Tko vodi poslužitelj, može ih čitati.';
  @override
  String get srvPlainOff =>
      'Direktorij se briše s poslužitelja, a biblioteka dobiva novi ključ.';
  @override
  String get srvVersions => 'Na poslužitelju';
  @override
  String get srvVersionsAbout => 'Verzije sa svih uređaja';
  @override
  String get srvDeleted => 'Izbrisano na poslužitelju';
  @override
  String get srvDeletedAbout =>
      'Datoteke izbrisane s bilo kojeg uređaja, koje se mogu vratiti';
  @override
  String srvRestored(String path) => 'Vraćeno: $path';
  @override
  String get srvEraseBody =>
      'Datoteka i sve njezine verzije brišu se s poslužitelja i nitko ih ne '
      'može vratiti.';
  @override
  String get srvNothing => 'Ovdje nema ničega';
  @override
  String get srvErrorOffline => 'Poslužitelj ne odgovara.';
  @override
  String get srvErrorNoAccount =>
      'Poslužitelj ne poznaje ovaj uređaj ili ga više ne poznaje.';
  @override
  String get srvErrorLinkGone =>
      'Ova je poveznica već iskorištena ili je prestara. Zatražite drugu.';
  @override
  String get srvErrorWrongCode => 'Ovaj kôd ne vrijedi ili više ne vrijedi.';
  @override
  String get srvErrorWrongRecovery =>
      'Ovo nije kôd za oporavak ovog poslužitelja.';
  @override
  String get srvErrorAlreadySetUp => 'Ovaj poslužitelj već ima vlasnika.';
  @override
  String get srvErrorAlreadyIn => 'Već ste unutra.';
  @override
  String get srvErrorLastOwner =>
      'Mora postojati barem jedan vlasnik. Najprije nekoga drugog učinite '
      'vlasnikom.';
  @override
  String get srvErrorCreating =>
      'Na ovom poslužitelju samo vlasnik može dodavati biblioteke. Zatražite '
      'pozivnicu.';
  @override
  String get srvErrorFull => 'Biblioteka više nema mjesta na poslužitelju.';
  @override
  String get srvErrorSharedAlready =>
      'Nešto u njoj već se dijeli. Najprije prestanite to dijeliti.';
  @override
  String get srvErrorRights => 'To ovdje ne smijete.';
  @override
  String get srvErrorVersion =>
      'Verzije aplikacije i poslužitelja previše su udaljene. Ažurirajte '
      'stariju.';
  @override
  String get srvErrorNotAServer => 'Na ovoj adresi nema Niman poslužitelja.';
  @override
  String srvErrorOther(String why) => 'Nije uspjelo: $why';
  @override
  String get sealTitle => 'Šifriranje na ovom uređaju';
  @override
  String get sealAbout =>
      'Datoteke ove biblioteke šifrirane su na ovom uređaju i otvara ih samo '
      'Niman, lozinkom.';
  @override
  String get sealAboutOthers =>
      'Drugi ih programi ovdje više ne mogu otvoriti, a imena datoteka i '
      'direktorija i dalje se mogu čitati. Vaši drugi uređaji i poslužitelj '
      'se ne mijenjaju.';
  @override
  String get sealAboutForget =>
      'Bez lozinke nitko više ne može otvoriti ove datoteke. Zapišite je.';
  @override
  String get sealAboutLess =>
      'Widgeti ne prikazuju ništa iz ove biblioteke, a podsjetnici ne govore '
      'na što se odnose.';
  @override
  String get sealAgain => 'Lozinka još jednom';
  @override
  String get sealDiffer => 'Lozinke nisu iste.';
  @override
  String get sealShort => 'Upotrijebite barem 8 znakova.';
  @override
  String get sealWrong => 'To nije prava lozinka.';
  @override
  String get sealKeep => 'Otvori bez pitanja na ovom uređaju';
  @override
  String get sealKeepAbout =>
      'Ključ čuva sustav. Tko može koristiti ovaj uređaj, može otvoriti '
      'biblioteku.';
  @override
  String get sealStart => 'Šifriraj biblioteku';
  @override
  String get sealWorking => 'Šifriranje datoteka';
  @override
  String get sealOpening => 'Uklanjanje šifriranja';
  @override
  String get sealWait =>
      'Ostavite Niman otvoren. Ako se prekine, ništa se ne gubi: nastavlja se '
      'pri sljedećem otvaranju biblioteke.';
  @override
  String sealProgress(String done, String all) => '$done od $all datoteka';
  @override
  String get sealDone => 'Biblioteka je šifrirana.';
  @override
  String get sealUndone => 'Biblioteka više nije šifrirana.';
  @override
  String sealLeft(String files) =>
      'Ove se datoteke nisu mogle promijeniti i ostale su kakve su bile: '
      '$files';
  @override
  String sealAsk(String name) => '„$name” je šifrirana';
  @override
  String get sealOthers => 'Druge biblioteke';
  @override
  String get sealLock => 'Zaključaj sada';
  @override
  String get sealLockAbout => 'Zatvara biblioteku i sljedeći put traži lozinku';
  @override
  String get sealChange => 'Promijeni lozinku';
  @override
  String get sealNew => 'Nova lozinka';
  @override
  String get sealChanged => 'Lozinka je promijenjena.';
  @override
  String get sealStop => 'Ukloni šifriranje';
  @override
  String get sealStopAbout =>
      'Tko može koristiti ovaj uređaj, opet će moći čitati datoteke.';
  @override
  String get sealReminder => 'Podsjetnik';
  @override
  String get sealReminderAbout => 'Otvorite Niman da ga pročitate.';
  @override
  String get sealCopied =>
      'Ovo je čitljiva kopija: ono što u njoj promijenite ne vraća se u '
      'biblioteku.';
  @override
  String srvOutside(String files) =>
      'Njezine bilješke prikazuju datoteke koje nisu u njoj: $files. Oni s '
      'kojima je dijelite ne bi ih vidjeli.';
  @override
  String get srvBringIn => 'Premjesti ih u nju i podijeli';
  @override
  String get srvShareWithout => 'Podijeli bez njih';
  @override
  String srvMoveIn(String folder) =>
      '„$folder” je dijeljena: svi u njoj vidjet će ono što onamo premjestite.';
  @override
  String srvMoveOut(String folder) =>
      '„$folder” je dijeljena: ono što iz nje premjestite nestaje kod onih s '
      'kojima je dijelite.';
  // End of the sync server.
}
