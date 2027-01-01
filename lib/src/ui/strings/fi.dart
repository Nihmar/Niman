// The Finnish strings.
//
// One class per locale file; see `base.dart` for the contract and
// `strings.dart` for the facade the app calls.
// ignore_for_file: public_member_api_docs, unnecessary_library_directive
library;

import 'package:niman/src/holidays/holiday.dart';
import 'package:niman/src/ui/strings/base.dart';

final class FinnishStrings extends Strings {
  const new();

  @override
  List<String> get monthNames => const [
    'tammikuu',
    'helmikuu',
    'maaliskuu',
    'huhtikuu',
    'toukokuu',
    'kesäkuu',
    'heinäkuu',
    'elokuu',
    'syyskuu',
    'lokakuu',
    'marraskuu',
    'joulukuu',
  ];
  @override
  List<String> get monthNamesShort => const [
    'tam',
    'hel',
    'maa',
    'huh',
    'tou',
    'kes',
    'hei',
    'elo',
    'sys',
    'lok',
    'mar',
    'jou',
  ];
  @override
  List<String> get weekdayNames => const [
    'maanantai',
    'tiistai',
    'keskiviikko',
    'torstai',
    'perjantai',
    'lauantai',
    'sunnuntai',
  ];
  @override
  List<String> get weekdayNamesShort => const [
    'ma',
    'ti',
    'ke',
    'to',
    'pe',
    'la',
    'su',
  ];

  // Settings: editor toggles.
  @override
  String get trashTitle => 'Korisi';
  @override
  String get trashOpenTitle => 'Avaa roskakori';
  @override
  String get trashUseTitle => 'Käytä roskakoria';
  @override
  String get trashSubtitle => 'Kun tämä on pois, poistaminen on lopullista';
  @override
  String get trashAutoEmptyTitle => 'Tyhjennä kori automaattisesti';
  @override
  String get trashAutoEmptySubtitle =>
      'Vanhemmat poistot katoavat lopullisesti kirjastoa avattaessa';
  @override
  String trashAutoEmptyValue(int days) => days == 0
      ? 'Ei koskaan'
      : days == 1
      ? '1 päivä'
      : '$days päivää';
  @override
  String get debugLogsTitle => 'Vianetsintälokit';
  @override
  String get debugLogsSubtitle =>
      'Tallentaa sovelluksen tapahtumat muistipuskuriin';
  @override
  String get lineNumbersTitle => 'Rivinumerot';
  @override
  String get lineNumbersSubtitle => 'Näytä rivinumerojen palsta muokkainnissa';
  @override
  String get readableLineLengthTitle => 'Luettava rivinpituus';
  @override
  String get readableLineLengthSubtitle =>
      'Pidä muistiinpanon teksti keskitetyssä palstassa ikkunan koko leveyden '
      'sijaan';
  @override
  String get noteColumnWidthTitle => 'Palstan leveys';
  @override
  String get noteColumnWidthSubtitle =>
      'Kuinka leveä muistiinpanon palsta on; 100% on oletus';
  @override
  String get keyboardOnOpenTitle => 'Näppäimistö avattaessa';
  @override
  String get keyboardOnOpenSubtitle =>
      'Näyttää näppäimistön heti, kun muistiinpano avataan. Kun tämä on pois, '
      'vasta ensimmäisellä kosketuksella.';
  @override
  String get editorKindSource => 'Markdown-lähdekoodi';
  @override
  String get editorKindWysiwyg => 'WYSIWYG';
  @override
  String get editorKindSourceSubtitle => 'Teksti merkkeineen, kuten # ja **';
  @override
  String get editorKindWysiwygSubtitle => 'Muotoiltu teksti, muokataan suoraan';
  @override
  String get editorKindLastOn => 'Ainakin yhden editorin on oltava päällä';
  @override
  String get settingsFolderToCreate => 'luotava';
  @override
  String get settingsFolderOnUse =>
      'Puuttuva kansio luodaan, kun sitä tarvitaan ensimmäisen kerran.';
  @override
  String get settingsFolderIsFile => 'Samanniminen tiedosto on olemassa';
  @override
  String get settingsFolderUnreadable => 'Ei voi lukea';
  @override
  String get settingsSearchHint => 'Hae asetuksista';
  @override
  String settingsSearchResults(int count) =>
      count == 1 ? '1 asetus löydetty' : '$count asetusta löydetty';
  @override
  String get settingsSearchNothing =>
      'Tämän nimistä asetusta ei ole. Kokeile lyhyempää sanaa tai avaa:';
  @override
  String get settingsSearchFeaturesHint => 'Kaikki, minkä voi ottaa käyttöön';
  @override
  String get settingsWordsThemes => 'tumma, vaalea, tumma teema, yötila, värit';
  @override
  String get settingsWordsTextSize =>
      'iso teksti, pieni teksti, zoomaus, suurenna, isommat kirjaimet';
  @override
  String get settingsWordsSpelling =>
      'oikeinkirjoitus, kirjoitusvirheet, virheet, punainen alleviivaus';
  @override
  String get settingsWordsSync =>
      'varmuuskopio, pilvi, salasana, tili, muut laitteet';
  @override
  String get settingsWordsShortcuts =>
      'näppäimet, näppäinyhdistelmät, pikanäppäimet';
  @override
  String get settingsWordsFolders =>
      'polku, sijainti, minne tiedostot tallennetaan';
  @override
  String get settingsWordsClock => 'kellonaika, aika';
  @override
  String get settingsWordsTray => 'pienennä, tausta, kuvake, sulkemispainike';
  @override
  String get settingsWordsFeatures =>
      'esiasetus, ota käyttöön, poista käytöstä, piilota, yksinkertaista';
  @override
  String get settingsWordsAbout =>
      'tietoja, versio, apu, ohje, ilmoita ongelmasta';
  @override
  String get settingsWordsProperties => 'metatiedot, otsake, kentät';
  @override
  String get settingsWordsOcr => 'skannaa, valokuva, teksti kuvista';
  @override
  String get settingsWordsTranscription =>
      'ääni, sanelu, puhe tekstiksi, nauhoitus';
  @override
  String get settingsWordsTrash =>
      'palauta, poistetut muistiinpanot, vanhat versiot';
  @override
  String get settingsWordsReminders => 'ilmoitukset, hälytys, herätys';
  @override
  String get settingsWordsNavigation =>
      'alapalkki, välilehdet, valikko, aloitussivu';
  @override
  String get settingsWordsStudy => 'muistikortit, välikertaus, pakat, kertaus';
  @override
  String get settingsWordsIndex =>
      'korjaa, puuttuvat muistiinpanot, haku ei löydä';
  @override
  String get settingsWordsDictionaries =>
      'merkitys, määritelmä, hae sana, sanasto';
  @override
  String get settingsToggleOn => 'Päällä';
  @override
  String get settingsToggleOff => 'Pois';
  @override
  String settingTurnOnFirst(String setting) => 'Kytke ensin päälle ”$setting”';
  @override
  String get switchToWysiwygTooltip => 'Vaihda WYSIWYG-muokkainniin';
  @override
  String get switchToSourceTooltip => 'Vaihda Markdown-lähdekoodiin';
  @override
  String get switchToSourceLabel => 'Lähde';
  @override
  String get switchToWysiwygLabel => 'WYSIWYG';
  @override
  // Settings: the section headings the list is grouped under.
  @override
  String get settingsSectionAppearance => 'Ulkoasu ja lukeminen';
  @override
  String get settingsSectionEditor => 'Muokkain';
  @override
  String get settingsEditorLook => 'Muokkaimen ulkoasu';
  @override
  String get settingsEditorTidy => 'Markdownin siivous';
  @override
  String get settingsSectionReminders => 'Muistutukset';
  @override
  String get keyboardShortcutsTitle => 'Näppäimistön oikotiet';

  // Settings home (issue #104): the groups the areas sit under.
  @override
  String get settingsGroupApp => 'App';
  @override
  String settingsGroupLibrary(String name) => 'Kirjasto $name';
  @override
  String get settingsGroupLibraryHint => 'pätee vain tähän kirjastoon';
  @override
  String get settingsGroupAppHint => 'pätee kaikkiin kirjastoihin';
  @override
  String get settingsAreaGeneral => 'Yleiset';
  @override
  String settingsGeneralHint({required bool tray}) =>
      tray ? 'Kieli, ilmoitusalue, päivitykset' : 'Kieli, päivitykset';
  @override
  String get settingsAreaHelp => 'Ohje ja tiedot';
  @override
  String get settingsHelpHint =>
      'Komennot, Markdown-lunttilappu, muutoshistoria, diagnostiikka';
  @override
  String get settingsAppearanceHint => 'Teksti, kirjat, sarjakuvat';
  @override
  String get settingsSectionDiagnostics => 'Diagnostiikka';
  @override
  String get settingsAreaJournal => 'Päiväkirja ja kalenteri';
  @override
  String get settingsJournalHint => 'Merkinnät, tapahtumat, muistutukset';
  @override
  String get settingsAreaIndex => 'Hakemisto ja haku';
  @override
  String get settingsIndexHint => 'PDF-tiedostot ja kirjat, hakemiston korjaus';
  @override
  String get settingsSectionSearchMisses => 'Jos haku ei löydä muistiinpanoa';
  @override
  String get reindexSubtitle =>
      'Lukee muistiinpanot levyltä uudelleen. Kokeile ensin tätä.';
  @override
  String get rebuildIndexSubtitle =>
      'Aloittaa tyhjästä. Muistiinpanoihin ei kosketa.';
  @override
  String get settingsAreaTransfer => 'Tuonti, muunto, vienti';
  @override
  String get settingsSectionImport => 'Tuonti';
  @override
  String get settingsSectionConvert => 'Muunto';
  @override
  String get settingsSectionCalendars => 'Kalenterit';
  @override
  String get settingsScopeDevice => 'vain tällä laitteella';
  @override
  String get settingsScopeLibrary => 'tälle kirjastolle, kaikilla laitteilla';

  // Settings home rows.
  @override
  String get settingsAreaFolders => 'Kansiot ja polut';
  @override
  String get settingsAreaTrashHistory => 'Roskakori ja kronologia';
  @override
  String get settingsAreaKeyboardDisabled =>
      'Vaatii yhdistetyn fyysisen näppäimiston';
  @override
  String get settingsSectionUpdates => 'Päivitykset';
  @override
  String get autoUpdateTitle => 'Automaattiset päivitykset';
  @override
  String get autoUpdateSubtitle =>
      'Tarkista GitHub Releases käynnistyksessä ja 6 tunnin välein';
  @override
  String get checkForUpdatesTitle => 'Tarkista päivitykset';
  @override
  String updateAvailableMessage(Object version) =>
      'Niman $version on saatavilla';
  @override
  String get updateUpToDate => 'Niman on ajan tasalla';
  @override
  String get updateNoneFound => 'Uutta versiota ei ole vielä löytynyt';
  @override
  String get updateCheckFailed => 'Päivitysten tarkistus epäonnistui';
  @override
  String get updateInstallerStarted => 'Asennusohjelma käynnistetty';
  @override
  String updateDownloading(Object percent) => 'Ladataan… $percent %';
  @override
  String get updateLater => 'Myöhemmin';
  @override
  String get updateInstallPermissionTitle => 'Salli päivityksen asennus';
  @override
  String get updateInstallPermissionBody =>
      'Android kysyy kerran, ennen kuin Niman voi asentaa omia päivityksiään. '
      'Ota Nimanille käyttöön ”Salli tästä lähteestä” ja palaa: asennus '
      'jatkuu.';
  @override
  String get updateOpenSettings => 'Avaa asetukset';
  @override
  String get updateInstallerFailed => 'Asennusohjelma ei auennut';
  @override
  String get updateInstallPermissionMissing =>
      'Päivitystä ei voi asentaa ennen kuin Nimanille on annettu lupa '
      'asentaa sovelluksia. Ladattu tiedosto säilyy: Lataa asentaa '
      'sen lataamatta sitä uudelleen.';
  @override
  String get updateReleasePage => 'Julkaisusivu';
  @override
  String get updateTestingBuild =>
      'Testiversiot eivät päivitä itseään: asenna seuraava käsin.';
  @override
  String get updateFromAppStore => 'App Store pitää Nimanin ajan tasalla.';
  @override
  String get updateFromReleasePage =>
      'Tietokoneella Niman ei päivitä itseään: lataa uusi versio '
      'GitHubista ja asenna se samoin kuin asensit tämän.';
  @override
  String get settingsSpellCheckTitle => 'Oikoluku';
  @override
  String get settingsSpellCheckSubtitle =>
      'Alleviivaa kirjoitustarkkuusvirheet kirjoittaessa.';
  @override
  String get spellCheckDictionaryTitle => 'Sanakirja';
  @override
  String get spellCheckDictionarySystem => 'Järjestelmän oletus';
  @override
  String get spellCheckDictionaryChoiceTitle => 'Sanakirjojen valinta';
  @override
  String get spellCheckDictionaryChoiceSubtitle =>
      'Valitse kaikki kielet, joilla kirjasto on kirjoitettu. Sana '
      'läpäisee, jos valittu sanakirja tuntee sen; ilman valintaa '
      'päätöstä ohjaa järjestelmän kieli.';
  @override
  String get spellCheckNoDictionaries =>
      'Sanakirjoja ei löytynyt tältä järjestelmältä.';

  // Spelling review (T-PP-09).
  @override
  String get spellCheckTooltip => 'Oikoluku';
  @override
  String get spellCheckTitle => 'Kirjoitustarkkuus';
  @override
  String get spellCheckEmpty => 'Ei kirjoitusvirheita.';
  @override
  String get spellLanguageLabel => 'Muistiinpanon kieli';
  @override
  String get spellLanguageAuto => 'Kirjaston kielet';
  @override
  String get spellLanguageMissing =>
      'Tälle kielelle ei ole sanakirjaa: muistiinpanoa ei '
      'tarkisteta.';
  @override
  String get spellCheckUnavailable =>
      'hunspell ei ole asennettu tälle järjestelmälle.';
  @override
  String get spellCheckNoSuggestions => 'Ei ehdotuksia';
  @override
  String spellCheckCount(int count) => '$count tarkistettavana';
  @override
  String spellCheckLine(int line) => 'rivi $line';
  @override
  String get addWordToDictionary => 'Lisää sanakirjaan';
  @override
  String get spellCheckIgnore => 'Ohita';

  @override
  String indentWidthValue(int spaces) => '$spaces välilyöntiä';

  // Settings: theme (T-M6-05).
  @override
  String get themeBrightnessTitle => 'Kirkkaus';
  @override
  String get themeBrightnessSubtitle => 'Vaalea, tumma tai laitteen asetus';
  @override
  String get themeBrightnessSystem => 'Järjestelmä';
  @override
  String get themeBrightnessDay => 'Vaalea';
  @override
  String get themeBrightnessNight => 'Tumma';
  @override
  String get themeTitle => 'Teema';
  @override
  String get themePaletteSystem => 'Järjestelmä';
  // Settings: the themes page (issue #269).
  @override
  String get settingsSectionThemes => 'Teemat';
  @override
  String get themesInUse => 'Käytössä';
  // Settings: making, renaming, deleting (issue #269).
  @override
  String get themeNewTitle => 'Uusi teema';
  @override
  String get themeNewName => 'Nimi';
  @override
  String get themeNewStartFrom => 'Aloita';
  @override
  String get themeNewRandom => 'Satunnaiset värit';
  @override
  String get themeNameTaken => 'Samanniminen teema on jo olemassa';
  @override
  String themeDeleteBody(String name) =>
      'Poistetaanko „$name“? Sen värit katoavat lopullisesti.';
  @override
  String get themeDuplicate => 'Kopioi';
  @override
  String get themeMenuTooltip => 'Teeman toiminnot';
  // Settings: the theme editor (issue #269).
  @override
  String get themeEdit => 'Muokkaa';
  @override
  String get themeEditorTitle => 'Muokkaa teemaa';
  @override
  String get themeEditorChrome => 'Käyttöliittymä';
  @override
  String get themeEditorMarkdown => 'Markdown';
  @override
  String get themeEditorTaskLists => 'Tehtävälistat (todo.txt)';
  @override
  String get themeEditorCalendar => 'Kalenteri';
  @override
  String get calendarNewEvent => 'Uusi tapahtuma';
  @override
  String get calendarAdd => 'Lisää';
  @override
  String get calendarEndOptional => 'Loppu valinnainen';
  @override
  String get calendarRemindMe => 'Muistuta';
  @override
  String calendarRemindBefore(int minutes) => '$minutes min aiemmin';
  @override
  String get calendarLinePreview => 'Rivi sellaisena kuin se kirjoitetaan';
  @override
  String get calendarAddEvent => 'Lisää tapahtuma';
  @override
  String get calendarOpenInFile => 'Avaa calendar.txt-tiedostossa';
  @override
  String calendarReminderAt(String time) => 'Muistutus klo $time';
  @override
  String get calendarEndsNever => 'Ei pääty koskaan';
  @override
  String calendarEndsOn(String date) => 'Päättyy $date';
  @override
  String get calendarSkipAction => 'Ohita';
  @override
  String get calendarScopeEditTitle => 'Muokkaa toistuvaa tapahtumaa';
  @override
  String get calendarScopeDeleteTitle => 'Poista toistuva tapahtuma';
  @override
  String get calendarScopeThis => 'Tämä tapahtuma';
  @override
  String get calendarScopeFollowing => 'Tämä ja seuraavat tapahtumat';
  @override
  String get calendarScopeAll => 'Kaikki tapahtumat';
  @override
  String get calendarEventDay => 'Päivä';
  @override
  String get journalCalendarTitle => 'Kalenteri';
  @override
  String get journalCalendarNewTabTitle =>
      'Avaa merkinnät uudessa välilehdessä';
  @override
  String get journalCalendarNewTabSubtitle =>
      'Kalenterista avattu merkintä saa oman välilehden eikä korvaa '
      'avointa muistiinpanoa. Puhelimessa kaikki muistiinpanot pysyvät '
      'joka tapauksessa auki.';
  @override
  String get journalEventTimesTitle => 'Tapahtumien ajat';
  @override
  String get journalEventTimesSubtitle =>
      'Kuten tiedostoon kirjoitettu tai kellona omalla vyöhykkeelläsi';
  @override
  String get journalEventTimesWritten => 'Kuten kirjoitettu';
  @override
  String get journalEventTimesClock => 'Kello';
  @override
  String get themeEditorRolesHint =>
      'Jokainen väri on nimetty viedyn tiedoston mukaan';
  @override
  String get themeEditorDiscardTitle => 'Hylkää muutokset';
  @override
  String get themeEditorDiscardBody => 'Muuttamiasi värejä ei tallenneta';
  @override
  String get themeEditorDiscard => 'Hylkää';
  @override
  String get themeEditorBadColor => 'Käytä muotoa #RRGGBB';
  // Settings: moving a theme in and out (issue #269).
  @override
  String get themeExport => 'Vie';
  @override
  String themeExportDone(String where) => 'Teema viety kohteeseen $where';
  @override
  String themeFileFailed(String error) => 'Teemaa ei voitu siirtää: $error';
  @override
  String get themeImport => 'Tuo';
  @override
  String get themeImportInvalid => 'Tämä tiedosto ei ole Niman-teema';
  @override
  String themeImportVersion(int version) =>
      'Tämä teema on uudemmasta Nimanista (versio $version)';
  @override
  String themeImportBadRole(String role) =>
      'Tiedosto ei anna väriä kohteelle „$role“';

  // Settings: text size (T-M6-12).
  @override
  String get uiTextScaleTitle => 'Käyttöliittymätekstin koko';
  @override
  String get uiTextScaleSubtitle =>
      'Puu, välilehdet ja dialogit; järjestelmän asetuksen päälle';
  @override
  String get noteTextScaleTitle => 'Muistiinpanon tekstin koko';
  @override
  String get noteTextScaleSubtitle => 'Muokkain ja esikatselu aina samassa';
  @override
  String get sourceFontTitle => 'Lähdetekstieditorin fontti';
  @override
  String get sourceFontSubtitle =>
      'Fontti, jolla lähdetekstipaneeli on ladottu; esikatselu pitää '
      'muistiinpanon oman';
  @override
  String get sourceFontMonospace => 'Tasaleveä';
  @override
  String get sourceFontSansSerif => 'Ilman päätteitä';
  @override
  String get sourceFontSerif => 'Päätteellinen';
  @override
  String get epubLookTitle => 'Kirjojen ulkoasu';
  @override
  String get epubLookSubtitle =>
      'EPUB-kirjojen teema, fontti ja tekstin koko, muistiinpanoista erillään';
  @override
  String get epubSameAsApp => 'Kuten sovellus';
  @override
  String get epubFontTitle => 'Fontti';
  @override
  String get epubFontSerif => 'Päätteellinen';
  @override
  String get epubFontSans => 'Päätteetön';
  @override
  String get epubFontMono => 'Tasalevyinen';
  @override
  String get epubTextSizeTitle => 'Tekstin koko';
  @override
  String get epubScopeThis => 'Tämä kirja';
  @override
  String get epubScopeAll => 'Kaikki kirjat';
  @override
  String get epubScopeThisHint =>
      'Tässä tehdyt muutokset koskevat vain tätä kirjaa';
  @override
  String get epubScopeAllHint => 'Kirjoille, joilla ei ole omia valintoja';
  @override
  String get epubUseSharedLook => 'Käytä kaikkien kirjojen arvoja';
  @override
  String get epubThemeForAll => 'Tämä välilehti koskee kaikkia kirjoja';
  @override
  String get epubTwoPagesTitle => 'Kaksi sivua leveällä näytöllä';
  @override
  String get epubHyphenateTitle => 'Tavutus';
  @override
  String get epubHyphenateMissing => 'Ei saatavilla tämän kirjan kielelle';
  @override
  String get epubIndentTitle => 'Ensimmäisen rivin sisennys';
  @override
  String get epubWeightTitle => 'Tekstin paksuus';
  @override
  String get epubWeightOnlyLiterata => 'Vain Literatalla';
  @override
  String get epubTabText => 'Teksti';
  @override
  String get epubTabParagraphs => 'Kappaleet';
  @override
  String get epubTabPage => 'Sivu';
  @override
  String get epubLetterSpacingTitle => 'Kirjainväli';
  @override
  String get epubWordSpacingTitle => 'Sanaväli';
  @override
  String get epubLineSpacingTitle => 'Riviväli';
  @override
  String get epubParagraphSpacingTitle => 'Kappaleväli';
  @override
  String get epubMarginTitle => 'Marginaalit';
  @override
  String get epubColumnAsNotes => 'Kuten muistiinpanoissa';
  @override
  String get epubJustifyTitle => 'Tasattu teksti';
  @override
  String get epubSpacingNone => 'Ei mitään';
  @override
  String get epubResetTab => 'Palauta tämä välilehti';
  @override
  String get epubColumnFull => 'Teksti täyttää jo näytön';

  // Books: reading progress (#1275).
  @override
  String epubProgressBook(int percent, int chapter, int chapters) =>
      '$percent % kirjasta · luku $chapter/$chapters';
  @override
  String epubProgressTime(String chapter, String book) =>
      'Luku ≈ $chapter · Kirja ≈ $book';
  @override
  String readingTimeValue(int hours, int minutes) =>
      hours == 0 ? '$minutes min' : '$hours t $minutes min';
  @override
  String get epubProgressShowBook => 'Näytä edistyminen kirjassa';
  @override
  String get epubProgressShowTime => 'Näytä jäljellä oleva aika';
  @override
  String get epubProgressShowChapter => 'Näytä edistyminen luvussa';
  @override
  String get epubMoreTooltip => 'Lisää tälle kirjalle';

  @override
  String get epubEditAction => 'Muokkaa tekstiä';

  @override
  String get epubEditFromHere => 'Muokkaa tästä alkaen';

  @override
  String get epubEditPreviousChapter => 'Edellinen luku';

  @override
  String get epubEditNextChapter => 'Seuraava luku';

  @override
  String get epubEditChecking => 'Tarkistetaan, voiko tätä kirjaa muokata…';

  @override
  String get epubEditNeedsLibrary =>
      'Lisää kirja kirjastoon muokataksesi sitä.';

  @override
  String get epubEditProtected =>
      'Tämä kirja on suojattu (DRM): sitä ei voi muokata.';

  @override
  String get epubEditSigned =>
      'Tämän kirjan on allekirjoittanut sen julkaisija: muutos rikkoisi '
      'allekirjoituksen.';

  @override
  String get epubEditUnsupportedZip =>
      'Tämän kirjan tiedosto on rakennettu tavalla, jota ei voi kirjoittaa '
      'uudelleen turvallisesti.';

  @override
  String get epubEditNotABook => 'Tämä tiedosto ei ole EPUB-kirja.';

  @override
  String get epubEditUnreadable =>
      'Tätä kirjaa ei voitu lukea tarkistusta varten.';

  @override
  String epubEditLocked(String reason) => 'Vain luku: $reason';

  @override
  String epubEditChapterLocked(String reason) =>
      'Tätä lukua ei voi muokata: $reason';

  @override
  String epubEditChanged(int count) => count == 0
      ? 'Ei muutoksia'
      : count == 1
      ? '1 kappale muutettu'
      : '$count kappaletta muutettu';

  @override
  String get epubEditDraftKept => 'Luonnos tallennettu tälle laitteelle';

  @override
  String epubEditStrip(int count) => count == 1
      ? '1 kappale odottaa tallennusta'
      : '$count kappaletta odottaa tallennusta';

  @override
  String get epubEditStripMerged =>
      'Kirja muuttui sen jälkeen, kun kirjoitit nämä muutokset. Ne käytettiin '
      'uudelleen niissä kohdissa, joissa teksti on sama.';

  @override
  String get epubEditContinue => 'Jatka muokkausta';

  @override
  String get epubEditDiscard => 'Hylkää';

  @override
  String get epubEditDiscardTitle => 'Hylätäänkö muutokset?';

  @override
  String get epubEditDiscardBody =>
      'Tämän kirjan tallentamattomat muutokset menetetään. Tätä ei voi kumota.';

  @override
  String epubEditUnplacedBanner(int count) => count == 1
      ? 'Yhtä kappaleistasi ei voitu sijoittaa muuttuneeseen kirjaan'
      : '$count kappaleistasi ei voitu sijoittaa muuttuneeseen kirjaan';

  @override
  String get epubEditShow => 'Näytä';

  @override
  String get epubEditUnplacedTitle => 'Kappaleet, joita ei voitu sijoittaa';

  @override
  String get epubEditUnplacedBody =>
      'Kirja muuttui sen jälkeen, kun kirjoitit nämä. Ne säilytetään tässä, '
      'kunnes laitat ne oikeaan paikkaan tai hylkäät ne.';

  @override
  String get epubEditCopy => 'Kopioi';

  @override
  String get epubEditDismiss => 'Hylkää';

  @override
  String get epubEditBookChanged =>
      'Kirja on muuttunut levyllä sen avaamisen jälkeen. Se luetaan uudelleen.';

  @override
  String get epubEditLoadFailed => 'Tätä lukua ei voitu avata muokattavaksi.';

  @override
  String epubEditEditorLabel(String chapter) => 'Muokataan: $chapter';

  @override
  String get epubEditLineBreak => 'Rivinvaihto kappaleessa';

  @override
  String get epubEditNewParagraph => 'Uusi kappale';

  @override
  String get epubEditLeaveTitle =>
      'Poistutaanko tallentamattomien muutosten kanssa?';

  @override
  String get epubEditLeaveBody =>
      'Muutoksiasi ei ole vielä tallennettu kirjaan. Säilytä ne luonnoksena '
      'tällä laitteella jatkaaksesi myöhemmin tai hylkää ne: tätä ei voi '
      'kumota.';

  @override
  String get epubEditLeaveKeep => 'Säilytä luonnos ja poistu';

  @override
  String get epubEditPreviousChange => 'Edellinen muutos';

  @override
  String get epubEditNextChange => 'Seuraava muutos';

  @override
  String get epubEditNoChangeToShow =>
      'Tekstissä ei ole mitään näytettävää: jäljellä olevat muutokset ovat '
      'poistamiasi kappaleita.';

  @override
  String get epubEditReadTooltip =>
      'Takaisin lukemiseen. Muutoksesi säilyvät luonnoksena tällä laitteella.';

  @override
  String get epubEditSaveTooltip =>
      'Tarkista muutokset ja tallenna ne sitten kirjaan';

  @override
  String get epubEditCancelTooltip =>
      'Poistu muokkaimesta. Jos muutoksia on, valitset itse, mitä niille '
      'tehdään.';

  @override
  String get epubReplaceTitle => 'Korvaa kirjassa';

  @override
  String epubReplaceFound(int hits, int chapters) =>
      'Osumia: $hits · lukuja: $chapters';

  @override
  String epubReplaceChosen(int count) => 'valittu: $count';

  @override
  String get epubReplaceChooseAll => 'Valitse kaikki osumat';

  @override
  String get epubReplaceScope =>
      'Haku kattaa otsikot, kappaleet, luettelokohdat, lainaukset ja '
      'alaviitteet, ei taulukoita eikä koodia.';

  @override
  String epubReplaceButton(int count) => 'Korvaa valitut ($count)';

  @override
  String epubReplaceRow(String before, String after) =>
      '”$before” muuttuu muotoon ”$after”';

  @override
  String epubReplaceDone(int count) => 'Korvattu: $count.';

  @override
  String epubReplaceLeft(int count) => 'Ei korvattu: $count';

  @override
  String get epubReplaceWhyLocked => 'tekstissä, jota ei voi muokata';

  @override
  String get epubReplaceWhyChanged => 'teksti muuttui sillä välin';

  @override
  String get epubReplaceWhyEmpties => 'kappaleesta ei jäisi mitään';

  @override
  String get epubReplaceWhyLink => 'linkki jäisi ilman tekstiä';

  @override
  String get epubReplaceWhyUnwritable => 'sanoja ei voi kirjoittaa siihen';

  @override
  String get epubReplaceWhyUnopened => 'lukua ei voitu avata';

  @override
  String get epubLockBytes =>
      'sen tekstiä ei voi kirjoittaa takaisin tavu tavulta';

  @override
  String get epubLockNotXml => 'luku ei ole oikein muodostettu';

  @override
  String get epubLockNoBody => 'luvulla ei ole runko-osaa';

  @override
  String get epubLockNotTraced => 'sen paikkaa kirjassa ei löytynyt';

  @override
  String get epubLockSeveralElements => 'se koostuu useasta kirjan elementistä';

  @override
  String get epubLockMergedCells => 'taulukko, jossa on yhdistettyjä soluja';

  @override
  String get epubLockNestedTable => 'taulukko taulukon sisällä';

  @override
  String get epubLockUnevenRows =>
      'taulukko, jonka riveillä on eri määrä soluja';

  @override
  String get epubLockSvg => 'vektoripiirros';

  @override
  String get epubLockFormula => 'kaava';

  @override
  String get epubLockForeign =>
      'se sisältää elementin, jota teksti ei voi säilyttää';

  @override
  String get epubLockMissingPicture => 'kuva, jota kirjassa ei ole';

  @override
  String get epubLockCode => 'koodi';

  @override
  String get epubLockTerm => 'määritelmäluettelon termi';

  @override
  String get epubLockCallout => 'korostettu laatikko tai kaavio';

  @override
  String get epubLockTextAfterList => 'sanoja sisäkkäisen luettelon jälkeen';

  @override
  String get epubLockFrontMatter => 'frontmatter';

  @override
  String get epubLockHtmlBlock => 'HTML-lohko';

  @override
  String get epubLockLinkDefinition => 'linkin määritelmä';

  @override
  String get epubLockColumns => 'sarakkeet';

  @override
  String get epubLockAppBlock => 'lohko, jota kirja ei voi sisältää';

  @override
  String get epubLockContents => 'kirjan sisällysluettelo';

  @override
  String epubFailNotStorable(String what) =>
      'Kirja ei voi tallentaa tätä: $what.';

  @override
  String get epubFailNoteAdded =>
      'Alaviitettä ei voi lisätä: luvun alaviitteet kuuluvat kirjalle.';

  @override
  String get epubFailNoteStillCited =>
      'Alaviitteen teksti poistettiin, vaikka luku viittaa siihen yhä.';

  @override
  String get epubFailDanglingNote =>
      'On viittaus alaviitteeseen, jota ei ole olemassa.';

  @override
  String get epubFailTableColumns =>
      'Taulukon sarakkeita ei voi lisätä eikä poistaa.';

  @override
  String get epubFailTableAlignment =>
      'Taulukon sarakkeille ei voi antaa tasausta.';

  @override
  String get epubFailTaskBox =>
      'Valintaruutua ei voi lisätä luettelokohtaan eikä poistaa siitä.';

  @override
  String get epubFailKindChange => 'Lohkosta ei voi tehdä tämänlaista lohkoa.';

  @override
  String get epubFailNoPlace => 'Luvussa ei ole paikkaa tälle lohkolle.';

  @override
  String get epubFailFormatting => 'Tämän kappaleen muotoilua ei voi muuttaa.';

  @override
  String get epubFailRunsMerge =>
      'Tämän poistaminen yhdistäisi sen molemmin puolin olevan tekstin '
      'yhdeksi kappaleeksi.';

  @override
  String get epubFailItemShape =>
      'Luettelokohta tai alaviite voi sisältää vain yhden lohkon.';

  @override
  String get epubFailEmptyChapter => 'Lukuun ei jäisi tekstiä.';

  @override
  String get epubFailUnreadable =>
      'Kirjan lohkoa ei voitu lukea turvallisesti.';

  @override
  String get epubFailMismatch =>
      'Luku ei lukisi takaisin sellaisena kuin se kirjoitettiin.';

  @override
  String get epubFailMalformed => 'Luku ei olisi oikein muodostettu.';

  @override
  String get epubEditElsewhere => 'Tätä kirjaa muokataan toisessa paikassa.';

  @override
  String epubReviewTitleIn(int count, String book) => count == 1
      ? '1 kappale muutettu kirjassa ”$book”'
      : '$count kappaletta muutettu kirjassa ”$book”';

  @override
  String get epubReviewWorking => 'Luetaan muutoksiasi…';

  @override
  String get epubReviewKindChanged => 'Muutettu';

  @override
  String get epubReviewKindReformatted => 'Muotoilu muutettu';

  @override
  String get epubReviewKindAdded => 'Lisätty';

  @override
  String get epubReviewKindRemoved => 'Poistettu';

  @override
  String get epubReviewKindMoved => 'Siirretty';

  @override
  String get epubReviewBefore => 'Ennen';

  @override
  String get epubReviewAfter => 'Jälkeen';

  @override
  String get epubReviewUndo => 'Kumoa tämä muutos';

  @override
  String epubReviewHintFollow(int count) => count == 1
      ? '1 muistiinpanojesi merkintä päivitetään'
      : '$count muistiinpanojesi merkintää päivitetään';

  @override
  String epubReviewHintLost(int count) => count == 1
      ? '1 merkintä jää muistiinpanoonsa, eikä sille ole enää paikkaa kirjassa'
      : '$count merkintää jää muistiinpanoihinsa, eikä niille ole enää '
            'paikkaa kirjassa';

  @override
  String epubReviewHighlights(int count) => count == 1
      ? '1 korostus seuraa tekstiä'
      : '$count korostusta seuraa tekstiä';

  @override
  String epubReviewAnnotations(int count) => count == 1
      ? '1 merkintä seuraa tekstiä'
      : '$count merkintää seuraa tekstiä';

  @override
  String epubReviewBookmarks(int count) => count == 1
      ? '1 kirjanmerkki seuraa tekstiä'
      : '$count kirjanmerkkiä seuraa tekstiä';

  @override
  String epubReviewLinks(int count) => count == 1
      ? '1 tähän kirjaan osoittava linkki päivitetään'
      : '$count tähän kirjaan osoittavaa linkkiä päivitetään';

  @override
  String epubReviewLost(int count) => count == 1
      ? '1 kohdalla ei ole enää paikkaa kirjassa. Sen korostus jää '
            'muistiinpanoon.'
      : '$count kohdalla ei ole enää paikkaa kirjassa. Niiden korostukset '
            'jäävät muistiinpanoihin.';

  @override
  String epubReviewLostItem(String note, String quote) => '$note: ”$quote”';

  @override
  String epubReviewQuotesKept(int count) => count == 1
      ? '1 lainaus, jonka muutit muistiinpanoissasi, jätetään ennalleen.'
      : '$count lainausta, jotka muutit muistiinpanoissasi, jätetään '
            'ennalleen.';

  @override
  String epubReviewUnread(int count) => count == 1
      ? '1 muistiinpanoa ei voitu lukea. Sitä yritetään uudelleen '
            'tallennettaessa.'
      : '$count muistiinpanoa ei voitu lukea. Niitä yritetään uudelleen '
            'tallennettaessa.';

  @override
  String get epubReviewTrash =>
      'Kirja entisessä muodossaan siirtyy Korisiin, josta voit palauttaa sen.';

  @override
  String epubReviewSyncSize(String size) =>
      'Synkronointi lähettää koko tiedoston uudelleen ($size).';

  @override
  String get epubReviewNoTrash =>
      'Korisi on pois päältä: kirjan entiseen muotoon ei ole paluuta.';

  @override
  String get epubReviewNoTrashConfirm => 'Tallenna ilman paluuta';

  @override
  String get epubReviewCannot => 'Tätä kappaletta ei voi kirjoittaa';

  @override
  String get epubReviewGoTo => 'Siirry kappaleeseen';

  @override
  String get epubReviewSave => 'Tallenna kirjaan';

  @override
  String get epubReviewDiscardAll => 'Hylkää kaikki';

  @override
  String get epubReviewKeepWriting => 'Jatka kirjoittamista';

  @override
  String get epubCoverMenu => 'Aseta kansi…';

  @override
  String get epubCoverTitle => 'Aseta kansi';

  @override
  String get epubCoverCurrent => 'Nykyinen kansi';

  @override
  String get epubCoverNew => 'Uusi kansi';

  @override
  String get epubCoverChoose => 'Valitse kuva…';

  @override
  String get epubCoverFromLibrary => 'Kirjastosta…';

  @override
  String get epubCoverPaste => 'Liitä kuva';

  @override
  String get epubCoverLink => 'Kuvan osoite';

  @override
  String get epubCoverClipboardEmpty => 'Leikepöydällä ei ole kuvaa.';

  @override
  String get epubCoverNotAPicture =>
      'Tämä ei ole kuva, jonka Niman osaa lukea.';

  @override
  String get epubCoverTooLarge => 'Tämä kuva on liian suuri.';

  @override
  String get epubRewriteUnsaved =>
      'Tätä kirjaa muokataan tai siinä on tallentamattomia muutoksia. '
      'Tallenna tai hylkää ne ja yritä sitten uudelleen.';

  @override
  String get epubRewriteChangedOnDisk =>
      'Kirja muuttui levyllä sillä välin, eikä mitään kirjoitettu. Yritä '
      'uudelleen.';

  @override
  String get epubCoverSet => 'Kansi asetettu.';

  @override
  String get epubCoverSetTrash =>
      'Kansi asetettu. Kirja entisessä muodossaan on roskakorissa.';

  @override
  String get epubDetailsMenu => 'Muokkaa tietoja…';

  @override
  String get epubDetailsTitle => 'Muokkaa tietoja';

  @override
  String get epubDetailsTitleMissing => 'Kirja tarvitsee nimen.';

  @override
  String get epubDetailsAddAuthor => 'Lisää tekijä';

  @override
  String get epubDetailsSortedAs => 'Lajitellaan nimellä';

  @override
  String get epubDetailsNumber => 'Numero';

  @override
  String get epubDetailsNumberWrong => 'Kirjoita luku, esimerkiksi 3 tai 2.5.';

  @override
  String get epubDetailsYear => 'Vuosi';

  @override
  String get epubDetailsYearWrong =>
      'Kirjoita vuosi numeroin, esimerkiksi 1923.';

  @override
  String get epubDetailsPublisher => 'Kustantaja';

  @override
  String get epubDetailsLanguageWrong =>
      'Kirjoita kielikoodi, esimerkiksi fi, en tai pt-BR.';

  @override
  String epubDetailsIdentifier(String id) => 'Tunniste: $id';

  @override
  String get epubDetailsSubjects => 'Aiheet';

  @override
  String get epubDetailsAddSubject => 'Lisää aihe';

  @override
  String get epubDetailsDescriptionNote =>
      'Kuvauksessa on muotoiluja, jotka häviävät, jos muutat sitä.';

  @override
  String get epubDetailsSavedTrash =>
      'Tallennettu kirjaan. Kirja entisessä muodossaan on roskakorissa.';

  @override
  String get epubContentsDamaged =>
      'Tämän kirjan sisällysluettelo on virheellisessä tiedostossa, eikä '
      'sitä voi muokata.';

  @override
  String get epubContentsEdit => 'Muokkaa sisällystä';

  @override
  String get epubContentsNone => 'Tässä kirjassa ei ole sisällysluetteloa.';

  @override
  String get epubContentsAddHere => 'Lisää kohta tähän';

  @override
  String get epubContentsFind => 'Etsi otsikot tekstistä';

  @override
  String get epubContentsNoHeadings =>
      'Tekstissä ei ole otsikoita, joita ei jo olisi sisällyksessä.';

  @override
  String get epubContentsNote =>
      'Kohdan poistaminen ei poista lukua: teksti, korostukset ja linkit '
      'pysyvät paikoillaan.';

  @override
  String get epubContentsNotShown =>
      'Ei näy luettaessa: sillä ei ole otsikkoa tai mitään avattavaa.';

  @override
  String get epubContentsFromText => 'Tekstistä';

  @override
  String get epubContentsDiffers =>
      'Tässä kirjassa on kaksi sisällysluetteloa, uudemmille ja vanhemmille '
      'lukulaitteille, eivätkä ne täsmää. Tallennettuina ne täsmäävät.';

  @override
  String get epubContentsOnlyStart =>
      'Tässä luvussa ei voi merkitä mitään, joten kohta avautuu sen alusta.';

  @override
  String get epubContentsEmpty =>
      'Sisällysluettelossa on oltava vähintään yksi kohta.';

  @override
  String epubContentsLevel(int level) => 'Taso $level';

  @override
  String get shelfDescriptionMore => 'Näytä enemmän';

  @override
  String get shelfDescriptionLess => 'Näytä vähemmän';

  @override
  String get epubReviewUnplacedNote => 'Ei sijoitettu: jää luonnokseesi';

  @override
  String get epubReviewEmpty => 'Ei ole mitään tallennettavaa.';

  @override
  String get epubReviewBroken => 'Muutoksia ei voitu tarkastaa.';

  @override
  String get epubReviewBrokenChanged =>
      'Kirja muuttui levyllä. Palaa muokkaimeen: kirja luetaan uudelleen.';

  @override
  String get epubSaving => 'Tallennetaan…';

  @override
  String get epubSaved => 'Tallennettu kirjaan.';

  @override
  String get epubSaveChanged =>
      'Kirja muuttui levyllä, kun kirjoitit. Muutoksesi käytettiin sen uuteen '
      'tekstiin: tarkista ne ja tallenna uudelleen.';

  @override
  String get epubSaveUnverified =>
      'Uusi kirja ei täsmännyt vanhaan, joten mitään ei muutettu.';

  @override
  String get epubSaveRefused =>
      'Tätä kirjaa ei voi enää muokata, joten mitään ei muutettu.';

  @override
  String get epubSaveUnwritable =>
      'Kirjaa ei voitu kirjoittaa: tilaa tai oikeuksia ei ole. Mitään ei '
      'muutettu.';

  @override
  String get epubSaveStale =>
      'Teksti muuttui muutoksia tarkistettaessa. Tarkista ne ja tallenna '
      'uudelleen.';

  @override
  String epubSavedNotesFailed(int count) => count == 1
      ? 'Kirja on tallennettu, mutta 1 muistiinpanoa ei voitu päivittää.'
      : 'Kirja on tallennettu, mutta $count muistiinpanoa ei voitu päivittää.';

  @override
  String get epubSaveTryAgain => 'Yritä uudelleen';

  @override
  String get epubSaveUnexpected =>
      'Kirjaa ei voitu tallentaa. Mitään ei muutettu; tiedot ovat lokissa.';

  @override
  String get epubShowControlsHint => 'Näytä hallintapainikkeet';
  @override
  String get epubStatusClockTitle => 'Kello koko näytössä';
  @override
  String get epubStatusBatteryTitle => 'Akku koko näytössä';
  @override
  String get epubStatusSubtitle => 'Kun luet kirjaa koko näytössä';

  // Books: read aloud (#1276).
  @override
  String get readAloud => 'Lue ääneen';
  @override
  String get readAloudFromHere => 'Lue ääneen tästä';
  @override
  String get readAloudStop => 'Lopeta lukeminen';
  @override
  String get readAloudPrevious => 'Edellinen kappale';
  @override
  String get readAloudNext => 'Seuraava kappale';
  @override
  String get readAloudPause => 'Tauko';
  @override
  String get readAloudResume => 'Jatka';
  @override
  String readAloudSpeed(String speed) => 'Nopeus $speed';
  @override
  String get readAloudSpeedTitle => 'Nopeus';
  @override
  String get readAloudVoice => 'Ääni';
  @override
  String get readAloudVoiceTitle => 'Ääni ja nopeus';
  @override
  String readAloudVoiceNumber(int n) => 'Ääni $n';
  @override
  String get readAloudDefault => 'Oletusääni';
  @override
  String get readAloudLanguage => 'Kieli';
  @override
  String get readAloudFromBook => 'kirjasta';
  @override
  String get readAloudOnDevice => 'laitteessa';
  @override
  String get readAloudNeedsNetwork => 'tarvitsee verkon';
  @override
  String readAloudListen(String voice) => 'Kuuntele: $voice';
  @override
  String get readAloudSettings => 'Tekstistä puheeksi -asetukset';
  @override
  String get readAloudBackToVoice => 'Takaisin ääneen';
  @override
  String readAloudWhere(String chapter, int paragraph, int paragraphs) =>
      '$chapter · kappale $paragraph/$paragraphs';
  @override
  String get readAloudPaused => 'Tauolla';
  @override
  String get readAloudDeviceVoice => 'laitteen ääni';
  @override
  String readAloudNoVoiceTitle(String language) =>
      'Ei ääntä kielelle $language';
  @override
  String readAloudNoVoiceBody(String language) =>
      'Tämä kirja on kielellä $language, mutta laitteessa ei ole sille ääntä. '
      'Voit asentaa äänen järjestelmän tekstistä puheeksi -asetuksista tai '
      'lukea kirjan oletusäänellä.';
  @override
  String get readAloudUseDefault => 'Käytä oletusääntä';
  @override
  String get readAloudInstallVoice => 'Asenna ääni';
  @override
  String get readAloudSample => 'Näin tämä ääni lukee.';
  @override
  String get readAloudChannel => 'Ääneen lukeminen';

  // Settings: preview mode.
  // Settings: editor formatting.
  @override
  String get linkTypeTitle => 'Linkin muoto';
  @override
  String get linkTypeSubtitle => 'Mitä linkkipainike kirjoittaa muokkainnin';
  @override
  String get linkTypeWikilink => 'Wikilinkki';
  @override
  String get linkTypeMarkdown => 'Markdown';
  @override
  String get linkUpdateTitle =>
      'Päivitä linkit uudelleennimeämisen tai siirron jälkeen';
  @override
  String get linkUpdateSubtitle =>
      'Mitä tapahtuu linkeille, jotka osoittavat uudelleennimettyyn tai '
      'siirrettyyn muistiinpanoon tai kansioon';
  @override
  String get linkUpdateAutomatic => 'Automaattisesti';
  @override
  String get linkUpdateAsk => 'Kysy joka kerta';
  @override
  String get linkUpdateNever => 'Ei koskaan';
  @override
  String get linkUpdateAskTitle => 'Päivitetäänkö linkit?';
  @override
  String linkUpdateAskBody(int notes) =>
      'Siirrettyyn viittaavat muistiinpanot: $notes. Päivitetäänkö niiden '
      'linkit?';
  @override
  String get linkUpdateConfirm => 'Päivitä';
  @override
  String get linkUpdateKeep => 'Jätä ennalleen';
  @override
  String get newItemLocationTitle => 'Luo uudet muistiinpanot ja kansiot';
  @override
  String get newItemLocationRoot => 'Kirjaston juureen';
  @override
  String get newItemLocationOpenNote => 'Avoimen muistiinpanon kansioon';
  @override
  String get indentWidthTitle => 'Sisäännyrjäyksen leveys';
  @override
  String get indentWidthSubtitle =>
      'Välilyöntien määrä, joka lisätään sisäännyrjäyksen tasolla '
      'muokkainnissa';

  // Settings: language (T-L10N-04).
  @override
  String get languageTitle => 'Kieli';
  @override
  String get languageSubtitle => 'Itse sovelluksen tekstin kieli';
  @override
  String get languageSystem => 'Järjestelmä';
  @override
  String get weekStartTitle => 'Viikon ensimmäinen päivä';
  @override
  String get weekStartSubtitle =>
      'Mistä kalenterit aloittavat viikon. Oletuksena järjestelmän; tässä '
      'valittu päivä pätee kirjaston kaikilla laitteilla.';
  @override
  String get weekStartSystem => 'Järjestelmä';

  // List note kind (T-TK-02).
  @override
  String get listAddHint => 'Lisää kohde';
  @override
  String get listAddTooltip => 'Lisää kohde';
  @override
  String get listEmpty => 'Ei vielä kohteita';
  @override
  String get listDragHandleLabel => 'Muuta kohteen järjestys';
  @override
  String get shoppingListName => 'Ostoslista';
  @override
  String get checklistName => 'Tarkistuslista';
  @override
  String get shoppingQuantityLabel => 'Määrä';

  // Audio note kind (issue #56).
  @override
  String get audioEmpty => 'Ei vielä äänityksiä';
  @override
  String get audioRecord => 'Äänitä';
  @override
  String get audioStop => 'Pysäytä';
  @override
  String get audioPlay => 'Toista';
  @override
  String get audioDelete => 'Poista äänitys';
  @override
  String get audioImport => 'Tuo äänitiedosto';
  @override
  String get audioRecording => 'Äänitetään…';
  @override
  String get audioPermissionDenied =>
      'Mikrofonin käyttöoikeus evätty — äänittäminen edellyttää sitä.';
  @override
  String get newAudioNoteTitle => 'Uusi äänimuistiinpano';
  @override
  String get newAudioNoteDefault => 'Äänitykseni';
  @override
  String get showAudioTooltip => 'Näytä äänitykset';
  @override
  String get audioMessageHint => 'Kirjoita muistiinpano…';
  @override
  String get audioSend => 'Lähetä';
  @override
  String get audioRename => 'Nimeä äänitys uudelleen';
  @override
  String get audioDescriptionHint => 'Kuvaile tätä äänitystä…';
  @override
  String get audioEditDescription => 'Muokkaa kuvausta';
  @override
  String get audioCopyDescription => 'Kopioi kuvaus';
  @override
  String get audioDescriptionCopied => 'Kuvaus kopioitu';
  @override
  String get audioDeleteNote => 'Poista muistiinpano';
  @override
  String get audioEditNote => 'Muokkaa muistiinpanoa';
  @override
  String get audioPause => 'Tauko';
  @override
  String get audioSpeed => 'Toistonopeus';
  @override
  String get audioEditTitle => 'Muokkaa otsikkoa';
  @override
  String get audioTitleHint => 'Anna tallenteelle otsikko…';
  @override
  String audioUntitled(int n) => 'Tallenne $n';
  @override
  String get audioMoreActions => 'Lisää toimintoja';
  @override
  String get audioDiscardRecording => 'Hylkää tallenne';
  @override
  String get audioPauseRecording => 'Keskeytä äänitys';
  @override
  String get audioResumeRecording => 'Jatka äänitystä';
  @override
  String get audioRecordingPaused => 'Tauolla';
  @override
  String get audioSavingRecording => 'Tallennetaan…';

  @override
  String get audioSlideUpToLock => 'Liu’uta ylös lukitaksesi';
  @override
  String get audioPlayFailed => 'Äänen toisto ei onnistunut';

  // Launcher quick actions (T-SC-02), in the order they are published.
  @override
  String get shortcutQuickNote => 'Pikamuistiinpano';
  @override
  String get trayOpen => 'Avaa Niman';
  @override
  String get trayQuit => 'Lopeta';
  @override
  String get closeToTrayTitle => 'Sulje ilmoitusalueelle';
  @override
  String get closeToTraySubtitle =>
      'Ikkunan × piilottaa Nimanin ja jättää sen käyntiin, joten muistutukset '
      'tulevat edelleen. Lopetus kuvakkeen valikosta.';
  @override
  String get shortcutNewTodo => 'Uusi tehtävä';
  @override
  String get shortcutNewNote => 'Uusi muistiinpano';
  @override
  String get shortcutNewList => 'Uusi lista';
  @override
  String get shortcutNewAudio => 'Uusi äänimuistiinpano';
  @override
  String get shortcutToggleSidebar => 'Näytä tai piilota suodatin';
  @override
  String get shortcutCloseTab => 'Sulje nykyinen muistiinpano';
  @override
  String get shortcutReopenTab => 'Avaa suljettu välilehti uudelleen';
  @override
  String get shortcutNextTab => 'Seuraava avoin muistiinpano';
  @override
  String get shortcutPreviousTab => 'Edellinen avoin muistiinpano';
  @override
  String get shortcutNoteBack => 'Takaisin';
  @override
  String get shortcutNoteForward => 'Eteenpäin';
  @override
  String get shortcutEditorSection => 'Muokkainnissa';
  @override
  String get shortcutFormatSection => 'Muotoilu';
  @override
  String get shortcutCursorSection => 'Kohdistin ja valinta';
  @override
  String get cursorWordLeft => 'Sana vasemmalle';
  @override
  String get cursorWordRight => 'Sana oikealle';
  @override
  String get cursorRowStart => 'Rivin alku';
  @override
  String get cursorRowEnd => 'Rivin loppu';
  @override
  String get cursorLineStart => 'Lähderivin alku';
  @override
  String get cursorLineEnd => 'Lähderivin loppu';
  @override
  String get cursorNoteStart => 'Muistiinpanon alku';
  @override
  String get cursorNoteEnd => 'Muistiinpanon loppu';
  @override
  String get cursorParagraphUp => 'Edellinen kappale';
  @override
  String get cursorParagraphDown => 'Seuraava kappale';
  @override
  String get cursorPageUp => 'Sivu ylös';
  @override
  String get cursorPageDown => 'Sivu alas';
  @override
  String get cursorDeleteWordBefore => 'Poista edellinen sana';
  @override
  String get cursorDeleteWordAfter => 'Poista seuraava sana';
  @override
  String get cursorDeleteToLineStart => 'Poista lähderivin alkuun asti';
  @override
  String get cursorDeleteToLineEnd => 'Poista lähderivin loppuun asti';
  @override
  String cursorSelect(String what) => 'Valitse: $what';
  @override
  String get shortcutFind => 'Etsi';
  @override
  String get shortcutReplace => 'Etsi ja korvaa';
  @override
  String get shortcutSavingNote =>
      'Muutokset tallentuvat automaattisesti, joten tallennuksen oikotietä '
      'ei ole.';

  // Editor status bar.
  @override
  String get noteStatusLoading => 'Ladataan…';
  @override
  String get noteStatusSaving => 'Tallennetaan…';
  @override
  String get noteStatusUnsaved => 'Tallentamaton';
  @override
  String get noteStatusSaved => 'Tallennettu';
  @override
  String get noteStatusError => 'Virhe';
  @override
  String get noteStatusSaveFailed => 'Ei tallennettu · yritä uudelleen';
  @override
  String get noteSaveFailedSnack =>
      'Muistiinpanoa ei voitu tallentaa. Niman yrittää uudelleen.';
  @override
  String get noteStatusGone => 'Ei levyllä · tallenna uudelleen';
  @override
  String get noteGoneSnack =>
      'Tätä muistiinpanoa ei enää ole levyllä. Sen teksti säilyy tässä '
      '– tallenna se uudelleen napauttamalla tilaa.';
  @override
  String noteHeldSaveFailed(String name) =>
      'Muistiinpanoa "$name" ei voitu tallentaa. Sen teksti säilyy '
      'muistissa.';
  @override
  String get noteChangedOnDisk =>
      'Toinen ohjelma muutti tätä muistiinpanoa. Se versio on tallessa '
      'historiassa.';
  @override
  String get noteNotText =>
      'Tämä tiedosto ei ole tekstimuistiinpano, joten '
      'Niman ei voi näyttää sitä tässä.';
  @override
  String get noteReadAsWindows1252 =>
      'Tämä tiedosto ei ole UTF-8-muotoinen, joten se luettiin '
      'Windows-1252-muodossa. Tallennettaessa se kirjoitetaan '
      'UTF-8-muodossa.';
  @override
  String get noteLoadFailed => 'Tätä muistiinpanoa ei voitu avata.';
  @override
  String get noteLoadMissing =>
      'Tämän muistiinpanon tiedostoa ei ole enää levyllä.';
  @override
  String get noteLoadDenied =>
      'Nimanilla ei ole lupaa lukea tätä muistiinpanoa.';
  @override
  String get noteLoadLocked =>
      'Toinen ohjelma käyttää tätä muistiinpanoa. Yritä hetken kuluttua '
      'uudelleen.';
  @override
  String wordCount(int count) => count == 1 ? '1 sana' : '$count sanaa';
  @override
  String wordGoalTooltip(int count, int goal) => 'Sanatavoite: $count / $goal';
  @override
  String get outlineTooltip => 'Rakenne';
  @override
  String get outlineNoHeadings => 'Ei otsikoita';
  @override
  String get outlineNoTitle => '(ei otsikoa)';

  // Editor toolbar: one name per button.
  @override
  String get toolbarBold => 'Lihavointi';
  @override
  String get toolbarItalic => 'Kursivointi';
  @override
  String get toolbarStrikethrough => 'Yläviiva';

  @override
  String get toolbarHighlight => 'Korostus';
  @override
  String get toolbarSuperscript => 'Yläindeksi';
  @override
  String get toolbarUnderline => 'Alleviivaus';
  @override
  String get toolbarLink => 'Linkki';
  @override
  String get toolbarCode => 'Koodilohko';
  @override
  String get toolbarImage => 'Lisää kuva';
  @override
  String get toolbarTable => 'Taulukko';

  @override
  String get toolbarColumns => 'Sarakkeet';

  @override
  String get columnsLeft => 'Vasen sarake';

  @override
  String get columnsRight => 'Oikea sarake';
  @override
  String get tableRow => 'Rivi';
  @override
  String get tableColumn => 'Sarake';
  @override
  String get tableAddRowAbove => 'Lisää rivi yläpuolelle';
  @override
  String get tableAddRowBelow => 'Lisää rivi alapuolelle';
  @override
  String get tableMoveRowUp => 'Siirrä riviä ylös';
  @override
  String get tableMoveRowDown => 'Siirrä riviä alas';
  @override
  String get tableDuplicateRow => 'Monista rivi';
  @override
  String get tableDeleteRow => 'Poista rivi';
  @override
  String get tableAddColumnLeft => 'Lisää sarake vasemmalle';
  @override
  String get tableAddColumnRight => 'Lisää sarake oikealle';
  @override
  String get tableMoveColumnLeft => 'Siirrä saraketta vasemmalle';
  @override
  String get tableMoveColumnRight => 'Siirrä saraketta oikealle';
  @override
  String get tableAlignLeft => 'Tasaa vasemmalle';
  @override
  String get tableAlignCenter => 'Keskitä';
  @override
  String get tableAlignRight => 'Tasaa oikealle';
  @override
  String get tableDuplicateColumn => 'Monista sarake';
  @override
  String get tableDeleteColumn => 'Poista sarake';
  @override
  String get tableSortAscending => 'Lajittele sarakkeen mukaan (A → Ö)';
  @override
  String get tableSortDescending => 'Lajittele sarakkeen mukaan (Ö → A)';
  @override
  String get tableAddRow => 'Lisää rivi';
  @override
  String get tableAddColumn => 'Lisää sarake';
  @override
  String get cheatsheetTitle => 'Markdown-lunttilappu';
  @override
  String get cheatsheetCopy => 'Kopioi';
  @override
  String get cheatsheetCopied => 'Kopioitu';
  @override
  String get copyCode => 'Kopioi koodi';
  @override
  String get codeCopied => 'Koodi kopioitu';
  @override
  String get cheatsheetInsert => 'Lisää muistiinpanoon';
  @override
  String get cheatHeadings => 'Otsikot';
  @override
  String get cheatEmphasis => 'Lihavointi, kursiivi, yliviivaus';
  @override
  String get cheatHtmlFormats => 'Alleviivaus, yläindeksi, alaindeksi';
  @override
  String get cheatLists => 'Luettelot';
  @override
  String get cheatChecklists => 'Tarkistuslistat';
  @override
  String get cheatQuotes => 'Lainaukset';

  @override
  String get cheatCallouts => 'Korostuslaatikot';
  @override
  String get cheatLinks => 'Linkit';
  @override
  String get cheatWikilinks => 'Linkit muistiinpanoihin';
  @override
  String get cheatEmbeds => 'Kuvat ja upotukset';
  @override
  String get cheatTags => 'Tunnisteet';
  @override
  String get cheatInlineCode => 'Koodia lauseessa';
  @override
  String get cheatCodeBlocks => 'Koodilohkot';
  @override
  String get cheatMath => 'Matematiikka';
  @override
  String get cheatTables => 'Taulukot';

  @override
  String get cheatColumns => 'Sarakkeet';
  @override
  String get cheatFootnotes => 'Alaviitteet';
  @override
  String get cheatRule => 'Vaakaviiva';
  @override
  String get cheatFrontmatter => 'Frontmatter';
  @override
  String get cheatEpubMetadata => 'EPUB-metatiedot';
  @override
  String get cheatTemplates => 'Mallipohjien paikkamerkit';
  @override
  String get menuAddLink => 'Lisää linkki';
  @override
  String get menuAddExternalLink => 'Lisää ulkoinen linkki';
  @override
  String get menuOpenLink => 'Avaa linkki';
  @override
  String get menuCopyLink => 'Kopioi linkki';
  @override
  String get menuFormat => 'Muotoilu';
  @override
  String get menuParagraph => 'Kappale';
  @override
  String get menuInsert => 'Lisää';
  @override
  String get menuBody => 'Leipäteksti';
  @override
  String get formatSubscript => 'Alaindeksi';
  @override
  String get formatInlineCode => 'Koodi';
  @override
  String get insertFootnote => 'Alaviite';
  @override
  String get insertCallout => 'Korostuslaatikko';
  @override
  String get insertRule => 'Vaakaviiva';
  @override
  String get insertCodeBlock => 'Koodilohko';
  @override
  String get insertMathBlock => 'Matematiikkalohko';
  @override
  String get menuHeadingWord => 'Otsikko';
  @override
  String get toolbarHeading => 'Otsikko';
  @override
  String get toolbarList => 'Lista';
  @override
  String get toolbarOrderedList => 'Numeroitu lista';
  @override
  String get toolbarChecklist => 'Tarkistuslista';
  @override
  String get toolbarQuote => 'Lainaus';
  @override
  String get toolbarIndent => 'Sisäännyrjäys';
  @override
  String get toolbarOutdent => 'Ulosnyrjäys';

  // Editor tools (#136): the Tools button, the sheet it opens, and
  // the list count that is the first tool in it.
  @override
  String get toolbarTools => 'Työkalut';
  @override
  String get formatPanelOpen => 'Muotoilupaneeli';
  @override
  String get toolbarInlineMath => 'Kaava tekstissä';
  @override
  String get toolbarEmbedNote => 'Upota muistiinpano';
  @override
  String get formatPanelBack => 'Takaisin näppäimistöön';
  @override
  String get formatPanelBody => 'Teksti';
  @override
  String get formatPanelImage => 'Kuva';
  @override
  String get formatPanelNoImage =>
      'Kirjaston ulkopuolella kuvaa ei voi kopioida mihinkään';
  @override
  String get editorToolsTitle => 'Editorin työkalut';
  @override
  String get toolCountListTitle => 'Laske lista';
  @override
  String get toolCountListSubtitle =>
      'Laskee yhteen sen, mitä rivit luettelevat, tarkistuslistaksi';
  @override
  String get toolCountListNeedsList =>
      'Tässä muistiinpanossa ei ole listaa laskettavaksi';
  @override
  String get tallySourceLabel => 'Lista';
  @override
  String get tallyCutLabel => 'Lue jokainen rivi muodossa';
  @override
  String get tallyCutDash => 'Nimi - arvot';
  @override
  String get tallyCutColon => 'Nimi: arvot';
  @override
  String get tallyCutCommas => 'Pilkuilla erotetut arvot';
  @override
  String get tallyCutWhole => 'Koko rivi yhtenä arvona';
  @override
  String get tallySortLabel => 'Järjestys';
  @override
  String get tallySortCount => 'Yleisimmät ensin';
  @override
  String get tallySortAlphabetical => 'Aakkosjärjestys';
  @override
  String get tallySortFirstSeen => 'Listan järjestyksessä';
  @override
  String get tallyInsert => 'Lisää';
  @override
  String get tallyUpdate => 'Päivitä';
  @override
  String get tallyNothingToCount => 'Täällä ei ole mitään laskettavaa';
  @override
  String get headingDialogTitle => 'Otsikon taso';

  // Toolbar settings (T-TB-05).
  @override
  String get toolbarSettingsTitle => 'Muokkainnin työkalupalkki';
  @override
  String get toolbarSettingsHint =>
      'Vedä muuttaaksesi järjestystä; silmä näytetään tai piilotaan '
      'painike.';
  @override
  String get toolbarShowButton => 'Näytä';
  @override
  String get toolbarHideButton => 'Piilota';
  @override
  String get toolbarResetOrder => 'Palauta oletus';

  // Preview switch (phone mode).
  @override
  String get showPreviewTooltip => 'Näytä esikatselu';
  @override
  String get showEditorTooltip => 'Näytä muokkain';
  @override
  String get noteModeEdit => 'Muokkaa';
  @override
  String get noteModeRead => 'Lue';
  // Raw-HTML table fallback.

  // Search (T-M3-05).
  @override
  String get searchHint => 'Etsi muistiinpanoista';
  @override
  String get searchModeWords => 'Sanat';
  @override
  String get searchModeContains => 'Sisältää';
  @override
  String get searchEmptyHint =>
      'Kirjoita hakeaksesi kirjastosta. Lisää suodattimia, kuten #tunniste, '
      'in:kansio tai status:draft; ?-painike näyttää syntaksin';
  @override
  String get searchTooShortHint => 'Kirjoita vähintään 2 merkkiä';
  @override
  String get searchBooksTitle => 'Hae PDF-tiedostoista ja kirjoista';
  @override
  String get searchBooksSubtitle =>
      'Lukee kirjaston PDF- ja EPUB-tiedostojen tekstin taustalla, '
      'jotta haku löytää sen. Se kestää minuuteista tunteihin, ja '
      'sanat tallennetaan tiedostoon vain tälle laitteelle.';
  @override
  String searchBooksProgress(int done, int total) =>
      'Luetut kirjat: $done / $total';
  @override
  String searchBooksUnreadable(int count) => 'Ei voitu lukea: $count';
  @override
  String get searchBooksNone => 'Kirjastossa ei ole PDF- tai EPUB-tiedostoja';
  @override
  String get searchNoMatches => 'Ei osumia';
  @override
  String get searchLoadMore => 'Näytä lisää';
  @override
  String get searchFiltersTooltip => 'Suodattimet';
  @override
  String get searchFilterTag => 'Tunniste';
  @override
  String get searchFilterFolder => 'Kansio';
  @override
  String get searchFilterModifiedSince => 'Muokattu jälkeen';
  @override
  String get searchFilterModifiedBefore => 'Muokattu ennen';
  @override
  String get searchFilterCreatedSince => 'Luotu jälkeen';
  @override
  String get searchFilterCreatedBefore => 'Luotu ennen';
  @override
  String get searchFilterHasLinks => 'Sisältää linkkejä';
  @override
  String get searchFilterHasTasks => 'Sisältää avoimia tehtäviä';
  @override
  String get searchFilterType => 'Muistiinpanon tyyppi';
  @override
  String get searchFilterLinksTo => 'Linkittää kohteeseen';
  @override
  String get searchOrderRelevance => 'Osuvuus';
  @override
  String get searchHelpTitle => 'Hakusyntaksi';
  @override
  String get searchHelpWords => 'Molemmat sanat; viimeinen myös sanan alkuna';
  @override
  String get searchHelpPhrase => 'Tarkka lause';
  @override
  String get searchHelpNot => 'Ilman sanaa';
  @override
  String get searchHelpOr => 'Jompikumpi (OR isoilla kirjaimilla)';
  @override
  String get searchHelpTag => 'Sisältää tunnisteen';
  @override
  String get searchHelpField => 'Frontmatter-kenttä (myös status = draft käy)';
  @override
  String get searchHelpFolder => 'Kansion sisällä';
  @override
  String get searchHelpDates =>
      'Muokattu tai luotu: vuosi, kuukausi tai päivä, merkeillä > < >= <=';
  @override
  String get searchHelpCompare =>
      'muistiinpanot ominaisuuden luvun tai päivän mukaan, myös 18..30';
  @override
  String get searchHelpSort =>
      'ominaisuuden järjestyksessä; miinuksella suurimmat ensin';
  @override
  String get searchHelpLinks => 'Sisältää linkin toiseen muistiinpanoon';
  @override
  String get searchHelpType => 'Tämän tyyppiset muistiinpanot';
  @override
  String get searchHelpLinksTo =>
      'Muistiinpanot, jotka linkittävät muistiinpanoon';
  @override
  String get searchHelpNotes =>
      'OR yhdistää kaksi sanaa tai kaksi suodatinta; sanan ja suodattimen '
      'välissä se on vain sana OR.';
  @override
  String get searchInFolderAction => 'Hae tästä kansiosta';
  @override
  String get searchRecentTitle => 'Viimeisimmät haut';
  @override
  String get searchSavedTitle => 'Tallennetut haut';
  @override
  String get searchRemoveRecent => 'Poista viimeisimmistä hauista';
  @override
  String get searchSaveQuery => 'Tallenna tämä haku';
  @override
  String get searchUnsaveQuery => 'Poista tallennetuista hauista';
  @override
  String get searchSavedMoveToTop => 'Siirrä ylimmäksi';
  @override
  String get searchStop => 'Pysäytä';
  @override
  String searchScanning(int scanned, int total) =>
      'Haetaan… $scanned / $total muistiinpanoa';
  @override
  String searchShowingFirst(int shown, int total) =>
      'Ensimmäiset $shown / $total';
  @override
  String searchTasksAndEvents(int count) => 'Tehtävät ja tapahtumat · $count';
  @override
  String searchInBooks(int count) => 'Kirjoissa · $count';
  @override
  String searchBookPage(String page) => 'Sivu $page';
  @override
  String searchNotes(int count) => 'Muistiinpanot · $count';
  @override
  String searchMatches(int count) => count == 1 ? '1 osuma' : '$count osumaa';
  @override
  String searchMatchesAtLeast(int count) => '$count+ osumaa';
  @override
  String get searchMatchesFurther => 'Osumia myöhemmin';
  @override
  String get searchLookingInIndex => 'Haetaan hakemiston sanoista…';
  @override
  String get searchInsideWords =>
      'Kokonaisia sanoja ei löytynyt — näytetään osumat sanojen sisältä';
  @override
  String get searchNoWholeWords => 'Kokonaisia sanoja ei löytynyt';
  @override
  String get searchInsideWordsScan =>
      'Hae sanojen sisältä (lukee kaikki muistiinpanot)';
  @override
  String searchDidYouMean(String text) => 'Tarkoititko $text?';
  @override
  String searchGoal(String scope) => 'Tavoite: $scope';

  // Replace (T-M3-10).
  @override
  String get replaceTooltip => 'Korvaa…';
  @override
  String get replaceInNoteAction => 'Korvaa tässä muistiinpanossa…';
  @override
  String get replaceInThisNote => 'Korvaa tässä muistiinpanossa';
  @override
  String get replaceWithLabel => 'Korvaa tällä';
  @override
  String get replaceCaseSensitive => 'Havaitse isot ja pienet kirjaimet';
  @override
  String get replaceWholeWordsHint =>
      'korvataan vain täydet sanan kokonaisuudet';
  @override
  String get replaceConfirm => 'Korvaa';
  @override
  String get replaceCancel => 'Sulje';
  @override
  String get replaceUnavailable => 'Korvaus ei nyt ole käytettävissä';

  // Replace in Contains mode and with a regular expression (#1463).
  @override
  String get replaceContainsHint =>
      'jokainen tekstin esiintymä korvataan, myös sanojen sisällä';
  @override
  String get replaceRegexHint =>
      r'lauseke luetaan rivi kerrallaan; $1 lisää ryhmän';
  @override
  String replaceRegexInvalid(String message) =>
      'Ei kelvollinen lauseke: $message';

  @override
  String get replaceRegexEmpty =>
      'Lauseke voi täsmätä ilman tekstiä ja korvaisi kaikkialla: tee siitä '
      'sellainen, joka täsmää tekstiin';
  @override
  String replaceScopeCapped(int count) =>
      'ensimmäisessä $count löydetyssä muistiinpanossa: esikatselu päättyy '
      'siihen, korvaus koskee jokaista muistiinpanoa';
  // Editor find & replace.
  @override
  String get findInNoteTooltip => 'Etsi muistiinpanosta';
  @override
  String get editorFindHint => 'Etsi';
  @override
  String get editorReplaceHint => 'Korvaa';
  @override
  String get editorFindCaseTooltip => 'Havaitse isot ja pienet kirjaimet';
  @override
  String get editorFindWholeWordTooltip => 'Kokonaiset sanat';
  @override
  String get editorFindRegexTooltip => 'Säännöllinen lauseke';
  @override
  String get editorFindInSelectionTooltip => 'Valinnassa';
  @override
  String get editorFindPreserveCaseTooltip => 'Säilytä kirjainkoko';
  @override
  String get editorFindInvalidPattern => 'Virheellinen lauseke';
  @override
  String get editorFindPreviousTooltip => 'Edellinen osuma';
  @override
  String get editorFindNextTooltip => 'Seuraava osuma';
  @override
  String get editorFindCloseTooltip => 'Sulje haku';
  @override
  String get readerFindListTooltip => 'Kaikki osumat';
  @override
  String get readerContentsFilter => 'Suodata otsikoita';
  @override
  String get editorFindReplaceModeTooltip => 'Korvaustila';
  @override
  String get editorReplaceOneTooltip => 'Korvaa tämä osuma';
  @override
  String get editorReplaceAllTooltip => 'Korvaa kaikki osumat';

  // Tags (T-M3-06).
  @override
  String get openTagsTooltip => 'Tunnisteet';
  @override
  String get tagsTitle => 'Tunnisteet';
  @override
  String get tagsEmpty =>
      'Ei vielä tunnistetta — lisää #tunniste tai tunnistetta '
      'frontmatteriin';
  @override
  String get tagsBackTooltip => 'Takaisin hakuun';
  @override
  String get tagsNotesEmpty => 'Ei muistiinpanoja tällä tunnisteen kanssa';
  @override
  String tagsNotesCapped(int limit) =>
      'Näytetään vain ensimmäiset $limit — etsi tunnistetta rajaksi';

  // Renaming and merging a tag (#1459).
  @override
  String get tagRenameTitle => 'Nimeä tunniste uudelleen';
  @override
  String get tagRenameField => 'Uusi nimi';
  @override
  String tagRenameCount(int notes) =>
      '$notes muistiinpanoa kirjoitetaan uudelleen';
  @override
  String tagRenameMerge(String tag) =>
      '#$tag on jo olemassa: tunnisteet yhdistetään';
  @override
  String get tagRenameMergeAction => 'Yhdistä';
  @override
  String get tagRenameInvalid =>
      'Tunniste koostuu kirjaimista, numeroista, _ ja -, osien välissä /';
  @override
  String tagRenameDone(String tag, int notes) =>
      'Nimetty uudelleen #$tag: $notes muistiinpanossa';
  @override
  String tagRenameFailed(int failed) => ' ($failed ei voitu kirjoittaa)';

  // Following a renamed heading in the links to it (#1460).
  @override
  String headingLinksOffer(String from, String to, int notes) =>
      'Otsikko "$from" on nyt "$to": päivitetäänkö linkit $notes '
      'muistiinpanossa?';
  @override
  String headingLinksOfferMany(int headings, int notes) =>
      '$headings otsikkoa nimettiin uudelleen: päivitetäänkö linkit $notes '
      'muistiinpanossa?';
  @override
  String get headingLinksUpdate => 'Päivitä linkit';
  @override
  String headingLinksDone(int notes) =>
      'Linkit päivitetty $notes muistiinpanossa';

  // Unlinked mentions of a note (#1461).
  @override
  String get unlinkedMentionsTitle => 'Maininnat ilman linkkiä';
  @override
  String get unlinkedMentionsEmpty =>
      'Mikään muu muistiinpano ei mainitse tätä ilman linkkiä';
  @override
  String get unlinkedMentionsLink => 'Linkitä';

  // Link navigation (T-M3-07).
  @override
  String get unresolvedLinkTitle => 'Linkkiä ei löytynyt';
  @override
  String get headingNotFoundTitle => 'Otsikkoa ei löytynyt';
  @override
  String get blockNotFoundTitle => 'Lohkoa ei löytynyt';
  @override
  String get ambiguousLinkTitle => 'Useat muistiinpanot täsmäävät';
  @override
  String get linksToNoteTitle => 'Linkit tähän muistiinpanoon';
  @override
  String get linksToNoteEmpty => 'Mikään muistiinpano ei vielä linkitä tänne';
  @override
  String get linksToNoteEmbed => 'upotettu';
  @override
  String get linksToNoteFurther => 'Mainittu alempana';
  @override
  String linksUpdating(int done, int total) =>
      'Päivitetään linkkejä: $done / $total';
  @override
  String get openLinkFailed => 'Linkkiä ei voitu avata';

  // Dead-link note creation (issue #78).
  @override
  String get missingNoteDialogTitle => 'Muistiinpanoa ei ole olemassa';
  @override
  String missingNoteDialogBody(String path) => 'Luotako „$path“?';

  // Task lists (T-TD-04).
  @override
  String get todoDone => 'Valmiit';

  // Filter row + sheet (T-TDM-03).
  @override
  String get todoAllDates => 'Kaikki päivämäärät';
  @override
  String get todoFilter => 'Suodata';
  @override
  String get todoNoTokens => 'Ei tokeneita tällä listalla';
  @override
  String get todoEmptyOpen => 'Ei vielä avoimia tehtäviä';
  @override
  String get todoEmptyFiltered => 'Ei tehtäviä, jotka täsmäävät';
  @override
  String get todoTitle => 'Tehtävät';
  @override
  String get todoAddTooltip => 'Lisää tehtävä';

  // The todo.txt format help (T-TD-08).
  @override
  String get todoHelpTitle => 'todo.txt-muoto';
  @override
  String get todoHelpTooltip => 'Muodon tiedot';
  @override
  String get todoHelpIntro =>
      'Tehtäväsi ovat tavallinen tekstitiedosto, yksi tehtävä per rivi. '
      'Niman kirjoittaa syntaksin puolestasi, mutta ei mitään peittele: '
      'voit muokata tiedostoa millä tahansa muokkainnilla ja Niman lukee '
      'sen uudelleen.';
  @override
  String get todoHelpFilesTitle => 'Kaksi tiedostoa';
  @override
  String get todoHelpFilesBody =>
      'Avoinna olevat tehtävät asuvat todo.txt:ssä kirjaston juuressa. '
      'Kun valmiit teet yhden, rivi siirtyy done.txt:ään, jolloin '
      'todo.txt pysyy lyhyenä. Jos valmis rivi joutuu uudestaan '
      'todo.txt:ään, Niman arkistoi sen seuraavan lukuoperaation aikana.';
  @override
  String get todoHelpLineTitle => 'Rivin rakenne';
  @override
  String get todoHelpLineBody =>
      'Kaikki kuvausten eteen on valinnainen ja sen tulee tulla tässä '
      'järjestyksessä:';
  @override
  String get todoHelpDoneBody =>
      'Merkitsee tehtävän valmiiksi. Niman lisää sen, kun merkitset '
      'valintaruudun.';
  @override
  String get todoHelpPriority => '(A)–(Z)';
  @override
  String get todoHelpPriorityBody =>
      'Prioriteetti. A on korkein. Näytetään listan tarrana.';
  @override
  String get todoHelpDatesBody =>
      'Suorituspäivä, sitten luontipäivä. Yhden päivämäärän kanssa se on '
      'luontipäivä, ellei rivi ala x:llä.';
  @override
  String get todoHelpTokensTitle => 'Projektit, kontekstit ja tunnistet';
  @override
  String get todoHelpTokensBody =>
      'Kaikessa kuvauksessa sana, jolla on jokin näistä etuliitteistä, '
      'tulee suodatettavaksi etiketiksi. Mikään ei ole ennalta määritelty: '
      'tokeni on olemassa, kun sen kirjoitat.';
  @override
  String get todoHelpProjectBody =>
      'Mihin tehtävä kuuluu, esimerkiksi +keittiö tai +työ.';
  @override
  String get todoHelpContextBody =>
      'Missä tai miten sen teet, esimerkiksi @koti tai @kokoukset.';
  @override
  String get todoHelpHashtagBody =>
      'Vapaatunniste kaikelle, mitä ei kata kaksi muuta.';
  @override
  String get todoHelpTagsTitle => 'Päivämäärät ja muistutukset';
  @override
  String get todoHelpTagsBody =>
      'Nämä ovat avain-arvo-merkinnät. Niman kirjoittaa ne tehtävädialogista '
      'ja lukee ne rivillä, missä ne esiintyvät.';
  @override
  String get todoHelpDueBody =>
      'Eräpäivä. Hallitsee tarran väriä ja päivämääräsuodattimet.';
  @override
  String get todoHelpRemBody =>
      'Milloin ilmoitus tulee lähettää, paikallisessa ajassa. Laukaa, kun '
      'näyttö on suljettu ja sovellus suljettu.';
  @override
  String get todoHelpRemDesktop =>
      'Tietokoneella Nimanin pitää olla käynnissä, kun aika koittaa: '
      'muistutus näytetään, kun sovellus on auki, eikä mitään laueta, '
      'kun se on suljettu.';
  @override
  String get todoHelpOtherBody =>
      'Säilytetään juuri niin kuin on kirjoitettu, jotta muiden '
      'todo.txt-sovellusten merkinnät selviävät matkan. Niman ei käytä '
      'niitä, rec: included: toistuva tehtävä ei vielä toistu.';
  @override
  String get todoHelpEditTitle => 'Muokkaus Nimanin ulkopuolella';
  @override
  String get todoHelpEditBody =>
      'Tehtävä, jota et kosketa, kirjoitetaan uudelleen tavu kerrallaan, '
      'myös kummatkin välit. Kun muokkaat riviä, Niman kirjoittaa vain '
      'sen rivin omassa kanonisessa muodossa ja jättää loput tiedostoa '
      'koskematta.';

  // Task dialog (T-TD-06).
  @override
  String get todoAddTitle => 'Lisää tehtävä';
  @override
  String get todoEditTitle => 'Muokkaa tehtävä';
  @override
  String get todoDescriptionHint => 'Kuvaus';
  @override
  String get todoCancel => 'Peruuta';
  @override
  String get todoSave => 'Tallenna';
  @override
  String get todoEditAction => 'Muokkaa';
  @override
  String get todoDeleteAction => 'Poista';
  @override
  String get todoSetDue => 'Aseta määräpäivä';
  @override
  String get todoDueTomorrow => 'Huomenna';
  @override
  String get todoDueNextWeek => 'Viikon päästä';
  @override
  String get todoPickDate => 'Valitse päivä…';
  @override
  String get todoQuickAddHint => 'Lisää tehtävä — +projekti @konteksti due:';

  // Task filters (T-TD-05).
  @override
  String get todoDueOverdue => 'Myöhässä';
  @override
  String get todoDueToday => 'Tänään';
  @override
  String get todoDueNext7 => 'Seuraavat 7 päivää';
  @override
  String get todoDueNoDate => 'Ilman päivämäärää';
  @override
  String get todoSectionLater => 'Myöhemmin';
  @override
  String todoSectionPriority(String letter) => 'Prioriteetti $letter';
  @override
  String get todoSectionNoPriority => 'Ei prioriteettia';
  @override
  String get todoClearFilters => 'Tyhjennä';
  @override
  String todoFilteredCount(int shown, int total) => '$shown / $total';
  @override
  String todoFilterActive(int count) => 'Suodata · $count';
  @override
  String todoDoneOn(String date) => 'Valmis $date';
  @override
  String get todoRowDue => 'Eräpäivä';
  @override
  String get todoRowDueToday => 'Eräpäivä tänään';
  @override
  String get todoSortTooltip => 'Järjestä';
  @override
  String get todoSortDue => 'Eräpäivä';
  @override
  String get todoSortPriority => 'Prioriteetti';
  @override
  String get todoSortCreation => 'Luontipäivä';

  // Task dialog pickers (T-TD-06).
  @override
  String get todoNoPriorityShort => 'Ei';
  @override
  String get todoMorePriorities => 'Lisää…';
  @override
  String get todoPriorityTitle => 'Prioriteetti';
  @override
  String get todoNoDueDate => 'Ei eräpäivää';
  @override
  String get todoNoReminder => 'Ei muistutusta';
  @override
  String get todoAddProject => '+ Projekti';
  @override
  String get todoAddContext => '@ Konteksti';
  @override
  String get todoAddHashtag => '# Tunniste';
  @override
  String get todoColumnProjects => 'Projektit';
  @override
  String get todoColumnContexts => 'Kontekstit';
  @override
  String get todoColumnTags => 'Tunnisteet';

  // Task reminders (T-TD-07).
  @override
  String get todoReminderChannel => 'Tehtävämuistutukset';
  @override
  String get todoReminderChannelDescription =>
      'Suunnitellut ilmoitukset tehtäville, joilla on muistutusaika.';
  @override
  String get todoReminderBody => 'Tehtävän muistutus';
  @override
  String get todoReminderFallbackTitle => 'Tehtävän muistutus';
  @override
  String get todoReminderBlocked =>
      'Ilmoitukset ovat poiskytketyt, joten muistutuksia ei näytetä.';
  @override
  String get todoReminderBattery =>
      'Akun säästö on päällä Nimanissa. Järjestelmä voi keskeyttää '
      'sovelluksen ja menettää odottavat muistutukset.';
  @override
  String get todoReminderInexact =>
      'Tämä laite ei tue tarkkoja hälytyksiä, joten muistutus voi '
      'saapua muutama minuutti myöhemmin, kun näyttö on suljettu.';
  @override
  String get reminderShowTokensTitle => 'Tunnisteet muistutusilmoituksissa';
  @override
  String get reminderShowTokensSubtitle =>
      'Säilyttää +projektin, @kontekstin ja #tunnisteen ilmoituksessa. Kun '
      'tämä on pois, vain tehtävän tekstin.';
  @override
  String get todoReminderFixAction => 'Avaa asetukset';
  @override
  String get todoReminderDismissAction => 'Hylkää';
  @override
  String get todoReminderDue => 'Eräpäivä';

  // Actions and buttons shared by the dialogs (T-L10N-06).
  @override
  String get actionOk => 'OK';
  @override
  String get actionCancel => 'Peruuta';
  @override
  String get actionDownload => 'Lataa';
  @override
  String get actionCreate => 'Luo';
  @override
  String get actionNew => 'Uusi';
  @override
  String get actionSave => 'Tallenna';
  @override
  String get actionClear => 'Tyhjennä';
  @override
  String get actionChoose => 'Valitse';
  @override
  String get actionDelete => 'Poista';
  @override
  String get actionRename => 'Nimeä uudelleen';
  @override
  String get renameNameInvalid =>
      'Nimessä on merkki, jota tiedostojärjestelmä ei hyväksy.';
  @override
  String renameNameTaken(String name) => 'Kansiossa on jo ”$name”.';
  @override
  String get actionMove => 'Siirrä';
  @override
  String get actionDuplicate => 'Kopioi';
  @override
  String get saveAndClose => 'Tallenna ja sulje';
  @override
  String get closeUnsavedTitle => 'Tallentamattomat muutokset';
  @override
  String closeUnsavedBody(List<String> names) {
    if (names.length == 1) {
      return '“${names.first}” sisältää tallentamattomia muutoksia. '
          'Tallennetaanko ne ennen sulkemista?';
    }
    return '${names.length} muistiinpanoa sisältää tallentamattomia '
        'muutoksia. Tallennetaanko ne ennen sulkemista?';
  }

  @override
  String get closeSaveFailed => 'Tallennus epäonnistui; se on edelleen auki.';
  @override
  String get actionRestore => 'Palauta';
  @override
  String get actionEmpty => 'Tyhjennä';

  // The shell: app bar, tabs and tree actions.
  @override
  String get hideSidebarTooltip => 'Piilota sivupaneeli';
  @override
  String get showSidebarTooltip => 'Näytä sivupaneeli';
  @override
  String get windowMinimizeTooltip => 'Pienennä';
  @override
  String get windowMaximizeTooltip => 'Suurenna';
  @override
  String get windowRestoreTooltip => 'Palauta';
  @override
  String get windowCloseTooltip => 'Sulje';
  @override
  String get tabFiles => 'Muistiinpanot';
  @override
  String get tabSearch => 'Haku';
  @override
  String get tabSettings => 'Asetukset';
  @override
  String get quickNoteTitle => 'Pikamuistiinpano';
  @override
  String get treeEmpty => 'Ei vielä muistiinpanoja';
  @override
  String get railHidePlace => 'Piilota palkista';
  @override
  String get emptyLibraryTitle => 'Täällä ei ole vielä mitään';
  @override
  String get emptyLibraryBody =>
      'Jokainen muistiinpano on Markdown-tiedosto valitsemassasi kansiossa.';
  @override
  String get emptyLibraryWrite => 'Kirjoita ensimmäinen muistiinpano';
  @override
  String get emptyLibraryWriteHint => 'Nimeä se ja aloita kirjoittaminen';
  @override
  String get emptyLibraryImportFolderHint => 'Myös Obsidian-holvi';
  @override
  String get emptyLibraryImportNotion => 'Tuo Notionista';
  @override
  String get emptyLibraryImportNotionHint => 'Viedystä tiedostosta';
  @override
  String get selectANote => 'Valitse muistiinpano';
  @override
  String get showListTooltip => 'Näytä lista';
  @override
  String get editRawTooltip => 'Muokkaa raakana';

  @override
  String get sortLastModified => 'Viimeksi muokattu';

  @override
  String get sortDateCreated => 'Luontipäivä';

  @override
  String get sortSize => 'Koko';

  @override
  String get sortAscending => 'Nouseva';

  @override
  String get sortDescending => 'Laskeva';
  @override
  String get viewList => 'Luettelo';
  @override
  String get viewGrid => 'Ruudukko';
  @override
  String get viewGroup => 'Näkymä';
  @override
  String get folderUpTooltip => 'Ylös (Alt+Ylös)';
  @override
  String get breadcrumbMoreTooltip => 'Lisää kansioita';
  @override
  String get libraryCrumb => 'Kirjasto';
  @override
  String folderEmpty(String name) => 'Ei vielä mitään kansiossa $name';
  @override
  String get folderEmptyHint => 'Luo muistiinpano tai kansio napauttamalla +.';
  @override
  String get newNoteTitle => 'Uusi muistiinpano';
  @override
  String get newItemTooltip => 'Uusi';
  @override
  String get closeMenuTooltip => 'Sulje';
  @override
  String get shellActionFailed => 'Toimenpidettä ei voitu suorittaa loppuun';
  @override
  String get newFolderTitle => 'Uusi kansio';
  @override
  String get newNoteSameFolder => 'Uusi muistiinpano samaan kansioon';
  @override
  String get newFromTemplateSameFolder => 'Uusi mallista samaan kansioon';
  @override
  String trashOriginalPath(String path) => 'sijainti: $path';
  @override
  String get trashOriginalRoot => 'oli kirjaston juuressa';
  @override
  String trashItemCount(int count) =>
      count == 1 ? '1 kohde' : '$count kohdetta';
  @override
  String get newNoteHere => 'Uusi muistiinpano tähän';
  @override
  String get newAudioNoteHere => 'Uusi äänimuistiinpano tähän';
  @override
  String get newSlidesHere => 'Uusi esitys tähän';
  @override
  String get newFlashcardsHere => 'Uudet muistikortit tähän';
  @override
  String get newFolderHere => 'Uusi kansio tähän';
  @override
  String get newListNoteTitle => 'Uusi listamuistiinpano';
  @override
  String get newListNoteDefault => 'Listani';
  @override
  String get setAsQuickNote => 'Aseta pikamuistiinpanoksi';
  @override
  String get currentQuickNote => 'Nykyinen pikamuistiinpano';
  @override
  String pinnedSectionCount(int count) => 'Kiinnitetty · $count';
  @override
  String get templateFolderTitle => 'Mallipohjien kansio';
  @override
  String get newFromTemplateTitle => 'Uusi mallipohjasta';
  @override
  String get newFromTemplateHere => 'Uusi mallipohjasta tähän';
  @override
  String get templateOpenFailed => 'Mallia ei voitu avata';
  @override
  String get templateFormTitle => 'Täytä mallipohja';
  @override
  String get templateFormBacklink => 'Linkitty';
  @override
  String get templateFormNoNote => 'Ei muistiinpanoa';
  @override
  String get templateFormPickNote => 'Valitse muistiinpano';

  // The template placeholder reference (T-TPL-08).
  @override
  String get templateHelpTitle => 'Mallipohjan väliaikaiset symbolit';
  @override
  String get templateHelpSubtitle =>
      'Päivämäärä, otsikko ja muut täytettävät arvot';
  @override
  String get quickNoteSubtitle =>
      'Muistiinpano, jonka Pikamuistiinpano-välilehti avaa';
  @override
  String get listFolderSubtitle => 'Uudet tehtävälistat';
  @override
  String get templateFolderSubtitle => 'Mallista uuden lähde';
  @override
  String get attachmentsFolderSubtitle =>
      'Muistiinpanoon lisätyt kuvat ja ääni';
  @override
  String get templateHelpIntro =>
      'Mallipohja on tavallinen muistiinpano, jolla on reikät. '
      'Muistiinpanon luonti siitä kopioi tekstin ja täyttää reikät.';
  @override
  String get templateHelpUnknown =>
      'Nimanin tuntematon väliaikainen symboli jätetään juuri '
      'sellaiseksi kuin se on kirjoitettu, jolloin kirjoitusvirhe näkyy '
      'muistiinpanossa sen sijaan, että rivi hiljaisesti rikkoontuisi.';
  @override
  String get templateHelpValuesTitle => 'Arvot';
  @override
  String get templateHelpTitleBody => 'Nimi, jolla muistiinpano on luotava.';
  @override
  String get templateHelpDateBody =>
      'Tänään ja nykyinen aika. Molemmat hyväksyvät muodon: '
      '{{date:DD/MM/YYYY}}.';
  @override
  String get templateHelpNowBody => 'Päivä ja aika yhdessä.';
  @override
  String get templateHelpUuidBody => 'Uusi tunnistus, eri jokaisessa käytössä.';
  @override
  String get templateHelpCounterBody =>
      'Luku, joka laskee nimellä ja joka säilyy käynnistysten välillä: '
      'ensimmäinen muistiinpano kirjoittaa 1, seuraava 2. Sama nimi '
      'muistiinpanossa kirjoittaa saman numeron; yhdistä |pad:3:n kanssa.';
  @override
  String get templateHelpCursorBody =>
      'Aseta osoitin tähän, kun muistiinpano luodaan; merkintää ei '
      'kirjoiteta. Ensimmäinen merkintä voittaa, ilman suodattimia, vain '
      'uudet muistiinpanot — ja näppäimistö avautuu myös autofokusin '
      'ollessa poiskytkettynä.';
  @override
  String get templateHelpDatesTitle => 'Päivämäärän kirjoittaminen';
  @override
  String get templateHelpDatesBody =>
      'Nämä edustavat päivämäärän osia muodossa. Kaikki muu on '
      'kirjaimellista, myös yksikertaluovissa oleva teksti. Kuukausien ja '
      'viikkopäivien nimet seuraavat sovelluksen kieltä.';
  @override
  String get templateHelpYear => 'vuosi: 2026, 26';
  @override
  String get templateHelpMonth => 'kuukausi: 03, 3, maaliskuu, maa';
  @override
  String get templateHelpDay => 'päivä: 09, 9, maanantai, ma';
  @override
  String get templateHelpTime => 'tunnit, minuutit, sekunnit';
  @override
  String get templateHelpWeek => 'ISO-viikko ja neljännes: 11, 11, 1';
  @override
  String get templateHelpFiltersTitle => 'Suodattimet';
  @override
  String get templateHelpFiltersBody =>
      'Arvon jälkeen voi olla suodattimia, jotka sovelletaan vasemmalta '
      'oikealle.';
  @override
  String get templateHelpCaseBody =>
      'Isot, pienet kirjaimet ja jokaisen sanan ensimmäinen kirjain — '
      'sana, jonka olet kirjoittanut alusta isolla, ei muuteta.';
  @override
  String get templateHelpSlugBody =>
      'Linkin muoto tekstistä, jotta wikilinkki rakennetaan.';
  @override
  String get templateHelpPadBody =>
      'Leikkaa päätyt; täytä nollilla haluttuun leveyteen; käytä '
      'vaihtoehtoista, jos arvo on tyhjä.';
  @override
  String get templateHelpShiftBody =>
      'Siirrä päivämäärää päivillä, viikoilla, kuukausilla tai vuosilla '
      '— ensi viikon konferenssi, edellisen kuukauden tiedosto.';
  @override
  String get templateHelpSnapBody =>
      'Kiinnitä päivämäärä viikon, kuukauden tai vuoden alkuun tai '
      'loppuun.';
  @override
  String get templateHelpAskTitle => 'Kysyä jotain sinulta';
  @override
  String get templateHelpAskBody =>
      'Lomake näytetään ennen muistiinpanon luomista, yksi kenttä '
      'kysymykseen — ja yksi palautuslinkkiin, jos mallipohja sitä '
      'vaatii. Sama etiketti kaksi kertaa on kysymys, ja sen vastaus '
      'täyttää kaikki esiintymät — kansio ja tiedostonimi mukaan '
      'lukien.';
  @override
  String get templateHelpAskFieldBody =>
      'Kenttä, johon kirjoitetaan; teksti toisen kahvipilun jälkeen on '
      'alku.';
  @override
  String get templateHelpChoiceBody => 'Valinta listasta, pilkulla erottuna.';
  @override
  String get templateHelpWhereTitle => 'Mihin muistiinpano joutuu';
  @override
  String get templateHelpWhereBody =>
      'Nämä eivät ole tekstiä: ne ovat ohjeita ja ne asuvat niman: '
      'lohossa mallipohjan frontmatterissa. Lohko suoritetaan ja '
      'poistetaan, jolloin sitä ei koskaan näytetä muistiinpanossa. '
      'Arvo voi sisältää väliaikaisia symboleja.';
  @override
  String get templateHelpFolderBody =>
      'Kansio, johon muistiinpano luodaan; luodaan, jos sitä ei ole. '
      'Ilman sitä muistiinpano joutuu, jossa olit.';
  @override
  String get templateHelpFilenameBody =>
      'Mikä muistiinpanon nimi on. Mallipohja, joka sen sanoo, ei kysy '
      'nimeä.';
  @override
  String get templateHelpAppendBody =>
      'Lisää muistiinpanoon, jos se on jo olemassa, eikä luo uutta. '
      'Tämän ansiosta kuukauden kokoukset ovat yksi tiedosto.';
  @override
  String get templateHelpOpenBody =>
      'Mitä tapahtuu, jos muistiinpano on olemassa: muokkain (oletus), '
      'esikatselu, tai mitään — muistiinpano arkistoidaan ja pysyt, '
      'jossa olit.';
  @override
  String get templateHelpAroundTitle => 'Mistä se tuli';
  @override
  String get templateHelpParentBody =>
      'Muistiinpano, jonka valitset lomakkeesta, joka tarjotaan '
      'ruudulla; kirjoita [[{{parent}}]] palautuslinkki.';
  @override
  String get templateHelpFolderValueBody =>
      'Kansio, jossa muistiinpano joutui.';
  @override
  String get templateHelpProjectBody =>
      'Sen projektin kansio, jossa muistiinpano luodaan; tyhjä projektin '
      'ulkopuolella.';
  @override
  String get templateHelpClipboardBody =>
      'Mitä leikepöydällä on ja muokkainnin valinta, kun muistiinpano '
      'alkoi siitä.';
  @override
  String get templateHelpIncludeTitle => 'Osan uudelleenkäyttö';
  @override
  String get templateHelpIncludeBody =>
      'Liitä toinen mallipohja, jotta kymmenen mallipohjaa voi jakaa '
      'yhden tarkistuslistan. Etsitään ensin mallipohjien kansiosta, '
      '.md voidaan jättää pois. Sen omat kysymykset tulevat samaan '
      'lomakkeeseen.';
  @override
  String get templateHelpExampleTitle => 'Kaikki yhdessä';

  // What an {{include:…}} that could not be pasted leaves behind (T-TPL-06).
  @override
  String includeMissing(String path) => '⚠ mallipohjaa “$path” ei ole';
  @override
  String includeCycle(String path) => '⚠ “$path” sisältää itsensä';
  @override
  String includeTooDeep(String path) =>
      '⚠ “$path” on liian syvällisesti sisäkkäinen';
  @override
  String get frontmatterTitle => 'Ominaisuudet';
  @override
  String get frontmatterPanelTitle => 'Ominaisuuspaneeli';
  @override
  String get frontmatterPanelSubtitle =>
      'Näyttää muistiinpanon ominaisuudet sen yläpuolella. Kiinni, '
      'kunnes avaat sen.';

  @override
  String get frontmatterPanelInSourceTitle => 'Ominaisuuspaneeli lähdetilassa';
  @override
  String get frontmatterPanelInSourceSubtitle =>
      'Näytä se myös lähdetekstin yläpuolella, jossa '
      'frontmatter-lohko on jo näkyvissä.';

  @override
  String get convertHtmlOnPasteTitle => 'Muunna HTML liitettäessä';

  @override
  String get convertHtmlOnPasteSubtitle =>
      'Verkkosivulta kopioitu teksti liitetään Markdownina. Komento '
      '”Liitä Markdownina” liittää silloin pelkän tekstin.';
  @override
  String get smartTypographyTitle => 'Älykäs typografia';
  @override
  String get smartTypographySubtitle =>
      'Kirjoittaessa suorat lainausmerkit muuttuvat muistiinpanon '
      'kielen mukaisiksi typografisiksi, -- ajatusviivaksi (en), '
      '--- pitkäksi ajatusviivaksi (em) ja ... kolmeksi pisteeksi. '
      'Ei koskaan koodissa, kaavoissa tai ominaisuuksissa.';
  @override
  String get frontmatterShowRaw => 'Raaka YAML';
  @override
  String get frontmatterShowFields => 'Kentät';
  @override
  String get frontmatterAddField => 'Lisää ominaisuus';
  @override
  String get frontmatterNewField => 'Uusi ominaisuus';
  @override
  String get frontmatterEditField => 'Muokkaa ominaisuutta';
  @override
  String get frontmatterKeyLabel => 'Avain';
  @override
  String get frontmatterValueLabel => 'Arvo';
  @override
  String get frontmatterTypeLabel => 'Tyyppi';
  @override
  String get frontmatterListHint => 'Erota kohteet pilkuilla';
  @override
  String get frontmatterRemoveField => 'Poista ominaisuus';
  @override
  String get frontmatterNoFields => 'Ei ominaisuuksia';
  @override
  String get frontmatterKeyUnavailable =>
      'Tämä ominaisuus on jo olemassa, eikä sitä voi muokata tässä.';
  @override
  String get frontmatterTypeText => 'teksti';
  @override
  String get frontmatterTypeNumber => 'luku';
  @override
  String get frontmatterTypeDate => 'päivämäärä';
  @override
  String get frontmatterTypeBoolean => 'totuusarvo';
  @override
  String get frontmatterTypeList => 'luettelo';
  @override
  String frontmatterInvalid(String reason) =>
      'Frontmatteria ei voitu lukea: $reason';
  @override
  String templateFrontmatterInvalid(String template, String reason) =>
      '“$template” -mallipohjan frontmatteria ei voitu lukea, joten '
      'kansio ja tiedostonimi eivät tehneet mitään: $reason';
  @override
  String get templatePickerTitle => 'Mallipohjan valinta';
  @override
  String templatePickerEmpty(String folder) =>
      'Ei vielä mallipohjaa. Aseta muistiinpano kansioon $folder/ ja se '
      'on.';

  // Tree actions.
  @override
  String get actionPin => 'Kiinnitä';
  @override
  String get actionUnpin => 'Irrota';
  @override
  String get pinToWidget => 'Kiinnitä aloitusnäytön widgettiin';
  @override
  String get pinnedForWidget =>
      'Kiinnitetty: lisää nyt Muistio-widget aloitusnäyttöön';
  @override
  String get pinWidgetUnavailable =>
      'Aloitusnäytön widgetit ovat Androidilla käytettävissä';

  @override
  String get widgetOffTodo =>
      'Tehtävät on poistettu käytöstä tässä kirjastossa';
  @override
  String get widgetOffStudy =>
      'Opiskelu on poistettu käytöstä tässä kirjastossa';
  @override
  String get widgetOffWidgets =>
      'Aloitusnäytön widgetit on poistettu käytöstä tässä kirjastossa';
  @override
  String get widgetOpenFeatures => 'Avaa ominaisuudet';

  // Handing a note's file to the OS (issue #76).
  @override
  String get openInFileManager => 'Näytä tiedostonhallinnassa';
  @override
  String get openInDefaultApp => 'Avaa oletussovelluksessa';
  @override
  String get newTab => 'Uusi välilehti';
  @override
  String get launcherRecent => 'Viimeisimmät muistiinpanot';
  @override
  String get openNotesTooltip => 'Avoimet muistiinpanot';
  @override
  String get closeTabTooltip => 'Sulje';
  @override
  String get openInNewTab => 'Avaa uudessa välilehdessä';
  @override
  String get splitRight => 'Jaa oikealle';
  @override
  String get splitDown => 'Jaa alas';
  @override
  String get moveToOtherPane => 'Siirrä toiseen ruutuun';
  @override
  String get openBeside => 'Avaa viereen';
  @override
  String get actionOpen => 'Avaa';
  @override
  String get revealInTree => 'Näytä puussa';
  @override
  String get closeAllNotes => 'Sulje kaikki';
  @override
  String get tabCloseOthers => 'Sulje muut';
  @override
  String get tabCloseToRight => 'Sulje oikealta';
  @override
  String get copyPathAction => 'Kopioi polku';
  @override
  String get copyAsWikilinkAction => 'Kopioi wikilinkkinä';
  @override
  String get sidePanelTooltip => 'Näytä tai piilota sivupaneeli';
  @override
  String get historyAllVersions => 'Kaikki versiot';
  @override
  String get commandPaletteTitle => 'Komentopaletti';
  @override
  String get goToNoteTitle => 'Siirry muistiinpanoon';
  @override
  String get paletteGroupNote => 'Muistiinpano';
  @override
  String get paletteGroupEditor => 'Muokkain';
  @override
  String get paletteGroupView => 'Näkymä';
  @override
  String get paletteGroupLibrary => 'Kirjasto';
  @override
  String get paletteGroupGoTo => 'Siirry';
  @override
  String get appMenuTooltip => 'Valikko';
  @override
  String get appMenuHelp => 'Ohje';
  @override
  String get macMenuWindow => 'Ikkuna';
  @override
  String get paletteGroupJournal => 'Päiväkirja';
  @override
  String get journalToday => 'Tämän päivän merkintä';
  @override
  String get journalPrevious => 'Edellinen merkintä';
  @override
  String get journalNext => 'Seuraava merkintä';
  @override
  String get commandNeedJournalEntry => 'Vaatii avoimen päiväkirjamerkinnän';
  @override
  String journalCreateAsk(String day) =>
      'Päivälle $day ei ole vielä merkintää. Luodaanko?';
  @override
  String journalTemplateMissing(String path) =>
      'Päiväkirjan mallia $path ei voitu lukea: merkintä luotiin ilman sitä.';
  @override
  String get journalIntro =>
      'Yksi muistiinpano päivässä, tehty mallista, kun avaat päivän '
      'ensimmäisen kerran. Nämä asetukset kulkevat kirjaston mukana.';
  @override
  String get journalFolderTitle => 'Päiväkirjakansio';
  @override
  String get journalFolderSubtitle => 'Minne merkinnät menevät';
  @override
  String get journalEntryNameTitle => 'Merkinnän nimi';
  @override
  String get journalEntryNameSubtitle =>
      'YYYY, MM tai M, DD tai D päivämäärää varten; / tekee kansion; '
      "'lainausmerkeissä' oleva teksti jää sellaisenaan";
  @override
  String journalEntryNamePreview(String path) => 'Tämän päivän merkintä: $path';
  @override
  String get journalEntryNameInvalid =>
      'Tarvitaan YYYY, kuukausi (MM tai M) ja päivä (DD tai D), eikä mitään, '
      'mitä tiedostonimessä ei voi olla';
  @override
  String get journalTemplateTitle => 'Malli';
  @override
  String get journalTemplateSubtitle => 'Millä uusi merkintä alkaa';
  @override
  String get journalTemplateNone => 'Ei mitään: otsikko päivämäärällä';
  @override
  String get journalDayStartTitle => 'Uusi päivä alkaa kello';
  @override
  String get journalDayStartSubtitle =>
      'Valvotko? Klo 04:00 yö kuuluu vielä edelliseen päivään';
  @override
  String get journalRecent => 'Viimeisimmät';
  @override
  String journalStreak(int days) => 'Putki päivinä: $days';
  @override
  String get journalOnThisDay => 'Tänä päivänä';
  @override
  String get journalWeeklyReview => 'Viikkokatsaus';
  @override
  String get journalTasksDone => 'Tehdyt tehtävät';
  @override
  String get journalWeekEmpty => 'Ei mitään tällä viikolla';
  @override
  String get journalNoEntry => 'Ei merkintää tälle päivälle';
  @override
  String get journalOpenEntry => 'Avaa';
  @override
  String get journalNewEntry => 'Uusi päiväkirjamerkintä';
  @override
  String get journalShowCalendar => 'Näytä kalenteri';
  @override
  String get journalFabToday => 'Tämän päivän päiväkirjamerkintä';
  @override
  String get journalEvents => 'Tapahtumat';
  @override
  String get journalDayEntry => 'Päivän merkintä';
  @override
  String get journalDayTasks => 'Päivän tehtävät';
  @override
  String journalWeek(int week) => 'Viikko $week';
  @override
  String journalDueOn(String day) => 'Erääntyy $day';
  @override
  String get commandsTitle => 'Komennot';
  @override
  String get commandsIntro =>
      'Komentopaletti tarjoaa vain komennot, jotka voi suorittaa siellä missä '
      'olet. Tässä ovat kaikki, ja milloin kukin näkyy.';
  @override
  String get commandsKeysNote =>
      'Täällä ei muuteta mitään. Näppäimet ovat kohdassa ”Näppäimistön '
      'oikotiet” asetetut, ja ne seuraavat jokaista siellä tehtyä muutosta.';
  @override
  String get commandsOpenShortcuts =>
      'Muuta näppäimiä kohdassa ”Näppäimistön oikotiet”';
  @override
  String get commandsChangeKeyTooltip =>
      'Muuta kohdassa ”Näppäimistön oikotiet”';
  @override
  String get commandsSubtitle =>
      'Mitä komentopaletti voi suorittaa, ja milloin';
  @override
  String get keyboardShortcutsSubtitle => 'Muuta jokaisen komennon näppäimiä';
  @override
  String get commandNeedNone => 'Aina käytettävissä';
  @override
  String get commandNeedOpenNote => 'Vaatii avoimen muistiinpanon';
  @override
  String get commandNeedTextNote => 'Vaatii avoimen tekstimuistiinpanon';
  @override
  String get commandNeedProseNote => 'Vaatii proosamuistiinpanon';
  @override
  String get commandNeedWideWindow => 'Vain leveässä ikkunassa';
  @override
  String get commandNeedDesktop => 'Vain työpöydällä';
  @override
  String get commandNeedNotInZen => 'Ei Zen-tilassa';
  @override
  String get commandNeedZenRoom => 'Työpöytä, muistiinpano auki välilehdellä';
  @override
  String get commandNeedPreview => 'Esikatselu päällä, tekstimuistiinpanossa';
  @override
  String get commandNeedTwoEditors => 'Kun molemmat editorit ovat käytössä';
  @override
  String get searchBoxLabel => 'Hae tai suorita';
  @override
  String get searchCloseTooltip => 'Sulje haku';
  @override
  String get paletteAll => 'Kaikki';
  @override
  String get paletteShowAllBeside => 'Näytä kaikki tulokset vieressä';
  @override
  String get paletteShowAll => 'Näytä kaikki tulokset';
  @override
  String paletteNewNote(String text) => 'Uusi muistiinpano ”$text”';
  @override
  String get paletteFilterFooter => 'tab suodattaa';
  @override
  String get paletteHint => 'Hae muistiinpanoja, tehtäviä ja komentoja';
  @override
  String get paletteNoResults => 'Ei osumia';
  @override
  String get paletteCommands => 'Komennot';
  @override
  String get paletteNotes => 'Muistiinpanot';
  @override
  String get paletteFooter => '↑↓ liiku · ↵ käytä · esc sulje';
  @override
  String get paletteFooterTouch =>
      'Napauta käyttääksesi · nasta pitää sen ylimpänä';
  @override
  String get palettePinned => 'Kiinnitetyt';
  @override
  String get palettePin => 'Kiinnitä';
  @override
  String get paletteUnpin => 'Irrota';
  @override
  String get palettePinFooter => 'alt+P kiinnittää';
  @override
  String get spellCheckScanning => 'Tarkistetaan muistiinpanoa…';
  @override
  String get spellCheckAgain => 'Tarkista uudelleen';
  @override
  String spellCheckCapped(int count) =>
      'Ensimmäiset $count näytetään: korjaa osa ja tarkista uudelleen loput';
  @override
  String get dropHint =>
      'Pudota Markdown-tiedostoja avataksesi ne tai kansio tuodaksesi sen';
  @override
  String get dropNothing =>
      'Työpöytä ei luovuttanut tiedostoja tässä pudotuksessa.';
  @override
  String get importFolderAction => 'Tuo';
  @override
  String get notionImportTitle => 'Tuo Notion-vienti';
  @override
  String get notionImportFailed => 'Notion-vientiä ei voitu tuoda';
  @override
  String get icsImportTitle => 'Tuo tapahtumat .ics-tiedostosta';
  @override
  String get icsExportTitle => 'Vie tapahtumat .ics-tiedostoon';
  @override
  String icsImported(int count) => 'Tuodut tapahtumat: $count';
  @override
  String icsDuplicates(int count) => 'Jo kalenterissa: $count';
  @override
  String icsExpanded(int events, int lines) =>
      'Päivä päivältä kirjoitetut toistuvat tapahtumat: $events, yhteensä '
      '$lines tapahtumaa';
  @override
  String icsUnsupported(int count) =>
      'Toistuvat tapahtumat vain ensimmäiselle päivälle: $count';
  @override
  String icsSkipped(int count) => 'Jätetty pois: $count';
  @override
  String get icsImportFailed => 'Tiedostoa ei voitu tuoda';
  @override
  String icsExported(int count) => 'Viedyt tapahtumat: $count';
  @override
  String get icsExportAll => 'Kaikki tapahtumat';
  @override
  String get icsExportRange => 'Valitse aikaväli…';
  @override
  String get icsExportQuestion => 'Mitkä tapahtumat viedään?';
  @override
  String dropRejected(String names) =>
      'Täällä avautuvat vain Markdown-tiedostot, EPUB-kirjat ja kansiot: '
      '$names';
  @override
  String importFolderTitle(String name) => 'Tuodaanko ”$name”?';
  @override
  String importFolderBody(int count) =>
      'Sen Markdown-tiedostot ($count) kopioidaan kirjaston uuteen kansioon. '
      'Pudotettu kansio pysyy ennallaan.';
  @override
  String importFolderDone(String folder) => 'Tuotu kansioon $folder';
  @override
  String importFolderEmpty(String name) =>
      'Kansiossa $name ei ole Markdown-tiedostoja';
  @override
  String get importFolderSettingsTitle => 'Tuo kansio';
  @override
  String importFolderBodyPages(int notes, int pages) =>
      'Sen Markdown-tiedostot ($notes) kopioidaan ja verkkosivut ($pages) '
      'muunnetaan muistiinpanoiksi kirjaston uuteen kansioon. Alkuperäinen '
      'kansio pysyy ennallaan.';
  @override
  String get importFolderTooLarge => 'Tämä kansio on liian suuri tuotavaksi';
  @override
  String get importFolderFailed => 'Kansiota ei voitu tuoda';
  @override
  String get importFolderReading => 'Luetaan kansiota…';
  @override
  String importFolderSkipped(String folder, int count) =>
      'Tuotu kansioon $folder (pois jätettyjä tiedostoja: $count)';
  @override
  String get epubConvertCommand => 'Muunna EPUB Markdowniksi…';
  @override
  String get epubConvertSettingsTitle => 'Muunna EPUB Markdowniksi';
  @override
  String get epubConvertReading => 'Luetaan kirjaa…';
  @override
  String get convertPerChapter => 'Yksi muistiinpano lukua kohden';
  @override
  String convertPerChapterDetail(int notes, int folders) =>
      'Muistiinpanoja: $notes · kansioita: $folders';
  @override
  String get convertOneNote => 'Yksi muistiinpano';
  @override
  String get convertOneNoteDetail => 'Koko kirja yhdessä muistiinpanossa';
  @override
  String get convertInto => 'Kohteeseen';
  @override
  String get convertTargetNote => 'Markdown-muistiinpano';
  @override
  String get convertStart => 'Muunna';
  @override
  String convertProgress(int done, int total) => 'Kirjoitetaan $done/$total';
  @override
  String convertDone(String made, int notes, int pictures) =>
      'Muunnettu kohteeseen $made (muistiinpanoja: $notes, kuvia: $pictures)';
  @override
  String get epubConvertProtected =>
      'Tämä kirja on suojattu (DRM): sen tekstiä ei voi muuntaa';
  @override
  String epubConvertNotABook(String name) => '”$name” ei ole luettava EPUB';
  @override
  String get epubConvertTooLarge => 'Tämä kirja on liian suuri muunnettavaksi';
  @override
  String get addBookToLibrary => 'Lisää kirjastoon';
  @override
  String addBookFailed(String name) =>
      'Tiedostoa $name ei voitu lisätä kirjastoon';
  @override
  String get convertChapterName => 'Luku {n}';
  @override
  String get convertOpening => 'Alkusivut';
  @override
  String get convertContents => 'Sisällys';
  @override
  String get epubConvertPickTitle => 'Valitse muunnettava EPUB';
  @override
  String get htmlConvertCommand => 'Muunna HTML Markdowniksi…';
  @override
  String get htmlConvertSettingsTitle => 'Muunna HTML-tiedosto Markdowniksi';
  @override
  String get htmlConvertPickTitle => 'Valitse muunnettava HTML-tiedosto';
  @override
  String get htmlConvertReading => 'Luetaan sivua…';
  @override
  String htmlConvertMany(int count) => 'HTML-tiedostoja: $count';
  @override
  String htmlConvertUnreadable(String name) =>
      'Tiedostoa ”$name” ei voitu lukea';
  @override
  String get htmlConvertTooLarge => 'Tämä sivu on liian suuri muunnettavaksi';
  @override
  String get htmlConvertCharset => 'Tämän sivun merkistökoodausta ei tueta';
  @override
  String get htmlDropTitle => 'Mitä pudotetulle HTML-tiedostolle tehdään?';
  @override
  String get htmlDropConvertDetail => 'Tee sivusta muistiinpano kuvineen';
  @override
  String get htmlDropAttach => 'Liitä';
  @override
  String get htmlDropAttachDetail =>
      'Säilytä tiedosto avoimen muistiinpanon mukana sellaisenaan';
  @override
  String get htmlDropBoth => 'Liitä ja muunna';
  @override
  String get htmlDropBothDetail =>
      'Säilytä tiedosto avoimen muistiinpanon '
      'mukana ja tee sivusta muistiinpano';
  @override
  String get htmlDropNeedsNote =>
      'Liittäminen vaatii kirjastossa avoimen muistiinpanon';
  @override
  String get openFileTitle => 'Avaa tiedosto';
  @override
  String get outsideFileNote =>
      'Kirjastojen ulkopuolella: tallennetaan paikalleen, ei indeksiä, ei '
      'historiaa, linkkejä ei seurata';
  @override
  String get typewriterOn => 'Ota kirjoituskonetila käyttöön';
  @override
  String get typewriterOff => 'Poista kirjoituskonetila käytöstä';
  @override
  String get typewriterTitle => 'Kirjoituskonetila';
  @override
  String get formatNoteTitle => 'Siivoa Markdown';
  @override
  String get formatNoteDone => 'Muistiinpano siivottiin.';
  @override
  String get exportTitle => 'Vie';

  // Where an export goes: outside the app or into the library.
  @override
  String get exportDestinationOutside => 'Sovelluksen ulkopuolelle';
  @override
  String get exportDestinationOutsideDetail =>
      'Tallennetaan valitsemaasi paikkaan järjestelmän ikkunalla';
  @override
  String get exportDestinationLibrary => 'Kirjastoon';
  @override
  String get exportDestinationLibraryDetail =>
      'Kirjoitetaan tämän kirjaston kansioon';
  @override
  String exportDestinationWhat(String format, String name) =>
      'Vie ”$name” muodossa $format';

  // Settings: export (#1285).
  @override
  String get settingsSectionExport => 'Vienti';
  @override
  String get pdfPaperTitle => 'PDF:n paperi';
  @override
  String get pdfPaperSubtitle =>
      'Arkki, jolle viety PDF tulostetaan, kaikille kirjastoille';
  @override
  String get exportFormatMarkdown => 'Markdown';
  @override
  String get exportFormatHtml => 'HTML';
  @override
  String exportDone(String place) => 'Viety kohteeseen $place';
  @override
  String exportFailed(Object error) => 'Vienti epäonnistui: $error';
  @override
  String get exportSelectionName => 'Valinta';
  @override
  String get exportLibraryTitle => 'Vie kirjasto…';
  @override
  String get exportNoteTitle => 'Vie muistiinpano…';
  @override
  String get exportNoteOpenOne => 'Avaa muistiinpano viedäksesi sen';
  @override
  String get exportFormatPdf => 'PDF';

  @override
  String get exportFormatEpub => 'EPUB';

  @override
  String get exportEpubNoMetadataTitle => 'Kirja ilman metatietoja';
  @override
  String get exportEpubNoIndex =>
      'Tässä kansiossa ei ole index.md-tiedostoa juuressa. Kirja saa '
      'kansion nimen, eikä siinä ole tekijää, kantta tai sarjaa.';
  @override
  String get exportEpubNoFrontmatter =>
      'index.md-tiedostossa ei ole frontmatteria. Kirja saa kansion '
      'nimen, eikä siinä ole tekijää, kantta tai sarjaa.';
  @override
  String get exportAnyway => 'Vie silti';
  @override
  String get exportPdfPicture =>
      'PDF on kuva sivuista; asenna selain, niin teksti on valittavissa.';

  @override
  String exportPdfEngineFailed(Object reason) =>
      'PDF-moottori epäonnistui ($reason): muistiinpano piirrettiin '
      'kuvana.';

  @override
  String get exportPdfNoEngineTitle => 'PDF kuvana';

  @override
  String get exportPdfNoEngine =>
      'Tältä koneelta ei löytynyt selainta. Muistiinpano piirretään '
      'kuvana sivuista: tekstiä ei voi valita tai etsiä, ja pitkä '
      'muistiinpano kestää kauemmin.';
  @override
  String get lintFixAll => 'Korjaa kaikki';
  @override
  String get lintTooLong =>
      'Tämä muistiinpano on liian pitkä tarkistettavaksi tässä.';
  @override
  String get formatNoteAlreadyTidy => 'Muistiinpano oli jo siisti.';
  @override
  String get lintRulesTitle => 'Markdown-säännöt';
  @override
  String get lintRulesSubtitle =>
      'Mitä siistiminen hoitaa: tyhjät rivit listoissa, tehtäväruudut, '
      'välilyönnit merkinnän jälkeen ja koodilohkot.';
  @override
  String get lintRulesReset => 'Palauta oletukset';
  @override
  String lintRulesValue(int on, int all) =>
      on >= all ? 'Kaikki $all' : '$on / $all';
  @override
  String get lintRuleTightLists => 'Tiiviit listat';
  @override
  String get lintRuleTaskMarker => 'Tehtäväruudut';
  @override
  String get lintRuleListSpacing => 'Listojen välit';
  @override
  String get lintRuleClosingFence => 'Koodilohkon sulkeminen';
  @override
  String get lintRuleFenceLanguage => 'Koodilohkon kieli';
  @override
  String get lintRuleJoinWrappedItems => 'Yhdistä rivitetyt luettelon kohdat';
  @override
  String get lintRuleJoinParagraphLines => 'Yhdistä rivitetyt kappaleet';
  @override
  String get lintRuleSplitParagraphLines => 'Jaa rivit kappaleiksi';
  @override
  String get lintRuleHardBreaksAsParagraphs =>
      'Muuta pakotetut rivinvaihdot kappaleiksi';
  @override
  String get tidyOnCloseTitle => 'Siivoa Markdown suljettaessa';
  @override
  String get tidyOnCloseSubtitle =>
      'Kun suljet muistiinpanon, jota olet muokannut, sen Markdown '
      'siivotaan kuten komennolla ”Siivoa Markdown”. Yli 4 Mt:n '
      'muistiinpanot jätetään ennalleen.';
  @override
  String get typewriterSubtitle => 'Pidä kirjoitettava rivi editorin keskellä';
  @override
  String get zenMode => 'Zen-tila';
  @override
  String get zoomIn => 'Lähennä';
  @override
  String get zoomOut => 'Loitonna';
  @override
  String get zoomReset => 'Palauta zoomaus';
  @override
  String get zenModeEnter => 'Siirry zen-tilaan';
  @override
  String get zenModeLeave => 'Poistu zen-tilasta';
  @override
  String get keySpace => 'Välilyönti';
  @override
  String get keyEnter => 'Enter';
  @override
  String get keyTab => 'Tab';
  @override
  String get keyEscape => 'Esc';
  @override
  String get keyBackspace => 'Askelpalautin';
  @override
  String get keyDelete => 'Delete';
  @override
  String get keyArrowUp => 'Ylös';
  @override
  String get keyArrowDown => 'Alas';
  @override
  String get keyArrowLeft => 'Vasemmalle';
  @override
  String get keyArrowRight => 'Oikealle';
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
  String get shortcutNone => 'Ei pikanäppäintä';
  @override
  String get shortcutRestoreDefaults => 'Palauta oletukset';
  @override
  String get shortcutRestoreDefaultsConfirm =>
      'Palautetaanko kaikki pikanäppäimet sellaisiksi kuin Niman ne toimittaa?';
  @override
  String get shortcutRevert => 'Takaisin oletukseen';
  @override
  String get shortcutClear => 'Poista pikanäppäin';
  @override
  String get shortcutCapturePrompt =>
      'Paina näppäimiä. Myös Esc ja Tab tallentuvat: poistu '
      'Peruuta-painikkeella.';
  @override
  String get shortcutCaptureNeedsModifier =>
      'Lisää Ctrl, Alt tai Meta: pelkkä näppäin on kirjoittamista varten.';
  @override
  String get shortcutMove => 'Siirrä';
  @override
  String get shortcutUseAnyway => 'Käytä silti';
  @override
  String get shortcutUndo => 'Kumoa';
  @override
  String get shortcutRedo => 'Tee uudelleen';
  @override
  String shortcutCaptureTitle(String command) => 'Näppäimet: $command';
  @override
  String shortcutConflict(String keys, String other) =>
      '$keys kuuluu jo toiminnolle $other. Siirretäänkö se tänne? $other jää '
      'ilman pikanäppäintä.';
  @override
  String shortcutTakesEditorKey(String keys, String what) =>
      '$keys on myös $what tekstikentissä ja editorissa. Siellä komentosi '
      'ottaa sen.';
  @override
  String shortcutCursorTakesEditorKey(String keys, String what) =>
      '$keys on myös $what tekstikentissä ja editorissa. Siellä tämä '
      'kohdistimen näppäin ottaa sen.';
  @override
  String get openFileMissing => 'Tämän muistiinpanon tiedostoa ei ole levyllä';
  @override
  String get openFileFailed =>
      'Muistiinpanoa ei voitu avata Nimanin ulkopuolella';
  @override
  String get attachmentUnreadable => 'Tätä tiedostoa ei voitu näyttää.';
  @override
  String get attachmentMissing => 'Tätä tiedostoa ei ole levyllä.';
  @override
  String get attachmentOpenFailed =>
      'Tiedostoa ei voitu avata Nimanin ulkopuolella.';
  @override
  String get pictureEditAction => 'Käännä ja rajaa';
  @override
  String get pictureRotateLeft => 'Käännä vasemmalle';
  @override
  String get pictureRotateRight => 'Käännä oikealle';
  @override
  String get pictureSaveCopy => 'Tallenna kopiona';
  @override
  String get pictureReplace => 'Korvaa alkuperäinen';
  @override
  String pictureSaved(String name) => 'Tallennettu nimellä $name';
  @override
  String get pictureReplaced => 'Korvattu. Vanha kuva on roskakorissa.';
  @override
  String get pictureEditFailed => 'Kuvaa ei voitu tallentaa.';
  @override
  String get copyPlaceLink => 'Kopioi linkki tähän kohtaan';
  @override
  String get placeLinkCopied => 'Linkki kopioitu';
  @override
  String pdfPageLabel(String name, int page) => '$name, s. $page';
  @override
  String get annotationsFolderTitle => 'Merkintöjen kansio';
  @override
  String get annotationsFolderSubtitle =>
      'PDF:ää tai kirjaa kommentoivat muistiinpanot';
  @override
  String get captureFolderTitle => 'Verkkotallenteiden kansio';
  @override
  String get captureFolderSubtitle =>
      'Uusina muistiinpanoina tallennetut sivut ja lainaukset';

  // Settings: export folder (#1286).
  @override
  String get exportOpensInTitle => 'Vientikansio';
  @override
  String get exportOpensInSubtitle => 'Missä viennin tallennusikkuna avautuu';
  @override
  String get exportOpensInSystem => 'Missä järjestelmä sen avaa';
  @override
  String get exportOpensInLibrary => 'Tämän kirjaston kansio';
  @override
  String get annotationNoteSuffix => 'Merkintä';
  @override
  String get annotateAction => 'Merkitse';
  @override
  String get annotationCommentHint => 'Kommenttisi';
  @override
  String get annotationSaved => 'Merkintä tallennettu';
  @override
  String get annotationOpenNote => 'Avaa muistiinpano';
  @override
  String get annotationFailed => 'Merkintää ei voitu tallentaa';

  @override
  String get bookmarks => 'Kirjanmerkit';

  @override
  String get bookmark => 'Kirjanmerkki';

  @override
  String get bookmarkAdd => 'Lisää kirjanmerkki tähän';

  @override
  String get bookmarkRemove => 'Poista kirjanmerkki';

  @override
  String get bookmarkRemoved => 'Kirjanmerkki poistettu';

  @override
  String get bookmarkFailed => 'Kirjanmerkkiä ei voitu tallentaa';

  @override
  String get bookmarkNeedsLibrary =>
      'Lisää kirjastoon, jotta voit säilyttää kirjanmerkkejä.';

  // Reading in incognito.
  @override
  String get incognitoRead => 'Lue incognito-tilassa';

  @override
  String get incognitoStop => 'Poista incognito-tila käytöstä';

  @override
  String get incognitoOn => 'Incognito: lukukohtaa ei tallenneta';

  @override
  String get incognitoTurnOff => 'Poista käytöstä';

  @override
  String get incognitoAsk =>
      'Palataanko tallennettuun kohtaan vai jatketaanko tästä? Jos jatkat, '
      'tästä tulee tallennettu kohta.';

  @override
  String get incognitoGoBack => 'Palaa tallennettuun kohtaan';

  @override
  String get incognitoGoOn => 'Jatka tästä';

  @override
  String get bookmarksFilter => 'Suodata kirjanmerkkejä';

  @override
  String get bookmarksEmpty =>
      'Ei vielä kirjanmerkkejä. Kirjanmerkkipainike muistaa kohdan, jota luet.';

  @override
  String get bookmarkRename => 'Nimeä kirjanmerkki uudelleen';

  @override
  String get movedToTrash => 'Siirretty koriin';
  @override
  String get movedMessage => 'Siirretty';
  @override
  String treeMarkedCount(int count) => 'Valittu: $count';
  @override
  String get holidaysTitle => 'Juhlapäivät';
  @override
  String get holidaysShownTitle => 'Juhlapäivien koristeet';
  @override
  String get holidaysShownSubtitle =>
      'Piirros kotinäkymässä juhlapäivinä, ei koskaan muistiinpanoissa';
  @override
  String get holidaysMotionTitle => 'Animaatio';
  @override
  String get holidaysMotionSubtitle => 'Kerran päivässä, alle kolme sekuntia';
  @override
  String get holidaysDaysTitle => 'Päivät';
  @override
  String get holidaysDaysSubtitle =>
      'Aluksi oman kielesi päivät, valitse yksitellen';
  @override
  String holidaysDaysValue(int on, int all) => '$on/$all';
  @override
  String get holidaysForEveryone => 'Kaikille';
  @override
  String get holidaysForLanguage => 'Omalle kielelle';
  @override
  String get holidaysOthers => 'Muut';
  @override
  String holidayName(Holiday holiday) => switch (holiday) {
    Holiday.newYear => 'Uusivuosi',
    Holiday.valentine => 'Ystävänpäivä',
    Holiday.easter => 'Pääsiäinen',
    Holiday.bookDay => 'Kirjan päivä',
    Holiday.halloween => 'Halloween',
    Holiday.christmas => 'Joulu',
    Holiday.epiphany => 'Loppiainen',
    Holiday.lunarNewYear => 'Kuun uusivuosi',
    Holiday.carnival => 'Karnevaali',
    Holiday.firstMarch => 'Maaliskuun ensimmäinen (Mărțișor)',
    Holiday.midsummer => 'Juhannus',
    Holiday.diwali => 'Diwali',
    Holiday.saintNicholas => 'Pyhän Nikolauksen päivä',
  };
  @override
  String get treeBoxesTitle => 'Valintaruudut aina näkyvissä';
  @override
  String get treeBoxesSubtitle =>
      'Tiedostoluettelon jokaisen rivin päässä oleva valintaruutu merkitsee '
      'rivin napsautuksella; muistiinpanon avaaminen säilyttää merkinnät. Vain '
      'tietokoneella.';
  @override
  String get selectRowAction => 'Valitse';
  @override
  String get selectAllInFolderAction =>
      'Valitse kaikki kansiossa olevat tiedostot';
  @override
  String get deselectInFolderAction => 'Poista kansion tiedostojen valinta';
  @override
  String get selectionCloseTooltip => 'Poista kaikki valinnat';
  @override
  String get deletedMessage => 'Poistettu';
  @override
  String deleteForeverConfirm(String name) => '$name poistetaan pysyvästi';

  @override
  String deleteNotesToo(int count) =>
      'Poista myös siihen liittyvät muistiinpanot ($count)';

  @override
  String get deleteFileOnly => 'Poista vain tiedosto';
  @override
  String get chooseDestination => 'Valitse kohde';
  @override
  String get libraryRoot => 'Kirjaston juuri';
  @override
  String moveTitle(String name) => 'Siirrä $name';
  @override
  String headingLevelLabel(int level) => 'Otsikko $level';

  // Quick note tab and picker.
  @override
  String get quickNoteEmpty =>
      'Ei vielä pikamuistiinpanoa. Valitse olemassa oleva muistiinpano '
      'tai luo — pikamuistiinpano avautuu tähän.';
  @override
  String get quickNoteChooseAction => 'Valitse muistiinpano…';
  @override
  String get quickNoteCreateAction => 'Luo uusi muistiinpano…';
  @override
  String get quickNoteNewTitle => 'Uusi pikamuistiinpano';
  @override
  String get quickNotePickerTitle => 'Pikamuistiinpanon valinta';

  // Folder picker (T-TK-07).
  @override
  String get folderPickerNewFolder => 'Uusi kansio';
  @override
  String get folderPickerEmpty => 'Ei vielä kansiota';
  @override
  String get folderPickerFilter => 'Suodata kansioita';
  @override
  String get listFolderTitle => 'Listojen kansio';
  @override
  String get attachmentsFolderTitle => 'Liitteiden kansio';

  // Trash (M1).
  @override
  String get trashEmpty => 'Korisi on tyhjä';
  @override
  String get trashFilterHint => 'Suodata nimellä';
  @override
  String get trashNoMatches => 'Ei osumia';
  @override
  String get trashEmptyAction => 'Tyhjennä kori';
  @override
  String get trashEmptyConfirm =>
      'Tämä poistaa pysyvästi kaiken, mikä on korissa, mukaan lukien '
      'kohteet, joita Niman ei ole sijoittanut.';
  @override
  String trashDeleteConfirm(String name) =>
      '$name poistetaan pysyvästi (ei palautusta)';
  @override
  String get trashDeletePermanently => 'Poista pysyvästi';
  @override
  String get trashActionFailed =>
      'Muistiinpanoa ei voitu palauttaa eikä poistaa';
  @override
  String get trashEmptyFailed => 'Koria ei voitu tyhjentää';

  // The open/create library screen.
  @override
  String get openLibraryIntro =>
      'Avaa Markdown-muistiinpanojen kansio kirjastona';
  @override
  String get openLibraryExisting => 'Avaa olemassa oleva';
  @override
  String get openLibraryCreate => 'Luo uusi';
  @override
  String get openLibraryCreateTitle => 'Luo uusi kirjasto';
  @override
  String get openLibraryFolderName => 'Kansion nimi';
  @override
  String get openLibraryChooseFolder => 'Valitse kirjaston kansio';
  @override
  String get openLibraryNoneInDocuments =>
      'Täällä ei ole vielä kirjastoa: luo sellainen.';
  @override
  String get openLibraryChooseParent =>
      'Valitse kansio, jossa kirjasto luodaan';
  @override
  String get openLibraryUnsupported =>
      'Tämä kansio ei tue. Valitse kansio laitteen tallennusalueelta.';
  @override
  String get indexingTitle => 'Indeksoidaan…';
  @override
  String get indexingPartial =>
      'Indeksointi on vielä kesken: tulokset voivat olla puutteellisia.';
  @override
  String indexingCount(int done, int total) => '$done / $total muistiinpanoa';

  // The known-library list on the home screen (T-ML-05, T-ML-07).
  @override
  String get knownLibrariesTitle => 'Kirjastosi';
  @override
  String get libraryUnreachable => 'Ei saatavilla';
  @override
  String get libraryOpenedToday => 'Avattu tänään';
  @override
  String get libraryOpenedYesterday => 'Avattu eilen';
  @override
  String libraryOpenedDaysAgo(int days) => 'Avattu $days päivää sitten';
  @override
  String libraryOpenedOn(DateTime when) {
    final d = when.day.toString().padLeft(2, '0');
    final m = when.month.toString().padLeft(2, '0');
    return 'Avattu ${when.year}-$m-$d';
  }

  @override
  String get libraryOpenNow => 'Avattu nyt';
  @override
  String get switchLibraryTitle => 'Vaihda kirjastoa';
  @override
  String get libraryForget => 'Unohda';
  @override
  String libraryForgetTitle(String name) => 'Unohdaako “$name”?';
  @override
  String get libraryForgetExplained =>
      'Katoaa tästä listasta. Kansio, muistiinpanot ja kirjaston '
      'asetukset jätetään koskematta, ja uudelleen avaaminen palauttaa '
      'sen.';

  @override
  String get libraryForgetOpenExplained =>
      'Tämä kirjasto on nyt auki: se suljetaan ensin ja poistuu sitten '
      'listalta. Kansio, muistiinpanot ja kirjaston asetukset sen sisällä '
      'jäävät ennalleen, ja uudelleen avaaminen tuo sen takaisin.';

  // Android storage access.
  @override
  String get storageAccessAction => 'Anna tiedostoihin pääsy';
  @override
  String get storageAccessNeeded =>
      'Niman ei voi lukea muistiinpanoittasi ilman “Kaikkien tiedostojen '
      'pääsyä”. Anna se kirjaston avaamiseksi.';
  @override
  String get storageAccessExplained =>
      'Niman lukee muistiinpanoittasi tavallisina tiedostoina, joten '
      'Androidin on annettava sille pääsy kaikkiin tiedostoihin. Mitään '
      'ei lähetetä, ja vain valitsemasi kirjaston kansio luetaan.';
  @override
  String folderAccessDenied(Object error) =>
      'Järjestelmä ei antanut pääsyä kansiota: $error';
  @override
  String folderPickFailed(Object error) =>
      'Kansion valinta epäonnistui: $error';

  // Settings screen rows and messages.
  @override
  String get libraryPathTitle => 'Kirjaston polku';
  @override
  String get reindexTitle => 'Luo hakuelokuva nyt';
  @override
  String get reindexDone => 'Hakuelokuvaaminen valmis';
  @override
  String get reindexFailed => 'Kirjastoa ei voitu lukea uudelleen';
  @override
  String get closeLibraryTitle => 'Sulje kirjasto';
  @override
  String get exportLogTitle => 'Vie vianetsintäloki';
  @override
  String get exportLogSubtitle =>
      'Tallenna lokatut tapahtumat tiedostoon, jonka valitset';
  @override
  String get exportLogEmpty => 'Vianetsintälokin puskuri on tyhjä';
  @override
  String get quickNoteUnset => 'Ei asetettu';
  @override
  String exportLogDone(Object target) => 'Vianetsintäloki viety ${target}iin';
  @override
  String exportLogFailed(Object error) => 'Vienti epäonnistui: $error';

  // Replace results (T-M3-10).
  @override
  String replaceNoMatch(String term) =>
      'Ei täsmällistä kokonaissanan “$term” osumaa';
  @override
  String replaceDone(int occurrences, String term, int notes) =>
      'Korvattiin $occurrences “$term” -esintymää $notes muistiinpanossa';
  @override
  String replaceSkipped(int skipped) =>
      ' ($skipped avointa muistiinpanoa ohitettu)';
  @override
  String replacePreviewEmpty(String term, String? only) =>
      'Ei täsmällistä kokonaissanan “$term” osumaa'
      '${only == null ? '' : ' löytyi ${only}ssa'}';
  @override
  String get replaceScopeWholeLibrary => 'koko kirjasto';
  @override
  String replaceScopeNote(String note) => 'tiedostossa $note';
  @override
  String replaceScopeNotes(int count) =>
      count == 1 ? '1 muistiinpanossa' : '$count muistiinpanoissa';
  @override
  String replaceWriteFailed(int count) => count == 1
      ? ' (1 muistiinpanoa ei voitu kirjoittaa)'
      : ' ($count muistiinpanoa ei voitu kirjoittaa)';

  // About (issue #80).
  @override
  String get versionTitle => 'Versio';
  @override
  String get changelogTitle => 'Muutoshistoria';
  @override
  String get changelogEmpty => 'Muutoshistoriassa ei ole merkintöjä';
  @override
  String get changelogProjectsNotice =>
      'Projekteja kehitetään parhaillaan aktiivisesti: niiden toiminta voi '
      'vielä muuttua tulevissa päivityksissä.';

  @override
  String changelogWhatsNew(String version) => 'Uutta versiossa $version';

  // Note history (issues #13, #55, #67).
  @override
  String get noteHistoryTitle => 'Historia';
  @override
  String get noteMenuTooltip => 'Muistiinpanon toiminnot';
  @override
  String get historyCurrentVersion => 'Nykyinen versio';
  @override
  String get historyCurrentSubtitle => 'Muistiinpano sellaisena kuin se on nyt';
  @override
  String get historyToday => 'Tänään';
  @override
  String get historyYesterday => 'Eilen';
  @override
  String get historyReasonSession => 'ennen muokkausta';
  @override
  String get historyReasonInterval => 'muokkauksen aikana';
  @override
  String get historyReasonRestore => 'ennen palautusta';
  @override
  String get historyReasonSync => 'ennen synkronointia';
  @override
  String get historyReasonReplace => 'ennen korvausta';
  @override
  String get historyReasonExternal => 'muutettu Nimanin ulkopuolella';
  @override
  String get historyReasonUnknown => 'löydetty';
  @override
  String get historySyncBase => 'synkronointipohja';
  @override
  String get historyEmpty =>
      'Ei vielä versioita. Niman säilyttää yhden, kun alat muokata '
      'muistiinpanoa, ja sen jälkeen enintään yhden muutaman minuutin välein '
      'kirjoittaessasi.';
  @override
  String historyKept(int kept, int limit) => 'Säilytetty $kept/$limit versiota';
  @override
  String get historyBaseKept => 'Synkronointipohja säilyy myös rajan yli.';
  @override
  String get historyOff =>
      'Historia on pois päältä tässä kirjastossa '
      '(Asetukset, Roskakori ja kronologia).';
  @override
  String get historyKeepAction => 'Säilytä tämä versio…';
  @override
  String get historyKeepTitle => 'Säilytä versio nimellä';
  @override
  String historyKeptDone(String name) => 'Säilytetty nimellä "$name"';
  @override
  String get historyReasonKept => 'säilytetty käsin';
  @override
  String get historyKeptRelease => 'Lopeta säilytys';
  @override
  String get historyCompareTooltip => 'Vertaa kahta versiota';
  @override
  String get historyCompareAction => 'Vertaa';
  @override
  String get historyComparePick => 'Valitse kaksi vertailtavaa versiota';
  @override
  String get historyCompareVersionsSubtitle =>
      'Mikä muuttui vanhemmasta uudempaan versioon';
  @override
  String get historyLoadFailed => 'Historiaa ei voitu lukea';
  @override
  String get historyCompareSubtitle => 'Verrattu nykyiseen versioon';
  @override
  String get historyTabChanges => 'Muutokset';
  @override
  String get historyTabVersion => 'Versio';
  @override
  String get historyNoChanges => 'Sama teksti kuin nykyisessä versiossa.';
  @override
  String get historyRestoreAction => 'Palauta tämä versio';
  @override
  String historyRestoreConfirmTitle(String when) =>
      'Palautetaanko versio $when?';
  @override
  String get historyRestoreConfirmBody =>
      'Nykyinen teksti tallennetaan ensin historiaan, joten voit aina palata '
      'takaisin.';
  @override
  String get historyRestoreConfirm => 'Palauta';
  @override
  String historyRestored(String when) => 'Palautettiin versio $when';
  @override
  String get historyRestoreFailed => 'Versiota ei voitu palauttaa';
  @override
  String get actionUndo => 'Kumoa';
  @override
  String diffLineRange(int start, int end) => 'Rivit $start–$end';
  @override
  String diffLineSingle(int line) => 'Rivi $line';
  @override
  String diffUnchanged(int count) =>
      count == 1 ? '1 muuttumaton rivi' : '$count muuttumatonta riviä';
  @override
  String get historyTakeHunk => 'Palauta tähän';
  @override
  String historyRestoreSelectedAction(int count) =>
      count == 1 ? 'Palauta 1 muutos' : 'Palauta $count muutosta';
  @override
  String get historyRestoreSelectedConfirmBody =>
      'Valitut muutokset palaavat tämän version tekstiin. Muistiinpano '
      'nykyisellään säilytetään ensin versiona, joten voit kumota tämän.';
  @override
  String get historyNoteChangedReloaded =>
      'Muistiinpano muuttui kun olit täällä — vertailu on päivitetty.';
  @override
  String get historyVersionsTitle => 'Säilytettävät versiot';
  @override
  String get historyVersionsSubtitle => 'Jokaisesta muistiinpanosta';
  @override
  String historyVersionsValue(int count) => count == 0 ? 'Ei yhtään' : '$count';
  @override
  String get historyIntervalTitle => 'Versioiden vähimmäisväli';
  @override
  String get historyIntervalSubtitle =>
      'Kirjoittaessa; muokkauksen aloittaminen säilyttää aina yhden version';
  @override
  String get historyIntervalOff => 'Versioita ei säilytetä';
  @override
  String historyIntervalValue(int minutes) => '$minutes min';
  @override
  String get settingsSectionTranscription => 'Litterointi';
  @override
  String get transcriptionModelTitle => 'Malli';
  @override
  String get transcriptionModelNone => 'Ei mitään';
  @override
  String get transcriptionLanguageTitle => 'Kieli';
  @override
  String get transcriptionLanguageSubtitle =>
      'Kieli, jota tallenteissasi puhutaan. Sen valitseminen on tarkempaa '
      'kuin tunnistus.';
  @override
  String transcriptionLanguageApp(String language) =>
      'Sama kuin sovelluksessa ($language)';
  @override
  String get transcriptionLanguageDetect => 'Tunnista automaattisesti';
  @override
  String get transcriptionModelsTitle => 'Litterointimallit';
  @override
  String transcriptionModelsUsed(String size) => '$size käytössä';
  @override
  String get transcriptionModelsInstalled => 'Ladatut';
  @override
  String get transcriptionModelsDownloading => 'Ladataan';
  @override
  String get transcriptionModelsAvailable => 'Saatavilla';
  @override
  String get transcriptionModelsFooter =>
      'Mallit pysyvät sovelluksen tallennustilassa tällä laitteella. Niitä ei '
      'kopioida kirjastoon eikä synkronoida.';
  @override
  String get transcriptionModelDefault => 'Oletus';
  @override
  String get transcriptionModelSlow => 'Hidas';
  @override
  String get transcriptionModelHintTiny => 'Nopein, epätarkin';
  @override
  String get transcriptionModelHintBase =>
      'Hyvä tasapaino nopeuden ja tarkkuuden välillä';
  @override
  String get transcriptionModelHintSmall => 'Tarkempi, noin 3× hitaampi';
  @override
  String get transcriptionModelHintMedium => 'Hyvin tarkka, hidas puhelimessa';
  @override
  String get transcriptionModelHintLarge => 'Tarkin, vaatii paljon muistia';
  @override
  String transcriptionModelDeleteTitle(String model) =>
      'Poistetaanko malli $model?';
  @override
  String transcriptionModelDeleteBody(String size) =>
      'Tämä vapauttaa $size. Voit ladata mallin myöhemmin uudelleen.';
  @override
  String get downloadFailed =>
      'Lataus epäonnistui. Tarkista yhteys ja yritä uudelleen.';
  @override
  String get actionRetry => 'Yritä uudelleen';
  @override
  String get decimalSeparator => ',';
  @override
  String get downloadRetrying => 'Yhteys katkesi, yritetään uudelleen…';
  @override
  String downloadPaused(String progress) => 'Keskeytetty: $progress';
  @override
  String get actionResume => 'Jatka';
  @override
  String get audioTranscribe => 'Litteroi';
  @override
  String get audioTrim => 'Lyhennä';
  @override
  String get audioTrimWavOnly => 'Vain WAV-klippejä voi lyhentää';
  @override
  String get audioTrimFailed => 'Klippiä ei voitu lyhentää.';
  @override
  String get audioTrimReplaced => 'Korvattu. Vanha klippi on roskakorissa.';
  @override
  String get audioTranscriptNote => 'Tallenna litteraatio muistiinpanona';
  @override
  String audioTranscriptNoteExists(String name) =>
      '$name on jo olemassa. Korvataanko?';
  @override
  String get audioTranscriptNoteFailed => 'Muistiinpanoa ei voitu tallentaa.';
  @override
  String get audioTranscribeUnsupported =>
      'Tällä laitteella vain WAV-tallenteet';
  @override
  String get transcriptionQueued => 'Jonossa';
  @override
  String get transcriptionPreparing => 'Valmistellaan ääntä…';
  @override
  String transcriptionRunning(int percent) => 'Litteroidaan… $percent %';
  @override
  String transcriptionWaitingForModel(String model, int percent) =>
      'Ladataan $model · $percent %';
  @override
  String get transcriptionSaved => 'Litterointi lisättiin kuvaukseen';
  @override
  String get transcriptionNoSpeech => 'Tallenteesta ei tunnistettu puhetta';
  @override
  String get transcriptionFailed => 'Litterointi epäonnistui';
  @override
  String get transcriptionPickModelTitle => 'Valitse malli';
  @override
  String get transcriptionPickModelBody =>
      'Litterointi tehdään tällä laitteella, eikä tallennetta lähetetä '
      'minnekään. Malli ladataan vain kerran.';
  @override
  String get transcriptionPickModelAction => 'Lataa ja litteroi';
  @override
  String get transcriptionModelRecommended => 'Suositeltu';
  @override
  String get transcriptionExistingTitle => 'Tallenteella on jo kuvaus';
  @override
  String get transcriptionExistingBody =>
      'Korvataanko se litteroinnilla vai lisätäänkö litterointi sen alle?';
  @override
  String get transcriptionAppend => 'Lisää alle';
  @override
  String get transcriptionReplace => 'Korvaa';
  @override
  String get settingsSectionSync => 'Synkronointi';
  @override
  String get syncNotConfigured => 'Ei määritetty tälle kirjastolle';
  @override
  String get syncNeverSynced => 'Ei koskaan synkronoitu';
  @override
  String syncLastSynced(String when) => 'Synkronoitu: $when';
  @override
  String get syncRunning => 'Synkronoidaan…';
  @override
  String syncScreenSubtitle(String library) => 'Kirjasto $library';
  @override
  String get syncUrlLabel => 'Kansion osoite';
  @override
  String get syncUrlRequired => 'Anna palvelimen osoite';
  @override
  String get syncUrlHint =>
      'Kansion on oltava olemassa. Kopioi osoite sellaisena kuin '
      'palvelin sen näyttää.';
  @override
  String get syncBackendWebdav => 'WebDAV-palvelin';
  @override
  String get syncBackendFolder => 'Paikallinen kansio';
  @override
  String get syncFolderLabel => 'Kansio';
  @override
  String get syncFolderChoose => 'Valitse kansio…';
  @override
  String get syncFolderHint =>
      'Tämän laitteen kansio, jota toinen työkalu pitää synkronoituna — '
      'Syncthing, Dropbox, OneDrive, Google Drive. Kirjasto synkronoidaan sen '
      'kanssa kuin palvelimen kanssa.';
  @override
  String get syncFolderRequired => 'Valitse ensin kansio';
  @override
  String get syncHttpWarning =>
      'Salaamaton yhteys: kelpaa VPN:n kautta tai lähiverkossa.';
  @override
  String get syncUserLabel => 'Käyttäjä';
  @override
  String get syncUserHint => 'Jätä tyhjäksi, jos palvelin ei pyydä tunnuksia.';
  @override
  String get syncPasswordLabel => 'Salasana';
  @override
  String get syncPasswordHint =>
      'Säilytetään tämän laitteen avainnipussa, ei koskaan '
      'kirjaston tiedostoissa.';
  @override
  String get syncPasswordKeepHint =>
      'Jätä tyhjäksi, niin tallennettu salasana säilyy.';
  @override
  String get syncShowPassword => 'Näytä salasana';
  @override
  String get syncHidePassword => 'Piilota salasana';
  @override
  String get syncTestAction => 'Testaa yhteys';
  @override
  String get syncTesting => 'Testataan…';
  @override
  String get syncRetargetWarning =>
      'Uudella osoitteella tai käyttäjällä seuraava synkronointi '
      'alkaa alusta ensimmäisenä synkronointina.';
  @override
  String get syncTestOk => 'Yhteys toimii';
  @override
  String get syncModeFull => 'Täysi tila';
  @override
  String get syncModeCompatible => 'Yhteensopiva tila';
  @override
  String syncTestOkSubtitle(String mode, int ms) => '$mode · $ms ms';
  @override
  String get syncCapBasic => 'Luku, kirjoitus ja poisto';
  @override
  String get syncCapEtags => 'Tiedostojen sormenjäljet (ETag)';
  @override
  String get syncCapNoEtags => 'Ei tiedostojen sormenjälkiä (ETag)';
  @override
  String get syncCapNoEtagsDetail =>
      'Vertaan kokoa ja päivämäärää; epäselvissä tapauksissa '
      'lataan uudelleen';
  @override
  String get syncCapGuarded => 'Suojatut kirjoitukset';
  @override
  String get syncCapUnguarded => 'Suojaamattomat kirjoitukset';
  @override
  String get syncCapUnguardedDetail =>
      'Tarkistan palvelimen tiedoston juuri ennen kirjoittamista';
  @override
  String get syncCapMove => 'Uudelleennimeäminen ilman uutta lähetystä';
  @override
  String get syncCapNoMove => 'Ei uudelleennimeämistä palvelimella';
  @override
  String get syncCapNoMoveDetail =>
      'Uudelleennimeämisestä tulee poisto ja uusi lähetys';
  @override
  String get syncCompatibleNote =>
      'Yhteensopivassa tilassa synkronointi toimii samoin, vain '
      'muutamalla pyynnöllä enemmän.';
  @override
  String get syncTestInvalidUrl => 'Virheellinen osoite';
  @override
  String get syncTestInvalidUrlHint =>
      'Anna http://- tai https://-osoite ilman käyttäjää tai '
      'salasanaa.';
  @override
  String get syncTestOffline => 'Palvelimeen ei saada yhteyttä';
  @override
  String get syncTestOfflineHint =>
      'Onko VPN päällä? Osoite 10.x tai 192.168.x toimii vain '
      'samasta verkosta.';
  @override
  String get syncTestAuth => 'Käyttäjä tai salasana hylättiin';
  @override
  String get syncTestAuthHint => 'Tarkista ne ja testaa uudelleen.';
  @override
  String get syncTestNotFound => 'Kansiota ei ole olemassa';
  @override
  String get syncTestNotFoundHint => 'Luo se palvelimelle tai korjaa osoite.';
  @override
  String get syncTestUnsupported => 'Ei WebDAV-kansio';
  @override
  String get syncTestUnsupportedHint =>
      'Palvelin vastaa, mutta ei WebDAV-palvelimena.';
  @override
  String get syncTestFailed => 'Testi epäonnistui';
  @override
  String get syncSaveFailed =>
      'Asetuksia ei tallennettu: salasanaa ei voitu tallentaa tänne.';
  @override
  String get syncTestCertificate => 'Varmennetta ei luoteta';
  @override
  String get syncTestCertificateHint =>
      'Varmennetta ei voi tarkistaa. Luota siihen vain, jos sen sormenjälki '
      'vastaa palvelimen näyttämää.';
  @override
  String get syncCertTrustTitle => 'Luotetaanko tähän varmenteeseen?';
  @override
  String syncCertTrustBody(String host, String fingerprint) =>
      'Kohteen $host varmennetta ei voi '
      'tarkistaa.\n\nSHA-256-sormenjälki:\n$fingerprint\n\nLuota siihen '
      'vain, jos se on odottamasi varmenne. Niman hyväksyy tälle '
      'kohteelle vain tämän yhden varmenteen eikä mitään muuta.';
  @override
  String get syncCertTrustAction => 'Luota tähän varmenteeseen';
  @override
  String get syncCertTrustedTitle => 'Varmenteeseen luotetaan';
  @override
  String syncCertTrustedSubtitle(String fingerprint) => 'SHA-256 $fingerprint';
  @override
  String get syncCertForgetTitle => 'Unohdetaanko tämä varmenne?';
  @override
  String get syncCertForgetBody =>
      'Tämä kohde tarkistetaan uudelleen laitteen varmennevarastoa vasten, ja '
      'itse allekirjoitettu varmenne on vahvistettava vielä kerran. Muu ei '
      'muutu.';
  @override
  String get syncCertForgetAction => 'Unohda';
  @override
  String get syncNowAction => 'Synkronoi nyt';
  @override
  String get syncSectionServer => 'Palvelin';
  @override
  String get syncServerRow => 'Osoite, käyttäjä ja salasana';
  @override
  String get syncRetestTitle => 'Testaa palvelin uudelleen';
  @override
  String syncProbedAgo(String when) => 'Viimeisin testi: $when';
  @override
  String get syncDisconnectTitle => 'Irrota tämä kirjasto';
  @override
  String get syncDisconnectSubtitle => 'Tiedostot jäävät tänne ja palvelimelle';
  @override
  String get syncDisconnectConfirmTitle => 'Katkaistaanko synkronointi?';
  @override
  String get syncDisconnectConfirmBody =>
      'Tämä kirjasto lakkaa synkronoimasta tällä laitteella. '
      'Mitään tiedostoa ei poisteta, ei täällä eikä '
      'palvelimella. Jos yhdistät sen uudelleen, ensimmäinen '
      'synkronointi alkaa alusta.';
  @override
  String get syncDisconnectConfirm => 'Katkaise';
  @override
  String get syncFirstTitle => 'Ensimmäinen synkronointi';
  @override
  String get syncFirstIntro => 'Vertasin kirjastoa palvelimen kansioon:';
  @override
  String get syncFirstUpload => 'Lähetettävät';
  @override
  String get syncFirstDownload => 'Ladattavat';
  @override
  String get syncFirstBoth => 'Molemmilla puolilla';
  @override
  String get syncFirstBothHint => 'Samat: ei siirtoa. Erilaiset: ratkaistavana';
  @override
  String get syncFirstNoDelete =>
      'Ensimmäinen synkronointi ei poista mitään, ei täällä eikä '
      'palvelimella.';
  @override
  String get syncStartAction => 'Aloita';
  @override
  String syncMassTrashTitle(int count) =>
      'Siirretäänkö $count tiedostoa koriin?';
  @override
  String syncMassTrashBody(int count, int total) =>
      'Palvelimelta puuttuu $count tiedostoa $total '
      'synkronoidusta. Yleensä se tarkoittaa väärää osoitetta, '
      'liittämätöntä NAS-levyä tai vahingossa tyhjennettyä '
      'kansiota.';
  @override
  String get syncMassTrashHint =>
      'Jos todella poistit ne toisella laitteella, vahvista: '
      'täällä ne siirtyvät koriin.';
  @override
  String get syncMassTrashConfirm => 'Siirrä koriin';
  @override
  String syncMassDeleteTitle(int count) =>
      'Poistetaanko $count tiedostoa palvelimelta?';
  @override
  String syncMassDeleteBody(int count, int total) =>
      'Täältä puuttuu $count tiedostoa $total synkronoidusta. '
      'Jos et poistanut niitä, peruuta ja tarkista kirjaston '
      'kansio.';
  @override
  String get syncMassDeleteConfirm => 'Poista palvelimelta';
  @override
  String get syncStageConnecting => 'Yhdistetään palvelimeen…';
  @override
  String get syncStageComparing => 'Verrataan palvelimeen…';
  @override
  String syncStageApplying(int done, int total) =>
      'Synkronoidaan · $done/$total';
  @override
  String get syncStatusWarnings => 'Synkronoitu varoituksin';
  @override
  String syncConflictsHeader(int count) =>
      'Muutettu täällä ja palvelimella · $count';
  @override
  String get syncConflictHint => 'Kumpaankaan versioon ei koskettu';
  @override
  String get syncResolveAction => 'Ratkaise';
  @override
  String syncFailuresHeader(int count) => 'Ei synkronoitu · $count';
  @override
  String get syncFailuresHint =>
      'Yritetään uudelleen seuraavassa synkronoinnissa';
  @override
  String get syncAbortAuth => 'Palvelin hylkäsi salasanan';
  @override
  String get syncAbortMissingPassword => 'Salasanaa ei ole tallennettu';
  @override
  String get syncAbortOffline => 'Palvelimeen ei saada yhteyttä';
  @override
  String get syncAbortRemoteMissing => 'Palvelimen kansiota ei enää ole';
  @override
  String get syncAbortUnsupported =>
      'Palvelin ei enää toimi WebDAV-palvelimena';
  @override
  String get syncAbortFailed => 'Synkronointi epäonnistui';
  @override
  String get syncAbortNotConfirmed => 'Synkronointi peruttu';
  @override
  String get syncAbortNothingTouched =>
      'Mihinkään tiedostoon ei koskettu. Muutoksesi pysyvät '
      'täällä seuraavaan onnistuneeseen synkronointiin asti.';
  @override
  String syncLastSuccess(String when) =>
      'Viimeisin onnistunut synkronointi: $when';
  @override
  String get syncNoSuccessYet => 'Ei vielä onnistunutta synkronointia';
  @override
  String get syncUpdatePasswordAction => 'Päivitä salasana';
  @override
  String get syncRetryAction => 'Yritä uudelleen';
  @override
  String get syncOpenSettingsAction => 'Asetukset';
  @override
  String syncTrashedSnack(int count) => count == 1
      ? 'Synkronoitu · 1 muualla poistettu tiedosto on korissa'
      : 'Synkronoitu · $count muualla poistettua tiedostoa on '
            'korissa';
  @override
  String syncConflictsSnack(int count) => count == 1
      ? 'Synkronoitu · 1 ratkaistava ristiriita'
      : 'Synkronoitu · $count ratkaistavaa ristiriitaa';
  @override
  String get syncShowAction => 'Näytä';
  @override
  String get syncConflictTitle => 'Ratkaise ristiriita';
  @override
  String get syncConflictBinary =>
      'Ei tekstitiedosto: valitse, kumpi kopio säilytetään.';
  @override
  String get syncConflictKeepNote =>
      'Kopio, jota et säilytä, jää muistiinpanon historiaan.';
  @override
  String get syncKeepLocal => 'Säilytä tämän laitteen versio';
  @override
  String get syncKeepRemote => 'Säilytä palvelimen versio';
  @override
  String get syncConflictLoadFailed => 'Molempia versioita ei voitu lukea';
  @override
  String get syncResolveFailed => 'Ristiriitaa ei voitu ratkaista';
  @override
  String get syncResolved => 'Ristiriita ratkaistu';
  @override
  String get syncConflictMoved =>
      'Toinen versioista muuttui sillä välin: ristiriita luettiin uudelleen, '
      'valitse uudelleen.';
  @override
  String get syncSectionWhen => 'Milloin synkronoidaan';
  @override
  String get syncAutoTitle => 'Automaattisesti';
  @override
  String get syncAutoSubtitle =>
      'Muutosten jälkeen, avattaessa ja säännöllisin väliajoin';
  @override
  String get syncIntervalTitle => 'Palvelimen tarkistusväli';
  @override
  String get syncIntervalSubtitle => 'Vain kun sovellus on auki';
  @override
  String get syncIntervalDialogBody =>
      'Näet muilla laitteilla tehdyt muutokset, kun sovellus on auki. '
      'Valinnalla ”Ei koskaan” vain muutosten jälkeen ja avattaessa.';
  @override
  String syncIntervalMinutes(int count) =>
      count == 1 ? '1 minuutti' : '$count minuuttia';
  @override
  String get syncIntervalNever => 'Ei koskaan';
  @override
  String get syncWifiOnlyTitle => 'Vain Wi-Fi-yhteydellä';
  @override
  String get syncWifiOnlySubtitle => 'Mobiilidatalla synkronoidaan vain käsin';
  @override
  String syncPendingChanges(int count) =>
      count == 1 ? '1 muutos odottaa' : '$count muutosta odottaa';
  @override
  String syncRetryIn(String wait) => 'uusi yritys $wait kuluttua';
  @override
  String syncWaitSeconds(int seconds) => '$seconds s';
  @override
  String syncWaitMinutes(int minutes) => '$minutes min';
  @override
  String get syncWaitingForWifi => 'Odotetaan Wi-Fi-yhteyttä';
  @override
  String get syncWaitingForNetwork => 'Odotetaan yhteyttä';
  @override
  String get syncMobileDataHint =>
      '”Synkronoi nyt” käyttää silti mobiilidataa.';
  @override
  String get syncQueueKeptHint =>
      'Muutokset säilyvät täällä, vaikka suljet sovelluksen, ja lähtevät '
      'itsestään, kun palvelin vastaa.';
  @override
  String get syncAutoPaused => 'Automaattinen synkronointi keskeytetty';
  @override
  String get syncPausedAuthHint =>
      'Se jatkuu, kun päivität salasanan tai synkronoit käsin.';
  @override
  String get syncPausedServerHint =>
      'Se jatkuu, kun korjaat osoitteen tai synkronoit käsin.';
  @override
  String get syncPausedConfirmHint =>
      '”Synkronoi nyt” näyttää, mitä poistettaisiin, ja kysyy ensin.';
  @override
  String get syncNeedsConfirmation => 'Odottaa vahvistustasi';
  @override
  String get syncMergeIntro =>
      'Muutokset, jotka eivät mene päällekkäin, on jo yhdistetty; valitse '
      'päällekkäisistä kohdista, mitä säilytetään.';
  @override
  String get syncMergeClean =>
      'Versiot yhdistyvät itsestään: mikään ei mene päällekkäin.';
  @override
  String get syncMergeNoBase =>
      'Yhteistä versiota yhdistämiseen ei ole: valitset itse jokaisessa '
      'kohdassa, jossa kopiot eroavat.';
  @override
  String syncMergeOverlap(int index, int total) =>
      'Päällekkäisyys $index / $total';
  @override
  String get syncMergeFromLocal => 'Tästä laitteesta';
  @override
  String get syncMergeFromRemote => 'Palvelimelta';
  @override
  String get syncMergeRemovedLines => 'Poistetut rivit';
  @override
  String get syncMergeAbsentLines => 'Ei tässä kopiossa';
  @override
  String get syncMergeKeepLocal => 'Omat';
  @override
  String get syncMergeKeepRemote => 'Palvelimen';
  @override
  String get syncMergeKeepBoth => 'Molemmat';
  @override
  String get syncMergeSave => 'Tallenna yhdistelmä';
  @override
  String get syncMergeKeepWhole => 'Tai säilytä yksi kokonainen kopio';

  // The welcome deck and the guided tour (#308).

  @override
  String get welcomeSkip => 'Ohita';
  @override
  String get welcomeNext => 'Seuraava';
  @override
  String get welcomeBack => 'Takaisin';
  @override
  String get welcomeStart => 'Aloita kirjoittaminen';
  @override
  String get welcomeClose => 'Sulje';
  @override
  String get welcomeNotesTitle => 'Muistiinpanosi ovat tiedostoja';
  @override
  String get welcomeNotesBody =>
      'Yksi muistiinpano on yksi .md-tiedosto valitsemissasi kansioissa. '
      'Ei tiliä eikä omaa muotoa: ne ovat sinun myös ilman Nimania, ja '
      'ne synkronoituvat oman palvelimesi kanssa.';
  @override
  String get welcomeModesTitle => 'Kirjoita niin kuin haluat';
  @override
  String get welcomeModesBody =>
      'Näe muistiinpano muotoiltuna kirjoittaessasi, tai kirjoita sen '
      'Markdownia. Merkeillä [[ linkität toisen muistiinpanon; kaavat ja '
      'kaaviot piirtyvät itsestään.';
  @override
  String get welcomeKindsTitle => 'Muistiinpano voi olla enemmän';
  @override
  String get welcomeKindsBody =>
      'Ostoslista, taulu, pakka muistikortteja, esitys. Vain näkymä '
      'muuttuu: tiedosto on yhä muistiinpano.';
  @override
  String get welcomeWorkTitle => 'Tartu johonkin suureen';
  @override
  String get welcomeWorkBody =>
      'Projekti pitää koossa romaanin, kurssin, opinnäytetyön tai '
      'ohjelmiston. Whiteboardille asettelet muistiinpanoja ja kuvia ja '
      'yhdistät ne nuolilla.';
  @override
  String get welcomeReadTitle => 'Lue ja opiskele';
  @override
  String get welcomeReadBody =>
      'PDF:t, kirjat ja sarjakuvat avautuvat siitä, mihin jäit. '
      'Korostamasi kohta päätyy muistiinpanoon, ja siitä voi tulla '
      'kerrattavia muistikortteja.';
  @override
  String get welcomeDaysTitle => 'Pysy päiviesi tasalla';
  @override
  String get welcomeDaysBody =>
      'Tehtäviä määräaikoineen ja muistutuksineen, muistiinpano päivässä '
      'päiväkirjaan, tapahtumat kalenterissa. Koti kokoaa sen, mitä '
      'tarvitset tänään.';
  @override
  String get welcomeQuestionTitle => 'Oletko kirjoittanut Markdownia ennen?';
  @override
  String get welcomeQuestionNote =>
      'Tämä määrää vain, miten sovellus käynnistyy. Voit kytkeä '
      'minkä tahansa editorin päälle tai pois kohdassa Asetukset → '
      'Editori milloin tahansa.';
  @override
  String get welcomeAnswerNone => 'En koskaan';
  @override
  String get welcomeAnswerNoneHint =>
      'Live-editori, ja Markdown-lähdettä ei tarjota ennen kuin '
      'kytket sen päälle.';
  @override
  String get welcomeAnswerSome => 'Vähän';
  @override
  String get welcomeAnswerSomeHint =>
      'Live-editori avaa muistiinpanot; Markdown-lähde on yhden '
      'kytkimen päässä.';
  @override
  String get welcomeAnswerFluent => 'Koko ajan';
  @override
  String get welcomeAnswerFluentHint =>
      'Markdown-lähde, sellaisena kuin sovellus tulee.';
  @override
  String get welcomeTourOffer => 'Näytä minulle sovellus';
  @override
  String get welcomeTourOfferNote =>
      'Kierros alkaa, kun ensimmäinen kirjastosi on auki, ja '
      'osoittaa oikeisiin säätimiin.';
  @override
  String get welcomeDeckCommand => 'Mitä Niman osaa';
  @override
  String get welcomeTourCommand => 'Tee kierros';
  @override
  String get tourDone => 'Valmis';
  @override
  String get tourOfferTitle => 'Näytänkö sinulle?';
  @override
  String get tourOfferBody =>
      'Muutama askel sovelluksen läpi oikeisiin säätimiin '
      'osoittaen. Voit pysähtyä mihin tahansa askeleeseen ja jatkaa '
      'myöhemmin komentopaletista.';
  @override
  String get tourOfferYes => 'Näytä';
  @override
  String get tourOfferNo => 'Ei nyt';
  @override
  String get tourTreeTitle => 'Kirjastosi';
  @override
  String get tourTreeBody =>
      'Tämä on valitsemasi kansio, kansio kansiolta. Kaikki, mitä '
      'teet tiedostolle Nimanin ulkopuolella, näkyy täällä heti kun '
      'se saapuu.';
  @override
  String get tourCreateTitle => 'Tee muistiinpano';
  @override
  String get tourCreateBody =>
      'Muistiinpanot, listat, äänimuistiinpanot, mallineet, kansiot ja '
      'pikamuistiinpano alkavat kaikki täältä.';
  @override
  String get tourNoteTitle => 'Yksi muistiinpano kerrallaan';
  @override
  String get tourNoteBody =>
      'Muistiinpano ruudulla; avaamasi jäävät välilehtiin sen '
      'yläpuolelle, ja toinen paneeli voi avautua viereen leveässä '
      'ikkunassa.';
  @override
  String get tourModesTitle => 'Kolme tapaa kirjoittaa';
  @override
  String get tourModesBody =>
      'Kirjoita Markdown-lähde, kirjoita se niin kuin se luetaan '
      'tai lue se — tämä kytkin on muistiinpanokohtainen, ja '
      'kirjaston asetus päättää, mikä avautuu.';
  @override
  String get tourToolbarTitle => 'Työkalupalkki';
  @override
  String get tourToolbarBody =>
      'Muotoilu rivillä, jolla olet, ja samat toiminnot oikealla '
      'napsautuksella. Jokainen rakenne, jonka Niman lukee, on '
      'lunttilapussa.';
  @override
  String get tourCheatsheetTitle => 'Jokainen rakenne, viereen kirjoitettuna';
  @override
  String get tourCheatsheetBody =>
      'Tämä on lunttilappu. Jokainen esimerkki voidaan kopioida, ja '
      'Lisää sijoittaa sen avoinna olevaan muistiinpanoon.';
  @override
  String get tourCheatsheetOpen => 'Avaa se';
  @override
  String get tourDockTitle => 'Jäsennys, tunnisteet, historia';
  @override
  String get tourDockBody =>
      'Muistiinpanon jäsennys, sen tunnisteet ja aiemmat versiot, '
      'vieressä. Puhelimessa muistiinpanon valikko avaa samat '
      'kolme.';
  @override
  String get tourLibraryTitle => 'Kirjastovalikko';
  @override
  String get tourLibraryBody =>
      'Kirjastosi nimi on palkin kärjessä. Sen valikko avaa toisen '
      'kirjaston, näyttää synkronoinnin, tuo kansion ja sulkee tämän.';
  @override
  String get tourPlacesBody =>
      'Koti, Muistiinpanot, Tehtävät, Päiväkirja, Kirjat, Opiskelu, '
      'Projektit ja Tilastot, kukin omalla nimellään. Hiiren '
      'kakkospainike avaa paikan valikon: avaa se muistiinpanojesi '
      'viereen tai piilota se palkista.';
  @override
  String get tourBarBody =>
      'Neljä eniten käyttämääsi paikkaa; Asetukset → Navigointi valitsee '
      'ne. Muut ovat kohdassa Lisää.';
  @override
  String get tourColumnTitle => 'Sarake jokaiselle paikalle';
  @override
  String get tourColumnBody =>
      'Muistiinpanojen vieressä jokaisella paikalla on oma sarakkeensa: '
      'Muistiinpanojen puu, Tehtävien näkymät, Päiväkirjan kuukausi, '
      'Kirjojen hyllyt, Opiskelun pakat. Painaminen paikkaa, jossa olet, '
      'näyttää tai piilottaa sen.';
  @override
  String get tourSearchBody =>
      'Muistiinpanot, tehtävät, komennot ja asetukset yhdessä haussa: '
      'kirjoita hypätäksesi johonkin tai suorittaaksesi sen.';
  @override
  String get tourCreatePhoneBody =>
      'Plus avaa Uusi-arkin: muistiinpano, tehtävä, tapahtuma, tämän '
      'päivän päiväkirjamerkintä ja muut. Pitkään painettuna se tekee '
      'sen, mihin paikka on tarkoitettu.';
  @override
  String get tourMoreBody =>
      'Paikat, jotka palkki jättää pois, sitten kirjasto — vaihda, '
      'synkronointi, tuonti, roskakori — ja Asetukset.';
  @override
  String get tourNotePhoneBody =>
      'Näytön muistiinpano. Avaamasi muistiinpanot pysyvät auki: palkin '
      'luku avaa luettelon.';
  @override
  String welcomePageOf(int page, int of) => '$page / $of';

  // Cascading a checklist tick (#326).

  @override
  String get cascadeChecklistTitle => 'Valitse sisäkkäiset ruudut';
  @override
  String get cascadeChecklistSubtitle =>
      'Ruudun valitseminen valitsee myös sen alle sisäkkäiset. '
      'Valinnan poisto jättää ne ennalleen.';
  @override
  String get linkPreviewTitle => 'Linkkien esikatselu';
  @override
  String get linkPreviewSubtitle =>
      'Vie hiiri linkin päälle lukunäkymässä tai pidä Ctrl-näppäintä '
      '(Macilla ⌘) painettuna linkin päällä editorissa nähdäksesi, mihin '
      'muistiinpanoon se osoittaa, pienessä kortissa. Kosketusnäytöllä '
      'paina linkkiä pitkään lukunäkymässä.';
  @override
  String get linkPreviewOpen => 'Avaa';

  // Rebuilding the index file (#368).

  @override
  String get rebuildIndexTitle => 'Rakenna hakemisto uudelleen';

  // What the template checker says in the editor (T-TPL-09).

  @override
  String templateHintDidYouMean(String fix) => 'Tarkoititko $fix?';
  @override
  String get templateHintNoFix =>
      'Korjausta ei tarjota — teksti jää kirjoitetuksi.';
  @override
  String get templateHintFixAction => 'Korjaa';
  @override
  String get templateHintDismissAction => 'Hylkää';
  @override
  String templateProblems(int count) => count == 1
      ? '1 ongelma tässä mallipohjassa'
      : '$count ongelmaa tässä mallipohjassa';
  // The wikilink panel (#475) and the two book forms it offers after `#`.

  @override
  String wikilinkHeadingsIn(String named) => 'Otsikot: $named';
  @override
  String wikilinkBlocksIn(String named) => 'Lohkot: $named';
  @override
  String get wikilinkHeadingsEverywhere => 'Otsikot koko kirjastossa';
  @override
  String get wikilinkBlocksEverywhere => 'Lohkot koko kirjastossa';
  @override
  String wikilinkPlacesIn(String named) => 'Paikat: $named';
  @override
  String get wikilinkThisNote => 'tämä muistiinpano';
  @override
  String wikilinkNoMatchHeading(String query) =>
      'Mikään otsikko ei vastaa hakua “$query”.';
  @override
  String wikilinkNoMatchBlock(String query) =>
      'Mikään lohko ei vastaa hakua “$query”.';
  @override
  String wikilinkNoMatchNote(String query) =>
      'Mikään muistiinpano ei vastaa hakua “$query”.';
  @override
  String wikilinkNoMatchFile(String query) =>
      'Mikään tiedosto ei vastaa hakua ”$query”.';
  @override
  String get wikilinkNoHeading =>
      'tässä muistiinpanossa ei ole sen nimistä otsikkoa';
  @override
  String get wikilinkNoBlock =>
      'tässä muistiinpanossa ei ole lohkoa, jolla on tuo tunniste';
  @override
  String get wikilinkNoHeadingAnywhere =>
      'missään kirjaston muistiinpanossa ei ole tuollaista otsikkoa';
  @override
  String get wikilinkNoBlockAnywhere =>
      'missään kirjaston muistiinpanossa ei ole lohkoa, jolla on tuo tunniste';
  @override
  String get wikilinkNoNote =>
      'kirjastossa ei ole mitään sen nimistä tai aliasnimistä';
  @override
  String wikilinkAlias(String alias) => 'alias $alias';
  @override
  String get wikilinkBookNote =>
      'Sivu valitaan, sitä ei nimetä luettelosta: kirjoita sen numero.';
  @override
  String get wikilinkFooterMove => 'siirrä';
  @override
  String get wikilinkFooterOr => 'tai';
  @override
  String get wikilinkFooterInsert => 'lisää';
  @override
  String get wikilinkFooterClose => 'sulje';
  @override
  String get suggesterPageHint => 'kirjoita numero';
  @override
  String get suggesterChapterHint => 'nimeä tiedosto kirjasta';

  // What the template checker found, as the hint writes it (T-TPL-09).

  @override
  String get templateProblemUnclosedBraces =>
      'avoimet aaltosulut ilman sulkua: mikään ei sulje tätä paikkamerkkiä';
  @override
  String get templateProblemEmptyPlaceholder =>
      'tyhjä paikkamerkki: sulkujen välissä ei ole nimeä';
  @override
  String templateProblemUnknownPlaceholder(String name) =>
      'tuntematon paikkamerkki “$name”';
  @override
  String templateProblemAskNoLabel(String name) =>
      '“$name” ilman tunnistetta: se ei kysy mitään, ja paikkamerkki jää '
      'paikalleen';
  @override
  String templateProblemCounterNoName(String name) =>
      '“$name” ilman nimeä: se ei laske mitään, ja paikkamerkki jää paikalleen';
  @override
  String templateProblemCursorFilters(String name) =>
      '“$name” ei ota suodattimia: kohdistinta ei aseteta, ja paikkamerkki jää '
      'paikalleen';
  @override
  String get templateProblemUnclosedQuote =>
      'sulkematon lainausmerkki päivämäärämuodossa: kaikki sen jälkeen luetaan '
      'tavallisena tekstinä';
  @override
  String templateProblemUnknownDateToken(String token) =>
      'tuntematon päivämäärätunnus “$token”';
  @override
  String get templateProblemEmptyFilter =>
      'tyhjä suodatin: “|” jälkeen ei ole nimeä';
  @override
  String templateProblemDateMove(String filter, String formats) =>
      '“$filter” siirtää päivämäärää: siirron ottavat vastaan vain $formats, '
      'ja '
      'vain ennen mitä tahansa muuta suodatinta';
  @override
  String templateProblemNotADateMove(String filter) =>
      '“$filter” ei ole päivämäärän siirto: siirto on luku ja yksikkö, kuten '
      '“+7d” tai “-1w”';
  @override
  String templateProblemSnapUnit(String filter, String units, String unit) =>
      '“$filter” kiinnittyy yksikköön $units, ei yksikköön “$unit”';
  @override
  String templateProblemPadWidth(String filter, String argument) =>
      '“$filter” tarvitsee luvun leveydelleen, eikä “$argument” ole luku';
  @override
  String templateProblemUnknownFilter(String name) =>
      'tuntematon suodatin “$name”';
  @override
  String get diagramTitle => 'Kaavio';

  @override
  String get fullScreen => 'Koko näyttö';
  @override
  String get commandInsertDiagram => 'Lisää kaavio…';

  @override
  String get toolbarDiagram => 'Kaavio';

  @override
  String diagramAllKinds(int count) => 'Kaikki $count tyyppiä';

  @override
  String get diagramCommonKinds => 'Yleiset tyypit';

  @override
  String diagramOpensBuilder(String kind) => '$kind, avaa rakentimen';

  @override
  String diagramInsertsStarter(String kind) => '$kind, lisää pohjan';

  @override
  String get diagramKindFlowchart => 'Vuokaavio';

  @override
  String get diagramHintFlowchart => 'Vaiheet ja valinnat';

  @override
  String get diagramKindSequence => 'Sekvenssikaavio';

  @override
  String get diagramHintSequence => 'Viestit järjestyksessä';

  @override
  String get diagramKindPie => 'Ympyräkaavio';

  @override
  String get diagramHintPie => 'Osuudet kokonaisuudesta';

  @override
  String get diagramKindGantt => 'Gantt-kaavio';

  @override
  String get diagramHintGantt => 'Tehtävät päivämäärillä';

  @override
  String get diagramKindMindMap => 'Miellekartta';

  @override
  String get diagramHintMindMap => 'Ideat juuren ympärillä';

  @override
  String get diagramKindTimeline => 'Aikajana';

  @override
  String get diagramHintTimeline => 'Tapahtumat järjestyksessä';

  @override
  String get diagramKindClass => 'Luokkakaavio';

  @override
  String get diagramHintClass => 'Tyypit ja suhteet';

  @override
  String get diagramKindState => 'Tilakaavio';

  @override
  String get diagramHintState => 'Tilat ja siirtymät';

  @override
  String get diagramKindEr => 'ER-kaavio';

  @override
  String get diagramHintEr => 'Entiteetit ja suhteet';

  @override
  String get diagramKindC4 => 'C4';

  @override
  String get diagramHintC4 => 'Ihmiset ja järjestelmät';

  @override
  String get diagramKindRequirement => 'Vaatimukset';

  @override
  String get diagramHintRequirement => 'Tarpeet ja niiden täyttö';

  @override
  String get diagramKindJourney => 'Käyttäjäpolku';

  @override
  String get diagramHintJourney => 'Tehtävän kulku';

  @override
  String get diagramKindGitGraph => 'Git-kaavio';

  @override
  String get diagramHintGitGraph => 'Haarat ja commitit';

  @override
  String get diagramKindKanban => 'Kanban';

  @override
  String get diagramHintKanban => 'Kortit sarakkeissa';

  @override
  String get diagramKindQuadrant => 'Kvadrantti';

  @override
  String get diagramHintQuadrant => 'Pisteet kahdella akselilla';

  @override
  String get diagramKindXyChart => 'XY-kaavio';

  @override
  String get diagramHintXyChart => 'Pylväät ja viivat';

  @override
  String get diagramKindSankey => 'Sankey';

  @override
  String get diagramHintSankey => 'Virrat solmujen välillä';

  @override
  String get diagramKindBlock => 'Lohkokaavio';

  @override
  String get diagramHintBlock => 'Lohkot ruudukossa';

  @override
  String get diagramKindPacket => 'Paketti';

  @override
  String get diagramHintPacket => 'Kentät bitteinä';

  @override
  String get diagramKindRadar => 'Tutkakaavio';

  @override
  String get diagramHintRadar => 'Käyrät akseleilla';

  @override
  String get diagramKindTreemap => 'Treemap';

  @override
  String get diagramHintTreemap => 'Puu pinta-aloina';

  @override
  String get diagramKindArchitecture => 'Arkkitehtuuri';

  @override
  String get diagramHintArchitecture => 'Palvelut ja yhteydet';

  @override
  String get commandExpandSelection => 'Laajenna valintaa';

  @override
  String get commandShrinkSelection => 'Supista valintaa';

  @override
  String get commandGoToHeading => 'Siirry otsikkoon';

  @override
  String get commandGoToLine => 'Siirry riville';

  @override
  String get commandNextHeading => 'Seuraava otsikko';

  @override
  String get commandPreviousHeading => 'Edellinen otsikko';

  @override
  String get commandToggleFold => 'Tiivistä tai laajenna';

  @override
  String get commandFoldAll => 'Tiivistä kaikki';

  @override
  String get commandUnfoldAll => 'Laajenna kaikki';

  @override
  String goToLineHint(int line, int lines) =>
      'Rivi $line / $lines. Kirjoita rivin numero tai rivi:sarake.';

  @override
  String get commandInsertTemplate => 'Lisää mallipohja';
  @override
  String get commandInsertColumns => 'Lisää sarakkeet';

  @override
  String get commandInsertEisenhower => 'Lisää Eisenhower-matriisi';

  @override
  String get eisenhowerMatrix => 'Eisenhower-matriisi';

  @override
  String get commandInsertMindMap => 'Lisää miellekartta';

  @override
  String get commandConvertListToMindMap => 'Muunna luettelo miellekartaksi';
  @override
  String get commandMoveLineUp => 'Siirrä rivi ylös';
  @override
  String get commandMoveLineDown => 'Siirrä rivi alas';
  @override
  String get commandDuplicateLineUp => 'Kopioi rivi ylös';
  @override
  String get commandDuplicateLineDown => 'Kopioi rivi alas';
  @override
  String get commandDeleteLine => 'Poista rivi';
  @override
  String get commandInsertLineBelow => 'Lisää rivi alle';
  @override
  String get commandInsertLineAbove => 'Lisää rivi ylle';
  @override
  String get commandSelectLine => 'Valitse rivi';

  @override
  String get commandFormatTable => 'Muotoile taulukko';
  @override
  String get commandGoToMatchingBracket => 'Siirry vastaavaan sulkuun';
  @override
  String get commandToggleComment => 'Vaihda kommentti';
  @override
  String get commandJoinLines => 'Yhdistä rivit';
  @override
  String get commandUpperCase => 'Muunna isoiksi kirjaimiksi';
  @override
  String get commandLowerCase => 'Muunna pieniksi kirjaimiksi';
  @override
  String get commandTitleCase => 'Muunna otsikkomuotoon';
  @override
  String get commandSortLinesAscending => 'Lajittele rivit nousevasti';
  @override
  String get commandSortLinesDescending => 'Lajittele rivit laskevasti';
  @override
  String get toolMindMapSubtitle =>
      'Korvaa kohdistimen luettelon miellekartalla';

  @override
  String get toolMindMapNeedsList => 'Kohdistin ei ole luettelossa';

  @override
  String get toolEisenhowerSubtitle =>
      'Ruudukko kiireellisistä ja tärkeistä tehtävistä';

  @override
  String get eisenhowerUrgent => 'Kiireellinen';

  @override
  String get eisenhowerNotUrgent => 'Ei kiireellinen';

  @override
  String get eisenhowerImportant => 'Tärkeä';

  @override
  String get eisenhowerNotImportant => 'Ei tärkeä';

  @override
  String get toolNeedsEditor => 'Muistiinpano ei ole auki editorissa';

  @override
  String ocrEngineName(String version) => 'Tesseract $version';

  @override
  String get settingsSectionTextRecognition => 'Tekstintunnistus';

  @override
  String get ocrIntro =>
      'Lukee skannattujen PDF-tiedostojen ja kuvien tekstin niiden '
      'viereen tulevaan muistiinpanoon. Kaikki tapahtuu tällä '
      'laitteella: moottori ja jokainen kieli ladataan kerran, kun '
      'niitä ensimmäisen kerran tarvitaan.';

  @override
  String get ocrEngineTitle => 'Moottori';

  @override
  String get ocrEngineSystem => 'Järjestelmän kirjasto';

  @override
  String get ocrEngineBundled => 'Sisältyy sovellukseen';

  @override
  String get ocrEngineUnavailable => 'Tälle laitteelle ei ole moottoria';

  @override
  String get ocrEngineDeleteTitle => 'Poistetaanko moottori?';

  @override
  String get ocrQualityTitle => 'Laatu';

  @override
  String get ocrQualityFast => 'Nopea';

  @override
  String get ocrQualityBest => 'Paras';

  @override
  String get ocrQualityHint =>
      'Nopea: 1–4 Mt kieltä kohden, ripeä millä tahansa laitteella. '
      'Paras: 10–15 Mt kieltä kohden, parempi vaikeissa '
      'skannauksissa, kahdesta kolmeen kertaa hitaampi. Kullakin '
      'laadulla on omat kielensä.';

  @override
  String get ocrLanguageTitle => 'Oletuskieli';

  @override
  String get ocrAlsoTitle => 'Toinen kieli';

  @override
  String get ocrAlsoSubtitle => 'Sivuille, joilla on kahta kieltä sekaisin';

  @override
  String get ocrAlsoNone => 'Ei mitään';

  @override
  String ocrOnDevice(String size) => 'Tällä laitteella · $size';

  @override
  String get ocrOtherLanguages => 'Muut kielet';

  @override
  String ocrSearchLanguages(int count) => 'Hae $count kielestä';

  @override
  String get ocrLanguageDefault => 'Oletus';

  @override
  String ocrLanguageDeleteTitle(String language) => 'Poistetaanko $language?';

  @override
  String ocrDeleteBody(String size) =>
      'Tämä vapauttaa $size. Tiedosto ladataan uudelleen, kun '
      'tekstintunnistus tarvitsee sitä.';

  @override
  String get ocrRecognizeAction => 'Tunnista teksti';

  @override
  String get ocrPagesTitle => 'Sivut';

  @override
  String ocrPagesAll(int count) => 'Kaikki $count';

  @override
  String ocrPagesThis(int page) => 'Tämä sivu ($page)';

  @override
  String get ocrPagesFrom => 'Alkaen';

  @override
  String get ocrPagesTo => 'asti';

  @override
  String get ocrSavedAs => 'Tallennetaan nimellä';

  @override
  String get ocrSavedAsHint =>
      'Muistiinpano tiedoston vieressä, yksi osio sivua kohden. '
      'Haku löytää sen kuten minkä tahansa muistiinpanon.';

  @override
  String get ocrPdfHasText =>
      'Tässä PDF:ssä on jo tekstiä: sitä ei ehkä tarvitse tunnistaa.';

  @override
  String ocrNeedsDownload(String size) => 'Ensin $size latausta';

  @override
  String get ocrNeedsDownloadHint =>
      'Vain kerran: sen jälkeen toimii ilman verkkoa.';

  @override
  String get ocrDownloadAndRecognize => 'Lataa ja tunnista';

  @override
  String ocrRecognizing(int page, int total) =>
      'Tunnistetaan sivua $page/$total';

  @override
  String get ocrPreparing => 'Ladataan, mitä tekstintunnistus tarvitsee…';

  @override
  String ocrRecognized(int words) => 'Teksti tunnistettu · $words sanaa';

  @override
  String get ocrOpenText => 'Avaa teksti';

  @override
  String get ocrFailed => 'Tekstintunnistus epäonnistui';

  @override
  String get commandNeedOcrFile => 'Vaatii PDF:n tai kuvan näytölle';

  @override
  String get ocrTextTitle => 'Teksti';

  @override
  String get ocrScanTitle => 'Skannaus';

  @override
  String get ocrOpenAsNote => 'Avaa muistiinpanona';

  @override
  String get ocrShowText => 'Näytä teksti';

  @override
  String get ocrHideText => 'Piilota teksti';

  @override
  String get ocrCopyText => 'Kopioi';
  @override
  String get ocrAreaTitle => 'Tunnistettu teksti';
  @override
  String get ocrAreaAction => 'Alueen teksti';
  @override
  String get ocrAreaNothing => 'Tekstiä ei löytynyt.';

  @override
  String ocrLostPlaces(int page, int lines) =>
      's. $page: $lines riviä menetti paikkansa skannauksessa. '
      'Merkinnät liittyvät siellä koko sivuun.';

  @override
  String ocrRecognizeAgain(int page) => 'Tunnista s. $page uudelleen';

  @override
  String get captureWebPage => 'Tallenna verkkosivu';

  @override
  String get capturePageField => 'Sivu';

  @override
  String get captureFromClipboard => 'Otettu leikepöydältä.';

  @override
  String get captureInvalidUrl => 'Verkko-osoite alkaa http:// tai https://.';

  @override
  String get captureRead => 'Lue';

  @override
  String get captureDownloading => 'Ladataan…';

  @override
  String captureDownloaded(String size) => 'Ladattu · $size';

  @override
  String captureFewWords(int words) => 'Löytyi vain $words sanaa';

  @override
  String get captureRunningBrowser => 'Sivua ajetaan selaimessa…';

  @override
  String get captureBrowserPrivacy =>
      'Selain toimii piilossa omalla profiilillaan, joka poistetaan '
      'jälkeenpäin: selaimeesi ja sen kirjautumisiin ei kosketa.';

  @override
  String get captureReadInBrowser =>
      'Luettu sen jälkeen, kun sivu ajettiin selaimessa';

  @override
  String get captureNoArticle =>
      'Artikkelia ei löytynyt: muistiinpanoon jäävät otsikko, kuvaus ja '
      'linkki.';

  @override
  String get captureTitleField => 'Otsikko';

  @override
  String get captureFolderField => 'Kansio';

  @override
  String get captureAddTag => 'Lisää tunniste';

  @override
  String get capturePreview => 'Esikatselu';

  @override
  String captureWordsMinutes(int words, int minutes) =>
      '$words sanaa · $minutes min';

  @override
  String captureDownloadPictures(int count, String folder) =>
      'Lataa $count kuvaa kansioon $folder/';

  @override
  String get captureRemoved => 'Poistettu';

  @override
  String captureRemovedCode(int scripts, int styles) =>
      '$scripts skriptiä ja $styles tyyliä';

  @override
  String get captureRemovedMenu => 'Navigointivalikko';

  @override
  String get captureRemovedBanner => 'Evästebanneri';

  @override
  String captureRemovedAround(int words) => 'Muu sivu · $words sanaa';

  @override
  String get captureSaveNote => 'Tallenna muistiinpano';

  @override
  String get captureSaving => 'Tallennetaan…';

  @override
  String captureUnreadableNotice(String url) =>
      'Niman ei voinut lukea tätä sivua: se näyttää tekstinsä vasta '
      'kirjautumisen tai sellaisen skriptin jälkeen, jota ei voitu ajaa. '
      '[Avaa linkki](<$url>) lukeaksesi sen.';

  @override
  String get captureFailScheme => 'Vain http- ja https-sivuja voi tallentaa.';

  @override
  String get captureFailRedirects => 'Sivu ohjaa eteenpäin liian monta kertaa.';

  @override
  String get captureFailTimeout => 'Sivu ei vastannut ajoissa.';

  @override
  String get captureFailTooLarge => 'Sivu on suurempi kuin 10 Mt.';

  @override
  String get captureFailNotHtml =>
      'Tämä ei ole verkkosivu: tiedosto, PDF tai kuva.';

  @override
  String captureFailStatus(String code) => 'Sivusto vastasi virheellä ($code).';

  @override
  String get captureFailNetwork => 'Sivulle ei päästy: tarkista yhteys.';

  @override
  String get captureDropHint => 'Pudota tallentaaksesi tämän sivun';

  @override
  String get captureDropDetail => 'Tallennusikkuna avautuu sen kanssa.';

  @override
  String get captureSaveToNiman => 'Tallenna Nimaniin';

  @override
  String get captureBackgroundHint =>
      'Palaat selaimeen; ilmoitus kertoo, kun muistiinpano on valmis.';

  @override
  String get captureAppendToNote => 'Lisää muistiinpanoon';

  @override
  String get captureAppend => 'Lisää';

  @override
  String captureReadingHost(String host) => 'Luetaan sivua $host…';

  @override
  String captureSavedTitle(String title) => 'Tallennettu: $title';

  @override
  String captureSavedBody(String folder, int words, int images) =>
      '$folder · $words sanaa · $images kuvaa';

  @override
  String get captureSavedUnreadable => 'Tallennettu ilman artikkelia';

  @override
  String captureUnreadableBody(String host) =>
      'Sivua $host ei voitu lukea: otsikko, kuvaus ja linkki säilytettiin';

  @override
  String captureQuoteAdded(String note) =>
      'Lainaus lisätty muistiinpanoon $note';

  @override
  String captureQuoteFrom(String title) => 'lähteestä $title';

  @override
  String captureFailedTitle(String host) => 'Sivua $host ei voitu tallentaa';

  @override
  String get captureShowFolder => 'Näytä kansio';

  @override
  String get captureOpen => 'Avaa';

  @override
  String get captureQuote => 'Lainaus';

  @override
  String captureNewNoteIn(String folder) =>
      'Uusi muistiinpano kansioon $folder';

  @override
  String captureDownloadPicturesTo(String folder) =>
      'Lataa kuvat kansioon $folder/';

  @override
  String get highlightAction => 'Korosta';

  @override
  String get highlightMark => 'Korostus';
  @override
  String get gatherHighlightsAction => 'Kokoa korostukset';
  @override
  String get gatherHighlightsEmpty =>
      'Mitään ei ole vielä korostettu tai kommentoitu.';
  @override
  String get gatherHighlightsKeep => 'Säilytä merkintämuistiinpanossa';
  @override
  String get gatherHighlightsKept => 'Tallennettu merkintämuistiinpanoon.';
  @override
  String get gatherHighlightsHeading => 'Korostukset';

  @override
  String get highlightRemove => 'Poista korostus';

  @override
  String get highlightFailed => 'Korostusta ei voitu tallentaa';

  @override
  String get highlightYellow => 'Keltainen';

  @override
  String get highlightGreen => 'Vihreä';

  @override
  String get highlightBlue => 'Sininen';

  @override
  String get highlightPink => 'Vaaleanpunainen';

  @override
  String get selectionListen => 'Kuuntele';

  @override
  String get highlightInYellow => 'Korosta keltaisella';

  @override
  String get highlightInGreen => 'Korosta vihreällä';

  @override
  String get highlightInBlue => 'Korosta sinisellä';

  @override
  String get highlightInPink => 'Korosta vaaleanpunaisella';

  @override
  String get otherApps => 'Muut sovellukset';

  @override
  String otherAppsCount(int count) => count == 1
      ? 'Kääntäjät, avustajat, haku: 1 sovellus'
      : 'Kääntäjät, avustajat, haku: $count sovellusta';

  @override
  String get otherAppsPinned => 'Kiinnitetyt';

  @override
  String get otherAppsAll => 'Kaikki';

  @override
  String get otherAppsPinHint =>
      'Nasta tuo sovelluksen ensimmäiselle arkille, kohdan ”Muut sovellukset” '
      'yläpuolelle.';

  @override
  String otherAppsFailed(String app) => '$app ei voinut vastaanottaa tekstiä';

  @override
  String get otherAppsBack => 'Takaisin: Lisää';

  @override
  String get highlightCopy => 'Kopioi';

  @override
  String get pasteAsMarkdown => 'Liitä Markdownina';

  @override
  String get pastedAsTable => 'Liitetty taulukkona';

  @override
  String get pastedAsLink => 'Liitetty linkkinä';

  @override
  String get pasteAsText => 'Liitä tekstinä';

  @override
  String attachFailed(String name) => 'Tiedostoa $name ei voitu liittää';

  @override
  String get pastedAsMarkdown => 'Liitetty Markdownina';

  @override
  String pastedAsMarkdownWithLink(String host) =>
      'Liitetty Markdownina · linkki sivulle $host';

  @override
  String get settingsAreaNavigation => 'Navigointi';

  @override
  String get navigationIntro =>
      'Vedä paikka sinne, minne haluat sen; piilotettu löytyy yhä '
      'komentopaletista. Tietokoneella vasen sarake näyttää kaikki paitsi '
      'piilotetut tässä järjestyksessä.';

  @override
  String get navigationScopeLibrary => 'Tämä kirjasto';

  @override
  String get navigationScopeDevice => 'Vain tällä laitteella';

  @override
  String get tabMore => 'Lisää';
  @override
  String get navigationPhoneBar => 'Puhelimen palkki';
  @override
  String get navigationSectionBar => 'Palkissa';
  @override
  String get navigationSectionMore => 'Kohdassa Lisää';
  @override
  String get navigationSectionHidden => 'Piilotetut';
  @override
  String get navigationNothingHidden => 'Mitään ei ole piilotettu';
  @override
  String get navigationMoveToBar => 'Siirrä palkkiin';
  @override
  String get navigationMoveUnderMore => 'Siirrä kohtaan Lisää';
  @override
  String get navigationBarFull =>
      'Palkkiin mahtuu neljä paikkaa: ota ensin yksi pois';
  @override
  String get navigationLastInBar => 'Yksi paikka jää aina palkkiin';
  @override
  String navigationNotInBar(String place) => '$place ei voi olla palkissa';
  @override
  String backToPlace(String place) => 'takaisin: $place';
  @override
  String get morePlaces => 'Paikat';
  @override
  String get moreImportConvert => 'Tuo ja muunna';
  @override
  String moreSyncConflicts(int count) =>
      count == 1 ? '1 ristiriita' : '$count ristiriitaa';
  @override
  String get navigationAlwaysShown => 'Aina näkyvissä';
  @override
  String get featuresTitle => 'Ominaisuudet';
  @override
  String get featureOffInFeatures => 'Pois käytöstä kohdassa Ominaisuudet';
  @override
  String get featureOffInLibrary => 'Pois käytöstä tässä kirjastossa';
  @override
  String featureOffInLibraryNamed(String feature) =>
      '$feature on pois käytöstä tässä kirjastossa';
  @override
  String get featureNameSearch => 'Haku';
  @override
  String get featureNameQuickNote => 'Pikamuistiinpano';
  @override
  String get featureNameTemplates => 'Mallipohjat';
  @override
  String get featureNameCapture => 'Verkkosivujen tallennus';
  @override
  String get featureNameTodo => 'Tehtävät ja muistutukset';
  @override
  String get featureNameJournal => 'Päiväkirja';
  @override
  String get featureNameCalendar => 'Kalenteri';
  @override
  String get featureNameLists => 'Listat';
  @override
  String get featureNameShopping => 'Ostoslistat';
  @override
  String get featureNameAudio => 'Äänimuistiinpanot';
  @override
  String get featureNameTranscription => 'Litterointi';
  @override
  String get featureNameSlides => 'Esitykset';
  @override
  String get featureNameFlashcards => 'Muistikortit ja opiskelu';
  @override
  String get featureNameReaders => 'PDF-, EPUB- ja sarjakuvalukimet';
  @override
  String get featureNameAnnotations => 'Merkinnät';
  @override
  String get featureNameOcr => 'Tekstintunnistus';
  @override
  String get featureNameHome => 'Koti';
  @override
  String get featureNameWidgets => 'Aloitusnäytön widgetit';
  @override
  String get featuresDescription =>
      'Mitä tämä kirjasto käyttää. Pois kytkeminen ei poista mitään '
      'tiedostoistasi.';
  @override
  String get featuresPresetLabel => 'Esiasetus';
  @override
  String get featurePresetEverything => 'Kaikki';
  @override
  String get featurePresetWriting => 'Kirjoittaminen';
  @override
  String get featurePresetNotesOnly => 'Vain muistiinpanot';
  @override
  String get featurePresetTasks => 'Tehtävät ja päiväkirja';
  @override
  String get featurePresetCustom => 'Mukautettu';
  @override
  String get featurePresetEverythingHint => 'koko sovellus';
  @override
  String get featurePresetWritingHint => 'muistiinpanot, haku, mallit, lukimet';
  @override
  String get featurePresetNotesOnlyHint => 'muistiinpanot, haku, linkit';
  @override
  String get featurePresetTasksHint => 'tehtävät, päiväkirja, kalenteri, Koti';
  @override
  String get featuresSectionFinding => 'Etsiminen ja kirjoittaminen';
  @override
  String get featuresSectionPlanning => 'Suunnittelu';
  @override
  String get featuresSectionKinds => 'Muistiinpanotyypit';
  @override
  String get featuresSectionReading => 'Lukeminen';
  @override
  String get featuresSectionAround => 'Sovelluksen ympärillä';
  @override
  String featureNeeds(String feature) => 'Vaatii: $feature';
  @override
  String get featureAboutSearch => 'Etsii sanoja kaikista muistiinpanoista';
  @override
  String get featureAboutQuickNote =>
      'Yksi muistiinpano aina käden ulottuvilla';
  @override
  String get featureAboutTemplates =>
      'Uudet muistiinpanot valmiiksi täytettyinä';
  @override
  String get featureAboutCapture =>
      'Tallentaa verkkosivuja ja lainauksia muistiinpanoiksi';
  @override
  String get featureAboutTodo =>
      'Tehtävät asiat tiedostossa todo.txt, muistutuksineen';
  @override
  String get featureAboutJournal => 'Yksi muistiinpano päivässä';
  @override
  String get featureAboutCalendar =>
      'Tapahtumat tiedostossa calendar.txt, muistutuksineen';
  @override
  String get featureAboutLists =>
      'Muistiinpanoja, joiden kohdat voi merkitä tehdyiksi';
  @override
  String get featureAboutShopping => 'Mitä ostaa ja kuinka paljon';
  @override
  String get featureAboutAudio => 'Äänitallenteet muistiinpanon sisällä';
  @override
  String get featureAboutTranscription => 'Muuttaa äänitallenteet tekstiksi';
  @override
  String get featureAboutSlides => 'Muistiinpanot esityksenä';
  @override
  String get featureAboutFlashcards =>
      'Kysymys- ja vastauskortteja ulkoa opetteluun';
  @override
  String get featureAboutKanban =>
      'Kortteja, jotka siirtyvät sarakkeesta toiseen työn edetessä';
  @override
  String get featureAboutReaders =>
      'Avaa PDF:t, kirjat ja sarjakuvat Nimanissa';
  @override
  String get featureAboutAnnotations => 'Korostuksia ja kommentteja lukemaasi';
  @override
  String get featureAboutCatalogs =>
      'Etsii ja lataa kirjoja verkkoluetteloista';
  @override
  String get featureAboutOcr => 'Lukee kuvien ja skannausten tekstin';
  @override
  String get featureAboutHome => 'Aloitussivu, jonka ruudut valitset itse';
  @override
  String get featureAboutWidgets =>
      'Tehtäväsi ja muistiinpanosi puhelimen aloitusnäytöllä';
  @override
  String get featureOffSearch => 'Pois: ei hakunäkymää eikä hakukomentoja';
  @override
  String get featureOffQuickNote => 'Pois: jaettu teksti menee kohtaan Tuo';
  @override
  String get featureOffTemplates =>
      'Pois: uudet muistiinpanot ja päiväkirjamerkinnät alkavat '
      'oletussisällöllä';
  @override
  String get featureOffCapture =>
      'Pois: ei sivujen tallennusta; linkit pysyvät tavallisina linkkeinä';
  @override
  String get featureOffTodo =>
      'Pois: todo.txt pysyy tavallisena tiedostona; ei muistutuksia';
  @override
  String get featureOffJournal =>
      'Pois: merkinnät pysyvät tavallisina muistiinpanoina';
  @override
  String get featureOffCalendar =>
      'Pois: calendar.txt pysyy tavallisena tiedostona; ei '
      'tapahtumamuistutuksia';
  @override
  String get featureOffKind => 'Pois: ne avautuvat tavallisina muistiinpanoina';
  @override
  String get featureOffTranscription =>
      'Pois: ei litterointitoimintoa; äänimuistiinpanoja voi edelleen '
      'tallentaa ja toistaa';
  @override
  String get featureOffReaders =>
      'Pois: ne avautuvat järjestelmän sovelluksessa';
  @override
  String get featureOffAnnotations =>
      'Pois: ei korostuksia eikä merkkejä; jo tehdyt muistiinpanot säilyvät';
  @override
  String get featureOffOcr => 'Pois: ei skannausta; jo luettu teksti säilyy';
  @override
  String get featureOffHome => 'Pois: ei Koti-näkymää eikä ruutuja';
  @override
  String get featureOffWidgets =>
      'Pois: widgetit näyttävät, että tämä on pois päältä';
  @override
  String get featuresIntroTitle => 'Valitse, mitä tämä kirjasto käyttää';
  @override
  String get featuresIntroBody =>
      'Niman antaa nyt valita, mitä tämä kirjasto käyttää. Kaikki on päällä; '
      'sammuta se, mitä et tarvitse. Voit muuttaa tätä myöhemmin kohdassa '
      'Asetukset → Ominaisuudet.';
  @override
  String get featuresIntroDone => 'Valmis';
  @override
  String get featuresCreatedTitle => 'Mihin tätä kirjastoa käytetään?';
  @override
  String get featuresCreatedBody =>
      'Valitse aloitus. Se asettaa vain alla olevat kytkimet; voit vaihtaa '
      'mitä tahansa niistä, nyt tai myöhemmin kohdassa Asetukset → '
      'Ominaisuudet.';
  @override
  String get featuresShowIntroTitle => 'Näytä tämä esittely uudelleen';
  @override
  String get featuresShowIntroBody =>
      'Kortti, joka selittää tämän näkymän. Se ei muuta yhtään kytkintä.';
  @override
  String get featuresShowIntroAction => 'Näytä';
  @override
  String featuresRemindersCancelled(int count) =>
      count == 1 ? '1 muistutus peruttu' : '$count muistutusta peruttu';
  @override
  String get navigationStart => 'Avautuu kohtaan';
  @override
  String navigationStartHidden(String hidden, String start) =>
      '$hidden on piilotettu: sovellus avautuu kohtaan $start.';

  @override
  String get newSlidesTitle => 'Uusi esitys';

  @override
  String get newSlidesDefault => 'Oma esitys';

  @override
  String get showSlidesTooltip => 'Näytä diat';

  @override
  String get slidesPresent => 'Esitä';

  @override
  String get slidesPresenterView => 'Esittäjän näkymä';

  @override
  String get slidesMarkdownPreview => 'Markdown-esikatselu';

  @override
  String get slidesExportPdf => 'Vie diat PDF:nä';

  @override
  String get slidesSpeakerNotes => 'Puhujan muistiinpanot';

  @override
  String get slidesOverview => 'Yleiskatsaus';

  @override
  String get slidesNotes => 'Muistiinpanot';

  @override
  String get slidesExit => 'Lopeta';

  @override
  String get slidesPrevious => 'Edellinen';

  @override
  String get slidesNext => 'Seuraava';

  @override
  String get slidesNow => 'Nyt';

  @override
  String get slidesElapsed => 'Kulunut';

  @override
  String get slidesSlideOnly => 'Vain dia';

  @override
  String get slidesPause => 'Tauko';

  @override
  String get slidesRestart => 'Aloita alusta';

  @override
  String get slidesSwipeToExit => 'Pyyhkäise alas lopettaaksesi';

  @override
  String get slidesMarkdown => 'Markdown';

  @override
  String get commandNeedSlidesNote => 'Vaatii avoimen esityksen';

  @override
  String get slidesTemplateSecond => 'Toinen dia';

  @override
  String get slidesTemplatePoint => 'Kohta';

  @override
  String get slidesTemplateNote => 'mitä tässä sanotaan — vain sinä näet sen.';

  @override
  String get tabHome => 'Koti';

  @override
  String get homeTileActions => 'Toiminnot';

  @override
  String get homeTileJournalToday => 'Päivän päiväkirja';

  @override
  String get homeTileTasksDue => 'Erääntyvät tehtävät';

  @override
  String get homeTileRecent => 'Viimeksi muokatut';
  @override
  String get homeTileContinueReading => 'Jatka lukemista';

  @override
  String get homeTilePinned => 'Kiinnitetyt';

  @override
  String get homeTileJournalCalendar => 'Päiväkirjan kalenteri';

  @override
  String get homeTileTopTags => 'Suosituimmat tunnisteet';

  @override
  String get homeTileRandomNote => 'Satunnainen muistiinpano';

  @override
  String get homeTileSearch => 'Tallennettu haku';

  @override
  String get homeJournalEmpty => 'Tänään ei ole vielä kirjoitettu mitään.';

  @override
  String get homeJournalWrite => 'Kirjoita päivän merkintä';

  @override
  String get homeTasksEmpty => 'Ei avoimia tehtäviä.';
  @override
  String get homeTileEventsToday => 'Tämän päivän tapahtumat';
  @override
  String get homeEventsEmpty => 'Ei tapahtumia tänään';

  @override
  String get homeNotesEmpty => 'Ei vielä muistiinpanoja.';
  @override
  String get homeReadingEmpty =>
      'Yhtään kirjaa, sarjakuvaa tai PDF:ää ei ole vielä aloitettu.';

  @override
  String get homePinnedEmpty => 'Kiinnitä muistiinpano, niin se näkyy tässä.';

  @override
  String get homeTagsEmpty => 'Ei vielä tunnisteita.';

  @override
  String get homeSearchEmpty => 'Ei osumia.';

  @override
  String get homeSearchNoQuery => 'Ei vielä hakua.';

  @override
  String get homeRandomAnother => 'Toinen';

  @override
  String get homeEdit => 'Muokkaa kotia';

  @override
  String get homeEditDone => 'Valmis';

  @override
  String get homeReset => 'Palauta';

  @override
  String get homeResetTitle => 'Palautetaanko koti?';

  @override
  String get homeResetBody => 'Kaikki ruudut palaavat oletuskotiin.';

  @override
  String get homeUseLibraryTitle => 'Käytetäänkö kirjaston kotia?';

  @override
  String get homeUseLibraryBody =>
      'Tämän laitteen oma koti hylätään, ja kirjaston koti näkyy taas tässä.';

  @override
  String get homeUseLibraryConfirm => 'Hylkää';

  @override
  String get homeAddTiles => 'Lisää ruutuja';

  @override
  String get homeHiddenTiles => 'Piilotetut';

  @override
  String get homeTileOnHome => 'Kodissa';

  @override
  String get homeTileHide => 'Piilota';

  @override
  String get homeTileShow => 'Näytä';

  @override
  String get homeTileMove => 'Siirrä ja muuta kokoa';

  @override
  String get homeMoveLeft => 'Siirrä vasemmalle';

  @override
  String get homeMoveRight => 'Siirrä oikealle';

  @override
  String get homeMoveUp => 'Siirrä ylös';

  @override
  String get homeMoveDown => 'Siirrä alas';

  @override
  String get homeWider => 'Leveämpi';

  @override
  String get homeNarrower => 'Kapeampi';

  @override
  String get homeTaller => 'Korkeampi';

  @override
  String get homeShorter => 'Matalampi';

  @override
  String get homeTileSettings => 'Ruudun asetukset';

  @override
  String get homeSearchName => 'Nimi';

  @override
  String get homeSearchQuery => 'Haku';

  @override
  String get homeSearchQueryHint => 'Sanoja tai avain = arvo';

  @override
  String get homeGridHint =>
      'Siirrä ruutua vetämällä, muuta kokoa vetämällä sen kulmasta.';

  @override
  String get homeColumnHint =>
      'Siirrä ruutua pitämällä sitä painettuna ja vetämällä. Muuta kokoa '
      'vetämällä kulmasta.';

  @override
  String get homeActionAdd => 'Lisää toiminto';

  @override
  String get homeActionAsk => 'Kysy';

  @override
  String get homeActionAskHint => 'Kysytään, kun painiketta painetaan';

  @override
  String get homeActionCaptureFolder => 'Tallennusten kansio';

  @override
  String get homeActionDefaultFolder => 'Mihin uudet muistiinpanot menevät';

  @override
  String get homeActionContext => 'Konteksti';

  @override
  String get homeActionEdit => 'Muokkaa toimintoa';

  @override
  String get homeActionFieldAdd => 'Lisää kenttä';

  @override
  String get homeActionFieldKey => 'Frontmatter-avain';

  @override
  String get homeActionFields => 'Kentät';

  @override
  String get homeActionFixed => 'Kiinteä';

  @override
  String get homeActionFixedHint => 'Tekstiä tai {{date}}';

  @override
  String get homeActionFolder => 'Kansio';

  @override
  String get homeActionIcon => 'Kuvake';

  @override
  String get homeActionKind => 'Tekee';

  @override
  String get homeActionKindOpenNote => 'Avaa muistiinpano';

  @override
  String get homeActionLabel => 'Nimike';

  @override
  String get homeActionNoNote => 'Muistiinpanoa ei ole valittu';

  @override
  String get homeActionNote => 'Muistiinpano';

  @override
  String get homeActionNoTemplate => 'Ei mitään: tyhjä muistiinpano';

  @override
  String get homeActionNoteName => 'Nimi';

  @override
  String get homeActionOpenAfter => 'Avaa luomisen jälkeen';

  @override
  String get homeActionProject => 'Projekti';

  @override
  String get homeActionTemplate => 'Pohja';

  @override
  String homeActionMissing(String path) => '$path ei ole enää kirjastossa';

  @override
  String get flashcardsName => 'Muistikortit';
  @override
  String get newFlashcardsTitle => 'Uudet muistikortit';
  @override
  String get newFlashcardsDefault => 'Omat muistikorttini';
  @override
  String get showFlashcardsTooltip => 'Näytä muistikortit';
  @override
  String get flashcardsNoCategory => 'Ei luokkaa';
  @override
  String flashcardsDueCount(int count) => '$count kertaamatta';
  @override
  String flashcardsNewCount(int count) => '$count uutta';
  @override
  String flashcardsCardCount(int count) =>
      count == 1 ? '1 kortti' : '$count korttia';
  @override
  String flashcardsStudyCount(int count) => 'Opiskele $count';
  @override
  String flashcardsStudyCards(int count) =>
      count == 1 ? 'Opiskele 1 kortti' : 'Opiskele $count korttia';
  @override
  String get flashcardsStudyDeck => 'Opiskele tämä pakka';
  @override
  String get flashcardsAddCard => 'Lisää kortti';
  @override
  String get flashcardsQuestion => 'Kysymys';
  @override
  String get flashcardsAnswer => 'Vastaus';
  @override
  String get flashcardsNextColumn => 'Seuraava';
  @override
  String get flashcardsDue => 'Erääntynyt';
  @override
  String get flashcardsNew => 'Uusi';
  @override
  String flashcardsInDays(int count) =>
      count == 1 ? '1 päivän päästä' : '$count päivän päästä';
  @override
  String flashcardsInMonths(int count) =>
      count == 1 ? '1 kuukauden päästä' : '$count kuukauden päästä';
  @override
  String flashcardsInYears(int count) =>
      count == 1 ? '1 vuoden päästä' : '$count vuoden päästä';
  @override
  String get flashcardsRepeated => 'Toistuu';
  @override
  String get flashcardsRepeatedTip =>
      'Tämä kysymys esiintyy pakassa useammin kuin kerran';
  @override
  String get flashcardsEmpty => 'Ei vielä kortteja';
  @override
  String get flashcardsEditCard => 'Muokkaa korttia';
  @override
  String get highlightCardsAction => 'Tee kortti';
  @override
  String get highlightCardsCommand => 'Tee kortit tämän kirjan korostuksista…';
  @override
  String get highlightCardsTitle => 'Kortit korostuksista';
  @override
  String get highlightCardsCategory => 'Pakan luokka';
  @override
  String get highlightCardsExisting => 'Olemassa oleva pakka…';
  @override
  String highlightCardsDone(int made, int already, String deck) =>
      'Tehtyjä kortteja: $made · jo olemassa: $already · $deck';
  @override
  String get highlightCardsNotDeck => 'Tämä muistiinpano ei ole korttipakka';
  @override
  String get highlightCardsNone => 'Ei korostuksia, joista tehdä kortteja';
  @override
  String get flashcardsSuspend => 'Keskeytä kortti';
  @override
  String get flashcardsResume => 'Jatka korttia';
  @override
  String get flashcardsBury => 'Siirrä huomiseen';
  @override
  String get flashcardsSuspended => 'Keskeytetty';
  @override
  String get flashcardsBuried => 'Siirretty';
  @override
  String get flashcardsLeech => 'Vaikea';
  @override
  String get flashcardsSentence => 'Lause';
  @override
  String get flashcardsEditNote =>
      'Kertauksen eteneminen säilyy, kunhan kysymys pysyy samana. Niman '
      'kirjoittaa tämän kortin uudelleen muistiinpanoon.';
  @override
  String flashcardsKindRows(int count) =>
      count == 1 ? '1 taulukkorivi' : '$count taulukkoriviä';
  @override
  String flashcardsKindLines(int count) =>
      count == 1 ? '1 ::-rivi' : '$count ::-riviä';
  @override
  String flashcardsKindClozes(int count) =>
      count == 1 ? '1 aukkoteksti' : '$count aukkotekstiä';
  @override
  String get flashcardsEditMarkdown => 'Muokkaa Markdownina';
  @override
  String get flashcardsColumnsTitle => 'Kysymys- ja vastaussarakkeet';
  @override
  String get flashcardsQuestionColumn => 'Kysymyssarake';
  @override
  String get flashcardsAnswerColumn => 'Vastaussarake';
  @override
  String get flashcardsColumnsNone =>
      'Missään tämän muistiinpanon taulukossa ei ole yli kahta '
      'saraketta.';
  @override
  String get flashcardsResetAction => 'Nollaa tämän pakan kertaus';
  @override
  String get flashcardsResetTitle => 'Nollataanko kertaus?';
  @override
  String get flashcardsResetBody =>
      'Jokainen pakan kortti muuttuu taas uudeksi. Muistiinpanoa ei '
      'muuteta.';
  @override
  String get flashcardsResetConfirm => 'Nollaa';
  @override
  String get commandNeedFlashcardNote =>
      'Vaatii avoimen muistikorttimuistiinpanon';

  @override
  String get flashcardsCardsLabel => 'Kortit';
  @override
  String get flashcardsShowAnswer => 'Näytä vastaus';
  @override
  String get flashcardsGradeAgain => 'Uudelleen';
  @override
  String get flashcardsGradeHard => 'Vaikea';
  @override
  String get flashcardsGradeGood => 'Hyvä';
  @override
  String get flashcardsGradeEasy => 'Helppo';
  @override
  String get flashcardsToday => 'tänään';
  @override
  String get flashcardsTomorrow => 'huomenna';
  @override
  String flashcardsReviewTitle(String deck) => 'Opiskelu · $deck';
  @override
  String flashcardsAgainCount(int count) => 'Uudelleen: $count';
  @override
  String get flashcardsDoneToday => 'Valmista tältä päivältä';
  @override
  String flashcardsReviewedCount(int count) => 'Kerrattu: $count';
  @override
  String flashcardsMinutes(int count) => '$count min';
  @override
  String flashcardsNextOn(String when) => 'Seuraavat: $when';
  @override
  String get flashcardsNothingScheduled => 'Ei ajoitettuja kortteja';
  @override
  String get flashcardsNextDeck => 'Seuraava pakka';
  @override
  String get flashcardsBackToDeck => 'Takaisin pakkaan';
  @override
  String get flashcardsEndReview => 'Lopeta kertaus';
  @override
  String get tabStudy => 'Opiskelu';
  @override
  String get studyEmpty => 'Ei vielä pakkoja';
  @override
  String get studyEmptyHint =>
      'Muistiinpano, jossa on type: flashcard, on korttipakka.';
  @override
  String get studyStatsTitle => 'Tilastot';
  @override
  String get studyStatsForecast => 'Erääntyy seuraavien 14 päivän aikana';
  @override
  String get studyStatsReviewed =>
      'Viimeksi kertaamat kortit viimeisen 14 päivän ajalta';
  @override
  String studyStatsRetention(int percent) => 'Muistissa: $percent%';
  @override
  String studyStatsStreak(int days) => 'Putki päivinä: $days';
  @override
  String get studyStatsToday => 'Tänään';
  @override
  String get statisticsWeek => 'Viikko';
  @override
  String get statisticsMonth => 'Kuukausi';
  @override
  String get statisticsYear => 'Vuosi';
  @override
  String get statisticsTasks => 'Tehdyt tehtävät';
  @override
  String get statisticsJournal => 'Päiväkirjapäivät';
  @override
  String get statisticsBooks => 'Luetut kirjat';
  @override
  String get statisticsReading => 'Lukuaika';
  @override
  String get statisticsStudy => 'Opiskeluaika';
  @override
  String get statisticsCards => 'Kerratut kortit';
  @override
  String get statisticsWords => 'Kirjoitetut sanat';
  @override
  String get statisticsNotes => 'Luodut muistiinpanot';
  @override
  String statisticsSince(String date) => '$date alkaen';
  @override
  String statisticsHours(int hours) => '$hours t';
  @override
  String get statisticsFromFiles =>
      'Tehtävät, päiväkirjapäivät ja loppuun luetut kirjat lasketaan '
      'tiedostoistasi niin kauas kuin ne ulottuvat.';
  @override
  String get statisticsFromRecord =>
      'Muut luvut lasketaan siitä päivästä, jolloin tallennus otettiin '
      'käyttöön.';
  @override
  String get statisticsNothing => 'Ei mitään tänä päivänä';
  @override
  String statisticsActiveDays(int days) => 'Aktiiviset päivät: $days';
  @override
  String get statisticsLess => 'Vähemmän';
  @override
  String get statisticsMore => 'Enemmän';
  @override
  String get statisticsRecorded => 'Mitä tallennetaan';
  @override
  String get statisticsAskTitle =>
      'Tallennetaanko toimintasi tässä kirjastossa?';
  @override
  String get statisticsAskBody =>
      'Niman laskee jo tehtävät, päiväkirjapäivät ja luetut kirjat '
      'tiedostoistasi. Nämä se voi laskea vasta tästä eteenpäin:';
  @override
  String get statisticsReadingHint =>
      'Minuutit päivässä, kirjoissa, PDF-tiedostoissa ja sarjakuvissa';
  @override
  String get statisticsStudyHint => 'Minuutit ja kortit päivässä';
  @override
  String get statisticsWordsHint =>
      'Kirjoitetut sanat ja luodut muistiinpanot päivässä, kaikista '
      'muistiinpanoista';
  @override
  String get statisticsAskPrivacy =>
      'Vain päivittäiset summat säilytetään, kirjaston omassa '
      'kansiossa: ei otsikoita, ei tekstiä. Ne synkronoituvat '
      'kirjaston mukana. Jaetussa kirjastossa ne ovat kaikkien '
      'yhteiset, ilman nimiä.';
  @override
  String get statisticsRecord => 'Tallenna';
  @override
  String get statisticsPrevious => 'Edellinen jakso';
  @override
  String get statisticsNext => 'Seuraava jakso';
  @override
  String get homeTileActivity => 'Toiminta';
  @override
  String get statisticsThisWeek => 'Tämä viikko';
  @override
  String get studyStatsRecorded => 'Viimeisen 14 päivän aikana kerratut kortit';
  @override
  String get statisticsGoals => 'Tavoitteet';
  @override
  String get statisticsGoalsHint =>
      'Näkyvät Tilastot-sivulla ja Toiminta-ruudussa. Ei ilmoituksia';
  @override
  String get statisticsGoalBooks => 'Kirjoja vuodessa';
  @override
  String get statisticsGoalMinutes => 'Lukuminuutteja päivässä';
  @override
  String statisticsBooksIn(String year) => 'Kirjat vuonna $year';
  @override
  String get statisticsReadToday => 'Luettu tänään';
  @override
  String statisticsOf(String done, String goal) => '$done / $goal';
  @override
  String get statisticsGoalNeedsReading => 'Edellyttää lukuajan tallentamista';
  @override
  String get featureAboutStatistics =>
      'Tehdyt tehtävät, päiväkirjapäivät, luetut kirjat sekä aika ja '
      'sanat, jotka annat laskea';
  @override
  String get featureOffStatistics =>
      'Pois: ei sivua, eikä mitään tallenneta. Tallennettu säilyy';
  @override
  String get settingsWordsStatistics =>
      'toiminta, seuranta, lukuaika, sanat, yksityisyys';
  @override
  String get settingsNewCardsPerDay => 'Uusia kortteja päivässä';
  @override
  String get settingsNewCardsPerDayHint =>
      'Pakkaa kohden. 0 ei näytä uusia kortteja.';
  @override
  String get settingsSuspendLeeches => 'Keskeytä vaikeat kortit';
  @override
  String settingsSuspendLeechesHint(int lapses) =>
      'Korttia, jonka olet unohtanut $lapses kertaa, ei enää näytetä.';
  @override
  String get settingsStudyStartOver => 'Aloita alusta';
  @override
  String get settingsResetAllReviews => 'Nollaa kaikki kertaukset';
  @override
  String get resetAllReviewsTitle => 'Nollataanko kaikki kertaukset?';
  @override
  String get resetAllReviewsBody =>
      'Jokaisen pakan jokainen kortti on taas uusi. Muistiinpanoja ei muuteta.';
  @override
  String get makeFlashcardsTitle => 'Tee muistikortit';
  @override
  String get makeFlashcardsDeck => 'Pakka';
  @override
  String get makeFlashcardsDeckHint =>
      'Luokat erotettuna merkillä /. Tyhjä: Ei luokkaa.';
  @override
  String get makeFlashcardsWrites => 'Kirjoitetaan frontmatteriin';
  @override
  String makeFlashcardsAction(int count) => 'Tee kortteja: $count';
  @override
  String get makeFlashcardsNone =>
      'Tässä muistiinpanossa ei ole taulukkoa, :: riviä eikä korostusta '
      'korteiksi.';
  @override
  String get commandNeedPlainNote => 'Vaatii avoimen tyypittömän muistiinpanon';
  @override
  String get commandNeedEditorOpen => 'Vaatii editorissa avatun muistiinpanon';
  @override
  String get studyNothingToday => 'Tänään ei ole opiskeltavaa';
  @override
  String get featureNameKanban => 'Kanban-taulut';
  @override
  String get newKanbanHere => 'Uusi kanban-taulu tähän';
  @override
  String get newKanbanTitle => 'Uusi kanban-taulu';
  @override
  String get newKanbanDefault => 'Oma taulu';
  @override
  String get featureNameWhiteboards => 'Whiteboardit';
  @override
  String get featureAboutWhiteboards => 'Vapaa pinta korteista ja nuolista';
  @override
  String get featureNameProjects => 'Projektit';
  @override
  String get featureAboutProjects =>
      'Romaanit ja muut työt, joilla on omat muistiinpanotyyppinsä';
  @override
  String get novelType => 'Romaani';
  @override
  String get novelManuscript => 'Käsikirjoitus';
  @override
  String get novelScenes => 'Kohtaukset';
  @override
  String get novelCharacters => 'Hahmot';
  @override
  String get novelWorld => 'Maailma';
  @override
  String get novelScene => 'Kohtaus';
  @override
  String get novelCharacter => 'Hahmo';
  @override
  String get novelPlace => 'Paikka';
  @override
  String get novelEvent => 'Tapahtuma';
  @override
  String get newProjectTitle => 'Uusi projekti';
  @override
  String get projectMakeFolder => 'Tee tästä kansiosta projekti';
  @override
  String get projectFolderTaken => 'Täällä on jo jotain tällä nimellä';
  @override
  String get projectTypeEmpty => 'Tyhjä';
  @override
  String get projectTypeEmptyAbout => 'Projektimuistiinpano eikä muuta';
  @override
  String get projectTypeNovelAbout =>
      'Kohtauksia, henkilöitä, paikkoja, tapahtumia ja käsikirjoitus';
  @override
  String get courseType => 'Kurssi';
  @override
  String get projectTypeCourseAbout =>
      'Oppitunnit, tehtävät, aiheet ja materiaalit';
  @override
  String get researchType => 'Tutkimus';
  @override
  String get projectTypeResearchAbout =>
      'Kysymykset, lähteet, kokeet ja luonnokset';
  @override
  String get thesisType => 'Opinnäyte';
  @override
  String get projectTypeThesisAbout =>
      'Kysymykset, lähteet, kokeet ja käsikirjoitus';
  @override
  String get softwareType => 'Ohjelmisto';
  @override
  String get projectTypeSoftwareAbout => 'Päätökset, versiot, työt ja ongelmat';
  @override
  String get softwareBody => 'Mitä ohjelma tekee, ja kenelle.';
  @override
  String get softwareDecision => 'Päätös';
  @override
  String get softwareDecisions => 'Päätökset';
  @override
  String get softwareVersions => 'Versiot';
  @override
  String get softwareWork => 'Työ';
  @override
  String get softwareWorks => 'Työt';
  @override
  String get softwareProblem => 'Ongelma';
  @override
  String get softwareProblems => 'Ongelmat';
  @override
  String get softwareTaken => 'Tehty';
  @override
  String get softwareWhy => 'Miksi';
  @override
  String get softwareProposed => 'Ehdotettu';
  @override
  String get softwareInForce => 'Voimassa';
  @override
  String get softwareSuperseded => 'Vanhentunut';
  @override
  String get softwareReplaces => 'Korvaa';
  @override
  String get softwareReleaseDay => 'Julkaisupäivä';
  @override
  String get softwarePlanned => 'Suunniteltu';
  @override
  String get softwareReleased => 'Julkaistu';
  @override
  String get softwareSeverity => 'Vakavuus';
  @override
  String get softwareSevere => 'Vakava';
  @override
  String get softwareMedium => 'Keskitaso';
  @override
  String get softwareMinor => 'Lievä';
  @override
  String get softwareOpen => 'Avoin';
  @override
  String get softwareSolved => 'Ratkaistu';
  @override
  String get softwareRejected => 'Hylätyt vaihtoehdot';
  @override
  String get softwareNews => 'Uutta';
  @override
  String get softwareRepeat => 'Miten sen saa toistettua';
  @override
  String get softwareCause => 'Syy';
  @override
  String get softwareOpenProblems => 'Avoimet ongelmat';
  @override
  String get softwareDecided => 'Voimassa olevat päätökset';
  @override
  String get softwareUnexplained => 'Päätökset ilman perustelua';
  @override
  String get researchBody => 'Mitä haluat selvittää, ja miksi.';
  @override
  String get researchQuestions => 'Kysymykset';
  @override
  String get researchSource => 'Lähde';
  @override
  String get researchSources => 'Lähteet';
  @override
  String get researchExperiment => 'Koe';
  @override
  String get researchExperiments => 'Kokeet';
  @override
  String get researchDraft => 'Luonnos';
  @override
  String get researchDrafts => 'Luonnokset';
  @override
  String get researchOpen => 'Avoin';
  @override
  String get researchPartly => 'Osittain';
  @override
  String get researchSettled => 'Ratkaistu';
  @override
  String get researchAnswer => 'Vastaus tähän mennessä';
  @override
  String get researchAgainst => 'On ristiriidassa';
  @override
  String get researchToRead => 'Lukematta';
  @override
  String get researchRead => 'Luettu';
  @override
  String get researchStart => 'Alku';
  @override
  String get researchEnd => 'Loppu';
  @override
  String get researchToPrepare => 'Valmisteltava';
  @override
  String get researchConcluded => 'Päättynyt';
  @override
  String get researchResult => 'Tulos';
  @override
  String get researchCited => 'Viitatut lähteet';
  @override
  String get researchToWrite => 'Kirjoittamatta';
  @override
  String get researchWriting => 'Kirjoitettavana';
  @override
  String get researchRevising => 'Muokattavana';
  @override
  String get researchFinished => 'Valmis';
  @override
  String get researchMethod => 'Menetelmä';
  @override
  String get researchObservations => 'Havainnot';
  @override
  String get researchUnderWay => 'Käynnissä olevat kokeet';
  @override
  String get researchOpposing => 'Ristiriitaiset lähteet';
  @override
  String get researchUnasked => 'Kokeet ilman kysymystä';
  @override
  String get courseBody => 'Mistä kurssi kertoo.';
  @override
  String get courseProgress => 'Edistyminen';
  @override
  String get courseNext => 'Seuraavat tehtävät';
  @override
  String get courseReview => 'Kerrattavat';
  @override
  String get courseLesson => 'Oppitunti';
  @override
  String get courseLessons => 'Oppitunnit';
  @override
  String get courseAssignment => 'Tehtävä';
  @override
  String get courseAssignments => 'Tehtävät';
  @override
  String get courseTopic => 'Aihe';
  @override
  String get courseTopics => 'Aiheet';
  @override
  String get courseMaterial => 'Materiaali';
  @override
  String get courseMaterials => 'Materiaalit';
  @override
  String get courseDue => 'Määräpäivä';
  @override
  String get courseToAttend => 'Tulossa';
  @override
  String get courseAttended => 'Seurattu';
  @override
  String get courseReviewed => 'Kerrattu';
  @override
  String get courseDoing => 'Kesken';
  @override
  String get courseHandedIn => 'Palautettu';
  @override
  String get courseGrade => 'Arvosana';
  @override
  String get courseUnderstood => 'Ymmärretty';
  @override
  String get courseNo => 'Ei';
  @override
  String get coursePartly => 'Osittain';
  @override
  String get courseYes => 'Kyllä';
  @override
  String get courseNeeds => 'Vaatii ensin';
  @override
  String get projectTypeOwnAbout => 'Omista malleistasi';
  @override
  String get projectWillCreate => 'Tämä luodaan';
  @override
  String projectWordsOf(int words, int goal) => '$words / $goal sanaa';
  @override
  String get projectsEmpty => 'Ei vielä projekteja';
  @override
  String get projectsEmptyHint =>
      'Projekti pitää yhden työn muistiinpanot yhdessä: romaanin '
      'kohtauksineen, henkilöineen ja paikkoineen';
  @override
  String get projectsFolderTitle => 'Projektien kansio';
  @override
  String get projectsFolderSubtitle => 'Uudet projektit';
  @override
  String sheetNoTemplate(String kind) =>
      'Projektin tyypillä ei ole mallia kohteelle “$kind”';
  @override
  String get sheetBrokenTemplate =>
      'Tämänlaisen muistiinpanon kenttiä ei voi lukea sen mallista';
  @override
  String get sheetOpenTemplate => 'Avaa malli';
  @override
  String get manuscriptColumns => 'Sarakkeet';
  @override
  String get manuscriptList => 'Luettelo';
  @override
  String get manuscriptOrder => 'Järjestä';
  @override
  String get manuscriptGroup => 'Ryhmittele';
  @override
  String get manuscriptNoGroup => 'Ei ryhmiä';
  @override
  String get manuscriptChapter => 'Luku';
  @override
  String get manuscriptWords => 'Sanat';
  @override
  String get manuscriptAddChapter => 'Lisää luku';
  @override
  String get manuscriptChapterHint => 'Luvun otsikko';
  @override
  String get manuscriptDeleteChapter => 'Poista luku';
  @override
  String get manuscriptTakeOut => 'Ota pois kirjasta';
  @override
  String get manuscriptNotPlaced => 'Sijoittamatta';
  @override
  String get manuscriptNotPlacedAbout =>
      'Projektin muistiinpanot, joita mikään luku ei mainitse';
  @override
  String get showManuscriptTooltip => 'Näytä käsikirjoitus';
  @override
  String get whiteboardFromProject => 'Projektista';
  @override
  String get whiteboardOnlyAbsent => 'Vain se, mikä ei ole täällä';
  @override
  String get whiteboardTurnInto => 'Muuta';
  @override
  String get whiteboardPlainNote => 'Tavallinen muistiinpano';
  @override
  String get whiteboardLayOutScenes => 'Asettele luvuittain';
  @override
  String get overviewLast => 'Jatka tästä';
  @override
  String get overviewChecks => 'Selvitettävää';
  @override
  String get overviewCustomise => 'Mukauta';
  @override
  String get overviewAddPanel => 'Lisää paneeli';
  @override
  String get overviewFromNotes => 'Projektin muistiinpanoista';
  @override
  String get overviewFromScratch => 'Tyhjästä';
  @override
  String get overviewOwnView => 'Oma näkymä';
  @override
  String get overviewOwnText => 'Teksti';
  @override
  String get overviewPresent => 'On jo siellä';
  @override
  String get overviewStandard => 'Palaa vakionäkymään';
  @override
  String get overviewHalf => 'Puolet leveydestä';
  @override
  String get overviewFull => 'Koko leveys';
  @override
  String get viewEdit => 'Muokkaa näkymää';
  @override
  String get viewInsert => 'Muistiinpanojen näkymä';
  @override
  String get viewHow => 'Miten ne näytetään';
  @override
  String get viewParts => 'Valmiit osat';
  @override
  String get viewCounts => 'Määrät';
  @override
  String get viewHintTable =>
      'Rivi jokaiselle muistiinpanolle, sarake jokaiselle ominaisuudelle';
  @override
  String get viewHintCards =>
      'Kortti jokaiselle muistiinpanolle, kuvan kera jos sillä on sellainen';
  @override
  String get viewHintColumns =>
      'Taulu: toiseen sarakkeeseen siirretty kortti muuttaa muistiinpanoaan';
  @override
  String get viewHintCounts => 'Kuinka monella muistiinpanolla on kukin arvo';
  @override
  String get viewHintProgress => 'Kirjoitetut sanat verrattuna tavoitteeseen';
  @override
  String get viewHintProjects => 'Projektit, jotka ovat sen osia';
  @override
  String get viewHintChapters => 'Luvut sanamäärineen';
  @override
  String get viewHintTimeline => 'Mitä tapahtuu, tapahtumajärjestyksessä';
  @override
  String get viewHintChecks => 'Mitä on vielä selvitettävä';
  @override
  String get viewWhich => 'Mitkä muistiinpanot';
  @override
  String get viewWhichHint =>
      'Yksi laji tai useampi; ilman valintaa kaikki lajit';
  @override
  String get viewAddCondition => 'Lisää ehto';
  @override
  String get viewIs => 'on';
  @override
  String get viewIsNot => 'ei ole';
  @override
  String get viewHas => 'on olemassa';
  @override
  String get viewLacks => 'puuttuu';
  @override
  String get viewRest => 'Muut haettavat sanat';
  @override
  String get viewRestHint =>
      'Kuten hakukentässä: #tag, modified:2026-11, rating:>=4';
  @override
  String get viewWhere => 'Mistä haetaan';
  @override
  String get viewHere => 'Tämä projekti';
  @override
  String get viewEverywhere => 'Koko kirjasto';
  @override
  String get viewSees => 'Mitä kustakin muistiinpanosta näytetään';
  @override
  String get viewSeesHint => 'Tässä järjestyksessä; siirrä vetämällä';
  @override
  String get viewOrder => 'Ryhmittely ja järjestys';
  @override
  String get viewNoGroup => 'Ei ryhmiä';
  @override
  String get viewNoSort => 'Kuten haku ne löytää';
  @override
  String get viewMost => 'Enintään';
  @override
  String get viewGroupHint => 'Yksi otsikko, sarake tai määrä kullekin arvolle';
  @override
  String get viewShowText => 'Näytä teksti muistiinpanossa';
  @override
  String get viewFix => 'Korjaa muokkaimella';
  @override
  String get formatPanelNoView =>
      'Kirjaston ulkopuolella ei ole näytettäviä muistiinpanoja';
  @override
  String get viewNoProject => 'Tämä muistiinpano ei ole missään projektissa.';
  @override
  String get projectTypesTitle => 'Projektityypit';
  @override
  String get projectTypesAbout =>
      'Jo kirjoitettuja muistiinpanoja ei kirjoiteta uudelleen: täältä '
      'poistettu ominaisuus jää niihin.';
  @override
  String get projectOverview => 'Yleiskatsaus';
  @override
  String get typeOverviewAbout =>
      'Jokainen uusi tämän tyypin projekti alkaa näillä paneeleilla. Nykyiset '
      'projektit pysyvät ennallaan.';
  @override
  String get typeOverviewNotesOf => 'Projektin muistiinpanoilla';
  @override
  String get kindNewAbout =>
      'Muistiinpanolajilla on omat ominaisuutensa, kuten kohtauksella on tila. '
      'Ne lisätään jälkeenpäin.';
  @override
  String get kindOne => 'Yksi on nimeltään';
  @override
  String get kindOneHint => 'Sen luovan painikkeen nimi.';
  @override
  String get kindMany => 'Useat ovat nimeltään';
  @override
  String get kindManyHint => 'Niiden kansion ja paneelin nimi.';
  @override
  String get kindInOverview => 'Näytä ne yleiskatsauksessa';
  @override
  String get kindInOverviewHint => 'Paneeli tämän tyypin uusissa projekteissa.';
  @override
  String get kindInProjects => 'Myös nykyisissä projekteissa';
  @override
  String get kindInProjectsHint =>
      'Paneeli tulee niiden yleiskatsauksen loppuun.';
  @override
  String get fieldNameHint => 'Se, minkä luet muistiinpanon lehdeltä.';
  @override
  String get fieldTextHint => 'Muutama sana, niin kuin ne kirjoitat.';
  @override
  String get fieldNumberHint => 'Luku, vertailuun ja järjestämiseen.';
  @override
  String get fieldDateHint => 'Kalenterin päivä.';
  @override
  String get fieldStoryDateHint => 'Tarinan päivä sen omassa kalenterissa.';
  @override
  String get fieldBooleanHint => 'Kyllä tai ei, valintaruudulla.';
  @override
  String get fieldPictureHint => 'Kirjaston kuva, joka näkyy lehdellä.';
  @override
  String get fieldFileHint => 'Kirjaston tiedosto, joka avataan lehdeltä.';
  @override
  String get fieldChoiceHint =>
      'Tilalle, roolille, tärkeydelle: aina samat arvot, jotka voi laskea ja '
      'panna sarakkeisiin.';
  @override
  String get fieldLinkHint => 'Toinen muistiinpano, painalluksen päässä.';
  @override
  String get fieldLinksHint =>
      'Useita muistiinpanoja, jokainen painalluksen päässä.';
  @override
  String get fieldChoicesHint =>
      'Sarakkeet ja laskurit noudattavat tätä järjestystä.';
  @override
  String get fieldChoiceAdd => 'Lisää arvo';
  @override
  String get fieldListHint => 'Otsikon vieressä, muistiinpanojen luettelossa.';
  @override
  String get fieldTimelineHint => 'Päivänsä kortilla: tarvitsee päivämäärän.';
  @override
  String get fieldWhiteboardHint =>
      'Otsikon alla, kun muistiinpano on taululla.';
  @override
  String get fieldSheetHint => 'Muistiinpanon lehdellä se näkyy aina.';
  @override
  String get fieldExample => 'Miltä se näyttää muistiinpanossa';
  @override
  String get fieldWritten => 'Miten se kirjoitetaan muistiinpanoon';
  @override
  String get typeIntro => 'Mikä on projektityyppi?';
  @override
  String get typeIntroOverview => 'Paneelit, joilla uusi projekti avautuu.';
  @override
  String get typeIntroKinds => 'Muistiinpanolajit';
  @override
  String get typeIntroKindsHint =>
      'Kohtaukset, hahmot, paikat: ne, joita tarvitset.';
  @override
  String get typeIntroFieldsHint =>
      'Mitä kustakin kirjataan ja missä se näkyy.';
  @override
  String get guideOpen => 'Avaa opas';
  @override
  String get projectKindAdd => 'Lisää muistiinpanolaji';
  @override
  String get projectTypeNews => 'Uutta sovelluksen tyypissä';
  @override
  String get projectTypeNewsAbout =>
      'Tämä tyyppi on kopio. Valitut lisätään siihen, eikä mikään muu muutu.';
  @override
  String get fieldStoryDate => 'tarinan päivämäärä';
  @override
  String get fieldPicture => 'kuva';
  @override
  String get fieldFile => 'tiedosto';
  @override
  String get fileFromDevice => 'Tältä laitteelta…';
  @override
  String get fieldChoice => 'valinta';
  @override
  String get fieldLink => 'linkki muistiinpanoon';
  @override
  String get fieldLinks => 'linkit muistiinpanoihin';
  @override
  String get fieldChoices => 'Arvot, yksi riviä kohti';
  @override
  String get fieldLinkAny => 'Mikä tahansa muistiinpano';
  @override
  String get fieldShownIn => 'Näytetään myös';
  @override
  String get fieldRenameNotes =>
      'Nimetäänkö se uudelleen myös muistiinpanoissa?';
  @override
  String get projectPartOf => 'Osa projektia';
  @override
  String get overviewMisplaced => 'Osa itseään tai projektia, jota ei ole';
  @override
  String get overviewLoose => 'Muistiinpanot ilman lukua';
  @override
  String get overviewAlone => 'Hahmot ilman kohtausta';
  @override
  String get manuscriptSceneTitles => 'Muistiinpanojen otsikot';
  @override
  String get manuscriptGone => 'Kadonneet muistiinpanot';
  @override
  String get storyRealCalendar => 'Todellinen kalenteri';
  @override
  String get storyNewCalendar => 'Uusi kalenteri';
  @override
  String get storyMainCalendar => 'Pääkalenteri';
  @override
  String get storyMakeMain => 'Tee siitä pääkalenteri';
  @override
  String get storyOtherCalendar =>
      'Tapa lukea ja kirjoittaa päivämäärä: muistiinpanot säilyttävät '
      'pääkalenterin päivän.';
  @override
  String get storyMonths => 'Kuukaudet';
  @override
  String get storyAddMonth => 'Lisää kuukausi';
  @override
  String get storyMonthBroken => 'Päivien määrä puuttuu';
  @override
  String get storyDays => 'Päivät';
  @override
  String get storyLeapDays => 'Karkauspäivät';
  @override
  String get storyLeapEvery => 'Kuinka monen vuoden välein';
  @override
  String get storyWeek => 'Viikonpäivät';
  @override
  String get storyEra => 'Vuoden jälkeen';
  @override
  String get storyEraBefore => 'Ennen ensimmäistä vuotta';
  @override
  String get storyFirstDay => 'Sen ensimmäinen päivä on';
  @override
  String get storySharedDay => 'Anna yhteinen päivä';
  @override
  String get storySameDays => 'Samat päivät molemmissa';
  @override
  String get storyTime => 'Aika';
  @override
  String get storyOutside => 'Päivät, joita kalenterissa ei ole';
  @override
  String get storyDatesMoved => 'Nämä päivät tarkoittaisivat toista päivää';
  @override
  String get storyDatesLeave => 'Jätä päivät';
  @override
  String get storyDatesMove => 'Siirrä päivät';
  @override
  String get timelineTitle => 'Aikajana';
  @override
  String get timelineChronology => 'Kronologia';
  @override
  String get timelinePlot => 'Juoni';
  @override
  String get timelineCompact => 'Tiivis';
  @override
  String get timelineToScale => 'Mittakaavassa';
  @override
  String get timelineOutOfOrder => 'Kerrottu järjestyksen ulkopuolella';
  @override
  String get timelineNoDate => 'Ei päivää';
  @override
  String get timelineAbout =>
      'Anna muistiinpanolle päivä, niin se on tässä tapahtumien '
      'järjestyksessä.';
  @override
  String get timelineChanged =>
      'Ei tehty: muistiinpano on muuttunut. Yritä uudelleen.';
  @override
  String get timelineBoth => 'Kronologia ja juoni';
  @override
  String get timelinePresent => 'Läsnä';
  @override
  String get timelineTwice => 'Kahdessa kohtauksessa yhtä aikaa';
  @override
  String get timelineSetTime => 'Aseta kellonaika';
  @override
  String get timelineRows => 'Rivit…';
  @override
  String get timelineAllRows => 'Kaikki';
  @override
  String get novelUntil => 'Asti';
  @override
  String get novelWhen => 'Milloin';
  @override
  String get novelPov => 'Näkökulma';
  @override
  String get novelStatus => 'Tila';
  @override
  String get novelPortrait => 'Muotokuva';
  @override
  String get novelRole => 'Rooli';
  @override
  String get novelAge => 'Ikä';
  @override
  String get novelBorn => 'Syntynyt';
  @override
  String get novelHome => 'Asuinpaikka';
  @override
  String get novelWants => 'Haluaa';
  @override
  String get novelFears => 'Pelkää';
  @override
  String get novelTies => 'Siteet';
  @override
  String get novelPicture => 'Kuva';
  @override
  String get novelIdea => 'Idea';
  @override
  String get novelDraft => 'Luonnos';
  @override
  String get novelRevision => 'Muokkaus';
  @override
  String get novelDone => 'Valmis';
  @override
  String get novelProtagonist => 'Päähenkilö';
  @override
  String get novelAlly => 'Liittolainen';
  @override
  String get novelAntagonist => 'Vastustaja';
  @override
  String get novelSpeaks => 'Puhetapa';
  @override
  String get novelChanges => 'Mikä muuttuu';
  @override
  String templateProblemFieldEmpty(String name) =>
      '“$name” tarvitsee asetuksensa alleen, esimerkiksi label: Nimi';
  @override
  String templateProblemFieldKind(String name, String kinds) =>
      'tuntematon kentän tyyppi “$name”; tyypit ovat: $kinds';
  @override
  String templateProblemFieldSetting(String name, String settings) =>
      'tuntematon asetus “$name”; kentällä on: $settings';
  @override
  String get templateProblemFieldChoice =>
      'choice: tarvitsee luettelon, esimerkiksi [a, b]';
  @override
  String get newWhiteboardHere => 'Uusi whiteboard tähän';
  @override
  String get newWhiteboardTitle => 'Uusi whiteboard';
  @override
  String get newWhiteboardDefault => 'Oma whiteboard';
  @override
  String get whiteboardChangedSize => 'Kokoa muutettu';
  @override
  String get whiteboardChangedText => 'Tekstiä muutettu';
  @override
  String get whiteboardChangedColor => 'Väriä muutettu';
  @override
  String get whiteboardChangedName => 'Nimetty uudelleen';
  @override
  String get whiteboardChangedFile => 'Toinen tiedosto';
  @override
  String get whiteboardChangedPart => 'Toinen kohta tiedostosta';
  @override
  String get whiteboardChangedAddress => 'Toinen osoite';
  @override
  String get whiteboardChangedBackground => 'Taustaa muutettu';
  @override
  String get whiteboardChangedKind => 'Toisenlainen kortti';
  @override
  String get whiteboardChangedOther => 'Muita tietoja muutettu';
  @override
  String get whiteboardChangedLabel => 'Selitettä muutettu';
  @override
  String get whiteboardChangedCards => 'Toisten korttien välissä';
  @override
  String get whiteboardChangedEnds => 'Reunoja tai päitä muutettu';
  @override
  String get whiteboardEmpty => 'Tämä whiteboard on tyhjä.';
  @override
  String get whiteboardUnreadable => 'Tätä whiteboardia ei voitu lukea.';
  @override
  String whiteboardKeptTwice(String name) =>
      '”$name”: tekstiä muutettiin kahdessa paikassa. Molemmat säilytetään '
      'vierekkäin.';
  @override
  String get whiteboardChangedOnDisk =>
      'Toinen ohjelma muutti tätä whiteboardia. Se versio on tallessa '
      'historiassa.';
  @override
  String get whiteboardSaveFailed =>
      'Whiteboardia ei voitu tallentaa. Niman yrittää uudelleen.';
  @override
  String get whiteboardGone =>
      'Tätä whiteboardia ei ole enää levyllä. Sen sisältö säilyy tässä.';
  @override
  String get whiteboardSaveAgain => 'Tallenna uudelleen';
  @override
  String get whiteboardAddText => 'Lisää tekstikortti';
  @override
  String get whiteboardFit => 'Sovita näyttöön';
  @override
  String get whiteboardCards => 'Kortit';
  @override
  String get whiteboardArrows => 'Nuolet';
  @override
  String get whiteboardTurnUndoNotice =>
      'Kortti on taas tekstiä; muistiinpano jää kirjastoon.';
  @override
  String get whiteboardIdTwice =>
      'Ei muutettu: tiedoston toisella kortilla tai nuolella on sama id.';
  @override
  String get whiteboardOutsideGroups => 'Ryhmien ulkopuolella';
  @override
  String get whiteboardNoteMissing => 'Muistiinpanoa ei löytynyt';
  @override
  String get whiteboardLookFor => 'Etsi se';
  @override
  String whiteboardInGroup(String group) => 'Ryhmässä: $group';
  @override
  String whiteboardArrowTo(String names) => 'Nuoli korttiin: $names';
  @override
  String whiteboardArrowFrom(String names) => 'Nuoli kortista: $names';
  @override
  String whiteboardArrowBoth(String names) => 'Kaksisuuntainen nuoli: $names';
  @override
  String whiteboardArrowLine(String names) => 'Viiva korttiin: $names';
  @override
  String get whiteboardConnectCard => 'Yhdistä toiseen korttiin';
  @override
  String get whiteboardMoveToGroup => 'Siirrä toiseen ryhmään';
  @override
  String get whiteboardAddToGroup => 'Lisää kortti tähän';
  @override
  String get whiteboardAddHere => 'Lisää näytön keskelle';
  @override
  String get whiteboardAddLibraryNote => 'Kirjaston muistiinpano tai tiedosto';
  @override
  String get whiteboardAddSystemFile => 'Kuva tai tiedosto';
  @override
  String get whiteboardAddFromLibrary => 'Lisää muistiinpano tai tiedosto';
  @override
  String get whiteboardFindFile => 'Etsi muistiinpanoja ja tiedostoja';
  @override
  String get whiteboardAlreadyHere => 'Jo tällä whiteboardilla';
  @override
  String get whiteboardEditText => 'Muokkaa tekstiä';
  @override
  String get whiteboardFileMissing => 'Tiedostoa ei löytynyt';
  @override
  String get whiteboardKindText => 'Teksti';
  @override
  String get whiteboardKindNote => 'Muistiinpano';
  @override
  String get whiteboardKindPicture => 'Kuva';
  @override
  String get whiteboardKindBook => 'Kirja';
  @override
  String get whiteboardKindPdf => 'PDF';
  @override
  String get whiteboardKindComic => 'Sarjakuva';
  @override
  String get whiteboardKindAudio => 'Ääni';
  @override
  String get whiteboardKindVideo => 'Video';
  @override
  String get whiteboardKindWhiteboard => 'Whiteboard';
  @override
  String get whiteboardKindFile => 'Tiedosto';
  @override
  String get whiteboardKindPage => 'Verkkosivu';
  @override
  String get whiteboardKindGroup => 'Ryhmä';
  @override
  String get whiteboardKindOther => 'Kortti';
  @override
  String get whiteboardEmptyText => 'Tyhjä teksti';
  @override
  String get whiteboardUnnamedGroup => 'Nimetön ryhmä';
  @override
  String get whiteboardOpenAddressTitle => 'Avataanko toisella sovelluksella?';
  @override
  String get whiteboardOpenAddressBody =>
      'Tämä osoite ei ole verkkosivu. Toinen sovellus avaa sen:';
  @override
  String get whiteboardConnectPrompt => 'Napauta korttia, johon se johtaa';
  @override
  String get whiteboardAddCard => 'Lisää';
  @override
  String get whiteboardGroupName => 'Ryhmän nimi';
  @override
  String get whiteboardArrowLabel => 'Nuolen selite';
  @override
  String whiteboardArrowFromTo(String from, String to) =>
      'Nuoli: ”$from” → ”$to”';
  @override
  String get whiteboardArrowHeadStart => 'Kärki alussa';
  @override
  String get whiteboardArrowHeadEnd => 'Kärki lopussa';
  @override
  String get whiteboardConnect => 'Yhdistä';
  @override
  String whiteboardConnectFrom(String name) => 'Kortista: ”$name”';
  @override
  String get whiteboardBringToFront => 'Tuo eteen';
  @override
  String get whiteboardSendToBack => 'Vie taakse';
  @override
  String get whiteboardTurnIntoNote => 'Muuta muistiinpanoksi';
  @override
  String get whiteboardCopyCards => 'Kopioi kortit';
  @override
  String get whiteboardPaste => 'Liitä';
  @override
  String get whiteboardColorCyan => 'Syaani';
  @override
  String get whiteboardChooseText => 'Valitse teksti';
  @override
  String whiteboardTextsTwice(int count) =>
      'Kahdesti säilytetyt tekstit: $count';
  @override
  String whiteboardChosen(int count) => 'Valittu: $count';
  @override
  String get whiteboardFirstText => 'Ensimmäinen teksti';
  @override
  String get whiteboardSecondText => 'Toinen teksti';
  @override
  String get whiteboardMergedAlready => 'Jo yhdistetty';
  @override
  String get whiteboardFromElsewhere => 'Muualta';
  @override
  String get whiteboardExportPdf => 'Vie PDF:nä';
  @override
  String get whiteboardZoomTo100 => 'Zoomaa 100 prosenttiin';
  @override
  String get whiteboardNameNewNote => 'Muistiinpanon nimi';
  @override
  String get whiteboardWebAddress => 'Sivun osoite';
  @override
  String get whiteboardSelectionLabel => 'Valitut kohteet';
  @override
  String get kanbanColumnTodo => 'Tehtävänä';
  @override
  String get kanbanColumnDoing => 'Työn alla';
  @override
  String get kanbanColumnDone => 'Valmis';
  @override
  String get showKanbanTooltip => 'Näytä taulu';
  @override
  String get kanbanAddCard => 'Lisää kortti';
  @override
  String get kanbanAddColumn => 'Lisää sarake';
  @override
  String get kanbanCardHint => 'Kortin otsikko';
  @override
  String get kanbanColumnHint => 'Sarakkeen nimi';
  @override
  String get kanbanCardActions => 'Kortin toiminnot';
  @override
  String get kanbanColumnActions => 'Sarakkeen toiminnot';
  @override
  String get kanbanDeleteColumn => 'Poista sarake';
  @override
  String get kanbanMoveLeft => 'Siirrä vasemmalle';
  @override
  String get kanbanMoveRight => 'Siirrä oikealle';
  @override
  String get kanbanMoveUp => 'Siirrä ylös';
  @override
  String get kanbanMoveDown => 'Siirrä alas';
  @override
  String kanbanCardLabel(int position, int total, String column) =>
      'Kortti $position/$total, sarake $column';
  @override
  String kanbanMovedTo(String column, int position, int total) =>
      'Siirretty sarakkeeseen $column, paikka $position/$total';
  @override
  String get kanbanMoveTo => 'Siirrä sarakkeeseen…';
  @override
  String get kanbanLongPressHint => 'Siirrä kortti painamalla sitä pitkään';
  @override
  String get kanbanEmptyColumn => 'Tässä sarakkeessa ei ole kortteja';
  @override
  String get kanbanEditCard => 'Muokkaa korttia';
  @override
  String get kanbanSetLimit => 'Aseta korttiraja…';
  @override
  String get kanbanClearLimit => 'Poista raja';
  @override
  String get kanbanLimitHint => 'Korttien enimmäismäärä sarakkeessa';
  @override
  String get kanbanCollapseColumn => 'Tiivistä sarake';
  @override
  String get kanbanExpandColumn => 'Laajenna sarake';
  @override
  String get kanbanUnsorted => 'Ei saraketta';
  @override
  String get kanbanQueryNoColumns =>
      'Lisää frontmatteriin columns:-luettelo, jolla määrität taulun '
      'sarakkeet.';
  @override
  String kanbanQueryEmpty(String tag) =>
      'Millään muistiinpanolla ei ole vielä tunnistetta #$tag';
  @override
  String taskLinkOpenTooltip(String path) => 'Avaa $path';
  @override
  String get tasksForNoteTitle => 'Tämän muistiinpanon tehtävät';
  @override
  String get tasksForNoteEmpty =>
      'Mikään tehtävä ei linkitä tähän muistiinpanoon';
  @override
  String get tasksForNoteNew => 'Uusi tehtävä';
  @override
  String get tasksForNoteNewHere => 'Uusi tehtävä tälle muistiinpanolle';
  @override
  String get moveToTasks => 'Siirrä tehtäviin';
  @override
  String get moveToTasksConfirm => 'Siirrä';
  @override
  String get movedToTasksOne => 'Siirretty tehtäviin';
  @override
  String movedToTasks(int n) => 'Siirretty tehtäviin: $n';
  @override
  String get moveToTasksHasSubItems => 'Sisältää alakohtia — siirrä ne ensin';
  @override
  String get moveToTasksNeedsItem =>
      'Aseta kohdistin valintaruudulliselle riville';
  @override
  String get moveToTasksSubtitle =>
      'Muuttaa valintaruudulliset kohdat '
      'tehtäviksi ja poistaa ne muistiinpanosta';
  @override
  String get todoBlockTitle => 'Tehtävät';
  @override
  String get todoBlockLinkedHere => 'tähän linkitetyt';
  @override
  String todoBlockLinkedTo(String note) => 'linkitetty muistiinpanoon $note';
  @override
  String todoBlockProject(String name) => 'projekti $name';
  @override
  String todoBlockContext(String name) => 'konteksti $name';
  @override
  String todoBlockTag(String name) => 'tunniste $name';
  @override
  String viewNot(String what) => 'ei $what';
  @override
  String viewWith(String what) => 'jossa on ”$what”';
  @override
  String viewWithout(String what) => 'ilman kenttää ”$what”';
  @override
  String get todoBlockDueOverdue => 'myöhässä';
  @override
  String get todoBlockDueToday => 'erääntyy tänään';
  @override
  String todoBlockDueWithin(int days) => 'erääntyy $days päivän sisällä';
  @override
  String todoBlockDueOn(String date) => 'erääntyy $date';
  @override
  String todoBlockDueBetween(String from, String to) => 'erääntyy $from–$to';
  @override
  String todoBlockPriority(String range) => 'prioriteetti $range';
  @override
  String get todoBlockDoneOnly => 'tehdyt';
  @override
  String get todoBlockOpenAndDone => 'avoimet ja tehdyt';
  @override
  String get todoBlockSortPriority => 'prioriteetin mukaan';
  @override
  String get todoBlockSortFile => 'tiedoston järjestyksessä';
  @override
  String todoBlockUnknownKey(String key) => 'Tuntematon avain $key';
  @override
  String todoBlockUnknownKeySuggest(String key, String suggestion) =>
      'Tuntematon avain $key — tarkoititko $suggestion?';
  @override
  String todoBlockBadValue(String key, String value, String expected) =>
      'Arvoa “$value” ei voi lukea avaimelle $key. Odotettu: $expected';
  @override
  String todoBlockMissingValue(String key) => '$key tarvitsee arvon';
  @override
  String get todoBlockNoColon => 'Odotettu “avain: arvo”';
  @override
  String todoBlockRepeatedKey(String key) => '$key on annettu kahdesti';
  @override
  String todoBlockLine(int n) => 'Lohkon rivi $n';
  @override
  String todoBlockNoNote(String name) =>
      'Mikään muistiinpano ei vastaa nimeä $name';
  @override
  String todoBlockSeveralNotes(String name) =>
      'Useampi muistiinpano vastaa nimeä $name';

  // Recurring tasks (#1189): a rule in words, and the Repeat row.
  @override
  String recurDays(int n) => n == 1 ? 'joka päivä' : '$n päivän välein';
  @override
  String recurWeeks(int n) => n == 1 ? 'joka viikko' : '$n viikon välein';
  @override
  String recurMonths(int n) => n == 1 ? 'joka kuukausi' : '$n kuukauden välein';
  @override
  String recurYears(int n) => n == 1 ? 'joka vuosi' : '$n vuoden välein';
  @override
  String recurBusinessDays(int n) =>
      n == 1 ? 'joka arkipäivä' : '$n arkipäivän välein';
  @override
  String recurOnWeekdays(String rule, String days) => '$rule: $days';
  @override
  String recurNthWeekday(String rule, int nth, int weekday) {
    final i = nth == -1 ? 4 : nth - 1;
    final ord = const ['1.', '2.', '3.', '4.', 'viimeinen'][i];
    return '$rule, $ord ${weekdayNames[weekday - 1]}';
  }

  @override
  String recurFromDue(String rule) => '$rule, eräpäivästä';
  @override
  String get todoRepeat => 'Toista';
  @override
  String get todoRepeatNever => 'Ei koskaan';
  @override
  String get todoRepeatCustom => 'Mukautettu…';
  @override
  String get recurEvery => 'Joka';
  @override
  String get recurUnitDays => 'Päivät';
  @override
  String get recurUnitWeeks => 'Viikot';
  @override
  String get recurUnitMonths => 'Kuukaudet';
  @override
  String get recurUnitYears => 'Vuodet';
  @override
  String get recurFromDueDate => 'Eräpäivästä';
  @override
  String get recurFromCompletion => 'Valmistumisesta';

  @override
  String get settingsSectionDictionaries => 'Sanakirjat';

  @override
  String get dictionariesIntro =>
      'Merkitykset haetaan tälle laitteelle tallennetuista sanakirjoista, '
      'yksi kieltä kohden. Haku ei koskaan käy verkossa.';

  @override
  String get dictionariesInstalled => 'Asennetut';

  @override
  String get dictionariesDownload => 'Lataa sanakirja';

  @override
  String get dictionariesSearchHint => 'Etsi kieltä';

  @override
  String get dictionariesNoneInstalled => 'Sanakirjoja ei ole vielä asennettu.';

  @override
  String get dictionariesUnavailable =>
      'Ladattavia sanakirjoja ei ole vielä saatavilla.';

  @override
  String get dictionariesNoMatch => 'Mikään kieli ei vastaa hakua.';

  @override
  String get dictionariesAllInstalled =>
      'Kaikki saatavilla olevat sanakirjat on asennettu.';

  @override
  String dictionaryDefinitions(String language) => 'Määritelmät: $language';

  @override
  String dictionaryServes(String languages) => 'Kielille: $languages';

  @override
  String dictionaryDeleteTitle(String language) =>
      'Poistetaanko $language-sanakirja?';

  @override
  String dictionaryDeleteBody(String size) =>
      'Vapauttaa $size. Voit ladata sen uudelleen.';

  @override
  String get dictionaryUnpacking => 'Puretaan…';

  @override
  String dictionaryIndexing(int percent) =>
      'Rakennetaan hakemistoa… $percent %';

  @override
  String dictionaryUnusable(String reason) => 'Ei käytettävissä: $reason';

  @override
  String dictionaryRemoveFailed(String language, String reason) =>
      'Sanakirjan ($language) poistaminen epäonnistui: $reason';

  @override
  String get dictionaryPdfLanguageTitle => 'PDF:n kieli';

  @override
  String get dictionaryPdfLanguageNote =>
      'PDF ei kerro kieltään, joten käytetään kirjaston ensimmäistä '
      'oikolukukieltä, kunnes vaihdat sen merkityspaneelissa. Valinta säilyy '
      'kyseiselle tiedostolle.';

  @override
  String get dictionaryNotice =>
      'Sanakirjat ovat sovelluksen datakansiossa, eivät kirjastossa: ne '
      'eivät synkronoidu eivätkä ole muistiinpanoja. Sanakirjan hakemisto '
      'rakentuu uudelleen itsestään, jos se poistetaan.';

  @override
  String get dictionaryLicense =>
      'Tekstit Wiktionarysta, CC BY-SA 4.0 ja GFDL, poimittu wiktextractilla.';

  @override
  String dictionaryIndexFailed(String reason) =>
      'Hakemiston rakentaminen epäonnistui: $reason';

  // Look up (#1383).
  @override
  String get lookUpAction => 'Hae merkitys';

  @override
  String get lookUpSelectWord => 'Valitse sana, jonka merkityksen haluat hakea';

  @override
  String get lookUpCopy => 'Kopioi määritelmä';

  @override
  String get lookUpAnnotate => 'Merkitse kohta määritelmällä';

  @override
  String get lookUpLanguageTitle => 'Hae kielellä';

  @override
  String get lookUpBack => 'Takaisin edelliseen hakuun';

  @override
  String lookUpFromForm(String form) => 'Muodosta ”$form”';

  @override
  String lookUpFromFormTags(String form, String tags) =>
      'Muodosta ”$form”, $tags';

  @override
  String lookUpFormOf(String tags, String lemma) => 'Sanan ”$lemma” $tags';

  @override
  String lookUpFormOfPlain(String lemma) => 'Sanan ”$lemma” muoto';

  @override
  String get lookUpForms => 'Muodot';

  @override
  String lookUpAlsoSpelled(String spelling) => 'Kirjoitetaan myös ”$spelling”';

  @override
  String get lookUpDefinitionEnglish => 'Määritelmä englanniksi';

  @override
  String get lookUpDidYouMean => 'Tarkoititko';

  @override
  String get lookUpNearby => 'Läheiset hakusanat';

  @override
  String lookUpNoDefinition(String language) => '$language · ei määritelmää';

  @override
  String lookUpNotFound(String language) =>
      'Sanakirjassa ($language) ei ole tälle hakusanaa eikä muotoa, josta se '
      'voitaisiin johtaa.';

  @override
  String lookUpNoPack(String language) =>
      'Laitteella ei ole $language-sanakirjaa.';

  @override
  String lookUpDownloadPack(String language, String size) =>
      'Lataa $language · $size';

  @override
  String get lookUpOrChangeLanguage => 'tai vaihda kieli';

  @override
  String lookUpNoPackOffered(String language) =>
      '$language-sanakirjaa ei ole vielä ladattavissa.';

  @override
  String lookUpUnavailable(String language) =>
      '$language-sanakirjaa ei voi käyttää.';

  @override
  String get lookUpOpenSettings => 'Avaa sanakirjat asetuksissa';

  @override
  Map<String, String> get lookUpGrammar => const {
    'noun': 'substantiivi',
    'name': 'erisnimi',
    'verb': 'verbi',
    'adj': 'adjektiivi',
    'adv': 'adverbi',
    'pron': 'pronomini',
    'det': 'determinantti',
    'prep': 'prepositio',
    'postp': 'postpositio',
    'conj': 'konjunktio',
    'intj': 'interjektio',
    'num': 'numeraali',
    'article': 'artikkeli',
    'particle': 'partikkeli',
    'prefix': 'etuliite',
    'suffix': 'jälkiliite',
    'phrase': 'fraasi',
    'proverb': 'sananlasku',
    'abbrev': 'lyhenne',
    'contraction': 'supistuma',
    'masculine': 'maskuliini',
    'feminine': 'feminiini',
    'neuter': 'neutri',
    'common': 'yhteissukuinen',
    'singular': 'yksikkö',
    'plural': 'monikko',
    'dual': 'duaali',
    'first-person': '1. persoona',
    'second-person': '2. persoona',
    'third-person': '3. persoona',
    'present': 'preesens',
    'past': 'mennyt aika',
    'future': 'futuuri',
    'imperfect': 'imperfekti',
    'preterite': 'preteriti',
    'participle': 'partisiippi',
    'infinitive': 'infinitiivi',
    'gerund': 'gerundi',
    'indicative': 'indikatiivi',
    'subjunctive': 'konjunktiivi',
    'conditional': 'konditionaali',
    'imperative': 'imperatiivi',
    'comparative': 'komparatiivi',
    'superlative': 'superlatiivi',
    'diminutive': 'deminutiivi',
    'nominative': 'nominatiivi',
    'accusative': 'akkusatiivi',
    'genitive': 'genetiivi',
    'dative': 'datiivi',
    'definite': 'määräinen',
    'indefinite': 'epämääräinen',
    'active': 'aktiivi',
    'passive': 'passiivi',
    'alternative': 'vaihtoehtoinen muoto',
  };

  @override
  String get shortcutReaderSection => 'Kirjojen ja PDF-tiedostojen lukeminen';

  @override
  String get diagramBuilderTitleFlowchart => 'Uusi vuokaavio';
  @override
  String get diagramBuilderTitleSequence => 'Uusi sekvenssikaavio';
  @override
  String get diagramBuilderTitlePie => 'Uusi ympyräkaavio';
  @override
  String get diagramBuilderTitleMindMap => 'Uusi miellekartta';
  @override
  String get diagramBuilderEditTitleMindMap => 'Muokkaa miellekarttaa';
  @override
  String diagramBuilderSummaryMindMap(int topics) =>
      'Miellekartta. Aiheita: $topics.';
  @override
  String get diagramBuilderAddTopicUnder => 'Lisää aihe tämän alle';
  @override
  String get diagramBuilderAddTopicBeside => 'Lisää aihe tämän viereen';
  @override
  String get diagramBuilderDeleteTopicTitle => 'Poistetaanko tämä aihe?';
  @override
  String diagramBuilderDeleteTopicBody(int count) =>
      'Poisto poistaa myös sen alla olevat aiheet: $count.';
  @override
  String get diagramBuilderShapePlain => 'Ei ääriviivaa';
  @override
  String get diagramBuilderShapeCloud => 'Pilvi';
  @override
  String get diagramBuilderShapeBang => 'Räjähdys';
  @override
  String get diagramBuilderTitleGantt => 'Uusi Gantt-kaavio';
  @override
  String get diagramBuilderEditTitleGantt => 'Muokkaa Gantt-kaaviota';
  @override
  String diagramBuilderSummaryGantt(int tasks) =>
      'Gantt-kaavio. Tehtäviä: $tasks.';
  @override
  String get diagramBuilderEmptyGantt => 'Lisää tehtävä nähdäksesi kaavion.';
  @override
  String get diagramBuilderAddTask => 'Tehtävä';
  @override
  String get diagramBuilderAddTaskAfter => 'Lisää tehtävä tämän jälkeen';
  @override
  String get diagramBuilderTaskStarts => 'Alkaa';
  @override
  String get diagramBuilderTaskEnds => 'Päättyy';
  @override
  String get diagramBuilderTaskPrevious => 'Kun edellinen päättyy';
  @override
  String get diagramBuilderTaskOnDate => 'Päivämääränä';
  @override
  String diagramBuilderTaskUntil(String name) => 'Kunnes alkaa: $name';
  @override
  String get diagramBuilderTaskLasts => 'Kestää';
  @override
  String get diagramBuilderTaskHours => 'Tunnit';
  @override
  String get diagramBuilderTaskMinutes => 'Minuutit';
  @override
  String diagramBuilderTaskDateInvalid(String format) =>
      'Kirjoita se muodossa $format';
  @override
  String get diagramBuilderTaskProgress => 'Edistyminen';
  @override
  String get diagramBuilderTaskPlanned => 'Suunniteltu';
  @override
  String get diagramBuilderTaskActive => 'Käynnissä';
  @override
  String get diagramBuilderTaskDone => 'Valmis';
  @override
  String get diagramBuilderTaskCritical => 'Kriittinen';
  @override
  String get diagramBuilderTaskMilestone => 'Virstanpylväs';
  @override
  String get diagramBuilderDaysOff => 'Vapaapäivät';
  @override
  String get diagramBuilderDayOff => 'Päivämäärä';
  @override
  String get diagramBuilderAxisFormat => 'Akselin päivämäärät';
  @override
  String get diagramBuilderTitleTimeline => 'Uusi aikajana';
  @override
  String get diagramBuilderEditTitleTimeline => 'Muokkaa aikajanaa';
  @override
  String diagramBuilderSummaryTimeline(int periods, int events) =>
      'Aikajana. Jaksoja: $periods. Tapahtumia: $events.';
  @override
  String get diagramBuilderEmptyTimeline => 'Lisää jakso nähdäksesi aikajanan.';
  @override
  String get diagramBuilderAddPeriod => 'Jakso';
  @override
  String get diagramBuilderDeletePeriodTitle => 'Poistetaanko tämä jakso?';
  @override
  String diagramBuilderDeletePeriodBody(int count) =>
      'Poisto poistaa myös sen tapahtumat: $count.';
  @override
  String get diagramBuilderTitleState => 'Uusi tilakaavio';
  @override
  String get diagramBuilderEditTitleState => 'Muokkaa tilakaaviota';
  @override
  String diagramBuilderSummaryState(int states, int arrows) =>
      'Tilakaavio. Tiloja: $states. Nuolia: $arrows.';
  @override
  String get diagramBuilderEmptyState => 'Lisää tila nähdäksesi kaavion.';
  @override
  String diagramBuilderStatesTab(int count) => 'Tilat $count';
  @override
  String get diagramBuilderAddState => 'Tila';
  @override
  String get diagramBuilderAddStateAfter => 'Lisää tila tämän jälkeen';
  @override
  String get diagramBuilderAddStateBeside => 'Lisää tila tämän viereen';
  @override
  String get diagramBuilderShapeStart => 'Alku';
  @override
  String get diagramBuilderShapeEnd => 'Loppu';
  @override
  String get diagramBuilderShapeFork => 'Haarautuminen tai yhdistyminen';
  @override
  String get diagramBuilderNoStates => 'Ei tiloja vielä. Lisää yksi alla.';
  @override
  String get diagramBuilderNoStateArrows =>
      'Ei nuolia vielä. Yhdistä kaksi tilaa Nuolella.';
  @override
  String get diagramBuilderDeleteStateTitle => 'Poistetaanko tämä tila?';
  @override
  String diagramBuilderGroupStates(int count) => 'Tiloja ryhmässä: $count';
  @override
  String get diagramBuilderNoStateGroups =>
      'Ei ryhmiä vielä. Ryhmä on tila, joka sisältää muita.';
  @override
  String diagramBuilderNoteOn(String name) => 'Huomautus: $name';
  @override
  String get diagramBuilderClose => 'Sulje';
  @override
  String get diagramBuilderInsert => 'Lisää';
  @override
  String get diagramBuilderDiscardTitle => 'Hylätäänkö tämä kaavio?';
  @override
  String get diagramBuilderDiscardBody =>
      'Tässä tekemääsi ei ole vielä muistiinpanossa.';
  @override
  String get diagramBuilderDiscard => 'Hylkää';
  @override
  String get diagramBuilderKeepEditing => 'Jatka muokkausta';
  @override
  String get diagramBuilderPreviewCaption =>
      'Niman piirsi tämän sellaisena kuin se näkyy muistiinpanossa';
  @override
  String get diagramBuilderMermaidText => 'Mermaid-teksti';
  @override
  String get diagramBuilderFit => 'Sovita näkymään';
  @override
  String diagramBuilderSummaryFlowchart(int steps, int arrows) =>
      'Vuokaavio. Vaiheet: $steps. Nuolet: $arrows.';
  @override
  String diagramBuilderSummarySequence(int participants, int items) =>
      'Sekvenssikaavio. Osallistujat: $participants. Viestit ja huomautukset: '
      '$items.';
  @override
  String diagramBuilderSummaryPie(int slices) =>
      'Ympyräkaavio. Sektorit: $slices.';
  @override
  String get diagramBuilderEmptyFlowchart =>
      'Lisää vaihe nähdäksesi vuokaavion.';
  @override
  String get diagramBuilderEmptySequence =>
      'Lisää osallistuja nähdäksesi kaavion.';
  @override
  String get diagramBuilderEmptyPie =>
      'Lisää sektori, jonka arvo on yli nolla, nähdäksesi kaavion.';
  @override
  String get diagramBuilderCannotDraw => 'Tätä ei voi vielä piirtää.';
  @override
  String get diagramBuilderMore => 'Lisää toimintoja';
  @override
  String get diagramBuilderDragHandle => 'Järjestä vetämällä';
  @override
  String get diagramBuilderLabel => 'Nimiö';
  @override
  String get diagramBuilderText => 'Teksti';
  @override
  String get diagramBuilderFrom => 'Mistä';
  @override
  String get diagramBuilderTo => 'Mihin';
  @override
  String get diagramBuilderTitle => 'Otsikko';
  @override
  String get diagramBuilderShowValues => 'Näytä arvot';
  @override
  String get diagramBuilderSlices => 'Sektorit';
  @override
  String diagramBuilderTotal(String total) => 'Yhteensä $total';
  @override
  String get diagramBuilderAddSlice => 'Sektori';
  @override
  String get diagramBuilderValue => 'Arvo';
  @override
  String get diagramBuilderValueDown => 'Pienennä arvoa';
  @override
  String get diagramBuilderValueUp => 'Suurenna arvoa';
  @override
  String get diagramBuilderValueInvalid => 'Anna nollaa suurempi luku';
  @override
  String get diagramBuilderDirection => 'Suunta';
  @override
  String get diagramBuilderDirectionDown => 'Alas';
  @override
  String get diagramBuilderDirectionRight => 'Oikealle';
  @override
  String get diagramBuilderDirectionUp => 'Ylös';
  @override
  String get diagramBuilderDirectionLeft => 'Vasemmalle';
  @override
  String diagramBuilderStepsTab(int count) => 'Vaiheet $count';
  @override
  String diagramBuilderArrowsTab(int count) => 'Nuolet $count';
  @override
  String get diagramBuilderAddStep => 'Vaihe';
  @override
  String get diagramBuilderAddChoice => 'Valinta';
  @override
  String get diagramBuilderAddArrow => 'Nuoli';
  @override
  String get diagramBuilderShape => 'Muoto';
  @override
  String get diagramBuilderShapeBox => 'Laatikko';
  @override
  String get diagramBuilderShapeRounded => 'Pyöristetty laatikko';
  @override
  String get diagramBuilderShapePill => 'Kapseli';
  @override
  String get diagramBuilderShapeChoice => 'Valinta';
  @override
  String get diagramBuilderShapeCircle => 'Ympyrä';
  @override
  String get diagramBuilderNoSteps => 'Ei vaiheita vielä. Lisää yksi alta.';
  @override
  String get diagramBuilderNoArrows =>
      'Ei nuolia vielä. Yhdistä kaksi vaihetta Nuolella.';
  @override
  String get diagramBuilderDeleteStepTitle => 'Poistetaanko tämä vaihe?';
  @override
  String diagramBuilderDeleteStepBody(int arrows) =>
      'Poisto poistaa myös siihen liittyvät nuolet: $arrows.';
  @override
  String get diagramBuilderEdit => 'Muokkaa';
  @override
  String get diagramBuilderNewArrow => 'Uusi nuoli';
  @override
  String get diagramBuilderEditArrow => 'Muokkaa nuolta';
  @override
  String get diagramBuilderSwap => 'Vaihda lähtö ja kohde';
  @override
  String get diagramBuilderLine => 'Viiva';
  @override
  String get diagramBuilderLineSolid => 'Yhtenäinen';
  @override
  String get diagramBuilderLineDotted => 'Pisteviiva';
  @override
  String get diagramBuilderLineThick => 'Paksu';
  @override
  String get diagramBuilderLineHidden => 'Piilotettu';
  @override
  String get diagramBuilderEnds => 'Päät';
  @override
  String get diagramBuilderEndsArrow => 'Nuoli';
  @override
  String get diagramBuilderEndsBoth => 'Molempiin suuntiin';
  @override
  String get diagramBuilderEndsNone => 'Ei mitään';
  @override
  String get diagramBuilderEndsCircle => 'Ympyrä';
  @override
  String get diagramBuilderEndsCross => 'Risti';
  @override
  String get diagramBuilderArrowAdd => 'Lisää nuoli';
  @override
  String get diagramBuilderArrowSave => 'Tallenna';
  @override
  String get diagramBuilderAddAfter => 'Lisää vaihe tämän jälkeen';
  @override
  String get diagramBuilderAddBeside => 'Lisää vaihe tämän viereen';

  @override
  String get diagramBuilderDrawingTab => 'Piirros';

  @override
  String get diagramBuilderListTab => 'Luettelo';

  @override
  String get diagramBuilderDragToConnect => 'Yhdistä vetämällä';

  @override
  String get diagramBuilderAddParticipantAfter =>
      'Lisää osallistuja tämän jälkeen';
  @override
  String get diagramBuilderShapeDoubleCircle => 'Kaksoisympyrä';
  @override
  String get diagramBuilderShapeSubroutine => 'Aliprosessi';
  @override
  String get diagramBuilderShapeDatabase => 'Tietokanta';
  @override
  String get diagramBuilderShapeHexagon => 'Kuusikulmio';
  @override
  String get diagramBuilderShapeFlag => 'Lippu';
  @override
  String get diagramBuilderShapeParallelogram =>
      'Oikealle kallistuva suunnikas';
  @override
  String get diagramBuilderShapeParallelogramAlt =>
      'Vasemmalle kallistuva suunnikas';
  @override
  String get diagramBuilderShapeTrapezoid => 'Puolisuunnikas';
  @override
  String get diagramBuilderShapeTrapezoidAlt => 'Ylösalainen puolisuunnikas';
  @override
  String get diagramBuilderColour => 'Väri';
  @override
  String get diagramBuilderColourNone => 'Ei väriä';
  @override
  String get diagramBuilderColourGrey => 'Harmaa';
  @override
  String get diagramBuilderColourRed => 'Punainen';
  @override
  String get diagramBuilderColourOrange => 'Oranssi';
  @override
  String get diagramBuilderColourYellow => 'Keltainen';
  @override
  String get diagramBuilderColourGreen => 'Vihreä';
  @override
  String get diagramBuilderColourTeal => 'Sinivihreä';
  @override
  String get diagramBuilderColourBlue => 'Sininen';
  @override
  String get diagramBuilderColourPurple => 'Violetti';
  @override
  String get diagramBuilderColourOther => 'Muu…';
  @override
  String get diagramBuilderColourCustom => 'Mukautettu';
  @override
  String diagramBuilderColourClass(String name) => 'Luokka: $name';
  @override
  String diagramBuilderGroupsTab(int count) => 'Ryhmät $count';
  @override
  String get diagramBuilderGroup => 'Ryhmä';
  @override
  String get diagramBuilderGroupNone => 'Ei ryhmää';
  @override
  String get diagramBuilderGroupNew => 'Uusi ryhmä';
  @override
  String diagramBuilderGroupSteps(int count) => 'Vaiheita ryhmässä: $count';
  @override
  String get diagramBuilderNoGroups =>
      'Ei ryhmiä vielä. Ryhmä on otsikoitu kehys joidenkin vaiheiden '
      'ympärillä.';
  @override
  String get diagramBuilderDirectionAsChart => 'Sama kuin kaaviossa';
  @override
  String get diagramBuilderRemoveGroupTitle => 'Poistetaanko tämä ryhmä?';
  @override
  String diagramBuilderRemoveGroupBody(int arrows) =>
      'Ryhmän sisältö säilyy. Myös ryhmään liittyvät nuolet poistetaan: '
      '$arrows.';
  @override
  String get diagramBuilderEmptyGroupTitle => 'Poistetaanko joitakin nuolia?';
  @override
  String diagramBuilderEmptyGroupBody(int arrows) =>
      'Nuoli ei voi koskettaa tyhjää ryhmää eikä yhdistää ryhmää sen '
      'sisältöön. Poistettavia nuolia: $arrows.';
  @override
  String get diagramBuilderKept => 'Säilytetään kirjoitettuna';
  @override
  String diagramBuilderKeptAfter(String name) => 'Tämän jälkeen: $name';
  @override
  String get diagramBuilderKeptAtStart => 'Alussa';
  @override
  String get diagramBuilderBlock => 'Lohko';
  @override
  String get diagramBuilderBlockAlt => 'Vaihtoehdot';
  @override
  String get diagramBuilderBlockOpt => 'Valinnainen';
  @override
  String get diagramBuilderBlockLoop => 'Silmukka';
  @override
  String get diagramBuilderBlockPar => 'Rinnakkain';
  @override
  String get diagramBuilderBlockCritical => 'Kriittinen';
  @override
  String get diagramBuilderBlockBreak => 'Keskeytys';
  @override
  String get diagramBuilderBlockRect => 'Värillinen tausta';
  @override
  String get diagramBuilderBlockSection => 'Osio';
  @override
  String get diagramBuilderBlockAddSection => 'Lisää osio';
  @override
  String diagramBuilderBlockEnd(String block) => 'Lohkon loppu: $block';
  @override
  String get diagramBuilderBlockWrap => 'Laita lohkoon';
  @override
  String get diagramBuilderActivationStart => 'Aktivoituu';
  @override
  String get diagramBuilderActivationEnd => 'Ei enää aktiivinen';
  @override
  String get diagramBuilderActivity => 'Aktiivisuus';
  @override
  String get diagramBuilderActivityNone => 'Ei muutosta';
  @override
  String get diagramBuilderActivityReceiver => 'Vastaanottaja aktivoituu';
  @override
  String get diagramBuilderActivitySender => 'Lähettäjä ei ole enää aktiivinen';
  @override
  String get diagramBuilderActivityStray =>
      'Se ei ollut tässä aktiivinen, joten muut Mermaid-sovellukset hylkäävät '
      'tämän kaavion.';
  @override
  String get diagramBuilderNumbering => 'Viestien numerot';
  @override
  String get diagramBuilderNumberingOn => 'Näkyvissä tästä alkaen';
  @override
  String get diagramBuilderNumberingOff => 'Piilotettu tästä alkaen';
  @override
  String get diagramBuilderNumberingStart => 'Ensimmäinen numero';
  @override
  String get diagramBuilderNumberingStep => 'Numeroväli';
  @override
  String get diagramBuilderBox => 'Kehys';
  @override
  String get diagramBuilderBoxNone => 'Ei kehystä';
  @override
  String get diagramBuilderBoxNew => 'Uusi kehys';
  @override
  String get diagramBuilderParticipants => 'Osallistujat';
  @override
  String get diagramBuilderParticipant => 'Osallistuja';
  @override
  String get diagramBuilderActor => 'Toimija';
  @override
  String get diagramBuilderName => 'Nimi';
  @override
  String get diagramBuilderMoveLeft => 'Siirrä vasemmalle';
  @override
  String get diagramBuilderMoveRight => 'Siirrä oikealle';
  @override
  String get diagramBuilderRemoveParticipantTitle =>
      'Poistetaanko tämä osallistuja?';
  @override
  String diagramBuilderRemoveParticipantBody(int count) =>
      'Poisto poistaa myös viestit ja huomautukset, joissa se mainitaan: '
      '$count.';
  @override
  String get diagramBuilderRemove => 'Poista';
  @override
  String get diagramBuilderMessages => 'Viestit järjestyksessä';
  @override
  String get diagramBuilderNoMessages => 'Ei viestejä vielä.';
  @override
  String get diagramBuilderAddMessage => 'Viesti';
  @override
  String get diagramBuilderAddNote => 'Huomautus';
  @override
  String get diagramBuilderReply => 'Vastaus';
  @override
  String get diagramBuilderMessageKind => 'Nuolen tyyli';
  @override
  String get diagramBuilderMsgRequest => 'Pyyntö';
  @override
  String get diagramBuilderMsgLine => 'Viiva';
  @override
  String get diagramBuilderMsgDashedLine => 'Katkoviiva';
  @override
  String get diagramBuilderMsgCross => 'Risti';
  @override
  String get diagramBuilderMsgDashedCross => 'Katkoristi';
  @override
  String get diagramBuilderMsgAsync => 'Asynkroninen';
  @override
  String get diagramBuilderMsgDashedAsync => 'Katkoviivainen asynkroninen';
  @override
  String get diagramBuilderNotePlacement => 'Missä';
  @override
  String get diagramBuilderNoteLeft => 'Vasemmalla';
  @override
  String get diagramBuilderNoteRight => 'Oikealla';
  @override
  String get diagramBuilderNoteOver => 'Päällä';
  @override
  String get diagramBuilderNoteAcross => 'Asti';
  @override
  String get diagramBuilderNoteAcrossNone => 'Vain yksi';

  @override
  String get diagramBuilderEditTitleFlowchart => 'Muokkaa vuokaaviota';
  @override
  String get diagramBuilderEditTitleSequence => 'Muokkaa sekvenssikaaviota';
  @override
  String get diagramBuilderEditTitlePie => 'Muokkaa ympyräkaaviota';
  @override
  String get diagramBuilderSave => 'Tallenna';
  @override
  String get diagramEdit => 'Muokkaa kaaviota';
  @override
  String get diagramEditAsText => 'Muokkaa tekstinä';
  @override
  String get diagramSaveImage => 'Tallenna kuvana';
  @override
  String get diagramRefusedTitle => 'Tätä kaaviota ei voi muokata tässä';
  @override
  String diagramRefusedLine(int line, String reason) => 'Rivi $line: $reason';
  @override
  String get diagramRefusedTooLarge =>
      'Tässä kaaviossa on liian monta riviä, jotta sitä voisi muokata tässä '
      'sujuvasti. Muokkaa sitä tekstinä.';
  @override
  String get diagramRefusedNested =>
      'Tämä kaavio on lainauksen tai luettelon sisällä, johon muokkain ei '
      'yllä. Muokkaa sitä tekstinä.';
  @override
  String get diagramChangedTitle => 'Kaavio on muuttunut';
  @override
  String get diagramChangedBody =>
      'Muistiinpanon kaavio ei ole se, jonka avasit: sitä muutettiin välissä. '
      'Tallennus ylikirjoittaisi muutoksen.';
  @override
  String get diagramChangedAddBelow => 'Lisää alle uutena kaaviona';
  @override
  String get diagramIssueComment =>
      'Siinä on kommentti (rivi, joka alkaa merkeillä %%).';
  @override
  String get diagramIssueDirective => 'Siinä on %%{ }%%-direktiivi.';
  @override
  String get diagramIssueFrontMatter => 'Siinä on front matter -lohko (---).';
  @override
  String get diagramIssueStyling =>
      'Siinä on tyylirivi, jota muokkain ei pysty yhdistämään muotoiltavaan '
      'kohteeseen (class tai linkStyle).';
  @override
  String get diagramIssueSubgraph =>
      'Siinä on subgraph, jota muokkain ei voi säilyttää: jo käytetyn '
      'niminen, tyhjä johon osoittaa nuoli, tai suunta kaikkien '
      'subgraph-lohkojen ulkopuolella.';
  @override
  String get diagramIssueBlock =>
      'Siinä on else, and, option tai end, joka ei vastaa lohkoaan.';
  @override
  String get diagramIssueGroup =>
      'Siinä on box, joka on tyhjä tai jossa on muutakin kuin vierekkäisiä '
      'osallistujia.';
  @override
  String get diagramIssueLifeline =>
      'Osallistuja luodaan tai tuhotaan matkan varrella (create tai destroy).';
  @override
  String get diagramIssueMetadata =>
      'Siinä on saavutettavuusteksti, jota muokkain ei säilytä.';
  @override
  String get diagramIssueEdge =>
      'Nuoli on kirjoitettu tyylillä, jota muokkain ei tarjoa.';
  @override
  String get diagramIssueRepeatedDefinition =>
      'Jokin on määritelty kahdesti, kahdella eri tavalla.';
  @override
  String get diagramIssueMessageArrow =>
      'Viesti käyttää nuolta, jota muokkain ei tarjoa.';
  @override
  String get diagramIssueNotePlacement =>
      'Huomautus on osallistujien kohdalla tavalla, jota muokkain ei tarjoa.';
  @override
  String get diagramIssueIdentifier =>
      'Tunnusta ei voi säilyttää sellaisenaan.';
  @override
  String get diagramIssueValue => 'Sektorin arvo ei ole nollaa suurempi.';
  @override
  String get diagramIssueUnknownStatement => 'Muokkain ei tunne tätä lausetta.';
  @override
  String get diagramIssueSyntaxError => 'Mermaid ei osaa lukea tätä riviä.';
  @override
  String get diagramIssueWrongKind => 'Tälle kaaviotyypille ei ole lomaketta.';
  @override
  String get diagramIssueNotEquivalent =>
      'Muokkain ei pystynyt kirjoittamaan tätä kaaviota takaisin täsmälleen '
      'sellaisena kuin se on piirretty.';
  @override
  String get commandNeedDiagramAtCaret =>
      'Vaatii kohdistimen ympyräkaaviossa, vuokaaviossa tai sekvenssikaaviossa';
  @override
  String get commandNeedReadsAloud => 'Vaatii laitteen, joka osaa lukea ääneen';

  // Comics (#1420).
  @override
  String comicPageOf(int page, int pages, int percent) =>
      'Sivu $page/$pages · $percent %';
  @override
  String comicPagesOf(int first, int last, int pages, int percent) =>
      'Sivut $first–$last/$pages · $percent %';
  @override
  String get comicLookTitle => 'Sarjakuvien ulkoasu';
  @override
  String get comicMoreTooltip => 'Lisää tälle sarjakuvalle';
  @override
  String get comicProgressHint => 'Napauta tai vedä siirtyäksesi sivulle';
  @override
  String get comicAppliesTo => 'Koskee';
  @override
  String get comicScopeThis => 'Tätä sarjakuvaa';
  @override
  String get comicScopeLibrary => 'Kaikkia tämän kirjaston sarjakuvia';
  @override
  String get comicScopeDevice => 'Kaikkia ulkopuolelta avattuja sarjakuvia';
  @override
  String comicScopeThisHint(String name) =>
      '$name: nämä valinnat koskevat vain tätä.';
  @override
  String get comicScopeLibraryHint =>
      'Lähtökohta jokaiselle tämän kirjaston sarjakuvalle.';
  @override
  String get comicScopeDeviceHint =>
      'Lähtökohta jokaiselle kirjaston ulkopuolelta avatulle sarjakuvalle '
      'tällä laitteella.';
  @override
  String get comicModeTitle => 'Lukeminen';
  @override
  String get comicModePages => 'Yksi sivu kerrallaan';
  @override
  String get comicModeStream => 'Jatkuva virta';
  @override
  String get comicWidthTitle => 'Sivujen leveys';
  @override
  String get comicWidthAutomatic => 'Automaattinen';
  @override
  String get comicWidthCustom => 'Mukautettu';
  @override
  String get comicWidthWindow => 'Koko ikkuna';
  @override
  String get comicWidthHint => 'Kapeammalla näytöllä sivut täyttävät sen.';
  @override
  String get comicAxisTitle => 'Sivut vaihtuvat';
  @override
  String get comicAxisHorizontal => 'Vaakasuunnassa';
  @override
  String get comicAxisVertical => 'Pystysuunnassa';
  @override
  String get comicDirectionTitle => 'Suunta';
  @override
  String get comicDirectionLtr => 'Vasemmalta oikealle';
  @override
  String get comicDirectionRtl => 'Oikealta vasemmalle';
  @override
  String get comicSpreadsTitle => 'Aukeamat';
  @override
  String get comicSpreadsNever => 'Ei koskaan';
  @override
  String get comicSpreadsWide => 'Leveällä näytöllä';
  @override
  String get comicSpreadsAlways => 'Aina';
  @override
  String get comicCoverAloneTitle => 'Kansi yksin';
  @override
  String get comicCoverAloneHint =>
      'Siirtää pareja yhdellä sivulla, jos kaksoissivut eivät osu kohdalleen.';
  @override
  String get comicRecognisedManga =>
      'Tunnistettu mangaksi ComicInfon perusteella';
  @override
  String get comicRecognisedWebtoon => 'Tunnistettu webtooniksi';
  @override
  String get comicRecognisedStrips => 'Sen sivut ovat pitkiä kaistaleita';
  @override
  String get comicUseLibraryLook => 'Käytä kirjaston ulkoasua';
  @override
  String get comicUseDeviceLook =>
      'Käytä ulkopuolelta avattujen sarjakuvien ulkoasua';
  @override
  String get comicLookSubtitle => 'Sivut tai virta, suunta, teema';
  @override
  String comicPageLabel(int page) => 'Sivu $page';
  @override
  String get comicCopyAreaLink => 'Kopioi linkki tähän alueeseen';
  @override
  String get annotationPictureHint =>
      'Kuva tulee muistiinpanoon, tallennettuna liitteiden '
      'kansioon, ja linkki palaa takaisin tänne.';
  @override
  String get annotationPictureFailed =>
      'Tälle merkinnälle ei voitu luoda kuvaa.';

  // Shelf and catalogs (#1523).
  @override
  String get shelfCatalogs => 'Luettelot';
  @override
  String get shelfYourLibrary => 'kirjastosi';
  @override
  String get featureOffCatalogs => 'Pois: vain kirjaston omat kirjat';
  @override
  String get shelfAddCatalog => 'Lisää luettelo';
  @override
  String get shelfNoCatalogs =>
      'Ei vielä luetteloita. Lisää yksi selataksesi sen kirjoja.';
  @override
  String get catalogEdit => 'Muokkaa';
  @override
  String get catalogEditTitle => 'Muokkaa luetteloa';
  @override
  String get catalogRemove => 'Poista';
  @override
  String catalogRemoveTitle(String name) => 'Poistetaanko ”$name”?';
  @override
  String get catalogRemoveBody =>
      'Luettelo poistetaan kirjastosta kaikilla laitteilla ja sen salasana '
      'tältä. Jo ladatut kirjat säilyvät.';
  @override
  String get catalogAddressLabel => 'Luettelon osoite';
  @override
  String get catalogName => 'Nimi';
  @override
  String get catalogPasswordNote =>
      'Salasana pysyy tällä laitteella, järjestelmän suojatussa '
      'tallennustilassa. Luettelon nimi, osoite ja käyttäjä kulkevat '
      'kirjaston mukana: muut laitteet kysyvät vain salasanaa.';
  @override
  String get catalogTry => 'Kokeile';
  @override
  String get catalogAdd => 'Lisää';
  @override
  String get catalogPlainWarning =>
      'Osoite on http://: salasana ja kirjat kulkevat salaamattomina. '
      'Kotiverkossa tai VPN:n yli se on ok.';
  @override
  String catalogFound(String title) => 'OPDS-luettelo ”$title”.';
  @override
  String catalogFoundAccount(String title) =>
      'OPDS-luettelo ”$title”. Se pyytää käyttäjää ja salasanaa.';
  @override
  String get catalogNeedsCredentials =>
      'Luettelo pyytää käyttäjää ja salasanaa.';
  @override
  String get catalogCredentialsRefused =>
      'Luettelo ei hyväksynyt tätä käyttäjää ja salasanaa.';
  @override
  String get catalogNotOpds => 'Osoite vastaa, mutta ei OPDS-luettelolla.';
  @override
  String get catalogNotFound => 'Tässä osoitteessa ei ole mitään.';
  @override
  String get catalogUnreachable => 'Luetteloon ei saatu yhteyttä.';
  @override
  String get catalogAddressEmpty => 'Kirjoita luettelon osoite.';
  @override
  String get catalogAddressScheme =>
      'Osoitteen on alettava http:// tai https://.';
  @override
  String get catalogAddressCredentials =>
      'Älä kirjoita käyttäjää ja salasanaa osoitteeseen: niillä on omat '
      'kenttänsä.';
  @override
  String get catalogAddressInvalid => 'Tämä ei ole verkko-osoite.';
  @override
  String catalogPasswordTitle(String name) => 'Salasana: ”$name”';
  @override
  String catalogPasswordPrompt(String user) =>
      'Tällä laitteella ei vielä ole käyttäjän $user salasanaa. Se jää tänne, '
      'järjestelmän suojattuun tallennustilaan.';
  @override
  String get catalogEnterPassword => 'Anna salasana';
  @override
  String get catalogBack => 'Takaisin';
  @override
  String get catalogSearchHint => 'Hae luettelosta';
  @override
  String get catalogEmpty => 'Täällä ei ole mitään.';
  @override
  String get catalogMoreFailed => 'Seuraavaa sivua ei voitu ladata.';
  @override
  String get catalogStateDrm => 'DRM-suojattu: Niman ei voi avata sitä';
  @override
  String get catalogStateNoFormat => 'Ei muotoa, jonka Niman voi avata';
  @override
  String catalogDownloading(String percent) => 'Ladataan $percent %';
  @override
  String get catalogDownloadingUnknown => 'Ladataan…';
  @override
  String get catalogFormats => 'Muoto';
  @override
  String get catalogFormatNoOpen => 'ei aukea Nimanissa';
  @override
  String catalogFromCatalog(String name) => 'Luettelosta $name';
  @override
  String get catalogDownloadIntoLibrary => 'Lataa kirjastoon';
  @override
  String get tabShelf => 'Kirjat';
  @override
  String get shelfInLibrary => 'Kirjastossa';
  @override
  String shelfFromCatalog(String name) => 'luettelosta $name';
  @override
  String get shelfFromACatalog => 'luettelosta';
  @override
  String get shelfReading => 'Luettavana';
  @override
  String get shelfAll => 'Kaikki';
  @override
  String get shelfFound => 'Löydetyt';
  @override
  String get shelfUnread => 'Lukemattomat';
  @override
  String get shelfRead => 'Luetut';
  @override
  String get shelfComics => 'Sarjakuvat';
  @override
  String get shelfKind => 'Muoto';
  @override
  String get shelfState => 'Lukutila';
  @override
  String get shelfRating => 'Arvosana';
  @override
  String get shelfRatingAny => 'Mikä tahansa arvosana';
  @override
  String get shelfRated => 'Arvosanalla';
  @override
  String get shelfUnrated => 'Ilman arvosanaa';
  @override
  String shelfStarsAtLeast(int stars) => '$stars tähteä tai enemmän';
  @override
  String shelfStars(int stars) =>
      stars == 1 ? '1 tähti viidestä' : '$stars tähteä viidestä';

  @override
  String shelfChapters(int count) => '$count lukua';
  @override
  String get shelfWithReview => 'Arvostelulla';
  @override
  String get shelfWithHighlights => 'Korostuksilla';
  @override
  String get shelfOrigin => 'Alkuperä';
  @override
  String get shelfOriginAny => 'Mikä tahansa alkuperä';
  @override
  String get shelfInFolderOnly => 'Vain kansiossa';
  @override
  String get shelfAuthor => 'Kirjoittaja';
  @override
  String get shelfAuthorAny => 'Kuka tahansa kirjoittaja';
  @override
  String get shelfSeries => 'Sarja';
  @override
  String get shelfSeriesAny => 'Mikä tahansa sarja';
  @override
  String get shelfFindName => 'Etsi nimeä';
  @override
  String get shelfYourRating => 'Arviosi';
  @override
  String get shelfRatingHint =>
      'Poista arvio napauttamalla valittua tähteä uudelleen';
  @override
  String get shelfReview => 'Arvostelu';
  @override
  String get shelfReviewHint => 'Mitä pidit siitä?';
  @override
  String get shelfReviewWhere =>
      'Säilytetään kirjan merkintämuistiinpanon alussa';
  @override
  String shelfReadOn(String date) => 'Luettu $date';
  @override
  String get shelfMarkRead => 'Merkitse luetuksi';
  @override
  String get shelfMarkUnread => 'Merkitse lukemattomaksi';
  @override
  String get shelfReadAgain => 'Lue uudelleen alusta';
  @override
  String get shelfBookDetails => 'Tietoja kirjasta';
  @override
  String get shelfVerdictFailed => 'Kirjan muistiinpanoa ei voitu kirjoittaa';
  @override
  String get shelfSaveCopy => 'Tallenna kopio…';
  @override
  String shelfBatchFailed(int failed, int total) =>
      'Epäonnistui: $failed/$total kirjaa';
  @override
  String get shelfTrashOff =>
      'Korisi on pois päältä: täältä poistettua kirjaa ei voisi palauttaa';
  @override
  String get shelfOpenPlace => 'Avaa kohta';
  @override
  String get shelfSearch => 'Hae kirjoista';
  @override
  String get shelfSearchHint => 'Nimeke tai kirjoittaja';
  @override
  String get shelfSort => 'Lajitteluperuste';
  @override
  String get shelfSortLastRead => 'Viimeksi luettu';
  @override
  String get shelfSortUnread => 'Lukemattomat ensin';
  @override
  String get shelfSortTitle => 'Nimeke';
  @override
  String get shelfSortAdded => 'Lisäyspäivä';
  @override
  String get shelfSortChapters => 'Luvut';
  @override
  String get shelfFilters => 'Suodattimet';
  @override
  String get shelfClearFilters => 'Tyhjennä suodattimet';
  @override
  String get shelfNoBooks =>
      'Kirjoja ei vielä ole. Kirjaston EPUB-, PDF- ja sarjakuvatiedostot '
      'näkyvät tässä.';
  @override
  String get shelfNoMatch => 'Mikään kirja ei vastaa näitä suodattimia.';
  @override
  String get shelfLoadFailed => 'Kirjoja ei voitu lukea.';
  @override
  String get catalogStorageFull => 'Laitteessa ei ole enää tilaa.';
  @override
  String get catalogStorageFailed => 'Kirjaston kansioon ei voi kirjoittaa.';
  @override
  String get catalogDownloadNotBook => 'Luettelo ei lähettänyt kirjaa.';
  @override
  String catalogDownloadFailed(String title, String reason) =>
      '”$title” ei latautunut. $reason';
  @override
  String get booksFolderDefault => 'Kirjat';
  @override
  String get unknownAuthorFolder => 'Tuntematon kirjoittaja';
  @override
  String get catalogDownloadFolderTitle => 'Ladattujen kirjojen kansio';
  @override
  String get catalogDownloadFolderHint =>
      'Kirjat tallennetaan tänne, yksi kansio kirjoittajaa kohden.';
  @override
  String get catalogReadOnline => 'Lue verkossa';
  @override
  String get catalogPageNotPicture => 'Luettelo ei lähettänyt kuvaa.';
  @override
  String get catalogPagesNotListed =>
      'Luettelo ei lähettänyt tämän sarjakuvan sivulistaa.';
  @override
  String get catalogPublicTitle => 'Julkiset luettelot';
  @override
  String get catalogPublicAdded => 'Lisätty';
  @override
  String get catalogPublicGutenberg =>
      'Ilmaisia tekijänoikeusvapaita kirjoja monilla kielillä';
  @override
  String get catalogPublicTextos =>
      'Ilmaisia kirjallisuuden klassikoita espanjaksi';
  @override
  String get catalogPublicWolneLektury =>
      'Ilmaista puolalaista kirjallisuutta ja koulun lukemistoa';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertFormat => 'Muoto';
  @override
  String get convertHow => 'Tapa';
  @override
  String get convertWhere => 'Minne';
  @override
  String get convertHowBooks => 'Tapa kirjoille';
  @override
  String get convertHowFile => 'Yksi tiedosto muistiinpanoa kohden';
  @override
  String get convertHowFileDetail => 'Alikansiot säilyvät';
  @override
  String get convertHowBook => 'Yksi kirja';
  @override
  String get convertHowBookDetail => 'Jokainen muistiinpano on luku';
  @override
  String get convertHowZip => 'Kaikki yhdessä zip-tiedostossa';
  @override
  String get convertHowZipDetail => 'Yksi lähetettävä tiedosto';
  @override
  String get convertHowOnePdf => 'Yksi PDF';
  @override
  String get convertHowOnePdfDetail =>
      'Jokainen muistiinpano uudella sivulla, ensin sisällys';
  @override
  String get convertReasonPdfTooLarge =>
      'Muistiinpanot ovat liian suuria yhteen PDF:ään. Tee zip.';
  @override
  String get convertPerChapterBooks => 'Kansio jokaiselle kirjalle';
  @override
  String get convertWhereOutsideFiles =>
      'Uuteen kansioon, valitsemaasi paikkaan';
  @override
  String get convertWhereOutsideMixed =>
      'Vain muistiinpanojen tiedostot; kirjat ja verkkosivut muuttuvat '
      'kirjaston muistiinpanoiksi';
  @override
  String convertWhereLibraryAt(String folder) =>
      'Kansioon $folder · vaihda napauttamalla';
  @override
  String get convertWhereBeside => 'Alkuperäisten viereen';
  @override
  String get convertWhereBesideDetail => 'Jokainen tulos tiedostonsa viereen';
  @override
  String convertLeftOut(String names) =>
      'Ei muunnettavaa, jätetty pois: $names';
  @override
  String convertKindNotes(int n) => 'Muistiinpanoja: $n';
  @override
  String convertKindBooks(int n) => 'Kirjoja: $n';
  @override
  String convertKindPages(int n) => 'Verkkosivuja: $n';
  @override
  String get convertOriginalsStay => 'Alkuperäiset pysyvät paikoillaan.';
  @override
  String get convertCounting => 'Lasketaan muistiinpanoja…';
  @override
  String get convertNoNotes => 'Täällä ei ole muunnettavaa muistiinpanoa.';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertReasonUnreadable => 'Tiedostoa ei voitu lukea.';
  @override
  String get convertReasonPrint => 'Sivua ei voitu tulostaa.';
  @override
  String get convertReasonOther => 'Tämän tiedoston kanssa meni jokin pieleen.';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertStop => 'Pysäytä';
  @override
  String get convertStopping => 'Pysäytetään…';
  @override
  String get convertPaused => 'Tauolla, kun sovellus on taustalla';
  @override
  String get convertPreparing => 'Valmistellaan…';
  @override
  String get convertBusy => 'Toinen muunnos on jo käynnissä.';
  @override
  String get convertReportDone => 'Muunnos valmis';
  @override
  String get convertReportProblems => 'Joitakin tiedostoja ei muunnettu';
  @override
  String get convertReportStopped => 'Muunnos pysäytetty';
  @override
  String get convertReportNone => 'Mitään ei muunnettu';
  @override
  String convertReportConverted(int n) => 'Muunnettu: $n';
  @override
  String convertReportIn(String place) => 'Sijainti: $place';
  @override
  String convertReportFailed(int n) => 'Ei muunnettu: $n';
  @override
  String convertReportNotReached(int n) => 'Käsittelemättä: $n';
  @override
  String get convertReportDiskFull =>
      'Levy on täynnä, joten loppua ei muunnettu.';
  @override
  String get convertReportNoEngine =>
      'PDF-tulostin on kadonnut, joten loppua ei muunnettu.';
  @override
  String get convertClose => 'Sulje';
  @override
  String get convertNeedsLibrary => 'Avaa kirjasto muuntaaksesi tiedostoja.';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String convertFailed(Object error) => 'Muunnos epäonnistui: $error';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertCommand => 'Muunna…';
  @override
  String get convertLibraryCommand => 'Muunna kirjasto…';
  @override
  String get convertBookCommand => 'Muunna kirja…';
  @override
  String get convertPageCommand => 'Muunna verkkosivu…';

  // The attachment manager (#1580).
  @override
  String get attachmentsTitle => 'Liitteet';
  @override
  String get attachmentsManage => 'Hallitse liitteitä';
  @override
  String get attachmentsManageSubtitle =>
      'Kaikki kirjaston tiedostot, niiden koko ja niitä käyttävät '
      'muistiinpanot';
  @override
  String attachmentsSummary(int count, String size) =>
      count == 1 ? '$count tiedosto, $size' : '$count tiedostoa, $size';
  @override
  String get attachmentsNone => 'Ei vielä liitteitä';
  @override
  String get attachmentsImages => 'Kuvat';
  @override
  String get attachmentsAudio => 'Ääni';
  @override
  String get attachmentsDocuments => 'Asiakirjat';
  @override
  String get attachmentsOther => 'Muut';
  @override
  String get attachmentsUnused => 'Käyttämättömät';
  @override
  String get attachmentsDuplicates => 'Kaksoiskappaleet';
  @override
  String attachmentUsedIn(int notes) => 'Käytössä $notes muistiinpanossa';
  @override
  String attachmentNotes(int notes) =>
      notes == 1 ? '$notes muistiinpano' : '$notes muistiinpanoa';
  @override
  String get attachmentNotUsed => 'Ei käytössä';
  @override
  String attachmentsUnusedSummary(int count, String size) => count == 1
      ? '$count käyttämätön tiedosto, $size'
      : '$count käyttämätöntä tiedostoa, $size';
  @override
  String get attachmentsUnusedNone => 'Kaikki tiedostot ovat käytössä';
  @override
  String get attachmentsUnusedWait =>
      'Kirjastoa luetaan vielä. Käyttämättömät tiedostot näkyvät, kun se on '
      'valmis.';
  @override
  String get attachmentsUnusedBooks =>
      'Kirjat, PDF:t ja sarjakuvat eivät koskaan näy tässä.';
  @override
  String get attachmentNoUse => 'Käyttöä ei löytynyt';
  @override
  String get attachmentsCheckFirst => 'Tarkista ensin';
  @override
  String get attachmentsCheckFirstHint =>
      'Mikään linkki ei osoita tänne, mutta nimi on muistiinpanon tekstissä.';
  @override
  String attachmentNamedIn(String note) => 'Mainittu muistiinpanossa $note';
  @override
  String get attachmentNamedInTrash =>
      'Mainittu roskakorissa olevassa muistiinpanossa';
  @override
  String attachmentsTrashed(int count) => 'Siirretty roskakoriin: $count';
  @override
  String attachmentsDeleteTitle(int count, String size) => count == 1
      ? 'Poistetaanko $count tiedosto pysyvästi ($size)?'
      : 'Poistetaanko $count tiedostoa pysyvästi ($size)?';
  @override
  String get attachmentsDeleteBody =>
      'Roskakori on pois päältä tässä kirjastossa, joten niitä ei voi '
      'palauttaa. Muistiinpanojen vanhempia versioita ei tarkisteta: jokin '
      'niistä voi yhä mainita ne.';
  @override
  String attachmentsKept(int count) =>
      'Säilytetty, koska jokin käyttää niitä: $count';
  @override
  String get attachmentsNotSaved =>
      'Avointa muistiinpanoa ei voitu tallentaa, joten mitään ei siirretty.';
  @override
  String attachmentsDuplicatesSummary(int groups, String size) => groups == 1
      ? '$groups ryhmä, vapautettavissa $size'
      : '$groups ryhmää, vapautettavissa $size';
  @override
  String get attachmentsDuplicatesHint =>
      'Samankokoiset tiedostot luetaan ja niitä verrataan.';
  @override
  String get attachmentsDuplicatesFind => 'Etsi kaksoiskappaleet';
  @override
  String attachmentsDuplicatesReading(int done, int total) =>
      'Luetaan tiedostoja: $done / $total';
  @override
  String get attachmentsDuplicatesNone => 'Yksikään tiedosto ei toistu';
  @override
  String attachmentIdentical(int count, String size) =>
      '$count samanlaista tiedostoa, kukin $size';
  @override
  String get attachmentKeepOne => 'Säilytä yksi';
  @override
  String get attachmentsKeepOneHint =>
      'Muita kopioita käyttävät muistiinpanot ohjataan säilytettävään, ja '
      'kopiot siirretään roskakoriin.';
  @override
  String get attachmentsStayTitle => 'Jotkin kopiot jäävät';
  @override
  String get attachmentUsedElsewhere => 'Käytössä muistiinpanojen ulkopuolella';
  @override
  String get attachmentNameUnsure => 'Nimeä ei voi hakea';
  @override
  String get attachmentsUnusedUnread =>
      'Kaikkia tiedostoja ei voitu lukea, joten ei tiedetä, mitkä ovat '
      'käyttämättömiä. Mitään ei siirretty.';
  @override
  String attachmentFrees(String size) => 'Vapauttaa $size';
  @override
  String get attachmentStayLink => 'Linkkiä tiedostoon ei voitu muuttaa';
  @override
  String get attachmentStayNamed => 'Nimi on yhä jossakin tekstissä';
  @override
  String get attachmentStayChanged => 'Se ei ole enää sama tiedosto';
  @override
  String get attachmentStayFile => 'Tiedostoa ei voitu siirtää';
  @override
  String attachmentsUndoLeft(int count) => 'Ei voitu palauttaa: $count';
  @override
  String attachmentsUnread(int count) => 'Ei voitu lukea: $count';

  @override
  String get renameRulesTitle => 'Nimeä uudelleen säännöillä';

  @override
  String get renameRulesHint => 'Säännöt käytetään ylhäältä alas.';

  @override
  String get renameRulesRecipe => 'Resepti';

  @override
  String get renameRulesRecipeDateFirst => 'Päivämäärä ensin';

  @override
  String get renameRulesRecipeNumbered => 'Numeroituna järjestyksessä';

  @override
  String get renameRulesRecipeAuthorFirst => 'Tekijä ensin';

  @override
  String get renameRulesRecipeNone => 'Ei sääntöjä';

  @override
  String get renameRulesRecipeSave => 'Tallenna reseptiksi';

  @override
  String get renameRulesRecipeDelete => 'Poista resepti';

  @override
  String get renameRulesRuleClean => 'Siisti';

  @override
  String get renameRulesRuleDate => 'Päivämäärä';

  @override
  String get renameRulesRuleCase => 'Isot kirjaimet';

  @override
  String get renameRulesRuleNumber => 'Numerointi';

  @override
  String get renameRulesCleanUnderscores => 'Alaviivat välilyönneiksi';

  @override
  String get renameRulesCleanSpaces => 'Ylimääräiset välilyönnit';

  @override
  String get renameRulesCleanCopies => 'Kopioiden ”(1)”';

  @override
  String get renameRulesCleanAccents => 'Aksentit';

  @override
  String get renameRulesDateFormat => 'Kirjoita se näin';

  @override
  String get renameRulesDateNone => 'Poista se';

  @override
  String get renameRulesPlace => 'Missä';

  @override
  String get renameRulesPlaceStart => 'Alussa';

  @override
  String get renameRulesPlaceEnd => 'Lopussa';

  @override
  String get renameRulesPlaceStay => 'Siinä missä on';

  @override
  String get renameRulesCaseSentence => 'Ensimmäinen kirjain isolla';

  @override
  String get renameRulesCaseTitle => 'Jokainen Sana Isolla';

  @override
  String get renameRulesCaseLower => 'kaikki pienellä';

  @override
  String get renameRulesCaseUpper => 'KAIKKI ISOLLA';

  @override
  String get renameRulesFindBroken => 'Lauseke ei ole valmis: sääntö odottaa.';

  @override
  String get renameRulesTooSlow => 'Lauseke kestää liian kauan: muuta sitä.';

  @override
  String get renameRulesNumberFrom => 'Aloita luvusta';

  @override
  String get renameRulesNumberDigits => 'Numeroita';

  @override
  String get renameRulesTwins => 'Jos kahdesta tiedostosta tulisi samanniminen';

  @override
  String get renameRulesTwinsNumber => 'Lisää 2, 3…';

  @override
  String get renameRulesTwinsLeave => 'Pidä vanha nimi';

  @override
  String get renameRulesTwinNumbered => 'Nimi varattu: numeroitu';

  @override
  String get renameRulesTwinLeft => 'Nimi varattu: ennallaan';

  @override
  String renameRulesLinksFollow(int count) => 'Mukana seuraavat linkit: $count';

  @override
  String get renameRulesNothing => 'Mikään nimi ei muutu';

  @override
  String renameRulesDone(int count) => 'Nimetty uudelleen: $count';

  @override
  String get renameRulesUndoAll => 'Kumoa kaikki';

  @override
  String get renameRulesUndone => 'Nimet ovat taas ennallaan.';

  @override
  String get renameRulesRules => 'Säännöt';

  @override
  String get renameRulesExample => 'Esimerkistä';

  @override
  String get renameRulesExampleHint =>
      'Kirjoita yksi nimi haluamallasi tavalla: Niman löytää säännöt, '
      'jotka antavat sen.';

  @override
  String get renameRulesExampleAnother => 'Toinen esimerkki';

  @override
  String get renameRulesExampleFound => 'Löydetyt säännöt';

  @override
  String get renameRulesExampleNone =>
      'Mikään sääntö ei anna tätä nimeä: se koskee vain tätä tiedostoa.';

  @override
  String get renameRulesExampleEdit => 'Muokkaa sääntöjä';

  @override
  String get renameRulesEmpty =>
      'Ei sääntöjä: valitse resepti tai lisää sääntö.';

  // The sync server and the encryption on the device.
  @override
  String get srvBackend => 'Niman-palvelin';
  @override
  String get srvPreview =>
      'Niman-palvelin on uusi: se toimii, mutta sitä vielä kokeillaan. '
      'Tiedostosi pysyvät jokaisella laitteella kuten aina; pidä niistä '
      'varmuuskopio.';
  @override
  String get srvAddress => 'Osoite tai linkki';
  @override
  String get srvAddressAbout =>
      'Oman palvelimesi osoite tai saamasi linkki: kutsu tai toisella '
      'laitteellasi tehty linkki.';
  @override
  String get srvContinue => 'Jatka';
  @override
  String get srvSetupAbout =>
      'Tämä palvelin on uusi. Käynnistyessään se näytti käyttöönottokoodin: '
      'se, joka syöttää koodin, omistaa palvelimen.';
  @override
  String get srvSetupCode => 'Käyttöönottokoodi';
  @override
  String get srvYourName => 'Nimesi, sellaisena kuin muut sen näkevät';
  @override
  String get srvRecoverAbout =>
      'Tämä palvelin on jo käytössä. Pääset sisään tällä laitteella tekemällä '
      'linkin toisella laitteellasi (Synkronointi, ”Laitteesi”, ”Lisää '
      'laite”) tai syöttämällä palautuskoodisi tähän.';
  @override
  String srvInvited(String from, String title) =>
      '$from jakaa kanssasi kohteen ”$title”';
  @override
  String get srvJoinMerges =>
      'Tämän kirjaston ja palvelimen sisältö yhdistetään. Mitään ei poisteta: '
      'jos tiedosto eroaa, sinä valitset.';
  @override
  String get srvChooseLibrary => 'Mikä kirjasto';
  @override
  String get srvNewLibrary => 'Tämä kirjasto, uutena palvelimelle';
  @override
  String srvCopiedLibrary(String path) =>
      'Kopio kirjastosta sellaisena kuin se oli: $path';
  @override
  String get srvRecoveryTitle => 'Palautuskoodi';
  @override
  String get srvRecoveryBody =>
      'Muistiinpanosi on salattu, eikä palvelin voi avata niitä. Jos menetät '
      'kaikki laitteesi, tämä koodi on ainoa tie takaisin. Kirjoita se '
      'paperille; se, jolla koodi on, voi lukea kaiken.';
  @override
  String get srvRecoveryKept => 'Olen kirjoittanut sen muistiin';
  @override
  String get srvRecoveryAbout =>
      'Ainoa tie takaisin, jos menetät kaikki laitteesi';
  @override
  String get srvRecoveryMissing =>
      'Ei vielä kirjoitettu muistiin: ilman sitä menetät laitteidesi mukana '
      'myös palvelimella olevan';
  @override
  String get srvLinkQr => 'Linkki QR-koodina';
  @override
  String get srvRoleOwner => 'Omistaja';
  @override
  String get srvRoleOwnerAbout =>
      'Lukee, kirjoittaa ja päättää, ketkä muut ovat mukana';
  @override
  String get srvRoleEditor => 'Saa kirjoittaa';
  @override
  String get srvRoleEditorAbout => 'Lukee ja muuttaa kaikkea';
  @override
  String get srvRoleReader => 'Saa lukea';
  @override
  String get srvRoleReaderAbout => 'Lukee, eikä voi muuttaa mitään';
  @override
  String get srvPeople => 'Ihmiset';
  @override
  String srvYou(String name) => '$name (sinä)';
  @override
  String get srvThroughLibrary => 'kirjaston kautta';
  @override
  String get srvInvite => 'Kutsu joku';
  @override
  String get srvInviteAbout =>
      'Linkki yhdelle henkilölle, voimassa kolme päivää';
  @override
  String get srvInviteRole => 'Mitä hän saa tehdä?';
  @override
  String srvInviteTitle(String title) => 'Kutsu: ”$title”';
  @override
  String get srvInviteBody =>
      'Lähetä tämä linkki yhdelle henkilölle: se toimii kerran, kolmen päivän '
      'kuluessa. Hän liittää sen Nimaniin kohtaan Synkronointi, '
      'Niman-palvelin.';
  @override
  String get srvChangeRole => 'Muuta, mitä hän saa tehdä';
  @override
  String srvRemovePersonTitle(String name) => 'Poistetaanko $name?';
  @override
  String get srvRemovePersonBody =>
      'Tästä lähtien hän ei saa mitään uutta. Se, mikä hänen laitteillaan jo '
      'on, jää sinne.';
  @override
  String get srvLeave => 'Poistu tästä kirjastosta';
  @override
  String get srvLeaveAbout =>
      'Sitä ei enää synkronoida tämän laitteen kanssa. Tiedostosi täällä '
      'säilyvät.';
  @override
  String get srvDevices => 'Laitteesi';
  @override
  String get srvDevicesAbout => 'Lisää uusi tai poista kadonnut';
  @override
  String get srvThisDevice => 'Tämä laite';
  @override
  String get srvUnnamedDevice => 'Nimetön laite';
  @override
  String srvSeen(String when) => 'Viimeksi täällä: $when';
  @override
  String get srvAddDevice => 'Lisää laite';
  @override
  String get srvAddDeviceAbout =>
      'Linkki toiselle laitteellesi, voimassa puoli tuntia';
  @override
  String get srvAddDeviceBody =>
      'Avaa Niman toisella laitteella kohdasta Synkronointi, Niman-palvelin '
      'ja liitä tämä linkki tai osoita sitä kameralla. Se antaa pääsyn '
      'kaikkeen, mitä sinulla on palvelimella: älä lähetä sitä kenellekään.';
  @override
  String get srvRemoveDevice => 'Poista tämä laite';
  @override
  String get srvRemoveDeviceBody =>
      'Se ei enää voi synkronoida, ja avaimesi vaihdetaan. Saat uuden '
      'palautuskoodin: vanha lakkaa toimimasta.';
  @override
  String get srvConnected => 'Yhdistetty';
  @override
  String get srvNotConnected => 'Ei yhteyttä';
  @override
  String get srvSharedFolder => 'Jaettu kansio';
  @override
  String get srvSharedNote => 'Jaettu muistiinpano';
  @override
  String get srvShareAction => 'Jaa…';
  @override
  String get srvShare => 'Jaa';
  @override
  String srvShareTitle(String name) => 'Jaetaanko ”$name”?';
  @override
  String get srvShareFolderBody =>
      'Se pysyy paikallaan kirjastossasi kaikkine sisältöineen. Sitten kutsut '
      'ihmisiä, kunkin lukemaan tai kirjoittamaan.';
  @override
  String get srvShareNoteBody =>
      'Se pysyy paikallaan kirjastossasi, ja sen näyttämät kuvat kulkevat '
      'mukana. Sitten kutsut ihmisiä, kunkin lukemaan tai kirjoittamaan.';
  @override
  String get srvUnshare => 'Lopeta jakaminen';
  @override
  String get srvUnshareAbout =>
      'Kaikki muut menettävät pääsyn; se, mikä heidän laitteillaan jo on, jää '
      'sinne. Omassa kirjastossasi mikään ei muutu.';
  @override
  String get srvPage => 'Palvelimen sivu';
  @override
  String get srvPageAbout =>
      'Palvelimen tila, tilastot ja asetukset selaimessa';
  @override
  String get srvLiveTitle => 'Kirjoita yhdessä reaaliajassa';
  @override
  String get srvLiveAbout =>
      'Kun muistiinpano on auki kahdessa paikassa, kumpikin näkee toisen '
      'kirjaimet ja kohdistimen';
  @override
  String srvLiveWith(String names) => 'Täällä nyt: $names';
  @override
  String get srvReadOnly => 'Voit lukea tätä muistiinpanoa, et muuttaa sitä';
  @override
  String get srvPlainTitle => 'Luettava kopio palvelimella';
  @override
  String get srvPlainAbout =>
      'Palvelin kirjoittaa tiedostot myös kansioon avattavaksi ja '
      'varmuuskopioitavaksi. Palvelimen ylläpitäjä voi lukea ne.';
  @override
  String get srvPlainOff =>
      'Kansio poistetaan palvelimelta, ja kirjasto saa uuden avaimen.';
  @override
  String get srvVersions => 'Palvelimella';
  @override
  String get srvVersionsAbout => 'Versiot kaikilta laitteilta';
  @override
  String get srvDeleted => 'Palvelimella poistetut';
  @override
  String get srvDeletedAbout =>
      'Miltä tahansa laitteelta poistetut tiedostot, palautettavissa';
  @override
  String srvRestored(String path) => 'Palautettu: $path';
  @override
  String get srvEraseBody =>
      'Tiedosto ja kaikki sen versiot poistetaan palvelimelta, eikä kukaan '
      'voi palauttaa niitä.';
  @override
  String get srvNothing => 'Täällä ei ole mitään';
  @override
  String get srvErrorOffline => 'Palvelin ei vastaa.';
  @override
  String get srvErrorNoAccount =>
      'Palvelin ei tunne tätä laitetta, tai ei enää.';
  @override
  String get srvErrorLinkGone =>
      'Tämä linkki on jo käytetty tai liian vanha. Pyydä uusi.';
  @override
  String get srvErrorWrongCode => 'Tämä koodi ei kelpaa, tai ei enää.';
  @override
  String get srvErrorWrongRecovery =>
      'Tämä ei ole tämän palvelimen palautuskoodi.';
  @override
  String get srvErrorAlreadySetUp => 'Tällä palvelimella on jo omistaja.';
  @override
  String get srvErrorAlreadyIn => 'Olet jo mukana.';
  @override
  String get srvErrorLastOwner =>
      'Omistajia on oltava vähintään yksi. Tee ensin jostakusta muusta '
      'omistaja.';
  @override
  String get srvErrorCreating =>
      'Tällä palvelimella vain omistaja voi lisätä kirjastoja. Pyydä kutsu.';
  @override
  String get srvErrorFull => 'Kirjastolla ei ole enää tilaa palvelimella.';
  @override
  String get srvErrorSharedAlready =>
      'Jokin sen sisällä on jo jaettu. Lopeta ensin sen jakaminen.';
  @override
  String get srvErrorRights => 'Et voi tehdä tätä täällä.';
  @override
  String get srvErrorVersion =>
      'Sovelluksen ja palvelimen versiot ovat liian kaukana toisistaan. '
      'Päivitä vanhempi.';
  @override
  String get srvErrorNotAServer => 'Tässä osoitteessa ei ole Niman-palvelinta.';
  @override
  String srvErrorOther(String why) => 'Se ei onnistunut: $why';
  @override
  String get sealTitle => 'Salaus tällä laitteella';
  @override
  String get sealAbout =>
      'Tämän kirjaston tiedostot on salattu tällä laitteella, ja vain Niman '
      'avaa ne, salasanalla.';
  @override
  String get sealAboutOthers =>
      'Muut ohjelmat eivät enää voi avata niitä täällä, ja tiedostojen ja '
      'kansioiden nimet voi yhä lukea. Muut laitteesi ja palvelin eivät muutu.';
  @override
  String get sealAboutForget =>
      'Ilman salasanaa kukaan ei voi enää avata näitä tiedostoja. Kirjoita se '
      'muistiin.';
  @override
  String get sealAboutLess =>
      'Widgetit eivät näytä mitään tästä kirjastosta, eivätkä muistutukset '
      'kerro, mitä ne koskevat.';
  @override
  String get sealAgain => 'Salasana uudelleen';
  @override
  String get sealDiffer => 'Salasanat eivät ole samat.';
  @override
  String get sealShort => 'Käytä vähintään 8 merkkiä.';
  @override
  String get sealWrong => 'Tämä ei ole oikea salasana.';
  @override
  String get sealKeep => 'Avaa kysymättä tällä laitteella';
  @override
  String get sealKeepAbout =>
      'Järjestelmä säilyttää avaimen. Se, joka voi käyttää tätä laitetta, voi '
      'avata kirjaston.';
  @override
  String get sealStart => 'Salaa kirjasto';
  @override
  String get sealWorking => 'Salataan tiedostoja';
  @override
  String get sealOpening => 'Poistetaan salausta';
  @override
  String get sealWait =>
      'Pidä Niman auki. Jos tämä keskeytyy, mitään ei menetetä: se jatkuu, '
      'kun kirjasto seuraavan kerran avataan.';
  @override
  String sealProgress(String done, String all) => '$done/$all tiedostoa';
  @override
  String get sealDone => 'Kirjasto on salattu.';
  @override
  String get sealUndone => 'Kirjasto ei ole enää salattu.';
  @override
  String sealLeft(String files) =>
      'Näitä tiedostoja ei voitu muuttaa, ja ne ovat ennallaan: $files';
  @override
  String sealAsk(String name) => '”$name” on salattu';
  @override
  String get sealOthers => 'Muut kirjastot';
  @override
  String get sealLock => 'Lukitse nyt';
  @override
  String get sealLockAbout =>
      'Sulkee kirjaston ja kysyy salasanan seuraavalla kerralla';
  @override
  String get sealChange => 'Vaihda salasana';
  @override
  String get sealNew => 'Uusi salasana';
  @override
  String get sealChanged => 'Salasana vaihdettiin.';
  @override
  String get sealStop => 'Poista salaus';
  @override
  String get sealStopAbout =>
      'Se, joka voi käyttää tätä laitetta, voi taas lukea tiedostot.';
  @override
  String get sealReminder => 'Muistutus';
  @override
  String get sealReminderAbout => 'Avaa Niman lukeaksesi sen.';
  @override
  String get sealCopied =>
      'Tämä on luettava kopio: siihen tekemäsi muutokset eivät palaa '
      'kirjastoon.';
  @override
  String srvOutside(String files) =>
      'Sen muistiinpanot näyttävät tiedostoja, jotka eivät ole siinä: $files. '
      'Ne, joille jaat sen, eivät näkisi niitä.';
  @override
  String get srvBringIn => 'Siirrä ne siihen ja jaa';
  @override
  String get srvShareWithout => 'Jaa ilman niitä';
  @override
  String srvMoveIn(String folder) =>
      '”$folder” on jaettu: kaikki siinä olevat näkevät sen, mitä siirrät '
      'sinne.';
  @override
  String srvMoveOut(String folder) =>
      '”$folder” on jaettu: se, minkä siirrät siitä pois, katoaa niiltä, '
      'joille jaat sen.';
  // End of the sync server.
}
