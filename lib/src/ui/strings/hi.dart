// The Hindi strings.
//
// One class per locale file; see `base.dart` for the contract and
// `strings.dart` for the facade the app calls.
// ignore_for_file: public_member_api_docs, unnecessary_library_directive
library;

import 'package:niman/src/holidays/holiday.dart';
import 'package:niman/src/ui/strings/base.dart';

final class HindiStrings extends Strings {
  const new();

  @override
  List<String> get monthNames => const [
    'जनवरी',
    'फ़रवरी',
    'मार्च',
    'अप्रैल',
    'मई',
    'जून',
    'जुलाई',
    'अगस्त',
    'सितंबर',
    'अक्टूबर',
    'नवंबर',
    'दिसंबर',
  ];
  @override
  List<String> get monthNamesShort => const [
    'जन',
    'फ़र',
    'मार्च',
    'अप्रै',
    'मई',
    'जून',
    'जुल',
    'अग',
    'सित',
    'अक्टू',
    'नव',
    'दिस',
  ];
  @override
  List<String> get weekdayNames => const [
    'सोमवार',
    'मंगलवार',
    'बुधवार',
    'गुरुवार',
    'शुक्रवार',
    'शनिवार',
    'रविवार',
  ];
  @override
  List<String> get weekdayNamesShort => const [
    'सोम',
    'मंगल',
    'बुध',
    'गुरु',
    'शुक्र',
    'शनि',
    'रवि',
  ];

  // Settings: editor toggles.
  @override
  String get trashTitle => 'ट्रैश';
  @override
  String get trashOpenTitle => 'ट्रैश खोलें';
  @override
  String get trashUseTitle => 'ट्रैश इस्तेमाल करें';
  @override
  String get trashSubtitle => 'बंद होने पर हटाना हमेशा के लिए होता है';
  @override
  String get trashAutoEmptyTitle => 'ट्रैश अपने आप खाली करें';
  @override
  String get trashAutoEmptySubtitle =>
      'लाइब्रेरी खुलने पर पुरानी हटाई गई चीज़ें हमेशा के लिए मिट जाती हैं';
  @override
  String trashAutoEmptyValue(int days) => days == 0 ? 'कभी नहीं' : '$days दिन';
  @override
  String get debugLogsTitle => 'डिबग लॉग';
  @override
  String get debugLogsSubtitle => 'ऐप के घटनाक्रम को मेमोरी बफ़र में दर्ज रखें';
  @override
  String get lineNumbersTitle => 'पंक्ति संख्याएँ';
  @override
  String get lineNumbersSubtitle => 'नोट एडिटर में पंक्ति-संख्या स्तंभ दिखाएँ';
  @override
  String get readableLineLengthTitle => 'पढ़ने योग्य पंक्ति लंबाई';
  @override
  String get readableLineLengthSubtitle =>
      'नोट का टेक्स्ट विंडो की पूरी चौड़ाई के बजाय बीच के एक कॉलम में रखें';
  @override
  String get noteColumnWidthTitle => 'कॉलम की चौड़ाई';
  @override
  String get noteColumnWidthSubtitle =>
      'नोट का कॉलम कितना चौड़ा है; 100% डिफ़ॉल्ट है';
  @override
  String get keyboardOnOpenTitle => 'खोलने पर कीबोर्ड';
  @override
  String get keyboardOnOpenSubtitle =>
      'नोट खुलते ही कीबोर्ड दिखाता है। बंद होने पर पहले टैप पर।';
  @override
  String get editorKindSource => 'Markdown स्रोत';
  @override
  String get editorKindWysiwyg => 'WYSIWYG';
  @override
  String get editorKindSourceSubtitle =>
      'टेक्स्ट अपने चिह्नों के साथ, जैसे # और **';
  @override
  String get editorKindWysiwygSubtitle => 'फ़ॉर्मेटेड टेक्स्ट, सीधे संपादित';
  @override
  String get editorKindLastOn => 'कम से कम एक एडिटर चालू रहना चाहिए';
  @override
  String get settingsFolderToCreate => 'बनाना है';
  @override
  String get settingsFolderOnUse =>
      'जो फ़ोल्डर मौजूद नहीं है, वह पहली बार ज़रूरत पड़ने पर बन जाता है।';
  @override
  String get settingsFolderIsFile => 'इस नाम की फ़ाइल मौजूद है';
  @override
  String get settingsFolderUnreadable => 'पढ़ा नहीं जा सकता';
  @override
  String get settingsSearchHint => 'सेटिंग खोजें';
  @override
  String settingsSearchResults(int count) =>
      count == 1 ? '1 सेटिंग मिली' : '$count सेटिंग मिलीं';
  @override
  String get settingsSearchNothing =>
      'इस नाम की कोई सेटिंग नहीं है। छोटा शब्द आज़माएँ, या खोलें:';
  @override
  String get settingsSearchFeaturesHint => 'वह सब जो चालू किया जा सकता है';
  @override
  String get settingsWordsThemes => 'डार्क, लाइट, गहरा, रात, रंग, डार्क मोड';
  @override
  String get settingsWordsTextSize =>
      'बड़ा टेक्स्ट, छोटा टेक्स्ट, ज़ूम, बड़े अक्षर';
  @override
  String get settingsWordsSpelling => 'वर्तनी, स्पेलिंग, गलतियाँ, लाल रेखा';
  @override
  String get settingsWordsSync => 'बैकअप, क्लाउड, पासवर्ड, खाता, दूसरे डिवाइस';
  @override
  String get settingsWordsShortcuts => 'कुंजियाँ, कुंजी संयोजन, हॉटकी';
  @override
  String get settingsWordsFolders => 'पथ, स्थान, फ़ाइलें कहाँ सहेजें';
  @override
  String get settingsWordsClock => 'घड़ी, समय';
  @override
  String get settingsWordsTray => 'छोटा करें, बैकग्राउंड, आइकन, बंद करें बटन';
  @override
  String get settingsWordsFeatures =>
      'प्रीसेट, चालू करें, बंद करें, छिपाएँ, सरल';
  @override
  String get settingsWordsAbout =>
      'परिचय, संस्करण, वर्शन, जानकारी, मदद, समस्या बताएँ';
  @override
  String get settingsWordsProperties => 'मेटाडेटा, हेडर, फ़ील्ड';
  @override
  String get settingsWordsOcr => 'स्कैन, फ़ोटो, तस्वीर का टेक्स्ट';
  @override
  String get settingsWordsTranscription =>
      'आवाज़, डिक्टेशन, बोली से टेक्स्ट, रिकॉर्डिंग';
  @override
  String get settingsWordsTrash =>
      'वापस लाएँ, पुनर्स्थापित, हटाए गए नोट, पुराने संस्करण';
  @override
  String get settingsWordsReminders => 'सूचनाएँ, अलर्ट, अलार्म';
  @override
  String get settingsWordsNavigation =>
      'नीचे की पट्टी, टैब, मेन्यू, शुरुआती पेज';
  @override
  String get settingsWordsStudy => 'फ़्लैशकार्ड, अंतराल दोहराव, डेक, दोहराना';
  @override
  String get settingsWordsIndex => 'मरम्मत, गायब नोट, खोज में नहीं मिलता';
  @override
  String get settingsWordsDictionaries => 'अर्थ, परिभाषा, शब्द खोजें, शब्दावली';
  @override
  String get settingsToggleOn => 'चालू';
  @override
  String get settingsToggleOff => 'बंद';
  @override
  String settingTurnOnFirst(String setting) => 'पहले «$setting» चालू करें';
  @override
  String get switchToWysiwygTooltip => 'WYSIWYG एडिटर पर जाएँ';
  @override
  String get switchToSourceTooltip => 'Markdown स्रोत पर जाएँ';
  @override
  String get switchToSourceLabel => 'स्रोत';
  @override
  String get switchToWysiwygLabel => 'WYSIWYG';
  @override
  // Settings: the section headings the list is grouped under.
  @override
  String get settingsSectionAppearance => 'दिखावट और पढ़ना';
  @override
  String get settingsSectionEditor => 'एडिटर';
  @override
  String get settingsEditorLook => 'एडिटर की दिखावट';
  @override
  String get settingsEditorTidy => 'मार्कडाउन की सफ़ाई';
  @override
  String get settingsSectionReminders => 'रिमाइंडर';
  @override
  String get keyboardShortcutsTitle => 'कीबोर्ड शॉर्टकट';

  // Settings home (issue #104): the groups the areas sit under.
  @override
  String get settingsGroupApp => 'App';
  @override
  String settingsGroupLibrary(String name) => 'लाइब्रेरी $name';
  @override
  String get settingsGroupLibraryHint => 'केवल इस लाइब्रेरी के लिए';
  @override
  String get settingsGroupAppHint => 'हर लाइब्रेरी के लिए';
  @override
  String get settingsAreaGeneral => 'सामान्य';
  @override
  String settingsGeneralHint({required bool tray}) =>
      tray ? 'भाषा, सूचना क्षेत्र, अपडेट' : 'भाषा, अपडेट';
  @override
  String get settingsAreaHelp => 'सहायता और जानकारी';
  @override
  String get settingsHelpHint =>
      'कमांड, Markdown चीटशीट, बदलावों की सूची, निदान';
  @override
  String get settingsAppearanceHint => 'टेक्स्ट, किताबें, कॉमिक्स';
  @override
  String get settingsSectionDiagnostics => 'निदान';
  @override
  String get settingsAreaJournal => 'डायरी और कैलेंडर';
  @override
  String get settingsJournalHint => 'प्रविष्टियाँ, इवेंट, रिमाइंडर';
  @override
  String get settingsAreaIndex => 'इंडेक्स और खोज';
  @override
  String get settingsIndexHint => 'PDF और किताबें, इंडेक्स की मरम्मत';
  @override
  String get settingsSectionSearchMisses => 'अगर खोज में कोई नोट न मिले';
  @override
  String get reindexSubtitle =>
      'डिस्क से नोट दोबारा पढ़ता है। पहले इसे आज़माएँ।';
  @override
  String get rebuildIndexSubtitle =>
      'शून्य से शुरू करता है। नोट जैसे हैं वैसे ही रहते हैं।';
  @override
  String get settingsAreaTransfer => 'आयात, बदलाव, निर्यात';
  @override
  String get settingsSectionImport => 'आयात';
  @override
  String get settingsSectionConvert => 'बदलाव';
  @override
  String get settingsSectionCalendars => 'कैलेंडर';
  @override
  String get settingsScopeDevice => 'केवल इस डिवाइस पर';
  @override
  String get settingsScopeLibrary => 'इस लाइब्रेरी के लिए, हर डिवाइस पर';

  // Settings home rows.
  @override
  String get settingsAreaFolders => 'फ़ोल्डर और पथ';
  @override
  String get settingsAreaTrashHistory => 'ट्रैश और क्रोनोलॉजी';
  @override
  String get settingsAreaKeyboardDisabled =>
      'कनेक्टेड फिज़िकल कीबोर्ड ज़रूरी है';
  @override
  String get settingsSectionUpdates => 'अपडेट';
  @override
  String get autoUpdateTitle => 'स्वचालित अपडेट';
  @override
  String get autoUpdateSubtitle =>
      'लॉन्च पर और हर 6 घंटे में GitHub Releases जाँचें';
  @override
  String get checkForUpdatesTitle => 'अपडेट जाँचें';
  @override
  String updateAvailableMessage(Object version) => 'Niman $version उपलब्ध है';
  @override
  String get updateUpToDate => 'Niman अप-टू-डेट है';
  @override
  String get updateNoneFound => 'अभी तक कोई नया संस्करण नहीं मिला';
  @override
  String get updateCheckFailed => 'अपडेट की जाँच विफल';
  @override
  String get updateInstallerStarted => 'इंस्टॉलर शुरू हुआ';
  @override
  String updateDownloading(Object percent) => 'डाउनलोड हो रहा है… $percent%';
  @override
  String get updateLater => 'बाद में';
  @override
  String get updateInstallPermissionTitle => 'अपडेट इंस्टॉल करने की अनुमति दें';
  @override
  String get updateInstallPermissionBody =>
      'Niman अपने अपडेट इंस्टॉल कर सके, इससे पहले Android एक बार पूछता है। '
      'Niman के लिए "इस स्रोत से अनुमति दें" चालू करें, फिर लौटें: इंस्टॉलेशन '
      'जारी रहेगा।';
  @override
  String get updateOpenSettings => 'सेटिंग खोलें';
  @override
  String get updateInstallerFailed => 'इंस्टॉलर नहीं खुला';
  @override
  String get updateInstallPermissionMissing =>
      'जब तक Niman को ऐप्स इंस्टॉल करने की अनुमति नहीं मिलती, अपडेट '
      'इंस्टॉल नहीं हो सकता। डाउनलोड की गई फ़ाइल रखी गई है: «डाउनलोड '
      'करें» उसे दोबारा डाउनलोड किए बिना इंस्टॉल कर देगा।';
  @override
  String get updateReleasePage => 'रिलीज़ पेज';
  @override
  String get updateTestingBuild =>
      'टेस्ट बिल्ड अपने आप अपडेट नहीं होते: अगला वाला स्वयं इंस्टॉल करें।';
  @override
  String get updateFromAppStore => 'App Store Niman को अद्यतन रखता है।';
  @override
  String get updateFromReleasePage =>
      'कंप्यूटर पर Niman ख़ुद अपडेट नहीं होता: नया संस्करण GitHub से '
      'डाउनलोड करें और उसे वैसे ही इंस्टॉल करें जैसे यह किया था।';
  @override
  String get settingsSpellCheckTitle => 'व्याकरण जाँचें';
  @override
  String get settingsSpellCheckSubtitle =>
      'लिखते समय गलत लिखी शब्दों के नीचे रेखा खींचें।';
  @override
  String get spellCheckDictionaryTitle => 'शब्दकोश';
  @override
  String get spellCheckDictionarySystem => 'सिस्टम डिफ़ॉल्ट';
  @override
  String get spellCheckDictionaryChoiceTitle => 'शब्दकोश चुनें';
  @override
  String get spellCheckDictionaryChoiceSubtitle =>
      'हर वह भाषा चुनें जिसमें यह लाइब्रेरी लिखी गई है। कोई शब्द तभी सही '
      'है जब कोई चुना हुआ शब्दकोश उसे जानता है; कुछ न चुनने पर सिस्टम '
      'भाषा तय करती है।';
  @override
  String get spellCheckNoDictionaries => 'इस सिस्टम पर कोई शब्दकोश नहीं मिला।';

  // Spelling review (T-PP-09).
  @override
  String get spellCheckTooltip => 'व्याकरण जाँचें';
  @override
  String get spellCheckTitle => 'व्याकरण';
  @override
  String get spellCheckEmpty => 'कोई व्याकरण की ग़लती नहीं।';
  @override
  String get spellLanguageLabel => 'इस नोट की भाषा';
  @override
  String get spellLanguageAuto => 'लाइब्रेरी की भाषाएँ';
  @override
  String get spellLanguageMissing =>
      'इस भाषा के लिए कोई शब्दकोश नहीं है: नोट की जाँच नहीं होती।';
  @override
  String get spellCheckUnavailable => 'hunspell इस सिस्टम पर इंस्टॉल नहीं है।';
  @override
  String get spellCheckNoSuggestions => 'कोई सुझाव नहीं';
  @override
  String spellCheckCount(int count) => '$count की समीक्षा बाकी';
  @override
  String spellCheckLine(int line) => 'पंक्ति $line';
  @override
  String get addWordToDictionary => 'शब्दकोश में जोड़ें';
  @override
  String get spellCheckIgnore => 'अनदेखा करें';

  @override
  String indentWidthValue(int spaces) => '$spaces स्पेस';

  // Settings: theme (T-M6-05).
  @override
  String get themeBrightnessTitle => 'चमक';
  @override
  String get themeBrightnessSubtitle => 'लाइट, डार्क, या डिवाइस की सेटिंग जैसा';
  @override
  String get themeBrightnessSystem => 'सिस्टम';
  @override
  String get themeBrightnessDay => 'लाइट';
  @override
  String get themeBrightnessNight => 'डार्क';
  @override
  String get themeTitle => 'थीम';
  @override
  String get themePaletteSystem => 'सिस्टम';
  // Settings: the themes page (issue #269).
  @override
  String get settingsSectionThemes => 'थीम';
  @override
  String get themesInUse => 'उपयोग में';
  // Settings: making, renaming, deleting (issue #269).
  @override
  String get themeNewTitle => 'नई थीम';
  @override
  String get themeNewName => 'नाम';
  @override
  String get themeNewStartFrom => 'से शुरू करें';
  @override
  String get themeNewRandom => 'यादृच्छिक रंग';
  @override
  String get themeNameTaken => 'इस नाम की थीम पहले से मौजूद है';
  @override
  String themeDeleteBody(String name) =>
      '“$name” हटाएँ? इसके रंग हमेशा के लिए चले जाएँगे।';
  @override
  String get themeDuplicate => 'प्रतिलिपि बनाएँ';
  @override
  String get themeMenuTooltip => 'थीम क्रियाएँ';
  // Settings: the theme editor (issue #269).
  @override
  String get themeEdit => 'संपादित करें';
  @override
  String get themeEditorTitle => 'थीम संपादित करें';
  @override
  String get themeEditorChrome => 'इंटरफ़ेस';
  @override
  String get themeEditorMarkdown => 'Markdown';
  @override
  String get themeEditorTaskLists => 'कार्य सूचियाँ (todo.txt)';
  @override
  String get themeEditorCalendar => 'कैलेंडर';
  @override
  String get calendarNewEvent => 'नया ईवेंट';
  @override
  String get calendarAdd => 'जोड़ें';
  @override
  String get calendarEndOptional => 'समाप्ति वैकल्पिक';
  @override
  String get calendarRemindMe => 'मुझे याद दिलाएँ';
  @override
  String calendarRemindBefore(int minutes) => '$minutes मिनट पहले';
  @override
  String get calendarLinePreview => 'पंक्ति, जैसी लिखी जाएगी';
  @override
  String get calendarAddEvent => 'ईवेंट जोड़ें';
  @override
  String get calendarOpenInFile => 'calendar.txt में खोलें';
  @override
  String calendarReminderAt(String time) => '$time पर रिमाइंडर';
  @override
  String get calendarEndsNever => 'कभी समाप्त नहीं होता';
  @override
  String calendarEndsOn(String date) => '$date को समाप्त होता है';
  @override
  String get calendarSkipAction => 'छोड़ें';
  @override
  String get calendarScopeEditTitle => 'दोहराए जाने वाले ईवेंट को संपादित करें';
  @override
  String get calendarScopeDeleteTitle => 'दोहराए जाने वाले ईवेंट को हटाएँ';
  @override
  String get calendarScopeThis => 'यह ईवेंट';
  @override
  String get calendarScopeFollowing => 'यह और आगे के सभी ईवेंट';
  @override
  String get calendarScopeAll => 'सभी ईवेंट';
  @override
  String get calendarEventDay => 'दिन';
  @override
  String get journalCalendarTitle => 'कैलेंडर';
  @override
  String get journalCalendarNewTabTitle => 'प्रविष्टियाँ नए टैब में खोलें';
  @override
  String get journalCalendarNewTabSubtitle =>
      'कैलेंडर से खोली गई प्रविष्टि खुले नोट की जगह लेने के बजाय अपने '
      'अलग टैब में खुलती है। फ़ोन पर सभी नोट वैसे भी खुले रहते हैं।';
  @override
  String get journalEventTimesTitle => 'ईवेंट के समय';
  @override
  String get journalEventTimesSubtitle =>
      'फ़ाइल में लिखे अनुसार, या आपके क्षेत्र में घड़ी के रूप में';
  @override
  String get journalEventTimesWritten => 'लिखे अनुसार';
  @override
  String get journalEventTimesClock => 'घड़ी';
  @override
  String get themeEditorRolesHint =>
      'हर रंग का नाम वही है जो निर्यात की गई फ़ाइल में है';
  @override
  String get themeEditorDiscardTitle => 'बदलाव छोड़ें';
  @override
  String get themeEditorDiscardBody =>
      'आपने जो रंग बदले हैं वे सहेजे नहीं जाएँगे';
  @override
  String get themeEditorDiscard => 'छोड़ें';
  @override
  String get themeEditorBadColor => '#RRGGBB इस्तेमाल करें';
  // Settings: moving a theme in and out (issue #269).
  @override
  String get themeExport => 'निर्यात करें';
  @override
  String themeExportDone(String where) => 'थीम $where पर निर्यात की गई';
  @override
  String themeFileFailed(String error) =>
      'थीम को स्थानांतरित नहीं किया जा सका: $error';
  @override
  String get themeImport => 'आयात करें';
  @override
  String get themeImportInvalid => 'यह फ़ाइल Niman थीम नहीं है';
  @override
  String themeImportVersion(int version) =>
      'यह थीम नए Niman से है (संस्करण $version)';
  @override
  String themeImportBadRole(String role) =>
      'फ़ाइल “$role” के लिए कोई रंग नहीं देती';

  // Settings: text size (T-M6-12).
  @override
  String get uiTextScaleTitle => 'इंटरफ़ेस टेक्स्ट का आकार';
  @override
  String get uiTextScaleSubtitle =>
      'ट्री, टैब्स और डायलॉग्स; सिस्टम सेटिंग के ऊपर';
  @override
  String get noteTextScaleTitle => 'नोट्स के टेक्स्ट का आकार';
  @override
  String get noteTextScaleSubtitle =>
      'एडिटर और पूर्वावलोकन, जो हमेशा एक-दूसरे से मिलते हैं';
  @override
  String get sourceFontTitle => 'स्रोत संपादक का फ़ॉन्ट';
  @override
  String get sourceFontSubtitle =>
      'स्रोत फलक जिस फ़ॉन्ट में है; पूर्वावलोकन नोट का अपना फ़ॉन्ट रखता है';
  @override
  String get sourceFontMonospace => 'समान-चौड़ाई';
  @override
  String get sourceFontSansSerif => 'सेरिफ़ रहित';
  @override
  String get sourceFontSerif => 'सेरिफ़ सहित';
  @override
  String get epubLookTitle => 'किताबों का रूप';
  @override
  String get epubLookSubtitle =>
      'EPUB किताबों की थीम, फ़ॉन्ट और टेक्स्ट का आकार, नोट्स से अलग';
  @override
  String get epubSameAsApp => 'ऐप जैसा';
  @override
  String get epubFontTitle => 'फ़ॉन्ट';
  @override
  String get epubFontSerif => 'सेरिफ़';
  @override
  String get epubFontSans => 'सैन्स सेरिफ़';
  @override
  String get epubFontMono => 'मोनोस्पेस';
  @override
  String get epubTextSizeTitle => 'टेक्स्ट का आकार';
  @override
  String get epubScopeThis => 'यह किताब';
  @override
  String get epubScopeAll => 'सभी किताबें';
  @override
  String get epubScopeThisHint => 'यहाँ किए बदलाव केवल इस किताब के लिए हैं';
  @override
  String get epubScopeAllHint => 'जिन किताबों की अपनी पसंद नहीं है, उनके लिए';
  @override
  String get epubUseSharedLook => 'सभी किताबों के मान इस्तेमाल करें';
  @override
  String get epubThemeForAll => 'यह टैब सभी किताबों के लिए है';
  @override
  String get epubTwoPagesTitle => 'चौड़ी स्क्रीन पर दो पृष्ठ';
  @override
  String get epubHyphenateTitle => 'शब्द-विभाजन';
  @override
  String get epubHyphenateMissing => 'इस किताब की भाषा के लिए उपलब्ध नहीं';
  @override
  String get epubIndentTitle => 'पहली पंक्ति का इंडेंट';
  @override
  String get epubWeightTitle => 'पाठ की मोटाई';
  @override
  String get epubWeightOnlyLiterata => 'केवल Literata के साथ';
  @override
  String get epubTabText => 'पाठ';
  @override
  String get epubTabParagraphs => 'अनुच्छेद';
  @override
  String get epubTabPage => 'पृष्ठ';
  @override
  String get epubLetterSpacingTitle => 'अक्षरों के बीच की जगह';
  @override
  String get epubWordSpacingTitle => 'शब्दों के बीच की जगह';
  @override
  String get epubLineSpacingTitle => 'पंक्तियों के बीच की जगह';
  @override
  String get epubParagraphSpacingTitle => 'अनुच्छेदों के बीच की जगह';
  @override
  String get epubMarginTitle => 'हाशिये';
  @override
  String get epubColumnAsNotes => 'नोट्स जैसा';
  @override
  String get epubJustifyTitle => 'दोनों ओर संरेखित पाठ';
  @override
  String get epubSpacingNone => 'कोई नहीं';
  @override
  String get epubResetTab => 'यह टैब रीसेट करें';
  @override
  String get epubColumnFull => 'पाठ पहले से पूरी स्क्रीन पर है';

  // Books: reading progress (#1275).
  @override
  String epubProgressBook(int percent, int chapter, int chapters) =>
      'किताब का $percent% · अध्याय $chapter/$chapters';
  @override
  String epubProgressTime(String chapter, String book) =>
      'अध्याय ≈ $chapter · किताब ≈ $book';
  @override
  String readingTimeValue(int hours, int minutes) =>
      hours == 0 ? '$minutes मिनट' : '$hours घंटे $minutes मिनट';
  @override
  String get epubProgressShowBook => 'किताब में प्रगति दिखाएँ';
  @override
  String get epubProgressShowTime => 'बचा हुआ समय दिखाएँ';
  @override
  String get epubProgressShowChapter => 'अध्याय में प्रगति दिखाएँ';
  @override
  String get epubMoreTooltip => 'इस पुस्तक के लिए और';

  @override
  String get epubEditAction => 'टेक्स्ट संपादित करें';

  @override
  String get epubEditFromHere => 'यहाँ से संपादित करें';

  @override
  String get epubEditPreviousChapter => 'पिछला अध्याय';

  @override
  String get epubEditNextChapter => 'अगला अध्याय';

  @override
  String get epubEditChecking =>
      'जाँचा जा रहा है कि यह किताब संपादित की जा सकती है या नहीं…';

  @override
  String get epubEditNeedsLibrary =>
      'किताब को संपादित करने के लिए उसे लाइब्रेरी में जोड़ें।';

  @override
  String get epubEditProtected =>
      'यह किताब सुरक्षित (DRM) है: इसे संपादित नहीं किया जा सकता।';

  @override
  String get epubEditSigned =>
      'यह किताब प्रकाशक द्वारा हस्ताक्षरित है: कोई बदलाव हस्ताक्षर को तोड़ '
      'देगा।';

  @override
  String get epubEditUnsupportedZip =>
      'इस किताब की फ़ाइल इस तरह बनी है कि उसे सुरक्षित रूप से दोबारा नहीं '
      'लिखा जा सकता।';

  @override
  String get epubEditNotABook => 'यह फ़ाइल EPUB किताब नहीं है।';

  @override
  String get epubEditUnreadable => 'जाँच के लिए यह किताब पढ़ी नहीं जा सकी।';

  @override
  String epubEditLocked(String reason) => 'केवल पढ़ने के लिए: $reason';

  @override
  String epubEditChapterLocked(String reason) =>
      'इस अध्याय को संपादित नहीं किया जा सकता: $reason';

  @override
  String epubEditChanged(int count) => count == 0
      ? 'कोई बदलाव नहीं'
      : count == 1
      ? '1 अनुच्छेद बदला'
      : '$count अनुच्छेद बदले';

  @override
  String get epubEditDraftKept => 'ड्राफ़्ट इस डिवाइस पर रखा गया है';

  @override
  String epubEditStrip(int count) => '$count अनुच्छेद सहेजना बाकी';

  @override
  String get epubEditStripMerged =>
      'आपके ये बदलाव लिखने के बाद किताब बदल गई। जहाँ पाठ वही था, वहाँ इन्हें '
      'फिर से लागू कर दिया गया।';

  @override
  String get epubEditContinue => 'संपादन जारी रखें';

  @override
  String get epubEditDiscard => 'छोड़ें';

  @override
  String get epubEditDiscardTitle => 'बदलाव छोड़ दें?';

  @override
  String get epubEditDiscardBody =>
      'इस किताब के जो बदलाव सहेजे नहीं गए हैं, वे खो जाएँगे। इसे पूर्ववत नहीं '
      'किया जा सकता।';

  @override
  String epubEditUnplacedBanner(int count) => count == 1
      ? 'आपका 1 अनुच्छेद बदली हुई किताब में नहीं रखा जा सका'
      : 'आपके $count अनुच्छेद बदली हुई किताब में नहीं रखे जा सके';

  @override
  String get epubEditShow => 'दिखाएँ';

  @override
  String get epubEditUnplacedTitle => 'जो अनुच्छेद रखे नहीं जा सके';

  @override
  String get epubEditUnplacedBody =>
      'इन्हें लिखने के बाद किताब बदल गई। ये यहाँ तब तक रखे रहेंगे, जब तक आप '
      'इन्हें सही जगह नहीं रख देते या हटा नहीं देते।';

  @override
  String get epubEditCopy => 'कॉपी करें';

  @override
  String get epubEditDismiss => 'हटाएँ';

  @override
  String get epubEditBookChanged =>
      'खुलने के बाद डिस्क पर किताब बदल गई। इसे फिर से पढ़ा जा रहा है।';

  @override
  String get epubEditLoadFailed =>
      'इस अध्याय को संपादन के लिए खोला नहीं जा सका।';

  @override
  String epubEditEditorLabel(String chapter) => '$chapter संपादित हो रहा है';

  @override
  String get epubEditLineBreak => 'अनुच्छेद में पंक्ति विराम';

  @override
  String get epubEditNewParagraph => 'नया अनुच्छेद';

  @override
  String get epubEditLeaveTitle => 'बिना सहेजे बदलावों के साथ बाहर निकलें?';

  @override
  String get epubEditLeaveBody =>
      'आपके बदलाव अभी किताब में सहेजे नहीं गए हैं। बाद में जारी रखने के लिए '
      'उन्हें इस डिवाइस पर ड्राफ़्ट के रूप में रखें, या उन्हें छोड़ दें: इसे '
      'पूर्ववत नहीं किया जा सकता।';

  @override
  String get epubEditLeaveKeep => 'ड्राफ़्ट रखें और बाहर निकलें';

  @override
  String get epubEditPreviousChange => 'पिछला बदलाव';

  @override
  String get epubEditNextChange => 'अगला बदलाव';

  @override
  String get epubEditNoChangeToShow =>
      'पाठ में दिखाने को कुछ नहीं है: बाकी बदलाव आपके हटाए हुए अनुच्छेद हैं।';

  @override
  String get epubEditReadTooltip =>
      'पढ़ने पर लौटें। आपके बदलाव इस डिवाइस पर ड्राफ़्ट के रूप में रहेंगे।';

  @override
  String get epubEditSaveTooltip =>
      'बदलावों की समीक्षा करें, फिर उन्हें किताब में सहेजें';

  @override
  String get epubEditCancelTooltip =>
      'संपादक से बाहर निकलें। बदलाव होने पर आप तय करते हैं कि उनका क्या होगा।';

  @override
  String get epubReplaceTitle => 'किताब में बदलें';

  @override
  String epubReplaceFound(int hits, int chapters) =>
      '$chapters अध्यायों में $hits मेल';

  @override
  String epubReplaceChosen(int count) => '$count चुने गए';

  @override
  String get epubReplaceChooseAll => 'सभी मेल चुनें';

  @override
  String get epubReplaceScope =>
      'शीर्षकों, अनुच्छेदों, सूची के आइटमों, उद्धरणों और फ़ुटनोट में खोजा '
      'जाता है; तालिकाओं और कोड में नहीं।';

  @override
  String epubReplaceButton(int count) => 'चुने हुए $count बदलें';

  @override
  String epubReplaceRow(String before, String after) =>
      '“$before” की जगह “$after”';

  @override
  String epubReplaceDone(int count) => 'बदले गए: $count.';

  @override
  String epubReplaceLeft(int count) => 'नहीं बदले गए: $count';

  @override
  String get epubReplaceWhyLocked =>
      'ऐसे पाठ में जिसे संपादित नहीं किया जा सकता';

  @override
  String get epubReplaceWhyChanged => 'इस बीच पाठ बदल गया';

  @override
  String get epubReplaceWhyEmpties => 'अनुच्छेद में कुछ नहीं बचता';

  @override
  String get epubReplaceWhyLink => 'एक लिंक बिना पाठ के रह जाता';

  @override
  String get epubReplaceWhyUnwritable => 'शब्द वहाँ लिखे नहीं जा सकते';

  @override
  String get epubReplaceWhyUnopened => 'अध्याय खोला नहीं जा सका';

  @override
  String get epubLockBytes => 'इसका पाठ बाइट-दर-बाइट वापस नहीं लिखा जा सकता';

  @override
  String get epubLockNotXml => 'अध्याय सही ढंग से बना नहीं है';

  @override
  String get epubLockNoBody => 'अध्याय में मुख्य भाग नहीं है';

  @override
  String get epubLockNotTraced => 'किताब में इसकी जगह नहीं मिली';

  @override
  String get epubLockSeveralElements => 'यह किताब के कई तत्वों से बना है';

  @override
  String get epubLockMergedCells => 'मिली हुई कोशिकाओं वाली तालिका';

  @override
  String get epubLockNestedTable => 'तालिका के भीतर तालिका';

  @override
  String get epubLockUnevenRows =>
      'ऐसी तालिका जिसकी पंक्तियों में कोशिकाओं की संख्या अलग-अलग है';

  @override
  String get epubLockSvg => 'वेक्टर चित्र';

  @override
  String get epubLockFormula => 'सूत्र';

  @override
  String get epubLockForeign => 'इसमें ऐसा तत्व है जिसे पाठ नहीं रख सकता';

  @override
  String get epubLockMissingPicture => 'ऐसी तस्वीर जो किताब में नहीं है';

  @override
  String get epubLockCode => 'कोड';

  @override
  String get epubLockTerm => 'परिभाषा सूची का एक शब्द';

  @override
  String get epubLockCallout => 'कॉलआउट या आरेख';

  @override
  String get epubLockTextAfterList => 'नेस्टेड सूची के बाद के शब्द';

  @override
  String get epubLockFrontMatter => 'frontmatter';

  @override
  String get epubLockHtmlBlock => 'HTML ब्लॉक';

  @override
  String get epubLockLinkDefinition => 'लिंक परिभाषा';

  @override
  String get epubLockColumns => 'कॉलम';

  @override
  String get epubLockAppBlock => 'ऐसा ब्लॉक जिसे किताब नहीं रख सकती';

  @override
  String get epubLockContents => 'किताब की विषय-सूची';

  @override
  String epubFailNotStorable(String what) => 'किताब इसे सहेज नहीं सकती: $what।';

  @override
  String get epubFailNoteAdded =>
      'फ़ुटनोट नहीं जोड़ा जा सकता: किसी अध्याय के फ़ुटनोट पूरी किताब के होते '
      'हैं।';

  @override
  String get epubFailNoteStillCited =>
      'किसी फ़ुटनोट का पाठ हटा दिया गया, जबकि अध्याय अब भी उसका हवाला देता है।';

  @override
  String get epubFailDanglingNote =>
      'ऐसे फ़ुटनोट का संदर्भ है जो मौजूद नहीं है।';

  @override
  String get epubFailTableColumns =>
      'तालिका के कॉलम जोड़े या हटाए नहीं जा सकते।';

  @override
  String get epubFailTableAlignment =>
      'तालिका के कॉलम में संरेखण नहीं दिया जा सकता।';

  @override
  String get epubFailTaskBox =>
      'सूची की किसी प्रविष्टि में चेकबॉक्स जोड़ा या हटाया नहीं जा सकता।';

  @override
  String get epubFailKindChange =>
      'किसी ब्लॉक को इस प्रकार का ब्लॉक नहीं बनाया जा सकता।';

  @override
  String get epubFailNoPlace => 'अध्याय में इस ब्लॉक के लिए कोई जगह नहीं है।';

  @override
  String get epubFailFormatting => 'इस अनुच्छेद का फ़ॉर्मैट नहीं बदला जा सकता।';

  @override
  String get epubFailRunsMerge =>
      'इसे हटाने से इसके दोनों ओर का पाठ एक अनुच्छेद में मिल जाएगा।';

  @override
  String get epubFailItemShape =>
      'सूची की एक प्रविष्टि या एक फ़ुटनोट में केवल एक ब्लॉक हो सकता है।';

  @override
  String get epubFailEmptyChapter => 'अध्याय में कोई पाठ नहीं बचेगा।';

  @override
  String get epubFailUnreadable =>
      'किताब के एक ब्लॉक को सुरक्षित रूप से पढ़ा नहीं जा सका।';

  @override
  String get epubFailMismatch =>
      'अध्याय वैसा वापस नहीं पढ़ा जाएगा जैसा लिखा गया था।';

  @override
  String get epubFailMalformed => 'अध्याय सही ढंग से बना नहीं होगा।';

  @override
  String get epubEditElsewhere => 'यह किताब किसी दूसरी जगह संपादित हो रही है।';

  @override
  String epubReviewTitleIn(int count, String book) => count == 1
      ? '“$book” में 1 अनुच्छेद बदला'
      : '“$book” में $count अनुच्छेद बदले';

  @override
  String get epubReviewWorking => 'आपके बदलाव पढ़े जा रहे हैं…';

  @override
  String get epubReviewKindChanged => 'बदला गया';

  @override
  String get epubReviewKindReformatted => 'फ़ॉर्मैट बदला गया';

  @override
  String get epubReviewKindAdded => 'जोड़ा गया';

  @override
  String get epubReviewKindRemoved => 'हटाया गया';

  @override
  String get epubReviewKindMoved => 'ले जाया गया';

  @override
  String get epubReviewBefore => 'पहले';

  @override
  String get epubReviewAfter => 'बाद में';

  @override
  String get epubReviewUndo => 'यह बदलाव पूर्ववत करें';

  @override
  String epubReviewHintFollow(int count) => count == 1
      ? 'आपके नोट्स का 1 निशान अपडेट होता है'
      : 'आपके नोट्स के $count निशान अपडेट होते हैं';

  @override
  String epubReviewHintLost(int count) => count == 1
      ? '1 निशान अपने नोट में रहता है, किताब में उसके लिए जगह नहीं बची'
      : '$count निशान अपने नोट्स में रहते हैं, किताब में उनके लिए जगह नहीं बची';

  @override
  String epubReviewHighlights(int count) => count == 1
      ? '1 हाइलाइट पाठ के साथ चलता है'
      : '$count हाइलाइट पाठ के साथ चलते हैं';

  @override
  String epubReviewAnnotations(int count) => count == 1
      ? '1 एनोटेशन पाठ के साथ चलता है'
      : '$count एनोटेशन पाठ के साथ चलते हैं';

  @override
  String epubReviewBookmarks(int count) => count == 1
      ? '1 बुकमार्क पाठ के साथ चलता है'
      : '$count बुकमार्क पाठ के साथ चलते हैं';

  @override
  String epubReviewLinks(int count) => count == 1
      ? 'इस किताब का 1 लिंक अपडेट होता है'
      : 'इस किताब के $count लिंक अपडेट होते हैं';

  @override
  String epubReviewLost(int count) => count == 1
      ? '1 अंश के लिए किताब में अब जगह नहीं है। उसका हाइलाइट नोट में रहता है।'
      : '$count अंशों के लिए किताब में अब जगह नहीं है। उनके हाइलाइट नोट्स में '
            'रहते हैं।';

  @override
  String epubReviewLostItem(String note, String quote) => '$note: “$quote”';

  @override
  String epubReviewQuotesKept(int count) => count == 1
      ? 'आपके नोट्स में बदला गया 1 उद्धरण जैसा है वैसा छोड़ा जाता है।'
      : 'आपके नोट्स में बदले गए $count उद्धरण जैसे हैं वैसे छोड़े जाते हैं।';

  @override
  String epubReviewUnread(int count) => count == 1
      ? '1 नोट पढ़ा नहीं जा सका। सहेजते समय दोबारा कोशिश की जाएगी।'
      : '$count नोट्स पढ़े नहीं जा सके। सहेजते समय दोबारा कोशिश की जाएगी।';

  @override
  String get epubReviewTrash =>
      'किताब जैसी थी वैसी ट्रैश में जाती है, जहाँ से आप उसे बहाल कर सकते हैं।';

  @override
  String epubReviewSyncSize(String size) =>
      'सिंक पूरी फ़ाइल फिर से भेजेगा ($size)।';

  @override
  String get epubReviewNoTrash =>
      'ट्रैश बंद है: किताब को पहले जैसी करने का कोई रास्ता नहीं होगा।';

  @override
  String get epubReviewNoTrashConfirm => 'बिना वापसी के सहेजें';

  @override
  String get epubReviewCannot => 'यह अनुच्छेद लिखा नहीं जा सकता';

  @override
  String get epubReviewGoTo => 'अनुच्छेद पर जाएँ';

  @override
  String get epubReviewSave => 'किताब में सहेजें';

  @override
  String get epubReviewDiscardAll => 'सब छोड़ें';

  @override
  String get epubReviewKeepWriting => 'लिखते रहें';

  @override
  String get epubCoverMenu => 'कवर सेट करें…';

  @override
  String get epubCoverTitle => 'कवर सेट करें';

  @override
  String get epubCoverCurrent => 'मौजूदा कवर';

  @override
  String get epubCoverNew => 'नया कवर';

  @override
  String get epubCoverChoose => 'तस्वीर चुनें…';

  @override
  String get epubCoverFromLibrary => 'लाइब्रेरी से…';

  @override
  String get epubCoverPaste => 'तस्वीर चिपकाएँ';

  @override
  String get epubCoverLink => 'तस्वीर का पता';

  @override
  String get epubCoverClipboardEmpty => 'क्लिपबोर्ड पर कोई तस्वीर नहीं है।';

  @override
  String get epubCoverNotAPicture =>
      'यह ऐसी तस्वीर नहीं है जिसे Niman पढ़ सके।';

  @override
  String get epubCoverTooLarge => 'यह तस्वीर बहुत बड़ी है।';

  @override
  String get epubRewriteUnsaved =>
      'यह किताब संपादित की जा रही है या इसमें बिना सहेजे बदलाव हैं। उन्हें '
      'सहेजें या छोड़ें, फिर दोबारा कोशिश करें।';

  @override
  String get epubRewriteChangedOnDisk =>
      'इस बीच डिस्क पर किताब बदल गई और कुछ नहीं लिखा गया। फिर से कोशिश करें।';

  @override
  String get epubCoverSet => 'कवर सेट हो गया।';

  @override
  String get epubCoverSetTrash =>
      'कवर सेट हो गया। किताब जैसी थी वैसी कचरे में है।';

  @override
  String get epubDetailsMenu => 'विवरण संपादित करें…';

  @override
  String get epubDetailsTitle => 'विवरण संपादित करें';

  @override
  String get epubDetailsTitleMissing => 'किताब का शीर्षक होना चाहिए।';

  @override
  String get epubDetailsAddAuthor => 'लेखक जोड़ें';

  @override
  String get epubDetailsSortedAs => 'क्रम के लिए नाम';

  @override
  String get epubDetailsNumber => 'संख्या';

  @override
  String get epubDetailsNumberWrong => 'कोई संख्या लिखें, जैसे 3 या 2.5।';

  @override
  String get epubDetailsYear => 'वर्ष';

  @override
  String get epubDetailsYearWrong => 'वर्ष अंकों में लिखें, जैसे 1923।';

  @override
  String get epubDetailsPublisher => 'प्रकाशक';

  @override
  String get epubDetailsLanguageWrong =>
      'भाषा का कोड लिखें, जैसे hi, en या pt-BR।';

  @override
  String epubDetailsIdentifier(String id) => 'पहचानकर्ता: $id';

  @override
  String get epubDetailsSubjects => 'विषय';

  @override
  String get epubDetailsAddSubject => 'विषय जोड़ें';

  @override
  String get epubDetailsDescriptionNote =>
      'इस विवरण में फ़ॉर्मेटिंग है, जो इसे बदलने पर हट जाएगी।';

  @override
  String get epubDetailsSavedTrash =>
      'किताब में सहेजा गया। किताब जैसी थी वैसी कचरे में है।';

  @override
  String get epubContentsDamaged =>
      'इस किताब की विषय-सूची त्रुटियों वाली फ़ाइल में है और संपादित नहीं की '
      'जा सकती।';

  @override
  String get epubContentsEdit => 'विषय-सूची संपादित करें';

  @override
  String get epubContentsNone => 'इस किताब में विषय-सूची नहीं है।';

  @override
  String get epubContentsAddHere => 'यहाँ प्रविष्टि जोड़ें';

  @override
  String get epubContentsFind => 'टेक्स्ट में शीर्षक खोजें';

  @override
  String get epubContentsNoHeadings =>
      'टेक्स्ट में ऐसा कोई शीर्षक नहीं है जो विषय-सूची में पहले से न हो।';

  @override
  String get epubContentsNote =>
      'प्रविष्टि हटाने से अध्याय नहीं हटता: टेक्स्ट, हाइलाइट और लिंक अपनी '
      'जगह रहते हैं।';

  @override
  String get epubContentsNotShown =>
      'पढ़ते समय नहीं दिखती: इसका शीर्षक नहीं है, या खोलने के लिए कुछ नहीं '
      'है।';

  @override
  String get epubContentsFromText => 'टेक्स्ट से';

  @override
  String get epubContentsDiffers =>
      'इस किताब में दो विषय-सूचियाँ हैं, नए और पुराने रीडर के लिए, और वे एक '
      'जैसी नहीं हैं। सहेजने पर वे एक जैसी हो जाएँगी।';

  @override
  String get epubContentsOnlyStart =>
      'इस अध्याय के भीतर कुछ चिह्नित नहीं किया जा सकता, इसलिए प्रविष्टि इसकी '
      'शुरुआत पर खुलती है।';

  @override
  String get epubContentsEmpty => 'विषय-सूची में कम से कम एक प्रविष्टि चाहिए।';

  @override
  String epubContentsLevel(int level) => 'स्तर $level';

  @override
  String get shelfDescriptionMore => 'और दिखाएँ';

  @override
  String get shelfDescriptionLess => 'कम दिखाएँ';

  @override
  String get epubReviewUnplacedNote =>
      'रखा नहीं गया: यह आपके ड्राफ़्ट में रहता है';

  @override
  String get epubReviewEmpty => 'सहेजने के लिए कुछ नहीं है।';

  @override
  String get epubReviewBroken => 'बदलावों की समीक्षा नहीं हो सकी।';

  @override
  String get epubReviewBrokenChanged =>
      'डिस्क पर किताब बदल गई। संपादक पर लौटें: किताब फिर से पढ़ी जाएगी।';

  @override
  String get epubSaving => 'सहेजा जा रहा है…';

  @override
  String get epubSaved => 'किताब में सहेजा गया।';

  @override
  String get epubSaveChanged =>
      'आपके लिखते समय डिस्क पर किताब बदल गई। आपके बदलाव उसके नए पाठ पर लागू '
      'कर दिए गए: उन्हें देख लें और फिर से सहेजें।';

  @override
  String get epubSaveUnverified =>
      'नई किताब पुरानी से मेल नहीं खाई, इसलिए कुछ नहीं बदला।';

  @override
  String get epubSaveRefused =>
      'यह किताब अब संपादित नहीं की जा सकती, इसलिए कुछ नहीं बदला।';

  @override
  String get epubSaveUnwritable =>
      'किताब लिखी नहीं जा सकी: जगह या अनुमति नहीं है। कुछ नहीं बदला।';

  @override
  String get epubSaveStale =>
      'बदलावों की जाँच के दौरान पाठ बदल गया। उन्हें देख लें और फिर से सहेजें।';

  @override
  String epubSavedNotesFailed(int count) => count == 1
      ? 'किताब सहेज ली गई, लेकिन 1 नोट अपडेट नहीं हो सका।'
      : 'किताब सहेज ली गई, लेकिन $count नोट्स अपडेट नहीं हो सके।';

  @override
  String get epubSaveTryAgain => 'फिर कोशिश करें';

  @override
  String get epubSaveUnexpected =>
      'किताब सहेजी नहीं जा सकी। कुछ नहीं बदला; विवरण लॉग में है।';

  @override
  String get epubShowControlsHint => 'नियंत्रण दिखाएँ';
  @override
  String get epubStatusClockTitle => 'पूर्ण स्क्रीन में समय';
  @override
  String get epubStatusBatteryTitle => 'पूर्ण स्क्रीन में बैटरी';
  @override
  String get epubStatusSubtitle => 'पूर्ण स्क्रीन में किताब पढ़ते समय';

  // Books: read aloud (#1276).
  @override
  String get readAloud => 'ज़ोर से पढ़ें';
  @override
  String get readAloudFromHere => 'यहाँ से ज़ोर से पढ़ें';
  @override
  String get readAloudStop => 'पढ़ना रोकें';
  @override
  String get readAloudPrevious => 'पिछला अनुच्छेद';
  @override
  String get readAloudNext => 'अगला अनुच्छेद';
  @override
  String get readAloudPause => 'रोकें';
  @override
  String get readAloudResume => 'फिर से शुरू करें';
  @override
  String readAloudSpeed(String speed) => 'गति $speed';
  @override
  String get readAloudSpeedTitle => 'गति';
  @override
  String get readAloudVoice => 'आवाज़';
  @override
  String get readAloudVoiceTitle => 'आवाज़ और गति';
  @override
  String readAloudVoiceNumber(int n) => 'आवाज़ $n';
  @override
  String get readAloudDefault => 'डिफ़ॉल्ट आवाज़';
  @override
  String get readAloudLanguage => 'भाषा';
  @override
  String get readAloudFromBook => 'किताब से';
  @override
  String get readAloudOnDevice => 'डिवाइस पर';
  @override
  String get readAloudNeedsNetwork => 'नेटवर्क चाहिए';
  @override
  String readAloudListen(String voice) => 'सुनें: $voice';
  @override
  String get readAloudSettings => 'टेक्स्ट-टू-स्पीच सेटिंग';
  @override
  String get readAloudBackToVoice => 'आवाज़ पर वापस जाएँ';
  @override
  String readAloudWhere(String chapter, int paragraph, int paragraphs) =>
      '$chapter · अनुच्छेद $paragraph/$paragraphs';
  @override
  String get readAloudPaused => 'रुका हुआ';
  @override
  String get readAloudDeviceVoice => 'डिवाइस की आवाज़';
  @override
  String readAloudNoVoiceTitle(String language) =>
      '$language के लिए कोई आवाज़ नहीं';
  @override
  String readAloudNoVoiceBody(String language) =>
      'यह किताब $language में है, लेकिन डिवाइस में इसके लिए कोई आवाज़ नहीं है। '
      'आप सिस्टम की टेक्स्ट-टू-स्पीच सेटिंग में एक आवाज़ इंस्टॉल कर सकते हैं, '
      'या इसे डिफ़ॉल्ट आवाज़ से पढ़वा सकते हैं।';
  @override
  String get readAloudUseDefault => 'डिफ़ॉल्ट आवाज़ इस्तेमाल करें';
  @override
  String get readAloudInstallVoice => 'आवाज़ इंस्टॉल करें';
  @override
  String get readAloudSample => 'यह आवाज़ ऐसे पढ़ती है।';
  @override
  String get readAloudChannel => 'ज़ोर से पढ़ना';

  // Settings: preview mode.
  // Settings: editor formatting.
  @override
  String get linkTypeTitle => 'लिंक का फ़ॉर्मेट';
  @override
  String get linkTypeSubtitle => 'एडिटर का लिंक बटन क्या डालता है';
  @override
  String get linkTypeWikilink => 'विकिलिंक';
  @override
  String get linkTypeMarkdown => 'Markdown';
  @override
  String get linkUpdateTitle =>
      'नाम बदलने या स्थानांतरित करने पर लिंक अपडेट करें';
  @override
  String get linkUpdateSubtitle =>
      'जिस नोट या फ़ोल्डर का नाम बदला गया या जिसे स्थानांतरित किया गया, उसकी '
      'ओर इशारा करने वाले लिंक का क्या होगा';
  @override
  String get linkUpdateAutomatic => 'अपने आप';
  @override
  String get linkUpdateAsk => 'हर बार पूछें';
  @override
  String get linkUpdateNever => 'कभी नहीं';
  @override
  String get linkUpdateAskTitle => 'लिंक अपडेट करें?';
  @override
  String linkUpdateAskBody(int notes) =>
      'स्थानांतरित की गई चीज़ से जुड़े नोट: $notes। क्या उनके लिंक अपडेट करें?';
  @override
  String get linkUpdateConfirm => 'अपडेट करें';
  @override
  String get linkUpdateKeep => 'जैसा है वैसा रहने दें';
  @override
  String get newItemLocationTitle => 'नए नोट्स और फ़ोल्डर यहाँ बनाएँ';
  @override
  String get newItemLocationRoot => 'लाइब्रेरी रूट';
  @override
  String get newItemLocationOpenNote => 'खुले नोट का फ़ोल्डर';
  @override
  String get indentWidthTitle => 'इंडेंट की चौड़ाई';
  @override
  String get indentWidthSubtitle =>
      'एडिटर में हर इंडेंट स्तर पर जोड़ी गई spaces';

  // Settings: language (T-L10N-04).
  @override
  String get languageTitle => 'भाषा';
  @override
  String get languageSubtitle => 'ऐप के अपने टेक्स्ट की भाषा';
  @override
  String get languageSystem => 'सिस्टम';
  @override
  String get weekStartTitle => 'सप्ताह का पहला दिन';
  @override
  String get weekStartSubtitle =>
      'कैलेंडर सप्ताह किस दिन से शुरू करते हैं। डिफ़ॉल्ट रूप से सिस्टम का; '
      'यहाँ चुना गया दिन लाइब्रेरी के हर डिवाइस पर लागू होता है।';
  @override
  String get weekStartSystem => 'सिस्टम';

  // List note kind (T-TK-02).
  @override
  String get listAddHint => 'एक आइटम जोड़ें';
  @override
  String get listAddTooltip => 'एक आइटम जोड़ें';
  @override
  String get listEmpty => 'अभी कोई आइटम नहीं';
  @override
  String get listDragHandleLabel => 'आइटम का क्रम बदलें';
  @override
  String get shoppingListName => 'खरीदारी सूची';
  @override
  String get checklistName => 'चेकलिस्ट';
  @override
  String get shoppingQuantityLabel => 'मात्रा';

  // Audio note kind (issue #56).
  @override
  String get audioEmpty => 'अभी कोई रिकॉर्डिंग नहीं';
  @override
  String get audioRecord => 'रिकॉर्ड करें';
  @override
  String get audioStop => 'रोकें';
  @override
  String get audioPlay => 'चलाएँ';
  @override
  String get audioDelete => 'रिकॉर्डिंग हटाएँ';
  @override
  String get audioImport => 'ऑडियो फ़ाइल आयात करें';
  @override
  String get audioRecording => 'रिकॉर्ड हो रहा है…';
  @override
  String get audioPermissionDenied =>
      'माइक्रोफ़ोन की अनुमति नहीं मिली — रिकॉर्डिंग के लिए यह ज़रूरी है।';
  @override
  String get newAudioNoteTitle => 'नया वॉइस नोट';
  @override
  String get newAudioNoteDefault => 'मेरी रिकॉर्डिंग';
  @override
  String get showAudioTooltip => 'रिकॉर्डिंग दिखाएँ';
  @override
  String get audioMessageHint => 'नोट लिखें…';
  @override
  String get audioSend => 'भेजें';
  @override
  String get audioRename => 'रिकॉर्डिंग का नाम बदलें';
  @override
  String get audioDescriptionHint => 'इस रिकॉर्डिंग का वर्णन करें…';
  @override
  String get audioEditDescription => 'वर्णन संपादित करें';
  @override
  String get audioCopyDescription => 'वर्णन कॉपी करें';
  @override
  String get audioDescriptionCopied => 'वर्णन कॉपी हो गया';
  @override
  String get audioDeleteNote => 'नोट हटाएँ';
  @override
  String get audioEditNote => 'नोट संपादित करें';
  @override
  String get audioPause => 'रोकें';
  @override
  String get audioSpeed => 'प्लेबैक गति';
  @override
  String get audioEditTitle => 'शीर्षक संपादित करें';
  @override
  String get audioTitleHint => 'इस रिकॉर्डिंग का शीर्षक…';
  @override
  String audioUntitled(int n) => 'रिकॉर्डिंग $n';
  @override
  String get audioMoreActions => 'और क्रियाएँ';
  @override
  String get audioDiscardRecording => 'रिकॉर्डिंग रद्द करें';
  @override
  String get audioPauseRecording => 'रिकॉर्डिंग रोकें';
  @override
  String get audioResumeRecording => 'रिकॉर्डिंग फिर शुरू करें';
  @override
  String get audioRecordingPaused => 'रुकी हुई';
  @override
  String get audioSavingRecording => 'सहेजा जा रहा है…';

  @override
  String get audioSlideUpToLock => 'लॉक करने के लिए ऊपर स्लाइड करें';
  @override
  String get audioPlayFailed => 'ऑडियो चलाया नहीं जा सका';

  // Launcher quick actions (T-SC-02), in the order they are published.
  @override
  String get shortcutQuickNote => 'क्विक नोट';
  @override
  String get trayOpen => 'Niman खोलें';
  @override
  String get trayQuit => 'बंद करें';
  @override
  String get closeToTrayTitle => 'ट्रे में बंद करें';
  @override
  String get closeToTraySubtitle =>
      'विंडो का × Niman को छिपा देता है और चलता छोड़ देता है, इसलिए रिमाइंडर '
      'आते रहते हैं। ट्रे मेन्यू से बाहर निकलें।';
  @override
  String get shortcutNewTodo => 'नया टू-डू';
  @override
  String get shortcutNewNote => 'नया नोट';
  @override
  String get shortcutNewList => 'नई सूची';
  @override
  String get shortcutNewAudio => 'नया वॉइस नोट';
  @override
  String get shortcutToggleSidebar => 'फ़ाइल ट्री दिखाएँ/छिपाएँ';
  @override
  String get shortcutCloseTab => 'मौजूदा नोट बंद करें';
  @override
  String get shortcutReopenTab => 'बंद टैब फिर से खोलें';
  @override
  String get shortcutNextTab => 'अगला खुला नोट';
  @override
  String get shortcutPreviousTab => 'पिछला खुला नोट';
  @override
  String get shortcutNoteBack => 'पीछे';
  @override
  String get shortcutNoteForward => 'आगे';
  @override
  String get shortcutEditorSection => 'एडिटर में';
  @override
  String get shortcutFormatSection => 'फ़ॉर्मैटिंग';
  @override
  String get shortcutCursorSection => 'कर्सर और चयन';
  @override
  String get cursorWordLeft => 'शब्द बाएँ';
  @override
  String get cursorWordRight => 'शब्द दाएँ';
  @override
  String get cursorRowStart => 'दिखाई गई पंक्ति की शुरुआत';
  @override
  String get cursorRowEnd => 'दिखाई गई पंक्ति का अंत';
  @override
  String get cursorLineStart => 'पंक्ति की शुरुआत';
  @override
  String get cursorLineEnd => 'पंक्ति का अंत';
  @override
  String get cursorNoteStart => 'नोट की शुरुआत';
  @override
  String get cursorNoteEnd => 'नोट का अंत';
  @override
  String get cursorParagraphUp => 'पिछला अनुच्छेद';
  @override
  String get cursorParagraphDown => 'अगला अनुच्छेद';
  @override
  String get cursorPageUp => 'पेज ऊपर';
  @override
  String get cursorPageDown => 'पेज नीचे';
  @override
  String get cursorDeleteWordBefore => 'पिछला शब्द हटाएँ';
  @override
  String get cursorDeleteWordAfter => 'अगला शब्द हटाएँ';
  @override
  String get cursorDeleteToLineStart => 'पंक्ति की शुरुआत तक हटाएँ';
  @override
  String get cursorDeleteToLineEnd => 'पंक्ति के अंत तक हटाएँ';
  @override
  String cursorSelect(String what) => 'चुनें: $what';
  @override
  String get shortcutFind => 'ढूँढें';
  @override
  String get shortcutReplace => 'ढूँढें और बदलें';
  @override
  String get shortcutSavingNote =>
      'बदलाव अपने-आप सहेजे जाते हैं: सहेजने का कोई शॉर्टकट नहीं है।';

  // Editor status bar.
  @override
  String get noteStatusLoading => 'लोड हो रहा है…';
  @override
  String get noteStatusSaving => 'सहेजा जा रहा है…';
  @override
  String get noteStatusUnsaved => 'सहेजा नहीं गया';
  @override
  String get noteStatusSaved => 'सहेजा गया';
  @override
  String get noteStatusError => 'त्रुटि';
  @override
  String get noteStatusSaveFailed => 'सहेजा नहीं गया · फिर कोशिश करें';
  @override
  String get noteSaveFailedSnack =>
      'यह नोट सहेजा नहीं जा सका। Niman फिर कोशिश करेगा।';
  @override
  String get noteStatusGone => 'डिस्क पर नहीं है · फिर से सहेजें';
  @override
  String get noteGoneSnack =>
      'यह नोट अब डिस्क पर नहीं है। इसका टेक्स्ट यहाँ सुरक्षित है — इसे '
      'फिर से सहेजने के लिए स्थिति पर टैप करें।';
  @override
  String noteHeldSaveFailed(String name) =>
      '"$name" सहेजा नहीं जा सका। इसका टेक्स्ट मेमोरी में सुरक्षित है।';
  @override
  String get noteChangedOnDisk =>
      'किसी दूसरे प्रोग्राम ने यह नोट बदला। वह संस्करण इतिहास में रखा गया है।';
  @override
  String get noteNotText =>
      'यह फ़ाइल टेक्स्ट नोट नहीं है, इसलिए Niman इसे यहाँ नहीं दिखा सकता।';
  @override
  String get noteReadAsWindows1252 =>
      'यह फ़ाइल UTF-8 में नहीं है, इसलिए इसे Windows-1252 के रूप में पढ़ा '
      'गया। सहेजने पर यह UTF-8 में लिखी जाएगी।';
  @override
  String get noteLoadFailed => 'यह नोट खोला नहीं जा सका।';
  @override
  String get noteLoadMissing => 'इस नोट की फ़ाइल अब डिस्क पर नहीं है।';
  @override
  String get noteLoadDenied => 'Niman को यह नोट पढ़ने की अनुमति नहीं है।';
  @override
  String get noteLoadLocked =>
      'कोई दूसरा प्रोग्राम इस नोट का उपयोग कर रहा है। थोड़ी देर बाद फिर कोशिश '
      'करें।';
  @override
  String wordCount(int count) => '$count शब्द';
  @override
  String wordGoalTooltip(int count, int goal) => 'शब्द लक्ष्य: $count / $goal';
  @override
  String get outlineTooltip => 'आउटलाइन';
  @override
  String get outlineNoHeadings => 'कोई हेडिंग नहीं';
  @override
  String get outlineNoTitle => '(बिना शीर्षक)';

  // Editor toolbar: one name per button.
  @override
  String get toolbarBold => 'बोल्ड';
  @override
  String get toolbarItalic => 'इटैलिक';
  @override
  String get toolbarStrikethrough => 'स्ट्राइक-थ्रू';

  @override
  String get toolbarHighlight => 'हाइलाइट';
  @override
  String get toolbarSuperscript => 'सुपरस्क्रिप्ट';
  @override
  String get toolbarUnderline => 'अंडरलाइन';
  @override
  String get toolbarLink => 'लिंक';
  @override
  String get toolbarCode => 'कोड ब्लॉक';
  @override
  String get toolbarImage => 'छवि डालें';
  @override
  String get toolbarTable => 'तालिका';

  @override
  String get toolbarColumns => 'स्तंभ';

  @override
  String get columnsLeft => 'बायाँ स्तंभ';

  @override
  String get columnsRight => 'दायाँ स्तंभ';
  @override
  String get tableRow => 'पंक्ति';
  @override
  String get tableColumn => 'स्तंभ';
  @override
  String get tableAddRowAbove => 'ऊपर पंक्ति जोड़ें';
  @override
  String get tableAddRowBelow => 'नीचे पंक्ति जोड़ें';
  @override
  String get tableMoveRowUp => 'पंक्ति ऊपर ले जाएँ';
  @override
  String get tableMoveRowDown => 'पंक्ति नीचे ले जाएँ';
  @override
  String get tableDuplicateRow => 'पंक्ति की प्रतिलिपि बनाएँ';
  @override
  String get tableDeleteRow => 'पंक्ति हटाएँ';
  @override
  String get tableAddColumnLeft => 'बाईं ओर स्तंभ जोड़ें';
  @override
  String get tableAddColumnRight => 'दाईं ओर स्तंभ जोड़ें';
  @override
  String get tableMoveColumnLeft => 'स्तंभ बाईं ओर ले जाएँ';
  @override
  String get tableMoveColumnRight => 'स्तंभ दाईं ओर ले जाएँ';
  @override
  String get tableAlignLeft => 'बाएँ संरेखित करें';
  @override
  String get tableAlignCenter => 'बीच में संरेखित करें';
  @override
  String get tableAlignRight => 'दाएँ संरेखित करें';
  @override
  String get tableDuplicateColumn => 'स्तंभ की प्रतिलिपि बनाएँ';
  @override
  String get tableDeleteColumn => 'स्तंभ हटाएँ';
  @override
  String get tableSortAscending => 'स्तंभ के अनुसार क्रमबद्ध करें (A → Z)';
  @override
  String get tableSortDescending => 'स्तंभ के अनुसार क्रमबद्ध करें (Z → A)';
  @override
  String get tableAddRow => 'पंक्ति जोड़ें';
  @override
  String get tableAddColumn => 'स्तंभ जोड़ें';
  @override
  String get cheatsheetTitle => 'Markdown चीटशीट';
  @override
  String get cheatsheetCopy => 'कॉपी करें';
  @override
  String get cheatsheetCopied => 'कॉपी हो गया';
  @override
  String get copyCode => 'कोड कॉपी करें';
  @override
  String get codeCopied => 'कोड कॉपी हो गया';
  @override
  String get cheatsheetInsert => 'नोट में डालें';
  @override
  String get cheatHeadings => 'शीर्षक';
  @override
  String get cheatEmphasis => 'बोल्ड, इटैलिक, स्ट्राइकथ्रू';
  @override
  String get cheatHtmlFormats => 'अंडरलाइन, सुपरस्क्रिप्ट, सबस्क्रिप्ट';
  @override
  String get cheatLists => 'सूचियाँ';
  @override
  String get cheatChecklists => 'चेकलिस्ट';
  @override
  String get cheatQuotes => 'उद्धरण';

  @override
  String get cheatCallouts => 'कॉलआउट';
  @override
  String get cheatLinks => 'लिंक';
  @override
  String get cheatWikilinks => 'नोट्स के लिंक';
  @override
  String get cheatEmbeds => 'चित्र और एम्बेड';
  @override
  String get cheatTags => 'टैग';
  @override
  String get cheatInlineCode => 'वाक्य में कोड';
  @override
  String get cheatCodeBlocks => 'कोड ब्लॉक';
  @override
  String get cheatMath => 'गणित';
  @override
  String get cheatTables => 'तालिकाएँ';

  @override
  String get cheatColumns => 'स्तंभ';
  @override
  String get cheatFootnotes => 'फ़ुटनोट';
  @override
  String get cheatRule => 'क्षैतिज रेखा';
  @override
  String get cheatFrontmatter => 'Frontmatter';
  @override
  String get cheatEpubMetadata => 'EPUB मेटाडेटा';
  @override
  String get cheatTemplates => 'टेम्पलेट प्लेसहोल्डर';
  @override
  String get menuAddLink => 'लिंक जोड़ें';
  @override
  String get menuAddExternalLink => 'बाहरी लिंक जोड़ें';
  @override
  String get menuOpenLink => 'लिंक खोलें';
  @override
  String get menuCopyLink => 'लिंक कॉपी करें';
  @override
  String get menuFormat => 'फ़ॉर्मैट';
  @override
  String get menuParagraph => 'अनुच्छेद';
  @override
  String get menuInsert => 'डालें';
  @override
  String get menuBody => 'सामान्य पाठ';
  @override
  String get formatSubscript => 'सबस्क्रिप्ट';
  @override
  String get formatInlineCode => 'कोड';
  @override
  String get insertFootnote => 'फ़ुटनोट';
  @override
  String get insertCallout => 'कॉलआउट';
  @override
  String get insertRule => 'क्षैतिज रेखा';
  @override
  String get insertCodeBlock => 'कोड ब्लॉक';
  @override
  String get insertMathBlock => 'गणित ब्लॉक';
  @override
  String get menuHeadingWord => 'शीर्षक';
  @override
  String get toolbarHeading => 'हेडिंग';
  @override
  String get toolbarList => 'सूची';
  @override
  String get toolbarOrderedList => 'क्रमांकित सूची';
  @override
  String get toolbarChecklist => 'चेकलिस्ट';
  @override
  String get toolbarQuote => 'उद्धरण';
  @override
  String get toolbarIndent => 'इंडेंट बढ़ाएँ';
  @override
  String get toolbarOutdent => 'इंडेंट घटाएँ';

  // Editor tools (#136): the Tools button, the sheet it opens, and
  // the list count that is the first tool in it.
  @override
  String get toolbarTools => 'उपकरण';
  @override
  String get formatPanelOpen => 'फ़ॉर्मेट पैनल';
  @override
  String get toolbarInlineMath => 'इनलाइन गणित सूत्र';
  @override
  String get toolbarEmbedNote => 'नोट एम्बेड करें';
  @override
  String get formatPanelBack => 'कीबोर्ड पर वापस';
  @override
  String get formatPanelBody => 'पाठ';
  @override
  String get formatPanelImage => 'छवि';
  @override
  String get formatPanelNoImage =>
      'लाइब्रेरी से बाहर छवि को कॉपी करने की कोई जगह नहीं है';
  @override
  String get editorToolsTitle => 'संपादक उपकरण';
  @override
  String get toolCountListTitle => 'सूची गिनें';
  @override
  String get toolCountListSubtitle =>
      'पंक्तियाँ जो सूचीबद्ध करती हैं उसका योग, चेकलिस्ट के रूप में';
  @override
  String get toolCountListNeedsList =>
      'इस नोट में गिनने के लिए कोई सूची नहीं है';
  @override
  String get tallySourceLabel => 'सूची';
  @override
  String get tallyCutLabel => 'हर पंक्ति को ऐसे पढ़ें';
  @override
  String get tallyCutDash => 'नाम - मान';
  @override
  String get tallyCutColon => 'नाम: मान';
  @override
  String get tallyCutCommas => 'अल्पविराम से अलग किए मान';
  @override
  String get tallyCutWhole => 'पूरी पंक्ति, एक ही मान के रूप में';
  @override
  String get tallySortLabel => 'क्रम';
  @override
  String get tallySortCount => 'सबसे अधिक पहले';
  @override
  String get tallySortAlphabetical => 'वर्णानुक्रम';
  @override
  String get tallySortFirstSeen => 'सूची के क्रम में';
  @override
  String get tallyInsert => 'डालें';
  @override
  String get tallyUpdate => 'अपडेट करें';
  @override
  String get tallyNothingToCount => 'यहाँ गिनने के लिए कुछ नहीं है';
  @override
  String get headingDialogTitle => 'हेडिंग स्तर';

  // Toolbar settings (T-TB-05).
  @override
  String get toolbarSettingsTitle => 'एडिटर टूलबार';
  @override
  String get toolbarSettingsHint =>
      'क्रम बदलने के लिए खींचें; आँख बटन दिखाती या छिपाती है।';
  @override
  String get toolbarShowButton => 'दिखाएँ';
  @override
  String get toolbarHideButton => 'छिपाएँ';
  @override
  String get toolbarResetOrder => 'डिफ़ॉल्ट वापस करें';

  // Preview switch (phone mode).
  @override
  String get showPreviewTooltip => 'पूर्वावलोकन दिखाएँ';
  @override
  String get showEditorTooltip => 'एडिटर दिखाएँ';
  @override
  String get noteModeEdit => 'संपादन';
  @override
  String get noteModeRead => 'पढ़ना';
  // Raw-HTML table fallback.

  // Search (T-M3-05).
  @override
  String get searchHint => 'नोट्स में खोजें';
  @override
  String get searchModeWords => 'शब्द';
  @override
  String get searchModeContains => 'सामिल है';
  @override
  String get searchEmptyHint =>
      'लाइब्रेरी में खोजने के लिए लिखें। #टैग, in:फ़ोल्डर या status:draft जैसे '
      'फ़िल्टर जोड़ें; ? बटन सिंटैक्स दिखाता है';
  @override
  String get searchTooShortHint => 'कम से कम 2 अक्षर टाइप करें';
  @override
  String get searchBooksTitle => 'PDF और पुस्तकों के अंदर खोजें';
  @override
  String get searchBooksSubtitle =>
      'लाइब्रेरी के PDF और EPUB का टेक्स्ट पृष्ठभूमि में पढ़ता है, '
      'ताकि खोज उसे ढूँढ सके। इसमें मिनटों से घंटों तक लगते हैं, और '
      'शब्द केवल इसी डिवाइस पर एक फ़ाइल में रखे जाते हैं।';
  @override
  String searchBooksProgress(int done, int total) =>
      'पढ़ी गई पुस्तकें: $done / $total';
  @override
  String searchBooksUnreadable(int count) => 'पढ़ी नहीं जा सकीं: $count';
  @override
  String get searchBooksNone => 'लाइब्रेरी में कोई PDF या EPUB नहीं है';
  @override
  String get searchNoMatches => 'कोई मेल नहीं';
  @override
  String get searchLoadMore => 'और दिखाएँ';
  @override
  String get searchFiltersTooltip => 'फ़िल्टर';
  @override
  String get searchFilterTag => 'टैग';
  @override
  String get searchFilterFolder => 'फ़ोल्डर';
  @override
  String get searchFilterModifiedSince => 'इसके बाद बदला गया';
  @override
  String get searchFilterModifiedBefore => 'इससे पहले बदला गया';
  @override
  String get searchFilterCreatedSince => 'इसके बाद बनाया गया';
  @override
  String get searchFilterCreatedBefore => 'इससे पहले बनाया गया';
  @override
  String get searchFilterHasLinks => 'लिंक हैं';
  @override
  String get searchFilterHasTasks => 'बाकी कार्य हैं';
  @override
  String get searchFilterType => 'नोट का प्रकार';
  @override
  String get searchFilterLinksTo => 'इससे लिंक करता है';
  @override
  String get searchOrderRelevance => 'प्रासंगिकता';
  @override
  String get searchHelpTitle => 'खोज का सिंटैक्स';
  @override
  String get searchHelpWords =>
      'दोनों शब्द; आख़िरी शब्द की शुरुआत के रूप में भी';
  @override
  String get searchHelpPhrase => 'ठीक वही वाक्यांश';
  @override
  String get searchHelpNot => 'इस शब्द के बिना';
  @override
  String get searchHelpOr => 'इनमें से कोई एक (OR बड़े अक्षरों में)';
  @override
  String get searchHelpTag => 'यह टैग है';
  @override
  String get searchHelpField => 'फ्रंटमैटर फ़ील्ड (status = draft भी चलता है)';
  @override
  String get searchHelpFolder => 'फ़ोल्डर के अंदर';
  @override
  String get searchHelpDates =>
      'बदला या बनाया गया: वर्ष, महीना या दिन, > < >= <= के साथ';
  @override
  String get searchHelpCompare =>
      'किसी गुण की संख्या या तारीख के अनुसार नोट, 18..30 भी';
  @override
  String get searchHelpSort =>
      'किसी गुण के क्रम में; ऋण चिह्न के साथ सबसे बड़े पहले';
  @override
  String get searchHelpLinks => 'दूसरे नोट का लिंक है';
  @override
  String get searchHelpType => 'उस प्रकार के नोट';
  @override
  String get searchHelpLinksTo => 'इस नोट से लिंक करने वाले नोट';
  @override
  String get searchHelpNotes =>
      'OR दो शब्दों या दो फ़िल्टरों को जोड़ता है; शब्द और फ़िल्टर के बीच यह '
      'केवल शब्द OR है।';
  @override
  String get searchInFolderAction => 'इस फ़ोल्डर में खोजें';
  @override
  String get searchRecentTitle => 'हाल की खोजें';
  @override
  String get searchSavedTitle => 'सहेजी गई खोजें';
  @override
  String get searchRemoveRecent => 'हाल की खोजों से हटाएँ';
  @override
  String get searchSaveQuery => 'यह खोज सहेजें';
  @override
  String get searchUnsaveQuery => 'सहेजी गई खोजों से हटाएँ';
  @override
  String get searchSavedMoveToTop => 'सबसे ऊपर ले जाएँ';
  @override
  String get searchStop => 'रोकें';
  @override
  String searchScanning(int scanned, int total) =>
      'खोज रहे हैं… $scanned / $total नोट';
  @override
  String searchShowingFirst(int shown, int total) =>
      '$total में से पहले $shown दिखाए जा रहे हैं';
  @override
  String searchTasksAndEvents(int count) => 'कार्य और ईवेंट · $count';
  @override
  String searchInBooks(int count) => 'पुस्तकों में · $count';
  @override
  String searchBookPage(String page) => 'पृष्ठ $page';
  @override
  String searchNotes(int count) => 'नोट्स · $count';
  @override
  String searchMatches(int count) => '$count मिलान';
  @override
  String searchMatchesAtLeast(int count) => '$count+ मिलान';
  @override
  String get searchMatchesFurther => 'आगे और मिलान';
  @override
  String get searchLookingInIndex => 'इंडेक्स के शब्दों में खोज रहे हैं…';
  @override
  String get searchInsideWords =>
      'कोई पूरा शब्द नहीं मिला — शब्दों के अंदर के मिलान दिखाए जा रहे हैं';
  @override
  String get searchNoWholeWords => 'कोई पूरा शब्द नहीं मिला';
  @override
  String get searchInsideWordsScan => 'शब्दों के अंदर खोजें (सभी नोट पढ़ता है)';
  @override
  String searchDidYouMean(String text) => 'क्या आपका मतलब $text था?';
  @override
  String searchGoal(String scope) => '$scope का लक्ष्य';

  // Replace (T-M3-10).
  @override
  String get replaceTooltip => 'बदलें…';
  @override
  String get replaceInNoteAction => 'इस नोट में बदलें…';
  @override
  String get replaceInThisNote => 'इस नोट में बदलें';
  @override
  String get replaceWithLabel => 'इससे बदलें';
  @override
  String get replaceCaseSensitive => 'केस-सांवेदनशील';
  @override
  String get replaceWholeWordsHint =>
      'सिर्फ़ पूरे शब्द के ठीक-ठीक मेल बदले जाएँगे';
  @override
  String get replaceConfirm => 'बदलें';
  @override
  String get replaceCancel => 'बंद करें';
  @override
  String get replaceUnavailable => 'अभी बदलना उपलब्ध नहीं है';

  // Replace in Contains mode and with a regular expression (#1463).
  @override
  String get replaceContainsHint =>
      'पाठ की हर उपस्थिति बदली जाती है, शब्दों के भीतर भी';
  @override
  String get replaceRegexHint =>
      r'व्यंजक एक-एक पंक्ति में पढ़ा जाता है; $1 एक समूह डालता है';
  @override
  String replaceRegexInvalid(String message) => 'मान्य व्यंजक नहीं: $message';

  @override
  String get replaceRegexEmpty =>
      'व्यंजक किसी भी पाठ से मेल न खाए तो हर जगह बदलाव करेगा: इसे किसी पाठ से '
      'मेल खाने वाला बनाएँ';
  @override
  String replaceScopeCapped(int count) =>
      'मिले पहले $count नोट में: पूर्वावलोकन वहीं रुकता है, बदलाव हर नोट तक '
      'पहुँचता है';
  // Editor find & replace.
  @override
  String get findInNoteTooltip => 'नोट में खोजें';
  @override
  String get editorFindHint => 'खोजें';
  @override
  String get editorReplaceHint => 'बदलें';
  @override
  String get editorFindCaseTooltip => 'केस-सांवेदनशील';
  @override
  String get editorFindWholeWordTooltip => 'पूरा शब्द';
  @override
  String get editorFindRegexTooltip => 'रेगुलर एक्सप्रेशन';
  @override
  String get editorFindInSelectionTooltip => 'चयन में';
  @override
  String get editorFindPreserveCaseTooltip => 'केस बनाए रखें';
  @override
  String get editorFindInvalidPattern => 'अमान्य पैटर्न';
  @override
  String get editorFindPreviousTooltip => 'पिछला मेल';
  @override
  String get editorFindNextTooltip => 'अगला मेल';
  @override
  String get editorFindCloseTooltip => 'खोज बंद करें';
  @override
  String get readerFindListTooltip => 'सभी मिलान';
  @override
  String get readerContentsFilter => 'शीर्षक फ़िल्टर करें';
  @override
  String get editorFindReplaceModeTooltip => 'बदलाव मोड';
  @override
  String get editorReplaceOneTooltip => 'यह मेल बदलें';
  @override
  String get editorReplaceAllTooltip => 'सब बदलें';

  // Tags (T-M3-06).
  @override
  String get openTagsTooltip => 'टैग';
  @override
  String get tagsTitle => 'टैग';
  @override
  String get tagsEmpty => 'अभी कोई टैग नहीं — #tag या फ़्रंटमैटर टैग जोड़ें';
  @override
  String get tagsBackTooltip => 'खोज पर वापस';
  @override
  String get tagsNotesEmpty => 'इस टैग वाला कोई नोट नहीं';
  @override
  String tagsNotesCapped(int limit) =>
      'सिर्फ़ पहले $limit सूचीबद्ध हैं — संकुचित करने के लिए टैग खोजें';

  // Renaming and merging a tag (#1459).
  @override
  String get tagRenameTitle => 'टैग का नाम बदलें';
  @override
  String get tagRenameField => 'नया नाम';
  @override
  String tagRenameCount(int notes) => '$notes नोट फिर से लिखे जाएँगे';
  @override
  String tagRenameMerge(String tag) =>
      '#$tag पहले से मौजूद है: दोनों टैग मिला दिए जाएँगे';
  @override
  String get tagRenameMergeAction => 'मिलाएँ';
  @override
  String get tagRenameInvalid =>
      'टैग अक्षरों, अंकों, _ और - से बनता है, हिस्सों के बीच /';
  @override
  String tagRenameDone(String tag, int notes) =>
      '$notes नोट में नाम बदलकर #$tag किया गया';
  @override
  String tagRenameFailed(int failed) => ' ($failed नहीं लिखे जा सके)';

  // Following a renamed heading in the links to it (#1460).
  @override
  String headingLinksOffer(String from, String to, int notes) =>
      'शीर्षक "$from" अब "$to" है: $notes नोट में लिंक अपडेट करें?';
  @override
  String headingLinksOfferMany(int headings, int notes) =>
      '$headings शीर्षकों के नाम बदले गए: $notes नोट में लिंक अपडेट करें?';
  @override
  String get headingLinksUpdate => 'लिंक अपडेट करें';
  @override
  String headingLinksDone(int notes) => '$notes नोट में लिंक अपडेट हुए';

  // Unlinked mentions of a note (#1461).
  @override
  String get unlinkedMentionsTitle => 'बिना लिंक के उल्लेख';
  @override
  String get unlinkedMentionsEmpty =>
      'कोई अन्य नोट इसे बिना लिंक के नहीं बताता';
  @override
  String get unlinkedMentionsLink => 'लिंक करें';

  // Link navigation (T-M3-07).
  @override
  String get unresolvedLinkTitle => 'लिंक नहीं मिला';
  @override
  String get headingNotFoundTitle => 'हेडिंग नहीं मिली';
  @override
  String get blockNotFoundTitle => 'ब्लॉक नहीं मिला';
  @override
  String get ambiguousLinkTitle => 'कई नोट्स मेल खाते हैं';
  @override
  String get linksToNoteTitle => 'इस नोट के लिंक';
  @override
  String get linksToNoteEmpty => 'अभी कोई नोट यहाँ लिंक नहीं करता';
  @override
  String get linksToNoteEmbed => 'एम्बेड';
  @override
  String get linksToNoteFurther => 'आगे उल्लेख है';
  @override
  String linksUpdating(int done, int total) =>
      'लिंक अपडेट हो रहे हैं: $total में से $done';
  @override
  String get openLinkFailed => 'लिंक नहीं खोला जा सका';

  // Dead-link note creation (issue #78).
  @override
  String get missingNoteDialogTitle => 'नोट मौजूद नहीं है';
  @override
  String missingNoteDialogBody(String path) => 'क्या "$path" बनाना है?';

  // Task lists (T-TD-04).
  @override
  String get todoDone => 'पूरे';

  // Filter row + sheet (T-TDM-03).
  @override
  String get todoAllDates => 'सभी तारीख़ें';
  @override
  String get todoFilter => 'छानें';
  @override
  String get todoNoTokens => 'इस सूची में कोई टोकन नहीं';
  @override
  String get todoEmptyOpen => 'अभी कोई बाकी कार्य नहीं';
  @override
  String get todoEmptyFiltered => 'कोई कार्य मेल नहीं खाता';
  @override
  String get todoTitle => 'कार्य';
  @override
  String get todoAddTooltip => 'कार्य जोड़ें';

  // The todo.txt format help (T-TD-08).
  @override
  String get todoHelpTitle => 'todo.txt फ़ॉर्मेट';
  @override
  String get todoHelpTooltip => 'फ़ॉर्मेट मदद';
  @override
  String get todoHelpIntro =>
      'आपके कार्य एक सादा टेक्स्ट फ़ाइल हैं, एक पंक्ति पर एक कार्य। Niman '
      'सिंटैक्स आपके लिए लिखता है, पर कुछ छिपा नहीं है: आप किसी भी '
      'एडिटर में फ़ाइल बदल सकते हैं और Niman उसे दोबारा पढ़ लेगा।';
  @override
  String get todoHelpFilesTitle => 'दो फ़ाइलें';
  @override
  String get todoHelpFilesBody =>
      'बाकी कार्य आपकी लाइब्रेरी के रूट में todo.txt में रहते हैं। '
      'कोई पूरा करने पर उसकी पंक्ति done.txt में चली जाती है, ताकि '
      'todo.txt छोटी रहे। अगर पूरी पंक्ति वापस todo.txt में आए, तो Niman '
      'अगली पढ़ाई पर उसे संग्रहीत कर देगा।';
  @override
  String get todoHelpLineTitle => 'एक पंक्ति का ढाँचा';
  @override
  String get todoHelpLineBody =>
      'वर्णन से पहले सब वैकल्पिक है और इसी क्रम में आता है:';
  @override
  String get todoHelpDoneBody =>
      'कार्य को पूरा चिह्नित करता है। चेकबॉक्स चुनने पर Niman यह जोड़ता है।';
  @override
  String get todoHelpPriority => '(A) से (Z) तक';
  @override
  String get todoHelpPriorityBody =>
      'प्राथमिकता। A सबसे ऊपर। सूची में बैज के रूप में दिखती है।';
  @override
  String get todoHelpDatesBody =>
      'पूरा करने की तारीख़, फिर बनने की तारीख़। सिर्फ़ एक तारीख़ हो तो वह '
      'बनने की है, जब तक कि पंक्ति x से शुरू न हो।';
  @override
  String get todoHelpTokensTitle => 'प्रोजेक्ट, संदर्भ और टैग';
  @override
  String get todoHelpTokensBody =>
      'वर्णन के किसी भी जगह, इनमें से किसी प्रेफ़िक्स वाला शब्द चिप बन जाता '
      'है जिससे आप छान सकते हैं। कुछ पहले से तय नहीं है: टोकन तभी बनता '
      'है जब आप उसे लिखते हैं।';
  @override
  String get todoHelpProjectBody =>
      'कार्य किसका हिस्सा है, जैसे +रसोई या +प्रबंध-thesis।';
  @override
  String get todoHelpContextBody => 'कहाँ या कैसे करेंगे, जैसे +घर या +कॉल्स।';
  @override
  String get todoHelpHashtagBody => 'खुला लेबल, जो बचे जो बाकी दो न पकड़ते।';
  @override
  String get todoHelpTagsTitle => 'तारीख़ें और रिमाइंडर';
  @override
  String get todoHelpTagsBody =>
      'ये key:value टैग हैं। Niman कार्य-डायलॉग से इन्हें लिखता है और पंक्ति '
      'में जहाँ भी हों पढ़ता है।';
  @override
  String get todoHelpDueBody =>
      'समय-सीमा वाली तारीख़। रंगीन बैज और तारीख़-छँटाई चलाती है।';
  @override
  String get todoHelpRemBody =>
      'नोटिफ़िकेशन कब भेजना है, आपकी स्थानीय समय में। स्क्रीन बंद और ऐप '
      'बंद होते हुए भी चलता है।';
  @override
  String get todoHelpRemDesktop =>
      'डेस्कटॉप पर Niman के चलने की ज़रूरत होती है जब समय आए: रिमाइंडर '
      'ऐप खुला रहने पर दिखता है, और बंद होने पर कुछ नहीं चलता।';
  @override
  String get todoHelpOtherBody =>
      'ठीक वैसे ही रखा जाता है जैसे लिखा गया, ताकि दूसरे todo.txt ऐपों के '
      'टैग यात्रा में बचें। Niman इन पर कुछ नहीं करता, rec: समेत: एक '
      'बार-बार आने वाला कार्य अभी दोहराया नहीं जाता।';
  @override
  String get todoHelpEditTitle => 'Niman के बाहर संपादन';
  @override
  String get todoHelpEditBody =>
      'जो कार्य आपने न छुआ है वह byte-दर-byte वापस लिखा जाता है, अजीब '
      'spaces समेत। एक पंक्ति बदलें और Niman सिर्फ़ उसे मानक रूप में '
      'दोबारा लिखता है, बाकी फ़ाइल को छुड़ता है।';

  // Task dialog (T-TD-06).
  @override
  String get todoAddTitle => 'कार्य जोड़ें';
  @override
  String get todoEditTitle => 'कार्य संपादित करें';
  @override
  String get todoDescriptionHint => 'वर्णन';
  @override
  String get todoCancel => 'रद्द करें';
  @override
  String get todoSave => 'सहेजें';
  @override
  String get todoEditAction => 'संपादित करें';
  @override
  String get todoDeleteAction => 'हटाएँ';
  @override
  String get todoSetDue => 'नियत तिथि तय करें';
  @override
  String get todoDueTomorrow => 'कल';
  @override
  String get todoDueNextWeek => 'अगले सप्ताह';
  @override
  String get todoPickDate => 'तिथि चुनें…';
  @override
  String get todoQuickAddHint => 'कार्य जोड़ें — +परियोजना @संदर्भ due:';

  // Task filters (T-TD-05).
  @override
  String get todoDueOverdue => 'मौत-देर';
  @override
  String get todoDueToday => 'आज';
  @override
  String get todoDueNext7 => 'अगले 7 दिन';
  @override
  String get todoDueNoDate => 'बिना तारीख़';
  @override
  String get todoSectionLater => 'बाद में';
  @override
  String todoSectionPriority(String letter) => 'प्राथमिकता $letter';
  @override
  String get todoSectionNoPriority => 'कोई प्राथमिकता नहीं';
  @override
  String get todoClearFilters => 'साफ़ करें';
  @override
  String todoFilteredCount(int shown, int total) => '$total में से $shown';
  @override
  String todoFilterActive(int count) => 'छानें · $count';
  @override
  String todoDoneOn(String date) => 'पूरा हुआ $date';
  @override
  String get todoRowDue => 'समय-सीमा';
  @override
  String get todoRowDueToday => 'आज की समय-सीमा';
  @override
  String get todoSortTooltip => 'क्रम बदलें';
  @override
  String get todoSortDue => 'समय-सीमा की तारीख़';
  @override
  String get todoSortPriority => 'प्राथमिकता';
  @override
  String get todoSortCreation => 'बनने की तारीख़';

  // Task dialog pickers (T-TD-06).
  @override
  String get todoNoPriorityShort => 'कोई नहीं';
  @override
  String get todoMorePriorities => 'और…';
  @override
  String get todoPriorityTitle => 'प्राथमिकता';
  @override
  String get todoNoDueDate => 'बिना समय-सीमा';
  @override
  String get todoNoReminder => 'बिना रिमाइंडर';
  @override
  String get todoAddProject => '+ प्रोजेक्ट';
  @override
  String get todoAddContext => '@ संदर्भ';
  @override
  String get todoAddHashtag => '# टैग';
  @override
  String get todoColumnProjects => 'प्रोजेक्ट';
  @override
  String get todoColumnContexts => 'संदर्भ';
  @override
  String get todoColumnTags => 'टैग';

  // Task reminders (T-TD-07).
  @override
  String get todoReminderChannel => 'कार्य-रिमाइंडर';
  @override
  String get todoReminderChannelDescription =>
      'रिमाइंडर-समय वाले कार्यों के लिए तय अलर्ट।';
  @override
  String get todoReminderBody => 'कार्य-रिमाइंडर';
  @override
  String get todoReminderFallbackTitle => 'कार्य-रिमाइंडर';
  @override
  String get todoReminderBlocked =>
      'नोटिफ़िकेशन बंद हैं, इसलिए रिमाइंडर नहीं दिखेंगे।';
  @override
  String get todoReminderBattery =>
      'Niman के लिए बैटरी-उपचयन चालू है। सिस्टम ऐप को सोने दे सकता है '
      'और बाकी रिमाइंडर गँवा सकता है।';
  @override
  String get todoReminderInexact =>
      'यह डिवाइस सटीक घंटी नहीं मानता, इसलिए स्क्रीन बंद होने पर '
      'रिमाइंडर कुछ मिनट देर से आ सकता है।';
  @override
  String get reminderShowTokensTitle => 'रिमाइंडर नोटिफ़िकेशन में टैग';
  @override
  String get reminderShowTokensSubtitle =>
      'सूचना में +प्रोजेक्ट, @संदर्भ और #टैग रखता है। बंद होने पर केवल कार्य '
      'का टेक्स्ट।';
  @override
  String get todoReminderFixAction => 'सेटिंग खोलें';
  @override
  String get todoReminderDismissAction => 'हटाएँ';
  @override
  String get todoReminderDue => 'समय-सीमा';

  // Actions and buttons shared by the dialogs (T-L10N-06).
  @override
  String get actionOk => 'ठीक है';
  @override
  String get actionCancel => 'रद्द करें';
  @override
  String get actionDownload => 'डाउनलोड करें';
  @override
  String get actionCreate => 'बनाएँ';
  @override
  String get actionNew => 'नया';
  @override
  String get actionSave => 'सहेजें';
  @override
  String get actionClear => 'खाली करें';
  @override
  String get actionChoose => 'चुनें';
  @override
  String get actionDelete => 'हटाएँ';
  @override
  String get actionRename => 'नाम बदलें';
  @override
  String get renameNameInvalid =>
      'नाम में ऐसा वर्ण है जिसे फ़ाइल सिस्टम स्वीकार नहीं करता।';
  @override
  String renameNameTaken(String name) => 'इस फ़ोल्डर में पहले से “$name” है।';
  @override
  String get actionMove => 'स्थानांतरित करें';
  @override
  String get actionDuplicate => 'प्रतिलिपि बनाएँ';
  @override
  String get saveAndClose => 'सहेजकर बंद करें';
  @override
  String get closeUnsavedTitle => 'बिना सहेजे बदलाव';
  @override
  String closeUnsavedBody(List<String> names) {
    if (names.length == 1) {
      return '«${names.first}» में अभी सहेजे न गए बदलाव हैं। '
          'बंद करने से पहले सहेजें?';
    }
    return '$names.length नोट्स में अभी सहेजे न गए बदलाव हैं। '
        'बंद करने से पहले सहेजें?';
  }

  @override
  String get closeSaveFailed => 'सहेजा नहीं जा सका; अभी भी खुला है।';
  @override
  String get actionRestore => 'पुनर्स्थापित करें';
  @override
  String get actionEmpty => 'खाली करें';

  // The shell: app bar, tabs and tree actions.
  @override
  String get hideSidebarTooltip => 'साइडबार छिपाएँ';
  @override
  String get showSidebarTooltip => 'साइडबार दिखाएँ';
  @override
  String get windowMinimizeTooltip => 'न्यूनतम करें';
  @override
  String get windowMaximizeTooltip => 'अधिकतम करें';
  @override
  String get windowRestoreTooltip => 'पुनर्स्थापित करें';
  @override
  String get windowCloseTooltip => 'बंद करें';
  @override
  String get tabFiles => 'नोट';
  @override
  String get tabSearch => 'खोज';
  @override
  String get tabSettings => 'सेटिंग';
  @override
  String get quickNoteTitle => 'क्विक नोट';
  @override
  String get treeEmpty => 'अभी कोई नोट नहीं';
  @override
  String get railHidePlace => 'बार से छिपाएँ';
  @override
  String get emptyLibraryTitle => 'यहाँ अभी कुछ नहीं है';
  @override
  String get emptyLibraryBody =>
      'हर नोट आपके चुने फ़ोल्डर में एक Markdown फ़ाइल है।';
  @override
  String get emptyLibraryWrite => 'पहला नोट लिखें';
  @override
  String get emptyLibraryWriteHint => 'नाम दें और लिखना शुरू करें';
  @override
  String get emptyLibraryImportFolderHint => 'Obsidian वॉल्ट भी';
  @override
  String get emptyLibraryImportNotion => 'Notion से आयात करें';
  @override
  String get emptyLibraryImportNotionHint => 'निर्यात की गई फ़ाइल से';
  @override
  String get selectANote => 'एक नोट चुनें';
  @override
  String get showListTooltip => 'सूची दिखाएँ';
  @override
  String get editRawTooltip => 'कच्चा संपादित करें';

  @override
  String get sortLastModified => 'अंतिम संशोधन';

  @override
  String get sortDateCreated => 'निर्माण दिनांक';

  @override
  String get sortSize => 'आकार';

  @override
  String get sortAscending => 'आरोही';

  @override
  String get sortDescending => 'अवरोही';
  @override
  String get viewList => 'सूची';
  @override
  String get viewGrid => 'ग्रिड';
  @override
  String get viewGroup => 'दृश्य';
  @override
  String get folderUpTooltip => 'ऊपर (Alt+ऊपर)';
  @override
  String get breadcrumbMoreTooltip => 'और फ़ोल्डर';
  @override
  String get libraryCrumb => 'लाइब्रेरी';
  @override
  String folderEmpty(String name) => '$name में अभी कुछ नहीं है';
  @override
  String get folderEmptyHint => 'यहाँ नोट या फ़ोल्डर बनाने के लिए + दबाएँ।';
  @override
  String get newNoteTitle => 'नया नोट';
  @override
  String get newItemTooltip => 'नया';
  @override
  String get closeMenuTooltip => 'बंद करें';
  @override
  String get shellActionFailed => 'यह कार्रवाई पूरी नहीं हो सकी';
  @override
  String get newFolderTitle => 'नया फ़ोल्डर';
  @override
  String get newNoteSameFolder => 'उसी फ़ोल्डर में नया नोट';
  @override
  String get newFromTemplateSameFolder => 'उसी फ़ोल्डर में टेम्पलेट से नया';
  @override
  String trashOriginalPath(String path) => 'यहाँ था: $path';
  @override
  String get trashOriginalRoot => 'लाइब्रेरी के रूट में था';
  @override
  String trashItemCount(int count) => count == 1
      ? '1 \u0906\u0907\u091f\u092e'
      : '$count \u0906\u0907\u091f\u092e';
  @override
  String get newNoteHere => 'यहाँ नया नोट';
  @override
  String get newAudioNoteHere => 'यहाँ नया वॉइस नोट';
  @override
  String get newSlidesHere => 'यहाँ नई प्रस्तुति';
  @override
  String get newFlashcardsHere => 'यहाँ नए फ़्लैशकार्ड';
  @override
  String get newFolderHere => 'यहाँ नया फ़ोल्डर';
  @override
  String get newListNoteTitle => 'नया सूची-नोट';
  @override
  String get newListNoteDefault => 'मेरी सूची';
  @override
  String get setAsQuickNote => 'क्विक नोट बनाएँ';
  @override
  String get currentQuickNote => 'मौजूदा क्विक नोट';
  @override
  String pinnedSectionCount(int count) => 'पिन्ड · $count';
  @override
  String get templateFolderTitle => 'टेम्पलेट फ़ोल्डर';
  @override
  String get newFromTemplateTitle => 'टेम्पलेट से नया';
  @override
  String get newFromTemplateHere => 'यहाँ टेम्पलेट से नया';
  @override
  String get templateOpenFailed => 'टेम्पलेट खोला नहीं जा सका';
  @override
  String get templateFormTitle => 'टेम्पलेट भरें';
  @override
  String get templateFormBacklink => 'लिंक वाला';
  @override
  String get templateFormNoNote => 'कोई नोट नहीं';
  @override
  String get templateFormPickNote => 'नोट चुनें';

  // The template placeholder reference (T-TPL-08).
  @override
  String get templateHelpTitle => 'टेम्पलेट प्लेसहोल्डर';
  @override
  String get templateHelpSubtitle => 'दिनांक, शीर्षक और भरने वाले अन्य मान';
  @override
  String get quickNoteSubtitle => 'वह नोट जिसे त्वरित नोट टैब खोलता है';
  @override
  String get listFolderSubtitle => 'नई कार्य सूचियाँ';
  @override
  String get templateFolderSubtitle => 'टेम्पलेट से नया का स्रोत';
  @override
  String get attachmentsFolderSubtitle => 'नोट में डाली गई छवियाँ और ऑडियो';
  @override
  String get templateHelpIntro =>
      'टेम्पलेट एक सादा नोट है जिसमें छेद हैं। टेम्पलेट से नोट बनाना '
      'उसका टेक्स्ट कॉपी करता है और छेद भर देता है।';
  @override
  String get templateHelpUnknown =>
      'जो प्लेसहोल्डर Niman नहीं जानता वह ठीक वैसे ही रहता है, ताकि '
      'टाइपिंग-ग़लती नोट में दिखे, किसी पंक्ति को चुपचाप निगलने की बजाय।';
  @override
  String get templateHelpValuesTitle => 'मान';
  @override
  String get templateHelpTitleBody => 'नाम जिसके तहत नोट बन रहा है।';
  @override
  String get templateHelpDateBody =>
      'आज, और अभी का समय। दोनों को फ़ॉर्मेट ले सकते हैं: '
      '{{date:DD/MM/YYYY}}।';
  @override
  String get templateHelpNowBody => 'तारीख़ और समय साथ।';
  @override
  String get templateHelpUuidBody => 'एक नया पहचान-चिह्न, हर बार अलग।';
  @override
  String get templateHelpCounterBody =>
      'एक संख्या जो नाम-दर-नाम बढ़ती है और रीस्टार्ट के बाद भी रहती है: '
      'पहला नोट 1 लिखता है, अगला 2। एक नोट में वही नाम वही संख्या '
      'लिखता है; |pad:3 के साथ जोड़ें।';
  @override
  String get templateHelpCursorBody =>
      'नोट बनने पर यहाँ कर्सर रखता है; चिह्न स्वयं नहीं लिखा जाता। '
      'पहला चिह्न जीतता है, कोई छँटाई नहीं, सिर्फ़ नए नोट — और ऑटो-फ़ोकस '
      'बंद होने पर भी कीबोर्ड खुलता है।';
  @override
  String get templateHelpDatesTitle => 'तारीख़ लिखना';
  @override
  String get templateHelpDatesBody =>
      'ये फ़ॉर्मेट के अंदर तारीख़ के हिस्से के लिए हैं। बाकी सब '
      'अक्षरशः है, और एकल-कोट में टेक्स्ट भी। महीने और दिन के नाम '
      'ऐप की भाषा के अनुसार होते हैं।';
  @override
  String get templateHelpYear => 'साल: 2026, 26';
  @override
  String get templateHelpMonth => 'महीना: 03, 3, मार्च, Mar';
  @override
  String get templateHelpDay => 'दिन: 09, 9, सोमवार, Mon';
  @override
  String get templateHelpTime => 'घंटे, मिनट, सेकंड';
  @override
  String get templateHelpWeek => 'ISO सप्ताह और तिमाही: 11, 11, 1';
  @override
  String get templateHelpFiltersTitle => 'फ़िल्टर';
  @override
  String get templateHelpFiltersBody =>
      'मान के बाद फ़िल्टर आ सकते हैं, बाएँ से दाएँ लागू होते हैं।';
  @override
  String get templateHelpCaseBody =>
      'अक्षर बड़े, छोटे, और हर शब्द का पहला अक्षर — जो शब्द आपने '
      'खुद बड़ा किया वह वैसा ही रहता है।';
  @override
  String get templateHelpSlugBody =>
      'टेक्स्ट का लिंक-रूप, विकिलिंक बनाने के लिए।';
  @override
  String get templateHelpPadBody =>
      'सिरों के spaces हटाएँ; किसी चौड़ाई तक शून्य भरें; खाली होने पर '
      'रीफ़ॉलबक दें।';
  @override
  String get templateHelpShiftBody =>
      'तारीख़ को दिन, सप्ताह, महीने या साल से खिसकाएँ — आने वाले सप्ताह की '
      'लेक्चर, पिछले महीने की फ़ाइल।';
  @override
  String get templateHelpSnapBody =>
      'तारीख़ को उसके सप्ताह, महीने या साल की शुरुआत या अंत पर लगाएँ।';
  @override
  String get templateHelpAskTitle => 'कुछ पूछना';
  @override
  String get templateHelpAskBody =>
      'नोट बनने से पहले एक फ़ॉर्म आता है, हर सवाल के लिए एक बॉक्स — '
      'और बैकलिंक के लिए एक, जब टेम्पलेट चाहता हो। वही लेबल दो बार '
      'एक सवाल है, और उसका जवाब हर जगह भरता है — फ़ोल्डर और फ़ाइल-नाम '
      'समेंत।';
  @override
  String get templateHelpAskFieldBody =>
      'टाइप करने के लिए बॉक्स; दूसरे कॉलन के बाद टेक्स्ट वह है जिससे '
      'यह शुरू होता है।';
  @override
  String get templateHelpChoiceBody => 'सूची से एक चयन, विराम-चिह्न से अलग।';
  @override
  String get templateHelpWhereTitle => 'नोट कहाँ जाता है';
  @override
  String get templateHelpWhereBody =>
      'ये टेक्स्ट नहीं, निर्देश हैं, और टेम्पलेट के अपने फ़्रंटमैटर में '
      'niman: ब्लॉक में रहते हैं। ब्लॉक चलते ही हटा दिया जाता है, '
      'इससे वह कभी नोट में नहीं आता। इनके मानों में प्लेसहोल्डर हो सकते '
      'हैं।';
  @override
  String get templateHelpFolderBody =>
      'फ़ोल्डर जिसमें नोट बनता है, न हो तो बनाया जाता है। उसके बिना नोट '
      'वहीं आता है जहाँ आप थे।';
  @override
  String get templateHelpFilenameBody =>
      'नोट का नाम। जो टेम्पलेट यह कहता है उसे नाम पूछा नहीं जाता।';
  @override
  String get templateHelpAppendBody =>
      'नोट पहले से हो तो उसमें जोड़ें, दूसरा बनाने की बजाय। यही '
      'महीने भर की बैठकों को एक फ़ाइल बनाता है।';
  @override
  String get templateHelpOpenBody =>
      'नोट हो जाने पर क्या होता है: एडिटर (डिफ़ॉल्ट), पूर्वावलोकन, या '
      'कुछ नहीं — नोट फ़ाइल हो जाता है और आप जहाँ थे वहीं रहते हैं।';
  @override
  String get templateHelpAroundTitle => 'कहाँ से आया';
  @override
  String get templateHelpParentBody =>
      'वो नोट जो आप फ़ॉर्म में चुनते हैं, जो स्क्रीन पर वाले की सलाह देता '
      'है; वापस लिंक के लिए [[{{parent}}]] लिखें।';
  @override
  String get templateHelpFolderValueBody => 'वो फ़ोल्डर जहाँ नोट आ गया।';
  @override
  String get templateHelpProjectBody =>
      'उस प्रोजेक्ट का फ़ोल्डर जिसमें नोट बनता है; प्रोजेक्ट के बाहर खाली।';
  @override
  String get templateHelpClipboardBody =>
      'क्लिपबोर्ड में क्या है, और एडिटर-चयन जब नोट किसी और से शुरू हो।';
  @override
  String get templateHelpIncludeTitle => 'एक टुकड़ा फिर से इस्तेमाल करना';
  @override
  String get templateHelpIncludeBody =>
      'दूसरा टेम्पलेट चिपकाता है, ताकि दस टेम्पलेट एक चेकलिस्ट साझा '
      'कर सकें। पहले टेम्पलेट-फ़ोल्डर में ढूँढा जाता है, और .md छोड़ा '
      'जा सकता है। उसके अपने सवाल उसी फ़ॉर्म में जुड़ते हैं।';
  @override
  String get templateHelpExampleTitle => 'सब साथ में';

  // What an {{include:…}} that could not be pasted leaves behind (T-TPL-06).
  @override
  String includeMissing(String path) => '⚠ कोई टेम्पलेट नहीं «$path»';
  @override
  String includeCycle(String path) => '⚠ «$path» स्वयं को शामिल करता है';
  @override
  String includeTooDeep(String path) => '⚠ «$path» बहुत गहरे तक जड़ा है';
  @override
  String get frontmatterTitle => 'प्रॉपर्टी';
  @override
  String get frontmatterPanelTitle => 'प्रॉपर्टी पैनल';
  @override
  String get frontmatterPanelSubtitle =>
      'नोट के गुण उसके ऊपर दिखाता है। जब तक आप इसे न खोलें बंद रहता '
      'है।';

  @override
  String get frontmatterPanelInSourceTitle => 'स्रोत मोड में गुण पैनल';
  @override
  String get frontmatterPanelInSourceSubtitle =>
      'इसे स्रोत पाठ के ऊपर भी दिखाएँ, जहाँ frontmatter ब्लॉक पहले '
      'से दिखता है।';

  @override
  String get convertHtmlOnPasteTitle => 'चिपकाते समय HTML बदलें';

  @override
  String get convertHtmlOnPasteSubtitle =>
      'वेब पेज से कॉपी किया गया पाठ Markdown के रूप में चिपकाया जाता है। '
      'तब «Markdown के रूप में चिपकाएँ» आदेश सादा पाठ चिपकाता है।';
  @override
  String get smartTypographyTitle => 'स्मार्ट टाइपोग्राफ़ी';
  @override
  String get smartTypographySubtitle =>
      'टाइप करते समय सीधे उद्धरण चिह्न नोट की भाषा के अनुसार '
      'टाइपोग्राफ़िक बन जाते हैं, -- एन डैश, --- एम डैश और ... '
      'दीर्घवृत्त (एलिप्सिस) बन जाता है। कोड, गणित या गुणों में कभी '
      'नहीं।';
  @override
  String get frontmatterShowRaw => 'कच्चा YAML';
  @override
  String get frontmatterShowFields => 'फ़ील्ड';
  @override
  String get frontmatterAddField => 'प्रॉपर्टी जोड़ें';
  @override
  String get frontmatterNewField => 'नई प्रॉपर्टी';
  @override
  String get frontmatterEditField => 'प्रॉपर्टी संपादित करें';
  @override
  String get frontmatterKeyLabel => 'कुंजी';
  @override
  String get frontmatterValueLabel => 'मान';
  @override
  String get frontmatterTypeLabel => 'प्रकार';
  @override
  String get frontmatterListHint => 'मदों को अल्पविराम से अलग करें';
  @override
  String get frontmatterRemoveField => 'प्रॉपर्टी हटाएँ';
  @override
  String get frontmatterNoFields => 'कोई प्रॉपर्टी नहीं';
  @override
  String get frontmatterKeyUnavailable =>
      'यह प्रॉपर्टी पहले से मौजूद है और यहाँ संपादित नहीं की जा सकती।';
  @override
  String get frontmatterTypeText => 'पाठ';
  @override
  String get frontmatterTypeNumber => 'संख्या';
  @override
  String get frontmatterTypeDate => 'दिनांक';
  @override
  String get frontmatterTypeBoolean => 'बूलियन';
  @override
  String get frontmatterTypeList => 'सूची';
  @override
  String frontmatterInvalid(String reason) =>
      'फ़्रंटमैटर नहीं पढ़ा गया: $reason';
  @override
  String templateFrontmatterInvalid(String template, String reason) =>
      '«$template» का फ़्रंटमैटर नहीं पढ़ा गया, इसलिए उसका फ़ोल्डर और '
      'फ़ाइल-नाम कुछ नहीं कर पाए: $reason';
  @override
  String get templatePickerTitle => 'एक टेम्पलेट चुनें';
  @override
  String templatePickerEmpty(String folder) =>
      'अभी कोई टेम्पलेट नहीं। $folder/ में नोट रखें और वह बन जाएगा।';

  // Tree actions.
  @override
  String get actionPin => 'पिन करें';
  @override
  String get actionUnpin => 'पिन हटाएँ';
  @override
  String get pinToWidget => 'होम विजेट में पिन करें';
  @override
  String get pinnedForWidget =>
      'पिन हो गया: अब नोट विजेट को होम स्क्रीन पर रखें';
  @override
  String get pinWidgetUnavailable => 'होम-स्क्रीन विजेट Android पर उपलब्ध हैं';

  @override
  String get widgetOffTodo => 'इस लाइब्रेरी में कार्य बंद हैं';
  @override
  String get widgetOffStudy => 'इस लाइब्रेरी में अध्ययन बंद है';
  @override
  String get widgetOffWidgets => 'इस लाइब्रेरी में होम-स्क्रीन विजेट बंद हैं';
  @override
  String get widgetOpenFeatures => 'सुविधाएँ खोलें';

  // Handing a note's file to the OS (issue #76).
  @override
  String get openInFileManager => 'फ़ाइल प्रबंधक में दिखाएँ';
  @override
  String get openInDefaultApp => 'डिफ़ॉल्ट ऐप में खोलें';
  @override
  String get newTab => 'नया टैब';
  @override
  String get launcherRecent => 'हाल के नोट';
  @override
  String get openNotesTooltip => 'खुले नोट';
  @override
  String get closeTabTooltip => 'बंद करें';
  @override
  String get openInNewTab => 'नए टैब में खोलें';
  @override
  String get splitRight => 'दाईं ओर बाँटें';
  @override
  String get splitDown => 'नीचे बाँटें';
  @override
  String get moveToOtherPane => 'दूसरे पैन में ले जाएँ';
  @override
  String get openBeside => 'बगल में खोलें';
  @override
  String get actionOpen => 'खोलें';
  @override
  String get revealInTree => 'ट्री में दिखाएँ';
  @override
  String get closeAllNotes => 'सभी बंद करें';
  @override
  String get tabCloseOthers => 'अन्य बंद करें';
  @override
  String get tabCloseToRight => 'दाईं ओर के बंद करें';
  @override
  String get copyPathAction => 'पथ कॉपी करें';
  @override
  String get copyAsWikilinkAction => 'विकिलिंक के रूप में कॉपी करें';
  @override
  String get sidePanelTooltip => 'साइड पैनल दिखाएँ या छिपाएँ';
  @override
  String get historyAllVersions => 'सभी संस्करण';
  @override
  String get commandPaletteTitle => 'कमांड पैलेट';
  @override
  String get goToNoteTitle => 'नोट पर जाएँ';
  @override
  String get paletteGroupNote => 'नोट';
  @override
  String get paletteGroupEditor => 'एडिटर';
  @override
  String get paletteGroupView => 'दृश्य';
  @override
  String get paletteGroupLibrary => 'लाइब्रेरी';
  @override
  String get paletteGroupGoTo => 'जाएँ';
  @override
  String get appMenuTooltip => 'मेनू';
  @override
  String get appMenuHelp => 'सहायता';
  @override
  String get macMenuWindow => 'विंडो';
  @override
  String get paletteGroupJournal => 'डायरी';
  @override
  String get journalToday => 'आज की प्रविष्टि';
  @override
  String get journalPrevious => 'पिछली प्रविष्टि';
  @override
  String get journalNext => 'अगली प्रविष्टि';
  @override
  String get commandNeedJournalEntry => 'खुली डायरी प्रविष्टि चाहिए';
  @override
  String journalCreateAsk(String day) =>
      '$day के लिए अभी कोई प्रविष्टि नहीं है। बनाएँ?';
  @override
  String journalTemplateMissing(String path) =>
      'डायरी टेम्पलेट $path पढ़ा नहीं जा सका: प्रविष्टि उसके बिना बनाई गई।';
  @override
  String get journalIntro =>
      'हर दिन एक नोट, उस दिन को पहली बार खोलने पर टेम्पलेट से बना। ये '
      'सेटिंग्स लाइब्रेरी के साथ चलती हैं।';
  @override
  String get journalFolderTitle => 'डायरी फ़ोल्डर';
  @override
  String get journalFolderSubtitle => 'प्रविष्टियाँ कहाँ जाती हैं';
  @override
  String get journalEntryNameTitle => 'प्रविष्टि का नाम';
  @override
  String get journalEntryNameSubtitle =>
      "तारीख के लिए YYYY, MM या M, DD या D; / फ़ोल्डर बनाता है; 'उद्धरण' वाला "
      'पाठ जैसा है वैसा रहता है';
  @override
  String journalEntryNamePreview(String path) => 'आज की प्रविष्टि: $path';
  @override
  String get journalEntryNameInvalid =>
      'YYYY, महीना (MM या M) और दिन (DD या D) चाहिए, और ऐसा कुछ नहीं जो फ़ाइल '
      'नाम में न हो सके';
  @override
  String get journalTemplateTitle => 'टेम्पलेट';
  @override
  String get journalTemplateSubtitle => 'नई प्रविष्टि किससे शुरू होती है';
  @override
  String get journalTemplateNone => 'कोई नहीं: तारीख वाला शीर्षक';
  @override
  String get journalDayStartTitle => 'नया दिन शुरू होता है';
  @override
  String get journalDayStartSubtitle =>
      'देर तक जागते हैं? 04:00 पर रात पिछले दिन में ही रहती है';
  @override
  String get journalRecent => 'हाल की';
  @override
  String journalStreak(int days) => 'दिनों में लगातार क्रम: $days';
  @override
  String get journalOnThisDay => 'इस दिन';
  @override
  String get journalWeeklyReview => 'साप्ताहिक समीक्षा';
  @override
  String get journalTasksDone => 'पूरे किए गए कार्य';
  @override
  String get journalWeekEmpty => 'इस सप्ताह कुछ नहीं';
  @override
  String get journalNoEntry => 'इस दिन की कोई प्रविष्टि नहीं';
  @override
  String get journalOpenEntry => 'खोलें';
  @override
  String get journalNewEntry => 'नई डायरी प्रविष्टि';
  @override
  String get journalShowCalendar => 'कैलेंडर दिखाएँ';
  @override
  String get journalFabToday => 'आज की डायरी प्रविष्टि';
  @override
  String get journalEvents => 'ईवेंट';
  @override
  String get journalDayEntry => 'दिन की प्रविष्टि';
  @override
  String get journalDayTasks => 'दिन के कार्य';
  @override
  String journalWeek(int week) => 'सप्ताह $week';
  @override
  String journalDueOn(String day) => 'नियत तिथि $day';
  @override
  String get commandsTitle => 'कमांड';
  @override
  String get commandsIntro =>
      'कमांड पैलेट केवल वे कमांड दिखाता है जो आप जहाँ हैं वहाँ चल सकते हैं। '
      'यहाँ सभी हैं, और यह भी कि हर एक कब दिखता है।';
  @override
  String get commandsKeysNote =>
      'यहाँ कुछ नहीं बदला जाता। कुंजियाँ वही हैं जो कीबोर्ड शॉर्टकट में सेट '
      'हैं, और वहाँ किए हर बदलाव का पालन करती हैं।';
  @override
  String get commandsOpenShortcuts => 'कीबोर्ड शॉर्टकट में कुंजियाँ बदलें';
  @override
  String get commandsChangeKeyTooltip => 'कीबोर्ड शॉर्टकट में बदलें';
  @override
  String get commandsSubtitle => 'कमांड पैलेट क्या चला सकता है, और कब';
  @override
  String get keyboardShortcutsSubtitle => 'हर कमांड की कुंजियाँ बदलें';
  @override
  String get commandNeedNone => 'हमेशा उपलब्ध';
  @override
  String get commandNeedOpenNote => 'खुला नोट चाहिए';
  @override
  String get commandNeedTextNote => 'खुला टेक्स्ट नोट चाहिए';
  @override
  String get commandNeedProseNote => 'गद्य नोट चाहिए';
  @override
  String get commandNeedWideWindow => 'केवल चौड़ी विंडो में';
  @override
  String get commandNeedDesktop => 'केवल डेस्कटॉप पर';
  @override
  String get commandNeedNotInZen => 'ज़ेन मोड में नहीं';
  @override
  String get commandNeedZenRoom => 'डेस्कटॉप, किसी टैब में खुले नोट के साथ';
  @override
  String get commandNeedPreview => 'पूर्वावलोकन चालू होने पर, टेक्स्ट नोट पर';
  @override
  String get commandNeedTwoEditors => 'दोनों एडिटर चालू होने पर';
  @override
  String get searchBoxLabel => 'खोजें या चलाएँ';
  @override
  String get searchCloseTooltip => 'खोज बंद करें';
  @override
  String get paletteAll => 'सभी';
  @override
  String get paletteShowAllBeside => 'सभी परिणाम बगल में दिखाएँ';
  @override
  String get paletteShowAll => 'सभी परिणाम दिखाएँ';
  @override
  String paletteNewNote(String text) => 'नया नोट “$text”';
  @override
  String get paletteFilterFooter => 'फ़िल्टर के लिए tab';
  @override
  String get paletteHint => 'नोट, कार्य और कमांड खोजें';
  @override
  String get paletteNoResults => 'कुछ नहीं मिला';
  @override
  String get paletteCommands => 'कमांड';
  @override
  String get paletteNotes => 'नोट';
  @override
  String get paletteFooter =>
      '↑↓ चलने के लिए · ↵ चुनने के लिए · esc बंद करने के लिए';
  @override
  String get paletteFooterTouch =>
      'उपयोग के लिए टैप करें · पिन इसे ऊपर रखती है';
  @override
  String get palettePinned => 'पिन किए';
  @override
  String get palettePin => 'पिन करें';
  @override
  String get paletteUnpin => 'हटाएँ';
  @override
  String get palettePinFooter => 'पिन करने के लिए alt+P';
  @override
  String get spellCheckScanning => 'नोट जाँचा जा रहा है…';
  @override
  String get spellCheckAgain => 'फिर से जाँचें';
  @override
  String spellCheckCapped(int count) =>
      'पहले $count दिखाए गए हैं: कुछ ठीक करें, फिर बाकी के लिए फिर से जाँचें';
  @override
  String get dropHint =>
      'खोलने के लिए Markdown फ़ाइलें छोड़ें, या आयात करने के लिए फ़ोल्डर';
  @override
  String get dropNothing => 'डेस्कटॉप ने उस ड्रॉप के लिए कोई फ़ाइल नहीं दी।';
  @override
  String get importFolderAction => 'आयात करें';
  @override
  String get notionImportTitle => 'Notion निर्यात आयात करें';
  @override
  String get notionImportFailed => 'Notion निर्यात आयात नहीं हो सका';
  @override
  String get icsImportTitle => '.ics फ़ाइल से इवेंट आयात करें';
  @override
  String get icsExportTitle => 'इवेंट को .ics फ़ाइल के रूप में निर्यात करें';
  @override
  String icsImported(int count) => 'आयात किए गए इवेंट: $count';
  @override
  String icsDuplicates(int count) => 'कैलेंडर में पहले से: $count';
  @override
  String icsExpanded(int events, int lines) =>
      'दिन-प्रतिदिन लिखे गए दोहराए जाने वाले इवेंट: $events, कुल $lines इवेंट';
  @override
  String icsUnsupported(int count) =>
      'केवल पहले दिन रखे गए दोहराए जाने वाले इवेंट: $count';
  @override
  String icsSkipped(int count) => 'छोड़े गए: $count';
  @override
  String get icsImportFailed => 'वह फ़ाइल आयात नहीं की जा सकी';
  @override
  String icsExported(int count) => 'निर्यात किए गए इवेंट: $count';
  @override
  String get icsExportAll => 'सभी इवेंट';
  @override
  String get icsExportRange => 'अवधि चुनें…';
  @override
  String get icsExportQuestion => 'कौन-से इवेंट निर्यात करने हैं?';
  @override
  String dropRejected(String names) =>
      'यहाँ केवल Markdown फ़ाइलें, EPUB किताबें और फ़ोल्डर खुलते हैं: $names';
  @override
  String importFolderTitle(String name) => '“$name” आयात करें?';
  @override
  String importFolderBody(int count) =>
      'इसकी Markdown फ़ाइलें ($count) लाइब्रेरी के नए फ़ोल्डर में कॉपी होती '
      'हैं। छोड़ा गया फ़ोल्डर जैसा है वैसा रहता है।';
  @override
  String importFolderDone(String folder) => '$folder में आयात किया गया';
  @override
  String importFolderEmpty(String name) => '$name में कोई Markdown फ़ाइल नहीं';
  @override
  String get importFolderSettingsTitle => 'फ़ोल्डर आयात करें';
  @override
  String importFolderBodyPages(int notes, int pages) =>
      'इसकी Markdown फ़ाइलें ($notes) कॉपी होती हैं और वेब पेज ($pages) नोट '
      'में बदले जाते हैं, लाइब्रेरी के नए फ़ोल्डर में। मूल फ़ोल्डर जैसा है '
      'वैसा रहता है।';
  @override
  String get importFolderTooLarge => 'यह फ़ोल्डर आयात करने के लिए बहुत बड़ा है';
  @override
  String get importFolderFailed => 'फ़ोल्डर आयात नहीं किया जा सका';
  @override
  String get importFolderReading => 'फ़ोल्डर पढ़ा जा रहा है…';
  @override
  String importFolderSkipped(String folder, int count) =>
      '$folder में आयात किया गया (छोड़ी गई फ़ाइलें: $count)';
  @override
  String get epubConvertCommand => 'EPUB को Markdown में बदलें…';
  @override
  String get epubConvertSettingsTitle => 'किसी EPUB को Markdown में बदलें';
  @override
  String get epubConvertReading => 'किताब पढ़ी जा रही है…';
  @override
  String get convertPerChapter => 'हर अध्याय के लिए एक नोट';
  @override
  String convertPerChapterDetail(int notes, int folders) =>
      'नोट: $notes · फ़ोल्डर: $folders';
  @override
  String get convertOneNote => 'एक नोट';
  @override
  String get convertOneNoteDetail => 'पूरी किताब एक ही नोट में';
  @override
  String get convertInto => 'यहाँ';
  @override
  String get convertTargetNote => 'Markdown नोट';
  @override
  String get convertStart => 'बदलें';
  @override
  String convertProgress(int done, int total) =>
      '$total में से $done लिखा जा रहा है';
  @override
  String convertDone(String made, int notes, int pictures) =>
      '$made में बदला गया (नोट: $notes, चित्र: $pictures)';
  @override
  String get epubConvertProtected =>
      'यह किताब सुरक्षित (DRM) है: इसका पाठ बदला नहीं जा सकता';
  @override
  String epubConvertNotABook(String name) => '“$name” पढ़ने योग्य EPUB नहीं है';
  @override
  String get epubConvertTooLarge => 'यह किताब बदलने के लिए बहुत बड़ी है';
  @override
  String get addBookToLibrary => 'लाइब्रेरी में जोड़ें';
  @override
  String addBookFailed(String name) =>
      '$name को लाइब्रेरी में नहीं जोड़ा जा सका';
  @override
  String get convertChapterName => 'अध्याय {n}';
  @override
  String get convertOpening => 'प्रारंभिक पृष्ठ';
  @override
  String get convertContents => 'विषय-सूची';
  @override
  String get epubConvertPickTitle => 'बदलने के लिए कोई EPUB चुनें';
  @override
  String get htmlConvertCommand => 'HTML को Markdown में बदलें…';
  @override
  String get htmlConvertSettingsTitle => 'HTML फ़ाइल को Markdown में बदलें';
  @override
  String get htmlConvertPickTitle => 'बदलने के लिए कोई HTML फ़ाइल चुनें';
  @override
  String get htmlConvertReading => 'पेज पढ़ा जा रहा है…';
  @override
  String htmlConvertMany(int count) => 'HTML फ़ाइलें: $count';
  @override
  String htmlConvertUnreadable(String name) => '“$name” पढ़ी नहीं जा सकी';
  @override
  String get htmlConvertTooLarge => 'यह पेज बदलने के लिए बहुत बड़ा है';
  @override
  String get htmlConvertCharset =>
      'इस पेज का टेक्स्ट एन्कोडिंग समर्थित नहीं है';
  @override
  String get htmlDropTitle => 'छोड़ी गई HTML का क्या करें?';
  @override
  String get htmlDropConvertDetail => 'पेज का नोट बनाएँ, उसकी तस्वीरों के साथ';
  @override
  String get htmlDropAttach => 'संलग्न करें';
  @override
  String get htmlDropAttachDetail =>
      'फ़ाइल को खुले नोट के साथ जैसी है वैसी रखें';
  @override
  String get htmlDropBoth => 'संलग्न करें और बदलें';
  @override
  String get htmlDropBothDetail =>
      'फ़ाइल को खुले नोट के साथ रखें और पेज का नोट बनाएँ';
  @override
  String get htmlDropNeedsNote =>
      'संलग्न करने के लिए लाइब्रेरी में कोई नोट खुला होना चाहिए';
  @override
  String get openFileTitle => 'फ़ाइल खोलें';
  @override
  String get outsideFileNote =>
      'किसी लाइब्रेरी से बाहर: जहाँ है वहीं सहेजी जाती है, इंडेक्स नहीं, '
      'इतिहास नहीं, लिंक नहीं खुलते';
  @override
  String get typewriterOn => 'टाइपराइटर मोड चालू करें';
  @override
  String get typewriterOff => 'टाइपराइटर मोड बंद करें';
  @override
  String get typewriterTitle => 'टाइपराइटर मोड';
  @override
  String get formatNoteTitle => 'मार्कडाउन व्यवस्थित करें';
  @override
  String get formatNoteDone => 'नोट व्यवस्थित कर दिया गया।';
  @override
  String get exportTitle => 'निर्यात';

  // Where an export goes: outside the app or into the library.
  @override
  String get exportDestinationOutside => 'ऐप के बाहर';
  @override
  String get exportDestinationOutsideDetail =>
      'आपकी चुनी हुई जगह पर, सिस्टम के डायलॉग से सहेजा जाता है';
  @override
  String get exportDestinationLibrary => 'लाइब्रेरी में';
  @override
  String get exportDestinationLibraryDetail =>
      'इस लाइब्रेरी के किसी फ़ोल्डर में लिखा जाता है';
  @override
  String exportDestinationWhat(String format, String name) =>
      '“$name” को $format के रूप में निर्यात करें';

  // Settings: export (#1285).
  @override
  String get settingsSectionExport => 'निर्यात';
  @override
  String get pdfPaperTitle => 'PDF का काग़ज़';
  @override
  String get pdfPaperSubtitle =>
      'वह शीट जिस पर निर्यात किया गया PDF छपता है, हर लाइब्रेरी के लिए';
  @override
  String get exportFormatMarkdown => 'Markdown';
  @override
  String get exportFormatHtml => 'HTML';
  @override
  String exportDone(String place) => '$place पर निर्यात किया';
  @override
  String exportFailed(Object error) => 'निर्यात विफल: $error';
  @override
  String get exportSelectionName => 'चयन';
  @override
  String get exportLibraryTitle => 'लाइब्रेरी निर्यात करें…';
  @override
  String get exportNoteTitle => 'नोट निर्यात करें…';
  @override
  String get exportNoteOpenOne => 'नोट निर्यात करने के लिए उसे खोलें';
  @override
  String get exportFormatPdf => 'PDF';

  @override
  String get exportFormatEpub => 'EPUB';

  @override
  String get exportEpubNoMetadataTitle => 'मेटाडेटा के बिना किताब';
  @override
  String get exportEpubNoIndex =>
      'इस फ़ोल्डर की जड़ में index.md नहीं है। किताब फ़ोल्डर के नाम से '
      'बनेगी और उसमें लेखक, कवर या श्रृंखला नहीं होगी।';
  @override
  String get exportEpubNoFrontmatter =>
      'index.md में frontmatter नहीं है। किताब फ़ोल्डर के नाम से बनेगी '
      'और उसमें लेखक, कवर या श्रृंखला नहीं होगी।';
  @override
  String get exportAnyway => 'फिर भी निर्यात करें';
  @override
  String get exportPdfPicture =>
      'PDF पृष्ठों की तस्वीर है; चुने जा सकने वाले टेक्स्ट के लिए ब्राउज़र '
      'इंस्टॉल करें।';

  @override
  String exportPdfEngineFailed(Object reason) =>
      'PDF इंजन विफल रहा ($reason): नोट को चित्र के रूप में बनाया '
      'गया।';

  @override
  String get exportPdfNoEngineTitle => 'PDF चित्र के रूप में';

  @override
  String get exportPdfNoEngine =>
      'इस मशीन पर कोई ब्राउज़र नहीं मिला। नोट पेजों के चित्र के रूप '
      'में बनाया जाता है: पाठ को न चुना जा सकता है न खोजा जा सकता '
      'है, और लंबे नोट में अधिक समय लगता है।';
  @override
  String get lintFixAll => 'सभी सुधारें';
  @override
  String get lintTooLong => 'यह नोट यहाँ जाँचने के लिए बहुत लंबा है।';
  @override
  String get formatNoteAlreadyTidy => 'नोट पहले से व्यवस्थित था।';
  @override
  String get lintRulesTitle => 'Markdown नियम';
  @override
  String get lintRulesSubtitle =>
      'सफ़ाई क्या तय करती है: सूचियों की खाली पंक्तियाँ, कार्य बॉक्स, मार्कर '
      'के बाद का स्थान और कोड ब्लॉक।';
  @override
  String get lintRulesReset => 'डिफ़ॉल्ट पर लौटाएँ';
  @override
  String lintRulesValue(int on, int all) =>
      on >= all ? 'सभी $all' : '$all में से $on';
  @override
  String get lintRuleTightLists => 'घनी सूचियाँ';
  @override
  String get lintRuleTaskMarker => 'कार्य चिह्न';
  @override
  String get lintRuleListSpacing => 'सूची अंतराल';
  @override
  String get lintRuleClosingFence => 'कोड ब्लॉक बंद करना';
  @override
  String get lintRuleFenceLanguage => 'कोड ब्लॉक की भाषा';
  @override
  String get lintRuleJoinWrappedItems => 'टूटी हुई सूची प्रविष्टियाँ जोड़ें';
  @override
  String get lintRuleJoinParagraphLines => 'टूटे हुए अनुच्छेद जोड़ें';
  @override
  String get lintRuleSplitParagraphLines =>
      'पंक्तियों को अनुच्छेदों में बाँटें';
  @override
  String get lintRuleHardBreaksAsParagraphs =>
      'ज़बरन लाइन ब्रेक को अनुच्छेदों में बदलें';
  @override
  String get tidyOnCloseTitle => 'बंद करते समय मार्कडाउन व्यवस्थित करें';
  @override
  String get tidyOnCloseSubtitle =>
      'जब आप किसी संपादित नोट को बंद करते हैं, तो उसका मार्कडाउन “मार्कडाउन '
      'व्यवस्थित करें” कमांड की तरह व्यवस्थित हो जाता है। 4 MB से बड़े नोट '
      'जैसे हैं वैसे ही रहते हैं।';
  @override
  String get typewriterSubtitle =>
      'जिस पंक्ति पर आप लिख रहे हैं उसे एडिटर के बीच में रखें';
  @override
  String get zenMode => 'ज़ेन मोड';
  @override
  String get zoomIn => 'ज़ूम इन';
  @override
  String get zoomOut => 'ज़ूम आउट';
  @override
  String get zoomReset => 'ज़ूम रीसेट करें';
  @override
  String get zenModeEnter => 'ज़ेन मोड में जाएँ';
  @override
  String get zenModeLeave => 'ज़ेन मोड से बाहर निकलें';
  @override
  String get keySpace => 'स्पेस';
  @override
  String get keyEnter => 'एंटर';
  @override
  String get keyTab => 'टैब';
  @override
  String get keyEscape => 'Esc';
  @override
  String get keyBackspace => 'बैकस्पेस';
  @override
  String get keyDelete => 'डिलीट';
  @override
  String get keyArrowUp => 'ऊपर';
  @override
  String get keyArrowDown => 'नीचे';
  @override
  String get keyArrowLeft => 'बाएँ';
  @override
  String get keyArrowRight => 'दाएँ';
  @override
  String get keyHome => 'होम';
  @override
  String get keyEnd => 'एंड';
  @override
  String get keyPageUp => 'पेज अप';
  @override
  String get keyPageDown => 'पेज डाउन';
  @override
  String get keyInsert => 'इंसर्ट';
  @override
  String get shortcutNone => 'कोई शॉर्टकट नहीं';
  @override
  String get shortcutRestoreDefaults => 'डिफ़ॉल्ट बहाल करें';
  @override
  String get shortcutRestoreDefaultsConfirm =>
      'सभी शॉर्टकट वैसे ही वापस करें जैसे Niman देता है?';
  @override
  String get shortcutRevert => 'डिफ़ॉल्ट पर वापस';
  @override
  String get shortcutClear => 'शॉर्टकट हटाएँ';
  @override
  String get shortcutCapturePrompt =>
      'कुंजियाँ दबाएँ। Esc और Tab भी दर्ज होते हैं: बाहर निकलने के लिए रद्द '
      'करें।';
  @override
  String get shortcutCaptureNeedsModifier =>
      'Ctrl, Alt या Meta जोड़ें: अकेली कुंजी टाइप करने के लिए है।';
  @override
  String get shortcutMove => 'इसे ले जाएँ';
  @override
  String get shortcutUseAnyway => 'फिर भी उपयोग करें';
  @override
  String get shortcutUndo => 'पूर्ववत करें';
  @override
  String get shortcutRedo => 'फिर से करें';
  @override
  String shortcutCaptureTitle(String command) => '$command के लिए कुंजियाँ';
  @override
  String shortcutConflict(String keys, String other) =>
      '$keys पहले से $other का है। इसे यहाँ ले जाएँ? $other बिना शॉर्टकट के '
      'रहेगा।';
  @override
  String shortcutTakesEditorKey(String keys, String what) =>
      '$keys टेक्स्ट फ़ील्ड और एडिटर में $what भी है। वहाँ आपका कमांड इसे ले '
      'लेगा।';
  @override
  String shortcutCursorTakesEditorKey(String keys, String what) =>
      '$keys टेक्स्ट फ़ील्ड और एडिटर में $what भी है। वहाँ कर्सर की यह कुंजी '
      'इसे ले लेगी।';
  @override
  String get openFileMissing => 'इस नोट की फ़ाइल डिस्क पर नहीं है';
  @override
  String get openFileFailed => 'यह नोट Niman के बाहर नहीं खुल सका';
  @override
  String get attachmentUnreadable => 'यह फ़ाइल दिखाई नहीं जा सकी।';
  @override
  String get attachmentMissing => 'यह फ़ाइल डिस्क पर नहीं है।';
  @override
  String get attachmentOpenFailed => 'यह फ़ाइल Niman के बाहर नहीं खुल सकी।';
  @override
  String get pictureEditAction => 'घुमाएँ और काटें';
  @override
  String get pictureRotateLeft => 'बाएँ घुमाएँ';
  @override
  String get pictureRotateRight => 'दाएँ घुमाएँ';
  @override
  String get pictureSaveCopy => 'प्रति के रूप में सहेजें';
  @override
  String get pictureReplace => 'मूल को बदलें';
  @override
  String pictureSaved(String name) => '$name के रूप में सहेजा गया';
  @override
  String get pictureReplaced => 'बदल दिया गया। पुरानी तस्वीर कचरे में है।';
  @override
  String get pictureEditFailed => 'तस्वीर सहेजी नहीं जा सकी।';
  @override
  String get copyPlaceLink => 'इस स्थान का लिंक कॉपी करें';
  @override
  String get placeLinkCopied => 'लिंक कॉपी हो गया';
  @override
  String pdfPageLabel(String name, int page) => '$name, पृ. $page';
  @override
  String get annotationsFolderTitle => 'एनोटेशन फ़ोल्डर';
  @override
  String get annotationsFolderSubtitle => 'PDF या किताब पर एनोटेशन वाले नोट';
  @override
  String get captureFolderTitle => 'वेब कैप्चर फ़ोल्डर';
  @override
  String get captureFolderSubtitle =>
      'नए नोट के रूप में सहेजे गए वेब पेज और उद्धरण';

  // Settings: export folder (#1286).
  @override
  String get exportOpensInTitle => 'निर्यात फ़ोल्डर';
  @override
  String get exportOpensInSubtitle =>
      'निर्यात का सहेजने वाला डायलॉग कहाँ खुलता है';
  @override
  String get exportOpensInSystem => 'जहाँ सिस्टम उसे खोले';
  @override
  String get exportOpensInLibrary => 'इस लाइब्रेरी का फ़ोल्डर';
  @override
  String get annotationNoteSuffix => 'एनोटेशन';
  @override
  String get annotateAction => 'एनोटेट करें';
  @override
  String get annotationCommentHint => 'आपकी टिप्पणी';
  @override
  String get annotationSaved => 'एनोटेशन सहेजा गया';
  @override
  String get annotationOpenNote => 'नोट खोलें';
  @override
  String get annotationFailed => 'एनोटेशन सहेजा नहीं जा सका';

  @override
  String get bookmarks => 'बुकमार्क';

  @override
  String get bookmark => 'बुकमार्क';

  @override
  String get bookmarkAdd => 'यहाँ बुकमार्क लगाएँ';

  @override
  String get bookmarkRemove => 'बुकमार्क हटाएँ';

  @override
  String get bookmarkRemoved => 'बुकमार्क हटाया गया';

  @override
  String get bookmarkFailed => 'बुकमार्क सहेजा नहीं जा सका';

  @override
  String get bookmarkNeedsLibrary =>
      'बुकमार्क रखने के लिए इसे लाइब्रेरी में जोड़ें।';

  // Reading in incognito.
  @override
  String get incognitoRead => 'गुप्त मोड में पढ़ें';

  @override
  String get incognitoStop => 'गुप्त मोड बंद करें';

  @override
  String get incognitoOn => 'गुप्त मोड: पढ़ने की जगह सहेजी नहीं जाती';

  @override
  String get incognitoTurnOff => 'बंद करें';

  @override
  String get incognitoAsk =>
      'सहेजी गई जगह पर लौटें या यहीं से आगे पढ़ें? आगे पढ़ने पर यही सहेजी गई '
      'जगह बन जाएगी।';

  @override
  String get incognitoGoBack => 'सहेजी गई जगह पर लौटें';

  @override
  String get incognitoGoOn => 'यहीं से आगे पढ़ें';

  @override
  String get bookmarksFilter => 'बुकमार्क फ़िल्टर करें';

  @override
  String get bookmarksEmpty =>
      'अभी कोई बुकमार्क नहीं है। बुकमार्क बटन उस जगह को याद रखता है जिसे आप '
      'पढ़ रहे हैं।';

  @override
  String get bookmarkRename => 'बुकमार्क का नाम बदलें';

  @override
  String get movedToTrash => 'ट्रैश में गया';
  @override
  String get movedMessage => 'ले जाया गया';
  @override
  String treeMarkedCount(int count) => 'चयनित: $count';
  @override
  String get holidaysTitle => 'त्योहार';
  @override
  String get holidaysShownTitle => 'त्योहारों की सजावट';
  @override
  String get holidaysShownSubtitle =>
      'त्योहार के दिनों में होम पर एक चित्र, नोट्स में कभी नहीं';
  @override
  String get holidaysMotionTitle => 'एनिमेशन';
  @override
  String get holidaysMotionSubtitle => 'दिन में एक बार, तीन सेकंड से कम';
  @override
  String get holidaysDaysTitle => 'दिन';
  @override
  String get holidaysDaysSubtitle => 'शुरू में आपकी भाषा के, एक-एक करके चुनें';
  @override
  String holidaysDaysValue(int on, int all) => '$all में से $on';
  @override
  String get holidaysForEveryone => 'सभी के लिए';
  @override
  String get holidaysForLanguage => 'आपकी भाषा के लिए';
  @override
  String get holidaysOthers => 'अन्य';
  @override
  String holidayName(Holiday holiday) => switch (holiday) {
    Holiday.newYear => 'नया साल',
    Holiday.valentine => 'वैलेंटाइन डे',
    Holiday.easter => 'ईस्टर',
    Holiday.bookDay => 'विश्व पुस्तक दिवस',
    Holiday.halloween => 'हैलोवीन',
    Holiday.christmas => 'क्रिसमस',
    Holiday.epiphany => 'एपिफ़नी',
    Holiday.lunarNewYear => 'चंद्र नववर्ष',
    Holiday.carnival => 'कार्निवल',
    Holiday.firstMarch => 'पहली मार्च (Mărțișor)',
    Holiday.midsummer => 'मिडसमर',
    Holiday.diwali => 'दिवाली',
    Holiday.saintNicholas => 'संत निकोलस दिवस',
  };
  @override
  String get treeBoxesTitle => 'चेकबॉक्स हमेशा दिखाएँ';
  @override
  String get treeBoxesSubtitle =>
      'फ़ाइल सूची की हर पंक्ति के अंत में चेकबॉक्स एक क्लिक से उसे चिह्नित '
      'करता है; नोट खोलने पर चिह्न बने रहते हैं। केवल डेस्कटॉप पर।';
  @override
  String get selectRowAction => 'चुनें';
  @override
  String get selectAllInFolderAction => 'फ़ोल्डर की सभी फ़ाइलें चुनें';
  @override
  String get deselectInFolderAction => 'फ़ोल्डर की फ़ाइलों का चयन हटाएँ';
  @override
  String get selectionCloseTooltip => 'सभी का चयन हटाएँ';
  @override
  String get deletedMessage => 'हटाया गया';
  @override
  String deleteForeverConfirm(String name) =>
      '$name को हमेशा के लिए हटाया जाएगा';

  @override
  String deleteNotesToo(int count) => 'इससे जुड़े नोट भी मिटाएँ ($count)';

  @override
  String get deleteFileOnly => 'केवल फ़ाइल मिटाएँ';
  @override
  String get chooseDestination => 'गंतव्य चुनें';
  @override
  String get libraryRoot => 'लाइब्रेरी-रूट';
  @override
  String moveTitle(String name) => '$name स्थानांतरित करें';
  @override
  String headingLevelLabel(int level) => 'हेडिंग स्तर $level';

  // Quick note tab and picker.
  @override
  String get quickNoteEmpty =>
      'अभी कोई क्विक नोट नहीं। मौजूदा नोट चुनें या नया बनाएँ — क्विक नोट '
      'यहीं खुलेगा।';
  @override
  String get quickNoteChooseAction => 'एक नोट चुनें…';
  @override
  String get quickNoteCreateAction => 'नया नोट बनाएँ…';
  @override
  String get quickNoteNewTitle => 'नया क्विक नोट';
  @override
  String get quickNotePickerTitle => 'क्विक नोट चुनें';

  // Folder picker (T-TK-07).
  @override
  String get folderPickerNewFolder => 'नया फ़ोल्डर';
  @override
  String get folderPickerEmpty => 'अभी कोई फ़ोल्डर नहीं';
  @override
  String get folderPickerFilter => 'फ़ोल्डर फ़िल्टर करें';
  @override
  String get listFolderTitle => 'सूची-फ़ोल्डर';
  @override
  String get attachmentsFolderTitle => 'अनुलग्नक फ़ोल्डर';

  // Trash (M1).
  @override
  String get trashEmpty => 'ट्रैश खाली है';
  @override
  String get trashFilterHint => 'नाम से फ़िल्टर करें';
  @override
  String get trashNoMatches => 'कोई मिलान नहीं';
  @override
  String get trashEmptyAction => 'ट्रैश खाली करें';
  @override
  String get trashEmptyConfirm =>
      'यह ट्रैश-फ़ोल्डर की सब चीज़ें हमेशा के लिए हटा देता है, Niman की '
      'रखी-न-रखी समेत।';
  @override
  String trashDeleteConfirm(String name) =>
      '$name को हमेशा के लिए हटाया जाएगा (पुनर्स्थापना नहीं)';
  @override
  String get trashDeletePermanently => 'हमेशा के लिए हटाएँ';
  @override
  String get trashActionFailed => 'नोट पुनर्स्थापित या हटाया नहीं जा सका';
  @override
  String get trashEmptyFailed => 'ट्रैश खाली नहीं किया जा सका';

  // The open/create library screen.
  @override
  String get openLibraryIntro =>
      'Markdown नोट्स का फ़ोल्डर अपनी लाइब्रेरी के रूप में खोलें';
  @override
  String get openLibraryExisting => 'मौजूदा खोलें';
  @override
  String get openLibraryCreate => 'नया बनाएँ';
  @override
  String get openLibraryCreateTitle => 'नई लाइब्रेरी बनाएँ';
  @override
  String get openLibraryFolderName => 'फ़ोल्डर का नाम';
  @override
  String get openLibraryChooseFolder => 'लाइब्रेरी-फ़ोल्डर चुनें';
  @override
  String get openLibraryNoneInDocuments =>
      'यहाँ अभी कोई लाइब्रेरी नहीं है: एक बनाएँ।';
  @override
  String get openLibraryChooseParent =>
      'वह फ़ोल्डर चुनें जिसमें लाइब्रेरी बनेगी';
  @override
  String get openLibraryUnsupported =>
      'यह फ़ोल्डर समर्थित नहीं है। डिवाइस-स्टोरेज का कोई फ़ोल्डर चुनें।';
  @override
  String get indexingTitle => 'इंडेक्सिंग…';
  @override
  String get indexingPartial =>
      'इंडेक्सिंग अभी जारी है: परिणाम अधूरे हो सकते हैं।';
  @override
  String indexingCount(int done, int total) => '$done / $total नोट्स';

  // The known-library list on the home screen (T-ML-05, T-ML-07).
  @override
  String get knownLibrariesTitle => 'आपकी लाइब्रेरी';
  @override
  String get libraryUnreachable => 'पहुँचा नहीं जा सका';
  @override
  String get libraryOpenedToday => 'आज खुली';
  @override
  String get libraryOpenedYesterday => 'कल खुली';
  @override
  String libraryOpenedDaysAgo(int days) => '$days दिन पहले खुली';
  @override
  String libraryOpenedOn(DateTime when) {
    final d = when.day.toString().padLeft(2, '0');
    final m = when.month.toString().padLeft(2, '0');
    return '${when.year}/$m/$d को खुली';
  }

  @override
  String get libraryOpenNow => 'अभी खोलें';
  @override
  String get switchLibraryTitle => 'लाइब्रेरी बदलें';
  @override
  String get libraryForget => 'भूल जाएँ';
  @override
  String libraryForgetTitle(String name) => '«$name» भूलें?';
  @override
  String get libraryForgetExplained =>
      'वह इस सूची से जाती है। फ़ोल्डर, नोट्स और लाइब्रेरी-सेटिंग वहीं '
      'रहती हैं, और फिर खोलने पर वह लौट आती है।';

  @override
  String get libraryForgetOpenExplained =>
      'यह लाइब्रेरी अभी खुली है: पहले यह बंद होगी, फिर सूची से हट जाएगी। '
      'इसमें मौजूद फ़ोल्डर, नोट्स और लाइब्रेरी सेटिंग्स अछूते रहते हैं, और '
      'दोबारा खोलने पर यह लौट आती है।';

  // Android storage access.
  @override
  String get storageAccessAction => 'फ़ाइल-प्रवेश दें';
  @override
  String get storageAccessNeeded =>
      '«सभी फ़ाइलों के प्रवेश» के बिना Niman आपके नोट्स नहीं पढ़ सकता। '
      'लाइब्रेरी खोलने के लिए दें।';
  @override
  String get storageAccessExplained =>
      'Niman नोट्स को सादे फ़ाइलें मानकर पढ़ता है, इसलिए Android को '
      'सभी फ़ाइलों का प्रवेश देना होगा। कुछ अपलोड नहीं होता, और सिर्फ़ '
      'वही लाइब्रेरी-फ़ोल्डर पढ़ा जाता है जो आप चुनें।';
  @override
  String folderAccessDenied(Object error) =>
      'सिस्टम ने फ़ोल्डर का प्रवेश नहीं दिया: $error';
  @override
  String folderPickFailed(Object error) => 'फ़ोल्डर नहीं चुना जा सका: $error';

  // Settings screen rows and messages.
  @override
  String get libraryPathTitle => 'लाइब्रेरी-पाथ';
  @override
  String get reindexTitle => 'अभी दोबारा इंडेक्स करें';
  @override
  String get reindexDone => 'दोबारा इंडेक्स पूरा';
  @override
  String get reindexFailed => 'लाइब्रेरी दोबारा पढ़ी नहीं जा सकी';
  @override
  String get closeLibraryTitle => 'लाइब्रेरी बंद करें';
  @override
  String get exportLogTitle => 'डिबग-लॉग निर्यात करें';
  @override
  String get exportLogSubtitle => 'दर्ज घटनाओं को आपके चुने फ़ाइल में सहेजें';
  @override
  String get exportLogEmpty => 'डिबग-लॉग बफ़र खाली है';
  @override
  String get quickNoteUnset => 'अभी तय नहीं';
  @override
  String exportLogDone(Object target) =>
      'डिबग-लॉग $target में निर्यात किया गया';
  @override
  String exportLogFailed(Object error) => 'निर्यात विफल: $error';

  // Replace results (T-M3-10).
  @override
  String replaceNoMatch(String term) => '«$term» का पूरा-शब्द मेल नहीं मिला';
  @override
  String replaceDone(int occurrences, String term, int notes) =>
      '«$term» के $occurrences स्थान $notes नोट्स में बदले गए';
  @override
  String replaceSkipped(int skipped) => ' ($skipped खुले नोट छोड़े गए)';
  @override
  String replacePreviewEmpty(String term, String? only) =>
      '«$term» का कोई सटीक पूरा-शब्द मेल नहीं '
      '${only == null ? 'मिला' : '$only में मिला'}';
  @override
  String get replaceScopeWholeLibrary => 'पूरी लाइब्रेरी';
  @override
  String replaceScopeNote(String note) => '$note में';
  @override
  String replaceScopeNotes(int count) =>
      count == 1 ? '1 नोट में' : '$count नोट्स में';
  @override
  String replaceWriteFailed(int count) => count == 1
      ? ' (1 नोट लिखी नहीं जा सकी)'
      : ' ($count नोट्स लिखी नहीं जा सकीं)';

  // About (issue #80).
  @override
  String get versionTitle => 'संस्करण';
  @override
  String get changelogTitle => 'बदलावों की सूची';
  @override
  String get changelogEmpty => 'कोई बदलाव दर्ज नहीं';
  @override
  String get changelogProjectsNotice =>
      'प्रोजेक्ट पर अभी तेज़ी से काम चल रहा है: आने वाले अपडेट में इनके काम '
      'करने का तरीका बदल सकता है।';

  @override
  String changelogWhatsNew(String version) =>
      'संस्करण $version में क्या नया है';

  // Note history (issues #13, #55, #67).
  @override
  String get noteHistoryTitle => 'इतिहास';
  @override
  String get noteMenuTooltip => 'नोट क्रियाएँ';
  @override
  String get historyCurrentVersion => 'मौजूदा संस्करण';
  @override
  String get historyCurrentSubtitle => 'नोट जैसा अभी है';
  @override
  String get historyToday => 'आज';
  @override
  String get historyYesterday => 'कल';
  @override
  String get historyReasonSession => 'संपादन से पहले';
  @override
  String get historyReasonInterval => 'संपादन के दौरान';
  @override
  String get historyReasonRestore => 'पुनर्स्थापना से पहले';
  @override
  String get historyReasonSync => 'सिंक से पहले';
  @override
  String get historyReasonReplace => 'बदलने से पहले';
  @override
  String get historyReasonExternal => 'Niman के बाहर बदला गया';
  @override
  String get historyReasonUnknown => 'पुनर्प्राप्त';
  @override
  String get historySyncBase => 'सिंक आधार';
  @override
  String get historyEmpty =>
      'अभी कोई संस्करण नहीं। नोट संपादित करना शुरू करने पर Niman एक '
      'संस्करण रखता है, फिर लिखते समय हर कुछ मिनट में अधिकतम एक।';
  @override
  String historyKept(int kept, int limit) =>
      '$limit में से $kept संस्करण रखे गए';
  @override
  String get historyBaseKept =>
      'सिंक आधार सीमा से अधिक होने पर भी रखा जाता है।';
  @override
  String get historyOff =>
      'इस लाइब्रेरी के लिए इतिहास बंद है (सेटिंग, ट्रैश और क्रोनोलॉजी)।';
  @override
  String get historyKeepAction => 'यह संस्करण सहेजें…';
  @override
  String get historyKeepTitle => 'संस्करण को इस नाम से सहेजें';
  @override
  String historyKeptDone(String name) => '"$name" के रूप में सहेजा गया';
  @override
  String get historyReasonKept => 'हाथ से सहेजा';
  @override
  String get historyKeptRelease => 'सहेजना बंद करें';
  @override
  String get historyCompareTooltip => 'दो संस्करणों की तुलना करें';
  @override
  String get historyCompareAction => 'तुलना करें';
  @override
  String get historyComparePick => 'तुलना के लिए दो संस्करण चुनें';
  @override
  String get historyCompareVersionsSubtitle =>
      'पुराने संस्करण से नए संस्करण में क्या बदला';
  @override
  String get historyLoadFailed => 'इतिहास नहीं पढ़ा जा सका';
  @override
  String get historyCompareSubtitle => 'मौजूदा संस्करण से तुलना';
  @override
  String get historyTabChanges => 'बदलाव';
  @override
  String get historyTabVersion => 'संस्करण';
  @override
  String get historyNoChanges => 'पाठ मौजूदा संस्करण जैसा ही है।';
  @override
  String get historyRestoreAction => 'यह संस्करण पुनर्स्थापित करें';
  @override
  String historyRestoreConfirmTitle(String when) =>
      '$when का संस्करण पुनर्स्थापित करें?';
  @override
  String get historyRestoreConfirmBody =>
      'मौजूदा पाठ पहले इतिहास में रखा जाता है, इसलिए आप कभी भी वापस जा '
      'सकते हैं।';
  @override
  String get historyRestoreConfirm => 'पुनर्स्थापित करें';
  @override
  String historyRestored(String when) =>
      '$when का संस्करण पुनर्स्थापित किया गया';
  @override
  String get historyRestoreFailed => 'संस्करण पुनर्स्थापित नहीं किया जा सका';
  @override
  String get actionUndo => 'पूर्ववत करें';
  @override
  String diffLineRange(int start, int end) => 'पंक्तियाँ $start–$end';
  @override
  String diffLineSingle(int line) => 'पंक्ति $line';
  @override
  String diffUnchanged(int count) =>
      count == 1 ? '1 अपरिवर्तित पंक्ति' : '$count अपरिवर्तित पंक्तियाँ';
  @override
  String get historyTakeHunk => 'यहाँ पुनर्स्थापित करें';
  @override
  String historyRestoreSelectedAction(int count) => count == 1
      ? '1 बदलाव पुनर्स्थापित करें'
      : '$count बदलाव पुनर्स्थापित करें';
  @override
  String get historyRestoreSelectedConfirmBody =>
      'चुने गए बदलाव इस संस्करण के पाठ पर लौट जाते हैं। नोट जैसा अभी है, पहले '
      'एक संस्करण के रूप में रखा जाता है, इसलिए आप इसे पूर्ववत कर सकते हैं।';
  @override
  String get historyNoteChangedReloaded =>
      'आप यहाँ थे तब नोट बदल गया — तुलना ताज़ा कर दी गई है।';
  @override
  String get historyVersionsTitle => 'कितने संस्करण रखें';
  @override
  String get historyVersionsSubtitle => 'हर नोट के लिए';
  @override
  String historyVersionsValue(int count) => count == 0 ? 'कोई नहीं' : '$count';
  @override
  String get historyIntervalTitle => 'नए संस्करणों के बीच कम से कम';
  @override
  String get historyIntervalSubtitle =>
      'लिखते समय; नोट संपादित करना शुरू करने पर एक संस्करण हमेशा रखा जाता है';
  @override
  String get historyIntervalOff => 'कोई संस्करण नहीं रखा जा रहा';
  @override
  String historyIntervalValue(int minutes) => '$minutes मिनट';
  @override
  String get settingsSectionTranscription => 'ट्रांसक्रिप्शन';
  @override
  String get transcriptionModelTitle => 'मॉडल';
  @override
  String get transcriptionModelNone => 'कोई नहीं';
  @override
  String get transcriptionLanguageTitle => 'भाषा';
  @override
  String get transcriptionLanguageSubtitle =>
      'आपकी रिकॉर्डिंग में बोली गई भाषा। इसे चुनना अपने आप पहचानने से ज़्यादा '
      'सटीक है।';
  @override
  String transcriptionLanguageApp(String language) => 'ऐप जैसी ($language)';
  @override
  String get transcriptionLanguageDetect => 'अपने आप पहचानें';
  @override
  String get transcriptionModelsTitle => 'ट्रांसक्रिप्शन मॉडल';
  @override
  String transcriptionModelsUsed(String size) => '$size इस्तेमाल में';
  @override
  String get transcriptionModelsInstalled => 'डाउनलोड किए गए';
  @override
  String get transcriptionModelsDownloading => 'डाउनलोड हो रहे हैं';
  @override
  String get transcriptionModelsAvailable => 'उपलब्ध';
  @override
  String get transcriptionModelsFooter =>
      'मॉडल इस डिवाइस पर ऐप के स्टोरेज में रहते हैं। वे लाइब्रेरी में कॉपी या '
      'सिंक नहीं किए जाते।';
  @override
  String get transcriptionModelDefault => 'डिफ़ॉल्ट';
  @override
  String get transcriptionModelSlow => 'धीमा';
  @override
  String get transcriptionModelHintTiny => 'सबसे तेज़, सबसे कम सटीक';
  @override
  String get transcriptionModelHintBase => 'गति और सटीकता का अच्छा संतुलन';
  @override
  String get transcriptionModelHintSmall => 'ज़्यादा सटीक, लगभग 3× धीमा';
  @override
  String get transcriptionModelHintMedium => 'बहुत सटीक, फ़ोन पर धीमा';
  @override
  String get transcriptionModelHintLarge => 'सबसे सटीक, बहुत मेमोरी चाहिए';
  @override
  String transcriptionModelDeleteTitle(String model) => '$model मॉडल हटाएँ?';
  @override
  String transcriptionModelDeleteBody(String size) =>
      'इससे $size खाली होगा। आप बाद में मॉडल फिर से डाउनलोड कर सकते हैं।';
  @override
  String get downloadFailed =>
      'डाउनलोड नहीं हो सका। कनेक्शन जाँचें और फिर से कोशिश करें।';
  @override
  String get actionRetry => 'फिर से कोशिश करें';
  @override
  String get decimalSeparator => '.';
  @override
  String get downloadRetrying => 'कनेक्शन टूट गया, फिर से कोशिश हो रही है…';
  @override
  String downloadPaused(String progress) => '$progress पर रुका हुआ';
  @override
  String get actionResume => 'फिर शुरू करें';
  @override
  String get audioTranscribe => 'ट्रांसक्राइब करें';
  @override
  String get audioTrim => 'छोटा करें';
  @override
  String get audioTrimWavOnly => 'केवल WAV क्लिप छोटे किए जा सकते हैं';
  @override
  String get audioTrimFailed => 'क्लिप छोटी नहीं की जा सकी।';
  @override
  String get audioTrimReplaced => 'बदल दिया गया। पुरानी क्लिप कचरे में है।';
  @override
  String get audioTranscriptNote => 'प्रतिलेख को नोट के रूप में सहेजें';
  @override
  String audioTranscriptNoteExists(String name) =>
      '$name पहले से मौजूद है। बदलें?';
  @override
  String get audioTranscriptNoteFailed => 'नोट सहेजा नहीं जा सका।';
  @override
  String get audioTranscribeUnsupported => 'इस डिवाइस पर केवल WAV रिकॉर्डिंग';
  @override
  String get transcriptionQueued => 'कतार में';
  @override
  String get transcriptionPreparing => 'ऑडियो तैयार हो रहा है…';
  @override
  String transcriptionRunning(int percent) =>
      'ट्रांसक्राइब हो रहा है… $percent%';
  @override
  String transcriptionWaitingForModel(String model, int percent) =>
      '$model डाउनलोड हो रहा है · $percent%';
  @override
  String get transcriptionSaved => 'ट्रांसक्रिप्शन विवरण में जोड़ दिया गया';
  @override
  String get transcriptionNoSpeech =>
      'इस रिकॉर्डिंग में कोई बोली नहीं पहचानी गई';
  @override
  String get transcriptionFailed => 'ट्रांसक्रिप्शन नहीं हो सका';
  @override
  String get transcriptionPickModelTitle => 'मॉडल चुनें';
  @override
  String get transcriptionPickModelBody =>
      'ट्रांसक्रिप्शन इसी डिवाइस पर होता है और रिकॉर्डिंग कभी अपलोड नहीं '
      'होती। मॉडल एक ही बार डाउनलोड होता है।';
  @override
  String get transcriptionPickModelAction =>
      'डाउनलोड करें और ट्रांसक्राइब करें';
  @override
  String get transcriptionModelRecommended => 'सुझाया गया';
  @override
  String get transcriptionExistingTitle => 'इस रिकॉर्डिंग का विवरण पहले से है';
  @override
  String get transcriptionExistingBody =>
      'इसे ट्रांसक्रिप्शन से बदलें या ट्रांसक्रिप्शन नीचे जोड़ें?';
  @override
  String get transcriptionAppend => 'नीचे जोड़ें';
  @override
  String get transcriptionReplace => 'बदलें';
  @override
  String get settingsSectionSync => 'सिंक';
  @override
  String get syncNotConfigured => 'इस लाइब्रेरी के लिए सेट नहीं है';
  @override
  String get syncNeverSynced => 'कभी सिंक नहीं हुआ';
  @override
  String syncLastSynced(String when) => 'सिंक किया गया: $when';
  @override
  String get syncRunning => 'सिंक हो रहा है…';
  @override
  String syncScreenSubtitle(String library) => 'लाइब्रेरी $library';
  @override
  String get syncUrlLabel => 'फ़ोल्डर का पता';
  @override
  String get syncUrlRequired => 'सर्वर का पता दर्ज करें';
  @override
  String get syncUrlHint =>
      'फ़ोल्डर पहले से मौजूद होना चाहिए। पता वैसे ही कॉपी करें '
      'जैसे सर्वर उसे दिखाता है।';
  @override
  String get syncBackendWebdav => 'WebDAV सर्वर';
  @override
  String get syncBackendFolder => 'स्थानीय फ़ोल्डर';
  @override
  String get syncFolderLabel => 'फ़ोल्डर';
  @override
  String get syncFolderChoose => 'फ़ोल्डर चुनें…';
  @override
  String get syncFolderHint =>
      'इस डिवाइस का एक फ़ोल्डर जिसे कोई और टूल सिंक में रखता है — Syncthing, '
      'Dropbox, OneDrive, Google Drive। लाइब्रेरी इसके साथ वैसे ही सिंक होती '
      'है जैसे सर्वर के साथ।';
  @override
  String get syncFolderRequired => 'पहले एक फ़ोल्डर चुनें';
  @override
  String get syncHttpWarning =>
      'बिना एन्क्रिप्शन का कनेक्शन: VPN पर या आपके लोकल नेटवर्क '
      'में ठीक है।';
  @override
  String get syncUserLabel => 'उपयोगकर्ता';
  @override
  String get syncUserHint =>
      'अगर सर्वर क्रेडेंशियल नहीं माँगता, तो खाली छोड़ें।';
  @override
  String get syncPasswordLabel => 'पासवर्ड';
  @override
  String get syncPasswordHint =>
      'इस डिवाइस के कीचेन में रखा जाता है, लाइब्रेरी की फ़ाइलों '
      'में कभी नहीं।';
  @override
  String get syncPasswordKeepHint =>
      'सहेजा गया पासवर्ड रखने के लिए खाली छोड़ें।';
  @override
  String get syncShowPassword => 'पासवर्ड दिखाएँ';
  @override
  String get syncHidePassword => 'पासवर्ड छिपाएँ';
  @override
  String get syncTestAction => 'कनेक्शन जाँचें';
  @override
  String get syncTesting => 'जाँच हो रही है…';
  @override
  String get syncRetargetWarning =>
      'नया पता या उपयोगकर्ता होने पर अगला सिंक पहले सिंक की तरह '
      'फिर से शुरू होगा।';
  @override
  String get syncTestOk => 'कनेक्शन काम कर रहा है';
  @override
  String get syncModeFull => 'पूर्ण मोड';
  @override
  String get syncModeCompatible => 'संगत मोड';
  @override
  String syncTestOkSubtitle(String mode, int ms) => '$mode · $ms ms';
  @override
  String get syncCapBasic => 'पढ़ना, लिखना और हटाना';
  @override
  String get syncCapEtags => 'फ़ाइल फ़िंगरप्रिंट (ETag)';
  @override
  String get syncCapNoEtags => 'फ़ाइल फ़िंगरप्रिंट (ETag) नहीं';
  @override
  String get syncCapNoEtagsDetail =>
      'आकार और तारीख़ की तुलना होती है; शक होने पर फिर से '
      'डाउनलोड होता है';
  @override
  String get syncCapGuarded => 'सुरक्षित लेखन';
  @override
  String get syncCapUnguarded => 'असुरक्षित लेखन';
  @override
  String get syncCapUnguardedDetail =>
      'लिखने से ठीक पहले सर्वर पर फ़ाइल जाँची जाती है';
  @override
  String get syncCapMove => 'दोबारा अपलोड किए बिना नाम बदलना';
  @override
  String get syncCapNoMove => 'सर्वर पर नाम नहीं बदला जा सकता';
  @override
  String get syncCapNoMoveDetail =>
      'नाम बदलना एक हटाना और नया अपलोड बन जाता है';
  @override
  String get syncCompatibleNote =>
      'संगत मोड में सिंक वैसे ही काम करता है, बस कुछ ज़्यादा '
      'अनुरोधों के साथ।';
  @override
  String get syncTestInvalidUrl => 'मान्य पता नहीं';
  @override
  String get syncTestInvalidUrlHint =>
      'http:// या https:// पता डालें, उसमें उपयोगकर्ता या '
      'पासवर्ड न हो।';
  @override
  String get syncTestOffline => 'सर्वर तक पहुँच नहीं';
  @override
  String get syncTestOfflineHint =>
      'क्या VPN चालू है? 10.x या 192.168.x पता सिर्फ़ उसी '
      'नेटवर्क से काम करता है।';
  @override
  String get syncTestAuth => 'उपयोगकर्ता या पासवर्ड अस्वीकार';
  @override
  String get syncTestAuthHint => 'इन्हें जाँचें, फिर दोबारा टेस्ट करें।';
  @override
  String get syncTestNotFound => 'फ़ोल्डर मौजूद नहीं है';
  @override
  String get syncTestNotFoundHint => 'इसे सर्वर पर बनाएँ या पता ठीक करें।';
  @override
  String get syncTestUnsupported => 'यह WebDAV फ़ोल्डर नहीं है';
  @override
  String get syncTestUnsupportedHint =>
      'सर्वर जवाब देता है, पर WebDAV की तरह नहीं।';
  @override
  String get syncTestFailed => 'जाँच सफल नहीं हुई';
  @override
  String get syncSaveFailed =>
      'सेटिंग्स सहेजी नहीं गईं: पासवर्ड यहाँ संग्रहीत नहीं हो सका।';
  @override
  String get syncTestCertificate => 'प्रमाणपत्र पर भरोसा नहीं है';
  @override
  String get syncTestCertificateHint =>
      'प्रमाणपत्र सत्यापित नहीं हो सकता। इस पर तभी भरोसा करें जब इसका '
      'फ़िंगरप्रिंट सर्वर के दिखाए फ़िंगरप्रिंट से मेल खाता हो।';
  @override
  String get syncCertTrustTitle => 'इस प्रमाणपत्र पर भरोसा करें?';
  @override
  String syncCertTrustBody(String host, String fingerprint) =>
      '«$host» का प्रमाणपत्र सत्यापित नहीं हो सकता।\n\nSHA-256 '
      'फ़िंगरप्रिंट:\n$fingerprint\n\nइस पर तभी भरोसा करें जब यह वही '
      'प्रमाणपत्र हो जिसकी आप अपेक्षा करते हैं। Niman इस गंतव्य के लिए '
      'केवल यही एक प्रमाणपत्र स्वीकार करता है, कोई और नहीं।';
  @override
  String get syncCertTrustAction => 'इस प्रमाणपत्र पर भरोसा करें';
  @override
  String get syncCertTrustedTitle => 'प्रमाणपत्र विश्वसनीय';
  @override
  String syncCertTrustedSubtitle(String fingerprint) => 'SHA-256 $fingerprint';
  @override
  String get syncCertForgetTitle => 'यह प्रमाणपत्र भुला दें?';
  @override
  String get syncCertForgetBody =>
      'यह गंतव्य डिवाइस के प्रमाणपत्र भंडार के सामने फिर जाँचा जाएगा, और '
      'स्व-हस्ताक्षरित प्रमाणपत्र एक बार फिर पुष्ट करना होगा। और कुछ नहीं '
      'बदलता।';
  @override
  String get syncCertForgetAction => 'भुला दें';
  @override
  String get syncNowAction => 'अभी सिंक करें';
  @override
  String get syncSectionServer => 'सर्वर';
  @override
  String get syncServerRow => 'पता, उपयोगकर्ता और पासवर्ड';
  @override
  String get syncRetestTitle => 'सर्वर को फिर से जाँचें';
  @override
  String syncProbedAgo(String when) => 'पिछली जाँच: $when';
  @override
  String get syncDisconnectTitle => 'इस लाइब्रेरी को डिस्कनेक्ट करें';
  @override
  String get syncDisconnectSubtitle => 'फ़ाइलें यहाँ और सर्वर पर बनी रहती हैं';
  @override
  String get syncDisconnectConfirmTitle => 'सिंक डिस्कनेक्ट करें?';
  @override
  String get syncDisconnectConfirmBody =>
      'यह लाइब्रेरी इस डिवाइस पर सिंक होना बंद कर देती है। कोई '
      'फ़ाइल नहीं हटती, न यहाँ न सर्वर पर। अगर आप इसे फिर से '
      'जोड़ते हैं, तो पहला सिंक शुरू से होगा।';
  @override
  String get syncDisconnectConfirm => 'डिस्कनेक्ट करें';
  @override
  String get syncFirstTitle => 'पहला सिंक';
  @override
  String get syncFirstIntro =>
      'मैंने लाइब्रेरी की तुलना सर्वर के फ़ोल्डर से की:';
  @override
  String get syncFirstUpload => 'अपलोड करनी हैं';
  @override
  String get syncFirstDownload => 'डाउनलोड करनी हैं';
  @override
  String get syncFirstBoth => 'दोनों तरफ़';
  @override
  String get syncFirstBothHint =>
      'एक जैसी: कोई ट्रांसफ़र नहीं। अलग: सुलझानी हैं';
  @override
  String get syncFirstNoDelete =>
      'पहला सिंक कुछ नहीं हटाता, न यहाँ न सर्वर पर।';
  @override
  String get syncStartAction => 'शुरू करें';
  @override
  String syncMassTrashTitle(int count) => '$count फ़ाइलें ट्रैश में भेजें?';
  @override
  String syncMassTrashBody(int count, int total) =>
      'सिंक की गई $total में से $count फ़ाइलें सर्वर पर नहीं '
      'हैं। आमतौर पर इसका मतलब होता है गलत पता, NAS की डिस्क '
      'माउंट न होना या गलती से खाली हुआ फ़ोल्डर।';
  @override
  String get syncMassTrashHint =>
      'अगर आपने इन्हें सच में किसी दूसरे डिवाइस पर हटाया है, तो '
      'पुष्टि करें: यहाँ ये ट्रैश में जाएँगी।';
  @override
  String get syncMassTrashConfirm => 'ट्रैश में भेजें';
  @override
  String syncMassDeleteTitle(int count) => 'सर्वर से $count फ़ाइलें हटाएँ?';
  @override
  String syncMassDeleteBody(int count, int total) =>
      'सिंक की गई $total में से $count फ़ाइलें यहाँ नहीं हैं। '
      'अगर आपने इन्हें नहीं हटाया, तो रद्द करें और लाइब्रेरी का '
      'फ़ोल्डर जाँचें।';
  @override
  String get syncMassDeleteConfirm => 'सर्वर से हटाएँ';
  @override
  String get syncStageConnecting => 'सर्वर से जुड़ रहा है…';
  @override
  String get syncStageComparing => 'सर्वर से तुलना हो रही है…';
  @override
  String syncStageApplying(int done, int total) =>
      'सिंक हो रहा है · $total में से $done';
  @override
  String get syncStatusWarnings => 'चेतावनियों के साथ सिंक हुआ';
  @override
  String syncConflictsHeader(int count) => 'यहाँ और सर्वर पर बदली गईं · $count';
  @override
  String get syncConflictHint => 'किसी भी संस्करण को छुआ नहीं गया';
  @override
  String get syncResolveAction => 'सुलझाएँ';
  @override
  String syncFailuresHeader(int count) => 'सिंक नहीं हुईं · $count';
  @override
  String get syncFailuresHint => 'अगले सिंक में फिर कोशिश होगी';
  @override
  String get syncAbortAuth => 'सर्वर ने पासवर्ड अस्वीकार किया';
  @override
  String get syncAbortMissingPassword => 'कोई पासवर्ड सहेजा नहीं गया';
  @override
  String get syncAbortOffline => 'सर्वर तक पहुँच नहीं';
  @override
  String get syncAbortRemoteMissing => 'सर्वर पर फ़ोल्डर अब नहीं है';
  @override
  String get syncAbortUnsupported => 'सर्वर अब WebDAV की तरह काम नहीं करता';
  @override
  String get syncAbortFailed => 'सिंक सफल नहीं हुआ';
  @override
  String get syncAbortNotConfirmed => 'सिंक रद्द किया गया';
  @override
  String get syncAbortNothingTouched =>
      'किसी फ़ाइल को छुआ नहीं गया। आपके बदलाव अगले सफल सिंक तक '
      'यहीं रहेंगे।';
  @override
  String syncLastSuccess(String when) => 'पिछला सफल सिंक: $when';
  @override
  String get syncNoSuccessYet => 'अभी तक कोई सफल सिंक नहीं';
  @override
  String get syncUpdatePasswordAction => 'पासवर्ड अपडेट करें';
  @override
  String get syncRetryAction => 'फिर कोशिश करें';
  @override
  String get syncOpenSettingsAction => 'सेटिंग';
  @override
  String syncTrashedSnack(int count) => count == 1
      ? 'सिंक पूरा हुआ · कहीं और हटाई गई 1 फ़ाइल ट्रैश में है'
      : 'सिंक पूरा हुआ · कहीं और हटाई गई $count फ़ाइलें ट्रैश में '
            'हैं';
  @override
  String syncConflictsSnack(int count) => count == 1
      ? 'सिंक पूरा हुआ · सुलझाने के लिए 1 टकराव'
      : 'सिंक पूरा हुआ · सुलझाने के लिए $count टकराव';
  @override
  String get syncShowAction => 'दिखाएँ';
  @override
  String get syncConflictTitle => 'टकराव सुलझाएँ';
  @override
  String get syncConflictBinary =>
      'यह टेक्स्ट फ़ाइल नहीं है: चुनें कि कौन-सी कॉपी रखनी है।';
  @override
  String get syncConflictKeepNote =>
      'जो कॉपी आप नहीं रखते, वह नोट के इतिहास में रहती है।';
  @override
  String get syncKeepLocal => 'इस डिवाइस वाली रखें';
  @override
  String get syncKeepRemote => 'सर्वर वाली रखें';
  @override
  String get syncConflictLoadFailed => 'दोनों संस्करण नहीं पढ़े जा सके';
  @override
  String get syncResolveFailed => 'टकराव नहीं सुलझाया जा सका';
  @override
  String get syncResolved => 'टकराव सुलझ गया';
  @override
  String get syncConflictMoved =>
      'इस बीच एक संस्करण बदल गया: टकराव फिर से पढ़ा गया, दोबारा चुनें।';
  @override
  String get syncSectionWhen => 'कब सिंक करें';
  @override
  String get syncAutoTitle => 'अपने-आप';
  @override
  String get syncAutoSubtitle => 'बदलावों के बाद, खोलने पर और तय अंतराल पर';
  @override
  String get syncIntervalTitle => 'सर्वर जाँचने का अंतराल';
  @override
  String get syncIntervalSubtitle => 'सिर्फ़ ऐप खुला रहने पर';
  @override
  String get syncIntervalDialogBody =>
      'ऐप खुला रहते हुए दूसरे डिवाइस पर किए गए बदलाव देखने के लिए। '
      '«कभी नहीं» चुनने पर सिर्फ़ बदलावों के बाद और खोलने पर।';
  @override
  String syncIntervalMinutes(int count) =>
      count == 1 ? '1 मिनट' : '$count मिनट';
  @override
  String get syncIntervalNever => 'कभी नहीं';
  @override
  String get syncWifiOnlyTitle => 'सिर्फ़ Wi-Fi पर';
  @override
  String get syncWifiOnlySubtitle => 'मोबाइल डेटा पर सिर्फ़ हाथ से सिंक करें';
  @override
  String syncPendingChanges(int count) =>
      count == 1 ? '1 बदलाव बाकी है' : '$count बदलाव बाकी हैं';
  @override
  String syncRetryIn(String wait) => '$wait में फिर कोशिश होगी';
  @override
  String syncWaitSeconds(int seconds) => '$seconds सेकंड';
  @override
  String syncWaitMinutes(int minutes) => '$minutes मिनट';
  @override
  String get syncWaitingForWifi => 'Wi-Fi का इंतज़ार';
  @override
  String get syncWaitingForNetwork => 'कनेक्शन का इंतज़ार';
  @override
  String get syncMobileDataHint =>
      '«अभी सिंक करें» फिर भी मोबाइल डेटा इस्तेमाल करता है।';
  @override
  String get syncQueueKeptHint =>
      'बदलाव यहीं रहते हैं, ऐप बंद करने पर भी, और सर्वर के जवाब देते ही '
      'अपने-आप भेज दिए जाते हैं।';
  @override
  String get syncAutoPaused => 'अपने-आप सिंक रुका हुआ है';
  @override
  String get syncPausedAuthHint =>
      'पासवर्ड अपडेट करने या हाथ से सिंक करने पर यह फिर शुरू होगा।';
  @override
  String get syncPausedServerHint =>
      'पता ठीक करने या हाथ से सिंक करने पर यह फिर शुरू होगा।';
  @override
  String get syncPausedConfirmHint =>
      '«अभी सिंक करें» दिखाता है कि क्या हटेगा, और पहले पूछता है।';
  @override
  String get syncNeedsConfirmation => 'आपकी पुष्टि का इंतज़ार';
  @override
  String get syncMergeIntro =>
      'जो बदलाव ओवरलैप नहीं होते वे पहले ही मिला दिए गए हैं; '
      'जहाँ होते हैं वहाँ चुनें कि क्या रखना है।';
  @override
  String get syncMergeClean =>
      'दोनों संस्करण अपने-आप मिल जाते हैं: कुछ भी ओवरलैप नहीं होता।';
  @override
  String get syncMergeNoBase =>
      'मिलाने के लिए कोई साझा संस्करण नहीं है: जहाँ भी दोनों प्रतियाँ अलग '
      'हैं, वहाँ आप चुनें।';
  @override
  String syncMergeOverlap(int index, int total) => 'ओवरलैप $index / $total';
  @override
  String get syncMergeFromLocal => 'इस डिवाइस से';
  @override
  String get syncMergeFromRemote => 'सर्वर से';
  @override
  String get syncMergeRemovedLines => 'हटाई गई पंक्तियाँ';
  @override
  String get syncMergeAbsentLines => 'इस प्रति में नहीं';
  @override
  String get syncMergeKeepLocal => 'मेरी';
  @override
  String get syncMergeKeepRemote => 'सर्वर की';
  @override
  String get syncMergeKeepBoth => 'दोनों';
  @override
  String get syncMergeSave => 'मिलान सहेजें';
  @override
  String get syncMergeKeepWhole => 'या पूरी एक कॉपी रखें';

  // The welcome deck and the guided tour (#308).

  @override
  String get welcomeSkip => 'छोड़ें';
  @override
  String get welcomeNext => 'आगे';
  @override
  String get welcomeBack => 'पीछे';
  @override
  String get welcomeStart => 'लिखना शुरू करें';
  @override
  String get welcomeClose => 'बंद करें';
  @override
  String get welcomeNotesTitle => 'आपके नोट फ़ाइलें हैं';
  @override
  String get welcomeNotesBody =>
      'एक नोट एक .md फ़ाइल है, आपके चुने हुए फ़ोल्डरों में। कोई खाता '
      'नहीं, हमारा कोई फ़ॉर्मैट नहीं: Niman के बिना भी वे आपके रहते हैं, '
      'और आपके अपने सर्वर से सिंक होते हैं।';
  @override
  String get welcomeModesTitle => 'जैसे चाहें वैसे लिखें';
  @override
  String get welcomeModesBody =>
      'लिखते समय ही नोट को सजा हुआ देखें, या उसका Markdown लिखें। [[ से '
      'दूसरा नोट जोड़ें; सूत्र और आरेख अपने आप बन जाते हैं।';
  @override
  String get welcomeKindsTitle => 'एक नोट और भी कुछ हो सकता है';
  @override
  String get welcomeKindsBody =>
      'ख़रीदारी की सूची, बोर्ड, कार्ड की गड्डी, प्रस्तुति। बस देखने का '
      'तरीका बदलता है: फ़ाइल नोट ही रहती है।';
  @override
  String get welcomeWorkTitle => 'कोई बड़ा काम हाथ में लें';
  @override
  String get welcomeWorkBody =>
      'एक प्रोजेक्ट किसी उपन्यास, कोर्स, शोध-प्रबंध या सॉफ़्टवेयर को एक '
      'साथ रखता है। व्हाइटबोर्ड पर नोट और चित्र सजाएँ और उन्हें तीरों से '
      'जोड़ें।';
  @override
  String get welcomeReadTitle => 'पढ़ें और सीखें';
  @override
  String get welcomeReadBody =>
      'PDF, किताबें और कॉमिक्स वहीं खुलते हैं जहाँ आपने छोड़े थे। जो आप '
      'हाइलाइट करते हैं वह नोट में जाता है, और दोहराने के कार्ड बन सकता '
      'है।';
  @override
  String get welcomeDaysTitle => 'अपने दिनों का हिसाब रखें';
  @override
  String get welcomeDaysBody =>
      'नियत तिथि और रिमाइंडर वाले कार्य, डायरी में हर दिन एक नोट, '
      'कैलेंडर पर कार्यक्रम। होम आज की ज़रूरी चीज़ें एक जगह लाता है।';
  @override
  String get welcomeQuestionTitle => 'क्या आपने पहले Markdown लिखा है?';
  @override
  String get welcomeQuestionNote =>
      'यह केवल तय करता है कि ऐप कैसे शुरू होगा। आप कभी भी सेटिंग्स '
      '→ एडिटर में कोई भी एडिटर चालू या बंद कर सकते हैं।';
  @override
  String get welcomeAnswerNone => 'कभी नहीं';
  @override
  String get welcomeAnswerNoneHint =>
      'लाइव एडिटर, और Markdown स्रोत तब तक नहीं दिया जाता जब तक आप '
      'उसे चालू न करें।';
  @override
  String get welcomeAnswerSome => 'थोड़ा';
  @override
  String get welcomeAnswerSomeHint =>
      'लाइव एडिटर नोट खोलता है; Markdown स्रोत एक स्विच दूर है।';
  @override
  String get welcomeAnswerFluent => 'हमेशा';
  @override
  String get welcomeAnswerFluentHint =>
      'Markdown स्रोत, जैसा ऐप के साथ आता है।';
  @override
  String get welcomeTourOffer => 'मुझे ऐप दिखाएँ';
  @override
  String get welcomeTourOfferNote =>
      'टूर आपकी पहली लाइब्रेरी खुलने पर शुरू होता है, और असली '
      'नियंत्रणों की ओर इशारा करता है।';
  @override
  String get welcomeDeckCommand => 'Niman क्या कर सकता है';
  @override
  String get welcomeTourCommand => 'टूर पर चलें';
  @override
  String get tourDone => 'हो गया';
  @override
  String get tourOfferTitle => 'घुमाऊँ आपको?';
  @override
  String get tourOfferBody =>
      'ऐप में कुछ कदम, असली नियंत्रणों की ओर इशारा करते हुए। आप '
      'किसी भी कदम पर रुक सकते हैं और बाद में कमांड पैलेट से जारी '
      'रख सकते हैं।';
  @override
  String get tourOfferYes => 'दिखाएँ';
  @override
  String get tourOfferNo => 'अभी नहीं';
  @override
  String get tourTreeTitle => 'आपकी लाइब्रेरी';
  @override
  String get tourTreeBody =>
      'यह वही फ़ोल्डर है जिसे आपने चुना, फ़ोल्डर दर फ़ोल्डर। Niman '
      'के बाहर किसी फ़ाइल से जो कुछ करते हैं, वह यहाँ पहुँचते ही '
      'दिखने लगता है।';
  @override
  String get tourCreateTitle => 'नोट बनाएँ';
  @override
  String get tourCreateBody =>
      'नोट, सूचियाँ, वॉइस नोट, टेम्पलेट, फ़ोल्डर और क्विक नोट सब यहीं से '
      'शुरू होते हैं।';
  @override
  String get tourNoteTitle => 'एक बार में एक नोट';
  @override
  String get tourNoteBody =>
      'स्क्रीन पर नोट; जो आपने खोले वे ऊपर टैब में रहते हैं, और '
      'चौड़ी विंडो में बगल में दूसरा पैन खुल सकता है।';
  @override
  String get tourModesTitle => 'लिखने के तीन तरीके';
  @override
  String get tourModesBody =>
      'Markdown स्रोत लिखें, उसे पढ़े जाने के तरह लिखें, या पढ़ें — '
      'यह स्विच हर नोट पर लागू है, और लाइब्रेरी सेटिंग तय करती है '
      'कि क्या खुलेगा।';
  @override
  String get tourToolbarTitle => 'टूलबार';
  @override
  String get tourToolbarBody =>
      'जिस पंक्ति में हैं उस पर फ़ॉर्मैटिंग, और राइट-क्लिक पर वही '
      'क्रियाएँ। Niman जो भी रचना पढ़ता है वह चीट शीट में है।';
  @override
  String get tourCheatsheetTitle => 'हर रचना, बगल में लिखी';
  @override
  String get tourCheatsheetBody =>
      'यह चीट शीट है। हर उदाहरण कॉपी किया जा सकता है, और इन्सर्ट '
      'उसे आपके खुले नोट में डाल देता है।';
  @override
  String get tourCheatsheetOpen => 'इसे खोलें';
  @override
  String get tourDockTitle => 'रूपरेखा, टैग, इतिहास';
  @override
  String get tourDockBody =>
      'नोट की रूपरेखा, उसके टैग और उसके पुराने संस्करण, बगल में। '
      'फ़ोन पर नोट का मेन्यू वही तीन खोलता है।';
  @override
  String get tourLibraryTitle => 'लाइब्रेरी का मेन्यू';
  @override
  String get tourLibraryBody =>
      'आपकी लाइब्रेरी का नाम बार के सिरे पर दिखता है। उसका मेन्यू दूसरी '
      'लाइब्रेरी खोलता है, सिंक दिखाता है, फ़ोल्डर इम्पोर्ट करता है और '
      'इसे बंद करता है।';
  @override
  String get tourPlacesBody =>
      'होम, नोट, कार्य, डायरी, किताबें, अध्ययन, प्रोजेक्ट और आँकड़े, हर '
      'एक अपने नाम के साथ। किसी पर राइट-क्लिक करने से उसका मेन्यू खुलता '
      'है: उसे अपने नोट के बगल में खोलें, या बार से छिपाएँ।';
  @override
  String get tourBarBody =>
      'चार जगहें जो आप सबसे ज़्यादा इस्तेमाल करते हैं; इन्हें सेटिंग → '
      'नेविगेशन चुनती है। बाकी और के नीचे हैं।';
  @override
  String get tourColumnTitle => 'हर जगह का अपना कॉलम';
  @override
  String get tourColumnBody =>
      'नोट के बगल में हर जगह का अपना कॉलम है: नोट का ट्री, कार्य के व्यू, '
      'डायरी का महीना, किताबों की शेल्फ़, अध्ययन के डेक। जिस जगह पर हैं '
      'उसे दबाने से कॉलम दिखता या छिपता है।';
  @override
  String get tourSearchBody =>
      'नोट, कार्य, कमांड और सेटिंग एक ही खोज में: किसी एक पर कूदने या उसे '
      'चलाने के लिए टाइप करें।';
  @override
  String get tourCreatePhoneBody =>
      '+ नया शीट खोलता है: एक नोट, एक कार्य, एक ईवेंट, आज की डायरी '
      'प्रविष्टि और बाकी। दबाए रखने पर वह वही बनाता है जिसके लिए वह जगह '
      'है।';
  @override
  String get tourMoreBody =>
      'वे जगहें जिन्हें बार छोड़ देता है, फिर लाइब्रेरी — बदलना, सिंक, '
      'इम्पोर्ट, ट्रैश — और सेटिंग।';
  @override
  String get tourNotePhoneBody =>
      'स्क्रीन पर नोट। जो नोट आपने खोले वे खुले रहते हैं: उसके बार की '
      'गिनती उनकी सूची खोलती है।';
  @override
  String welcomePageOf(int page, int of) => '$page / $of';

  // Cascading a checklist tick (#326).

  @override
  String get cascadeChecklistTitle => 'नेस्ट किए चेकबॉक्स पर टिक करें';
  @override
  String get cascadeChecklistSubtitle =>
      'किसी चेकबॉक्स पर टिक करने से उसके नीचे नेस्ट किए गए भी टिक '
      'हो जाते हैं। हटाने पर वे वैसे ही रहते हैं।';
  @override
  String get linkPreviewTitle => 'लिंक का पूर्वावलोकन';
  @override
  String get linkPreviewSubtitle =>
      'रीडिंग व्यू में किसी लिंक पर पॉइंटर ले जाएँ, या एडिटर में Ctrl (Mac '
      'पर ⌘) दबाकर उस पर रखें, ताकि वह जिस नोट की ओर इशारा करता है उसे एक '
      'छोटे कार्ड में देख सकें। टच स्क्रीन पर रीडिंग व्यू में किसी लिंक को '
      'देर तक दबाएँ।';
  @override
  String get linkPreviewOpen => 'खोलें';

  // Rebuilding the index file (#368).

  @override
  String get rebuildIndexTitle => 'इंडेक्स फिर से बनाएँ';

  // What the template checker says in the editor (T-TPL-09).

  @override
  String templateHintDidYouMean(String fix) => 'क्या आपका मतलब $fix था?';
  @override
  String get templateHintNoFix =>
      'कोई सुधार नहीं सुझाया गया — पाठ जैसा लिखा है वैसा ही रहता है।';
  @override
  String get templateHintFixAction => 'सुधारें';
  @override
  String get templateHintDismissAction => 'हटाएँ';
  @override
  String templateProblems(int count) => count == 1
      ? 'इस टेम्पलेट में 1 समस्या'
      : 'इस टेम्पलेट में $count समस्याएँ';
  // The wikilink panel (#475) and the two book forms it offers after `#`.

  @override
  String wikilinkHeadingsIn(String named) => '$named में हेडिंग';
  @override
  String wikilinkBlocksIn(String named) => '$named में ब्लॉक';
  @override
  String get wikilinkHeadingsEverywhere => 'पूरी लाइब्रेरी की हेडिंग';
  @override
  String get wikilinkBlocksEverywhere => 'पूरी लाइब्रेरी के ब्लॉक';
  @override
  String wikilinkPlacesIn(String named) => '$named में स्थान';
  @override
  String get wikilinkThisNote => 'इस नोट में';
  @override
  String wikilinkNoMatchHeading(String query) =>
      '«$query» से मेल खाती कोई हेडिंग नहीं।';
  @override
  String wikilinkNoMatchBlock(String query) =>
      '«$query» से मेल खाता कोई ब्लॉक नहीं।';
  @override
  String wikilinkNoMatchNote(String query) =>
      '«$query» से मेल खाता कोई नोट नहीं।';
  @override
  String wikilinkNoMatchFile(String query) =>
      '“$query” से कोई फ़ाइल मेल नहीं खाती।';
  @override
  String get wikilinkNoHeading => 'इस नोट में उस नाम की कोई हेडिंग नहीं है';
  @override
  String get wikilinkNoBlock => 'इस नोट में उस आईडी का कोई ब्लॉक नहीं है';
  @override
  String get wikilinkNoHeadingAnywhere =>
      'लाइब्रेरी के किसी नोट में ऐसी हेडिंग नहीं है';
  @override
  String get wikilinkNoBlockAnywhere =>
      'लाइब्रेरी के किसी नोट में उस आईडी का ब्लॉक नहीं है';
  @override
  String get wikilinkNoNote => 'लाइब्रेरी में उस नाम या उपनाम वाला कुछ नहीं है';
  @override
  String wikilinkAlias(String alias) => 'उपनाम $alias';
  @override
  String get wikilinkBookNote =>
      'पृष्ठ चुना जाता है, सूची से नाम नहीं दिया जाता: उसका नंबर लिखें।';
  @override
  String get wikilinkFooterMove => 'खिसकाएँ';
  @override
  String get wikilinkFooterOr => 'या';
  @override
  String get wikilinkFooterInsert => 'डालें';
  @override
  String get wikilinkFooterClose => 'बंद करें';
  @override
  String get suggesterPageHint => 'कोई संख्या लिखें';
  @override
  String get suggesterChapterHint => 'किताब की कोई फ़ाइल चुनें';

  // What the template checker found, as the hint writes it (T-TPL-09).

  @override
  String get templateProblemUnclosedBraces =>
      'खुले घुंघराले कोष्ठक बिना बंद हुए: इस प्लेसहोल्डर को कुछ भी बंद नहीं '
      'करता';
  @override
  String get templateProblemEmptyPlaceholder =>
      'खाली प्लेसहोल्डर: कोष्ठकों के बीच कोई नाम नहीं';
  @override
  String templateProblemUnknownPlaceholder(String name) =>
      'अज्ञात प्लेसहोल्डर «$name»';
  @override
  String templateProblemAskNoLabel(String name) =>
      '«$name» में लेबल नहीं: यह कुछ नहीं पूछता, और प्लेसहोल्डर ज्यों का त्यों '
      'रहता है';
  @override
  String templateProblemCounterNoName(String name) =>
      '«$name» में नाम नहीं: यह कुछ नहीं गिनता, और प्लेसहोल्डर ज्यों का त्यों '
      'रहता है';
  @override
  String templateProblemCursorFilters(String name) =>
      '«$name» फ़िल्टर नहीं लेता: कर्सर नहीं रखा जाता, और प्लेसहोल्डर ज्यों का '
      'त्यों रहता है';
  @override
  String get templateProblemUnclosedQuote =>
      'तारीख़ के प्रारूप में बिना बंद हुआ उद्धरण चिह्न: इसके बाद सब साधारण पाठ '
      'की तरह पढ़ा जाता है';
  @override
  String templateProblemUnknownDateToken(String token) =>
      'अज्ञात तारीख़ टोकन «$token»';
  @override
  String get templateProblemEmptyFilter =>
      'खाली फ़िल्टर: «|» के बाद कोई नाम नहीं';
  @override
  String templateProblemDateMove(String filter, String formats) =>
      '«$filter» तारीख़ खिसकाता है: खिसकाव सिर्फ़ $formats लेते हैं, और सिर्फ़ '
      'किसी भी अन्य फ़िल्टर से पहले';
  @override
  String templateProblemNotADateMove(String filter) =>
      '«$filter» तारीख़ का खिसकाव नहीं है: खिसकाव एक संख्या और एक इकाई है, '
      'जैसे '
      '«+7d» या «-1w»';
  @override
  String templateProblemSnapUnit(String filter, String units, String unit) =>
      '«$filter» $units पर लगता है, «$unit» पर नहीं';
  @override
  String templateProblemPadWidth(String filter, String argument) =>
      '«$filter» की चौड़ाई के लिए संख्या चाहिए, और «$argument» संख्या नहीं है';
  @override
  String templateProblemUnknownFilter(String name) => 'अज्ञात फ़िल्टर «$name»';
  @override
  String get diagramTitle => 'आरेख';

  @override
  String get fullScreen => 'पूर्ण स्क्रीन';
  @override
  String get commandInsertDiagram => 'आरेख डालें…';

  @override
  String get toolbarDiagram => 'आरेख';

  @override
  String diagramAllKinds(int count) => 'सभी $count प्रकार';

  @override
  String get diagramCommonKinds => 'सामान्य प्रकार';

  @override
  String diagramOpensBuilder(String kind) => '$kind, बिल्डर खोलता है';

  @override
  String diagramInsertsStarter(String kind) => '$kind, शुरुआती ढाँचा डालता है';

  @override
  String get diagramKindFlowchart => 'फ़्लोचार्ट';

  @override
  String get diagramHintFlowchart => 'चरण और विकल्प';

  @override
  String get diagramKindSequence => 'अनुक्रम';

  @override
  String get diagramHintSequence => 'संदेश क्रम से';

  @override
  String get diagramKindPie => 'पाई चार्ट';

  @override
  String get diagramHintPie => 'पूरे के हिस्से';

  @override
  String get diagramKindGantt => 'गैंट चार्ट';

  @override
  String get diagramHintGantt => 'तारीख़ों पर कार्य';

  @override
  String get diagramKindMindMap => 'माइंड मैप';

  @override
  String get diagramHintMindMap => 'मूल के चारों ओर विचार';

  @override
  String get diagramKindTimeline => 'समयरेखा';

  @override
  String get diagramHintTimeline => 'घटनाएँ क्रम से';

  @override
  String get diagramKindClass => 'क्लास';

  @override
  String get diagramHintClass => 'प्रकार और संबंध';

  @override
  String get diagramKindState => 'अवस्था';

  @override
  String get diagramHintState => 'अवस्थाएँ और बदलाव';

  @override
  String get diagramKindEr => 'इकाई-संबंध';

  @override
  String get diagramHintEr => 'इकाइयाँ और संबंध';

  @override
  String get diagramKindC4 => 'C4';

  @override
  String get diagramHintC4 => 'लोग और सिस्टम';

  @override
  String get diagramKindRequirement => 'आवश्यकताएँ';

  @override
  String get diagramHintRequirement => 'ज़रूरतें और उनकी पूर्ति';

  @override
  String get diagramKindJourney => 'यूज़र जर्नी';

  @override
  String get diagramHintJourney => 'कार्य कैसे हुआ';

  @override
  String get diagramKindGitGraph => 'Git ग्राफ़';

  @override
  String get diagramHintGitGraph => 'ब्रांच और कमिट';

  @override
  String get diagramKindKanban => 'कानबन';

  @override
  String get diagramHintKanban => 'कॉलम में कार्ड';

  @override
  String get diagramKindQuadrant => 'चतुर्थांश';

  @override
  String get diagramHintQuadrant => 'दो अक्षों पर बिंदु';

  @override
  String get diagramKindXyChart => 'XY चार्ट';

  @override
  String get diagramHintXyChart => 'बार और रेखाएँ';

  @override
  String get diagramKindSankey => 'सैंकी';

  @override
  String get diagramHintSankey => 'नोड के बीच प्रवाह';

  @override
  String get diagramKindBlock => 'ब्लॉक';

  @override
  String get diagramHintBlock => 'ग्रिड पर ब्लॉक';

  @override
  String get diagramKindPacket => 'पैकेट';

  @override
  String get diagramHintPacket => 'फ़ील्ड, बिट के अनुसार';

  @override
  String get diagramKindRadar => 'रडार';

  @override
  String get diagramHintRadar => 'अक्षों पर वक्र';

  @override
  String get diagramKindTreemap => 'ट्रीमैप';

  @override
  String get diagramHintTreemap => 'वृक्ष क्षेत्रफल के रूप में';

  @override
  String get diagramKindArchitecture => 'आर्किटेक्चर';

  @override
  String get diagramHintArchitecture => 'सेवाएँ और कड़ियाँ';

  @override
  String get commandExpandSelection => 'चयन विस्तृत करें';

  @override
  String get commandShrinkSelection => 'चयन संकुचित करें';

  @override
  String get commandGoToHeading => 'हेडिंग पर जाएँ';

  @override
  String get commandGoToLine => 'पंक्ति पर जाएँ';

  @override
  String get commandNextHeading => 'अगली हेडिंग';

  @override
  String get commandPreviousHeading => 'पिछली हेडिंग';

  @override
  String get commandToggleFold => 'फ़ोल्ड टॉगल करें';

  @override
  String get commandFoldAll => 'सभी फ़ोल्ड करें';

  @override
  String get commandUnfoldAll => 'सभी अनफ़ोल्ड करें';

  @override
  String goToLineHint(int line, int lines) =>
      'पंक्ति $line / $lines. पंक्ति संख्या लिखें, या पंक्ति:स्तंभ।';

  @override
  String get commandInsertTemplate => 'टेम्पलेट डालें';
  @override
  String get commandInsertColumns => 'स्तंभ डालें';

  @override
  String get commandInsertEisenhower => 'आइज़नहावर मैट्रिक्स डालें';

  @override
  String get eisenhowerMatrix => 'आइज़नहावर मैट्रिक्स';

  @override
  String get commandInsertMindMap => 'माइंड मैप डालें';

  @override
  String get commandConvertListToMindMap => 'सूची को माइंड मैप में बदलें';
  @override
  String get commandMoveLineUp => 'पंक्ति ऊपर ले जाएँ';
  @override
  String get commandMoveLineDown => 'पंक्ति नीचे ले जाएँ';
  @override
  String get commandDuplicateLineUp => 'पंक्ति ऊपर दोहराएँ';
  @override
  String get commandDuplicateLineDown => 'पंक्ति नीचे दोहराएँ';
  @override
  String get commandDeleteLine => 'पंक्ति हटाएँ';
  @override
  String get commandInsertLineBelow => 'नीचे पंक्ति जोड़ें';
  @override
  String get commandInsertLineAbove => 'ऊपर पंक्ति जोड़ें';
  @override
  String get commandSelectLine => 'पंक्ति चुनें';

  @override
  String get commandFormatTable => 'तालिका को प्रारूपित करें';
  @override
  String get commandGoToMatchingBracket => 'मिलते ब्रैकेट पर जाएँ';
  @override
  String get commandToggleComment => 'टिप्पणी टॉगल करें';
  @override
  String get commandJoinLines => 'पंक्तियाँ जोड़ें';
  @override
  String get commandUpperCase => 'अपरकेस में बदलें';
  @override
  String get commandLowerCase => 'लोअरकेस में बदलें';
  @override
  String get commandTitleCase => 'टाइटल केस में बदलें';
  @override
  String get commandSortLinesAscending => 'पंक्तियों को आरोही क्रम में लगाएँ';
  @override
  String get commandSortLinesDescending => 'पंक्तियों को अवरोही क्रम में लगाएँ';
  @override
  String get toolMindMapSubtitle => 'कर्सर पर सूची को माइंड मैप से बदलता है';

  @override
  String get toolMindMapNeedsList => 'कर्सर किसी सूची में नहीं है';

  @override
  String get toolEisenhowerSubtitle =>
      'अत्यावश्यक और महत्वपूर्ण कार्यों का ग्रिड';

  @override
  String get eisenhowerUrgent => 'अत्यावश्यक';

  @override
  String get eisenhowerNotUrgent => 'अत्यावश्यक नहीं';

  @override
  String get eisenhowerImportant => 'महत्वपूर्ण';

  @override
  String get eisenhowerNotImportant => 'महत्वपूर्ण नहीं';

  @override
  String get toolNeedsEditor => 'नोट एडिटर में खुला नहीं है';

  @override
  String ocrEngineName(String version) => 'Tesseract $version';

  @override
  String get settingsSectionTextRecognition => 'पाठ पहचान';

  @override
  String get ocrIntro =>
      'स्कैन किए गए PDF और छवियों का पाठ पढ़कर उनके पास एक नोट में '
      'लिखता है। यह इसी डिवाइस पर चलता है: इंजन और हर भाषा पहली बार '
      'ज़रूरत पड़ने पर एक बार डाउनलोड होती है।';

  @override
  String get ocrEngineTitle => 'इंजन';

  @override
  String get ocrEngineSystem => 'सिस्टम लाइब्रेरी';

  @override
  String get ocrEngineBundled => 'ऐप में शामिल';

  @override
  String get ocrEngineUnavailable => 'इस डिवाइस के लिए कोई इंजन नहीं';

  @override
  String get ocrEngineDeleteTitle => 'इंजन हटाएँ?';

  @override
  String get ocrQualityTitle => 'गुणवत्ता';

  @override
  String get ocrQualityFast => 'तेज़';

  @override
  String get ocrQualityBest => 'सर्वोत्तम';

  @override
  String get ocrQualityHint =>
      'तेज़: हर भाषा 1–4 MB, किसी भी डिवाइस पर जल्दी। सर्वोत्तम: हर '
      'भाषा 10–15 MB, कठिन स्कैन पर बेहतर, दो से तीन गुना धीमी। हर '
      'गुणवत्ता की अपनी भाषाएँ होती हैं।';

  @override
  String get ocrLanguageTitle => 'डिफ़ॉल्ट भाषा';

  @override
  String get ocrAlsoTitle => 'दूसरी भाषा';

  @override
  String get ocrAlsoSubtitle => 'दो भाषाओं वाले पन्नों के लिए';

  @override
  String get ocrAlsoNone => 'कोई नहीं';

  @override
  String ocrOnDevice(String size) => 'इस डिवाइस पर · $size';

  @override
  String get ocrOtherLanguages => 'अन्य भाषाएँ';

  @override
  String ocrSearchLanguages(int count) => '$count भाषाओं में खोजें';

  @override
  String get ocrLanguageDefault => 'डिफ़ॉल्ट';

  @override
  String ocrLanguageDeleteTitle(String language) => '$language हटाएँ?';

  @override
  String ocrDeleteBody(String size) =>
      'इससे $size खाली होगा। पाठ पहचान को ज़रूरत पड़ने पर यह फिर से '
      'डाउनलोड होगी।';

  @override
  String get ocrRecognizeAction => 'पाठ पहचानें';

  @override
  String get ocrPagesTitle => 'पन्ने';

  @override
  String ocrPagesAll(int count) => 'सभी $count';

  @override
  String ocrPagesThis(int page) => 'यह पन्ना ($page)';

  @override
  String get ocrPagesFrom => 'से';

  @override
  String get ocrPagesTo => 'तक';

  @override
  String get ocrSavedAs => 'इस रूप में सहेजा जाएगा';

  @override
  String get ocrSavedAsHint =>
      'फ़ाइल के पास एक नोट, हर पन्ने का एक खंड। खोज इसे किसी भी नोट '
      'की तरह ढूँढती है।';

  @override
  String get ocrPdfHasText =>
      'इस PDF में पहले से टेक्स्ट है: शायद इसे पहचानने की ज़रूरत नहीं है।';

  @override
  String ocrNeedsDownload(String size) => 'पहले $size का डाउनलोड';

  @override
  String get ocrNeedsDownloadHint => 'सिर्फ़ एक बार: उसके बाद ऑफ़लाइन चलता है।';

  @override
  String get ocrDownloadAndRecognize => 'डाउनलोड करें और पहचानें';

  @override
  String ocrRecognizing(int page, int total) =>
      'पन्ना $page / $total पहचाना जा रहा है';

  @override
  String get ocrPreparing =>
      'पाठ पहचान के लिए ज़रूरी फ़ाइलें डाउनलोड हो रही हैं…';

  @override
  String ocrRecognized(int words) => 'पाठ पहचाना गया · $words शब्द';

  @override
  String get ocrOpenText => 'पाठ खोलें';

  @override
  String get ocrFailed => 'पाठ पहचान विफल रही';

  @override
  String get commandNeedOcrFile => 'स्क्रीन पर PDF या चित्र चाहिए';

  @override
  String get ocrTextTitle => 'पाठ';

  @override
  String get ocrScanTitle => 'स्कैन';

  @override
  String get ocrOpenAsNote => 'नोट के रूप में खोलें';

  @override
  String get ocrShowText => 'पाठ दिखाएँ';

  @override
  String get ocrHideText => 'पाठ छिपाएँ';

  @override
  String get ocrCopyText => 'कॉपी करें';
  @override
  String get ocrAreaTitle => 'पहचाना गया पाठ';
  @override
  String get ocrAreaAction => 'क्षेत्र का पाठ';
  @override
  String get ocrAreaNothing => 'कोई पाठ नहीं मिला।';

  @override
  String ocrLostPlaces(int page, int lines) =>
      'पन्ना $page: $lines पंक्तियों ने स्कैन पर अपनी जगह खो दी। '
      'वहाँ की टिप्पणियाँ पूरे पन्ने से जुड़ेंगी।';

  @override
  String ocrRecognizeAgain(int page) => 'पन्ना $page फिर से पहचानें';

  @override
  String get captureWebPage => 'वेब पेज सहेजें';

  @override
  String get capturePageField => 'पेज';

  @override
  String get captureFromClipboard => 'क्लिपबोर्ड से लिया गया।';

  @override
  String get captureInvalidUrl =>
      'वेब पता http:// या https:// से शुरू होता है।';

  @override
  String get captureRead => 'पढ़ें';

  @override
  String get captureDownloading => 'डाउनलोड हो रहा है…';

  @override
  String captureDownloaded(String size) => 'डाउनलोड हुआ · $size';

  @override
  String captureFewWords(int words) => 'केवल $words शब्द मिले';

  @override
  String get captureRunningBrowser => 'पेज ब्राउज़र में चलाया जा रहा है…';

  @override
  String get captureBrowserPrivacy =>
      'ब्राउज़र छिपकर चलता है, अपनी एक अलग प्रोफ़ाइल के साथ जो बाद में हटा '
      'दी जाती है: आपका ब्राउज़र और उसके साइन-इन नहीं छुए जाते।';

  @override
  String get captureReadInBrowser =>
      'पेज को ब्राउज़र में चलाने के बाद पढ़ा गया';

  @override
  String get captureNoArticle =>
      'कोई लेख नहीं मिला: नोट में शीर्षक, विवरण और लिंक रहेंगे।';

  @override
  String get captureTitleField => 'शीर्षक';

  @override
  String get captureFolderField => 'फ़ोल्डर';

  @override
  String get captureAddTag => 'टैग जोड़ें';

  @override
  String get capturePreview => 'पूर्वावलोकन';

  @override
  String captureWordsMinutes(int words, int minutes) =>
      '$words शब्द · $minutes मिनट';

  @override
  String captureDownloadPictures(int count, String folder) =>
      '$count चित्र $folder/ में डाउनलोड करें';

  @override
  String get captureRemoved => 'हटाया गया';

  @override
  String captureRemovedCode(int scripts, int styles) =>
      '$scripts स्क्रिप्ट और $styles स्टाइल';

  @override
  String get captureRemovedMenu => 'नेविगेशन मेनू';

  @override
  String get captureRemovedBanner => 'एक कुकी बैनर';

  @override
  String captureRemovedAround(int words) => 'पेज का बाकी हिस्सा · $words शब्द';

  @override
  String get captureSaveNote => 'नोट सहेजें';

  @override
  String get captureSaving => 'सहेजा जा रहा है…';

  @override
  String captureUnreadableNotice(String url) =>
      'Niman यह पेज नहीं पढ़ सका: यह अपना टेक्स्ट केवल साइन-इन के बाद या ऐसी '
      'स्क्रिप्ट के बाद दिखाता है जिसे चलाया नहीं जा सका। इसे पढ़ने के लिए '
      '[लिंक खोलें](<$url>)।';

  @override
  String get captureFailScheme => 'केवल http और https पेज सहेजे जा सकते हैं।';

  @override
  String get captureFailRedirects => 'पेज बहुत बार रीडायरेक्ट करता है।';

  @override
  String get captureFailTimeout => 'पेज ने समय पर जवाब नहीं दिया।';

  @override
  String get captureFailTooLarge => 'पेज 10 MB से बड़ा है।';

  @override
  String get captureFailNotHtml =>
      'यह वेब पेज नहीं है: कोई फ़ाइल, PDF या चित्र है।';

  @override
  String captureFailStatus(String code) =>
      'साइट ने त्रुटि के साथ जवाब दिया ($code)।';

  @override
  String get captureFailNetwork => 'पेज तक नहीं पहुँचा जा सका: कनेक्शन जाँचें।';

  @override
  String get captureDropHint => 'यह पेज सहेजने के लिए छोड़ें';

  @override
  String get captureDropDetail => 'इसके साथ सहेजने वाला संवाद खुलेगा।';

  @override
  String get captureSaveToNiman => 'Niman में सहेजें';

  @override
  String get captureBackgroundHint =>
      'आप ब्राउज़र पर लौट जाएँगे; नोट तैयार होने पर एक सूचना बताएगी।';

  @override
  String get captureAppendToNote => 'नोट में जोड़ें';

  @override
  String get captureAppend => 'जोड़ें';

  @override
  String captureReadingHost(String host) => '$host पढ़ा जा रहा है…';

  @override
  String captureSavedTitle(String title) => 'सहेजा गया: $title';

  @override
  String captureSavedBody(String folder, int words, int images) =>
      '$folder · $words शब्द · $images चित्र';

  @override
  String get captureSavedUnreadable => 'लेख के बिना सहेजा गया';

  @override
  String captureUnreadableBody(String host) =>
      '$host पढ़ा नहीं जा सका: शीर्षक, विवरण और लिंक रखे गए';

  @override
  String captureQuoteAdded(String note) => 'उद्धरण $note में जोड़ा गया';

  @override
  String captureQuoteFrom(String title) => '«$title» से';

  @override
  String captureFailedTitle(String host) => '$host सहेजा नहीं जा सका';

  @override
  String get captureShowFolder => 'फ़ोल्डर दिखाएँ';

  @override
  String get captureOpen => 'खोलें';

  @override
  String get captureQuote => 'उद्धरण';

  @override
  String captureNewNoteIn(String folder) => '$folder में नया नोट';

  @override
  String captureDownloadPicturesTo(String folder) =>
      'चित्र $folder/ में डाउनलोड करें';

  @override
  String get highlightAction => 'हाइलाइट करें';

  @override
  String get highlightMark => 'हाइलाइट';
  @override
  String get gatherHighlightsAction => 'हाइलाइट एकत्र करें';
  @override
  String get gatherHighlightsEmpty =>
      'अभी तक कुछ भी हाइलाइट या टिप्पणी नहीं किया गया है।';
  @override
  String get gatherHighlightsKeep => 'टिप्पणी नोट में रखें';
  @override
  String get gatherHighlightsKept => 'टिप्पणी नोट में रख दिया गया।';
  @override
  String get gatherHighlightsHeading => 'हाइलाइट';

  @override
  String get highlightRemove => 'हाइलाइट हटाएँ';

  @override
  String get highlightFailed => 'हाइलाइट सहेजा नहीं जा सका';

  @override
  String get highlightYellow => 'पीला';

  @override
  String get highlightGreen => 'हरा';

  @override
  String get highlightBlue => 'नीला';

  @override
  String get highlightPink => 'गुलाबी';

  @override
  String get selectionListen => 'सुनें';

  @override
  String get highlightInYellow => 'पीले रंग से हाइलाइट करें';

  @override
  String get highlightInGreen => 'हरे रंग से हाइलाइट करें';

  @override
  String get highlightInBlue => 'नीले रंग से हाइलाइट करें';

  @override
  String get highlightInPink => 'गुलाबी रंग से हाइलाइट करें';

  @override
  String get otherApps => 'अन्य ऐप';

  @override
  String otherAppsCount(int count) => 'अनुवादक, सहायक, खोज: $count ऐप';

  @override
  String get otherAppsPinned => 'पिन किए गए';

  @override
  String get otherAppsAll => 'सभी';

  @override
  String get otherAppsPinHint =>
      'पिन ऐप को पहली शीट पर, “अन्य ऐप” के ऊपर रखता है।';

  @override
  String otherAppsFailed(String app) => '$app यह टेक्स्ट नहीं ले सका';

  @override
  String get otherAppsBack => '“और” पर वापस';

  @override
  String get highlightCopy => 'कॉपी करें';

  @override
  String get pasteAsMarkdown => 'Markdown के रूप में चिपकाएँ';

  @override
  String get pastedAsTable => 'तालिका के रूप में चिपकाया गया';

  @override
  String get pastedAsLink => 'लिंक के रूप में चिपकाया गया';

  @override
  String get pasteAsText => 'पाठ के रूप में चिपकाएँ';

  @override
  String attachFailed(String name) => '$name संलग्न नहीं किया जा सका';

  @override
  String get pastedAsMarkdown => 'Markdown के रूप में चिपकाया गया';

  @override
  String pastedAsMarkdownWithLink(String host) =>
      'Markdown के रूप में चिपकाया गया · $host के लिंक के साथ';

  @override
  String get settingsAreaNavigation => 'नेविगेशन';

  @override
  String get navigationIntro =>
      'किसी जगह को जहाँ चाहें वहाँ खींचें; छिपी हुई जगह कमांड पैलेट में बनी '
      'रहती है। कंप्यूटर पर बाईं ओर का कॉलम छिपी हुई जगहों को छोड़कर सभी को '
      'इसी क्रम में दिखाता है।';

  @override
  String get navigationScopeLibrary => 'यह लाइब्रेरी';

  @override
  String get navigationScopeDevice => 'केवल इस डिवाइस पर';

  @override
  String get tabMore => 'और';
  @override
  String get navigationPhoneBar => 'फ़ोन बार';
  @override
  String get navigationSectionBar => 'बार में';
  @override
  String get navigationSectionMore => '‘और’ में';
  @override
  String get navigationSectionHidden => 'छिपी हुई';
  @override
  String get navigationNothingHidden => 'कुछ भी छिपा नहीं है';
  @override
  String get navigationMoveToBar => 'बार में ले जाएँ';
  @override
  String get navigationMoveUnderMore => '‘और’ में ले जाएँ';
  @override
  String get navigationBarFull => 'बार में चार जगहें आती हैं: पहले एक हटाएँ';
  @override
  String get navigationLastInBar => 'एक जगह हमेशा बार में रहती है';
  @override
  String navigationNotInBar(String place) => '$place बार में नहीं रह सकता';
  @override
  String backToPlace(String place) => '$place पर वापस';
  @override
  String get morePlaces => 'जगहें';
  @override
  String get moreImportConvert => 'आयात और रूपांतरण';
  @override
  String moreSyncConflicts(int count) =>
      count == 1 ? '1 टकराव' : '$count टकराव';
  @override
  String get navigationAlwaysShown => 'हमेशा दिखाया गया';
  @override
  String get featuresTitle => 'सुविधाएँ';
  @override
  String get featureOffInFeatures => 'सुविधाओं में बंद';
  @override
  String get featureOffInLibrary => 'इस लाइब्रेरी में बंद';
  @override
  String featureOffInLibraryNamed(String feature) =>
      '$feature इस लाइब्रेरी में बंद है';
  @override
  String get featureNameSearch => 'खोज';
  @override
  String get featureNameQuickNote => 'क्विक नोट';
  @override
  String get featureNameTemplates => 'टेम्पलेट';
  @override
  String get featureNameCapture => 'वेब कैप्चर';
  @override
  String get featureNameTodo => 'कार्य और रिमाइंडर';
  @override
  String get featureNameJournal => 'डायरी';
  @override
  String get featureNameCalendar => 'कैलेंडर';
  @override
  String get featureNameLists => 'सूचियाँ';
  @override
  String get featureNameShopping => 'खरीदारी सूचियाँ';
  @override
  String get featureNameAudio => 'वॉइस नोट';
  @override
  String get featureNameTranscription => 'ट्रांसक्रिप्शन';
  @override
  String get featureNameSlides => 'प्रस्तुतियाँ';
  @override
  String get featureNameFlashcards => 'फ़्लैशकार्ड और अध्ययन';
  @override
  String get featureNameReaders => 'PDF, EPUB और कॉमिक रीडर';
  @override
  String get featureNameAnnotations => 'एनोटेशन';
  @override
  String get featureNameOcr => 'पाठ पहचान';
  @override
  String get featureNameHome => 'होम';
  @override
  String get featureNameWidgets => 'होम स्क्रीन विजेट';
  @override
  String get featuresDescription =>
      'यह लाइब्रेरी क्या इस्तेमाल करती है। कुछ बंद करने से आपकी फ़ाइलों से '
      'कुछ नहीं मिटता।';
  @override
  String get featuresPresetLabel => 'प्रीसेट';
  @override
  String get featurePresetEverything => 'सब कुछ';
  @override
  String get featurePresetWriting => 'लेखन';
  @override
  String get featurePresetNotesOnly => 'सिर्फ़ नोट';
  @override
  String get featurePresetTasks => 'कार्य और डायरी';
  @override
  String get featurePresetCustom => 'कस्टम';
  @override
  String get featurePresetEverythingHint => 'पूरा ऐप';
  @override
  String get featurePresetWritingHint => 'नोट, खोज, टेम्पलेट, रीडर';
  @override
  String get featurePresetNotesOnlyHint => 'नोट, खोज, लिंक';
  @override
  String get featurePresetTasksHint => 'कार्य, डायरी, कैलेंडर, होम';
  @override
  String get featuresSectionFinding => 'खोजना और लिखना';
  @override
  String get featuresSectionPlanning => 'योजना';
  @override
  String get featuresSectionKinds => 'नोट के प्रकार';
  @override
  String get featuresSectionReading => 'पढ़ना';
  @override
  String get featuresSectionAround => 'ऐप के आसपास';
  @override
  String featureNeeds(String feature) => 'इसके लिए ज़रूरी: $feature';
  @override
  String get featureAboutSearch => 'आपके सभी नोट में शब्द ढूँढता है';
  @override
  String get featureAboutQuickNote => 'एक नोट जो हमेशा हाथ में रहे';
  @override
  String get featureAboutTemplates => 'नए नोट जो पहले से भरे हुए शुरू होते हैं';
  @override
  String get featureAboutCapture =>
      'वेब पेज और उद्धरण नोट के रूप में सहेजता है';
  @override
  String get featureAboutTodo => 'todo.txt में करने के काम, रिमाइंडर के साथ';
  @override
  String get featureAboutJournal => 'हर दिन एक नोट';
  @override
  String get featureAboutCalendar => 'calendar.txt में इवेंट, रिमाइंडर के साथ';
  @override
  String get featureAboutLists => 'ऐसे नोट जिनकी चीज़ों पर टिक लगा सकें';
  @override
  String get featureAboutShopping => 'क्या खरीदना है, और कितना';
  @override
  String get featureAboutAudio => 'नोट के अंदर रखी आवाज़ की रिकॉर्डिंग';
  @override
  String get featureAboutTranscription =>
      'आवाज़ की रिकॉर्डिंग को टेक्स्ट में बदलता है';
  @override
  String get featureAboutSlides => 'प्रस्तुति के रूप में दिखाए गए नोट';
  @override
  String get featureAboutFlashcards => 'याद करने के लिए सवाल-जवाब वाले कार्ड';
  @override
  String get featureAboutKanban =>
      'काम आगे बढ़ने के साथ एक कॉलम से दूसरे में जाने वाले कार्ड';
  @override
  String get featureAboutReaders =>
      'PDF, किताबें और कॉमिक Niman में ही खोलता है';
  @override
  String get featureAboutAnnotations =>
      'आप जो पढ़ते हैं उस पर हाइलाइट और टिप्पणियाँ';
  @override
  String get featureAboutCatalogs =>
      'ऑनलाइन कैटलॉग से किताबें ढूँढता और डाउनलोड करता है';
  @override
  String get featureAboutOcr => 'तस्वीरों और स्कैन में लिखा टेक्स्ट पढ़ता है';
  @override
  String get featureAboutHome => 'आपकी चुनी टाइलों वाला शुरुआती पेज';
  @override
  String get featureAboutWidgets => 'फ़ोन की होम स्क्रीन पर आपके कार्य और नोट';
  @override
  String get featureOffSearch => 'बंद: कोई खोज स्क्रीन या कमांड नहीं';
  @override
  String get featureOffQuickNote =>
      'बंद: साझा किया गया पाठ इसके बजाय आयात करें में जाता है';
  @override
  String get featureOffTemplates =>
      'बंद: नए नोट और डायरी प्रविष्टियाँ अपनी डिफ़ॉल्ट शुरुआत के साथ शुरू होती '
      'हैं';
  @override
  String get featureOffCapture =>
      'बंद: पेज कैप्चर नहीं; लिंक साधारण लिंक ही रहते हैं';
  @override
  String get featureOffTodo =>
      'बंद: todo.txt साधारण फ़ाइल ही रहती है; कोई रिमाइंडर नहीं';
  @override
  String get featureOffJournal => 'बंद: प्रविष्टियाँ साधारण नोट ही रहती हैं';
  @override
  String get featureOffCalendar =>
      'बंद: calendar.txt साधारण फ़ाइल ही रहती है; इवेंट के रिमाइंडर नहीं';
  @override
  String get featureOffKind => 'बंद: ये साधारण नोट की तरह खुलते हैं';
  @override
  String get featureOffTranscription =>
      'बंद: ट्रांसक्राइब करने की कार्रवाई नहीं; ऑडियो नोट फिर भी रिकॉर्ड और '
      'चलाए जा सकते हैं';
  @override
  String get featureOffReaders => 'बंद: वे सिस्टम ऐप में खुलते हैं';
  @override
  String get featureOffAnnotations =>
      'बंद: कोई हाइलाइट या निशान नहीं; बने हुए नोट बने रहते हैं';
  @override
  String get featureOffOcr =>
      'बंद: कोई स्कैन नहीं; पढ़ा जा चुका पाठ बना रहता है';
  @override
  String get featureOffHome => 'बंद: कोई होम स्क्रीन या टाइल नहीं';
  @override
  String get featureOffWidgets => 'बंद: विजेट दिखाते हैं कि यह बंद है';
  @override
  String get featuresIntroTitle =>
      'चुनें कि यह लाइब्रेरी क्या इस्तेमाल करती है';
  @override
  String get featuresIntroBody =>
      'Niman अब आपको चुनने देता है कि यह लाइब्रेरी क्या इस्तेमाल करे। सब कुछ '
      'चालू है; जिसकी ज़रूरत न हो उसे बंद कर दें। इसे बाद में सेटिंग → '
      'सुविधाएँ में बदला जा सकता है।';
  @override
  String get featuresIntroDone => 'हो गया';
  @override
  String get featuresCreatedTitle => 'यह लाइब्रेरी किसलिए है?';
  @override
  String get featuresCreatedBody =>
      'एक शुरुआत चुनें। यह सिर्फ़ नीचे के स्विच सेट करती है; आप किसी को भी '
      'बदल सकते हैं, अभी या बाद में सेटिंग → सुविधाएँ में।';
  @override
  String get featuresShowIntroTitle => 'यह परिचय फिर से दिखाएँ';
  @override
  String get featuresShowIntroBody =>
      'वह कार्ड जो इस स्क्रीन को समझाता है। यह कोई स्विच नहीं बदलता।';
  @override
  String get featuresShowIntroAction => 'दिखाएँ';
  @override
  String featuresRemindersCancelled(int count) =>
      count == 1 ? '1 रिमाइंडर रद्द किया गया' : '$count रिमाइंडर रद्द किए गए';
  @override
  String get navigationStart => 'इस पर खुलता है';
  @override
  String navigationStartHidden(String hidden, String start) =>
      '$hidden छिपा है: ऐप $start पर खुलता है।';

  @override
  String get newSlidesTitle => 'नई प्रस्तुति';

  @override
  String get newSlidesDefault => 'मेरी प्रस्तुति';

  @override
  String get showSlidesTooltip => 'स्लाइड दिखाएँ';

  @override
  String get slidesPresent => 'प्रस्तुत करें';

  @override
  String get slidesPresenterView => 'प्रस्तुतकर्ता दृश्य';

  @override
  String get slidesMarkdownPreview => 'Markdown पूर्वावलोकन';

  @override
  String get slidesExportPdf => 'स्लाइड PDF के रूप में निर्यात करें';

  @override
  String get slidesSpeakerNotes => 'वक्ता के नोट्स';

  @override
  String get slidesOverview => 'सिंहावलोकन';

  @override
  String get slidesNotes => 'नोट्स';

  @override
  String get slidesExit => 'बाहर निकलें';

  @override
  String get slidesPrevious => 'पिछली';

  @override
  String get slidesNext => 'अगली';

  @override
  String get slidesNow => 'अभी';

  @override
  String get slidesElapsed => 'बीता समय';

  @override
  String get slidesSlideOnly => 'केवल स्लाइड';

  @override
  String get slidesPause => 'रोकें';

  @override
  String get slidesRestart => 'फिर से शुरू करें';

  @override
  String get slidesSwipeToExit => 'बाहर निकलने के लिए नीचे स्वाइप करें';

  @override
  String get slidesMarkdown => 'Markdown';

  @override
  String get commandNeedSlidesNote => 'खुली प्रस्तुति चाहिए';

  @override
  String get slidesTemplateSecond => 'दूसरी स्लाइड';

  @override
  String get slidesTemplatePoint => 'एक बिंदु';

  @override
  String get slidesTemplateNote => 'यहाँ क्या कहना है — केवल आप देखते हैं।';

  @override
  String get tabHome => 'होम';

  @override
  String get homeTileActions => 'क्रियाएँ';

  @override
  String get homeTileJournalToday => 'आज की डायरी';

  @override
  String get homeTileTasksDue => 'देय कार्य';

  @override
  String get homeTileRecent => 'हाल में बदले गए';
  @override
  String get homeTileContinueReading => 'पढ़ना जारी रखें';

  @override
  String get homeTilePinned => 'पिन किए गए';

  @override
  String get homeTileJournalCalendar => 'डायरी कैलेंडर';

  @override
  String get homeTileTopTags => 'शीर्ष टैग';

  @override
  String get homeTileRandomNote => 'यादृच्छिक नोट';

  @override
  String get homeTileSearch => 'सहेजी गई खोज';

  @override
  String get homeJournalEmpty => 'आज अभी तक कुछ नहीं लिखा गया।';

  @override
  String get homeJournalWrite => 'आज की प्रविष्टि लिखें';

  @override
  String get homeTasksEmpty => 'कोई खुला कार्य नहीं।';
  @override
  String get homeTileEventsToday => 'आज के ईवेंट';
  @override
  String get homeEventsEmpty => 'आज कोई ईवेंट नहीं';

  @override
  String get homeNotesEmpty => 'अभी कोई नोट नहीं।';
  @override
  String get homeReadingEmpty =>
      'अभी तक कोई किताब, कॉमिक या PDF शुरू नहीं की गई।';

  @override
  String get homePinnedEmpty => 'कोई नोट पिन करें और वह यहाँ दिखेगा।';

  @override
  String get homeTagsEmpty => 'अभी कोई टैग नहीं।';

  @override
  String get homeSearchEmpty => 'कुछ भी मेल नहीं खाता।';

  @override
  String get homeSearchNoQuery => 'अभी कोई खोज नहीं।';

  @override
  String get homeRandomAnother => 'दूसरा';

  @override
  String get homeEdit => 'होम संपादित करें';

  @override
  String get homeEditDone => 'हो गया';

  @override
  String get homeReset => 'रीसेट करें';

  @override
  String get homeResetTitle => 'होम रीसेट करें?';

  @override
  String get homeResetBody => 'सभी टाइल डिफ़ॉल्ट होम पर लौट जाती हैं।';

  @override
  String get homeUseLibraryTitle => 'लाइब्रेरी का होम इस्तेमाल करें?';

  @override
  String get homeUseLibraryBody =>
      'इस डिवाइस का अपना होम हटा दिया जाएगा, और यहाँ फिर से लाइब्रेरी का होम '
      'दिखेगा।';

  @override
  String get homeUseLibraryConfirm => 'हटाएँ';

  @override
  String get homeAddTiles => 'टाइल जोड़ें';

  @override
  String get homeHiddenTiles => 'छिपी हुई';

  @override
  String get homeTileOnHome => 'होम पर';

  @override
  String get homeTileHide => 'छिपाएँ';

  @override
  String get homeTileShow => 'दिखाएँ';

  @override
  String get homeTileMove => 'खिसकाएँ और आकार बदलें';

  @override
  String get homeMoveLeft => 'बाएँ खिसकाएँ';

  @override
  String get homeMoveRight => 'दाएँ खिसकाएँ';

  @override
  String get homeMoveUp => 'ऊपर खिसकाएँ';

  @override
  String get homeMoveDown => 'नीचे खिसकाएँ';

  @override
  String get homeWider => 'चौड़ा';

  @override
  String get homeNarrower => 'संकरा';

  @override
  String get homeTaller => 'लंबा';

  @override
  String get homeShorter => 'छोटा';

  @override
  String get homeTileSettings => 'टाइल सेटिंग्स';

  @override
  String get homeSearchName => 'नाम';

  @override
  String get homeSearchQuery => 'खोज';

  @override
  String get homeSearchQueryHint => 'शब्द, या कुंजी = मान';

  @override
  String get homeGridHint =>
      'टाइल को खिसकाने के लिए खींचें, और आकार बदलने के लिए उसका कोना खींचें।';

  @override
  String get homeColumnHint =>
      'टाइल को खिसकाने के लिए उसे दबाकर रखें, फिर खींचें। आकार बदलने के '
      'लिए उसका कोना खींचें।';

  @override
  String get homeActionAdd => 'क्रिया जोड़ें';

  @override
  String get homeActionAsk => 'पूछें';

  @override
  String get homeActionAskHint => 'बटन दबाने पर पूछा जाता है';

  @override
  String get homeActionCaptureFolder => 'कैप्चर फ़ोल्डर';

  @override
  String get homeActionDefaultFolder => 'जहाँ नए नोट्स बनते हैं';

  @override
  String get homeActionContext => 'संदर्भ';

  @override
  String get homeActionEdit => 'क्रिया संपादित करें';

  @override
  String get homeActionFieldAdd => 'फ़ील्ड जोड़ें';

  @override
  String get homeActionFieldKey => 'फ्रंटमैटर कुंजी';

  @override
  String get homeActionFields => 'फ़ील्ड';

  @override
  String get homeActionFixed => 'स्थिर';

  @override
  String get homeActionFixedHint => 'पाठ, या {{date}}';

  @override
  String get homeActionFolder => 'फ़ोल्डर';

  @override
  String get homeActionIcon => 'आइकन';

  @override
  String get homeActionKind => 'करता है';

  @override
  String get homeActionKindOpenNote => 'नोट खोलें';

  @override
  String get homeActionLabel => 'लेबल';

  @override
  String get homeActionNoNote => 'कोई नोट नहीं चुना';

  @override
  String get homeActionNote => 'नोट';

  @override
  String get homeActionNoTemplate => 'कोई नहीं: खाली नोट';

  @override
  String get homeActionNoteName => 'नाम';

  @override
  String get homeActionOpenAfter => 'बनाने के बाद खोलें';

  @override
  String get homeActionProject => 'प्रोजेक्ट';

  @override
  String get homeActionTemplate => 'टेम्पलेट';

  @override
  String homeActionMissing(String path) => '$path अब लाइब्रेरी में नहीं है';

  @override
  String get flashcardsName => 'फ़्लैशकार्ड';
  @override
  String get newFlashcardsTitle => 'नए फ़्लैशकार्ड';
  @override
  String get newFlashcardsDefault => 'मेरे फ़्लैशकार्ड';
  @override
  String get showFlashcardsTooltip => 'फ़्लैशकार्ड दिखाएँ';
  @override
  String get flashcardsNoCategory => 'कोई श्रेणी नहीं';
  @override
  String flashcardsDueCount(int count) => '$count दोहराने हैं';
  @override
  String flashcardsNewCount(int count) => '$count नए';
  @override
  String flashcardsCardCount(int count) =>
      count == 1 ? '1 कार्ड' : '$count कार्ड';
  @override
  String flashcardsStudyCount(int count) => '$count पढ़ें';
  @override
  String flashcardsStudyCards(int count) =>
      count == 1 ? '1 कार्ड पढ़ें' : '$count कार्ड पढ़ें';
  @override
  String get flashcardsStudyDeck => 'यह डेक पढ़ें';
  @override
  String get flashcardsAddCard => 'कार्ड जोड़ें';
  @override
  String get flashcardsQuestion => 'प्रश्न';
  @override
  String get flashcardsAnswer => 'उत्तर';
  @override
  String get flashcardsNextColumn => 'अगला';
  @override
  String get flashcardsDue => 'देय';
  @override
  String get flashcardsNew => 'नया';
  @override
  String flashcardsInDays(int count) =>
      count == 1 ? '1 दिन में' : '$count दिन में';
  @override
  String flashcardsInMonths(int count) =>
      count == 1 ? '1 महीने में' : '$count महीने में';
  @override
  String flashcardsInYears(int count) =>
      count == 1 ? '1 साल में' : '$count साल में';
  @override
  String get flashcardsRepeated => 'दोहराया हुआ';
  @override
  String get flashcardsRepeatedTip => 'यह प्रश्न डेक में एक से अधिक बार आता है';
  @override
  String get flashcardsEmpty => 'अभी कोई कार्ड नहीं';
  @override
  String get flashcardsEditCard => 'कार्ड संपादित करें';
  @override
  String get highlightCardsAction => 'कार्ड बनाएँ';
  @override
  String get highlightCardsCommand => 'इस पुस्तक की हाइलाइट से कार्ड बनाएँ…';
  @override
  String get highlightCardsTitle => 'हाइलाइट से कार्ड';
  @override
  String get highlightCardsCategory => 'डेक की श्रेणी';
  @override
  String get highlightCardsExisting => 'मौजूदा डेक…';
  @override
  String highlightCardsDone(int made, int already, String deck) =>
      'बनाए गए कार्ड: $made · पहले से मौजूद: $already · $deck';
  @override
  String get highlightCardsNotDeck => 'वह नोट कार्ड का डेक नहीं है';
  @override
  String get highlightCardsNone => 'कार्ड बनाने के लिए कोई हाइलाइट नहीं';
  @override
  String get flashcardsSuspend => 'कार्ड स्थगित करें';
  @override
  String get flashcardsResume => 'कार्ड फिर शुरू करें';
  @override
  String get flashcardsBury => 'कल तक के लिए टालें';
  @override
  String get flashcardsSuspended => 'स्थगित';
  @override
  String get flashcardsBuried => 'टाली गई';
  @override
  String get flashcardsLeech => 'कठिन';
  @override
  String get flashcardsSentence => 'वाक्य';
  @override
  String get flashcardsEditNote =>
      'जब तक प्रश्न वही रहता है, दोहराव की प्रगति बनी रहती है। Niman '
      'नोट में यह कार्ड फिर से लिखता है।';
  @override
  String flashcardsKindRows(int count) =>
      count == 1 ? 'तालिका की 1 पंक्ति' : 'तालिका की $count पंक्तियाँ';
  @override
  String flashcardsKindLines(int count) =>
      count == 1 ? '1 :: पंक्ति' : '$count :: पंक्तियाँ';
  @override
  String flashcardsKindClozes(int count) =>
      count == 1 ? '1 रिक्त स्थान' : '$count रिक्त स्थान';
  @override
  String get flashcardsEditMarkdown => 'Markdown के रूप में संपादित करें';
  @override
  String get flashcardsColumnsTitle => 'प्रश्न और उत्तर के स्तंभ';
  @override
  String get flashcardsQuestionColumn => 'प्रश्न का स्तंभ';
  @override
  String get flashcardsAnswerColumn => 'उत्तर का स्तंभ';
  @override
  String get flashcardsColumnsNone =>
      'इस नोट की किसी भी तालिका में दो से अधिक स्तंभ नहीं हैं।';
  @override
  String get flashcardsResetAction => 'इस डेक का दोहराव रीसेट करें';
  @override
  String get flashcardsResetTitle => 'दोहराव रीसेट करें?';
  @override
  String get flashcardsResetBody =>
      'डेक का हर कार्ड फिर से नया हो जाएगा। नोट नहीं बदलेगा।';
  @override
  String get flashcardsResetConfirm => 'रीसेट करें';
  @override
  String get commandNeedFlashcardNote => 'एक खुला फ़्लैशकार्ड नोट चाहिए';

  @override
  String get flashcardsCardsLabel => 'कार्ड';
  @override
  String get flashcardsShowAnswer => 'उत्तर दिखाएँ';
  @override
  String get flashcardsGradeAgain => 'फिर से';
  @override
  String get flashcardsGradeHard => 'कठिन';
  @override
  String get flashcardsGradeGood => 'अच्छा';
  @override
  String get flashcardsGradeEasy => 'आसान';
  @override
  String get flashcardsToday => 'आज';
  @override
  String get flashcardsTomorrow => 'कल';
  @override
  String flashcardsReviewTitle(String deck) => 'अध्ययन · $deck';
  @override
  String flashcardsAgainCount(int count) => 'फिर से: $count';
  @override
  String get flashcardsDoneToday => 'आज के लिए पूरा';
  @override
  String flashcardsReviewedCount(int count) => 'दोहराए गए: $count';
  @override
  String flashcardsMinutes(int count) => '$count मिनट';
  @override
  String flashcardsNextOn(String when) => 'अगले: $when';
  @override
  String get flashcardsNothingScheduled => 'कोई कार्ड निर्धारित नहीं';
  @override
  String get flashcardsNextDeck => 'अगला डेक';
  @override
  String get flashcardsBackToDeck => 'डेक पर वापस';
  @override
  String get flashcardsEndReview => 'दोहराव समाप्त करें';
  @override
  String get tabStudy => 'अध्ययन';
  @override
  String get studyEmpty => 'अभी कोई डेक नहीं';
  @override
  String get studyEmptyHint => 'type: flashcard वाला नोट कार्डों का एक डेक है।';
  @override
  String get studyStatsTitle => 'आँकड़े';
  @override
  String get studyStatsForecast => 'अगले 14 दिनों में दोहराने के लिए';
  @override
  String get studyStatsReviewed =>
      'पिछले 14 दिनों में आख़िरी बार दोहराए गए कार्ड';
  @override
  String studyStatsRetention(int percent) => 'याद: $percent%';
  @override
  String studyStatsStreak(int days) => 'दिनों में लगातार क्रम: $days';
  @override
  String get studyStatsToday => 'आज';
  @override
  String get statisticsWeek => 'सप्ताह';
  @override
  String get statisticsMonth => 'महीना';
  @override
  String get statisticsYear => 'साल';
  @override
  String get statisticsTasks => 'पूरे किए कार्य';
  @override
  String get statisticsJournal => 'डायरी के दिन';
  @override
  String get statisticsBooks => 'पूरी की गई किताबें';
  @override
  String get statisticsReading => 'पढ़ने का समय';
  @override
  String get statisticsStudy => 'अध्ययन का समय';
  @override
  String get statisticsCards => 'दोहराए गए कार्ड';
  @override
  String get statisticsWords => 'लिखे गए शब्द';
  @override
  String get statisticsNotes => 'बनाए गए नोट';
  @override
  String statisticsSince(String date) => '$date से';
  @override
  String statisticsHours(int hours) => '$hours घंटे';
  @override
  String get statisticsFromFiles =>
      'कार्य, डायरी के दिन और पूरी की गई किताबें आपकी फ़ाइलों से गिनी '
      'जाती हैं, जितनी पीछे तक वे जाती हैं।';
  @override
  String get statisticsFromRecord =>
      'बाकी संख्याएँ उस दिन से गिनी जाती हैं जब रिकॉर्डिंग चालू की गई।';
  @override
  String get statisticsNothing => 'इस दिन कुछ नहीं';
  @override
  String statisticsActiveDays(int days) => 'सक्रिय दिन: $days';
  @override
  String get statisticsLess => 'कम';
  @override
  String get statisticsMore => 'ज़्यादा';
  @override
  String get statisticsRecorded => 'क्या रिकॉर्ड होता है';
  @override
  String get statisticsAskTitle =>
      'इस लाइब्रेरी में आपकी गतिविधि रिकॉर्ड करें?';
  @override
  String get statisticsAskBody =>
      'Niman कार्य, डायरी के दिन और पूरी की गई किताबें पहले से ही आपकी '
      'फ़ाइलों से गिनता है। इन्हें वह केवल अब से गिन सकता है:';
  @override
  String get statisticsReadingHint =>
      'प्रतिदिन मिनट, किताबों, PDF और कॉमिक्स में';
  @override
  String get statisticsStudyHint => 'प्रतिदिन मिनट और कार्ड';
  @override
  String get statisticsWordsHint =>
      'प्रतिदिन लिखे गए शब्द और बनाए गए नोट, सभी नोट मिलाकर';
  @override
  String get statisticsAskPrivacy =>
      'केवल दैनिक योग रखे जाते हैं, लाइब्रेरी के अपने फ़ोल्डर में: कोई '
      'शीर्षक नहीं, कोई टेक्स्ट नहीं। वे लाइब्रेरी के साथ सिंक होते '
      'हैं। साझा लाइब्रेरी में वे सबके मिलाकर होते हैं, बिना नामों के।';
  @override
  String get statisticsRecord => 'रिकॉर्ड करें';
  @override
  String get statisticsPrevious => 'पिछली अवधि';
  @override
  String get statisticsNext => 'अगली अवधि';
  @override
  String get homeTileActivity => 'गतिविधि';
  @override
  String get statisticsThisWeek => 'इस सप्ताह';
  @override
  String get studyStatsRecorded => 'पिछले 14 दिनों में दोहराए गए कार्ड';
  @override
  String get statisticsGoals => 'लक्ष्य';
  @override
  String get statisticsGoalsHint =>
      'आँकड़े पृष्ठ और गतिविधि टाइल पर दिखते हैं। कोई सूचना नहीं';
  @override
  String get statisticsGoalBooks => 'साल में किताबें';
  @override
  String get statisticsGoalMinutes => 'प्रतिदिन पढ़ने के मिनट';
  @override
  String statisticsBooksIn(String year) => '$year में किताबें';
  @override
  String get statisticsReadToday => 'आज पढ़ा';
  @override
  String statisticsOf(String done, String goal) => '$goal में से $done';
  @override
  String get statisticsGoalNeedsReading =>
      'इसके लिए पढ़ने का समय दर्ज होना ज़रूरी है';
  @override
  String get featureAboutStatistics =>
      'पूरे किए कार्य, डायरी के दिन, पूरी की गई किताबें, और वह समय और '
      'शब्द जिन्हें आप गिनने दें';
  @override
  String get featureOffStatistics =>
      'बंद: कोई पेज नहीं, और कुछ रिकॉर्ड नहीं होता। जो रिकॉर्ड हुआ वह '
      'बना रहता है';
  @override
  String get settingsWordsStatistics =>
      'गतिविधि, ट्रैकिंग, पढ़ने का समय, शब्द, गोपनीयता';
  @override
  String get settingsNewCardsPerDay => 'प्रतिदिन नए कार्ड';
  @override
  String get settingsNewCardsPerDayHint =>
      'प्रति डेक। 0 कोई नया कार्ड नहीं दिखाता।';
  @override
  String get settingsSuspendLeeches => 'कठिन कार्ड स्थगित करें';
  @override
  String settingsSuspendLeechesHint(int lapses) =>
      'जो कार्ड आप $lapses बार भूल चुके हैं, वह फिर नहीं आता।';
  @override
  String get settingsStudyStartOver => 'फिर से शुरू करें';
  @override
  String get settingsResetAllReviews => 'सभी दोहराव रीसेट करें';
  @override
  String get resetAllReviewsTitle => 'सभी दोहराव रीसेट करें?';
  @override
  String get resetAllReviewsBody =>
      'हर डेक का हर कार्ड फिर से नया हो जाएगा। कोई नोट नहीं बदलता।';
  @override
  String get makeFlashcardsTitle => 'फ़्लैशकार्ड बनाएँ';
  @override
  String get makeFlashcardsDeck => 'डेक';
  @override
  String get makeFlashcardsDeckHint =>
      'श्रेणियाँ / से अलग करें। खाली: कोई श्रेणी नहीं।';
  @override
  String get makeFlashcardsWrites => 'frontmatter में लिखा जाता है';
  @override
  String makeFlashcardsAction(int count) => 'कार्ड बनाएँ: $count';
  @override
  String get makeFlashcardsNone =>
      'इस नोट में कार्ड बनाने के लिए कोई तालिका, :: पंक्ति या हाइलाइट नहीं है।';
  @override
  String get commandNeedPlainNote => 'बिना प्रकार का एक खुला नोट चाहिए';
  @override
  String get commandNeedEditorOpen => 'संपादक में खुला नोट आवश्यक है';
  @override
  String get studyNothingToday => 'आज पढ़ने के लिए कुछ नहीं';
  @override
  String get featureNameKanban => 'कानबन बोर्ड';
  @override
  String get newKanbanHere => 'यहाँ नया कानबन बोर्ड';
  @override
  String get newKanbanTitle => 'नया कानबन बोर्ड';
  @override
  String get newKanbanDefault => 'मेरा बोर्ड';
  @override
  String get featureNameWhiteboards => 'व्हाइटबोर्ड';
  @override
  String get featureAboutWhiteboards => 'कार्ड और तीरों की मुक्त सतह';
  @override
  String get featureNameProjects => 'प्रोजेक्ट';
  @override
  String get featureAboutProjects =>
      'उपन्यास और दूसरे काम, अपनी तरह के नोट्स के साथ';
  @override
  String get novelType => 'उपन्यास';
  @override
  String get novelManuscript => 'पांडुलिपि';
  @override
  String get novelScenes => 'दृश्य सूची';
  @override
  String get novelCharacters => 'पात्र सूची';
  @override
  String get novelWorld => 'दुनिया';
  @override
  String get novelScene => 'दृश्य';
  @override
  String get novelCharacter => 'पात्र';
  @override
  String get novelPlace => 'स्थान';
  @override
  String get novelEvent => 'घटना';
  @override
  String get newProjectTitle => 'नया प्रोजेक्ट';
  @override
  String get projectMakeFolder => 'इस फ़ोल्डर को प्रोजेक्ट बनाएँ';
  @override
  String get projectFolderTaken => 'यहाँ इस नाम से पहले से कुछ है';
  @override
  String get projectTypeEmpty => 'खाली';
  @override
  String get projectTypeEmptyAbout => 'एक प्रोजेक्ट नोट और कुछ नहीं';
  @override
  String get projectTypeNovelAbout =>
      'दृश्य, पात्र, स्थान, घटनाएँ और एक पांडुलिपि';
  @override
  String get courseType => 'पाठ्यक्रम';
  @override
  String get projectTypeCourseAbout => 'पाठ, असाइनमेंट, विषय और सामग्री';
  @override
  String get researchType => 'शोध';
  @override
  String get projectTypeResearchAbout => 'प्रश्न, स्रोत, प्रयोग और मसौदे';
  @override
  String get thesisType => 'शोध-प्रबंध';
  @override
  String get projectTypeThesisAbout => 'प्रश्न, स्रोत, प्रयोग और एक पांडुलिपि';
  @override
  String get softwareType => 'सॉफ़्टवेयर';
  @override
  String get projectTypeSoftwareAbout => 'निर्णय, संस्करण, काम और समस्याएँ';
  @override
  String get softwareBody => 'प्रोग्राम क्या करता है, और किसके लिए।';
  @override
  String get softwareDecision => 'निर्णय';
  @override
  String get softwareDecisions => 'सभी निर्णय';
  @override
  String get softwareVersions => 'सभी संस्करण';
  @override
  String get softwareWork => 'काम';
  @override
  String get softwareWorks => 'सभी काम';
  @override
  String get softwareProblem => 'समस्या';
  @override
  String get softwareProblems => 'समस्याएँ';
  @override
  String get softwareTaken => 'कब लिया गया';
  @override
  String get softwareWhy => 'क्यों';
  @override
  String get softwareProposed => 'प्रस्तावित';
  @override
  String get softwareInForce => 'लागू';
  @override
  String get softwareSuperseded => 'पुराना';
  @override
  String get softwareReplaces => 'किसकी जगह';
  @override
  String get softwareReleaseDay => 'जारी होने का दिन';
  @override
  String get softwarePlanned => 'नियोजित';
  @override
  String get softwareReleased => 'जारी हुआ';
  @override
  String get softwareSeverity => 'गंभीरता';
  @override
  String get softwareSevere => 'गंभीर';
  @override
  String get softwareMedium => 'मध्यम';
  @override
  String get softwareMinor => 'मामूली';
  @override
  String get softwareOpen => 'खुली';
  @override
  String get softwareSolved => 'सुलझी';
  @override
  String get softwareRejected => 'अस्वीकृत विकल्प';
  @override
  String get softwareNews => 'नया क्या है';
  @override
  String get softwareRepeat => 'इसे कैसे दोहराएँ';
  @override
  String get softwareCause => 'कारण';
  @override
  String get softwareOpenProblems => 'खुली समस्याएँ';
  @override
  String get softwareDecided => 'लागू निर्णय';
  @override
  String get softwareUnexplained => 'बिना कारण के निर्णय';
  @override
  String get researchBody => 'आप क्या जानना चाहते हैं, और क्यों।';
  @override
  String get researchQuestions => 'सभी प्रश्न';
  @override
  String get researchSource => 'स्रोत';
  @override
  String get researchSources => 'सभी स्रोत';
  @override
  String get researchExperiment => 'प्रयोग';
  @override
  String get researchExperiments => 'सभी प्रयोग';
  @override
  String get researchDraft => 'मसौदा';
  @override
  String get researchDrafts => 'मसौदे';
  @override
  String get researchOpen => 'खुला';
  @override
  String get researchPartly => 'आंशिक';
  @override
  String get researchSettled => 'सुलझा';
  @override
  String get researchAnswer => 'अब तक का उत्तर';
  @override
  String get researchAgainst => 'खंडन करता है';
  @override
  String get researchToRead => 'पढ़ना है';
  @override
  String get researchRead => 'पढ़ लिया';
  @override
  String get researchStart => 'आरंभ';
  @override
  String get researchEnd => 'अंत';
  @override
  String get researchToPrepare => 'तैयार करना है';
  @override
  String get researchConcluded => 'समाप्त';
  @override
  String get researchResult => 'परिणाम';
  @override
  String get researchCited => 'उद्धृत स्रोत';
  @override
  String get researchToWrite => 'लिखना है';
  @override
  String get researchWriting => 'लिखा जा रहा है';
  @override
  String get researchRevising => 'संशोधन में';
  @override
  String get researchFinished => 'पूरा';
  @override
  String get researchMethod => 'विधि';
  @override
  String get researchObservations => 'अवलोकन';
  @override
  String get researchUnderWay => 'चल रहे प्रयोग';
  @override
  String get researchOpposing => 'विरोधी स्रोत';
  @override
  String get researchUnasked => 'बिना प्रश्न के प्रयोग';
  @override
  String get courseBody => 'पाठ्यक्रम किस बारे में है।';
  @override
  String get courseProgress => 'प्रगति';
  @override
  String get courseNext => 'अगले असाइनमेंट';
  @override
  String get courseReview => 'दोहराने के लिए';
  @override
  String get courseLesson => 'पाठ';
  @override
  String get courseLessons => 'सभी पाठ';
  @override
  String get courseAssignment => 'असाइनमेंट';
  @override
  String get courseAssignments => 'सभी असाइनमेंट';
  @override
  String get courseTopic => 'विषय';
  @override
  String get courseTopics => 'सभी विषय';
  @override
  String get courseMaterial => 'सामग्री';
  @override
  String get courseMaterials => 'सभी सामग्री';
  @override
  String get courseDue => 'नियत तिथि';
  @override
  String get courseToAttend => 'बाकी';
  @override
  String get courseAttended => 'पूरा हुआ';
  @override
  String get courseReviewed => 'दोहराया गया';
  @override
  String get courseDoing => 'जारी';
  @override
  String get courseHandedIn => 'जमा किया';
  @override
  String get courseGrade => 'अंक';
  @override
  String get courseUnderstood => 'समझ आया';
  @override
  String get courseNo => 'नहीं';
  @override
  String get coursePartly => 'आंशिक';
  @override
  String get courseYes => 'हाँ';
  @override
  String get courseNeeds => 'पहले ज़रूरी';
  @override
  String get projectTypeOwnAbout => 'आपके अपने टेम्पलेट से';
  @override
  String get projectWillCreate => 'यह बनाया जाएगा';
  @override
  String projectWordsOf(int words, int goal) => '$goal में से $words शब्द';
  @override
  String get projectsEmpty => 'अभी कोई प्रोजेक्ट नहीं';
  @override
  String get projectsEmptyHint =>
      'एक प्रोजेक्ट किसी एक काम के नोट्स साथ रखता है: एक उपन्यास अपने '
      'दृश्यों, पात्रों और स्थानों के साथ';
  @override
  String get projectsFolderTitle => 'प्रोजेक्ट फ़ोल्डर';
  @override
  String get projectsFolderSubtitle => 'नए प्रोजेक्ट';
  @override
  String sheetNoTemplate(String kind) =>
      'प्रोजेक्ट के प्रकार में «$kind» के लिए कोई टेम्पलेट नहीं है';
  @override
  String get sheetBrokenTemplate =>
      'इस तरह के नोट के फ़ील्ड उसके टेम्पलेट से पढ़े नहीं जा सकते';
  @override
  String get sheetOpenTemplate => 'टेम्पलेट खोलें';
  @override
  String get manuscriptColumns => 'स्तंभ';
  @override
  String get manuscriptList => 'सूची';
  @override
  String get manuscriptOrder => 'क्रम का आधार';
  @override
  String get manuscriptGroup => 'समूह का आधार';
  @override
  String get manuscriptNoGroup => 'कोई समूह नहीं';
  @override
  String get manuscriptChapter => 'अध्याय';
  @override
  String get manuscriptWords => 'शब्द';
  @override
  String get manuscriptAddChapter => 'अध्याय जोड़ें';
  @override
  String get manuscriptChapterHint => 'अध्याय का शीर्षक';
  @override
  String get manuscriptDeleteChapter => 'अध्याय हटाएँ';
  @override
  String get manuscriptTakeOut => 'किताब से निकालें';
  @override
  String get manuscriptNotPlaced => 'जगह नहीं दी गई';
  @override
  String get manuscriptNotPlacedAbout =>
      'प्रोजेक्ट के वे नोट जिनका नाम किसी अध्याय में नहीं है';
  @override
  String get showManuscriptTooltip => 'पांडुलिपि दिखाएँ';
  @override
  String get whiteboardFromProject => 'प्रोजेक्ट से';
  @override
  String get whiteboardOnlyAbsent => 'केवल वही जो यहाँ नहीं है';
  @override
  String get whiteboardTurnInto => 'इसमें बदलें';
  @override
  String get whiteboardPlainNote => 'सादा नोट';
  @override
  String get whiteboardLayOutScenes => 'अध्याय के अनुसार सजाएँ';
  @override
  String get overviewLast => 'यहाँ से आगे बढ़ें';
  @override
  String get overviewChecks => 'सुलझाने के लिए';
  @override
  String get overviewCustomise => 'अपने अनुसार बनाएँ';
  @override
  String get overviewAddPanel => 'पैनल जोड़ें';
  @override
  String get overviewFromNotes => 'प्रोजेक्ट के नोट्स से';
  @override
  String get overviewFromScratch => 'शुरू से';
  @override
  String get overviewOwnView => 'आपका अपना दृश्य';
  @override
  String get overviewOwnText => 'एक टेक्स्ट';
  @override
  String get overviewPresent => 'पहले से है';
  @override
  String get overviewStandard => 'मानक पर वापस जाएँ';
  @override
  String get overviewHalf => 'आधी चौड़ाई';
  @override
  String get overviewFull => 'पूरी चौड़ाई';
  @override
  String get viewEdit => 'दृश्य संपादित करें';
  @override
  String get viewInsert => 'नोट्स का दृश्य';
  @override
  String get viewHow => 'इन्हें कैसे दिखाएँ';
  @override
  String get viewParts => 'तैयार हिस्से';
  @override
  String get viewCounts => 'गिनती';
  @override
  String get viewHintTable =>
      'हर नोट के लिए एक पंक्ति, हर प्रॉपर्टी के लिए एक कॉलम';
  @override
  String get viewHintCards => 'हर नोट के लिए एक कार्ड, तस्वीर हो तो उसके साथ';
  @override
  String get viewHintColumns =>
      'एक बोर्ड: दूसरे कॉलम में ले जाया गया कार्ड अपना नोट बदलता है';
  @override
  String get viewHintCounts => 'हर मान कितने नोट्स में है';
  @override
  String get viewHintProgress => 'लक्ष्य के मुकाबले लिखे गए शब्द';
  @override
  String get viewHintProjects => 'जो प्रोजेक्ट इसका हिस्सा हैं';
  @override
  String get viewHintChapters => 'अध्याय, अपने शब्दों के साथ';
  @override
  String get viewHintTimeline => 'जो होता है, उसी क्रम में';
  @override
  String get viewHintChecks => 'जो अभी ठीक करना बाकी है';
  @override
  String get viewWhich => 'कौन से नोट';
  @override
  String get viewWhichHint =>
      'एक या अधिक प्रकार; कोई न चुनें तो हर प्रकार के नोट';
  @override
  String get viewAddCondition => 'शर्त जोड़ें';
  @override
  String get viewIs => 'है';
  @override
  String get viewIsNot => 'नहीं है';
  @override
  String get viewHas => 'मौजूद है';
  @override
  String get viewLacks => 'नहीं दिया है';
  @override
  String get viewRest => 'खोजने के लिए अन्य शब्द';
  @override
  String get viewRestHint =>
      'जैसे खोज बॉक्स में: #tag, modified:2026-11, rating:>=4';
  @override
  String get viewWhere => 'कहाँ खोजें';
  @override
  String get viewHere => 'यह प्रोजेक्ट';
  @override
  String get viewEverywhere => 'पूरी लाइब्रेरी';
  @override
  String get viewSees => 'हर नोट का क्या दिखाएँ';
  @override
  String get viewSeesHint => 'इसी क्रम में; जगह बदलने के लिए खींचें';
  @override
  String get viewOrder => 'समूह और क्रम';
  @override
  String get viewNoGroup => 'कोई समूह नहीं';
  @override
  String get viewNoSort => 'जैसे खोज में मिलें';
  @override
  String get viewMost => 'अधिकतम';
  @override
  String get viewGroupHint => 'हर मान के लिए एक शीर्षक, कॉलम या गिनती';
  @override
  String get viewShowText => 'नोट में टेक्स्ट दिखाएँ';
  @override
  String get viewFix => 'एडिटर से ठीक करें';
  @override
  String get formatPanelNoView =>
      'लाइब्रेरी के बाहर दिखाने के लिए कोई नोट नहीं है';
  @override
  String get viewNoProject => 'यह नोट किसी प्रोजेक्ट में नहीं है।';
  @override
  String get projectTypesTitle => 'प्रोजेक्ट के प्रकार';
  @override
  String get projectTypesAbout =>
      'पहले से लिखे नोट दोबारा नहीं लिखे जाते: यहाँ हटाया गया गुण उनमें बना '
      'रहता है।';
  @override
  String get projectOverview => 'अवलोकन';
  @override
  String get typeOverviewAbout =>
      'इस प्रकार का हर नया प्रोजेक्ट इन पैनलों से शुरू होता है। मौजूदा '
      'प्रोजेक्ट वैसे ही रहते हैं।';
  @override
  String get typeOverviewNotesOf => 'इस प्रोजेक्ट के नोट्स के साथ';
  @override
  String get kindNewAbout =>
      'नोट के प्रकार के अपने गुण होते हैं, जैसे दृश्य की स्थिति। उन्हें आप बाद '
      'में जोड़ते हैं।';
  @override
  String get kindOne => 'एक को कहते हैं';
  @override
  String get kindOneHint => 'उसे बनाने वाले बटन का नाम।';
  @override
  String get kindMany => 'कई को कहते हैं';
  @override
  String get kindManyHint => 'उनके फ़ोल्डर और पैनल का नाम।';
  @override
  String get kindInOverview => 'इन्हें अवलोकन में दिखाएँ';
  @override
  String get kindInOverviewHint => 'इस प्रकार के नए प्रोजेक्ट में एक पैनल।';
  @override
  String get kindInProjects => 'मौजूदा प्रोजेक्ट में भी';
  @override
  String get kindInProjectsHint => 'पैनल उनके अवलोकन के अंत में जाता है।';
  @override
  String get fieldNameHint => 'जो आप नोट की शीट पर पढ़ते हैं।';
  @override
  String get fieldTextHint => 'कुछ शब्द, जैसे आप लिखते हैं।';
  @override
  String get fieldNumberHint => 'एक संख्या, तुलना और क्रम के लिए।';
  @override
  String get fieldDateHint => 'कैलेंडर का एक दिन।';
  @override
  String get fieldStoryDateHint => 'कहानी का एक दिन, उसके अपने कैलेंडर में।';
  @override
  String get fieldBooleanHint => 'हाँ या नहीं, एक चेकबॉक्स के साथ।';
  @override
  String get fieldPictureHint => 'लाइब्रेरी का एक चित्र, शीट पर दिखाया गया।';
  @override
  String get fieldFileHint => 'लाइब्रेरी की एक फ़ाइल, जो शीट से खुलती है।';
  @override
  String get fieldChoiceHint =>
      'स्थिति, भूमिका या प्राथमिकता के लिए: हमेशा समान मान, जिन्हें गिना और '
      'कॉलम में रखा जा सके।';
  @override
  String get fieldLinkHint => 'एक और नोट, एक टैप की दूरी पर।';
  @override
  String get fieldLinksHint => 'कई नोट, हर एक एक टैप की दूरी पर।';
  @override
  String get fieldChoicesHint => 'कॉलम और गिनती इसी क्रम में चलते हैं।';
  @override
  String get fieldChoiceAdd => 'मान जोड़ें';
  @override
  String get fieldListHint => 'शीर्षक के पास, नोट्स की सूची में।';
  @override
  String get fieldTimelineHint => 'अपने दिन के कार्ड पर: तारीख चाहिए।';
  @override
  String get fieldWhiteboardHint => 'शीर्षक के नीचे, जब नोट व्हाइटबोर्ड पर हो।';
  @override
  String get fieldSheetHint => 'नोट की शीट पर यह हमेशा दिखता है।';
  @override
  String get fieldExample => 'नोट में कैसा दिखता है';
  @override
  String get fieldWritten => 'नोट में कैसे लिखा जाता है';
  @override
  String get typeIntro => 'प्रोजेक्ट प्रकार क्या है?';
  @override
  String get typeIntroOverview => 'वे पैनल जिनके साथ नया प्रोजेक्ट खुलता है।';
  @override
  String get typeIntroKinds => 'नोट के प्रकार';
  @override
  String get typeIntroKindsHint => 'दृश्य, पात्र, स्थान: जो आपको चाहिए।';
  @override
  String get typeIntroFieldsHint =>
      'हर एक के बारे में क्या लिखते हैं और कहाँ दिखता है।';
  @override
  String get guideOpen => 'गाइड खोलें';
  @override
  String get projectKindAdd => 'नोट का प्रकार जोड़ें';
  @override
  String get projectTypeNews => 'ऐप के प्रकार में नया';
  @override
  String get projectTypeNewsAbout =>
      'यह प्रकार एक प्रति है। चुनी गई चीज़ें इसमें जोड़ी जाती हैं, और कुछ नहीं '
      'बदलता।';
  @override
  String get fieldStoryDate => 'कहानी की तारीख';
  @override
  String get fieldPicture => 'चित्र';
  @override
  String get fieldFile => 'फ़ाइल';
  @override
  String get fileFromDevice => 'इस डिवाइस से…';
  @override
  String get fieldChoice => 'विकल्प';
  @override
  String get fieldLink => 'एक नोट का लिंक';
  @override
  String get fieldLinks => 'नोटों के लिंक';
  @override
  String get fieldChoices => 'मान, हर पंक्ति में एक';
  @override
  String get fieldLinkAny => 'कोई भी नोट';
  @override
  String get fieldShownIn => 'यहाँ भी दिखता है';
  @override
  String get fieldRenameNotes => 'नोटों में भी नाम बदलें?';
  @override
  String get projectPartOf => 'इसका हिस्सा';
  @override
  String get overviewMisplaced =>
      'अपना ही, या ऐसे प्रोजेक्ट का हिस्सा जो है ही नहीं';
  @override
  String get overviewLoose => 'बिना अध्याय के नोट';
  @override
  String get overviewAlone => 'बिना दृश्य के पात्र';
  @override
  String get manuscriptSceneTitles => 'नोट के शीर्षक';
  @override
  String get manuscriptGone => 'जो नोट अब नहीं हैं';
  @override
  String get storyRealCalendar => 'असली कैलेंडर';
  @override
  String get storyNewCalendar => 'नया कैलेंडर';
  @override
  String get storyMainCalendar => 'मुख्य कैलेंडर';
  @override
  String get storyMakeMain => 'इसे मुख्य कैलेंडर बनाएँ';
  @override
  String get storyOtherCalendar =>
      'तारीख पढ़ने और लिखने का एक तरीका: नोट मुख्य कैलेंडर की तारीख रखते हैं।';
  @override
  String get storyMonths => 'महीने';
  @override
  String get storyAddMonth => 'महीना जोड़ें';
  @override
  String get storyMonthBroken => 'दिनों की संख्या नहीं है';
  @override
  String get storyDays => 'दिन';
  @override
  String get storyLeapDays => 'लीप दिन';
  @override
  String get storyLeapEvery => 'कितने वर्षों में एक बार';
  @override
  String get storyWeek => 'सप्ताह के दिन';
  @override
  String get storyEra => 'वर्ष के बाद';
  @override
  String get storyEraBefore => 'पहले वर्ष से पहले';
  @override
  String get storyFirstDay => 'इसका पहला दिन पड़ता है';
  @override
  String get storySharedDay => 'दोनों का एक साझा दिन बताएँ';
  @override
  String get storySameDays => 'वही दिन, दोनों में';
  @override
  String get storyTime => 'समय';
  @override
  String get storyOutside => 'तारीखें जो कैलेंडर में नहीं हैं';
  @override
  String get storyDatesMoved => 'ये तारीखें किसी और दिन की हो जाएँगी';
  @override
  String get storyDatesLeave => 'तारीखें रहने दें';
  @override
  String get storyDatesMove => 'तारीखें बदलें';
  @override
  String get timelineTitle => 'समयरेखा';
  @override
  String get timelineChronology => 'कालक्रम';
  @override
  String get timelinePlot => 'कथानक';
  @override
  String get timelineCompact => 'सघन';
  @override
  String get timelineToScale => 'पैमाने पर';
  @override
  String get timelineOutOfOrder => 'क्रम से हटकर कहा गया';
  @override
  String get timelineNoDate => 'बिना तारीख';
  @override
  String get timelineAbout =>
      'किसी नोट को तारीख दें और वह यहाँ होगा, उसी क्रम में जिसमें बातें होती '
      'हैं।';
  @override
  String get timelineChanged => 'नहीं हुआ: नोट बदल गया है। फिर कोशिश करें।';
  @override
  String get timelineBoth => 'कालक्रम और कथानक';
  @override
  String get timelinePresent => 'उपस्थित';
  @override
  String get timelineTwice => 'एक साथ दो दृश्यों में';
  @override
  String get timelineSetTime => 'समय सेट करें';
  @override
  String get timelineRows => 'पंक्तियाँ…';
  @override
  String get timelineAllRows => 'सभी';
  @override
  String get novelUntil => 'तक';
  @override
  String get novelWhen => 'कब';
  @override
  String get novelPov => 'दृष्टिकोण';
  @override
  String get novelStatus => 'स्थिति';
  @override
  String get novelPortrait => 'चित्र';
  @override
  String get novelRole => 'भूमिका';
  @override
  String get novelAge => 'उम्र';
  @override
  String get novelBorn => 'जन्म';
  @override
  String get novelHome => 'निवास';
  @override
  String get novelWants => 'चाहत';
  @override
  String get novelFears => 'डर';
  @override
  String get novelTies => 'रिश्ते';
  @override
  String get novelPicture => 'तस्वीर';
  @override
  String get novelIdea => 'विचार';
  @override
  String get novelDraft => 'मसौदा';
  @override
  String get novelRevision => 'संशोधन';
  @override
  String get novelDone => 'पूरा';
  @override
  String get novelProtagonist => 'नायक';
  @override
  String get novelAlly => 'सहयोगी';
  @override
  String get novelAntagonist => 'प्रतिनायक';
  @override
  String get novelSpeaks => 'बोलने का ढंग';
  @override
  String get novelChanges => 'क्या बदलता है';
  @override
  String templateProblemFieldEmpty(String name) =>
      '«$name» के नीचे उसकी सेटिंग चाहिए, जैसे label: नाम';
  @override
  String templateProblemFieldKind(String name, String kinds) =>
      'फ़ील्ड का अज्ञात प्रकार «$name»; प्रकार हैं: $kinds';
  @override
  String templateProblemFieldSetting(String name, String settings) =>
      'अज्ञात सेटिंग «$name»; फ़ील्ड में होती हैं: $settings';
  @override
  String get templateProblemFieldChoice => 'choice: को सूची चाहिए, जैसे [a, b]';
  @override
  String get newWhiteboardHere => 'यहाँ नया व्हाइटबोर्ड';
  @override
  String get newWhiteboardTitle => 'नया व्हाइटबोर्ड';
  @override
  String get newWhiteboardDefault => 'मेरा व्हाइटबोर्ड';
  @override
  String get whiteboardChangedSize => 'आकार बदला गया';
  @override
  String get whiteboardChangedText => 'टेक्स्ट बदला गया';
  @override
  String get whiteboardChangedColor => 'रंग बदला गया';
  @override
  String get whiteboardChangedName => 'नाम बदला गया';
  @override
  String get whiteboardChangedFile => 'दूसरी फ़ाइल';
  @override
  String get whiteboardChangedPart => 'फ़ाइल का दूसरा भाग';
  @override
  String get whiteboardChangedAddress => 'दूसरा पता';
  @override
  String get whiteboardChangedBackground => 'पृष्ठभूमि बदली गई';
  @override
  String get whiteboardChangedKind => 'दूसरी तरह का कार्ड';
  @override
  String get whiteboardChangedOther => 'अन्य विवरण बदले गए';
  @override
  String get whiteboardChangedLabel => 'लेबल बदला गया';
  @override
  String get whiteboardChangedCards => 'दूसरे कार्डों के बीच';
  @override
  String get whiteboardChangedEnds => 'किनारे या सिरे बदले गए';
  @override
  String get whiteboardEmpty => 'यह व्हाइटबोर्ड खाली है।';
  @override
  String get whiteboardUnreadable => 'यह व्हाइटबोर्ड पढ़ा नहीं जा सका।';
  @override
  String whiteboardKeptTwice(String name) =>
      '“$name”: एक टेक्स्ट दो जगह बदला गया। दोनों साथ-साथ रखे गए हैं।';
  @override
  String get whiteboardChangedOnDisk =>
      'किसी दूसरे प्रोग्राम ने यह व्हाइटबोर्ड बदला। वह संस्करण इतिहास में रखा '
      'गया है।';
  @override
  String get whiteboardSaveFailed =>
      'यह व्हाइटबोर्ड सहेजा नहीं जा सका। Niman फिर से कोशिश करेगा।';
  @override
  String get whiteboardGone =>
      'यह व्हाइटबोर्ड अब डिस्क पर नहीं है। इसकी सामग्री यहाँ सुरक्षित है।';
  @override
  String get whiteboardSaveAgain => 'फिर से सहेजें';
  @override
  String get whiteboardAddText => 'टेक्स्ट कार्ड जोड़ें';
  @override
  String get whiteboardFit => 'स्क्रीन में फ़िट करें';
  @override
  String get whiteboardCards => 'कार्ड';
  @override
  String get whiteboardArrows => 'तीर';
  @override
  String get whiteboardTurnUndoNotice =>
      'कार्ड फिर से टेक्स्ट है; नोट लाइब्रेरी में रहता है।';
  @override
  String get whiteboardIdTwice =>
      'नहीं बदला गया: फ़ाइल में किसी दूसरे कार्ड या तीर की id यही है।';
  @override
  String get whiteboardOutsideGroups => 'समूहों के बाहर';
  @override
  String get whiteboardNoteMissing => 'नोट नहीं मिला';
  @override
  String get whiteboardLookFor => 'इसे खोजें';
  @override
  String whiteboardInGroup(String group) => 'समूह: $group';
  @override
  String whiteboardArrowTo(String names) => 'तीर इनकी ओर: $names';
  @override
  String whiteboardArrowFrom(String names) => 'तीर इनसे: $names';
  @override
  String whiteboardArrowBoth(String names) => 'दोनों ओर तीर: $names';
  @override
  String whiteboardArrowLine(String names) => 'रेखा इन तक: $names';
  @override
  String get whiteboardConnectCard => 'दूसरे कार्ड से जोड़ें';
  @override
  String get whiteboardMoveToGroup => 'दूसरे समूह में ले जाएँ';
  @override
  String get whiteboardAddToGroup => 'यहाँ कार्ड जोड़ें';
  @override
  String get whiteboardAddHere => 'स्क्रीन के बीच में जोड़ें';
  @override
  String get whiteboardAddLibraryNote => 'लाइब्रेरी का नोट या फ़ाइल';
  @override
  String get whiteboardAddSystemFile => 'चित्र या फ़ाइल';
  @override
  String get whiteboardAddFromLibrary => 'नोट या फ़ाइल जोड़ें';
  @override
  String get whiteboardFindFile => 'नोट और फ़ाइलें खोजें';
  @override
  String get whiteboardAlreadyHere => 'इस व्हाइटबोर्ड पर पहले से है';
  @override
  String get whiteboardEditText => 'टेक्स्ट संपादित करें';
  @override
  String get whiteboardFileMissing => 'फ़ाइल नहीं मिली';
  @override
  String get whiteboardKindText => 'टेक्स्ट';
  @override
  String get whiteboardKindNote => 'नोट';
  @override
  String get whiteboardKindPicture => 'चित्र';
  @override
  String get whiteboardKindBook => 'किताब';
  @override
  String get whiteboardKindPdf => 'PDF';
  @override
  String get whiteboardKindComic => 'कॉमिक';
  @override
  String get whiteboardKindAudio => 'ऑडियो';
  @override
  String get whiteboardKindVideo => 'वीडियो';
  @override
  String get whiteboardKindWhiteboard => 'व्हाइटबोर्ड';
  @override
  String get whiteboardKindFile => 'फ़ाइल';
  @override
  String get whiteboardKindPage => 'वेब पेज';
  @override
  String get whiteboardKindGroup => 'समूह';
  @override
  String get whiteboardKindOther => 'कार्ड';
  @override
  String get whiteboardEmptyText => 'खाली टेक्स्ट';
  @override
  String get whiteboardUnnamedGroup => 'बिना नाम का समूह';
  @override
  String get whiteboardOpenAddressTitle => 'दूसरे ऐप से खोलें?';
  @override
  String get whiteboardOpenAddressBody =>
      'यह पता वेब पेज नहीं है। इसे दूसरा ऐप खोलेगा:';
  @override
  String get whiteboardConnectPrompt => 'उस कार्ड पर टैप करें जहाँ यह जाता है';
  @override
  String get whiteboardAddCard => 'जोड़ें';
  @override
  String get whiteboardGroupName => 'समूह का नाम';
  @override
  String get whiteboardArrowLabel => 'तीर का लेबल';
  @override
  String whiteboardArrowFromTo(String from, String to) =>
      'तीर: “$from” → “$to”';
  @override
  String get whiteboardArrowHeadStart => 'शुरू में नोक';
  @override
  String get whiteboardArrowHeadEnd => 'अंत में नोक';
  @override
  String get whiteboardConnect => 'जोड़ें';
  @override
  String whiteboardConnectFrom(String name) => '“$name” से';
  @override
  String get whiteboardBringToFront => 'सबसे आगे लाएँ';
  @override
  String get whiteboardSendToBack => 'सबसे पीछे भेजें';
  @override
  String get whiteboardTurnIntoNote => 'नोट में बदलें';
  @override
  String get whiteboardCopyCards => 'कार्ड कॉपी करें';
  @override
  String get whiteboardPaste => 'पेस्ट करें';
  @override
  String get whiteboardColorCyan => 'सियान';
  @override
  String get whiteboardChooseText => 'पाठ चुनें';
  @override
  String whiteboardTextsTwice(int count) => 'दो बार रखे गए पाठ: $count';
  @override
  String whiteboardChosen(int count) => 'चुने गए: $count';
  @override
  String get whiteboardFirstText => 'पहला पाठ';
  @override
  String get whiteboardSecondText => 'दूसरा पाठ';
  @override
  String get whiteboardMergedAlready => 'पहले ही मिलाया गया';
  @override
  String get whiteboardFromElsewhere => 'कहीं और से';
  @override
  String get whiteboardExportPdf => 'PDF के रूप में निर्यात करें';
  @override
  String get whiteboardZoomTo100 => '100% ज़ूम';
  @override
  String get whiteboardNameNewNote => 'नोट का नाम';
  @override
  String get whiteboardWebAddress => 'पेज का पता';
  @override
  String get whiteboardSelectionLabel => 'चुने गए आइटम';
  @override
  String get kanbanColumnTodo => 'करना है';
  @override
  String get kanbanColumnDoing => 'जारी है';
  @override
  String get kanbanColumnDone => 'पूर्ण';
  @override
  String get showKanbanTooltip => 'बोर्ड दिखाएँ';
  @override
  String get kanbanAddCard => 'कार्ड जोड़ें';
  @override
  String get kanbanAddColumn => 'कॉलम जोड़ें';
  @override
  String get kanbanCardHint => 'कार्ड का शीर्षक';
  @override
  String get kanbanColumnHint => 'कॉलम का नाम';
  @override
  String get kanbanCardActions => 'कार्ड की क्रियाएँ';
  @override
  String get kanbanColumnActions => 'कॉलम की क्रियाएँ';
  @override
  String get kanbanDeleteColumn => 'कॉलम हटाएँ';
  @override
  String get kanbanMoveLeft => 'बाएँ ले जाएँ';
  @override
  String get kanbanMoveRight => 'दाएँ ले जाएँ';
  @override
  String get kanbanMoveUp => 'ऊपर ले जाएँ';
  @override
  String get kanbanMoveDown => 'नीचे ले जाएँ';
  @override
  String kanbanCardLabel(int position, int total, String column) =>
      'कार्ड $position / $total, कॉलम $column';
  @override
  String kanbanMovedTo(String column, int position, int total) =>
      '$column में ले जाया गया, स्थान $position / $total';
  @override
  String get kanbanMoveTo => 'यहाँ ले जाएँ…';
  @override
  String get kanbanLongPressHint => 'कार्ड को ले जाने के लिए उसे देर तक दबाएँ';
  @override
  String get kanbanEmptyColumn => 'इस कॉलम में कोई कार्ड नहीं है';
  @override
  String get kanbanEditCard => 'कार्ड संपादित करें';
  @override
  String get kanbanSetLimit => 'कार्ड सीमा तय करें…';
  @override
  String get kanbanClearLimit => 'सीमा हटाएँ';
  @override
  String get kanbanLimitHint => 'कॉलम में कार्डों की अधिकतम संख्या';
  @override
  String get kanbanCollapseColumn => 'कॉलम समेटें';
  @override
  String get kanbanExpandColumn => 'कॉलम फैलाएँ';
  @override
  String get kanbanUnsorted => 'कॉलम के बिना';
  @override
  String get kanbanQueryNoColumns =>
      'बोर्ड के कॉलम तय करने के लिए frontmatter में columns: सूची जोड़ें।';
  @override
  String kanbanQueryEmpty(String tag) => 'अभी किसी नोट पर #$tag टैग नहीं है';
  @override
  String taskLinkOpenTooltip(String path) => '$path खोलें';
  @override
  String get tasksForNoteTitle => 'इस नोट के कार्य';
  @override
  String get tasksForNoteEmpty => 'कोई कार्य इस नोट से लिंक नहीं है';
  @override
  String get tasksForNoteNew => 'नया कार्य';
  @override
  String get tasksForNoteNewHere => 'इस नोट के लिए नया कार्य';
  @override
  String get moveToTasks => 'कार्यों में ले जाएँ';
  @override
  String get moveToTasksConfirm => 'ले जाएँ';
  @override
  String get movedToTasksOne => 'कार्यों में ले जाया गया';
  @override
  String movedToTasks(int n) => '$n को कार्यों में ले जाया गया';
  @override
  String get moveToTasksHasSubItems =>
      'इसमें उप-आइटम हैं — पहले उन्हें ले जाएँ';
  @override
  String get moveToTasksNeedsItem => 'कर्सर को चेकबॉक्स वाले आइटम पर रखें';
  @override
  String get moveToTasksSubtitle =>
      'चेकबॉक्स वाले आइटम को कार्य बनाता है और नोट से हटा देता है';
  @override
  String get todoBlockTitle => 'कार्य';
  @override
  String get todoBlockLinkedHere => 'यहाँ से जुड़े';
  @override
  String todoBlockLinkedTo(String note) => '$note से जुड़े';
  @override
  String todoBlockProject(String name) => 'प्रोजेक्ट $name';
  @override
  String todoBlockContext(String name) => 'संदर्भ $name';
  @override
  String todoBlockTag(String name) => 'टैग $name';
  @override
  String viewNot(String what) => '$what नहीं';
  @override
  String viewWith(String what) => '$what के साथ';
  @override
  String viewWithout(String what) => '$what के बिना';
  @override
  String get todoBlockDueOverdue => 'समय-सीमा पार';
  @override
  String get todoBlockDueToday => 'आज की समय-सीमा';
  @override
  String todoBlockDueWithin(int days) => 'अगले $days दिनों में समय-सीमा';
  @override
  String todoBlockDueOn(String date) => 'समय-सीमा $date';
  @override
  String todoBlockDueBetween(String from, String to) => 'समय-सीमा $from से $to';
  @override
  String todoBlockPriority(String range) => 'प्राथमिकता $range';
  @override
  String get todoBlockDoneOnly => 'पूरे हुए';
  @override
  String get todoBlockOpenAndDone => 'खुले और पूरे हुए';
  @override
  String get todoBlockSortPriority => 'प्राथमिकता के अनुसार';
  @override
  String get todoBlockSortFile => 'फ़ाइल के क्रम में';
  @override
  String todoBlockUnknownKey(String key) => 'अज्ञात कुंजी $key';
  @override
  String todoBlockUnknownKeySuggest(String key, String suggestion) =>
      'अज्ञात कुंजी $key — क्या आपका मतलब $suggestion था?';
  @override
  String todoBlockBadValue(String key, String value, String expected) =>
      '$key के लिए “$value” पढ़ा नहीं जा सका। अपेक्षित: $expected';
  @override
  String todoBlockMissingValue(String key) => '$key को एक मान चाहिए';
  @override
  String get todoBlockNoColon => 'अपेक्षित “कुंजी: मान”';
  @override
  String todoBlockRepeatedKey(String key) => '$key दो बार दिया गया है';
  @override
  String todoBlockLine(int n) => 'ब्लॉक की पंक्ति $n';
  @override
  String todoBlockNoNote(String name) => '$name से कोई नोट मेल नहीं खाता';
  @override
  String todoBlockSeveralNotes(String name) => '$name से कई नोट मेल खाते हैं';

  // Recurring tasks (#1189): a rule in words, and the Repeat row.
  @override
  String recurDays(int n) => n == 1 ? 'हर दिन' : 'हर $n दिन';
  @override
  String recurWeeks(int n) => n == 1 ? 'हर सप्ताह' : 'हर $n सप्ताह';
  @override
  String recurMonths(int n) => n == 1 ? 'हर महीने' : 'हर $n महीने';
  @override
  String recurYears(int n) => n == 1 ? 'हर साल' : 'हर $n साल';
  @override
  String recurBusinessDays(int n) =>
      n == 1 ? 'हर कार्यदिवस' : 'हर $n कार्यदिवस';
  @override
  String recurOnWeekdays(String rule, String days) => '$rule: $days';
  @override
  String recurNthWeekday(String rule, int nth, int weekday) {
    final i = nth == -1 ? 4 : nth - 1;
    final ord = const ['पहला', 'दूसरा', 'तीसरा', 'चौथा', 'आखिरी'][i];
    return '$rule, $ord ${weekdayNames[weekday - 1]}';
  }

  @override
  String recurFromDue(String rule) => '$rule, नियत तिथि से';
  @override
  String get todoRepeat => 'दोहराएँ';
  @override
  String get todoRepeatNever => 'कभी नहीं';
  @override
  String get todoRepeatCustom => 'कस्टम…';
  @override
  String get recurEvery => 'हर';
  @override
  String get recurUnitDays => 'दिन';
  @override
  String get recurUnitWeeks => 'सप्ताह';
  @override
  String get recurUnitMonths => 'महीने';
  @override
  String get recurUnitYears => 'साल';
  @override
  String get recurFromDueDate => 'नियत तिथि से';
  @override
  String get recurFromCompletion => 'पूरा होने से';

  @override
  String get settingsSectionDictionaries => 'शब्दकोश';

  @override
  String get dictionariesIntro =>
      'अर्थ इस डिवाइस पर रखे शब्दकोशों में खोजे जाते हैं, हर भाषा के लिए एक। '
      'खोज कभी इंटरनेट पर नहीं जाती।';

  @override
  String get dictionariesInstalled => 'इंस्टॉल किए गए';

  @override
  String get dictionariesDownload => 'शब्दकोश डाउनलोड करें';

  @override
  String get dictionariesSearchHint => 'भाषा खोजें';

  @override
  String get dictionariesNoneInstalled => 'अभी कोई शब्दकोश इंस्टॉल नहीं है।';

  @override
  String get dictionariesUnavailable =>
      'डाउनलोड के लिए अभी कोई शब्दकोश उपलब्ध नहीं है।';

  @override
  String get dictionariesNoMatch => 'कोई भाषा खोज से मेल नहीं खाती।';

  @override
  String get dictionariesAllInstalled => 'उपलब्ध सभी शब्दकोश इंस्टॉल हैं।';

  @override
  String dictionaryDefinitions(String language) => 'परिभाषाएँ: $language';

  @override
  String dictionaryServes(String languages) => 'इनके लिए: $languages';

  @override
  String dictionaryDeleteTitle(String language) => '$language शब्दकोश हटाएँ?';

  @override
  String dictionaryDeleteBody(String size) =>
      'इससे $size जगह खाली होगी। आप इसे फिर से डाउनलोड कर सकते हैं।';

  @override
  String get dictionaryUnpacking => 'खोला जा रहा है…';

  @override
  String dictionaryIndexing(int percent) =>
      'इंडेक्स बनाया जा रहा है… $percent%';

  @override
  String dictionaryUnusable(String reason) =>
      'उपयोग नहीं किया जा सकता: $reason';

  @override
  String dictionaryRemoveFailed(String language, String reason) =>
      '$language शब्दकोश हटाया नहीं जा सका: $reason';

  @override
  String get dictionaryPdfLanguageTitle => 'PDF की भाषा';

  @override
  String get dictionaryPdfLanguageNote =>
      'PDF यह नहीं बताता कि वह किस भाषा में है, इसलिए जब तक आप अर्थ पैनल में '
      'इसे बदलते नहीं, लाइब्रेरी की पहली वर्तनी भाषा इस्तेमाल होती है। यह '
      'चुनाव उस फ़ाइल के लिए याद रखा जाता है।';

  @override
  String get dictionaryNotice =>
      'शब्दकोश ऐप के डेटा फ़ोल्डर में रखे जाते हैं, लाइब्रेरी में नहीं: वे '
      'सिंक नहीं होते और नोट नहीं हैं। किसी शब्दकोश का इंडेक्स हटा दिए जाने '
      'पर अपने आप दोबारा बन जाता है।';

  @override
  String get dictionaryLicense =>
      'Wiktionary से लिए गए पाठ, CC BY-SA 4.0 और GFDL, wiktextract से निकाले '
      'गए।';

  @override
  String dictionaryIndexFailed(String reason) =>
      'इंडेक्स नहीं बनाया जा सका: $reason';

  // Look up (#1383).
  @override
  String get lookUpAction => 'अर्थ देखें';

  @override
  String get lookUpSelectWord => 'अर्थ देखने के लिए कोई शब्द चुनें';

  @override
  String get lookUpCopy => 'परिभाषा कॉपी करें';

  @override
  String get lookUpAnnotate => 'परिभाषा के साथ टिप्पणी जोड़ें';

  @override
  String get lookUpLanguageTitle => 'इसमें खोजें';

  @override
  String get lookUpBack => 'पिछली खोज पर वापस जाएँ';

  @override
  String lookUpFromForm(String form) => '“$form” से';

  @override
  String lookUpFromFormTags(String form, String tags) => '“$form” से, $tags';

  @override
  String lookUpFormOf(String tags, String lemma) => '“$lemma” का रूप: $tags';

  @override
  String lookUpFormOfPlain(String lemma) => '“$lemma” का रूप';

  @override
  String get lookUpForms => 'रूप';

  @override
  String lookUpAlsoSpelled(String spelling) => '“$spelling” भी लिखा जाता है';

  @override
  String get lookUpDefinitionEnglish => 'अंग्रेज़ी में परिभाषा';

  @override
  String get lookUpDidYouMean => 'क्या आपका मतलब था';

  @override
  String get lookUpNearby => 'आस-पास की प्रविष्टियाँ';

  @override
  String lookUpNoDefinition(String language) => '$language · कोई परिभाषा नहीं';

  @override
  String lookUpNotFound(String language) =>
      '$language शब्दकोश में इसकी कोई प्रविष्टि नहीं है, न ही कोई ऐसा रूप '
      'जिससे इसे निकाला जा सके।';

  @override
  String lookUpNoPack(String language) =>
      'इस डिवाइस पर $language शब्दकोश नहीं है।';

  @override
  String lookUpDownloadPack(String language, String size) =>
      'डाउनलोड करें: $language · $size';

  @override
  String get lookUpOrChangeLanguage => 'या भाषा बदलें';

  @override
  String lookUpNoPackOffered(String language) =>
      '$language शब्दकोश अभी डाउनलोड के लिए उपलब्ध नहीं है।';

  @override
  String lookUpUnavailable(String language) =>
      '$language शब्दकोश का उपयोग नहीं किया जा सकता।';

  @override
  String get lookUpOpenSettings => 'सेटिंग्स में शब्दकोश खोलें';

  @override
  Map<String, String> get lookUpGrammar => const {
    'noun': 'संज्ञा',
    'name': 'व्यक्तिवाचक संज्ञा',
    'verb': 'क्रिया',
    'adj': 'विशेषण',
    'adv': 'क्रिया-विशेषण',
    'pron': 'सर्वनाम',
    'det': 'निर्धारक',
    'prep': 'पूर्वसर्ग',
    'postp': 'परसर्ग',
    'conj': 'समुच्चयबोधक',
    'intj': 'विस्मयादिबोधक',
    'num': 'संख्यावाचक',
    'article': 'उपपद',
    'particle': 'कण',
    'prefix': 'उपसर्ग',
    'suffix': 'प्रत्यय',
    'phrase': 'वाक्यांश',
    'proverb': 'कहावत',
    'abbrev': 'संक्षिप्त रूप',
    'contraction': 'संकुचित रूप',
    'masculine': 'पुल्लिंग',
    'feminine': 'स्त्रीलिंग',
    'neuter': 'नपुंसकलिंग',
    'common': 'सामान्य लिंग',
    'singular': 'एकवचन',
    'plural': 'बहुवचन',
    'dual': 'द्विवचन',
    'first-person': 'उत्तम पुरुष',
    'second-person': 'मध्यम पुरुष',
    'third-person': 'अन्य पुरुष',
    'present': 'वर्तमान काल',
    'past': 'भूतकाल',
    'future': 'भविष्य काल',
    'imperfect': 'अपूर्ण भूतकाल',
    'preterite': 'सामान्य भूतकाल',
    'participle': 'कृदंत',
    'infinitive': 'क्रियार्थक संज्ञा',
    'gerund': 'गेरुंड',
    'indicative': 'निश्चयार्थ',
    'subjunctive': 'संभावनार्थ',
    'conditional': 'संकेतार्थ',
    'imperative': 'आज्ञार्थ',
    'comparative': 'तुलनात्मक',
    'superlative': 'उत्तमावस्था',
    'diminutive': 'लघुतावाचक',
    'nominative': 'कर्ता कारक',
    'accusative': 'कर्म कारक',
    'genitive': 'संबंध कारक',
    'dative': 'संप्रदान कारक',
    'definite': 'निश्चित',
    'indefinite': 'अनिश्चित',
    'active': 'कर्तृवाच्य',
    'passive': 'कर्मवाच्य',
    'alternative': 'वैकल्पिक रूप',
  };

  @override
  String get shortcutReaderSection => 'किताबें और PDF पढ़ना';

  @override
  String get diagramBuilderTitleFlowchart => 'नया फ़्लोचार्ट';
  @override
  String get diagramBuilderTitleSequence => 'नया अनुक्रम आरेख';
  @override
  String get diagramBuilderTitlePie => 'नया पाई चार्ट';
  @override
  String get diagramBuilderTitleMindMap => 'नया माइंड मैप';
  @override
  String get diagramBuilderEditTitleMindMap => 'माइंड मैप संपादित करें';
  @override
  String diagramBuilderSummaryMindMap(int topics) =>
      'माइंड मैप। विषय: $topics।';
  @override
  String get diagramBuilderAddTopicUnder => 'इसके नीचे एक विषय जोड़ें';
  @override
  String get diagramBuilderAddTopicBeside => 'इसके बगल में एक विषय जोड़ें';
  @override
  String get diagramBuilderDeleteTopicTitle => 'यह विषय हटाएँ?';
  @override
  String diagramBuilderDeleteTopicBody(int count) =>
      'इसे हटाने पर इसके नीचे के विषय भी हट जाएँगे: $count।';
  @override
  String get diagramBuilderShapePlain => 'बिना रूपरेखा';
  @override
  String get diagramBuilderShapeCloud => 'बादल';
  @override
  String get diagramBuilderShapeBang => 'विस्फोट';
  @override
  String get diagramBuilderTitleGantt => 'नया गैंट चार्ट';
  @override
  String get diagramBuilderEditTitleGantt => 'गैंट चार्ट संपादित करें';
  @override
  String diagramBuilderSummaryGantt(int tasks) => 'गैंट चार्ट। कार्य: $tasks।';
  @override
  String get diagramBuilderEmptyGantt => 'चार्ट देखने के लिए एक कार्य जोड़ें।';
  @override
  String get diagramBuilderAddTask => 'कार्य';
  @override
  String get diagramBuilderAddTaskAfter => 'इसके बाद एक कार्य जोड़ें';
  @override
  String get diagramBuilderTaskStarts => 'आरंभ';
  @override
  String get diagramBuilderTaskEnds => 'समाप्ति';
  @override
  String get diagramBuilderTaskPrevious => 'जब पिछला समाप्त हो';
  @override
  String get diagramBuilderTaskOnDate => 'किसी तारीख को';
  @override
  String diagramBuilderTaskUntil(String name) => 'इसके आरंभ तक: $name';
  @override
  String get diagramBuilderTaskLasts => 'अवधि';
  @override
  String get diagramBuilderTaskHours => 'घंटे';
  @override
  String get diagramBuilderTaskMinutes => 'मिनट';
  @override
  String diagramBuilderTaskDateInvalid(String format) =>
      'इसे $format के रूप में लिखें';
  @override
  String get diagramBuilderTaskProgress => 'प्रगति';
  @override
  String get diagramBuilderTaskPlanned => 'नियोजित';
  @override
  String get diagramBuilderTaskActive => 'जारी';
  @override
  String get diagramBuilderTaskDone => 'पूर्ण';
  @override
  String get diagramBuilderTaskCritical => 'महत्वपूर्ण';
  @override
  String get diagramBuilderTaskMilestone => 'मील का पत्थर';
  @override
  String get diagramBuilderDaysOff => 'छुट्टी के दिन';
  @override
  String get diagramBuilderDayOff => 'तारीख';
  @override
  String get diagramBuilderAxisFormat => 'अक्ष पर तारीखें';
  @override
  String get diagramBuilderTitleTimeline => 'नई समयरेखा';
  @override
  String get diagramBuilderEditTitleTimeline => 'समयरेखा संपादित करें';
  @override
  String diagramBuilderSummaryTimeline(int periods, int events) =>
      'समयरेखा। अवधियाँ: $periods। घटनाएँ: $events।';
  @override
  String get diagramBuilderEmptyTimeline =>
      'समयरेखा देखने के लिए एक अवधि जोड़ें।';
  @override
  String get diagramBuilderAddPeriod => 'अवधि';
  @override
  String get diagramBuilderDeletePeriodTitle => 'यह अवधि हटाएँ?';
  @override
  String diagramBuilderDeletePeriodBody(int count) =>
      'इसे हटाने पर इसकी घटनाएँ भी हट जाएँगी: $count।';
  @override
  String get diagramBuilderTitleState => 'नया अवस्था आरेख';
  @override
  String get diagramBuilderEditTitleState => 'अवस्था आरेख संपादित करें';
  @override
  String diagramBuilderSummaryState(int states, int arrows) =>
      'अवस्था आरेख। अवस्थाएँ: $states। तीर: $arrows।';
  @override
  String get diagramBuilderEmptyState => 'आरेख देखने के लिए एक अवस्था जोड़ें।';
  @override
  String diagramBuilderStatesTab(int count) => 'अवस्थाएँ $count';
  @override
  String get diagramBuilderAddState => 'अवस्था';
  @override
  String get diagramBuilderAddStateAfter => 'इसके बाद एक अवस्था जोड़ें';
  @override
  String get diagramBuilderAddStateBeside => 'इसके बगल में एक अवस्था जोड़ें';
  @override
  String get diagramBuilderShapeStart => 'आरंभ';
  @override
  String get diagramBuilderShapeEnd => 'अंत';
  @override
  String get diagramBuilderShapeFork => 'विभाजन या मिलन';
  @override
  String get diagramBuilderNoStates =>
      'अभी कोई अवस्था नहीं है। नीचे एक जोड़ें।';
  @override
  String get diagramBuilderNoStateArrows =>
      'अभी कोई तीर नहीं है। तीर से दो अवस्थाओं को जोड़ें।';
  @override
  String get diagramBuilderDeleteStateTitle => 'यह अवस्था हटाएँ?';
  @override
  String diagramBuilderGroupStates(int count) => 'इसमें अवस्थाएँ: $count';
  @override
  String get diagramBuilderNoStateGroups =>
      'अभी कोई समूह नहीं है। समूह वह अवस्था है जिसमें दूसरी अवस्थाएँ होती हैं।';
  @override
  String diagramBuilderNoteOn(String name) => 'इस पर टिप्पणी: $name';
  @override
  String get diagramBuilderClose => 'बंद करें';
  @override
  String get diagramBuilderInsert => 'डालें';
  @override
  String get diagramBuilderDiscardTitle => 'इस आरेख को छोड़ दें?';
  @override
  String get diagramBuilderDiscardBody =>
      'यहाँ जो आपने बनाया है, वह अभी नोट में नहीं है।';
  @override
  String get diagramBuilderDiscard => 'छोड़ें';
  @override
  String get diagramBuilderKeepEditing => 'संपादन जारी रखें';
  @override
  String get diagramBuilderPreviewCaption =>
      'Niman द्वारा बनाया गया, जैसा नोट में दिखेगा';
  @override
  String get diagramBuilderMermaidText => 'Mermaid टेक्स्ट';
  @override
  String get diagramBuilderFit => 'दृश्य में फ़िट करें';
  @override
  String diagramBuilderSummaryFlowchart(int steps, int arrows) =>
      'फ़्लोचार्ट। चरण: $steps। तीर: $arrows।';
  @override
  String diagramBuilderSummarySequence(int participants, int items) =>
      'अनुक्रम आरेख। प्रतिभागी: $participants। संदेश और नोट: $items।';
  @override
  String diagramBuilderSummaryPie(int slices) => 'पाई चार्ट। हिस्से: $slices।';
  @override
  String get diagramBuilderEmptyFlowchart =>
      'फ़्लोचार्ट देखने के लिए एक चरण जोड़ें।';
  @override
  String get diagramBuilderEmptySequence =>
      'आरेख देखने के लिए एक प्रतिभागी जोड़ें।';
  @override
  String get diagramBuilderEmptyPie =>
      'पाई देखने के लिए शून्य से ऊपर मान वाला एक हिस्सा जोड़ें।';
  @override
  String get diagramBuilderCannotDraw => 'इसे अभी नहीं बनाया जा सकता।';
  @override
  String get diagramBuilderMore => 'और क्रियाएँ';
  @override
  String get diagramBuilderDragHandle => 'क्रम बदलने के लिए खींचें';
  @override
  String get diagramBuilderLabel => 'लेबल';
  @override
  String get diagramBuilderText => 'टेक्स्ट';
  @override
  String get diagramBuilderFrom => 'से';
  @override
  String get diagramBuilderTo => 'तक';
  @override
  String get diagramBuilderTitle => 'शीर्षक';
  @override
  String get diagramBuilderShowValues => 'मान दिखाएँ';
  @override
  String get diagramBuilderSlices => 'हिस्से';
  @override
  String diagramBuilderTotal(String total) => 'कुल $total';
  @override
  String get diagramBuilderAddSlice => 'हिस्सा';
  @override
  String get diagramBuilderValue => 'मान';
  @override
  String get diagramBuilderValueDown => 'मान घटाएँ';
  @override
  String get diagramBuilderValueUp => 'मान बढ़ाएँ';
  @override
  String get diagramBuilderValueInvalid => 'शून्य से बड़ी संख्या डालें';
  @override
  String get diagramBuilderDirection => 'दिशा';
  @override
  String get diagramBuilderDirectionDown => 'नीचे';
  @override
  String get diagramBuilderDirectionRight => 'दाएँ';
  @override
  String get diagramBuilderDirectionUp => 'ऊपर';
  @override
  String get diagramBuilderDirectionLeft => 'बाएँ';
  @override
  String diagramBuilderStepsTab(int count) => 'चरण $count';
  @override
  String diagramBuilderArrowsTab(int count) => 'तीर $count';
  @override
  String get diagramBuilderAddStep => 'चरण';
  @override
  String get diagramBuilderAddChoice => 'विकल्प';
  @override
  String get diagramBuilderAddArrow => 'तीर';
  @override
  String get diagramBuilderShape => 'आकार';
  @override
  String get diagramBuilderShapeBox => 'बॉक्स';
  @override
  String get diagramBuilderShapeRounded => 'गोल कोनों वाला बॉक्स';
  @override
  String get diagramBuilderShapePill => 'कैप्सूल';
  @override
  String get diagramBuilderShapeChoice => 'विकल्प';
  @override
  String get diagramBuilderShapeCircle => 'वृत्त';
  @override
  String get diagramBuilderNoSteps => 'अभी कोई चरण नहीं है। नीचे से जोड़ें।';
  @override
  String get diagramBuilderNoArrows =>
      'अभी कोई तीर नहीं है। तीर से दो चरणों को जोड़ें।';
  @override
  String get diagramBuilderDeleteStepTitle => 'यह चरण हटाएँ?';
  @override
  String diagramBuilderDeleteStepBody(int arrows) =>
      'इसे हटाने पर इससे जुड़े तीर भी हट जाएँगे: $arrows।';
  @override
  String get diagramBuilderEdit => 'संपादित करें';
  @override
  String get diagramBuilderNewArrow => 'नया तीर';
  @override
  String get diagramBuilderEditArrow => 'तीर संपादित करें';
  @override
  String get diagramBuilderSwap => 'से और तक की अदला-बदली करें';
  @override
  String get diagramBuilderLine => 'रेखा';
  @override
  String get diagramBuilderLineSolid => 'ठोस';
  @override
  String get diagramBuilderLineDotted => 'बिंदीदार';
  @override
  String get diagramBuilderLineThick => 'मोटी';
  @override
  String get diagramBuilderLineHidden => 'छिपी';
  @override
  String get diagramBuilderEnds => 'सिरे';
  @override
  String get diagramBuilderEndsArrow => 'तीर';
  @override
  String get diagramBuilderEndsBoth => 'दोनों ओर';
  @override
  String get diagramBuilderEndsNone => 'कोई नहीं';
  @override
  String get diagramBuilderEndsCircle => 'वृत्त';
  @override
  String get diagramBuilderEndsCross => 'क्रॉस';
  @override
  String get diagramBuilderArrowAdd => 'तीर जोड़ें';
  @override
  String get diagramBuilderArrowSave => 'सहेजें';
  @override
  String get diagramBuilderAddAfter => 'इसके बाद एक चरण जोड़ें';
  @override
  String get diagramBuilderAddBeside => 'इसके बगल में एक चरण जोड़ें';

  @override
  String get diagramBuilderDrawingTab => 'चित्र';

  @override
  String get diagramBuilderListTab => 'सूची';

  @override
  String get diagramBuilderDragToConnect => 'जोड़ने के लिए खींचें';

  @override
  String get diagramBuilderAddParticipantAfter =>
      'इसके बाद एक प्रतिभागी जोड़ें';
  @override
  String get diagramBuilderShapeDoubleCircle => 'दोहरा वृत्त';
  @override
  String get diagramBuilderShapeSubroutine => 'उप-प्रक्रिया';
  @override
  String get diagramBuilderShapeDatabase => 'डेटाबेस';
  @override
  String get diagramBuilderShapeHexagon => 'षट्भुज';
  @override
  String get diagramBuilderShapeFlag => 'झंडा';
  @override
  String get diagramBuilderShapeParallelogram => 'दाएँ झुका समांतर चतुर्भुज';
  @override
  String get diagramBuilderShapeParallelogramAlt => 'बाएँ झुका समांतर चतुर्भुज';
  @override
  String get diagramBuilderShapeTrapezoid => 'समलंब';
  @override
  String get diagramBuilderShapeTrapezoidAlt => 'उल्टा समलंब';
  @override
  String get diagramBuilderColour => 'रंग';
  @override
  String get diagramBuilderColourNone => 'कोई नहीं';
  @override
  String get diagramBuilderColourGrey => 'स्लेटी';
  @override
  String get diagramBuilderColourRed => 'लाल';
  @override
  String get diagramBuilderColourOrange => 'नारंगी';
  @override
  String get diagramBuilderColourYellow => 'पीला';
  @override
  String get diagramBuilderColourGreen => 'हरा';
  @override
  String get diagramBuilderColourTeal => 'नीला-हरा';
  @override
  String get diagramBuilderColourBlue => 'नीला';
  @override
  String get diagramBuilderColourPurple => 'बैंगनी';
  @override
  String get diagramBuilderColourOther => 'अन्य…';
  @override
  String get diagramBuilderColourCustom => 'कस्टम';
  @override
  String diagramBuilderColourClass(String name) => 'क्लास: $name';
  @override
  String diagramBuilderGroupsTab(int count) => 'समूह $count';
  @override
  String get diagramBuilderGroup => 'समूह';
  @override
  String get diagramBuilderGroupNone => 'कोई समूह नहीं';
  @override
  String get diagramBuilderGroupNew => 'नया समूह';
  @override
  String diagramBuilderGroupSteps(int count) => 'इसमें चरण: $count';
  @override
  String get diagramBuilderNoGroups =>
      'अभी कोई समूह नहीं है। समूह कुछ चरणों के चारों ओर शीर्षक वाला फ़्रेम '
      'होता है।';
  @override
  String get diagramBuilderDirectionAsChart => 'आरेख जैसी';
  @override
  String get diagramBuilderRemoveGroupTitle => 'यह समूह हटाएँ?';
  @override
  String diagramBuilderRemoveGroupBody(int arrows) =>
      'इसके अंदर की चीज़ें बनी रहेंगी। समूह से जुड़े तीर भी हट जाएँगे: '
      '$arrows।';
  @override
  String get diagramBuilderEmptyGroupTitle => 'कुछ तीर हटाएँ?';
  @override
  String diagramBuilderEmptyGroupBody(int arrows) =>
      'तीर न तो खाली समूह को छू सकता है और न ही किसी समूह को उसके भीतर की '
      'चीज़ से जोड़ सकता है। हटाए जाने वाले तीर: $arrows।';
  @override
  String get diagramBuilderKept => 'जैसा लिखा है वैसा ही रखा गया';
  @override
  String diagramBuilderKeptAfter(String name) => 'इसके बाद: $name';
  @override
  String get diagramBuilderKeptAtStart => 'शुरुआत में';
  @override
  String get diagramBuilderBlock => 'ब्लॉक';
  @override
  String get diagramBuilderBlockAlt => 'विकल्प';
  @override
  String get diagramBuilderBlockOpt => 'वैकल्पिक';
  @override
  String get diagramBuilderBlockLoop => 'लूप';
  @override
  String get diagramBuilderBlockPar => 'समानांतर';
  @override
  String get diagramBuilderBlockCritical => 'महत्वपूर्ण';
  @override
  String get diagramBuilderBlockBreak => 'रुकावट';
  @override
  String get diagramBuilderBlockRect => 'रंगीन पृष्ठभूमि';
  @override
  String get diagramBuilderBlockSection => 'अनुभाग';
  @override
  String get diagramBuilderBlockAddSection => 'अनुभाग जोड़ें';
  @override
  String diagramBuilderBlockEnd(String block) => 'ब्लॉक का अंत: $block';
  @override
  String get diagramBuilderBlockWrap => 'ब्लॉक में रखें';
  @override
  String get diagramBuilderActivationStart => 'सक्रिय होता है';
  @override
  String get diagramBuilderActivationEnd => 'अब सक्रिय नहीं';
  @override
  String get diagramBuilderActivity => 'सक्रियता';
  @override
  String get diagramBuilderActivityNone => 'कोई बदलाव नहीं';
  @override
  String get diagramBuilderActivityReceiver => 'पाने वाला सक्रिय होता है';
  @override
  String get diagramBuilderActivitySender => 'भेजने वाला अब सक्रिय नहीं';
  @override
  String get diagramBuilderActivityStray =>
      'यह यहाँ सक्रिय नहीं था, इसलिए दूसरे Mermaid ऐप इस आरेख को स्वीकार नहीं '
      'करते।';
  @override
  String get diagramBuilderNumbering => 'संदेश संख्याएँ';
  @override
  String get diagramBuilderNumberingOn => 'यहाँ से दिखाएँ';
  @override
  String get diagramBuilderNumberingOff => 'यहाँ से छिपाएँ';
  @override
  String get diagramBuilderNumberingStart => 'पहली संख्या';
  @override
  String get diagramBuilderNumberingStep => 'हर बार बढ़त';
  @override
  String get diagramBuilderBox => 'फ़्रेम';
  @override
  String get diagramBuilderBoxNone => 'कोई फ़्रेम नहीं';
  @override
  String get diagramBuilderBoxNew => 'नया फ़्रेम';
  @override
  String get diagramBuilderParticipants => 'कौन भाग ले रहा है';
  @override
  String get diagramBuilderParticipant => 'प्रतिभागी';
  @override
  String get diagramBuilderActor => 'एक्टर';
  @override
  String get diagramBuilderName => 'नाम';
  @override
  String get diagramBuilderMoveLeft => 'बाएँ ले जाएँ';
  @override
  String get diagramBuilderMoveRight => 'दाएँ ले जाएँ';
  @override
  String get diagramBuilderRemoveParticipantTitle => 'इस प्रतिभागी को हटाएँ?';
  @override
  String diagramBuilderRemoveParticipantBody(int count) =>
      'इसे हटाने पर इसका नाम लेने वाले संदेश और नोट भी हट जाएँगे: $count।';
  @override
  String get diagramBuilderRemove => 'हटाएँ';
  @override
  String get diagramBuilderMessages => 'संदेश, क्रम से';
  @override
  String get diagramBuilderNoMessages => 'अभी कोई संदेश नहीं है।';
  @override
  String get diagramBuilderAddMessage => 'संदेश';
  @override
  String get diagramBuilderAddNote => 'नोट';
  @override
  String get diagramBuilderReply => 'उत्तर';
  @override
  String get diagramBuilderMessageKind => 'तीर की शैली';
  @override
  String get diagramBuilderMsgRequest => 'अनुरोध';
  @override
  String get diagramBuilderMsgLine => 'रेखा';
  @override
  String get diagramBuilderMsgDashedLine => 'डैश रेखा';
  @override
  String get diagramBuilderMsgCross => 'क्रॉस';
  @override
  String get diagramBuilderMsgDashedCross => 'डैश क्रॉस';
  @override
  String get diagramBuilderMsgAsync => 'असिंक्रोनस';
  @override
  String get diagramBuilderMsgDashedAsync => 'डैश असिंक्रोनस';
  @override
  String get diagramBuilderNotePlacement => 'कहाँ';
  @override
  String get diagramBuilderNoteLeft => 'के बाएँ';
  @override
  String get diagramBuilderNoteRight => 'के दाएँ';
  @override
  String get diagramBuilderNoteOver => 'के ऊपर';
  @override
  String get diagramBuilderNoteAcross => 'तक';
  @override
  String get diagramBuilderNoteAcrossNone => 'सिर्फ़ एक';

  @override
  String get diagramBuilderEditTitleFlowchart => 'फ़्लोचार्ट संपादित करें';
  @override
  String get diagramBuilderEditTitleSequence => 'अनुक्रम आरेख संपादित करें';
  @override
  String get diagramBuilderEditTitlePie => 'पाई चार्ट संपादित करें';
  @override
  String get diagramBuilderSave => 'सहेजें';
  @override
  String get diagramEdit => 'आरेख संपादित करें';
  @override
  String get diagramEditAsText => 'टेक्स्ट के रूप में संपादित करें';
  @override
  String get diagramSaveImage => 'छवि के रूप में सहेजें';
  @override
  String get diagramRefusedTitle => 'इस आरेख को यहाँ संपादित नहीं किया जा सकता';
  @override
  String diagramRefusedLine(int line, String reason) => 'पंक्ति $line: $reason';
  @override
  String get diagramRefusedTooLarge =>
      'इस आरेख में इतनी ज़्यादा पंक्तियाँ हैं कि इसे यहाँ आराम से संपादित नहीं '
      'किया जा सकता। इसे टेक्स्ट के रूप में संपादित करें।';
  @override
  String get diagramRefusedNested =>
      'यह आरेख किसी उद्धरण या सूची के अंदर है, जहाँ संपादक नहीं पहुँच सकता। '
      'इसे टेक्स्ट के रूप में संपादित करें।';
  @override
  String get diagramChangedTitle => 'आरेख बदल गया';
  @override
  String get diagramChangedBody =>
      'नोट में मौजूद आरेख वह नहीं है जो आपने खोला था: इस बीच उसे बदल दिया गया। '
      'सहेजने पर वह बदलाव मिट जाएगा।';
  @override
  String get diagramChangedAddBelow => 'नए आरेख के रूप में नीचे जोड़ें';
  @override
  String get diagramIssueComment =>
      'इसमें एक टिप्पणी है (%% से शुरू होने वाली पंक्ति)।';
  @override
  String get diagramIssueDirective => 'इसमें %%{ }%% निर्देश है।';
  @override
  String get diagramIssueFrontMatter => 'इसमें फ़्रंट मैटर ब्लॉक है (---)।';
  @override
  String get diagramIssueStyling =>
      'इसमें ऐसी स्टाइल पंक्ति है जिसे संपादक उस चीज़ से नहीं जोड़ सकता जिस '
      'पर वह लागू होती है (class या linkStyle)।';
  @override
  String get diagramIssueSubgraph =>
      'इसमें ऐसा subgraph है जिसे संपादक नहीं रख सकता: पहले से इस्तेमाल हुए '
      'नाम वाला, खाली जिस तक तीर जाता है, या किसी भी subgraph के बाहर की दिशा।';
  @override
  String get diagramIssueBlock =>
      'इसमें ऐसा else, and, option या end है जो अपने ब्लॉक से मेल नहीं खाता।';
  @override
  String get diagramIssueGroup =>
      'इसमें ऐसा box है जो खाली है, या जिसमें साथ-साथ रखे प्रतिभागियों के '
      'अलावा भी कुछ है।';
  @override
  String get diagramIssueLifeline =>
      'कोई प्रतिभागी बीच में बनाया या हटाया जाता है (create या destroy)।';
  @override
  String get diagramIssueMetadata =>
      'इसमें एक्सेसिबिलिटी टेक्स्ट है, जिसे संपादक सहेजकर नहीं रखता।';
  @override
  String get diagramIssueEdge =>
      'किसी तीर को ऐसी शैली में लिखा गया है जो संपादक में उपलब्ध नहीं है।';
  @override
  String get diagramIssueRepeatedDefinition =>
      'कोई चीज़ दो बार, दो अलग तरीकों से परिभाषित है।';
  @override
  String get diagramIssueMessageArrow =>
      'कोई संदेश ऐसे तीर का उपयोग करता है जो संपादक में उपलब्ध नहीं है।';
  @override
  String get diagramIssueNotePlacement =>
      'कोई नोट प्रतिभागियों पर ऐसे ढंग से रखा है जो संपादक में उपलब्ध नहीं है।';
  @override
  String get diagramIssueIdentifier =>
      'किसी आईडी को वैसा का वैसा नहीं रखा जा सकता।';
  @override
  String get diagramIssueValue =>
      'किसी हिस्से का मान शून्य से ज़्यादा नहीं है।';
  @override
  String get diagramIssueUnknownStatement => 'संपादक इस कथन को नहीं पहचानता।';
  @override
  String get diagramIssueSyntaxError => 'Mermaid इस पंक्ति को पढ़ नहीं सकता।';
  @override
  String get diagramIssueWrongKind =>
      'इस प्रकार के आरेख के लिए कोई फ़ॉर्म नहीं है।';
  @override
  String get diagramIssueNotEquivalent =>
      'संपादक इस आरेख को ठीक वैसा ही वापस नहीं लिख सका जैसा वह बना है।';
  @override
  String get commandNeedDiagramAtCaret =>
      'पाई चार्ट, फ़्लोचार्ट या अनुक्रम आरेख में कर्सर आवश्यक है';
  @override
  String get commandNeedReadsAloud => 'ऐसा डिवाइस चाहिए जो ज़ोर से पढ़ सके';

  // Comics (#1420).
  @override
  String comicPageOf(int page, int pages, int percent) =>
      'पन्ना $page/$pages · $percent%';
  @override
  String comicPagesOf(int first, int last, int pages, int percent) =>
      'पन्ने $first–$last/$pages · $percent%';
  @override
  String get comicLookTitle => 'कॉमिक्स का रूप';
  @override
  String get comicMoreTooltip => 'इस कॉमिक के लिए और';
  @override
  String get comicProgressHint =>
      'किसी पन्ने पर जाने के लिए टैप करें या खींचें';
  @override
  String get comicAppliesTo => 'इन पर लागू';
  @override
  String get comicScopeThis => 'यह कॉमिक';
  @override
  String get comicScopeLibrary => 'इस लाइब्रेरी के सभी कॉमिक्स';
  @override
  String get comicScopeDevice => 'बाहर से खोले गए सभी कॉमिक्स';
  @override
  String comicScopeThisHint(String name) =>
      '$name: ये चुनाव केवल यहीं लागू होते हैं।';
  @override
  String get comicScopeLibraryHint =>
      'इस लाइब्रेरी के हर कॉमिक की शुरुआती सेटिंग।';
  @override
  String get comicScopeDeviceHint =>
      'लाइब्रेरी के बाहर से खोले गए हर कॉमिक की, इस डिवाइस पर, शुरुआती सेटिंग।';
  @override
  String get comicModeTitle => 'पढ़ना';
  @override
  String get comicModePages => 'एक बार में एक पृष्ठ';
  @override
  String get comicModeStream => 'लगातार स्ट्रीम';
  @override
  String get comicWidthTitle => 'पृष्ठों की चौड़ाई';
  @override
  String get comicWidthAutomatic => 'स्वचालित';
  @override
  String get comicWidthCustom => 'कस्टम';
  @override
  String get comicWidthWindow => 'पूरी विंडो';
  @override
  String get comicWidthHint =>
      'इससे संकरी स्क्रीन पर पृष्ठ उसे पूरा भर देते हैं।';
  @override
  String get comicAxisTitle => 'पृष्ठ पलटना';
  @override
  String get comicAxisHorizontal => 'क्षैतिज';
  @override
  String get comicAxisVertical => 'ऊर्ध्वाधर';
  @override
  String get comicDirectionTitle => 'दिशा';
  @override
  String get comicDirectionLtr => 'बाएँ से दाएँ';
  @override
  String get comicDirectionRtl => 'दाएँ से बाएँ';
  @override
  String get comicSpreadsTitle => 'दो-पृष्ठ स्प्रेड';
  @override
  String get comicSpreadsNever => 'कभी नहीं';
  @override
  String get comicSpreadsWide => 'चौड़ी स्क्रीन पर';
  @override
  String get comicSpreadsAlways => 'हमेशा';
  @override
  String get comicCoverAloneTitle => 'कवर अकेला';
  @override
  String get comicCoverAloneHint =>
      'यदि दोहरे पृष्ठ मेल न खाएँ तो जोड़ियों को एक पृष्ठ खिसकाता है।';
  @override
  String get comicRecognisedManga => 'ComicInfo से मंगा के रूप में पहचाना गया';
  @override
  String get comicRecognisedWebtoon => 'वेबटून के रूप में पहचाना गया';
  @override
  String get comicRecognisedStrips => 'इसके पृष्ठ लंबी पट्टियाँ हैं';
  @override
  String get comicUseLibraryLook => 'लाइब्रेरी का रूप इस्तेमाल करें';
  @override
  String get comicUseDeviceLook =>
      'बाहर से खोले गए कॉमिक्स का रूप इस्तेमाल करें';
  @override
  String get comicLookSubtitle => 'पृष्ठ या स्ट्रीम, दिशा, थीम';
  @override
  String comicPageLabel(int page) => 'पृष्ठ $page';
  @override
  String get comicCopyAreaLink => 'इस क्षेत्र का लिंक कॉपी करें';
  @override
  String get annotationPictureHint =>
      'चित्र नोट में जाता है, अनुलग्नक फ़ोल्डर में सहेजा '
      'जाता है, और यहाँ लौटने वाले लिंक के साथ।';
  @override
  String get annotationPictureFailed =>
      'इस एनोटेशन के लिए चित्र नहीं बनाया जा सका।';

  // Shelf and catalogs (#1523).
  @override
  String get shelfCatalogs => 'कैटलॉग';
  @override
  String get shelfYourLibrary => 'आपकी लाइब्रेरी';
  @override
  String get featureOffCatalogs => 'बंद: केवल लाइब्रेरी की अपनी किताबें';
  @override
  String get shelfAddCatalog => 'कैटलॉग जोड़ें';
  @override
  String get shelfNoCatalogs =>
      'अभी कोई कैटलॉग नहीं है। उसकी किताबें देखने के लिए एक जोड़ें।';
  @override
  String get catalogEdit => 'संपादित करें';
  @override
  String get catalogEditTitle => 'कैटलॉग संपादित करें';
  @override
  String get catalogRemove => 'हटाएँ';
  @override
  String catalogRemoveTitle(String name) => '“$name” हटाएँ?';
  @override
  String get catalogRemoveBody =>
      'कैटलॉग हर डिवाइस पर लाइब्रेरी से हटेगा और उसका पासवर्ड इस डिवाइस से। '
      'पहले से डाउनलोड की गई किताबें बनी रहेंगी।';
  @override
  String get catalogAddressLabel => 'कैटलॉग का पता';
  @override
  String get catalogName => 'नाम';
  @override
  String get catalogPasswordNote =>
      'पासवर्ड इसी डिवाइस पर, सिस्टम के सुरक्षित स्टोरेज में रहता है। कैटलॉग '
      'का नाम, पता और उपयोगकर्ता लाइब्रेरी के साथ जाते हैं: दूसरे डिवाइस केवल '
      'पासवर्ड पूछते हैं।';
  @override
  String get catalogTry => 'आज़माएँ';
  @override
  String get catalogAdd => 'जोड़ें';
  @override
  String get catalogPlainWarning =>
      'पता http:// है: पासवर्ड और किताबें बिना एन्क्रिप्शन के जाती हैं। घर के '
      'नेटवर्क या VPN पर यह ठीक है।';
  @override
  String catalogFound(String title) => 'OPDS कैटलॉग “$title”।';
  @override
  String catalogFoundAccount(String title) =>
      'OPDS कैटलॉग “$title”। यह उपयोगकर्ता और पासवर्ड माँगता है।';
  @override
  String get catalogNeedsCredentials =>
      'कैटलॉग उपयोगकर्ता और पासवर्ड माँगता है।';
  @override
  String get catalogCredentialsRefused =>
      'कैटलॉग ने यह उपयोगकर्ता और पासवर्ड स्वीकार नहीं किया।';
  @override
  String get catalogNotOpds =>
      'यह पता जवाब देता है, पर OPDS कैटलॉग के साथ नहीं।';
  @override
  String get catalogNotFound => 'इस पते पर कुछ नहीं है।';
  @override
  String get catalogUnreachable => 'कैटलॉग तक पहुँचा नहीं जा सका।';
  @override
  String get catalogAddressEmpty => 'कैटलॉग का पता लिखें।';
  @override
  String get catalogAddressScheme =>
      'पता http:// या https:// से शुरू होना चाहिए।';
  @override
  String get catalogAddressCredentials =>
      'पते में उपयोगकर्ता और पासवर्ड न लिखें: उनके लिए अलग फ़ील्ड हैं।';
  @override
  String get catalogAddressInvalid => 'यह वेब पता नहीं है।';
  @override
  String catalogPasswordTitle(String name) => '“$name” का पासवर्ड';
  @override
  String catalogPasswordPrompt(String user) =>
      'इस डिवाइस पर $user का पासवर्ड अभी नहीं है। वह यहीं, सिस्टम के सुरक्षित '
      'स्टोरेज में रहेगा।';
  @override
  String get catalogEnterPassword => 'पासवर्ड दर्ज करें';
  @override
  String get catalogBack => 'वापस';
  @override
  String get catalogSearchHint => 'इस कैटलॉग में खोजें';
  @override
  String get catalogEmpty => 'यहाँ कुछ नहीं है।';
  @override
  String get catalogMoreFailed => 'अगला पृष्ठ लोड नहीं हो सका।';
  @override
  String get catalogStateDrm => 'DRM से सुरक्षित: Niman इसे नहीं खोल सकता';
  @override
  String get catalogStateNoFormat => 'कोई फ़ॉर्मैट नहीं जिसे Niman खोल सके';
  @override
  String catalogDownloading(String percent) => 'डाउनलोड हो रहा है $percent%';
  @override
  String get catalogDownloadingUnknown => 'डाउनलोड हो रहा है…';
  @override
  String get catalogFormats => 'फ़ॉर्मैट';
  @override
  String get catalogFormatNoOpen => 'Niman में नहीं खुलता';
  @override
  String catalogFromCatalog(String name) => 'कैटलॉग $name से';
  @override
  String get catalogDownloadIntoLibrary => 'लाइब्रेरी में डाउनलोड करें';
  @override
  String get tabShelf => 'किताबें';
  @override
  String get shelfInLibrary => 'लाइब्रेरी में';
  @override
  String shelfFromCatalog(String name) => '$name से';
  @override
  String get shelfFromACatalog => 'किसी कैटलॉग से';
  @override
  String get shelfReading => 'पढ़ रहे हैं';
  @override
  String get shelfAll => 'सभी';
  @override
  String get shelfFound => 'मिलीं';
  @override
  String get shelfUnread => 'अनपढ़ी';
  @override
  String get shelfRead => 'पढ़ी हुईं';
  @override
  String get shelfComics => 'कॉमिक्स';
  @override
  String get shelfKind => 'फ़ॉर्मैट';
  @override
  String get shelfState => 'पढ़ने की स्थिति';
  @override
  String get shelfRating => 'रेटिंग';
  @override
  String get shelfRatingAny => 'कोई भी रेटिंग';
  @override
  String get shelfRated => 'रेटिंग वाली';
  @override
  String get shelfUnrated => 'बिना रेटिंग की';
  @override
  String shelfStarsAtLeast(int stars) => '$stars या अधिक स्टार';
  @override
  String shelfStars(int stars) => '5 में से $stars स्टार';

  @override
  String shelfChapters(int count) => '$count अध्याय';
  @override
  String get shelfWithReview => 'समीक्षा के साथ';
  @override
  String get shelfWithHighlights => 'हाइलाइट के साथ';
  @override
  String get shelfOrigin => 'स्रोत';
  @override
  String get shelfOriginAny => 'कोई भी स्रोत';
  @override
  String get shelfInFolderOnly => 'केवल फ़ोल्डर में';
  @override
  String get shelfAuthor => 'लेखक';
  @override
  String get shelfAuthorAny => 'कोई भी लेखक';
  @override
  String get shelfSeries => 'श्रृंखला';
  @override
  String get shelfSeriesAny => 'कोई भी श्रृंखला';
  @override
  String get shelfFindName => 'नाम खोजें';
  @override
  String get shelfYourRating => 'आपकी रेटिंग';
  @override
  String get shelfRatingHint =>
      'रेटिंग हटाने के लिए चुने हुए तारे पर फिर से टैप करें';
  @override
  String get shelfReview => 'समीक्षा';
  @override
  String get shelfReviewHint => 'आपको यह कैसी लगी?';
  @override
  String get shelfReviewWhere =>
      'पुस्तक के टिप्पणी नोट की शुरुआत में रखी जाती है';
  @override
  String shelfReadOn(String date) => '$date को पढ़ी';
  @override
  String get shelfMarkRead => 'पढ़ी हुई चिह्नित करें';
  @override
  String get shelfMarkUnread => 'बिना पढ़ी चिह्नित करें';
  @override
  String get shelfReadAgain => 'शुरुआत से फिर पढ़ें';
  @override
  String get shelfBookDetails => 'पुस्तक के बारे में';
  @override
  String get shelfVerdictFailed => 'पुस्तक का नोट लिखा नहीं जा सका';
  @override
  String get shelfSaveCopy => 'एक प्रति सहेजें…';
  @override
  String shelfBatchFailed(int failed, int total) =>
      '$total में से $failed पुस्तकों के लिए विफल';
  @override
  String get shelfTrashOff =>
      'ट्रैश बंद है: यहाँ हटाई गई पुस्तक वापस नहीं लाई जा सकेगी';
  @override
  String get shelfOpenPlace => 'स्थान खोलें';
  @override
  String get shelfSearch => 'किताबों में खोजें';
  @override
  String get shelfSearchHint => 'शीर्षक या लेखक';
  @override
  String get shelfSort => 'क्रमबद्ध करें';
  @override
  String get shelfSortLastRead => 'पिछली बार पढ़ी';
  @override
  String get shelfSortUnread => 'पहले अनपढ़ी';
  @override
  String get shelfSortTitle => 'शीर्षक';
  @override
  String get shelfSortAdded => 'जोड़ने की तारीख़';
  @override
  String get shelfSortChapters => 'अध्याय';
  @override
  String get shelfFilters => 'फ़िल्टर';
  @override
  String get shelfClearFilters => 'फ़िल्टर हटाएँ';
  @override
  String get shelfNoBooks =>
      'अभी कोई किताब नहीं। लाइब्रेरी की EPUB, PDF और कॉमिक्स यहाँ दिखती हैं।';
  @override
  String get shelfNoMatch => 'कोई भी किताब इन फ़िल्टर से मेल नहीं खाती।';
  @override
  String get shelfLoadFailed => 'किताबें पढ़ी नहीं जा सकीं।';
  @override
  String get catalogStorageFull => 'इस डिवाइस में जगह नहीं बची है।';
  @override
  String get catalogStorageFailed =>
      'लाइब्रेरी के फ़ोल्डर में लिखा नहीं जा सकता।';
  @override
  String get catalogDownloadNotBook => 'कैटलॉग ने किताब नहीं भेजी।';
  @override
  String catalogDownloadFailed(String title, String reason) =>
      '“$title” डाउनलोड नहीं हुई। $reason';
  @override
  String get booksFolderDefault => 'किताबें';
  @override
  String get unknownAuthorFolder => 'अज्ञात लेखक';
  @override
  String get catalogDownloadFolderTitle => 'डाउनलोड फ़ोल्डर';
  @override
  String get catalogDownloadFolderHint =>
      'किताबें यहीं जाती हैं, हर लेखक का एक फ़ोल्डर।';
  @override
  String get catalogReadOnline => 'ऑनलाइन पढ़ें';
  @override
  String get catalogPageNotPicture => 'कैटलॉग ने चित्र नहीं भेजा।';
  @override
  String get catalogPagesNotListed =>
      'कैटलॉग ने इस कॉमिक के पन्नों की सूची नहीं भेजी।';
  @override
  String get catalogPublicTitle => 'सार्वजनिक कैटलॉग';
  @override
  String get catalogPublicAdded => 'जोड़ा गया';
  @override
  String get catalogPublicGutenberg =>
      'सार्वजनिक डोमेन की मुफ़्त किताबें, कई भाषाओं में';
  @override
  String get catalogPublicTextos => 'साहित्य के मुफ़्त क्लासिक, स्पेनिश में';
  @override
  String get catalogPublicWolneLektury =>
      'मुफ़्त पोलिश साहित्य और स्कूली पठन सामग्री';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertFormat => 'फ़ॉर्मैट';
  @override
  String get convertHow => 'कैसे';
  @override
  String get convertWhere => 'कहाँ';
  @override
  String get convertHowBooks => 'किताबों के लिए कैसे';
  @override
  String get convertHowFile => 'हर नोट के लिए एक फ़ाइल';
  @override
  String get convertHowFileDetail => 'सबफ़ोल्डर वैसे ही रहते हैं';
  @override
  String get convertHowBook => 'एक किताब';
  @override
  String get convertHowBookDetail => 'हर नोट एक अध्याय है';
  @override
  String get convertHowZip => 'सब कुछ एक ज़िप में';
  @override
  String get convertHowZipDetail => 'भेजने के लिए एक ही फ़ाइल';
  @override
  String get convertHowOnePdf => 'एक PDF';
  @override
  String get convertHowOnePdfDetail => 'हर नोट नए पृष्ठ पर, पहले विषय-सूची';
  @override
  String get convertReasonPdfTooLarge =>
      'नोट एक PDF के लिए बहुत बड़े हैं। ज़िप बनाएँ।';
  @override
  String get convertPerChapterBooks => 'हर किताब के लिए एक फ़ोल्डर';
  @override
  String get convertWhereOutsideFiles => 'नए फ़ोल्डर में, आपकी चुनी जगह पर';
  @override
  String get convertWhereOutsideMixed =>
      'सिर्फ़ नोट की फ़ाइलें; किताबें और वेब पेज लाइब्रेरी में नोट बन जाते हैं';
  @override
  String convertWhereLibraryAt(String folder) =>
      '$folder में · बदलने के लिए टैप करें';
  @override
  String get convertWhereBeside => 'मूल फ़ाइलों के बगल में';
  @override
  String get convertWhereBesideDetail => 'हर नतीजा उसकी फ़ाइल के बगल में';
  @override
  String convertLeftOut(String names) => 'बदलने को कुछ नहीं, छोड़ा गया: $names';
  @override
  String convertKindNotes(int n) => 'नोट: $n';
  @override
  String convertKindBooks(int n) => 'किताबें: $n';
  @override
  String convertKindPages(int n) => 'वेब पेज: $n';
  @override
  String get convertOriginalsStay => 'मूल फ़ाइलें जहाँ हैं वहीं रहती हैं।';
  @override
  String get convertCounting => 'नोट गिने जा रहे हैं…';
  @override
  String get convertNoNotes => 'यहाँ बदलने के लिए कोई नोट नहीं है।';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertReasonUnreadable => 'फ़ाइल पढ़ी नहीं जा सकी।';
  @override
  String get convertReasonPrint => 'पेज प्रिंट नहीं हो सका।';
  @override
  String get convertReasonOther => 'इस फ़ाइल में कुछ गड़बड़ हो गई।';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertStop => 'रोकें';
  @override
  String get convertStopping => 'रोका जा रहा है…';
  @override
  String get convertPaused => 'ऐप के बैकग्राउंड में रहने तक रुका हुआ';
  @override
  String get convertPreparing => 'तैयारी हो रही है…';
  @override
  String get convertBusy => 'दूसरा रूपांतरण पहले से चल रहा है।';
  @override
  String get convertReportDone => 'रूपांतरण पूरा हुआ';
  @override
  String get convertReportProblems => 'कुछ फ़ाइलें नहीं बदली जा सकीं';
  @override
  String get convertReportStopped => 'रूपांतरण रोका गया';
  @override
  String get convertReportNone => 'कुछ भी नहीं बदला गया';
  @override
  String convertReportConverted(int n) => 'बदली गईं: $n';
  @override
  String convertReportIn(String place) => 'यहाँ: $place';
  @override
  String convertReportFailed(int n) => 'नहीं बदली गईं: $n';
  @override
  String convertReportNotReached(int n) => 'शुरू नहीं हुईं: $n';
  @override
  String get convertReportDiskFull =>
      'डिस्क भर गई है, इसलिए बाकी नहीं बदली गईं।';
  @override
  String get convertReportNoEngine =>
      'PDF प्रिंटर गायब हो गया, इसलिए बाकी नहीं बदली गईं।';
  @override
  String get convertClose => 'बंद करें';
  @override
  String get convertNeedsLibrary => 'फ़ाइलें बदलने के लिए कोई लाइब्रेरी खोलें।';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String convertFailed(Object error) => 'बदलने में विफल: $error';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertCommand => 'बदलें…';
  @override
  String get convertLibraryCommand => 'लाइब्रेरी बदलें…';
  @override
  String get convertBookCommand => 'किताब बदलें…';
  @override
  String get convertPageCommand => 'वेब पेज बदलें…';

  // The attachment manager (#1580).
  @override
  String get attachmentsTitle => 'अनुलग्नक';
  @override
  String get attachmentsManage => 'अनुलग्नक प्रबंधित करें';
  @override
  String get attachmentsManageSubtitle =>
      'लाइब्रेरी की हर फ़ाइल, उसके आकार और उसे इस्तेमाल करने वाले नोट्स के '
      'साथ';
  @override
  String attachmentsSummary(int count, String size) =>
      count == 1 ? '$count फ़ाइल, $size' : '$count फ़ाइलें, $size';
  @override
  String get attachmentsNone => 'अभी कोई अनुलग्नक नहीं';
  @override
  String get attachmentsImages => 'छवियाँ';
  @override
  String get attachmentsAudio => 'ऑडियो';
  @override
  String get attachmentsDocuments => 'दस्तावेज़';
  @override
  String get attachmentsOther => 'अन्य';
  @override
  String get attachmentsUnused => 'अप्रयुक्त';
  @override
  String get attachmentsDuplicates => 'डुप्लिकेट';
  @override
  String attachmentUsedIn(int notes) =>
      notes == 1 ? '$notes नोट में इस्तेमाल' : '$notes नोट्स में इस्तेमाल';
  @override
  String attachmentNotes(int notes) =>
      notes == 1 ? '$notes नोट' : '$notes नोट्स';
  @override
  String get attachmentNotUsed => 'इस्तेमाल में नहीं';
  @override
  String attachmentsUnusedSummary(int count, String size) => count == 1
      ? '$count अप्रयुक्त फ़ाइल, $size'
      : '$count अप्रयुक्त फ़ाइलें, $size';
  @override
  String get attachmentsUnusedNone => 'सभी फ़ाइलें इस्तेमाल में हैं';
  @override
  String get attachmentsUnusedWait =>
      'लाइब्रेरी अभी पढ़ी जा रही है। काम पूरा होने पर अप्रयुक्त फ़ाइलें '
      'दिखेंगी।';
  @override
  String get attachmentsUnusedBooks =>
      'किताबें, PDF और कॉमिक्स यहाँ कभी नहीं दिखाई जातीं।';
  @override
  String get attachmentNoUse => 'कोई इस्तेमाल नहीं मिला';
  @override
  String get attachmentsCheckFirst => 'पहले जाँचें';
  @override
  String get attachmentsCheckFirstHint =>
      'कोई लिंक यहाँ नहीं आता, लेकिन एक नोट के टेक्स्ट में यह नाम है।';
  @override
  String attachmentNamedIn(String note) => '$note में उल्लेख';
  @override
  String get attachmentNamedInTrash => 'ट्रैश के एक नोट में उल्लेख';
  @override
  String attachmentsTrashed(int count) => 'ट्रैश में भेजी गईं: $count';
  @override
  String attachmentsDeleteTitle(int count, String size) => count == 1
      ? '$count फ़ाइल हमेशा के लिए हटाएँ ($size)?'
      : '$count फ़ाइलें हमेशा के लिए हटाएँ ($size)?';
  @override
  String get attachmentsDeleteBody =>
      'इस लाइब्रेरी में ट्रैश बंद है, इसलिए इन्हें वापस नहीं लाया जा सकेगा। '
      'नोट्स के पुराने संस्करण नहीं जाँचे जाते: किसी में अब भी इनका नाम हो '
      'सकता है।';
  @override
  String attachmentsKept(int count) =>
      'रखी गईं, क्योंकि ये इस्तेमाल में हैं: $count';
  @override
  String get attachmentsNotSaved =>
      'एक खुला नोट सहेजा नहीं जा सका, इसलिए कुछ भी ट्रैश में नहीं भेजा गया।';
  @override
  String attachmentsDuplicatesSummary(int groups, String size) =>
      '$groups समूह, $size बच सकता है';
  @override
  String get attachmentsDuplicatesHint =>
      'एक ही आकार की फ़ाइलें पढ़कर मिलाई जाती हैं।';
  @override
  String get attachmentsDuplicatesFind => 'डुप्लिकेट खोजें';
  @override
  String attachmentsDuplicatesReading(int done, int total) =>
      'फ़ाइलें पढ़ी जा रही हैं: $done / $total';
  @override
  String get attachmentsDuplicatesNone => 'कोई फ़ाइल दो बार नहीं है';
  @override
  String attachmentIdentical(int count, String size) =>
      '$count एक जैसी फ़ाइलें, हर एक $size';
  @override
  String get attachmentKeepOne => 'एक रखें';
  @override
  String get attachmentsKeepOneHint =>
      'बाकी कॉपियाँ इस्तेमाल करने वाले नोट्स आपकी रखी हुई कॉपी से जुड़ '
      'जाएँगे, और बाकी कॉपियाँ ट्रैश में जाएँगी।';
  @override
  String get attachmentsStayTitle => 'कुछ कॉपियाँ रह गईं';
  @override
  String get attachmentUsedElsewhere => 'नोट्स के बाहर इस्तेमाल';
  @override
  String get attachmentNameUnsure => 'इसका नाम खोजा नहीं जा सकता';
  @override
  String get attachmentsUnusedUnread =>
      'सभी फ़ाइलें पढ़ी नहीं जा सकीं, इसलिए यह नहीं बताया जा सकता कि कौन-सी '
      'अप्रयुक्त हैं। कुछ भी ट्रैश में नहीं भेजा गया।';
  @override
  String attachmentFrees(String size) => '$size जगह खाली होगी';
  @override
  String get attachmentStayLink => 'इस फ़ाइल का एक लिंक बदला नहीं जा सका';
  @override
  String get attachmentStayNamed => 'किसी टेक्स्ट में अब भी इसका नाम है';
  @override
  String get attachmentStayChanged => 'यह अब वही फ़ाइल नहीं है';
  @override
  String get attachmentStayFile => 'फ़ाइल ट्रैश में नहीं भेजी जा सकी';
  @override
  String attachmentsUndoLeft(int count) => 'वापस नहीं लाए जा सके: $count';
  @override
  String attachmentsUnread(int count) => 'पढ़ी नहीं जा सकीं: $count';

  @override
  String get renameRulesTitle => 'नियमों से नाम बदलें';

  @override
  String get renameRulesHint => 'नियम ऊपर से नीचे लागू होते हैं।';

  @override
  String get renameRulesRecipe => 'नुस्खा';

  @override
  String get renameRulesRecipeDateFirst => 'पहले तारीख';

  @override
  String get renameRulesRecipeNumbered => 'क्रम से अंकित';

  @override
  String get renameRulesRecipeAuthorFirst => 'पहले लेखक';

  @override
  String get renameRulesRecipeNone => 'कोई नियम नहीं';

  @override
  String get renameRulesRecipeSave => 'नुस्खे के रूप में सहेजें';

  @override
  String get renameRulesRecipeDelete => 'नुस्खा हटाएँ';

  @override
  String get renameRulesRuleClean => 'साफ़ करें';

  @override
  String get renameRulesRuleDate => 'तारीख';

  @override
  String get renameRulesRuleCase => 'बड़े अक्षर';

  @override
  String get renameRulesRuleNumber => 'क्रमांकन';

  @override
  String get renameRulesCleanUnderscores => 'अंडरस्कोर की जगह स्पेस';

  @override
  String get renameRulesCleanSpaces => 'अतिरिक्त स्पेस';

  @override
  String get renameRulesCleanCopies => 'कॉपियों का “(1)”';

  @override
  String get renameRulesCleanAccents => 'मात्रा-चिह्न';

  @override
  String get renameRulesDateFormat => 'ऐसे लिखें';

  @override
  String get renameRulesDateNone => 'हटा दें';

  @override
  String get renameRulesPlace => 'कहाँ';

  @override
  String get renameRulesPlaceStart => 'शुरू में';

  @override
  String get renameRulesPlaceEnd => 'अंत में';

  @override
  String get renameRulesPlaceStay => 'जहाँ है';

  @override
  String get renameRulesCaseSentence => 'पहला अक्षर बड़ा';

  @override
  String get renameRulesCaseTitle => 'हर शब्द का पहला अक्षर बड़ा';

  @override
  String get renameRulesCaseLower => 'सभी छोटे अक्षर';

  @override
  String get renameRulesCaseUpper => 'सभी बड़े अक्षर';

  @override
  String get renameRulesFindBroken => 'एक्सप्रेशन अधूरा है: नियम रुका है।';

  @override
  String get renameRulesTooSlow => 'एक्सप्रेशन बहुत समय ले रहा है: इसे बदलें।';

  @override
  String get renameRulesNumberFrom => 'यहाँ से शुरू';

  @override
  String get renameRulesNumberDigits => 'अंक';

  @override
  String get renameRulesTwins => 'यदि दो फ़ाइलों का नाम एक जैसा हो';

  @override
  String get renameRulesTwinsNumber => '2, 3… जोड़ें';

  @override
  String get renameRulesTwinsLeave => 'पुराना नाम रखें';

  @override
  String get renameRulesTwinNumbered => 'नाम लिया हुआ है: अंक जोड़ा गया';

  @override
  String get renameRulesTwinLeft => 'नाम लिया हुआ है: जैसा था वैसा';

  @override
  String renameRulesLinksFollow(int count) => 'साथ बदलने वाले लिंक: $count';

  @override
  String get renameRulesNothing => 'कोई नाम नहीं बदलता';

  @override
  String renameRulesDone(int count) => 'नाम बदले: $count';

  @override
  String get renameRulesUndoAll => 'सब पूर्ववत करें';

  @override
  String get renameRulesUndone => 'नाम फिर पहले जैसे हैं।';

  @override
  String get renameRulesRules => 'नियम';

  @override
  String get renameRulesExample => 'एक उदाहरण से';

  @override
  String get renameRulesExampleHint =>
      'एक नाम वैसा लिखें जैसा चाहिए: Niman उसे देने वाले नियम ढूँढता है।';

  @override
  String get renameRulesExampleAnother => 'एक और उदाहरण';

  @override
  String get renameRulesExampleFound => 'मिले नियम';

  @override
  String get renameRulesExampleNone =>
      'कोई नियम यह नाम नहीं देता: यह केवल इसी फ़ाइल के लिए है।';

  @override
  String get renameRulesExampleEdit => 'नियम संपादित करें';

  @override
  String get renameRulesEmpty =>
      'कोई नियम नहीं: एक नुस्खा चुनें या नियम जोड़ें।';

  // The sync server and the encryption on the device.
  @override
  String get srvBackend => 'Niman सर्वर';
  @override
  String get srvPreview =>
      'Niman सर्वर नया है: यह काम करता है, पर अभी परखा जा रहा है। आपकी '
      'फ़ाइलें हमेशा की तरह हर डिवाइस पर रहती हैं; उनका बैकअप रखें।';
  @override
  String get srvAddress => 'पता या लिंक';
  @override
  String get srvAddressAbout =>
      'आपके अपने सर्वर का पता, या आपको मिला कोई लिंक: निमंत्रण, या आपके किसी '
      'दूसरे डिवाइस पर बनाया गया लिंक।';
  @override
  String get srvContinue => 'जारी रखें';
  @override
  String get srvSetupAbout =>
      'यह सर्वर नया है। शुरू होते समय इसने एक सेटअप कोड दिखाया था: जो उसे '
      'दर्ज करता है, वही सर्वर का मालिक होता है।';
  @override
  String get srvSetupCode => 'सेटअप कोड';
  @override
  String get srvYourName => 'आपका नाम, जैसा दूसरों को दिखेगा';
  @override
  String get srvRecoverAbout =>
      'यह सर्वर पहले से उपयोग में है। इस डिवाइस से आने के लिए अपने किसी दूसरे '
      'डिवाइस पर लिंक बनाएँ (सिंक, “आपके डिवाइस”, “डिवाइस जोड़ें”) या यहाँ '
      'अपना रिकवरी कोड दर्ज करें।';
  @override
  String srvInvited(String from, String title) =>
      '$from आपके साथ “$title” साझा कर रहे हैं';
  @override
  String get srvJoinMerges =>
      'इस लाइब्रेरी में जो है और सर्वर पर जो है, वे एक हो जाते हैं। कुछ भी '
      'हटाया नहीं जाता: जहाँ फ़ाइल अलग हो, वहाँ आप चुनते हैं।';
  @override
  String get srvChooseLibrary => 'कौन-सी लाइब्रेरी';
  @override
  String get srvNewLibrary => 'यह लाइब्रेरी, सर्वर पर नई';
  @override
  String srvCopiedLibrary(String path) =>
      'लाइब्रेरी जैसी थी, उसकी प्रति: $path';
  @override
  String get srvRecoveryTitle => 'रिकवरी कोड';
  @override
  String get srvRecoveryBody =>
      'आपके नोट एन्क्रिप्टेड हैं और सर्वर उन्हें खोल नहीं सकता। अगर आप अपने '
      'सभी डिवाइस खो दें, तो वापस आने का यही एक रास्ता है। इसे काग़ज़ पर '
      'लिखें; जिसके पास यह हो, वह सब कुछ पढ़ सकता है।';
  @override
  String get srvRecoveryKept => 'मैंने इसे लिख लिया है';
  @override
  String get srvRecoveryAbout =>
      'सभी डिवाइस खो जाने पर वापस आने का एकमात्र रास्ता';
  @override
  String get srvRecoveryMissing =>
      'अभी लिखा नहीं गया: इसके बिना डिवाइस खोने का मतलब सर्वर पर मौजूद सब कुछ '
      'खोना है';
  @override
  String get srvLinkQr => 'QR कोड के रूप में लिंक';
  @override
  String get srvRoleOwner => 'मालिक';
  @override
  String get srvRoleOwnerAbout =>
      'पढ़ते, लिखते और तय करते हैं कि और कौन शामिल है';
  @override
  String get srvRoleEditor => 'लिख सकते हैं';
  @override
  String get srvRoleEditorAbout => 'सब कुछ पढ़ते और बदलते हैं';
  @override
  String get srvRoleReader => 'पढ़ सकते हैं';
  @override
  String get srvRoleReaderAbout => 'पढ़ते हैं, कुछ बदल नहीं सकते';
  @override
  String get srvPeople => 'लोग';
  @override
  String srvYou(String name) => '$name (आप)';
  @override
  String get srvThroughLibrary => 'लाइब्रेरी से';
  @override
  String get srvInvite => 'किसी को बुलाएँ';
  @override
  String get srvInviteAbout => 'एक व्यक्ति के लिए लिंक, तीन दिन तक मान्य';
  @override
  String get srvInviteRole => 'वे क्या कर सकते हैं?';
  @override
  String srvInviteTitle(String title) => '“$title” का निमंत्रण';
  @override
  String get srvInviteBody =>
      'यह लिंक एक ही व्यक्ति को भेजें: यह तीन दिन के भीतर एक बार काम करता है। '
      'इसे Niman में सिंक, Niman सर्वर में चिपकाया जाता है।';
  @override
  String get srvChangeRole => 'वे क्या कर सकते हैं, यह बदलें';
  @override
  String srvRemovePersonTitle(String name) => '$name को हटाएँ?';
  @override
  String get srvRemovePersonBody =>
      'अब से उन्हें कुछ नया नहीं मिलेगा। उनके डिवाइसों पर जो पहले से है, वह '
      'वहीं रहेगा।';
  @override
  String get srvLeave => 'यह लाइब्रेरी छोड़ें';
  @override
  String get srvLeaveAbout =>
      'यह इस डिवाइस से सिंक होना बंद कर देती है। यहाँ की आपकी फ़ाइलें बनी '
      'रहती हैं।';
  @override
  String get srvDevices => 'आपके डिवाइस';
  @override
  String get srvDevicesAbout => 'एक और जोड़ें, या खोया हुआ हटाएँ';
  @override
  String get srvThisDevice => 'यह डिवाइस';
  @override
  String get srvUnnamedDevice => 'बिना नाम का डिवाइस';
  @override
  String srvSeen(String when) => 'पिछली बार यहाँ: $when';
  @override
  String get srvAddDevice => 'डिवाइस जोड़ें';
  @override
  String get srvAddDeviceAbout =>
      'आपके किसी दूसरे डिवाइस के लिए लिंक, आधे घंटे तक मान्य';
  @override
  String get srvAddDeviceBody =>
      'दूसरे डिवाइस पर Niman में सिंक, Niman सर्वर खोलें और यह लिंक चिपकाएँ, '
      'या कैमरा इस पर रखें। यह सर्वर पर आपकी हर चीज़ तक पहुँच देता है: इसे '
      'किसी को न भेजें।';
  @override
  String get srvRemoveDevice => 'यह डिवाइस हटाएँ';
  @override
  String get srvRemoveDeviceBody =>
      'यह अब सिंक नहीं कर सकेगा, और आपकी कुंजियाँ बदल दी जाएँगी। आपको नया '
      'रिकवरी कोड मिलेगा: पुराना काम नहीं करेगा।';
  @override
  String get srvConnected => 'जुड़ा हुआ';
  @override
  String get srvNotConnected => 'जुड़ा नहीं';
  @override
  String get srvSharedFolder => 'साझा फ़ोल्डर';
  @override
  String get srvSharedNote => 'साझा नोट';
  @override
  String get srvShareAction => 'साझा करें…';
  @override
  String get srvShare => 'साझा करें';
  @override
  String srvShareTitle(String name) => '“$name” साझा करें?';
  @override
  String get srvShareFolderBody =>
      'यह अपनी सारी सामग्री के साथ आपकी लाइब्रेरी में जहाँ है वहीं रहता है। '
      'फिर आप लोगों को बुलाते हैं, हर एक को पढ़ने या लिखने के लिए।';
  @override
  String get srvShareNoteBody =>
      'यह आपकी लाइब्रेरी में जहाँ है वहीं रहता है, और इसमें दिखने वाले चित्र '
      'भी साथ जाते हैं। फिर आप लोगों को बुलाते हैं, हर एक को पढ़ने या लिखने '
      'के लिए।';
  @override
  String get srvUnshare => 'साझा करना बंद करें';
  @override
  String get srvUnshareAbout =>
      'बाकी सबकी पहुँच समाप्त हो जाती है; उनके डिवाइसों पर जो पहले से है, वह '
      'वहीं रहता है। आपकी लाइब्रेरी में कुछ नहीं बदलता।';
  @override
  String get srvPage => 'सर्वर का पेज';
  @override
  String get srvPageAbout => 'सर्वर की स्थिति, आँकड़े और सेटिंग, ब्राउज़र में';
  @override
  String get srvLiveTitle => 'साथ में लाइव लिखें';
  @override
  String get srvLiveAbout =>
      'जब कोई नोट दो जगह खुला हो, तो हर कोई दूसरे के अक्षर और कर्सर देखता है';
  @override
  String srvLiveWith(String names) => 'अभी यहाँ: $names';
  @override
  String get srvReadOnly => 'आप यह नोट पढ़ सकते हैं, बदल नहीं सकते';
  @override
  String get srvPlainTitle => 'सर्वर पर पढ़ने योग्य प्रति';
  @override
  String get srvPlainAbout =>
      'सर्वर फ़ाइलों को एक फ़ोल्डर में भी लिखता है, ताकि उन्हें खोला और बैकअप '
      'किया जा सके। जो सर्वर चलाता है, वह उन्हें पढ़ सकता है।';
  @override
  String get srvPlainOff =>
      'फ़ोल्डर सर्वर से हटा दिया जाता है, और लाइब्रेरी को नई कुंजी मिलती है।';
  @override
  String get srvVersions => 'सर्वर पर';
  @override
  String get srvVersionsAbout => 'हर डिवाइस के संस्करण';
  @override
  String get srvDeleted => 'सर्वर पर हटाई गई';
  @override
  String get srvDeletedAbout =>
      'किसी भी डिवाइस से हटाई गई फ़ाइलें, जो वापस ली जा सकती हैं';
  @override
  String srvRestored(String path) => 'वापस लाया गया: $path';
  @override
  String get srvEraseBody =>
      'फ़ाइल और उसके सभी संस्करण सर्वर से हटा दिए जाते हैं, और कोई उन्हें '
      'वापस नहीं ला सकता।';
  @override
  String get srvNothing => 'यहाँ कुछ नहीं है';
  @override
  String get srvErrorOffline => 'सर्वर जवाब नहीं दे रहा।';
  @override
  String get srvErrorNoAccount =>
      'सर्वर इस डिवाइस को नहीं जानता, या अब नहीं जानता।';
  @override
  String get srvErrorLinkGone =>
      'यह लिंक पहले ही उपयोग हो चुका है, या बहुत पुराना है। दूसरा माँगें।';
  @override
  String get srvErrorWrongCode => 'यह कोड मान्य नहीं है, या अब नहीं रहा।';
  @override
  String get srvErrorWrongRecovery => 'यह इस सर्वर का रिकवरी कोड नहीं है।';
  @override
  String get srvErrorAlreadySetUp => 'इस सर्वर का मालिक पहले से है।';
  @override
  String get srvErrorAlreadyIn => 'आप पहले से शामिल हैं।';
  @override
  String get srvErrorLastOwner =>
      'कम से कम एक मालिक होना चाहिए। पहले किसी और को मालिक बनाएँ।';
  @override
  String get srvErrorCreating =>
      'इस सर्वर पर केवल मालिक लाइब्रेरी जोड़ सकता है। निमंत्रण माँगें।';
  @override
  String get srvErrorFull => 'सर्वर पर लाइब्रेरी के लिए जगह नहीं बची।';
  @override
  String get srvErrorSharedAlready =>
      'इसके अंदर कुछ पहले से साझा है। पहले उसे साझा करना बंद करें।';
  @override
  String get srvErrorRights => 'आप यहाँ यह नहीं कर सकते।';
  @override
  String get srvErrorVersion =>
      'ऐप और सर्वर के संस्करण बहुत अलग हैं। पुराने को अपडेट करें।';
  @override
  String get srvErrorNotAServer => 'इस पते पर कोई Niman सर्वर नहीं है।';
  @override
  String srvErrorOther(String why) => 'यह नहीं हो सका: $why';
  @override
  String get sealTitle => 'इस डिवाइस पर एन्क्रिप्शन';
  @override
  String get sealAbout =>
      'इस लाइब्रेरी की फ़ाइलें इस डिवाइस पर एन्क्रिप्टेड हैं, और केवल Niman '
      'उन्हें पासवर्ड से खोलता है।';
  @override
  String get sealAboutOthers =>
      'दूसरे प्रोग्राम उन्हें यहाँ अब नहीं खोल सकते, और फ़ाइलों व फ़ोल्डरों '
      'के नाम अब भी पढ़े जा सकते हैं। आपके दूसरे डिवाइस और सर्वर नहीं बदलते।';
  @override
  String get sealAboutForget =>
      'पासवर्ड के बिना कोई भी ये फ़ाइलें दोबारा नहीं खोल सकता। इसे लिख लें।';
  @override
  String get sealAboutLess =>
      'विजेट इस लाइब्रेरी का कुछ नहीं दिखाते, और रिमाइंडर यह नहीं बताते कि वे '
      'किस बारे में हैं।';
  @override
  String get sealAgain => 'पासवर्ड फिर से';
  @override
  String get sealDiffer => 'दोनों पासवर्ड एक जैसे नहीं हैं।';
  @override
  String get sealShort => 'कम से कम 8 अक्षर रखें।';
  @override
  String get sealWrong => 'यह पासवर्ड सही नहीं है।';
  @override
  String get sealKeep => 'इस डिवाइस पर बिना पूछे खोलें';
  @override
  String get sealKeepAbout =>
      'कुंजी सिस्टम रखता है। जो इस डिवाइस का उपयोग कर सकता है, वह लाइब्रेरी '
      'खोल सकता है।';
  @override
  String get sealStart => 'लाइब्रेरी एन्क्रिप्ट करें';
  @override
  String get sealWorking => 'फ़ाइलें एन्क्रिप्ट हो रही हैं';
  @override
  String get sealOpening => 'एन्क्रिप्शन हटाया जा रहा है';
  @override
  String get sealWait =>
      'Niman को खुला रखें। अगर यह रुक जाए, तो कुछ नहीं खोता: लाइब्रेरी अगली '
      'बार खुलने पर यह जारी रहता है।';
  @override
  String sealProgress(String done, String all) => '$all में से $done फ़ाइलें';
  @override
  String get sealDone => 'लाइब्रेरी एन्क्रिप्टेड है।';
  @override
  String get sealUndone => 'लाइब्रेरी अब एन्क्रिप्टेड नहीं है।';
  @override
  String sealLeft(String files) =>
      'ये फ़ाइलें बदली नहीं जा सकीं और जैसी थीं वैसी ही हैं: $files';
  @override
  String sealAsk(String name) => '“$name” एन्क्रिप्टेड है';
  @override
  String get sealOthers => 'दूसरी लाइब्रेरियाँ';
  @override
  String get sealLock => 'अभी लॉक करें';
  @override
  String get sealLockAbout =>
      'लाइब्रेरी बंद करता है, और अगली बार पासवर्ड पूछता है';
  @override
  String get sealChange => 'पासवर्ड बदलें';
  @override
  String get sealNew => 'नया पासवर्ड';
  @override
  String get sealChanged => 'पासवर्ड बदल दिया गया।';
  @override
  String get sealStop => 'एन्क्रिप्शन हटाएँ';
  @override
  String get sealStopAbout =>
      'जो इस डिवाइस का उपयोग कर सकता है, वह फ़ाइलें फिर से पढ़ सकता है।';
  @override
  String get sealReminder => 'एक रिमाइंडर';
  @override
  String get sealReminderAbout => 'इसे पढ़ने के लिए Niman खोलें।';
  @override
  String get sealCopied =>
      'यह पढ़ने योग्य प्रति है: इसमें किया गया बदलाव लाइब्रेरी में वापस नहीं '
      'आता।';
  @override
  String srvOutside(String files) =>
      'इसके नोट ऐसी फ़ाइलें दिखाते हैं जो इसमें नहीं हैं: $files। जिनके साथ '
      'आप इसे साझा करेंगे, वे उन्हें नहीं देख पाएँगे।';
  @override
  String get srvBringIn => 'उन्हें इसमें ले जाएँ और साझा करें';
  @override
  String get srvShareWithout => 'उनके बिना साझा करें';
  @override
  String srvMoveIn(String folder) =>
      '“$folder” साझा है: इसमें शामिल सभी लोग वह देखेंगे जो आप वहाँ ले जाएँगे।';
  @override
  String srvMoveOut(String folder) =>
      '“$folder” साझा है: जो आप इससे बाहर ले जाएँगे, वह उन लोगों के लिए गायब '
      'हो जाएगा जिनके साथ आप इसे साझा करते हैं।';
  // End of the sync server.
}
