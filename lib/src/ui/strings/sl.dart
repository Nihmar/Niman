// The Slovenian strings.
//
// One class per locale file; see `base.dart` for the contract and
// `strings.dart` for the facade the app calls.
// ignore_for_file: public_member_api_docs, unnecessary_library_directive
library;

import 'package:niman/src/holidays/holiday.dart';
import 'package:niman/src/ui/strings/base.dart';

final class SlovenianStrings extends Strings {
  const new();

  @override
  List<String> get monthNames => const [
    'januar',
    'februar',
    'marec',
    'april',
    'maj',
    'junij',
    'julij',
    'avgust',
    'september',
    'oktober',
    'november',
    'december',
  ];
  @override
  List<String> get monthNamesShort => const [
    'jan',
    'feb',
    'mar',
    'apr',
    'maj',
    'jun',
    'jul',
    'avg',
    'sep',
    'okt',
    'nov',
    'dec',
  ];
  @override
  List<String> get weekdayNames => const [
    'ponedeljek',
    'torek',
    'sreda',
    'četrtek',
    'petek',
    'sobota',
    'nedelja',
  ];
  @override
  List<String> get weekdayNamesShort => const [
    'pon',
    'tor',
    'sre',
    'čet',
    'pet',
    'sob',
    'ned',
  ];

  // Settings: editor toggles.
  @override
  String get trashTitle => 'Koš';
  @override
  String get trashOpenTitle => 'Odpri koš';
  @override
  String get trashUseTitle => 'Uporabljaj koš';
  @override
  String get trashSubtitle => 'Če je izklopljeno, je brisanje dokončno';
  @override
  String get trashAutoEmptyTitle => 'Samodejno praznjenje koša';
  @override
  String get trashAutoEmptySubtitle =>
      'Starejši izbrisi za vedno izginejo ob odprtju knjižnice';
  @override
  String trashAutoEmptyValue(int days) => days == 0
      ? 'Nikoli'
      : switch (days % 100) {
          1 => '$days dan',
          2 => '$days dneva',
          3 || 4 => '$days dnevi',
          _ => '$days dni',
        };
  @override
  String get debugLogsTitle => 'Razhroščevalni dnevnik';
  @override
  String get debugLogsSubtitle =>
      'Zaznava dogodke aplikacije v pomnilniškem medpomnilniku';
  @override
  String get lineNumbersTitle => 'Številke vrstic';
  @override
  String get lineNumbersSubtitle =>
      'Prikaži stolpec številk vrstic v urejevalniku opombe';
  @override
  String get readableLineLengthTitle => 'Berljiva dolžina vrstice';
  @override
  String get readableLineLengthSubtitle =>
      'Besedilo zapiska naj ostane v sredinskem stolpcu namesto čez celo '
      'širino okna';
  @override
  String get noteColumnWidthTitle => 'Širina stolpca';
  @override
  String get noteColumnWidthSubtitle =>
      'Kako širok je stolpec zapiska; 100% je privzeto';
  @override
  String get keyboardOnOpenTitle => 'Tipkovnica ob odpiranju';
  @override
  String get keyboardOnOpenSubtitle =>
      'Prikaže tipkovnico takoj, ko se zapisek odpre. Če je izklopljeno, ob '
      'prvem dotiku.';
  @override
  String get editorKindSource => 'Markdown vir';
  @override
  String get editorKindWysiwyg => 'WYSIWYG';
  @override
  String get editorKindSourceSubtitle =>
      'Besedilo s svojimi znaki, na primer # in **';
  @override
  String get editorKindWysiwygSubtitle =>
      'Oblikovano besedilo, urejeno na mestu';
  @override
  String get editorKindLastOn => 'Vsaj en urejevalnik mora ostati vklopljen';
  @override
  String get settingsFolderToCreate => 'za ustvariti';
  @override
  String get settingsFolderOnUse =>
      'Manjkajoča mapa se ustvari, ko je prvič potrebna.';
  @override
  String get settingsFolderIsFile => 'Obstaja datoteka s tem imenom';
  @override
  String get settingsFolderUnreadable => 'Ni mogoče prebrati';
  @override
  String get settingsSearchHint => 'Išči v nastavitvah';
  @override
  String settingsSearchResults(int count) =>
      count == 1 ? '1 najdena nastavitev' : '$count najdenih nastavitev';
  @override
  String get settingsSearchNothing =>
      'Nobena nastavitev nima tega imena. Poskusite s krajšo besedo ali '
      'odprite:';
  @override
  String get settingsSearchFeaturesHint => 'Vse, kar lahko vklopite';
  @override
  String get settingsWordsThemes =>
      'temno, svetlo, temna tema, nočni način, barve';
  @override
  String get settingsWordsTextSize =>
      'veliko besedilo, majhno besedilo, povečava, zoom, večje črke';
  @override
  String get settingsWordsSpelling =>
      'pravopis, črkovalnik, tipkarske napake, napake, rdeča podčrtava';
  @override
  String get settingsWordsSync =>
      'varnostna kopija, oblak, geslo, račun, druge naprave';
  @override
  String get settingsWordsShortcuts => 'tipke, kombinacije tipk, tipkovnica';
  @override
  String get settingsWordsFolders => 'pot, mesto, kam se shranijo datoteke';
  @override
  String get settingsWordsClock => 'čas, koliko je ura';
  @override
  String get settingsWordsTray => 'pomanjšaj, ozadje, ikona, gumb za zapiranje';
  @override
  String get settingsWordsFeatures =>
      'prednastavitev, vklopi, izklopi, skrij, poenostavi';
  @override
  String get settingsWordsAbout =>
      'o programu, različica, informacije, pomoč, prijavi težavo';
  @override
  String get settingsWordsProperties => 'metapodatki, glava, polja';
  @override
  String get settingsWordsOcr => 'skeniranje, fotografija, besedilo s slik';
  @override
  String get settingsWordsTranscription =>
      'glas, narekovanje, govor v besedilo, posnetek';
  @override
  String get settingsWordsTrash =>
      'obnovi, povrni, izbrisani zapiski, stare različice';
  @override
  String get settingsWordsReminders => 'obvestila, opozorila, alarm, budilka';
  @override
  String get settingsWordsNavigation =>
      'spodnja vrstica, zavihki, meni, začetna stran';
  @override
  String get settingsWordsStudy =>
      'kartice, ponavljanje z razmiki, kompleti, ponavljanje';
  @override
  String get settingsWordsIndex =>
      'popravi, manjkajoči zapiski, iskanje ne najde';
  @override
  String get settingsWordsDictionaries =>
      'pomen, definicija, poišči besedo, besedišče';
  @override
  String get settingsToggleOn => 'Vklopljeno';
  @override
  String get settingsToggleOff => 'Izklopljeno';
  @override
  String settingTurnOnFirst(String setting) => 'Najprej vklopite „$setting”';
  @override
  String get switchToWysiwygTooltip => 'Preklopi na urejevalnik WYSIWYG';
  @override
  String get switchToSourceTooltip => 'Preklopi na Markdown vir';
  @override
  String get switchToSourceLabel => 'Izvor';
  @override
  String get switchToWysiwygLabel => 'WYSIWYG';
  @override
  // Settings: the section headings the list is grouped under.
  @override
  String get settingsSectionAppearance => 'Videz in branje';
  @override
  String get settingsSectionEditor => 'Urejevalnik';
  @override
  String get settingsEditorLook => 'Videz urejevalnika';
  @override
  String get settingsEditorTidy => 'Pospravljanje Markdowna';
  @override
  String get settingsSectionReminders => 'Opomniki';
  @override
  String get keyboardShortcutsTitle => 'Bližnjice';

  // Settings home (issue #104): the groups the areas sit under.
  @override
  String get settingsGroupApp => 'App';
  @override
  String settingsGroupLibrary(String name) => 'Knjižnica $name';
  @override
  String get settingsGroupLibraryHint => 'veli samo za to knjižnico';
  @override
  String get settingsGroupAppHint => 'velja za vse knjižnice';
  @override
  String get settingsAreaGeneral => 'Splošno';
  @override
  String settingsGeneralHint({required bool tray}) =>
      tray ? 'Jezik, vrstica z obvestili, posodobitve' : 'Jezik, posodobitve';
  @override
  String get settingsAreaHelp => 'Pomoč in info';
  @override
  String get settingsHelpHint =>
      'Ukazi, plonkec za Markdown, dnevnik sprememb, diagnostika';
  @override
  String get settingsAppearanceHint => 'Besedilo, knjige, stripi';
  @override
  String get settingsSectionDiagnostics => 'Diagnostika';
  @override
  String get settingsAreaJournal => 'Dnevnik in koledar';
  @override
  String get settingsJournalHint => 'Vnosi, dogodki, opomniki';
  @override
  String get settingsAreaIndex => 'Indeks in iskanje';
  @override
  String get settingsIndexHint => 'PDF-ji in knjige, popravilo indeksa';
  @override
  String get settingsSectionSearchMisses => 'Če iskanje ne najde zapiska';
  @override
  String get reindexSubtitle =>
      'Znova prebere zapiske z diska. Najprej poskusite to.';
  @override
  String get rebuildIndexSubtitle =>
      'Začne od začetka. Zapiskov se ne dotakne.';
  @override
  String get settingsAreaTransfer => 'Uvoz, pretvorba, izvoz';
  @override
  String get settingsSectionImport => 'Uvoz';
  @override
  String get settingsSectionConvert => 'Pretvorba';
  @override
  String get settingsSectionCalendars => 'Koledarji';
  @override
  String get settingsScopeDevice => 'samo v tej napravi';
  @override
  String get settingsScopeLibrary => 'za to knjižnico, v vseh napravah';

  // Settings home rows.
  @override
  String get settingsAreaFolders => 'Mape in poti';
  @override
  String get settingsAreaTrashHistory => 'Koš in kronologija';
  @override
  String get settingsAreaKeyboardDisabled =>
      'Potrebna je priključena fizična tipkovnica';
  @override
  String get settingsSectionUpdates => 'Posodobitve';
  @override
  String get autoUpdateTitle => 'Samodejne posodobitve';
  @override
  String get autoUpdateSubtitle =>
      'Preverja GitHub Releases ob zagonu in vsakih 6 ur';
  @override
  String get checkForUpdatesTitle => 'Preveri posodobitve';
  @override
  String updateAvailableMessage(Object version) => 'Na voljo je Niman $version';
  @override
  String get updateUpToDate => 'Niman je posodobljen';
  @override
  String get updateNoneFound => 'Nova različica še ni bila najdena';
  @override
  String get updateCheckFailed => 'Preverjanje posodobitev ni uspelo';
  @override
  String get updateInstallerStarted => 'Namestitveni program zagnan';
  @override
  String updateDownloading(Object percent) => 'Prenašanje … $percent %';
  @override
  String get updateLater => 'Pozneje';
  @override
  String get updateInstallPermissionTitle => 'Dovolite namestitev posodobitve';
  @override
  String get updateInstallPermissionBody =>
      'Android enkrat vpraša, preden lahko Niman namešča svoje posodobitve. '
      'Za Niman vklopite »Dovoli iz tega vira« in se vrnite: namestitev se '
      'nadaljuje.';
  @override
  String get updateOpenSettings => 'Odpri nastavitve';
  @override
  String get updateInstallerFailed => 'Namestitveni program se ni odprl';
  @override
  String get updateInstallPermissionMissing =>
      'Posodobitve ni mogoče namestiti, dokler Niman nima dovoljenja '
      'za nameščanje aplikacij. Prenesena datoteka je ohranjena: '
      '»Prenesi« jo namesti brez ponovnega prenosa.';
  @override
  String get updateReleasePage => 'Stran izdaje';
  @override
  String get updateTestingBuild =>
      'Preizkusne različice se ne posodabljajo same: naslednjo namestite '
      'ročno.';
  @override
  String get updateFromAppStore => 'Niman posodablja App Store.';
  @override
  String get updateFromReleasePage =>
      'Na računalniku se Niman ne posodablja sam: novo različico '
      'prenesite z GitHuba in jo namestite tako kot to.';
  @override
  String get settingsSpellCheckTitle => 'Preverjanje pravopisa';
  @override
  String get settingsSpellCheckSubtitle =>
      'Podčrtuje pravopisne napake med tipkanjem.';
  @override
  String get spellCheckDictionaryTitle => 'Slovar';
  @override
  String get spellCheckDictionarySystem => 'Sistemska privzeta';
  @override
  String get spellCheckDictionaryChoiceTitle => 'Izbira slovarjev';
  @override
  String get spellCheckDictionaryChoiceSubtitle =>
      'Izberite vse jezike, v katerih je knjižnica napisana. Beseda preide, '
      'če jo pozna katerikoli od izbranih slovarjev; brez izbire odloča '
      'jezik sistema.';
  @override
  String get spellCheckNoDictionaries =>
      'Na tem sistemu ni bilo mogoče najti slovarjev.';

  // Spelling review (T-PP-09).
  @override
  String get spellCheckTooltip => 'Preverjanje pravopisa';
  @override
  String get spellCheckTitle => 'Pravopis';
  @override
  String get spellCheckEmpty => 'Ni pravopisnih napak.';
  @override
  String get spellLanguageLabel => 'Jezik zapiska';
  @override
  String get spellLanguageAuto => 'Jeziki knjižnice';
  @override
  String get spellLanguageMissing =>
      'Za ta jezik ni slovarja: zapisek se ne preverja.';
  @override
  String get spellCheckUnavailable => 'hunspell ni nameščen na tem sistemu.';
  @override
  String get spellCheckNoSuggestions => 'Ni predlogov';
  @override
  String spellCheckCount(int count) => '$count za preverjanje';
  @override
  String spellCheckLine(int line) => 'vrstica $line';
  @override
  String get addWordToDictionary => 'Dodaj v slovník';
  @override
  String get spellCheckIgnore => 'Prezri';

  @override
  String indentWidthValue(int spaces) => '$spaces presledkov';

  // Settings: theme (T-M6-05).
  @override
  String get themeBrightnessTitle => 'Svetlost';
  @override
  String get themeBrightnessSubtitle => 'Svetla, temna ali nastavitev naprave';
  @override
  String get themeBrightnessSystem => 'Sistem';
  @override
  String get themeBrightnessDay => 'Svetla';
  @override
  String get themeBrightnessNight => 'Temna';
  @override
  String get themeTitle => 'Tema';
  @override
  String get themePaletteSystem => 'Sistem';
  // Settings: the themes page (issue #269).
  @override
  String get settingsSectionThemes => 'Teme';
  @override
  String get themesInUse => 'V uporabi';
  // Settings: making, renaming, deleting (issue #269).
  @override
  String get themeNewTitle => 'Nova tema';
  @override
  String get themeNewName => 'Ime';
  @override
  String get themeNewStartFrom => 'Začni od';
  @override
  String get themeNewRandom => 'Naključne barve';
  @override
  String get themeNameTaken => 'Tema s tem imenom že obstaja';
  @override
  String themeDeleteBody(String name) =>
      'Izbrisati „$name“? Njegove barve bodo za vedno izginile.';
  @override
  String get themeDuplicate => 'Podvoji';
  @override
  String get themeMenuTooltip => 'Dejanja teme';
  // Settings: the theme editor (issue #269).
  @override
  String get themeEdit => 'Uredi';
  @override
  String get themeEditorTitle => 'Uredi temo';
  @override
  String get themeEditorChrome => 'Vmesnik';
  @override
  String get themeEditorMarkdown => 'Markdown';
  @override
  String get themeEditorTaskLists => 'Seznami nalog (todo.txt)';
  @override
  String get themeEditorCalendar => 'Koledar';
  @override
  String get calendarNewEvent => 'Nov dogodek';
  @override
  String get calendarAdd => 'Dodaj';
  @override
  String get calendarEndOptional => 'Konec (neobvezno)';
  @override
  String get calendarRemindMe => 'Opomni me';
  @override
  String calendarRemindBefore(int minutes) => '$minutes min prej';
  @override
  String get calendarLinePreview => 'Vrstica, kot bo zapisana';
  @override
  String get calendarAddEvent => 'Dodaj dogodek';
  @override
  String get calendarOpenInFile => 'Odpri v calendar.txt';
  @override
  String calendarReminderAt(String time) => 'Opomnik ob $time';
  @override
  String get calendarEndsNever => 'Se nikoli ne konča';
  @override
  String calendarEndsOn(String date) => 'Konča se $date';
  @override
  String get calendarSkipAction => 'Preskoči';
  @override
  String get calendarScopeEditTitle => 'Uredi ponavljajoči se dogodek';
  @override
  String get calendarScopeDeleteTitle => 'Izbriši ponavljajoči se dogodek';
  @override
  String get calendarScopeThis => 'Ta dogodek';
  @override
  String get calendarScopeFollowing => 'Ta in naslednji dogodki';
  @override
  String get calendarScopeAll => 'Vsi dogodki';
  @override
  String get calendarEventDay => 'Dan';
  @override
  String get journalCalendarTitle => 'Koledar';
  @override
  String get journalCalendarNewTabTitle => 'Odpri vnose v novem zavihku';
  @override
  String get journalCalendarNewTabSubtitle =>
      'Vnos, odprt iz koledarja, dobi svoj zavihek, namesto da bi '
      'zasedel mesto odprtega zapiska. V telefonu vsi zapiski tako ali '
      'tako ostanejo odprti.';
  @override
  String get journalEventTimesTitle => 'Časi dogodkov';
  @override
  String get journalEventTimesSubtitle =>
      'Kot zapisano v datoteki ali kot ura v vašem pasu';
  @override
  String get journalEventTimesWritten => 'Kot zapisano';
  @override
  String get journalEventTimesClock => 'Ura';
  @override
  String get themeEditorRolesHint =>
      'Vsaka barva je poimenovana kot v izvoženi datoteki';
  @override
  String get themeEditorDiscardTitle => 'Zavrzi spremembe';
  @override
  String get themeEditorDiscardBody =>
      'Barve, ki si jih spremenil, se ne shranijo';
  @override
  String get themeEditorDiscard => 'Zavrzi';
  @override
  String get themeEditorBadColor => 'Uporabi #RRGGBB';
  // Settings: moving a theme in and out (issue #269).
  @override
  String get themeExport => 'Izvozi';
  @override
  String themeExportDone(String where) => 'Tema izvožena v $where';
  @override
  String themeFileFailed(String error) =>
      'Teme ni bilo mogoče premakniti: $error';
  @override
  String get themeImport => 'Uvozi';
  @override
  String get themeImportInvalid => 'Ta datoteka ni tema Niman';
  @override
  String themeImportVersion(int version) =>
      'Ta tema je iz novejšega Nimana (različica $version)';
  @override
  String themeImportBadRole(String role) => 'Datoteka ne da barve za „$role“';

  // Settings: text size (T-M6-12).
  @override
  String get uiTextScaleTitle => 'Velikost besedila vmesnika';
  @override
  String get uiTextScaleSubtitle =>
      'Drevo, zavihki in pogovorna okna; nad nastavitvijo sistema';
  @override
  String get noteTextScaleTitle => 'Velikost besedila opombe';
  @override
  String get noteTextScaleSubtitle =>
      'Urejevalnik in predogled sta vedno v koraku';
  @override
  String get sourceFontTitle => 'Pisava urejevalnika izvorne kode';
  @override
  String get sourceFontSubtitle =>
      'Pisava, v kateri je postavljeno izvorno okno; predogled obdrži pisavo '
      'opombe';
  @override
  String get sourceFontMonospace => 'Enakomerne širine';
  @override
  String get sourceFontSansSerif => 'Brez serifov';
  @override
  String get sourceFontSerif => 'S serifi';
  @override
  String get epubLookTitle => 'Videz knjig';
  @override
  String get epubLookSubtitle =>
      'Tema, pisava in velikost besedila knjig EPUB, ločeno od zapiskov';
  @override
  String get epubSameAsApp => 'Kot aplikacija';
  @override
  String get epubFontTitle => 'Pisava';
  @override
  String get epubFontSerif => 'Serifna';
  @override
  String get epubFontSans => 'Brez serifov';
  @override
  String get epubFontMono => 'Enakomerno široka';
  @override
  String get epubTextSizeTitle => 'Velikost besedila';
  @override
  String get epubScopeThis => 'Ta knjiga';
  @override
  String get epubScopeAll => 'Vse knjige';
  @override
  String get epubScopeThisHint => 'Spremembe tukaj veljajo samo za to knjigo';
  @override
  String get epubScopeAllHint => 'Za knjige brez lastnih izbir';
  @override
  String get epubUseSharedLook => 'Uporabi vrednosti vseh knjig';
  @override
  String get epubThemeForAll => 'Ta zavihek velja za vse knjige';
  @override
  String get epubTwoPagesTitle => 'Dve strani na širokem zaslonu';
  @override
  String get epubHyphenateTitle => 'Deljenje besed';
  @override
  String get epubHyphenateMissing => 'Ni na voljo za jezik te knjige';
  @override
  String get epubIndentTitle => 'Zamik prve vrstice';
  @override
  String get epubWeightTitle => 'Debelina besedila';
  @override
  String get epubWeightOnlyLiterata => 'Samo s pisavo Literata';
  @override
  String get epubTabText => 'Besedilo';
  @override
  String get epubTabParagraphs => 'Odstavki';
  @override
  String get epubTabPage => 'Stran';
  @override
  String get epubLetterSpacingTitle => 'Razmik med črkami';
  @override
  String get epubWordSpacingTitle => 'Razmik med besedami';
  @override
  String get epubLineSpacingTitle => 'Razmik med vrsticami';
  @override
  String get epubParagraphSpacingTitle => 'Razmik med odstavki';
  @override
  String get epubMarginTitle => 'Robovi';
  @override
  String get epubColumnAsNotes => 'Kot zapiski';
  @override
  String get epubJustifyTitle => 'Obojestranska poravnava';
  @override
  String get epubSpacingNone => 'Brez';
  @override
  String get epubResetTab => 'Ponastavi ta zavihek';
  @override
  String get epubColumnFull => 'Besedilo že zapolni zaslon';

  // Books: reading progress (#1275).
  @override
  String epubProgressBook(int percent, int chapter, int chapters) =>
      '$percent % knjige · poglavje $chapter od $chapters';
  @override
  String epubProgressTime(String chapter, String book) =>
      'Poglavje ≈ $chapter · Knjiga ≈ $book';
  @override
  String readingTimeValue(int hours, int minutes) =>
      hours == 0 ? '$minutes min' : '$hours h $minutes min';
  @override
  String get epubProgressShowBook => 'Pokaži napredek v knjigi';
  @override
  String get epubProgressShowTime => 'Pokaži preostali čas';
  @override
  String get epubProgressShowChapter => 'Pokaži napredek v poglavju';
  @override
  String get epubMoreTooltip => 'Več za to knjigo';

  @override
  String get epubEditAction => 'Uredi besedilo';

  @override
  String get epubEditFromHere => 'Uredi od tu';

  @override
  String get epubEditPreviousChapter => 'Prejšnje poglavje';

  @override
  String get epubEditNextChapter => 'Naslednje poglavje';

  @override
  String get epubEditChecking =>
      'Preverjanje, ali je to knjigo mogoče urejati…';

  @override
  String get epubEditNeedsLibrary =>
      'Dodajte knjigo v knjižnico, da jo boste lahko urejali.';

  @override
  String get epubEditProtected =>
      'Ta knjiga je zaščitena (DRM): je ni mogoče urejati.';

  @override
  String get epubEditSigned =>
      'To knjigo je podpisal založnik: sprememba bi razbila podpis.';

  @override
  String get epubEditUnsupportedZip =>
      'Datoteka te knjige je zgrajena tako, da je ni mogoče varno prepisati.';

  @override
  String get epubEditNotABook => 'Ta datoteka ni knjiga EPUB.';

  @override
  String get epubEditUnreadable =>
      'Te knjige ni bilo mogoče prebrati za preverjanje.';

  @override
  String epubEditLocked(String reason) => 'Samo za branje: $reason';

  @override
  String epubEditChapterLocked(String reason) =>
      'Tega poglavja ni mogoče urejati: $reason';

  @override
  String epubEditChanged(int count) => count == 0
      ? 'Brez sprememb'
      : count % 100 == 1
      ? '$count spremenjen odstavek'
      : count % 100 == 2
      ? '$count spremenjena odstavka'
      : count % 100 == 3 || count % 100 == 4
      ? '$count spremenjeni odstavki'
      : '$count spremenjenih odstavkov';

  @override
  String get epubEditDraftKept => 'Osnutek je shranjen v tej napravi';

  @override
  String epubEditStrip(int count) => count % 100 == 1
      ? 'Za shranjevanje: $count odstavek'
      : count % 100 == 2
      ? 'Za shranjevanje: $count odstavka'
      : count % 100 == 3 || count % 100 == 4
      ? 'Za shranjevanje: $count odstavki'
      : 'Za shranjevanje: $count odstavkov';

  @override
  String get epubEditStripMerged =>
      'Knjiga se je spremenila, potem ko ste napisali te spremembe. Znova so '
      'bile uporabljene tam, kjer je besedilo enako.';

  @override
  String get epubEditContinue => 'Nadaljuj z urejanjem';

  @override
  String get epubEditDiscard => 'Zavrzi';

  @override
  String get epubEditDiscardTitle => 'Zavreči spremembe?';

  @override
  String get epubEditDiscardBody =>
      'Neshranjene spremembe te knjige bodo izgubljene. Tega ni mogoče '
      'razveljaviti.';

  @override
  String epubEditUnplacedBanner(int count) => count % 100 == 1
      ? 'V spremenjeno knjigo ni bilo mogoče umestiti: $count vaš odstavek'
      : count % 100 == 2
      ? 'V spremenjeno knjigo ni bilo mogoče umestiti: $count vaša odstavka'
      : count % 100 == 3 || count % 100 == 4
      ? 'V spremenjeno knjigo ni bilo mogoče umestiti: $count vaše odstavke'
      : 'V spremenjeno knjigo ni bilo mogoče umestiti: $count vaših odstavkov';

  @override
  String get epubEditShow => 'Prikaži';

  @override
  String get epubEditUnplacedTitle =>
      'Odstavki, ki jih ni bilo mogoče umestiti';

  @override
  String get epubEditUnplacedBody =>
      'Knjiga se je spremenila, potem ko ste jih napisali. Hranijo se tukaj, '
      'dokler jih ne postavite na pravo mesto ali jih ne zavrnete.';

  @override
  String get epubEditCopy => 'Kopiraj';

  @override
  String get epubEditDismiss => 'Zavrni';

  @override
  String get epubEditBookChanged =>
      'Knjiga se je na disku spremenila, odkar je bila odprta. Znova se bere.';

  @override
  String get epubEditLoadFailed =>
      'Tega poglavja ni bilo mogoče odpreti za urejanje.';

  @override
  String epubEditEditorLabel(String chapter) => 'Urejanje: $chapter';

  @override
  String get epubEditLineBreak => 'Prelom vrstice v odstavku';

  @override
  String get epubEditNewParagraph => 'Nov odstavek';

  @override
  String get epubEditLeaveTitle => 'Zapustiti z neshranjenimi spremembami?';

  @override
  String get epubEditLeaveBody =>
      'Vaše spremembe še niso shranjene v knjigi. Obdržite jih kot osnutek v '
      'tej napravi, da boste nadaljevali pozneje, ali jih zavrzite: tega ni '
      'mogoče razveljaviti.';

  @override
  String get epubEditLeaveKeep => 'Obdrži osnutek in zapusti';

  @override
  String get epubEditPreviousChange => 'Prejšnja sprememba';

  @override
  String get epubEditNextChange => 'Naslednja sprememba';

  @override
  String get epubEditNoChangeToShow =>
      'V besedilu ni česa pokazati: preostale spremembe so odstavki, ki ste '
      'jih odstranili.';

  @override
  String get epubEditReadTooltip =>
      'Nazaj na branje. Vaše spremembe ostanejo kot osnutek v tej napravi.';

  @override
  String get epubEditSaveTooltip =>
      'Preglejte spremembe, nato jih shranite v knjigo';

  @override
  String get epubEditCancelTooltip =>
      'Zapusti urejevalnik. Če so spremembe, izberete, kaj se z njimi zgodi.';

  @override
  String get epubReplaceTitle => 'Zamenjaj v knjigi';

  @override
  String epubReplaceFound(int hits, int chapters) =>
      'Zadetki: $hits · poglavja: $chapters';

  @override
  String epubReplaceChosen(int count) => 'izbrani: $count';

  @override
  String get epubReplaceChooseAll => 'Izberi vse zadetke';

  @override
  String get epubReplaceScope =>
      'Išče se v naslovih, odstavkih, elementih seznamov, citatih in '
      'opombah; v tabelah in kodi pa ne.';

  @override
  String epubReplaceButton(int count) => 'Zamenjaj izbrane ($count)';

  @override
  String epubReplaceRow(String before, String after) =>
      '„$before“ postane „$after“';

  @override
  String epubReplaceDone(int count) => 'Zamenjano: $count.';

  @override
  String epubReplaceLeft(int count) => 'Ni zamenjano: $count';

  @override
  String get epubReplaceWhyLocked => 'v besedilu, ki ga ni mogoče urejati';

  @override
  String get epubReplaceWhyChanged => 'besedilo se je medtem spremenilo';

  @override
  String get epubReplaceWhyEmpties => 'od odstavka ne bi ostalo nič';

  @override
  String get epubReplaceWhyLink => 'povezava bi ostala brez besedila';

  @override
  String get epubReplaceWhyUnwritable => 'besed tja ni mogoče zapisati';

  @override
  String get epubReplaceWhyUnopened => 'poglavja ni bilo mogoče odpreti';

  @override
  String get epubLockBytes =>
      'njegovega besedila ni mogoče zapisati nazaj bajt za bajtom';

  @override
  String get epubLockNotXml => 'poglavje ni pravilno oblikovano';

  @override
  String get epubLockNoBody => 'poglavje nima telesa';

  @override
  String get epubLockNotTraced =>
      'njegovega mesta v knjigi ni bilo mogoče najti';

  @override
  String get epubLockSeveralElements => 'sestavljen je iz več elementov knjige';

  @override
  String get epubLockMergedCells => 'tabela z združenimi celicami';

  @override
  String get epubLockNestedTable => 'tabela v tabeli';

  @override
  String get epubLockUnevenRows =>
      'tabela, katere vrstice imajo različno število celic';

  @override
  String get epubLockSvg => 'vektorska risba';

  @override
  String get epubLockFormula => 'formula';

  @override
  String get epubLockForeign =>
      'vsebuje element, ki ga besedilo ne more obdržati';

  @override
  String get epubLockMissingPicture => 'slika, ki je knjiga nima';

  @override
  String get epubLockCode => 'koda';

  @override
  String get epubLockTerm => 'izraz s seznama definicij';

  @override
  String get epubLockCallout => 'poudarjeno polje ali diagram';

  @override
  String get epubLockTextAfterList => 'besede za gnezdenim seznamom';

  @override
  String get epubLockFrontMatter => 'frontmatter';

  @override
  String get epubLockHtmlBlock => 'blok HTML';

  @override
  String get epubLockLinkDefinition => 'definicija povezave';

  @override
  String get epubLockColumns => 'stolpci';

  @override
  String get epubLockAppBlock => 'blok, ki ga knjiga ne more vsebovati';

  @override
  String get epubLockContents => 'kazalo knjige';

  @override
  String epubFailNotStorable(String what) =>
      'Knjiga tega ne more shraniti: $what.';

  @override
  String get epubFailNoteAdded =>
      'Opombe pod črto ni mogoče dodati: opombe pod črto poglavja pripadajo '
      'knjigi.';

  @override
  String get epubFailNoteStillCited =>
      'Besedilo opombe pod črto je bilo odstranjeno, čeprav jo poglavje še '
      'navaja.';

  @override
  String get epubFailDanglingNote =>
      'Obstaja sklic na opombo pod črto, ki ne obstaja.';

  @override
  String get epubFailTableColumns =>
      'Stolpcev tabele ni mogoče dodajati ali odstranjevati.';

  @override
  String get epubFailTableAlignment =>
      'Stolpcem tabele ni mogoče dodeliti poravnave.';

  @override
  String get epubFailTaskBox =>
      'Elementu seznama ni mogoče dodati potrditvenega polja ali ga '
      'odstraniti.';

  @override
  String get epubFailKindChange =>
      'Bloka ni mogoče spremeniti v blok te vrste.';

  @override
  String get epubFailNoPlace => 'V poglavju ni prostora za ta blok.';

  @override
  String get epubFailFormatting =>
      'Oblikovanja tega odstavka ni mogoče spremeniti.';

  @override
  String get epubFailRunsMerge =>
      'Z odstranitvijo bi se besedilo na obeh straneh združilo v en odstavek.';

  @override
  String get epubFailItemShape =>
      'Element seznama ali opomba pod črto lahko vsebuje samo en blok.';

  @override
  String get epubFailEmptyChapter => 'V poglavju ne bi ostalo nobeno besedilo.';

  @override
  String get epubFailUnreadable =>
      'Bloka knjige ni bilo mogoče varno prebrati.';

  @override
  String get epubFailMismatch =>
      'Poglavje se ne bi prebralo nazaj tako, kot je bilo napisano.';

  @override
  String get epubFailMalformed => 'Poglavje ne bi bilo pravilno oblikovano.';

  @override
  String get epubEditElsewhere => 'Ta knjiga se ureja na drugem mestu.';

  @override
  String epubReviewTitleIn(int count, String book) =>
      'V „$book“ spremenjenih odstavkov: $count';

  @override
  String get epubReviewWorking => 'Branje vaših sprememb…';

  @override
  String get epubReviewKindChanged => 'Spremenjeno';

  @override
  String get epubReviewKindReformatted => 'Oblikovanje spremenjeno';

  @override
  String get epubReviewKindAdded => 'Dodano';

  @override
  String get epubReviewKindRemoved => 'Odstranjeno';

  @override
  String get epubReviewKindMoved => 'Premaknjeno';

  @override
  String get epubReviewBefore => 'Pred';

  @override
  String get epubReviewAfter => 'Po';

  @override
  String get epubReviewUndo => 'Razveljavi to spremembo';

  @override
  String epubReviewHintFollow(int count) =>
      'Posodobljenih oznak v vaših zapiskih: $count';

  @override
  String epubReviewHintLost(int count) =>
      'Oznake, ki ostanejo v svojih zapiskih brez mesta v knjigi: $count';

  @override
  String epubReviewHighlights(int count) =>
      'Poudarki, ki sledijo besedilu: $count';

  @override
  String epubReviewAnnotations(int count) =>
      'Opombe, ki sledijo besedilu: $count';

  @override
  String epubReviewBookmarks(int count) =>
      'Zaznamki, ki sledijo besedilu: $count';

  @override
  String epubReviewLinks(int count) =>
      'Posodobljene povezave na to knjigo: $count';

  @override
  String epubReviewLost(int count) => count % 100 == 1
      ? '$count odlomek v knjigi nima več mesta. Njegov poudarek ostane v '
            'zapisku.'
      : count % 100 == 2
      ? '$count odlomka v knjigi nimata več mesta. Njuna poudarka ostaneta v '
            'zapiskih.'
      : count % 100 == 3 || count % 100 == 4
      ? '$count odlomki v knjigi nimajo več mesta. Njihovi poudarki ostanejo '
            'v zapiskih.'
      : '$count odlomkov v knjigi nima več mesta. Njihovi poudarki ostanejo v '
            'zapiskih.';

  @override
  String epubReviewLostItem(String note, String quote) => '$note: „$quote“';

  @override
  String epubReviewQuotesKept(int count) =>
      'Citati, ki ste jih spremenili v zapiskih, ostanejo, kot so: $count';

  @override
  String epubReviewUnread(int count) =>
      'Zapiski, ki jih ni bilo mogoče prebrati: $count. Ob shranjevanju bo '
      'poskus ponovljen.';

  @override
  String get epubReviewTrash =>
      'Knjiga, kakršna je bila, gre v koš, od koder jo lahko obnovite.';

  @override
  String epubReviewSyncSize(String size) =>
      'Sinhronizacija bo znova poslala celotno datoteko ($size).';

  @override
  String get epubReviewNoTrash =>
      'Koš je izklopljen: poti nazaj do knjige, kakršna je bila, ni.';

  @override
  String get epubReviewNoTrashConfirm => 'Shrani brez poti nazaj';

  @override
  String get epubReviewCannot => 'Tega odstavka ni mogoče zapisati';

  @override
  String get epubReviewGoTo => 'Pojdi na odstavek';

  @override
  String get epubReviewSave => 'Shrani v knjigo';

  @override
  String get epubReviewDiscardAll => 'Zavrzi vse';

  @override
  String get epubReviewKeepWriting => 'Nadaljuj s pisanjem';

  @override
  String get epubCoverMenu => 'Nastavi naslovnico…';

  @override
  String get epubCoverTitle => 'Nastavi naslovnico';

  @override
  String get epubCoverCurrent => 'Trenutna naslovnica';

  @override
  String get epubCoverNew => 'Nova naslovnica';

  @override
  String get epubCoverChoose => 'Izberi sliko…';

  @override
  String get epubCoverFromLibrary => 'Iz knjižnice…';

  @override
  String get epubCoverPaste => 'Prilepi sliko';

  @override
  String get epubCoverLink => 'Naslov slike';

  @override
  String get epubCoverClipboardEmpty => 'V odložišču ni slike.';

  @override
  String get epubCoverNotAPicture =>
      'To ni slika, ki bi jo Niman znal prebrati.';

  @override
  String get epubCoverTooLarge => 'Ta slika je prevelika.';

  @override
  String get epubRewriteUnsaved =>
      'Ta knjiga se ureja ali ima neshranjene spremembe. Shranite jih ali '
      'zavrzite in nato poskusite znova.';

  @override
  String get epubRewriteChangedOnDisk =>
      'Knjiga se je medtem na disku spremenila in nič ni bilo zapisano. '
      'Poskusite znova.';

  @override
  String get epubCoverSet => 'Naslovnica je nastavljena.';

  @override
  String get epubCoverSetTrash =>
      'Naslovnica je nastavljena. Knjiga, kakršna je bila, je v košu.';

  @override
  String get epubDetailsMenu => 'Uredi podrobnosti…';

  @override
  String get epubDetailsTitle => 'Uredi podrobnosti';

  @override
  String get epubDetailsTitleMissing => 'Knjiga potrebuje naslov.';

  @override
  String get epubDetailsAddAuthor => 'Dodaj avtorja';

  @override
  String get epubDetailsSortedAs => 'Razvrščeno kot';

  @override
  String get epubDetailsNumber => 'Številka';

  @override
  String get epubDetailsNumberWrong => 'Vpišite število, na primer 3 ali 2.5.';

  @override
  String get epubDetailsYear => 'Leto';

  @override
  String get epubDetailsYearWrong =>
      'Vpišite leto s številkami, na primer 1923.';

  @override
  String get epubDetailsPublisher => 'Založba';

  @override
  String get epubDetailsLanguageWrong =>
      'Vpišite kodo jezika, na primer sl, en ali pt-BR.';

  @override
  String epubDetailsIdentifier(String id) => 'Identifikator: $id';

  @override
  String get epubDetailsSubjects => 'Teme';

  @override
  String get epubDetailsAddSubject => 'Dodaj temo';

  @override
  String get epubDetailsDescriptionNote =>
      'Ta opis je oblikovan; če ga spremenite, se oblikovanje izgubi.';

  @override
  String get epubDetailsSavedTrash =>
      'Shranjeno v knjigo. Knjiga, kakršna je bila, je v košu.';

  @override
  String get epubContentsDamaged =>
      'Kazalo te knjige je v datoteki z napakami in ga ni mogoče urejati.';

  @override
  String get epubContentsEdit => 'Uredi kazalo';

  @override
  String get epubContentsNone => 'Ta knjiga nima kazala.';

  @override
  String get epubContentsAddHere => 'Dodaj vnos tukaj';

  @override
  String get epubContentsFind => 'Poišči naslove v besedilu';

  @override
  String get epubContentsNoHeadings =>
      'V besedilu ni naslovov, ki jih še ne bi bilo v kazalu.';

  @override
  String get epubContentsNote =>
      'Odstranitev vnosa ne odstrani poglavja: besedilo, poudarki in '
      'povezave ostanejo, kjer so.';

  @override
  String get epubContentsNotShown =>
      'Med branjem ni prikazan: nima naslova ali nima česa odpreti.';

  @override
  String get epubContentsFromText => 'Iz besedila';

  @override
  String get epubContentsDiffers =>
      'Ta knjiga ima dve kazali, za novejše in za starejše bralnike, in se '
      'ne ujemata. Ko bosta shranjeni, se bosta.';

  @override
  String get epubContentsOnlyStart =>
      'V tem poglavju ni mogoče ničesar označiti, zato vnos odpre njegov '
      'začetek.';

  @override
  String get epubContentsEmpty => 'Kazalo potrebuje vsaj en vnos.';

  @override
  String epubContentsLevel(int level) => 'Raven $level';

  @override
  String get shelfDescriptionMore => 'Pokaži več';

  @override
  String get shelfDescriptionLess => 'Pokaži manj';

  @override
  String get epubReviewUnplacedNote => 'Ni umeščeno: ostane v vašem osnutku';

  @override
  String get epubReviewEmpty => 'Ni ničesar za shraniti.';

  @override
  String get epubReviewBroken => 'Sprememb ni bilo mogoče pregledati.';

  @override
  String get epubReviewBrokenChanged =>
      'Knjiga se je na disku spremenila. Vrnite se v urejevalnik: knjiga se '
      'bo znova prebrala.';

  @override
  String get epubSaving => 'Shranjevanje…';

  @override
  String get epubSaved => 'Shranjeno v knjigo.';

  @override
  String get epubSaveChanged =>
      'Knjiga se je na disku spremenila, medtem ko ste pisali. Vaše spremembe '
      'so bile uporabljene za njeno novo besedilo: preglejte jih in znova '
      'shranite.';

  @override
  String get epubSaveUnverified =>
      'Nova knjiga se ni ujemala s staro, zato ni bilo nič spremenjeno.';

  @override
  String get epubSaveRefused =>
      'Te knjige ni več mogoče urejati, zato ni bilo nič spremenjeno.';

  @override
  String get epubSaveUnwritable =>
      'Knjige ni bilo mogoče zapisati: ni prostora ali dovoljenja. Nič ni '
      'bilo spremenjeno.';

  @override
  String get epubSaveStale =>
      'Besedilo se je spremenilo med preverjanjem sprememb. Preglejte jih in '
      'znova shranite.';

  @override
  String epubSavedNotesFailed(int count) =>
      'Knjiga je shranjena, vendar zapiskov ni bilo mogoče posodobiti: $count.';

  @override
  String get epubSaveTryAgain => 'Poskusi znova';

  @override
  String get epubSaveUnexpected =>
      'Knjige ni bilo mogoče shraniti. Nič ni bilo spremenjeno; podrobnosti '
      'so v dnevniku.';

  @override
  String get epubShowControlsHint => 'Pokaži kontrole';
  @override
  String get epubStatusClockTitle => 'Ura prek celotnega zaslona';
  @override
  String get epubStatusBatteryTitle => 'Baterija prek celotnega zaslona';
  @override
  String get epubStatusSubtitle => 'Med branjem knjige na celotnem zaslonu';

  // Books: read aloud (#1276).
  @override
  String get readAloud => 'Beri na glas';
  @override
  String get readAloudFromHere => 'Beri na glas od tu';
  @override
  String get readAloudStop => 'Ustavi branje';
  @override
  String get readAloudPrevious => 'Prejšnji odstavek';
  @override
  String get readAloudNext => 'Naslednji odstavek';
  @override
  String get readAloudPause => 'Premor';
  @override
  String get readAloudResume => 'Nadaljuj';
  @override
  String readAloudSpeed(String speed) => 'Hitrost $speed';
  @override
  String get readAloudSpeedTitle => 'Hitrost';
  @override
  String get readAloudVoice => 'Glas';
  @override
  String get readAloudVoiceTitle => 'Glas in hitrost';
  @override
  String readAloudVoiceNumber(int n) => 'Glas $n';
  @override
  String get readAloudDefault => 'Privzeti glas';
  @override
  String get readAloudLanguage => 'Jezik';
  @override
  String get readAloudFromBook => 'iz knjige';
  @override
  String get readAloudOnDevice => 'v napravi';
  @override
  String get readAloudNeedsNetwork => 'potrebuje omrežje';
  @override
  String readAloudListen(String voice) => 'Poslušaj: $voice';
  @override
  String get readAloudSettings => 'Nastavitve pretvorbe besedila v govor';
  @override
  String get readAloudBackToVoice => 'Nazaj h glasu';
  @override
  String readAloudWhere(String chapter, int paragraph, int paragraphs) =>
      '$chapter · odstavek $paragraph od $paragraphs';
  @override
  String get readAloudPaused => 'Začasno ustavljeno';
  @override
  String get readAloudDeviceVoice => 'glas naprave';
  @override
  String readAloudNoVoiceTitle(String language) =>
      'Ni glasu za jezik $language';
  @override
  String readAloudNoVoiceBody(String language) =>
      'Ta knjiga je v jeziku $language, vendar naprava zanj nima glasu. Lahko '
      'ga namestite v sistemskih nastavitvah pretvorbe besedila v govor ali '
      'knjigo berete s privzetim glasom.';
  @override
  String get readAloudUseDefault => 'Uporabi privzeti glas';
  @override
  String get readAloudInstallVoice => 'Namesti glas';
  @override
  String get readAloudSample => 'Tako bere ta glas.';
  @override
  String get readAloudChannel => 'Branje na glas';

  // Settings: preview mode.
  // Settings: editor formatting.
  @override
  String get linkTypeTitle => 'Oblika povezave';
  @override
  String get linkTypeSubtitle => 'Kaj gumb za povezavo piše v urejevalnik';
  @override
  String get linkTypeWikilink => 'Wiki povezava';
  @override
  String get linkTypeMarkdown => 'Markdown';
  @override
  String get linkUpdateTitle =>
      'Posodobi povezave po preimenovanju ali premiku';
  @override
  String get linkUpdateSubtitle =>
      'Kaj se zgodi s povezavami na preimenovan ali premaknjen zapisek ali '
      'mapo';
  @override
  String get linkUpdateAutomatic => 'Samodejno';
  @override
  String get linkUpdateAsk => 'Vprašaj vsakič';
  @override
  String get linkUpdateNever => 'Nikoli';
  @override
  String get linkUpdateAskTitle => 'Posodobim povezave?';
  @override
  String linkUpdateAskBody(int notes) =>
      'Zapiski s povezavami na premaknjeno: $notes. Posodobim njihove '
      'povezave?';
  @override
  String get linkUpdateConfirm => 'Posodobi';
  @override
  String get linkUpdateKeep => 'Pusti nespremenjeno';
  @override
  String get newItemLocationTitle => 'Nove opombe in mape gredo v';
  @override
  String get newItemLocationRoot => 'Koren knjižnice';
  @override
  String get newItemLocationOpenNote => 'Mapa odprte opombe';
  @override
  String get indentWidthTitle => 'Širina zamika';
  @override
  String get indentWidthSubtitle =>
      'Število presledkov, dodanih na vsak raven zamika v urejevalniku';
  @override
  String get languageTitle => 'Jezik';
  @override
  String get languageSubtitle => 'Jezik lastnega besedila aplikacije';
  @override
  String get languageSystem => 'Sistem';
  @override
  String get weekStartTitle => 'Prvi dan v tednu';
  @override
  String get weekStartSubtitle =>
      'S katerim dnem koledarji začnejo teden. Privzeto sistemski; tu izbrani '
      'dan velja na vseh napravah knjižnice.';
  @override
  String get weekStartSystem => 'Sistem';

  // List note kind (T-TK-02).
  @override
  String get listAddHint => 'Dodaj element';
  @override
  String get listAddTooltip => 'Dodaj element';
  @override
  String get listEmpty => 'Ni še elementov';
  @override
  String get listDragHandleLabel => 'Spremeni vrstni red elementa';
  @override
  String get shoppingListName => 'Nakupovalni seznam';
  @override
  String get checklistName => 'Kontrolni seznam';
  @override
  String get shoppingQuantityLabel => 'Količina';

  // Audio note kind (issue #56).
  @override
  String get audioEmpty => 'Ni še posnetkov';
  @override
  String get audioRecord => 'Snemaj';
  @override
  String get audioStop => 'Ustavi';
  @override
  String get audioPlay => 'Predvajaj';
  @override
  String get audioDelete => 'Izbriši posnetek';
  @override
  String get audioImport => 'Uvozi zvočno datoteko';
  @override
  String get audioRecording => 'Snemanje …';
  @override
  String get audioPermissionDenied =>
      'Dovoljenje za mikrofon je zavrnjeno — potrebno je za snemanje.';
  @override
  String get newAudioNoteTitle => 'Nova glasovna opomba';
  @override
  String get newAudioNoteDefault => 'Moj posnetek';
  @override
  String get showAudioTooltip => 'Prikaži posnetke';
  @override
  String get audioMessageHint => 'Napišite opombo …';
  @override
  String get audioSend => 'Pošlji';
  @override
  String get audioRename => 'Preimenuj posnetek';
  @override
  String get audioDescriptionHint => 'Opišite ta posnetek …';
  @override
  String get audioEditDescription => 'Uredi opis';
  @override
  String get audioCopyDescription => 'Kopiraj opis';
  @override
  String get audioDescriptionCopied => 'Opis kopiran';
  @override
  String get audioDeleteNote => 'Izbriši opombo';
  @override
  String get audioEditNote => 'Uredi opombo';
  @override
  String get audioPause => 'Premor';
  @override
  String get audioSpeed => 'Hitrost predvajanja';
  @override
  String get audioEditTitle => 'Uredi naslov';
  @override
  String get audioTitleHint => 'Naslov tega posnetka…';
  @override
  String audioUntitled(int n) => 'Posnetek $n';
  @override
  String get audioMoreActions => 'Več dejanj';
  @override
  String get audioDiscardRecording => 'Zavrzi posnetek';
  @override
  String get audioPauseRecording => 'Začasno ustavi snemanje';
  @override
  String get audioResumeRecording => 'Nadaljuj snemanje';
  @override
  String get audioRecordingPaused => 'Začasno ustavljeno';
  @override
  String get audioSavingRecording => 'Shranjevanje …';

  @override
  String get audioSlideUpToLock => 'Povlecite navzgor za zaklep';
  @override
  String get audioPlayFailed => 'Zvoka ni bilo mogoče predvajati';

  // Launcher quick actions (T-SC-02), in the order they are published.
  @override
  String get shortcutQuickNote => 'Hitra opomba';
  @override
  String get trayOpen => 'Odpri Niman';
  @override
  String get trayQuit => 'Končaj';
  @override
  String get closeToTrayTitle => 'Zapri v vrstico z obvestili';
  @override
  String get closeToTraySubtitle =>
      '× okna skrije Niman in ga pusti teči, tako da opomniki še vedno '
      'pridejo. Konča se iz menija ikone.';
  @override
  String get shortcutNewTodo => 'Nova naloga';
  @override
  String get shortcutNewNote => 'Nova opomba';
  @override
  String get shortcutNewList => 'Nov seznam';
  @override
  String get shortcutNewAudio => 'Nova glasovna opomba';
  @override
  String get shortcutToggleSidebar => 'Prikaži ali skrij filter';
  @override
  String get shortcutCloseTab => 'Zapri trenutni zapisek';
  @override
  String get shortcutReopenTab => 'Znova odpri zaprt zavihek';
  @override
  String get shortcutNextTab => 'Naslednji odprti zapisek';
  @override
  String get shortcutPreviousTab => 'Prejšnji odprti zapisek';
  @override
  String get shortcutNoteBack => 'Nazaj';
  @override
  String get shortcutNoteForward => 'Naprej';
  @override
  String get shortcutEditorSection => 'V urejevalniku';
  @override
  String get shortcutFormatSection => 'Oblikovanje';
  @override
  String get shortcutCursorSection => 'Kazalec in izbor';
  @override
  String get cursorWordLeft => 'Beseda levo';
  @override
  String get cursorWordRight => 'Beseda desno';
  @override
  String get cursorRowStart => 'Začetek vrstice na zaslonu';
  @override
  String get cursorRowEnd => 'Konec vrstice na zaslonu';
  @override
  String get cursorLineStart => 'Začetek vrstice';
  @override
  String get cursorLineEnd => 'Konec vrstice';
  @override
  String get cursorNoteStart => 'Začetek zapiska';
  @override
  String get cursorNoteEnd => 'Konec zapiska';
  @override
  String get cursorParagraphUp => 'Prejšnji odstavek';
  @override
  String get cursorParagraphDown => 'Naslednji odstavek';
  @override
  String get cursorPageUp => 'Stran navzgor';
  @override
  String get cursorPageDown => 'Stran navzdol';
  @override
  String get cursorDeleteWordBefore => 'Izbriši besedo pred';
  @override
  String get cursorDeleteWordAfter => 'Izbriši besedo za';
  @override
  String get cursorDeleteToLineStart => 'Izbriši do začetka vrstice';
  @override
  String get cursorDeleteToLineEnd => 'Izbriši do konca vrstice';
  @override
  String cursorSelect(String what) => 'Izberi: $what';
  @override
  String get shortcutFind => 'Iskanje';
  @override
  String get shortcutReplace => 'Iskanje in zamenjava';
  @override
  String get shortcutSavingNote =>
      'Spremembe se shranjujejo samodejno, zato shranjevanja ni bližnjice.';

  // Editor status bar.
  @override
  String get noteStatusLoading => 'Nalaganje…';
  @override
  String get noteStatusSaving => 'Shranjevanje…';
  @override
  String get noteStatusUnsaved => 'Neshranjeno';
  @override
  String get noteStatusSaved => 'Shranjeno';
  @override
  String get noteStatusError => 'Napaka';
  @override
  String get noteStatusSaveFailed => 'Ni shranjeno · poskusi znova';
  @override
  String get noteSaveFailedSnack =>
      'Zapiska ni bilo mogoče shraniti. Niman bo poskusil znova.';
  @override
  String get noteStatusGone => 'Ni na disku · shrani znova';
  @override
  String get noteGoneSnack =>
      'Te zapiske ni več na disku. Njeno besedilo je ohranjeno tukaj – '
      'tapnite stanje, da jo znova shranite.';
  @override
  String noteHeldSaveFailed(String name) =>
      'Zapiske »$name« ni bilo mogoče shraniti. Njeno besedilo je '
      'ohranjeno v pomnilniku.';
  @override
  String get noteChangedOnDisk =>
      'Drug program je spremenil ta zapisek. Ta različica je shranjena v '
      'zgodovini.';
  @override
  String get noteNotText =>
      'Ta datoteka ni besedilni zapisek, zato je Niman tu ne more prikazati.';
  @override
  String get noteReadAsWindows1252 =>
      'Ta datoteka ni v UTF-8, zato je bila prebrana kot Windows-1252. Ob '
      'shranjevanju bo zapisana v UTF-8.';
  @override
  String get noteLoadFailed => 'Tega zapiska ni bilo mogoče odpreti.';
  @override
  String get noteLoadMissing => 'Datoteke tega zapiska ni več na disku.';
  @override
  String get noteLoadDenied => 'Niman nima dovoljenja za branje tega zapiska.';
  @override
  String get noteLoadLocked =>
      'Ta zapisek uporablja drug program. Poskusite znova čez trenutek.';
  @override
  String wordCount(int count) => switch (count % 100) {
    1 => '$count beseda',
    2 => '$count besedi',
    3 || 4 => '$count besede',
    _ => '$count besed',
  };
  @override
  String wordGoalTooltip(int count, int goal) => 'Cilj besed: $count / $goal';
  @override
  String get outlineTooltip => 'Struktura';
  @override
  String get outlineNoHeadings => 'Ni naslovov';
  @override
  String get outlineNoTitle => '(brez naslova)';

  // Editor toolbar: one name per button.
  @override
  String get toolbarBold => 'Krepko';
  @override
  String get toolbarItalic => 'Ležeče';
  @override
  String get toolbarStrikethrough => 'Prečrtano';

  @override
  String get toolbarHighlight => 'Poudarjeno';
  @override
  String get toolbarSuperscript => 'Nadpisanje';
  @override
  String get toolbarUnderline => 'Podčrtano';
  @override
  String get toolbarLink => 'Povezava';
  @override
  String get toolbarCode => 'Kodni blok';
  @override
  String get toolbarImage => 'Vstavi sliko';
  @override
  String get toolbarTable => 'Tabela';

  @override
  String get toolbarColumns => 'Stolpci';

  @override
  String get columnsLeft => 'Levi stolpec';

  @override
  String get columnsRight => 'Desni stolpec';
  @override
  String get tableRow => 'Vrstica';
  @override
  String get tableColumn => 'Stolpec';
  @override
  String get tableAddRowAbove => 'Vstavi vrstico zgoraj';
  @override
  String get tableAddRowBelow => 'Vstavi vrstico spodaj';
  @override
  String get tableMoveRowUp => 'Premakni vrstico gor';
  @override
  String get tableMoveRowDown => 'Premakni vrstico dol';
  @override
  String get tableDuplicateRow => 'Podvoji vrstico';
  @override
  String get tableDeleteRow => 'Izbriši vrstico';
  @override
  String get tableAddColumnLeft => 'Vstavi stolpec levo';
  @override
  String get tableAddColumnRight => 'Vstavi stolpec desno';
  @override
  String get tableMoveColumnLeft => 'Premakni stolpec levo';
  @override
  String get tableMoveColumnRight => 'Premakni stolpec desno';
  @override
  String get tableAlignLeft => 'Poravnaj levo';
  @override
  String get tableAlignCenter => 'Na sredino';
  @override
  String get tableAlignRight => 'Poravnaj desno';
  @override
  String get tableDuplicateColumn => 'Podvoji stolpec';
  @override
  String get tableDeleteColumn => 'Izbriši stolpec';
  @override
  String get tableSortAscending => 'Razvrsti po stolpcu (A → Ž)';
  @override
  String get tableSortDescending => 'Razvrsti po stolpcu (Ž → A)';
  @override
  String get tableAddRow => 'Dodaj vrstico';
  @override
  String get tableAddColumn => 'Dodaj stolpec';
  @override
  String get cheatsheetTitle => 'Plonkec za Markdown';
  @override
  String get cheatsheetCopy => 'Kopiraj';
  @override
  String get cheatsheetCopied => 'Kopirano';
  @override
  String get copyCode => 'Kopiraj kodo';
  @override
  String get codeCopied => 'Koda kopirana';
  @override
  String get cheatsheetInsert => 'Vstavi v zapisek';
  @override
  String get cheatHeadings => 'Naslovi';
  @override
  String get cheatEmphasis => 'Krepko, ležeče, prečrtano';
  @override
  String get cheatHtmlFormats => 'Podčrtano, nadpisano, podpisano';
  @override
  String get cheatLists => 'Seznami';
  @override
  String get cheatChecklists => 'Kontrolni seznami';
  @override
  String get cheatQuotes => 'Citati';

  @override
  String get cheatCallouts => 'Poudarjeni bloki';
  @override
  String get cheatLinks => 'Povezave';
  @override
  String get cheatWikilinks => 'Povezave do zapiskov';
  @override
  String get cheatEmbeds => 'Slike in vdelave';
  @override
  String get cheatTags => 'Oznake';
  @override
  String get cheatInlineCode => 'Koda v stavku';
  @override
  String get cheatCodeBlocks => 'Bloki kode';
  @override
  String get cheatMath => 'Matematika';
  @override
  String get cheatTables => 'Tabele';

  @override
  String get cheatColumns => 'Stolpci';
  @override
  String get cheatFootnotes => 'Opombe';
  @override
  String get cheatRule => 'Vodoravna črta';
  @override
  String get cheatFrontmatter => 'Frontmatter';
  @override
  String get cheatEpubMetadata => 'Metapodatki EPUB';
  @override
  String get cheatTemplates => 'Ograde predlog';
  @override
  String get menuAddLink => 'Dodaj povezavo';
  @override
  String get menuAddExternalLink => 'Dodaj zunanjo povezavo';
  @override
  String get menuOpenLink => 'Odpri povezavo';
  @override
  String get menuCopyLink => 'Kopiraj povezavo';
  @override
  String get menuFormat => 'Oblika';
  @override
  String get menuParagraph => 'Odstavek';
  @override
  String get menuInsert => 'Vstavi';
  @override
  String get menuBody => 'Navadno besedilo';
  @override
  String get formatSubscript => 'Podpisano';
  @override
  String get formatInlineCode => 'Koda';
  @override
  String get insertFootnote => 'Opomba';
  @override
  String get insertCallout => 'Poudarjeni blok';
  @override
  String get insertRule => 'Vodoravna črta';
  @override
  String get insertCodeBlock => 'Blok kode';
  @override
  String get insertMathBlock => 'Matematični blok';
  @override
  String get menuHeadingWord => 'Naslov';
  @override
  String get toolbarHeading => 'Naslov';
  @override
  String get toolbarList => 'Seznam';
  @override
  String get toolbarOrderedList => 'Oštevilčen seznam';
  @override
  String get toolbarChecklist => 'Kontrolni seznam';
  @override
  String get toolbarQuote => 'Citat';
  @override
  String get toolbarIndent => 'Zamik';
  @override
  String get toolbarOutdent => 'Prekliči zamik';

  // Editor tools (#136): the Tools button, the sheet it opens, and
  // the list count that is the first tool in it.
  @override
  String get toolbarTools => 'Orodja';
  @override
  String get formatPanelOpen => 'Plošča za oblikovanje';
  @override
  String get toolbarInlineMath => 'Formula v vrstici';
  @override
  String get toolbarEmbedNote => 'Vdelaj zapisek';
  @override
  String get formatPanelBack => 'Nazaj na tipkovnico';
  @override
  String get formatPanelBody => 'Besedilo';
  @override
  String get formatPanelImage => 'Slika';
  @override
  String get formatPanelNoImage => 'Zunaj knjižnice ni kam kopirati slike';
  @override
  String get editorToolsTitle => 'Orodja urejevalnika';
  @override
  String get toolCountListTitle => 'Preštej seznam';
  @override
  String get toolCountListSubtitle =>
      'Sešteje, kar naštevajo vrstice, kot kontrolni seznam';
  @override
  String get toolCountListNeedsList => 'Ta zapisek nima seznama za štetje';
  @override
  String get tallySourceLabel => 'Seznam';
  @override
  String get tallyCutLabel => 'Beri vsako vrstico kot';
  @override
  String get tallyCutDash => 'Ime - vrednosti';
  @override
  String get tallyCutColon => 'Ime: vrednosti';
  @override
  String get tallyCutCommas => 'Z vejico ločene vrednosti';
  @override
  String get tallyCutWhole => 'Celotna vrstica kot ena vrednost';
  @override
  String get tallySortLabel => 'Vrstni red';
  @override
  String get tallySortCount => 'Največ najprej';
  @override
  String get tallySortAlphabetical => 'Po abecedi';
  @override
  String get tallySortFirstSeen => 'Po vrsti s seznama';
  @override
  String get tallyInsert => 'Vstavi';
  @override
  String get tallyUpdate => 'Posodobi';
  @override
  String get tallyNothingToCount => 'Tu ni česa šteti';
  @override
  String get headingDialogTitle => 'Stopnja naslova';

  // Toolbar settings (T-TB-05).
  @override
  String get toolbarSettingsTitle => 'Orodna vrstica urejevalnika';
  @override
  String get toolbarSettingsHint =>
      'Povlecite za spremembo vrstnega reda; oko pokaže ali skrije gumb.';
  @override
  String get toolbarShowButton => 'Prikaži';
  @override
  String get toolbarHideButton => 'Skrij';
  @override
  String get toolbarResetOrder => 'Obnovi privzeto';

  // Preview switch (phone mode).
  @override
  String get showPreviewTooltip => 'Prikaži predogled';
  @override
  String get showEditorTooltip => 'Prikaži urejevalnik';
  @override
  String get noteModeEdit => 'Urejanje';
  @override
  String get noteModeRead => 'Branje';
  // Raw-HTML table fallback.

  // Search (T-M3-05).
  @override
  String get searchHint => 'Iskanje po opombah';
  @override
  String get searchModeWords => 'Besede';
  @override
  String get searchModeContains => 'Vsebuje';
  @override
  String get searchEmptyHint =>
      'Vtipkajte za iskanje po knjižnici. Dodajte filtre, npr. #oznaka, '
      'in:mapa ali status:draft; gumb ? prikaže sintakso';
  @override
  String get searchTooShortHint => 'Vpisajte vsaj 2 znaka';
  @override
  String get searchBooksTitle => 'Iskanje po PDF-jih in knjigah';
  @override
  String get searchBooksSubtitle =>
      'V ozadju prebere besedilo PDF-jev in EPUB-ov v knjižnici, da '
      'ga iskanje lahko najde. Traja od minut do ur, besede pa se '
      'shranjujejo v datoteko samo v tej napravi.';
  @override
  String searchBooksProgress(int done, int total) =>
      'Prebrane knjige: $done / $total';
  @override
  String searchBooksUnreadable(int count) => 'Ni bilo mogoče prebrati: $count';
  @override
  String get searchBooksNone => 'V knjižnici ni PDF-jev ali EPUB-ov';
  @override
  String get searchNoMatches => 'Ni zadetkov';
  @override
  String get searchLoadMore => 'Prikaži več';
  @override
  String get searchFiltersTooltip => 'Filtri';
  @override
  String get searchFilterTag => 'Oznaka';
  @override
  String get searchFilterFolder => 'Mapa';
  @override
  String get searchFilterModifiedSince => 'Spremenjeno od';
  @override
  String get searchFilterModifiedBefore => 'Spremenjeno pred';
  @override
  String get searchFilterCreatedSince => 'Ustvarjeno od';
  @override
  String get searchFilterCreatedBefore => 'Ustvarjeno pred';
  @override
  String get searchFilterHasLinks => 'Ima povezave';
  @override
  String get searchFilterHasTasks => 'Ima odprta opravila';
  @override
  String get searchFilterType => 'Vrsta zapiska';
  @override
  String get searchFilterLinksTo => 'Povezuje na';
  @override
  String get searchOrderRelevance => 'Ustreznost';
  @override
  String get searchHelpTitle => 'Sintaksa iskanja';
  @override
  String get searchHelpWords => 'Obe besedi; zadnja tudi kot začetek besede';
  @override
  String get searchHelpPhrase => 'Natančna fraza';
  @override
  String get searchHelpNot => 'Brez besede';
  @override
  String get searchHelpOr => 'Ena ali druga (OR z velikimi črkami)';
  @override
  String get searchHelpTag => 'Ima oznako';
  @override
  String get searchHelpField => 'Polje frontmatter (velja tudi status = draft)';
  @override
  String get searchHelpFolder => 'Znotraj mape';
  @override
  String get searchHelpDates =>
      'Spremenjeno ali ustvarjeno: leto, mesec ali dan, z > < >= <=';
  @override
  String get searchHelpCompare =>
      'zapiski po številu ali datumu v lastnosti, tudi 18..30';
  @override
  String get searchHelpSort =>
      'po vrstnem redu lastnosti; z minusom najprej največji';
  @override
  String get searchHelpLinks => 'Ima povezavo na drug zapisek';
  @override
  String get searchHelpType => 'Zapiski te vrste';
  @override
  String get searchHelpLinksTo => 'Zapiski, ki se povezujejo na zapisek';
  @override
  String get searchHelpNotes =>
      'OR združuje dve besedi ali dva filtra; med besedo in filtrom je samo '
      'beseda OR.';
  @override
  String get searchInFolderAction => 'Išči v tej mapi';
  @override
  String get searchRecentTitle => 'Nedavna iskanja';
  @override
  String get searchSavedTitle => 'Shranjena iskanja';
  @override
  String get searchRemoveRecent => 'Odstrani iz nedavnih iskanj';
  @override
  String get searchSaveQuery => 'Shrani to iskanje';
  @override
  String get searchUnsaveQuery => 'Odstrani iz shranjenih iskanj';
  @override
  String get searchSavedMoveToTop => 'Premakni na vrh';
  @override
  String get searchStop => 'Ustavi';
  @override
  String searchScanning(int scanned, int total) =>
      'Iskanje… $scanned od $total zapiskov';
  @override
  String searchShowingFirst(int shown, int total) => 'Prvih $shown od $total';
  @override
  String searchTasksAndEvents(int count) => 'Opravila in dogodki · $count';
  @override
  String searchInBooks(int count) => 'V knjigah · $count';
  @override
  String searchBookPage(String page) => 'Stran $page';
  @override
  String searchNotes(int count) => 'Zapiski · $count';
  @override
  String searchMatches(int count) => 'Ujemanja: $count';
  @override
  String searchMatchesAtLeast(int count) => 'Ujemanja: $count+';
  @override
  String get searchMatchesFurther => 'Ujemanja naprej';
  @override
  String get searchLookingInIndex => 'Iskanje po besedah kazala…';
  @override
  String get searchInsideWords =>
      'Ni celih besed — prikazana so ujemanja znotraj besed';
  @override
  String get searchNoWholeWords => 'Ni celih besed';
  @override
  String get searchInsideWordsScan =>
      'Išči znotraj besed (prebere vse zapiske)';
  @override
  String searchDidYouMean(String text) => 'Ste mislili $text?';
  @override
  String searchGoal(String scope) => 'Cilj: $scope';

  // Replace (T-M3-10).
  @override
  String get replaceTooltip => 'Zamenjaj …';
  @override
  String get replaceInNoteAction => 'Zamenjaj v tej opombi …';
  @override
  String get replaceInThisNote => 'Zamenjaj v tej opombi';
  @override
  String get replaceWithLabel => 'Zamenjaj z';
  @override
  String get replaceCaseSensitive => 'Razlikuj velike in male črke';
  @override
  String get replaceWholeWordsHint =>
      'zamenjajo se samo natančne ujemanja celih besed';
  @override
  String get replaceConfirm => 'Zamenjaj';
  @override
  String get replaceCancel => 'Zapri';
  @override
  String get replaceUnavailable => 'Zamenjava trenutno ni na voljo';

  // Replace in Contains mode and with a regular expression (#1463).
  @override
  String get replaceContainsHint =>
      'zamenja se vsaka pojavitev besedila, tudi znotraj besed';
  @override
  String get replaceRegexHint =>
      r'izraz se bere vrstico za vrstico; $1 vstavi skupino';
  @override
  String replaceRegexInvalid(String message) => 'Neveljaven izraz: $message';

  @override
  String get replaceRegexEmpty =>
      'Izraz se lahko ujema z nobenim besedilom in bi zamenjeval povsod: naj '
      'se ujema z nekim besedilom';
  @override
  String replaceScopeCapped(int count) =>
      'v prvih $count najdenih zapiskih: predogled se tam konča, zamenjava '
      'zajame vsak zapisek';
  // Editor find & replace.
  @override
  String get findInNoteTooltip => 'Iskanje po opombi';
  @override
  String get editorFindHint => 'Iskanje';
  @override
  String get editorReplaceHint => 'Zamenjava';
  @override
  String get editorFindCaseTooltip => 'Razlikuj velike in male črke';
  @override
  String get editorFindWholeWordTooltip => 'Cele besede';
  @override
  String get editorFindRegexTooltip => 'Regularni izraz';
  @override
  String get editorFindInSelectionTooltip => 'V izboru';
  @override
  String get editorFindPreserveCaseTooltip => 'Ohrani velikost črk';
  @override
  String get editorFindInvalidPattern => 'Neveljaven vzorec';
  @override
  String get editorFindPreviousTooltip => 'Prejšnji zadetek';
  @override
  String get editorFindNextTooltip => 'Naslednji zadetek';
  @override
  String get editorFindCloseTooltip => 'Zapri iskanje';
  @override
  String get readerFindListTooltip => 'Vsa ujemanja';
  @override
  String get readerContentsFilter => 'Filtriraj naslove';
  @override
  String get editorFindReplaceModeTooltip => 'Način zamenjave';
  @override
  String get editorReplaceOneTooltip => 'Zamenjaj ta zadetek';
  @override
  String get editorReplaceAllTooltip => 'Zamenjaj vse zadetke';

  // Tags (T-M3-06).
  @override
  String get openTagsTooltip => 'Oznake';
  @override
  String get tagsTitle => 'Oznake';
  @override
  String get tagsEmpty =>
      'Ni še oznak — dodajte #oznako ali oznake v frontmatter';
  @override
  String get tagsBackTooltip => 'Nazaj na iskanje';
  @override
  String get tagsNotesEmpty => 'Ni opombe s to oznako';
  @override
  String tagsNotesCapped(int limit) =>
      'Prikazani so samo prvi $limit — poiščite oznako za omejitev';

  // Renaming and merging a tag (#1459).
  @override
  String get tagRenameTitle => 'Preimenuj oznako';
  @override
  String get tagRenameField => 'Novo ime';
  @override
  String tagRenameCount(int notes) => 'Prepisanih bo zapiskov: $notes';
  @override
  String tagRenameMerge(String tag) =>
      '#$tag že obstaja: oznaki bosta združeni';
  @override
  String get tagRenameMergeAction => 'Združi';
  @override
  String get tagRenameInvalid =>
      'Oznaka je sestavljena iz črk, števk, _ in -, med deli pa je /';
  @override
  String tagRenameDone(String tag, int notes) =>
      'Preimenovano v #$tag v zapiskih: $notes';
  @override
  String tagRenameFailed(int failed) => ' (ni bilo mogoče zapisati: $failed)';

  // Following a renamed heading in the links to it (#1460).
  @override
  String headingLinksOffer(String from, String to, int notes) =>
      'Naslov "$from" je zdaj "$to": posodobim povezave v zapiskih: $notes?';
  @override
  String headingLinksOfferMany(int headings, int notes) =>
      'Preimenovani naslovi ($headings): posodobim povezave v zapiskih: '
      '$notes?';
  @override
  String get headingLinksUpdate => 'Posodobi povezave';
  @override
  String headingLinksDone(int notes) =>
      'Povezave posodobljene v zapiskih: $notes';

  // Unlinked mentions of a note (#1461).
  @override
  String get unlinkedMentionsTitle => 'Omembe brez povezave';
  @override
  String get unlinkedMentionsEmpty =>
      'Noben drug zapisek te ne omenja brez povezave';
  @override
  String get unlinkedMentionsLink => 'Poveži';

  // Link navigation (T-M3-07).
  @override
  String get unresolvedLinkTitle => 'Povezava ni bila najdena';
  @override
  String get headingNotFoundTitle => 'Naslov ni bil najden';
  @override
  String get blockNotFoundTitle => 'Blok ni bil najden';
  @override
  String get ambiguousLinkTitle => 'Več opomb ustreza';
  @override
  String get linksToNoteTitle => 'Povezave na to opombo';
  @override
  String get linksToNoteEmpty => 'Nobena opomba še ne povezuje sem';
  @override
  String get linksToNoteEmbed => 'vdelana';
  @override
  String get linksToNoteFurther => 'Omenjeno nižje';
  @override
  String linksUpdating(int done, int total) =>
      'Posodabljanje povezav: $done od $total';
  @override
  String get openLinkFailed => 'Povezave ni bilo mogoče odpreti';

  // Dead-link note creation (issue #78).
  @override
  String get missingNoteDialogTitle => 'Opomba ne obstaja';
  @override
  String missingNoteDialogBody(String path) => 'Ustvariti „$path“?';

  // Task lists (T-TD-04).
  @override
  String get todoDone => 'Končane';

  // Filter row + sheet (T-TDM-03).
  @override
  String get todoAllDates => 'Vsi datumi';
  @override
  String get todoFilter => 'Filtri';
  @override
  String get todoNoTokens => 'Ni žetonov na tem seznamu';
  @override
  String get todoEmptyOpen => 'Ni še odprtih nalog';
  @override
  String get todoEmptyFiltered => 'Naloga ne ustreza';
  @override
  String get todoTitle => 'Naloge';
  @override
  String get todoAddTooltip => 'Dodaj nalogo';

  // The todo.txt format help (T-TD-08).
  @override
  String get todoHelpTitle => 'Oblika todo.txt';
  @override
  String get todoHelpTooltip => 'Informacije o obliki';
  @override
  String get todoHelpIntro =>
      'Vaše naloge so navaden datotek v besedilu, ena naloga na vrstico. '
      'Niman piše sintakso namesto vas, a ničesar ne skrije: datoteko lahko '
      'uredite v poljubnem urejevalniku, Niman pa jo ponovno prebere.';
  @override
  String get todoHelpFilesTitle => 'Dve datoteki';
  @override
  String get todoHelpFilesBody =>
      'Odprte naloge živijo v todo.txt v korenu knjižnice. Ko končate eno, '
      'se vrstica prenese v done.txt, da todo.txt ostane kratek. Končano '
      'vrstico, ki se znova pojavi v todo.txt, Niman arhivira pri naslednjem '
      'branju datotek.';
  @override
  String get todoHelpLineTitle => 'Anatomija vrstice';
  @override
  String get todoHelpLineBody =>
      'Vse, kar je pred opisom, je izbirno in mora priti v tem vrstnem '
      'redit:';
  @override
  String get todoHelpDoneBody =>
      'Označi nalogo kot končano. Niman jo doda, ko potrdite polje.';
  @override
  String get todoHelpPriority => '(A)–(Z)';
  @override
  String get todoHelpPriorityBody =>
      'Prioriteta. A je najvišja. Prikaže se kot grb na seznamu.';
  @override
  String get todoHelpDatesBody =>
      'Rok, nato datum nastanka. En sam datum je datum nastanka, razen če '
      'vrstica ne začenja s x.';
  @override
  String get todoHelpTokensTitle => 'Projekti, konteksti in oznake';
  @override
  String get todoHelpTokensBody =>
      'Poljubna beseda v opisu s katero koli od teh predpon postane '
      'filtrirana oznaka. Nič ni prednastavljeno: žeton obstaja, kadar ga '
      'napišete.';
  @override
  String get todoHelpProjectBody =>
      'Kateremu projektu naloga pripada, npr. +kuhinja ali +delo.';
  @override
  String get todoHelpContextBody =>
      'Kje ali kako jo opravite, npr. @domov ali @srečanja.';
  @override
  String get todoHelpHashtagBody =>
      'Prostovoljna oznaka za tisto, česar se prve dve ne dotakneta.';
  @override
  String get todoHelpTagsTitle => 'Datumi in opomniki';
  @override
  String get todoHelpTagsBody =>
      'Te so oznake ključ:vrednost. Niman jih piše iz pogovornega okna '
      'nalog in jih bere, kjer koli se pojavijo na vrstici.';
  @override
  String get todoHelpDueBody => 'Rok. Upravlja barvo grba in datumske filtre.';
  @override
  String get todoHelpRemBody =>
      'Kdaj se naj pošlje obvestilo, v vašem časovnem pasu. Zagon, ko je '
      'zaslon izklopljen in aplikacija zaprta.';
  @override
  String get todoHelpRemDesktop =>
      'Na računalniku mora Niman delovati, ko je prišel čas: opomnik se '
      'prikaže, medtem ko je aplikacija odprta, in se ne zagnika, ko je '
      'zaprta.';
  @override
  String get todoHelpOtherBody =>
      'Ohrani se natanko tako, kot je napisano, da oznake drugih todo.txt '
      'aplikacij preživijo pot. Niman jih ne uporablja, rec: included: '
      'ponavljajoča se naloga še ne ponavlja.';
  @override
  String get todoHelpEditTitle => 'Urejanje zunaj Nimana';
  @override
  String get todoHelpEditBody =>
      'Vrstice, ki jih ne dotaknete, se ohranijo bajt za bajtom. Urejeno '
      'vrstico Niman prenapiše samo v svoji kanonski obliki, ostale delo '
      'datoteke ostanejo nedotaknjene.';

  // Task dialog (T-TD-06).
  @override
  String get todoAddTitle => 'Dodaj nalogo';
  @override
  String get todoEditTitle => 'Uredi nalogo';
  @override
  String get todoDescriptionHint => 'Opis';
  @override
  String get todoCancel => 'Prekliči';
  @override
  String get todoSave => 'Shrani';
  @override
  String get todoEditAction => 'Uredi';
  @override
  String get todoDeleteAction => 'Izbriši';
  @override
  String get todoSetDue => 'Nastavi rok';
  @override
  String get todoDueTomorrow => 'Jutri';
  @override
  String get todoDueNextWeek => 'Čez en teden';
  @override
  String get todoPickDate => 'Izberi datum…';
  @override
  String get todoQuickAddHint => 'Dodaj opravilo — +projekt @kontekst due:';

  // Task filters (T-TD-05).
  @override
  String get todoDueOverdue => 'Pozno';
  @override
  String get todoDueToday => 'Danes';
  @override
  String get todoDueNext7 => 'Prihodnjih 7 dni';
  @override
  String get todoDueNoDate => 'Brez datuma';
  @override
  String get todoSectionLater => 'Pozneje';
  @override
  String todoSectionPriority(String letter) => 'Prioriteta $letter';
  @override
  String get todoSectionNoPriority => 'Brez prioritete';
  @override
  String get todoClearFilters => 'Počisti';
  @override
  String todoFilteredCount(int shown, int total) => '$shown od $total';
  @override
  String todoFilterActive(int count) => 'Filtri · $count';
  @override
  String todoDoneOn(String date) => 'Končano $date';
  @override
  String get todoRowDue => 'Rok';
  @override
  String get todoRowDueToday => 'Rok danes';
  @override
  String get todoSortTooltip => 'Razvrsti';
  @override
  String get todoSortDue => 'Datum roka';
  @override
  String get todoSortPriority => 'Prioriteta';
  @override
  String get todoSortCreation => 'Datum nastanka';

  // Task dialog pickers (T-TD-06).
  @override
  String get todoNoPriorityShort => 'Ni';
  @override
  String get todoMorePriorities => 'Več …';
  @override
  String get todoPriorityTitle => 'Prioriteta';
  @override
  String get todoNoDueDate => 'Brez roka';
  @override
  String get todoNoReminder => 'Brez opomnika';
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
  String get todoReminderChannel => 'Opomniki nalog';
  @override
  String get todoReminderChannelDescription =>
      'Načrtovane obvestila za naloge s časom opomnika.';
  @override
  String get todoReminderBody => 'Opomnik naloge';
  @override
  String get todoReminderFallbackTitle => 'Opomnik naloge';
  @override
  String get todoReminderBlocked =>
      'Obvestila so izklopljena, zato opomniki ne bodo prikazani.';
  @override
  String get todoReminderBattery =>
      'Optimizacija baterije je vklopljena za Niman. Sistem lahko ustavi '
      'aplikacijo in izgubi čakajoče opomnike.';
  @override
  String get todoReminderInexact =>
      'Ta naprava ne podpira natančnih alarmov, zato opomnik lahko pride '
      'nekaj minut pozneje, ko je zaslon izklopljen.';
  @override
  String get reminderShowTokensTitle => 'Oznake v obvestilih opomnikov';
  @override
  String get reminderShowTokensSubtitle =>
      'V obvestilu ohrani +projekt, @kontekst in #oznako. Če je izklopljeno, '
      'samo besedilo naloge.';
  @override
  String get todoReminderFixAction => 'Odpri nastavitve';
  @override
  String get todoReminderDismissAction => 'Zavrni';
  @override
  String get todoReminderDue => 'Rok';

  // Actions and buttons shared by the dialogs (T-L10N-06).
  @override
  String get actionOk => 'OK';
  @override
  String get actionCancel => 'Prekliči';
  @override
  String get actionDownload => 'Prenesi';
  @override
  String get actionCreate => 'Ustvari';
  @override
  String get actionNew => 'Novo';
  @override
  String get actionSave => 'Shrani';
  @override
  String get actionClear => 'Počisti';
  @override
  String get actionChoose => 'Izberi';
  @override
  String get actionDelete => 'Izbriši';
  @override
  String get actionRename => 'Preimenuj';
  @override
  String get renameNameInvalid =>
      'Ime vsebuje znak, ki ga datotečni sistem zavrne.';
  @override
  String renameNameTaken(String name) => 'Ta mapa že vsebuje »$name«.';
  @override
  String get actionMove => 'Prenesi';
  @override
  String get actionDuplicate => 'Podvoji';
  @override
  String get saveAndClose => 'Shrani in zapri';
  @override
  String get closeUnsavedTitle => 'Neshrane spremembe';
  @override
  String closeUnsavedBody(List<String> names) {
    if (names.length == 1) {
      return '„${names.first}” ima neshrane spremembe. '
          'Shraniti pred zaprtjem?';
    }
    return '${names.length} opomb ima neshrane spremembe. '
        'Shraniti pred zaprtjem?';
  }

  @override
  String get closeSaveFailed => 'Shranjevanje ni uspelo; opomba ostane odprta.';
  @override
  String get actionRestore => 'Obnovi';
  @override
  String get actionEmpty => 'Prazni';

  // The shell: app bar, tabs and tree actions.
  @override
  String get hideSidebarTooltip => 'Skrij stranski panel';
  @override
  String get showSidebarTooltip => 'Prikaži stranski panel';
  @override
  String get windowMinimizeTooltip => 'Pomanjšaj';
  @override
  String get windowMaximizeTooltip => 'Povečaj';
  @override
  String get windowRestoreTooltip => 'Obnovi';
  @override
  String get windowCloseTooltip => 'Zapri';
  @override
  String get tabFiles => 'Zapiski';
  @override
  String get tabSearch => 'Iskanje';
  @override
  String get tabSettings => 'Nastavitve';
  @override
  String get quickNoteTitle => 'Hitra opomba';
  @override
  String get treeEmpty => 'Ni še opomb';
  @override
  String get railHidePlace => 'Skrij iz vrstice';
  @override
  String get emptyLibraryTitle => 'Tukaj še ni ničesar';
  @override
  String get emptyLibraryBody =>
      'Vsaka opomba je datoteka Markdown v mapi, ki ste jo izbrali.';
  @override
  String get emptyLibraryWrite => 'Napišite prvo opombo';
  @override
  String get emptyLibraryWriteHint => 'Poimenujte jo in začnite pisati';
  @override
  String get emptyLibraryImportFolderHint => 'Tudi trezor Obsidian';
  @override
  String get emptyLibraryImportNotion => 'Uvozi iz Notiona';
  @override
  String get emptyLibraryImportNotionHint => 'Iz izvožene datoteke';
  @override
  String get selectANote => 'Izberite opombo';
  @override
  String get showListTooltip => 'Prikaži seznam';
  @override
  String get editRawTooltip => 'Uredi neobdelano';

  @override
  String get sortLastModified => 'Zadnja sprememba';

  @override
  String get sortDateCreated => 'Datum ustvarjanja';

  @override
  String get sortSize => 'Velikost';

  @override
  String get sortAscending => 'Naraščajoče';

  @override
  String get sortDescending => 'Padajoče';
  @override
  String get viewList => 'Seznam';
  @override
  String get viewGrid => 'Mreža';
  @override
  String get viewGroup => 'Pogled';
  @override
  String get folderUpTooltip => 'Gor (Alt+Gor)';
  @override
  String get breadcrumbMoreTooltip => 'Več map';
  @override
  String get libraryCrumb => 'Knjižnica';
  @override
  String folderEmpty(String name) => 'V $name še ni ničesar';
  @override
  String get folderEmptyHint =>
      'Dotaknite se + za ustvarjanje zapiska ali mape.';
  @override
  String get newNoteTitle => 'Nova opomba';
  @override
  String get newItemTooltip => 'Novo';
  @override
  String get closeMenuTooltip => 'Zapri';
  @override
  String get shellActionFailed => 'Dejanja ni bilo mogoče dokončati';
  @override
  String get newFolderTitle => 'Nova mapa';
  @override
  String get newNoteSameFolder => 'Nov zapisek v isti mapi';
  @override
  String get newFromTemplateSameFolder => 'Nov iz predloge v isti mapi';
  @override
  String trashOriginalPath(String path) => 'bil je v $path';
  @override
  String get trashOriginalRoot => 'je bilo v korenu knji\u017enice';
  @override
  String trashItemCount(int count) =>
      count == 1 ? '1 element' : '$count elementov';
  @override
  String get newNoteHere => 'Nova opomba sem';
  @override
  String get newAudioNoteHere => 'Nova glasovna opomba sem';
  @override
  String get newSlidesHere => 'Nova predstavitev sem';
  @override
  String get newFlashcardsHere => 'Nove kartice sem';
  @override
  String get newFolderHere => 'Nova mapa sem';
  @override
  String get newListNoteTitle => 'Nova opomba s seznamom';
  @override
  String get newListNoteDefault => 'Moj seznam';
  @override
  String get setAsQuickNote => 'Nastavi kot hitro opombo';
  @override
  String get currentQuickNote => 'Trenutna hitra opomba';
  @override
  String pinnedSectionCount(int count) => 'Pripeto · $count';
  @override
  String get templateFolderTitle => 'Mapa predlog';
  @override
  String get newFromTemplateTitle => 'Novo iz predloge';
  @override
  String get newFromTemplateHere => 'Novo iz predloge sem';
  @override
  String get templateOpenFailed => 'Predloge ni bilo mogoče odpreti';
  @override
  String get templateFormTitle => 'Izpolni predlogo';
  @override
  String get templateFormBacklink => 'Povratna povezava';
  @override
  String get templateFormNoNote => 'Brez opombe';
  @override
  String get templateFormPickNote => 'Izberi opombo';

  // The template placeholder reference (T-TPL-08).
  @override
  String get templateHelpTitle => 'Mestni znaki predlog';
  @override
  String get templateHelpSubtitle =>
      'Datum, naslov in druge vrednosti za izpolnitev';
  @override
  String get quickNoteSubtitle => 'Zapis, ki ga odpre zavihek Hitri zapis';
  @override
  String get listFolderSubtitle => 'Novi seznami opravil';
  @override
  String get templateFolderSubtitle => 'Vir za „Novo iz predloge“';
  @override
  String get attachmentsFolderSubtitle => 'Slike in zvok, vstavljeni v zapis';
  @override
  String get templateHelpIntro =>
      'Predloga je navadna opomba s prazninami. Ustvarjanje opombe iz nje '
      'kopira besedilo in izpolni praznine.';
  @override
  String get templateHelpUnknown =>
      'Mestni znak, ki ga Niman ne pozna, ostane natanko tak, kot je '
      'napisan, da se vidi v opombi, ne da bi tiho raztrgal vrstico.';
  @override
  String get templateHelpValuesTitle => 'Vrednosti';
  @override
  String get templateHelpTitleBody => 'Ime, po katerem naj se opomba ustvari.';
  @override
  String get templateHelpDateBody =>
      'Danes in trenutni čas. Oba sprejemata obliko: {{date:DD.MM.YYYY}}.';
  @override
  String get templateHelpNowBody => 'Datum in čas skupaj.';
  @override
  String get templateHelpUuidBody =>
      'Nov identifikator, drugačnega za vsako uporabo.';
  @override
  String get templateHelpCounterBody =>
      'Število, ki se šteje po imenu, se ohrani med zagoni: prva opomba '
      'napiše 1, naslednja 2. Isto ime v opombi napiše isto številko; '
      'združite z |pad:3.';
  @override
  String get templateHelpCursorBody =>
      'Postavite kurzor tukaj ob ustvarjanju opombe; značka se ne zapiše. '
      'Prva značka zmaga, brez filtrov, samo nove opombe — in tipkovnica se '
      'odpre tudi, če je autofocus izklopljen.';
  @override
  String get templateHelpDatesTitle => 'Zapisovanje datuma';
  @override
  String get templateHelpDatesBody =>
      'Te označujejo dele datuma v obliki. Vse, kar ni, je doslovno, '
      'vključno z besedilom v enojnih navodajih. Imena mesecev in dni v '
      'tednu sledijo jezikom aplikacije.';
  @override
  String get templateHelpYear => 'leto: 2026, 26';
  @override
  String get templateHelpMonth => 'mesec: 03, 3, marec, mar';
  @override
  String get templateHelpDay => 'dan: 09, 9, ponedeljek, pon';
  @override
  String get templateHelpTime => 'ure, minute, sekunde';
  @override
  String get templateHelpWeek => 'ISO teden in četrtletje: 11, 11, 1';
  @override
  String get templateHelpFiltersTitle => 'Filtri';
  @override
  String get templateHelpFiltersBody =>
      'Za vrednostjo lahko sledijo filtri, ki se uporabljajo z leve na '
      'desno.';
  @override
  String get templateHelpCaseBody =>
      'Velike črke, male črke in prva črka vsake besede — beseda, napisana z '
      'veliko črko, se ne spremeni.';
  @override
  String get templateHelpSlugBody =>
      'Oblika povezave besedila, za ustvarjanje wiki povezave.';
  @override
  String get templateHelpPadBody =>
      'Odreži konce; dopolni z ničlami do željene širine; nadomestilo, ko je '
      'vrednost prazna.';
  @override
  String get templateHelpShiftBody =>
      'Pomaknite datum za dni, tedne, mesece ali leta — konference za en '
      'teden, dokument iz prejšnjega meseca.';
  @override
  String get templateHelpSnapBody =>
      'Prilepite datum na začetek ali konec tedna, meseca ali leta.';
  @override
  String get templateHelpAskTitle => 'Vprašamo vas za nekaj';
  @override
  String get templateHelpAskBody =>
      'Pred ustvarjanjem opombe se odpre obrazec, polja za vprašanje — in '
      'eno za povratno povezavo, če predloga zahteva. Isti znak dvakrat je '
      'vprašanje in njegov odgovor izpolni vse pojavitve — mapo in ime '
      'datoteke.';
  @override
  String get templateHelpAskFieldBody =>
      'Polje za vpis; besedilo po drugem vejici je začetek.';
  @override
  String get templateHelpChoiceBody =>
      'Izbira iz seznama, lošenega z vejicami.';
  @override
  String get templateHelpWhereTitle => 'Kam opomba pride';
  @override
  String get templateHelpWhereBody =>
      'To ni besedilo: so navodila, ki živijo v niman: bloku frontmatterja '
      'predloge. Blok se izvrši in izbriše, da se nikoli ne prikaže v '
      'opombi. Vrednost lahko vsebuje mestne znake.';
  @override
  String get templateHelpFolderBody =>
      'Mapa, v katero se opomba ustvari, se ustvari, če ne obstaja. Brez '
      'nje opomba pride tja, kjer ste bili.';
  @override
  String get templateHelpFilenameBody =>
      'Kako se opomba poimenuje. Predloga, ki to pove, ne vpraša za ime.';
  @override
  String get templateHelpAppendBody =>
      'Dodaj v opombo, če ta že obstaja, namesto ustvarjanja nove. Tako se '
      'mesečni sestanek postane ena datoteka.';
  @override
  String get templateHelpOpenBody =>
      'Kaj se zgodi, če opomba obstaja: urejevalnik (privzeto), predogled '
      'ali nič — opomba se arhivira in ostane, kjer ste bili.';
  @override
  String get templateHelpAroundTitle => 'Od kod prihaja';
  @override
  String get templateHelpParentBody =>
      'Opomba, ki jo izberete v obrazcu, ponujena na zaslonu; napišite '
      '[[{{parent}}]] kot povratno povezavo.';
  @override
  String get templateHelpFolderValueBody => 'Mapa, v katero opomba pride.';
  @override
  String get templateHelpProjectBody =>
      'Mapa projekta, v katerem nastane zapisek; zunaj projekta prazna.';
  @override
  String get templateHelpClipboardBody =>
      'Kaj je na odjeki in izbor v urejevalniku, ko je opomba začela od tam.';
  @override
  String get templateHelpIncludeTitle => 'Ponovna uporaba dela';
  @override
  String get templateHelpIncludeBody =>
      'Vstavite drugo predlogo, da deset predlog deli en kontrolni seznam. '
      'Iskanje se izvede najprej v mapi predlog, .md lahko manjka. Njena '
      'lastna vprašanja gredo v isti obrazec.';
  @override
  String get templateHelpExampleTitle => 'Vse na enem mestu';

  // What an {{include:…}} that could not be pasted leaves behind (T-TPL-06).
  @override
  String includeMissing(String path) => '⚠ predloga „$path” ne obstaja';
  @override
  String includeCycle(String path) => '⚠ „$path” se vstavi v samega sebe';
  @override
  String includeTooDeep(String path) => '⚠ „$path” je predgloboko vstavljeno';
  @override
  String get frontmatterTitle => 'Lastnosti';
  @override
  String get frontmatterPanelTitle => 'Plošča z lastnostmi';
  @override
  String get frontmatterPanelSubtitle =>
      'Prikaže lastnosti zapiska nad njim. Zaprta, dokler je ne '
      'odprete.';

  @override
  String get frontmatterPanelInSourceTitle =>
      'Plošča lastnosti v izvornem načinu';
  @override
  String get frontmatterPanelInSourceSubtitle =>
      'Prikaži jo tudi nad izvornim besedilom, kjer je blok '
      'frontmatter že viden.';

  @override
  String get convertHtmlOnPasteTitle => 'Pretvori HTML pri lepljenju';

  @override
  String get convertHtmlOnPasteSubtitle =>
      'Besedilo, kopirano s spletne strani, se prilepi kot Markdown. Ukaz'
      ' '
      '»Prilepi kot Markdown« nato prilepi navadno besedilo.';
  @override
  String get smartTypographyTitle => 'Pametna tipografija';
  @override
  String get smartTypographySubtitle =>
      'Med tipkanjem se ravni narekovaji spremenijo v tipografske '
      'glede na jezik zapiska, -- v enojni pomišljaj, --- v dolgi '
      'pomišljaj in ... v tri pike. Nikoli v kodi, formulah ali '
      'lastnostih.';
  @override
  String get frontmatterShowRaw => 'Surovi YAML';
  @override
  String get frontmatterShowFields => 'Polja';
  @override
  String get frontmatterAddField => 'Dodaj lastnost';
  @override
  String get frontmatterNewField => 'Nova lastnost';
  @override
  String get frontmatterEditField => 'Uredi lastnost';
  @override
  String get frontmatterKeyLabel => 'Ključ';
  @override
  String get frontmatterValueLabel => 'Vrednost';
  @override
  String get frontmatterTypeLabel => 'Vrsta';
  @override
  String get frontmatterListHint => 'Elemente ločite z vejicami';
  @override
  String get frontmatterRemoveField => 'Odstrani lastnost';
  @override
  String get frontmatterNoFields => 'Ni lastnosti';
  @override
  String get frontmatterKeyUnavailable =>
      'Ta lastnost že obstaja in je tu ni mogoče urejati.';
  @override
  String get frontmatterTypeText => 'besedilo';
  @override
  String get frontmatterTypeNumber => 'število';
  @override
  String get frontmatterTypeDate => 'datum';
  @override
  String get frontmatterTypeBoolean => 'logična vrednost';
  @override
  String get frontmatterTypeList => 'seznam';
  @override
  String frontmatterInvalid(String reason) =>
      'Frontmatterja ni bilo mogoče prebrati: $reason';
  @override
  String templateFrontmatterInvalid(String template, String reason) =>
      'Frontmatterja predloge „$template” ni bilo mogoče prebrati, zato mapa '
      'in ime datoteke nista storila ničesar: $reason';
  @override
  String get templatePickerTitle => 'Izbira predlog';
  @override
  String templatePickerEmpty(String folder) =>
      'Ni še predlog. Vstavite opombo v $folder/ in bo.';

  // Tree actions.
  @override
  String get actionPin => 'Pripni';
  @override
  String get actionUnpin => 'Odpni';
  @override
  String get pinToWidget => 'Pripni v widget na domačem zaslonu';
  @override
  String get pinnedForWidget =>
      'Pripeto: zdaj namesti widget Zapis na domači zaslon';
  @override
  String get pinWidgetUnavailable =>
      'Widgeti domačega zaslona so na voljo na Androidu';

  @override
  String get widgetOffTodo => 'Naloge so v tej knjižnici izklopljene';
  @override
  String get widgetOffStudy => 'Učenje je v tej knjižnici izklopljeno';
  @override
  String get widgetOffWidgets =>
      'Widgeti domačega zaslona so v tej knjižnici izklopljeni';
  @override
  String get widgetOpenFeatures => 'Odpri funkcije';

  // Handing a note's file to the OS (issue #76).
  @override
  String get openInFileManager => 'Pokaži v upravitelju datotek';
  @override
  String get openInDefaultApp => 'Odpri s privzeto aplikacijo';
  @override
  String get newTab => 'Nov zavihek';
  @override
  String get launcherRecent => 'Nedavni zapiski';
  @override
  String get openNotesTooltip => 'Odprti zapiski';
  @override
  String get closeTabTooltip => 'Zapri';
  @override
  String get openInNewTab => 'Odpri v novem zavihku';
  @override
  String get splitRight => 'Razdeli desno';
  @override
  String get splitDown => 'Razdeli navzdol';
  @override
  String get moveToOtherPane => 'Premakni v drugo podokno';
  @override
  String get openBeside => 'Odpri ob strani';
  @override
  String get actionOpen => 'Odpri';
  @override
  String get revealInTree => 'Pokaži v drevesu';
  @override
  String get closeAllNotes => 'Zapri vse';
  @override
  String get tabCloseOthers => 'Zapri druge';
  @override
  String get tabCloseToRight => 'Zapri na desni';
  @override
  String get copyPathAction => 'Kopiraj pot';
  @override
  String get copyAsWikilinkAction => 'Kopiraj kot wiki povezavo';
  @override
  String get sidePanelTooltip => 'Pokaži ali skrij stransko ploščo';
  @override
  String get historyAllVersions => 'Vse različice';
  @override
  String get commandPaletteTitle => 'Paleta ukazov';
  @override
  String get goToNoteTitle => 'Pojdi na zapisek';
  @override
  String get paletteGroupNote => 'Zapisek';
  @override
  String get paletteGroupEditor => 'Urejevalnik';
  @override
  String get paletteGroupView => 'Pogled';
  @override
  String get paletteGroupLibrary => 'Knjižnica';
  @override
  String get paletteGroupGoTo => 'Pojdi na';
  @override
  String get appMenuTooltip => 'Meni';
  @override
  String get appMenuHelp => 'Pomoč';
  @override
  String get macMenuWindow => 'Okno';
  @override
  String get paletteGroupJournal => 'Dnevnik';
  @override
  String get journalToday => 'Današnji vnos';
  @override
  String get journalPrevious => 'Prejšnji vnos';
  @override
  String get journalNext => 'Naslednji vnos';
  @override
  String get commandNeedJournalEntry => 'Zahteva odprt vnos dnevnika';
  @override
  String journalCreateAsk(String day) => 'Za $day še ni vnosa. Ga ustvarim?';
  @override
  String journalTemplateMissing(String path) =>
      'Predloge dnevnika $path ni bilo mogoče prebrati: vnos je bil ustvarjen '
      'brez nje.';
  @override
  String get journalIntro =>
      'Ena opomba na dan, ustvarjena iz predloge, ko ta dan prvič odprete. Te '
      'nastavitve potujejo s knjižnico.';
  @override
  String get journalFolderTitle => 'Mapa dnevnika';
  @override
  String get journalFolderSubtitle => 'Kam gredo vnosi';
  @override
  String get journalEntryNameTitle => 'Ime vnosa';
  @override
  String get journalEntryNameSubtitle =>
      'YYYY, MM ali M, DD ali D za datum; / ustvari mapo; besedilo v '
      "'narekovajih' ostane, kakršno je";
  @override
  String journalEntryNamePreview(String path) => 'Današnji vnos: $path';
  @override
  String get journalEntryNameInvalid =>
      'Potrebuje YYYY, mesec (MM ali M) in dan (DD ali D) ter nič, česar ime '
      'datoteke ne sme vsebovati';
  @override
  String get journalTemplateTitle => 'Predloga';
  @override
  String get journalTemplateSubtitle => 'S čim se začne nov vnos';
  @override
  String get journalTemplateNone => 'Brez: naslov z datumom';
  @override
  String get journalDayStartTitle => 'Nov dan se začne ob';
  @override
  String get journalDayStartSubtitle =>
      'Pozno pokonci? Ob 04:00 noč še spada k prejšnjemu dnevu';
  @override
  String get journalRecent => 'Nedavni';
  @override
  String journalStreak(int days) => 'Niz v dneh: $days';
  @override
  String get journalOnThisDay => 'Na ta dan';
  @override
  String get journalWeeklyReview => 'Tedenski pregled';
  @override
  String get journalTasksDone => 'Opravljene naloge';
  @override
  String get journalWeekEmpty => 'Ta teden nič';
  @override
  String get journalNoEntry => 'Za ta dan ni vnosa';
  @override
  String get journalOpenEntry => 'Odpri';
  @override
  String get journalNewEntry => 'Nov vnos v dnevnik';
  @override
  String get journalShowCalendar => 'Pokaži koledar';
  @override
  String get journalFabToday => 'Današnji vnos v dnevnik';
  @override
  String get journalEvents => 'Dogodki';
  @override
  String get journalDayEntry => 'Vnos dneva';
  @override
  String get journalDayTasks => 'Naloge dneva';
  @override
  String journalWeek(int week) => 'Teden $week';
  @override
  String journalDueOn(String day) => 'Rok $day';
  @override
  String get commandsTitle => 'Ukazi';
  @override
  String get commandsIntro =>
      'Paleta ukazov ponuja le ukaze, ki jih je mogoče zagnati tam, kjer ste. '
      'Tu so vsi in kdaj se kateri prikaže.';
  @override
  String get commandsKeysNote =>
      'Tu se nič ne spreminja. Tipke so tiste, nastavljene v razdelku '
      '»Bližnjice«, in sledijo vsaki spremembi tam.';
  @override
  String get commandsOpenShortcuts => 'Spremeni tipke v razdelku »Bližnjice«';
  @override
  String get commandsChangeKeyTooltip => 'Spremeni v razdelku »Bližnjice«';
  @override
  String get commandsSubtitle => 'Kaj lahko zažene paleta ukazov, in kdaj';
  @override
  String get keyboardShortcutsSubtitle => 'Spremeni tipke vsakega ukaza';
  @override
  String get commandNeedNone => 'Vedno na voljo';
  @override
  String get commandNeedOpenNote => 'Potrebuje odprt zapisek';
  @override
  String get commandNeedTextNote => 'Potrebuje odprt besedilni zapisek';
  @override
  String get commandNeedProseNote => 'Potrebuje prozni zapisek';
  @override
  String get commandNeedWideWindow => 'Samo v širokem oknu';
  @override
  String get commandNeedDesktop => 'Samo na namizju';
  @override
  String get commandNeedNotInZen => 'Ne v načinu Zen';
  @override
  String get commandNeedZenRoom => 'Namizje, z zapiskom odprtim v zavihku';
  @override
  String get commandNeedPreview =>
      'Z vklopljenim predogledom, pri besedilnem zapisku';
  @override
  String get commandNeedTwoEditors => 'Z obema vklopljenima urejevalnikoma';
  @override
  String get searchBoxLabel => 'Išči ali zaženi';
  @override
  String get searchCloseTooltip => 'Zapri iskanje';
  @override
  String get paletteAll => 'Vse';
  @override
  String get paletteShowAllBeside => 'Pokaži vse rezultate ob strani';
  @override
  String get paletteShowAll => 'Pokaži vse rezultate';
  @override
  String paletteNewNote(String text) => 'Nova opomba »$text«';
  @override
  String get paletteFilterFooter => 'tab filtrira';
  @override
  String get paletteHint => 'Išči zapiske, naloge in ukaze';
  @override
  String get paletteNoResults => 'Ni zadetkov';
  @override
  String get paletteCommands => 'Ukazi';
  @override
  String get paletteNotes => 'Zapiski';
  @override
  String get paletteFooter => '↑↓ za premik · ↵ za uporabo · esc za zapiranje';
  @override
  String get paletteFooterTouch =>
      'Tapnite za uporabo · bucika ga drži na vrhu';
  @override
  String get palettePinned => 'Pripeto';
  @override
  String get palettePin => 'Pripni';
  @override
  String get paletteUnpin => 'Odpni';
  @override
  String get palettePinFooter => 'alt+P pripne';
  @override
  String get spellCheckScanning => 'Preverjanje zapiska…';
  @override
  String get spellCheckAgain => 'Preveri znova';
  @override
  String spellCheckCapped(int count) =>
      'Prikazanih je prvih $count: popravite nekaj, nato znova preverite za '
      'ostale';
  @override
  String get dropHint =>
      'Spustite datoteke Markdown, da jih odprete, ali mapo, da jo uvozite';
  @override
  String get dropNothing =>
      'Namizje pri tem spustu ni predalo nobene datoteke.';
  @override
  String get importFolderAction => 'Uvozi';
  @override
  String get notionImportTitle => 'Uvozi izvoz Notion';
  @override
  String get notionImportFailed => 'Izvoz iz Notiona ni bilo mogoče uvoziti';
  @override
  String get icsImportTitle => 'Uvozi dogodke iz datoteke .ics';
  @override
  String get icsExportTitle => 'Izvozi dogodke v datoteko .ics';
  @override
  String icsImported(int count) => 'Uvoženi dogodki: $count';
  @override
  String icsDuplicates(int count) => 'Že v koledarju: $count';
  @override
  String icsExpanded(int events, int lines) =>
      'Ponavljajoči se dogodki, zapisani dan za dnem: $events, kot $lines '
      'dogodkov';
  @override
  String icsUnsupported(int count) =>
      'Ponavljajoči se dogodki samo prvi dan: $count';
  @override
  String icsSkipped(int count) => 'Izpuščeno: $count';
  @override
  String get icsImportFailed => 'Te datoteke ni bilo mogoče uvoziti';
  @override
  String icsExported(int count) => 'Izvoženi dogodki: $count';
  @override
  String get icsExportAll => 'Vsi dogodki';
  @override
  String get icsExportRange => 'Izberi obdobje…';
  @override
  String get icsExportQuestion => 'Katere dogodke želite izvoziti?';
  @override
  String dropRejected(String names) =>
      'Tu se odpirajo le datoteke Markdown, knjige EPUB in mape: $names';
  @override
  String importFolderTitle(String name) => 'Uvozim »$name«?';
  @override
  String importFolderBody(int count) =>
      'Njene datoteke Markdown ($count) se kopirajo v novo mapo knjižnice. '
      'Spuščena mapa ostane nespremenjena.';
  @override
  String importFolderDone(String folder) => 'Uvoženo v $folder';
  @override
  String importFolderEmpty(String name) => 'V $name ni datotek Markdown';
  @override
  String get importFolderSettingsTitle => 'Uvozi mapo';
  @override
  String importFolderBodyPages(int notes, int pages) =>
      'Njene datoteke Markdown ($notes) se kopirajo, spletne strani ($pages) '
      'pa pretvorijo v zapiske, v novo mapo knjižnice. Izvirna mapa ostane '
      'nespremenjena.';
  @override
  String get importFolderTooLarge => 'Ta mapa je prevelika za uvoz';
  @override
  String get importFolderFailed => 'Mape ni bilo mogoče uvoziti';
  @override
  String get importFolderReading => 'Branje mape…';
  @override
  String importFolderSkipped(String folder, int count) =>
      'Uvoženo v $folder (izpuščene datoteke: $count)';
  @override
  String get epubConvertCommand => 'Pretvori EPUB v Markdown…';
  @override
  String get epubConvertSettingsTitle => 'Pretvori EPUB v Markdown';
  @override
  String get epubConvertReading => 'Branje knjige…';
  @override
  String get convertPerChapter => 'En zapisek na poglavje';
  @override
  String convertPerChapterDetail(int notes, int folders) =>
      'Zapiski: $notes · mape: $folders';
  @override
  String get convertOneNote => 'En zapisek';
  @override
  String get convertOneNoteDetail => 'Vsa knjiga v enem zapisku';
  @override
  String get convertInto => 'V';
  @override
  String get convertTargetNote => 'Markdown opomba';
  @override
  String get convertStart => 'Pretvori';
  @override
  String convertProgress(int done, int total) => 'Zapisovanje $done od $total';
  @override
  String convertDone(String made, int notes, int pictures) =>
      'Pretvorjeno v $made (zapiski: $notes, slike: $pictures)';
  @override
  String get epubConvertProtected =>
      'Ta knjiga je zaščitena (DRM): njenega besedila ni mogoče pretvoriti';
  @override
  String epubConvertNotABook(String name) => '»$name« ni berljiv EPUB';
  @override
  String get epubConvertTooLarge => 'Ta knjiga je prevelika za pretvorbo';
  @override
  String get addBookToLibrary => 'Dodaj v knjižnico';
  @override
  String addBookFailed(String name) =>
      '$name ni bilo mogoče dodati v knjižnico';
  @override
  String get convertChapterName => 'Poglavje {n}';
  @override
  String get convertOpening => 'Uvodne strani';
  @override
  String get convertContents => 'Kazalo';
  @override
  String get epubConvertPickTitle => 'Izberite EPUB za pretvorbo';
  @override
  String get htmlConvertCommand => 'Pretvori HTML v Markdown…';
  @override
  String get htmlConvertSettingsTitle => 'Pretvori datoteko HTML v Markdown';
  @override
  String get htmlConvertPickTitle => 'Izberite datoteko HTML za pretvorbo';
  @override
  String get htmlConvertReading => 'Branje strani…';
  @override
  String htmlConvertMany(int count) => 'Datoteke HTML: $count';
  @override
  String htmlConvertUnreadable(String name) =>
      '»$name« ni bilo mogoče prebrati';
  @override
  String get htmlConvertTooLarge => 'Ta stran je prevelika za pretvorbo';
  @override
  String get htmlConvertCharset => 'Kodiranje besedila te strani ni podprto';
  @override
  String get htmlDropTitle => 'Kaj storiti s spuščeno datoteko HTML?';
  @override
  String get htmlDropConvertDetail =>
      'Naredi zapisek iz strani, skupaj s slikami';
  @override
  String get htmlDropAttach => 'Priloži';
  @override
  String get htmlDropAttachDetail =>
      'Ohrani datoteko pri odprtem zapisku, kakršna je';
  @override
  String get htmlDropBoth => 'Priloži in pretvori';
  @override
  String get htmlDropBothDetail =>
      'Ohrani datoteko pri odprtem zapisku in naredi zapisek iz strani';
  @override
  String get htmlDropNeedsNote =>
      'Za prilaganje mora biti v knjižnici odprt zapisek';
  @override
  String get openFileTitle => 'Odpri datoteko';
  @override
  String get outsideFileNote =>
      'Zunaj knjižnice: shrani se, kjer je, brez kazala, brez zgodovine, '
      'povezave se ne sledijo';
  @override
  String get typewriterOn => 'Vklopi način pisalnega stroja';
  @override
  String get typewriterOff => 'Izklopi način pisalnega stroja';
  @override
  String get typewriterTitle => 'Način pisalnega stroja';
  @override
  String get formatNoteTitle => 'Pospravi Markdown';
  @override
  String get formatNoteDone => 'Zapisek je bil pospravljen.';
  @override
  String get exportTitle => 'Izvozi';

  // Where an export goes: outside the app or into the library.
  @override
  String get exportDestinationOutside => 'Zunaj aplikacije';
  @override
  String get exportDestinationOutsideDetail =>
      'Shranjeno, kamor izberete, s sistemskim pogovornim oknom';
  @override
  String get exportDestinationLibrary => 'V knjižnico';
  @override
  String get exportDestinationLibraryDetail => 'Zapisano v mapo te knjižnice';
  @override
  String exportDestinationWhat(String format, String name) =>
      'Izvozi »$name« kot $format';

  // Settings: export (#1285).
  @override
  String get settingsSectionExport => 'Izvoz';
  @override
  String get pdfPaperTitle => 'Papir PDF';
  @override
  String get pdfPaperSubtitle =>
      'List, na katerega se natisne izvoženi PDF, za vse knjižnice';
  @override
  String get exportFormatMarkdown => 'Markdown';
  @override
  String get exportFormatHtml => 'HTML';
  @override
  String exportDone(String place) => 'Izvoženo v $place';
  @override
  String exportFailed(Object error) => 'Izvoz ni uspel: $error';
  @override
  String get exportSelectionName => 'Izbor';
  @override
  String get exportLibraryTitle => 'Izvozi knjižnico…';
  @override
  String get exportNoteTitle => 'Izvozi opombo…';
  @override
  String get exportNoteOpenOne => 'Odprite opombo, da jo izvozite';
  @override
  String get exportFormatPdf => 'PDF';

  @override
  String get exportFormatEpub => 'EPUB';

  @override
  String get exportEpubNoMetadataTitle => 'Knjiga brez metapodatkov';
  @override
  String get exportEpubNoIndex =>
      'Ta mapa nima v korenu datoteke index.md. Knjiga bo nosila ime '
      'mape in ne bo imela avtorja, naslovnice ali zbirke.';
  @override
  String get exportEpubNoFrontmatter =>
      'index.md nima frontmatterja. Knjiga bo nosila ime mape in ne bo '
      'imela avtorja, naslovnice ali zbirke.';
  @override
  String get exportAnyway => 'Vseeno izvozi';
  @override
  String get exportPdfPicture =>
      'PDF je slika strani; za izbirno besedilo namestite brskalnik.';

  @override
  String exportPdfEngineFailed(Object reason) =>
      'Pogon PDF je spodletel ($reason): zapisek je bil narisan kot '
      'slika.';

  @override
  String get exportPdfNoEngineTitle => 'PDF kot slika';

  @override
  String get exportPdfNoEngine =>
      'Na tem računalniku ni bilo najdenega brskalnika. Zapis se '
      'nariše kot slika strani: besedila ni mogoče izbrati ali '
      'iskati, dolg zapis pa traja dlje.';
  @override
  String get lintFixAll => 'Popravi vse';
  @override
  String get lintTooLong => 'Ta zapisek je predolg za preverjanje tukaj.';
  @override
  String get formatNoteAlreadyTidy => 'Zapisek je bil že pospravljen.';
  @override
  String get lintRulesTitle => 'Pravila Markdowna';
  @override
  String get lintRulesSubtitle =>
      'Kaj urejanje uredi: prazne vrstice na seznamih, potrditvena polja, '
      'presledki za oznako in bloki kode.';
  @override
  String get lintRulesReset => 'Ponastavi na privzeto';
  @override
  String lintRulesValue(int on, int all) =>
      on >= all ? 'Vsa $all' : '$on od $all';
  @override
  String get lintRuleTightLists => 'Tesni seznami';
  @override
  String get lintRuleTaskMarker => 'Potrditvena polja';
  @override
  String get lintRuleListSpacing => 'Presledki seznama';
  @override
  String get lintRuleClosingFence => 'Zaprtje bloka kode';
  @override
  String get lintRuleFenceLanguage => 'Jezik bloka kode';
  @override
  String get lintRuleJoinWrappedItems => 'Združi prelomljene elemente seznama';
  @override
  String get lintRuleJoinParagraphLines => 'Združi prelomljene odstavke';
  @override
  String get lintRuleSplitParagraphLines => 'Razdeli vrstice v odstavke';
  @override
  String get lintRuleHardBreaksAsParagraphs =>
      'Pretvori prisilne prelome vrstic v odstavke';
  @override
  String get tidyOnCloseTitle => 'Pospravi Markdown ob zaprtju';
  @override
  String get tidyOnCloseSubtitle =>
      'Ko zaprete zapisek, ki ste ga urejali, se njegov Markdown pospravi '
      'kot z ukazom „Pospravi Markdown“. Zapiski, večji od 4 MB, ostanejo '
      'takšni, kot so.';
  @override
  String get typewriterSubtitle =>
      'Vrstica, ki jo pišete, ostane na sredini urejevalnika';
  @override
  String get zenMode => 'Način zen';
  @override
  String get zoomIn => 'Povečaj';
  @override
  String get zoomOut => 'Pomanjšaj';
  @override
  String get zoomReset => 'Ponastavi povečavo';
  @override
  String get zenModeEnter => 'Vstopi v način zen';
  @override
  String get zenModeLeave => 'Zapusti način zen';
  @override
  String get keySpace => 'Preslednica';
  @override
  String get keyEnter => 'Enter';
  @override
  String get keyTab => 'Tab';
  @override
  String get keyEscape => 'Esc';
  @override
  String get keyBackspace => 'Vračalka';
  @override
  String get keyDelete => 'Delete';
  @override
  String get keyArrowUp => 'Gor';
  @override
  String get keyArrowDown => 'Dol';
  @override
  String get keyArrowLeft => 'Levo';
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
  String get shortcutNone => 'Brez bližnjice';
  @override
  String get shortcutRestoreDefaults => 'Obnovi privzete';
  @override
  String get shortcutRestoreDefaultsConfirm =>
      'Vrniti vse bližnjice, kot jih prinaša Niman?';
  @override
  String get shortcutRevert => 'Nazaj na privzeto';
  @override
  String get shortcutClear => 'Odstrani bližnjico';
  @override
  String get shortcutCapturePrompt =>
      'Pritisnite tipke. Zajameta se tudi Esc in Tab: izhod je Prekliči.';
  @override
  String get shortcutCaptureNeedsModifier =>
      'Dodajte Ctrl, Alt ali Meta: tipka sama je za tipkanje.';
  @override
  String get shortcutMove => 'Premakni';
  @override
  String get shortcutUseAnyway => 'Vseeno uporabi';
  @override
  String get shortcutUndo => 'Razveljavi';
  @override
  String get shortcutRedo => 'Uveljavi';
  @override
  String shortcutCaptureTitle(String command) => 'Tipke za $command';
  @override
  String shortcutConflict(String keys, String other) =>
      '$keys že pripada ukazu $other. Jo premaknem sem? $other bo ostal brez '
      'bližnjice.';
  @override
  String shortcutTakesEditorKey(String keys, String what) =>
      '$keys je v besedilnih poljih in urejevalniku tudi $what. Tam jo bo '
      'prevzel vaš ukaz.';
  @override
  String shortcutCursorTakesEditorKey(String keys, String what) =>
      '$keys je v besedilnih poljih in urejevalniku tudi $what. Tam jo bo '
      'prevzela ta tipka kazalca.';
  @override
  String get openFileMissing => 'Datoteke te opombe ni na disku';
  @override
  String get openFileFailed => 'Te opombe ni bilo mogoče odpreti zunaj Nimana';
  @override
  String get attachmentUnreadable => 'Te datoteke ni bilo mogoče prikazati.';
  @override
  String get attachmentMissing => 'Te datoteke ni na disku.';
  @override
  String get attachmentOpenFailed =>
      'Te datoteke ni bilo mogoče odpreti zunaj Nimana.';
  @override
  String get pictureEditAction => 'Zasukaj in obreži';
  @override
  String get pictureRotateLeft => 'Zasukaj levo';
  @override
  String get pictureRotateRight => 'Zasukaj desno';
  @override
  String get pictureSaveCopy => 'Shrani kot kopijo';
  @override
  String get pictureReplace => 'Zamenjaj izvirnik';
  @override
  String pictureSaved(String name) => 'Shranjeno kot $name';
  @override
  String get pictureReplaced => 'Zamenjano. Stara slika je v košu.';
  @override
  String get pictureEditFailed => 'Slike ni bilo mogoče shraniti.';
  @override
  String get copyPlaceLink => 'Kopiraj povezavo do tega mesta';
  @override
  String get placeLinkCopied => 'Povezava kopirana';
  @override
  String pdfPageLabel(String name, int page) => '$name, str. $page';
  @override
  String get annotationsFolderTitle => 'Mapa z opombami';
  @override
  String get annotationsFolderSubtitle =>
      'Zapiski, ki označujejo PDF ali knjigo';
  @override
  String get captureFolderTitle => 'Mapa za spletne izrezke';
  @override
  String get captureFolderSubtitle =>
      'Spletne strani in citati, shranjeni kot nove opombe';

  // Settings: export folder (#1286).
  @override
  String get exportOpensInTitle => 'Mapa za izvoz';
  @override
  String get exportOpensInSubtitle =>
      'Kje se odpre okno za shranjevanje izvoza';
  @override
  String get exportOpensInSystem => 'Kjer ga odpre sistem';
  @override
  String get exportOpensInLibrary => 'Mapa te knjižnice';
  @override
  String get annotationNoteSuffix => 'Opomba';
  @override
  String get annotateAction => 'Dodaj opombo';
  @override
  String get annotationCommentHint => 'Vaš komentar';
  @override
  String get annotationSaved => 'Opomba shranjena';
  @override
  String get annotationOpenNote => 'Odpri zapisek';
  @override
  String get annotationFailed => 'Opombe ni bilo mogoče shraniti';

  @override
  String get bookmarks => 'Zaznamki';

  @override
  String get bookmark => 'Zaznamek';

  @override
  String get bookmarkAdd => 'Dodaj zaznamek tukaj';

  @override
  String get bookmarkRemove => 'Odstrani zaznamek';

  @override
  String get bookmarkRemoved => 'Zaznamek je odstranjen';

  @override
  String get bookmarkFailed => 'Zaznamka ni bilo mogoče shraniti';

  @override
  String get bookmarkNeedsLibrary =>
      'Dodajte v knjižnico, da boste lahko hranili zaznamke.';

  // Reading in incognito.
  @override
  String get incognitoRead => 'Beri v načinu brez beleženja';

  @override
  String get incognitoStop => 'Izklopi način brez beleženja';

  @override
  String get incognitoOn => 'Brez beleženja: mesto branja se ne shranjuje';

  @override
  String get incognitoTurnOff => 'Izklopi';

  @override
  String get incognitoAsk =>
      'Se želite vrniti na shranjeno mesto ali nadaljevati od tukaj? Z '
      'nadaljevanjem to postane shranjeno mesto.';

  @override
  String get incognitoGoBack => 'Nazaj na shranjeno mesto';

  @override
  String get incognitoGoOn => 'Nadaljuj od tukaj';

  @override
  String get bookmarksFilter => 'Filtriraj zaznamke';

  @override
  String get bookmarksEmpty =>
      'Zaznamkov še ni. Gumb za zaznamek shrani mesto, ki ga berete.';

  @override
  String get bookmarkRename => 'Preimenuj zaznamek';

  @override
  String get movedToTrash => 'Preneseno v koš';
  @override
  String get movedMessage => 'Premaknjeno';
  @override
  String treeMarkedCount(int count) => 'Izbrano: $count';
  @override
  String get holidaysTitle => 'Prazniki';
  @override
  String get holidaysShownTitle => 'Praznični okraski';
  @override
  String get holidaysShownSubtitle =>
      'Risba na domači strani ob praznikih, nikoli v opombah';
  @override
  String get holidaysMotionTitle => 'Animacija';
  @override
  String get holidaysMotionSubtitle => 'Enkrat na dan, manj kot tri sekunde';
  @override
  String get holidaysDaysTitle => 'Dnevi';
  @override
  String get holidaysDaysSubtitle =>
      'Na začetku tisti za tvoj jezik, izbiraj enega po enega';
  @override
  String holidaysDaysValue(int on, int all) => '$on od $all';
  @override
  String get holidaysForEveryone => 'Za vse';
  @override
  String get holidaysForLanguage => 'Za tvoj jezik';
  @override
  String get holidaysOthers => 'Drugi';
  @override
  String holidayName(Holiday holiday) => switch (holiday) {
    Holiday.newYear => 'Novo leto',
    Holiday.valentine => 'Valentinovo',
    Holiday.easter => 'Velika noč',
    Holiday.bookDay => 'Svetovni dan knjige',
    Holiday.halloween => 'Noč čarovnic',
    Holiday.christmas => 'Božič',
    Holiday.epiphany => 'Sveti trije kralji',
    Holiday.lunarNewYear => 'Lunino novo leto',
    Holiday.carnival => 'Pust',
    Holiday.firstMarch => 'Prvi marec (Mărțișor)',
    Holiday.midsummer => 'Kresna noč',
    Holiday.diwali => 'Divali',
    Holiday.saintNicholas => 'Miklavž',
  };
  @override
  String get treeBoxesTitle => 'Potrditvena polja vedno vidna';
  @override
  String get treeBoxesSubtitle =>
      'Potrditveno polje na koncu vsake vrstice seznama datotek jo označi s '
      'klikom; odprtje zapiska ohrani oznake. Samo v računalniku.';
  @override
  String get selectRowAction => 'Izberi';
  @override
  String get selectAllInFolderAction => 'Izberi vse datoteke v mapi';
  @override
  String get deselectInFolderAction => 'Počisti izbor datotek v mapi';
  @override
  String get selectionCloseTooltip => 'Počisti celoten izbor';
  @override
  String get deletedMessage => 'Izbrisano';
  @override
  String deleteForeverConfirm(String name) => '$name se trajno izbriše';

  @override
  String deleteNotesToo(int count) => 'Izbriši tudi povezane zapiske ($count)';

  @override
  String get deleteFileOnly => 'Izbriši samo datoteko';
  @override
  String get chooseDestination => 'Izberi cilj';
  @override
  String get libraryRoot => 'Koren knjižnice';
  @override
  String moveTitle(String name) => 'Prenesi $name';
  @override
  String headingLevelLabel(int level) => 'Naslov stopnje $level';

  // Quick note tab and picker.
  @override
  String get quickNoteEmpty =>
      'Ni še hitre opombe. Izberite obstoječo opombo ali ustvarite novo — '
      'hitra opomba se odpre tukaj.';
  @override
  String get quickNoteChooseAction => 'Izberi opombo …';
  @override
  String get quickNoteCreateAction => 'Ustvari novo opombo …';
  @override
  String get quickNoteNewTitle => 'Nova hitra opomba';
  @override
  String get quickNotePickerTitle => 'Izbira hitre opombe';

  // Folder picker (T-TK-07).
  @override
  String get folderPickerNewFolder => 'Nova mapa';
  @override
  String get folderPickerEmpty => 'Ni še map';
  @override
  String get folderPickerFilter => 'Filtriraj mape';
  @override
  String get listFolderTitle => 'Mapa seznamov';
  @override
  String get attachmentsFolderTitle => 'Mapa prilog';

  // Trash (M1).
  @override
  String get trashEmpty => 'Koš je prazen';
  @override
  String get trashFilterHint => 'Filtriraj po imenu';
  @override
  String get trashNoMatches => 'Ni zadetkov';
  @override
  String get trashEmptyAction => 'Prazni koš';
  @override
  String get trashEmptyConfirm =>
      'To trajno izbriše vse, kar je v košu, vključno z elementi, ki jih '
      'Niman ni tja dal.';
  @override
  String trashDeleteConfirm(String name) =>
      '$name se trajno izbriše (brez obnove)';
  @override
  String get trashDeletePermanently => 'Trajno izbriši';
  @override
  String get trashActionFailed =>
      'Opombe ni bilo mogoče obnoviti ali izbrisati';
  @override
  String get trashEmptyFailed => 'Koša ni bilo mogoče izprazniti';

  // The open/create library screen.
  @override
  String get openLibraryIntro => 'Odpri mapo Markdown opomb kot knjižnico';
  @override
  String get openLibraryExisting => 'Odpri obstoječo';
  @override
  String get openLibraryCreate => 'Ustvari novo';
  @override
  String get openLibraryCreateTitle => 'Ustvari novo knjižnico';
  @override
  String get openLibraryFolderName => 'Ime mape';
  @override
  String get openLibraryChooseFolder => 'Izberi mapo knjižnice';
  @override
  String get openLibraryNoneInDocuments => 'Tu še ni knjižnice: ustvarite jo.';
  @override
  String get openLibraryChooseParent =>
      'Izberi mapo, v katero se knjižnica ustvari';
  @override
  String get openLibraryUnsupported =>
      'Ta mapa ni podprta. Izberite mapo iz shrambe naprave.';
  @override
  String get indexingTitle => 'Indeksiranje…';
  @override
  String get indexingPartial =>
      'Indeksiranje še poteka: rezultati so lahko nepopolni.';
  @override
  String indexingCount(int done, int total) => '$done / $total opomb';

  // The known-library list on the home screen (T-ML-05, T-ML-07).
  @override
  String get knownLibrariesTitle => 'Vaše knjižnice';
  @override
  String get libraryUnreachable => 'Nedosegljiva';
  @override
  String get libraryOpenedToday => 'Odprta danes';
  @override
  String get libraryOpenedYesterday => 'Odprta včeraj';
  @override
  String libraryOpenedDaysAgo(int days) => 'Odprta pred $days dnevi';
  @override
  String libraryOpenedOn(DateTime when) {
    final d = when.day.toString().padLeft(2, '0');
    final m = when.month.toString().padLeft(2, '0');
    return 'Odprta ${when.year}-$m-$d';
  }

  @override
  String get libraryOpenNow => 'Odprta zdaj';
  @override
  String get switchLibraryTitle => 'Preklopi knjižnico';
  @override
  String get libraryForget => 'Pozabi';
  @override
  String libraryForgetTitle(String name) => 'Pozabiti na „$name”?';
  @override
  String get libraryForgetExplained =>
      'Iz tega seznama izgine. Mapa, opombe in nastavitve knjižnice ostanejo '
      'nedotaknjene in ponovno odpiranje vrne na mesto.';

  @override
  String get libraryForgetOpenExplained =>
      'Ta knjižnica je zdaj odprta: najprej se zapre, nato izgine s '
      'seznama. Mapa, opombe in nastavitve knjižnice v njej ostanejo '
      'nedotaknjene, ponovno odpiranje pa jo vrne nazaj.';

  // Android storage access.
  @override
  String get storageAccessAction => 'Dovoli dostop do datotek';
  @override
  String get storageAccessNeeded =>
      'Niman ne more brati vaših opomb brez „Dostop do vseh datotek”. '
      'Omogočite ga za odpiranje knjižnice.';
  @override
  String get storageAccessExplained =>
      'Niman bere vaše opombe kot navadne datoteke, zato Android mora dati '
      'dostop do vseh datotek. Nič se ne pošilja in bere se samo mapa '
      'izbrane knjižnice.';
  @override
  String folderAccessDenied(Object error) =>
      'Sistem ni dovolil dostopa do mape: $error';
  @override
  String folderPickFailed(Object error) => 'Izbira mape ni uspela: $error';

  // Settings screen rows and messages.
  @override
  String get libraryPathTitle => 'Pot do knjižnice';
  @override
  String get reindexTitle => 'Ponovno indeksiraj zdaj';
  @override
  String get reindexDone => 'Ponovno indeksiranje dokončano';
  @override
  String get reindexFailed => 'Knjižnice ni bilo mogoče znova prebrati';
  @override
  String get closeLibraryTitle => 'Zapri knjižnico';
  @override
  String get exportLogTitle => 'Izvozi razhroščevalni dnevnik';
  @override
  String get exportLogSubtitle =>
      'Shranite zabeležene dogodke v datoteko, ki jo izberete';
  @override
  String get exportLogEmpty => 'Medpomnilnik dnevnika je prazen';
  @override
  String get quickNoteUnset => 'Nenastavljeno';
  @override
  String exportLogDone(Object target) => 'Dnevnik izvožen v $target';
  @override
  String exportLogFailed(Object error) => 'Izvoz ni uspel: $error';

  // Replace results (T-M3-10).
  @override
  String replaceNoMatch(String term) =>
      'Ni natančnega zadetka celih besed za „$term”';
  @override
  String replaceDone(int occurrences, String term, int notes) =>
      'Zamenjano $occurrences pojavitve „$term” v $notes opombah';
  @override
  String replaceSkipped(int skipped) => ' ($skipped odprtih opomb preskočeno)';
  @override
  String replacePreviewEmpty(String term, String? only) =>
      'Ni natančnega zadetka celih besed za „$term”'
      '${only == null ? '' : ' ni bilo najdeno v $only'}';
  @override
  String get replaceScopeWholeLibrary => 'celotna knjižnica';
  @override
  String replaceScopeNote(String note) => 'v $note';
  @override
  String replaceScopeNotes(int count) =>
      count % 100 == 1 ? 'v $count opombi' : 'v $count opombah';
  @override
  String replaceWriteFailed(int count) => count % 100 == 1
      ? ' ($count opombe ni bilo mogoče zapisati)'
      : ' ($count opomb ni bilo mogoče zapisati)';

  // About (issue #80).
  @override
  String get versionTitle => 'Versija';
  @override
  String get changelogTitle => 'Dnevnik sprememb';
  @override
  String get changelogEmpty => 'Vnosi dnevnika niso na voljo';
  @override
  String get changelogProjectsNotice =>
      'Projekti so v intenzivnem razvoju: njihovo delovanje se lahko v '
      'prihodnjih posodobitvah še spremeni.';

  @override
  String changelogWhatsNew(String version) => 'Novo v verziji $version';

  // Note history (issues #13, #55, #67).
  @override
  String get noteHistoryTitle => 'Zgodovina';
  @override
  String get noteMenuTooltip => 'Dejanja opombe';
  @override
  String get historyCurrentVersion => 'Trenutna različica';
  @override
  String get historyCurrentSubtitle => 'Opomba, kakršna je zdaj';
  @override
  String get historyToday => 'Danes';
  @override
  String get historyYesterday => 'Včeraj';
  @override
  String get historyReasonSession => 'pred urejanjem';
  @override
  String get historyReasonInterval => 'med urejanjem';
  @override
  String get historyReasonRestore => 'pred obnovitvijo';
  @override
  String get historyReasonSync => 'pred sinhronizacijo';
  @override
  String get historyReasonReplace => 'pred zamenjavo';
  @override
  String get historyReasonExternal => 'spremenjeno zunaj Nimana';
  @override
  String get historyReasonUnknown => 'najdena';
  @override
  String get historySyncBase => 'osnova sinhronizacije';
  @override
  String get historyEmpty =>
      'Še ni različic. Niman eno shrani, ko začnete urejati opombo, nato '
      'pa največ eno na nekaj minut, medtem ko pišete.';
  @override
  String historyKept(int kept, int limit) =>
      'Shranjene različice: $kept od $limit';
  @override
  String get historyBaseKept =>
      'Osnova sinhronizacije se ohrani tudi prek omejitve.';
  @override
  String get historyOff =>
      'Zgodovina je za to knjižnico izklopljena '
      '(Nastavitve, Koš in kronologija).';
  @override
  String get historyKeepAction => 'Ohrani to različico…';
  @override
  String get historyKeepTitle => 'Ohrani različico kot';
  @override
  String historyKeptDone(String name) => 'Ohranjeno kot "$name"';
  @override
  String get historyReasonKept => 'ohranjeno ročno';
  @override
  String get historyKeptRelease => 'Ne ohranjaj več';
  @override
  String get historyCompareTooltip => 'Primerjaj dve različici';
  @override
  String get historyCompareAction => 'Primerjaj';
  @override
  String get historyComparePick => 'Izberite dve različici za primerjavo';
  @override
  String get historyCompareVersionsSubtitle =>
      'Kaj se je spremenilo od starejše do novejše različice';
  @override
  String get historyLoadFailed => 'Zgodovine ni bilo mogoče prebrati';
  @override
  String get historyCompareSubtitle => 'V primerjavi s trenutno različico';
  @override
  String get historyTabChanges => 'Spremembe';
  @override
  String get historyTabVersion => 'Različica';
  @override
  String get historyNoChanges => 'Enako besedilo kot trenutna različica.';
  @override
  String get historyRestoreAction => 'Obnovi to različico';
  @override
  String historyRestoreConfirmTitle(String when) =>
      'Želite obnoviti različico, shranjeno $when?';
  @override
  String get historyRestoreConfirmBody =>
      'Trenutno besedilo se najprej shrani v zgodovino, zato se lahko '
      'vedno vrnete.';
  @override
  String get historyRestoreConfirm => 'Obnovi';
  @override
  String historyRestored(String when) =>
      'Obnovljena različica, shranjena $when';
  @override
  String get historyRestoreFailed => 'Različice ni bilo mogoče obnoviti';
  @override
  String get actionUndo => 'Razveljavi';
  @override
  String diffLineRange(int start, int end) => 'Vrstice $start–$end';
  @override
  String diffLineSingle(int line) => 'Vrstica $line';
  @override
  String diffUnchanged(int count) => switch (count % 100) {
    1 => '$count nespremenjena vrstica',
    2 => '$count nespremenjeni vrstici',
    3 || 4 => '$count nespremenjene vrstice',
    _ => '$count nespremenjenih vrstic',
  };
  @override
  String get historyTakeHunk => 'Obnovi tukaj';
  @override
  String historyRestoreSelectedAction(int count) =>
      count == 1 ? 'Obnovi 1 spremembo' : 'Obnovi $count sprememb';
  @override
  String get historyRestoreSelectedConfirmBody =>
      'Izbrane spremembe se vrnejo k besedilu te različice. Zapisek v trenutni '
      'obliki se najprej ohrani kot različica, zato lahko to razveljaviš.';
  @override
  String get historyNoteChangedReloaded =>
      'Zapisek se je spremenil, medtem ko si bil tukaj — primerjava je '
      'osvežena.';
  @override
  String get historyVersionsTitle => 'Število shranjenih različic';
  @override
  String get historyVersionsSubtitle => 'Za vsak zapisek';
  @override
  String historyVersionsValue(int count) => count == 0 ? 'Brez' : '$count';
  @override
  String get historyIntervalTitle => 'Nova različica največ vsakih';
  @override
  String get historyIntervalSubtitle =>
      'Med pisanjem; ob začetku urejanja opombe se ena vedno shrani';
  @override
  String get historyIntervalOff => 'Nobena različica se ne hrani';
  @override
  String historyIntervalValue(int minutes) => '$minutes min';
  @override
  String get settingsSectionTranscription => 'Prepis';
  @override
  String get transcriptionModelTitle => 'Model';
  @override
  String get transcriptionModelNone => 'Brez';
  @override
  String get transcriptionLanguageTitle => 'Jezik';
  @override
  String get transcriptionLanguageSubtitle =>
      'Jezik, ki se govori v vaših posnetkih. Izbira jezika je natančnejša od '
      'samodejnega zaznavanja.';
  @override
  String transcriptionLanguageApp(String language) =>
      'Kot aplikacija ($language)';
  @override
  String get transcriptionLanguageDetect => 'Zaznaj samodejno';
  @override
  String get transcriptionModelsTitle => 'Modeli za prepis';
  @override
  String transcriptionModelsUsed(String size) => 'Zasedeno: $size';
  @override
  String get transcriptionModelsInstalled => 'Preneseni';
  @override
  String get transcriptionModelsDownloading => 'Prenašanje';
  @override
  String get transcriptionModelsAvailable => 'Na voljo';
  @override
  String get transcriptionModelsFooter =>
      'Modeli ostanejo v shrambi aplikacije v tej napravi. Ne kopirajo se v '
      'knjižnico in se ne sinhronizirajo.';
  @override
  String get transcriptionModelDefault => 'Privzeto';
  @override
  String get transcriptionModelSlow => 'Počasen';
  @override
  String get transcriptionModelHintTiny => 'Najhitrejši, najmanj natančen';
  @override
  String get transcriptionModelHintBase =>
      'Dobro razmerje med hitrostjo in natančnostjo';
  @override
  String get transcriptionModelHintSmall =>
      'Natančnejši, približno 3× počasnejši';
  @override
  String get transcriptionModelHintMedium =>
      'Zelo natančen, počasen na telefonu';
  @override
  String get transcriptionModelHintLarge =>
      'Najnatančnejši, potrebuje veliko pomnilnika';
  @override
  String transcriptionModelDeleteTitle(String model) =>
      'Želite izbrisati model $model?';
  @override
  String transcriptionModelDeleteBody(String size) =>
      'Sprostilo se bo $size. Model lahko pozneje znova prenesete.';
  @override
  String get downloadFailed =>
      'Prenos ni uspel. Preverite povezavo in poskusite znova.';
  @override
  String get actionRetry => 'Poskusi znova';
  @override
  String get decimalSeparator => ',';
  @override
  String get downloadRetrying => 'Povezava je prekinjena, ponovni poskus…';
  @override
  String downloadPaused(String progress) => 'Začasno ustavljeno pri $progress';
  @override
  String get actionResume => 'Nadaljuj';
  @override
  String get audioTranscribe => 'Prepiši';
  @override
  String get audioTrim => 'Obreži';
  @override
  String get audioTrimWavOnly => 'Obrezati je mogoče samo posnetke WAV';
  @override
  String get audioTrimFailed => 'Posnetka ni bilo mogoče obrezati.';
  @override
  String get audioTrimReplaced => 'Zamenjano. Stari posnetek je v košu.';
  @override
  String get audioTranscriptNote => 'Shrani prepis kot zapisek';
  @override
  String audioTranscriptNoteExists(String name) =>
      '$name že obstaja. Zamenjam?';
  @override
  String get audioTranscriptNoteFailed => 'Zapiska ni bilo mogoče shraniti.';
  @override
  String get audioTranscribeUnsupported => 'V tej napravi samo posnetki WAV';
  @override
  String get transcriptionQueued => 'V čakalni vrsti';
  @override
  String get transcriptionPreparing => 'Pripravljanje zvoka…';
  @override
  String transcriptionRunning(int percent) => 'Prepisovanje… $percent %';
  @override
  String transcriptionWaitingForModel(String model, int percent) =>
      'Prenašanje modela $model · $percent %';
  @override
  String get transcriptionSaved => 'Prepis je dodan v opis';
  @override
  String get transcriptionNoSpeech => 'V tem posnetku ni bil prepoznan govor';
  @override
  String get transcriptionFailed => 'Prepis ni uspel';
  @override
  String get transcriptionPickModelTitle => 'Izberite model';
  @override
  String get transcriptionPickModelBody =>
      'Prepis poteka v tej napravi in posnetek se nikoli ne pošlje. Model se '
      'prenese samo enkrat.';
  @override
  String get transcriptionPickModelAction => 'Prenesi in prepiši';
  @override
  String get transcriptionModelRecommended => 'Priporočeno';
  @override
  String get transcriptionExistingTitle => 'Ta posnetek že ima opis';
  @override
  String get transcriptionExistingBody =>
      'Ga želite zamenjati s prepisom ali prepis dodati pod njim?';
  @override
  String get transcriptionAppend => 'Dodaj pod';
  @override
  String get transcriptionReplace => 'Zamenjaj';
  @override
  String get settingsSectionSync => 'Sinhronizacija';
  @override
  String get syncNotConfigured => 'Za to knjižnico ni nastavljena';
  @override
  String get syncNeverSynced => 'Še ni sinhronizirana';
  @override
  String syncLastSynced(String when) => 'Sinhronizirana $when';
  @override
  String get syncRunning => 'Sinhronizacija poteka…';
  @override
  String syncScreenSubtitle(String library) => 'Knjižnica $library';
  @override
  String get syncUrlLabel => 'Naslov mape';
  @override
  String get syncUrlRequired => 'Vnesite naslov strežnika';
  @override
  String get syncUrlHint =>
      'Mapa mora obstajati. Naslov kopirajte tako, kot ga '
      'prikazuje strežnik.';
  @override
  String get syncBackendWebdav => 'Strežnik WebDAV';
  @override
  String get syncBackendFolder => 'Lokalna mapa';
  @override
  String get syncFolderLabel => 'Mapa';
  @override
  String get syncFolderChoose => 'Izberi mapo…';
  @override
  String get syncFolderHint =>
      'Mapa na tej napravi, ki jo sinhronizirano ohranja drugo orodje — '
      'Syncthing, Dropbox, OneDrive, Google Drive. Knjižnica se z njo '
      'sinhronizira kot s strežnikom.';
  @override
  String get syncFolderRequired => 'Najprej izberite mapo';
  @override
  String get syncHttpWarning =>
      'Nešifrirana povezava: v redu prek VPN ali v lokalnem '
      'omrežju.';
  @override
  String get syncUserLabel => 'Uporabnik';
  @override
  String get syncUserHint =>
      'Pustite prazno, če strežnik ne zahteva poverilnic.';
  @override
  String get syncPasswordLabel => 'Geslo';
  @override
  String get syncPasswordHint =>
      'Shranjeno v shrambi ključev te naprave, nikoli v '
      'datotekah knjižnice.';
  @override
  String get syncPasswordKeepHint =>
      'Pustite prazno, da ohranite shranjeno geslo.';
  @override
  String get syncShowPassword => 'Prikaži geslo';
  @override
  String get syncHidePassword => 'Skrij geslo';
  @override
  String get syncTestAction => 'Preizkusi povezavo';
  @override
  String get syncTesting => 'Preizkušanje…';
  @override
  String get syncRetargetWarning =>
      'Z drugim naslovom ali uporabnikom se naslednja '
      'sinhronizacija začne znova kot prva.';
  @override
  String get syncTestOk => 'Povezava deluje';
  @override
  String get syncModeFull => 'Polni način';
  @override
  String get syncModeCompatible => 'Združljivi način';
  @override
  String syncTestOkSubtitle(String mode, int ms) => '$mode · $ms ms';
  @override
  String get syncCapBasic => 'Branje, pisanje in brisanje';
  @override
  String get syncCapEtags => 'Prstni odtisi datotek (ETag)';
  @override
  String get syncCapNoEtags => 'Brez prstnih odtisov datotek (ETag)';
  @override
  String get syncCapNoEtagsDetail =>
      'Primerja velikost in datum; ob dvomu znova prenese';
  @override
  String get syncCapGuarded => 'Zaščiteni zapisi';
  @override
  String get syncCapUnguarded => 'Nezaščiteni zapisi';
  @override
  String get syncCapUnguardedDetail =>
      'Tik pred pisanjem preveri datoteko na strežniku';
  @override
  String get syncCapMove => 'Preimenuje brez ponovnega nalaganja';
  @override
  String get syncCapNoMove => 'Brez preimenovanja na strežniku';
  @override
  String get syncCapNoMoveDetail =>
      'Preimenovanje postane brisanje in novo nalaganje';
  @override
  String get syncCompatibleNote =>
      'V združljivem načinu sinhronizacija deluje enako, le z '
      'nekaj več zahtevami.';
  @override
  String get syncTestInvalidUrl => 'Neveljaven naslov';
  @override
  String get syncTestInvalidUrlHint =>
      'Vnesite naslov http:// ali https:// brez uporabnika in '
      'gesla.';
  @override
  String get syncTestOffline => 'Strežnik ni dosegljiv';
  @override
  String get syncTestOfflineHint =>
      'Je VPN vklopljen? Naslov 10.x ali 192.168.x deluje le iz '
      'istega omrežja.';
  @override
  String get syncTestAuth => 'Strežnik je zavrnil uporabnika ali geslo';
  @override
  String get syncTestAuthHint => 'Preverite ju in preizkusite znova.';
  @override
  String get syncTestNotFound => 'Mapa ne obstaja';
  @override
  String get syncTestNotFoundHint =>
      'Ustvarite jo na strežniku ali popravite naslov.';
  @override
  String get syncTestUnsupported => 'To ni mapa WebDAV';
  @override
  String get syncTestUnsupportedHint =>
      'Strežnik odgovarja, vendar ne kot WebDAV.';
  @override
  String get syncTestFailed => 'Preizkus ni uspel';
  @override
  String get syncSaveFailed =>
      'Nastavitve niso bile shranjene: gesla tukaj ni bilo mogoče shraniti.';
  @override
  String get syncTestCertificate => 'Certifikatu ni za zaupati';
  @override
  String get syncTestCertificateHint =>
      'Certifikata ni mogoče preveriti. Zaupajte mu le, če se njegov prstni '
      'odtis ujema s tistim, ki ga prikazuje strežnik.';
  @override
  String get syncCertTrustTitle => 'Zaupati temu certifikatu?';
  @override
  String syncCertTrustBody(String host, String fingerprint) =>
      'Certifikata za $host ni mogoče preveriti.\n\nPrstni odtis '
      'SHA-256:\n$fingerprint\n\nZaupajte mu le, če je to certifikat, ki '
      'ga pričakujete. Niman za ta cilj sprejme samo ta certifikat in '
      'nobenega drugega.';
  @override
  String get syncCertTrustAction => 'Zaupaj temu certifikatu';
  @override
  String get syncCertTrustedTitle => 'Certifikatu se zaupa';
  @override
  String syncCertTrustedSubtitle(String fingerprint) => 'SHA-256 $fingerprint';
  @override
  String get syncCertForgetTitle => 'Pozabiti ta certifikat?';
  @override
  String get syncCertForgetBody =>
      'Ta cilj se znova preveri proti shrambi certifikatov naprave in '
      'samopodpisani certifikat bo treba potrditi še enkrat. Nič drugega se ne '
      'spremeni.';
  @override
  String get syncCertForgetAction => 'Pozabi';
  @override
  String get syncNowAction => 'Sinhroniziraj zdaj';
  @override
  String get syncSectionServer => 'Strežnik';
  @override
  String get syncServerRow => 'Naslov, uporabnik in geslo';
  @override
  String get syncRetestTitle => 'Znova preizkusi strežnik';
  @override
  String syncProbedAgo(String when) => 'Zadnji preizkus $when';
  @override
  String get syncDisconnectTitle => 'Odklopi to knjižnico';
  @override
  String get syncDisconnectSubtitle => 'Datoteke ostanejo tu in na strežniku';
  @override
  String get syncDisconnectConfirmTitle => 'Želite odklopiti sinhronizacijo?';
  @override
  String get syncDisconnectConfirmBody =>
      'Ta knjižnica se na tej napravi preneha sinhronizirati. '
      'Nobena datoteka se ne izbriše, ne tu ne na strežniku. Če '
      'jo znova povežete, se prva sinhronizacija začne od '
      'začetka.';
  @override
  String get syncDisconnectConfirm => 'Odklopi';
  @override
  String get syncFirstTitle => 'Prva sinhronizacija';
  @override
  String get syncFirstIntro => 'Knjižnica, primerjana z mapo na strežniku:';
  @override
  String get syncFirstUpload => 'Za nalaganje';
  @override
  String get syncFirstDownload => 'Za prenos';
  @override
  String get syncFirstBoth => 'Na obeh straneh';
  @override
  String get syncFirstBothHint =>
      'Enake: brez prenosa. Različne: za razrešitev';
  @override
  String get syncFirstNoDelete =>
      'Prva sinhronizacija ne izbriše ničesar, ne tu ne na '
      'strežniku.';
  @override
  String get syncStartAction => 'Začni';
  @override
  String syncMassTrashTitle(int count) => count % 100 == 1
      ? 'Premakniti $count datoteko v koš?'
      : count % 100 == 2
      ? 'Premakniti $count datoteki v koš?'
      : count % 100 == 3 || count % 100 == 4
      ? 'Premakniti $count datoteke v koš?'
      : 'Premakniti $count datotek v koš?';
  @override
  String syncMassTrashBody(int count, int total) =>
      'Na strežniku manjka $count od $total sinhroniziranih '
      'datotek. To navadno pomeni napačen naslov, nepriklopljen '
      'disk NAS ali pomotoma izpraznjeno mapo.';
  @override
  String get syncMassTrashHint =>
      'Če ste jih res izbrisali na drugi napravi, potrdite: tu '
      'se premaknejo v koš.';
  @override
  String get syncMassTrashConfirm => 'Premakni v koš';
  @override
  String syncMassDeleteTitle(int count) => count % 100 == 1
      ? 'Izbrisati $count datoteko s strežnika?'
      : count % 100 == 2
      ? 'Izbrisati $count datoteki s strežnika?'
      : count % 100 == 3 || count % 100 == 4
      ? 'Izbrisati $count datoteke s strežnika?'
      : 'Izbrisati $count datotek s strežnika?';
  @override
  String syncMassDeleteBody(int count, int total) =>
      'Tu manjka $count od $total sinhroniziranih datotek. Če '
      'jih niste izbrisali vi, prekličite in preverite mapo '
      'knjižnice.';
  @override
  String get syncMassDeleteConfirm => 'Izbriši s strežnika';
  @override
  String get syncStageConnecting => 'Povezovanje s strežnikom…';
  @override
  String get syncStageComparing => 'Primerjanje s strežnikom…';
  @override
  String syncStageApplying(int done, int total) =>
      'Sinhronizacija · $done od $total';
  @override
  String get syncStatusWarnings => 'Sinhronizirana z opozorili';
  @override
  String syncConflictsHeader(int count) =>
      'Spremenjeno tu in na strežniku · $count';
  @override
  String get syncConflictHint => 'Nobena različica ni bila spremenjena';
  @override
  String get syncResolveAction => 'Razreši';
  @override
  String syncFailuresHeader(int count) => 'Ni sinhronizirano · $count';
  @override
  String get syncFailuresHint => 'Nov poskus ob naslednji sinhronizaciji';
  @override
  String get syncAbortAuth => 'Strežnik je zavrnil geslo';
  @override
  String get syncAbortMissingPassword => 'Ni shranjenega gesla';
  @override
  String get syncAbortOffline => 'Strežnik ni dosegljiv';
  @override
  String get syncAbortRemoteMissing => 'Mape na strežniku ni več';
  @override
  String get syncAbortUnsupported => 'Strežnik ne deluje več kot WebDAV';
  @override
  String get syncAbortFailed => 'Sinhronizacija ni uspela';
  @override
  String get syncAbortNotConfirmed => 'Sinhronizacija preklicana';
  @override
  String get syncAbortNothingTouched =>
      'Nobena datoteka ni bila spremenjena. Vaše spremembe '
      'ostanejo tu do naslednje uspešne sinhronizacije.';
  @override
  String syncLastSuccess(String when) => 'Zadnja uspešna sinhronizacija $when';
  @override
  String get syncNoSuccessYet => 'Še ni bilo uspešne sinhronizacije';
  @override
  String get syncUpdatePasswordAction => 'Posodobi geslo';
  @override
  String get syncRetryAction => 'Poskusi znova';
  @override
  String get syncOpenSettingsAction => 'Nastavitve';
  @override
  String syncTrashedSnack(int count) => count % 100 == 1
      ? 'Sinhronizirano · $count datoteka, izbrisana drugje, je v '
            'košu'
      : count % 100 == 2
      ? 'Sinhronizirano · $count datoteki, izbrisani drugje, sta v '
            'košu'
      : count % 100 == 3 || count % 100 == 4
      ? 'Sinhronizirano · $count datoteke, izbrisane drugje, so v '
            'košu'
      : 'Sinhronizirano · $count datotek, izbrisanih drugje, je v '
            'košu';
  @override
  String syncConflictsSnack(int count) => count % 100 == 1
      ? 'Sinhronizirano · $count konflikt za razrešitev'
      : count % 100 == 2
      ? 'Sinhronizirano · $count konflikta za razrešitev'
      : count % 100 == 3 || count % 100 == 4
      ? 'Sinhronizirano · $count konflikti za razrešitev'
      : 'Sinhronizirano · $count konfliktov za razrešitev';
  @override
  String get syncShowAction => 'Prikaži';
  @override
  String get syncConflictTitle => 'Razreši konflikt';
  @override
  String get syncConflictBinary =>
      'To ni besedilna datoteka: izberite, katero kopijo želite '
      'obdržati.';
  @override
  String get syncConflictKeepNote =>
      'Kopija, ki je ne obdržite, ostane v zgodovini opombe.';
  @override
  String get syncKeepLocal => 'Obdrži različico te naprave';
  @override
  String get syncKeepRemote => 'Obdrži različico strežnika';
  @override
  String get syncConflictLoadFailed => 'Obeh različic ni bilo mogoče prebrati';
  @override
  String get syncResolveFailed => 'Konflikta ni bilo mogoče razrešiti';
  @override
  String get syncResolved => 'Konflikt razrešen';
  @override
  String get syncConflictMoved =>
      'Ena od različic se je medtem spremenila: spor je bil znova prebran, '
      'izberite znova.';
  @override
  String get syncSectionWhen => 'Kdaj sinhronizirati';
  @override
  String get syncAutoTitle => 'Samodejno';
  @override
  String get syncAutoSubtitle => 'Po urejanju, ob odprtju in v presledkih';
  @override
  String get syncIntervalTitle => 'Preveri strežnik vsakih';
  @override
  String get syncIntervalSubtitle => 'Samo dokler je aplikacija odprta';
  @override
  String get syncIntervalDialogBody =>
      'Da vidite spremembe z drugih naprav, dokler je aplikacija odprta. Pri '
      '„Nikoli” samo po urejanju in ob odprtju.';
  @override
  String syncIntervalMinutes(int count) => switch (count % 100) {
    1 => '$count minuta',
    2 => '$count minuti',
    3 || 4 => '$count minute',
    _ => '$count minut',
  };
  @override
  String get syncIntervalNever => 'Nikoli';
  @override
  String get syncWifiOnlyTitle => 'Samo Wi-Fi';
  @override
  String get syncWifiOnlySubtitle =>
      'Pri mobilnih podatkih sinhronizirajte samo ročno';
  @override
  String syncPendingChanges(int count) => switch (count % 100) {
    1 => '$count sprememba čaka',
    2 => '$count spremembi čakata',
    3 || 4 => '$count spremembe čakajo',
    _ => '$count sprememb čaka',
  };
  @override
  String syncRetryIn(String wait) => 'nov poskus čez $wait';
  @override
  String syncWaitSeconds(int seconds) => '$seconds s';
  @override
  String syncWaitMinutes(int minutes) => '$minutes min';
  @override
  String get syncWaitingForWifi => 'Čakanje na Wi-Fi';
  @override
  String get syncWaitingForNetwork => 'Čakanje na povezavo';
  @override
  String get syncMobileDataHint =>
      '„Sinhroniziraj zdaj” kljub temu porabi mobilne podatke.';
  @override
  String get syncQueueKeptHint =>
      'Spremembe ostanejo tukaj, tudi če zaprete aplikacijo, in odidejo same, '
      'ko strežnik odgovori.';
  @override
  String get syncAutoPaused => 'Samodejna sinhronizacija je zaustavljena';
  @override
  String get syncPausedAuthHint =>
      'Nadaljuje se, ko posodobite geslo ali sinhronizirate ročno.';
  @override
  String get syncPausedServerHint =>
      'Nadaljuje se, ko popravite naslov ali sinhronizirate ročno.';
  @override
  String get syncPausedConfirmHint =>
      '„Sinhroniziraj zdaj” pokaže, kaj bi bilo odstranjeno, in prej vpraša.';
  @override
  String get syncNeedsConfirmation => 'Čaka na vašo potrditev';
  @override
  String get syncMergeIntro =>
      'Spremembe, ki se ne prekrivajo, so že združene; kjer se prekrivajo, '
      'izberite, kaj obdržati.';
  @override
  String get syncMergeClean =>
      'Različici se združita sami: nič se ne prekriva.';
  @override
  String get syncMergeNoBase =>
      'Ni skupne različice za združevanje: povsod, kjer se kopiji '
      'razlikujeta, izberete vi.';
  @override
  String syncMergeOverlap(int index, int total) =>
      'Prekrivanje $index od $total';
  @override
  String get syncMergeFromLocal => 'S te naprave';
  @override
  String get syncMergeFromRemote => 'S strežnika';
  @override
  String get syncMergeRemovedLines => 'Odstranjene vrstice';
  @override
  String get syncMergeAbsentLines => 'Ni v tej kopiji';
  @override
  String get syncMergeKeepLocal => 'Moje';
  @override
  String get syncMergeKeepRemote => 'Strežnikove';
  @override
  String get syncMergeKeepBoth => 'Obe';
  @override
  String get syncMergeSave => 'Shrani združitev';
  @override
  String get syncMergeKeepWhole => 'Ali obdržite eno celo kopijo';

  // The welcome deck and the guided tour (#308).

  @override
  String get welcomeSkip => 'Preskoči';
  @override
  String get welcomeNext => 'Naprej';
  @override
  String get welcomeBack => 'Nazaj';
  @override
  String get welcomeStart => 'Začni pisati';
  @override
  String get welcomeClose => 'Zapri';
  @override
  String get welcomeNotesTitle => 'Tvoje opombe so datoteke';
  @override
  String get welcomeNotesBody =>
      'Ena opomba je ena datoteka .md v mapah, ki jih izbereš. Brez '
      'računa in brez našega formata: tvoje ostanejo tudi brez Nimana in '
      'se sinhronizirajo s tvojim strežnikom.';
  @override
  String get welcomeModesTitle => 'Piši, kakor ti ustreza';
  @override
  String get welcomeModesBody =>
      'Glej opombo oblikovano že med pisanjem ali piši njen Markdown. Z '
      '[[ povežeš drugo opombo; formule in diagrami se narišejo sami.';
  @override
  String get welcomeKindsTitle => 'Opomba je lahko kaj več';
  @override
  String get welcomeKindsBody =>
      'Nakupovalni seznam, tabla, kup kartic, predstavitev. Spremeni se '
      'le pogled: datoteka ostane opomba.';
  @override
  String get welcomeWorkTitle => 'Loti se nečesa velikega';
  @override
  String get welcomeWorkBody =>
      'Projekt drži skupaj roman, tečaj, zaključno delo ali programsko '
      'opremo. Na tabli razporediš opombe in slike ter jih povežeš s '
      'puščicami.';
  @override
  String get welcomeReadTitle => 'Beri in se uči';
  @override
  String get welcomeReadBody =>
      'PDF-ji, knjige in stripi se odprejo tam, kjer je bilo branje '
      'prekinjeno. Kar označiš, gre v opombo in lahko postane kartice za '
      'ponavljanje.';
  @override
  String get welcomeDaysTitle => 'Imej pregled nad dnevi';
  @override
  String get welcomeDaysBody =>
      'Naloge z roki in opomniki, ena opomba na dan v dnevniku, dogodki '
      'v koledarju. Domov zbere, kar potrebuješ danes.';
  @override
  String get welcomeQuestionTitle => 'Si že kdaj pisal Markdown?';
  @override
  String get welcomeQuestionNote =>
      'To določi le, kako se aplikacija zažene. Vsak urejevalnik '
      'lahko kadar koli vklopiš ali izklopiš v Nastavitve → '
      'Urejevalnik.';
  @override
  String get welcomeAnswerNone => 'Nikoli';
  @override
  String get welcomeAnswerNoneHint =>
      'Živi urejevalnik, vir Markdown pa se ne ponudi, dokler ga ne '
      'vklopiš.';
  @override
  String get welcomeAnswerSome => 'Malo';
  @override
  String get welcomeAnswerSomeHint =>
      'Živi urejevalnik odpira opombe; vir Markdown je eno stikalo '
      'stran.';
  @override
  String get welcomeAnswerFluent => 'Ves čas';
  @override
  String get welcomeAnswerFluentHint => 'Vir Markdown, kot pride aplikacija.';
  @override
  String get welcomeTourOffer => 'Pokaži mi aplikacijo';
  @override
  String get welcomeTourOfferNote =>
      'Ogled se začne, ko je tvoja prva knjižnica odprta, in pokaže '
      'na prave kontrolnike.';
  @override
  String get welcomeDeckCommand => 'Kaj zna Niman';
  @override
  String get welcomeTourCommand => 'Na ogled';
  @override
  String get tourDone => 'Končano';
  @override
  String get tourOfferTitle => 'Naj te popeljem?';
  @override
  String get tourOfferBody =>
      'Nekaj korakov skozi aplikacijo, s kazanjem na prave '
      'kontrolnike. Ustaviš se lahko pri katerem koli koraku in ga '
      'pozneje nadaljuješ iz palete ukazov.';
  @override
  String get tourOfferYes => 'Pokaži mi';
  @override
  String get tourOfferNo => 'Ne zdaj';
  @override
  String get tourTreeTitle => 'Tvoja knjižnica';
  @override
  String get tourTreeBody =>
      'To je mapa, ki si jo izbral, mapa za mapo. Vse, kar narediš '
      'z datoteko zunaj Nimana, se pojavi tu v trenutku, ko prispe.';
  @override
  String get tourCreateTitle => 'Ustvari opombo';
  @override
  String get tourCreateBody =>
      'Zapiski, seznami, glasovne opombe, predloge, mape in hitra opomba '
      'se vsi začnejo tu.';
  @override
  String get tourNoteTitle => 'Ena opomba naenkrat';
  @override
  String get tourNoteBody =>
      'Opomba na zaslonu; tiste, ki si jih odprl, ostanejo v '
      'zavihkih zgoraj, in v širokem oknu se lahko odpre drugi '
      'podokno ob njej.';
  @override
  String get tourModesTitle => 'Trije načini pisanja';
  @override
  String get tourModesBody =>
      'Piši vir Markdown, piši ga tako, kot se bere, ali ga beri — '
      'to stikalo je po opombi, in nastavitev knjižnice odloči, kaj '
      'se odpre.';
  @override
  String get tourToolbarTitle => 'Orodna vrstica';
  @override
  String get tourToolbarBody =>
      'Oblikovanje v vrstici, v kateri si, in ista dejanja ob '
      'desnem kliku. Vsaka zgradba, ki jo Niman bere, je v plonk '
      'listku.';
  @override
  String get tourCheatsheetTitle => 'Vsaka zgradba, zapisana zraven';
  @override
  String get tourCheatsheetBody =>
      'To je plonk listek. Vsak primer je mogoče kopirati, in '
      'Vstavi ga vstavi v opombo, ki jo imaš odprto.';
  @override
  String get tourCheatsheetOpen => 'Odpri ga';
  @override
  String get tourDockTitle => 'Oris, oznake, zgodovina';
  @override
  String get tourDockBody =>
      'Oris opombe, njene oznake in prejšnje različice, ob strani. '
      'V telefonu meni opombe odpre iste tri.';
  @override
  String get tourLibraryTitle => 'Meni knjižnice';
  @override
  String get tourLibraryBody =>
      'Tvoja knjižnica je poimenovana na začetku vrstice. Njen meni odpre '
      'drugo knjižnico, pokaže sinhronizacijo, uvozi mapo in zapre to.';
  @override
  String get tourPlacesBody =>
      'Domov, Zapiski, Naloge, Dnevnik, Knjige, Učenje, Projekti in '
      'Statistika, vsako s svojim imenom. Desni klik na eno odpre njen '
      'meni: odpri jo ob zapiskih ali jo skrij iz vrstice.';
  @override
  String get tourBarBody =>
      'Štiri mesta, ki jih uporabljaš največ; izbereš jih v Nastavitve → '
      'Krmarjenje. Ostala so pod Več.';
  @override
  String get tourColumnTitle => 'Stolpec za vsako mesto';
  @override
  String get tourColumnBody =>
      'Ob zapiskih ima vsako mesto svoj stolpec: drevo Zapiskov, poglede '
      'Nalog, mesec Dnevnika, police Knjig, kupe Učenja. Pritisk na '
      'mesto, na katerem si, ga pokaže ali skrije.';
  @override
  String get tourSearchBody =>
      'Zapiski, naloge, ukazi in nastavitve v enem iskanju: tipkaj, da '
      'skočiš na enega ali ga zaženeš.';
  @override
  String get tourCreatePhoneBody =>
      'Plus odpre list Novo: zapisek, nalogo, dogodek, današnji vnos v '
      'dnevnik in drugo. Dolgo pridržan naredi to, čemur je mesto '
      'namenjeno.';
  @override
  String get tourMoreBody =>
      'Mesta, ki jih vrstica izpusti, nato knjižnica — preklop, '
      'sinhronizacija, uvoz, koš — in Nastavitve.';
  @override
  String get tourNotePhoneBody =>
      'Zapisek na zaslonu. Odprti zapiski ostanejo odprti: število v '
      'njegovi vrstici odpre njihov seznam.';
  @override
  String welcomePageOf(int page, int of) => '$page od $of';

  // Cascading a checklist tick (#326).

  @override
  String get cascadeChecklistTitle => 'Označi gnezdene kvadratke';
  @override
  String get cascadeChecklistSubtitle =>
      'Označitev kvadratka označi tudi tiste, gnezdene pod njim. '
      'Odznačitev jih pusti take.';
  @override
  String get linkPreviewTitle => 'Predogled povezav';
  @override
  String get linkPreviewSubtitle =>
      'Z miško se pomaknite čez povezavo v bralnem pogledu ali v '
      'urejevalniku nad njo držite Ctrl (⌘ na Macu), da v majhni kartici '
      'vidite opombo, na katero kaže. Na zaslonu na dotik v bralnem pogledu '
      'dolgo pritisnite povezavo.';
  @override
  String get linkPreviewOpen => 'Odpri';

  // Rebuilding the index file (#368).

  @override
  String get rebuildIndexTitle => 'Ponovno zgradi indeks';

  // What the template checker says in the editor (T-TPL-09).

  @override
  String templateHintDidYouMean(String fix) => 'Ste mislili $fix?';
  @override
  String get templateHintNoFix =>
      'Popravek ni predlagan — besedilo ostane, kot je napisano.';
  @override
  String get templateHintFixAction => 'Popravi';
  @override
  String get templateHintDismissAction => 'Zavrni';
  @override
  String templateProblems(int count) => switch (count % 100) {
    1 => '$count težava v tej predlogi',
    2 => '$count težavi v tej predlogi',
    3 || 4 => '$count težave v tej predlogi',
    _ => '$count težav v tej predlogi',
  };
  // The wikilink panel (#475) and the two book forms it offers after `#`.

  @override
  String wikilinkHeadingsIn(String named) => 'Naslovi v $named';
  @override
  String wikilinkBlocksIn(String named) => 'Bloki v $named';
  @override
  String get wikilinkHeadingsEverywhere => 'Naslovi v celotni knjižnici';
  @override
  String get wikilinkBlocksEverywhere => 'Bloki v celotni knjižnici';
  @override
  String wikilinkPlacesIn(String named) => 'Mesta v $named';
  @override
  String get wikilinkThisNote => 'ta opomba';
  @override
  String wikilinkNoMatchHeading(String query) =>
      'Noben naslov se ne ujema s „$query”.';
  @override
  String wikilinkNoMatchBlock(String query) =>
      'Noben blok se ne ujema s „$query”.';
  @override
  String wikilinkNoMatchNote(String query) =>
      'Nobena opomba se ne ujema s „$query”.';
  @override
  String wikilinkNoMatchFile(String query) =>
      'Nobena datoteka se ne ujema z »$query«.';
  @override
  String get wikilinkNoHeading => 'ta opomba nima naslova s tem imenom';
  @override
  String get wikilinkNoBlock => 'ta opomba nima bloka s tem ID-jem';
  @override
  String get wikilinkNoHeadingAnywhere =>
      'nobena opomba v knjižnici nima takega naslova';
  @override
  String get wikilinkNoBlockAnywhere =>
      'nobena opomba v knjižnici nima bloka s tem ID-jem';
  @override
  String get wikilinkNoNote => 'nič v knjižnici nima tega imena ali vzdevka';
  @override
  String wikilinkAlias(String alias) => 'vzdevek $alias';
  @override
  String get wikilinkBookNote =>
      'Stran se izbere, ne poimenuje s seznama: vpišite njeno številko.';
  @override
  String get wikilinkFooterMove => 'premakni';
  @override
  String get wikilinkFooterOr => 'ali';
  @override
  String get wikilinkFooterInsert => 'vstavi';
  @override
  String get wikilinkFooterClose => 'zapri';
  @override
  String get suggesterPageHint => 'vpišite številko';
  @override
  String get suggesterChapterHint => 'poimenujte datoteko v knjigi';

  // What the template checker found, as the hint writes it (T-TPL-09).

  @override
  String get templateProblemUnclosedBraces =>
      'odprti zaviti oklepaji brez zaključka: nič ne zapre tega mestnega znaka';
  @override
  String get templateProblemEmptyPlaceholder =>
      'prazen mestni znak: med oklepaji ni imena';
  @override
  String templateProblemUnknownPlaceholder(String name) =>
      'neznan mestni znak „$name”';
  @override
  String templateProblemAskNoLabel(String name) =>
      '„$name” nima oznake: nič ne vpraša in mestni znak ostane na mestu';
  @override
  String templateProblemCounterNoName(String name) =>
      '„$name” nima imena: nič ne šteje in mestni znak ostane na mestu';
  @override
  String templateProblemCursorFilters(String name) =>
      '„$name” ne sprejema filtrov: kazalka se ne postavi in mestni znak '
      'ostane '
      'na mestu';
  @override
  String get templateProblemUnclosedQuote =>
      'nezaključen narekovaj v obliki datuma: vse za njim se bere kot navadno '
      'besedilo';
  @override
  String templateProblemUnknownDateToken(String token) =>
      'neznan žeton datuma „$token”';
  @override
  String get templateProblemEmptyFilter => 'prazen filter: za „|” ni imena';
  @override
  String templateProblemDateMove(String filter, String formats) =>
      '„$filter” premakne datum: premik sprejmejo le $formats, in le pred '
      'vsakim drugim filtrom';
  @override
  String templateProblemNotADateMove(String filter) =>
      '„$filter” ni premik datuma: premik sta število in enota, kot „+7d” ali '
      '„-1w”';
  @override
  String templateProblemSnapUnit(String filter, String units, String unit) =>
      '„$filter” se pripne na $units, ne na „$unit”';
  @override
  String templateProblemPadWidth(String filter, String argument) =>
      '„$filter” potrebuje število za svojo širino, in „$argument” to ni';
  @override
  String templateProblemUnknownFilter(String name) => 'neznan filter „$name”';
  @override
  String get diagramTitle => 'Diagram';

  @override
  String get fullScreen => 'Celoten zaslon';
  @override
  String get commandInsertDiagram => 'Vstavi diagram…';

  @override
  String get toolbarDiagram => 'Diagram';

  @override
  String diagramAllKinds(int count) => 'Vseh $count vrst';

  @override
  String get diagramCommonKinds => 'Pogoste vrste';

  @override
  String diagramOpensBuilder(String kind) => '$kind, odpre graditelj';

  @override
  String diagramInsertsStarter(String kind) => '$kind, vstavi osnutek';

  @override
  String get diagramKindFlowchart => 'Diagram poteka';

  @override
  String get diagramHintFlowchart => 'Koraki in odločitve';

  @override
  String get diagramKindSequence => 'Zaporedje';

  @override
  String get diagramHintSequence => 'Sporočila po vrsti';

  @override
  String get diagramKindPie => 'Tortni';

  @override
  String get diagramHintPie => 'Deleži celote';

  @override
  String get diagramKindGantt => 'Gantt';

  @override
  String get diagramHintGantt => 'Naloge po datumih';

  @override
  String get diagramKindMindMap => 'Miselni vzorec';

  @override
  String get diagramHintMindMap => 'Ideje okoli teme';

  @override
  String get diagramKindTimeline => 'Časovnica';

  @override
  String get diagramHintTimeline => 'Dogodki po vrsti';

  @override
  String get diagramKindClass => 'Razredi';

  @override
  String get diagramHintClass => 'Tipi in odnosi';

  @override
  String get diagramKindState => 'Stanja';

  @override
  String get diagramHintState => 'Stanja in prehodi';

  @override
  String get diagramKindEr => 'Entitete in odnosi';

  @override
  String get diagramHintEr => 'Entitete in povezave';

  @override
  String get diagramKindC4 => 'C4';

  @override
  String get diagramHintC4 => 'Ljudje in sistemi';

  @override
  String get diagramKindRequirement => 'Zahteve';

  @override
  String get diagramHintRequirement => 'Potrebe in izpolnitve';

  @override
  String get diagramKindJourney => 'Pot uporabnika';

  @override
  String get diagramHintJourney => 'Potek naloge';

  @override
  String get diagramKindGitGraph => 'Graf Git';

  @override
  String get diagramHintGitGraph => 'Veje in commiti';

  @override
  String get diagramKindKanban => 'Kanban';

  @override
  String get diagramHintKanban => 'Kartice v stolpcih';

  @override
  String get diagramKindQuadrant => 'Kvadrant';

  @override
  String get diagramHintQuadrant => 'Točke na dveh oseh';

  @override
  String get diagramKindXyChart => 'Graf XY';

  @override
  String get diagramHintXyChart => 'Stolpci in črte';

  @override
  String get diagramKindSankey => 'Sankey';

  @override
  String get diagramHintSankey => 'Tokovi med vozlišči';

  @override
  String get diagramKindBlock => 'Blok';

  @override
  String get diagramHintBlock => 'Bloki na mreži';

  @override
  String get diagramKindPacket => 'Paket';

  @override
  String get diagramHintPacket => 'Polja po bitih';

  @override
  String get diagramKindRadar => 'Radar';

  @override
  String get diagramHintRadar => 'Krivulje po oseh';

  @override
  String get diagramKindTreemap => 'Treemap';

  @override
  String get diagramHintTreemap => 'Drevo kot ploskve';

  @override
  String get diagramKindArchitecture => 'Arhitektura';

  @override
  String get diagramHintArchitecture => 'Storitve in povezave';

  @override
  String get commandExpandSelection => 'Razširi izbor';

  @override
  String get commandShrinkSelection => 'Skrči izbor';

  @override
  String get commandGoToHeading => 'Pojdi na naslov';

  @override
  String get commandGoToLine => 'Pojdi na vrstico';

  @override
  String get commandNextHeading => 'Naslednji naslov';

  @override
  String get commandPreviousHeading => 'Prejšnji naslov';

  @override
  String get commandToggleFold => 'Skrči ali razširi';

  @override
  String get commandFoldAll => 'Skrči vse';

  @override
  String get commandUnfoldAll => 'Razširi vse';

  @override
  String goToLineHint(int line, int lines) =>
      'Vrstica $line od $lines. Vnesite številko vrstice ali vrstica:stolpec.';

  @override
  String get commandInsertTemplate => 'Vstavi predlogo';
  @override
  String get commandInsertColumns => 'Vstavi stolpce';

  @override
  String get commandInsertEisenhower => 'Vstavi Eisenhowerjevo matriko';

  @override
  String get eisenhowerMatrix => 'Eisenhowerjeva matrika';

  @override
  String get commandInsertMindMap => 'Vstavi miselni vzorec';

  @override
  String get commandConvertListToMindMap => 'Pretvori seznam v miselni vzorec';
  @override
  String get commandMoveLineUp => 'Premakni vrstico navzgor';
  @override
  String get commandMoveLineDown => 'Premakni vrstico navzdol';
  @override
  String get commandDuplicateLineUp => 'Podvoji vrstico navzgor';
  @override
  String get commandDuplicateLineDown => 'Podvoji vrstico navzdol';
  @override
  String get commandDeleteLine => 'Izbriši vrstico';
  @override
  String get commandInsertLineBelow => 'Vstavi vrstico spodaj';
  @override
  String get commandInsertLineAbove => 'Vstavi vrstico zgoraj';
  @override
  String get commandSelectLine => 'Izberi vrstico';

  @override
  String get commandFormatTable => 'Oblikuj tabelo';
  @override
  String get commandGoToMatchingBracket => 'Pojdi na ustrezni oklepaj';
  @override
  String get commandToggleComment => 'Preklopi komentar';
  @override
  String get commandJoinLines => 'Združi vrstice';
  @override
  String get commandUpperCase => 'Pretvori v velike črke';
  @override
  String get commandLowerCase => 'Pretvori v male črke';
  @override
  String get commandTitleCase => 'Pretvori v velike začetnice';
  @override
  String get commandSortLinesAscending => 'Razvrsti vrstice naraščajoče';
  @override
  String get commandSortLinesDescending => 'Razvrsti vrstice padajoče';
  @override
  String get toolMindMapSubtitle =>
      'Zamenja seznam pri kazalki z miselnim vzorcem';

  @override
  String get toolMindMapNeedsList => 'Kazalka ni na seznamu';

  @override
  String get toolEisenhowerSubtitle => 'Mreža nujnih in pomembnih opravil';

  @override
  String get eisenhowerUrgent => 'Nujno';

  @override
  String get eisenhowerNotUrgent => 'Ni nujno';

  @override
  String get eisenhowerImportant => 'Pomembno';

  @override
  String get eisenhowerNotImportant => 'Ni pomembno';

  @override
  String get toolNeedsEditor => 'Opomba ni odprta v urejevalniku';

  @override
  String ocrEngineName(String version) => 'Tesseract $version';

  @override
  String get settingsSectionTextRecognition => 'Prepoznavanje besedila';

  @override
  String get ocrIntro =>
      'Prebere besedilo optično prebranih PDF-jev in slik v zapisek '
      'poleg njih. Vse teče na tej napravi: pogon in vsi jeziki se '
      'prenesejo enkrat, ko so prvič potrebni.';

  @override
  String get ocrEngineTitle => 'Pogon';

  @override
  String get ocrEngineSystem => 'Sistemska knjižnica';

  @override
  String get ocrEngineBundled => 'Vključen v aplikacijo';

  @override
  String get ocrEngineUnavailable => 'Za to napravo ni pogona';

  @override
  String get ocrEngineDeleteTitle => 'Želite izbrisati pogon?';

  @override
  String get ocrQualityTitle => 'Kakovost';

  @override
  String get ocrQualityFast => 'Hitra';

  @override
  String get ocrQualityBest => 'Najboljša';

  @override
  String get ocrQualityHint =>
      'Hitra: 1–4 MB na jezik, hitra na vsaki napravi. Najboljša: '
      '10–15 MB na jezik, boljša pri zahtevnih skeniranjih, dva- do '
      'trikrat počasnejša. Vsaka kakovost ima svoje jezike.';

  @override
  String get ocrLanguageTitle => 'Privzeti jezik';

  @override
  String get ocrAlsoTitle => 'Drugi jezik';

  @override
  String get ocrAlsoSubtitle => 'Za strani, ki mešajo dva jezika';

  @override
  String get ocrAlsoNone => 'Brez';

  @override
  String ocrOnDevice(String size) => 'Na tej napravi · $size';

  @override
  String get ocrOtherLanguages => 'Drugi jeziki';

  @override
  String ocrSearchLanguages(int count) => 'Iskanje med $count jeziki';

  @override
  String get ocrLanguageDefault => 'Privzeto';

  @override
  String ocrLanguageDeleteTitle(String language) =>
      'Želite izbrisati $language?';

  @override
  String ocrDeleteBody(String size) =>
      'S tem se sprosti $size. Datoteka se znova prenese, ko jo '
      'prepoznavanje besedila potrebuje.';

  @override
  String get ocrRecognizeAction => 'Prepoznaj besedilo';

  @override
  String get ocrPagesTitle => 'Strani';

  @override
  String ocrPagesAll(int count) => 'Vseh $count';

  @override
  String ocrPagesThis(int page) => 'Ta stran ($page)';

  @override
  String get ocrPagesFrom => 'Od';

  @override
  String get ocrPagesTo => 'do';

  @override
  String get ocrSavedAs => 'Shranjeno kot';

  @override
  String get ocrSavedAsHint =>
      'Zapisek poleg datoteke, en razdelek na stran. Iskanje ga '
      'najde kot vsak zapisek.';

  @override
  String get ocrPdfHasText =>
      'Ta PDF že vsebuje besedilo: morda ga ni treba prepoznati.';

  @override
  String ocrNeedsDownload(String size) => 'Najprej prenos $size';

  @override
  String get ocrNeedsDownloadHint => 'Samo enkrat: potem deluje brez povezave.';

  @override
  String get ocrDownloadAndRecognize => 'Prenesi in prepoznaj';

  @override
  String ocrRecognizing(int page, int total) =>
      'Prepoznavanje str. $page od $total';

  @override
  String get ocrPreparing => 'Prenašanje tega, kar potrebuje prepoznavanje…';

  @override
  String ocrRecognized(int words) => 'Besedilo prepoznano · besed: $words';

  @override
  String get ocrOpenText => 'Odpri besedilo';

  @override
  String get ocrFailed => 'Prepoznavanje besedila ni uspelo';

  @override
  String get commandNeedOcrFile => 'Potreben je PDF ali slika na zaslonu';

  @override
  String get ocrTextTitle => 'Besedilo';

  @override
  String get ocrScanTitle => 'Skeniranje';

  @override
  String get ocrOpenAsNote => 'Odpri kot zapisek';

  @override
  String get ocrShowText => 'Pokaži besedilo';

  @override
  String get ocrHideText => 'Skrij besedilo';

  @override
  String get ocrCopyText => 'Kopiraj';
  @override
  String get ocrAreaTitle => 'Prepoznano besedilo';
  @override
  String get ocrAreaAction => 'Besedilo območja';
  @override
  String get ocrAreaNothing => 'Besedila ni bilo mogoče najti.';

  @override
  String ocrLostPlaces(int page, int lines) =>
      'str. $page: vrstice brez mesta na skeniranju: $lines. Opombe '
      'tam veljajo za vso stran.';

  @override
  String ocrRecognizeAgain(int page) => 'Znova prepoznaj str. $page';

  @override
  String get captureWebPage => 'Shrani spletno stran';

  @override
  String get capturePageField => 'Stran';

  @override
  String get captureFromClipboard => 'Vzeto iz odložišča.';

  @override
  String get captureInvalidUrl =>
      'Spletni naslov se začne s http:// ali https://.';

  @override
  String get captureRead => 'Preberi';

  @override
  String get captureDownloading => 'Prenašanje…';

  @override
  String captureDownloaded(String size) => 'Preneseno · $size';

  @override
  String captureFewWords(int words) => 'Najdenih le besed: $words';

  @override
  String get captureRunningBrowser => 'Stran se izvaja v brskalniku…';

  @override
  String get captureBrowserPrivacy =>
      'Brskalnik teče skrito, z lastnim profilom, ki se nato izbriše: vašega '
      'brskalnika in njegovih prijav se ne dotakne.';

  @override
  String get captureReadInBrowser =>
      'Prebrano, potem ko se je stran izvedla v brskalniku';

  @override
  String get captureNoArticle =>
      'Članka ni bilo mogoče najti: opomba obdrži naslov, opis in povezavo.';

  @override
  String get captureTitleField => 'Naslov';

  @override
  String get captureFolderField => 'Mapa';

  @override
  String get captureAddTag => 'Dodaj oznako';

  @override
  String get capturePreview => 'Predogled';

  @override
  String captureWordsMinutes(int words, int minutes) =>
      'Besed: $words · $minutes min';

  @override
  String captureDownloadPictures(int count, String folder) =>
      'Prenesi slike ($count) v $folder/';

  @override
  String get captureRemoved => 'Odstranjeno';

  @override
  String captureRemovedCode(int scripts, int styles) =>
      'Skripte: $scripts, slogi: $styles';

  @override
  String get captureRemovedMenu => 'Navigacijski meni';

  @override
  String get captureRemovedBanner => 'Pasica o piškotkih';

  @override
  String captureRemovedAround(int words) => 'Preostanek strani · besed: $words';

  @override
  String get captureSaveNote => 'Shrani opombo';

  @override
  String get captureSaving => 'Shranjevanje…';

  @override
  String captureUnreadableNotice(String url) =>
      'Niman te strani ni mogel prebrati: besedilo pokaže šele po prijavi '
      'ali skripti, ki je ni bilo mogoče zagnati. [Odprite '
      'povezavo](<$url>), da jo preberete.';

  @override
  String get captureFailScheme => 'Shraniti je mogoče le strani http in https.';

  @override
  String get captureFailRedirects => 'Stran preusmeri prevečkrat.';

  @override
  String get captureFailTimeout => 'Stran ni odgovorila pravočasno.';

  @override
  String get captureFailTooLarge => 'Stran je večja od 10 MB.';

  @override
  String get captureFailNotHtml =>
      'To ni spletna stran: datoteka, PDF ali slika.';

  @override
  String captureFailStatus(String code) =>
      'Spletno mesto je odgovorilo z napako ($code).';

  @override
  String get captureFailNetwork =>
      'Strani ni bilo mogoče doseči: preverite povezavo.';

  @override
  String get captureDropHint => 'Spustite, da shranite to stran';

  @override
  String get captureDropDetail => 'Z njo se odpre okno za shranjevanje.';

  @override
  String get captureSaveToNiman => 'Shrani v Niman';

  @override
  String get captureBackgroundHint =>
      'Vrnete se v brskalnik; obvestilo vam bo povedalo, ko bo opomba '
      'pripravljena.';

  @override
  String get captureAppendToNote => 'Dodaj k opombi';

  @override
  String get captureAppend => 'Dodaj';

  @override
  String captureReadingHost(String host) => 'Branje strani $host…';

  @override
  String captureSavedTitle(String title) => 'Shranjeno: $title';

  @override
  String captureSavedBody(String folder, int words, int images) =>
      '$folder · besed: $words · slik: $images';

  @override
  String get captureSavedUnreadable => 'Shranjeno brez članka';

  @override
  String captureUnreadableBody(String host) =>
      '$host ni bilo mogoče prebrati: ohranjeni so naslov, opis in povezava';

  @override
  String captureQuoteAdded(String note) => 'Citat dodan v $note';

  @override
  String captureQuoteFrom(String title) => 'iz »$title«';

  @override
  String captureFailedTitle(String host) => '$host ni bilo mogoče shraniti';

  @override
  String get captureShowFolder => 'Pokaži mapo';

  @override
  String get captureOpen => 'Odpri';

  @override
  String get captureQuote => 'Citat';

  @override
  String captureNewNoteIn(String folder) => 'Nova opomba v $folder';

  @override
  String captureDownloadPicturesTo(String folder) => 'Prenesi slike v $folder/';

  @override
  String get highlightAction => 'Označi';

  @override
  String get highlightMark => 'Oznaka';
  @override
  String get gatherHighlightsAction => 'Zberi označbe';
  @override
  String get gatherHighlightsEmpty => 'Še ni nič označeno ali opomnjeno.';
  @override
  String get gatherHighlightsKeep => 'Shrani v zapisek z opombami';
  @override
  String get gatherHighlightsKept => 'Shranjeno v zapisek z opombami.';
  @override
  String get gatherHighlightsHeading => 'Označbe';

  @override
  String get highlightRemove => 'Odstrani oznako';

  @override
  String get highlightFailed => 'Oznake ni bilo mogoče shraniti';

  @override
  String get highlightYellow => 'Rumena';

  @override
  String get highlightGreen => 'Zelena';

  @override
  String get highlightBlue => 'Modra';

  @override
  String get highlightPink => 'Roza';

  @override
  String get selectionListen => 'Poslušaj';

  @override
  String get highlightInYellow => 'Označi z rumeno';

  @override
  String get highlightInGreen => 'Označi z zeleno';

  @override
  String get highlightInBlue => 'Označi z modro';

  @override
  String get highlightInPink => 'Označi z roza';

  @override
  String get otherApps => 'Druge aplikacije';

  @override
  String otherAppsCount(int count) =>
      'Prevajalniki, pomočniki, iskanje · $count';

  @override
  String get otherAppsPinned => 'Pripete';

  @override
  String get otherAppsAll => 'Vse';

  @override
  String get otherAppsPinHint =>
      'Bucika postavi aplikacijo na prvi list, nad »Druge aplikacije«.';

  @override
  String otherAppsFailed(String app) => '$app ni mogla prevzeti besedila';

  @override
  String get otherAppsBack => 'Nazaj na Več';

  @override
  String get highlightCopy => 'Kopiraj';

  @override
  String get pasteAsMarkdown => 'Prilepi kot Markdown';

  @override
  String get pastedAsTable => 'Prilepljeno kot tabela';

  @override
  String get pastedAsLink => 'Prilepljeno kot povezava';

  @override
  String get pasteAsText => 'Prilepi kot besedilo';

  @override
  String attachFailed(String name) => '$name ni bilo mogoče pripeti';

  @override
  String get pastedAsMarkdown => 'Prilepljeno kot Markdown';

  @override
  String pastedAsMarkdownWithLink(String host) =>
      'Prilepljeno kot Markdown · s povezavo na $host';

  @override
  String get settingsAreaNavigation => 'Krmarjenje';

  @override
  String get navigationIntro =>
      'Povlecite mesto tja, kjer ga želite; skrito ostane v paleti ukazov. Na '
      'računalniku stolpec na levi prikazuje vsa razen skritih, v tem vrstnem '
      'redu.';

  @override
  String get navigationScopeLibrary => 'Ta knjižnica';

  @override
  String get navigationScopeDevice => 'Samo v tej napravi';

  @override
  String get tabMore => 'Več';
  @override
  String get navigationPhoneBar => 'Vrstica telefona';
  @override
  String get navigationSectionBar => 'V vrstici';
  @override
  String get navigationSectionMore => 'Pod »Več«';
  @override
  String get navigationSectionHidden => 'Skrita';
  @override
  String get navigationNothingHidden => 'Nič ni skrito';
  @override
  String get navigationMoveToBar => 'Premakni v vrstico';
  @override
  String get navigationMoveUnderMore => 'Premakni pod »Več«';
  @override
  String get navigationBarFull =>
      'V vrstico gredo štiri mesta: najprej eno odstranite';
  @override
  String get navigationLastInBar => 'Eno mesto vedno ostane v vrstici';
  @override
  String navigationNotInBar(String place) => '$place ne more biti v vrstici';
  @override
  String backToPlace(String place) => 'nazaj na $place';
  @override
  String get morePlaces => 'Mesta';
  @override
  String get moreImportConvert => 'Uvozi in pretvori';
  @override
  String moreSyncConflicts(int count) =>
      count == 1 ? '1 konflikt' : '$count konfliktov';
  @override
  String get navigationAlwaysShown => 'Vedno prikazano';
  @override
  String get featuresTitle => 'Funkcije';
  @override
  String get featureOffInFeatures => 'Izklopljeno v Funkcijah';
  @override
  String get featureOffInLibrary => 'Izklopljeno v tej knjižnici';
  @override
  String featureOffInLibraryNamed(String feature) =>
      'Izklopljeno v tej knjižnici: $feature';
  @override
  String get featureNameSearch => 'Iskanje';
  @override
  String get featureNameQuickNote => 'Hitra opomba';
  @override
  String get featureNameTemplates => 'Predloge';
  @override
  String get featureNameCapture => 'Shranjevanje spletnih strani';
  @override
  String get featureNameTodo => 'Naloge in opomniki';
  @override
  String get featureNameJournal => 'Dnevnik';
  @override
  String get featureNameCalendar => 'Koledar';
  @override
  String get featureNameLists => 'Seznami';
  @override
  String get featureNameShopping => 'Nakupovalni seznami';
  @override
  String get featureNameAudio => 'Glasovne opombe';
  @override
  String get featureNameTranscription => 'Prepis';
  @override
  String get featureNameSlides => 'Predstavitve';
  @override
  String get featureNameFlashcards => 'Kartice in učenje';
  @override
  String get featureNameReaders => 'Bralniki PDF, EPUB in stripov';
  @override
  String get featureNameAnnotations => 'Opombe';
  @override
  String get featureNameOcr => 'Prepoznavanje besedila';
  @override
  String get featureNameHome => 'Domov';
  @override
  String get featureNameWidgets => 'Pripomočki na domačem zaslonu';
  @override
  String get featuresDescription =>
      'Kaj ta knjižnica uporablja. Izklop ne izbriše ničesar iz vaših datotek.';
  @override
  String get featuresPresetLabel => 'Prednastavitev';
  @override
  String get featurePresetEverything => 'Vse';
  @override
  String get featurePresetWriting => 'Pisanje';
  @override
  String get featurePresetNotesOnly => 'Samo zapiski';
  @override
  String get featurePresetTasks => 'Naloge in dnevnik';
  @override
  String get featurePresetCustom => 'Po meri';
  @override
  String get featurePresetEverythingHint => 'celotna aplikacija';
  @override
  String get featurePresetWritingHint => 'zapiski, iskanje, predloge, bralniki';
  @override
  String get featurePresetNotesOnlyHint => 'zapiski, iskanje, povezave';
  @override
  String get featurePresetTasksHint => 'naloge, dnevnik, koledar, Domov';
  @override
  String get featuresSectionFinding => 'Iskanje in pisanje';
  @override
  String get featuresSectionPlanning => 'Načrtovanje';
  @override
  String get featuresSectionKinds => 'Vrste zapiskov';
  @override
  String get featuresSectionReading => 'Branje';
  @override
  String get featuresSectionAround => 'Okoli aplikacije';
  @override
  String featureNeeds(String feature) => 'Potrebuje: $feature';
  @override
  String get featureAboutSearch => 'Najde besede v vseh zapiskih';
  @override
  String get featureAboutQuickNote => 'En zapisek, ki je vedno pri roki';
  @override
  String get featureAboutTemplates => 'Novi zapiski, ki so že izpolnjeni';
  @override
  String get featureAboutCapture =>
      'Shranjuje spletne strani in navedke kot zapiske';
  @override
  String get featureAboutTodo =>
      'Stvari, ki jih je treba opraviti, v todo.txt, z opomniki';
  @override
  String get featureAboutJournal => 'En zapisek na dan';
  @override
  String get featureAboutCalendar => 'Dogodki v calendar.txt, z opomniki';
  @override
  String get featureAboutLists => 'Zapiski s postavkami za odkljukanje';
  @override
  String get featureAboutShopping => 'Kaj kupiti in koliko';
  @override
  String get featureAboutAudio => 'Glasovni posnetki v zapisku';
  @override
  String get featureAboutTranscription =>
      'Pretvori glasovne posnetke v besedilo';
  @override
  String get featureAboutSlides => 'Zapiski, prikazani kot predstavitev';
  @override
  String get featureAboutFlashcards =>
      'Kartice z vprašanjem in odgovorom za učenje na pamet';
  @override
  String get featureAboutKanban =>
      'Kartice, ki z napredovanjem dela prehajajo iz stolpca v stolpec';
  @override
  String get featureAboutReaders => 'Odpre PDF-je, knjige in stripe v Nimanu';
  @override
  String get featureAboutAnnotations =>
      'Označbe in komentarji k temu, kar berete';
  @override
  String get featureAboutCatalogs =>
      'Poišče in prenese knjige iz spletnih katalogov';
  @override
  String get featureAboutOcr =>
      'Prebere besedilo na slikah in skeniranih straneh';
  @override
  String get featureAboutHome => 'Začetna stran s ploščicami, ki jih izberete';
  @override
  String get featureAboutWidgets =>
      'Vaše naloge in zapiski na domačem zaslonu telefona';
  @override
  String get featureOffSearch =>
      'Izklopljeno: brez iskalnega zaslona in ukazov';
  @override
  String get featureOffQuickNote =>
      'Izklopljeno: deljeno besedilo gre namesto tega v: Uvozi';
  @override
  String get featureOffTemplates =>
      'Izklopljeno: novi zapiski in vnosi v dnevnik se začnejo s privzeto '
      'vsebino';
  @override
  String get featureOffCapture =>
      'Izklopljeno: brez shranjevanja strani; povezave ostanejo navadne '
      'povezave';
  @override
  String get featureOffTodo =>
      'Izklopljeno: todo.txt ostane navadna datoteka; brez opomnikov';
  @override
  String get featureOffJournal => 'Izklopljeno: vnosi ostanejo navadni zapiski';
  @override
  String get featureOffCalendar =>
      'Izklopljeno: calendar.txt ostane navadna datoteka; brez opomnikov za '
      'dogodke';
  @override
  String get featureOffKind => 'Izklopljeno: odprejo se kot navadni zapiski';
  @override
  String get featureOffTranscription =>
      'Izklopljeno: brez dejanja prepisa; glasovne zapiske je še vedno mogoče '
      'snemati in predvajati';
  @override
  String get featureOffReaders =>
      'Izklopljeno: odprejo se v sistemski aplikaciji';
  @override
  String get featureOffAnnotations =>
      'Izklopljeno: brez označb in oznak; že narejeni zapiski ostanejo';
  @override
  String get featureOffOcr =>
      'Izklopljeno: brez skeniranja; že prebrano besedilo ostane';
  @override
  String get featureOffHome => 'Izklopljeno: brez zaslona in ploščic Domov';
  @override
  String get featureOffWidgets =>
      'Izklopljeno: pripomočki pokažejo, da je to izklopljeno';
  @override
  String get featuresIntroTitle => 'Izberite, kaj ta knjižnica uporablja';
  @override
  String get featuresIntroBody =>
      'Niman vam zdaj omogoča izbrati, kaj ta knjižnica uporablja. Vse je '
      'vklopljeno; izklopite, česar ne potrebujete. To lahko pozneje '
      'spremenite v: Nastavitve → Funkcije.';
  @override
  String get featuresIntroDone => 'Končano';
  @override
  String get featuresCreatedTitle => 'Za kaj je ta knjižnica?';
  @override
  String get featuresCreatedBody =>
      'Izberite začetek. Nastavi samo stikala spodaj; katerokoli lahko '
      'preklopite, zdaj ali pozneje v: Nastavitve → Funkcije.';
  @override
  String get featuresShowIntroTitle => 'Znova pokaži ta uvod';
  @override
  String get featuresShowIntroBody =>
      'Kartica, ki razlaga ta zaslon. Ne spremeni nobenega stikala.';
  @override
  String get featuresShowIntroAction => 'Pokaži';
  @override
  String featuresRemindersCancelled(int count) => 'Preklicani opomniki: $count';
  @override
  String get navigationStart => 'Odpre se na';
  @override
  String navigationStartHidden(String hidden, String start) =>
      '$hidden je skrito: aplikacija se odpre na $start.';

  @override
  String get newSlidesTitle => 'Nova predstavitev';

  @override
  String get newSlidesDefault => 'Moja predstavitev';

  @override
  String get showSlidesTooltip => 'Pokaži diapozitive';

  @override
  String get slidesPresent => 'Predstavi';

  @override
  String get slidesPresenterView => 'Pogled predavatelja';

  @override
  String get slidesMarkdownPreview => 'Predogled Markdown';

  @override
  String get slidesExportPdf => 'Izvozi diapozitive kot PDF';

  @override
  String get slidesSpeakerNotes => 'Opombe predavatelja';

  @override
  String get slidesOverview => 'Pregled';

  @override
  String get slidesNotes => 'Opombe';

  @override
  String get slidesExit => 'Izhod';

  @override
  String get slidesPrevious => 'Prejšnji';

  @override
  String get slidesNext => 'Naslednji';

  @override
  String get slidesNow => 'Zdaj';

  @override
  String get slidesElapsed => 'Preteklo';

  @override
  String get slidesSlideOnly => 'Samo diapozitiv';

  @override
  String get slidesPause => 'Premor';

  @override
  String get slidesRestart => 'Začni znova';

  @override
  String get slidesSwipeToExit => 'Za izhod podrsajte navzdol';

  @override
  String get slidesMarkdown => 'Markdown';

  @override
  String get commandNeedSlidesNote => 'Potrebna je odprta predstavitev';

  @override
  String get slidesTemplateSecond => 'Drugi diapozitiv';

  @override
  String get slidesTemplatePoint => 'Točka';

  @override
  String get slidesTemplateNote => 'kaj povedati tukaj — vidite le vi.';

  @override
  String get tabHome => 'Domov';

  @override
  String get homeTileActions => 'Dejanja';

  @override
  String get homeTileJournalToday => 'Današnji dnevnik';

  @override
  String get homeTileTasksDue => 'Naloge z rokom';

  @override
  String get homeTileRecent => 'Nedavno spremenjeno';
  @override
  String get homeTileContinueReading => 'Nadaljuj z branjem';

  @override
  String get homeTilePinned => 'Pripeto';

  @override
  String get homeTileJournalCalendar => 'Koledar dnevnika';

  @override
  String get homeTileTopTags => 'Najpogostejše oznake';

  @override
  String get homeTileRandomNote => 'Naključni zapisek';

  @override
  String get homeTileSearch => 'Shranjeno iskanje';

  @override
  String get homeJournalEmpty => 'Danes še nič zapisano.';

  @override
  String get homeJournalWrite => 'Napiši današnji vnos';

  @override
  String get homeTasksEmpty => 'Ni odprtih nalog.';
  @override
  String get homeTileEventsToday => 'Današnji dogodki';
  @override
  String get homeEventsEmpty => 'Danes ni dogodkov';

  @override
  String get homeNotesEmpty => 'Še ni zapiskov.';
  @override
  String get homeReadingEmpty =>
      'Še ni začete nobene knjige, stripa ali PDF-ja.';

  @override
  String get homePinnedEmpty => 'Pripnite zapisek in prikazal se bo tukaj.';

  @override
  String get homeTagsEmpty => 'Še ni oznak.';

  @override
  String get homeSearchEmpty => 'Ni zadetkov.';

  @override
  String get homeSearchNoQuery => 'Še ni poizvedbe.';

  @override
  String get homeRandomAnother => 'Drugo';

  @override
  String get homeEdit => 'Uredi domov';

  @override
  String get homeEditDone => 'Končano';

  @override
  String get homeReset => 'Ponastavi';

  @override
  String get homeResetTitle => 'Ponastavim domov?';

  @override
  String get homeResetBody => 'Vse ploščice se vrnejo na privzeti domov.';

  @override
  String get homeUseLibraryTitle => 'Uporabim domov knjižnice?';

  @override
  String get homeUseLibraryBody =>
      'Lastni domov te naprave se zavrže, tukaj pa se znova prikaže domov '
      'knjižnice.';

  @override
  String get homeUseLibraryConfirm => 'Zavrzi';

  @override
  String get homeAddTiles => 'Dodaj ploščice';

  @override
  String get homeHiddenTiles => 'Skrito';

  @override
  String get homeTileOnHome => 'Na domovu';

  @override
  String get homeTileHide => 'Skrij';

  @override
  String get homeTileShow => 'Prikaži';

  @override
  String get homeTileMove => 'Premakni in spremeni velikost';

  @override
  String get homeMoveLeft => 'Premakni levo';

  @override
  String get homeMoveRight => 'Premakni desno';

  @override
  String get homeMoveUp => 'Premakni gor';

  @override
  String get homeMoveDown => 'Premakni dol';

  @override
  String get homeWider => 'Širše';

  @override
  String get homeNarrower => 'Ožje';

  @override
  String get homeTaller => 'Višje';

  @override
  String get homeShorter => 'Nižje';

  @override
  String get homeTileSettings => 'Nastavitve ploščice';

  @override
  String get homeSearchName => 'Ime';

  @override
  String get homeSearchQuery => 'Poizvedba';

  @override
  String get homeSearchQueryHint => 'Besede ali ključ = vrednost';

  @override
  String get homeGridHint =>
      'Povlecite ploščico, da jo premaknete, in njen kot, da ji spremenite '
      'velikost.';

  @override
  String get homeColumnHint =>
      'Pridržite ploščico in jo povlecite, da jo premaknete. Povlecite '
      'njen kot, da ji spremenite velikost.';

  @override
  String get homeActionAdd => 'Dodaj dejanje';

  @override
  String get homeActionAsk => 'Vprašaj';

  @override
  String get homeActionAskHint => 'Vpraša ob pritisku na gumb';

  @override
  String get homeActionCaptureFolder => 'Mapa za zajeme';

  @override
  String get homeActionDefaultFolder => 'Kam gredo nove opombe';

  @override
  String get homeActionContext => 'Kontekst';

  @override
  String get homeActionEdit => 'Uredi dejanje';

  @override
  String get homeActionFieldAdd => 'Dodaj polje';

  @override
  String get homeActionFieldKey => 'Ključ frontmatterja';

  @override
  String get homeActionFields => 'Polja';

  @override
  String get homeActionFixed => 'Fiksno';

  @override
  String get homeActionFixedHint => 'Besedilo ali {{date}}';

  @override
  String get homeActionFolder => 'Mapa';

  @override
  String get homeActionIcon => 'Ikona';

  @override
  String get homeActionKind => 'Naredi';

  @override
  String get homeActionKindOpenNote => 'Odpri zapisek';

  @override
  String get homeActionLabel => 'Oznaka';

  @override
  String get homeActionNoNote => 'Ni izbranega zapiska';

  @override
  String get homeActionNote => 'Zapisek';

  @override
  String get homeActionNoTemplate => 'Brez: prazen zapisek';

  @override
  String get homeActionNoteName => 'Ime';

  @override
  String get homeActionOpenAfter => 'Odpri po ustvarjanju';

  @override
  String get homeActionProject => 'Projekt';

  @override
  String get homeActionTemplate => 'Predloga';

  @override
  String homeActionMissing(String path) => '$path ni več v knjižnici';

  @override
  String get flashcardsName => 'Kartice';
  @override
  String get newFlashcardsTitle => 'Nove kartice';
  @override
  String get newFlashcardsDefault => 'Moje kartice';
  @override
  String get showFlashcardsTooltip => 'Pokaži kartice';
  @override
  String get flashcardsNoCategory => 'Brez kategorije';
  @override
  String flashcardsDueCount(int count) => 'Za ponovitev: $count';
  @override
  String flashcardsNewCount(int count) => 'Nove: $count';
  @override
  String flashcardsCardCount(int count) => 'Kartic: $count';
  @override
  String flashcardsStudyCount(int count) => 'Učenje: $count';
  @override
  String flashcardsStudyCards(int count) => 'Učenje kartic: $count';
  @override
  String get flashcardsStudyDeck => 'Učenje tega kupčka';
  @override
  String get flashcardsAddCard => 'Dodaj kartico';
  @override
  String get flashcardsQuestion => 'Vprašanje';
  @override
  String get flashcardsAnswer => 'Odgovor';
  @override
  String get flashcardsNextColumn => 'Naslednja';
  @override
  String get flashcardsDue => 'Za ponovitev';
  @override
  String get flashcardsNew => 'Nova';
  @override
  String flashcardsInDays(int count) =>
      count == 1 ? 'čez 1 dan' : 'čez $count d';
  @override
  String flashcardsInMonths(int count) =>
      count == 1 ? 'čez 1 mesec' : 'čez $count mes.';
  @override
  String flashcardsInYears(int count) =>
      count == 1 ? 'čez 1 leto' : 'čez $count l.';
  @override
  String get flashcardsRepeated => 'Ponovljeno';
  @override
  String get flashcardsRepeatedTip => 'To vprašanje se v kupčku pojavi večkrat';
  @override
  String get flashcardsEmpty => 'Še ni kartic';
  @override
  String get flashcardsEditCard => 'Uredi kartico';
  @override
  String get highlightCardsAction => 'Ustvari kartico';
  @override
  String get highlightCardsCommand => 'Ustvari kartice iz označb v tej knjigi…';
  @override
  String get highlightCardsTitle => 'Kartice iz označb';
  @override
  String get highlightCardsCategory => 'Kategorija kupčka';
  @override
  String get highlightCardsExisting => 'Obstoječi kupček…';
  @override
  String highlightCardsDone(int made, int already, String deck) =>
      'Ustvarjenih kartic: $made · že so bile: $already · $deck';
  @override
  String get highlightCardsNotDeck => 'Ta zapisek ni kupček kartic';
  @override
  String get highlightCardsNone => 'Ni označb za kartice';
  @override
  String get flashcardsSuspend => 'Začasno ustavi kartico';
  @override
  String get flashcardsResume => 'Nadaljuj kartico';
  @override
  String get flashcardsBury => 'Odloži do jutri';
  @override
  String get flashcardsSuspended => 'Začasno ustavljena';
  @override
  String get flashcardsBuried => 'Odložena';
  @override
  String get flashcardsLeech => 'Težka';
  @override
  String get flashcardsSentence => 'Poved';
  @override
  String get flashcardsEditNote =>
      'Napredek se ohrani, dokler se vprašanje ne spremeni. Niman to '
      'kartico prepiše v zapisku.';
  @override
  String flashcardsKindRows(int count) => 'Vrstic tabele: $count';
  @override
  String flashcardsKindLines(int count) => 'Vrstic „::“: $count';
  @override
  String flashcardsKindClozes(int count) => 'Vrzeli: $count';
  @override
  String get flashcardsEditMarkdown => 'Uredi kot Markdown';
  @override
  String get flashcardsColumnsTitle => 'Stolpca vprašanja in odgovora';
  @override
  String get flashcardsQuestionColumn => 'Stolpec vprašanja';
  @override
  String get flashcardsAnswerColumn => 'Stolpec odgovora';
  @override
  String get flashcardsColumnsNone =>
      'Nobena tabela v tem zapisku nima več kot dveh stolpcev.';
  @override
  String get flashcardsResetAction => 'Ponastavi ponavljanje tega kupčka';
  @override
  String get flashcardsResetTitle => 'Ponastavim ponavljanje?';
  @override
  String get flashcardsResetBody =>
      'Vsaka kartica v kupčku bo spet nova. Zapisek se ne spremeni.';
  @override
  String get flashcardsResetConfirm => 'Ponastavi';
  @override
  String get commandNeedFlashcardNote => 'Zahteva odprt zapisek s karticami';

  @override
  String get flashcardsCardsLabel => 'Kartice';
  @override
  String get flashcardsShowAnswer => 'Pokaži odgovor';
  @override
  String get flashcardsGradeAgain => 'Znova';
  @override
  String get flashcardsGradeHard => 'Težko';
  @override
  String get flashcardsGradeGood => 'Dobro';
  @override
  String get flashcardsGradeEasy => 'Lahko';
  @override
  String get flashcardsToday => 'danes';
  @override
  String get flashcardsTomorrow => 'jutri';
  @override
  String flashcardsReviewTitle(String deck) => 'Učenje · $deck';
  @override
  String flashcardsAgainCount(int count) => 'Znova: $count';
  @override
  String get flashcardsDoneToday => 'Za danes končano';
  @override
  String flashcardsReviewedCount(int count) => 'Ponovljeno: $count';
  @override
  String flashcardsMinutes(int count) => '$count min';
  @override
  String flashcardsNextOn(String when) => 'Naslednje: $when';
  @override
  String get flashcardsNothingScheduled => 'Ni načrtovanih kartic';
  @override
  String get flashcardsNextDeck => 'Naslednji kupček';
  @override
  String get flashcardsBackToDeck => 'Nazaj na kupček';
  @override
  String get flashcardsEndReview => 'Končaj ponavljanje';
  @override
  String get tabStudy => 'Učenje';
  @override
  String get studyEmpty => 'Še ni kupčkov';
  @override
  String get studyEmptyHint => 'Zapisek s type: flashcard je kupček kartic.';
  @override
  String get studyStatsTitle => 'Statistika';
  @override
  String get studyStatsForecast => 'Za ponavljanje v naslednjih 14 dneh';
  @override
  String get studyStatsReviewed =>
      'Kartice, nazadnje ponovljene v zadnjih 14 dneh';
  @override
  String studyStatsRetention(int percent) => 'Zapomnjeno: $percent%';
  @override
  String studyStatsStreak(int days) => 'Niz v dneh: $days';
  @override
  String get studyStatsToday => 'Danes';
  @override
  String get statisticsWeek => 'Teden';
  @override
  String get statisticsMonth => 'Mesec';
  @override
  String get statisticsYear => 'Leto';
  @override
  String get statisticsTasks => 'Opravljene naloge';
  @override
  String get statisticsJournal => 'Dnevi v dnevniku';
  @override
  String get statisticsBooks => 'Prebrane knjige';
  @override
  String get statisticsReading => 'Čas branja';
  @override
  String get statisticsStudy => 'Čas učenja';
  @override
  String get statisticsCards => 'Ponovljene kartice';
  @override
  String get statisticsWords => 'Napisane besede';
  @override
  String get statisticsNotes => 'Ustvarjene opombe';
  @override
  String statisticsSince(String date) => 'od $date';
  @override
  String statisticsHours(int hours) => '$hours h';
  @override
  String get statisticsFromFiles =>
      'Naloge, dnevi v dnevniku in prebrane knjige se štejejo iz vaših '
      'datotek, kolikor daleč segajo.';
  @override
  String get statisticsFromRecord =>
      'Druga števila se štejejo od dneva, ko je bilo beleženje '
      'vklopljeno.';
  @override
  String get statisticsNothing => 'Ta dan ni ničesar';
  @override
  String statisticsActiveDays(int days) => 'Dejavni dnevi: $days';
  @override
  String get statisticsLess => 'Manj';
  @override
  String get statisticsMore => 'Več';
  @override
  String get statisticsRecorded => 'Kaj se beleži';
  @override
  String get statisticsAskTitle =>
      'Želite beležiti svojo dejavnost v tej knjižnici?';
  @override
  String get statisticsAskBody =>
      'Niman naloge, dneve v dnevniku in prebrane knjige že šteje iz '
      'vaših datotek. To lahko šteje šele od zdaj naprej:';
  @override
  String get statisticsReadingHint =>
      'Minute na dan, v knjigah, PDF-jih in stripih';
  @override
  String get statisticsStudyHint => 'Minute in kartice na dan';
  @override
  String get statisticsWordsHint =>
      'Napisane besede in ustvarjene opombe na dan, v vseh opombah';
  @override
  String get statisticsAskPrivacy =>
      'Hranijo se samo dnevni seštevki, v mapi knjižnice: brez '
      'naslovov in brez besedila. Sinhronizirajo se s knjižnico. V '
      'skupni knjižnici so to seštevki vseh skupaj, brez imen.';
  @override
  String get statisticsRecord => 'Beleži';
  @override
  String get statisticsPrevious => 'Prejšnje obdobje';
  @override
  String get statisticsNext => 'Naslednje obdobje';
  @override
  String get homeTileActivity => 'Dejavnost';
  @override
  String get statisticsThisWeek => 'Ta teden';
  @override
  String get studyStatsRecorded => 'Kartice, ponovljene v zadnjih 14 dneh';
  @override
  String get statisticsGoals => 'Cilji';
  @override
  String get statisticsGoalsHint =>
      'Prikazani na strani Statistika in na ploščici Dejavnost. Brez obvestil';
  @override
  String get statisticsGoalBooks => 'Knjig na leto';
  @override
  String get statisticsGoalMinutes => 'Minut branja na dan';
  @override
  String statisticsBooksIn(String year) => 'Knjige v letu $year';
  @override
  String get statisticsReadToday => 'Prebrano danes';
  @override
  String statisticsOf(String done, String goal) => '$done od $goal';
  @override
  String get statisticsGoalNeedsReading => 'Potrebno je beleženje časa branja';
  @override
  String get featureAboutStatistics =>
      'Opravljene naloge, dnevi v dnevniku, prebrane knjige ter čas in '
      'besede, ki jih dovolite šteti';
  @override
  String get featureOffStatistics =>
      'Izklopljeno: brez strani in nič se ne beleži. Kar je '
      'zabeleženo, ostane';
  @override
  String get settingsWordsStatistics =>
      'dejavnost, sledenje, čas branja, besede, zasebnost';
  @override
  String get settingsNewCardsPerDay => 'Novih kartic na dan';
  @override
  String get settingsNewCardsPerDayHint =>
      'Na kupček. 0 ne prikaže novih kartic.';
  @override
  String get settingsSuspendLeeches => 'Začasno ustavi težke kartice';
  @override
  String settingsSuspendLeechesHint(int lapses) =>
      'Kartica, ki ste jo pozabili $lapses-krat, se ne prikazuje več.';
  @override
  String get settingsStudyStartOver => 'Začni znova';
  @override
  String get settingsResetAllReviews => 'Ponastavi vsa ponavljanja';
  @override
  String get resetAllReviewsTitle => 'Ponastavim vsa ponavljanja?';
  @override
  String get resetAllReviewsBody =>
      'Vsaka kartica vsakega kupčka spet postane nova. Noben zapisek se ne '
      'spremeni.';
  @override
  String get makeFlashcardsTitle => 'Ustvari kartice';
  @override
  String get makeFlashcardsDeck => 'Kupček';
  @override
  String get makeFlashcardsDeckHint =>
      'Kategorije, ločene z /. Prazno: Brez kategorije.';
  @override
  String get makeFlashcardsWrites => 'Zapiše se v frontmatter';
  @override
  String makeFlashcardsAction(int count) => 'Ustvari kartic: $count';
  @override
  String get makeFlashcardsNone =>
      'Ta zapisek nima tabele, vrstice :: ali poudarka, iz katerih bi nastale '
      'kartice.';
  @override
  String get commandNeedPlainNote => 'Zahteva odprt zapisek brez vrste';
  @override
  String get commandNeedEditorOpen => 'Zahteva zapisek, odprt v urejevalniku';
  @override
  String get studyNothingToday => 'Danes ni ničesar za učenje';
  @override
  String get featureNameKanban => 'Kanban table';
  @override
  String get newKanbanHere => 'Nova kanban tabla sem';
  @override
  String get newKanbanTitle => 'Nova kanban tabla';
  @override
  String get newKanbanDefault => 'Moja tabla';
  @override
  String get featureNameWhiteboards => 'Table';
  @override
  String get featureAboutWhiteboards => 'Prosta površina kartic in puščic';
  @override
  String get featureNameProjects => 'Projekti';
  @override
  String get featureAboutProjects =>
      'Romani in druga dela z lastnimi vrstami zapiskov';
  @override
  String get novelType => 'Roman';
  @override
  String get novelManuscript => 'Rokopis';
  @override
  String get novelScenes => 'Prizori';
  @override
  String get novelCharacters => 'Liki';
  @override
  String get novelWorld => 'Svet';
  @override
  String get novelScene => 'Prizor';
  @override
  String get novelCharacter => 'Lik';
  @override
  String get novelPlace => 'Kraj';
  @override
  String get novelEvent => 'Dogodek';
  @override
  String get newProjectTitle => 'Nov projekt';
  @override
  String get projectMakeFolder => 'Spremeni to mapo v projekt';
  @override
  String get projectFolderTaken => 'Tu že obstaja nekaj s tem imenom';
  @override
  String get projectTypeEmpty => 'Prazen';
  @override
  String get projectTypeEmptyAbout => 'Zapisek projekta in nič drugega';
  @override
  String get projectTypeNovelAbout =>
      'Prizori, liki, kraji, dogodki in rokopis';
  @override
  String get courseType => 'Tečaj';
  @override
  String get projectTypeCourseAbout => 'Lekcije, naloge, teme in gradiva';
  @override
  String get researchType => 'Raziskava';
  @override
  String get projectTypeResearchAbout => 'Vprašanja, viri, poskusi in osnutki';
  @override
  String get thesisType => 'Zaključno delo';
  @override
  String get projectTypeThesisAbout => 'Vprašanja, viri, poskusi in rokopis';
  @override
  String get softwareType => 'Programska oprema';
  @override
  String get projectTypeSoftwareAbout => 'Odločitve, različice, dela in težave';
  @override
  String get softwareBody => 'Kaj program počne, in za koga.';
  @override
  String get softwareDecision => 'Odločitev';
  @override
  String get softwareDecisions => 'Odločitve';
  @override
  String get softwareVersions => 'Različice';
  @override
  String get softwareWork => 'Delo';
  @override
  String get softwareWorks => 'Dela';
  @override
  String get softwareProblem => 'Težava';
  @override
  String get softwareProblems => 'Težave';
  @override
  String get softwareTaken => 'Sprejeta dne';
  @override
  String get softwareWhy => 'Zakaj';
  @override
  String get softwareProposed => 'Predlagana';
  @override
  String get softwareInForce => 'Velja';
  @override
  String get softwareSuperseded => 'Presežena';
  @override
  String get softwareReplaces => 'Nadomešča';
  @override
  String get softwareReleaseDay => 'Dan izida';
  @override
  String get softwarePlanned => 'Načrtovana';
  @override
  String get softwareReleased => 'Izdana';
  @override
  String get softwareSeverity => 'Resnost';
  @override
  String get softwareSevere => 'Huda';
  @override
  String get softwareMedium => 'Srednja';
  @override
  String get softwareMinor => 'Blaga';
  @override
  String get softwareOpen => 'Odprta';
  @override
  String get softwareSolved => 'Rešena';
  @override
  String get softwareRejected => 'Zavrnjene možnosti';
  @override
  String get softwareNews => 'Novosti';
  @override
  String get softwareRepeat => 'Kako jo ponoviti';
  @override
  String get softwareCause => 'Vzrok';
  @override
  String get softwareOpenProblems => 'Odprte težave';
  @override
  String get softwareDecided => 'Veljavne odločitve';
  @override
  String get softwareUnexplained => 'Odločitve brez razloga';
  @override
  String get researchBody => 'Kaj želiš ugotoviti, in zakaj.';
  @override
  String get researchQuestions => 'Vprašanja';
  @override
  String get researchSource => 'Vir';
  @override
  String get researchSources => 'Viri';
  @override
  String get researchExperiment => 'Poskus';
  @override
  String get researchExperiments => 'Poskusi';
  @override
  String get researchDraft => 'Osnutek';
  @override
  String get researchDrafts => 'Osnutki';
  @override
  String get researchOpen => 'Odprto';
  @override
  String get researchPartly => 'Delno';
  @override
  String get researchSettled => 'Rešeno';
  @override
  String get researchAnswer => 'Dosedanji odgovor';
  @override
  String get researchAgainst => 'Nasprotuje';
  @override
  String get researchToRead => 'Za branje';
  @override
  String get researchRead => 'Prebran';
  @override
  String get researchStart => 'Začetek';
  @override
  String get researchEnd => 'Konec';
  @override
  String get researchToPrepare => 'Za pripravo';
  @override
  String get researchConcluded => 'Zaključen';
  @override
  String get researchResult => 'Rezultat';
  @override
  String get researchCited => 'Citirani viri';
  @override
  String get researchToWrite => 'Za pisanje';
  @override
  String get researchWriting => 'V pisanju';
  @override
  String get researchRevising => 'V pregledu';
  @override
  String get researchFinished => 'Končan';
  @override
  String get researchMethod => 'Metoda';
  @override
  String get researchObservations => 'Opažanja';
  @override
  String get researchUnderWay => 'Poskusi v teku';
  @override
  String get researchOpposing => 'Nasprotujoči viri';
  @override
  String get researchUnasked => 'Poskusi brez vprašanja';
  @override
  String get courseBody => 'O čem je tečaj.';
  @override
  String get courseProgress => 'Napredek';
  @override
  String get courseNext => 'Naslednje naloge';
  @override
  String get courseReview => 'Za ponovitev';
  @override
  String get courseLesson => 'Lekcija';
  @override
  String get courseLessons => 'Lekcije';
  @override
  String get courseAssignment => 'Naloga';
  @override
  String get courseAssignments => 'Naloge';
  @override
  String get courseTopic => 'Tema';
  @override
  String get courseTopics => 'Teme';
  @override
  String get courseMaterial => 'Gradivo';
  @override
  String get courseMaterials => 'Gradiva';
  @override
  String get courseDue => 'Rok';
  @override
  String get courseToAttend => 'Še čaka';
  @override
  String get courseAttended => 'Opravljena';
  @override
  String get courseReviewed => 'Ponovljena';
  @override
  String get courseDoing => 'V teku';
  @override
  String get courseHandedIn => 'Oddana';
  @override
  String get courseGrade => 'Ocena';
  @override
  String get courseUnderstood => 'Razumljeno';
  @override
  String get courseNo => 'Ne';
  @override
  String get coursePartly => 'Delno';
  @override
  String get courseYes => 'Da';
  @override
  String get courseNeeds => 'Prej je treba';
  @override
  String get projectTypeOwnAbout => 'Iz vaših predlog';
  @override
  String get projectWillCreate => 'Ustvarjeno bo';
  @override
  String projectWordsOf(int words, int goal) => '$words od $goal besed';
  @override
  String get projectsEmpty => 'Projektov še ni';
  @override
  String get projectsEmptyHint =>
      'Projekt drži skupaj zapiske enega dela: roman s prizori, liki in kraji';
  @override
  String get projectsFolderTitle => 'Mapa za projekte';
  @override
  String get projectsFolderSubtitle => 'Novi projekti';
  @override
  String sheetNoTemplate(String kind) =>
      'Vrsta projekta nima predloge za „$kind”';
  @override
  String get sheetBrokenTemplate =>
      'Polj te vrste zapiska ni mogoče prebrati iz predloge';
  @override
  String get sheetOpenTemplate => 'Odpri predlogo';
  @override
  String get manuscriptColumns => 'Stolpci';
  @override
  String get manuscriptList => 'Seznam';
  @override
  String get manuscriptOrder => 'Razvrsti po';
  @override
  String get manuscriptGroup => 'Združi po';
  @override
  String get manuscriptNoGroup => 'Brez skupin';
  @override
  String get manuscriptChapter => 'Poglavje';
  @override
  String get manuscriptWords => 'Besede';
  @override
  String get manuscriptAddChapter => 'Dodaj poglavje';
  @override
  String get manuscriptChapterHint => 'Naslov poglavja';
  @override
  String get manuscriptDeleteChapter => 'Izbriši poglavje';
  @override
  String get manuscriptTakeOut => 'Vzemi iz knjige';
  @override
  String get manuscriptNotPlaced => 'Neumeščeni';
  @override
  String get manuscriptNotPlacedAbout =>
      'Zapiski projekta, ki jih ne navaja nobeno poglavje';
  @override
  String get showManuscriptTooltip => 'Pokaži rokopis';
  @override
  String get whiteboardFromProject => 'Iz projekta';
  @override
  String get whiteboardOnlyAbsent => 'Samo tisto, česar tu ni';
  @override
  String get whiteboardTurnInto => 'Spremeni v';
  @override
  String get whiteboardPlainNote => 'Navadna opomba';
  @override
  String get whiteboardLayOutScenes => 'Razporedi po poglavjih';
  @override
  String get overviewLast => 'Nadaljuj od tukaj';
  @override
  String get overviewChecks => 'Za urediti';
  @override
  String get overviewCustomise => 'Prilagodi';
  @override
  String get overviewAddPanel => 'Dodaj ploščo';
  @override
  String get overviewFromNotes => 'Iz zapiskov projekta';
  @override
  String get overviewFromScratch => 'Od začetka';
  @override
  String get overviewOwnView => 'Vaš pogled';
  @override
  String get overviewOwnText => 'Besedilo';
  @override
  String get overviewPresent => 'Je že tam';
  @override
  String get overviewStandard => 'Nazaj na standardni';
  @override
  String get overviewHalf => 'Pol širine';
  @override
  String get overviewFull => 'Vsa širina';
  @override
  String get viewEdit => 'Uredi pogled';
  @override
  String get viewInsert => 'Pogled na zapiske';
  @override
  String get viewHow => 'Kako jih prikazati';
  @override
  String get viewParts => 'Pripravljeni deli';
  @override
  String get viewCounts => 'Števila';
  @override
  String get viewHintTable =>
      'Vrstica za vsak zapisek, stolpec za vsako lastnost';
  @override
  String get viewHintCards => 'Kartica za vsak zapisek, s sliko, če jo ima';
  @override
  String get viewHintColumns =>
      'Tabla: kartica, premaknjena v drug stolpec, spremeni svoj zapisek';
  @override
  String get viewHintCounts => 'Koliko zapiskov ima vsako vrednost';
  @override
  String get viewHintProgress => 'Napisane besede glede na cilj';
  @override
  String get viewHintProjects => 'Projekti, ki so njegov del';
  @override
  String get viewHintChapters => 'Poglavja z njihovimi besedami';
  @override
  String get viewHintTimeline => 'Kaj se zgodi, v vrstnem redu dogajanja';
  @override
  String get viewHintChecks => 'Kaj je še treba urediti';
  @override
  String get viewWhich => 'Kateri zapiski';
  @override
  String get viewWhichHint =>
      'Ena vrsta ali več; brez izbire zapiski vseh vrst';
  @override
  String get viewAddCondition => 'Dodaj pogoj';
  @override
  String get viewIs => 'je';
  @override
  String get viewIsNot => 'ni';
  @override
  String get viewHas => 'obstaja';
  @override
  String get viewLacks => 'manjka';
  @override
  String get viewRest => 'Druge iskane besede';
  @override
  String get viewRestHint =>
      'Kot v iskalnem polju: #tag, modified:2026-11, rating:>=4';
  @override
  String get viewWhere => 'Kje iskati';
  @override
  String get viewHere => 'Ta projekt';
  @override
  String get viewEverywhere => 'Vsa knjižnica';
  @override
  String get viewSees => 'Kaj prikazati iz vsakega zapiska';
  @override
  String get viewSeesHint => 'V tem vrstnem redu; povlecite za premik';
  @override
  String get viewOrder => 'Združi in razvrsti';
  @override
  String get viewNoGroup => 'Brez skupin';
  @override
  String get viewNoSort => 'Kot jih najde iskanje';
  @override
  String get viewMost => 'Največ';
  @override
  String get viewGroupHint =>
      'En naslov, stolpec ali število za vsako vrednost';
  @override
  String get viewShowText => 'Pokaži besedilo v zapisku';
  @override
  String get viewFix => 'Popravi v urejevalniku';
  @override
  String get formatPanelNoView => 'Zunaj knjižnice ni zapiskov za prikaz';
  @override
  String get viewNoProject => 'Ta zapisek ni v nobenem projektu.';
  @override
  String get projectTypesTitle => 'Vrste projektov';
  @override
  String get projectTypesAbout =>
      'Že napisani zapiski se ne prepišejo: lastnost, odstranjena tukaj, v '
      'njih ostane.';
  @override
  String get projectOverview => 'Pregled';
  @override
  String get typeOverviewAbout =>
      'Vsak nov projekt te vrste se začne s temi ploščami. Obstoječi projekti '
      'ostanejo, kakršni so.';
  @override
  String get typeOverviewNotesOf => 'Z zapiski projekta';
  @override
  String get kindNewAbout =>
      'Vrsta zapiska ima svoje lastnosti, kot ima prizor stanje. Dodate jih '
      'pozneje.';
  @override
  String get kindOne => 'Eden se imenuje';
  @override
  String get kindOneHint => 'Ime gumba, ki ga ustvari.';
  @override
  String get kindMany => 'Več se jih imenuje';
  @override
  String get kindManyHint => 'Ime njihove mape in plošče.';
  @override
  String get kindInOverview => 'Pokaži jih v pregledu';
  @override
  String get kindInOverviewHint => 'Plošča v novih projektih te vrste.';
  @override
  String get kindInProjects => 'Tudi v projektih, ki jih že imate';
  @override
  String get kindInProjectsHint => 'Plošča gre na konec njihovega pregleda.';
  @override
  String get fieldNameHint => 'To, kar berete na listu zapiska.';
  @override
  String get fieldTextHint => 'Nekaj besed, kot jih zapišete.';
  @override
  String get fieldNumberHint => 'Število, za primerjavo in razvrščanje.';
  @override
  String get fieldDateHint => 'Dan v koledarju.';
  @override
  String get fieldStoryDateHint => 'Dan zgodbe, v njenem koledarju.';
  @override
  String get fieldBooleanHint => 'Da ali ne, s potrditvenim poljem.';
  @override
  String get fieldPictureHint => 'Slika iz knjižnice, prikazana na listu.';
  @override
  String get fieldFileHint => 'Datoteka iz knjižnice, odprta z lista.';
  @override
  String get fieldChoiceHint =>
      'Za stanje, vlogo, prednost: vedno enake vrednosti, ki se štejejo in '
      'postavijo v stolpce.';
  @override
  String get fieldLinkHint => 'Drug zapisek, na en dotik.';
  @override
  String get fieldLinksHint => 'Več zapiskov, vsak na en dotik.';
  @override
  String get fieldChoicesHint =>
      'Stolpci in štetja sledijo temu vrstnemu redu.';
  @override
  String get fieldChoiceAdd => 'Dodaj vrednost';
  @override
  String get fieldListHint => 'Ob naslovu, na seznamu zapiskov.';
  @override
  String get fieldTimelineHint => 'Na kartici svojega dne: potrebuje datum.';
  @override
  String get fieldWhiteboardHint => 'Pod naslovom, ko je zapisek na tabli.';
  @override
  String get fieldSheetHint => 'Na listu zapiska je vedno vidna.';
  @override
  String get fieldExample => 'Kako je videti v zapisku';
  @override
  String get fieldWritten => 'Kako je zapisano v zapisku';
  @override
  String get typeIntro => 'Kaj je vrsta projekta?';
  @override
  String get typeIntroOverview => 'Plošče, s katerimi se odpre nov projekt.';
  @override
  String get typeIntroKinds => 'Vrste zapiskov';
  @override
  String get typeIntroKindsHint =>
      'Prizori, liki, kraji: tisti, ki jih potrebujete.';
  @override
  String get typeIntroFieldsHint =>
      'Kaj si o vsakem zapišete in kje je to vidno.';
  @override
  String get guideOpen => 'Odpri vodnik';
  @override
  String get projectKindAdd => 'Dodaj vrsto zapiska';
  @override
  String get projectTypeNews => 'Novo v vrsti aplikacije';
  @override
  String get projectTypeNewsAbout =>
      'Ta vrsta je kopija. Označeno se ji doda, nič drugega se ne spremeni.';
  @override
  String get fieldStoryDate => 'datum v zgodbi';
  @override
  String get fieldPicture => 'slika';
  @override
  String get fieldFile => 'datoteka';
  @override
  String get fileFromDevice => 'Iz te naprave…';
  @override
  String get fieldChoice => 'izbira';
  @override
  String get fieldLink => 'povezava do zapiska';
  @override
  String get fieldLinks => 'povezave do zapiskov';
  @override
  String get fieldChoices => 'Vrednosti, ena na vrstico';
  @override
  String get fieldLinkAny => 'Kateri koli zapisek';
  @override
  String get fieldShownIn => 'Prikazana tudi v';
  @override
  String get fieldRenameNotes => 'Jo preimenujem tudi v zapiskih?';
  @override
  String get projectPartOf => 'Del projekta';
  @override
  String get overviewMisplaced => 'Del samega sebe ali projekta, ki ga ni';
  @override
  String get overviewLoose => 'Zapiski zunaj poglavij';
  @override
  String get overviewAlone => 'Liki brez prizora';
  @override
  String get manuscriptSceneTitles => 'Naslovi zapiskov';
  @override
  String get manuscriptGone => 'Zapiski, ki jih ni več';
  @override
  String get storyRealCalendar => 'Pravi koledar';
  @override
  String get storyNewCalendar => 'Nov koledar';
  @override
  String get storyMainCalendar => 'Glavni koledar';
  @override
  String get storyMakeMain => 'Nastavi kot glavni koledar';
  @override
  String get storyOtherCalendar =>
      'Način za branje in vnos datuma: zapiski ohranijo datum glavnega '
      'koledarja.';
  @override
  String get storyMonths => 'Meseci';
  @override
  String get storyAddMonth => 'Dodaj mesec';
  @override
  String get storyMonthBroken => 'Manjka število dni';
  @override
  String get storyDays => 'Dnevi';
  @override
  String get storyLeapDays => 'Prestopni dnevi';
  @override
  String get storyLeapEvery => 'Na koliko let';
  @override
  String get storyWeek => 'Dnevi v tednu';
  @override
  String get storyEra => 'Za letom';
  @override
  String get storyEraBefore => 'Pred prvim letom';
  @override
  String get storyFirstDay => 'Njegov prvi dan je';
  @override
  String get storySharedDay => 'Navedi skupni dan';
  @override
  String get storySameDays => 'Isti dnevi v obeh';
  @override
  String get storyTime => 'Čas';
  @override
  String get storyOutside => 'Datumi, ki jih koledar nima';
  @override
  String get storyDatesMoved => 'Ti datumi bi pomenili drug dan';
  @override
  String get storyDatesLeave => 'Pusti datume';
  @override
  String get storyDatesMove => 'Premakni datume';
  @override
  String get timelineTitle => 'Časovnica';
  @override
  String get timelineChronology => 'Kronologija';
  @override
  String get timelinePlot => 'Zgodba';
  @override
  String get timelineCompact => 'Strnjeno';
  @override
  String get timelineToScale => 'V merilu';
  @override
  String get timelineOutOfOrder => 'Povedano zunaj zaporedja';
  @override
  String get timelineNoDate => 'Brez datuma';
  @override
  String get timelineAbout =>
      'Dajte zapisku datum in bo tukaj, v zaporedju, kot se stvari zgodijo.';
  @override
  String get timelineChanged =>
      'Ni izvedeno: zapisek se je spremenil. Poskusite znova.';
  @override
  String get timelineBoth => 'Kronologija in zgodba';
  @override
  String get timelinePresent => 'Prisoten';
  @override
  String get timelineTwice => 'V dveh prizorih hkrati';
  @override
  String get timelineSetTime => 'Nastavi uro';
  @override
  String get timelineRows => 'Vrstice…';
  @override
  String get timelineAllRows => 'Vse';
  @override
  String get novelUntil => 'Do';
  @override
  String get novelWhen => 'Kdaj';
  @override
  String get novelPov => 'Zorni kot';
  @override
  String get novelStatus => 'Stanje';
  @override
  String get novelPortrait => 'Portret';
  @override
  String get novelRole => 'Vloga';
  @override
  String get novelAge => 'Starost';
  @override
  String get novelBorn => 'Rojstvo';
  @override
  String get novelHome => 'Prebiva v';
  @override
  String get novelWants => 'Želi';
  @override
  String get novelFears => 'Se boji';
  @override
  String get novelTies => 'Vezi';
  @override
  String get novelPicture => 'Slika';
  @override
  String get novelIdea => 'Zamisel';
  @override
  String get novelDraft => 'Osnutek';
  @override
  String get novelRevision => 'Predelava';
  @override
  String get novelDone => 'Končano';
  @override
  String get novelProtagonist => 'Protagonist';
  @override
  String get novelAlly => 'Zaveznik';
  @override
  String get novelAntagonist => 'Antagonist';
  @override
  String get novelSpeaks => 'Kako govori';
  @override
  String get novelChanges => 'Kaj se spremeni';
  @override
  String templateProblemFieldEmpty(String name) =>
      '„$name” potrebuje pod seboj nastavitve, na primer label: Ime';
  @override
  String templateProblemFieldKind(String name, String kinds) =>
      'neznana vrsta polja „$name”; vrste so: $kinds';
  @override
  String templateProblemFieldSetting(String name, String settings) =>
      'neznana nastavitev „$name”; polje ima: $settings';
  @override
  String get templateProblemFieldChoice =>
      'choice: potrebuje seznam, na primer [a, b]';
  @override
  String get newWhiteboardHere => 'Nova tabla tukaj';
  @override
  String get newWhiteboardTitle => 'Nova tabla';
  @override
  String get newWhiteboardDefault => 'Moja tabla';
  @override
  String get whiteboardChangedSize => 'Spremenjena velikost';
  @override
  String get whiteboardChangedText => 'Spremenjeno besedilo';
  @override
  String get whiteboardChangedColor => 'Spremenjena barva';
  @override
  String get whiteboardChangedName => 'Preimenovano';
  @override
  String get whiteboardChangedFile => 'Druga datoteka';
  @override
  String get whiteboardChangedPart => 'Drug del datoteke';
  @override
  String get whiteboardChangedAddress => 'Drug naslov';
  @override
  String get whiteboardChangedBackground => 'Spremenjeno ozadje';
  @override
  String get whiteboardChangedKind => 'Druga vrsta kartice';
  @override
  String get whiteboardChangedOther => 'Spremenjene druge podrobnosti';
  @override
  String get whiteboardChangedLabel => 'Spremenjena oznaka';
  @override
  String get whiteboardChangedCards => 'Med drugimi karticami';
  @override
  String get whiteboardChangedEnds => 'Spremenjene strani ali konca';
  @override
  String get whiteboardEmpty => 'Ta tabla je prazna.';
  @override
  String get whiteboardUnreadable => 'Te table ni bilo mogoče prebrati.';
  @override
  String whiteboardKeptTwice(String name) =>
      '»$name«: besedilo je bilo spremenjeno na dveh mestih. Ohranjeni sta obe '
      'različici, druga ob drugi.';
  @override
  String get whiteboardChangedOnDisk =>
      'Drug program je spremenil to tablo. Tista različica je shranjena v '
      'zgodovini.';
  @override
  String get whiteboardSaveFailed =>
      'Table ni bilo mogoče shraniti. Niman bo poskusil znova.';
  @override
  String get whiteboardGone =>
      'Te table ni več na disku. Njena vsebina ostane tukaj.';
  @override
  String get whiteboardSaveAgain => 'Shrani znova';
  @override
  String get whiteboardAddText => 'Dodaj besedilno kartico';
  @override
  String get whiteboardFit => 'Prilagodi zaslonu';
  @override
  String get whiteboardCards => 'Kartice';
  @override
  String get whiteboardArrows => 'Puščice';
  @override
  String get whiteboardTurnUndoNotice =>
      'Kartica je spet besedilo; opomba ostane v knjižnici.';
  @override
  String get whiteboardIdTwice =>
      'Ni spremenjeno: druga kartica ali puščica v datoteki ima isti id.';
  @override
  String get whiteboardOutsideGroups => 'Zunaj skupin';
  @override
  String get whiteboardNoteMissing => 'Opombe ni mogoče najti';
  @override
  String get whiteboardLookFor => 'Poišči jo';
  @override
  String whiteboardInGroup(String group) => 'V skupini: $group';
  @override
  String whiteboardArrowTo(String names) => 'Puščica do: $names';
  @override
  String whiteboardArrowFrom(String names) => 'Puščica od: $names';
  @override
  String whiteboardArrowBoth(String names) => 'Puščica v obe smeri: $names';
  @override
  String whiteboardArrowLine(String names) => 'Črta do: $names';
  @override
  String get whiteboardConnectCard => 'Poveži z drugo kartico';
  @override
  String get whiteboardMoveToGroup => 'Premakni v drugo skupino';
  @override
  String get whiteboardAddToGroup => 'Dodaj kartico sem';
  @override
  String get whiteboardAddHere => 'Dodaj na sredino zaslona';
  @override
  String get whiteboardAddLibraryNote => 'Opomba ali datoteka iz knjižnice';
  @override
  String get whiteboardAddSystemFile => 'Slika ali datoteka';
  @override
  String get whiteboardAddFromLibrary => 'Dodaj opombo ali datoteko';
  @override
  String get whiteboardFindFile => 'Išči opombe in datoteke';
  @override
  String get whiteboardAlreadyHere => 'Že na tej tabli';
  @override
  String get whiteboardEditText => 'Uredi besedilo';
  @override
  String get whiteboardFileMissing => 'Datoteke ni mogoče najti';
  @override
  String get whiteboardKindText => 'Besedilo';
  @override
  String get whiteboardKindNote => 'Opomba';
  @override
  String get whiteboardKindPicture => 'Slika';
  @override
  String get whiteboardKindBook => 'Knjiga';
  @override
  String get whiteboardKindPdf => 'PDF';
  @override
  String get whiteboardKindComic => 'Strip';
  @override
  String get whiteboardKindAudio => 'Zvok';
  @override
  String get whiteboardKindVideo => 'Video';
  @override
  String get whiteboardKindWhiteboard => 'Tabla';
  @override
  String get whiteboardKindFile => 'Datoteka';
  @override
  String get whiteboardKindPage => 'Spletna stran';
  @override
  String get whiteboardKindGroup => 'Skupina';
  @override
  String get whiteboardKindOther => 'Kartica';
  @override
  String get whiteboardEmptyText => 'Prazno besedilo';
  @override
  String get whiteboardUnnamedGroup => 'Skupina brez imena';
  @override
  String get whiteboardOpenAddressTitle => 'Odprem z drugo aplikacijo?';
  @override
  String get whiteboardOpenAddressBody =>
      'Ta naslov ni spletna stran. Odprla ga bo druga aplikacija:';
  @override
  String get whiteboardConnectPrompt => 'Tapnite kartico, do katere vodi';
  @override
  String get whiteboardAddCard => 'Dodaj';
  @override
  String get whiteboardGroupName => 'Ime skupine';
  @override
  String get whiteboardArrowLabel => 'Oznaka puščice';
  @override
  String whiteboardArrowFromTo(String from, String to) =>
      'Puščica: »$from« → »$to«';
  @override
  String get whiteboardArrowHeadStart => 'Konica na začetku';
  @override
  String get whiteboardArrowHeadEnd => 'Konica na koncu';
  @override
  String get whiteboardConnect => 'Poveži';
  @override
  String whiteboardConnectFrom(String name) => 'Od: »$name«';
  @override
  String get whiteboardBringToFront => 'Postavi v ospredje';
  @override
  String get whiteboardSendToBack => 'Postavi v ozadje';
  @override
  String get whiteboardTurnIntoNote => 'Spremeni v opombo';
  @override
  String get whiteboardCopyCards => 'Kopiraj kartice';
  @override
  String get whiteboardPaste => 'Prilepi';
  @override
  String get whiteboardColorCyan => 'Cijan';
  @override
  String get whiteboardChooseText => 'Izberi besedilo';
  @override
  String whiteboardTextsTwice(int count) =>
      'Dvakrat ohranjena besedila: $count';
  @override
  String whiteboardChosen(int count) => 'Izbrano: $count';
  @override
  String get whiteboardFirstText => 'Prvo besedilo';
  @override
  String get whiteboardSecondText => 'Drugo besedilo';
  @override
  String get whiteboardMergedAlready => 'Že združeno';
  @override
  String get whiteboardFromElsewhere => 'Od drugod';
  @override
  String get whiteboardExportPdf => 'Izvozi kot PDF';
  @override
  String get whiteboardZoomTo100 => 'Povečava na 100 %';
  @override
  String get whiteboardNameNewNote => 'Ime opombe';
  @override
  String get whiteboardWebAddress => 'Naslov strani';
  @override
  String get whiteboardSelectionLabel => 'Kaj je izbrano';
  @override
  String get kanbanColumnTodo => 'Za narediti';
  @override
  String get kanbanColumnDoing => 'V teku';
  @override
  String get kanbanColumnDone => 'Opravljeno';
  @override
  String get showKanbanTooltip => 'Pokaži tablo';
  @override
  String get kanbanAddCard => 'Dodaj kartico';
  @override
  String get kanbanAddColumn => 'Dodaj stolpec';
  @override
  String get kanbanCardHint => 'Naslov kartice';
  @override
  String get kanbanColumnHint => 'Ime stolpca';
  @override
  String get kanbanCardActions => 'Dejanja kartice';
  @override
  String get kanbanColumnActions => 'Dejanja stolpca';
  @override
  String get kanbanDeleteColumn => 'Izbriši stolpec';
  @override
  String get kanbanMoveLeft => 'Premakni levo';
  @override
  String get kanbanMoveRight => 'Premakni desno';
  @override
  String get kanbanMoveUp => 'Premakni gor';
  @override
  String get kanbanMoveDown => 'Premakni dol';
  @override
  String kanbanCardLabel(int position, int total, String column) =>
      'Kartica $position od $total, stolpec $column';
  @override
  String kanbanMovedTo(String column, int position, int total) =>
      'Premaknjeno v $column, mesto $position od $total';
  @override
  String get kanbanMoveTo => 'Premakni v…';
  @override
  String get kanbanLongPressHint => 'Pridržite kartico, da jo premaknete';
  @override
  String get kanbanEmptyColumn => 'V tem stolpcu ni kartic';
  @override
  String get kanbanEditCard => 'Uredi kartico';
  @override
  String get kanbanSetLimit => 'Nastavi omejitev kartic…';
  @override
  String get kanbanClearLimit => 'Odstrani omejitev';
  @override
  String get kanbanLimitHint => 'Največ kartic v stolpcu';
  @override
  String get kanbanCollapseColumn => 'Strni stolpec';
  @override
  String get kanbanExpandColumn => 'Razširi stolpec';
  @override
  String get kanbanUnsorted => 'Brez stolpca';
  @override
  String get kanbanQueryNoColumns =>
      'Dodajte seznam columns: v frontmatter, da določite stolpce table.';
  @override
  String kanbanQueryEmpty(String tag) => 'Nobena beležka še nima oznake #$tag';
  @override
  String taskLinkOpenTooltip(String path) => 'Odpri $path';
  @override
  String get tasksForNoteTitle => 'Naloge za to opombo';
  @override
  String get tasksForNoteEmpty => 'Nobena naloga ne povezuje na to opombo';
  @override
  String get tasksForNoteNew => 'Nova naloga';
  @override
  String get tasksForNoteNewHere => 'Nova naloga za to opombo';
  @override
  String get moveToTasks => 'Premakni med naloge';
  @override
  String get moveToTasksConfirm => 'Premakni';
  @override
  String get movedToTasksOne => 'Premaknjeno med naloge';
  @override
  String movedToTasks(int n) => 'Premaknjeno med naloge: $n';
  @override
  String get moveToTasksHasSubItems =>
      'Ima podpostavke — najprej premaknite njih';
  @override
  String get moveToTasksNeedsItem =>
      'Postavite kazalko na postavko s potrditvenim poljem';
  @override
  String get moveToTasksSubtitle =>
      'Postavke s potrditvenim poljem spremeni '
      'v naloge in jih odstrani iz opombe';
  @override
  String get todoBlockTitle => 'Opravila';
  @override
  String get todoBlockLinkedHere => 'povezana sem';
  @override
  String todoBlockLinkedTo(String note) => 'povezana z $note';
  @override
  String todoBlockProject(String name) => 'projekt $name';
  @override
  String todoBlockContext(String name) => 'kontekst $name';
  @override
  String todoBlockTag(String name) => 'oznaka $name';
  @override
  String viewNot(String what) => 'ne $what';
  @override
  String viewWith(String what) => 's poljem »$what«';
  @override
  String viewWithout(String what) => 'brez polja »$what«';
  @override
  String get todoBlockDueOverdue => 'zamujena';
  @override
  String get todoBlockDueToday => 'rok danes';
  @override
  String todoBlockDueWithin(int days) => 'rok v naslednjih $days dneh';
  @override
  String todoBlockDueOn(String date) => 'rok $date';
  @override
  String todoBlockDueBetween(String from, String to) => 'rok od $from do $to';
  @override
  String todoBlockPriority(String range) => 'prioriteta $range';
  @override
  String get todoBlockDoneOnly => 'opravljena';
  @override
  String get todoBlockOpenAndDone => 'odprta in opravljena';
  @override
  String get todoBlockSortPriority => 'po prioriteti';
  @override
  String get todoBlockSortFile => 'po vrstnem redu datoteke';
  @override
  String todoBlockUnknownKey(String key) => 'Neznan ključ $key';
  @override
  String todoBlockUnknownKeySuggest(String key, String suggestion) =>
      'Neznan ključ $key — ste mislili $suggestion?';
  @override
  String todoBlockBadValue(String key, String value, String expected) =>
      'Vrednosti “$value” za $key ni mogoče prebrati. Pričakovano: $expected';
  @override
  String todoBlockMissingValue(String key) => '$key potrebuje vrednost';
  @override
  String get todoBlockNoColon => 'Pričakovano “ključ: vrednost”';
  @override
  String todoBlockRepeatedKey(String key) => '$key je naveden dvakrat';
  @override
  String todoBlockLine(int n) => 'Vrstica $n bloka';
  @override
  String todoBlockNoNote(String name) => 'Nobena beležka ne ustreza $name';
  @override
  String todoBlockSeveralNotes(String name) => 'Več beležk ustreza $name';

  // Recurring tasks (#1189): a rule in words, and the Repeat row.
  @override
  String recurDays(int n) => n == 1
      ? 'vsak dan'
      : (n % 100 == 2)
      ? 'vsaka $n dneva'
      : (n % 100 == 3 || n % 100 == 4)
      ? 'vsake $n dni'
      : 'vsakih $n dni';
  @override
  String recurWeeks(int n) => n == 1
      ? 'vsak teden'
      : (n % 100 == 2)
      ? 'vsaka $n tedna'
      : (n % 100 == 3 || n % 100 == 4)
      ? 'vsake $n tedne'
      : 'vsakih $n tednov';
  @override
  String recurMonths(int n) => n == 1
      ? 'vsak mesec'
      : (n % 100 == 2)
      ? 'vsaka $n meseca'
      : (n % 100 == 3 || n % 100 == 4)
      ? 'vsake $n mesece'
      : 'vsakih $n mesecev';
  @override
  String recurYears(int n) => n == 1
      ? 'vsako leto'
      : (n % 100 == 2)
      ? 'vsaki $n leti'
      : (n % 100 == 3 || n % 100 == 4)
      ? 'vsaka $n leta'
      : 'vsakih $n let';
  @override
  String recurBusinessDays(int n) => n == 1
      ? 'vsak delovni dan'
      : (n % 100 == 2)
      ? 'vsaka $n delovna dneva'
      : (n % 100 == 3 || n % 100 == 4)
      ? 'vsake $n delovne dni'
      : 'vsakih $n delovnih dni';
  @override
  String recurOnWeekdays(String rule, String days) => '$rule: $days';
  @override
  String recurNthWeekday(String rule, int nth, int weekday) {
    final i = nth == -1 ? 4 : nth - 1;
    final ord = (const <int>{3, 6, 7}.contains(weekday)
        ? const ['1.', '2.', '3.', '4.', 'zadnja']
        : const ['1.', '2.', '3.', '4.', 'zadnji'])[i];
    return '$rule, $ord ${weekdayNames[weekday - 1]}';
  }

  @override
  String recurFromDue(String rule) => '$rule, od roka';
  @override
  String get todoRepeat => 'Ponavljanje';
  @override
  String get todoRepeatNever => 'Nikoli';
  @override
  String get todoRepeatCustom => 'Po meri…';
  @override
  String get recurEvery => 'Vsakih';
  @override
  String get recurUnitDays => 'Dnevi';
  @override
  String get recurUnitWeeks => 'Tedni';
  @override
  String get recurUnitMonths => 'Meseci';
  @override
  String get recurUnitYears => 'Leta';
  @override
  String get recurFromDueDate => 'Od roka';
  @override
  String get recurFromCompletion => 'Od dokončanja';

  @override
  String get settingsSectionDictionaries => 'Slovarji';

  @override
  String get dictionariesIntro =>
      'Pomeni se iščejo v slovarjih, shranjenih v tej napravi, po en za '
      'jezik. Iskanje nikoli ne gre prek spleta.';

  @override
  String get dictionariesInstalled => 'Nameščeni';

  @override
  String get dictionariesDownload => 'Prenesi slovar';

  @override
  String get dictionariesSearchHint => 'Poišči jezik';

  @override
  String get dictionariesNoneInstalled => 'Noben slovar še ni nameščen.';

  @override
  String get dictionariesUnavailable =>
      'Za prenos še ni na voljo nobenega slovarja.';

  @override
  String get dictionariesNoMatch => 'Nobeden jezik ne ustreza iskanju.';

  @override
  String get dictionariesAllInstalled =>
      'Vsi razpoložljivi slovarji so nameščeni.';

  @override
  String dictionaryDefinitions(String language) => 'Definicije: $language';

  @override
  String dictionaryServes(String languages) => 'Za: $languages';

  @override
  String dictionaryDeleteTitle(String language) => 'Izbrišem slovar $language?';

  @override
  String dictionaryDeleteBody(String size) =>
      'Sprosti $size. Lahko ga znova prenesete.';

  @override
  String get dictionaryUnpacking => 'Razpakiranje …';

  @override
  String dictionaryIndexing(int percent) => 'Gradnja kazala … $percent %';

  @override
  String dictionaryUnusable(String reason) => 'Ni mogoče uporabiti: $reason';

  @override
  String dictionaryRemoveFailed(String language, String reason) =>
      'Slovarja $language ni bilo mogoče izbrisati: $reason';

  @override
  String get dictionaryPdfLanguageTitle => 'Jezik PDF-ja';

  @override
  String get dictionaryPdfLanguageNote =>
      'PDF ne pove, v katerem jeziku je, zato se uporabi prvi črkovalni '
      'jezik knjižnice, dokler ga ne spremenite v plošči pomenov. Izbira se '
      'za to datoteko ohrani.';

  @override
  String get dictionaryNotice =>
      'Slovarji so v podatkovni mapi aplikacije, ne v knjižnici: ne '
      'sinhronizirajo se in niso zapiski. Kazalo slovarja se po izbrisu samo '
      'znova zgradi.';

  @override
  String get dictionaryLicense =>
      'Besedila iz Wiktionary, CC BY-SA 4.0 in GFDL, pridobljena z '
      'wiktextract.';

  @override
  String dictionaryIndexFailed(String reason) =>
      'Kazala ni bilo mogoče zgraditi: $reason';

  // Look up (#1383).
  @override
  String get lookUpAction => 'Poišči';

  @override
  String get lookUpSelectWord => 'Izberite besedo, da jo poiščete';

  @override
  String get lookUpCopy => 'Kopiraj razlago';

  @override
  String get lookUpAnnotate => 'Dodaj razlago kot opombo';

  @override
  String get lookUpLanguageTitle => 'Išči v jeziku';

  @override
  String get lookUpBack => 'Nazaj na prejšnje iskanje';

  @override
  String lookUpFromForm(String form) => 'Iz oblike „$form“';

  @override
  String lookUpFromFormTags(String form, String tags) =>
      'Iz oblike „$form“, $tags';

  @override
  String lookUpFormOf(String tags, String lemma) =>
      'Oblika besede „$lemma“ ($tags)';

  @override
  String lookUpFormOfPlain(String lemma) => 'Oblika besede „$lemma“';

  @override
  String get lookUpForms => 'Oblike';

  @override
  String lookUpAlsoSpelled(String spelling) => 'Zapisano tudi „$spelling“';

  @override
  String get lookUpDefinitionEnglish => 'Definicija v angleščini';

  @override
  String get lookUpDidYouMean => 'Ste mislili';

  @override
  String get lookUpNearby => 'Bližnja gesla';

  @override
  String lookUpNoDefinition(String language) => '$language · brez razlage';

  @override
  String lookUpNotFound(String language) =>
      'Slovar: $language – za to ni gesla, prav tako ni oblike, iz katere bi '
      'ga lahko izpeljali.';

  @override
  String lookUpNoPack(String language) =>
      'Slovar: $language – na tej napravi ni na voljo.';

  @override
  String lookUpDownloadPack(String language, String size) =>
      'Prenesi $language · $size';

  @override
  String get lookUpOrChangeLanguage => 'ali zamenjaj jezik';

  @override
  String lookUpNoPackOffered(String language) =>
      'Slovar: $language – še ni na voljo za prenos.';

  @override
  String lookUpUnavailable(String language) =>
      'Slovar: $language – ni mogoče uporabiti.';

  @override
  String get lookUpOpenSettings => 'Odpri slovarje v nastavitvah';

  @override
  Map<String, String> get lookUpGrammar => const {
    'noun': 'samostalnik',
    'name': 'lastno ime',
    'verb': 'glagol',
    'adj': 'pridevnik',
    'adv': 'prislov',
    'pron': 'zaimek',
    'det': 'določilnik',
    'prep': 'predlog',
    'postp': 'poimenska predpozicija',
    'conj': 'veznik',
    'intj': 'medmet',
    'num': 'števnik',
    'article': 'člen',
    'particle': 'členek',
    'prefix': 'predpona',
    'suffix': 'pripona',
    'phrase': 'fraza',
    'proverb': 'pregovor',
    'abbrev': 'kratica',
    'contraction': 'skrčena oblika',
    'masculine': 'moški spol',
    'feminine': 'ženski spol',
    'neuter': 'srednji spol',
    'common': 'skupni spol',
    'singular': 'ednina',
    'plural': 'množina',
    'dual': 'dvojina',
    'first-person': '1. oseba',
    'second-person': '2. oseba',
    'third-person': '3. oseba',
    'present': 'sedanjik',
    'past': 'preteklik',
    'future': 'prihodnjik',
    'imperfect': 'imperfekt',
    'preterite': 'preterit',
    'participle': 'deležnik',
    'infinitive': 'nedoločnik',
    'gerund': 'glagolnik',
    'indicative': 'oznamovalni naklon',
    'subjunctive': 'konjunktiv',
    'conditional': 'pogojnik',
    'imperative': 'velelnik',
    'comparative': 'primernik',
    'superlative': 'presežnik',
    'diminutive': 'manjšalnica',
    'nominative': 'imenovalnik',
    'accusative': 'tožilnik',
    'genitive': 'rodilnik',
    'dative': 'dajalnik',
    'definite': 'določna oblika',
    'indefinite': 'nedoločna oblika',
    'active': 'tvorni način',
    'passive': 'trpni način',
    'alternative': 'druga oblika',
  };

  @override
  String get shortcutReaderSection => 'Branje knjig in datotek PDF';

  @override
  String get diagramBuilderTitleFlowchart => 'Nov diagram poteka';
  @override
  String get diagramBuilderTitleSequence => 'Nov diagram zaporedja';
  @override
  String get diagramBuilderTitlePie => 'Nov tortni diagram';
  @override
  String get diagramBuilderTitleMindMap => 'Nov miselni vzorec';
  @override
  String get diagramBuilderEditTitleMindMap => 'Uredi miselni vzorec';
  @override
  String diagramBuilderSummaryMindMap(int topics) =>
      'Miselni vzorec. Teme: $topics.';
  @override
  String get diagramBuilderAddTopicUnder => 'Dodaj temo pod to';
  @override
  String get diagramBuilderAddTopicBeside => 'Dodaj temo ob to';
  @override
  String get diagramBuilderDeleteTopicTitle => 'Izbrišem to temo?';
  @override
  String diagramBuilderDeleteTopicBody(int count) =>
      'Z brisanjem izbrišeš tudi teme pod njo: $count.';
  @override
  String get diagramBuilderShapePlain => 'Brez obrisa';
  @override
  String get diagramBuilderShapeCloud => 'Oblak';
  @override
  String get diagramBuilderShapeBang => 'Izbruh';
  @override
  String get diagramBuilderTitleGantt => 'Nov Ganttov diagram';
  @override
  String get diagramBuilderEditTitleGantt => 'Uredi Ganttov diagram';
  @override
  String diagramBuilderSummaryGantt(int tasks) =>
      'Ganttov diagram. Naloge: $tasks.';
  @override
  String get diagramBuilderEmptyGantt => 'Dodaj nalogo, da vidiš diagram.';
  @override
  String get diagramBuilderAddTask => 'Naloga';
  @override
  String get diagramBuilderAddTaskAfter => 'Dodaj nalogo za to';
  @override
  String get diagramBuilderTaskStarts => 'Začetek';
  @override
  String get diagramBuilderTaskEnds => 'Konec';
  @override
  String get diagramBuilderTaskPrevious => 'Ko se konča prejšnja';
  @override
  String get diagramBuilderTaskOnDate => 'Na datum';
  @override
  String diagramBuilderTaskUntil(String name) => 'Do začetka: $name';
  @override
  String get diagramBuilderTaskLasts => 'Traja';
  @override
  String get diagramBuilderTaskHours => 'Ure';
  @override
  String get diagramBuilderTaskMinutes => 'Minute';
  @override
  String diagramBuilderTaskDateInvalid(String format) =>
      'Zapiši ga kot $format';
  @override
  String get diagramBuilderTaskProgress => 'Napredek';
  @override
  String get diagramBuilderTaskPlanned => 'Načrtovana';
  @override
  String get diagramBuilderTaskActive => 'V teku';
  @override
  String get diagramBuilderTaskDone => 'Končana';
  @override
  String get diagramBuilderTaskCritical => 'Kritična';
  @override
  String get diagramBuilderTaskMilestone => 'Mejnik';
  @override
  String get diagramBuilderDaysOff => 'Prosti dnevi';
  @override
  String get diagramBuilderDayOff => 'Datum';
  @override
  String get diagramBuilderAxisFormat => 'Datumi na osi';
  @override
  String get diagramBuilderTitleTimeline => 'Nova časovnica';
  @override
  String get diagramBuilderEditTitleTimeline => 'Uredi časovnico';
  @override
  String diagramBuilderSummaryTimeline(int periods, int events) =>
      'Časovnica. Obdobja: $periods. Dogodki: $events.';
  @override
  String get diagramBuilderEmptyTimeline =>
      'Dodaj obdobje, da vidiš časovnico.';
  @override
  String get diagramBuilderAddPeriod => 'Obdobje';
  @override
  String get diagramBuilderDeletePeriodTitle => 'Izbrišem to obdobje?';
  @override
  String diagramBuilderDeletePeriodBody(int count) =>
      'Z brisanjem izbrišeš tudi njegove dogodke: $count.';
  @override
  String get diagramBuilderTitleState => 'Nov diagram stanj';
  @override
  String get diagramBuilderEditTitleState => 'Uredi diagram stanj';
  @override
  String diagramBuilderSummaryState(int states, int arrows) =>
      'Diagram stanj. Stanja: $states. Puščice: $arrows.';
  @override
  String get diagramBuilderEmptyState => 'Dodaj stanje, da vidiš diagram.';
  @override
  String diagramBuilderStatesTab(int count) => 'Stanja $count';
  @override
  String get diagramBuilderAddState => 'Stanje';
  @override
  String get diagramBuilderAddStateAfter => 'Dodaj stanje za tem';
  @override
  String get diagramBuilderAddStateBeside => 'Dodaj stanje ob tem';
  @override
  String get diagramBuilderShapeStart => 'Začetek';
  @override
  String get diagramBuilderShapeEnd => 'Konec';
  @override
  String get diagramBuilderShapeFork => 'Razcep ali združitev';
  @override
  String get diagramBuilderNoStates => 'Še ni stanj. Dodaj ga spodaj.';
  @override
  String get diagramBuilderNoStateArrows =>
      'Še ni puščic. Poveži dve stanji s Puščico.';
  @override
  String get diagramBuilderDeleteStateTitle => 'Izbrišem to stanje?';
  @override
  String diagramBuilderGroupStates(int count) => 'Stanja v skupini: $count';
  @override
  String get diagramBuilderNoStateGroups =>
      'Še ni skupin. Skupina je stanje, ki vsebuje druga.';
  @override
  String diagramBuilderNoteOn(String name) => 'Opomba k: $name';
  @override
  String get diagramBuilderClose => 'Zapri';
  @override
  String get diagramBuilderInsert => 'Vstavi';
  @override
  String get diagramBuilderDiscardTitle => 'Zavržem ta diagram?';
  @override
  String get diagramBuilderDiscardBody =>
      'Tega, kar si naredil tukaj, še ni v zapisku.';
  @override
  String get diagramBuilderDiscard => 'Zavrzi';
  @override
  String get diagramBuilderKeepEditing => 'Nadaljuj z urejanjem';
  @override
  String get diagramBuilderPreviewCaption =>
      'Nariše Niman, tako kot bo videti v zapisku';
  @override
  String get diagramBuilderMermaidText => 'Besedilo Mermaid';
  @override
  String get diagramBuilderFit => 'Prilagodi pogledu';
  @override
  String diagramBuilderSummaryFlowchart(int steps, int arrows) =>
      'Diagram poteka. Koraki: $steps. Puščice: $arrows.';
  @override
  String diagramBuilderSummarySequence(int participants, int items) =>
      'Diagram zaporedja. Udeleženci: $participants. Sporočila in opombe: '
      '$items.';
  @override
  String diagramBuilderSummaryPie(int slices) =>
      'Tortni diagram. Izseki: $slices.';
  @override
  String get diagramBuilderEmptyFlowchart =>
      'Dodaj korak, da se prikaže diagram poteka.';
  @override
  String get diagramBuilderEmptySequence =>
      'Dodaj udeleženca, da se prikaže diagram.';
  @override
  String get diagramBuilderEmptyPie =>
      'Dodaj izsek z vrednostjo nad nič, da se prikaže diagram.';
  @override
  String get diagramBuilderCannotDraw => 'Tega še ni mogoče narisati.';
  @override
  String get diagramBuilderMore => 'Več dejanj';
  @override
  String get diagramBuilderDragHandle => 'Povleci za spremembo vrstnega reda';
  @override
  String get diagramBuilderLabel => 'Oznaka';
  @override
  String get diagramBuilderText => 'Besedilo';
  @override
  String get diagramBuilderFrom => 'Od';
  @override
  String get diagramBuilderTo => 'Do';
  @override
  String get diagramBuilderTitle => 'Naslov';
  @override
  String get diagramBuilderShowValues => 'Pokaži vrednosti';
  @override
  String get diagramBuilderSlices => 'Izseki';
  @override
  String diagramBuilderTotal(String total) => 'Skupaj $total';
  @override
  String get diagramBuilderAddSlice => 'Izsek';
  @override
  String get diagramBuilderValue => 'Vrednost';
  @override
  String get diagramBuilderValueDown => 'Zmanjšaj vrednost';
  @override
  String get diagramBuilderValueUp => 'Povečaj vrednost';
  @override
  String get diagramBuilderValueInvalid => 'Vnesi število nad nič';
  @override
  String get diagramBuilderDirection => 'Smer';
  @override
  String get diagramBuilderDirectionDown => 'Navzdol';
  @override
  String get diagramBuilderDirectionRight => 'Desno';
  @override
  String get diagramBuilderDirectionUp => 'Navzgor';
  @override
  String get diagramBuilderDirectionLeft => 'Levo';
  @override
  String diagramBuilderStepsTab(int count) => 'Koraki $count';
  @override
  String diagramBuilderArrowsTab(int count) => 'Puščice $count';
  @override
  String get diagramBuilderAddStep => 'Korak';
  @override
  String get diagramBuilderAddChoice => 'Izbira';
  @override
  String get diagramBuilderAddArrow => 'Puščica';
  @override
  String get diagramBuilderShape => 'Oblika';
  @override
  String get diagramBuilderShapeBox => 'Pravokotnik';
  @override
  String get diagramBuilderShapeRounded => 'Zaobljen pravokotnik';
  @override
  String get diagramBuilderShapePill => 'Kapsula';
  @override
  String get diagramBuilderShapeChoice => 'Izbira';
  @override
  String get diagramBuilderShapeCircle => 'Krog';
  @override
  String get diagramBuilderNoSteps => 'Še ni korakov. Dodaj enega spodaj.';
  @override
  String get diagramBuilderNoArrows =>
      'Še ni puščic. Poveži dva koraka s Puščico.';
  @override
  String get diagramBuilderDeleteStepTitle => 'Izbrišem ta korak?';
  @override
  String diagramBuilderDeleteStepBody(int arrows) =>
      'Z brisanjem izbrišeš tudi puščice, ki se ga dotikajo: $arrows.';
  @override
  String get diagramBuilderEdit => 'Uredi';
  @override
  String get diagramBuilderNewArrow => 'Nova puščica';
  @override
  String get diagramBuilderEditArrow => 'Uredi puščico';
  @override
  String get diagramBuilderSwap => 'Zamenjaj Od in Do';
  @override
  String get diagramBuilderLine => 'Črta';
  @override
  String get diagramBuilderLineSolid => 'Polna';
  @override
  String get diagramBuilderLineDotted => 'Pikčasta';
  @override
  String get diagramBuilderLineThick => 'Debela';
  @override
  String get diagramBuilderLineHidden => 'Skrita';
  @override
  String get diagramBuilderEnds => 'Konca';
  @override
  String get diagramBuilderEndsArrow => 'Puščica';
  @override
  String get diagramBuilderEndsBoth => 'V obe smeri';
  @override
  String get diagramBuilderEndsNone => 'Brez';
  @override
  String get diagramBuilderEndsCircle => 'Krog';
  @override
  String get diagramBuilderEndsCross => 'Križec';
  @override
  String get diagramBuilderArrowAdd => 'Dodaj puščico';
  @override
  String get diagramBuilderArrowSave => 'Shrani';
  @override
  String get diagramBuilderAddAfter => 'Dodaj korak za tem';
  @override
  String get diagramBuilderAddBeside => 'Dodaj korak ob tem';

  @override
  String get diagramBuilderDrawingTab => 'Risba';

  @override
  String get diagramBuilderListTab => 'Seznam';

  @override
  String get diagramBuilderDragToConnect => 'Povlecite za povezavo';

  @override
  String get diagramBuilderAddParticipantAfter => 'Dodaj udeleženca za tem';
  @override
  String get diagramBuilderShapeDoubleCircle => 'Dvojni krog';
  @override
  String get diagramBuilderShapeSubroutine => 'Podproces';
  @override
  String get diagramBuilderShapeDatabase => 'Podatkovna baza';
  @override
  String get diagramBuilderShapeHexagon => 'Šestkotnik';
  @override
  String get diagramBuilderShapeFlag => 'Zastavica';
  @override
  String get diagramBuilderShapeParallelogram =>
      'Paralelogram, nagnjen v desno';
  @override
  String get diagramBuilderShapeParallelogramAlt =>
      'Paralelogram, nagnjen v levo';
  @override
  String get diagramBuilderShapeTrapezoid => 'Trapez';
  @override
  String get diagramBuilderShapeTrapezoidAlt => 'Obrnjen trapez';
  @override
  String get diagramBuilderColour => 'Barva';
  @override
  String get diagramBuilderColourNone => 'Brez';
  @override
  String get diagramBuilderColourGrey => 'Siva';
  @override
  String get diagramBuilderColourRed => 'Rdeča';
  @override
  String get diagramBuilderColourOrange => 'Oranžna';
  @override
  String get diagramBuilderColourYellow => 'Rumena';
  @override
  String get diagramBuilderColourGreen => 'Zelena';
  @override
  String get diagramBuilderColourTeal => 'Modrozelena';
  @override
  String get diagramBuilderColourBlue => 'Modra';
  @override
  String get diagramBuilderColourPurple => 'Vijolična';
  @override
  String get diagramBuilderColourOther => 'Druga…';
  @override
  String get diagramBuilderColourCustom => 'Po meri';
  @override
  String diagramBuilderColourClass(String name) => 'Razred: $name';
  @override
  String diagramBuilderGroupsTab(int count) => 'Skupine $count';
  @override
  String get diagramBuilderGroup => 'Skupina';
  @override
  String get diagramBuilderGroupNone => 'Brez skupine';
  @override
  String get diagramBuilderGroupNew => 'Nova skupina';
  @override
  String diagramBuilderGroupSteps(int count) => 'Koraki v skupini: $count';
  @override
  String get diagramBuilderNoGroups =>
      'Še ni skupin. Skupina je okvir z naslovom okoli nekaj korakov.';
  @override
  String get diagramBuilderDirectionAsChart => 'Enako kot diagram';
  @override
  String get diagramBuilderRemoveGroupTitle => 'Odstranim to skupino?';
  @override
  String diagramBuilderRemoveGroupBody(int arrows) =>
      'Njena vsebina ostane. Odstranijo se tudi puščice, ki se dotikajo '
      'skupine: $arrows.';
  @override
  String get diagramBuilderEmptyGroupTitle => 'Izbrišem nekatere puščice?';
  @override
  String diagramBuilderEmptyGroupBody(int arrows) =>
      'Puščica se ne more dotikati prazne skupine niti povezovati skupine s '
      'tem, kar je v njej. Puščice za izbris: $arrows.';
  @override
  String get diagramBuilderKept => 'Ohranjeno, kot je zapisano';
  @override
  String diagramBuilderKeptAfter(String name) => 'Za: $name';
  @override
  String get diagramBuilderKeptAtStart => 'Na začetku';
  @override
  String get diagramBuilderBlock => 'Blok';
  @override
  String get diagramBuilderBlockAlt => 'Možnosti';
  @override
  String get diagramBuilderBlockOpt => 'Neobvezno';
  @override
  String get diagramBuilderBlockLoop => 'Zanka';
  @override
  String get diagramBuilderBlockPar => 'Vzporedno';
  @override
  String get diagramBuilderBlockCritical => 'Kritično';
  @override
  String get diagramBuilderBlockBreak => 'Prekinitev';
  @override
  String get diagramBuilderBlockRect => 'Obarvano ozadje';
  @override
  String get diagramBuilderBlockSection => 'Razdelek';
  @override
  String get diagramBuilderBlockAddSection => 'Dodaj razdelek';
  @override
  String diagramBuilderBlockEnd(String block) => 'Konec bloka: $block';
  @override
  String get diagramBuilderBlockWrap => 'Daj v blok';
  @override
  String get diagramBuilderActivationStart => 'Postane aktiven';
  @override
  String get diagramBuilderActivationEnd => 'Ni več aktiven';
  @override
  String get diagramBuilderActivity => 'Aktivnost';
  @override
  String get diagramBuilderActivityNone => 'Brez spremembe';
  @override
  String get diagramBuilderActivityReceiver => 'Prejemnik postane aktiven';
  @override
  String get diagramBuilderActivitySender => 'Pošiljatelj ni več aktiven';
  @override
  String get diagramBuilderActivityStray =>
      'Tukaj ni bil aktiven, zato druge aplikacije Mermaid ta diagram '
      'zavrnejo.';
  @override
  String get diagramBuilderNumbering => 'Številke sporočil';
  @override
  String get diagramBuilderNumberingOn => 'Prikazane od tu';
  @override
  String get diagramBuilderNumberingOff => 'Skrite od tu';
  @override
  String get diagramBuilderNumberingStart => 'Prva številka';
  @override
  String get diagramBuilderNumberingStep => 'Prirastek';
  @override
  String get diagramBuilderBox => 'Okvir';
  @override
  String get diagramBuilderBoxNone => 'Brez okvira';
  @override
  String get diagramBuilderBoxNew => 'Nov okvir';
  @override
  String get diagramBuilderParticipants => 'Kdo sodeluje';
  @override
  String get diagramBuilderParticipant => 'Udeleženec';
  @override
  String get diagramBuilderActor => 'Akter';
  @override
  String get diagramBuilderName => 'Ime';
  @override
  String get diagramBuilderMoveLeft => 'Premakni levo';
  @override
  String get diagramBuilderMoveRight => 'Premakni desno';
  @override
  String get diagramBuilderRemoveParticipantTitle =>
      'Odstranim tega udeleženca?';
  @override
  String diagramBuilderRemoveParticipantBody(int count) =>
      'Z odstranitvijo odstraniš tudi sporočila in opombe, ki ga omenjajo: '
      '$count.';
  @override
  String get diagramBuilderRemove => 'Odstrani';
  @override
  String get diagramBuilderMessages => 'Sporočila po vrsti';
  @override
  String get diagramBuilderNoMessages => 'Še ni sporočil.';
  @override
  String get diagramBuilderAddMessage => 'Sporočilo';
  @override
  String get diagramBuilderAddNote => 'Opomba';
  @override
  String get diagramBuilderReply => 'Odgovor';
  @override
  String get diagramBuilderMessageKind => 'Slog puščice';
  @override
  String get diagramBuilderMsgRequest => 'Zahteva';
  @override
  String get diagramBuilderMsgLine => 'Črta';
  @override
  String get diagramBuilderMsgDashedLine => 'Črtkana črta';
  @override
  String get diagramBuilderMsgCross => 'Križec';
  @override
  String get diagramBuilderMsgDashedCross => 'Črtkan križec';
  @override
  String get diagramBuilderMsgAsync => 'Asinhrono';
  @override
  String get diagramBuilderMsgDashedAsync => 'Črtkano asinhrono';
  @override
  String get diagramBuilderNotePlacement => 'Kje';
  @override
  String get diagramBuilderNoteLeft => 'Levo od';
  @override
  String get diagramBuilderNoteRight => 'Desno od';
  @override
  String get diagramBuilderNoteOver => 'Nad';
  @override
  String get diagramBuilderNoteAcross => 'Čez do';
  @override
  String get diagramBuilderNoteAcrossNone => 'Samo eden';

  @override
  String get diagramBuilderEditTitleFlowchart => 'Uredi diagram poteka';
  @override
  String get diagramBuilderEditTitleSequence => 'Uredi diagram zaporedja';
  @override
  String get diagramBuilderEditTitlePie => 'Uredi tortni diagram';
  @override
  String get diagramBuilderSave => 'Shrani';
  @override
  String get diagramEdit => 'Uredi diagram';
  @override
  String get diagramEditAsText => 'Uredi kot besedilo';
  @override
  String get diagramSaveImage => 'Shrani kot sliko';
  @override
  String get diagramRefusedTitle => 'Tega diagrama tu ni mogoče urejati';
  @override
  String diagramRefusedLine(int line, String reason) =>
      'Vrstica $line: $reason';
  @override
  String get diagramRefusedTooLarge =>
      'Ta diagram ima preveč vrstic za udobno urejanje tukaj. Uredi ga kot '
      'besedilo.';
  @override
  String get diagramRefusedNested =>
      'Ta diagram je znotraj citata ali seznama, kamor ga vizualni urejevalnik '
      'ne doseže. Uredi ga kot besedilo.';
  @override
  String get diagramChangedTitle => 'Diagram se je spremenil';
  @override
  String get diagramChangedBody =>
      'Diagram v opombi ni tisti, ki si ga odprl: medtem se je spremenil. Če '
      'ga shraniš, boš prepisal to spremembo.';
  @override
  String get diagramChangedAddBelow => 'Dodaj spodaj kot nov diagram';
  @override
  String get diagramIssueComment =>
      'Vsebuje komentar (vrstico, ki se začne z %%).';
  @override
  String get diagramIssueDirective => 'Vsebuje direktivo %%{ }%%.';
  @override
  String get diagramIssueFrontMatter => 'Vsebuje blok front matter (---).';
  @override
  String get diagramIssueStyling =>
      'Vsebuje vrstico sloga, ki je vizualni urejevalnik ne more povezati s '
      'tem, kar oblikuje (class ali linkStyle).';
  @override
  String get diagramIssueSubgraph =>
      'Vsebuje subgraph, ki ga vizualni urejevalnik ne more ohraniti: z že '
      'uporabljenim imenom, prazen s puščico do njega ali smer zunaj vseh '
      'subgraph.';
  @override
  String get diagramIssueBlock =>
      'Vsebuje else, and, option ali end, ki se ne ujema s svojim blokom.';
  @override
  String get diagramIssueGroup =>
      'Vsebuje box, ki je prazen ali zajema več kot le udeležence drugega ob '
      'drugem.';
  @override
  String get diagramIssueLifeline =>
      'Udeleženec je med potekom ustvarjen ali uničen (create ali destroy).';
  @override
  String get diagramIssueMetadata =>
      'Vsebuje besedilo za dostopnost, ki ga vizualni urejevalnik ne ohrani.';
  @override
  String get diagramIssueEdge =>
      'Puščica je zapisana v slogu, ki ga vizualni urejevalnik ne ponuja.';
  @override
  String get diagramIssueRepeatedDefinition =>
      'Nekaj je definirano dvakrat, na dva različna načina.';
  @override
  String get diagramIssueMessageArrow =>
      'Sporočilo uporablja puščico, ki je vizualni urejevalnik ne ponuja.';
  @override
  String get diagramIssueNotePlacement =>
      'Opomba je pri udeležencih postavljena na način, ki ga vizualni '
      'urejevalnik ne ponuja.';
  @override
  String get diagramIssueIdentifier => 'Id-ja ni mogoče ohraniti, kot je.';
  @override
  String get diagramIssueValue => 'Izsek ima vrednost, ki ni nad nič.';
  @override
  String get diagramIssueUnknownStatement =>
      'Vizualni urejevalnik tega ukaza ne pozna.';
  @override
  String get diagramIssueSyntaxError => 'Mermaid te vrstice ne more prebrati.';
  @override
  String get diagramIssueWrongKind => 'Za to vrsto diagrama ni obrazca.';
  @override
  String get diagramIssueNotEquivalent =>
      'Vizualni urejevalnik tega diagrama ni mogel zapisati nazaj natanko '
      'tako, kot je narisan.';
  @override
  String get commandNeedDiagramAtCaret =>
      'Zahteva kazalec v tortnem diagramu, diagramu poteka ali diagramu '
      'zaporedja';
  @override
  String get commandNeedReadsAloud => 'Potrebuje napravo, ki zna brati na glas';

  // Comics (#1420).
  @override
  String comicPageOf(int page, int pages, int percent) =>
      'Stran $page od $pages · $percent %';
  @override
  String comicPagesOf(int first, int last, int pages, int percent) =>
      'Strani $first–$last od $pages · $percent %';
  @override
  String get comicLookTitle => 'Videz stripov';
  @override
  String get comicMoreTooltip => 'Več za ta strip';
  @override
  String get comicProgressHint => 'Tapnite ali povlecite, da skočite na stran';
  @override
  String get comicAppliesTo => 'Velja za';
  @override
  String get comicScopeThis => 'Ta strip';
  @override
  String get comicScopeLibrary => 'Vsi stripi v tej knjižnici';
  @override
  String get comicScopeDevice => 'Vsi od zunaj odprti stripi';
  @override
  String comicScopeThisHint(String name) =>
      '$name: te izbire veljajo samo tukaj.';
  @override
  String get comicScopeLibraryHint =>
      'Izhodišče vsakega stripa v tej knjižnici.';
  @override
  String get comicScopeDeviceHint =>
      'Izhodišče vsakega stripa, odprtega zunaj knjižnice, na tej napravi.';
  @override
  String get comicModeTitle => 'Branje';
  @override
  String get comicModePages => 'Ena stran naenkrat';
  @override
  String get comicModeStream => 'Neprekinjen tok';
  @override
  String get comicWidthTitle => 'Širina strani';
  @override
  String get comicWidthAutomatic => 'Samodejno';
  @override
  String get comicWidthCustom => 'Po meri';
  @override
  String get comicWidthWindow => 'Celotno okno';
  @override
  String get comicWidthHint => 'Na ožjem zaslonu ga strani zapolnijo.';
  @override
  String get comicAxisTitle => 'Strani se obračajo';
  @override
  String get comicAxisHorizontal => 'Vodoravno';
  @override
  String get comicAxisVertical => 'Navpično';
  @override
  String get comicDirectionTitle => 'Smer';
  @override
  String get comicDirectionLtr => 'Z leve proti desni';
  @override
  String get comicDirectionRtl => 'Z desne proti levi';
  @override
  String get comicSpreadsTitle => 'Dvostranski prikaz';
  @override
  String get comicSpreadsNever => 'Nikoli';
  @override
  String get comicSpreadsWide => 'Na širokem zaslonu';
  @override
  String get comicSpreadsAlways => 'Vedno';
  @override
  String get comicCoverAloneTitle => 'Naslovnica sama';
  @override
  String get comicCoverAloneHint =>
      'Premakne pare za eno stran, če se dvojne strani ne ujemajo.';
  @override
  String get comicRecognisedManga => 'Prepoznan kot manga po ComicInfo';
  @override
  String get comicRecognisedWebtoon => 'Prepoznan kot webtoon';
  @override
  String get comicRecognisedStrips => 'Njegove strani so dolgi trakovi';
  @override
  String get comicUseLibraryLook => 'Uporabi videz knjižnice';
  @override
  String get comicUseDeviceLook => 'Uporabi videz od zunaj odprtih stripov';
  @override
  String get comicLookSubtitle => 'Strani ali tok, smer, tema';
  @override
  String comicPageLabel(int page) => 'Stran $page';
  @override
  String get comicCopyAreaLink => 'Kopiraj povezavo do tega območja';
  @override
  String get annotationPictureHint =>
      'Slika gre v zapisek, shranjena v mapo prilog, s povezavo nazaj sem.';
  @override
  String get annotationPictureFailed =>
      'Za to opombo ni bilo mogoče ustvariti slike.';

  // Shelf and catalogs (#1523).
  @override
  String get shelfCatalogs => 'Katalogi';
  @override
  String get shelfYourLibrary => 'vaša knjižnica';
  @override
  String get featureOffCatalogs => 'Izklopljeno: samo knjige same knjižnice';
  @override
  String get shelfAddCatalog => 'Dodaj katalog';
  @override
  String get shelfNoCatalogs =>
      'Še ni katalogov. Dodajte enega in prebirajte njegove knjige.';
  @override
  String get catalogEdit => 'Uredi';
  @override
  String get catalogEditTitle => 'Urejanje kataloga';
  @override
  String get catalogRemove => 'Odstrani';
  @override
  String catalogRemoveTitle(String name) => 'Odstranim »$name«?';
  @override
  String get catalogRemoveBody =>
      'Katalog se odstrani iz knjižnice na vseh napravah, njegovo geslo pa s '
      'te. Že prenesene knjige ostanejo.';
  @override
  String get catalogAddressLabel => 'Naslov kataloga';
  @override
  String get catalogName => 'Ime';
  @override
  String get catalogPasswordNote =>
      'Geslo ostane v tej napravi, v varnem shranjevalniku sistema. Ime, '
      'naslov in uporabnik kataloga potujejo s knjižnico: druge naprave '
      'vprašajo le za geslo.';
  @override
  String get catalogTry => 'Preizkusi';
  @override
  String get catalogAdd => 'Dodaj';
  @override
  String get catalogPlainWarning =>
      'Naslov je http://: geslo in knjige potujejo nešifrirano. V domačem '
      'omrežju ali prek VPN je to v redu.';
  @override
  String catalogFound(String title) => 'Katalog OPDS »$title«.';
  @override
  String catalogFoundAccount(String title) =>
      'Katalog OPDS »$title«. Zahteva uporabnika in geslo.';
  @override
  String get catalogNeedsCredentials => 'Katalog zahteva uporabnika in geslo.';
  @override
  String get catalogCredentialsRefused =>
      'Katalog tega uporabnika in gesla ni sprejel.';
  @override
  String get catalogNotOpds => 'Naslov odgovori, vendar ne s katalogom OPDS.';
  @override
  String get catalogNotFound => 'Na tem naslovu ni ničesar.';
  @override
  String get catalogUnreachable => 'Katalog ni dosegljiv.';
  @override
  String get catalogAddressEmpty => 'Vnesite naslov kataloga.';
  @override
  String get catalogAddressScheme =>
      'Naslov se mora začeti s http:// ali https://.';
  @override
  String get catalogAddressCredentials =>
      'Uporabnika in gesla ne pišite v naslov: imata svoji polji.';
  @override
  String get catalogAddressInvalid => 'To ni spletni naslov.';
  @override
  String catalogPasswordTitle(String name) => 'Geslo za »$name«';
  @override
  String catalogPasswordPrompt(String user) =>
      'Ta naprava še nima gesla za $user. Ostalo bo tukaj, v varnem '
      'shranjevalniku sistema.';
  @override
  String get catalogEnterPassword => 'Vnesi geslo';
  @override
  String get catalogBack => 'Nazaj';
  @override
  String get catalogSearchHint => 'Išči po katalogu';
  @override
  String get catalogEmpty => 'Tukaj ni ničesar.';
  @override
  String get catalogMoreFailed => 'Naslednje strani ni bilo mogoče naložiti.';
  @override
  String get catalogStateDrm => 'Zaščiteno z DRM: Niman ga ne more odpreti';
  @override
  String get catalogStateNoFormat => 'Ni oblike, ki jo Niman lahko odpre';
  @override
  String catalogDownloading(String percent) => 'Prenašanje $percent %';
  @override
  String get catalogDownloadingUnknown => 'Prenašanje…';
  @override
  String get catalogFormats => 'Oblika';
  @override
  String get catalogFormatNoOpen => 'se v Nimanu ne odpre';
  @override
  String catalogFromCatalog(String name) => 'Iz kataloga $name';
  @override
  String get catalogDownloadIntoLibrary => 'Prenesi v knjižnico';
  @override
  String get tabShelf => 'Knjige';
  @override
  String get shelfInLibrary => 'V knjižnici';
  @override
  String shelfFromCatalog(String name) => 'iz $name';
  @override
  String get shelfFromACatalog => 'iz kataloga';
  @override
  String get shelfReading => 'V branju';
  @override
  String get shelfAll => 'Vse';
  @override
  String get shelfFound => 'Najdene';
  @override
  String get shelfUnread => 'Neprebrane';
  @override
  String get shelfRead => 'Prebrane';
  @override
  String get shelfComics => 'Stripi';
  @override
  String get shelfKind => 'Oblika';
  @override
  String get shelfState => 'Stanje branja';
  @override
  String get shelfRating => 'Ocena';
  @override
  String get shelfRatingAny => 'Katera koli ocena';
  @override
  String get shelfRated => 'Ocenjene';
  @override
  String get shelfUnrated => 'Brez ocene';
  @override
  String shelfStarsAtLeast(int stars) =>
      stars == 2 ? '2 zvezdici ali več' : '$stars zvezde ali več';
  @override
  String shelfStars(int stars) => '$stars od 5 zvezdic';

  @override
  String shelfChapters(int count) => '$count pogl.';
  @override
  String get shelfWithReview => 'Z recenzijo';
  @override
  String get shelfWithHighlights => 'Z označbami';
  @override
  String get shelfOrigin => 'Izvor';
  @override
  String get shelfOriginAny => 'Kateri koli izvor';
  @override
  String get shelfInFolderOnly => 'Samo v mapi';
  @override
  String get shelfAuthor => 'Avtor';
  @override
  String get shelfAuthorAny => 'Kateri koli avtor';
  @override
  String get shelfSeries => 'Serija';
  @override
  String get shelfSeriesAny => 'Katera koli serija';
  @override
  String get shelfFindName => 'Poišči ime';
  @override
  String get shelfYourRating => 'Vaša ocena';
  @override
  String get shelfRatingHint =>
      'Znova tapnite izbrano zvezdico, da jo odstranite';
  @override
  String get shelfReview => 'Recenzija';
  @override
  String get shelfReviewHint => 'Kaj menite o njej?';
  @override
  String get shelfReviewWhere =>
      'Shranjeno na začetku zapiska z opombami knjige';
  @override
  String shelfReadOn(String date) => 'Prebrano $date';
  @override
  String get shelfMarkRead => 'Označi kot prebrano';
  @override
  String get shelfMarkUnread => 'Označi kot neprebrano';
  @override
  String get shelfReadAgain => 'Beri znova od začetka';
  @override
  String get shelfBookDetails => 'O knjigi';
  @override
  String get shelfVerdictFailed => 'Zapiska knjige ni bilo mogoče zapisati';
  @override
  String get shelfSaveCopy => 'Shrani kopijo…';
  @override
  String shelfBatchFailed(int failed, int total) =>
      'Ni uspelo za $failed od $total knjig';
  @override
  String get shelfTrashOff =>
      'Koš je izklopljen: tukaj izbrisane knjige ne bi bilo mogoče vrniti';
  @override
  String get shelfOpenPlace => 'Odpri mesto';
  @override
  String get shelfSearch => 'Išči po knjigah';
  @override
  String get shelfSearchHint => 'Naslov ali avtor';
  @override
  String get shelfSort => 'Razvrsti po';
  @override
  String get shelfSortLastRead => 'Zadnje branje';
  @override
  String get shelfSortUnread => 'Najprej neprebrane';
  @override
  String get shelfSortTitle => 'Naslov';
  @override
  String get shelfSortAdded => 'Datum dodajanja';
  @override
  String get shelfSortChapters => 'Poglavja';
  @override
  String get shelfFilters => 'Filtri';
  @override
  String get shelfClearFilters => 'Počisti filtre';
  @override
  String get shelfNoBooks =>
      'Knjig še ni. Tu se pojavijo EPUB-i, PDF-ji in stripi iz knjižnice.';
  @override
  String get shelfNoMatch => 'Nobena knjiga ne ustreza tem filtrom.';
  @override
  String get shelfLoadFailed => 'Knjig ni bilo mogoče prebrati.';
  @override
  String get catalogStorageFull => 'V napravi ni več prostora.';
  @override
  String get catalogStorageFailed => 'V mapo knjižnice ni mogoče pisati.';
  @override
  String get catalogDownloadNotBook => 'Katalog ni poslal knjige.';
  @override
  String catalogDownloadFailed(String title, String reason) =>
      '»$title« ni bil prenesen. $reason';
  @override
  String get booksFolderDefault => 'Knjige';
  @override
  String get unknownAuthorFolder => 'Neznani avtor';
  @override
  String get catalogDownloadFolderTitle => 'Mapa za prenesene knjige';
  @override
  String get catalogDownloadFolderHint =>
      'Knjige gredo sem, ena mapa na avtorja.';
  @override
  String get catalogReadOnline => 'Beri na spletu';
  @override
  String get catalogPageNotPicture => 'Katalog ni poslal slike.';
  @override
  String get catalogPagesNotListed =>
      'Katalog ni poslal seznama strani tega stripa.';
  @override
  String get catalogPublicTitle => 'Javni katalogi';
  @override
  String get catalogPublicAdded => 'Dodano';
  @override
  String get catalogPublicGutenberg =>
      'Brezplačne knjige v javni lasti, v mnogih jezikih';
  @override
  String get catalogPublicTextos =>
      'Brezplačna klasika književnosti v španščini';
  @override
  String get catalogPublicWolneLektury =>
      'Brezplačna poljska književnost in šolsko branje';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertFormat => 'Format';
  @override
  String get convertHow => 'Kako';
  @override
  String get convertWhere => 'Kam';
  @override
  String get convertHowBooks => 'Kako, za knjige';
  @override
  String get convertHowFile => 'Ena datoteka na zapisek';
  @override
  String get convertHowFileDetail => 'Podmape ostanejo take, kot so';
  @override
  String get convertHowBook => 'Ena knjiga';
  @override
  String get convertHowBookDetail => 'Vsak zapisek je poglavje';
  @override
  String get convertHowZip => 'Vse v enem zipu';
  @override
  String get convertHowZipDetail => 'Ena datoteka za pošiljanje';
  @override
  String get convertHowOnePdf => 'En PDF';
  @override
  String get convertHowOnePdfDetail =>
      'Vsak zapisek na novi strani, najprej kazalo';
  @override
  String get convertReasonPdfTooLarge =>
      'Zapiski so preveliki za en PDF. Naredite zip.';
  @override
  String get convertPerChapterBooks => 'Mapa za vsako knjigo';
  @override
  String get convertWhereOutsideFiles => 'V novo mapo na izbranem mestu';
  @override
  String get convertWhereOutsideMixed =>
      'Samo datoteke zapiskov; knjige in strani postanejo zapiski v knjižnici';
  @override
  String convertWhereLibraryAt(String folder) =>
      'V $folder · tapnite za spremembo';
  @override
  String get convertWhereBeside => 'Poleg izvirnikov';
  @override
  String get convertWhereBesideDetail => 'Vsak rezultat ob svoji datoteki';
  @override
  String convertLeftOut(String names) => 'Nič za pretvorbo, izpuščeno: $names';
  @override
  String convertKindNotes(int n) => 'Zapiski: $n';
  @override
  String convertKindBooks(int n) => 'Knjige: $n';
  @override
  String convertKindPages(int n) => 'Spletne strani: $n';
  @override
  String get convertOriginalsStay => 'Izvirniki ostanejo, kjer so.';
  @override
  String get convertCounting => 'Štetje zapiskov…';
  @override
  String get convertNoNotes => 'Tukaj ni zapiska za pretvorbo.';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertReasonUnreadable => 'Datoteke ni bilo mogoče prebrati.';
  @override
  String get convertReasonPrint => 'Strani ni bilo mogoče natisniti.';
  @override
  String get convertReasonOther => 'Pri tej datoteki je šlo nekaj narobe.';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertStop => 'Ustavi';
  @override
  String get convertStopping => 'Ustavljanje…';
  @override
  String get convertPaused => 'Premor, dokler je aplikacija v ozadju';
  @override
  String get convertPreparing => 'Priprava…';
  @override
  String get convertBusy => 'Druga pretvorba že poteka.';
  @override
  String get convertReportDone => 'Pretvorba končana';
  @override
  String get convertReportProblems =>
      'Nekaterih datotek ni bilo mogoče pretvoriti';
  @override
  String get convertReportStopped => 'Pretvorba ustavljena';
  @override
  String get convertReportNone => 'Nič ni bilo pretvorjeno';
  @override
  String convertReportConverted(int n) => 'Pretvorjeno: $n';
  @override
  String convertReportIn(String place) => 'V $place';
  @override
  String convertReportFailed(int n) => 'Nepretvorjeno: $n';
  @override
  String convertReportNotReached(int n) => 'Neobdelano: $n';
  @override
  String get convertReportDiskFull =>
      'Disk je poln, zato preostalo ni bilo pretvorjeno.';
  @override
  String get convertReportNoEngine =>
      'Tiskalnika PDF ni več, zato preostalo ni bilo pretvorjeno.';
  @override
  String get convertClose => 'Zapri';
  @override
  String get convertNeedsLibrary =>
      'Odprite knjižnico, da pretvorite datoteke.';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String convertFailed(Object error) => 'Pretvorba ni uspela: $error';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertCommand => 'Pretvori…';
  @override
  String get convertLibraryCommand => 'Pretvori knjižnico…';
  @override
  String get convertBookCommand => 'Pretvori knjigo…';
  @override
  String get convertPageCommand => 'Pretvori spletno stran…';

  // The attachment manager (#1580).
  @override
  String get attachmentsTitle => 'Priloge';
  @override
  String get attachmentsManage => 'Upravljaj priloge';
  @override
  String get attachmentsManageSubtitle =>
      'Vse datoteke knjižnice z velikostjo in zapiski, ki jih uporabljajo';
  @override
  String attachmentsSummary(int count, String size) => count % 100 == 1
      ? '$count datoteka, $size'
      : count % 100 == 2
      ? '$count datoteki, $size'
      : count % 100 == 3 || count % 100 == 4
      ? '$count datoteke, $size'
      : '$count datotek, $size';
  @override
  String get attachmentsNone => 'Prilog še ni';
  @override
  String get attachmentsImages => 'Slike';
  @override
  String get attachmentsAudio => 'Zvok';
  @override
  String get attachmentsDocuments => 'Dokumenti';
  @override
  String get attachmentsOther => 'Drugo';
  @override
  String get attachmentsUnused => 'Neuporabljene';
  @override
  String get attachmentsDuplicates => 'Dvojniki';
  @override
  String attachmentUsedIn(int notes) => notes % 100 == 1
      ? 'Uporabljeno v $notes zapisku'
      : 'Uporabljeno v $notes zapiskih';
  @override
  String attachmentNotes(int notes) => notes % 100 == 1
      ? '$notes zapisek'
      : notes % 100 == 2
      ? '$notes zapiska'
      : notes % 100 == 3 || notes % 100 == 4
      ? '$notes zapiski'
      : '$notes zapiskov';
  @override
  String get attachmentNotUsed => 'Ni uporabljeno';
  @override
  String attachmentsUnusedSummary(int count, String size) => count % 100 == 1
      ? '$count neuporabljena datoteka, $size'
      : count % 100 == 2
      ? '$count neuporabljeni datoteki, $size'
      : count % 100 == 3 || count % 100 == 4
      ? '$count neuporabljene datoteke, $size'
      : '$count neuporabljenih datotek, $size';
  @override
  String get attachmentsUnusedNone => 'Vse datoteke so v uporabi';
  @override
  String get attachmentsUnusedWait =>
      'Knjižnica se še bere. Neuporabljene datoteke se prikažejo, ko bo '
      'branje končano.';
  @override
  String get attachmentsUnusedBooks =>
      'Knjige, PDF-ji in stripi se tu nikoli ne prikažejo.';
  @override
  String get attachmentNoUse => 'Uporabe ni bilo mogoče najti';
  @override
  String get attachmentsCheckFirst => 'Najprej preverite';
  @override
  String get attachmentsCheckFirstHint =>
      'Sem ne vodi nobena povezava, a ime je v besedilu nekega zapiska.';
  @override
  String attachmentNamedIn(String note) => 'Omenjeno v zapisku $note';
  @override
  String get attachmentNamedInTrash => 'Omenjeno v zapisku v košu';
  @override
  String attachmentsTrashed(int count) => 'Preneseno v koš: $count';
  @override
  String attachmentsDeleteTitle(int count, String size) => count % 100 == 1
      ? 'Trajno izbrisati $count datoteko ($size)?'
      : count % 100 == 2
      ? 'Trajno izbrisati $count datoteki ($size)?'
      : count % 100 == 3 || count % 100 == 4
      ? 'Trajno izbrisati $count datoteke ($size)?'
      : 'Trajno izbrisati $count datotek ($size)?';
  @override
  String get attachmentsDeleteBody =>
      'Koš je v tej knjižnici izklopljen, zato datotek ne bo mogoče vrniti. '
      'Starejše različice zapiskov se ne preverjajo: katera jih morda še '
      'omenja.';
  @override
  String attachmentsKept(int count) => 'Ohranjeno, ker je v uporabi: $count';
  @override
  String get attachmentsNotSaved =>
      'Odprtega zapiska ni bilo mogoče shraniti, zato ni bilo nič '
      'premaknjeno.';
  @override
  String attachmentsDuplicatesSummary(int groups, String size) =>
      groups % 100 == 1
      ? '$groups skupina, sprostiti je mogoče $size'
      : groups % 100 == 2
      ? '$groups skupini, sprostiti je mogoče $size'
      : groups % 100 == 3 || groups % 100 == 4
      ? '$groups skupine, sprostiti je mogoče $size'
      : '$groups skupin, sprostiti je mogoče $size';
  @override
  String get attachmentsDuplicatesHint =>
      'Datoteke enake velikosti se preberejo in primerjajo.';
  @override
  String get attachmentsDuplicatesFind => 'Poišči dvojnike';
  @override
  String attachmentsDuplicatesReading(int done, int total) =>
      'Branje datotek: $done od $total';
  @override
  String get attachmentsDuplicatesNone => 'Nobena datoteka se ne ponovi';
  @override
  String attachmentIdentical(int count, String size) =>
      'Enake datoteke: $count, vsaka $size';
  @override
  String get attachmentKeepOne => 'Obdrži eno';
  @override
  String get attachmentsKeepOneHint =>
      'Zapiski, ki uporabljajo druge kopije, bodo kazali na obdržano, kopije '
      'pa gredo v koš.';
  @override
  String get attachmentsStayTitle => 'Nekatere kopije ostanejo';
  @override
  String get attachmentUsedElsewhere => 'Uporabljeno zunaj zapiskov';
  @override
  String get attachmentNameUnsure => 'Imena ni mogoče iskati';
  @override
  String get attachmentsUnusedUnread =>
      'Vseh datotek ni bilo mogoče prebrati, zato ni znano, katere so '
      'neuporabljene. Nič ni bilo premaknjeno.';
  @override
  String attachmentFrees(String size) => 'Sprosti $size';
  @override
  String get attachmentStayLink =>
      'Povezave na datoteko ni bilo mogoče spremeniti';
  @override
  String get attachmentStayNamed => 'Ime je še v nekem besedilu';
  @override
  String get attachmentStayChanged => 'To ni več ista datoteka';
  @override
  String get attachmentStayFile => 'Datoteke ni bilo mogoče premakniti';
  @override
  String attachmentsUndoLeft(int count) => 'Ni bilo mogoče povrniti: $count';
  @override
  String attachmentsUnread(int count) => 'Ni bilo mogoče prebrati: $count';

  @override
  String get renameRulesTitle => 'Preimenuj s pravili';

  @override
  String get renameRulesHint => 'Pravila se uporabijo od zgoraj navzdol.';

  @override
  String get renameRulesRecipe => 'Recept';

  @override
  String get renameRulesRecipeDateFirst => 'Datum na začetku';

  @override
  String get renameRulesRecipeNumbered => 'Oštevilčeno po vrsti';

  @override
  String get renameRulesRecipeAuthorFirst => 'Avtor na začetku';

  @override
  String get renameRulesRecipeNone => 'Brez pravil';

  @override
  String get renameRulesRecipeSave => 'Shrani kot recept';

  @override
  String get renameRulesRecipeDelete => 'Izbriši recept';

  @override
  String get renameRulesRuleClean => 'Počisti';

  @override
  String get renameRulesRuleDate => 'Datum';

  @override
  String get renameRulesRuleCase => 'Velike črke';

  @override
  String get renameRulesRuleNumber => 'Številčenje';

  @override
  String get renameRulesCleanUnderscores => 'Podčrtaji v presledke';

  @override
  String get renameRulesCleanSpaces => 'Odvečni presledki';

  @override
  String get renameRulesCleanCopies => '»(1)« pri kopijah';

  @override
  String get renameRulesCleanAccents => 'Naglasna znamenja';

  @override
  String get renameRulesDateFormat => 'Zapiši ga tako';

  @override
  String get renameRulesDateNone => 'Odstrani ga';

  @override
  String get renameRulesPlace => 'Kje';

  @override
  String get renameRulesPlaceStart => 'Na začetku';

  @override
  String get renameRulesPlaceEnd => 'Na koncu';

  @override
  String get renameRulesPlaceStay => 'Kjer je';

  @override
  String get renameRulesCaseSentence => 'Prva črka velika';

  @override
  String get renameRulesCaseTitle => 'Vsaka Beseda Z Veliko';

  @override
  String get renameRulesCaseLower => 'vse z malimi';

  @override
  String get renameRulesCaseUpper => 'VSE Z VELIKIMI';

  @override
  String get renameRulesFindBroken => 'Izraz ni popoln: pravilo čaka.';

  @override
  String get renameRulesTooSlow => 'Izraz traja predolgo: spremenite ga.';

  @override
  String get renameRulesNumberFrom => 'Začni pri';

  @override
  String get renameRulesNumberDigits => 'Števke';

  @override
  String get renameRulesTwins => 'Če bi imeli dve datoteki enako ime';

  @override
  String get renameRulesTwinsNumber => 'Dodaj 2, 3…';

  @override
  String get renameRulesTwinsLeave => 'Obdrži staro ime';

  @override
  String get renameRulesTwinNumbered => 'Ime zasedeno: oštevilčeno';

  @override
  String get renameRulesTwinLeft => 'Ime zasedeno: ostane isto';

  @override
  String renameRulesLinksFollow(int count) =>
      'Povezave, ki bodo sledile: $count';

  @override
  String get renameRulesNothing => 'Nobeno ime se ne spremeni';

  @override
  String renameRulesDone(int count) => 'Preimenovano: $count';

  @override
  String get renameRulesUndoAll => 'Razveljavi vse';

  @override
  String get renameRulesUndone => 'Imena so spet takšna kot prej.';

  @override
  String get renameRulesRules => 'Pravila';

  @override
  String get renameRulesExample => 'Po zgledu';

  @override
  String get renameRulesExampleHint =>
      'Napišite eno ime, kot ga želite: Niman najde pravila, ki ga dajo.';

  @override
  String get renameRulesExampleAnother => 'Še en zgled';

  @override
  String get renameRulesExampleFound => 'Najdena pravila';

  @override
  String get renameRulesExampleNone =>
      'Nobeno pravilo ne da tega imena: velja samo za to datoteko.';

  @override
  String get renameRulesExampleEdit => 'Uredi pravila';

  @override
  String get renameRulesEmpty =>
      'Ni pravil: izberite recept ali dodajte pravilo.';

  // The sync server and the encryption on the device.
  @override
  String get srvBackend => 'Strežnik Niman';
  @override
  String get srvPreview =>
      'Strežnik Niman je nov: deluje, a se še preizkuša. Vaše datoteke kot '
      'vedno ostanejo na vsaki napravi; imejte njihovo varnostno kopijo.';
  @override
  String get srvAddress => 'Naslov ali povezava';
  @override
  String get srvAddressAbout =>
      'Naslov vašega strežnika ali povezava, ki ste jo dobili: vabilo ali '
      'povezava, ustvarjena na drugi vaši napravi.';
  @override
  String get srvContinue => 'Nadaljuj';
  @override
  String get srvSetupAbout =>
      'Ta strežnik je nov. Ob zagonu je izpisal nastavitveno kodo: kdor jo '
      'vnese, postane lastnik strežnika.';
  @override
  String get srvSetupCode => 'Nastavitvena koda';
  @override
  String get srvYourName => 'Vaše ime, kot ga vidijo drugi';
  @override
  String get srvRecoverAbout =>
      'Ta strežnik je že v uporabi. Za vstop s to napravo ustvarite povezavo '
      'na drugi svoji napravi (Sinhronizacija, »Vaše naprave«, »Dodaj '
      'napravo«) ali tukaj vnesite obnovitveno kodo.';
  @override
  String srvInvited(String from, String title) => '$from z vami deli »$title«';
  @override
  String get srvJoinMerges =>
      'Kar je v tej knjižnici in kar je na strežniku, postane eno. Nič se ne '
      'izbriše: kjer se datoteka razlikuje, izberete vi.';
  @override
  String get srvChooseLibrary => 'Katera knjižnica';
  @override
  String get srvNewLibrary => 'Ta knjižnica, nova na strežniku';
  @override
  String srvCopiedLibrary(String path) =>
      'Kopija knjižnice, kakršna je bila: $path';
  @override
  String get srvRecoveryTitle => 'Obnovitvena koda';
  @override
  String get srvRecoveryBody =>
      'Vaše opombe so šifrirane in strežnik jih ne more odpreti. Če izgubite '
      'vse naprave, je ta koda edina pot nazaj. Zapišite jo na papir; kdor jo '
      'ima, lahko bere vse.';
  @override
  String get srvRecoveryKept => 'Kodo imam zapisano';
  @override
  String get srvRecoveryAbout => 'Edina pot nazaj, če izgubite vse naprave';
  @override
  String get srvRecoveryMissing =>
      'Še ni zapisana: brez nje z napravami izgubite tudi vse, kar je na '
      'strežniku';
  @override
  String get srvLinkQr => 'Povezava kot koda QR';
  @override
  String get srvRoleOwner => 'Lastnik';
  @override
  String get srvRoleOwnerAbout => 'Bere, piše in odloča, kdo še sodeluje';
  @override
  String get srvRoleEditor => 'Lahko piše';
  @override
  String get srvRoleEditorAbout => 'Bere in spreminja vse';
  @override
  String get srvRoleReader => 'Lahko bere';
  @override
  String get srvRoleReaderAbout => 'Bere in ne more ničesar spremeniti';
  @override
  String get srvPeople => 'Osebe';
  @override
  String srvYou(String name) => '$name (vi)';
  @override
  String get srvThroughLibrary => 'iz knjižnice';
  @override
  String get srvInvite => 'Povabi nekoga';
  @override
  String get srvInviteAbout => 'Povezava za eno osebo, velja tri dni';
  @override
  String get srvInviteRole => 'Kaj sme ta oseba?';
  @override
  String srvInviteTitle(String title) => 'Vabilo v »$title«';
  @override
  String get srvInviteBody =>
      'Pošljite to povezavo eni osebi: deluje enkrat, v treh dneh. Prilepi se '
      'v Niman, Sinhronizacija, Strežnik Niman.';
  @override
  String get srvChangeRole => 'Spremeni, kaj sme ta oseba';
  @override
  String srvRemovePersonTitle(String name) => 'Odstranim $name?';
  @override
  String get srvRemovePersonBody =>
      'Od zdaj ta oseba ne prejme ničesar novega. Kar že ima na svojih '
      'napravah, ostane tam.';
  @override
  String get srvLeave => 'Zapusti to knjižnico';
  @override
  String get srvLeaveAbout =>
      'Ne sinhronizira se več s to napravo. Vaše datoteke tukaj ostanejo.';
  @override
  String get srvDevices => 'Vaše naprave';
  @override
  String get srvDevicesAbout => 'Dodajte novo ali odstranite izgubljeno';
  @override
  String get srvThisDevice => 'Ta naprava';
  @override
  String get srvUnnamedDevice => 'Naprava brez imena';
  @override
  String srvSeen(String when) => 'Nazadnje tukaj: $when';
  @override
  String get srvAddDevice => 'Dodaj napravo';
  @override
  String get srvAddDeviceAbout =>
      'Povezava za drugo vašo napravo, velja pol ure';
  @override
  String get srvAddDeviceBody =>
      'Odprite Niman na drugi napravi, Sinhronizacija, Strežnik Niman, in '
      'prilepite to povezavo ali vanjo usmerite kamero. Omogoča dostop do '
      'vsega, kar imate na strežniku: ne pošiljajte je nikomur.';
  @override
  String get srvRemoveDevice => 'Odstrani to napravo';
  @override
  String get srvRemoveDeviceBody =>
      'Ne more se več sinhronizirati, vaši ključi pa se zamenjajo. Dobite '
      'novo obnovitveno kodo: stara ne velja več.';
  @override
  String get srvConnected => 'Povezano';
  @override
  String get srvNotConnected => 'Ni povezave';
  @override
  String get srvSharedFolder => 'Deljena mapa';
  @override
  String get srvSharedNote => 'Deljena opomba';
  @override
  String get srvShareAction => 'Deli …';
  @override
  String get srvShare => 'Deli';
  @override
  String srvShareTitle(String name) => 'Želite deliti »$name«?';
  @override
  String get srvShareFolderBody =>
      'Ostane tam, kjer je v vaši knjižnici, z vsem, kar vsebuje. Nato '
      'povabite osebe, vsako za branje ali za pisanje.';
  @override
  String get srvShareNoteBody =>
      'Ostane tam, kjer je v vaši knjižnici, slike, ki jih prikazuje, pa '
      'gredo z njo. Nato povabite osebe, vsako za branje ali za pisanje.';
  @override
  String get srvUnshare => 'Prenehaj deliti';
  @override
  String get srvUnshareAbout =>
      'Vsi drugi izgubijo dostop; kar že imajo na svojih napravah, ostane '
      'tam. V vaši knjižnici se nič ne spremeni.';
  @override
  String get srvPage => 'Stran strežnika';
  @override
  String get srvPageAbout =>
      'Stanje, statistika in nastavitve strežnika v brskalniku';
  @override
  String get srvLiveTitle => 'Skupno pisanje v živo';
  @override
  String get srvLiveAbout =>
      'Ko je opomba odprta na dveh mestih, vsak vidi črke in kazalec drugega';
  @override
  String srvLiveWith(String names) => 'Zdaj tukaj: $names';
  @override
  String get srvReadOnly => 'To opombo lahko berete, ne pa spreminjate';
  @override
  String get srvPlainTitle => 'Berljiva kopija na strežniku';
  @override
  String get srvPlainAbout =>
      'Strežnik datoteke zapisuje tudi v mapo, za odpiranje in varnostno '
      'kopiranje. Kdor upravlja strežnik, jih lahko bere.';
  @override
  String get srvPlainOff =>
      'Mapa se izbriše s strežnika, knjižnica pa dobi nov ključ.';
  @override
  String get srvVersions => 'Na strežniku';
  @override
  String get srvVersionsAbout => 'Različice z vseh naprav';
  @override
  String get srvDeleted => 'Izbrisano na strežniku';
  @override
  String get srvDeletedAbout =>
      'Datoteke, izbrisane s katere koli naprave, ki jih lahko vrnete';
  @override
  String srvRestored(String path) => 'Obnovljeno: $path';
  @override
  String get srvEraseBody =>
      'Datoteka in vse njene različice se izbrišejo s strežnika in nihče jih '
      'ne more vrniti.';
  @override
  String get srvNothing => 'Tukaj ni ničesar';
  @override
  String get srvErrorOffline => 'Strežnik se ne odziva.';
  @override
  String get srvErrorNoAccount =>
      'Strežnik te naprave ne pozna ali je ne pozna več.';
  @override
  String get srvErrorLinkGone =>
      'Ta povezava je že uporabljena ali prestara. Prosite za drugo.';
  @override
  String get srvErrorWrongCode => 'Ta koda ne velja ali ne velja več.';
  @override
  String get srvErrorWrongRecovery => 'To ni obnovitvena koda tega strežnika.';
  @override
  String get srvErrorAlreadySetUp => 'Ta strežnik že ima lastnika.';
  @override
  String get srvErrorAlreadyIn => 'Ste že notri.';
  @override
  String get srvErrorLastOwner =>
      'Biti mora vsaj en lastnik. Najprej naredite za lastnika koga drugega.';
  @override
  String get srvErrorCreating =>
      'Na tem strežniku lahko knjižnice dodaja samo lastnik. Prosite za '
      'vabilo.';
  @override
  String get srvErrorFull => 'Knjižnica na strežniku nima več prostora.';
  @override
  String get srvErrorSharedAlready =>
      'Nekaj v njej se že deli. Najprej to prenehajte deliti.';
  @override
  String get srvErrorRights => 'Tega tukaj ne smete.';
  @override
  String get srvErrorVersion =>
      'Različici aplikacije in strežnika sta preveč narazen. Posodobite '
      'starejšo.';
  @override
  String get srvErrorNotAServer => 'Na tem naslovu ni strežnika Niman.';
  @override
  String srvErrorOther(String why) => 'Ni uspelo: $why';
  @override
  String get sealTitle => 'Šifriranje na tej napravi';
  @override
  String get sealAbout =>
      'Datoteke te knjižnice so na tej napravi šifrirane in odpre jih samo '
      'Niman, z geslom.';
  @override
  String get sealAboutOthers =>
      'Drugi programi jih tukaj ne morejo več odpreti, imena datotek in map '
      'pa so še vedno berljiva. Vaše druge naprave in strežnik se ne '
      'spremenijo.';
  @override
  String get sealAboutForget =>
      'Brez gesla teh datotek nihče več ne more odpreti. Zapišite si ga.';
  @override
  String get sealAboutLess =>
      'Pripomočki iz te knjižnice ne kažejo ničesar, opomniki pa ne povedo, '
      'na kaj se nanašajo.';
  @override
  String get sealAgain => 'Geslo še enkrat';
  @override
  String get sealDiffer => 'Gesli nista enaki.';
  @override
  String get sealShort => 'Uporabite vsaj 8 znakov.';
  @override
  String get sealWrong => 'To ni pravo geslo.';
  @override
  String get sealKeep => 'Na tej napravi odpri brez vprašanja';
  @override
  String get sealKeepAbout =>
      'Ključ hrani sistem. Kdor lahko uporablja to napravo, lahko odpre '
      'knjižnico.';
  @override
  String get sealStart => 'Šifriraj knjižnico';
  @override
  String get sealWorking => 'Šifriranje datotek';
  @override
  String get sealOpening => 'Odstranjevanje šifriranja';
  @override
  String get sealWait =>
      'Pustite Niman odprt. Če se prekine, se nič ne izgubi: nadaljuje se ob '
      'naslednjem odprtju knjižnice.';
  @override
  String sealProgress(String done, String all) => '$done od $all datotek';
  @override
  String get sealDone => 'Knjižnica je šifrirana.';
  @override
  String get sealUndone => 'Knjižnica ni več šifrirana.';
  @override
  String sealLeft(String files) =>
      'Teh datotek ni bilo mogoče spremeniti in so, kot so bile: $files';
  @override
  String sealAsk(String name) => '»$name« je šifrirana';
  @override
  String get sealOthers => 'Druge knjižnice';
  @override
  String get sealLock => 'Zakleni zdaj';
  @override
  String get sealLockAbout => 'Zapre knjižnico in naslednjič vpraša za geslo';
  @override
  String get sealChange => 'Spremeni geslo';
  @override
  String get sealNew => 'Novo geslo';
  @override
  String get sealChanged => 'Geslo je spremenjeno.';
  @override
  String get sealStop => 'Odstrani šifriranje';
  @override
  String get sealStopAbout =>
      'Kdor lahko uporablja to napravo, bo datoteke spet lahko bral.';
  @override
  String get sealReminder => 'Opomnik';
  @override
  String get sealReminderAbout => 'Odprite Niman, da ga preberete.';
  @override
  String get sealCopied =>
      'To je berljiva kopija: kar v njej spremenite, se ne vrne v knjižnico.';
  @override
  String srvOutside(String files) =>
      'Njeni zapiski prikazujejo datoteke, ki jih v njej ni: $files. Tisti, s '
      'katerimi jo delite, jih ne bi videli.';
  @override
  String get srvBringIn => 'Premakni jih vanjo in deli';
  @override
  String get srvShareWithout => 'Deli brez njih';
  @override
  String srvMoveIn(String folder) =>
      '»$folder« je v skupni rabi: vsi v njej bodo videli, kar premaknete tja.';
  @override
  String srvMoveOut(String folder) =>
      '»$folder« je v skupni rabi: kar premaknete iz nje, izgine za tiste, s '
      'katerimi jo delite.';
  // End of the sync server.
}
