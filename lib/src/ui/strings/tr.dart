// The Turkish strings.
//
// One class per locale file; see `base.dart` for the contract and
// `strings.dart` for the facade the app calls.
// ignore_for_file: public_member_api_docs, unnecessary_library_directive
library;

import 'package:niman/src/holidays/holiday.dart';
import 'package:niman/src/ui/strings/base.dart';

final class TurkishStrings extends Strings {
  const new();

  @override
  List<String> get monthNames => const [
    'Ocak',
    'Şubat',
    'Mart',
    'Nisan',
    'Mayıs',
    'Haziran',
    'Temmuz',
    'Ağustos',
    'Eylül',
    'Ekim',
    'Kasım',
    'Aralık',
  ];
  @override
  List<String> get monthNamesShort => const [
    'Oca',
    'Şub',
    'Mar',
    'Nis',
    'May',
    'Haz',
    'Tem',
    'Ağu',
    'Eyl',
    'Eki',
    'Kas',
    'Ara',
  ];
  @override
  List<String> get weekdayNames => const [
    'Pazartesi',
    'Salı',
    'Çarşamba',
    'Perşembe',
    'Cuma',
    'Cumartesi',
    'Pazar',
  ];
  @override
  List<String> get weekdayNamesShort => const [
    'Paz',
    'Sal',
    'Çar',
    'Per',
    'Cum',
    'Cmt',
    'Pzr',
  ];

  // Settings: editor toggles.
  @override
  String get trashTitle => 'Çöp kutusu';
  @override
  String get trashOpenTitle => 'Çöp kutusunu aç';
  @override
  String get trashUseTitle => 'Çöp kutusunu kullan';
  @override
  String get trashSubtitle => 'Kapalıyken silme işlemi kalıcıdır';
  @override
  String get trashAutoEmptyTitle => 'Çöp kutusunu otomatik boşalt';
  @override
  String get trashAutoEmptySubtitle =>
      'Kütüphane açıldığında daha eski silmeler kalıcı olarak gider';
  @override
  String trashAutoEmptyValue(int days) =>
      days == 0 ? 'Hiçbir zaman' : '$days gün';
  @override
  String get debugLogsTitle => 'Hata ayıklama kayıtları';
  @override
  String get debugLogsSubtitle => 'Uygulama olaylarını bellek tamponuna yazar';
  @override
  String get lineNumbersTitle => 'Satır numaraları';
  @override
  String get lineNumbersSubtitle =>
      'Düzenleyicide satır numarası sütununu gösterir';
  @override
  String get readableLineLengthTitle => 'Okunabilir satır uzunluğu';
  @override
  String get readableLineLengthSubtitle =>
      'Notun metnini pencerenin tüm genişliği yerine ortalanmış bir sütunda '
      'tut';
  @override
  String get noteColumnWidthTitle => 'Sütun genişliği';
  @override
  String get noteColumnWidthSubtitle =>
      'Not sütununun genişliği; varsayılan 100%';
  @override
  String get keyboardOnOpenTitle => 'Açılışta klavye';
  @override
  String get keyboardOnOpenSubtitle =>
      'Not açılır açılmaz klavyeyi gösterir. Kapalıyken ilk dokunuşta.';
  @override
  String get editorKindSource => 'Markdown kaynağı';
  @override
  String get editorKindWysiwyg => 'WYSIWYG';
  @override
  String get editorKindSourceSubtitle =>
      '# ve ** gibi simgeleriyle birlikte metin';
  @override
  String get editorKindWysiwygSubtitle =>
      'Biçimlendirilmiş metin, yerinde düzenlenir';
  @override
  String get editorKindLastOn => 'En az bir düzenleyici açık kalmalı';
  @override
  String get settingsFolderToCreate => 'oluşturulacak';
  @override
  String get settingsFolderOnUse =>
      'Eksik bir klasör, ilk kez gerektiğinde oluşturulur.';
  @override
  String get settingsFolderIsFile => 'Bu adda bir dosya var';
  @override
  String get settingsFolderUnreadable => 'Okunamıyor';
  @override
  String get settingsSearchHint => 'Ayarlarda ara';
  @override
  String settingsSearchResults(int count) =>
      count == 1 ? '1 ayar bulundu' : '$count ayar bulundu';
  @override
  String get settingsSearchNothing =>
      'Bu adda bir ayar yok. Daha kısa bir kelime deneyin ya da şunu açın:';
  @override
  String get settingsSearchFeaturesHint => 'Açabileceğiniz her şey';
  @override
  String get settingsWordsThemes =>
      'karanlık, açık, koyu tema, gece modu, renkler';
  @override
  String get settingsWordsTextSize =>
      'büyük yazı, küçük yazı, yakınlaştırma, büyütme, büyük harfler';
  @override
  String get settingsWordsSpelling =>
      'imla, yazım hataları, hatalar, kırmızı alt çizgi';
  @override
  String get settingsWordsSync =>
      'yedekleme, yedek, bulut, parola, şifre, hesap, diğer cihazlar';
  @override
  String get settingsWordsShortcuts =>
      'tuşlar, tuş birleşimleri, kısayol tuşları';
  @override
  String get settingsWordsFolders => 'yol, konum, dosyalar nereye kaydedilir';
  @override
  String get settingsWordsClock => 'saat, zaman';
  @override
  String get settingsWordsTray =>
      'simge durumuna küçültme, arka plan, simge, kapatma düğmesi';
  @override
  String get settingsWordsFeatures =>
      'hazır ayar, açma, kapatma, gizleme, sadeleştirme';
  @override
  String get settingsWordsAbout =>
      'hakkında, sürüm, bilgi, yardım, sorun bildirme';
  @override
  String get settingsWordsProperties => 'üst veri, başlık, alanlar';
  @override
  String get settingsWordsOcr => 'tarama, fotoğraf, resimdeki yazı';
  @override
  String get settingsWordsTranscription =>
      'ses, dikte, konuşmayı yazıya çevirme, kayıt';
  @override
  String get settingsWordsTrash =>
      'kurtarma, geri yükleme, silinen notlar, eski sürümler';
  @override
  String get settingsWordsReminders => 'bildirimler, uyarılar, alarm';
  @override
  String get settingsWordsNavigation =>
      'alt çubuk, sekmeler, menü, başlangıç sayfası';
  @override
  String get settingsWordsStudy =>
      'bilgi kartları, aralıklı tekrar, desteler, tekrar';
  @override
  String get settingsWordsIndex => 'onarma, eksik notlar, arama bulamıyor';
  @override
  String get settingsWordsDictionaries =>
      'anlam, tanım, kelime arama, kelime dağarcığı';
  @override
  String get settingsToggleOn => 'Açık';
  @override
  String get settingsToggleOff => 'Kapalı';
  @override
  String settingTurnOnFirst(String setting) => 'Önce “$setting” ayarını açın';
  @override
  String get switchToWysiwygTooltip => 'WYSIWYG düzenleyicisine geç';
  @override
  String get switchToSourceTooltip => 'Markdown kaynağına geç';
  @override
  String get switchToSourceLabel => 'Kaynak';
  @override
  String get switchToWysiwygLabel => 'WYSIWYG';
  @override
  // Settings: the section headings the list is grouped under.
  @override
  String get settingsSectionAppearance => 'Görünüm ve okuma';
  @override
  String get settingsSectionEditor => 'Düzenleyici';
  @override
  String get settingsEditorLook => 'Düzenleyicinin görünümü';
  @override
  String get settingsEditorTidy => 'Markdown düzenleme';
  @override
  String get settingsSectionReminders => 'Hatırlatıcılar';
  @override
  String get keyboardShortcutsTitle => 'Klavye kısayolu';

  // Settings home (issue #104): the groups the areas sit under.
  @override
  String get settingsGroupApp => 'App';
  @override
  String settingsGroupLibrary(String name) => 'Kütüphane $name';
  @override
  String get settingsGroupLibraryHint => 'yalnızca bu kütüphaneye uygulanır';
  @override
  String get settingsGroupAppHint => 'tüm kütüphanelere uygulanır';
  @override
  String get settingsAreaGeneral => 'Genel';
  @override
  String settingsGeneralHint({required bool tray}) =>
      tray ? 'Dil, bildirim alanı, güncellemeler' : 'Dil, güncellemeler';
  @override
  String get settingsAreaHelp => 'Yardım ve bilgi';
  @override
  String get settingsHelpHint =>
      'Komutlar, Markdown kopya kâğıdı, değişiklik geçmişi, teşhis';
  @override
  String get settingsAppearanceHint => 'Metin, kitaplar, çizgi romanlar';
  @override
  String get settingsSectionDiagnostics => 'Teşhis';
  @override
  String get settingsAreaJournal => 'Günlük ve takvim';
  @override
  String get settingsJournalHint => 'Girdiler, etkinlikler, hatırlatıcılar';
  @override
  String get settingsAreaIndex => 'Dizin ve arama';
  @override
  String get settingsIndexHint => 'PDF’ler ve kitaplar, dizin onarımı';
  @override
  String get settingsSectionSearchMisses => 'Arama bir notu bulamazsa';
  @override
  String get reindexSubtitle =>
      'Notları diskten yeniden okur. Önce bunu deneyin.';
  @override
  String get rebuildIndexSubtitle => 'Sıfırdan başlar. Notlara dokunulmaz.';
  @override
  String get settingsAreaTransfer => 'İçe aktar, dönüştür, dışa aktar';
  @override
  String get settingsSectionImport => 'İçe aktarma';
  @override
  String get settingsSectionConvert => 'Dönüştürme';
  @override
  String get settingsSectionCalendars => 'Takvimler';
  @override
  String get settingsScopeDevice => 'yalnızca bu cihazda';
  @override
  String get settingsScopeLibrary => 'bu kütüphane için, tüm cihazlarda';

  // Settings home rows.
  @override
  String get settingsAreaFolders => 'Klasörler ve yollar';
  @override
  String get settingsAreaTrashHistory => 'Çöp kutusu ve kronoloji';
  @override
  String get settingsAreaKeyboardDisabled =>
      'Bağlı fiziksel bir klavye gerekli';
  @override
  String get settingsSectionUpdates => 'Güncellemeler';
  @override
  String get autoUpdateTitle => 'Otomatik güncellemeler';
  @override
  String get autoUpdateSubtitle =>
      "GitHub Releases'ı açılışta ve 6 saatte bir kontrol et";
  @override
  String get checkForUpdatesTitle => 'Güncellemeleri kontrol et';
  @override
  String updateAvailableMessage(Object version) => 'Niman $version mevcut';
  @override
  String get updateUpToDate => 'Niman güncel';
  @override
  String get updateNoneFound => 'Henüz yeni sürüm bulunmadı';
  @override
  String get updateCheckFailed => 'Güncelleme kontrolü başarısız';
  @override
  String get updateInstallerStarted => 'Yükleyici başlatıldı';
  @override
  String updateDownloading(Object percent) => 'İndiriliyor… %$percent';
  @override
  String get updateLater => 'Daha sonra';
  @override
  String get updateInstallPermissionTitle =>
      'Güncellemenin yüklenmesine izin verin';
  @override
  String get updateInstallPermissionBody =>
      'Niman kendi güncellemelerini yükleyebilmeden önce Android bir kez '
      'sorar. Niman için "Bu kaynaktan izin ver" seçeneğini açın ve geri '
      'dönün: yükleme devam eder.';
  @override
  String get updateOpenSettings => 'Ayarları aç';
  @override
  String get updateInstallerFailed => 'Yükleyici açılamadı';
  @override
  String get updateInstallPermissionMissing =>
      'Niman’a uygulama yükleme izni verilene kadar güncelleme '
      'yüklenemez. İndirilen dosya saklandı: İndir, onu yeniden '
      'indirmeden yükler.';
  @override
  String get updateReleasePage => 'Sürüm sayfası';
  @override
  String get updateTestingBuild =>
      'Test sürümleri kendini güncellemez: bir sonrakini elle yükleyin.';
  @override
  String get updateFromAppStore => "App Store, Niman'ı güncel tutar.";
  @override
  String get updateFromReleasePage =>
      "Bilgisayarda Niman kendini güncellemez: yeni sürümü GitHub'dan "
      'indirip bunu kurduğunuz gibi kurun.';
  @override
  String get settingsSpellCheckTitle => 'Yazım denetimi';
  @override
  String get settingsSpellCheckSubtitle =>
      'Yazarken yanlış yazılan kelimeleri altını çizer.';
  @override
  String get spellCheckDictionaryTitle => 'Sözlük';
  @override
  String get spellCheckDictionarySystem => 'Sistem varsayılanı';
  @override
  String get spellCheckDictionaryChoiceTitle => 'Sözlükleri seçin';
  @override
  String get spellCheckDictionaryChoiceSubtitle =>
      'Bu kütüphanenin yazıldığı her dili seçin. Kelime seçili sözlüklerden '
      'biri tarafından tanındığında geçer; seçim yoksa sistem karar '
      'verir.';
  @override
  String get spellCheckNoDictionaries => 'Bu sistemde sözlük bulunamadı.';

  // Spelling review (T-PP-09).
  @override
  String get spellCheckTooltip => 'Yazım denetimi';
  @override
  String get spellCheckTitle => 'Yazım';
  @override
  String get spellCheckEmpty => 'Yazım hatası yok.';
  @override
  String get spellLanguageLabel => 'Notun dili';
  @override
  String get spellLanguageAuto => 'Kütüphanenin dilleri';
  @override
  String get spellLanguageMissing =>
      'Bu dil için sözlük yok: not denetlenmiyor.';
  @override
  String get spellCheckUnavailable => 'hunspell bu sistemde kurulu değil.';
  @override
  String get spellCheckNoSuggestions => 'Öneri yok';
  @override
  String spellCheckCount(int count) => '$count incelemeye';
  @override
  String spellCheckLine(int line) => '$line. satır';
  @override
  String get addWordToDictionary => 'Sözlüğe ekle';
  @override
  String get spellCheckIgnore => 'Yok say';

  @override
  String indentWidthValue(int spaces) => '$spaces boşluk';

  // Settings: theme (T-M6-05).
  @override
  String get themeBrightnessTitle => 'Parlaklık';
  @override
  String get themeBrightnessSubtitle => 'Açık, koyu veya cihazın ayarına göre';
  @override
  String get themeBrightnessSystem => 'Sistem';
  @override
  String get themeBrightnessDay => 'Açık';
  @override
  String get themeBrightnessNight => 'Koyu';
  @override
  String get themeTitle => 'Tema';
  @override
  String get themePaletteSystem => 'Sistem';
  // Settings: the themes page (issue #269).
  @override
  String get settingsSectionThemes => 'Temalar';
  @override
  String get themesInUse => 'Kullanımda';
  // Settings: making, renaming, deleting (issue #269).
  @override
  String get themeNewTitle => 'Yeni tema';
  @override
  String get themeNewName => 'Ad';
  @override
  String get themeNewStartFrom => 'Şundan başla';
  @override
  String get themeNewRandom => 'Rastgele renkler';
  @override
  String get themeNameTaken => 'Bu adla bir tema zaten var';
  @override
  String themeDeleteBody(String name) =>
      '“$name” silinsin mi? Renkleri kalıcı olarak kaybolur.';
  @override
  String get themeDuplicate => 'Çoğalt';
  @override
  String get themeMenuTooltip => 'Tema işlemleri';
  // Settings: the theme editor (issue #269).
  @override
  String get themeEdit => 'Düzenle';
  @override
  String get themeEditorTitle => 'Temayı düzenle';
  @override
  String get themeEditorChrome => 'Arayüz';
  @override
  String get themeEditorMarkdown => 'Markdown';
  @override
  String get themeEditorTaskLists => 'Görev listeleri (todo.txt)';
  @override
  String get themeEditorCalendar => 'Takvim';
  @override
  String get calendarNewEvent => 'Yeni etkinlik';
  @override
  String get calendarAdd => 'Ekle';
  @override
  String get calendarEndOptional => 'Bitiş (isteğe bağlı)';
  @override
  String get calendarRemindMe => 'Hatırlat';
  @override
  String calendarRemindBefore(int minutes) => '$minutes dk önce';
  @override
  String get calendarLinePreview => 'Yazılacağı haliyle satır';
  @override
  String get calendarAddEvent => 'Etkinlik ekle';
  @override
  String get calendarOpenInFile => 'calendar.txt içinde aç';
  @override
  String calendarReminderAt(String time) => '$time hatırlatması';
  @override
  String get calendarEndsNever => 'Hiç bitmez';
  @override
  String calendarEndsOn(String date) => '$date tarihinde biter';
  @override
  String get calendarSkipAction => 'Atla';
  @override
  String get calendarScopeEditTitle => 'Yinelenen etkinliği düzenle';
  @override
  String get calendarScopeDeleteTitle => 'Yinelenen etkinliği sil';
  @override
  String get calendarScopeThis => 'Bu etkinlik';
  @override
  String get calendarScopeFollowing => 'Bu ve sonraki etkinlikler';
  @override
  String get calendarScopeAll => 'Tüm etkinlikler';
  @override
  String get calendarEventDay => 'Gün';
  @override
  String get journalCalendarTitle => 'Takvim';
  @override
  String get journalCalendarNewTabTitle => 'Girdileri yeni sekmede aç';
  @override
  String get journalCalendarNewTabSubtitle =>
      'Takvimden açılan bir girdi, açık notun yerini almak yerine kendi '
      'sekmesinde açılır. Telefonda tüm notlar zaten açık kalır.';
  @override
  String get journalEventTimesTitle => 'Etkinlik saatleri';
  @override
  String get journalEventTimesSubtitle =>
      'Dosyada yazıldığı gibi veya kendi saat diliminizde bir saat olarak';
  @override
  String get journalEventTimesWritten => 'Yazıldığı gibi';
  @override
  String get journalEventTimesClock => 'Saat';
  @override
  String get themeEditorRolesHint =>
      'Her renk, dışa aktarılan dosyadaki adı taşır';
  @override
  String get themeEditorDiscardTitle => 'Değişiklikleri geri al';
  @override
  String get themeEditorDiscardBody => 'Değiştirdiğiniz renkler kaydedilmez';
  @override
  String get themeEditorDiscard => 'Geri al';
  @override
  String get themeEditorBadColor => '#RRGGBB kullan';
  // Settings: moving a theme in and out (issue #269).
  @override
  String get themeExport => 'Dışa aktar';
  @override
  String themeExportDone(String where) => 'Tema şuraya aktarıldı: $where';
  @override
  String themeFileFailed(String error) => 'Tema taşınamadı: $error';
  @override
  String get themeImport => 'İçe aktar';
  @override
  String get themeImportInvalid => 'Bu dosya bir Niman teması değil';
  @override
  String themeImportVersion(int version) =>
      'Bu tema daha yeni bir Niman’dan (sürüm $version)';
  @override
  String themeImportBadRole(String role) => 'Dosya “$role” için renk vermiyor';

  // Settings: text size (T-M6-12).
  @override
  String get uiTextScaleTitle => 'Arayüz yazı boyutu';
  @override
  String get uiTextScaleSubtitle =>
      'Ağaç, kartlar ve diyaloglar. Sistem ayarının üstüne';
  @override
  String get noteTextScaleTitle => 'Not yazı boyutu';
  @override
  String get noteTextScaleSubtitle =>
      'Düzenleyici ve önizleme, her zaman senkronize';
  @override
  String get sourceFontTitle => 'Kaynak düzenleyici yazı tipi';
  @override
  String get sourceFontSubtitle =>
      'Kaynak bölmesinin yazı tipi; önizleme notun kendi yazı tipini korur';
  @override
  String get sourceFontMonospace => 'Eşaralıklı';
  @override
  String get sourceFontSansSerif => 'Serifsiz';
  @override
  String get sourceFontSerif => 'Serifli';
  @override
  String get epubLookTitle => 'Kitap görünümü';
  @override
  String get epubLookSubtitle =>
      'EPUB kitaplarının teması, yazı tipi ve metin boyutu, notlardan ayrı';
  @override
  String get epubSameAsApp => 'Uygulamayla aynı';
  @override
  String get epubFontTitle => 'Yazı tipi';
  @override
  String get epubFontSerif => 'Serifli';
  @override
  String get epubFontSans => 'Serifsiz';
  @override
  String get epubFontMono => 'Eş aralıklı';
  @override
  String get epubTextSizeTitle => 'Metin boyutu';
  @override
  String get epubScopeThis => 'Bu kitap';
  @override
  String get epubScopeAll => 'Tüm kitaplar';
  @override
  String get epubScopeThisHint =>
      'Burada değiştirdikleriniz yalnızca bu kitap içindir';
  @override
  String get epubScopeAllHint => 'Kendi seçimi olmayan kitaplar için';
  @override
  String get epubUseSharedLook => 'Tüm kitapların değerlerini kullan';
  @override
  String get epubThemeForAll => 'Bu sekme tüm kitaplar içindir';
  @override
  String get epubTwoPagesTitle => 'Geniş ekranda iki sayfa';
  @override
  String get epubHyphenateTitle => 'Heceleme';
  @override
  String get epubHyphenateMissing => 'Bu kitabın dili için yok';
  @override
  String get epubIndentTitle => 'İlk satır girintisi';
  @override
  String get epubWeightTitle => 'Metin kalınlığı';
  @override
  String get epubWeightOnlyLiterata => 'Yalnızca Literata ile';
  @override
  String get epubTabText => 'Metin';
  @override
  String get epubTabParagraphs => 'Paragraflar';
  @override
  String get epubTabPage => 'Sayfa';
  @override
  String get epubLetterSpacingTitle => 'Harfler arası boşluk';
  @override
  String get epubWordSpacingTitle => 'Sözcükler arası boşluk';
  @override
  String get epubLineSpacingTitle => 'Satır aralığı';
  @override
  String get epubParagraphSpacingTitle => 'Paragraflar arası boşluk';
  @override
  String get epubMarginTitle => 'Kenar boşlukları';
  @override
  String get epubColumnAsNotes => 'Notlar gibi';
  @override
  String get epubJustifyTitle => 'İki yana yaslı metin';
  @override
  String get epubSpacingNone => 'Yok';
  @override
  String get epubResetTab => 'Bu sekmeyi sıfırla';
  @override
  String get epubColumnFull => 'Metin zaten ekranı dolduruyor';

  // Books: reading progress (#1275).
  @override
  String epubProgressBook(int percent, int chapter, int chapters) =>
      'Kitap %$percent · bölüm $chapter/$chapters';
  @override
  String epubProgressTime(String chapter, String book) =>
      'Bölüm ≈ $chapter · Kitap ≈ $book';
  @override
  String readingTimeValue(int hours, int minutes) =>
      hours == 0 ? '$minutes dk' : '$hours sa $minutes dk';
  @override
  String get epubProgressShowBook => 'Kitaptaki ilerlemeyi göster';
  @override
  String get epubProgressShowTime => 'Kalan süreyi göster';
  @override
  String get epubProgressShowChapter => 'Bölümdeki ilerlemeyi göster';
  @override
  String get epubMoreTooltip => 'Bu kitap için daha fazlası';

  @override
  String get epubEditAction => 'Metni düzenle';

  @override
  String get epubEditFromHere => 'Buradan düzenle';

  @override
  String get epubEditPreviousChapter => 'Önceki bölüm';

  @override
  String get epubEditNextChapter => 'Sonraki bölüm';

  @override
  String get epubEditChecking =>
      'Bu kitabın düzenlenip düzenlenemeyeceği denetleniyor…';

  @override
  String get epubEditNeedsLibrary =>
      'Düzenlemek için kitabı kitaplığa ekleyin.';

  @override
  String get epubEditProtected => 'Bu kitap korumalı (DRM): düzenlenemez.';

  @override
  String get epubEditSigned =>
      'Bu kitap yayıncısı tarafından imzalanmış: bir değişiklik imzayı bozar.';

  @override
  String get epubEditUnsupportedZip =>
      'Bu kitabın dosyası güvenli biçimde yeniden yazılamayacak şekilde '
      'yapılandırılmış.';

  @override
  String get epubEditNotABook => 'Bu dosya bir EPUB kitabı değil.';

  @override
  String get epubEditUnreadable => 'Bu kitap denetlenmek üzere okunamadı.';

  @override
  String epubEditLocked(String reason) => 'Salt okunur: $reason';

  @override
  String epubEditChapterLocked(String reason) =>
      'Bu bölüm düzenlenemez: $reason';

  @override
  String epubEditChanged(int count) =>
      count == 0 ? 'Değişiklik yok' : '$count paragraf değişti';

  @override
  String get epubEditDraftKept => 'Taslak bu cihazda saklandı';

  @override
  String epubEditStrip(int count) => 'Kaydedilecek $count paragraf';

  @override
  String get epubEditStripMerged =>
      'Kitap, bu değişiklikleri yazdıktan sonra değişti. Metnin aynı olduğu '
      'yerlerde yeniden uygulandı.';

  @override
  String get epubEditContinue => 'Düzenlemeye devam et';

  @override
  String get epubEditDiscard => 'Geri al';

  @override
  String get epubEditDiscardTitle => 'Değişiklikler geri alınsın mı?';

  @override
  String get epubEditDiscardBody =>
      'Bu kitapta kaydedilmemiş değişiklikler kaybolacak. Bu işlem geri '
      'alınamaz.';

  @override
  String epubEditUnplacedBanner(int count) =>
      'Paragraflarınızdan $count tanesi değişen kitaba yerleştirilemedi';

  @override
  String get epubEditShow => 'Göster';

  @override
  String get epubEditUnplacedTitle => 'Yerleştirilemeyen paragraflar';

  @override
  String get epubEditUnplacedBody =>
      'Kitap, bunları yazdıktan sonra değişti. Siz doğru yere koyana ya da '
      'kapatana kadar burada tutulurlar.';

  @override
  String get epubEditCopy => 'Kopyala';

  @override
  String get epubEditDismiss => 'Kapat';

  @override
  String get epubEditBookChanged =>
      'Kitap, açıldığından beri diskte değişti. Yeniden okunuyor.';

  @override
  String get epubEditLoadFailed => 'Bu bölüm düzenleme için açılamadı.';

  @override
  String epubEditEditorLabel(String chapter) => '$chapter düzenleniyor';

  @override
  String get epubEditLineBreak => 'Paragrafta satır sonu';

  @override
  String get epubEditNewParagraph => 'Yeni paragraf';

  @override
  String get epubEditLeaveTitle => 'Kaydedilmemiş değişikliklerle çıkılsın mı?';

  @override
  String get epubEditLeaveBody =>
      'Değişiklikleriniz henüz kitapta kaydedilmedi. Daha sonra devam etmek '
      'için bunları bu cihazda taslak olarak saklayın ya da atın: atılanlar '
      'geri getirilemez.';

  @override
  String get epubEditLeaveKeep => 'Taslağı sakla ve çık';

  @override
  String get epubEditPreviousChange => 'Önceki değişiklik';

  @override
  String get epubEditNextChange => 'Sonraki değişiklik';

  @override
  String get epubEditNoChangeToShow =>
      'Metinde gösterilecek bir şey yok: kalan değişiklikler sildiğiniz '
      'paragraflardır.';

  @override
  String get epubEditReadTooltip =>
      'Okumaya dön. Değişiklikleriniz bu cihazda taslak olarak kalır.';

  @override
  String get epubEditSaveTooltip =>
      'Değişiklikleri gözden geçirin, sonra kitaba kaydedin';

  @override
  String get epubEditCancelTooltip =>
      'Düzenleyiciden çık. Değişiklik varsa ne yapılacağını siz seçersiniz.';

  @override
  String get epubReplaceTitle => 'Kitapta değiştir';

  @override
  String epubReplaceFound(int hits, int chapters) =>
      '$chapters bölümde $hits sonuç';

  @override
  String epubReplaceChosen(int count) => '$count seçili';

  @override
  String get epubReplaceChooseAll => 'Tüm sonuçları seç';

  @override
  String get epubReplaceScope =>
      'Başlıklarda, paragraflarda, liste öğelerinde, alıntılarda ve '
      'dipnotlarda aranır; tablolarda ve kodda aranmaz.';

  @override
  String epubReplaceButton(int count) => 'Seçilen $count sonucu değiştir';

  @override
  String epubReplaceRow(String before, String after) =>
      '“$before” yerine “$after”';

  @override
  String epubReplaceDone(int count) => 'Değiştirildi: $count.';

  @override
  String epubReplaceLeft(int count) => 'Değiştirilmedi: $count';

  @override
  String get epubReplaceWhyLocked => 'düzenlenemeyen metinde';

  @override
  String get epubReplaceWhyChanged => 'metin bu arada değişti';

  @override
  String get epubReplaceWhyEmpties => 'paragraftan geriye bir şey kalmazdı';

  @override
  String get epubReplaceWhyLink => 'bir bağlantı metinsiz kalırdı';

  @override
  String get epubReplaceWhyUnwritable => 'sözcükler oraya yazılamaz';

  @override
  String get epubReplaceWhyUnopened => 'bölüm açılamadı';

  @override
  String get epubLockBytes => 'metni bayt bayt geri yazılamaz';

  @override
  String get epubLockNotXml => 'bölüm düzgün biçimlendirilmemiş';

  @override
  String get epubLockNoBody => 'bölümün gövdesi yok';

  @override
  String get epubLockNotTraced => 'kitaptaki yeri bulunamadı';

  @override
  String get epubLockSeveralElements => 'kitabın birden çok öğesinden oluşuyor';

  @override
  String get epubLockMergedCells => 'birleştirilmiş hücreli bir tablo';

  @override
  String get epubLockNestedTable => 'tablo içinde tablo';

  @override
  String get epubLockUnevenRows =>
      'satırlarında farklı sayıda hücre bulunan bir tablo';

  @override
  String get epubLockSvg => 'bir vektör çizimi';

  @override
  String get epubLockFormula => 'bir formül';

  @override
  String get epubLockForeign => 'metnin koruyamayacağı bir öğe içeriyor';

  @override
  String get epubLockMissingPicture => 'kitapta olmayan bir resim';

  @override
  String get epubLockCode => 'kod';

  @override
  String get epubLockTerm => 'bir tanım listesindeki terim';

  @override
  String get epubLockCallout => 'bir çağrı kutusu veya diyagram';

  @override
  String get epubLockTextAfterList => 'iç içe listeden sonra gelen sözcükler';

  @override
  String get epubLockFrontMatter => 'frontmatter';

  @override
  String get epubLockHtmlBlock => 'bir HTML bloğu';

  @override
  String get epubLockLinkDefinition => 'bir bağlantı tanımı';

  @override
  String get epubLockColumns => 'sütunlar';

  @override
  String get epubLockAppBlock => 'bir kitabın barındıramayacağı bir blok';

  @override
  String get epubLockContents => 'kitabın içindekiler listesi';

  @override
  String epubFailNotStorable(String what) =>
      'Bir kitap bunu saklayamaz: $what.';

  @override
  String get epubFailNoteAdded =>
      'Dipnot eklenemez: bir bölümün dipnotları kitaba aittir.';

  @override
  String get epubFailNoteStillCited =>
      'Bölüm hâlâ atıf yaparken bir dipnotun metni çıkarıldı.';

  @override
  String get epubFailDanglingNote => 'Var olmayan bir dipnota başvuru var.';

  @override
  String get epubFailTableColumns =>
      'Bir tablonun sütunları eklenemez veya çıkarılamaz.';

  @override
  String get epubFailTableAlignment =>
      'Bir tablonun sütunlarına hizalama verilemez.';

  @override
  String get epubFailTaskBox =>
      'Bir liste öğesine onay kutusu eklenemez veya ondan kaldırılamaz.';

  @override
  String get epubFailKindChange => 'Bir blok bu türde bir blok yapılamaz.';

  @override
  String get epubFailNoPlace => 'Bölümde bu blok için yer yok.';

  @override
  String get epubFailFormatting => 'Bu paragrafın biçimi değiştirilemez.';

  @override
  String get epubFailRunsMerge =>
      'Bunu çıkarmak, iki yandaki metni tek bir paragrafta birleştirirdi.';

  @override
  String get epubFailItemShape =>
      'Bir liste öğesi veya dipnot yalnızca bir blok barındırabilir.';

  @override
  String get epubFailEmptyChapter => 'Bölümde hiç metin kalmazdı.';

  @override
  String get epubFailUnreadable =>
      'Kitabın bir bloğu güvenli biçimde okunamadı.';

  @override
  String get epubFailMismatch => 'Bölüm yazıldığı gibi geri okunamazdı.';

  @override
  String get epubFailMalformed => 'Bölüm düzgün biçimlendirilmemiş olurdu.';

  @override
  String get epubEditElsewhere => 'Bu kitap başka bir yerde düzenleniyor.';

  @override
  String epubReviewTitleIn(int count, String book) =>
      '“$book” içinde $count paragraf değişti';

  @override
  String get epubReviewWorking => 'Değişiklikleriniz okunuyor…';

  @override
  String get epubReviewKindChanged => 'Değişti';

  @override
  String get epubReviewKindReformatted => 'Biçim değişti';

  @override
  String get epubReviewKindAdded => 'Eklendi';

  @override
  String get epubReviewKindRemoved => 'Kaldırıldı';

  @override
  String get epubReviewKindMoved => 'Taşındı';

  @override
  String get epubReviewBefore => 'Önce';

  @override
  String get epubReviewAfter => 'Sonra';

  @override
  String get epubReviewUndo => 'Bu değişikliği geri al';

  @override
  String epubReviewHintFollow(int count) =>
      'Notlarınızdaki $count işaret güncelleniyor';

  @override
  String epubReviewHintLost(int count) =>
      '$count işaret kendi notunda kalıyor, kitapta ona yer kalmıyor';

  @override
  String epubReviewHighlights(int count) => '$count vurgu metni izliyor';

  @override
  String epubReviewAnnotations(int count) => '$count açıklama metni izliyor';

  @override
  String epubReviewBookmarks(int count) => '$count yer imi metni izliyor';

  @override
  String epubReviewLinks(int count) =>
      'Bu kitaba giden $count bağlantı güncelleniyor';

  @override
  String epubReviewLost(int count) =>
      '$count bölümün kitapta artık yeri yok. Vurgusu notta kalıyor.';

  @override
  String epubReviewLostItem(String note, String quote) => '$note: “$quote”';

  @override
  String epubReviewQuotesKept(int count) =>
      'Notlarınızda değiştirdiğiniz $count alıntı olduğu gibi bırakılıyor.';

  @override
  String epubReviewUnread(int count) =>
      '$count not okunamadı. Kaydettiğinizde yeniden denenecek.';

  @override
  String get epubReviewTrash =>
      'Kitap eski hâliyle çöp kutusuna gider; oradan geri yükleyebilirsiniz.';

  @override
  String epubReviewSyncSize(String size) =>
      'Eşitleme dosyanın tamamını yeniden gönderecek ($size).';

  @override
  String get epubReviewNoTrash =>
      'Çöp kutusu kapalı: kitabın eski hâline dönmenin yolu yok.';

  @override
  String get epubReviewNoTrashConfirm => 'Geri dönüşsüz kaydet';

  @override
  String get epubReviewCannot => 'Bu paragraf yazılamaz';

  @override
  String get epubReviewGoTo => 'Paragrafa git';

  @override
  String get epubReviewSave => 'Kitaba kaydet';

  @override
  String get epubReviewDiscardAll => 'Tümünü geri al';

  @override
  String get epubReviewKeepWriting => 'Yazmaya devam et';

  @override
  String get epubCoverMenu => 'Kapağı ayarla…';

  @override
  String get epubCoverTitle => 'Kapağı ayarla';

  @override
  String get epubCoverCurrent => 'Şimdiki kapak';

  @override
  String get epubCoverNew => 'Yeni kapak';

  @override
  String get epubCoverChoose => 'Bir resim seç…';

  @override
  String get epubCoverFromLibrary => 'Kitaplıktan…';

  @override
  String get epubCoverPaste => 'Bir resim yapıştır';

  @override
  String get epubCoverLink => 'Bir resmin adresi';

  @override
  String get epubCoverClipboardEmpty => 'Panoda resim yok.';

  @override
  String get epubCoverNotAPicture =>
      'Bu, Niman’ın okuyabildiği bir resim değil.';

  @override
  String get epubCoverTooLarge => 'Bu resim çok büyük.';

  @override
  String get epubRewriteUnsaved =>
      'Bu kitap düzenleniyor veya kaydedilmemiş değişiklikleri var. Onları '
      'kaydedin veya geri alın, sonra yeniden deneyin.';

  @override
  String get epubRewriteChangedOnDisk =>
      'Bu arada kitap diskte değişti ve hiçbir şey yazılmadı. Yeniden deneyin.';

  @override
  String get epubCoverSet => 'Kapak ayarlandı.';

  @override
  String get epubCoverSetTrash =>
      'Kapak ayarlandı. Kitabın eski hâli çöp kutusunda.';

  @override
  String get epubDetailsMenu => 'Ayrıntıları düzenle…';

  @override
  String get epubDetailsTitle => 'Ayrıntıları düzenle';

  @override
  String get epubDetailsTitleMissing => 'Bir kitabın adı olmalı.';

  @override
  String get epubDetailsAddAuthor => 'Yazar ekle';

  @override
  String get epubDetailsSortedAs => 'Sıralama adı';

  @override
  String get epubDetailsNumber => 'Numara';

  @override
  String get epubDetailsNumberWrong => '3 veya 2.5 gibi bir sayı yazın.';

  @override
  String get epubDetailsYear => 'Yıl';

  @override
  String get epubDetailsYearWrong => 'Yılı rakamla yazın, örneğin 1923.';

  @override
  String get epubDetailsPublisher => 'Yayınevi';

  @override
  String get epubDetailsLanguageWrong =>
      'tr, en veya pt-BR gibi bir dil kodu yazın.';

  @override
  String epubDetailsIdentifier(String id) => 'Tanımlayıcı: $id';

  @override
  String get epubDetailsSubjects => 'Konular';

  @override
  String get epubDetailsAddSubject => 'Konu ekle';

  @override
  String get epubDetailsDescriptionNote =>
      'Bu açıklamada biçimlendirme var; değiştirirseniz kaybolur.';

  @override
  String get epubDetailsSavedTrash =>
      'Kitaba kaydedildi. Kitabın eski hâli çöp kutusunda.';

  @override
  String get epubContentsDamaged =>
      'Bu kitabın içindekiler listesi hatalı bir dosyada, bu yüzden '
      'düzenlenemez.';

  @override
  String get epubContentsEdit => 'İçindekileri düzenle';

  @override
  String get epubContentsNone => 'Bu kitabın içindekiler listesi yok.';

  @override
  String get epubContentsAddHere => 'Buraya bir giriş ekle';

  @override
  String get epubContentsFind => 'Metindeki başlıkları bul';

  @override
  String get epubContentsNoHeadings =>
      'Metinde, içindekilerde zaten olmayan bir başlık yok.';

  @override
  String get epubContentsNote =>
      'Bir girişi kaldırmak bölümü kaldırmaz: metin, vurgular ve bağlantılar '
      'yerinde kalır.';

  @override
  String get epubContentsNotShown =>
      'Okurken gösterilmez: başlığı ya da açacak bir yeri yok.';

  @override
  String get epubContentsFromText => 'Metinden';

  @override
  String get epubContentsDiffers =>
      'Bu kitabın yeni ve eski okuyucular için iki içindekiler listesi var '
      've aynı şeyi söylemiyorlar. Kaydedilince aynı olacaklar.';

  @override
  String get epubContentsOnlyStart =>
      'Bu bölümün içinde hiçbir yer işaretlenemiyor, bu yüzden giriş bölümün '
      'başını açar.';

  @override
  String get epubContentsEmpty =>
      'İçindekiler listesinde en az bir giriş olmalı.';

  @override
  String epubContentsLevel(int level) => '$level. düzey';

  @override
  String get shelfDescriptionMore => 'Daha fazla göster';

  @override
  String get shelfDescriptionLess => 'Daha az göster';

  @override
  String get epubReviewUnplacedNote => 'Yerleştirilmedi: taslağınızda kalıyor';

  @override
  String get epubReviewEmpty => 'Kaydedilecek bir şey yok.';

  @override
  String get epubReviewBroken => 'Değişiklikler gözden geçirilemedi.';

  @override
  String get epubReviewBrokenChanged =>
      'Kitap diskte değişti. Düzenleyiciye dönün: kitap yeniden okunacak.';

  @override
  String get epubSaving => 'Kaydediliyor…';

  @override
  String get epubSaved => 'Kitaba kaydedildi.';

  @override
  String get epubSaveChanged =>
      'Siz yazarken kitap diskte değişti. Değişiklikleriniz yeni metne '
      'uygulandı: gözden geçirip yeniden kaydedin.';

  @override
  String get epubSaveUnverified =>
      'Yeni kitap eskisiyle uyuşmadı, bu yüzden hiçbir şey değişmedi.';

  @override
  String get epubSaveRefused =>
      'Bu kitap artık düzenlenemez, bu yüzden hiçbir şey değişmedi.';

  @override
  String get epubSaveUnwritable =>
      'Kitap yazılamadı: yer veya izin yok. Hiçbir şey değişmedi.';

  @override
  String get epubSaveStale =>
      'Değişiklikler denetlenirken metin değişti. Gözden geçirip yeniden '
      'kaydedin.';

  @override
  String epubSavedNotesFailed(int count) =>
      'Kitap kaydedildi, ancak $count not güncellenemedi.';

  @override
  String get epubSaveTryAgain => 'Yeniden dene';

  @override
  String get epubSaveUnexpected =>
      'Kitap kaydedilemedi. Hiçbir şey değişmedi; ayrıntılar günlükte.';

  @override
  String get epubShowControlsHint => 'Denetimleri göster';
  @override
  String get epubStatusClockTitle => 'Tam ekranda saat';
  @override
  String get epubStatusBatteryTitle => 'Tam ekranda pil';
  @override
  String get epubStatusSubtitle => 'Tam ekranda kitap okurken';

  // Books: read aloud (#1276).
  @override
  String get readAloud => 'Sesli oku';
  @override
  String get readAloudFromHere => 'Buradan sesli oku';
  @override
  String get readAloudStop => 'Okumayı durdur';
  @override
  String get readAloudPrevious => 'Önceki paragraf';
  @override
  String get readAloudNext => 'Sonraki paragraf';
  @override
  String get readAloudPause => 'Duraklat';
  @override
  String get readAloudResume => 'Sürdür';
  @override
  String readAloudSpeed(String speed) => 'Hız $speed';
  @override
  String get readAloudSpeedTitle => 'Hız';
  @override
  String get readAloudVoice => 'Ses';
  @override
  String get readAloudVoiceTitle => 'Ses ve hız';
  @override
  String readAloudVoiceNumber(int n) => 'Ses $n';
  @override
  String get readAloudDefault => 'Varsayılan ses';
  @override
  String get readAloudLanguage => 'Dil';
  @override
  String get readAloudFromBook => 'kitaptan';
  @override
  String get readAloudOnDevice => 'cihazda';
  @override
  String get readAloudNeedsNetwork => 'ağ gerekir';
  @override
  String readAloudListen(String voice) => 'Dinle: $voice';
  @override
  String get readAloudSettings => 'Metin okuma ayarları';
  @override
  String get readAloudBackToVoice => 'Sese dön';
  @override
  String readAloudWhere(String chapter, int paragraph, int paragraphs) =>
      '$chapter · paragraf $paragraph/$paragraphs';
  @override
  String get readAloudPaused => 'Duraklatıldı';
  @override
  String get readAloudDeviceVoice => 'cihaz sesi';
  @override
  String readAloudNoVoiceTitle(String language) => '$language için ses yok';
  @override
  String readAloudNoVoiceBody(String language) =>
      'Bu kitabın dili $language, ancak cihazda bu dil için ses yok. Sistemin '
      'metin okuma ayarlarından bir ses yükleyebilir veya kitabı varsayılan '
      'sesle okutabilirsiniz.';
  @override
  String get readAloudUseDefault => 'Varsayılan sesi kullan';
  @override
  String get readAloudInstallVoice => 'Ses yükle';
  @override
  String get readAloudSample => 'Bu ses böyle okur.';
  @override
  String get readAloudChannel => 'Sesli okuma';

  // Settings: preview mode.
  // Settings: editor formatting.
  @override
  String get linkTypeTitle => 'Bağlantı biçimi';
  @override
  String get linkTypeSubtitle =>
      'Düzenleyicide bağlantı düğmesi neyi yapıştırır';
  @override
  String get linkTypeWikilink => 'Wikilink';
  @override
  String get linkTypeMarkdown => 'Markdown';
  @override
  String get linkUpdateTitle =>
      'Yeniden adlandırma veya taşımadan sonra bağlantıları güncelle';
  @override
  String get linkUpdateSubtitle =>
      'Yeniden adlandırılan veya taşınan bir nota ya da klasöre giden '
      'bağlantılara ne olacağı';
  @override
  String get linkUpdateAutomatic => 'Otomatik';
  @override
  String get linkUpdateAsk => 'Her seferinde sor';
  @override
  String get linkUpdateNever => 'Hiçbir zaman';
  @override
  String get linkUpdateAskTitle => 'Bağlantılar güncellensin mi?';
  @override
  String linkUpdateAskBody(int notes) =>
      'Taşınana bağlanan notlar: $notes. Bağlantıları güncellensin mi?';
  @override
  String get linkUpdateConfirm => 'Güncelle';
  @override
  String get linkUpdateKeep => 'Olduğu gibi bırak';
  @override
  String get newItemLocationTitle => 'Yeni notları ve klasörleri oluştur';
  @override
  String get newItemLocationRoot => 'Kütüphane kökünde';
  @override
  String get newItemLocationOpenNote => 'Açık notun klasöründe';
  @override
  String get indentWidthTitle => 'Girinti genişliği';
  @override
  String get indentWidthSubtitle =>
      'Düzenleyicide her girinti düzeyi için eklenen boşluklar';

  // Settings: language (T-L10N-04).
  @override
  String get languageTitle => 'Dil';
  @override
  String get languageSubtitle => 'Uygulamanın kendisinin yazı dili';
  @override
  String get languageSystem => 'Sistem';
  @override
  String get weekStartTitle => 'Haftanın ilk günü';
  @override
  String get weekStartSubtitle =>
      'Takvimlerin haftaya hangi günle başladığı. Varsayılan olarak sistemin; '
      'burada seçilen gün kitaplığın her cihazında geçerlidir.';
  @override
  String get weekStartSystem => 'Sistem';

  // List note kind (T-TK-02).
  @override
  String get listAddHint => 'Öğe ekle';
  @override
  String get listAddTooltip => 'Öğe ekle';
  @override
  String get listEmpty => 'Henüz öğe yok';
  @override
  String get listDragHandleLabel => 'Öğeyi yeniden sırala';
  @override
  String get shoppingListName => 'Alışveriş listesi';
  @override
  String get checklistName => 'Kontrol listesi';
  @override
  String get shoppingQuantityLabel => 'Miktar';

  // Audio note kind (issue #56).
  @override
  String get audioEmpty => 'Henüz kayıt yok';
  @override
  String get audioRecord => 'Kayda başla';
  @override
  String get audioStop => 'Durdur';
  @override
  String get audioPlay => 'Oynat';
  @override
  String get audioDelete => 'Kaydı sil';
  @override
  String get audioImport => 'Ses dosyası içe aktar';
  @override
  String get audioRecording => 'Kaydediliyor…';
  @override
  String get audioPermissionDenied =>
      'Mikrofon izni reddedildi — kayıt için gerekli.';
  @override
  String get newAudioNoteTitle => 'Yeni sesli not';
  @override
  String get newAudioNoteDefault => 'Kaydım';
  @override
  String get showAudioTooltip => 'Kayıtları göster';
  @override
  String get audioMessageHint => 'Bir not yaz…';
  @override
  String get audioSend => 'Gönder';
  @override
  String get audioRename => 'Kaydı yeniden adlandır';
  @override
  String get audioDescriptionHint => 'Bu kaydı açıkla…';
  @override
  String get audioEditDescription => 'Açıklamayı düzenle';
  @override
  String get audioCopyDescription => 'Açıklamayı kopyala';
  @override
  String get audioDescriptionCopied => 'Açıklama kopyalandı';
  @override
  String get audioDeleteNote => 'Notu sil';
  @override
  String get audioEditNote => 'Notu düzenle';
  @override
  String get audioPause => 'Duraklat';
  @override
  String get audioSpeed => 'Oynatma hızı';
  @override
  String get audioEditTitle => 'Başlığı düzenle';
  @override
  String get audioTitleHint => 'Bu kayda bir başlık ver…';
  @override
  String audioUntitled(int n) => 'Kayıt $n';
  @override
  String get audioMoreActions => 'Diğer işlemler';
  @override
  String get audioDiscardRecording => 'Kaydı at';
  @override
  String get audioPauseRecording => 'Kaydı duraklat';
  @override
  String get audioResumeRecording => 'Kayda devam et';
  @override
  String get audioRecordingPaused => 'Duraklatıldı';
  @override
  String get audioSavingRecording => 'Kaydediliyor…';

  @override
  String get audioSlideUpToLock => 'Kilitlemek için yukarı kaydırın';
  @override
  String get audioPlayFailed => 'Ses çalınamadı';

  // Launcher quick actions (T-SC-02), in the order they are published.
  @override
  String get shortcutQuickNote => 'Hızlı not';
  @override
  String get trayOpen => 'Niman’ı aç';
  @override
  String get trayQuit => 'Çık';
  @override
  String get closeToTrayTitle => 'Bildirim alanına kapat';
  @override
  String get closeToTraySubtitle =>
      'Pencerenin × işareti Niman’ı gizler ve çalışır durumda bırakır, '
      'böylece hatırlatmalar gelmeye devam eder. Çıkış simgenin menüsünden '
      'yapılır.';
  @override
  String get shortcutNewTodo => 'Yeni görev';
  @override
  String get shortcutNewNote => 'Yeni not';
  @override
  String get shortcutNewList => 'Yeni liste';
  @override
  String get shortcutNewAudio => 'Yeni sesli not';
  @override
  String get shortcutToggleSidebar => 'Dosya ağacını göster veya gizle';
  @override
  String get shortcutCloseTab => 'Geçerli notu kapat';
  @override
  String get shortcutReopenTab => 'Kapatılan sekmeyi yeniden aç';
  @override
  String get shortcutNextTab => 'Sonraki açık not';
  @override
  String get shortcutPreviousTab => 'Önceki açık not';
  @override
  String get shortcutNoteBack => 'Geri';
  @override
  String get shortcutNoteForward => 'İleri';
  @override
  String get shortcutEditorSection => 'Düzenleyicide';
  @override
  String get shortcutFormatSection => 'Biçimlendirme';
  @override
  String get shortcutCursorSection => 'İmleç ve seçim';
  @override
  String get cursorWordLeft => 'Sözcük sola';
  @override
  String get cursorWordRight => 'Sözcük sağa';
  @override
  String get cursorRowStart => 'Görünen satırın başı';
  @override
  String get cursorRowEnd => 'Görünen satırın sonu';
  @override
  String get cursorLineStart => 'Satırın başı';
  @override
  String get cursorLineEnd => 'Satırın sonu';
  @override
  String get cursorNoteStart => 'Notun başı';
  @override
  String get cursorNoteEnd => 'Notun sonu';
  @override
  String get cursorParagraphUp => 'Önceki paragraf';
  @override
  String get cursorParagraphDown => 'Sonraki paragraf';
  @override
  String get cursorPageUp => 'Sayfa yukarı';
  @override
  String get cursorPageDown => 'Sayfa aşağı';
  @override
  String get cursorDeleteWordBefore => 'Öndeki sözcüğü sil';
  @override
  String get cursorDeleteWordAfter => 'Sondaki sözcüğü sil';
  @override
  String get cursorDeleteToLineStart => 'Satır başına kadar sil';
  @override
  String get cursorDeleteToLineEnd => 'Satır sonuna kadar sil';
  @override
  String cursorSelect(String what) => 'Seç: $what';
  @override
  String get shortcutFind => 'Bul';
  @override
  String get shortcutReplace => 'Bul ve değiştir';
  @override
  String get shortcutSavingNote =>
      'Değişiklikler otomatik kaydedilir, bu yüzden bir kaydetme '
      'kısayolu yoktur.';

  // Editor status bar.
  @override
  String get noteStatusLoading => 'Yükleniyor…';
  @override
  String get noteStatusSaving => 'Kaydediliyor…';
  @override
  String get noteStatusUnsaved => 'Kaydedilmedi';
  @override
  String get noteStatusSaved => 'Kaydedildi';
  @override
  String get noteStatusError => 'Hata';
  @override
  String get noteStatusSaveFailed => 'Kaydedilemedi · yeniden dene';
  @override
  String get noteSaveFailedSnack =>
      'Bu not kaydedilemedi. Niman yeniden deneyecek.';
  @override
  String get noteStatusGone => 'Diskte yok · yeniden kaydet';
  @override
  String get noteGoneSnack =>
      'Bu not artık diskte yok. Metni burada saklanıyor — yeniden '
      'kaydetmek için duruma dokunun.';
  @override
  String noteHeldSaveFailed(String name) =>
      '"$name" kaydedilemedi. Metni bellekte saklanıyor.';
  @override
  String get noteChangedOnDisk =>
      'Başka bir program bu notu değiştirdi. O sürüm geçmişte saklandı.';
  @override
  String get noteNotText =>
      'Bu dosya bir metin notu değil, bu yüzden Niman onu burada gösteremiyor.';
  @override
  String get noteReadAsWindows1252 =>
      'Bu dosya UTF-8 değil, bu yüzden Windows-1252 olarak okundu. '
      'Kaydedildiğinde UTF-8 olarak yazılacak.';
  @override
  String get noteLoadFailed => 'Bu not açılamadı.';
  @override
  String get noteLoadMissing => 'Bu notun dosyası artık diskte yok.';
  @override
  String get noteLoadDenied => 'Niman’ın bu notu okuma izni yok.';
  @override
  String get noteLoadLocked =>
      'Başka bir program bu notu kullanıyor. Biraz sonra yeniden deneyin.';
  @override
  String wordCount(int count) => '$count kelime';
  @override
  String wordGoalTooltip(int count, int goal) =>
      'Sözcük hedefi: $count / $goal';
  @override
  String get outlineTooltip => 'İçerik';
  @override
  String get outlineNoHeadings => 'Başlık yok';
  @override
  String get outlineNoTitle => '(başlıksız)';

  // Editor toolbar: one name per button, used as its tooltip in the
  // editor and as its row title in the toolbar settings.
  @override
  String get toolbarBold => 'Kalın';
  @override
  String get toolbarItalic => 'İtalik';
  @override
  String get toolbarStrikethrough => 'Üstü çizili';

  @override
  String get toolbarHighlight => 'Vurgulu';
  @override
  String get toolbarSuperscript => 'Üst simge';
  @override
  String get toolbarUnderline => 'Altı çizili';
  @override
  String get toolbarLink => 'Bağlantı';
  @override
  String get toolbarCode => 'Kod bloğu';
  @override
  String get toolbarImage => 'Görsel ekle';
  @override
  String get toolbarTable => 'Tablo';

  @override
  String get toolbarColumns => 'Sütunlar';

  @override
  String get columnsLeft => 'Sol sütun';

  @override
  String get columnsRight => 'Sağ sütun';
  @override
  String get tableRow => 'Satır';
  @override
  String get tableColumn => 'Sütun';
  @override
  String get tableAddRowAbove => 'Üstüne satır ekle';
  @override
  String get tableAddRowBelow => 'Altına satır ekle';
  @override
  String get tableMoveRowUp => 'Satırı yukarı taşı';
  @override
  String get tableMoveRowDown => 'Satırı aşağı taşı';
  @override
  String get tableDuplicateRow => 'Satırı çoğalt';
  @override
  String get tableDeleteRow => 'Satırı sil';
  @override
  String get tableAddColumnLeft => 'Soluna sütun ekle';
  @override
  String get tableAddColumnRight => 'Sağına sütun ekle';
  @override
  String get tableMoveColumnLeft => 'Sütunu sola taşı';
  @override
  String get tableMoveColumnRight => 'Sütunu sağa taşı';
  @override
  String get tableAlignLeft => 'Sola hizala';
  @override
  String get tableAlignCenter => 'Ortala';
  @override
  String get tableAlignRight => 'Sağa hizala';
  @override
  String get tableDuplicateColumn => 'Sütunu çoğalt';
  @override
  String get tableDeleteColumn => 'Sütunu sil';
  @override
  String get tableSortAscending => 'Sütuna göre sırala (A → Z)';
  @override
  String get tableSortDescending => 'Sütuna göre sırala (Z → A)';
  @override
  String get tableAddRow => 'Satır ekle';
  @override
  String get tableAddColumn => 'Sütun ekle';
  @override
  String get cheatsheetTitle => 'Markdown kopya kâğıdı';
  @override
  String get cheatsheetCopy => 'Kopyala';
  @override
  String get cheatsheetCopied => 'Kopyalandı';
  @override
  String get copyCode => 'Kodu kopyala';
  @override
  String get codeCopied => 'Kod kopyalandı';
  @override
  String get cheatsheetInsert => 'Nota ekle';
  @override
  String get cheatHeadings => 'Başlıklar';
  @override
  String get cheatEmphasis => 'Kalın, italik, üstü çizili';
  @override
  String get cheatHtmlFormats => 'Altı çizili, üst simge, alt simge';
  @override
  String get cheatLists => 'Listeler';
  @override
  String get cheatChecklists => 'Onay listeleri';
  @override
  String get cheatQuotes => 'Alıntılar';

  @override
  String get cheatCallouts => 'Vurgu kutuları';
  @override
  String get cheatLinks => 'Bağlantılar';
  @override
  String get cheatWikilinks => 'Notlara bağlantılar';
  @override
  String get cheatEmbeds => 'Görseller ve gömmeler';
  @override
  String get cheatTags => 'Etiketler';
  @override
  String get cheatInlineCode => 'Cümle içinde kod';
  @override
  String get cheatCodeBlocks => 'Kod blokları';
  @override
  String get cheatMath => 'Matematik';
  @override
  String get cheatTables => 'Tablolar';

  @override
  String get cheatColumns => 'Sütunlar';
  @override
  String get cheatFootnotes => 'Dipnotlar';
  @override
  String get cheatRule => 'Yatay çizgi';
  @override
  String get cheatFrontmatter => 'Frontmatter';
  @override
  String get cheatEpubMetadata => 'EPUB meta verileri';
  @override
  String get cheatTemplates => 'Şablon yer tutucuları';
  @override
  String get menuAddLink => 'Bağlantı ekle';
  @override
  String get menuAddExternalLink => 'Dış bağlantı ekle';
  @override
  String get menuOpenLink => 'Bağlantıyı aç';
  @override
  String get menuCopyLink => 'Bağlantıyı kopyala';
  @override
  String get menuFormat => 'Biçim';
  @override
  String get menuParagraph => 'Paragraf';
  @override
  String get menuInsert => 'Ekle';
  @override
  String get menuBody => 'Düz metin';
  @override
  String get formatSubscript => 'Alt simge';
  @override
  String get formatInlineCode => 'Kod';
  @override
  String get insertFootnote => 'Dipnot';
  @override
  String get insertCallout => 'Vurgu kutusu';
  @override
  String get insertRule => 'Yatay çizgi';
  @override
  String get insertCodeBlock => 'Kod bloğu';
  @override
  String get insertMathBlock => 'Matematik bloğu';
  @override
  String get menuHeadingWord => 'Başlık';
  @override
  String get toolbarHeading => 'Başlık';
  @override
  String get toolbarList => 'Liste';
  @override
  String get toolbarOrderedList => 'Numaralı liste';
  @override
  String get toolbarChecklist => 'Onay listesi';
  @override
  String get toolbarQuote => 'Alıntı';
  @override
  String get toolbarIndent => 'Girintile';
  @override
  String get toolbarOutdent => 'Girintiyi azalt';

  // Editor tools (#136): the Tools button, the sheet it opens, and
  // the list count that is the first tool in it.
  @override
  String get toolbarTools => 'Araçlar';
  @override
  String get formatPanelOpen => 'Biçim paneli';
  @override
  String get toolbarInlineMath => 'Satır içi formül';
  @override
  String get toolbarEmbedNote => 'Not göm';
  @override
  String get formatPanelBack => 'Klavyeye dön';
  @override
  String get formatPanelBody => 'Metin';
  @override
  String get formatPanelImage => 'Görsel';
  @override
  String get formatPanelNoImage =>
      'Kitaplık dışında görselin kopyalanacağı bir yer yok';
  @override
  String get editorToolsTitle => 'Düzenleyici araçları';
  @override
  String get toolCountListTitle => 'Listeyi say';
  @override
  String get toolCountListSubtitle =>
      'Satırların saydığı şeyleri toplar, onay listesi olarak';
  @override
  String get toolCountListNeedsList => 'Bu notta sayılacak liste yok';
  @override
  String get tallySourceLabel => 'Liste';
  @override
  String get tallyCutLabel => 'Her satırı şöyle oku';
  @override
  String get tallyCutDash => 'Ad - değerler';
  @override
  String get tallyCutColon => 'Ad: değerler';
  @override
  String get tallyCutCommas => 'Virgülle ayrılmış değerler';
  @override
  String get tallyCutWhole => 'Satırın tamamı, tek değer olarak';
  @override
  String get tallySortLabel => 'Sıralama';
  @override
  String get tallySortCount => 'Önce en çok olanlar';
  @override
  String get tallySortAlphabetical => 'Alfabetik';
  @override
  String get tallySortFirstSeen => 'Listedeki sırayla';
  @override
  String get tallyInsert => 'Ekle';
  @override
  String get tallyUpdate => 'Güncelle';
  @override
  String get tallyNothingToCount => 'Burada sayılacak bir şey yok';
  @override
  String get headingDialogTitle => 'Başlık düzeyi';

  // Toolbar settings (T-TB-05).
  @override
  String get toolbarSettingsTitle => 'Düzenleyici araç çubuğu';
  @override
  String get toolbarSettingsHint =>
      'Yeniden sıralamak için sürükleyin. Göz, düğmeyi gösterir veya '
      'gizler.';
  @override
  String get toolbarShowButton => 'Göster';
  @override
  String get toolbarHideButton => 'Gizle';
  @override
  String get toolbarResetOrder => 'Varsayılanlara dön';

  // Preview switch (phone mode).
  @override
  String get showPreviewTooltip => 'Önizlemeyi göster';
  @override
  String get showEditorTooltip => 'Düzenleyiciyi göster';
  @override
  String get noteModeEdit => 'Düzenle';
  @override
  String get noteModeRead => 'Oku';
  // Raw-HTML table fallback.

  // Search (T-M3-05).
  @override
  String get searchHint => 'Notlarda ara';
  @override
  String get searchModeWords => 'Kelime';
  @override
  String get searchModeContains => 'İçeriyor';
  @override
  String get searchEmptyHint =>
      'Kitaplıkta aramak için yazın. #etiket, in:klasör veya status:draft gibi '
      'filtreler ekleyin; ? düğmesi sözdizimini gösterir';
  @override
  String get searchTooShortHint => 'En az 2 karakter yazın';
  @override
  String get searchBooksTitle => "PDF'lerde ve kitaplarda ara";
  @override
  String get searchBooksSubtitle =>
      'Aramanın bulabilmesi için kitaplıktaki PDF ve EPUB '
      'dosyalarının metnini arka planda okur. Dakikalardan saatlere '
      'kadar sürebilir ve sözcükler yalnızca bu cihazda bir dosyada '
      'saklanır.';
  @override
  String searchBooksProgress(int done, int total) =>
      'Okunan kitaplar: $done / $total';
  @override
  String searchBooksUnreadable(int count) => 'Okunamadı: $count';
  @override
  String get searchBooksNone => 'Kitaplıkta PDF veya EPUB yok';
  @override
  String get searchNoMatches => 'Eşleşme yok';
  @override
  String get searchLoadMore => 'Daha fazla göster';
  @override
  String get searchFiltersTooltip => 'Filtreler';
  @override
  String get searchFilterTag => 'Etiket';
  @override
  String get searchFilterFolder => 'Klasör';
  @override
  String get searchFilterModifiedSince => 'Şundan beri değişti';
  @override
  String get searchFilterModifiedBefore => 'Şundan önce değişti';
  @override
  String get searchFilterCreatedSince => 'Şundan beri oluşturuldu';
  @override
  String get searchFilterCreatedBefore => 'Şundan önce oluşturuldu';
  @override
  String get searchFilterHasLinks => 'Bağlantıları var';
  @override
  String get searchFilterHasTasks => 'Açık görevleri var';
  @override
  String get searchFilterType => 'Not türü';
  @override
  String get searchFilterLinksTo => 'Şuna bağlanır';
  @override
  String get searchOrderRelevance => 'Alaka düzeyi';
  @override
  String get searchHelpTitle => 'Arama sözdizimi';
  @override
  String get searchHelpWords =>
      'İki sözcük de; sonuncusu sözcük başı olarak da';
  @override
  String get searchHelpPhrase => 'Tam ifade';
  @override
  String get searchHelpNot => 'Sözcük olmadan';
  @override
  String get searchHelpOr => 'Biri ya da öbürü (OR büyük harfle)';
  @override
  String get searchHelpTag => 'Etiketi var';
  @override
  String get searchHelpField => 'Frontmatter alanı (status = draft da olur)';
  @override
  String get searchHelpFolder => 'Klasörün içinde';
  @override
  String get searchHelpDates =>
      'Değiştirilmiş veya oluşturulmuş: yıl, ay veya gün, > < >= <= ile';
  @override
  String get searchHelpCompare =>
      'bir özellikteki sayıya veya tarihe göre notlar, 18..30 da olur';
  @override
  String get searchHelpSort =>
      'bir özelliğin sırasıyla; eksi ile önce en büyükler';
  @override
  String get searchHelpLinks => 'Başka bir nota bağlantısı var';
  @override
  String get searchHelpType => 'Bu türdeki notlar';
  @override
  String get searchHelpLinksTo => 'Nota bağlanan notlar';
  @override
  String get searchHelpNotes =>
      'OR iki sözcüğü veya iki filtreyi birleştirir; bir sözcük ile bir filtre '
      'arasında yalnızca OR sözcüğüdür.';
  @override
  String get searchInFolderAction => 'Bu klasörde ara';
  @override
  String get searchRecentTitle => 'Son aramalar';
  @override
  String get searchSavedTitle => 'Kayıtlı aramalar';
  @override
  String get searchRemoveRecent => 'Son aramalardan kaldır';
  @override
  String get searchSaveQuery => 'Bu aramayı kaydet';
  @override
  String get searchUnsaveQuery => 'Kayıtlı aramalardan kaldır';
  @override
  String get searchSavedMoveToTop => 'En üste taşı';
  @override
  String get searchStop => 'Durdur';
  @override
  String searchScanning(int scanned, int total) =>
      'Aranıyor… $scanned / $total not';
  @override
  String searchShowingFirst(int shown, int total) => 'İlk $shown / $total';
  @override
  String searchTasksAndEvents(int count) => 'Görevler ve etkinlikler · $count';
  @override
  String searchInBooks(int count) => 'Kitaplarda · $count';
  @override
  String searchBookPage(String page) => 'Sayfa $page';
  @override
  String searchNotes(int count) => 'Notlar · $count';
  @override
  String searchMatches(int count) => '$count eşleşme';
  @override
  String searchMatchesAtLeast(int count) => '$count+ eşleşme';
  @override
  String get searchMatchesFurther => 'Eşleşmeler daha ileride';
  @override
  String get searchLookingInIndex => 'Dizindeki sözcükler aranıyor…';
  @override
  String get searchInsideWords =>
      'Tam sözcük bulunamadı — sözcüklerin içindeki eşleşmeler gösteriliyor';
  @override
  String get searchNoWholeWords => 'Tam sözcük bulunamadı';
  @override
  String get searchInsideWordsScan =>
      'Sözcüklerin içinde ara (tüm notları okur)';
  @override
  String searchDidYouMean(String text) => 'Bunu mu demek istediniz: $text?';
  @override
  String searchGoal(String scope) => '$scope hedefi';

  // Replace (T-M3-10): the search screen's optional exact-word replace.
  @override
  String get replaceTooltip => 'Değiştir…';
  @override
  String get replaceInNoteAction => 'Bu notta değiştir…';
  @override
  String get replaceInThisNote => 'Bu notta değiştir';
  @override
  String get replaceWithLabel => 'Buna değiştir';
  @override
  String get replaceCaseSensitive => 'Büyük/küçük harf duyarlı';
  @override
  String get replaceWholeWordsHint => 'yalnızca tam kelimeler değiştirilir';
  @override
  String get replaceConfirm => 'Değiştir';
  @override
  String get replaceCancel => 'Kapat';
  @override
  String get replaceUnavailable => 'Değiştirme şu an kullanılamıyor';

  // Replace in Contains mode and with a regular expression (#1463).
  @override
  String get replaceContainsHint =>
      'metnin her geçişi değiştirilir, sözcüklerin içinde de';
  @override
  String get replaceRegexHint =>
      r'ifade satır satır okunur; $1 bir grubu ekler';
  @override
  String replaceRegexInvalid(String message) =>
      'Geçerli bir ifade değil: $message';

  @override
  String get replaceRegexEmpty =>
      'İfade hiçbir metinle eşleşmeyebilir ve her yeri değiştirirdi: bir '
      'metinle eşleşecek şekilde düzenleyin';
  @override
  String replaceScopeCapped(int count) =>
      'bulunan ilk $count notta: önizleme orada durur, değiştirme her nota '
      'ulaşır';
  // Editor find & replace (the classic in-note bar, re_editor's find
  // controller + NimanFindPanel).
  @override
  String get findInNoteTooltip => 'Notta bul';
  @override
  String get editorFindHint => 'Bul';
  @override
  String get editorReplaceHint => 'Değiştir';
  @override
  String get editorFindCaseTooltip => 'Büyük/küçük harf eşleşmesi';
  @override
  String get editorFindWholeWordTooltip => 'Tam sözcük';
  @override
  String get editorFindRegexTooltip => 'Düzenli ifade';
  @override
  String get editorFindInSelectionTooltip => 'Seçimde';
  @override
  String get editorFindPreserveCaseTooltip => 'Harf büyüklüğünü koru';
  @override
  String get editorFindInvalidPattern => 'Geçersiz desen';
  @override
  String get editorFindPreviousTooltip => 'Önceki eşleşme';
  @override
  String get editorFindNextTooltip => 'Sonraki eşleşme';
  @override
  String get editorFindCloseTooltip => 'Aramayı kapat';
  @override
  String get readerFindListTooltip => 'Tüm eşleşmeler';
  @override
  String get readerContentsFilter => 'Başlıkları filtrele';
  @override
  String get editorFindReplaceModeTooltip => 'Değiştirme modu';
  @override
  String get editorReplaceOneTooltip => 'Bu eşleşmeyi değiştir';
  @override
  String get editorReplaceAllTooltip => 'Tümünü değiştir';

  // Tags (T-M3-06).
  @override
  String get openTagsTooltip => 'Etiketler';
  @override
  String get tagsTitle => 'Etiketler';
  @override
  String get tagsEmpty =>
      "Henüz etiket yok — #etiket veya frontmatter'a tags ekleyin";
  @override
  String get tagsBackTooltip => 'Aramaya dön';
  @override
  String get tagsNotesEmpty => 'Bu etikete sahip not yok';
  @override
  String tagsNotesCapped(int limit) =>
      'Sadece ilk $limit gösteriliyor — daraltmak için etiketi arayın';

  // Renaming and merging a tag (#1459).
  @override
  String get tagRenameTitle => 'Etiketi yeniden adlandır';
  @override
  String get tagRenameField => 'Yeni ad';
  @override
  String tagRenameCount(int notes) => '$notes not yeniden yazılacak';
  @override
  String tagRenameMerge(String tag) =>
      '#$tag zaten var: iki etiket birleştirilecek';
  @override
  String get tagRenameMergeAction => 'Birleştir';
  @override
  String get tagRenameInvalid =>
      'Etiket harflerden, rakamlardan, _ ve - işaretlerinden oluşur; bölümler '
      'arasında / bulunur';
  @override
  String tagRenameDone(String tag, int notes) =>
      '$notes notta #$tag olarak yeniden adlandırıldı';
  @override
  String tagRenameFailed(int failed) => ' ($failed yazılamadı)';

  // Following a renamed heading in the links to it (#1460).
  @override
  String headingLinksOffer(String from, String to, int notes) =>
      '"$from" başlığı artık "$to": bağlantılar $notes notta güncellensin mi?';
  @override
  String headingLinksOfferMany(int headings, int notes) =>
      '$headings başlık yeniden adlandırıldı: bağlantılar $notes notta '
      'güncellensin mi?';
  @override
  String get headingLinksUpdate => 'Bağlantıları güncelle';
  @override
  String headingLinksDone(int notes) => 'Bağlantılar $notes notta güncellendi';

  // Unlinked mentions of a note (#1461).
  @override
  String get unlinkedMentionsTitle => 'Bağlantısız anmalar';
  @override
  String get unlinkedMentionsEmpty =>
      'Başka hiçbir not bunu bağlantısız anmıyor';
  @override
  String get unlinkedMentionsLink => 'Bağla';

  // Link navigation (T-M3-07).
  @override
  String get unresolvedLinkTitle => 'Bağlantı bulunamadı';
  @override
  String get headingNotFoundTitle => 'Başlık bulunamadı';
  @override
  String get blockNotFoundTitle => 'Blok bulunamadı';
  @override
  String get ambiguousLinkTitle => 'Birden çok not eşleşiyor';
  @override
  String get linksToNoteTitle => 'Bu nota bağlantılar';
  @override
  String get linksToNoteEmpty => 'Henüz hiçbir not buraya bağlanmıyor';
  @override
  String get linksToNoteEmbed => 'gömülü';
  @override
  String get linksToNoteFurther => 'Daha aşağıda anılıyor';
  @override
  String linksUpdating(int done, int total) =>
      'Bağlantılar güncelleniyor: $done / $total';
  @override
  String get openLinkFailed => 'Bağlantı açılamadı';

  // Dead-link note creation (issue #78).
  @override
  String get missingNoteDialogTitle => 'Not mevcut değil';
  @override
  String missingNoteDialogBody(String path) => '"$path" oluşturulsun mu?';

  // Task lists (T-TD-04).
  @override
  String get todoDone => 'Biten';

  // Filter row + sheet (T-TDM-03).
  @override
  String get todoAllDates => 'Tüm tarihler';
  @override
  String get todoFilter => 'Filtreler';
  @override
  String get todoNoTokens => 'Bu listede token yok';
  @override
  String get todoEmptyOpen => 'Henüz açık görev yok';
  @override
  String get todoEmptyFiltered => 'Eşleşen görev yok';
  @override
  String get todoTitle => 'Görevler';
  @override
  String get todoAddTooltip => 'Görev ekle';

  // The todo.txt format help (T-TD-08).
  @override
  String get todoHelpTitle => 'todo.txt biçimi';
  @override
  String get todoHelpTooltip => 'Biçim yardımı';
  @override
  String get todoHelpIntro =>
      'Görevleriniz düz bir metin dosyasıdır, satır başına bir görev. '
      'Niman sözdizimini sizin için yazar ama hiçbir şeyi gizlemez: '
      'dosyayı herhangi bir düzenleyicide düzenleyebilir, Niman geri '
      'okur.';
  @override
  String get todoHelpFilesTitle => 'İki dosya';
  @override
  String get todoHelpFilesBody =>
      'Açık görevler kütüphanenin kökündeki todo.txt dosyasındadır. '
      'Bitirince satır done.txt dosyasına taşınır, böylece todo.txt '
      'kısa kalır. Bitmiş bir satır todo.txt dosyasında tekrar '
      'görünürse Niman dosyaları okuduğunda arşivler.';
  @override
  String get todoHelpLineTitle => 'Satır yapısı';
  @override
  String get todoHelpLineBody =>
      'Açıklamadan önce her şey isteğe bağlıdır ve bu sırada gelir:';
  @override
  String get todoHelpDoneBody =>
      'Görevi bitmiş olarak işaretler. Kutuyu işaretlediğinizde Niman '
      'bunu ekler.';
  @override
  String get todoHelpPriority => '(A) ila (Z)';
  @override
  String get todoHelpPriorityBody =>
      'Öncelik. A en yüksektir. Listedey rozet olarak görünür.';
  @override
  String get todoHelpDatesBody =>
      'Bitiş tarihi, ardından oluşturma tarihi. Tek tarih varsa, satır '
      'x ile başlamadıkça o oluşturma tarihidir.';
  @override
  String get todoHelpTokensTitle => 'Projeler, bağlamlar ve etiketler';
  @override
  String get todoHelpTokensBody =>
      'Açıklamada herhangi bir yerde, bu ön eklerden biriyle yazılan '
      'bir kelime, filtrelenebilen bir çipe dönüşür. Hiçbiri yerleşik '
      'değildir: token ancak yazdığınızda vardır.';
  @override
  String get todoHelpProjectBody => 'Görevin ne olduğu, örn. +inşa veya +tez.';
  @override
  String get todoHelpContextBody =>
      'Nerede veya nasıl yapacağınız, örn. @ev veya @telefon';
  @override
  String get todoHelpHashtagBody =>
      'Serbest etiket, kalan ikisinin kapsamadığı her şey için';
  @override
  String get todoHelpTagsTitle => 'Tarihler ve hatırlatıcılar';
  @override
  String get todoHelpTagsBody =>
      'Bunlar key:value etiketleridir. Niman görev diyaloğundan yazar '
      've satırda nerede görünseler okur.';
  @override
  String get todoHelpDueBody =>
      'Bitiş tarihi. Rozetin rengini ve tarih filtresini belirler.';
  @override
  String get todoHelpRemBody =>
      'Bildirim ne zaman gönderilir, yerel saatinize göre. Ekran '
      'kapalıyken ve uygulama kapalıyken bile çalışır.';
  @override
  String get todoHelpRemDesktop =>
      "Masaüstünde Niman'ın saat geldiğinde çalışıyor olması gerekir: "
      'hatırlatıcı uygulama açıkken görünür, kapalıysa hiçbir şey '
      'çalışmaz.';
  @override
  String get todoHelpOtherBody =>
      'Tamamen yazıldıkları gibi saklanır, böylece başka todo.txt '
      'uygulamalarından etiketler taşıma boyunca yaşar. Niman bunları '
      'çalıştırmaz. rec: included: tekrarlayan görev henüz tekrarlanmaz.';
  @override
  String get todoHelpEditTitle => 'Niman dışında düzenleme';
  @override
  String get todoHelpEditBody =>
      'Dokunmadığınız görev byte-byte geri döner, tuhaf boşluklar '
      'dahil. Bir satırı düzenlerseniz Niman yalnızca o satırı kendi '
      'biçiminde yeniden yazar, dosyanın geri kalanına dokunmaz.';

  // Task dialog (T-TD-06).
  @override
  String get todoAddTitle => 'Görev ekle';
  @override
  String get todoEditTitle => 'Görevi düzenle';
  @override
  String get todoDescriptionHint => 'Açıklama';
  @override
  String get todoCancel => 'İptal';
  @override
  String get todoSave => 'Kaydet';
  @override
  String get todoEditAction => 'Düzenle';
  @override
  String get todoDeleteAction => 'Sil';
  @override
  String get todoSetDue => 'Son tarih ayarla';
  @override
  String get todoDueTomorrow => 'Yarın';
  @override
  String get todoDueNextWeek => 'Bir hafta sonra';
  @override
  String get todoPickDate => 'Tarih seç…';
  @override
  String get todoQuickAddHint => 'Görev ekle — +proje @bağlam due:';

  // Task filters (T-TD-05).
  @override
  String get todoDueOverdue => 'Geciken';
  @override
  String get todoDueToday => 'Bugün';
  @override
  String get todoDueNext7 => 'İlk 7 gün';
  @override
  String get todoDueNoDate => 'Tarih yok';
  @override
  String get todoSectionLater => 'Daha sonra';
  @override
  String todoSectionPriority(String letter) => 'Öncelik $letter';
  @override
  String get todoSectionNoPriority => 'Öncelik yok';
  @override
  String get todoClearFilters => 'Temizle';
  @override
  String todoFilteredCount(int shown, int total) => '$total içinden $shown';
  @override
  String todoFilterActive(int count) => 'Filtreler · $count';
  @override
  String todoDoneOn(String date) => 'Bitti: $date';
  @override
  String get todoRowDue => 'Bitişi';
  @override
  String get todoRowDueToday => 'Bugün bitiyor';
  @override
  String get todoSortTooltip => 'Sırala';
  @override
  String get todoSortDue => 'Bitiş tarihi';
  @override
  String get todoSortPriority => 'Öncelik';
  @override
  String get todoSortCreation => 'Oluşturma tarihi';

  // Task dialog pickers (T-TD-06).
  @override
  String get todoNoPriorityShort => 'Yok';
  @override
  String get todoMorePriorities => 'Daha fazla…';
  @override
  String get todoPriorityTitle => 'Öncelik';
  @override
  String get todoNoDueDate => 'Bitiş tarihi yok';
  @override
  String get todoNoReminder => 'Hatırlatıcı yok';
  @override
  String get todoAddProject => '+ Proje';
  @override
  String get todoAddContext => '@ Bağlam';
  @override
  String get todoAddHashtag => '# Etiket';
  @override
  String get todoColumnProjects => 'Projeler';
  @override
  String get todoColumnContexts => 'Bağlamlar';
  @override
  String get todoColumnTags => 'Etiketler';

  // Task reminders (T-TD-07).
  @override
  String get todoReminderChannel => 'Görev hatırlatıcıları';
  @override
  String get todoReminderChannelDescription =>
      'Hatırlatıcı saati olan görevler için planlanmış alarm.';
  @override
  String get todoReminderBody => 'Görev hatırlatıcısı';
  @override
  String get todoReminderFallbackTitle => 'Görev hatırlatıcısı';
  @override
  String get todoReminderBlocked =>
      'Bildirimler kapalı, bu yüzden hatırlatıcılar görünmeyecek.';
  @override
  String get todoReminderBattery =>
      'Niman için pil optimizasyonu etkin. Sistem uygulamayı uyku '
      'durumuna alabilir ve beklenen hatırlatıcıları kaçıra bilir.';
  @override
  String get todoReminderInexact =>
      'Bu cihaz kesin alarmlara izin vermez, bu yüzden hatırlatıcı '
      'ekran kapalıyken birkaç dakika geç gelebilir.';
  @override
  String get reminderShowTokensTitle => 'Hatırlatıcı bildirimlerinde etiketler';
  @override
  String get reminderShowTokensSubtitle =>
      'Bildirimde +proje, @bağlam ve #etiket kalır. Kapalıyken yalnızca '
      'görevin metni.';
  @override
  String get todoReminderFixAction => 'Ayarları aç';
  @override
  String get todoReminderDismissAction => 'Kapat';
  @override
  String get todoReminderDue => 'Bitişi';

  // Actions and buttons shared by the dialogs (T-L10N-06).
  @override
  String get actionOk => 'Tamam';
  @override
  String get actionCancel => 'İptal';
  @override
  String get actionDownload => 'İndir';
  @override
  String get actionCreate => 'Oluştur';
  @override
  String get actionNew => 'Yeni';
  @override
  String get actionSave => 'Kaydet';
  @override
  String get actionClear => 'Temizle';
  @override
  String get actionChoose => 'Seç';
  @override
  String get actionDelete => 'Sil';
  @override
  String get actionRename => 'Yeniden adlandır';
  @override
  String get renameNameInvalid =>
      'Ad, dosya sisteminin kabul etmediği bir karakter içeriyor.';
  @override
  String renameNameTaken(String name) => 'Bu klasörde zaten “$name” var.';
  @override
  String get actionMove => 'Taşı';
  @override
  String get actionDuplicate => 'Çoğalt';
  @override
  String get saveAndClose => 'Kaydet ve kapat';
  @override
  String get closeUnsavedTitle => 'Kaydedilmemiş değişiklikler';
  @override
  String closeUnsavedBody(List<String> names) {
    if (names.length == 1) {
      return '“${names.first}” henüz kaydedilmemiş değişiklikler '
          'içeriyor. Kapatmadan önce kaydedilsin mi?';
    }
    return '${names.length} notta henüz kaydedilmemiş değişiklikler '
        'var. Kapatmadan önce kaydedilsin mi?';
  }

  @override
  String get closeSaveFailed => 'Kaydedilemedi; hâlâ açık.';
  @override
  String get actionRestore => 'Geri yükle';
  @override
  String get actionEmpty => 'Boşalt';

  // The shell: app bar, tabs and tree actions.
  @override
  String get hideSidebarTooltip => 'Kenar çubuğunu gizle';
  @override
  String get showSidebarTooltip => 'Kenar çubuğunu göster';
  @override
  String get windowMinimizeTooltip => 'Simge durumuna küçült';
  @override
  String get windowMaximizeTooltip => 'Büyüt';
  @override
  String get windowRestoreTooltip => 'Geri yükle';
  @override
  String get windowCloseTooltip => 'Kapat';
  @override
  String get tabFiles => 'Notlar';
  @override
  String get tabSearch => 'Ara';
  @override
  String get tabSettings => 'Ayarlar';
  @override
  String get quickNoteTitle => 'Hızlı not';
  @override
  String get treeEmpty => 'Henüz not yok';
  @override
  String get railHidePlace => 'Çubuktan gizle';
  @override
  String get emptyLibraryTitle => 'Burada henüz hiçbir şey yok';
  @override
  String get emptyLibraryBody =>
      'Her not, seçtiğiniz klasördeki bir Markdown dosyasıdır.';
  @override
  String get emptyLibraryWrite => 'İlk notu yaz';
  @override
  String get emptyLibraryWriteHint => 'Ona bir ad ver ve yazmaya başla';
  @override
  String get emptyLibraryImportFolderHint => 'Bir Obsidian kasası da olur';
  @override
  String get emptyLibraryImportNotion => 'Notion’dan içe aktar';
  @override
  String get emptyLibraryImportNotionHint => 'Dışa aktarılan dosyadan';
  @override
  String get selectANote => 'Not seçin';
  @override
  String get showListTooltip => 'Listeyi göster';
  @override
  String get editRawTooltip => 'Ham olarak düzenle';

  @override
  String get sortLastModified => 'Son değişiklik';

  @override
  String get sortDateCreated => 'Oluşturulma tarihi';

  @override
  String get sortSize => 'Boyut';

  @override
  String get sortAscending => 'Artan';

  @override
  String get sortDescending => 'Azalan';
  @override
  String get viewList => 'Liste';
  @override
  String get viewGrid => 'Izgara';
  @override
  String get viewGroup => 'Görünüm';
  @override
  String get folderUpTooltip => 'Yukarı (Alt+Yukarı)';
  @override
  String get breadcrumbMoreTooltip => 'Daha fazla klasör';
  @override
  String get libraryCrumb => 'Kitaplık';
  @override
  String folderEmpty(String name) => '$name henüz boş';
  @override
  String get folderEmptyHint =>
      'Burada not veya klasör oluşturmak için + simgesine dokunun.';
  @override
  String get newNoteTitle => 'Yeni not';
  @override
  String get newItemTooltip => 'Yeni';
  @override
  String get closeMenuTooltip => 'Kapat';
  @override
  String get shellActionFailed => 'İşlem tamamlanamadı';
  @override
  String get newFolderTitle => 'Yeni klasör';
  @override
  String get newNoteSameFolder => 'Aynı klasörde yeni not';
  @override
  String get newFromTemplateSameFolder => 'Aynı klasörde şablondan yeni';
  @override
  String trashOriginalPath(String path) => 'buradaydı: $path';
  @override
  String get trashOriginalRoot =>
      'kitapl\u0131\u011f\u0131n k\u00f6k\u00fcndeydi';
  @override
  String trashItemCount(int count) =>
      count == 1 ? '1 \u00f6\u011fe' : '$count \u00f6\u011fe';
  @override
  String get newNoteHere => 'Buraya yeni not';
  @override
  String get newAudioNoteHere => 'Buraya yeni sesli not';
  @override
  String get newSlidesHere => 'Buraya yeni sunum';
  @override
  String get newFlashcardsHere => 'Buraya yeni bilgi kartları';
  @override
  String get newFolderHere => 'Buraya yeni klasör';
  @override
  String get newListNoteTitle => 'Yeni liste notu';
  @override
  String get newListNoteDefault => 'Listem';
  @override
  String get setAsQuickNote => 'Hızlı not olarak ayarla';
  @override
  String get currentQuickNote => 'Geçerli hızlı not';
  @override
  String pinnedSectionCount(int count) => 'Sabitlenmiş · $count';
  @override
  String get templateFolderTitle => 'Şablon klasörü';
  @override
  String get newFromTemplateTitle => 'Şablondan yeni';
  @override
  String get newFromTemplateHere => 'Buradan şablondan yeni';
  @override
  String get templateOpenFailed => 'Şablon açılamadı';
  @override
  String get templateFormTitle => 'Şablonu doldur';
  @override
  String get templateFormBacklink => 'Şuradan bağlantılı';
  @override
  String get templateFormNoNote => 'Not yok';
  @override
  String get templateFormPickNote => 'Not seç';

  // The template placeholder reference (T-TPL-08).
  @override
  String get templateHelpTitle => 'Şablondaki yer tutucular';
  @override
  String get templateHelpSubtitle =>
      'Tarih, başlık ve doldurulacak diğer değerler';
  @override
  String get quickNoteSubtitle => 'Hızlı not sekmesinin açtığı not';
  @override
  String get listFolderSubtitle => 'Yeni görev listeleri';
  @override
  String get templateFolderSubtitle => 'Şablondan yeni kaynağı';
  @override
  String get attachmentsFolderSubtitle => 'Nota eklenen resimler ve ses';
  @override
  String get templateHelpIntro =>
      'Şablon, boşlukları olan düz bir nottur. Ondan not oluşturmak '
      'metnini kopyalar ve boşlukları doldurur.';
  @override
  String get templateHelpUnknown =>
      "Niman'ın tanımadığı bir yer tutucu olduğu gibi kalır, böylece "
      'yazım hatası satırı kırmak yerine notta görünür.';
  @override
  String get templateHelpValuesTitle => 'Değerler';
  @override
  String get templateHelpTitleBody => 'Notun oluşturulduğu isim.';
  @override
  String get templateHelpDateBody =>
      'Bugün ve şu anki saat. İkisi de biçim alır: {{date:DD/MM/YYYY}}.';
  @override
  String get templateHelpNowBody => 'Tarih ve saat birlikte.';
  @override
  String get templateHelpUuidBody => 'Her gösterimde farklı yeni kimlik.';
  @override
  String get templateHelpCounterBody =>
      'İsim başına artan, yeniden başlatmalar arasında saklanan sayı: '
      'ilk not 1, sonraki 2 yazar. Aynı isim tek bir notta aynı sayıyı '
      'yazar. |pad:3 ile birleştirin.';
  @override
  String get templateHelpCursorBody =>
      'Not oluşturulurken imleci buraya koyar; kısmın kendisi yazılmaz. '
      'İlk kısmı kazanır, filtreler olmadan, yalnızca yeni notlar — ve '
      'otomatik odaklama kapalı olsa bile klavye açılır.';
  @override
  String get templateHelpDatesTitle => 'Tarih yazımı';
  @override
  String get templateHelpDatesBody =>
      'Bunlar biçimdeki tarih parçalarını temsil eder. Geri kalan her '
      'şey olduğu gibidir ve düz karakterlerdeki metin de olduğu gibidir. '
      'Ay ve gün adları uygulamanın dilini takip eder.';
  @override
  String get templateHelpYear => 'yıl: 2026, 26';
  @override
  String get templateHelpMonth => 'ay: 03, 3, Mart, Mar';
  @override
  String get templateHelpDay => 'gün: 09, 9, Pazartesi, Paz';
  @override
  String get templateHelpTime => 'saat, dakika, saniye';
  @override
  String get templateHelpWeek => 'ISO hafta ve çeyrek: 11, 11, 1';
  @override
  String get templateHelpFiltersTitle => 'Filtreler';
  @override
  String get templateHelpFiltersBody =>
      'Değer, soldan sağa uygulanan filtrelerle izlenebilir.';
  @override
  String get templateHelpCaseBody =>
      'Büyük, küçük ve her kelimenin ilk harfi büyük — büyük yazdığınız '
      'kelime değişmez kalır.';
  @override
  String get templateHelpSlugBody =>
      'Bağlantılar için metin biçimi, wikilink oluşturmak için.';
  @override
  String get templateHelpPadBody =>
      'Sonu kısaltır. Genişliğe kadar sıfırlarla doldurur. Değer boşsa '
      'yedek kullanır.';
  @override
  String get templateHelpShiftBody =>
      'Tarihi gün, hafta, ay veya yıl kadar kaydırır — gelecek haftanın '
      'sunumu, geçen ayın arşivi.';
  @override
  String get templateHelpSnapBody =>
      'Tarihi haftanın, ayın veya yılın başına veya sonuna sabitler.';
  @override
  String get templateHelpAskTitle => 'Size soran bir şey';
  @override
  String get templateHelpAskBody =>
      'Not oluşturulmadan önce bir form görünür, soru başına bir alan — '
      've şablon isterse geri bağlantı için bir alan da. Aynı isim iki '
      'kez tek sorudur, cevabı tüm gösterimleri doldurur — klasör ve '
      'dosya adı dahil.';
  @override
  String get templateHelpAskFieldBody =>
      'Yazma alanı. İki çift yıldızdan sonraki metin, onunla başlayan '
      'şeydir.';
  @override
  String get templateHelpChoiceBody => 'Virgülle ayrılmış listeden seçim.';
  @override
  String get templateHelpWhereTitle => 'Not nereye gider';
  @override
  String get templateHelpWhereBody =>
      'Bu metin değildir: talimatlardır ve şablonun kendi '
      "frontmatter'ındaki niman: bloğunda yaşar. Blok uygulanır ve sonra "
      'kaldırılır, böylece notta asla görünmez. Değerleri yer tutucular '
      'içerebilir.';
  @override
  String get templateHelpFolderBody =>
      'Notun oluşturulduğu klasör, yoksa oluşturulur. Yoksa not '
      'olduğunuz yere gider.';
  @override
  String get templateHelpFilenameBody =>
      'Notun adı. Bunu beyan eden şablon isim sorulmaz.';
  @override
  String get templateHelpAppendBody =>
      'Not zaten varsa ona ekler, ikinciyi oluşturmak yerine. Bu, bir '
      'ayın tartışmasını tek dosya yapar.';
  @override
  String get templateHelpOpenBody =>
      'Not hazır olduktan sonra ne olur: düzenleyici (varsayılan), '
      'önizleme veya hiçbir şey — not vurgulanır ve olduğunuz yerde '
      'kalırsınız.';
  @override
  String get templateHelpAroundTitle => 'Nereden gelir';
  @override
  String get templateHelpParentBody =>
      'Formda seçilen not, ekrandaki olanı önerir. Ona geri bağlantı '
      'için [[{{parent}}]] yazın.';
  @override
  String get templateHelpFolderValueBody => 'Notun gittiği klasör.';
  @override
  String get templateHelpProjectBody =>
      'Notun oluşturulduğu projenin klasörü; proje dışında boştur.';
  @override
  String get templateHelpClipboardBody =>
      'Pano da ne var ve not oradan başlarsa düzenleyicinin seçimi.';
  @override
  String get templateHelpIncludeTitle => 'Parça yeniden kullanımı';
  @override
  String get templateHelpIncludeBody =>
      'Başka bir şablonu gömer, böylece on şablon aynı kontrol '
      'listesini paylaşabilir. Önce şablon klasöründe aranır, .md '
      'atlanabilir. Soruları aynı forma eklenir.';
  @override
  String get templateHelpExampleTitle => 'Hepsi birlikte';

  // What an {{include:…}} that could not be pasted leaves behind (T-TPL-06).
  @override
  String includeMissing(String path) => '⚠ $path şablonu yok';
  @override
  String includeCycle(String path) => '⚠ $path kendini içeriyor';
  @override
  String includeTooDeep(String path) => '⚠ $path çok derin iç içe';
  @override
  String get frontmatterTitle => 'Özellikler';
  @override
  String get frontmatterPanelTitle => 'Özellikler paneli';
  @override
  String get frontmatterPanelSubtitle =>
      'Notun özelliklerini üstünde gösterir. Siz açana kadar '
      'kapalıdır.';

  @override
  String get frontmatterPanelInSourceTitle =>
      'Kaynak modunda özellikler paneli';
  @override
  String get frontmatterPanelInSourceSubtitle =>
      'Frontmatter bloğunun zaten göründüğü kaynak metnin üstünde de '
      'göster.';

  @override
  String get convertHtmlOnPasteTitle => "Yapıştırırken HTML'yi dönüştür";

  @override
  String get convertHtmlOnPasteSubtitle =>
      'Bir web sayfasından kopyalanan metin Markdown olarak yapıştırılır.'
      ' '
      '“Markdown olarak yapıştır” komutu bu durumda düz metni yapıştırır.';
  @override
  String get smartTypographyTitle => 'Akıllı tipografi';
  @override
  String get smartTypographySubtitle =>
      'Yazarken düz tırnaklar notun diline göre tipografik '
      'tırnaklara, -- kısa çizgiye (en), --- uzun çizgiye (em) ve '
      '... üç noktaya dönüşür. Kodda, formüllerde ve özelliklerde '
      'asla.';
  @override
  String get frontmatterShowRaw => 'Ham YAML';
  @override
  String get frontmatterShowFields => 'Alanlar';
  @override
  String get frontmatterAddField => 'Özellik ekle';
  @override
  String get frontmatterNewField => 'Yeni özellik';
  @override
  String get frontmatterEditField => 'Özelliği düzenle';
  @override
  String get frontmatterKeyLabel => 'Anahtar';
  @override
  String get frontmatterValueLabel => 'Değer';
  @override
  String get frontmatterTypeLabel => 'Tür';
  @override
  String get frontmatterListHint => 'Öğeleri virgülle ayırın';
  @override
  String get frontmatterRemoveField => 'Özelliği kaldır';
  @override
  String get frontmatterNoFields => 'Özellik yok';
  @override
  String get frontmatterKeyUnavailable =>
      'Bu özellik zaten var ve burada düzenlenemez.';
  @override
  String get frontmatterTypeText => 'metin';
  @override
  String get frontmatterTypeNumber => 'sayı';
  @override
  String get frontmatterTypeDate => 'tarih';
  @override
  String get frontmatterTypeBoolean => 'mantıksal';
  @override
  String get frontmatterTypeList => 'liste';
  @override
  String frontmatterInvalid(String reason) => 'Frontmatter okunamadı: $reason';
  @override
  String templateFrontmatterInvalid(String template, String reason) =>
      "“$template”ın frontmatter'ı okunamadı, bu yüzden klasörü ve "
      'dosya adı hiçbir şey yapmadı: $reason';
  @override
  String get templatePickerTitle => 'Şablon seç';
  @override
  String templatePickerEmpty(String folder) =>
      'Henüz şablon yok. $folder/ içine bir not koyun, biri olsun.';

  // Tree actions.
  @override
  String get actionPin => 'Sabitle';
  @override
  String get actionUnpin => 'Sabitlemeyi kaldır';
  @override
  String get pinToWidget => 'Ana ekran widget’ına sabitle';
  @override
  String get pinnedForWidget =>
      'Sabitlendi: şimdi Not widget’ını ana ekrana yerleştir';
  @override
  String get pinWidgetUnavailable =>
      'Ana ekran widget’ları Android’da kullanılabilir';

  @override
  String get widgetOffTodo => 'Görevler bu kütüphanede kapalı';
  @override
  String get widgetOffStudy => 'Çalışma bu kütüphanede kapalı';
  @override
  String get widgetOffWidgets => 'Ana ekran widget’ları bu kütüphanede kapalı';
  @override
  String get widgetOpenFeatures => 'Özellikleri aç';

  // Handing a note's file to the OS (issue #76).
  @override
  String get openInFileManager => 'Dosya yöneticisinde göster';
  @override
  String get openInDefaultApp => 'Varsayılan uygulamada aç';
  @override
  String get newTab => 'Yeni sekme';
  @override
  String get launcherRecent => 'Son notlar';
  @override
  String get openNotesTooltip => 'Açık notlar';
  @override
  String get closeTabTooltip => 'Kapat';
  @override
  String get openInNewTab => 'Yeni sekmede aç';
  @override
  String get splitRight => 'Sağa böl';
  @override
  String get splitDown => 'Aşağı böl';
  @override
  String get moveToOtherPane => 'Diğer bölmeye taşı';
  @override
  String get openBeside => 'Yanda aç';
  @override
  String get actionOpen => 'Aç';
  @override
  String get revealInTree => 'Ağaçta göster';
  @override
  String get closeAllNotes => 'Tümünü kapat';
  @override
  String get tabCloseOthers => 'Diğerlerini kapat';
  @override
  String get tabCloseToRight => 'Sağdakileri kapat';
  @override
  String get copyPathAction => 'Yolu kopyala';
  @override
  String get copyAsWikilinkAction => 'Wikilink olarak kopyala';
  @override
  String get sidePanelTooltip => 'Yan paneli göster veya gizle';
  @override
  String get historyAllVersions => 'Tüm sürümler';
  @override
  String get commandPaletteTitle => 'Komut paleti';
  @override
  String get goToNoteTitle => 'Nota git';
  @override
  String get paletteGroupNote => 'Not';
  @override
  String get paletteGroupEditor => 'Düzenleyici';
  @override
  String get paletteGroupView => 'Görünüm';
  @override
  String get paletteGroupLibrary => 'Kitaplık';
  @override
  String get paletteGroupGoTo => 'Git';
  @override
  String get appMenuTooltip => 'Menü';
  @override
  String get appMenuHelp => 'Yardım';
  @override
  String get macMenuWindow => 'Pencere';
  @override
  String get paletteGroupJournal => 'Günlük';
  @override
  String get journalToday => 'Bugünün girdisi';
  @override
  String get journalPrevious => 'Önceki girdi';
  @override
  String get journalNext => 'Sonraki girdi';
  @override
  String get commandNeedJournalEntry => 'Açık bir günlük girdisi gerekir';
  @override
  String journalCreateAsk(String day) =>
      '$day için henüz girdi yok. Oluşturulsun mu?';
  @override
  String journalTemplateMissing(String path) =>
      'Günlük şablonu $path okunamadı: girdi onsuz oluşturuldu.';
  @override
  String get journalIntro =>
      'Günde bir not; o günü ilk açtığında bir şablondan oluşturulur. Bu '
      'ayarlar kitaplıkla birlikte taşınır.';
  @override
  String get journalFolderTitle => 'Günlük klasörü';
  @override
  String get journalFolderSubtitle => 'Girdilerin gideceği yer';
  @override
  String get journalEntryNameTitle => 'Girdi adı';
  @override
  String get journalEntryNameSubtitle =>
      "Tarih için YYYY, MM veya M, DD veya D; / klasör oluşturur; 'tırnak "
      "içindeki' metin olduğu gibi kalır";
  @override
  String journalEntryNamePreview(String path) => 'Bugünün girdisi: $path';
  @override
  String get journalEntryNameInvalid =>
      'YYYY, bir ay (MM veya M) ve bir gün (DD veya D) gerekir; dosya adında '
      'olamayacak bir şey olmamalı';
  @override
  String get journalTemplateTitle => 'Şablon';
  @override
  String get journalTemplateSubtitle => 'Yeni bir girdinin neyle başladığı';
  @override
  String get journalTemplateNone => 'Yok: tarihli bir başlık';
  @override
  String get journalDayStartTitle => 'Yeni gün şu saatte başlar';
  @override
  String get journalDayStartSubtitle =>
      "Geç mi yatıyorsun? 04:00'te gece bir önceki güne sayılır";
  @override
  String get journalRecent => 'Son girdiler';
  @override
  String journalStreak(int days) => 'Gün olarak seri: $days';
  @override
  String get journalOnThisDay => 'Bu günde';
  @override
  String get journalWeeklyReview => 'Haftalık gözden geçirme';
  @override
  String get journalTasksDone => 'Tamamlanan görevler';
  @override
  String get journalWeekEmpty => 'Bu hafta hiçbir şey yok';
  @override
  String get journalNoEntry => 'Bu gün için girdi yok';
  @override
  String get journalOpenEntry => 'Aç';
  @override
  String get journalNewEntry => 'Yeni günlük girdisi';
  @override
  String get journalShowCalendar => 'Takvimi göster';
  @override
  String get journalFabToday => 'Bugünün günlük girdisi';
  @override
  String get journalEvents => 'Etkinlikler';
  @override
  String get journalDayEntry => 'Günün girdisi';
  @override
  String get journalDayTasks => 'Günün görevleri';
  @override
  String journalWeek(int week) => 'Hafta $week';
  @override
  String journalDueOn(String day) => 'Son tarih $day';
  @override
  String get commandsTitle => 'Komutlar';
  @override
  String get commandsIntro =>
      'Komut paleti yalnızca bulunduğun yerde çalışabilen komutları sunar. '
      'Hepsi burada, her birinin ne zaman göründüğüyle birlikte.';
  @override
  String get commandsKeysNote =>
      'Burada hiçbir şey değiştirilmez. Tuşlar “Klavye kısayolu” bölümünde '
      'ayarlananlardır ve oradaki her değişikliği izler.';
  @override
  String get commandsOpenShortcuts =>
      'Tuşları “Klavye kısayolu” bölümünde değiştir';
  @override
  String get commandsChangeKeyTooltip => '“Klavye kısayolu” bölümünde değiştir';
  @override
  String get commandsSubtitle =>
      'Komut paletinin neyi çalıştırabileceği, ve ne zaman';
  @override
  String get keyboardShortcutsSubtitle => 'Her komutun tuşlarını değiştir';
  @override
  String get commandNeedNone => 'Her zaman kullanılabilir';
  @override
  String get commandNeedOpenNote => 'Açık bir not gerekir';
  @override
  String get commandNeedTextNote => 'Açık bir metin notu gerekir';
  @override
  String get commandNeedProseNote => 'Düz yazı bir not gerekir';
  @override
  String get commandNeedWideWindow => 'Yalnızca geniş pencerede';
  @override
  String get commandNeedDesktop => 'Yalnızca masaüstünde';
  @override
  String get commandNeedNotInZen => 'Zen modunda değil';
  @override
  String get commandNeedZenRoom => 'Masaüstü, bir sekmede açık bir notla';
  @override
  String get commandNeedPreview => 'Önizleme açıkken, bir metin notunda';
  @override
  String get commandNeedTwoEditors => 'Her iki düzenleyici de etkinken';
  @override
  String get searchBoxLabel => 'Ara veya çalıştır';
  @override
  String get searchCloseTooltip => 'Aramayı kapat';
  @override
  String get paletteAll => 'Tümü';
  @override
  String get paletteShowAllBeside => 'Tüm sonuçları yanda göster';
  @override
  String get paletteShowAll => 'Tüm sonuçları göster';
  @override
  String paletteNewNote(String text) => 'Yeni not “$text”';
  @override
  String get paletteFilterFooter => 'filtrelemek için tab';
  @override
  String get paletteHint => 'Not, görev ve komut ara';
  @override
  String get paletteNoResults => 'Eşleşen yok';
  @override
  String get paletteCommands => 'Komutlar';
  @override
  String get paletteNotes => 'Notlar';
  @override
  String get paletteFooter =>
      '↑↓ gezinmek için · ↵ kullanmak için · esc kapatmak için';
  @override
  String get paletteFooterTouch =>
      'Kullanmak için dokun · raptiye onu üstte tutar';
  @override
  String get palettePinned => 'Sabitlenenler';
  @override
  String get palettePin => 'Sabitle';
  @override
  String get paletteUnpin => 'Kaldır';
  @override
  String get palettePinFooter => 'sabitlemek için alt+P';
  @override
  String get spellCheckScanning => 'Not denetleniyor…';
  @override
  String get spellCheckAgain => 'Yeniden denetle';
  @override
  String spellCheckCapped(int count) =>
      'İlk $count tanesi listelendi: birkaçını düzeltin, sonra kalanlar için '
      'yeniden denetleyin';
  @override
  String get dropHint =>
      'Açmak için Markdown dosyalarını, içe aktarmak için bir klasörü bırakın';
  @override
  String get dropNothing => 'Masaüstü bu bırakma için hiçbir dosya vermedi.';
  @override
  String get importFolderAction => 'İçe aktar';
  @override
  String get notionImportTitle => 'Notion dışa aktarımını içe aktar';
  @override
  String get notionImportFailed => 'Notion dışa aktarımı içe aktarılamadı';
  @override
  String get icsImportTitle => 'Olayları bir .ics dosyasından içe aktar';
  @override
  String get icsExportTitle => 'Olayları .ics dosyası olarak dışa aktar';
  @override
  String icsImported(int count) => 'İçe aktarılan olaylar: $count';
  @override
  String icsDuplicates(int count) => 'Takvimde zaten var: $count';
  @override
  String icsExpanded(int events, int lines) =>
      'Gün gün yazılan yinelenen olaylar: $events, toplam $lines olay';
  @override
  String icsUnsupported(int count) =>
      'Yalnızca ilk günde tutulan yinelenen olaylar: $count';
  @override
  String icsSkipped(int count) => 'Dışarıda bırakılan: $count';
  @override
  String get icsImportFailed => 'Bu dosya içe aktarılamadı';
  @override
  String icsExported(int count) => 'Dışa aktarılan olaylar: $count';
  @override
  String get icsExportAll => 'Tüm olaylar';
  @override
  String get icsExportRange => 'Bir aralık seç…';
  @override
  String get icsExportQuestion => 'Hangi olaylar dışa aktarılsın?';
  @override
  String dropRejected(String names) =>
      'Burada yalnızca Markdown dosyaları, EPUB kitapları ve klasörler '
      'açılır: $names';
  @override
  String importFolderTitle(String name) => '“$name” içe aktarılsın mı?';
  @override
  String importFolderBody(int count) =>
      'Markdown dosyaları ($count) kitaplığın yeni bir klasörüne kopyalanır. '
      'Bıraktığınız klasör olduğu gibi kalır.';
  @override
  String importFolderDone(String folder) => '$folder klasörüne aktarıldı';
  @override
  String importFolderEmpty(String name) => '$name içinde Markdown dosyası yok';
  @override
  String get importFolderSettingsTitle => 'Klasör içe aktar';
  @override
  String importFolderBodyPages(int notes, int pages) =>
      'Markdown dosyaları ($notes) kopyalanır, web sayfaları ($pages) notlara '
      'dönüştürülür; hepsi kitaplığın yeni bir klasörüne konur. Özgün klasör '
      'olduğu gibi kalır.';
  @override
  String get importFolderTooLarge =>
      'Bu klasör içe aktarılamayacak kadar büyük';
  @override
  String get importFolderFailed => 'Klasör içe aktarılamadı';
  @override
  String get importFolderReading => 'Klasör okunuyor…';
  @override
  String importFolderSkipped(String folder, int count) =>
      '$folder klasörüne aktarıldı (atlanan dosyalar: $count)';
  @override
  String get epubConvertCommand => 'EPUB’u Markdown’a dönüştür…';
  @override
  String get epubConvertSettingsTitle => 'Bir EPUB’u Markdown’a dönüştür';
  @override
  String get epubConvertReading => 'Kitap okunuyor…';
  @override
  String get convertPerChapter => 'Bölüm başına bir not';
  @override
  String convertPerChapterDetail(int notes, int folders) =>
      'Notlar: $notes · klasörler: $folders';
  @override
  String get convertOneNote => 'Tek not';
  @override
  String get convertOneNoteDetail => 'Kitabın tamamı tek bir notta';
  @override
  String get convertInto => 'Hedef';
  @override
  String get convertTargetNote => 'Markdown notu';
  @override
  String get convertStart => 'Dönüştür';
  @override
  String convertProgress(int done, int total) => 'Yazılıyor: $done / $total';
  @override
  String convertDone(String made, int notes, int pictures) =>
      '$made içine dönüştürüldü (notlar: $notes, resimler: $pictures)';
  @override
  String get epubConvertProtected =>
      'Bu kitap korumalı (DRM): metni dönüştürülemez';
  @override
  String epubConvertNotABook(String name) =>
      '“$name” okunabilir bir EPUB değil';
  @override
  String get epubConvertTooLarge => 'Bu kitap dönüştürmek için çok büyük';
  @override
  String get addBookToLibrary => 'Kütüphaneye ekle';
  @override
  String addBookFailed(String name) => '$name kütüphaneye eklenemedi';
  @override
  String get convertChapterName => 'Bölüm {n}';
  @override
  String get convertOpening => 'Ön sayfalar';
  @override
  String get convertContents => 'İçindekiler';
  @override
  String get epubConvertPickTitle => 'Dönüştürülecek bir EPUB seçin';
  @override
  String get htmlConvertCommand => 'HTML’yi Markdown’a dönüştür…';
  @override
  String get htmlConvertSettingsTitle =>
      'Bir HTML dosyasını Markdown’a dönüştür';
  @override
  String get htmlConvertPickTitle => 'Dönüştürülecek bir HTML dosyası seçin';
  @override
  String get htmlConvertReading => 'Sayfa okunuyor…';
  @override
  String htmlConvertMany(int count) => 'HTML dosyaları: $count';
  @override
  String htmlConvertUnreadable(String name) => '“$name” okunamadı';
  @override
  String get htmlConvertTooLarge => 'Bu sayfa dönüştürülemeyecek kadar büyük';
  @override
  String get htmlConvertCharset => 'Bu sayfanın metin kodlaması desteklenmiyor';
  @override
  String get htmlDropTitle => 'Bırakılan HTML ile ne yapılsın?';
  @override
  String get htmlDropConvertDetail =>
      'Sayfadan, görselleriyle birlikte bir not oluştur';
  @override
  String get htmlDropAttach => 'Ekle';
  @override
  String get htmlDropAttachDetail =>
      'Dosyayı olduğu gibi açık notla birlikte tut';
  @override
  String get htmlDropBoth => 'Ekle ve dönüştür';
  @override
  String get htmlDropBothDetail =>
      'Dosyayı açık notla birlikte tut ve sayfadan bir not oluştur';
  @override
  String get htmlDropNeedsNote => 'Eklemek için kitaplıkta açık bir not olmalı';
  @override
  String get openFileTitle => 'Dosya aç';
  @override
  String get outsideFileNote =>
      'Kitaplık dışı: olduğu yere kaydedilir, dizinlenmez, geçmiş yok, '
      'bağlantılar izlenmez';
  @override
  String get typewriterOn => 'Daktilo modunu aç';
  @override
  String get typewriterOff => 'Daktilo modunu kapat';
  @override
  String get typewriterTitle => 'Daktilo modu';
  @override
  String get formatNoteTitle => 'Markdown’ı düzenle';
  @override
  String get formatNoteDone => 'Not düzenlendi.';
  @override
  String get exportTitle => 'Dışa aktar';

  // Where an export goes: outside the app or into the library.
  @override
  String get exportDestinationOutside => 'Uygulamanın dışına';
  @override
  String get exportDestinationOutsideDetail =>
      'Seçtiğiniz yere, sistem iletişim kutusuyla kaydedilir';
  @override
  String get exportDestinationLibrary => 'Kütüphaneye';
  @override
  String get exportDestinationLibraryDetail =>
      'Bu kütüphanenin bir klasörüne yazılır';
  @override
  String exportDestinationWhat(String format, String name) =>
      '“$name” öğesini $format olarak dışa aktar';

  // Settings: export (#1285).
  @override
  String get settingsSectionExport => 'Dışa aktarma';
  @override
  String get pdfPaperTitle => 'PDF kâğıdı';
  @override
  String get pdfPaperSubtitle =>
      'Dışa aktarılan bir PDF’nin basıldığı sayfa, tüm kütüphaneler için';
  @override
  String get exportFormatMarkdown => 'Markdown';
  @override
  String get exportFormatHtml => 'HTML';
  @override
  String exportDone(String place) => '$place konumuna aktarıldı';
  @override
  String exportFailed(Object error) => 'Dışa aktarma başarısız: $error';
  @override
  String get exportSelectionName => 'Seçim';
  @override
  String get exportLibraryTitle => 'Kitaplığı dışa aktar…';
  @override
  String get exportNoteTitle => 'Notu dışa aktar…';
  @override
  String get exportNoteOpenOne => 'Dışa aktarmak için bir not açın';
  @override
  String get exportFormatPdf => 'PDF';

  @override
  String get exportFormatEpub => 'EPUB';

  @override
  String get exportEpubNoMetadataTitle => 'Üst verisi olmayan kitap';
  @override
  String get exportEpubNoIndex =>
      'Bu klasörün kökünde index.md yok. Kitap klasörün adını '
      'taşıyacak; yazarı, kapağı veya serisi olmayacak.';
  @override
  String get exportEpubNoFrontmatter =>
      'index.md dosyasında frontmatter yok. Kitap klasörün adını '
      'taşıyacak; yazarı, kapağı veya serisi olmayacak.';
  @override
  String get exportAnyway => 'Yine de dışa aktar';
  @override
  String get exportPdfPicture =>
      'PDF, sayfaların bir resmidir; seçilebilir metin için tarayıcı kurun.';

  @override
  String exportPdfEngineFailed(Object reason) =>
      'PDF motoru başarısız oldu ($reason): not bir görüntü olarak '
      'çizildi.';

  @override
  String get exportPdfNoEngineTitle => 'Görsel olarak PDF';

  @override
  String get exportPdfNoEngine =>
      'Bu makinede tarayıcı bulunamadı. Not, sayfaların görüntüsü '
      'olarak çizilir: metin ne seçilebilir ne aranabilir ve uzun '
      'bir not daha uzun sürer.';
  @override
  String get lintFixAll => 'Tümünü düzelt';
  @override
  String get lintTooLong => 'Bu not burada denetlenemeyecek kadar uzun.';
  @override
  String get formatNoteAlreadyTidy => 'Not zaten düzenliydi.';
  @override
  String get lintRulesTitle => 'Markdown kuralları';
  @override
  String get lintRulesSubtitle =>
      'Düzenlemenin çözdüğü şeyler: listelerdeki boş satırlar, görev '
      'kutuları, im sonrası boşluklar ve kod blokları.';
  @override
  String get lintRulesReset => 'Varsayılanlara sıfırla';
  @override
  String lintRulesValue(int on, int all) =>
      on >= all ? 'Tümü ($all)' : '$all içinden $on';
  @override
  String get lintRuleTightLists => 'Sıkı listeler';
  @override
  String get lintRuleTaskMarker => 'Görev imleri';
  @override
  String get lintRuleListSpacing => 'Liste aralıkları';
  @override
  String get lintRuleClosingFence => 'Kod bloğunu kapatma';
  @override
  String get lintRuleFenceLanguage => 'Kod bloğu dili';
  @override
  String get lintRuleJoinWrappedItems => 'Bölünmüş liste öğelerini birleştir';
  @override
  String get lintRuleJoinParagraphLines => 'Bölünmüş paragrafları birleştir';
  @override
  String get lintRuleSplitParagraphLines => 'Satırları paragraflara ayır';
  @override
  String get lintRuleHardBreaksAsParagraphs =>
      'Zorunlu satır sonlarını paragraflara dönüştür';
  @override
  String get tidyOnCloseTitle => 'Kapatırken Markdown’ı düzenle';
  @override
  String get tidyOnCloseSubtitle =>
      'Düzenlediğiniz bir notu kapattığınızda, Markdown’ı “Markdown’ı '
      'düzenle” komutundaki gibi düzenlenir. 4 MB’tan büyük notlar olduğu '
      'gibi bırakılır.';
  @override
  String get typewriterSubtitle =>
      'Yazdığınız satır düzenleyicinin ortasında kalır';
  @override
  String get zenMode => 'Zen modu';
  @override
  String get zoomIn => 'Yakınlaştır';
  @override
  String get zoomOut => 'Uzaklaştır';
  @override
  String get zoomReset => 'Yakınlaştırmayı sıfırla';
  @override
  String get zenModeEnter => 'Zen moduna gir';
  @override
  String get zenModeLeave => 'Zen modundan çık';
  @override
  String get keySpace => 'Boşluk';
  @override
  String get keyEnter => 'Enter';
  @override
  String get keyTab => 'Tab';
  @override
  String get keyEscape => 'Esc';
  @override
  String get keyBackspace => 'Geri al tuşu';
  @override
  String get keyDelete => 'Delete';
  @override
  String get keyArrowUp => 'Yukarı';
  @override
  String get keyArrowDown => 'Aşağı';
  @override
  String get keyArrowLeft => 'Sol';
  @override
  String get keyArrowRight => 'Sağ';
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
  String get shortcutNone => 'Kısayol yok';
  @override
  String get shortcutRestoreDefaults => 'Varsayılanları geri yükle';
  @override
  String get shortcutRestoreDefaultsConfirm =>
      "Tüm kısayollar Niman'ın sunduğu hâline döndürülsün mü?";
  @override
  String get shortcutRevert => 'Varsayılana dön';
  @override
  String get shortcutClear => 'Kısayolu kaldır';
  @override
  String get shortcutCapturePrompt =>
      "Tuşlara basın. Esc ve Tab da kaydedilir: çıkış İptal'dir.";
  @override
  String get shortcutCaptureNeedsModifier =>
      'Ctrl, Alt veya Meta ekleyin: tek başına bir tuş yazmak içindir.';
  @override
  String get shortcutMove => 'Taşı';
  @override
  String get shortcutUseAnyway => 'Yine de kullan';
  @override
  String get shortcutUndo => 'Geri al';
  @override
  String get shortcutRedo => 'Yinele';
  @override
  String shortcutCaptureTitle(String command) => '$command için tuşlar';
  @override
  String shortcutConflict(String keys, String other) =>
      '$keys zaten $other komutunun. Buraya taşınsın mı? $other kısayolsuz '
      'kalacak.';
  @override
  String shortcutTakesEditorKey(String keys, String what) =>
      '$keys metin alanlarında ve düzenleyicide $what da demek. Orada '
      'komutunuz onu alacak.';
  @override
  String shortcutCursorTakesEditorKey(String keys, String what) =>
      '$keys metin alanlarında ve düzenleyicide $what da demek. Orada bu imleç '
      'tuşu onu alacak.';
  @override
  String get openFileMissing => 'Bu notun dosyası diskte yok';
  @override
  String get openFileFailed => 'Bu not Niman dışında açılamadı';
  @override
  String get attachmentUnreadable => 'Bu dosya gösterilemedi.';
  @override
  String get attachmentMissing => 'Bu dosya diskte yok.';
  @override
  String get attachmentOpenFailed => 'Bu dosya Niman dışında açılamadı.';
  @override
  String get pictureEditAction => 'Döndür ve kırp';
  @override
  String get pictureRotateLeft => 'Sola döndür';
  @override
  String get pictureRotateRight => 'Sağa döndür';
  @override
  String get pictureSaveCopy => 'Kopya olarak kaydet';
  @override
  String get pictureReplace => 'Aslını değiştir';
  @override
  String pictureSaved(String name) => '$name olarak kaydedildi';
  @override
  String get pictureReplaced => 'Değiştirildi. Eski resim çöp kutusunda.';
  @override
  String get pictureEditFailed => 'Resim kaydedilemedi.';
  @override
  String get copyPlaceLink => 'Bu konumun bağlantısını kopyala';
  @override
  String get placeLinkCopied => 'Bağlantı kopyalandı';
  @override
  String pdfPageLabel(String name, int page) => '$name, s. $page';
  @override
  String get annotationsFolderTitle => 'Açıklamalar klasörü';
  @override
  String get annotationsFolderSubtitle =>
      "Bir PDF'e veya kitaba açıklama ekleyen notlar";
  @override
  String get captureFolderTitle => 'Web kayıtları klasörü';
  @override
  String get captureFolderSubtitle =>
      'Yeni not olarak kaydedilen web sayfaları ve alıntılar';

  // Settings: export folder (#1286).
  @override
  String get exportOpensInTitle => 'Dışa aktarma klasörü';
  @override
  String get exportOpensInSubtitle =>
      'Bir dışa aktarmanın kaydetme penceresinin açıldığı yer';
  @override
  String get exportOpensInSystem => 'Sistemin açtığı yer';
  @override
  String get exportOpensInLibrary => 'Bu kütüphanenin klasörü';
  @override
  String get annotationNoteSuffix => 'Açıklama';
  @override
  String get annotateAction => 'Açıklama ekle';
  @override
  String get annotationCommentHint => 'Yorumunuz';
  @override
  String get annotationSaved => 'Açıklama kaydedildi';
  @override
  String get annotationOpenNote => 'Notu aç';
  @override
  String get annotationFailed => 'Açıklama kaydedilemedi';

  @override
  String get bookmarks => 'Yer imleri';

  @override
  String get bookmark => 'Yer imi';

  @override
  String get bookmarkAdd => 'Buraya yer imi koy';

  @override
  String get bookmarkRemove => 'Yer imini kaldır';

  @override
  String get bookmarkRemoved => 'Yer imi kaldırıldı';

  @override
  String get bookmarkFailed => 'Yer imi kaydedilemedi';

  @override
  String get bookmarkNeedsLibrary => 'Yer imi tutmak için kitaplığa ekleyin.';

  // Reading in incognito.
  @override
  String get incognitoRead => 'Gizli modda oku';

  @override
  String get incognitoStop => 'Gizli modu kapat';

  @override
  String get incognitoOn => 'Gizli mod: okuma yeri kaydedilmiyor';

  @override
  String get incognitoTurnOff => 'Kapat';

  @override
  String get incognitoAsk =>
      'Kayıtlı yere mi dönülsün, buradan mı devam edilsin? Devam edilirse '
      'kayıtlı yer burası olur.';

  @override
  String get incognitoGoBack => 'Kayıtlı yere dön';

  @override
  String get incognitoGoOn => 'Buradan devam et';

  @override
  String get bookmarksFilter => 'Yer imlerini filtrele';

  @override
  String get bookmarksEmpty =>
      'Henüz yer imi yok. Yer imi düğmesi okuduğunuz yeri saklar.';

  @override
  String get bookmarkRename => 'Yer imini yeniden adlandır';

  @override
  String get movedToTrash => 'Çöp kutusuna taşındı';
  @override
  String get movedMessage => 'Taşındı';
  @override
  String treeMarkedCount(int count) => 'Seçili: $count';
  @override
  String get holidaysTitle => 'Bayramlar ve özel günler';
  @override
  String get holidaysShownTitle => 'Özel gün süslemeleri';
  @override
  String get holidaysShownSubtitle =>
      'Özel günlerde ana sayfada bir çizim, notlarda asla';
  @override
  String get holidaysMotionTitle => 'Animasyon';
  @override
  String get holidaysMotionSubtitle => 'Günde bir kez, üç saniyeden kısa';
  @override
  String get holidaysDaysTitle => 'Günler';
  @override
  String get holidaysDaysSubtitle =>
      'Başlangıçta dilinin günleri, tek tek seçilebilir';
  @override
  String holidaysDaysValue(int on, int all) => '$on/$all';
  @override
  String get holidaysForEveryone => 'Herkes için';
  @override
  String get holidaysForLanguage => 'Dilin için';
  @override
  String get holidaysOthers => 'Diğerleri';
  @override
  String holidayName(Holiday holiday) => switch (holiday) {
    Holiday.newYear => 'Yılbaşı',
    Holiday.valentine => 'Sevgililer Günü',
    Holiday.easter => 'Paskalya',
    Holiday.bookDay => 'Dünya Kitap Günü',
    Holiday.halloween => 'Cadılar Bayramı',
    Holiday.christmas => 'Noel',
    Holiday.epiphany => 'Epifani',
    Holiday.lunarNewYear => 'Ay Yeni Yılı',
    Holiday.carnival => 'Karnaval',
    Holiday.firstMarch => 'Bir Mart (Mărțișor)',
    Holiday.midsummer => 'Yaz ortası',
    Holiday.diwali => 'Diwali',
    Holiday.saintNicholas => 'Aziz Nikola Günü',
  };
  @override
  String get treeBoxesTitle => 'Onay kutuları her zaman görünür';
  @override
  String get treeBoxesSubtitle =>
      'Dosya listesindeki her satırın sonundaki onay kutusu, satırı tıklamayla '
      'işaretler; bir notu açmak işaretleri korur. Yalnızca masaüstünde.';
  @override
  String get selectRowAction => 'Seç';
  @override
  String get selectAllInFolderAction => 'Klasördeki tüm dosyaları seç';
  @override
  String get deselectInFolderAction => 'Klasördeki dosyaların seçimini kaldır';
  @override
  String get selectionCloseTooltip => 'Tüm seçimi kaldır';
  @override
  String get deletedMessage => 'Silindi';
  @override
  String deleteForeverConfirm(String name) => '$name kalıcı olarak silinecek';

  @override
  String deleteNotesToo(int count) => 'İlgili notları da sil ($count)';

  @override
  String get deleteFileOnly => 'Yalnızca dosyayı sil';
  @override
  String get chooseDestination => 'Hedefi seç';
  @override
  String get libraryRoot => 'Kütüphane kökü';
  @override
  String moveTitle(String name) => '$name taşınacak';
  @override
  String headingLevelLabel(int level) => '$level düzeyi başlık';

  // Quick note tab and picker.
  @override
  String get quickNoteEmpty =>
      'Henüz hızlı not yok. Kalıcı bir not seçin veya yeni oluşturun — '
      'hızlı not burada açılır.';
  @override
  String get quickNoteChooseAction => 'Not seç…';
  @override
  String get quickNoteCreateAction => 'Yeni not oluştur…';
  @override
  String get quickNoteNewTitle => 'Yeni hızlı not';
  @override
  String get quickNotePickerTitle => 'Hızlı not seç';

  // Folder picker (T-TK-07).
  @override
  String get folderPickerNewFolder => 'Yeni klasör';
  @override
  String get folderPickerEmpty => 'Henüz klasör yok';
  @override
  String get folderPickerFilter => 'Klasörleri filtrele';
  @override
  String get listFolderTitle => 'Liste klasörü';
  @override
  String get attachmentsFolderTitle => 'Ekler klasörü';

  // Trash (M1).
  @override
  String get trashEmpty => 'Çöp kutusu boş';
  @override
  String get trashFilterHint => 'Ada göre süz';
  @override
  String get trashNoMatches => 'Eşleşme yok';
  @override
  String get trashEmptyAction => 'Çöp kutusunu boşalt';
  @override
  String get trashEmptyConfirm =>
      "Bu, çöp klasöründeki her şeyi kalıcı olarak siler, Niman'ın "
      'oraya koymadığı öğeler dahil.';
  @override
  String trashDeleteConfirm(String name) =>
      '$name kalıcı olarak silinecek (dönüş yok)';
  @override
  String get trashDeletePermanently => 'Kalıcı olarak sil';
  @override
  String get trashActionFailed => 'Not geri yüklenemedi veya silinemedi';
  @override
  String get trashEmptyFailed => 'Çöp kutusu boşaltılamadı';

  // The open/create library screen.
  @override
  String get openLibraryIntro =>
      'Markdown notları olan bir klasörü kütüphaneniz olarak açın';
  @override
  String get openLibraryExisting => 'Mevcut olanı aç';
  @override
  String get openLibraryCreate => 'Yeni oluştur';
  @override
  String get openLibraryCreateTitle => 'Yeni kütüphane oluştur';
  @override
  String get openLibraryFolderName => 'Klasör adı';
  @override
  String get openLibraryChooseFolder => 'Kütüphane klasörünü seç';
  @override
  String get openLibraryNoneInDocuments =>
      'Burada henüz kitaplık yok: bir tane oluşturun.';
  @override
  String get openLibraryChooseParent =>
      'Kütüphanenin oluşturulacağı klasörü seç';
  @override
  String get openLibraryUnsupported =>
      'Bu klasör desteklenmiyor. Bir depolama klasörü seçin.';
  @override
  String get indexingTitle => 'Dizine ekleniyor…';
  @override
  String get indexingPartial =>
      'Dizine ekleme sürüyor: sonuçlar eksik olabilir.';
  @override
  String indexingCount(int done, int total) => "$total notun $done'ı";

  // The known-library list on the home screen (T-ML-05, T-ML-07).
  @override
  String get knownLibrariesTitle => 'Kütüphaneleriniz';
  @override
  String get libraryUnreachable => 'Ulaşılamıyor';
  @override
  String get libraryOpenedToday => 'Bugün açıldı';
  @override
  String get libraryOpenedYesterday => 'Dün açıldı';
  @override
  String libraryOpenedDaysAgo(int days) => '$days gün önce açıldı';
  @override
  String libraryOpenedOn(DateTime when) {
    final d = when.day.toString().padLeft(2, '0');
    final m = when.month.toString().padLeft(2, '0');
    return '${when.year}-$m-$d tarihinde açıldı';
  }

  @override
  String get libraryOpenNow => 'Şimdi aç';
  @override
  String get switchLibraryTitle => 'Kütüphaneyi değiştir';
  @override
  String get libraryForget => 'Unut';
  @override
  String libraryForgetTitle(String name) => '“$name” unutulsun mu?';
  @override
  String get libraryForgetExplained =>
      'Bu listeden kaybolur. Klasör, notlar ve içindeki kütüphane '
      'ayarları değişmez; yeniden açınca geri döner.';

  @override
  String get libraryForgetOpenExplained =>
      'Bu kitaplık şu anda açık: önce kapanır, sonra listeden çıkar. '
      'İçindeki klasör, notlar ve kitaplık ayarları olduğu gibi kalır; '
      'yeniden açtığınızda geri gelir.';

  // Android storage access.
  @override
  String get storageAccessAction => 'Dosya erişimine izin ver';
  @override
  String get storageAccessNeeded =>
      'Niman, “Tüm dosyalara erişim” olmadan notlarınızı okuyamaz. Bir '
      'kütüphane açmak için izin verin.';
  @override
  String get storageAccessExplained =>
      'Niman notlarınızı düz dosyalar olarak okur, bu yüzden Android '
      'tüm dosyalara erişime izin vermelidir. Hiçbir şey yüklenmez, '
      'yalnızca seçtiğiniz kütüphane klasörü okunur.';
  @override
  String folderAccessDenied(Object error) =>
      'Sistem klasöre erişim vermedi: $error';
  @override
  String folderPickFailed(Object error) => 'Klasör seçilemedi: $error';

  // Settings screen rows and messages.
  @override
  String get libraryPathTitle => 'Kütüphane yolu';
  @override
  String get reindexTitle => 'Dekoru şimdi yeniden oluştur';
  @override
  String get reindexDone => 'Dekor yeniden oluşturuldu';
  @override
  String get reindexFailed => 'Kütüphane yeniden okunamadı';
  @override
  String get closeLibraryTitle => 'Kütüphaneyi kapat';
  @override
  String get exportLogTitle => 'Hata ayıklama kayıtlarını dışa aktar';
  @override
  String get exportLogSubtitle =>
      'Kaydedilen olayları seçeceğiniz dosyaya kaydet';
  @override
  String get exportLogEmpty => 'Hata ayıklama kayıt tamponu boş';
  @override
  String get quickNoteUnset => 'Henüz ayarlanmadı';
  @override
  String exportLogDone(Object target) =>
      'Kayıtlar $target konumuna dışa aktarıldı';
  @override
  String exportLogFailed(Object error) => 'Dışa aktarma başarısız: $error';

  // Replace results (T-M3-10).
  @override
  String replaceNoMatch(String term) =>
      '“$term” tam kelime eşleşmesi bulunamadı';
  @override
  String replaceDone(int occurrences, String term, int notes) =>
      '“$term”ın $occurrences gösterimi $notes notta değiştirildi';
  @override
  String replaceSkipped(int skipped) => ' ($skipped açık not atlandı)';
  @override
  String replacePreviewEmpty(String term, String? only) =>
      '“$term” için tam kelime eşleşmesi yok'
      '${only == null ? ' bulunamadı' : ' $only içinde bulundu'}';
  @override
  String get replaceScopeWholeLibrary => 'tüm kütüphane';
  @override
  String replaceScopeNote(String note) => '$note içinde';
  @override
  String replaceScopeNotes(int count) =>
      count == 1 ? '1 notta' : '$count notta';
  @override
  String replaceWriteFailed(int count) =>
      count == 1 ? ' (1 not yazılamadı)' : ' ($count not yazılamadı)';

  // About (issue #80).
  @override
  String get versionTitle => 'Sürüm';
  @override
  String get changelogTitle => 'Değişiklik geçmişi';
  @override
  String get changelogEmpty => 'Değişiklik geçmişi girişleri yok';
  @override
  String get changelogProjectsNotice =>
      'Projeler yoğun geliştirme aşamasında: çalışma biçimleri gelecek '
      'güncellemelerde hâlâ değişebilir.';

  @override
  String changelogWhatsNew(String version) => 'Sürüm $version yenilikleri';

  // Note history (issues #13, #55, #67).
  @override
  String get noteHistoryTitle => 'Geçmiş';
  @override
  String get noteMenuTooltip => 'Not işlemleri';
  @override
  String get historyCurrentVersion => 'Geçerli sürüm';
  @override
  String get historyCurrentSubtitle => 'Notun şu anki hâli';
  @override
  String get historyToday => 'Bugün';
  @override
  String get historyYesterday => 'Dün';
  @override
  String get historyReasonSession => 'düzenleme öncesi';
  @override
  String get historyReasonInterval => 'düzenleme sırasında';
  @override
  String get historyReasonRestore => 'geri yükleme öncesi';
  @override
  String get historyReasonSync => 'eşitleme öncesi';
  @override
  String get historyReasonReplace => 'değiştirme öncesi';
  @override
  String get historyReasonExternal => 'Niman dışında değiştirildi';
  @override
  String get historyReasonUnknown => 'kurtarılan';
  @override
  String get historySyncBase => 'eşitleme tabanı';
  @override
  String get historyEmpty =>
      'Henüz sürüm yok. Niman, notu düzenlemeye başladığınızda bir sürüm, '
      'ardından siz yazarken en fazla birkaç dakikada bir yeni sürüm saklar.';
  @override
  String historyKept(int kept, int limit) =>
      'Saklanan sürümler: $kept / $limit';
  @override
  String get historyBaseKept => 'Eşitleme tabanı sınırın ötesinde de saklanır.';
  @override
  String get historyOff =>
      'Bu kütüphanede geçmiş kapalı (Ayarlar, Çöp kutusu ve kronoloji).';
  @override
  String get historyKeepAction => 'Bu sürümü sakla…';
  @override
  String get historyKeepTitle => 'Sürümü şu adla sakla';
  @override
  String historyKeptDone(String name) => '"$name" olarak saklandı';
  @override
  String get historyReasonKept => 'elle saklandı';
  @override
  String get historyKeptRelease => 'Saklamayı bırak';
  @override
  String get historyCompareTooltip => 'İki sürümü karşılaştır';
  @override
  String get historyCompareAction => 'Karşılaştır';
  @override
  String get historyComparePick => 'Karşılaştırmak için iki sürüm seçin';
  @override
  String get historyCompareVersionsSubtitle =>
      'Eski sürümden yeni sürüme neyin değiştiği';
  @override
  String get historyLoadFailed => 'Geçmiş okunamadı';
  @override
  String get historyCompareSubtitle => 'Geçerli sürümle karşılaştırıldı';
  @override
  String get historyTabChanges => 'Değişiklikler';
  @override
  String get historyTabVersion => 'Sürüm';
  @override
  String get historyNoChanges => 'Metin geçerli sürümle aynı.';
  @override
  String get historyRestoreAction => 'Bu sürümü geri yükle';
  @override
  String historyRestoreConfirmTitle(String when) =>
      '$when tarihli sürüm geri yüklensin mi?';
  @override
  String get historyRestoreConfirmBody =>
      'Geçerli metin önce geçmişe kaydedilir, böylece her zaman geri '
      'dönebilirsiniz.';
  @override
  String get historyRestoreConfirm => 'Geri yükle';
  @override
  String historyRestored(String when) => '$when tarihli sürüm geri yüklendi';
  @override
  String get historyRestoreFailed => 'Sürüm geri yüklenemedi';
  @override
  String get actionUndo => 'Geri al';
  @override
  String diffLineRange(int start, int end) => 'Satır $start–$end';
  @override
  String diffLineSingle(int line) => 'Satır $line';
  @override
  String diffUnchanged(int count) => '$count değişmemiş satır';
  @override
  String get historyTakeHunk => 'Burada geri al';
  @override
  String historyRestoreSelectedAction(int count) =>
      count == 1 ? '1 değişikliği geri al' : '$count değişikliği geri al';
  @override
  String get historyRestoreSelectedConfirmBody =>
      'Seçtiğin değişiklikler bu sürümün metnine döner. Notun şu anki hâli '
      'önce sürüm olarak saklanır, böylece bunu geri alabilirsin.';
  @override
  String get historyNoteChangedReloaded =>
      'Sen buradayken not değişti — karşılaştırma yenilendi.';
  @override
  String get historyVersionsTitle => 'Saklanacak sürüm sayısı';
  @override
  String get historyVersionsSubtitle => 'Her not için';
  @override
  String historyVersionsValue(int count) => count == 0 ? 'Yok' : '$count';
  @override
  String get historyIntervalTitle => 'Yeni sürümler arasında en az';
  @override
  String get historyIntervalSubtitle =>
      'Yazarken; bir notu düzenlemeye başlamak her zaman bir sürüm saklar';
  @override
  String get historyIntervalOff => 'Hiçbir sürüm saklanmıyor';
  @override
  String historyIntervalValue(int minutes) => '$minutes dk';
  @override
  String get settingsSectionTranscription => 'Metne dökme';
  @override
  String get transcriptionModelTitle => 'Model';
  @override
  String get transcriptionModelNone => 'Yok';
  @override
  String get transcriptionLanguageTitle => 'Dil';
  @override
  String get transcriptionLanguageSubtitle =>
      'Kayıtlarınızda konuşulan dil. Dili belirtmek, otomatik algılamadan '
      'daha doğru sonuç verir.';
  @override
  String transcriptionLanguageApp(String language) =>
      'Uygulamayla aynı ($language)';
  @override
  String get transcriptionLanguageDetect => 'Otomatik algıla';
  @override
  String get transcriptionModelsTitle => 'Metne dökme modelleri';
  @override
  String transcriptionModelsUsed(String size) => '$size kullanılıyor';
  @override
  String get transcriptionModelsInstalled => 'İndirilenler';
  @override
  String get transcriptionModelsDownloading => 'İndiriliyor';
  @override
  String get transcriptionModelsAvailable => 'Kullanılabilir';
  @override
  String get transcriptionModelsFooter =>
      'Modeller bu cihazda uygulamanın depolama alanında kalır. Kitaplığa '
      'kopyalanmaz ve eşitlenmez.';
  @override
  String get transcriptionModelDefault => 'Varsayılan';
  @override
  String get transcriptionModelSlow => 'Yavaş';
  @override
  String get transcriptionModelHintTiny => 'En hızlı, en az doğru';
  @override
  String get transcriptionModelHintBase => 'Hız ve doğruluk arasında iyi denge';
  @override
  String get transcriptionModelHintSmall =>
      'Daha doğru, yaklaşık 3× daha yavaş';
  @override
  String get transcriptionModelHintMedium => 'Çok doğru, telefonda yavaş';
  @override
  String get transcriptionModelHintLarge => 'En doğru, çok bellek gerektirir';
  @override
  String transcriptionModelDeleteTitle(String model) =>
      '$model modeli silinsin mi?';
  @override
  String transcriptionModelDeleteBody(String size) =>
      'Bu işlem $size yer açar. Modeli daha sonra yeniden indirebilirsiniz.';
  @override
  String get downloadFailed =>
      'İndirme başarısız oldu. Bağlantınızı kontrol edip yeniden deneyin.';
  @override
  String get actionRetry => 'Yeniden dene';
  @override
  String get decimalSeparator => ',';
  @override
  String get downloadRetrying => 'Bağlantı koptu, yeniden deneniyor…';
  @override
  String downloadPaused(String progress) => '$progress noktasında duraklatıldı';
  @override
  String get actionResume => 'Devam et';
  @override
  String get audioTranscribe => 'Metne dök';
  @override
  String get audioTrim => 'Kırp';
  @override
  String get audioTrimWavOnly => 'Yalnızca WAV klipleri kırpılabilir';
  @override
  String get audioTrimFailed => 'Klip kırpılamadı.';
  @override
  String get audioTrimReplaced => 'Değiştirildi. Eski klip çöp kutusunda.';
  @override
  String get audioTranscriptNote => 'Dökümü not olarak kaydet';
  @override
  String audioTranscriptNoteExists(String name) =>
      '$name zaten var. Değiştirilsin mi?';
  @override
  String get audioTranscriptNoteFailed => 'Not kaydedilemedi.';
  @override
  String get audioTranscribeUnsupported => 'Bu cihazda yalnızca WAV kayıtları';
  @override
  String get transcriptionQueued => 'Sırada';
  @override
  String get transcriptionPreparing => 'Ses hazırlanıyor…';
  @override
  String transcriptionRunning(int percent) => 'Metne dökülüyor… %$percent';
  @override
  String transcriptionWaitingForModel(String model, int percent) =>
      '$model indiriliyor · %$percent';
  @override
  String get transcriptionSaved => 'Metin açıklamaya eklendi';
  @override
  String get transcriptionNoSpeech => 'Bu kayıtta konuşma algılanmadı';
  @override
  String get transcriptionFailed => 'Metne dökme başarısız oldu';
  @override
  String get transcriptionPickModelTitle => 'Bir model seçin';
  @override
  String get transcriptionPickModelBody =>
      'Metne dökme bu cihazda yapılır ve kayıt hiçbir yere gönderilmez. Model '
      'yalnızca bir kez indirilir.';
  @override
  String get transcriptionPickModelAction => 'İndir ve metne dök';
  @override
  String get transcriptionModelRecommended => 'Önerilen';
  @override
  String get transcriptionExistingTitle => 'Bu kaydın zaten bir açıklaması var';
  @override
  String get transcriptionExistingBody =>
      'Metinle değiştirilsin mi, yoksa metin altına mı eklensin?';
  @override
  String get transcriptionAppend => 'Altına ekle';
  @override
  String get transcriptionReplace => 'Değiştir';
  @override
  String get settingsSectionSync => 'Eşitleme';
  @override
  String get syncNotConfigured => 'Bu kütüphane için ayarlanmadı';
  @override
  String get syncNeverSynced => 'Hiç eşitlenmedi';
  @override
  String syncLastSynced(String when) => 'Eşitlendi: $when';
  @override
  String get syncRunning => 'Eşitleniyor…';
  @override
  String syncScreenSubtitle(String library) => 'Kütüphane: $library';
  @override
  String get syncUrlLabel => 'Klasör adresi';
  @override
  String get syncUrlRequired => 'Sunucu adresini girin';
  @override
  String get syncUrlHint =>
      'Klasör mevcut olmalı. Adresi sunucunun gösterdiği gibi '
      'kopyalayın.';
  @override
  String get syncBackendWebdav => 'WebDAV sunucusu';
  @override
  String get syncBackendFolder => 'Yerel klasör';
  @override
  String get syncFolderLabel => 'Klasör';
  @override
  String get syncFolderChoose => 'Bir klasör seç…';
  @override
  String get syncFolderHint =>
      'Bu cihazdaki, başka bir aracın eşitlenmiş tuttuğu bir klasör — '
      'Syncthing, Dropbox, OneDrive, Google Drive. Kitaplık onunla bir '
      'sunucuyla olduğu gibi eşitlenir.';
  @override
  String get syncFolderRequired => 'Önce bir klasör seçin';
  @override
  String get syncHttpWarning =>
      'Şifrelenmemiş bağlantı: VPN üzerinden veya yerel ağda '
      'sorun değil.';
  @override
  String get syncUserLabel => 'Kullanıcı';
  @override
  String get syncUserHint => 'Sunucu kimlik bilgisi istemiyorsa boş bırakın.';
  @override
  String get syncPasswordLabel => 'Parola';
  @override
  String get syncPasswordHint =>
      'Kütüphane dosyalarında değil, bu cihazın anahtar '
      'zincirinde saklanır.';
  @override
  String get syncPasswordKeepHint =>
      'Kayıtlı parolayı korumak için boş bırakın.';
  @override
  String get syncShowPassword => 'Parolayı göster';
  @override
  String get syncHidePassword => 'Parolayı gizle';
  @override
  String get syncTestAction => 'Bağlantıyı test et';
  @override
  String get syncTesting => 'Test ediliyor…';
  @override
  String get syncRetargetWarning =>
      'Yeni bir adres veya kullanıcıyla sonraki eşitleme, ilk '
      'eşitleme olarak baştan başlar.';
  @override
  String get syncTestOk => 'Bağlantı çalışıyor';
  @override
  String get syncModeFull => 'Tam mod';
  @override
  String get syncModeCompatible => 'Uyumlu mod';
  @override
  String syncTestOkSubtitle(String mode, int ms) => '$mode · $ms ms';
  @override
  String get syncCapBasic => 'Okuma, yazma ve silme';
  @override
  String get syncCapEtags => 'Dosya parmak izleri (ETag)';
  @override
  String get syncCapNoEtags => 'Dosya parmak izi yok (ETag)';
  @override
  String get syncCapNoEtagsDetail =>
      'Boyutu ve tarihi karşılaştırır; emin olamazsa yeniden '
      'indirir';
  @override
  String get syncCapGuarded => 'Korumalı yazma';
  @override
  String get syncCapUnguarded => 'Korumasız yazma';
  @override
  String get syncCapUnguardedDetail =>
      'Yazmadan hemen önce sunucudaki dosyayı denetler';
  @override
  String get syncCapMove => 'Yeniden yüklemeden yeniden adlandırır';
  @override
  String get syncCapNoMove => 'Sunucuda yeniden adlandırma yok';
  @override
  String get syncCapNoMoveDetail =>
      'Yeniden adlandırma, silme ve yeni yüklemeye dönüşür';
  @override
  String get syncCompatibleNote =>
      'Uyumlu modda eşitleme aynı şekilde çalışır, yalnızca '
      'birkaç istek daha gönderilir.';
  @override
  String get syncTestInvalidUrl => 'Geçerli bir adres değil';
  @override
  String get syncTestInvalidUrlHint =>
      'İçinde kullanıcı veya parola olmadan bir http:// ya da '
      'https:// adresi girin.';
  @override
  String get syncTestOffline => 'Sunucuya ulaşılamıyor';
  @override
  String get syncTestOfflineHint =>
      'VPN açık mı? 10.x veya 192.168.x adresi yalnızca aynı '
      'ağdan çalışır.';
  @override
  String get syncTestAuth => 'Kullanıcı veya parola reddedildi';
  @override
  String get syncTestAuthHint => 'Kontrol edip yeniden test edin.';
  @override
  String get syncTestNotFound => 'Klasör mevcut değil';
  @override
  String get syncTestNotFoundHint => 'Sunucuda oluşturun veya adresi düzeltin.';
  @override
  String get syncTestUnsupported => 'WebDAV klasörü değil';
  @override
  String get syncTestUnsupportedHint =>
      'Sunucu yanıt veriyor, ama WebDAV olarak değil.';
  @override
  String get syncTestFailed => 'Test başarısız oldu';
  @override
  String get syncSaveFailed =>
      'Ayarlar kaydedilmedi: parola burada saklanamadı.';
  @override
  String get syncTestCertificate => 'Sertifikaya güvenilmiyor';
  @override
  String get syncTestCertificateHint =>
      'Sertifika doğrulanamıyor. Yalnızca parmak izi sunucunun gösterdiğiyle '
      'eşleşiyorsa güvenin.';
  @override
  String get syncCertTrustTitle => 'Bu sertifikaya güvenilsin mi?';
  @override
  String syncCertTrustBody(String host, String fingerprint) =>
      '$host için sertifika doğrulanamıyor.\n\nSHA-256 parmak '
      'izi:\n$fingerprint\n\nYalnızca beklediğiniz sertifika ise '
      'güvenin. Niman bu hedef için yalnızca bu sertifikayı kabul eder, '
      'başkasını kabul etmez.';
  @override
  String get syncCertTrustAction => 'Bu sertifikaya güven';
  @override
  String get syncCertTrustedTitle => 'Sertifikaya güvenildi';
  @override
  String syncCertTrustedSubtitle(String fingerprint) => 'SHA-256 $fingerprint';
  @override
  String get syncCertForgetTitle => 'Bu sertifika unutulsun mu?';
  @override
  String get syncCertForgetBody =>
      'Bu hedef cihazın sertifika deposuna karşı yeniden sınanır ve kendinden '
      'imzalı bir sertifikanın bir kez daha onaylanması gerekir. Başka hiçbir '
      'şey değişmez.';
  @override
  String get syncCertForgetAction => 'Unut';
  @override
  String get syncNowAction => 'Şimdi eşitle';
  @override
  String get syncSectionServer => 'Sunucu';
  @override
  String get syncServerRow => 'Adres, kullanıcı ve parola';
  @override
  String get syncRetestTitle => 'Sunucuyu yeniden test et';
  @override
  String syncProbedAgo(String when) => 'Son test: $when';
  @override
  String get syncDisconnectTitle => 'Bu kütüphanenin bağlantısını kes';
  @override
  String get syncDisconnectSubtitle => 'Dosyalar burada ve sunucuda kalır';
  @override
  String get syncDisconnectConfirmTitle => 'Eşitleme bağlantısı kesilsin mi?';
  @override
  String get syncDisconnectConfirmBody =>
      'Bu kütüphane bu cihazda artık eşitlenmez. Ne burada ne '
      'sunucuda hiçbir dosya silinmez. Yeniden bağlarsanız ilk '
      'eşitleme baştan başlar.';
  @override
  String get syncDisconnectConfirm => 'Bağlantıyı kes';
  @override
  String get syncFirstTitle => 'İlk eşitleme';
  @override
  String get syncFirstIntro =>
      'Kütüphaneyi sunucudaki klasörle karşılaştırdım:';
  @override
  String get syncFirstUpload => 'Yüklenecek';
  @override
  String get syncFirstDownload => 'İndirilecek';
  @override
  String get syncFirstBoth => 'Her iki tarafta';
  @override
  String get syncFirstBothHint =>
      'Aynı olanlar: aktarım yok. Farklı olanlar: çözülecek';
  @override
  String get syncFirstNoDelete =>
      'İlk eşitleme ne burada ne sunucuda hiçbir şey silmez.';
  @override
  String get syncStartAction => 'Başlat';
  @override
  String syncMassTrashTitle(int count) =>
      '$count dosya çöp kutusuna taşınsın mı?';
  @override
  String syncMassTrashBody(int count, int total) =>
      'Eşitlenen $total dosyadan $count tanesi sunucuda yok. Bu '
      'genellikle yanlış bir adres, bağlanmamış bir NAS diski ya '
      'da yanlışlıkla boşaltılmış bir klasör demektir.';
  @override
  String get syncMassTrashHint =>
      'Bunları gerçekten başka bir cihazda sildiyseniz '
      'onaylayın: burada çöp kutusuna gidecekler.';
  @override
  String get syncMassTrashConfirm => 'Çöp kutusuna taşı';
  @override
  String syncMassDeleteTitle(int count) =>
      '$count dosya sunucudan silinsin mi?';
  @override
  String syncMassDeleteBody(int count, int total) =>
      'Eşitlenen $total dosyadan $count tanesi burada yok. '
      'Bunları siz silmediyseniz iptal edin ve kütüphane '
      'klasörünü kontrol edin.';
  @override
  String get syncMassDeleteConfirm => 'Sunucudan sil';
  @override
  String get syncStageConnecting => 'Sunucuya bağlanılıyor…';
  @override
  String get syncStageComparing => 'Sunucuyla karşılaştırılıyor…';
  @override
  String syncStageApplying(int done, int total) =>
      'Eşitleniyor · $done / $total';
  @override
  String get syncStatusWarnings => 'Uyarılarla eşitlendi';
  @override
  String syncConflictsHeader(int count) =>
      'Burada ve sunucuda değişti · $count';
  @override
  String get syncConflictHint => 'İki sürüme de dokunulmadı';
  @override
  String get syncResolveAction => 'Çöz';
  @override
  String syncFailuresHeader(int count) => 'Eşitlenmedi · $count';
  @override
  String get syncFailuresHint => 'Sonraki eşitlemede yeniden denenecek';
  @override
  String get syncAbortAuth => 'Parola sunucu tarafından reddedildi';
  @override
  String get syncAbortMissingPassword => 'Kayıtlı parola yok';
  @override
  String get syncAbortOffline => 'Sunucuya ulaşılamıyor';
  @override
  String get syncAbortRemoteMissing => 'Sunucudaki klasör artık yok';
  @override
  String get syncAbortUnsupported => 'Sunucu artık WebDAV olarak çalışmıyor';
  @override
  String get syncAbortFailed => 'Eşitleme başarısız oldu';
  @override
  String get syncAbortNotConfirmed => 'Eşitleme iptal edildi';
  @override
  String get syncAbortNothingTouched =>
      'Hiçbir dosyaya dokunulmadı. Değişiklikleriniz bir sonraki '
      'başarılı eşitlemeye kadar burada kalır.';
  @override
  String syncLastSuccess(String when) => 'Son başarılı eşitleme: $when';
  @override
  String get syncNoSuccessYet => 'Henüz başarılı eşitleme yok';
  @override
  String get syncUpdatePasswordAction => 'Parolayı güncelle';
  @override
  String get syncRetryAction => 'Yeniden dene';
  @override
  String get syncOpenSettingsAction => 'Ayarlar';
  @override
  String syncTrashedSnack(int count) => count == 1
      ? 'Eşitlendi · başka yerde silinen 1 dosya çöp kutusunda'
      : 'Eşitlendi · başka yerde silinen $count dosya çöp kutusunda';
  @override
  String syncConflictsSnack(int count) => count == 1
      ? 'Eşitlendi · çözülecek 1 çakışma'
      : 'Eşitlendi · çözülecek $count çakışma';
  @override
  String get syncShowAction => 'Göster';
  @override
  String get syncConflictTitle => 'Çakışmayı çöz';
  @override
  String get syncConflictBinary =>
      'Metin dosyası değil: hangi kopyanın kalacağını seçin.';
  @override
  String get syncConflictKeepNote =>
      'Tutmadığınız kopya notun geçmişinde kalır.';
  @override
  String get syncKeepLocal => 'Bu cihazdakini tut';
  @override
  String get syncKeepRemote => 'Sunucudakini tut';
  @override
  String get syncConflictLoadFailed => 'İki sürüm de okunamadı';
  @override
  String get syncResolveFailed => 'Çakışma çözülemedi';
  @override
  String get syncResolved => 'Çakışma çözüldü';
  @override
  String get syncConflictMoved =>
      'Sürümlerden biri bu arada değişti: çakışma yeniden okundu, tekrar '
      'seçin.';
  @override
  String get syncSectionWhen => 'Ne zaman eşitlensin';
  @override
  String get syncAutoTitle => 'Otomatik olarak';
  @override
  String get syncAutoSubtitle =>
      'Düzenlemelerden sonra, açılışta ve belirli aralıklarla';
  @override
  String get syncIntervalTitle => 'Sunucuyu denetleme sıklığı';
  @override
  String get syncIntervalSubtitle => 'Yalnızca uygulama açıkken';
  @override
  String get syncIntervalDialogBody =>
      'Uygulama açıkken diğer cihazlarda yapılan değişiklikleri görmek '
      'için. “Hiçbir zaman” seçiliyse yalnızca düzenlemelerden sonra ve '
      'açılışta.';
  @override
  String syncIntervalMinutes(int count) => '$count dakikada bir';
  @override
  String get syncIntervalNever => 'Hiçbir zaman';
  @override
  String get syncWifiOnlyTitle => 'Yalnızca Wi-Fi';
  @override
  String get syncWifiOnlySubtitle => 'Mobil veride yalnızca elle eşitle';
  @override
  String syncPendingChanges(int count) => '$count değişiklik bekliyor';
  @override
  String syncRetryIn(String wait) => '$wait sonra yeniden denenecek';
  @override
  String syncWaitSeconds(int seconds) => '$seconds sn';
  @override
  String syncWaitMinutes(int minutes) => '$minutes dk';
  @override
  String get syncWaitingForWifi => 'Wi-Fi bekleniyor';
  @override
  String get syncWaitingForNetwork => 'Bağlantı bekleniyor';
  @override
  String get syncMobileDataHint =>
      '“Şimdi eşitle” yine de mobil veri kullanır.';
  @override
  String get syncQueueKeptHint =>
      'Değişiklikler, uygulamayı kapatsanız bile burada kalır ve sunucu '
      'yanıt verdiğinde kendiliğinden gönderilir.';
  @override
  String get syncAutoPaused => 'Otomatik eşitleme duraklatıldı';
  @override
  String get syncPausedAuthHint =>
      'Parolayı güncellediğinizde veya elle eşitlediğinizde devam eder.';
  @override
  String get syncPausedServerHint =>
      'Adresi düzelttiğinizde veya elle eşitlediğinizde devam eder.';
  @override
  String get syncPausedConfirmHint =>
      '“Şimdi eşitle” nelerin kaldırılacağını gösterir ve önce onayınızı '
      'ister.';
  @override
  String get syncNeedsConfirmation => 'Onayınız bekleniyor';
  @override
  String get syncMergeIntro =>
      'Örtüşmeyen düzenlemeler zaten birleştirildi; örtüşenlerde '
      'neyin kalacağını seçin.';
  @override
  String get syncMergeClean =>
      'İki sürüm kendiliğinden birleşiyor: hiçbir yerde örtüşme yok.';
  @override
  String get syncMergeNoBase =>
      'Birleştirmek için ortak bir sürüm yok: iki kopyanın farklı olduğu her '
      'yerde seçim sizin.';
  @override
  String syncMergeOverlap(int index, int total) => 'Örtüşme $index / $total';
  @override
  String get syncMergeFromLocal => 'Bu cihazdan';
  @override
  String get syncMergeFromRemote => 'Sunucudan';
  @override
  String get syncMergeRemovedLines => 'Kaldırılan satırlar';
  @override
  String get syncMergeAbsentLines => 'Bu kopyada yok';
  @override
  String get syncMergeKeepLocal => 'Benimki';
  @override
  String get syncMergeKeepRemote => 'Sunucununki';
  @override
  String get syncMergeKeepBoth => 'İkisi de';
  @override
  String get syncMergeSave => 'Birleştirmeyi kaydet';
  @override
  String get syncMergeKeepWhole => 'Ya da tek bir tam kopya tut';

  // The welcome deck and the guided tour (#308).

  @override
  String get welcomeSkip => 'Atla';
  @override
  String get welcomeNext => 'İleri';
  @override
  String get welcomeBack => 'Geri';
  @override
  String get welcomeStart => 'Yazmaya başla';
  @override
  String get welcomeClose => 'Kapat';
  @override
  String get welcomeNotesTitle => 'Notların dosyadır';
  @override
  String get welcomeNotesBody =>
      'Bir not bir .md dosyasıdır, seçtiğin klasörlerde durur. Hesap '
      'yok, bize özel bir biçim yok: Niman olmadan da senindir ve kendi '
      'sunucunla eşitlenir.';
  @override
  String get welcomeModesTitle => 'İstediğin gibi yaz';
  @override
  String get welcomeModesBody =>
      'Notu yazarken biçimlenmiş hâliyle gör ya da Markdown olarak yaz. '
      '[[ ile başka bir nota bağlantı verirsin; formüller ve diyagramlar '
      'kendiliğinden çizilir.';
  @override
  String get welcomeKindsTitle => 'Bir not daha fazlası olabilir';
  @override
  String get welcomeKindsBody =>
      'Bir alışveriş listesi, bir pano, bir deste kart, bir sunum. '
      'Yalnızca görünümü değişir: dosya yine bir nottur.';
  @override
  String get welcomeWorkTitle => 'Büyük bir işe giriş';
  @override
  String get welcomeWorkBody =>
      'Bir proje bir romanı, bir dersi, bir tezi ya da bir yazılımı bir '
      'arada tutar. Beyaz tahtada notları ve resimleri yerleştirir, '
      'oklarla bağlarsın.';
  @override
  String get welcomeReadTitle => 'Oku ve çalış';
  @override
  String get welcomeReadBody =>
      'PDF’ler, kitaplar ve çizgi romanlar bıraktığın yerden açılır. '
      'Vurguladıkların bir nota gider ve tekrar edeceğin kartlara '
      'dönüşebilir.';
  @override
  String get welcomeDaysTitle => 'Günlerinin izini sür';
  @override
  String get welcomeDaysBody =>
      'Son tarihli ve hatırlatıcılı görevler, günlükte her gün bir not, '
      'takvimde etkinlikler. Ana sayfa bugün gerekenleri toplar.';
  @override
  String get welcomeQuestionTitle => 'Daha önce Markdown yazdın mı?';
  @override
  String get welcomeQuestionNote =>
      'Bu yalnızca uygulamanın nasıl başladığını belirler. Herhangi '
      'bir düzenleyiciyi Ayarlar → Düzenleyici’den istediğin zaman '
      'açıp kapatabilirsin.';
  @override
  String get welcomeAnswerNone => 'Hiç';
  @override
  String get welcomeAnswerNoneHint =>
      'Canlı düzenleyici, ve sen açana kadar Markdown kaynağı '
      'sunulmaz.';
  @override
  String get welcomeAnswerSome => 'Biraz';
  @override
  String get welcomeAnswerSomeHint =>
      'Canlı düzenleyici notları açar; Markdown kaynağı bir anahtar '
      'ötede.';
  @override
  String get welcomeAnswerFluent => 'Her zaman';
  @override
  String get welcomeAnswerFluentHint =>
      'Markdown kaynağı, uygulama nasıl geliyorsa öyle.';
  @override
  String get welcomeTourOffer => 'Bana uygulamayı göster';
  @override
  String get welcomeTourOfferNote =>
      'Tur, ilk kütüphanen açıldığında başlar ve gerçek denetimleri '
      'gösterir.';
  @override
  String get welcomeDeckCommand => 'Niman neler yapabilir';
  @override
  String get welcomeTourCommand => 'Tura çık';
  @override
  String get tourDone => 'Bitti';
  @override
  String get tourOfferTitle => 'Gezdireyim mi?';
  @override
  String get tourOfferBody =>
      'Uygulamada gerçek denetimleri gösteren birkaç adım. '
      'İstediğin adımda durup sonra komut paletinden '
      'sürdürebilirsin.';
  @override
  String get tourOfferYes => 'Göster';
  @override
  String get tourOfferNo => 'Şimdi değil';
  @override
  String get tourTreeTitle => 'Kütüphanen';
  @override
  String get tourTreeBody =>
      'Bu seçtiğin klasör, klasör klasör. Niman dışında bir dosyaya '
      'yaptığın her şey geldiği anda burada görünür.';
  @override
  String get tourCreateTitle => 'Not oluştur';
  @override
  String get tourCreateBody =>
      'Notlar, listeler, sesli notlar, şablonlar, klasörler ve hızlı not '
      'hepsi buradan başlar.';
  @override
  String get tourNoteTitle => 'Bir seferde bir not';
  @override
  String get tourNoteBody =>
      'Ekrandaki not; açtıkların üstünde sekmelerde kalır ve geniş '
      'bir pencerede yanında ikinci bir panel açılabilir.';
  @override
  String get tourModesTitle => 'Yazmanın üç yolu';
  @override
  String get tourModesBody =>
      'Markdown kaynağını yaz, okunduğu gibi yaz ya da oku — bu '
      'anahtar not başına, ve neyin açılacağını kütüphane ayarı '
      'belirler.';
  @override
  String get tourToolbarTitle => 'Araç çubuğu';
  @override
  String get tourToolbarBody =>
      'Bulunduğun satırda biçimlendirme ve sağ tıklamada aynı '
      'eylemler. Niman’ın okuduğu her yapı kopya kağıdında.';
  @override
  String get tourCheatsheetTitle => 'Her yapı, yanına yazılmış';
  @override
  String get tourCheatsheetBody =>
      'Bu kopya kağıdı. Her örnek kopyalanabilir ve Ekle onu açık '
      'olan nota koyar.';
  @override
  String get tourCheatsheetOpen => 'Aç';
  @override
  String get tourDockTitle => 'Ana hat, etiketler, geçmiş';
  @override
  String get tourDockBody =>
      'Notun ana hattı, etiketleri ve geçmiş sürümleri, yanında. '
      'Telefonda not menüsü aynı üçünü açar.';
  @override
  String get tourLibraryTitle => 'Kütüphane menüsü';
  @override
  String get tourLibraryBody =>
      'Kütüphanenin adı çubuğun başında yazar. Menüsü başka bir kütüphane '
      'açar, eşitlemeyi gösterir, bir klasör içe aktarır ve bunu kapatır.';
  @override
  String get tourPlacesBody =>
      'Ana sayfa, Notlar, Görevler, Günlük, Kitaplar, Çalışma, Projeler '
      've İstatistikler, her biri kendi adıyla. Birine sağ tıklamak '
      'menüsünü açar: notlarının yanında aç ya da çubuktan gizle.';
  @override
  String get tourBarBody =>
      'En çok kullandığın dört yer; bunları Ayarlar → Gezinme seçer. '
      'Diğerleri Daha fazla altındadır.';
  @override
  String get tourColumnTitle => 'Her yer için bir sütun';
  @override
  String get tourColumnBody =>
      'Notların yanında her yerin kendi sütunu vardır: Notlar’ın ağacı, '
      'Görevler’in görünümleri, Günlük’ün ayı, Kitaplar’ın rafları, '
      'Çalışma’nın desteleri. Bulunduğun yere basmak sütunu gösterir ya '
      'da gizler.';
  @override
  String get tourSearchBody =>
      'Notlar, görevler, komutlar ve ayarlar tek bir aramada: birine '
      'atlamak ya da çalıştırmak için yaz.';
  @override
  String get tourCreatePhoneBody =>
      '+ Yeni sayfasını açar: bir not, bir görev, bir etkinlik, bugünün '
      'günlük girdisi ve gerisi. Basılı tutulunca yerin amacı olanı '
      'yapar.';
  @override
  String get tourMoreBody =>
      'Çubuğun dışarıda bıraktığı yerler, sonra kütüphane — değiştir, '
      'eşitleme, içe aktar, çöp kutusu — ve Ayarlar.';
  @override
  String get tourNotePhoneBody =>
      'Ekrandaki not. Açtığın notlar açık kalır: çubuğundaki sayı '
      'listesini açar.';
  @override
  String welcomePageOf(int page, int of) => '$page / $of';

  // Cascading a checklist tick (#326).

  @override
  String get cascadeChecklistTitle => 'İç içe kutuları işaretle';
  @override
  String get cascadeChecklistSubtitle =>
      'Bir kutuyu işaretlemek altındaki iç içe kutuları da '
      'işaretler. İşareti kaldırmak onları olduğu gibi bırakır.';
  @override
  String get linkPreviewTitle => 'Bağlantı önizlemesi';
  @override
  String get linkPreviewSubtitle =>
      'Okuma görünümünde bir bağlantının üzerine gelin ya da düzenleyicide '
      'üzerindeyken Ctrl (Mac’te ⌘) tuşunu basılı tutun; gösterdiği notu '
      'küçük bir kartta görün. Dokunmatik ekranda okuma görünümünde bir '
      'bağlantıya basılı tutun.';
  @override
  String get linkPreviewOpen => 'Aç';

  // Rebuilding the index file (#368).

  @override
  String get rebuildIndexTitle => 'Dizini yeniden oluştur';

  // What the template checker says in the editor (T-TPL-09).

  @override
  String templateHintDidYouMean(String fix) => '$fix mi demek istediniz?';
  @override
  String get templateHintNoFix =>
      'Düzeltme önerilmiyor — metin yazıldığı gibi kalır.';
  @override
  String get templateHintFixAction => 'Düzelt';
  @override
  String get templateHintDismissAction => 'Kapat';
  @override
  String templateProblems(int count) => 'Bu şablonda $count sorun';
  // The wikilink panel (#475) and the two book forms it offers after `#`.

  @override
  String wikilinkHeadingsIn(String named) => '$named içindeki başlıklar';
  @override
  String wikilinkBlocksIn(String named) => '$named içindeki bloklar';
  @override
  String get wikilinkHeadingsEverywhere => 'Tüm kitaplıktaki başlıklar';
  @override
  String get wikilinkBlocksEverywhere => 'Tüm kitaplıktaki bloklar';
  @override
  String wikilinkPlacesIn(String named) => '$named içindeki yerler';
  @override
  String get wikilinkThisNote => 'bu not';
  @override
  String wikilinkNoMatchHeading(String query) =>
      '“$query” ile eşleşen başlık yok.';
  @override
  String wikilinkNoMatchBlock(String query) => '“$query” ile eşleşen blok yok.';
  @override
  String wikilinkNoMatchNote(String query) => '“$query” ile eşleşen not yok.';
  @override
  String wikilinkNoMatchFile(String query) => '“$query” ile eşleşen dosya yok.';
  @override
  String get wikilinkNoHeading => 'bu notta o adı taşıyan başlık yok';
  @override
  String get wikilinkNoBlock => 'bu notta o kimliğe sahip blok yok';
  @override
  String get wikilinkNoHeadingAnywhere =>
      'kitaplıktaki hiçbir notta böyle bir başlık yok';
  @override
  String get wikilinkNoBlockAnywhere =>
      'kitaplıktaki hiçbir notta o kimliğe sahip blok yok';
  @override
  String get wikilinkNoNote =>
      'kitaplıkta o adı ya da takma adı taşıyan hiçbir şey yok';
  @override
  String wikilinkAlias(String alias) => 'takma ad: $alias';
  @override
  String get wikilinkBookNote =>
      'Sayfa listeden adlandırılmaz, seçilir: numarasını yazın.';
  @override
  String get wikilinkFooterMove => 'taşı';
  @override
  String get wikilinkFooterOr => 'veya';
  @override
  String get wikilinkFooterInsert => 'ekle';
  @override
  String get wikilinkFooterClose => 'kapat';
  @override
  String get suggesterPageHint => 'bir sayı yazın';
  @override
  String get suggesterChapterHint => 'kitaptaki bir dosyayı adlandırın';

  // What the template checker found, as the hint writes it (T-TPL-09).

  @override
  String get templateProblemUnclosedBraces =>
      'açık küme parantezleri kapanmıyor: bu yer tutucuyu kapatan bir şey yok';
  @override
  String get templateProblemEmptyPlaceholder =>
      'boş yer tutucu: parantezler arasında ad yok';
  @override
  String templateProblemUnknownPlaceholder(String name) =>
      'bilinmeyen yer tutucu “$name”';
  @override
  String templateProblemAskNoLabel(String name) =>
      '“$name” etiketsiz: hiçbir şey sormuyor ve yer tutucu olduğu gibi '
      'kalıyor';
  @override
  String templateProblemCounterNoName(String name) =>
      '“$name” adsız: hiçbir şey saymıyor ve yer tutucu olduğu gibi kalıyor';
  @override
  String templateProblemCursorFilters(String name) =>
      '“$name” filtre kabul etmiyor: imleç yerleştirilmiyor ve yer tutucu '
      'olduğu gibi kalıyor';
  @override
  String get templateProblemUnclosedQuote =>
      'tarih biçiminde kapanmayan tırnak: sonrasındaki her şey normal metin '
      'olarak okunur';
  @override
  String templateProblemUnknownDateToken(String token) =>
      'bilinmeyen tarih belirteci “$token”';
  @override
  String get templateProblemEmptyFilter => 'boş filtre: “|” sonrasında ad yok';
  @override
  String templateProblemDateMove(String filter, String formats) =>
      '“$filter” bir tarihi taşır: taşımayı yalnızca $formats kabul eder ve '
      'yalnızca başka bir filtreden önce';
  @override
  String templateProblemNotADateMove(String filter) =>
      '“$filter” bir tarih taşıması değil: taşıma bir sayı ve bir birimdir, '
      '“+7d” ya da “-1w” gibi';
  @override
  String templateProblemSnapUnit(String filter, String units, String unit) =>
      '“$filter” $units birimine sabitler, “$unit” birimine değil';
  @override
  String templateProblemPadWidth(String filter, String argument) =>
      '“$filter” genişliği için bir sayı ister ve “$argument” sayı değil';
  @override
  String templateProblemUnknownFilter(String name) =>
      'bilinmeyen filtre “$name”';
  @override
  String get diagramTitle => 'Diyagram';

  @override
  String get fullScreen => 'Tam ekran';
  @override
  String get commandInsertDiagram => 'Diyagram ekle…';

  @override
  String get toolbarDiagram => 'Diyagram';

  @override
  String diagramAllKinds(int count) => 'Tüm $count tür';

  @override
  String get diagramCommonKinds => 'Yaygın türler';

  @override
  String diagramOpensBuilder(String kind) => '$kind, oluşturucuyu açar';

  @override
  String diagramInsertsStarter(String kind) => '$kind, başlangıç şablonu ekler';

  @override
  String get diagramKindFlowchart => 'Akış şeması';

  @override
  String get diagramHintFlowchart => 'Adımlar ve seçimler';

  @override
  String get diagramKindSequence => 'Sekans';

  @override
  String get diagramHintSequence => 'Sıralı mesajlar';

  @override
  String get diagramKindPie => 'Pasta';

  @override
  String get diagramHintPie => 'Bütünün payları';

  @override
  String get diagramKindGantt => 'Gantt';

  @override
  String get diagramHintGantt => 'Tarihli görevler';

  @override
  String get diagramKindMindMap => 'Zihin haritası';

  @override
  String get diagramHintMindMap => 'Kökten dağılan fikirler';

  @override
  String get diagramKindTimeline => 'Zaman çizelgesi';

  @override
  String get diagramHintTimeline => 'Sıralı olaylar';

  @override
  String get diagramKindClass => 'Sınıf';

  @override
  String get diagramHintClass => 'Türler ve ilişkiler';

  @override
  String get diagramKindState => 'Durum';

  @override
  String get diagramHintState => 'Durumlar ve geçişler';

  @override
  String get diagramKindEr => 'Varlık-ilişki';

  @override
  String get diagramHintEr => 'Varlıklar ve ilişkiler';

  @override
  String get diagramKindC4 => 'C4';

  @override
  String get diagramHintC4 => 'Kişiler ve sistemler';

  @override
  String get diagramKindRequirement => 'Gereksinimler';

  @override
  String get diagramHintRequirement => 'İhtiyaçlar ve karşılayanlar';

  @override
  String get diagramKindJourney => 'Kullanıcı yolculuğu';

  @override
  String get diagramHintJourney => 'Bir görev nasıl geçti';

  @override
  String get diagramKindGitGraph => 'Git grafiği';

  @override
  String get diagramHintGitGraph => "Dallar ve commit'ler";

  @override
  String get diagramKindKanban => 'Kanban';

  @override
  String get diagramHintKanban => 'Sütunlarda kartlar';

  @override
  String get diagramKindQuadrant => 'Kadran';

  @override
  String get diagramHintQuadrant => 'İki eksende noktalar';

  @override
  String get diagramKindXyChart => 'XY grafiği';

  @override
  String get diagramHintXyChart => 'Çubuklar ve çizgiler';

  @override
  String get diagramKindSankey => 'Sankey';

  @override
  String get diagramHintSankey => 'Düğümler arası akışlar';

  @override
  String get diagramKindBlock => 'Blok';

  @override
  String get diagramHintBlock => 'Izgarada bloklar';

  @override
  String get diagramKindPacket => 'Paket';

  @override
  String get diagramHintPacket => 'Bitlere göre alanlar';

  @override
  String get diagramKindRadar => 'Radar';

  @override
  String get diagramHintRadar => 'Eksenler üzerinde eğriler';

  @override
  String get diagramKindTreemap => 'Treemap';

  @override
  String get diagramHintTreemap => 'Ağaç, alanlar olarak';

  @override
  String get diagramKindArchitecture => 'Mimari';

  @override
  String get diagramHintArchitecture => 'Servisler ve bağlantılar';

  @override
  String get commandExpandSelection => 'Seçimi genişlet';

  @override
  String get commandShrinkSelection => 'Seçimi daralt';

  @override
  String get commandGoToHeading => 'Başlığa git';

  @override
  String get commandGoToLine => 'Satıra git';

  @override
  String get commandNextHeading => 'Sonraki başlık';

  @override
  String get commandPreviousHeading => 'Önceki başlık';

  @override
  String get commandToggleFold => 'Katla veya aç';

  @override
  String get commandFoldAll => 'Tümünü katla';

  @override
  String get commandUnfoldAll => 'Tümünü aç';

  @override
  String goToLineHint(int line, int lines) =>
      'Satır $line / $lines. Bir satır numarası veya satır:sütun yazın.';

  @override
  String get commandInsertTemplate => 'Şablon ekle';
  @override
  String get commandInsertColumns => 'Sütun ekle';

  @override
  String get commandInsertEisenhower => 'Eisenhower matrisi ekle';

  @override
  String get eisenhowerMatrix => 'Eisenhower matrisi';

  @override
  String get commandInsertMindMap => 'Zihin haritası ekle';

  @override
  String get commandConvertListToMindMap => 'Listeyi zihin haritasına dönüştür';
  @override
  String get commandMoveLineUp => 'Satırı yukarı taşı';
  @override
  String get commandMoveLineDown => 'Satırı aşağı taşı';
  @override
  String get commandDuplicateLineUp => 'Satırı yukarı çoğalt';
  @override
  String get commandDuplicateLineDown => 'Satırı aşağı çoğalt';
  @override
  String get commandDeleteLine => 'Satırı sil';
  @override
  String get commandInsertLineBelow => 'Altına satır ekle';
  @override
  String get commandInsertLineAbove => 'Üstüne satır ekle';
  @override
  String get commandSelectLine => 'Satırı seç';

  @override
  String get commandFormatTable => 'Tabloyu biçimlendir';
  @override
  String get commandGoToMatchingBracket => 'Eşleşen ayraca git';
  @override
  String get commandToggleComment => 'Yorumu aç/kapat';
  @override
  String get commandJoinLines => 'Satırları birleştir';
  @override
  String get commandUpperCase => 'Büyük harfe dönüştür';
  @override
  String get commandLowerCase => 'Küçük harfe dönüştür';
  @override
  String get commandTitleCase => 'Başlık biçimine dönüştür';
  @override
  String get commandSortLinesAscending => 'Satırları artan sırala';
  @override
  String get commandSortLinesDescending => 'Satırları azalan sırala';
  @override
  String get toolMindMapSubtitle =>
      'İmleçteki listeyi zihin haritasıyla değiştirir';

  @override
  String get toolMindMapNeedsList => 'İmleç bir listede değil';

  @override
  String get toolEisenhowerSubtitle =>
      'Acil ve önemli görevlerden oluşan bir ızgara';

  @override
  String get eisenhowerUrgent => 'Acil';

  @override
  String get eisenhowerNotUrgent => 'Acil değil';

  @override
  String get eisenhowerImportant => 'Önemli';

  @override
  String get eisenhowerNotImportant => 'Önemli değil';

  @override
  String get toolNeedsEditor => 'Not düzenleyicide açık değil';

  @override
  String ocrEngineName(String version) => 'Tesseract $version';

  @override
  String get settingsSectionTextRecognition => 'Metin tanıma';

  @override
  String get ocrIntro =>
      'Taranmış PDF’lerin ve görsellerin metnini yanlarındaki bir '
      'nota okur. Her şey bu cihazda çalışır: motor ve her dil, ilk '
      'gerektiğinde bir kez indirilir.';

  @override
  String get ocrEngineTitle => 'Motor';

  @override
  String get ocrEngineSystem => 'Sistem kitaplığı';

  @override
  String get ocrEngineBundled => 'Uygulamaya dahil';

  @override
  String get ocrEngineUnavailable => 'Bu cihaz için motor yok';

  @override
  String get ocrEngineDeleteTitle => 'Motor silinsin mi?';

  @override
  String get ocrQualityTitle => 'Kalite';

  @override
  String get ocrQualityFast => 'Hızlı';

  @override
  String get ocrQualityBest => 'En iyi';

  @override
  String get ocrQualityHint =>
      'Hızlı: dil başına 1–4 MB, her cihazda çabuk. En iyi: dil '
      'başına 10–15 MB, zor taramalarda daha iyi, iki üç kat daha '
      'yavaş. Her kalitenin kendi dilleri vardır.';

  @override
  String get ocrLanguageTitle => 'Varsayılan dil';

  @override
  String get ocrAlsoTitle => 'İkinci dil';

  @override
  String get ocrAlsoSubtitle => 'İki dilin karıştığı sayfalar için';

  @override
  String get ocrAlsoNone => 'Yok';

  @override
  String ocrOnDevice(String size) => 'Bu cihazda · $size';

  @override
  String get ocrOtherLanguages => 'Diğer diller';

  @override
  String ocrSearchLanguages(int count) => '$count dil içinde ara';

  @override
  String get ocrLanguageDefault => 'Varsayılan';

  @override
  String ocrLanguageDeleteTitle(String language) => '$language silinsin mi?';

  @override
  String ocrDeleteBody(String size) =>
      'Bu, $size yer açar. Metin tanıma gerektiğinde yeniden '
      'indirilir.';

  @override
  String get ocrRecognizeAction => 'Metni tanı';

  @override
  String get ocrPagesTitle => 'Sayfalar';

  @override
  String ocrPagesAll(int count) => 'Tümü ($count)';

  @override
  String ocrPagesThis(int page) => 'Bu sayfa ($page)';

  @override
  String get ocrPagesFrom => 'Şuradan';

  @override
  String get ocrPagesTo => 'şuraya';

  @override
  String get ocrSavedAs => 'Şu adla kaydedilir';

  @override
  String get ocrSavedAsHint =>
      'Dosyanın yanında bir not, her sayfa için bir bölüm. Arama '
      'onu her not gibi bulur.';

  @override
  String get ocrPdfHasText =>
      'Bu PDF zaten metin içeriyor: tanınması gerekmeyebilir.';

  @override
  String ocrNeedsDownload(String size) => 'Önce $size indirme';

  @override
  String get ocrNeedsDownloadHint =>
      'Yalnızca bir kez: sonra çevrimdışı çalışır.';

  @override
  String get ocrDownloadAndRecognize => 'İndir ve tanı';

  @override
  String ocrRecognizing(int page, int total) =>
      'Sayfa $page / $total tanınıyor';

  @override
  String get ocrPreparing => 'Metin tanımanın ihtiyacı olanlar indiriliyor…';

  @override
  String ocrRecognized(int words) => 'Metin tanındı · $words sözcük';

  @override
  String get ocrOpenText => 'Metni aç';

  @override
  String get ocrFailed => 'Metin tanıma başarısız oldu';

  @override
  String get commandNeedOcrFile => 'Ekranda bir PDF ya da görsel gerekir';

  @override
  String get ocrTextTitle => 'Metin';

  @override
  String get ocrScanTitle => 'Tarama';

  @override
  String get ocrOpenAsNote => 'Not olarak aç';

  @override
  String get ocrShowText => 'Metni göster';

  @override
  String get ocrHideText => 'Metni gizle';

  @override
  String get ocrCopyText => 'Kopyala';
  @override
  String get ocrAreaTitle => 'Tanınan metin';
  @override
  String get ocrAreaAction => 'Bir alanın metni';
  @override
  String get ocrAreaNothing => 'Metin bulunamadı.';

  @override
  String ocrLostPlaces(int page, int lines) =>
      's. $page: $lines satır taramadaki yerini kaybetti. Oradaki '
      'notlar tüm sayfaya bağlanır.';

  @override
  String ocrRecognizeAgain(int page) => 'S. $page yeniden tanı';

  @override
  String get captureWebPage => 'Web sayfasını kaydet';

  @override
  String get capturePageField => 'Sayfa';

  @override
  String get captureFromClipboard => 'Panodan alındı.';

  @override
  String get captureInvalidUrl =>
      'Bir web adresi http:// ya da https:// ile başlar.';

  @override
  String get captureRead => 'Oku';

  @override
  String get captureDownloading => 'İndiriliyor…';

  @override
  String captureDownloaded(String size) => 'İndirildi · $size';

  @override
  String captureFewWords(int words) => 'Yalnızca $words sözcük bulundu';

  @override
  String get captureRunningBrowser => 'Sayfa bir tarayıcıda çalıştırılıyor…';

  @override
  String get captureBrowserPrivacy =>
      'Tarayıcı, sonradan silinen kendine ait bir profille gizli çalışır: '
      'sizin tarayıcınıza ve oturumlarına dokunulmaz.';

  @override
  String get captureReadInBrowser =>
      'Sayfa bir tarayıcıda çalıştırıldıktan sonra okundu';

  @override
  String get captureNoArticle =>
      'Makale bulunamadı: not başlığı, açıklamayı ve bağlantıyı korur.';

  @override
  String get captureTitleField => 'Başlık';

  @override
  String get captureFolderField => 'Klasör';

  @override
  String get captureAddTag => 'Etiket ekle';

  @override
  String get capturePreview => 'Önizleme';

  @override
  String captureWordsMinutes(int words, int minutes) =>
      '$words sözcük · $minutes dk';

  @override
  String captureDownloadPictures(int count, String folder) =>
      '$count görseli $folder/ klasörüne indir';

  @override
  String get captureRemoved => 'Kaldırılanlar';

  @override
  String captureRemovedCode(int scripts, int styles) =>
      '$scripts betik ve $styles stil';

  @override
  String get captureRemovedMenu => 'Gezinme menüsü';

  @override
  String get captureRemovedBanner => 'Bir çerez afişi';

  @override
  String captureRemovedAround(int words) =>
      'Sayfanın geri kalanı · $words sözcük';

  @override
  String get captureSaveNote => 'Notu kaydet';

  @override
  String get captureSaving => 'Kaydediliyor…';

  @override
  String captureUnreadableNotice(String url) =>
      'Niman bu sayfayı okuyamadı: sayfa metnini yalnızca bir oturum açma '
      'işleminden ya da çalıştırılamayan bir betikten sonra gösteriyor. '
      'Okumak için [bağlantıyı açın](<$url>).';

  @override
  String get captureFailScheme =>
      'Yalnızca http ve https sayfaları kaydedilebilir.';

  @override
  String get captureFailRedirects => 'Sayfa çok fazla kez yönlendiriyor.';

  @override
  String get captureFailTimeout => 'Sayfa zamanında yanıt vermedi.';

  @override
  String get captureFailTooLarge => "Sayfa 10 MB'tan büyük.";

  @override
  String get captureFailNotHtml =>
      'Bu bir web sayfası değil: bir dosya, PDF ya da görsel.';

  @override
  String captureFailStatus(String code) =>
      'Site bir hatayla yanıt verdi ($code).';

  @override
  String get captureFailNetwork =>
      'Sayfaya ulaşılamadı: bağlantıyı denetleyin.';

  @override
  String get captureDropHint => 'Bu sayfayı kaydetmek için bırakın';

  @override
  String get captureDropDetail => 'Kaydetme penceresi onunla açılır.';

  @override
  String get captureSaveToNiman => "Niman'a kaydet";

  @override
  String get captureBackgroundHint =>
      'Tarayıcıya dönersiniz; not hazır olduğunda bir bildirim haber verir.';

  @override
  String get captureAppendToNote => 'Nota ekle';

  @override
  String get captureAppend => 'Ekle';

  @override
  String captureReadingHost(String host) => '$host okunuyor…';

  @override
  String captureSavedTitle(String title) => 'Kaydedildi: $title';

  @override
  String captureSavedBody(String folder, int words, int images) =>
      '$folder · $words sözcük · $images görsel';

  @override
  String get captureSavedUnreadable => 'Makale olmadan kaydedildi';

  @override
  String captureUnreadableBody(String host) =>
      '$host okunamadı: başlık, açıklama ve bağlantı korundu';

  @override
  String captureQuoteAdded(String note) => 'Alıntı $note notuna eklendi';

  @override
  String captureQuoteFrom(String title) => '$title sayfasından';

  @override
  String captureFailedTitle(String host) => '$host kaydedilemedi';

  @override
  String get captureShowFolder => 'Klasörü göster';

  @override
  String get captureOpen => 'Aç';

  @override
  String get captureQuote => 'Alıntı';

  @override
  String captureNewNoteIn(String folder) => '$folder içinde yeni not';

  @override
  String captureDownloadPicturesTo(String folder) =>
      'Görselleri $folder/ klasörüne indir';

  @override
  String get highlightAction => 'Vurgula';

  @override
  String get highlightMark => 'Vurgu';
  @override
  String get gatherHighlightsAction => 'Vurguları topla';
  @override
  String get gatherHighlightsEmpty =>
      'Henüz vurgulanmış veya not alınmış bir şey yok.';
  @override
  String get gatherHighlightsKeep => 'Not notunda sakla';
  @override
  String get gatherHighlightsKept => 'Not notunda saklandı.';
  @override
  String get gatherHighlightsHeading => 'Vurgular';

  @override
  String get highlightRemove => 'Vurguyu kaldır';

  @override
  String get highlightFailed => 'Vurgu kaydedilemedi';

  @override
  String get highlightYellow => 'Sarı';

  @override
  String get highlightGreen => 'Yeşil';

  @override
  String get highlightBlue => 'Mavi';

  @override
  String get highlightPink => 'Pembe';

  @override
  String get selectionListen => 'Dinle';

  @override
  String get highlightInYellow => 'Sarıyla vurgula';

  @override
  String get highlightInGreen => 'Yeşille vurgula';

  @override
  String get highlightInBlue => 'Maviyle vurgula';

  @override
  String get highlightInPink => 'Pembeyle vurgula';

  @override
  String get otherApps => 'Diğer uygulamalar';

  @override
  String otherAppsCount(int count) =>
      'Çevirmenler, asistanlar, arama: $count uygulama';

  @override
  String get otherAppsPinned => 'Sabitlenenler';

  @override
  String get otherAppsAll => 'Tümü';

  @override
  String get otherAppsPinHint =>
      'Raptiye, uygulamayı ilk sayfada “Diğer uygulamalar”ın üstüne koyar.';

  @override
  String otherAppsFailed(String app) => '$app metni alamadı';

  @override
  String get otherAppsBack => 'Daha fazla’ya dön';

  @override
  String get highlightCopy => 'Kopyala';

  @override
  String get pasteAsMarkdown => 'Markdown olarak yapıştır';

  @override
  String get pastedAsTable => 'Tablo olarak yapıştırıldı';

  @override
  String get pastedAsLink => 'Bağlantı olarak yapıştırıldı';

  @override
  String get pasteAsText => 'Metin olarak yapıştır';

  @override
  String attachFailed(String name) => '$name eklenemedi';

  @override
  String get pastedAsMarkdown => 'Markdown olarak yapıştırıldı';

  @override
  String pastedAsMarkdownWithLink(String host) =>
      'Markdown olarak yapıştırıldı · $host bağlantısıyla';

  @override
  String get settingsAreaNavigation => 'Gezinme';

  @override
  String get navigationIntro =>
      'Bir yeri istediğiniz yere sürükleyin; gizlenen bir yer komut paletinde '
      'kalır. Bilgisayarda soldaki sütun, gizliler dışında hepsini bu sırayla '
      'gösterir.';

  @override
  String get navigationScopeLibrary => 'Bu kitaplık';

  @override
  String get navigationScopeDevice => 'Yalnızca bu cihazda';

  @override
  String get tabMore => 'Daha fazla';
  @override
  String get navigationPhoneBar => 'Telefon çubuğu';
  @override
  String get navigationSectionBar => 'Çubukta';
  @override
  String get navigationSectionMore => 'Daha fazla altında';
  @override
  String get navigationSectionHidden => 'Gizli';
  @override
  String get navigationNothingHidden => 'Gizli bir şey yok';
  @override
  String get navigationMoveToBar => 'Çubuğa taşı';
  @override
  String get navigationMoveUnderMore => 'Daha fazla altına taşı';
  @override
  String get navigationBarFull => 'Çubuk dört yer alır: önce birini çıkarın';
  @override
  String get navigationLastInBar => 'Çubukta her zaman bir yer kalır';
  @override
  String navigationNotInBar(String place) => '$place çubukta duramaz';
  @override
  String backToPlace(String place) => '$place sayfasına dön';
  @override
  String get morePlaces => 'Yerler';
  @override
  String get moreImportConvert => 'İçe aktar ve dönüştür';
  @override
  String moreSyncConflicts(int count) =>
      count == 1 ? '1 çakışma' : '$count çakışma';
  @override
  String get navigationAlwaysShown => 'Her zaman gösterilir';
  @override
  String get featuresTitle => 'Özellikler';
  @override
  String get featureOffInFeatures => 'Özelliklerde kapalı';
  @override
  String get featureOffInLibrary => 'Bu kütüphanede kapalı';
  @override
  String featureOffInLibraryNamed(String feature) =>
      '$feature bu kütüphanede kapalı';
  @override
  String get featureNameSearch => 'Arama';
  @override
  String get featureNameQuickNote => 'Hızlı not';
  @override
  String get featureNameTemplates => 'Şablonlar';
  @override
  String get featureNameCapture => 'Web yakalama';
  @override
  String get featureNameTodo => 'Görevler ve hatırlatıcılar';
  @override
  String get featureNameJournal => 'Günlük';
  @override
  String get featureNameCalendar => 'Takvim';
  @override
  String get featureNameLists => 'Listeler';
  @override
  String get featureNameShopping => 'Alışveriş listeleri';
  @override
  String get featureNameAudio => 'Sesli notlar';
  @override
  String get featureNameTranscription => 'Metne dökme';
  @override
  String get featureNameSlides => 'Sunumlar';
  @override
  String get featureNameFlashcards => 'Bilgi kartları ve çalışma';
  @override
  String get featureNameReaders => 'PDF, EPUB ve çizgi roman okuyucuları';
  @override
  String get featureNameAnnotations => 'Açıklamalar';
  @override
  String get featureNameOcr => 'Metin tanıma';
  @override
  String get featureNameHome => 'Ana sayfa';
  @override
  String get featureNameWidgets => 'Ana ekran widget’ları';
  @override
  String get featuresDescription =>
      'Bu kütüphanenin neyi kullandığı. Kapatmak dosyalarınızdan hiçbir şey '
      'silmez.';
  @override
  String get featuresPresetLabel => 'Hazır ayar';
  @override
  String get featurePresetEverything => 'Her şey';
  @override
  String get featurePresetWriting => 'Yazma';
  @override
  String get featurePresetNotesOnly => 'Yalnızca notlar';
  @override
  String get featurePresetTasks => 'Görevler ve günlük';
  @override
  String get featurePresetCustom => 'Özel';
  @override
  String get featurePresetEverythingHint => 'uygulamanın tamamı';
  @override
  String get featurePresetWritingHint => 'notlar, arama, şablonlar, okuyucular';
  @override
  String get featurePresetNotesOnlyHint => 'notlar, arama, bağlantılar';
  @override
  String get featurePresetTasksHint => 'görevler, günlük, takvim, Ana sayfa';
  @override
  String get featuresSectionFinding => 'Bulma ve yazma';
  @override
  String get featuresSectionPlanning => 'Planlama';
  @override
  String get featuresSectionKinds => 'Not türleri';
  @override
  String get featuresSectionReading => 'Okuma';
  @override
  String get featuresSectionAround => 'Uygulamanın çevresi';
  @override
  String featureNeeds(String feature) => 'Gerektirir: $feature';
  @override
  String get featureAboutSearch => 'Tüm notlarınızda sözcük bulur';
  @override
  String get featureAboutQuickNote => 'Her zaman elinizin altında bir not';
  @override
  String get featureAboutTemplates =>
      'Baştan doldurulmuş olarak açılan yeni notlar';
  @override
  String get featureAboutCapture =>
      'Web sayfalarını ve alıntıları not olarak kaydeder';
  @override
  String get featureAboutTodo =>
      'todo.txt içindeki yapılacaklar, hatırlatıcılarla';
  @override
  String get featureAboutJournal => 'Günde bir not';
  @override
  String get featureAboutCalendar =>
      'calendar.txt içindeki etkinlikler, hatırlatıcılarla';
  @override
  String get featureAboutLists => 'İşaretlenecek maddeleri olan notlar';
  @override
  String get featureAboutShopping => 'Ne alınacak ve ne kadar';
  @override
  String get featureAboutAudio => 'Bir notun içindeki ses kayıtları';
  @override
  String get featureAboutTranscription => 'Ses kayıtlarını metne dönüştürür';
  @override
  String get featureAboutSlides => 'Sunum olarak gösterilen notlar';
  @override
  String get featureAboutFlashcards => 'Ezberlemek için soru ve yanıt kartları';
  @override
  String get featureAboutKanban =>
      'İş ilerledikçe sütundan sütuna geçen kartlar';
  @override
  String get featureAboutReaders =>
      'PDF’leri, kitapları ve çizgi romanları Niman içinde açar';
  @override
  String get featureAboutAnnotations =>
      'Okuduklarınızdaki vurgular ve yorumlar';
  @override
  String get featureAboutCatalogs =>
      'Çevrimiçi kataloglardan kitap bulur ve indirir';
  @override
  String get featureAboutOcr => 'Resimlerdeki ve taramalardaki metni okur';
  @override
  String get featureAboutHome =>
      'Seçtiğiniz kutucuklarla bir başlangıç sayfası';
  @override
  String get featureAboutWidgets =>
      'Görevleriniz ve notlarınız telefonun ana ekranında';
  @override
  String get featureOffSearch => 'Kapalı: arama ekranı ve komutları yok';
  @override
  String get featureOffQuickNote =>
      'Kapalı: paylaşılan metin bunun yerine İçe aktar bölümüne gider';
  @override
  String get featureOffTemplates =>
      'Kapalı: yeni notlar ve günlük girdileri varsayılan içerikle başlar';
  @override
  String get featureOffCapture =>
      'Kapalı: sayfa yakalama yok; bağlantılar düz bağlantı olarak kalır';
  @override
  String get featureOffTodo =>
      'Kapalı: todo.txt düz bir dosya olarak kalır; hatırlatıcı yok';
  @override
  String get featureOffJournal => 'Kapalı: girdiler sıradan not olarak kalır';
  @override
  String get featureOffCalendar =>
      'Kapalı: calendar.txt düz bir dosya olarak kalır; etkinlik '
      'hatırlatıcısı yok';
  @override
  String get featureOffKind => 'Kapalı: bunlar sıradan notlar olarak açılır';
  @override
  String get featureOffTranscription =>
      'Kapalı: yazıya dökme eylemi yok; sesli notlar yine kaydedilir ve '
      'oynatılır';
  @override
  String get featureOffReaders => 'Kapalı: sistem uygulamasında açılırlar';
  @override
  String get featureOffAnnotations =>
      'Kapalı: vurgu veya işaret yok; önceden yapılmış notlar kalır';
  @override
  String get featureOffOcr => 'Kapalı: tarama yok; önceden okunmuş metin kalır';
  @override
  String get featureOffHome => 'Kapalı: Ana sayfa ekranı ve kutucuklar yok';
  @override
  String get featureOffWidgets =>
      'Kapalı: widget’lar bunun kapalı olduğunu gösterir';
  @override
  String get featuresIntroTitle => 'Bu kütüphanenin neyi kullandığını seçin';
  @override
  String get featuresIntroBody =>
      'Niman artık bu kütüphanenin neyi kullanacağını seçmenize izin veriyor. '
      'Her şey açık; ihtiyacınız olmayanı kapatın. Bunu daha sonra Ayarlar → '
      'Özellikler bölümünden değiştirebilirsiniz.';
  @override
  String get featuresIntroDone => 'Bitti';
  @override
  String get featuresCreatedTitle => 'Bu kütüphane ne için?';
  @override
  String get featuresCreatedBody =>
      'Bir başlangıç seçin. Yalnızca aşağıdaki anahtarları ayarlar; hangisini '
      'isterseniz şimdi ya da daha sonra Ayarlar → Özellikler bölümünden '
      'değiştirebilirsiniz.';
  @override
  String get featuresShowIntroTitle => 'Bu tanıtımı yeniden göster';
  @override
  String get featuresShowIntroBody =>
      'Bu ekranı açıklayan kart. Hiçbir anahtarı değiştirmez.';
  @override
  String get featuresShowIntroAction => 'Göster';
  @override
  String featuresRemindersCancelled(int count) => count == 1
      ? '1 hatırlatıcı iptal edildi'
      : '$count hatırlatıcı iptal edildi';
  @override
  String get navigationStart => 'Açılış ekranı';
  @override
  String navigationStartHidden(String hidden, String start) =>
      '$hidden gizli: uygulama $start ile açılır.';

  @override
  String get newSlidesTitle => 'Yeni sunum';

  @override
  String get newSlidesDefault => 'Sunumum';

  @override
  String get showSlidesTooltip => 'Slaytları göster';

  @override
  String get slidesPresent => 'Sun';

  @override
  String get slidesPresenterView => 'Sunucu görünümü';

  @override
  String get slidesMarkdownPreview => 'Markdown önizlemesi';

  @override
  String get slidesExportPdf => 'Slaytları PDF olarak dışa aktar';

  @override
  String get slidesSpeakerNotes => 'Konuşmacı notları';

  @override
  String get slidesOverview => 'Genel bakış';

  @override
  String get slidesNotes => 'Notlar';

  @override
  String get slidesExit => 'Çık';

  @override
  String get slidesPrevious => 'Önceki';

  @override
  String get slidesNext => 'Sonraki';

  @override
  String get slidesNow => 'Şimdi';

  @override
  String get slidesElapsed => 'Geçen süre';

  @override
  String get slidesSlideOnly => 'Yalnızca slayt';

  @override
  String get slidesPause => 'Duraklat';

  @override
  String get slidesRestart => 'Yeniden başlat';

  @override
  String get slidesSwipeToExit => 'Çıkmak için aşağı kaydırın';

  @override
  String get slidesMarkdown => 'Markdown';

  @override
  String get commandNeedSlidesNote => 'Açık bir sunum gerekir';

  @override
  String get slidesTemplateSecond => 'İkinci slayt';

  @override
  String get slidesTemplatePoint => 'Bir madde';

  @override
  String get slidesTemplateNote =>
      'burada ne söyleneceği — yalnızca siz görürsünüz.';

  @override
  String get tabHome => 'Ana sayfa';

  @override
  String get homeTileActions => 'Eylemler';

  @override
  String get homeTileJournalToday => 'Bugünün günlüğü';

  @override
  String get homeTileTasksDue => 'Vadesi gelen görevler';

  @override
  String get homeTileRecent => 'Son değiştirilenler';
  @override
  String get homeTileContinueReading => 'Okumaya devam et';

  @override
  String get homeTilePinned => 'Sabitlenenler';

  @override
  String get homeTileJournalCalendar => 'Günlük takvimi';

  @override
  String get homeTileTopTags => 'En çok kullanılan etiketler';

  @override
  String get homeTileRandomNote => 'Rastgele not';

  @override
  String get homeTileSearch => 'Kayıtlı arama';

  @override
  String get homeJournalEmpty => 'Bugün henüz bir şey yazılmadı.';

  @override
  String get homeJournalWrite => 'Bugünün kaydını yaz';

  @override
  String get homeTasksEmpty => 'Açık görev yok.';
  @override
  String get homeTileEventsToday => 'Bugünün etkinlikleri';
  @override
  String get homeEventsEmpty => 'Bugün etkinlik yok';

  @override
  String get homeNotesEmpty => 'Henüz not yok.';
  @override
  String get homeReadingEmpty =>
      'Henüz başlanmış kitap, çizgi roman veya PDF yok.';

  @override
  String get homePinnedEmpty => 'Bir notu sabitleyin, burada görünsün.';

  @override
  String get homeTagsEmpty => 'Henüz etiket yok.';

  @override
  String get homeSearchEmpty => 'Eşleşme yok.';

  @override
  String get homeSearchNoQuery => 'Henüz sorgu yok.';

  @override
  String get homeRandomAnother => 'Başka bir tane';

  @override
  String get homeEdit => 'Ana sayfayı düzenle';

  @override
  String get homeEditDone => 'Bitti';

  @override
  String get homeReset => 'Sıfırla';

  @override
  String get homeResetTitle => 'Ana sayfa sıfırlansın mı?';

  @override
  String get homeResetBody => 'Tüm kutucuklar varsayılan ana sayfaya döner.';

  @override
  String get homeUseLibraryTitle => 'Kitaplığın ana sayfası kullanılsın mı?';

  @override
  String get homeUseLibraryBody =>
      'Bu cihazın kendi ana sayfası atılır ve burada yeniden kitaplığınki '
      'gösterilir.';

  @override
  String get homeUseLibraryConfirm => 'At';

  @override
  String get homeAddTiles => 'Kutucuk ekle';

  @override
  String get homeHiddenTiles => 'Gizli';

  @override
  String get homeTileOnHome => 'Ana sayfada';

  @override
  String get homeTileHide => 'Gizle';

  @override
  String get homeTileShow => 'Göster';

  @override
  String get homeTileMove => 'Taşı ve boyutlandır';

  @override
  String get homeMoveLeft => 'Sola taşı';

  @override
  String get homeMoveRight => 'Sağa taşı';

  @override
  String get homeMoveUp => 'Yukarı taşı';

  @override
  String get homeMoveDown => 'Aşağı taşı';

  @override
  String get homeWider => 'Daha geniş';

  @override
  String get homeNarrower => 'Daha dar';

  @override
  String get homeTaller => 'Daha uzun';

  @override
  String get homeShorter => 'Daha kısa';

  @override
  String get homeTileSettings => 'Kutucuk ayarları';

  @override
  String get homeSearchName => 'Ad';

  @override
  String get homeSearchQuery => 'Sorgu';

  @override
  String get homeSearchQueryHint => 'Sözcükler ya da anahtar = değer';

  @override
  String get homeGridHint =>
      'Bir kutucuğu taşımak için sürükleyin, boyutlandırmak için köşesini '
      'sürükleyin.';

  @override
  String get homeColumnHint =>
      'Bir kutucuğu taşımak için basılı tutup sürükleyin. Boyutlandırmak '
      'için köşesini sürükleyin.';

  @override
  String get homeActionAdd => 'Eylem ekle';

  @override
  String get homeActionAsk => 'Sor';

  @override
  String get homeActionAskHint => 'Düğmeye basınca sorulur';

  @override
  String get homeActionCaptureFolder => 'Yakalama klasörü';

  @override
  String get homeActionDefaultFolder => 'Yeni notların gittiği yer';

  @override
  String get homeActionContext => 'Bağlam';

  @override
  String get homeActionEdit => 'Eylemi düzenle';

  @override
  String get homeActionFieldAdd => 'Alan ekle';

  @override
  String get homeActionFieldKey => 'Frontmatter anahtarı';

  @override
  String get homeActionFields => 'Alanlar';

  @override
  String get homeActionFixed => 'Sabit';

  @override
  String get homeActionFixedHint => 'Metin ya da {{date}}';

  @override
  String get homeActionFolder => 'Klasör';

  @override
  String get homeActionIcon => 'Simge';

  @override
  String get homeActionKind => 'Yapar';

  @override
  String get homeActionKindOpenNote => 'Bir not aç';

  @override
  String get homeActionLabel => 'Etiket';

  @override
  String get homeActionNoNote => 'Not seçilmedi';

  @override
  String get homeActionNote => 'Not';

  @override
  String get homeActionNoTemplate => 'Yok: boş bir not';

  @override
  String get homeActionNoteName => 'Ad';

  @override
  String get homeActionOpenAfter => 'Oluşturduktan sonra aç';

  @override
  String get homeActionProject => 'Proje';

  @override
  String get homeActionTemplate => 'Şablon';

  @override
  String homeActionMissing(String path) => '$path artık kitaplıkta değil';

  @override
  String get flashcardsName => 'Bilgi kartları';
  @override
  String get newFlashcardsTitle => 'Yeni bilgi kartları';
  @override
  String get newFlashcardsDefault => 'Bilgi kartlarım';
  @override
  String get showFlashcardsTooltip => 'Bilgi kartlarını göster';
  @override
  String get flashcardsNoCategory => 'Kategorisiz';
  @override
  String flashcardsDueCount(int count) => '$count tekrar bekliyor';
  @override
  String flashcardsNewCount(int count) => '$count yeni';
  @override
  String flashcardsCardCount(int count) =>
      count == 1 ? '1 kart' : '$count kart';
  @override
  String flashcardsStudyCount(int count) => 'Çalış: $count';
  @override
  String flashcardsStudyCards(int count) =>
      count == 1 ? 'Çalış: 1 kart' : 'Çalış: $count kart';
  @override
  String get flashcardsStudyDeck => 'Bu desteyi çalış';
  @override
  String get flashcardsAddCard => 'Kart ekle';
  @override
  String get flashcardsQuestion => 'Soru';
  @override
  String get flashcardsAnswer => 'Cevap';
  @override
  String get flashcardsNextColumn => 'Sonraki';
  @override
  String get flashcardsDue => 'Zamanı geldi';
  @override
  String get flashcardsNew => 'Yeni';
  @override
  String flashcardsInDays(int count) =>
      count == 1 ? '1 gün sonra' : '$count gün sonra';
  @override
  String flashcardsInMonths(int count) =>
      count == 1 ? '1 ay sonra' : '$count ay sonra';
  @override
  String flashcardsInYears(int count) =>
      count == 1 ? '1 yıl sonra' : '$count yıl sonra';
  @override
  String get flashcardsRepeated => 'Tekrarlanan';
  @override
  String get flashcardsRepeatedTip =>
      'Bu soru destede birden fazla kez geçiyor';
  @override
  String get flashcardsEmpty => 'Henüz kart yok';
  @override
  String get flashcardsEditCard => 'Kartı düzenle';
  @override
  String get highlightCardsAction => 'Kart oluştur';
  @override
  String get highlightCardsCommand => 'Bu kitabın vurgularından kart oluştur…';
  @override
  String get highlightCardsTitle => 'Vurgulardan kartlar';
  @override
  String get highlightCardsCategory => 'Destenin kategorisi';
  @override
  String get highlightCardsExisting => 'Mevcut bir deste…';
  @override
  String highlightCardsDone(int made, int already, String deck) =>
      'Oluşturulan kartlar: $made · zaten vardı: $already · $deck';
  @override
  String get highlightCardsNotDeck => 'Bu not bir kart destesi değil';
  @override
  String get highlightCardsNone => 'Karta dönüştürülecek vurgu yok';
  @override
  String get flashcardsSuspend => 'Kartı askıya al';
  @override
  String get flashcardsResume => 'Kartı sürdür';
  @override
  String get flashcardsBury => 'Yarına ertele';
  @override
  String get flashcardsSuspended => 'Askıda';
  @override
  String get flashcardsBuried => 'Ertelendi';
  @override
  String get flashcardsLeech => 'Zor';
  @override
  String get flashcardsSentence => 'Cümle';
  @override
  String get flashcardsEditNote =>
      'Soru aynı kaldıkça ilerleme korunur. Niman bu kartı notta '
      'yeniden yazar.';
  @override
  String flashcardsKindRows(int count) =>
      count == 1 ? '1 tablo satırı' : '$count tablo satırı';
  @override
  String flashcardsKindLines(int count) =>
      count == 1 ? '1 :: satırı' : '$count :: satırı';
  @override
  String flashcardsKindClozes(int count) =>
      count == 1 ? '1 boşluk doldurma' : '$count boşluk doldurma';
  @override
  String get flashcardsEditMarkdown => 'Markdown olarak düzenle';
  @override
  String get flashcardsColumnsTitle => 'Soru ve cevap sütunları';
  @override
  String get flashcardsQuestionColumn => 'Soru sütunu';
  @override
  String get flashcardsAnswerColumn => 'Cevap sütunu';
  @override
  String get flashcardsColumnsNone =>
      'Bu notun hiçbir tablosunda ikiden fazla sütun yok.';
  @override
  String get flashcardsResetAction => 'Bu destenin tekrarını sıfırla';
  @override
  String get flashcardsResetTitle => 'Tekrar sıfırlansın mı?';
  @override
  String get flashcardsResetBody =>
      'Destedeki her kart yeniden yeni olur. Not değişmez.';
  @override
  String get flashcardsResetConfirm => 'Sıfırla';
  @override
  String get commandNeedFlashcardNote => 'Açık bir bilgi kartı notu gerektirir';

  @override
  String get flashcardsCardsLabel => 'Kartlar';
  @override
  String get flashcardsShowAnswer => 'Cevabı göster';
  @override
  String get flashcardsGradeAgain => 'Tekrar';
  @override
  String get flashcardsGradeHard => 'Zor';
  @override
  String get flashcardsGradeGood => 'İyi';
  @override
  String get flashcardsGradeEasy => 'Kolay';
  @override
  String get flashcardsToday => 'bugün';
  @override
  String get flashcardsTomorrow => 'yarın';
  @override
  String flashcardsReviewTitle(String deck) => 'Çalışma · $deck';
  @override
  String flashcardsAgainCount(int count) => 'Tekrar: $count';
  @override
  String get flashcardsDoneToday => 'Bugünlük bitti';
  @override
  String flashcardsReviewedCount(int count) => 'Tekrarlanan: $count';
  @override
  String flashcardsMinutes(int count) => '$count dk';
  @override
  String flashcardsNextOn(String when) => 'Sonraki: $when';
  @override
  String get flashcardsNothingScheduled => 'Planlanmış kart yok';
  @override
  String get flashcardsNextDeck => 'Sonraki deste';
  @override
  String get flashcardsBackToDeck => 'Desteye dön';
  @override
  String get flashcardsEndReview => 'Tekrarı bitir';
  @override
  String get tabStudy => 'Çalışma';
  @override
  String get studyEmpty => 'Henüz deste yok';
  @override
  String get studyEmptyHint =>
      'type: flashcard içeren bir not bir kart destesidir.';
  @override
  String get studyStatsTitle => 'İstatistikler';
  @override
  String get studyStatsForecast => 'Önümüzdeki 14 günde tekrarlanacaklar';
  @override
  String get studyStatsReviewed => 'Son 14 günde en son tekrarlanan kartlar';
  @override
  String studyStatsRetention(int percent) => 'Hatırlanan: $percent%';
  @override
  String studyStatsStreak(int days) => 'Gün olarak seri: $days';
  @override
  String get studyStatsToday => 'Bugün';
  @override
  String get statisticsWeek => 'Hafta';
  @override
  String get statisticsMonth => 'Ay';
  @override
  String get statisticsYear => 'Yıl';
  @override
  String get statisticsTasks => 'Biten görevler';
  @override
  String get statisticsJournal => 'Günlük yazılan günler';
  @override
  String get statisticsBooks => 'Biten kitaplar';
  @override
  String get statisticsReading => 'Okuma süresi';
  @override
  String get statisticsStudy => 'Çalışma süresi';
  @override
  String get statisticsCards => 'Tekrarlanan kartlar';
  @override
  String get statisticsWords => 'Yazılan kelimeler';
  @override
  String get statisticsNotes => 'Oluşturulan notlar';
  @override
  String statisticsSince(String date) => '$date tarihinden beri';
  @override
  String statisticsHours(int hours) => '$hours sa';
  @override
  String get statisticsFromFiles =>
      'Görevler, günlük yazılan günler ve biten kitaplar '
      'dosyalarınızdan, ne kadar geriye gidiyorlarsa o kadar sayılır.';
  @override
  String get statisticsFromRecord =>
      'Diğer sayılar, kaydın açıldığı günden itibaren sayılır.';
  @override
  String get statisticsNothing => 'Bu günde bir şey yok';
  @override
  String statisticsActiveDays(int days) => 'Etkin günler: $days';
  @override
  String get statisticsLess => 'Daha az';
  @override
  String get statisticsMore => 'Daha çok';
  @override
  String get statisticsRecorded => 'Neler kaydediliyor';
  @override
  String get statisticsAskTitle =>
      'Bu kütüphanedeki etkinliğiniz kaydedilsin mi?';
  @override
  String get statisticsAskBody =>
      'Niman görevleri, günlük yazılan günleri ve biten kitapları '
      'zaten dosyalarınızdan sayıyor. Bunları ancak bundan sonra '
      'sayabilir:';
  @override
  String get statisticsReadingHint =>
      'Günlük dakika; kitaplarda, PDF’lerde ve çizgi romanlarda';
  @override
  String get statisticsStudyHint => 'Günlük dakika ve kart';
  @override
  String get statisticsWordsHint =>
      'Günlük yazılan kelimeler ve oluşturulan notlar, tüm notlarda';
  @override
  String get statisticsAskPrivacy =>
      'Yalnızca günlük toplamlar, kütüphanenin kendi klasöründe '
      'tutulur: başlık yok, metin yok. Kütüphaneyle birlikte '
      'eşitlenirler. Paylaşılan bir kütüphanede herkesin toplamıdır, '
      'isimsiz.';
  @override
  String get statisticsRecord => 'Kaydet';
  @override
  String get statisticsPrevious => 'Önceki dönem';
  @override
  String get statisticsNext => 'Sonraki dönem';
  @override
  String get homeTileActivity => 'Etkinlik';
  @override
  String get statisticsThisWeek => 'Bu hafta';
  @override
  String get studyStatsRecorded => 'Son 14 günde tekrarlanan kartlar';
  @override
  String get statisticsGoals => 'Hedefler';
  @override
  String get statisticsGoalsHint =>
      'İstatistikler sayfasında ve Etkinlik kutusunda görünür. Bildirim yok';
  @override
  String get statisticsGoalBooks => 'Yılda kitap';
  @override
  String get statisticsGoalMinutes => 'Günlük okuma dakikası';
  @override
  String statisticsBooksIn(String year) => '$year yılında kitaplar';
  @override
  String get statisticsReadToday => 'Bugün okunan';
  @override
  String statisticsOf(String done, String goal) => '$done / $goal';
  @override
  String get statisticsGoalNeedsReading =>
      'Okuma süresinin kaydedilmesi gerekir';
  @override
  String get featureAboutStatistics =>
      'Biten görevler, günlük yazılan günler, biten kitaplar ve '
      'saymasına izin verdiğiniz süre ve kelimeler';
  @override
  String get featureOffStatistics =>
      'Kapalı: sayfa yok ve hiçbir şey kaydedilmez. Kaydedilenler kalır';
  @override
  String get settingsWordsStatistics =>
      'etkinlik, izleme, okuma süresi, kelimeler, gizlilik';
  @override
  String get settingsNewCardsPerDay => 'Günlük yeni kart';
  @override
  String get settingsNewCardsPerDayHint =>
      'Deste başına. 0 yeni kart göstermez.';
  @override
  String get settingsSuspendLeeches => 'Zor kartları askıya al';
  @override
  String settingsSuspendLeechesHint(int lapses) =>
      '$lapses kez unuttuğunuz kart artık karşınıza çıkmaz.';
  @override
  String get settingsStudyStartOver => 'Baştan başla';
  @override
  String get settingsResetAllReviews => 'Tüm tekrarları sıfırla';
  @override
  String get resetAllReviewsTitle => 'Tüm tekrarlar sıfırlansın mı?';
  @override
  String get resetAllReviewsBody =>
      'Her destenin her kartı yeniden yeni olur. Hiçbir not değişmez.';
  @override
  String get makeFlashcardsTitle => 'Bilgi kartı yap';
  @override
  String get makeFlashcardsDeck => 'Deste';
  @override
  String get makeFlashcardsDeckHint =>
      'Kategoriler / ile ayrılır. Boş: Kategorisiz.';
  @override
  String get makeFlashcardsWrites => 'Frontmatter’a yazılır';
  @override
  String makeFlashcardsAction(int count) => 'Kart yap: $count';
  @override
  String get makeFlashcardsNone =>
      'Bu notta kart yapılacak bir tablo, :: satırı veya vurgu yok.';
  @override
  String get commandNeedPlainNote => 'Türü olmayan açık bir not gerektirir';
  @override
  String get commandNeedEditorOpen => 'Düzenleyicide açık bir not gerekir';
  @override
  String get studyNothingToday => 'Bugün çalışılacak bir şey yok';
  @override
  String get featureNameKanban => 'Kanban panoları';
  @override
  String get newKanbanHere => 'Buraya yeni Kanban panosu';
  @override
  String get newKanbanTitle => 'Yeni Kanban panosu';
  @override
  String get newKanbanDefault => 'Panom';
  @override
  String get featureNameWhiteboards => 'Beyaz tahtalar';
  @override
  String get featureAboutWhiteboards =>
      'Kartlar ve oklardan oluşan serbest bir yüzey';
  @override
  String get featureNameProjects => 'Projeler';
  @override
  String get featureAboutProjects =>
      'Romanlar ve kendi not türleri olan başka işler';
  @override
  String get novelType => 'Roman';
  @override
  String get novelManuscript => 'Taslak metin';
  @override
  String get novelScenes => 'Sahneler';
  @override
  String get novelCharacters => 'Karakterler';
  @override
  String get novelWorld => 'Dünya';
  @override
  String get novelScene => 'Sahne';
  @override
  String get novelCharacter => 'Karakter';
  @override
  String get novelPlace => 'Yer';
  @override
  String get novelEvent => 'Olay';
  @override
  String get newProjectTitle => 'Yeni proje';
  @override
  String get projectMakeFolder => 'Bu klasörü proje yap';
  @override
  String get projectFolderTaken => 'Burada bu adda bir şey zaten var';
  @override
  String get projectTypeEmpty => 'Boş';
  @override
  String get projectTypeEmptyAbout => 'Bir proje notu, başka bir şey yok';
  @override
  String get projectTypeNovelAbout =>
      'Sahneler, karakterler, yerler, olaylar ve bir taslak metin';
  @override
  String get courseType => 'Kurs';
  @override
  String get projectTypeCourseAbout => 'Dersler, ödevler, konular ve kaynaklar';
  @override
  String get researchType => 'Araştırma';
  @override
  String get projectTypeResearchAbout =>
      'Sorular, kaynaklar, deneyler ve taslaklar';
  @override
  String get thesisType => 'Tez';
  @override
  String get projectTypeThesisAbout =>
      'Sorular, kaynaklar, deneyler ve bir taslak metin';
  @override
  String get softwareType => 'Yazılım';
  @override
  String get projectTypeSoftwareAbout =>
      'Kararlar, sürümler, işler ve sorunlar';
  @override
  String get softwareBody => 'Programın ne yaptığı, ve kim için.';
  @override
  String get softwareDecision => 'Karar';
  @override
  String get softwareDecisions => 'Kararlar';
  @override
  String get softwareVersions => 'Sürümler';
  @override
  String get softwareWork => 'İş';
  @override
  String get softwareWorks => 'İşler';
  @override
  String get softwareProblem => 'Sorun';
  @override
  String get softwareProblems => 'Sorunlar';
  @override
  String get softwareTaken => 'Alındığı gün';
  @override
  String get softwareWhy => 'Neden';
  @override
  String get softwareProposed => 'Önerildi';
  @override
  String get softwareInForce => 'Yürürlükte';
  @override
  String get softwareSuperseded => 'Aşıldı';
  @override
  String get softwareReplaces => 'Yerine geçtiği';
  @override
  String get softwareReleaseDay => 'Çıkış günü';
  @override
  String get softwarePlanned => 'Planlandı';
  @override
  String get softwareReleased => 'Çıktı';
  @override
  String get softwareSeverity => 'Önem';
  @override
  String get softwareSevere => 'Ağır';
  @override
  String get softwareMedium => 'Orta';
  @override
  String get softwareMinor => 'Hafif';
  @override
  String get softwareOpen => 'Açık';
  @override
  String get softwareSolved => 'Çözüldü';
  @override
  String get softwareRejected => 'Elenen seçenekler';
  @override
  String get softwareNews => 'Yenilikler';
  @override
  String get softwareRepeat => 'Nasıl tekrarlanır';
  @override
  String get softwareCause => 'Sebep';
  @override
  String get softwareOpenProblems => 'Açık sorunlar';
  @override
  String get softwareDecided => 'Yürürlükteki kararlar';
  @override
  String get softwareUnexplained => 'Nedeni olmayan kararlar';
  @override
  String get researchBody => 'Neyi öğrenmek istediğin, ve neden.';
  @override
  String get researchQuestions => 'Sorular';
  @override
  String get researchSource => 'Kaynak';
  @override
  String get researchSources => 'Kaynaklar';
  @override
  String get researchExperiment => 'Deney';
  @override
  String get researchExperiments => 'Deneyler';
  @override
  String get researchDraft => 'Taslak';
  @override
  String get researchDrafts => 'Taslaklar';
  @override
  String get researchOpen => 'Açık';
  @override
  String get researchPartly => 'Kısmen';
  @override
  String get researchSettled => 'Çözüldü';
  @override
  String get researchAnswer => 'Şimdiye kadarki yanıt';
  @override
  String get researchAgainst => 'Çelişiyor';
  @override
  String get researchToRead => 'Okunacak';
  @override
  String get researchRead => 'Okundu';
  @override
  String get researchStart => 'Başlangıç';
  @override
  String get researchEnd => 'Bitiş';
  @override
  String get researchToPrepare => 'Hazırlanacak';
  @override
  String get researchConcluded => 'Tamamlandı';
  @override
  String get researchResult => 'Sonuç';
  @override
  String get researchCited => 'Alıntılanan kaynaklar';
  @override
  String get researchToWrite => 'Yazılacak';
  @override
  String get researchWriting => 'Yazılıyor';
  @override
  String get researchRevising => 'Gözden geçiriliyor';
  @override
  String get researchFinished => 'Bitti';
  @override
  String get researchMethod => 'Yöntem';
  @override
  String get researchObservations => 'Gözlemler';
  @override
  String get researchUnderWay => 'Süren deneyler';
  @override
  String get researchOpposing => 'Çelişen kaynaklar';
  @override
  String get researchUnasked => 'Sorusu olmayan deneyler';
  @override
  String get courseBody => 'Kursun konusu.';
  @override
  String get courseProgress => 'İlerleme';
  @override
  String get courseNext => 'Sıradaki ödevler';
  @override
  String get courseReview => 'Tekrar edilecek';
  @override
  String get courseLesson => 'Ders';
  @override
  String get courseLessons => 'Dersler';
  @override
  String get courseAssignment => 'Ödev';
  @override
  String get courseAssignments => 'Ödevler';
  @override
  String get courseTopic => 'Konu';
  @override
  String get courseTopics => 'Konular';
  @override
  String get courseMaterial => 'Kaynak';
  @override
  String get courseMaterials => 'Kaynaklar';
  @override
  String get courseDue => 'Son tarih';
  @override
  String get courseToAttend => 'Alınacak';
  @override
  String get courseAttended => 'Alındı';
  @override
  String get courseReviewed => 'Tekrar edildi';
  @override
  String get courseDoing => 'Sürüyor';
  @override
  String get courseHandedIn => 'Teslim edildi';
  @override
  String get courseGrade => 'Not';
  @override
  String get courseUnderstood => 'Anlaşıldı';
  @override
  String get courseNo => 'Hayır';
  @override
  String get coursePartly => 'Kısmen';
  @override
  String get courseYes => 'Evet';
  @override
  String get courseNeeds => 'Önce gerekli';
  @override
  String get projectTypeOwnAbout => 'Kendi şablonlarınızdan';
  @override
  String get projectWillCreate => 'Şunlar oluşturulacak';
  @override
  String projectWordsOf(int words, int goal) => '$words / $goal sözcük';
  @override
  String get projectsEmpty => 'Henüz proje yok';
  @override
  String get projectsEmptyHint =>
      'Bir proje, tek bir çalışmanın notlarını bir arada tutar: sahneleri, '
      'karakterleri ve yerleriyle bir roman';
  @override
  String get projectsFolderTitle => 'Projeler klasörü';
  @override
  String get projectsFolderSubtitle => 'Yeni projeler';
  @override
  String sheetNoTemplate(String kind) =>
      'Proje türünün “$kind” için şablonu yok';
  @override
  String get sheetBrokenTemplate =>
      'Bu tür notun alanları şablonundan okunamıyor';
  @override
  String get sheetOpenTemplate => 'Şablonu aç';
  @override
  String get manuscriptColumns => 'Sütunlar';
  @override
  String get manuscriptList => 'Liste';
  @override
  String get manuscriptOrder => 'Sıralama ölçütü';
  @override
  String get manuscriptGroup => 'Gruplama ölçütü';
  @override
  String get manuscriptNoGroup => 'Grup yok';
  @override
  String get manuscriptChapter => 'Bölüm';
  @override
  String get manuscriptWords => 'Sözcükler';
  @override
  String get manuscriptAddChapter => 'Bölüm ekle';
  @override
  String get manuscriptChapterHint => 'Bölüm başlığı';
  @override
  String get manuscriptDeleteChapter => 'Bölümü sil';
  @override
  String get manuscriptTakeOut => 'Kitaptan çıkar';
  @override
  String get manuscriptNotPlaced => 'Yerleştirilmemiş';
  @override
  String get manuscriptNotPlacedAbout =>
      'Projenin hiçbir bölümde geçmeyen notları';
  @override
  String get showManuscriptTooltip => 'Taslak metni göster';
  @override
  String get whiteboardFromProject => 'Projeden';
  @override
  String get whiteboardOnlyAbsent => 'Yalnızca burada olmayanlar';
  @override
  String get whiteboardTurnInto => 'Dönüştür';
  @override
  String get whiteboardPlainNote => 'Düz not';
  @override
  String get whiteboardLayOutScenes => 'Bölümlere göre yerleştir';
  @override
  String get overviewLast => 'Buradan devam et';
  @override
  String get overviewChecks => 'Düzenlenecekler';
  @override
  String get overviewCustomise => 'Özelleştir';
  @override
  String get overviewAddPanel => 'Panel ekle';
  @override
  String get overviewFromNotes => 'Projenin notlarından';
  @override
  String get overviewFromScratch => 'Sıfırdan';
  @override
  String get overviewOwnView => 'Kendi görünümün';
  @override
  String get overviewOwnText => 'Bir metin';
  @override
  String get overviewPresent => 'Zaten var';
  @override
  String get overviewStandard => 'Standarda dön';
  @override
  String get overviewHalf => 'Yarım genişlik';
  @override
  String get overviewFull => 'Tam genişlik';
  @override
  String get viewEdit => 'Görünümü düzenle';
  @override
  String get viewInsert => 'Notların görünümü';
  @override
  String get viewHow => 'Nasıl gösterilsin';
  @override
  String get viewParts => 'Hazır parçalar';
  @override
  String get viewCounts => 'Sayılar';
  @override
  String get viewHintTable =>
      'Her not için bir satır, her özellik için bir sütun';
  @override
  String get viewHintCards => 'Her not için bir kart, varsa resmiyle';
  @override
  String get viewHintColumns =>
      'Bir pano: başka sütuna taşınan kart kendi notunu değiştirir';
  @override
  String get viewHintCounts => 'Her değerin kaç notta olduğu';
  @override
  String get viewHintProgress => 'Hedefe karşı yazılan sözcükler';
  @override
  String get viewHintProjects => 'Onun parçası olan projeler';
  @override
  String get viewHintChapters => 'Bölümler, sözcükleriyle';
  @override
  String get viewHintTimeline => 'Olanlar, oluş sırasıyla';
  @override
  String get viewHintChecks => 'Düzeltilmesi gerekenler';
  @override
  String get viewWhich => 'Hangi notlar';
  @override
  String get viewWhichHint =>
      'Bir tür ya da daha çoğu; hiçbiri seçilmezse her türden not';
  @override
  String get viewAddCondition => 'Koşul ekle';
  @override
  String get viewIs => 'eşittir';
  @override
  String get viewIsNot => 'eşit değildir';
  @override
  String get viewHas => 'var';
  @override
  String get viewLacks => 'yok';
  @override
  String get viewRest => 'Aranacak başka sözcükler';
  @override
  String get viewRestHint =>
      'Arama kutusundaki gibi: #tag, modified:2026-11, rating:>=4';
  @override
  String get viewWhere => 'Nerede aransın';
  @override
  String get viewHere => 'Bu proje';
  @override
  String get viewEverywhere => 'Tüm kitaplık';
  @override
  String get viewSees => 'Her nottan ne gösterilsin';
  @override
  String get viewSeesHint => 'Bu sırayla; taşımak için sürükle';
  @override
  String get viewOrder => 'Grupla ve sırala';
  @override
  String get viewNoGroup => 'Grup yok';
  @override
  String get viewNoSort => 'Aramanın bulduğu gibi';
  @override
  String get viewMost => 'En çok';
  @override
  String get viewGroupHint => 'Her değer için bir başlık, sütun ya da sayı';
  @override
  String get viewShowText => 'Metni notta göster';
  @override
  String get viewFix => 'Düzenleyiciyle düzelt';
  @override
  String get formatPanelNoView => 'Kitaplık dışında gösterilecek not yok';
  @override
  String get viewNoProject => 'Bu not hiçbir projede değil.';
  @override
  String get projectTypesTitle => 'Proje türleri';
  @override
  String get projectTypesAbout =>
      'Zaten yazılmış notlar yeniden yazılmaz: buradan kaldırılan bir özellik '
      'onlarda kalır.';
  @override
  String get projectOverview => 'Genel bakış';
  @override
  String get typeOverviewAbout =>
      'Bu türden her yeni proje bu panellerle başlar. Var olan projeler olduğu '
      'gibi kalır.';
  @override
  String get typeOverviewNotesOf => 'Şu projenin notlarıyla';
  @override
  String get kindNewAbout =>
      'Bir not türünün, sahnenin durumu gibi, kendi özellikleri vardır. Onları '
      'sonra eklersiniz.';
  @override
  String get kindOne => 'Birinin adı';
  @override
  String get kindOneHint => 'Onu oluşturan düğmenin adı.';
  @override
  String get kindMany => 'Birden çoğunun adı';
  @override
  String get kindManyHint => 'Klasörlerinin ve panellerinin adı.';
  @override
  String get kindInOverview => 'Genel bakışta göster';
  @override
  String get kindInOverviewHint => 'Bu türden yeni projelerde bir panel.';
  @override
  String get kindInProjects => 'Var olan projelerde de';
  @override
  String get kindInProjectsHint => 'Panel, genel bakışlarının sonuna eklenir.';
  @override
  String get fieldNameHint => 'Notun sayfasında okuduğunuz ad.';
  @override
  String get fieldTextHint => 'Yazdığınız gibi birkaç kelime.';
  @override
  String get fieldNumberHint => 'Karşılaştırmak ve sıralamak için bir sayı.';
  @override
  String get fieldDateHint => 'Takvimden bir gün.';
  @override
  String get fieldStoryDateHint => 'Hikâyenin kendi takviminde bir gün.';
  @override
  String get fieldBooleanHint => 'Evet ya da hayır, işaretlenecek bir kutuyla.';
  @override
  String get fieldPictureHint => 'Kitaplıktan bir resim, sayfada gösterilir.';
  @override
  String get fieldFileHint => 'Kitaplıktan bir dosya, sayfadan açılır.';
  @override
  String get fieldChoiceHint =>
      'Durum, rol, öncelik için: hep aynı değerler, sayılabilir ve sütunlara '
      'konabilir.';
  @override
  String get fieldLinkHint => 'Bir dokunuş uzakta başka bir not.';
  @override
  String get fieldLinksHint => 'Her biri bir dokunuş uzakta birkaç not.';
  @override
  String get fieldChoicesHint => 'Sütunlar ve sayımlar bu sırayı izler.';
  @override
  String get fieldChoiceAdd => 'Değer ekle';
  @override
  String get fieldListHint => 'Not listesinde, başlığın yanında.';
  @override
  String get fieldTimelineHint => 'Gününün kartında: bir tarih gerekir.';
  @override
  String get fieldWhiteboardHint =>
      'Not bir beyaz tahtadayken, başlığın altında.';
  @override
  String get fieldSheetHint => 'Notun sayfasında her zaman görünür.';
  @override
  String get fieldExample => 'Notta nasıl görünür';
  @override
  String get fieldWritten => 'Notta nasıl yazılır';
  @override
  String get typeIntro => 'Proje türü nedir?';
  @override
  String get typeIntroOverview => 'Yeni bir projenin açıldığı paneller.';
  @override
  String get typeIntroKinds => 'Not türleri';
  @override
  String get typeIntroKindsHint =>
      'Sahneler, karakterler, yerler: size gerekenler.';
  @override
  String get typeIntroFieldsHint =>
      'Her biri için ne yazdığınız ve nerede göründüğü.';
  @override
  String get guideOpen => 'Kılavuzu aç';
  @override
  String get projectKindAdd => 'Not türü ekle';
  @override
  String get projectTypeNews => 'Uygulamanın türündeki yenilikler';
  @override
  String get projectTypeNewsAbout =>
      'Bu tür bir kopyadır. İşaretlenenler ona eklenir ve başka hiçbir şey '
      'değişmez.';
  @override
  String get fieldStoryDate => 'hikâye tarihi';
  @override
  String get fieldPicture => 'resim';
  @override
  String get fieldFile => 'dosya';
  @override
  String get fileFromDevice => 'Bu cihazdan…';
  @override
  String get fieldChoice => 'seçim';
  @override
  String get fieldLink => 'bir nota bağlantı';
  @override
  String get fieldLinks => 'notlara bağlantılar';
  @override
  String get fieldChoices => 'Değerler, her satıra bir tane';
  @override
  String get fieldLinkAny => 'Herhangi bir not';
  @override
  String get fieldShownIn => 'Şurada da gösterilir';
  @override
  String get fieldRenameNotes => 'Notlarda da yeniden adlandırılsın mı?';
  @override
  String get projectPartOf => 'Şunun parçası';
  @override
  String get overviewMisplaced =>
      'Kendisinin ya da olmayan bir projenin parçası';
  @override
  String get overviewLoose => 'Bölümü olmayan notlar';
  @override
  String get overviewAlone => 'Sahnesi olmayan karakterler';
  @override
  String get manuscriptSceneTitles => 'Not başlıkları';
  @override
  String get manuscriptGone => 'Artık olmayan notlar';
  @override
  String get storyRealCalendar => 'Gerçek takvim';
  @override
  String get storyNewCalendar => 'Yeni takvim';
  @override
  String get storyMainCalendar => 'Ana takvim';
  @override
  String get storyMakeMain => 'Ana takvim yap';
  @override
  String get storyOtherCalendar =>
      'Bir tarihi okumanın ve yazmanın bir yolu: notlar ana takvimdekini '
      'korur.';
  @override
  String get storyMonths => 'Aylar';
  @override
  String get storyAddMonth => 'Ay ekle';
  @override
  String get storyMonthBroken => 'Gün sayısı eksik';
  @override
  String get storyDays => 'Günler';
  @override
  String get storyLeapDays => 'Artık günler';
  @override
  String get storyLeapEvery => 'Kaç yılda bir';
  @override
  String get storyWeek => 'Haftanın günleri';
  @override
  String get storyEra => 'Yıldan sonra';
  @override
  String get storyEraBefore => 'İlk yıldan önce';
  @override
  String get storyFirstDay => 'İlk günü şuna denk gelir';
  @override
  String get storySharedDay => 'Ortak bir gün belirt';
  @override
  String get storySameDays => 'İkisinde de aynı günler';
  @override
  String get storyTime => 'Saat';
  @override
  String get storyOutside => 'Takvimde olmayan tarihler';
  @override
  String get storyDatesMoved => 'Bu tarihler başka bir günü gösterirdi';
  @override
  String get storyDatesLeave => 'Tarihleri bırak';
  @override
  String get storyDatesMove => 'Tarihleri taşı';
  @override
  String get timelineTitle => 'Zaman çizelgesi';
  @override
  String get timelineChronology => 'Kronoloji';
  @override
  String get timelinePlot => 'Olay örgüsü';
  @override
  String get timelineCompact => 'Sıkışık';
  @override
  String get timelineToScale => 'Ölçekli';
  @override
  String get timelineOutOfOrder => 'Sıra dışı anlatılan';
  @override
  String get timelineNoDate => 'Tarihsiz';
  @override
  String get timelineAbout =>
      'Bir nota tarih verin, olayların gerçekleştiği sırayla burada olsun.';
  @override
  String get timelineChanged => 'Yapılmadı: not değişmiş. Yeniden deneyin.';
  @override
  String get timelineBoth => 'Kronoloji ve olay örgüsü';
  @override
  String get timelinePresent => 'Orada';
  @override
  String get timelineTwice => 'Aynı anda iki sahnede';
  @override
  String get timelineSetTime => 'Saat belirle';
  @override
  String get timelineRows => 'Satırlar…';
  @override
  String get timelineAllRows => 'Tümü';
  @override
  String get novelUntil => 'Şu güne kadar';
  @override
  String get novelWhen => 'Ne zaman';
  @override
  String get novelPov => 'Bakış açısı';
  @override
  String get novelStatus => 'Durum';
  @override
  String get novelPortrait => 'Portre';
  @override
  String get novelRole => 'Rol';
  @override
  String get novelAge => 'Yaş';
  @override
  String get novelBorn => 'Doğum';
  @override
  String get novelHome => 'Yaşadığı yer';
  @override
  String get novelWants => 'İstediği';
  @override
  String get novelFears => 'Korktuğu';
  @override
  String get novelTies => 'Bağlar';
  @override
  String get novelPicture => 'Resim';
  @override
  String get novelIdea => 'Fikir';
  @override
  String get novelDraft => 'Taslak';
  @override
  String get novelRevision => 'Düzeltme';
  @override
  String get novelDone => 'Bitti';
  @override
  String get novelProtagonist => 'Başkahraman';
  @override
  String get novelAlly => 'Müttefik';
  @override
  String get novelAntagonist => 'Karşıt';
  @override
  String get novelSpeaks => 'Nasıl konuşur';
  @override
  String get novelChanges => 'Ne değişir';
  @override
  String templateProblemFieldEmpty(String name) =>
      '“$name” altında kendi ayarlarını ister, örneğin label: Ad';
  @override
  String templateProblemFieldKind(String name, String kinds) =>
      'bilinmeyen alan türü “$name”; türler: $kinds';
  @override
  String templateProblemFieldSetting(String name, String settings) =>
      'bilinmeyen ayar “$name”; bir alanın ayarları: $settings';
  @override
  String get templateProblemFieldChoice =>
      'choice: bir liste ister, örneğin [a, b]';
  @override
  String get newWhiteboardHere => 'Buraya yeni beyaz tahta';
  @override
  String get newWhiteboardTitle => 'Yeni beyaz tahta';
  @override
  String get newWhiteboardDefault => 'Beyaz tahtam';
  @override
  String get whiteboardChangedSize => 'Boyutu değişti';
  @override
  String get whiteboardChangedText => 'Metni değişti';
  @override
  String get whiteboardChangedColor => 'Rengi değişti';
  @override
  String get whiteboardChangedName => 'Yeniden adlandırıldı';
  @override
  String get whiteboardChangedFile => 'Başka bir dosya';
  @override
  String get whiteboardChangedPart => 'Dosyanın başka bir bölümü';
  @override
  String get whiteboardChangedAddress => 'Başka bir adres';
  @override
  String get whiteboardChangedBackground => 'Arka planı değişti';
  @override
  String get whiteboardChangedKind => 'Başka tür bir kart';
  @override
  String get whiteboardChangedOther => 'Diğer ayrıntılar değişti';
  @override
  String get whiteboardChangedLabel => 'Etiketi değişti';
  @override
  String get whiteboardChangedCards => 'Başka kartlar arasında';
  @override
  String get whiteboardChangedEnds => 'Kenarları veya uçları değişti';
  @override
  String get whiteboardEmpty => 'Bu beyaz tahta boş.';
  @override
  String get whiteboardUnreadable => 'Bu beyaz tahta okunamadı.';
  @override
  String whiteboardKeptTwice(String name) =>
      '“$name”: bir metin iki yerde değiştirildi. İkisi de yan yana korundu.';
  @override
  String get whiteboardChangedOnDisk =>
      'Başka bir program bu beyaz tahtayı değiştirdi. O sürüm geçmişte '
      'saklanıyor.';
  @override
  String get whiteboardSaveFailed =>
      'Bu beyaz tahta kaydedilemedi. Niman yeniden deneyecek.';
  @override
  String get whiteboardGone =>
      'Bu beyaz tahta artık diskte değil. İçeriği burada korunuyor.';
  @override
  String get whiteboardSaveAgain => 'Yeniden kaydet';
  @override
  String get whiteboardAddText => 'Metin kartı ekle';
  @override
  String get whiteboardFit => 'Ekrana sığdır';
  @override
  String get whiteboardCards => 'Kartlar';
  @override
  String get whiteboardArrows => 'Oklar';
  @override
  String get whiteboardTurnUndoNotice =>
      'Kart yeniden metin oldu; not kütüphanede kalıyor.';
  @override
  String get whiteboardIdTwice =>
      'Değiştirilmedi: dosyadaki başka bir kart veya ok aynı id’ye sahip.';
  @override
  String get whiteboardOutsideGroups => 'Grupların dışında';
  @override
  String get whiteboardNoteMissing => 'Not bulunamadı';
  @override
  String get whiteboardLookFor => 'Bul';
  @override
  String whiteboardInGroup(String group) => 'Grup: $group';
  @override
  String whiteboardArrowTo(String names) => 'Ok, hedef: $names';
  @override
  String whiteboardArrowFrom(String names) => 'Ok, kaynak: $names';
  @override
  String whiteboardArrowBoth(String names) => 'İki yönlü ok: $names';
  @override
  String whiteboardArrowLine(String names) => 'Çizgi: $names';
  @override
  String get whiteboardConnectCard => 'Başka bir karta bağla';
  @override
  String get whiteboardMoveToGroup => 'Başka bir gruba taşı';
  @override
  String get whiteboardAddToGroup => 'Buraya kart ekle';
  @override
  String get whiteboardAddHere => 'Ekranın ortasına ekle';
  @override
  String get whiteboardAddLibraryNote => 'Kütüphaneden not veya dosya';
  @override
  String get whiteboardAddSystemFile => 'Resim veya dosya';
  @override
  String get whiteboardAddFromLibrary => 'Not veya dosya ekle';
  @override
  String get whiteboardFindFile => 'Not ve dosya ara';
  @override
  String get whiteboardAlreadyHere => 'Zaten bu beyaz tahtada';
  @override
  String get whiteboardEditText => 'Metni düzenle';
  @override
  String get whiteboardFileMissing => 'Dosya bulunamadı';
  @override
  String get whiteboardKindText => 'Metin';
  @override
  String get whiteboardKindNote => 'Not';
  @override
  String get whiteboardKindPicture => 'Resim';
  @override
  String get whiteboardKindBook => 'Kitap';
  @override
  String get whiteboardKindPdf => 'PDF';
  @override
  String get whiteboardKindComic => 'Çizgi roman';
  @override
  String get whiteboardKindAudio => 'Ses';
  @override
  String get whiteboardKindVideo => 'Video';
  @override
  String get whiteboardKindWhiteboard => 'Beyaz tahta';
  @override
  String get whiteboardKindFile => 'Dosya';
  @override
  String get whiteboardKindPage => 'Web sayfası';
  @override
  String get whiteboardKindGroup => 'Grup';
  @override
  String get whiteboardKindOther => 'Kart';
  @override
  String get whiteboardEmptyText => 'Boş metin';
  @override
  String get whiteboardUnnamedGroup => 'Adsız grup';
  @override
  String get whiteboardOpenAddressTitle => 'Başka bir uygulamayla açılsın mı?';
  @override
  String get whiteboardOpenAddressBody =>
      'Bu adres bir web sayfası değil. Başka bir uygulama açacak:';
  @override
  String get whiteboardConnectPrompt => 'Okun gittiği karta dokunun';
  @override
  String get whiteboardAddCard => 'Ekle';
  @override
  String get whiteboardGroupName => 'Grubun adı';
  @override
  String get whiteboardArrowLabel => 'Okun etiketi';
  @override
  String whiteboardArrowFromTo(String from, String to) => 'Ok: “$from” → “$to”';
  @override
  String get whiteboardArrowHeadStart => 'Başta ok ucu';
  @override
  String get whiteboardArrowHeadEnd => 'Sonda ok ucu';
  @override
  String get whiteboardConnect => 'Bağla';
  @override
  String whiteboardConnectFrom(String name) => 'Kaynak: “$name”';
  @override
  String get whiteboardBringToFront => 'En öne getir';
  @override
  String get whiteboardSendToBack => 'En arkaya gönder';
  @override
  String get whiteboardTurnIntoNote => 'Nota dönüştür';
  @override
  String get whiteboardCopyCards => 'Kartları kopyala';
  @override
  String get whiteboardPaste => 'Yapıştır';
  @override
  String get whiteboardColorCyan => 'Camgöbeği';
  @override
  String get whiteboardChooseText => 'Metni seç';
  @override
  String whiteboardTextsTwice(int count) => 'İki kez saklanan metinler: $count';
  @override
  String whiteboardChosen(int count) => 'Seçili: $count';
  @override
  String get whiteboardFirstText => 'İlk metin';
  @override
  String get whiteboardSecondText => 'İkinci metin';
  @override
  String get whiteboardMergedAlready => 'Zaten birleştirildi';
  @override
  String get whiteboardFromElsewhere => 'Başka yerden';
  @override
  String get whiteboardExportPdf => 'PDF olarak dışa aktar';
  @override
  String get whiteboardZoomTo100 => '%100 yakınlaştır';
  @override
  String get whiteboardNameNewNote => 'Notun adı';
  @override
  String get whiteboardWebAddress => 'Sayfanın adresi';
  @override
  String get whiteboardSelectionLabel => 'Seçili olanlar';
  @override
  String get kanbanColumnTodo => 'Yapılacak';
  @override
  String get kanbanColumnDoing => 'Yapılıyor';
  @override
  String get kanbanColumnDone => 'Bitti';
  @override
  String get showKanbanTooltip => 'Panoyu göster';
  @override
  String get kanbanAddCard => 'Kart ekle';
  @override
  String get kanbanAddColumn => 'Sütun ekle';
  @override
  String get kanbanCardHint => 'Kart başlığı';
  @override
  String get kanbanColumnHint => 'Sütun adı';
  @override
  String get kanbanCardActions => 'Kart işlemleri';
  @override
  String get kanbanColumnActions => 'Sütun işlemleri';
  @override
  String get kanbanDeleteColumn => 'Sütunu sil';
  @override
  String get kanbanMoveLeft => 'Sola taşı';
  @override
  String get kanbanMoveRight => 'Sağa taşı';
  @override
  String get kanbanMoveUp => 'Yukarı taşı';
  @override
  String get kanbanMoveDown => 'Aşağı taşı';
  @override
  String kanbanCardLabel(int position, int total, String column) =>
      'Kart $position / $total, sütun $column';
  @override
  String kanbanMovedTo(String column, int position, int total) =>
      '$column sütununa taşındı, sıra $position / $total';
  @override
  String get kanbanMoveTo => 'Şuraya taşı…';
  @override
  String get kanbanLongPressHint => 'Bir kartı taşımak için uzun basın';
  @override
  String get kanbanEmptyColumn => 'Bu sütunda kart yok';
  @override
  String get kanbanEditCard => 'Kartı düzenle';
  @override
  String get kanbanSetLimit => 'Kart sınırını ayarla…';
  @override
  String get kanbanClearLimit => 'Sınırı kaldır';
  @override
  String get kanbanLimitHint => 'Sütundaki en çok kart sayısı';
  @override
  String get kanbanCollapseColumn => 'Sütunu daralt';
  @override
  String get kanbanExpandColumn => 'Sütunu genişlet';
  @override
  String get kanbanUnsorted => 'Sütunsuz';
  @override
  String get kanbanQueryNoColumns =>
      'Panonun sütunlarını belirlemek için frontmatter içine columns: '
      'listesi ekleyin.';
  @override
  String kanbanQueryEmpty(String tag) => 'Henüz hiçbir notta #$tag etiketi yok';
  @override
  String taskLinkOpenTooltip(String path) => '$path dosyasını aç';
  @override
  String get tasksForNoteTitle => 'Bu notun görevleri';
  @override
  String get tasksForNoteEmpty => 'Hiçbir görev bu nota bağlanmıyor';
  @override
  String get tasksForNoteNew => 'Yeni görev';
  @override
  String get tasksForNoteNewHere => 'Bu not için yeni görev';
  @override
  String get moveToTasks => 'Görevlere taşı';
  @override
  String get moveToTasksConfirm => 'Taşı';
  @override
  String get movedToTasksOne => 'Görevlere taşındı';
  @override
  String movedToTasks(int n) => '$n öğe görevlere taşındı';
  @override
  String get moveToTasksHasSubItems => 'Alt öğeleri var — önce onları taşıyın';
  @override
  String get moveToTasksNeedsItem => 'İmleci onay kutulu bir öğeye getirin';
  @override
  String get moveToTasksSubtitle =>
      'Onay kutulu öğeleri göreve dönüştürür ve nottan çıkarır';
  @override
  String get todoBlockTitle => 'Görevler';
  @override
  String get todoBlockLinkedHere => 'buraya bağlı';
  @override
  String todoBlockLinkedTo(String note) => '$note notuna bağlı';
  @override
  String todoBlockProject(String name) => 'proje $name';
  @override
  String todoBlockContext(String name) => 'bağlam $name';
  @override
  String todoBlockTag(String name) => 'etiket $name';
  @override
  String viewNot(String what) => '$what değil';
  @override
  String viewWith(String what) => '$what var';
  @override
  String viewWithout(String what) => '$what yok';
  @override
  String get todoBlockDueOverdue => 'gecikmiş';
  @override
  String get todoBlockDueToday => 'son tarih bugün';
  @override
  String todoBlockDueWithin(int days) => 'son tarih $days gün içinde';
  @override
  String todoBlockDueOn(String date) => 'son tarih $date';
  @override
  String todoBlockDueBetween(String from, String to) =>
      'son tarih $from – $to arası';
  @override
  String todoBlockPriority(String range) => 'öncelik $range';
  @override
  String get todoBlockDoneOnly => 'tamamlanan';
  @override
  String get todoBlockOpenAndDone => 'açık ve tamamlanan';
  @override
  String get todoBlockSortPriority => 'önceliğe göre';
  @override
  String get todoBlockSortFile => 'dosya sırasına göre';
  @override
  String todoBlockUnknownKey(String key) => 'Bilinmeyen anahtar $key';
  @override
  String todoBlockUnknownKeySuggest(String key, String suggestion) =>
      'Bilinmeyen anahtar $key — şunu mu demek istediniz: $suggestion?';
  @override
  String todoBlockBadValue(String key, String value, String expected) =>
      '$key için “$value” okunamadı. Beklenen: $expected';
  @override
  String todoBlockMissingValue(String key) => '$key için bir değer gerekli';
  @override
  String get todoBlockNoColon => 'Beklenen “anahtar: değer”';
  @override
  String todoBlockRepeatedKey(String key) => '$key iki kez verilmiş';
  @override
  String todoBlockLine(int n) => 'Bloğun $n. satırı';
  @override
  String todoBlockNoNote(String name) => '$name ile eşleşen not yok';
  @override
  String todoBlockSeveralNotes(String name) =>
      '$name ile birden çok not eşleşiyor';

  // Recurring tasks (#1189): a rule in words, and the Repeat row.
  @override
  String recurDays(int n) => n == 1 ? 'her gün' : '$n günde bir';
  @override
  String recurWeeks(int n) => n == 1 ? 'her hafta' : '$n haftada bir';
  @override
  String recurMonths(int n) => n == 1 ? 'her ay' : '$n ayda bir';
  @override
  String recurYears(int n) => n == 1 ? 'her yıl' : '$n yılda bir';
  @override
  String recurBusinessDays(int n) =>
      n == 1 ? 'her iş günü' : '$n iş gününde bir';
  @override
  String recurOnWeekdays(String rule, String days) => '$rule: $days';
  @override
  String recurNthWeekday(String rule, int nth, int weekday) {
    final i = nth == -1 ? 4 : nth - 1;
    final ord = const ['1.', '2.', '3.', '4.', 'son'][i];
    return '$rule, $ord ${weekdayNames[weekday - 1]}';
  }

  @override
  String recurFromDue(String rule) => '$rule, bitiş tarihinden';
  @override
  String get todoRepeat => 'Tekrarla';
  @override
  String get todoRepeatNever => 'Asla';
  @override
  String get todoRepeatCustom => 'Özel…';
  @override
  String get recurEvery => 'Her';
  @override
  String get recurUnitDays => 'Gün';
  @override
  String get recurUnitWeeks => 'Hafta';
  @override
  String get recurUnitMonths => 'Ay';
  @override
  String get recurUnitYears => 'Yıl';
  @override
  String get recurFromDueDate => 'Bitiş tarihinden';
  @override
  String get recurFromCompletion => 'Tamamlanma tarihinden';

  @override
  String get settingsSectionDictionaries => 'Sözlükler';

  @override
  String get dictionariesIntro =>
      'Anlamlar, bu cihazda saklanan sözlüklerde aranır; her dil için bir '
      'tane. Bir arama asla ağa çıkmaz.';

  @override
  String get dictionariesInstalled => 'Yüklü';

  @override
  String get dictionariesDownload => 'Sözlük indir';

  @override
  String get dictionariesSearchHint => 'Dil ara';

  @override
  String get dictionariesNoneInstalled => 'Henüz yüklü sözlük yok.';

  @override
  String get dictionariesUnavailable => 'İndirilebilecek sözlük henüz yok.';

  @override
  String get dictionariesNoMatch => 'Hiçbir dil aramayla eşleşmiyor.';

  @override
  String get dictionariesAllInstalled => 'Kullanılabilir tüm sözlükler yüklü.';

  @override
  String dictionaryDefinitions(String language) => 'Tanımlar: $language';

  @override
  String dictionaryServes(String languages) => 'Şunlar için: $languages';

  @override
  String dictionaryDeleteTitle(String language) =>
      '$language sözlüğü silinsin mi?';

  @override
  String dictionaryDeleteBody(String size) =>
      '$size yer açar. Yeniden indirebilirsiniz.';

  @override
  String get dictionaryUnpacking => 'Açılıyor…';

  @override
  String dictionaryIndexing(int percent) => 'Dizin oluşturuluyor… %$percent';

  @override
  String dictionaryUnusable(String reason) => 'Kullanılamıyor: $reason';

  @override
  String dictionaryRemoveFailed(String language, String reason) =>
      '$language sözlüğü silinemedi: $reason';

  @override
  String get dictionaryPdfLanguageTitle => "Bir PDF'in dili";

  @override
  String get dictionaryPdfLanguageNote =>
      'Bir PDF hangi dilde olduğunu söylemez; siz anlam panelinde '
      'değiştirene kadar kütüphanenin ilk yazım denetimi dili kullanılır. '
      'Seçim o dosya için saklanır.';

  @override
  String get dictionaryNotice =>
      'Sözlükler kütüphanede değil, uygulamanın veri klasöründe tutulur: '
      'eşitlenmez ve not değildir. Bir sözlüğün dizini silinirse kendi '
      'kendine yeniden oluşur.';

  @override
  String get dictionaryLicense =>
      "Metinler Wiktionary'den, CC BY-SA 4.0 ve GFDL, wiktextract ile "
      'çıkarıldı.';

  @override
  String dictionaryIndexFailed(String reason) =>
      'Dizin oluşturulamadı: $reason';

  // Look up (#1383).
  @override
  String get lookUpAction => 'Anlamı';

  @override
  String get lookUpSelectWord => 'Anlamına bakmak için bir sözcük seçin';

  @override
  String get lookUpCopy => 'Tanımı kopyala';

  @override
  String get lookUpAnnotate => 'Tanımla not al';

  @override
  String get lookUpLanguageTitle => 'Şu dilde ara';

  @override
  String get lookUpBack => 'Önceki aramaya dön';

  @override
  String lookUpFromForm(String form) => '“$form” biçiminden';

  @override
  String lookUpFromFormTags(String form, String tags) =>
      '“$form” biçiminden, $tags';

  @override
  String lookUpFormOf(String tags, String lemma) =>
      '“$lemma” sözcüğünün $tags biçimi';

  @override
  String lookUpFormOfPlain(String lemma) => '“$lemma” sözcüğünün biçimi';

  @override
  String get lookUpForms => 'Biçimler';

  @override
  String lookUpAlsoSpelled(String spelling) => 'Ayrıca “$spelling” yazılır';

  @override
  String get lookUpDefinitionEnglish => 'İngilizce tanım';

  @override
  String get lookUpDidYouMean => 'Bunu mu demek istediniz';

  @override
  String get lookUpNearby => 'Yakın maddeler';

  @override
  String lookUpNoDefinition(String language) => '$language · tanım yok';

  @override
  String lookUpNotFound(String language) =>
      'Sözlük: $language — bunun için madde yok, türetilebileceği bir biçim de '
      'yok.';

  @override
  String lookUpNoPack(String language) => 'Bu cihazda sözlük yok: $language.';

  @override
  String lookUpDownloadPack(String language, String size) =>
      'İndir: $language · $size';

  @override
  String get lookUpOrChangeLanguage => 'veya dili değiştir';

  @override
  String lookUpNoPackOffered(String language) =>
      'Sözlük: $language — henüz indirilebilir değil.';

  @override
  String lookUpUnavailable(String language) =>
      'Sözlük: $language — kullanılamıyor.';

  @override
  String get lookUpOpenSettings => 'Sözlükleri Ayarlar’da aç';

  @override
  Map<String, String> get lookUpGrammar => const {
    'noun': 'isim',
    'name': 'özel isim',
    'verb': 'fiil',
    'adj': 'sıfat',
    'adv': 'zarf',
    'pron': 'zamir',
    'det': 'belirleyici',
    'prep': 'edat',
    'postp': 'art edat',
    'conj': 'bağlaç',
    'intj': 'ünlem',
    'num': 'sayı',
    'article': 'tanımlık',
    'particle': 'parçacık',
    'prefix': 'önek',
    'suffix': 'sonek',
    'phrase': 'öbek',
    'proverb': 'atasözü',
    'abbrev': 'kısaltma',
    'contraction': 'kaynaşmış biçim',
    'masculine': 'eril',
    'feminine': 'dişil',
    'neuter': 'nötr',
    'common': 'ortak cinsiyet',
    'singular': 'tekil',
    'plural': 'çoğul',
    'dual': 'ikil',
    'first-person': 'birinci kişi',
    'second-person': 'ikinci kişi',
    'third-person': 'üçüncü kişi',
    'present': 'şimdiki zaman',
    'past': 'geçmiş zaman',
    'future': 'gelecek zaman',
    'imperfect': 'eksik geçmiş',
    'preterite': 'belirli geçmiş zaman',
    'participle': 'ortaç',
    'infinitive': 'mastar',
    'gerund': 'ulaç',
    'indicative': 'bildirme kipi',
    'subjunctive': 'dilek kipi',
    'conditional': 'koşul kipi',
    'imperative': 'emir kipi',
    'comparative': 'karşılaştırma',
    'superlative': 'üstünlük',
    'diminutive': 'küçültme',
    'nominative': 'yalın hâl',
    'accusative': 'belirtme hâli',
    'genitive': 'tamlayan hâli',
    'dative': 'yönelme hâli',
    'definite': 'belirli',
    'indefinite': 'belirsiz',
    'active': 'etken',
    'passive': 'edilgen',
    'alternative': 'alternatif biçim',
  };

  @override
  String get shortcutReaderSection => 'Kitap ve PDF okuma';

  @override
  String get diagramBuilderTitleFlowchart => 'Yeni akış şeması';
  @override
  String get diagramBuilderTitleSequence => 'Yeni sekans diyagramı';
  @override
  String get diagramBuilderTitlePie => 'Yeni pasta grafiği';
  @override
  String get diagramBuilderTitleMindMap => 'Yeni zihin haritası';
  @override
  String get diagramBuilderEditTitleMindMap => 'Zihin haritasını düzenle';
  @override
  String diagramBuilderSummaryMindMap(int topics) =>
      'Zihin haritası. Konular: $topics.';
  @override
  String get diagramBuilderAddTopicUnder => 'Bunun altına konu ekle';
  @override
  String get diagramBuilderAddTopicBeside => 'Bunun yanına konu ekle';
  @override
  String get diagramBuilderDeleteTopicTitle => 'Bu konu silinsin mi?';
  @override
  String diagramBuilderDeleteTopicBody(int count) =>
      'Silerseniz altındaki konular da silinir: $count.';
  @override
  String get diagramBuilderShapePlain => 'Çerçevesiz';
  @override
  String get diagramBuilderShapeCloud => 'Bulut';
  @override
  String get diagramBuilderShapeBang => 'Patlama';
  @override
  String get diagramBuilderTitleGantt => 'Yeni Gantt şeması';
  @override
  String get diagramBuilderEditTitleGantt => 'Gantt şemasını düzenle';
  @override
  String diagramBuilderSummaryGantt(int tasks) =>
      'Gantt şeması. Görevler: $tasks.';
  @override
  String get diagramBuilderEmptyGantt =>
      'Şemayı görmek için bir görev ekleyin.';
  @override
  String get diagramBuilderAddTask => 'Görev';
  @override
  String get diagramBuilderAddTaskAfter => 'Bunun ardına görev ekle';
  @override
  String get diagramBuilderTaskStarts => 'Başlangıç';
  @override
  String get diagramBuilderTaskEnds => 'Bitiş';
  @override
  String get diagramBuilderTaskPrevious => 'Önceki bitince';
  @override
  String get diagramBuilderTaskOnDate => 'Bir tarihte';
  @override
  String diagramBuilderTaskUntil(String name) =>
      'Şunun başlangıcına kadar: $name';
  @override
  String get diagramBuilderTaskLasts => 'Süre';
  @override
  String get diagramBuilderTaskHours => 'Saat';
  @override
  String get diagramBuilderTaskMinutes => 'Dakika';
  @override
  String diagramBuilderTaskDateInvalid(String format) =>
      '$format biçiminde yazın';
  @override
  String get diagramBuilderTaskProgress => 'İlerleme';
  @override
  String get diagramBuilderTaskPlanned => 'Planlandı';
  @override
  String get diagramBuilderTaskActive => 'Sürüyor';
  @override
  String get diagramBuilderTaskDone => 'Bitti';
  @override
  String get diagramBuilderTaskCritical => 'Kritik';
  @override
  String get diagramBuilderTaskMilestone => 'Dönüm noktası';
  @override
  String get diagramBuilderDaysOff => 'Tatil günleri';
  @override
  String get diagramBuilderDayOff => 'Tarih';
  @override
  String get diagramBuilderAxisFormat => 'Eksendeki tarihler';
  @override
  String get diagramBuilderTitleTimeline => 'Yeni zaman çizelgesi';
  @override
  String get diagramBuilderEditTitleTimeline => 'Zaman çizelgesini düzenle';
  @override
  String diagramBuilderSummaryTimeline(int periods, int events) =>
      'Zaman çizelgesi. Dönemler: $periods. Olaylar: $events.';
  @override
  String get diagramBuilderEmptyTimeline =>
      'Zaman çizelgesini görmek için bir dönem ekleyin.';
  @override
  String get diagramBuilderAddPeriod => 'Dönem';
  @override
  String get diagramBuilderDeletePeriodTitle => 'Bu dönem silinsin mi?';
  @override
  String diagramBuilderDeletePeriodBody(int count) =>
      'Silerseniz olayları da silinir: $count.';
  @override
  String get diagramBuilderTitleState => 'Yeni durum diyagramı';
  @override
  String get diagramBuilderEditTitleState => 'Durum diyagramını düzenle';
  @override
  String diagramBuilderSummaryState(int states, int arrows) =>
      'Durum diyagramı. Durumlar: $states. Oklar: $arrows.';
  @override
  String get diagramBuilderEmptyState =>
      'Diyagramı görmek için bir durum ekleyin.';
  @override
  String diagramBuilderStatesTab(int count) => 'Durumlar $count';
  @override
  String get diagramBuilderAddState => 'Durum';
  @override
  String get diagramBuilderAddStateAfter => 'Bunun ardına durum ekle';
  @override
  String get diagramBuilderAddStateBeside => 'Bunun yanına durum ekle';
  @override
  String get diagramBuilderShapeStart => 'Başlangıç';
  @override
  String get diagramBuilderShapeEnd => 'Son';
  @override
  String get diagramBuilderShapeFork => 'Çatallanma veya birleşme';
  @override
  String get diagramBuilderNoStates => 'Henüz durum yok. Aşağıdan ekleyin.';
  @override
  String get diagramBuilderNoStateArrows =>
      'Henüz ok yok. İki durumu Ok ile birleştirin.';
  @override
  String get diagramBuilderDeleteStateTitle => 'Bu durum silinsin mi?';
  @override
  String diagramBuilderGroupStates(int count) => 'İçindeki durumlar: $count';
  @override
  String get diagramBuilderNoStateGroups =>
      'Henüz grup yok. Grup, başkalarını içeren bir durumdur.';
  @override
  String diagramBuilderNoteOn(String name) => 'Not: $name';
  @override
  String get diagramBuilderClose => 'Kapat';
  @override
  String get diagramBuilderInsert => 'Ekle';
  @override
  String get diagramBuilderDiscardTitle => 'Bu diyagramdan vazgeçilsin mi?';
  @override
  String get diagramBuilderDiscardBody =>
      'Burada yaptıklarınız henüz notta değil.';
  @override
  String get diagramBuilderDiscard => 'Vazgeç';
  @override
  String get diagramBuilderKeepEditing => 'Düzenlemeye devam et';
  @override
  String get diagramBuilderPreviewCaption =>
      'Niman tarafından çizildi, notta görüneceği şekilde';
  @override
  String get diagramBuilderMermaidText => 'Mermaid metni';
  @override
  String get diagramBuilderFit => 'Görünüme sığdır';
  @override
  String diagramBuilderSummaryFlowchart(int steps, int arrows) =>
      'Akış şeması. Adımlar: $steps. Oklar: $arrows.';
  @override
  String diagramBuilderSummarySequence(int participants, int items) =>
      'Sekans diyagramı. Katılımcılar: $participants. Mesajlar ve notlar: '
      '$items.';
  @override
  String diagramBuilderSummaryPie(int slices) =>
      'Pasta grafiği. Dilimler: $slices.';
  @override
  String get diagramBuilderEmptyFlowchart =>
      'Akış şemasını görmek için bir adım ekleyin.';
  @override
  String get diagramBuilderEmptySequence =>
      'Diyagramı görmek için bir katılımcı ekleyin.';
  @override
  String get diagramBuilderEmptyPie =>
      'Grafiği görmek için değeri sıfırdan büyük bir dilim ekleyin.';
  @override
  String get diagramBuilderCannotDraw => 'Bu henüz çizilemiyor.';
  @override
  String get diagramBuilderMore => 'Diğer eylemler';
  @override
  String get diagramBuilderDragHandle => 'Sırayı değiştirmek için sürükleyin';
  @override
  String get diagramBuilderLabel => 'Etiket';
  @override
  String get diagramBuilderText => 'Metin';
  @override
  String get diagramBuilderFrom => 'Nereden';
  @override
  String get diagramBuilderTo => 'Nereye';
  @override
  String get diagramBuilderTitle => 'Başlık';
  @override
  String get diagramBuilderShowValues => 'Değerleri göster';
  @override
  String get diagramBuilderSlices => 'Dilimler';
  @override
  String diagramBuilderTotal(String total) => 'Toplam $total';
  @override
  String get diagramBuilderAddSlice => 'Dilim';
  @override
  String get diagramBuilderValue => 'Değer';
  @override
  String get diagramBuilderValueDown => 'Değeri azalt';
  @override
  String get diagramBuilderValueUp => 'Değeri artır';
  @override
  String get diagramBuilderValueInvalid => 'Sıfırdan büyük bir sayı girin';
  @override
  String get diagramBuilderDirection => 'Yön';
  @override
  String get diagramBuilderDirectionDown => 'Aşağı';
  @override
  String get diagramBuilderDirectionRight => 'Sağa';
  @override
  String get diagramBuilderDirectionUp => 'Yukarı';
  @override
  String get diagramBuilderDirectionLeft => 'Sola';
  @override
  String diagramBuilderStepsTab(int count) => 'Adımlar $count';
  @override
  String diagramBuilderArrowsTab(int count) => 'Oklar $count';
  @override
  String get diagramBuilderAddStep => 'Adım';
  @override
  String get diagramBuilderAddChoice => 'Seçim';
  @override
  String get diagramBuilderAddArrow => 'Ok';
  @override
  String get diagramBuilderShape => 'Şekil';
  @override
  String get diagramBuilderShapeBox => 'Kutu';
  @override
  String get diagramBuilderShapeRounded => 'Yuvarlak kutu';
  @override
  String get diagramBuilderShapePill => 'Hap';
  @override
  String get diagramBuilderShapeChoice => 'Seçim';
  @override
  String get diagramBuilderShapeCircle => 'Daire';
  @override
  String get diagramBuilderNoSteps =>
      'Henüz adım yok. Aşağıdan bir tane ekleyin.';
  @override
  String get diagramBuilderNoArrows =>
      'Henüz ok yok. İki adımı Ok ile birleştirin.';
  @override
  String get diagramBuilderDeleteStepTitle => 'Bu adım silinsin mi?';
  @override
  String diagramBuilderDeleteStepBody(int arrows) =>
      'Silerseniz ona bağlı oklar da silinir: $arrows.';
  @override
  String get diagramBuilderEdit => 'Düzenle';
  @override
  String get diagramBuilderNewArrow => 'Yeni ok';
  @override
  String get diagramBuilderEditArrow => 'Oku düzenle';
  @override
  String get diagramBuilderSwap => "Nereden ile Nereye'yi değiştir";
  @override
  String get diagramBuilderLine => 'Çizgi';
  @override
  String get diagramBuilderLineSolid => 'Düz';
  @override
  String get diagramBuilderLineDotted => 'Noktalı';
  @override
  String get diagramBuilderLineThick => 'Kalın';
  @override
  String get diagramBuilderLineHidden => 'Gizli';
  @override
  String get diagramBuilderEnds => 'Uçlar';
  @override
  String get diagramBuilderEndsArrow => 'Ok';
  @override
  String get diagramBuilderEndsBoth => 'Çift yönlü';
  @override
  String get diagramBuilderEndsNone => 'Yok';
  @override
  String get diagramBuilderEndsCircle => 'Daire';
  @override
  String get diagramBuilderEndsCross => 'Çarpı';
  @override
  String get diagramBuilderArrowAdd => 'Ok ekle';
  @override
  String get diagramBuilderArrowSave => 'Kaydet';
  @override
  String get diagramBuilderAddAfter => 'Bunun ardına adım ekle';
  @override
  String get diagramBuilderAddBeside => 'Bunun yanına adım ekle';

  @override
  String get diagramBuilderDrawingTab => 'Çizim';

  @override
  String get diagramBuilderListTab => 'Liste';

  @override
  String get diagramBuilderDragToConnect => 'Bağlamak için sürükleyin';

  @override
  String get diagramBuilderAddParticipantAfter => 'Bunun ardına katılımcı ekle';
  @override
  String get diagramBuilderShapeDoubleCircle => 'Çift daire';
  @override
  String get diagramBuilderShapeSubroutine => 'Alt işlem';
  @override
  String get diagramBuilderShapeDatabase => 'Veritabanı';
  @override
  String get diagramBuilderShapeHexagon => 'Altıgen';
  @override
  String get diagramBuilderShapeFlag => 'Bayrak';
  @override
  String get diagramBuilderShapeParallelogram => 'Sağa eğik paralelkenar';
  @override
  String get diagramBuilderShapeParallelogramAlt => 'Sola eğik paralelkenar';
  @override
  String get diagramBuilderShapeTrapezoid => 'Yamuk';
  @override
  String get diagramBuilderShapeTrapezoidAlt => 'Ters yamuk';
  @override
  String get diagramBuilderColour => 'Renk';
  @override
  String get diagramBuilderColourNone => 'Yok';
  @override
  String get diagramBuilderColourGrey => 'Gri';
  @override
  String get diagramBuilderColourRed => 'Kırmızı';
  @override
  String get diagramBuilderColourOrange => 'Turuncu';
  @override
  String get diagramBuilderColourYellow => 'Sarı';
  @override
  String get diagramBuilderColourGreen => 'Yeşil';
  @override
  String get diagramBuilderColourTeal => 'Camgöbeği';
  @override
  String get diagramBuilderColourBlue => 'Mavi';
  @override
  String get diagramBuilderColourPurple => 'Mor';
  @override
  String get diagramBuilderColourOther => 'Diğer…';
  @override
  String get diagramBuilderColourCustom => 'Özel';
  @override
  String diagramBuilderColourClass(String name) => 'Sınıf: $name';
  @override
  String diagramBuilderGroupsTab(int count) => 'Gruplar $count';
  @override
  String get diagramBuilderGroup => 'Grup';
  @override
  String get diagramBuilderGroupNone => 'Grup yok';
  @override
  String get diagramBuilderGroupNew => 'Yeni grup';
  @override
  String diagramBuilderGroupSteps(int count) => 'İçindeki adımlar: $count';
  @override
  String get diagramBuilderNoGroups =>
      'Henüz grup yok. Grup, bazı adımların çevresindeki başlıklı bir '
      'çerçevedir.';
  @override
  String get diagramBuilderDirectionAsChart => 'Şemayla aynı';
  @override
  String get diagramBuilderRemoveGroupTitle => 'Bu grup kaldırılsın mı?';
  @override
  String diagramBuilderRemoveGroupBody(int arrows) =>
      'İçindekiler kalır. Gruba bağlı oklar da kaldırılır: $arrows.';
  @override
  String get diagramBuilderEmptyGroupTitle => 'Bazı oklar silinsin mi?';
  @override
  String diagramBuilderEmptyGroupBody(int arrows) =>
      'Bir ok boş bir gruba dokunamaz ya da bir grubu kendi içindekilere '
      'bağlayamaz. Silinecek oklar: $arrows.';
  @override
  String get diagramBuilderKept => 'Yazıldığı gibi korunanlar';
  @override
  String diagramBuilderKeptAfter(String name) => 'Şundan sonra: $name';
  @override
  String get diagramBuilderKeptAtStart => 'Başta';
  @override
  String get diagramBuilderBlock => 'Blok';
  @override
  String get diagramBuilderBlockAlt => 'Alternatifler';
  @override
  String get diagramBuilderBlockOpt => 'İsteğe bağlı';
  @override
  String get diagramBuilderBlockLoop => 'Döngü';
  @override
  String get diagramBuilderBlockPar => 'Paralel';
  @override
  String get diagramBuilderBlockCritical => 'Kritik';
  @override
  String get diagramBuilderBlockBreak => 'Kesinti';
  @override
  String get diagramBuilderBlockRect => 'Renkli arka plan';
  @override
  String get diagramBuilderBlockSection => 'Bölüm';
  @override
  String get diagramBuilderBlockAddSection => 'Bölüm ekle';
  @override
  String diagramBuilderBlockEnd(String block) => 'Blok sonu: $block';
  @override
  String get diagramBuilderBlockWrap => 'Bloğa al';
  @override
  String get diagramBuilderActivationStart => 'Etkin olur';
  @override
  String get diagramBuilderActivationEnd => 'Artık etkin değil';
  @override
  String get diagramBuilderActivity => 'Etkinlik';
  @override
  String get diagramBuilderActivityNone => 'Değişiklik yok';
  @override
  String get diagramBuilderActivityReceiver => 'Alıcı etkin olur';
  @override
  String get diagramBuilderActivitySender => 'Gönderen artık etkin değil';
  @override
  String get diagramBuilderActivityStray =>
      'Burada etkin değildi, bu yüzden diğer Mermaid uygulamaları bu '
      'diyagramı reddeder.';
  @override
  String get diagramBuilderNumbering => 'Mesaj numaraları';
  @override
  String get diagramBuilderNumberingOn => 'Buradan itibaren görünür';
  @override
  String get diagramBuilderNumberingOff => 'Buradan itibaren gizli';
  @override
  String get diagramBuilderNumberingStart => 'İlk numara';
  @override
  String get diagramBuilderNumberingStep => 'Artış';
  @override
  String get diagramBuilderBox => 'Çerçeve';
  @override
  String get diagramBuilderBoxNone => 'Çerçeve yok';
  @override
  String get diagramBuilderBoxNew => 'Yeni çerçeve';
  @override
  String get diagramBuilderParticipants => 'Katılanlar';
  @override
  String get diagramBuilderParticipant => 'Katılımcı';
  @override
  String get diagramBuilderActor => 'Aktör';
  @override
  String get diagramBuilderName => 'Ad';
  @override
  String get diagramBuilderMoveLeft => 'Sola taşı';
  @override
  String get diagramBuilderMoveRight => 'Sağa taşı';
  @override
  String get diagramBuilderRemoveParticipantTitle =>
      'Bu katılımcı kaldırılsın mı?';
  @override
  String diagramBuilderRemoveParticipantBody(int count) =>
      'Kaldırırsanız onu anan mesajlar ve notlar da kaldırılır: $count.';
  @override
  String get diagramBuilderRemove => 'Kaldır';
  @override
  String get diagramBuilderMessages => 'Mesajlar, sırayla';
  @override
  String get diagramBuilderNoMessages => 'Henüz mesaj yok.';
  @override
  String get diagramBuilderAddMessage => 'Mesaj';
  @override
  String get diagramBuilderAddNote => 'Not';
  @override
  String get diagramBuilderReply => 'Yanıt';
  @override
  String get diagramBuilderMessageKind => 'Ok biçimi';
  @override
  String get diagramBuilderMsgRequest => 'İstek';
  @override
  String get diagramBuilderMsgLine => 'Çizgi';
  @override
  String get diagramBuilderMsgDashedLine => 'Kesik çizgi';
  @override
  String get diagramBuilderMsgCross => 'Çarpı';
  @override
  String get diagramBuilderMsgDashedCross => 'Kesikli çarpı';
  @override
  String get diagramBuilderMsgAsync => 'Eşzamansız';
  @override
  String get diagramBuilderMsgDashedAsync => 'Kesikli eşzamansız';
  @override
  String get diagramBuilderNotePlacement => 'Nerede';
  @override
  String get diagramBuilderNoteLeft => 'Solunda';
  @override
  String get diagramBuilderNoteRight => 'Sağında';
  @override
  String get diagramBuilderNoteOver => 'Üzerinde';
  @override
  String get diagramBuilderNoteAcross => 'Şuraya kadar';
  @override
  String get diagramBuilderNoteAcrossNone => 'Yalnızca biri';

  @override
  String get diagramBuilderEditTitleFlowchart => 'Akış şemasını düzenle';
  @override
  String get diagramBuilderEditTitleSequence => 'Sekans diyagramını düzenle';
  @override
  String get diagramBuilderEditTitlePie => 'Pasta grafiğini düzenle';
  @override
  String get diagramBuilderSave => 'Kaydet';
  @override
  String get diagramEdit => 'Diyagramı düzenle';
  @override
  String get diagramEditAsText => 'Metin olarak düzenle';
  @override
  String get diagramSaveImage => 'Görüntü olarak kaydet';
  @override
  String get diagramRefusedTitle => 'Bu diyagram burada düzenlenemez';
  @override
  String diagramRefusedLine(int line, String reason) => 'Satır $line: $reason';
  @override
  String get diagramRefusedTooLarge =>
      'Bu diyagramın satır sayısı burada rahatça düzenlemek için çok fazla. '
      'Metin olarak düzenleyin.';
  @override
  String get diagramRefusedNested =>
      'Bu diyagram, görsel düzenleyicinin ulaşamadığı bir alıntının ya da '
      'listenin içinde. Metin olarak düzenleyin.';
  @override
  String get diagramChangedTitle => 'Diyagram değişti';
  @override
  String get diagramChangedBody =>
      'Nottaki diyagram, açtığınız diyagram değil: bu arada değiştirilmiş. '
      'Kaydederseniz bu değişikliğin üzerine yazılır.';
  @override
  String get diagramChangedAddBelow => 'Aşağıya yeni diyagram olarak ekle';
  @override
  String get diagramIssueComment =>
      'Bir yorum içeriyor (%% ile başlayan bir satır).';
  @override
  String get diagramIssueDirective => 'Bir %%{ }%% yönergesi içeriyor.';
  @override
  String get diagramIssueFrontMatter =>
      'Bir front matter bloğu içeriyor (---).';
  @override
  String get diagramIssueStyling =>
      'Görsel düzenleyicinin, biçimlendirdiği öğeyle eşleştiremediği bir '
      'biçim satırı içeriyor (class veya linkStyle).';
  @override
  String get diagramIssueSubgraph =>
      'Görsel düzenleyicinin koruyamadığı bir subgraph içeriyor: adı zaten '
      'kullanılmış bir subgraph, kendisine ok gelen boş bir subgraph veya '
      'herhangi bir subgraph dışında bir yön.';
  @override
  String get diagramIssueBlock =>
      'Bloğuyla eşleşmeyen bir else, and, option veya end içeriyor.';
  @override
  String get diagramIssueGroup =>
      'Boş olan veya yan yana katılımcılardan fazlasını barındıran bir box '
      'içeriyor.';
  @override
  String get diagramIssueLifeline =>
      'Bir katılımcı akış sırasında oluşturuluyor veya yok ediliyor (create '
      'veya destroy).';
  @override
  String get diagramIssueMetadata =>
      'Görsel düzenleyicinin korumadığı bir erişilebilirlik metni içeriyor.';
  @override
  String get diagramIssueEdge =>
      'Bir ok, görsel düzenleyicinin sunmadığı bir biçimde yazılmış.';
  @override
  String get diagramIssueRepeatedDefinition =>
      'Bir şey iki kez, iki farklı şekilde tanımlanmış.';
  @override
  String get diagramIssueMessageArrow =>
      'Bir mesaj, görsel düzenleyicinin sunmadığı bir ok kullanıyor.';
  @override
  String get diagramIssueNotePlacement =>
      'Bir not, katılımcıların üzerinde görsel düzenleyicinin sunmadığı bir '
      'biçimde duruyor.';
  @override
  String get diagramIssueIdentifier => 'Bir kimlik olduğu gibi korunamıyor.';
  @override
  String get diagramIssueValue => 'Bir dilimin değeri sıfırdan büyük değil.';
  @override
  String get diagramIssueUnknownStatement =>
      'Görsel düzenleyici bu ifadeyi tanımıyor.';
  @override
  String get diagramIssueSyntaxError => 'Mermaid bu satırı okuyamıyor.';
  @override
  String get diagramIssueWrongKind => 'Bu tür diyagram için bir form yok.';
  @override
  String get diagramIssueNotEquivalent =>
      'Görsel düzenleyici bu diyagramı çizildiği gibi tam olarak geri '
      'yazamadı.';
  @override
  String get commandNeedDiagramAtCaret =>
      'İmlecin bir pasta grafiğinde, akış şemasında veya sekans diyagramında '
      'olmasını gerektirir';
  @override
  String get commandNeedReadsAloud =>
      'Yüksek sesle okuyabilen bir cihaz gerekir';

  // Comics (#1420).
  @override
  String comicPageOf(int page, int pages, int percent) =>
      'Sayfa $page/$pages · %$percent';
  @override
  String comicPagesOf(int first, int last, int pages, int percent) =>
      'Sayfalar $first–$last/$pages · %$percent';
  @override
  String get comicLookTitle => 'Çizgi romanların görünümü';
  @override
  String get comicMoreTooltip => 'Bu çizgi roman için daha fazlası';
  @override
  String get comicProgressHint =>
      'Bir sayfaya gitmek için dokunun veya sürükleyin';
  @override
  String get comicAppliesTo => 'Şuna uygulanır';
  @override
  String get comicScopeThis => 'Bu çizgi roman';
  @override
  String get comicScopeLibrary => 'Bu kütüphanedeki tüm çizgi romanlar';
  @override
  String get comicScopeDevice => 'Dışarıdan açılan tüm çizgi romanlar';
  @override
  String comicScopeThisHint(String name) =>
      '$name: bu seçimler yalnızca burada geçerlidir.';
  @override
  String get comicScopeLibraryHint =>
      'Bu kütüphanedeki her çizgi romanın başlangıç noktası.';
  @override
  String get comicScopeDeviceHint =>
      'Bir kütüphane dışından açılan her çizgi romanın bu cihazdaki başlangıç '
      'noktası.';
  @override
  String get comicModeTitle => 'Okuma';
  @override
  String get comicModePages => 'Her seferinde bir sayfa';
  @override
  String get comicModeStream => 'Sürekli akış';
  @override
  String get comicWidthTitle => 'Sayfaların genişliği';
  @override
  String get comicWidthAutomatic => 'Otomatik';
  @override
  String get comicWidthCustom => 'Özel';
  @override
  String get comicWidthWindow => 'Tüm pencere';
  @override
  String get comicWidthHint => 'Daha dar bir ekranda sayfalar ekranı doldurur.';
  @override
  String get comicAxisTitle => 'Sayfalar çevrilir';
  @override
  String get comicAxisHorizontal => 'Yatay';
  @override
  String get comicAxisVertical => 'Dikey';
  @override
  String get comicDirectionTitle => 'Yön';
  @override
  String get comicDirectionLtr => 'Soldan sağa';
  @override
  String get comicDirectionRtl => 'Sağdan sola';
  @override
  String get comicSpreadsTitle => 'Çift sayfa görünümü';
  @override
  String get comicSpreadsNever => 'Hiçbir zaman';
  @override
  String get comicSpreadsWide => 'Geniş ekranda';
  @override
  String get comicSpreadsAlways => 'Her zaman';
  @override
  String get comicCoverAloneTitle => 'Kapak tek başına';
  @override
  String get comicCoverAloneHint =>
      'Çift sayfalar hizalanmıyorsa çiftleri bir sayfa kaydırır.';
  @override
  String get comicRecognisedManga => "ComicInfo'dan manga olarak tanındı";
  @override
  String get comicRecognisedWebtoon => 'Webtoon olarak tanındı';
  @override
  String get comicRecognisedStrips => 'Sayfaları uzun şeritlerdir';
  @override
  String get comicUseLibraryLook => 'Kütüphanenin görünümünü kullan';
  @override
  String get comicUseDeviceLook =>
      'Dışarıdan açılan çizgi romanların görünümünü kullan';
  @override
  String get comicLookSubtitle => 'Sayfalar veya akış, yön, tema';
  @override
  String comicPageLabel(int page) => 'Sayfa $page';
  @override
  String get comicCopyAreaLink => 'Bu alanın bağlantısını kopyala';
  @override
  String get annotationPictureHint =>
      'Resim nota girer, ekler klasörüne kaydedilir ve '
      'buraya dönen bağlantıyla birlikte gelir.';
  @override
  String get annotationPictureFailed =>
      'Bu açıklama için resim oluşturulamadı.';

  // Shelf and catalogs (#1523).
  @override
  String get shelfCatalogs => 'Kataloglar';
  @override
  String get shelfYourLibrary => 'kitaplığınız';
  @override
  String get featureOffCatalogs =>
      'Kapalı: yalnızca kitaplığın kendi kitapları';
  @override
  String get shelfAddCatalog => 'Katalog ekle';
  @override
  String get shelfNoCatalogs =>
      'Henüz katalog yok. Kitaplarına göz atmak için bir tane ekleyin.';
  @override
  String get catalogEdit => 'Düzenle';
  @override
  String get catalogEditTitle => 'Kataloğu düzenle';
  @override
  String get catalogRemove => 'Kaldır';
  @override
  String catalogRemoveTitle(String name) => '“$name” kaldırılsın mı?';
  @override
  String get catalogRemoveBody =>
      'Katalog tüm cihazlarda kitaplıktan, parolası da bu cihazdan '
      'kaldırılır. Önceden indirilen kitaplar kalır.';
  @override
  String get catalogAddressLabel => 'Katalog adresi';
  @override
  String get catalogName => 'Ad';
  @override
  String get catalogPasswordNote =>
      'Parola bu cihazda, sistemin güvenli depolamasında kalır. Kataloğun '
      'adı, adresi ve kullanıcısı kitaplıkla birlikte gider: diğer cihazlar '
      'yalnızca parolayı sorar.';
  @override
  String get catalogTry => 'Dene';
  @override
  String get catalogAdd => 'Ekle';
  @override
  String get catalogPlainWarning =>
      'Adres http://: parola ve kitaplar şifrelenmeden iletilir. Ev ağında ya '
      'da VPN üzerinden bu sorun değildir.';
  @override
  String catalogFound(String title) => 'OPDS kataloğu “$title”.';
  @override
  String catalogFoundAccount(String title) =>
      'OPDS kataloğu “$title”. Kullanıcı ve parola istiyor.';
  @override
  String get catalogNeedsCredentials => 'Katalog kullanıcı ve parola istiyor.';
  @override
  String get catalogCredentialsRefused =>
      'Katalog bu kullanıcıyı ve parolayı kabul etmedi.';
  @override
  String get catalogNotOpds =>
      'Bu adres yanıt veriyor, ancak bir OPDS kataloğuyla değil.';
  @override
  String get catalogNotFound => 'Bu adreste hiçbir şey yok.';
  @override
  String get catalogUnreachable => 'Kataloğa ulaşılamadı.';
  @override
  String get catalogAddressEmpty => 'Kataloğun adresini yazın.';
  @override
  String get catalogAddressScheme =>
      'Adres http:// veya https:// ile başlamalıdır.';
  @override
  String get catalogAddressCredentials =>
      'Kullanıcıyı ve parolayı adrese yazmayın: bunların kendi alanları var.';
  @override
  String get catalogAddressInvalid => 'Bu bir web adresi değil.';
  @override
  String catalogPasswordTitle(String name) => '“$name” parolası';
  @override
  String catalogPasswordPrompt(String user) =>
      'Bu cihazda henüz $user için parola yok. Burada, sistemin güvenli '
      'depolamasında kalacak.';
  @override
  String get catalogEnterPassword => 'Parolayı gir';
  @override
  String get catalogBack => 'Geri';
  @override
  String get catalogSearchHint => 'Katalogda ara';
  @override
  String get catalogEmpty => 'Burada hiçbir şey yok.';
  @override
  String get catalogMoreFailed => 'Sonraki sayfa yüklenemedi.';
  @override
  String get catalogStateDrm => 'DRM korumalı: Niman bunu açamaz';
  @override
  String get catalogStateNoFormat => "Niman'ın açabileceği bir biçim yok";
  @override
  String catalogDownloading(String percent) => 'İndiriliyor %$percent';
  @override
  String get catalogDownloadingUnknown => 'İndiriliyor…';
  @override
  String get catalogFormats => 'Biçim';
  @override
  String get catalogFormatNoOpen => "Niman'da açılmaz";
  @override
  String catalogFromCatalog(String name) => '$name kataloğundan';
  @override
  String get catalogDownloadIntoLibrary => 'Kitaplığa indir';
  @override
  String get tabShelf => 'Kitaplar';
  @override
  String get shelfInLibrary => 'Kitaplıkta';
  @override
  String shelfFromCatalog(String name) => '$name kataloğundan';
  @override
  String get shelfFromACatalog => 'bir kataloğdan';
  @override
  String get shelfReading => 'Okunuyor';
  @override
  String get shelfAll => 'Tümü';
  @override
  String get shelfFound => 'Bulunanlar';
  @override
  String get shelfUnread => 'Okunmamış';
  @override
  String get shelfRead => 'Okunmuş';
  @override
  String get shelfComics => 'Çizgi romanlar';
  @override
  String get shelfKind => 'Biçim';
  @override
  String get shelfState => 'Okuma durumu';
  @override
  String get shelfRating => 'Puan';
  @override
  String get shelfRatingAny => 'Herhangi bir puan';
  @override
  String get shelfRated => 'Puanlı';
  @override
  String get shelfUnrated => 'Puansız';
  @override
  String shelfStarsAtLeast(int stars) => '$stars yıldız veya daha fazlası';
  @override
  String shelfStars(int stars) => '5 yıldız üzerinden $stars';

  @override
  String shelfChapters(int count) => '$count böl.';
  @override
  String get shelfWithReview => 'İncelemeli';
  @override
  String get shelfWithHighlights => 'Vurgulu';
  @override
  String get shelfOrigin => 'Kaynak';
  @override
  String get shelfOriginAny => 'Herhangi bir kaynak';
  @override
  String get shelfInFolderOnly => 'Yalnızca klasörde';
  @override
  String get shelfAuthor => 'Yazar';
  @override
  String get shelfAuthorAny => 'Herhangi bir yazar';
  @override
  String get shelfSeries => 'Seri';
  @override
  String get shelfSeriesAny => 'Herhangi bir seri';
  @override
  String get shelfFindName => 'Bir ad bul';
  @override
  String get shelfYourRating => 'Puanınız';
  @override
  String get shelfRatingHint =>
      'Puanı kaldırmak için seçili yıldıza yeniden dokunun';
  @override
  String get shelfReview => 'İnceleme';
  @override
  String get shelfReviewHint => 'Nasıl buldunuz?';
  @override
  String get shelfReviewWhere => 'Kitabın açıklama notunun başında tutulur';
  @override
  String shelfReadOn(String date) => 'Okunma tarihi: $date';
  @override
  String get shelfMarkRead => 'Okundu olarak işaretle';
  @override
  String get shelfMarkUnread => 'Okunmadı olarak işaretle';
  @override
  String get shelfReadAgain => 'Baştan yeniden oku';
  @override
  String get shelfBookDetails => 'Kitap hakkında';
  @override
  String get shelfVerdictFailed => 'Kitabın notu yazılamadı';
  @override
  String get shelfSaveCopy => 'Bir kopyasını kaydet…';
  @override
  String shelfBatchFailed(int failed, int total) =>
      '$total kitaptan $failed tanesi için başarısız oldu';
  @override
  String get shelfTrashOff =>
      'Çöp kutusu kapalı: buradan silinen bir kitap geri getirilemez';
  @override
  String get shelfOpenPlace => 'Yeri aç';
  @override
  String get shelfSearch => 'Kitaplarda ara';
  @override
  String get shelfSearchHint => 'Başlık veya yazar';
  @override
  String get shelfSort => 'Sıralama ölçütü';
  @override
  String get shelfSortLastRead => 'Son okunan';
  @override
  String get shelfSortUnread => 'Önce okunmamışlar';
  @override
  String get shelfSortTitle => 'Başlık';
  @override
  String get shelfSortAdded => 'Eklenme tarihi';
  @override
  String get shelfSortChapters => 'Bölümler';
  @override
  String get shelfFilters => 'Filtreler';
  @override
  String get shelfClearFilters => 'Filtreleri temizle';
  @override
  String get shelfNoBooks =>
      'Henüz kitap yok. Kitaplıktaki EPUB, PDF ve çizgi romanlar burada '
      'görünür.';
  @override
  String get shelfNoMatch => 'Hiçbir kitap bu filtrelerle eşleşmiyor.';
  @override
  String get shelfLoadFailed => 'Kitaplar okunamadı.';
  @override
  String get catalogStorageFull => 'Cihazda yer kalmadı.';
  @override
  String get catalogStorageFailed => 'Kitaplığın klasörüne yazılamıyor.';
  @override
  String get catalogDownloadNotBook => 'Katalog bir kitap göndermedi.';
  @override
  String catalogDownloadFailed(String title, String reason) =>
      '“$title” indirilemedi. $reason';
  @override
  String get booksFolderDefault => 'Kitaplar';
  @override
  String get unknownAuthorFolder => 'Bilinmeyen yazar';
  @override
  String get catalogDownloadFolderTitle => 'İndirme klasörü';
  @override
  String get catalogDownloadFolderHint =>
      'Kitaplar buraya gelir, her yazar için bir klasör.';
  @override
  String get catalogReadOnline => 'Çevrimiçi oku';
  @override
  String get catalogPageNotPicture => 'Katalog bir resim göndermedi.';
  @override
  String get catalogPagesNotListed =>
      'Katalog bu çizgi romanın sayfa listesini göndermedi.';
  @override
  String get catalogPublicTitle => 'Herkese açık kataloglar';
  @override
  String get catalogPublicAdded => 'Eklendi';
  @override
  String get catalogPublicGutenberg =>
      'Kamu malı ücretsiz kitaplar, birçok dilde';
  @override
  String get catalogPublicTextos => 'İspanyolca ücretsiz edebiyat klasikleri';
  @override
  String get catalogPublicWolneLektury =>
      'Ücretsiz Polonya edebiyatı ve okul okumaları';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertFormat => 'Biçim';
  @override
  String get convertHow => 'Nasıl';
  @override
  String get convertWhere => 'Nereye';
  @override
  String get convertHowBooks => 'Nasıl, kitaplar için';
  @override
  String get convertHowFile => 'Her not için bir dosya';
  @override
  String get convertHowFileDetail => 'Alt klasörler olduğu gibi kalır';
  @override
  String get convertHowBook => 'Tek kitap';
  @override
  String get convertHowBookDetail => 'Her not bir bölüm olur';
  @override
  String get convertHowZip => 'Hepsi tek zip dosyasında';
  @override
  String get convertHowZipDetail => 'Gönderilecek tek dosya';
  @override
  String get convertHowOnePdf => 'Tek PDF';
  @override
  String get convertHowOnePdfDetail =>
      'Her not yeni bir sayfada, önce içindekiler';
  @override
  String get convertReasonPdfTooLarge =>
      'Notlar tek bir PDF için çok büyük. Zip yapın.';
  @override
  String get convertPerChapterBooks => 'Her kitap için bir klasör';
  @override
  String get convertWhereOutsideFiles => 'Seçtiğiniz yerde yeni bir klasöre';
  @override
  String get convertWhereOutsideMixed =>
      'Yalnızca notların dosyaları; kitaplar ve sayfalar kütüphanede not olur';
  @override
  String convertWhereLibraryAt(String folder) =>
      '$folder içinde · değiştirmek için dokunun';
  @override
  String get convertWhereBeside => 'Orijinallerin yanına';
  @override
  String get convertWhereBesideDetail => 'Her sonuç kendi dosyasının yanında';
  @override
  String convertLeftOut(String names) =>
      'Dönüştürülecek bir şey yok, atlananlar: $names';
  @override
  String convertKindNotes(int n) => 'Notlar: $n';
  @override
  String convertKindBooks(int n) => 'Kitaplar: $n';
  @override
  String convertKindPages(int n) => 'Web sayfaları: $n';
  @override
  String get convertOriginalsStay => 'Orijinaller olduğu yerde kalır.';
  @override
  String get convertCounting => 'Notlar sayılıyor…';
  @override
  String get convertNoNotes => 'Burada dönüştürülecek not yok.';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertReasonUnreadable => 'Dosya okunamadı.';
  @override
  String get convertReasonPrint => 'Sayfa yazdırılamadı.';
  @override
  String get convertReasonOther => 'Bu dosyada bir şeyler ters gitti.';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertStop => 'Durdur';
  @override
  String get convertStopping => 'Durduruluyor…';
  @override
  String get convertPaused => 'Uygulama arka planda olduğu için duraklatıldı';
  @override
  String get convertPreparing => 'Hazırlanıyor…';
  @override
  String get convertBusy => 'Başka bir dönüştürme zaten çalışıyor.';
  @override
  String get convertReportDone => 'Dönüştürme tamamlandı';
  @override
  String get convertReportProblems => 'Bazı dosyalar dönüştürülemedi';
  @override
  String get convertReportStopped => 'Dönüştürme durduruldu';
  @override
  String get convertReportNone => 'Hiçbir şey dönüştürülmedi';
  @override
  String convertReportConverted(int n) => 'Dönüştürülen: $n';
  @override
  String convertReportIn(String place) => '$place konumunda';
  @override
  String convertReportFailed(int n) => 'Dönüştürülemeyen: $n';
  @override
  String convertReportNotReached(int n) => 'İşlenmeyen: $n';
  @override
  String get convertReportDiskFull =>
      'Disk dolu, bu yüzden kalanı dönüştürülmedi.';
  @override
  String get convertReportNoEngine =>
      'PDF yazıcısı kayboldu, bu yüzden kalanı dönüştürülmedi.';
  @override
  String get convertClose => 'Kapat';
  @override
  String get convertNeedsLibrary =>
      'Dosyaları dönüştürmek için bir kütüphane açın.';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String convertFailed(Object error) => 'Dönüştürme başarısız: $error';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertCommand => 'Dönüştür…';
  @override
  String get convertLibraryCommand => 'Kitaplığı dönüştür…';
  @override
  String get convertBookCommand => 'Bir kitabı dönüştür…';
  @override
  String get convertPageCommand => 'Bir web sayfasını dönüştür…';

  // The attachment manager (#1580).
  @override
  String get attachmentsTitle => 'Ekler';
  @override
  String get attachmentsManage => 'Ekleri yönet';
  @override
  String get attachmentsManageSubtitle =>
      'Kütüphanedeki tüm dosyalar, boyutları ve onları kullanan notlarla '
      'birlikte';
  @override
  String attachmentsSummary(int count, String size) => '$count dosya, $size';
  @override
  String get attachmentsNone => 'Henüz ek yok';
  @override
  String get attachmentsImages => 'Resimler';
  @override
  String get attachmentsAudio => 'Ses';
  @override
  String get attachmentsDocuments => 'Belgeler';
  @override
  String get attachmentsOther => 'Diğer';
  @override
  String get attachmentsUnused => 'Kullanılmayan';
  @override
  String get attachmentsDuplicates => 'Yinelenen';
  @override
  String attachmentUsedIn(int notes) => '$notes notta kullanılıyor';
  @override
  String attachmentNotes(int notes) => '$notes not';
  @override
  String get attachmentNotUsed => 'Kullanılmıyor';
  @override
  String attachmentsUnusedSummary(int count, String size) =>
      '$count kullanılmayan dosya, $size';
  @override
  String get attachmentsUnusedNone => 'Tüm dosyalar kullanılıyor';
  @override
  String get attachmentsUnusedWait =>
      'Kütüphane hâlâ okunuyor. Kullanılmayan dosyalar okuma bitince '
      'listelenir.';
  @override
  String get attachmentsUnusedBooks =>
      'Kitaplar, PDF’ler ve çizgi romanlar burada hiç gösterilmez.';
  @override
  String get attachmentNoUse => 'Kullanım bulunamadı';
  @override
  String get attachmentsCheckFirst => 'Önce kontrol edin';
  @override
  String get attachmentsCheckFirstHint =>
      'Buraya giden bir bağlantı yok, ama bir notun metninde bu ad geçiyor.';
  @override
  String attachmentNamedIn(String note) => 'Adının geçtiği not: $note';
  @override
  String get attachmentNamedInTrash => 'Adı çöp kutusundaki bir notta geçiyor';
  @override
  String attachmentsTrashed(int count) => 'Çöp kutusuna taşındı: $count';
  @override
  String attachmentsDeleteTitle(int count, String size) =>
      '$count dosya kalıcı olarak silinsin mi ($size)?';
  @override
  String get attachmentsDeleteBody =>
      'Bu kütüphanede çöp kutusu kapalı, bu yüzden dosyalar geri '
      'getirilemez. Notların eski sürümlerine bakılmaz: birinde hâlâ adları '
      'geçiyor olabilir.';
  @override
  String attachmentsKept(int count) => 'Kullanıldığı için tutuldu: $count';
  @override
  String get attachmentsNotSaved =>
      'Açık bir not kaydedilemedi, bu yüzden hiçbir şey taşınmadı.';
  @override
  String attachmentsDuplicatesSummary(int groups, String size) =>
      '$groups grup, $size kazanılabilir';
  @override
  String get attachmentsDuplicatesHint =>
      'Aynı boyuttaki dosyalar okunup karşılaştırılır.';
  @override
  String get attachmentsDuplicatesFind => 'Yinelenenleri bul';
  @override
  String attachmentsDuplicatesReading(int done, int total) =>
      'Dosyalar okunuyor: $done / $total';
  @override
  String get attachmentsDuplicatesNone => 'Yinelenen dosya yok';
  @override
  String attachmentIdentical(int count, String size) =>
      '$count aynı dosya, her biri $size';
  @override
  String get attachmentKeepOne => 'Birini tut';
  @override
  String get attachmentsKeepOneHint =>
      'Diğer kopyaları kullanan notlar tuttuğunuz dosyaya yönlendirilir, '
      'kopyalar çöp kutusuna gider.';
  @override
  String get attachmentsStayTitle => 'Bazı kopyalar kalıyor';
  @override
  String get attachmentUsedElsewhere => 'Notların dışında kullanılıyor';
  @override
  String get attachmentNameUnsure => 'Adı aranamıyor';
  @override
  String get attachmentsUnusedUnread =>
      'Tüm dosyalar okunamadı, bu yüzden hangilerinin kullanılmadığı '
      'söylenemez. Hiçbir şey taşınmadı.';
  @override
  String attachmentFrees(String size) => '$size yer açar';
  @override
  String get attachmentStayLink => 'Dosyaya giden bir bağlantı değiştirilemedi';
  @override
  String get attachmentStayNamed => 'Adı hâlâ bir metinde geçiyor';
  @override
  String get attachmentStayChanged => 'Artık aynı dosya değil';
  @override
  String get attachmentStayFile => 'Dosya taşınamadı';
  @override
  String attachmentsUndoLeft(int count) => 'Geri getirilemedi: $count';
  @override
  String attachmentsUnread(int count) => 'Okunamadı: $count';

  @override
  String get renameRulesTitle => 'Kurallarla yeniden adlandır';

  @override
  String get renameRulesHint => 'Kurallar yukarıdan aşağıya uygulanır.';

  @override
  String get renameRulesRecipe => 'Tarif';

  @override
  String get renameRulesRecipeDateFirst => 'Tarih başta';

  @override
  String get renameRulesRecipeNumbered => 'Sırayla numaralı';

  @override
  String get renameRulesRecipeAuthorFirst => 'Yazar başta';

  @override
  String get renameRulesRecipeNone => 'Kural yok';

  @override
  String get renameRulesRecipeSave => 'Tarif olarak kaydet';

  @override
  String get renameRulesRecipeDelete => 'Tarifi sil';

  @override
  String get renameRulesRuleClean => 'Temizle';

  @override
  String get renameRulesRuleDate => 'Tarih';

  @override
  String get renameRulesRuleCase => 'Büyük harfler';

  @override
  String get renameRulesRuleNumber => 'Numaralandırma';

  @override
  String get renameRulesCleanUnderscores => 'Alt çizgiler boşluğa';

  @override
  String get renameRulesCleanSpaces => 'Fazla boşluklar';

  @override
  String get renameRulesCleanCopies => 'Kopyaların “(1)” eki';

  @override
  String get renameRulesCleanAccents => 'Aksanlar';

  @override
  String get renameRulesDateFormat => 'Şöyle yaz';

  @override
  String get renameRulesDateNone => 'Çıkar';

  @override
  String get renameRulesPlace => 'Nerede';

  @override
  String get renameRulesPlaceStart => 'Başta';

  @override
  String get renameRulesPlaceEnd => 'Sonda';

  @override
  String get renameRulesPlaceStay => 'Olduğu yerde';

  @override
  String get renameRulesCaseSentence => 'İlk harf büyük';

  @override
  String get renameRulesCaseTitle => 'Her Sözcük Büyük';

  @override
  String get renameRulesCaseLower => 'tümü küçük harf';

  @override
  String get renameRulesCaseUpper => 'TÜMÜ BÜYÜK HARF';

  @override
  String get renameRulesFindBroken => 'İfade tamamlanmadı: kural bekliyor.';

  @override
  String get renameRulesTooSlow => 'İfade çok uzun sürüyor: değiştirin.';

  @override
  String get renameRulesNumberFrom => 'Başlangıç';

  @override
  String get renameRulesNumberDigits => 'Basamaklar';

  @override
  String get renameRulesTwins => 'İki dosyanın adı aynı olacaksa';

  @override
  String get renameRulesTwinsNumber => '2, 3… ekle';

  @override
  String get renameRulesTwinsLeave => 'Eski adı koru';

  @override
  String get renameRulesTwinNumbered => 'Ad kullanılıyor: numaralandı';

  @override
  String get renameRulesTwinLeft => 'Ad kullanılıyor: olduğu gibi';

  @override
  String renameRulesLinksFollow(int count) => 'İzleyecek bağlantılar: $count';

  @override
  String get renameRulesNothing => 'Hiçbir ad değişmiyor';

  @override
  String renameRulesDone(int count) => 'Yeniden adlandırılan: $count';

  @override
  String get renameRulesUndoAll => 'Tümünü geri al';

  @override
  String get renameRulesUndone => 'Adlar yeniden eskisi gibi.';

  @override
  String get renameRulesRules => 'Kurallar';

  @override
  String get renameRulesExample => 'Bir örnekten';

  @override
  String get renameRulesExampleHint =>
      'Bir adı istediğiniz gibi yazın: Niman onu veren kuralları bulur.';

  @override
  String get renameRulesExampleAnother => 'Bir örnek daha';

  @override
  String get renameRulesExampleFound => 'Bulunan kurallar';

  @override
  String get renameRulesExampleNone =>
      'Bu adı veren bir kural yok: yalnızca bu dosya için geçerli.';

  @override
  String get renameRulesExampleEdit => 'Kuralları düzenle';

  @override
  String get renameRulesEmpty =>
      'Kural yok: bir tarif seçin ya da kural ekleyin.';

  // The sync server and the encryption on the device.
  @override
  String get srvBackend => 'Niman sunucusu';
  @override
  String get srvPreview =>
      'Niman sunucusu yeni: çalışıyor, ancak hâlâ deneniyor. Dosyalarınız her '
      'zamanki gibi her cihazda kalır; bir yedeğini bulundurun.';
  @override
  String get srvAddress => 'Adres veya bağlantı';
  @override
  String get srvAddressAbout =>
      'Kendi sunucunuzun adresi ya da size verilen bir bağlantı: bir davet '
      'veya başka bir cihazınızda oluşturulmuş bir bağlantı.';
  @override
  String get srvContinue => 'Devam';
  @override
  String get srvSetupAbout =>
      'Bu sunucu yeni. Başlarken bir kurulum kodu gösterdi: kodu giren, '
      'sunucunun sahibi olur.';
  @override
  String get srvSetupCode => 'Kurulum kodu';
  @override
  String get srvYourName => 'Başkalarının gördüğü adınız';
  @override
  String get srvRecoverAbout =>
      'Bu sunucu zaten kullanılıyor. Bu cihazla girmek için başka bir '
      'cihazınızda bağlantı oluşturun (Eşitleme, “Cihazlarınız”, “Cihaz '
      'ekle”) veya kurtarma kodunuzu buraya girin.';
  @override
  String srvInvited(String from, String title) =>
      '$from sizinle “$title” öğesini paylaşıyor';
  @override
  String get srvJoinMerges =>
      'Bu kütüphanedekiler ile sunucudakiler birleşir. Hiçbir şey silinmez: '
      'bir dosya farklıysa siz seçersiniz.';
  @override
  String get srvChooseLibrary => 'Hangi kütüphane';
  @override
  String get srvNewLibrary => 'Bu kütüphane, sunucuda yeni';
  @override
  String srvCopiedLibrary(String path) =>
      'Kütüphanenin önceki hâlinin kopyası: $path';
  @override
  String get srvRecoveryTitle => 'Kurtarma kodu';
  @override
  String get srvRecoveryBody =>
      'Notlarınız şifreli ve sunucu onları açamaz. Tüm cihazlarınızı '
      'kaybederseniz geri dönmenin tek yolu bu koddur. Kâğıda yazın; koda '
      'sahip olan her şeyi okuyabilir.';
  @override
  String get srvRecoveryKept => 'Kodu yazdım';
  @override
  String get srvRecoveryAbout =>
      'Tüm cihazlarınızı kaybederseniz geri dönmenin tek yolu';
  @override
  String get srvRecoveryMissing =>
      'Henüz yazılmadı: o olmadan cihazlarınızı kaybetmek, sunucudakileri de '
      'kaybetmek demektir';
  @override
  String get srvLinkQr => 'QR kodu olarak bağlantı';
  @override
  String get srvRoleOwner => 'Sahip';
  @override
  String get srvRoleOwnerAbout =>
      'Okur, yazar ve başka kimlerin katılacağına karar verir';
  @override
  String get srvRoleEditor => 'Yazabilir';
  @override
  String get srvRoleEditorAbout => 'Her şeyi okur ve değiştirir';
  @override
  String get srvRoleReader => 'Okuyabilir';
  @override
  String get srvRoleReaderAbout => 'Okur, hiçbir şeyi değiştiremez';
  @override
  String get srvPeople => 'Kişiler';
  @override
  String srvYou(String name) => '$name (siz)';
  @override
  String get srvThroughLibrary => 'kütüphaneden';
  @override
  String get srvInvite => 'Birini davet et';
  @override
  String get srvInviteAbout => 'Bir kişi için bağlantı, üç gün geçerli';
  @override
  String get srvInviteRole => 'Ne yapabilsin?';
  @override
  String srvInviteTitle(String title) => '“$title” için davet';
  @override
  String get srvInviteBody =>
      'Bu bağlantıyı tek bir kişiye gönderin: üç gün içinde bir kez çalışır. '
      'Niman’da Eşitleme, Niman sunucusu altına yapıştırılır.';
  @override
  String get srvChangeRole => 'Yapabileceklerini değiştir';
  @override
  String srvRemovePersonTitle(String name) => '$name kaldırılsın mı?';
  @override
  String get srvRemovePersonBody =>
      'Bundan sonra yeni bir şey almaz. Cihazlarında zaten olanlar orada '
      'kalır.';
  @override
  String get srvLeave => 'Bu kütüphaneden ayrıl';
  @override
  String get srvLeaveAbout =>
      'Artık bu cihazla eşitlenmez. Buradaki dosyalarınız kalır.';
  @override
  String get srvDevices => 'Cihazlarınız';
  @override
  String get srvDevicesAbout => 'Yenisini ekleyin veya kaybettiğinizi kaldırın';
  @override
  String get srvThisDevice => 'Bu cihaz';
  @override
  String get srvUnnamedDevice => 'Adsız cihaz';
  @override
  String srvSeen(String when) => 'Son görülme: $when';
  @override
  String get srvAddDevice => 'Cihaz ekle';
  @override
  String get srvAddDeviceAbout =>
      'Başka bir cihazınız için bağlantı, yarım saat geçerli';
  @override
  String get srvAddDeviceBody =>
      'Diğer cihazda Niman’ı açın, Eşitleme, Niman sunucusu altına bu '
      'bağlantıyı yapıştırın veya kamerayı ona doğrultun. Sunucudaki her '
      'şeyinize erişim verir: kimseye göndermeyin.';
  @override
  String get srvRemoveDevice => 'Bu cihazı kaldır';
  @override
  String get srvRemoveDeviceBody =>
      'Artık eşitlenemez ve anahtarlarınız değişir. Yeni bir kurtarma kodu '
      'alırsınız: eskisi geçersiz olur.';
  @override
  String get srvConnected => 'Bağlı';
  @override
  String get srvNotConnected => 'Bağlı değil';
  @override
  String get srvSharedFolder => 'Paylaşılan klasör';
  @override
  String get srvSharedNote => 'Paylaşılan not';
  @override
  String get srvShareAction => 'Paylaş…';
  @override
  String get srvShare => 'Paylaş';
  @override
  String srvShareTitle(String name) => '“$name” paylaşılsın mı?';
  @override
  String get srvShareFolderBody =>
      'İçindeki her şeyle birlikte kütüphanenizde olduğu yerde kalır. Sonra '
      'kişileri davet edersiniz; her birini okumak veya yazmak için.';
  @override
  String get srvShareNoteBody =>
      'Kütüphanenizde olduğu yerde kalır, gösterdiği resimler de onunla '
      'gider. Sonra kişileri davet edersiniz; her birini okumak veya yazmak '
      'için.';
  @override
  String get srvUnshare => 'Paylaşmayı bırak';
  @override
  String get srvUnshareAbout =>
      'Diğer herkes erişimini kaybeder; cihazlarında zaten olanlar orada '
      'kalır. Kütüphanenizde hiçbir şey değişmez.';
  @override
  String get srvPage => 'Sunucunun sayfası';
  @override
  String get srvPageAbout =>
      'Sunucunun durumu, istatistikleri ve ayarları, tarayıcıda';
  @override
  String get srvLiveTitle => 'Birlikte canlı yaz';
  @override
  String get srvLiveAbout =>
      'Bir not iki yerde açıkken herkes diğerinin harflerini ve imlecini görür';
  @override
  String srvLiveWith(String names) => 'Şu anda burada: $names';
  @override
  String get srvReadOnly => 'Bu notu okuyabilirsiniz, değiştiremezsiniz';
  @override
  String get srvPlainTitle => 'Sunucuda okunabilir kopya';
  @override
  String get srvPlainAbout =>
      'Sunucu dosyaları açmak ve yedeklemek için bir klasöre de yazar. '
      'Sunucuyu işleten kişi onları okuyabilir.';
  @override
  String get srvPlainOff =>
      'Klasör sunucudan silinir ve kütüphane yeni bir anahtar alır.';
  @override
  String get srvVersions => 'Sunucuda';
  @override
  String get srvVersionsAbout => 'Tüm cihazlardan sürümler';
  @override
  String get srvDeleted => 'Sunucuda silinenler';
  @override
  String get srvDeletedAbout =>
      'Herhangi bir cihazdan silinen, geri alınabilecek dosyalar';
  @override
  String srvRestored(String path) => 'Geri yüklendi: $path';
  @override
  String get srvEraseBody =>
      'Dosya ve tüm sürümleri sunucudan silinir ve kimse onları geri alamaz.';
  @override
  String get srvNothing => 'Burada bir şey yok';
  @override
  String get srvErrorOffline => 'Sunucu yanıt vermiyor.';
  @override
  String get srvErrorNoAccount =>
      'Sunucu bu cihazı tanımıyor veya artık tanımıyor.';
  @override
  String get srvErrorLinkGone =>
      'Bu bağlantı zaten kullanılmış veya çok eski. Yenisini isteyin.';
  @override
  String get srvErrorWrongCode =>
      'Bu kod geçerli değil veya artık geçerli değil.';
  @override
  String get srvErrorWrongRecovery => 'Bu, bu sunucunun kurtarma kodu değil.';
  @override
  String get srvErrorAlreadySetUp => 'Bu sunucunun zaten bir sahibi var.';
  @override
  String get srvErrorAlreadyIn => 'Zaten içeridesiniz.';
  @override
  String get srvErrorLastOwner =>
      'En az bir sahip olmalı. Önce başka birini sahip yapın.';
  @override
  String get srvErrorCreating =>
      'Bu sunucuya yalnızca sahibi kütüphane ekleyebilir. Davet isteyin.';
  @override
  String get srvErrorFull => 'Kütüphanenin sunucuda yeri kalmadı.';
  @override
  String get srvErrorSharedAlready =>
      'İçindeki bir şey zaten paylaşılıyor. Önce onu paylaşmayı bırakın.';
  @override
  String get srvErrorRights => 'Bunu burada yapamazsınız.';
  @override
  String get srvErrorVersion =>
      'Uygulama ile sunucunun sürümleri birbirinden çok uzak. Eski olanı '
      'güncelleyin.';
  @override
  String get srvErrorNotAServer => 'Bu adreste Niman sunucusu yok.';
  @override
  String srvErrorOther(String why) => 'Olmadı: $why';
  @override
  String get sealTitle => 'Bu cihazda şifreleme';
  @override
  String get sealAbout =>
      'Bu kütüphanenin dosyaları bu cihazda şifrelidir ve onları yalnızca '
      'Niman, bir parolayla açar.';
  @override
  String get sealAboutOthers =>
      'Diğer programlar onları burada artık açamaz; dosya ve klasör adları '
      'ise hâlâ okunabilir. Diğer cihazlarınız ve sunucu değişmez.';
  @override
  String get sealAboutForget =>
      'Parola olmadan bu dosyaları kimse bir daha açamaz. Parolayı yazın.';
  @override
  String get sealAboutLess =>
      'Widget’lar bu kütüphaneden hiçbir şey göstermez, hatırlatıcılar da '
      'neyle ilgili olduğunu söylemez.';
  @override
  String get sealAgain => 'Parola tekrar';
  @override
  String get sealDiffer => 'İki parola aynı değil.';
  @override
  String get sealShort => 'En az 8 karakter kullanın.';
  @override
  String get sealWrong => 'Parola bu değil.';
  @override
  String get sealKeep => 'Bu cihazda sormadan aç';
  @override
  String get sealKeepAbout =>
      'Anahtarı sistem saklar. Bu cihazı kullanabilen, kütüphaneyi açabilir.';
  @override
  String get sealStart => 'Kütüphaneyi şifrele';
  @override
  String get sealWorking => 'Dosyalar şifreleniyor';
  @override
  String get sealOpening => 'Şifreleme kaldırılıyor';
  @override
  String get sealWait =>
      'Niman’ı açık bırakın. Yarıda kalırsa hiçbir şey kaybolmaz: kütüphane '
      'bir daha açıldığında devam eder.';
  @override
  String sealProgress(String done, String all) => '$done / $all dosya';
  @override
  String get sealDone => 'Kütüphane şifrelendi.';
  @override
  String get sealUndone => 'Kütüphane artık şifreli değil.';
  @override
  String sealLeft(String files) =>
      'Bu dosyalar değiştirilemedi ve oldukları gibi duruyor: $files';
  @override
  String sealAsk(String name) => '“$name” şifreli';
  @override
  String get sealOthers => 'Diğer kütüphaneler';
  @override
  String get sealLock => 'Şimdi kilitle';
  @override
  String get sealLockAbout =>
      'Kütüphaneyi kapatır ve bir dahaki sefere parolayı sorar';
  @override
  String get sealChange => 'Parolayı değiştir';
  @override
  String get sealNew => 'Yeni parola';
  @override
  String get sealChanged => 'Parola değiştirildi.';
  @override
  String get sealStop => 'Şifrelemeyi kaldır';
  @override
  String get sealStopAbout =>
      'Bu cihazı kullanabilen, dosyaları yeniden okuyabilir.';
  @override
  String get sealReminder => 'Bir hatırlatıcı';
  @override
  String get sealReminderAbout => 'Okumak için Niman’ı açın.';
  @override
  String get sealCopied =>
      'Bu okunabilir bir kopyadır: içinde değiştirdikleriniz kütüphaneye geri '
      'dönmez.';
  @override
  String srvOutside(String files) =>
      'İçindeki notlar, içinde olmayan dosyaları gösteriyor: $files. '
      'Paylaştığınız kişiler bunları göremez.';
  @override
  String get srvBringIn => 'Onları içine taşı ve paylaş';
  @override
  String get srvShareWithout => 'Onlar olmadan paylaş';
  @override
  String srvMoveIn(String folder) =>
      '“$folder” paylaşılıyor: içindeki herkes oraya taşıdıklarınızı görecek.';
  @override
  String srvMoveOut(String folder) =>
      '“$folder” paylaşılıyor: oradan çıkardıklarınız, paylaştığınız '
      'kişilerde kaybolur.';
  // End of the sync server.
}
