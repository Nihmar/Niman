// The Greek strings.
//
// One class per locale file; see `base.dart` for the contract and
// `strings.dart` for the facade the app calls.
// ignore_for_file: public_member_api_docs, unnecessary_library_directive
library;

import 'package:niman/src/holidays/holiday.dart';
import 'package:niman/src/ui/strings/base.dart';

final class GreekStrings extends Strings {
  const new();

  @override
  List<String> get monthNames => const [
    'Ιανουάριος',
    'Φεβρουάριος',
    'Μάρτιος',
    'Απρίλιος',
    'Μάιος',
    'Ιούνιος',
    'Ιούλιος',
    'Αύγουστος',
    'Σεπτέμβριος',
    'Οκτώβριος',
    'Νοέμβριος',
    'Δεκέμβριος',
  ];
  @override
  List<String> get monthNamesShort => const [
    'Ιαν',
    'Φεβ',
    'Μαρ',
    'Απρ',
    'Μαΐ',
    'Ιούν',
    'Ιούλ',
    'Αυγ',
    'Σεπ',
    'Οκτ',
    'Νοε',
    'Δεκ',
  ];
  @override
  List<String> get weekdayNames => const [
    'Δευτέρα',
    'Τρίτη',
    'Τετάρτη',
    'Πέμπτη',
    'Παρασκευή',
    'Σάββατο',
    'Κυριακή',
  ];
  @override
  List<String> get weekdayNamesShort => const [
    'Δευ',
    'Τρι',
    'Τετ',
    'Πεμ',
    'Παρ',
    'Σαβ',
    'Κυρ',
  ];

  // Settings: editor toggles.
  @override
  String get trashTitle => 'Σκουπιδιέρα';
  @override
  String get trashOpenTitle => 'Άνοιγμα σκουπιδιέρας';
  @override
  String get trashUseTitle => 'Χρήση σκουπιδιέρας';
  @override
  String get trashSubtitle => 'Αν είναι ανενεργό, η διαγραφή είναι οριστική';
  @override
  String get trashAutoEmptyTitle => 'Αυτόματη εκκένωση σκουπιδιέρας';
  @override
  String get trashAutoEmptySubtitle =>
      'Οι παλαιότερες διαγραφές χάνονται οριστικά μόλις ανοίξει η βιβλιοθήκη';
  @override
  String trashAutoEmptyValue(int days) => days == 0
      ? 'Ποτέ'
      : days == 1
      ? '1 ημέρα'
      : '$days ημέρες';
  @override
  String get debugLogsTitle => 'Καταγραφές αποσφαλμάτωσης';
  @override
  String get debugLogsSubtitle =>
      'Καταγράφει συμβάντα της εφαρμογής σε απομνημονευτήρα';
  @override
  String get lineNumbersTitle => 'Αριθμοί γραμμών';
  @override
  String get lineNumbersSubtitle =>
      'Εμφανίζει τη στήλη με τους αριθμούς γραμμών στον επεξεργαστή';
  @override
  String get readableLineLengthTitle => 'Ευανάγνωστο μήκος γραμμής';
  @override
  String get readableLineLengthSubtitle =>
      'Το κείμενο της σημείωσης μένει σε κεντραρισμένη στήλη αντί για όλο το '
      'πλάτος του παραθύρου';
  @override
  String get noteColumnWidthTitle => 'Πλάτος στήλης';
  @override
  String get noteColumnWidthSubtitle =>
      'Πόσο φαρδιά είναι η στήλη της σημείωσης· 100% είναι η προεπιλογή';
  @override
  String get keyboardOnOpenTitle => 'Πληκτρολόγιο στο άνοιγμα';
  @override
  String get keyboardOnOpenSubtitle =>
      'Εμφανίζει το πληκτρολόγιο μόλις ανοίξει μια σημείωση. Αν είναι '
      'ανενεργό, με το πρώτο άγγιγμα.';
  @override
  String get editorKindSource => 'Πηγή Markdown';
  @override
  String get editorKindWysiwyg => 'WYSIWYG';
  @override
  String get editorKindSourceSubtitle =>
      'Το κείμενο με τα σύμβολά του, όπως # και **';
  @override
  String get editorKindWysiwygSubtitle =>
      'Μορφοποιημένο κείμενο, επεξεργασία επιτόπου';
  @override
  String get editorKindLastOn =>
      'Τουλάχιστον ένας επεξεργαστής πρέπει να μείνει ενεργός';
  @override
  String get settingsFolderToCreate => 'για δημιουργία';
  @override
  String get settingsFolderOnUse =>
      'Ένας φάκελος που λείπει δημιουργείται την πρώτη φορά που χρειάζεται.';
  @override
  String get settingsFolderIsFile => 'Υπάρχει αρχείο με αυτό το όνομα';
  @override
  String get settingsFolderUnreadable => 'Δεν μπορεί να διαβαστεί';
  @override
  String get settingsSearchHint => 'Αναζήτηση ρυθμίσεων';
  @override
  String settingsSearchResults(int count) =>
      count == 1 ? '1 ρύθμιση βρέθηκε' : '$count ρυθμίσεις βρέθηκαν';
  @override
  String get settingsSearchNothing =>
      'Καμία ρύθμιση δεν έχει αυτό το όνομα. Δοκιμάστε μια πιο σύντομη λέξη ή '
      'ανοίξτε:';
  @override
  String get settingsSearchFeaturesHint => 'Όλα όσα μπορείτε να ενεργοποιήσετε';
  @override
  String get settingsWordsThemes =>
      'σκοτεινό, ανοιχτόχρωμο, σκούρο θέμα, νυχτερινή λειτουργία, νύχτα, '
      'χρώματα';
  @override
  String get settingsWordsTextSize =>
      'μεγάλο κείμενο, μικρό κείμενο, ζουμ, μεγέθυνση, μεγάλα γράμματα';
  @override
  String get settingsWordsSpelling =>
      'ορθογραφία, ορθογραφικός έλεγχος, λάθη, κόκκινη υπογράμμιση';
  @override
  String get settingsWordsSync =>
      'αντίγραφο ασφαλείας, σύννεφο, κωδικός, λογαριασμός, άλλες συσκευές';
  @override
  String get settingsWordsShortcuts =>
      'πλήκτρα, συνδυασμοί πλήκτρων, πληκτρολόγιο';
  @override
  String get settingsWordsFolders =>
      'διαδρομή, τοποθεσία, πού αποθηκεύονται τα αρχεία';
  @override
  String get settingsWordsClock => 'ρολόι, ώρα';
  @override
  String get settingsWordsTray =>
      'ελαχιστοποίηση, παρασκήνιο, εικονίδιο, κουμπί κλεισίματος';
  @override
  String get settingsWordsFeatures =>
      'έτοιμη ρύθμιση, ενεργοποίηση, απενεργοποίηση, απόκρυψη, απλοποίηση';
  @override
  String get settingsWordsAbout =>
      'σχετικά, έκδοση, πληροφορίες, βοήθεια, αναφορά προβλήματος';
  @override
  String get settingsWordsProperties => 'μεταδεδομένα, κεφαλίδα, πεδία';
  @override
  String get settingsWordsOcr => 'σάρωση, φωτογραφία, κείμενο από εικόνες';
  @override
  String get settingsWordsTranscription =>
      'φωνή, υπαγόρευση, ομιλία σε κείμενο, ηχογράφηση';
  @override
  String get settingsWordsTrash =>
      'ανάκτηση, επαναφορά, διαγραμμένες σημειώσεις, παλιές εκδόσεις';
  @override
  String get settingsWordsReminders =>
      'ειδοποιήσεις, προειδοποιήσεις, ξυπνητήρι';
  @override
  String get settingsWordsNavigation =>
      'κάτω γραμμή, καρτέλες, μενού, αρχική σελίδα';
  @override
  String get settingsWordsStudy =>
      'κάρτες μνήμης, επανάληψη με διαστήματα, τράπουλες, επανάληψη';
  @override
  String get settingsWordsIndex =>
      'επισκευή, σημειώσεις που λείπουν, η αναζήτηση δεν βρίσκει';
  @override
  String get settingsWordsDictionaries =>
      'σημασία, ορισμός, αναζήτηση λέξης, λεξιλόγιο';
  @override
  String get settingsToggleOn => 'Ενεργό';
  @override
  String get settingsToggleOff => 'Ανενεργό';
  @override
  String settingTurnOnFirst(String setting) =>
      'Ενεργοποιήστε πρώτα το «$setting»';
  @override
  String get switchToWysiwygTooltip => 'Μετάβαση στον επεξεργαστή WYSIWYG';
  @override
  String get switchToSourceTooltip => 'Μετάβαση στην πηγή Markdown';
  @override
  String get switchToSourceLabel => 'Πηγή';
  @override
  String get switchToWysiwygLabel => 'WYSIWYG';
  @override
  // Settings: the section headings the list is grouped under.
  @override
  String get settingsSectionAppearance => 'Εμφάνιση και ανάγνωση';
  @override
  String get settingsSectionEditor => 'Επεξεργαστής';
  @override
  String get settingsEditorLook => 'Εμφάνιση του επεξεργαστή';
  @override
  String get settingsEditorTidy => 'Τακτοποίηση του Markdown';
  @override
  String get settingsSectionReminders => 'Υπενθυμίσεις';
  @override
  String get keyboardShortcutsTitle => 'Συντόμευση πληκτρολογίου';

  // Settings home (issue #104): the groups the areas sit under.
  @override
  String get settingsGroupApp => 'App';
  @override
  String settingsGroupLibrary(String name) => 'Βιβλιοθήκη $name';
  @override
  String get settingsGroupLibraryHint => 'ισχύει μόνο για αυτή τη βιβλιοθήκη';
  @override
  String get settingsGroupAppHint => 'ισχύει για όλες τις βιβλιοθήκες';
  @override
  String get settingsAreaGeneral => 'Γενικά';
  @override
  String settingsGeneralHint({required bool tray}) => tray
      ? 'Γλώσσα, περιοχή ειδοποιήσεων, ενημερώσεις'
      : 'Γλώσσα, ενημερώσεις';
  @override
  String get settingsAreaHelp => 'Βοήθεια και πληροφορίες';
  @override
  String get settingsHelpHint => 'Εντολές, σκονάκι Markdown, αλλαγές, διάγνωση';
  @override
  String get settingsAppearanceHint => 'Κείμενο, βιβλία, κόμικς';
  @override
  String get settingsSectionDiagnostics => 'Διάγνωση';
  @override
  String get settingsAreaJournal => 'Ημερολόγιο και συμβάντα';
  @override
  String get settingsJournalHint => 'Καταχωρίσεις, συμβάντα, υπενθυμίσεις';
  @override
  String get settingsAreaIndex => 'Ευρετήριο και αναζήτηση';
  @override
  String get settingsIndexHint => 'PDF και βιβλία, επισκευή του ευρετηρίου';
  @override
  String get settingsSectionSearchMisses =>
      'Αν η αναζήτηση δεν βρίσκει μια σημείωση';
  @override
  String get reindexSubtitle =>
      'Διαβάζει ξανά τις σημειώσεις από τον δίσκο. Δοκιμάστε πρώτα αυτό.';
  @override
  String get rebuildIndexSubtitle =>
      'Ξεκινά από το μηδέν. Οι σημειώσεις δεν αλλάζουν.';
  @override
  String get settingsAreaTransfer => 'Εισαγωγή, μετατροπή, εξαγωγή';
  @override
  String get settingsSectionImport => 'Εισαγωγή';
  @override
  String get settingsSectionConvert => 'Μετατροπή';
  @override
  String get settingsSectionCalendars => 'Ημερολόγια';
  @override
  String get settingsScopeDevice => 'μόνο σε αυτή τη συσκευή';
  @override
  String get settingsScopeLibrary => 'για αυτή τη βιβλιοθήκη, σε κάθε συσκευή';

  // Settings home rows.
  @override
  String get settingsAreaFolders => 'Φάκελοι και διαδρομές';
  @override
  String get settingsAreaTrashHistory => 'Σκουπιδιέρα και χρονολόγιο';
  @override
  String get settingsAreaKeyboardDisabled =>
      'Χρειέται συνδεδεμένο φυσικό πληκτρολόγιο';
  @override
  String get settingsSectionUpdates => 'Ενημερώσεις';
  @override
  String get autoUpdateTitle => 'Αυτόματες ενημερώσεις';
  @override
  String get autoUpdateSubtitle =>
      'Έλεγχος στο GitHub Releases κατά την εκκίνηση και κάθε 6 ώρες';
  @override
  String get checkForUpdatesTitle => 'Έλεγχος για ενημερώσεις';
  @override
  String updateAvailableMessage(Object version) =>
      'Το Niman $version είναι διαθέσιμο';
  @override
  String get updateUpToDate => 'Το Niman είναι ενημερωμένο';
  @override
  String get updateNoneFound => 'Δεν έχει βρεθεί ακόμη νέα έκδοση';
  @override
  String get updateCheckFailed => 'Ο έλεγχος ενημερώσεων απέτυχε';
  @override
  String get updateInstallerStarted => 'Το πρόγραμμα εγκατάστασης ξεκίνησε';
  @override
  String updateDownloading(Object percent) => 'Λήψη… $percent%';
  @override
  String get updateLater => 'Αργότερα';
  @override
  String get updateInstallPermissionTitle =>
      'Επιτρέψτε την εγκατάσταση της ενημέρωσης';
  @override
  String get updateInstallPermissionBody =>
      'Το Android ρωτά μία φορά πριν το Niman μπορέσει να εγκαταστήσει τις '
      'ενημερώσεις του. Ενεργοποιήστε το «Να επιτρέπεται από αυτή την πηγή» '
      'για το Niman και επιστρέψτε: η εγκατάσταση συνεχίζεται.';
  @override
  String get updateOpenSettings => 'Άνοιγμα ρυθμίσεων';
  @override
  String get updateInstallerFailed => 'Το πρόγραμμα εγκατάστασης δεν άνοιξε';
  @override
  String get updateInstallPermissionMissing =>
      'Η ενημέρωση δεν μπορεί να εγκατασταθεί μέχρι να επιτραπεί στο '
      'Niman η εγκατάσταση εφαρμογών. Το αρχείο που λήφθηκε '
      'διατηρείται: η «Λήψη» το εγκαθιστά χωρίς να το κατεβάσει ξανά.';
  @override
  String get updateReleasePage => 'Σελίδα έκδοσης';
  @override
  String get updateTestingBuild =>
      'Οι δοκιμαστικές εκδόσεις δεν ενημερώνονται μόνες τους: εγκαταστήστε '
      'την επόμενη χειροκίνητα.';
  @override
  String get updateFromAppStore => 'Το App Store ενημερώνει το Niman.';
  @override
  String get updateFromReleasePage =>
      'Σε υπολογιστή το Niman δεν ενημερώνεται μόνο του: κατεβάστε τη '
      'νέα έκδοση από το GitHub και εγκαταστήστε τη όπως αυτήν.';
  @override
  String get settingsSpellCheckTitle => 'Έλεγχος ορθογραφίας';
  @override
  String get settingsSpellCheckSubtitle =>
      'Υπογραμμίζει λέξεις που γράφτηκαν λάθος καθώς γράφετε.';
  @override
  String get spellCheckDictionaryTitle => 'Λεξικό';
  @override
  String get spellCheckDictionarySystem => 'Σύστημα προεπιλογής';
  @override
  String get spellCheckDictionaryChoiceTitle => 'Επιλέξτε λεξικά';
  @override
  String get spellCheckDictionaryChoiceSubtitle =>
      'Επιλέξτε κάθε γλώσσα στα οποία έχει γραφεί αυτή η βιβλιοθήκη. '
      'Η λέξη περνάει όταν ο ένας από τα επιλεγμένα λεξικά τη '
      'αναγνωρίζει. Αν δεν υπάρχουν επιλεγμένα, το σύστημα '
      'αποφασίζει.';
  @override
  String get spellCheckNoDictionaries =>
      'Δεν βρέθηκαν λεξικά σε αυτό το σύστημα.';

  // Spelling review (T-PP-09).
  @override
  String get spellCheckTooltip => 'Έλεγχος ορθογραφίας';
  @override
  String get spellCheckTitle => 'Ορθογραφία';
  @override
  String get spellCheckEmpty => 'Δεν υπάρχουν ορθογραφικά λάθη.';
  @override
  String get spellLanguageLabel => 'Γλώσσα της σημείωσης';
  @override
  String get spellLanguageAuto => 'Γλώσσες της βιβλιοθήκης';
  @override
  String get spellLanguageMissing =>
      'Δεν υπάρχει λεξικό γι’ αυτή τη γλώσσα: η σημείωση δεν '
      'ελέγχεται.';
  @override
  String get spellCheckUnavailable =>
      'Το hunspell δεν είναι εγκατεστημένο σε αυτό το σύστημα.';
  @override
  String get spellCheckNoSuggestions => 'Δεν υπάρχουν προτάσεις';
  @override
  String spellCheckCount(int count) => '$count προς επιθεώρηση';
  @override
  String spellCheckLine(int line) => 'γραμμή $line';
  @override
  String get addWordToDictionary => 'Προσθήκη στο λεξικό';
  @override
  String get spellCheckIgnore => 'Παράβλεψη';

  @override
  String indentWidthValue(int spaces) => '$spaces κενά';

  // Settings: theme (T-M6-05).
  @override
  String get themeBrightnessTitle => 'Φωτεινότητα';
  @override
  String get themeBrightnessSubtitle =>
      'Φωτεινό, σκούρο ή όπως έχει ορισθεί η συσκευή';
  @override
  String get themeBrightnessSystem => 'Σύστημα';
  @override
  String get themeBrightnessDay => 'Φωτεινό';
  @override
  String get themeBrightnessNight => 'Σκούρο';
  @override
  String get themeTitle => 'Θέμα';
  @override
  String get themePaletteSystem => 'Σύστημα';
  // Settings: the themes page (issue #269).
  @override
  String get settingsSectionThemes => 'Θέματα';
  @override
  String get themesInUse => 'Σε χρήση';
  // Settings: making, renaming, deleting (issue #269).
  @override
  String get themeNewTitle => 'Νέο θέμα';
  @override
  String get themeNewName => 'Όνομα';
  @override
  String get themeNewStartFrom => 'Αφετηρία';
  @override
  String get themeNewRandom => 'Τυχαία χρώματα';
  @override
  String get themeNameTaken => 'Υπάρχει ήδη θέμα με αυτό το όνομα';
  @override
  String themeDeleteBody(String name) =>
      'Διαγραφή του «$name»; Τα χρώματά του χάνονται για πάντα.';
  @override
  String get themeDuplicate => 'Διπλότυπο';
  @override
  String get themeMenuTooltip => 'Ενέργειες θέματος';
  // Settings: the theme editor (issue #269).
  @override
  String get themeEdit => 'Επεξεργασία';
  @override
  String get themeEditorTitle => 'Επεξεργασία θέματος';
  @override
  String get themeEditorChrome => 'Διεπαφή';
  @override
  String get themeEditorMarkdown => 'Markdown';
  @override
  String get themeEditorTaskLists => 'Λίστες καθηκόντων (todo.txt)';
  @override
  String get themeEditorCalendar => 'Ημερολόγιο';
  @override
  String get calendarNewEvent => 'Νέο συμβάν';
  @override
  String get calendarAdd => 'Προσθήκη';
  @override
  String get calendarEndOptional => 'Τέλος προαιρετικό';
  @override
  String get calendarRemindMe => 'Υπενθύμιση';
  @override
  String calendarRemindBefore(int minutes) => '$minutes λεπτά πριν';
  @override
  String get calendarLinePreview => 'Η γραμμή, όπως θα γραφτεί';
  @override
  String get calendarAddEvent => 'Προσθήκη συμβάντος';
  @override
  String get calendarOpenInFile => 'Άνοιγμα στο calendar.txt';
  @override
  String calendarReminderAt(String time) => 'Υπενθύμιση στις $time';
  @override
  String get calendarEndsNever => 'Δεν τελειώνει ποτέ';
  @override
  String calendarEndsOn(String date) => 'Τελειώνει στις $date';
  @override
  String get calendarSkipAction => 'Παράλειψη';
  @override
  String get calendarScopeEditTitle =>
      'Επεξεργασία επαναλαμβανόμενου συμβάντος';
  @override
  String get calendarScopeDeleteTitle => 'Διαγραφή επαναλαμβανόμενου συμβάντος';
  @override
  String get calendarScopeThis => 'Αυτό το συμβάν';
  @override
  String get calendarScopeFollowing => 'Αυτό και τα επόμενα';
  @override
  String get calendarScopeAll => 'Όλα τα συμβάντα';
  @override
  String get calendarEventDay => 'Ημέρα';
  @override
  String get journalCalendarTitle => 'Ημερολόγιο';
  @override
  String get journalCalendarNewTabTitle =>
      'Άνοιγμα καταχωρίσεων σε νέα καρτέλα';
  @override
  String get journalCalendarNewTabSubtitle =>
      'Μια καταχώριση που ανοίγει από το ημερολόγιο παίρνει δική της '
      'καρτέλα αντί να πάρει τη θέση της ανοιχτής σημείωσης. Στο '
      'τηλέφωνο όλες οι σημειώσεις μένουν ούτως ή άλλως ανοιχτές.';
  @override
  String get journalEventTimesTitle => 'Ώρες συμβάντων';
  @override
  String get journalEventTimesSubtitle =>
      'Όπως γράφονται στο αρχείο ή ως ρολόι στη ζώνη σας';
  @override
  String get journalEventTimesWritten => 'Όπως γράφονται';
  @override
  String get journalEventTimesClock => 'Ρολόι';
  @override
  String get themeEditorRolesHint =>
      'Κάθε χρώμα έχει το όνομα που χρησιμοποιεί το εξαγόμενο αρχείο';
  @override
  String get themeEditorDiscardTitle => 'Απόρριψη αλλαγών';
  @override
  String get themeEditorDiscardBody =>
      'Τα χρώματα που άλλαξες δεν αποθηκεύονται';
  @override
  String get themeEditorDiscard => 'Απόρριψη';
  @override
  String get themeEditorBadColor => 'Χρησιμοποίησε #RRGGBB';
  // Settings: moving a theme in and out (issue #269).
  @override
  String get themeExport => 'Εξαγωγή';
  @override
  String themeExportDone(String where) => 'Το θέμα εξήχθη στο $where';
  @override
  String themeFileFailed(String error) =>
      'Το θέμα δεν μπόρεσε να μεταφερθεί: $error';
  @override
  String get themeImport => 'Εισαγωγή';
  @override
  String get themeImportInvalid => 'Το αρχείο δεν είναι θέμα του Niman';
  @override
  String themeImportVersion(int version) =>
      'Αυτό το θέμα προέρχεται από νεότερο Niman (έκδοση $version)';
  @override
  String themeImportBadRole(String role) =>
      'Το αρχείο δεν δίνει χρώμα για «$role»';

  // Settings: text size (T-M6-12).
  @override
  String get uiTextScaleTitle => 'Μέγεθος κείμενου διεπαφής';
  @override
  String get uiTextScaleSubtitle =>
      'Δέντρο, κάρτες και διαλόγοι. Πάνω από το ρύθμιση συστήματος';
  @override
  String get noteTextScaleTitle => 'Μέγεθος κείμενου σημείωσης';
  @override
  String get noteTextScaleSubtitle =>
      'Επεξεργαστής και προεπισκόπηση, πάντα συγχρονισμένοι';
  @override
  String get sourceFontTitle =>
      'Γραμματοσειρά του επεξεργαστή πηγαίου κειμένου';
  @override
  String get sourceFontSubtitle =>
      'Η γραμματοσειρά του παραθύρου πηγαίου κειμένου· η προεπισκόπηση κρατά '
      'αυτή της σημείωσης';
  @override
  String get sourceFontMonospace => 'Σταθερού πλάτους';
  @override
  String get sourceFontSansSerif => 'Χωρίς ακρεμόνες';
  @override
  String get sourceFontSerif => 'Με ακρεμόνες';
  @override
  String get epubLookTitle => 'Εμφάνιση βιβλίων';
  @override
  String get epubLookSubtitle =>
      'Θέμα, γραμματοσειρά και μέγεθος κειμένου των βιβλίων EPUB, χωριστά από '
      'τις σημειώσεις';
  @override
  String get epubSameAsApp => 'Όπως η εφαρμογή';
  @override
  String get epubFontTitle => 'Γραμματοσειρά';
  @override
  String get epubFontSerif => 'Με πατούρες';
  @override
  String get epubFontSans => 'Χωρίς πατούρες';
  @override
  String get epubFontMono => 'Σταθερού πλάτους';
  @override
  String get epubTextSizeTitle => 'Μέγεθος κειμένου';
  @override
  String get epubScopeThis => 'Αυτό το βιβλίο';
  @override
  String get epubScopeAll => 'Όλα τα βιβλία';
  @override
  String get epubScopeThisHint =>
      'Ό,τι αλλάζετε εδώ ισχύει μόνο για αυτό το βιβλίο';
  @override
  String get epubScopeAllHint => 'Για τα βιβλία χωρίς δικές τους επιλογές';
  @override
  String get epubUseSharedLook => 'Χρήση των τιμών όλων των βιβλίων';
  @override
  String get epubThemeForAll => 'Αυτή η καρτέλα ισχύει για όλα τα βιβλία';
  @override
  String get epubTwoPagesTitle => 'Δύο σελίδες σε πλατιά οθόνη';
  @override
  String get epubHyphenateTitle => 'Συλλαβισμός';
  @override
  String get epubHyphenateMissing =>
      'Δεν υπάρχει για τη γλώσσα αυτού του βιβλίου';
  @override
  String get epubIndentTitle => 'Εσοχή πρώτης γραμμής';
  @override
  String get epubWeightTitle => 'Πάχος κειμένου';
  @override
  String get epubWeightOnlyLiterata => 'Μόνο με Literata';
  @override
  String get epubTabText => 'Κείμενο';
  @override
  String get epubTabParagraphs => 'Παράγραφοι';
  @override
  String get epubTabPage => 'Σελίδα';
  @override
  String get epubLetterSpacingTitle => 'Κενό ανάμεσα στα γράμματα';
  @override
  String get epubWordSpacingTitle => 'Κενό ανάμεσα στις λέξεις';
  @override
  String get epubLineSpacingTitle => 'Διάστιχο';
  @override
  String get epubParagraphSpacingTitle => 'Κενό ανάμεσα στις παραγράφους';
  @override
  String get epubMarginTitle => 'Περιθώρια';
  @override
  String get epubColumnAsNotes => 'Όπως οι σημειώσεις';
  @override
  String get epubJustifyTitle => 'Πλήρης στοίχιση';
  @override
  String get epubSpacingNone => 'Κανένα';
  @override
  String get epubResetTab => 'Επαναφορά αυτής της καρτέλας';
  @override
  String get epubColumnFull => 'Το κείμενο γεμίζει ήδη την οθόνη';

  // Books: reading progress (#1275).
  @override
  String epubProgressBook(int percent, int chapter, int chapters) =>
      '$percent% του βιβλίου · κεφάλαιο $chapter από $chapters';
  @override
  String epubProgressTime(String chapter, String book) =>
      'Κεφάλαιο ≈ $chapter · Βιβλίο ≈ $book';
  @override
  String readingTimeValue(int hours, int minutes) =>
      hours == 0 ? '$minutes λεπ.' : '$hours ώρ. $minutes λεπ.';
  @override
  String get epubProgressShowBook => 'Εμφάνιση προόδου στο βιβλίο';
  @override
  String get epubProgressShowTime => 'Εμφάνιση χρόνου που απομένει';
  @override
  String get epubProgressShowChapter => 'Εμφάνιση προόδου στο κεφάλαιο';
  @override
  String get epubMoreTooltip => 'Περισσότερα για αυτό το βιβλίο';

  @override
  String get epubEditAction => 'Επεξεργασία κειμένου';

  @override
  String get epubEditFromHere => 'Επεξεργασία από εδώ';

  @override
  String get epubEditPreviousChapter => 'Προηγούμενο κεφάλαιο';

  @override
  String get epubEditNextChapter => 'Επόμενο κεφάλαιο';

  @override
  String get epubEditChecking =>
      'Έλεγχος αν αυτό το βιβλίο μπορεί να επεξεργαστεί…';

  @override
  String get epubEditNeedsLibrary =>
      'Προσθέστε το βιβλίο στη βιβλιοθήκη για να το επεξεργαστείτε.';

  @override
  String get epubEditProtected =>
      'Αυτό το βιβλίο είναι προστατευμένο (DRM): δεν μπορεί να επεξεργαστεί.';

  @override
  String get epubEditSigned =>
      'Αυτό το βιβλίο είναι υπογεγραμμένο από τον εκδότη: μια αλλαγή θα '
      'έσπαγε την υπογραφή.';

  @override
  String get epubEditUnsupportedZip =>
      'Το αρχείο αυτού του βιβλίου είναι δομημένο με τρόπο που δεν επιτρέπει '
      'την ασφαλή επανεγγραφή του.';

  @override
  String get epubEditNotABook => 'Αυτό το αρχείο δεν είναι βιβλίο EPUB.';

  @override
  String get epubEditUnreadable =>
      'Αυτό το βιβλίο δεν ήταν δυνατό να διαβαστεί για έλεγχο.';

  @override
  String epubEditLocked(String reason) => 'Μόνο για ανάγνωση: $reason';

  @override
  String epubEditChapterLocked(String reason) =>
      'Αυτό το κεφάλαιο δεν μπορεί να επεξεργαστεί: $reason';

  @override
  String epubEditChanged(int count) => count == 0
      ? 'Καμία αλλαγή'
      : count == 1
      ? '1 παράγραφος άλλαξε'
      : '$count παράγραφοι άλλαξαν';

  @override
  String get epubEditDraftKept => 'Πρόχειρο αποθηκευμένο σε αυτή τη συσκευή';

  @override
  String epubEditStrip(int count) => count == 1
      ? '1 παράγραφος προς αποθήκευση'
      : '$count παράγραφοι προς αποθήκευση';

  @override
  String get epubEditStripMerged =>
      'Το βιβλίο άλλαξε αφού γράψατε αυτές τις αλλαγές. Εφαρμόστηκαν ξανά '
      'εκεί όπου το κείμενο είναι το ίδιο.';

  @override
  String get epubEditContinue => 'Συνέχεια επεξεργασίας';

  @override
  String get epubEditDiscard => 'Απόρριψη';

  @override
  String get epubEditDiscardTitle => 'Απόρριψη των αλλαγών;';

  @override
  String get epubEditDiscardBody =>
      'Οι αλλαγές σε αυτό το βιβλίο που δεν έχουν αποθηκευτεί θα χαθούν. Αυτό '
      'δεν μπορεί να αναιρεθεί.';

  @override
  String epubEditUnplacedBanner(int count) => count == 1
      ? '1 από τις παραγράφους σας δεν μπόρεσε να τοποθετηθεί στο αλλαγμένο '
            'βιβλίο'
      : '$count από τις παραγράφους σας δεν μπόρεσαν να τοποθετηθούν στο '
            'αλλαγμένο βιβλίο';

  @override
  String get epubEditShow => 'Εμφάνιση';

  @override
  String get epubEditUnplacedTitle =>
      'Παράγραφοι που δεν μπόρεσαν να τοποθετηθούν';

  @override
  String get epubEditUnplacedBody =>
      'Το βιβλίο άλλαξε αφού τις γράψατε. Διατηρούνται εδώ μέχρι να τις '
      'βάλετε εκεί που ανήκουν ή να τις απορρίψετε.';

  @override
  String get epubEditCopy => 'Αντιγραφή';

  @override
  String get epubEditDismiss => 'Απόρριψη';

  @override
  String get epubEditBookChanged =>
      'Το βιβλίο άλλαξε στον δίσκο από τότε που άνοιξε. Διαβάζεται ξανά.';

  @override
  String get epubEditLoadFailed =>
      'Αυτό το κεφάλαιο δεν ήταν δυνατό να ανοιχτεί για επεξεργασία.';

  @override
  String epubEditEditorLabel(String chapter) => 'Επεξεργασία: $chapter';

  @override
  String get epubEditLineBreak => 'Αλλαγή γραμμής στην παράγραφο';

  @override
  String get epubEditNewParagraph => 'Νέα παράγραφος';

  @override
  String get epubEditLeaveTitle =>
      'Έξοδος με αλλαγές που δεν έχουν αποθηκευτεί;';

  @override
  String get epubEditLeaveBody =>
      'Οι αλλαγές σας δεν έχουν αποθηκευτεί ακόμη στο βιβλίο. Κρατήστε τις ως '
      'πρόχειρο σε αυτή τη συσκευή για να συνεχίσετε αργότερα ή απορρίψτε τις: '
      'αυτό δεν μπορεί να αναιρεθεί.';

  @override
  String get epubEditLeaveKeep => 'Διατήρηση προχείρου και έξοδος';

  @override
  String get epubEditPreviousChange => 'Προηγούμενη αλλαγή';

  @override
  String get epubEditNextChange => 'Επόμενη αλλαγή';

  @override
  String get epubEditNoChangeToShow =>
      'Δεν υπάρχει τίποτα να εμφανιστεί στο κείμενο: οι υπόλοιπες αλλαγές '
      'είναι παράγραφοι που αφαιρέσατε.';

  @override
  String get epubEditReadTooltip =>
      'Επιστροφή στην ανάγνωση. Οι αλλαγές σας μένουν ως πρόχειρο σε αυτή τη '
      'συσκευή.';

  @override
  String get epubEditSaveTooltip =>
      'Ελέγξτε τις αλλαγές και μετά αποθηκεύστε τις στο βιβλίο';

  @override
  String get epubEditCancelTooltip =>
      'Έξοδος από τον επεξεργαστή. Αν υπάρχουν αλλαγές, εσείς αποφασίζετε τι '
      'θα γίνουν.';

  @override
  String get epubReplaceTitle => 'Αντικατάσταση στο βιβλίο';

  @override
  String epubReplaceFound(int hits, int chapters) =>
      '${hits == 1 ? '1 αποτέλεσμα' : '$hits αποτελέσματα'} σε '
      '${chapters == 1 ? '1 κεφάλαιο' : '$chapters κεφάλαια'}';

  @override
  String epubReplaceChosen(int count) =>
      count == 1 ? '1 επιλεγμένο' : '$count επιλεγμένα';

  @override
  String get epubReplaceChooseAll => 'Επιλογή όλων των αποτελεσμάτων';

  @override
  String get epubReplaceScope =>
      'Η αναζήτηση γίνεται σε τίτλους, παραγράφους, στοιχεία λίστας, '
      'παραθέσεις και υποσημειώσεις· όχι σε πίνακες και κώδικα.';

  @override
  String epubReplaceButton(int count) => 'Αντικατάσταση επιλεγμένων ($count)';

  @override
  String epubReplaceRow(String before, String after) =>
      '«$before» γίνεται «$after»';

  @override
  String epubReplaceDone(int count) => 'Αντικαταστάθηκαν: $count.';

  @override
  String epubReplaceLeft(int count) => 'Δεν αντικαταστάθηκαν: $count';

  @override
  String get epubReplaceWhyLocked =>
      'σε κείμενο που δεν μπορεί να τροποποιηθεί';

  @override
  String get epubReplaceWhyChanged => 'το κείμενο άλλαξε στο μεταξύ';

  @override
  String get epubReplaceWhyEmpties => 'δεν θα έμενε τίποτα από την παράγραφο';

  @override
  String get epubReplaceWhyLink => 'ένας σύνδεσμος θα έμενε χωρίς κείμενο';

  @override
  String get epubReplaceWhyUnwritable =>
      'οι λέξεις δεν μπορούν να γραφτούν εκεί';

  @override
  String get epubReplaceWhyUnopened =>
      'το κεφάλαιο δεν ήταν δυνατό να ανοιχτεί';

  @override
  String get epubLockBytes =>
      'το κείμενό του δεν μπορεί να γραφτεί πίσω byte προς byte';

  @override
  String get epubLockNotXml => 'το κεφάλαιο δεν είναι σωστά δομημένο';

  @override
  String get epubLockNoBody => 'το κεφάλαιο δεν έχει κυρίως κείμενο';

  @override
  String get epubLockNotTraced => 'δεν βρέθηκε η θέση του στο βιβλίο';

  @override
  String get epubLockSeveralElements =>
      'αποτελείται από πολλά στοιχεία του βιβλίου';

  @override
  String get epubLockMergedCells => 'πίνακας με συγχωνευμένα κελιά';

  @override
  String get epubLockNestedTable => 'πίνακας μέσα σε πίνακα';

  @override
  String get epubLockUnevenRows =>
      'πίνακας με γραμμές που έχουν διαφορετικό αριθμό κελιών';

  @override
  String get epubLockSvg => 'διανυσματικό σχέδιο';

  @override
  String get epubLockFormula => 'τύπος';

  @override
  String get epubLockForeign =>
      'περιέχει στοιχείο που το κείμενο δεν μπορεί να κρατήσει';

  @override
  String get epubLockMissingPicture => 'εικόνα που δεν υπάρχει στο βιβλίο';

  @override
  String get epubLockCode => 'κώδικας';

  @override
  String get epubLockTerm => 'όρος λίστας ορισμών';

  @override
  String get epubLockCallout => 'πλαίσιο επισήμανσης ή διάγραμμα';

  @override
  String get epubLockTextAfterList => 'λέξεις μετά από εμφωλευμένη λίστα';

  @override
  String get epubLockFrontMatter => 'frontmatter';

  @override
  String get epubLockHtmlBlock => 'μπλοκ HTML';

  @override
  String get epubLockLinkDefinition => 'ορισμός συνδέσμου';

  @override
  String get epubLockColumns => 'στήλες';

  @override
  String get epubLockAppBlock => 'μπλοκ που ένα βιβλίο δεν μπορεί να περιέχει';

  @override
  String get epubLockContents => 'τα περιεχόμενα του βιβλίου';

  @override
  String epubFailNotStorable(String what) =>
      'Ένα βιβλίο δεν μπορεί να αποθηκεύσει αυτό: $what.';

  @override
  String get epubFailNoteAdded =>
      'Δεν μπορεί να προστεθεί υποσημείωση: οι υποσημειώσεις ενός κεφαλαίου '
      'ανήκουν στο βιβλίο.';

  @override
  String get epubFailNoteStillCited =>
      'Το κείμενο μιας υποσημείωσης αφαιρέθηκε ενώ το κεφάλαιο την παραθέτει '
      'ακόμη.';

  @override
  String get epubFailDanglingNote =>
      'Υπάρχει αναφορά σε υποσημείωση που δεν υπάρχει.';

  @override
  String get epubFailTableColumns =>
      'Οι στήλες ενός πίνακα δεν μπορούν να προστεθούν ή να αφαιρεθούν.';

  @override
  String get epubFailTableAlignment =>
      'Οι στήλες ενός πίνακα δεν μπορούν να έχουν στοίχιση.';

  @override
  String get epubFailTaskBox =>
      'Ένα πλαίσιο ελέγχου δεν μπορεί να προστεθεί σε στοιχείο λίστας ούτε να '
      'αφαιρεθεί από αυτό.';

  @override
  String get epubFailKindChange =>
      'Ένα μπλοκ δεν μπορεί να γίνει μπλοκ αυτού του είδους.';

  @override
  String get epubFailNoPlace =>
      'Δεν υπάρχει θέση στο κεφάλαιο για αυτό το μπλοκ.';

  @override
  String get epubFailFormatting =>
      'Η μορφοποίηση αυτής της παραγράφου δεν μπορεί να αλλάξει.';

  @override
  String get epubFailRunsMerge =>
      'Αν αφαιρεθεί, το κείμενο εκατέρωθεν θα ενωνόταν σε μία παράγραφο.';

  @override
  String get epubFailItemShape =>
      'Ένα στοιχείο λίστας ή μια υποσημείωση μπορεί να περιέχει μόνο ένα '
      'μπλοκ.';

  @override
  String get epubFailEmptyChapter => 'Το κεφάλαιο θα έμενε χωρίς κείμενο.';

  @override
  String get epubFailUnreadable =>
      'Ένα μπλοκ του βιβλίου δεν μπόρεσε να διαβαστεί με ασφάλεια.';

  @override
  String get epubFailMismatch =>
      'Το κεφάλαιο δεν θα διαβαζόταν πίσω όπως γράφτηκε.';

  @override
  String get epubFailMalformed => 'Το κεφάλαιο δεν θα ήταν σωστά δομημένο.';

  @override
  String get epubEditElsewhere =>
      'Αυτό το βιβλίο επεξεργάζεται σε άλλο σημείο.';

  @override
  String epubReviewTitleIn(int count, String book) => count == 1
      ? '1 παράγραφος άλλαξε στο «$book»'
      : '$count παράγραφοι άλλαξαν στο «$book»';

  @override
  String get epubReviewWorking => 'Ανάγνωση των αλλαγών σας…';

  @override
  String get epubReviewKindChanged => 'Άλλαξε';

  @override
  String get epubReviewKindReformatted => 'Άλλαξε η μορφοποίηση';

  @override
  String get epubReviewKindAdded => 'Προστέθηκε';

  @override
  String get epubReviewKindRemoved => 'Αφαιρέθηκε';

  @override
  String get epubReviewKindMoved => 'Μετακινήθηκε';

  @override
  String get epubReviewBefore => 'Πριν';

  @override
  String get epubReviewAfter => 'Μετά';

  @override
  String get epubReviewUndo => 'Αναίρεση αυτής της αλλαγής';

  @override
  String epubReviewHintFollow(int count) => count == 1
      ? '1 σημάδι στις σημειώσεις σας ενημερώνεται'
      : '$count σημάδια στις σημειώσεις σας ενημερώνονται';

  @override
  String epubReviewHintLost(int count) => count == 1
      ? '1 σημάδι μένει στη σημείωσή του, χωρίς θέση στο βιβλίο'
      : '$count σημάδια μένουν στις σημειώσεις τους, χωρίς θέση στο βιβλίο';

  @override
  String epubReviewHighlights(int count) => count == 1
      ? '1 επισήμανση ακολουθεί το κείμενο'
      : '$count επισημάνσεις ακολουθούν το κείμενο';

  @override
  String epubReviewAnnotations(int count) => count == 1
      ? '1 σχολιασμός ακολουθεί το κείμενο'
      : '$count σχολιασμοί ακολουθούν το κείμενο';

  @override
  String epubReviewBookmarks(int count) => count == 1
      ? '1 σελιδοδείκτης ακολουθεί το κείμενο'
      : '$count σελιδοδείκτες ακολουθούν το κείμενο';

  @override
  String epubReviewLinks(int count) => count == 1
      ? '1 σύνδεσμος προς αυτό το βιβλίο ενημερώνεται'
      : '$count σύνδεσμοι προς αυτό το βιβλίο ενημερώνονται';

  @override
  String epubReviewLost(int count) => count == 1
      ? '1 απόσπασμα δεν έχει πια θέση στο βιβλίο. Η επισήμανσή του μένει στη '
            'σημείωση.'
      : '$count αποσπάσματα δεν έχουν πια θέση στο βιβλίο. Οι επισημάνσεις '
            'τους μένουν στις σημειώσεις.';

  @override
  String epubReviewLostItem(String note, String quote) => '$note: «$quote»';

  @override
  String epubReviewQuotesKept(int count) => count == 1
      ? '1 παράθεση που αλλάξατε στις σημειώσεις σας μένει όπως είναι.'
      : '$count παραθέσεις που αλλάξατε στις σημειώσεις σας μένουν όπως είναι.';

  @override
  String epubReviewUnread(int count) => count == 1
      ? '1 σημείωση δεν μπόρεσε να διαβαστεί. Θα δοκιμαστεί ξανά όταν '
            'αποθηκεύσετε.'
      : '$count σημειώσεις δεν μπόρεσαν να διαβαστούν. Θα δοκιμαστούν ξανά '
            'όταν αποθηκεύσετε.';

  @override
  String get epubReviewTrash =>
      'Το βιβλίο όπως ήταν πηγαίνει στη σκουπιδιέρα, από όπου μπορείτε να το '
      'επαναφέρετε.';

  @override
  String epubReviewSyncSize(String size) =>
      'Ο συγχρονισμός θα στείλει ξανά ολόκληρο το αρχείο ($size).';

  @override
  String get epubReviewNoTrash =>
      'Η σκουπιδιέρα είναι απενεργοποιημένη: δεν υπάρχει δρόμος επιστροφής '
      'στο βιβλίο όπως ήταν.';

  @override
  String get epubReviewNoTrashConfirm => 'Αποθήκευση χωρίς δρόμο επιστροφής';

  @override
  String get epubReviewCannot => 'Αυτή η παράγραφος δεν μπορεί να γραφτεί';

  @override
  String get epubReviewGoTo => 'Μετάβαση στην παράγραφο';

  @override
  String get epubReviewSave => 'Αποθήκευση στο βιβλίο';

  @override
  String get epubReviewDiscardAll => 'Απόρριψη όλων';

  @override
  String get epubReviewKeepWriting => 'Συνέχεια γραφής';

  @override
  String get epubCoverMenu => 'Ορισμός εξωφύλλου…';

  @override
  String get epubCoverTitle => 'Ορισμός εξωφύλλου';

  @override
  String get epubCoverCurrent => 'Τρέχον εξώφυλλο';

  @override
  String get epubCoverNew => 'Νέο εξώφυλλο';

  @override
  String get epubCoverChoose => 'Επιλογή εικόνας…';

  @override
  String get epubCoverFromLibrary => 'Από τη βιβλιοθήκη…';

  @override
  String get epubCoverPaste => 'Επικόλληση εικόνας';

  @override
  String get epubCoverLink => 'Διεύθυνση εικόνας';

  @override
  String get epubCoverClipboardEmpty => 'Δεν υπάρχει εικόνα στο πρόχειρο.';

  @override
  String get epubCoverNotAPicture =>
      'Αυτή δεν είναι εικόνα που μπορεί να διαβάσει το Niman.';

  @override
  String get epubCoverTooLarge => 'Αυτή η εικόνα είναι πολύ μεγάλη.';

  @override
  String get epubRewriteUnsaved =>
      'Το βιβλίο βρίσκεται υπό επεξεργασία ή έχει αλλαγές που δεν έχουν '
      'αποθηκευτεί. Αποθηκεύστε ή απορρίψτε τις και μετά δοκιμάστε ξανά.';

  @override
  String get epubRewriteChangedOnDisk =>
      'Στο μεταξύ το βιβλίο άλλαξε στον δίσκο και δεν γράφτηκε τίποτα. '
      'Δοκιμάστε ξανά.';

  @override
  String get epubCoverSet => 'Το εξώφυλλο ορίστηκε.';

  @override
  String get epubCoverSetTrash =>
      'Το εξώφυλλο ορίστηκε. Το βιβλίο όπως ήταν βρίσκεται στον κάδο.';

  @override
  String get epubDetailsMenu => 'Επεξεργασία στοιχείων…';

  @override
  String get epubDetailsTitle => 'Επεξεργασία στοιχείων';

  @override
  String get epubDetailsTitleMissing => 'Ένα βιβλίο χρειάζεται τίτλο.';

  @override
  String get epubDetailsAddAuthor => 'Προσθήκη συγγραφέα';

  @override
  String get epubDetailsSortedAs => 'Ταξινόμηση ως';

  @override
  String get epubDetailsNumber => 'Αριθμός';

  @override
  String get epubDetailsNumberWrong =>
      'Γράψτε έναν αριθμό, για παράδειγμα 3 ή 2.5.';

  @override
  String get epubDetailsYear => 'Έτος';

  @override
  String get epubDetailsYearWrong =>
      'Γράψτε το έτος με ψηφία, για παράδειγμα 1923.';

  @override
  String get epubDetailsPublisher => 'Εκδότης';

  @override
  String get epubDetailsLanguageWrong =>
      'Γράψτε έναν κωδικό γλώσσας, για παράδειγμα el, en ή pt-BR.';

  @override
  String epubDetailsIdentifier(String id) => 'Αναγνωριστικό: $id';

  @override
  String get epubDetailsSubjects => 'Θέματα';

  @override
  String get epubDetailsAddSubject => 'Προσθήκη θέματος';

  @override
  String get epubDetailsDescriptionNote =>
      'Αυτή η περιγραφή έχει μορφοποίηση, που χάνεται αν την αλλάξετε.';

  @override
  String get epubDetailsSavedTrash =>
      'Αποθηκεύτηκε στο βιβλίο. Το βιβλίο όπως ήταν βρίσκεται στον κάδο.';

  @override
  String get epubContentsDamaged =>
      'Τα περιεχόμενα αυτού του βιβλίου βρίσκονται σε αρχείο με σφάλματα και '
      'δεν μπορούν να αλλάξουν.';

  @override
  String get epubContentsEdit => 'Επεξεργασία περιεχομένων';

  @override
  String get epubContentsNone => 'Αυτό το βιβλίο δεν έχει περιεχόμενα.';

  @override
  String get epubContentsAddHere => 'Προσθήκη καταχώρισης εδώ';

  @override
  String get epubContentsFind => 'Εύρεση επικεφαλίδων στο κείμενο';

  @override
  String get epubContentsNoHeadings =>
      'Το κείμενο δεν έχει επικεφαλίδες που να μην υπάρχουν ήδη στα '
      'περιεχόμενα.';

  @override
  String get epubContentsNote =>
      'Η αφαίρεση μιας καταχώρισης δεν αφαιρεί το κεφάλαιο: το κείμενο, οι '
      'επισημάνσεις και οι σύνδεσμοι μένουν στη θέση τους.';

  @override
  String get epubContentsNotShown =>
      'Δεν εμφανίζεται στην ανάγνωση: δεν έχει τίτλο ή δεν έχει τι να '
      'ανοίξει.';

  @override
  String get epubContentsFromText => 'Από το κείμενο';

  @override
  String get epubContentsDiffers =>
      'Αυτό το βιβλίο έχει δύο λίστες περιεχομένων, για νεότερες και για '
      'παλαιότερες συσκευές, και δεν συμφωνούν. Μόλις αποθηκευτούν, θα '
      'συμφωνούν.';

  @override
  String get epubContentsOnlyStart =>
      'Τίποτα σε αυτό το κεφάλαιο δεν μπορεί να σημειωθεί, οπότε η '
      'καταχώριση ανοίγει στην αρχή του.';

  @override
  String get epubContentsEmpty =>
      'Τα περιεχόμενα χρειάζονται τουλάχιστον μία καταχώριση.';

  @override
  String epubContentsLevel(int level) => 'Επίπεδο $level';

  @override
  String get shelfDescriptionMore => 'Εμφάνιση περισσότερων';

  @override
  String get shelfDescriptionLess => 'Εμφάνιση λιγότερων';

  @override
  String get epubReviewUnplacedNote =>
      'Δεν τοποθετήθηκε: μένει στο πρόχειρό σας';

  @override
  String get epubReviewEmpty => 'Δεν υπάρχει τίποτα για αποθήκευση.';

  @override
  String get epubReviewBroken => 'Οι αλλαγές δεν μπόρεσαν να ελεγχθούν.';

  @override
  String get epubReviewBrokenChanged =>
      'Το βιβλίο άλλαξε στον δίσκο. Επιστρέψτε στον επεξεργαστή: το βιβλίο θα '
      'διαβαστεί ξανά.';

  @override
  String get epubSaving => 'Αποθήκευση…';

  @override
  String get epubSaved => 'Αποθηκεύτηκε στο βιβλίο.';

  @override
  String get epubSaveChanged =>
      'Το βιβλίο άλλαξε στον δίσκο ενώ γράφατε. Οι αλλαγές σας εφαρμόστηκαν '
      'στο νέο κείμενό του: ελέγξτε τις και αποθηκεύστε ξανά.';

  @override
  String get epubSaveUnverified =>
      'Το νέο βιβλίο δεν ταίριαξε με το παλιό, γι’ αυτό δεν άλλαξε τίποτα.';

  @override
  String get epubSaveRefused =>
      'Αυτό το βιβλίο δεν μπορεί πια να επεξεργαστεί, γι’ αυτό δεν άλλαξε '
      'τίποτα.';

  @override
  String get epubSaveUnwritable =>
      'Το βιβλίο δεν μπόρεσε να γραφτεί: δεν υπάρχει χώρος ή άδεια. Δεν '
      'άλλαξε τίποτα.';

  @override
  String get epubSaveStale =>
      'Το κείμενο άλλαξε ενώ ελέγχονταν οι αλλαγές. Ελέγξτε τις και '
      'αποθηκεύστε ξανά.';

  @override
  String epubSavedNotesFailed(int count) => count == 1
      ? 'Το βιβλίο αποθηκεύτηκε, αλλά 1 σημείωση δεν μπόρεσε να ενημερωθεί.'
      : 'Το βιβλίο αποθηκεύτηκε, αλλά $count σημειώσεις δεν μπόρεσαν να '
            'ενημερωθούν.';

  @override
  String get epubSaveTryAgain => 'Νέα προσπάθεια';

  @override
  String get epubSaveUnexpected =>
      'Το βιβλίο δεν μπόρεσε να αποθηκευτεί. Δεν άλλαξε τίποτα· οι '
      'λεπτομέρειες είναι στο αρχείο καταγραφής.';

  @override
  String get epubShowControlsHint => 'Εμφάνιση των χειριστηρίων';
  @override
  String get epubStatusClockTitle => 'Ώρα σε πλήρη οθόνη';
  @override
  String get epubStatusBatteryTitle => 'Μπαταρία σε πλήρη οθόνη';
  @override
  String get epubStatusSubtitle => 'Όταν διαβάζετε βιβλίο σε πλήρη οθόνη';

  // Books: read aloud (#1276).
  @override
  String get readAloud => 'Ανάγνωση φωναχτά';
  @override
  String get readAloudFromHere => 'Ανάγνωση φωναχτά από εδώ';
  @override
  String get readAloudStop => 'Διακοπή ανάγνωσης';
  @override
  String get readAloudPrevious => 'Προηγούμενη παράγραφος';
  @override
  String get readAloudNext => 'Επόμενη παράγραφος';
  @override
  String get readAloudPause => 'Παύση';
  @override
  String get readAloudResume => 'Συνέχεια';
  @override
  String readAloudSpeed(String speed) => 'Ταχύτητα $speed';
  @override
  String get readAloudSpeedTitle => 'Ταχύτητα';
  @override
  String get readAloudVoice => 'Φωνή';
  @override
  String get readAloudVoiceTitle => 'Φωνή και ταχύτητα';
  @override
  String readAloudVoiceNumber(int n) => 'Φωνή $n';
  @override
  String get readAloudDefault => 'Προεπιλεγμένη φωνή';
  @override
  String get readAloudLanguage => 'Γλώσσα';
  @override
  String get readAloudFromBook => 'από το βιβλίο';
  @override
  String get readAloudOnDevice => 'στη συσκευή';
  @override
  String get readAloudNeedsNetwork => 'χρειάζεται δίκτυο';
  @override
  String readAloudListen(String voice) => 'Ακρόαση: $voice';
  @override
  String get readAloudSettings => 'Ρυθμίσεις μετατροπής κειμένου σε ομιλία';
  @override
  String get readAloudBackToVoice => 'Πίσω στη φωνή';
  @override
  String readAloudWhere(String chapter, int paragraph, int paragraphs) =>
      '$chapter · παράγραφος $paragraph από $paragraphs';
  @override
  String get readAloudPaused => 'Σε παύση';
  @override
  String get readAloudDeviceVoice => 'φωνή συσκευής';
  @override
  String readAloudNoVoiceTitle(String language) =>
      'Δεν υπάρχει φωνή για $language';
  @override
  String readAloudNoVoiceBody(String language) =>
      'Αυτό το βιβλίο είναι σε $language, αλλά η συσκευή δεν έχει φωνή για '
      'αυτή τη γλώσσα. Μπορείτε να εγκαταστήσετε μία στις ρυθμίσεις μετατροπής '
      'κειμένου σε ομιλία του συστήματος ή να το διαβάσετε με την '
      'προεπιλεγμένη φωνή.';
  @override
  String get readAloudUseDefault => 'Χρήση προεπιλεγμένης φωνής';
  @override
  String get readAloudInstallVoice => 'Εγκατάσταση φωνής';
  @override
  String get readAloudSample => 'Έτσι διαβάζει αυτή η φωνή.';
  @override
  String get readAloudChannel => 'Ανάγνωση φωναχτά';

  // Settings: preview mode.
  // Settings: editor formatting.
  @override
  String get linkTypeTitle => 'Μορφή συνδέσμου';
  @override
  String get linkTypeSubtitle =>
      'Τι ενσωματώνει το κουμπί συνδέσμων στον επεξεργαστή';
  @override
  String get linkTypeWikilink => 'Wikilink';
  @override
  String get linkTypeMarkdown => 'Markdown';
  @override
  String get linkUpdateTitle =>
      'Ενημέρωση συνδέσμων μετά από μετονομασία ή μετακίνηση';
  @override
  String get linkUpdateSubtitle =>
      'Τι συμβαίνει με τους συνδέσμους προς μια σημείωση ή φάκελο που '
      'μετονομάζεται ή μετακινείται';
  @override
  String get linkUpdateAutomatic => 'Αυτόματα';
  @override
  String get linkUpdateAsk => 'Ερώτηση κάθε φορά';
  @override
  String get linkUpdateNever => 'Ποτέ';
  @override
  String get linkUpdateAskTitle => 'Ενημέρωση των συνδέσμων;';
  @override
  String linkUpdateAskBody(int notes) =>
      'Σημειώσεις που οδηγούν σε ό,τι μετακινήθηκε: $notes. Να ενημερωθούν οι '
      'σύνδεσμοί τους;';
  @override
  String get linkUpdateConfirm => 'Ενημέρωση';
  @override
  String get linkUpdateKeep => 'Να μείνουν ως έχουν';
  @override
  String get newItemLocationTitle =>
      'Οι νέες σημειώσεις και φάκελοι πηγαίνουν στο';
  @override
  String get newItemLocationRoot => 'Ρίζα βιβλιοθήκης';
  @override
  String get newItemLocationOpenNote => 'Φάκελος της ανοιχτής σημείωσης';
  @override
  String get indentWidthTitle => 'Πλάτος εισαγωγής';
  @override
  String get indentWidthSubtitle =>
      'Κενά που προστίθενται ανά επίπεδο εισαγωγής στον επεξεργαστή';

  // Settings: language (T-L10N-04).
  @override
  String get languageTitle => 'Γλώσσα';
  @override
  String get languageSubtitle => 'Γλώσσα του κειμένου της ίδιας της εφαρμογής';
  @override
  String get languageSystem => 'Σύστημα';
  @override
  String get weekStartTitle => 'Πρώτη ημέρα της εβδομάδας';
  @override
  String get weekStartSubtitle =>
      'Από ποια ημέρα ξεκινούν την εβδομάδα τα ημερολόγια. Του συστήματος από '
      'προεπιλογή· μια ημέρα που επιλέγεται εδώ ισχύει σε κάθε συσκευή της '
      'βιβλιοθήκης.';
  @override
  String get weekStartSystem => 'Σύστημα';

  // List note kind (T-TK-02).
  @override
  String get listAddHint => 'Προσθήκη στοιχείου';
  @override
  String get listAddTooltip => 'Προσθήκη στοιχείου';
  @override
  String get listEmpty => 'Δεν υπάρχουν ακόμα στοιχεία';
  @override
  String get listDragHandleLabel => 'Επαναταξινόμηση στοιχείου';
  @override
  String get shoppingListName => 'Λίστα αγορών';
  @override
  String get checklistName => 'Λίστα ελέγχου';
  @override
  String get shoppingQuantityLabel => 'Ποσότητα';

  // Audio note kind (issue #56).
  @override
  String get audioEmpty => 'Δεν υπάρχουν ακόμα ηχογραφήσεις';
  @override
  String get audioRecord => 'Εγγραφή';
  @override
  String get audioStop => 'Διακοπή';
  @override
  String get audioPlay => 'Αναπαραγωγή';
  @override
  String get audioDelete => 'Διαγραφή ηχογράφησης';
  @override
  String get audioImport => 'Εισαγωγή αρχείου ήχου';
  @override
  String get audioRecording => 'Ηχογράφηση…';
  @override
  String get audioPermissionDenied =>
      'Δεν δόθηκε άδεια μικροφώνου — απαιτείται για την ηχογράφηση.';
  @override
  String get newAudioNoteTitle => 'Νέα φωνητική σημείωση';
  @override
  String get newAudioNoteDefault => 'Η ηχογράφησή μου';
  @override
  String get showAudioTooltip => 'Εμφάνιση ηχογραφήσεων';
  @override
  String get audioMessageHint => 'Γράψτε μια σημείωση…';
  @override
  String get audioSend => 'Αποστολή';
  @override
  String get audioRename => 'Μετονομασία ηχογράφησης';
  @override
  String get audioDescriptionHint => 'Περιγράψτε αυτή την ηχογράφηση…';
  @override
  String get audioEditDescription => 'Επεξεργασία περιγραφής';
  @override
  String get audioCopyDescription => 'Αντιγραφή περιγραφής';
  @override
  String get audioDescriptionCopied => 'Η περιγραφή αντιγράφηκε';
  @override
  String get audioDeleteNote => 'Διαγραφή σημείωσης';
  @override
  String get audioEditNote => 'Επεξεργασία σημείωσης';
  @override
  String get audioPause => 'Παύση';
  @override
  String get audioSpeed => 'Ταχύτητα αναπαραγωγής';
  @override
  String get audioEditTitle => 'Επεξεργασία τίτλου';
  @override
  String get audioTitleHint => 'Τίτλος ηχογράφησης…';
  @override
  String audioUntitled(int n) => 'Ηχογράφηση $n';
  @override
  String get audioMoreActions => 'Περισσότερες ενέργειες';
  @override
  String get audioDiscardRecording => 'Απόρριψη ηχογράφησης';
  @override
  String get audioPauseRecording => 'Παύση ηχογράφησης';
  @override
  String get audioResumeRecording => 'Συνέχιση ηχογράφησης';
  @override
  String get audioRecordingPaused => 'Σε παύση';
  @override
  String get audioSavingRecording => 'Αποθήκευση…';

  @override
  String get audioSlideUpToLock => 'Σύρετε προς τα πάνω για κλείδωμα';
  @override
  String get audioPlayFailed => 'Δεν ήταν δυνατή η αναπαραγωγή του ήχου';

  // Launcher quick actions (T-SC-02), in the order they are published.
  @override
  String get shortcutQuickNote => 'Γρήγορη σημείωση';
  @override
  String get trayOpen => 'Άνοιγμα του Niman';
  @override
  String get trayQuit => 'Έξοδος';
  @override
  String get closeToTrayTitle => 'Κλείσιμο στην περιοχή ειδοποιήσεων';
  @override
  String get closeToTraySubtitle =>
      'Το × του παραθύρου κρύβει το Niman και το αφήνει να τρέχει, ώστε οι '
      'υπενθυμίσεις να συνεχίζουν. Η έξοδος γίνεται από το μενού του '
      'εικονιδίου.';
  @override
  String get shortcutNewTodo => 'Νέο καθήκον';
  @override
  String get shortcutNewNote => 'Νέα σημείωση';
  @override
  String get shortcutNewList => 'Νέα λίστα';
  @override
  String get shortcutNewAudio => 'Νέα φωνητική σημείωση';
  @override
  String get shortcutToggleSidebar => 'Εμφάνιση ή κρύψη του δέντρου αρχείων';
  @override
  String get shortcutCloseTab => 'Κλείσιμο της τρέχουσας σημείωσης';
  @override
  String get shortcutReopenTab => 'Επαναφορά κλειστής καρτέλας';
  @override
  String get shortcutNextTab => 'Επόμενη ανοιχτή σημείωση';
  @override
  String get shortcutPreviousTab => 'Προηγούμενη ανοιχτή σημείωση';
  @override
  String get shortcutNoteBack => 'Πίσω';
  @override
  String get shortcutNoteForward => 'Εμπρός';
  @override
  String get shortcutEditorSection => 'Στον επεξεργαστή';
  @override
  String get shortcutFormatSection => 'Μορφοποίηση';
  @override
  String get shortcutCursorSection => 'Κέρσορας και επιλογή';
  @override
  String get cursorWordLeft => 'Λέξη αριστερά';
  @override
  String get cursorWordRight => 'Λέξη δεξιά';
  @override
  String get cursorRowStart => 'Αρχή της γραμμής στην οθόνη';
  @override
  String get cursorRowEnd => 'Τέλος της γραμμής στην οθόνη';
  @override
  String get cursorLineStart => 'Αρχή της γραμμής';
  @override
  String get cursorLineEnd => 'Τέλος της γραμμής';
  @override
  String get cursorNoteStart => 'Αρχή της σημείωσης';
  @override
  String get cursorNoteEnd => 'Τέλος της σημείωσης';
  @override
  String get cursorParagraphUp => 'Προηγούμενη παράγραφος';
  @override
  String get cursorParagraphDown => 'Επόμενη παράγραφος';
  @override
  String get cursorPageUp => 'Σελίδα επάνω';
  @override
  String get cursorPageDown => 'Σελίδα κάτω';
  @override
  String get cursorDeleteWordBefore => 'Διαγραφή της προηγούμενης λέξης';
  @override
  String get cursorDeleteWordAfter => 'Διαγραφή της επόμενης λέξης';
  @override
  String get cursorDeleteToLineStart => 'Διαγραφή έως την αρχή της γραμμής';
  @override
  String get cursorDeleteToLineEnd => 'Διαγραφή έως το τέλος της γραμμής';
  @override
  String cursorSelect(String what) => 'Επιλογή: $what';
  @override
  String get shortcutFind => 'Εύρεση';
  @override
  String get shortcutReplace => 'Εύρεση και αντικατάσταση';
  @override
  String get shortcutSavingNote =>
      'Οι αλλαγές αποθηκεύονται αυτόματα, οπότε δεν υπάρχει συντόμευση '
      'αποθήκευσης.';

  // Editor status bar.
  @override
  String get noteStatusLoading => 'Φόρτωση…';
  @override
  String get noteStatusSaving => 'Αποθήκευση…';
  @override
  String get noteStatusUnsaved => 'Μη αποθηκευμένο';
  @override
  String get noteStatusSaved => 'Αποθηκεύτηκε';
  @override
  String get noteStatusError => 'Σφάλμα';
  @override
  String get noteStatusSaveFailed => 'Δεν αποθηκεύτηκε · δοκιμή ξανά';
  @override
  String get noteSaveFailedSnack =>
      'Δεν ήταν δυνατή η αποθήκευση της σημείωσης. Το Niman θα δοκιμάσει ξανά.';
  @override
  String get noteStatusGone => 'Δεν υπάρχει στον δίσκο · αποθήκευση ξανά';
  @override
  String get noteGoneSnack =>
      'Αυτή η σημείωση δεν υπάρχει πια στον δίσκο. Το κείμενό της '
      'διατηρείται εδώ — πατήστε την κατάσταση για να την αποθηκεύσετε '
      'ξανά.';
  @override
  String noteHeldSaveFailed(String name) =>
      'Δεν ήταν δυνατή η αποθήκευση του «$name». Το κείμενό του '
      'διατηρείται στη μνήμη.';
  @override
  String get noteChangedOnDisk =>
      'Ένα άλλο πρόγραμμα άλλαξε αυτή τη σημείωση. Εκείνη η έκδοση φυλάχτηκε '
      'στο ιστορικό.';
  @override
  String get noteNotText =>
      'Αυτό το αρχείο δεν είναι σημείωση κειμένου, οπότε το '
      'Niman δεν μπορεί να το εμφανίσει εδώ.';
  @override
  String get noteReadAsWindows1252 =>
      'Αυτό το αρχείο δεν είναι UTF-8 και διαβάστηκε ως Windows-1252. Κατά '
      'την αποθήκευση θα γραφτεί ως UTF-8.';
  @override
  String get noteLoadFailed => 'Δεν ήταν δυνατό να ανοίξει αυτή η σημείωση.';
  @override
  String get noteLoadMissing =>
      'Το αρχείο αυτής της σημείωσης δεν υπάρχει πια στον δίσκο.';
  @override
  String get noteLoadDenied =>
      'Το Niman δεν έχει άδεια να διαβάσει αυτή τη σημείωση.';
  @override
  String get noteLoadLocked =>
      'Ένα άλλο πρόγραμμα χρησιμοποιεί αυτή τη σημείωση. Δοκιμάστε ξανά σε '
      'λίγο.';
  @override
  String wordCount(int count) => count == 1 ? '1 λέξη' : '$count λέξεις';
  @override
  String wordGoalTooltip(int count, int goal) =>
      'Στόχος λέξεων: $count / $goal';
  @override
  String get outlineTooltip => 'Περιεχόμενο';
  @override
  String get outlineNoHeadings => 'Δεν υπάρχουν τίτλοι';
  @override
  String get outlineNoTitle => '(χωρίς τίτλο)';

  // Editor toolbar: one name per button, used as its tooltip in the
  // editor and as its row title in the toolbar settings.
  @override
  String get toolbarBold => 'Έντονη';
  @override
  String get toolbarItalic => 'Πλάγια';
  @override
  String get toolbarStrikethrough => 'Με διαγραφή';

  @override
  String get toolbarHighlight => 'Επισήμανση';
  @override
  String get toolbarSuperscript => 'Υπεργράμματο';
  @override
  String get toolbarUnderline => 'Υπογράμμιση';
  @override
  String get toolbarLink => 'Σύνδεσμος';
  @override
  String get toolbarCode => 'Μπλοκ κώδικα';
  @override
  String get toolbarImage => 'Εισαγωγή εικόνας';
  @override
  String get toolbarTable => 'Πίνακας';

  @override
  String get toolbarColumns => 'Στήλες';

  @override
  String get columnsLeft => 'Αριστερή στήλη';

  @override
  String get columnsRight => 'Δεξιά στήλη';
  @override
  String get tableRow => 'Γραμμή';
  @override
  String get tableColumn => 'Στήλη';
  @override
  String get tableAddRowAbove => 'Εισαγωγή γραμμής από πάνω';
  @override
  String get tableAddRowBelow => 'Εισαγωγή γραμμής από κάτω';
  @override
  String get tableMoveRowUp => 'Μετακίνηση γραμμής πάνω';
  @override
  String get tableMoveRowDown => 'Μετακίνηση γραμμής κάτω';
  @override
  String get tableDuplicateRow => 'Διπλασιασμός γραμμής';
  @override
  String get tableDeleteRow => 'Διαγραφή γραμμής';
  @override
  String get tableAddColumnLeft => 'Εισαγωγή στήλης αριστερά';
  @override
  String get tableAddColumnRight => 'Εισαγωγή στήλης δεξιά';
  @override
  String get tableMoveColumnLeft => 'Μετακίνηση στήλης αριστερά';
  @override
  String get tableMoveColumnRight => 'Μετακίνηση στήλης δεξιά';
  @override
  String get tableAlignLeft => 'Στοίχιση αριστερά';
  @override
  String get tableAlignCenter => 'Στο κέντρο';
  @override
  String get tableAlignRight => 'Στοίχιση δεξιά';
  @override
  String get tableDuplicateColumn => 'Διπλασιασμός στήλης';
  @override
  String get tableDeleteColumn => 'Διαγραφή στήλης';
  @override
  String get tableSortAscending => 'Ταξινόμηση κατά στήλη (Α → Ω)';
  @override
  String get tableSortDescending => 'Ταξινόμηση κατά στήλη (Ω → Α)';
  @override
  String get tableAddRow => 'Προσθήκη γραμμής';
  @override
  String get tableAddColumn => 'Προσθήκη στήλης';
  @override
  String get cheatsheetTitle => 'Σκονάκι Markdown';
  @override
  String get cheatsheetCopy => 'Αντιγραφή';
  @override
  String get cheatsheetCopied => 'Αντιγράφηκε';
  @override
  String get copyCode => 'Αντιγραφή κώδικα';
  @override
  String get codeCopied => 'Ο κώδικας αντιγράφηκε';
  @override
  String get cheatsheetInsert => 'Εισαγωγή στη σημείωση';
  @override
  String get cheatHeadings => 'Επικεφαλίδες';
  @override
  String get cheatEmphasis => 'Έντονα, πλάγια, διαγραμμένα';
  @override
  String get cheatHtmlFormats => 'Υπογράμμιση, εκθέτης, δείκτης';
  @override
  String get cheatLists => 'Λίστες';
  @override
  String get cheatChecklists => 'Λίστες ελέγχου';
  @override
  String get cheatQuotes => 'Παραθέσεις';

  @override
  String get cheatCallouts => 'Πλαίσια επισήμανσης';
  @override
  String get cheatLinks => 'Σύνδεσμοι';
  @override
  String get cheatWikilinks => 'Σύνδεσμοι σε σημειώσεις';
  @override
  String get cheatEmbeds => 'Εικόνες και ενσωματώσεις';
  @override
  String get cheatTags => 'Ετικέτες';
  @override
  String get cheatInlineCode => 'Κώδικας σε πρόταση';
  @override
  String get cheatCodeBlocks => 'Μπλοκ κώδικα';
  @override
  String get cheatMath => 'Μαθηματικά';
  @override
  String get cheatTables => 'Πίνακες';

  @override
  String get cheatColumns => 'Στήλες';
  @override
  String get cheatFootnotes => 'Υποσημειώσεις';
  @override
  String get cheatRule => 'Οριζόντια γραμμή';
  @override
  String get cheatFrontmatter => 'Frontmatter';
  @override
  String get cheatEpubMetadata => 'Μεταδεδομένα EPUB';
  @override
  String get cheatTemplates => 'Σύμβολα κράτησης προτύπων';
  @override
  String get menuAddLink => 'Προσθήκη συνδέσμου';
  @override
  String get menuAddExternalLink => 'Προσθήκη εξωτερικού συνδέσμου';
  @override
  String get menuOpenLink => 'Άνοιγμα συνδέσμου';
  @override
  String get menuCopyLink => 'Αντιγραφή συνδέσμου';
  @override
  String get menuFormat => 'Μορφή';
  @override
  String get menuParagraph => 'Παράγραφος';
  @override
  String get menuInsert => 'Εισαγωγή';
  @override
  String get menuBody => 'Κανονικό κείμενο';
  @override
  String get formatSubscript => 'Δείκτης';
  @override
  String get formatInlineCode => 'Κώδικας';
  @override
  String get insertFootnote => 'Υποσημείωση';
  @override
  String get insertCallout => 'Πλαίσιο επισήμανσης';
  @override
  String get insertRule => 'Οριζόντια γραμμή';
  @override
  String get insertCodeBlock => 'Μπλοκ κώδικα';
  @override
  String get insertMathBlock => 'Μπλοκ μαθηματικών';
  @override
  String get menuHeadingWord => 'Επικεφαλίδα';
  @override
  String get toolbarHeading => 'Τίτλος';
  @override
  String get toolbarList => 'Λίστα';
  @override
  String get toolbarOrderedList => 'Αριθμημένη λίστα';
  @override
  String get toolbarChecklist => 'Λίστα ελέγχου';
  @override
  String get toolbarQuote => 'Παράθεση';
  @override
  String get toolbarIndent => 'Εισαγωγή';
  @override
  String get toolbarOutdent => 'Αφαίρεση εισαγωγής';

  // Editor tools (#136): the Tools button, the sheet it opens, and
  // the list count that is the first tool in it.
  @override
  String get toolbarTools => 'Εργαλεία';
  @override
  String get formatPanelOpen => 'Πίνακας μορφοποίησης';
  @override
  String get toolbarInlineMath => 'Μαθηματικός τύπος σε γραμμή';
  @override
  String get toolbarEmbedNote => 'Ενσωμάτωση σημείωσης';
  @override
  String get formatPanelBack => 'Επιστροφή στο πληκτρολόγιο';
  @override
  String get formatPanelBody => 'Κείμενο';
  @override
  String get formatPanelImage => 'Εικόνα';
  @override
  String get formatPanelNoImage =>
      'Εκτός βιβλιοθήκης δεν υπάρχει πού να αντιγραφεί η εικόνα';
  @override
  String get editorToolsTitle => 'Εργαλεία επεξεργαστή';
  @override
  String get toolCountListTitle => 'Μέτρηση λίστας';
  @override
  String get toolCountListSubtitle =>
      'Αθροίζει όσα απαριθμούν οι γραμμές, ως λίστα ελέγχου';
  @override
  String get toolCountListNeedsList =>
      'Αυτή η σημείωση δεν έχει λίστα για μέτρηση';
  @override
  String get tallySourceLabel => 'Λίστα';
  @override
  String get tallyCutLabel => 'Ανάγνωση κάθε γραμμής ως';
  @override
  String get tallyCutDash => 'Όνομα - τιμές';
  @override
  String get tallyCutColon => 'Όνομα: τιμές';
  @override
  String get tallyCutCommas => 'Τιμές χωρισμένες με κόμμα';
  @override
  String get tallyCutWhole => 'Όλη η γραμμή ως μία τιμή';
  @override
  String get tallySortLabel => 'Σειρά';
  @override
  String get tallySortCount => 'Πρώτα τα περισσότερα';
  @override
  String get tallySortAlphabetical => 'Αλφαβητικά';
  @override
  String get tallySortFirstSeen => 'Όπως αναγράφονται';
  @override
  String get tallyInsert => 'Εισαγωγή';
  @override
  String get tallyUpdate => 'Ενημέρωση';
  @override
  String get tallyNothingToCount => 'Δεν υπάρχει τίποτα να μετρηθεί εδώ';
  @override
  String get headingDialogTitle => 'Επίπεδο τίτλου';

  // Toolbar settings (T-TB-05).
  @override
  String get toolbarSettingsTitle => 'Γραμμή εργαλείων επεξεργαστή';
  @override
  String get toolbarSettingsHint =>
      'Σύρετε για επαναταξινόμηση. Το μάτι εμφανίζει ή κρύβει το '
      'κουμπί.';
  @override
  String get toolbarShowButton => 'Εμφάνιση';
  @override
  String get toolbarHideButton => 'Κρύψη';
  @override
  String get toolbarResetOrder => 'Επαναφορά προεπιλογών';

  // Preview switch (phone mode).
  @override
  String get showPreviewTooltip => 'Εμφάνιση προεπισκόπησης';
  @override
  String get showEditorTooltip => 'Εμφάνιση επεξεργαστή';
  @override
  String get noteModeEdit => 'Επεξεργασία';
  @override
  String get noteModeRead => 'Ανάγνωση';
  // Raw-HTML table fallback.

  // Search (T-M3-05).
  @override
  String get searchHint => 'Αναζήτηση σημειώσεων';
  @override
  String get searchModeWords => 'Λέξεις';
  @override
  String get searchModeContains => 'Περιέχει';
  @override
  String get searchEmptyHint =>
      'Πληκτρολογήστε για αναζήτηση στη βιβλιοθήκη. Προσθέστε φίλτρα όπως '
      '#ετικέτα, in:φάκελος ή status:draft· το κουμπί ? δείχνει τη σύνταξη';
  @override
  String get searchTooShortHint => 'Γράψτε τουλάχιστον 2 χαρακτήρες';
  @override
  String get searchBooksTitle => 'Αναζήτηση μέσα σε PDF και βιβλία';
  @override
  String get searchBooksSubtitle =>
      'Διαβάζει στο παρασκήνιο το κείμενο των PDF και EPUB της '
      'βιβλιοθήκης ώστε η αναζήτηση να μπορεί να το βρει. Διαρκεί από '
      'λεπτά έως ώρες, και οι λέξεις φυλάσσονται σε αρχείο μόνο σε '
      'αυτή τη συσκευή.';
  @override
  String searchBooksProgress(int done, int total) =>
      'Βιβλία που διαβάστηκαν: $done / $total';
  @override
  String searchBooksUnreadable(int count) =>
      'Δεν ήταν δυνατή η ανάγνωση: $count';
  @override
  String get searchBooksNone => 'Δεν υπάρχουν PDF ή EPUB στη βιβλιοθήκη';
  @override
  String get searchNoMatches => 'Δεν υπάρχουν ταυτοτήτες';
  @override
  String get searchLoadMore => 'Εμφάνιση περισσότερων';
  @override
  String get searchFiltersTooltip => 'Φίλτρα';
  @override
  String get searchFilterTag => 'Ετικέτα';
  @override
  String get searchFilterFolder => 'Φάκελος';
  @override
  String get searchFilterModifiedSince => 'Τροποποιήθηκε από';
  @override
  String get searchFilterModifiedBefore => 'Τροποποιήθηκε πριν';
  @override
  String get searchFilterCreatedSince => 'Δημιουργήθηκε από';
  @override
  String get searchFilterCreatedBefore => 'Δημιουργήθηκε πριν';
  @override
  String get searchFilterHasLinks => 'Έχει συνδέσμους';
  @override
  String get searchFilterHasTasks => 'Έχει ανοιχτές εργασίες';
  @override
  String get searchFilterType => 'Είδος σημείωσης';
  @override
  String get searchFilterLinksTo => 'Συνδέεται με';
  @override
  String get searchOrderRelevance => 'Συνάφεια';
  @override
  String get searchHelpTitle => 'Σύνταξη αναζήτησης';
  @override
  String get searchHelpWords =>
      'Και οι δύο λέξεις· η τελευταία και ως αρχή λέξης';
  @override
  String get searchHelpPhrase => 'Η ακριβής φράση';
  @override
  String get searchHelpNot => 'Χωρίς τη λέξη';
  @override
  String get searchHelpOr => 'Το ένα ή το άλλο (OR με κεφαλαία)';
  @override
  String get searchHelpTag => 'Έχει την ετικέτα';
  @override
  String get searchHelpField =>
      'Πεδίο frontmatter (ισχύει και το status = draft)';
  @override
  String get searchHelpFolder => 'Μέσα στον φάκελο';
  @override
  String get searchHelpDates =>
      'Τροποποιήθηκε ή δημιουργήθηκε: έτος, μήνας ή ημέρα, με > < >= <=';
  @override
  String get searchHelpCompare =>
      'σημειώσεις με βάση τον αριθμό ή την ημερομηνία μιας ιδιότητας, και '
      '18..30';
  @override
  String get searchHelpSort =>
      'με τη σειρά μιας ιδιότητας· με το μείον, πρώτα οι μεγαλύτερες';
  @override
  String get searchHelpLinks => 'Έχει σύνδεσμο σε άλλη σημείωση';
  @override
  String get searchHelpType => 'Σημειώσεις αυτού του είδους';
  @override
  String get searchHelpLinksTo => 'Σημειώσεις που συνδέονται με τη σημείωση';
  @override
  String get searchHelpNotes =>
      'Το OR ενώνει δύο λέξεις ή δύο φίλτρα· ανάμεσα σε λέξη και φίλτρο είναι '
      'απλώς η λέξη OR.';
  @override
  String get searchInFolderAction => 'Αναζήτηση σε αυτόν τον φάκελο';
  @override
  String get searchRecentTitle => 'Πρόσφατες αναζητήσεις';
  @override
  String get searchSavedTitle => 'Αποθηκευμένες αναζητήσεις';
  @override
  String get searchRemoveRecent => 'Αφαίρεση από τις πρόσφατες αναζητήσεις';
  @override
  String get searchSaveQuery => 'Αποθήκευση αυτής της αναζήτησης';
  @override
  String get searchUnsaveQuery => 'Αφαίρεση από τις αποθηκευμένες αναζητήσεις';
  @override
  String get searchSavedMoveToTop => 'Μετακίνηση στην κορυφή';
  @override
  String get searchStop => 'Διακοπή';
  @override
  String searchScanning(int scanned, int total) =>
      'Αναζήτηση… $scanned από $total σημειώσεις';
  @override
  String searchShowingFirst(int shown, int total) =>
      'Εμφάνιση των πρώτων $shown από $total';
  @override
  String searchTasksAndEvents(int count) => 'Εργασίες και συμβάντα · $count';
  @override
  String searchInBooks(int count) => 'Στα βιβλία · $count';
  @override
  String searchBookPage(String page) => 'Σελίδα $page';
  @override
  String searchNotes(int count) => 'Σημειώσεις · $count';
  @override
  String searchMatches(int count) =>
      count == 1 ? '1 αντιστοιχία' : '$count αντιστοιχίες';
  @override
  String searchMatchesAtLeast(int count) => '$count+ αντιστοιχίες';
  @override
  String get searchMatchesFurther => 'Αντιστοιχίες παρακάτω';
  @override
  String get searchLookingInIndex => 'Αναζήτηση στις λέξεις του ευρετηρίου…';
  @override
  String get searchInsideWords =>
      'Δεν βρέθηκαν ολόκληρες λέξεις — εμφανίζονται '
      'αντιστοιχίες μέσα σε λέξεις';
  @override
  String get searchNoWholeWords => 'Δεν βρέθηκαν ολόκληρες λέξεις';
  @override
  String get searchInsideWordsScan =>
      'Αναζήτηση μέσα σε λέξεις (διαβάζει όλες τις σημειώσεις)';
  @override
  String searchDidYouMean(String text) => 'Εννοούσατε $text;';
  @override
  String searchGoal(String scope) => 'Στόχος: $scope';

  // Replace (T-M3-10): the search screen's optional exact-word replace.
  @override
  String get replaceTooltip => 'Αντικατάσταση…';
  @override
  String get replaceInNoteAction => 'Αντικατάσταση σε αυτή τη σημείωση…';
  @override
  String get replaceInThisNote => 'Αντικατάσταση σε αυτή τη σημείωση';
  @override
  String get replaceWithLabel => 'Αντικατάσταση με';
  @override
  String get replaceCaseSensitive => 'Διακρίνει πεζά/κεφαλαία';
  @override
  String get replaceWholeWordsHint =>
      'αντικαθιστώνται μόνο ακριβείς ολόκληρες λέξεις';
  @override
  String get replaceConfirm => 'Αντικατάσταση';
  @override
  String get replaceCancel => 'Κλείσιμο';
  @override
  String get replaceUnavailable =>
      'Η αντικατάσταση δεν είναι διαθέσιμη αυτή τη στιγμή';

  // Replace in Contains mode and with a regular expression (#1463).
  @override
  String get replaceContainsHint =>
      'αντικαθίσταται κάθε εμφάνιση του κειμένου, ακόμη και μέσα σε λέξεις';
  @override
  String get replaceRegexHint =>
      r'η έκφραση διαβάζεται γραμμή προς γραμμή· το $1 εισάγει μια ομάδα';
  @override
  String replaceRegexInvalid(String message) => 'Μη έγκυρη έκφραση: $message';

  @override
  String get replaceRegexEmpty =>
      'Η έκφραση μπορεί να μην ταιριάζει με κανένα κείμενο και θα '
      'αντικαθιστούσε παντού: κάντε την να ταιριάζει με κάποιο κείμενο';
  @override
  String replaceScopeCapped(int count) =>
      'στις πρώτες $count σημειώσεις που βρέθηκαν: η προεπισκόπηση σταματά '
      'εκεί, η αντικατάσταση φτάνει σε κάθε σημείωση';
  // Editor find & replace (the classic in-note bar, re_editor's find
  // controller + NimanFindPanel).
  @override
  String get findInNoteTooltip => 'Εύρεση στη σημείωση';
  @override
  String get editorFindHint => 'Εύρεση';
  @override
  String get editorReplaceHint => 'Αντικατάσταση';
  @override
  String get editorFindCaseTooltip => 'Ταύτιση πεζών/κεφαλαίων';
  @override
  String get editorFindWholeWordTooltip => 'Ολόκληρες λέξεις';
  @override
  String get editorFindRegexTooltip => 'Κανονική έκφραση';
  @override
  String get editorFindInSelectionTooltip => 'Στην επιλογή';
  @override
  String get editorFindPreserveCaseTooltip => 'Διατήρηση πεζών/κεφαλαίων';
  @override
  String get editorFindInvalidPattern => 'Μη έγκυρο μοτίβο';
  @override
  String get editorFindPreviousTooltip => 'Προηγούμενο ταύτιμα';
  @override
  String get editorFindNextTooltip => 'Επόμενο ταύτιμα';
  @override
  String get editorFindCloseTooltip => 'Κλείσιμο αναζήτησης';
  @override
  String get readerFindListTooltip => 'Όλα τα αποτελέσματα';
  @override
  String get readerContentsFilter => 'Φίλτρο τίτλων';
  @override
  String get editorFindReplaceModeTooltip => 'Λειτουργία αντικατάστασης';
  @override
  String get editorReplaceOneTooltip => 'Αντικατάσταση αυτού του ταυτίματος';
  @override
  String get editorReplaceAllTooltip => 'Αντικατάσταση όλων';

  // Tags (T-M3-06).
  @override
  String get openTagsTooltip => 'Ετικέτες';
  @override
  String get tagsTitle => 'Ετικέτες';
  @override
  String get tagsEmpty =>
      'Δεν υπάρχουν ακόμα ετικέτες — προσθέστε #ετικέτα ή tags στο '
      'frontmatter';
  @override
  String get tagsBackTooltip => 'Επιστροφή στην αναζήτηση';
  @override
  String get tagsNotesEmpty => 'Δεν υπάρχουν σημειώσεις με αυτή την ετικέτα';
  @override
  String tagsNotesCapped(int limit) =>
      'Εμφανίζονται μόνο οι πρώτες $limit — αναζητήστε την ετικέτα για '
      'να περιορίσετε';

  // Renaming and merging a tag (#1459).
  @override
  String get tagRenameTitle => 'Μετονομασία ετικέτας';
  @override
  String get tagRenameField => 'Νέο όνομα';
  @override
  String tagRenameCount(int notes) => 'Θα ξαναγραφτούν $notes σημείωση(-εις)';
  @override
  String tagRenameMerge(String tag) =>
      'Η #$tag υπάρχει ήδη: οι δύο ετικέτες θα συγχωνευθούν';
  @override
  String get tagRenameMergeAction => 'Συγχώνευση';
  @override
  String get tagRenameInvalid =>
      'Μια ετικέτα αποτελείται από γράμματα, ψηφία, _ και -, με / ανάμεσα στα '
      'μέρη';
  @override
  String tagRenameDone(String tag, int notes) =>
      'Μετονομάστηκε σε #$tag σε $notes σημείωση(-εις)';
  @override
  String tagRenameFailed(int failed) => ' ($failed δεν γράφτηκαν)';

  // Following a renamed heading in the links to it (#1460).
  @override
  String headingLinksOffer(String from, String to, int notes) =>
      'Η επικεφαλίδα "$from" είναι τώρα "$to": ενημέρωση των συνδέσμων σε '
      '$notes σημείωση(-εις);';
  @override
  String headingLinksOfferMany(int headings, int notes) =>
      'Μετονομάστηκαν $headings επικεφαλίδες: ενημέρωση των συνδέσμων σε '
      '$notes σημείωση(-εις);';
  @override
  String get headingLinksUpdate => 'Ενημέρωση συνδέσμων';
  @override
  String headingLinksDone(int notes) =>
      'Οι σύνδεσμοι ενημερώθηκαν σε $notes σημείωση(-εις)';

  // Unlinked mentions of a note (#1461).
  @override
  String get unlinkedMentionsTitle => 'Αναφορές χωρίς σύνδεσμο';
  @override
  String get unlinkedMentionsEmpty =>
      'Καμία άλλη σημείωση δεν αναφέρει αυτήν χωρίς σύνδεσμο';
  @override
  String get unlinkedMentionsLink => 'Σύνδεση';

  // Link navigation (T-M3-07).
  @override
  String get unresolvedLinkTitle => 'Ο σύνδεσμος δεν βρέθηκε';
  @override
  String get headingNotFoundTitle => 'Ο τίτλος δεν βρέθηκε';
  @override
  String get blockNotFoundTitle => 'Το μπλοκ δεν βρέθηκε';
  @override
  String get ambiguousLinkTitle => 'Πολλές σημειώσεις ταυτίζονται';
  @override
  String get linksToNoteTitle => 'Σύνδεσμοι προς αυτή τη σημείωση';
  @override
  String get linksToNoteEmpty => 'Καμία σημείωση δεν παραπέμπει εδώ ακόμη';
  @override
  String get linksToNoteEmbed => 'ενσωματωμένη';
  @override
  String get linksToNoteFurther => 'Αναφέρεται πιο κάτω';
  @override
  String linksUpdating(int done, int total) =>
      'Ενημέρωση συνδέσμων: $done από $total';
  @override
  String get openLinkFailed => 'Δεν ήταν δυνατό το άνοιγμα του συνδέσμου';

  // Dead-link note creation (issue #78).
  @override
  String get missingNoteDialogTitle => 'Η σημείωση δεν υπάρχει';
  @override
  String missingNoteDialogBody(String path) => 'Δημιουργία «$path»;';

  // Task lists (T-TD-04).
  @override
  String get todoDone => 'Ολοκληρωμένα';

  // Filter row + sheet (T-TDM-03).
  @override
  String get todoAllDates => 'Όλες οι ημερομηνίες';
  @override
  String get todoFilter => 'Φίλτρα';
  @override
  String get todoNoTokens => 'Δεν υπάρχουν tokens σε αυτή τη λίστα';
  @override
  String get todoEmptyOpen => 'Δεν υπάρχουν ακόμα ανοιχτά καθήκοντα';
  @override
  String get todoEmptyFiltered => 'Δεν υπάρχουν καθήκοντα που ταυτίζονται';
  @override
  String get todoTitle => 'Καθήκοντα';
  @override
  String get todoAddTooltip => 'Προσθήκη καθήκοντος';

  // The todo.txt format help (T-TD-08).
  @override
  String get todoHelpTitle => 'Μορφή todo.txt';
  @override
  String get todoHelpTooltip => 'Βοήθεια μορφής';
  @override
  String get todoHelpIntro =>
      'Τα καθήκοντά σας είναι ένα απλό αρχείο κειμένου, ένα καθήκον '
      'ανά γραμμή. Η Niman γράφει τη σύνταξη για σας, αλλά δεν κρύβει '
      'τίποτα: μπορείτε να επεξεργαστείτε το αρχείο σε οποιονδήποτε '
      'επεξεργαστή, και η Niman θα το διαβάσει πίσω.';
  @override
  String get todoHelpFilesTitle => 'Δύο αρχεία';
  @override
  String get todoHelpFilesBody =>
      'Τα ανοιχτά καθήκοντα είναι στο todo.txt στη ρίζα της '
      'βιβλιοθήκης. Η ολοκλήρωση μετακινεί τη γραμμή του στο done.txt, '
      'ώστε το todo.txt να παραμείνει σύντομο. Αν μια ολοκληρωμένη '
      'γραμμή ξαναεμφανιστεί στο todo.txt, η Niman την αρχειώνει την '
      'επόμενη φορά που θα διαβάζει τα αρχεία.';
  @override
  String get todoHelpLineTitle => 'Ανατομία γραμμής';
  @override
  String get todoHelpLineBody =>
      'Ό,τι πριν την περιγραφή είναι προαιρετικό και πρέπει να '
      'έρχεται σε αυτή τη σειρά:';
  @override
  String get todoHelpDoneBody =>
      'Σημαίνει το καθήκον ολοκληρωμένο. Η Niman το προσθέτει όταν '
      'τσεκάρετε το κουτάκι.';
  @override
  String get todoHelpPriority => '(A) έως (Z)';
  @override
  String get todoHelpPriorityBody =>
      'Προτεραιότητα. Το A είναι το υψηλότερο. Εμφανίζεται ως σήμα στη '
      'λίστα.';
  @override
  String get todoHelpDatesBody =>
      'Ημερομηνία λήξης, μετά ημερομηνία δημιουργίας. Με μόνο μία '
      'ημερομηνία, αυτή είναι ημερομηνία δημιουργίας, εκτός αν η '
      'γραμμή ξεκινά με x.';
  @override
  String get todoHelpTokensTitle => 'Προγράμματα, πλαίσια και ετικέτες';
  @override
  String get todoHelpTokensBody =>
      'Οπουδήποτε στην περιγραφή, μια λέξη με ένα από αυτά τα πρόθεμα '
      'γίνεται chip με το οποίο μπορείτε να φιλτράρετε. Τίποτα δεν είναι '
      'προεξοφλημένο: το token υπάρχει μόλις το γράψετε.';
  @override
  String get todoHelpProjectBody =>
      'Τι είναι το καθήκον, π.χ. +κατασκευή ή +διπλωματική.';
  @override
  String get todoHelpContextBody =>
      'Πού ή πώς θα το εκτελέσετε, π.χ. @σπίτι ή @τηλέφωνο';
  @override
  String get todoHelpHashtagBody =>
      'Ελεύθερη ετικέτα, για ό,τι δεν καλύπτουν τα υπόλοιπα δύο';
  @override
  String get todoHelpTagsTitle => 'Ημερομηνίες και υπενθυμίσεις';
  @override
  String get todoHelpTagsBody =>
      'Αυτές είναι ετικέτες key:value. Η Niman τις γράφει από τον '
      'διάλογο καθήκοντος και τις διαβάζει όπου και αν εμφανιστούν στη '
      'γραμμή.';
  @override
  String get todoHelpDueBody =>
      'Ημερομηνία λήξης. Ορίζει το χρώμα του σήματος και τα φίλτρα '
      'λήξης.';
  @override
  String get todoHelpRemBody =>
      'Πότε αποστέλλεται η ειδοποίηση, στη τοπική σας ώρα. Εκτελείται '
      'ακόμα και με σβηστή οθόνη και με κλειστή εφαρμογή.';
  @override
  String get todoHelpRemDesktop =>
      'Στον desktop, η Niman πρέπει να τρέχει όταν έρθει η ώρα: η '
      'υπενθύμιση εμφανίζεται όσο η εφαρμογή είναι ανοιχτή, και αν '
      'είναι κλειστή τίποτα δεν εκτελείται.';
  @override
  String get todoHelpOtherBody =>
      'Αποθηκεύονται ακριβώς όπως έχουν γραφεί, οπότε οι ετικέτες από '
      'άλλες todo.txt εφαρμογές επιβιώνουν τη μεταγωγή. Η Niman δεν '
      'δρα σε αυτές. rec: included: ένα επαναλαμβανόμενο καθήκον δεν '
      'επαναλαμβάνεται ακόμα.';
  @override
  String get todoHelpEditTitle => 'Επεξεργασία εκτός Niman';
  @override
  String get todoHelpEditBody =>
      'Ένα καθήκον που δεν το πειράξατε επιστρέφει byte-to-byte, '
      'συμπεριλαμβανομένων των περίεργων διαστημάτων. Επεξεργαστείτε '
      'μία γραμμή και η Niman το ξαναγράφει μόνο αυτή τη γραμμή στην '
      'κανονική της μορφή, αφήνοντας το υπόλοιπο αρχείο ανέπαφο.';

  // Task dialog (T-TD-06).
  @override
  String get todoAddTitle => 'Προσθήκη καθήκοντος';
  @override
  String get todoEditTitle => 'Επεξεργασία καθήκοντος';
  @override
  String get todoDescriptionHint => 'Περιγραφή';
  @override
  String get todoCancel => 'Ακύρωση';
  @override
  String get todoSave => 'Αποθήκευση';
  @override
  String get todoEditAction => 'Επεξεργασία';
  @override
  String get todoDeleteAction => 'Διαγραφή';
  @override
  String get todoSetDue => 'Ορισμός προθεσμίας';
  @override
  String get todoDueTomorrow => 'Αύριο';
  @override
  String get todoDueNextWeek => 'Σε μία εβδομάδα';
  @override
  String get todoPickDate => 'Επιλογή ημερομηνίας…';
  @override
  String get todoQuickAddHint => 'Προσθήκη εργασίας — +έργο @πλαίσιο due:';

  // Task filters (T-TD-05).
  @override
  String get todoDueOverdue => 'Υπέρβασε';
  @override
  String get todoDueToday => 'Σήμερα';
  @override
  String get todoDueNext7 => 'Επόμενες 7 ημέρες';
  @override
  String get todoDueNoDate => 'Χωρίς ημερομηνία';
  @override
  String get todoSectionLater => 'Αργότερα';
  @override
  String todoSectionPriority(String letter) => 'Προτεραιότητα $letter';
  @override
  String get todoSectionNoPriority => 'Χωρίς προτεραιότητα';
  @override
  String get todoClearFilters => 'Καθαρισμός';
  @override
  String todoFilteredCount(int shown, int total) => '$shown από $total';
  @override
  String todoFilterActive(int count) => 'Φίλτρα · $count';
  @override
  String todoDoneOn(String date) => 'Ολοκληρώθηκε $date';
  @override
  String get todoRowDue => 'Λήξη';
  @override
  String get todoRowDueToday => 'Λήξη σήμερα';
  @override
  String get todoSortTooltip => 'Ταξινόμηση';
  @override
  String get todoSortDue => 'Ημερομηνία λήξης';
  @override
  String get todoSortPriority => 'Προτεραιότητα';
  @override
  String get todoSortCreation => 'Ημερομηνία δημιουργίας';

  // Task dialog pickers (T-TD-06).
  @override
  String get todoNoPriorityShort => 'Καμία';
  @override
  String get todoMorePriorities => 'Περισσότερα…';
  @override
  String get todoPriorityTitle => 'Προτεραιότητα';
  @override
  String get todoNoDueDate => 'Χωρίς ημερομηνία λήξης';
  @override
  String get todoNoReminder => 'Χωρίς υπενθύμιση';
  @override
  String get todoAddProject => '+ Πρόγραμμα';
  @override
  String get todoAddContext => '@ Πλαίσιο';
  @override
  String get todoAddHashtag => '# Ετικέτα';
  @override
  String get todoColumnProjects => 'Έργα';
  @override
  String get todoColumnContexts => 'Πλαίσια';
  @override
  String get todoColumnTags => 'Ετικέτες';

  // Task reminders (T-TD-07).
  @override
  String get todoReminderChannel => 'Υπενθυμίσεις καθήκοντων';
  @override
  String get todoReminderChannelDescription =>
      'Προγραμματισμένοι συναγμοί για καθήκοντα με ώρα υπενθύμισης.';
  @override
  String get todoReminderBody => 'Υπενθύμιση καθήκοντος';
  @override
  String get todoReminderFallbackTitle => 'Υπενθύμιση καθήκοντος';
  @override
  String get todoReminderBlocked =>
      'Οι ειδοποιήσεις είναι απενεργοποιημένες, οπότε οι υπενθυμίσεις '
      'δεν θα εμφανιστούν.';
  @override
  String get todoReminderBattery =>
      'Η βελτιστοποίηση μπαταρίας είναι ενεργοποιημένη για την Niman. '
      'Το σύστημα μπορεί να βάλει την εφαρμογή σε κατάσταση νύχτας και '
      'να χάσει τις αναμενόμενες υπενθυμίσεις.';
  @override
  String get todoReminderInexact =>
      'Αυτή η συσκευή δεν επιτρέπει ακριβείς συναγμούς, οπότε η '
      'υπενθύμιση μπορεί να φτάσει μερικά λεπτά αργότερα με σβηστή '
      'οθόνη.';
  @override
  String get reminderShowTokensTitle =>
      'Ετικέτες στις ειδοποιήσεις υπενθύμισης';
  @override
  String get reminderShowTokensSubtitle =>
      'Διατηρεί τα +έργο, @πλαίσιο και #ετικέτα στην ειδοποίηση. Αν είναι '
      'ανενεργό, μόνο το κείμενο της εργασίας.';
  @override
  String get todoReminderFixAction => 'Ανοίξτε τις ρυθμίσεις';
  @override
  String get todoReminderDismissAction => 'Απόρριψη';
  @override
  String get todoReminderDue => 'Λήξη';

  // Actions and buttons shared by the dialogs (T-L10N-06).
  @override
  String get actionOk => 'OK';
  @override
  String get actionCancel => 'Ακύρωση';
  @override
  String get actionDownload => 'Λήψη';
  @override
  String get actionCreate => 'Δημιουργία';
  @override
  String get actionNew => 'Νέο';
  @override
  String get actionSave => 'Αποθήκευση';
  @override
  String get actionClear => 'Εκκαθάριση';
  @override
  String get actionChoose => 'Επιλογή';
  @override
  String get actionDelete => 'Διαγραφή';
  @override
  String get actionRename => 'Μετανομασία';
  @override
  String get renameNameInvalid =>
      'Το όνομα περιέχει χαρακτήρα που το σύστημα αρχείων δεν δέχεται.';
  @override
  String renameNameTaken(String name) => 'Αυτός ο φάκελος έχει ήδη «$name».';
  @override
  String get actionMove => 'Μετακίνηση';
  @override
  String get actionDuplicate => 'Διπλότυπο';
  @override
  String get saveAndClose => 'Αποθήκευση και κλείσιμο';
  @override
  String get closeUnsavedTitle => 'Μη αποθηκευμένες αλλαγές';
  @override
  String closeUnsavedBody(List<String> names) {
    if (names.length == 1) {
      return 'Το «${names.first}» έχει αλλαγές που δεν έχουν '
          'αποθηκευτεί. Αποθήκευση πριν το κλείσιμο;';
    }
    return 'Στις ${names.length} σημειώσεις υπάρχουν αλλαγές που δεν '
        'έχουν αποθηκευτεί. Αποθήκευση πριν το κλείσιμο;';
  }

  @override
  String get closeSaveFailed => 'Δεν αποθηκεύτηκε. Είναι ακόμα ανοιχτό.';
  @override
  String get actionRestore => 'Επαναφορά';
  @override
  String get actionEmpty => 'Εκκένωση';

  // The shell: app bar, tabs and tree actions.
  @override
  String get hideSidebarTooltip => 'Απόκρυψη πλαισίου';
  @override
  String get showSidebarTooltip => 'Εμφάνιση πλαισίου';
  @override
  String get windowMinimizeTooltip => 'Ελαχιστοποίηση';
  @override
  String get windowMaximizeTooltip => 'Μεγιστοποίηση';
  @override
  String get windowRestoreTooltip => 'Επαναφορά';
  @override
  String get windowCloseTooltip => 'Κλείσιμο';
  @override
  String get tabFiles => 'Σημειώσεις';
  @override
  String get tabSearch => 'Αναζήτηση';
  @override
  String get tabSettings => 'Ρυθμίσεις';
  @override
  String get quickNoteTitle => 'Γρήγορη σημείωση';
  @override
  String get treeEmpty => 'Δεν υπάρχουν ακόμα σημειώσεις';
  @override
  String get railHidePlace => 'Απόκρυψη από τη γραμμή';
  @override
  String get emptyLibraryTitle => 'Δεν υπάρχει τίποτα εδώ ακόμη';
  @override
  String get emptyLibraryBody =>
      'Κάθε σημείωση είναι ένα αρχείο Markdown στον φάκελο που επιλέξατε.';
  @override
  String get emptyLibraryWrite => 'Γράψτε την πρώτη σημείωση';
  @override
  String get emptyLibraryWriteHint => 'Δώστε της όνομα και αρχίστε να γράφετε';
  @override
  String get emptyLibraryImportFolderHint => 'Ακόμη και ένα vault του Obsidian';
  @override
  String get emptyLibraryImportNotion => 'Εισαγωγή από το Notion';
  @override
  String get emptyLibraryImportNotionHint => 'Από το αρχείο εξαγωγής';
  @override
  String get selectANote => 'Επιλέξτε σημείωση';
  @override
  String get showListTooltip => 'Εμφάνιση λίστας';
  @override
  String get editRawTooltip => 'Επεξεργασία ως είναι';

  @override
  String get sortLastModified => 'Τελευταία τροποποίηση';

  @override
  String get sortDateCreated => 'Ημερομηνία δημιουργίας';

  @override
  String get sortSize => 'Μέγεθος';

  @override
  String get sortAscending => 'Αύξουσα';

  @override
  String get sortDescending => 'Φθίνουσα';
  @override
  String get viewList => 'Λίστα';
  @override
  String get viewGrid => 'Πλέγμα';
  @override
  String get viewGroup => 'Προβολή';
  @override
  String get folderUpTooltip => 'Πάνω (Alt+Πάνω)';
  @override
  String get breadcrumbMoreTooltip => 'Περισσότεροι φάκελοι';
  @override
  String get libraryCrumb => 'Βιβλιοθήκη';
  @override
  String folderEmpty(String name) => 'Τίποτα ακόμα στον $name';
  @override
  String get folderEmptyHint =>
      'Πατήστε + για να δημιουργήσετε σημείωση ή φάκελο.';
  @override
  String get newNoteTitle => 'Νέα σημείωση';
  @override
  String get newItemTooltip => 'Νέο';
  @override
  String get closeMenuTooltip => 'Κλείσιμο';
  @override
  String get shellActionFailed => 'Δεν ήταν δυνατή η ολοκλήρωση της ενέργειας';
  @override
  String get newFolderTitle => 'Νέος φάκελος';
  @override
  String get newNoteSameFolder => 'Νέα σημείωση στον ίδιο φάκελο';
  @override
  String get newFromTemplateSameFolder => 'Νέα από πρότυπο στον ίδιο φάκελο';
  @override
  String trashOriginalPath(String path) => 'ήταν στο $path';
  @override
  String get trashOriginalRoot => 'ήταν στη ρίζα της βιβλιοθήκης';
  @override
  String trashItemCount(int count) => count == 1
      ? '1 \u03c3\u03c4\u03bf\u03b9\u03c7\u03b5\u03af\u03bf'
      : '$count \u03c3\u03c4\u03bf\u03b9\u03c7\u03b5\u03af\u03b1';
  @override
  String get newNoteHere => 'Νέα σημείωση εδώ';
  @override
  String get newAudioNoteHere => 'Νέα φωνητική σημείωση εδώ';
  @override
  String get newSlidesHere => 'Νέα παρουσίαση εδώ';
  @override
  String get newFlashcardsHere => 'Νέες κάρτες εδώ';
  @override
  String get newFolderHere => 'Νέος φάκελος εδώ';
  @override
  String get newListNoteTitle => 'Νέα σημείωση-λίστα';
  @override
  String get newListNoteDefault => 'Η λίστα μου';
  @override
  String get setAsQuickNote => 'Ορισμός ως γρήγορη σημείωση';
  @override
  String get currentQuickNote => 'Τρέχουσα γρήγορη σημείωση';
  @override
  String pinnedSectionCount(int count) => 'Στιβαρωμένες · $count';
  @override
  String get templateFolderTitle => 'Φάκελος προτύπων';
  @override
  String get newFromTemplateTitle => 'Νέο από πρότυπο';
  @override
  String get newFromTemplateHere => 'Νέο από πρότυπο εδώ';
  @override
  String get templateOpenFailed => 'Δεν ήταν δυνατό το άνοιγμα του προτύπου';
  @override
  String get templateFormTitle => 'Συμπλήρωση προτύπου';
  @override
  String get templateFormBacklink => 'Συνδεδεμένο από';
  @override
  String get templateFormNoNote => 'Χωρίς σημείωση';
  @override
  String get templateFormPickNote => 'Επιλογή σημείωσης';

  // The template placeholder reference (T-TPL-08).
  @override
  String get templateHelpTitle => 'Στοιχεία αντικατάστασης στο πρότυπο';
  @override
  String get templateHelpSubtitle =>
      'Ημερομηνία, τίτλος και οι υπόλοιπες τιμές προς συμπλήρωση';
  @override
  String get quickNoteSubtitle =>
      'Η σημείωση που ανοίγει η καρτέλα Γρήγορη σημείωση';
  @override
  String get listFolderSubtitle => 'Οι νέες λίστες εργασιών';
  @override
  String get templateFolderSubtitle => 'Η πηγή του „Νέο από πρότυπο“';
  @override
  String get attachmentsFolderSubtitle => 'Εικόνες και ήχος σε μια σημείωση';
  @override
  String get templateHelpIntro =>
      'Μια πρότυπο είναι μια απλή σημείωση με κενά. Η δημιουργία '
      'σημείωσης από αυτήν αντιγράφει το κείμενο της και γεμίζει τα '
      'κενά.';
  @override
  String get templateHelpUnknown =>
      'Ένα στοιχείο αντικατάστασης που η Niman δεν το αναγνωρίζει '
      'παραμένει ακριβώς όπως γράφτηκε, οπότε το τυπογραφικό λάθος '
      'φαίνεται στη σημείωση αντί να σπάσει τη γραμμή.';
  @override
  String get templateHelpValuesTitle => 'Τιμές';
  @override
  String get templateHelpTitleBody =>
      'Το όνομα υπό το οποίο δημιουργείται η σημείωση.';
  @override
  String get templateHelpDateBody =>
      'Σήμερα και τρέχουσα ώρα. Και τα δύο λαμβάνουν μορφή: '
      '{{date:DD/MM/YYYY}}.';
  @override
  String get templateHelpNowBody => 'Ημερομηνία και ώρα μαζί.';
  @override
  String get templateHelpUuidBody =>
      'Νέο ταυτοποιητικό, διαφορετικό σε κάθε εμφάνιση.';
  @override
  String get templateHelpCounterBody =>
      'Αριθμός που αυξάνεται ανά όνομα, αποθηκευμένο δια της '
      'επανεκκίνησης: η πρώτη σημείωση γράφει 1, η επόμενη 2. Το ίδιο '
      'όνομα σε μία σημείωση γράφει τον ίδιο αριθμό. Συνδυάστε με '
      '|pad:3.';
  @override
  String get templateHelpCursorBody =>
      'Βάζει τον δροβιέρα εδώ όταν δημιουργείται η σημείωση. Ο '
      'μερικός όρος αυτός δεν γράφεται. Ο πρώτος μερικός όρος κερδίζει, '
      'χωρίς φίλτρα, μόνο νέες σημειώσεις — και το πληκτρολόγιο '
      'ανοίγει ακόμα και αν η αυτόματη εστίαση είναι απενεργοποιημένη.';
  @override
  String get templateHelpDatesTitle => 'Γραφή ημερομηνιών';
  @override
  String get templateHelpDatesBody =>
      'Αυτά εκπροσωπούν τμήματα της ημερομηνίας στη μορφή. Ό,τι άλλο '
      "είναι κατ' ουσία, και κείμενο σε απλούς χαρακτήρες είναι επίσης "
      "κατ' ουσία. Τα ονόματα των μηνών και των ημερών ακολουθούν τη "
      'γλώσσα της εφαρμογής.';
  @override
  String get templateHelpYear => 'έτος: 2026, 26';
  @override
  String get templateHelpMonth => 'μήνας: 03, 3, Μάρτιος, Μάρ';
  @override
  String get templateHelpDay => 'μέρα: 09, 9, Δευτέρα, Δευ';
  @override
  String get templateHelpTime => 'ώρες, λεπτά, δευτερόλεπτα';
  @override
  String get templateHelpWeek => 'Εβδομάδα ISO και τρίμηνο: 11, 11, 1';
  @override
  String get templateHelpFiltersTitle => 'Φίλτρα';
  @override
  String get templateHelpFiltersBody =>
      'Η τιμή μπορεί να ακολουθείται από φίλτρα, εφαρμοσμένα αριστερά '
      'προς τα δεξιά.';
  @override
  String get templateHelpCaseBody =>
      'Κεφαλαίο, πεζό και πρώτη κεφαλαία του κάθε λέξης — μια λέξη που '
      'γράψατε με κεφαλαίο παραμένει αναλλοίωτη.';
  @override
  String get templateHelpSlugBody =>
      'Η μορφή του κειμένου για συνδέσμους, για να χτίσετε wikilinks.';
  @override
  String get templateHelpPadBody =>
      'Κόβει το τέλος. Συμπληρώνει με μηδενικά έως το πλάτος. '
      'Χρησιμοποιεί εναλλακτική όταν η τιμή είναι άδεια.';
  @override
  String get templateHelpShiftBody =>
      'Μετακινεί την ημερομηνία κατά ημέρες, εβδομάδες, μήνες ή έτη — '
      'παρουσίαση την επόμενη εβδομάδα, αρχείο του προηγούμενου μήνα.';
  @override
  String get templateHelpSnapBody =>
      'Προσαρμόζει την ημερομηνία στην αρχή ή το τέλος της εβδομάδας, '
      'του μήνα ή του έτους.';
  @override
  String get templateHelpAskTitle => 'Κάτι σας ρωτάει';
  @override
  String get templateHelpAskBody =>
      'Μια φόρμα εμφανίζεται πριν δημιουργηθεί η σημείωση, ένα πεδίο '
      'ανά ερώτηση — και ένα για σύνδεσμο επιστροφής αν το πρότυπο το '
      'ζητήσει. Το ίδιο όνομα δύο φορές είναι μία ερώτηση, και η '
      'απάντηση της γεμίζει όλες τις εμφανίσεις — φάκελος και όνομα '
      'αρχείου περιλαμβάνονται.';
  @override
  String get templateHelpAskFieldBody =>
      'Πεδίο εγγραφής. Το κείμενο μετά τους δύο διπλούς άστελκους είναι '
      'αυτό με το οποίο ξεκινά.';
  @override
  String get templateHelpChoiceBody =>
      'Επιλογή από λίστα, διαχωρισμένη με κόμματα.';
  @override
  String get templateHelpWhereTitle => 'Πού πάει η σημείωση';
  @override
  String get templateHelpWhereBody =>
      'Αυτό δεν είναι κείμενο: είναι οδηγίες, και ζουν στο μπλοκ '
      'niman: στο ίδιο το frontmatter του προτύπου. Το μπλοκ '
      'υποστηρίζεται και στη συνέχεια αφαιρείται, οπότε δεν '
      'εμφανίζεται ποτέ στη σημείωση. Οι τιμές του μπορούν να '
      'περιέχουν στοιχεία αντικατάστασης.';
  @override
  String get templateHelpFolderBody =>
      'Ο φάκελος όπου δημιουργείται η σημείωση, που δημιουργείται αν '
      'δεν υπάρχει. Αν το λείπει, η σημείωση πηγαίνει εκεί που ήσασταν.';
  @override
  String get templateHelpFilenameBody =>
      'Πώς ονομάζεται η σημείωση. Ένα πρότυπο που το δηλώνει δεν '
      'ερωτάται για όνομα.';
  @override
  String get templateHelpAppendBody =>
      'Προσθέτει στη σημείωση αν αυτή ήδη υπάρχει, αντί να δημιουργήσει '
      'δεύτερη. Αυτό μετατρέπει έναν μήνα συζητήσεων σε ένα αρχείο.';
  @override
  String get templateHelpOpenBody =>
      'Τι γίνεται μόλις υπάρχει η σημείωση: επεξεργαστής (προεπιλογή), '
      'προεπισκόπηση ή τίποτα — η σημείωση υπογραμμίζεται και εσείς '
      'μένετε εκεί που ήσασταν.';
  @override
  String get templateHelpAroundTitle => 'Από πού προέρχεται';
  @override
  String get templateHelpParentBody =>
      'Η σημείωση που επιλέγεται στη φόρμα, η οποία προτείνει αυτή που '
      'είναι στην οθόνη. Γράψτε [[{{parent}}]] για σύνδεσμο επιστροφής '
      'προς αυτήν.';
  @override
  String get templateHelpFolderValueBody =>
      'Ο φάκελος όπου καταλήγει η σημείωση.';
  @override
  String get templateHelpProjectBody =>
      'Ο φάκελος του έργου όπου δημιουργείται η σημείωση· κενός έξω από έργο.';
  @override
  String get templateHelpClipboardBody =>
      'Τι υπάρχει στο πρόχειρο, και η επιλογή του επεξεργαστή όταν η '
      'σημείωση ξεκινά από αυτή.';
  @override
  String get templateHelpIncludeTitle => 'Επαναχρήση τμήματος';
  @override
  String get templateHelpIncludeBody =>
      'Ενσωματώνει άλλο ένα πρότυπο, οπότε δέκα πρότυπα μπορούν να '
      'μοιράζονται μία λίστα ελέγχου. Αναζητείται πρώτα στον φάκελο '
      'των προτύπων, και το .md μπορεί να παραληφθεί. Οι ερωτήσεις του '
      'προστίθενται στην ίδια φόρμα.';
  @override
  String get templateHelpExampleTitle => 'Όλα μαζί';

  // What an {{include:…}} that could not be pasted leaves behind (T-TPL-06).
  @override
  String includeMissing(String path) => '⚠ Δεν υπάρχει πρότυπο «$path»';
  @override
  String includeCycle(String path) => '⚠ Το «$path» περιλαμβάνει τον εαυτό του';
  @override
  String includeTooDeep(String path) =>
      '⚠ Το «$path» είναι ενταγμένο πολύ βαθιά';
  @override
  String get frontmatterTitle => 'Ιδιότητες';
  @override
  String get frontmatterPanelTitle => 'Πίνακας ιδιοτήτων';
  @override
  String get frontmatterPanelSubtitle =>
      'Δείχνει τις ιδιότητες της σημείωσης από πάνω. Κλειστός μέχρι '
      'να τον ανοίξετε.';

  @override
  String get frontmatterPanelInSourceTitle =>
      'Πίνακας ιδιοτήτων στη λειτουργία πηγής';
  @override
  String get frontmatterPanelInSourceSubtitle =>
      'Εμφάνιση και πάνω από το πηγαίο κείμενο, όπου το μπλοκ '
      'frontmatter φαίνεται ήδη.';

  @override
  String get convertHtmlOnPasteTitle => 'Μετατροπή HTML κατά την επικόλληση';

  @override
  String get convertHtmlOnPasteSubtitle =>
      'Το κείμενο που αντιγράφεται από μια ιστοσελίδα επικολλάται ως '
      'Markdown. Η εντολή «Επικόλληση ως Markdown» επικολλά τότε απλό '
      'κείμενο.';
  @override
  String get smartTypographyTitle => 'Έξυπνη τυπογραφία';
  @override
  String get smartTypographySubtitle =>
      'Κατά την πληκτρολόγηση, τα ίσια εισαγωγικά γίνονται '
      'τυπογραφικά ανάλογα με τη γλώσσα της σημείωσης, το -- '
      'γίνεται ενωτικό (en), το --- πλατιά παύλα (em) και το ... '
      'αποσιωπητικά. Ποτέ σε κώδικα, τύπους ή ιδιότητες.';
  @override
  String get frontmatterShowRaw => 'Ακατέργαστο YAML';
  @override
  String get frontmatterShowFields => 'Πεδία';
  @override
  String get frontmatterAddField => 'Προσθήκη ιδιότητας';
  @override
  String get frontmatterNewField => 'Νέα ιδιότητα';
  @override
  String get frontmatterEditField => 'Επεξεργασία ιδιότητας';
  @override
  String get frontmatterKeyLabel => 'Κλειδί';
  @override
  String get frontmatterValueLabel => 'Τιμή';
  @override
  String get frontmatterTypeLabel => 'Τύπος';
  @override
  String get frontmatterListHint => 'Χωρίστε τα στοιχεία με κόμματα';
  @override
  String get frontmatterRemoveField => 'Αφαίρεση ιδιότητας';
  @override
  String get frontmatterNoFields => 'Καμία ιδιότητα';
  @override
  String get frontmatterKeyUnavailable =>
      'Αυτή η ιδιότητα υπάρχει ήδη και δεν μπορεί να επεξεργαστεί εδώ.';
  @override
  String get frontmatterTypeText => 'κείμενο';
  @override
  String get frontmatterTypeNumber => 'αριθμός';
  @override
  String get frontmatterTypeDate => 'ημερομηνία';
  @override
  String get frontmatterTypeBoolean => 'λογικό';
  @override
  String get frontmatterTypeList => 'λίστα';
  @override
  String frontmatterInvalid(String reason) =>
      'Το frontmatter δεν διαβάζεται: $reason';
  @override
  String templateFrontmatterInvalid(String template, String reason) =>
      'Το frontmatter του «$template» δεν διαβάζεται, οπότε ο φάκελός '
      'και το όνομα αρχείου του δεν έκαναν τίποτα: $reason';
  @override
  String get templatePickerTitle => 'Επιλογή προτύπου';
  @override
  String templatePickerEmpty(String folder) =>
      'Δεν υπάρχουν ακόμα πρότυπα. Τοποθετήστε μια σημείωση στο $folder/ '
      'και θα γίνει μία.';

  // Tree actions.
  @override
  String get actionPin => 'Στιβάρισμα';
  @override
  String get actionUnpin => 'Αποστιβάρισμα';
  @override
  String get pinToWidget => 'Σταθεροποίηση στο widget';
  @override
  String get pinnedForWidget =>
      'Σταθεροποιήθηκε: τοποθετήστε το widget Σημειώσεων στην αρχική οθόνη';
  @override
  String get pinWidgetUnavailable =>
      'Τα widgets της αρχικής οθόνης είναι διαθέσιμα στο Android';

  @override
  String get widgetOffTodo =>
      'Τα καθήκοντα είναι απενεργοποιημένα σε αυτή τη βιβλιοθήκη';
  @override
  String get widgetOffStudy =>
      'Η μελέτη είναι απενεργοποιημένη σε αυτή τη βιβλιοθήκη';
  @override
  String get widgetOffWidgets =>
      'Τα widgets της αρχικής οθόνης είναι '
      'απενεργοποιημένα σε αυτή τη βιβλιοθήκη';
  @override
  String get widgetOpenFeatures => 'Άνοιγμα λειτουργιών';

  // Handing a note's file to the OS (issue #76).
  @override
  String get openInFileManager => 'Εμφάνιση στη διαχείριση αρχείων';
  @override
  String get openInDefaultApp => 'Άνοιγμα με την προεπιλεγμένη εφαρμογή';
  @override
  String get newTab => 'Νέα καρτέλα';
  @override
  String get launcherRecent => 'Πρόσφατες σημειώσεις';
  @override
  String get openNotesTooltip => 'Ανοιχτές σημειώσεις';
  @override
  String get closeTabTooltip => 'Κλείσιμο';
  @override
  String get openInNewTab => 'Άνοιγμα σε νέα καρτέλα';
  @override
  String get splitRight => 'Διαίρεση δεξιά';
  @override
  String get splitDown => 'Διαίρεση κάτω';
  @override
  String get moveToOtherPane => 'Μετακίνηση στο άλλο τμήμα';
  @override
  String get openBeside => 'Άνοιγμα στο πλάι';
  @override
  String get actionOpen => 'Άνοιγμα';
  @override
  String get revealInTree => 'Εμφάνιση στο δέντρο';
  @override
  String get closeAllNotes => 'Κλείσιμο όλων';
  @override
  String get tabCloseOthers => 'Κλείσιμο των άλλων';
  @override
  String get tabCloseToRight => 'Κλείσιμο προς τα δεξιά';
  @override
  String get copyPathAction => 'Αντιγραφή διαδρομής';
  @override
  String get copyAsWikilinkAction => 'Αντιγραφή ως wikilink';
  @override
  String get sidePanelTooltip => 'Εμφάνιση ή απόκρυψη του πλαϊνού πίνακα';
  @override
  String get historyAllVersions => 'Όλες οι εκδόσεις';
  @override
  String get commandPaletteTitle => 'Παλέτα εντολών';
  @override
  String get goToNoteTitle => 'Μετάβαση σε σημείωση';
  @override
  String get paletteGroupNote => 'Σημείωση';
  @override
  String get paletteGroupEditor => 'Επεξεργαστής';
  @override
  String get paletteGroupView => 'Προβολή';
  @override
  String get paletteGroupLibrary => 'Βιβλιοθήκη';
  @override
  String get paletteGroupGoTo => 'Μετάβαση';
  @override
  String get appMenuTooltip => 'Μενού';
  @override
  String get appMenuHelp => 'Βοήθεια';
  @override
  String get macMenuWindow => 'Παράθυρο';
  @override
  String get paletteGroupJournal => 'Ημερολόγιο';
  @override
  String get journalToday => 'Σημερινή καταχώριση';
  @override
  String get journalPrevious => 'Προηγούμενη καταχώριση';
  @override
  String get journalNext => 'Επόμενη καταχώριση';
  @override
  String get commandNeedJournalEntry =>
      'Χρειάζεται ανοιχτή καταχώριση ημερολογίου';
  @override
  String journalCreateAsk(String day) =>
      'Δεν υπάρχει ακόμη καταχώριση για $day. Να δημιουργηθεί;';
  @override
  String journalTemplateMissing(String path) =>
      'Το πρότυπο ημερολογίου $path δεν διαβάστηκε: η καταχώριση '
      'δημιουργήθηκε χωρίς αυτό.';
  @override
  String get journalIntro =>
      'Μία σημείωση την ημέρα, από πρότυπο, την πρώτη φορά που ανοίγεις '
      'εκείνη την ημέρα. Αυτές οι ρυθμίσεις ταξιδεύουν με τη βιβλιοθήκη.';
  @override
  String get journalFolderTitle => 'Φάκελος ημερολογίου';
  @override
  String get journalFolderSubtitle => 'Πού πηγαίνουν οι καταχωρίσεις';
  @override
  String get journalEntryNameTitle => 'Όνομα καταχώρισης';
  @override
  String get journalEntryNameSubtitle =>
      'YYYY, MM ή M, DD ή D για την ημερομηνία· η / φτιάχνει φάκελο· το '
      "κείμενο σε 'εισαγωγικά' μένει όπως είναι";
  @override
  String journalEntryNamePreview(String path) => 'Σημερινή καταχώριση: $path';
  @override
  String get journalEntryNameInvalid =>
      'Χρειάζονται YYYY, μήνας (MM ή M) και ημέρα (DD ή D), και τίποτα που '
      'δεν χωράει σε όνομα αρχείου';
  @override
  String get journalTemplateTitle => 'Πρότυπο';
  @override
  String get journalTemplateSubtitle => 'Με τι ξεκινά μια νέα καταχώριση';
  @override
  String get journalTemplateNone => 'Κανένα: επικεφαλίδα με την ημερομηνία';
  @override
  String get journalDayStartTitle => 'Η νέα ημέρα ξεκινά στις';
  @override
  String get journalDayStartSubtitle =>
      'Ξενυχτάς; Στις 04:00 η νύχτα μένει στην προηγούμενη ημέρα';
  @override
  String get journalRecent => 'Πρόσφατα';
  @override
  String journalStreak(int days) => 'Σερί σε ημέρες: $days';
  @override
  String get journalOnThisDay => 'Την ίδια μέρα';
  @override
  String get journalWeeklyReview => 'Εβδομαδιαία ανασκόπηση';
  @override
  String get journalTasksDone => 'Ολοκληρωμένες εργασίες';
  @override
  String get journalWeekEmpty => 'Τίποτα αυτή την εβδομάδα';
  @override
  String get journalNoEntry => 'Καμία καταχώριση για αυτή την ημέρα';
  @override
  String get journalOpenEntry => 'Άνοιγμα';
  @override
  String get journalNewEntry => 'Νέα καταχώριση ημερολογίου';
  @override
  String get journalShowCalendar => 'Εμφάνιση ημερολογίου';
  @override
  String get journalFabToday => 'Σημερινή καταχώριση ημερολογίου';
  @override
  String get journalEvents => 'Συμβάντα';
  @override
  String get journalDayEntry => 'Καταχώριση της ημέρας';
  @override
  String get journalDayTasks => 'Καθήκοντα της ημέρας';
  @override
  String journalWeek(int week) => 'Εβδομάδα $week';
  @override
  String journalDueOn(String day) => 'Προθεσμία $day';
  @override
  String get commandsTitle => 'Εντολές';
  @override
  String get commandsIntro =>
      'Η παλέτα εντολών προσφέρει μόνο τις εντολές που μπορούν να εκτελεστούν '
      'εκεί που βρίσκεστε. Εδώ είναι όλες, και πότε εμφανίζεται η καθεμία.';
  @override
  String get commandsKeysNote =>
      'Εδώ δεν αλλάζει τίποτα. Τα πλήκτρα είναι αυτά που ορίζονται στην '
      'ενότητα «Συντόμευση πληκτρολογίου» και ακολουθούν κάθε αλλαγή εκεί.';
  @override
  String get commandsOpenShortcuts =>
      'Αλλαγή πλήκτρων στην ενότητα «Συντόμευση πληκτρολογίου»';
  @override
  String get commandsChangeKeyTooltip =>
      'Αλλαγή στην ενότητα «Συντόμευση πληκτρολογίου»';
  @override
  String get commandsSubtitle =>
      'Τι μπορεί να εκτελέσει η παλέτα εντολών, και πότε';
  @override
  String get keyboardShortcutsSubtitle => 'Αλλαγή των πλήκτρων κάθε εντολής';
  @override
  String get commandNeedNone => 'Πάντα διαθέσιμη';
  @override
  String get commandNeedOpenNote => 'Χρειάζεται ανοιχτή σημείωση';
  @override
  String get commandNeedTextNote => 'Χρειάζεται ανοιχτή σημείωση κειμένου';
  @override
  String get commandNeedProseNote => 'Χρειάζεται σημείωση πεζού λόγου';
  @override
  String get commandNeedWideWindow => 'Μόνο σε φαρδύ παράθυρο';
  @override
  String get commandNeedDesktop => 'Μόνο σε υπολογιστή';
  @override
  String get commandNeedNotInZen => 'Όχι σε λειτουργία Zen';
  @override
  String get commandNeedZenRoom =>
      'Υπολογιστής, με σημείωση ανοιχτή σε καρτέλα';
  @override
  String get commandNeedPreview =>
      'Με ενεργή προεπισκόπηση, σε σημείωση κειμένου';
  @override
  String get commandNeedTwoEditors => 'Με ενεργούς και τους δύο επεξεργαστές';
  @override
  String get searchBoxLabel => 'Αναζήτηση ή εκτέλεση';
  @override
  String get searchCloseTooltip => 'Κλείσιμο αναζήτησης';
  @override
  String get paletteAll => 'Όλα';
  @override
  String get paletteShowAllBeside => 'Εμφάνιση όλων των αποτελεσμάτων στο πλάι';
  @override
  String get paletteShowAll => 'Εμφάνιση όλων των αποτελεσμάτων';
  @override
  String paletteNewNote(String text) => 'Νέα σημείωση «$text»';
  @override
  String get paletteFilterFooter => 'tab για φιλτράρισμα';
  @override
  String get paletteHint => 'Αναζήτηση σημειώσεων, καθηκόντων και εντολών';
  @override
  String get paletteNoResults => 'Κανένα αποτέλεσμα';
  @override
  String get paletteCommands => 'Εντολές';
  @override
  String get paletteNotes => 'Σημειώσεις';
  @override
  String get paletteFooter =>
      '↑↓ για μετακίνηση · ↵ για χρήση · esc για κλείσιμο';
  @override
  String get paletteFooterTouch =>
      'Πατήστε για χρήση · η πινέζα το κρατά επάνω';
  @override
  String get palettePinned => 'Καρφιτσωμένα';
  @override
  String get palettePin => 'Καρφίτσωμα';
  @override
  String get paletteUnpin => 'Ξεκαρφίτσωμα';
  @override
  String get palettePinFooter => 'alt+P για καρφίτσωμα';
  @override
  String get spellCheckScanning => 'Έλεγχος σημείωσης…';
  @override
  String get spellCheckAgain => 'Νέος έλεγχος';
  @override
  String spellCheckCapped(int count) =>
      'Εμφανίζονται τα πρώτα $count: διορθώστε μερικά και ελέγξτε ξανά για '
      'τα υπόλοιπα';
  @override
  String get dropHint =>
      'Αφήστε αρχεία Markdown για να ανοίξουν ή έναν φάκελο για εισαγωγή';
  @override
  String get dropNothing =>
      'Η επιφάνεια εργασίας δεν παρέδωσε αρχεία σε αυτή την απόθεση.';
  @override
  String get importFolderAction => 'Εισαγωγή';
  @override
  String get notionImportTitle => 'Εισαγωγή εξαγωγής Notion';
  @override
  String get notionImportFailed =>
      'Δεν ήταν δυνατή η εισαγωγή της εξαγωγής Notion';
  @override
  String get icsImportTitle => 'Εισαγωγή συμβάντων από αρχείο .ics';
  @override
  String get icsExportTitle => 'Εξαγωγή συμβάντων σε αρχείο .ics';
  @override
  String icsImported(int count) => 'Εισαγόμενα συμβάντα: $count';
  @override
  String icsDuplicates(int count) => 'Ήδη στο ημερολόγιο: $count';
  @override
  String icsExpanded(int events, int lines) =>
      'Επαναλαμβανόμενα συμβάντα γραμμένα ανά ημέρα: $events, ως $lines '
      'συμβάντα';
  @override
  String icsUnsupported(int count) =>
      'Επαναλαμβανόμενα συμβάντα μόνο την πρώτη ημέρα: $count';
  @override
  String icsSkipped(int count) => 'Παραλείφθηκαν: $count';
  @override
  String get icsImportFailed => 'Δεν ήταν δυνατή η εισαγωγή αυτού του αρχείου';
  @override
  String icsExported(int count) => 'Εξαγόμενα συμβάντα: $count';
  @override
  String get icsExportAll => 'Όλα τα συμβάντα';
  @override
  String get icsExportRange => 'Επιλογή περιόδου…';
  @override
  String get icsExportQuestion => 'Ποια συμβάντα να εξαχθούν;';
  @override
  String dropRejected(String names) =>
      'Εδώ ανοίγουν μόνο αρχεία Markdown, βιβλία EPUB και φάκελοι: $names';
  @override
  String importFolderTitle(String name) => 'Εισαγωγή «$name»;';
  @override
  String importFolderBody(int count) =>
      'Τα αρχεία Markdown του ($count) αντιγράφονται σε νέο φάκελο της '
      'βιβλιοθήκης. Ο φάκελος που αφήσατε μένει ως έχει.';
  @override
  String importFolderDone(String folder) => 'Εισήχθη στο $folder';
  @override
  String importFolderEmpty(String name) => 'Κανένα αρχείο Markdown στο $name';
  @override
  String get importFolderSettingsTitle => 'Εισαγωγή φακέλου';
  @override
  String importFolderBodyPages(int notes, int pages) =>
      'Τα αρχεία Markdown του ($notes) αντιγράφονται και οι ιστοσελίδες του '
      '($pages) μετατρέπονται σε σημειώσεις, σε νέο φάκελο της βιβλιοθήκης. Ο '
      'αρχικός φάκελος μένει ως έχει.';
  @override
  String get importFolderTooLarge =>
      'Αυτός ο φάκελος είναι πολύ μεγάλος για εισαγωγή';
  @override
  String get importFolderFailed => 'Δεν ήταν δυνατή η εισαγωγή του φακέλου';
  @override
  String get importFolderReading => 'Ανάγνωση του φακέλου…';
  @override
  String importFolderSkipped(String folder, int count) =>
      'Εισήχθη στο $folder (αρχεία που παραλείφθηκαν: $count)';
  @override
  String get epubConvertCommand => 'Μετατροπή EPUB σε Markdown…';
  @override
  String get epubConvertSettingsTitle => 'Μετατροπή ενός EPUB σε Markdown';
  @override
  String get epubConvertReading => 'Ανάγνωση του βιβλίου…';
  @override
  String get convertPerChapter => 'Μία σημείωση ανά κεφάλαιο';
  @override
  String convertPerChapterDetail(int notes, int folders) =>
      'Σημειώσεις: $notes · φάκελοι: $folders';
  @override
  String get convertOneNote => 'Μία σημείωση';
  @override
  String get convertOneNoteDetail => 'Όλο το βιβλίο σε μία σημείωση';
  @override
  String get convertInto => 'Σε';
  @override
  String get convertTargetNote => 'Σημείωση Markdown';
  @override
  String get convertStart => 'Μετατροπή';
  @override
  String convertProgress(int done, int total) => 'Εγγραφή $done από $total';
  @override
  String convertDone(String made, int notes, int pictures) =>
      'Μετατράπηκε σε $made (σημειώσεις: $notes, εικόνες: $pictures)';
  @override
  String get epubConvertProtected =>
      'Αυτό το βιβλίο είναι προστατευμένο (DRM): το κείμενό του δεν μπορεί να '
      'μετατραπεί';
  @override
  String epubConvertNotABook(String name) =>
      'Το «$name» δεν είναι αναγνώσιμο EPUB';
  @override
  String get epubConvertTooLarge =>
      'Αυτό το βιβλίο είναι πολύ μεγάλο για μετατροπή';
  @override
  String get addBookToLibrary => 'Προσθήκη στη βιβλιοθήκη';
  @override
  String addBookFailed(String name) =>
      'Δεν ήταν δυνατή η προσθήκη του $name στη βιβλιοθήκη';
  @override
  String get convertChapterName => 'Κεφάλαιο {n}';
  @override
  String get convertOpening => 'Προλογικές σελίδες';
  @override
  String get convertContents => 'Περιεχόμενα';
  @override
  String get epubConvertPickTitle => 'Επιλέξτε ένα EPUB για μετατροπή';
  @override
  String get htmlConvertCommand => 'Μετατροπή HTML σε Markdown…';
  @override
  String get htmlConvertSettingsTitle => 'Μετατροπή αρχείου HTML σε Markdown';
  @override
  String get htmlConvertPickTitle => 'Επιλέξτε ένα αρχείο HTML για μετατροπή';
  @override
  String get htmlConvertReading => 'Ανάγνωση της σελίδας…';
  @override
  String htmlConvertMany(int count) => 'Αρχεία HTML: $count';
  @override
  String htmlConvertUnreadable(String name) =>
      'Το «$name» δεν ήταν δυνατό να διαβαστεί';
  @override
  String get htmlConvertTooLarge =>
      'Αυτή η σελίδα είναι πολύ μεγάλη για μετατροπή';
  @override
  String get htmlConvertCharset =>
      'Η κωδικοποίηση κειμένου αυτής της σελίδας δεν υποστηρίζεται';
  @override
  String get htmlDropTitle => 'Τι να γίνει με το HTML που αφήσατε;';
  @override
  String get htmlDropConvertDetail =>
      'Δημιουργία σημείωσης από τη σελίδα, μαζί με τις εικόνες της';
  @override
  String get htmlDropAttach => 'Επισύναψη';
  @override
  String get htmlDropAttachDetail =>
      'Το αρχείο μένει με την ανοιχτή σημείωση, ως έχει';
  @override
  String get htmlDropBoth => 'Επισύναψη και μετατροπή';
  @override
  String get htmlDropBothDetail =>
      'Το αρχείο μένει με την ανοιχτή σημείωση και '
      'δημιουργείται σημείωση από τη σελίδα';
  @override
  String get htmlDropNeedsNote =>
      'Η επισύναψη απαιτεί μια ανοιχτή σημείωση στη βιβλιοθήκη';
  @override
  String get openFileTitle => 'Άνοιγμα αρχείου';
  @override
  String get outsideFileNote =>
      'Εκτός βιβλιοθήκης: αποθηκεύεται εκεί που είναι, χωρίς ευρετήριο, '
      'χωρίς ιστορικό, οι σύνδεσμοι δεν ακολουθούνται';
  @override
  String get typewriterOn => 'Ενεργοποίηση λειτουργίας γραφομηχανής';
  @override
  String get typewriterOff => 'Απενεργοποίηση λειτουργίας γραφομηχανής';
  @override
  String get typewriterTitle => 'Λειτουργία γραφομηχανής';
  @override
  String get formatNoteTitle => 'Τακτοποίηση του Markdown';
  @override
  String get formatNoteDone => 'Η σημείωση τακτοποιήθηκε.';
  @override
  String get exportTitle => 'Εξαγωγή';

  // Where an export goes: outside the app or into the library.
  @override
  String get exportDestinationOutside => 'Εκτός της εφαρμογής';
  @override
  String get exportDestinationOutsideDetail =>
      'Αποθηκεύεται όπου επιλέξετε, με το παράθυρο του συστήματος';
  @override
  String get exportDestinationLibrary => 'Στη βιβλιοθήκη';
  @override
  String get exportDestinationLibraryDetail =>
      'Γράφεται σε έναν φάκελο αυτής της βιβλιοθήκης';
  @override
  String exportDestinationWhat(String format, String name) =>
      'Εξαγωγή του «$name» ως $format';

  // Settings: export (#1285).
  @override
  String get settingsSectionExport => 'Εξαγωγή';
  @override
  String get pdfPaperTitle => 'Χαρτί PDF';
  @override
  String get pdfPaperSubtitle =>
      'Το φύλλο στο οποίο τυπώνεται ένα εξαγόμενο PDF, για όλες τις '
      'βιβλιοθήκες';
  @override
  String get exportFormatMarkdown => 'Markdown';
  @override
  String get exportFormatHtml => 'HTML';
  @override
  String exportDone(String place) => 'Εξήχθη στο $place';
  @override
  String exportFailed(Object error) => 'Η εξαγωγή απέτυχε: $error';
  @override
  String get exportSelectionName => 'Επιλογή';
  @override
  String get exportLibraryTitle => 'Εξαγωγή βιβλιοθήκης…';
  @override
  String get exportNoteTitle => 'Εξαγωγή σημείωσης…';
  @override
  String get exportNoteOpenOne => 'Ανοίξτε μια σημείωση για να την εξαγάγετε';
  @override
  String get exportFormatPdf => 'PDF';

  @override
  String get exportFormatEpub => 'EPUB';

  @override
  String get exportEpubNoMetadataTitle => 'Βιβλίο χωρίς μεταδεδομένα';
  @override
  String get exportEpubNoIndex =>
      'Αυτός ο φάκελος δεν έχει index.md στη ρίζα του. Το βιβλίο θα '
      'φέρει το όνομα του φακέλου και κανέναν συγγραφέα, εξώφυλλο ή '
      'σειρά.';
  @override
  String get exportEpubNoFrontmatter =>
      'Το index.md δεν έχει frontmatter. Το βιβλίο θα φέρει το όνομα '
      'του φακέλου και κανέναν συγγραφέα, εξώφυλλο ή σειρά.';
  @override
  String get exportAnyway => 'Εξαγωγή παρόλα αυτά';
  @override
  String get exportPdfPicture =>
      'Το PDF είναι εικόνα των σελίδων· εγκαταστήστε ένα πρόγραμμα '
      'περιήγησης για επιλέξιμο κείμενο.';

  @override
  String exportPdfEngineFailed(Object reason) =>
      'Ο μηχανισμός PDF απέτυχε ($reason): η σημείωση σχεδιάστηκε ως '
      'εικόνα.';

  @override
  String get exportPdfNoEngineTitle => 'PDF ως εικόνα';

  @override
  String get exportPdfNoEngine =>
      'Δεν βρέθηκε πρόγραμμα περιήγησης σε αυτόν τον υπολογιστή. Η '
      'σημείωση σχεδιάζεται ως εικόνα των σελίδων: το κείμενο δεν '
      'μπορεί να επιλεγεί ή να αναζητηθεί, και μια μεγάλη σημείωση '
      'παίρνει περισσότερο χρόνο.';
  @override
  String get lintFixAll => 'Διόρθωση όλων';
  @override
  String get lintTooLong => 'Αυτή η σημείωση είναι πολύ μεγάλη για έλεγχο εδώ.';
  @override
  String get formatNoteAlreadyTidy => 'Η σημείωση ήταν ήδη τακτοποιημένη.';
  @override
  String get lintRulesTitle => 'Κανόνες Markdown';
  @override
  String get lintRulesSubtitle =>
      'Τι τακτοποιεί: κενές γραμμές σε λίστες, πλαίσια εργασιών, κενά μετά '
      'τον δείκτη και μπλοκ κώδικα.';
  @override
  String get lintRulesReset => 'Επαναφορά προεπιλογών';
  @override
  String lintRulesValue(int on, int all) =>
      on >= all ? 'Όλοι $all' : '$on από $all';
  @override
  String get lintRuleTightLists => 'Πυκνές λίστες';
  @override
  String get lintRuleTaskMarker => 'Πλαίσια εργασιών';
  @override
  String get lintRuleListSpacing => 'Διαστήματα λίστας';
  @override
  String get lintRuleClosingFence => 'Κλείσιμο μπλοκ κώδικα';
  @override
  String get lintRuleFenceLanguage => 'Γλώσσα μπλοκ κώδικα';
  @override
  String get lintRuleJoinWrappedItems => 'Ένωση αναδιπλωμένων στοιχείων λίστας';
  @override
  String get lintRuleJoinParagraphLines => 'Ένωση αναδιπλωμένων παραγράφων';
  @override
  String get lintRuleSplitParagraphLines =>
      'Διαχωρισμός γραμμών σε παραγράφους';
  @override
  String get lintRuleHardBreaksAsParagraphs =>
      'Οι αναγκαστικές αλλαγές γραμμής γίνονται παράγραφοι';
  @override
  String get tidyOnCloseTitle => 'Τακτοποίηση του Markdown στο κλείσιμο';
  @override
  String get tidyOnCloseSubtitle =>
      'Όταν κλείνετε μια σημείωση που επεξεργαστήκατε, το Markdown της '
      'τακτοποιείται όπως με την εντολή «Τακτοποίηση του Markdown». Οι '
      'σημειώσεις άνω των 4 MB μένουν όπως είναι.';
  @override
  String get typewriterSubtitle =>
      'Η γραμμή που γράφετε μένει στη μέση του επεξεργαστή';
  @override
  String get zenMode => 'Λειτουργία Ζεν';
  @override
  String get zoomIn => 'Μεγέθυνση';
  @override
  String get zoomOut => 'Σμίκρυνση';
  @override
  String get zoomReset => 'Επαναφορά μεγέθυνσης';
  @override
  String get zenModeEnter => 'Είσοδος σε λειτουργία Ζεν';
  @override
  String get zenModeLeave => 'Έξοδος από τη λειτουργία Ζεν';
  @override
  String get keySpace => 'Διάστημα';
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
  String get keyArrowUp => 'Πάνω';
  @override
  String get keyArrowDown => 'Κάτω';
  @override
  String get keyArrowLeft => 'Αριστερά';
  @override
  String get keyArrowRight => 'Δεξιά';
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
  String get shortcutNone => 'Χωρίς συντόμευση';
  @override
  String get shortcutRestoreDefaults => 'Επαναφορά προεπιλογών';
  @override
  String get shortcutRestoreDefaultsConfirm =>
      'Να επανέλθουν όλες οι συντομεύσεις όπως τις παρέχει το Niman;';
  @override
  String get shortcutRevert => 'Επιστροφή στην προεπιλογή';
  @override
  String get shortcutClear => 'Αφαίρεση συντόμευσης';
  @override
  String get shortcutCapturePrompt =>
      'Πατήστε τα πλήκτρα. Καταγράφονται και τα Esc και Tab: έξοδος με την '
      'Ακύρωση.';
  @override
  String get shortcutCaptureNeedsModifier =>
      'Προσθέστε Ctrl, Alt ή Meta: ένα πλήκτρο μόνο του είναι για '
      'πληκτρολόγηση.';
  @override
  String get shortcutMove => 'Μετακίνηση';
  @override
  String get shortcutUseAnyway => 'Χρήση ούτως ή άλλως';
  @override
  String get shortcutUndo => 'Αναίρεση';
  @override
  String get shortcutRedo => 'Επανάληψη';
  @override
  String shortcutCaptureTitle(String command) => 'Πλήκτρα για «$command»';
  @override
  String shortcutConflict(String keys, String other) =>
      'Το $keys ανήκει ήδη στο «$other». Να μετακινηθεί εδώ; Το «$other» θα '
      'μείνει χωρίς συντόμευση.';
  @override
  String shortcutTakesEditorKey(String keys, String what) =>
      'Το $keys είναι επίσης «$what» στα πεδία κειμένου και στον '
      'επεξεργαστή. Εκεί θα το πάρει η εντολή σας.';
  @override
  String shortcutCursorTakesEditorKey(String keys, String what) =>
      'Το $keys είναι επίσης «$what» στα πεδία κειμένου και στον επεξεργαστή. '
      'Εκεί θα το πάρει αυτό το πλήκτρο του κέρσορα.';
  @override
  String get openFileMissing =>
      'Το αρχείο αυτής της σημείωσης δεν βρίσκεται στον δίσκο';
  @override
  String get openFileFailed =>
      'Δεν ήταν δυνατό το άνοιγμα της σημείωσης εκτός του Niman';
  @override
  String get attachmentUnreadable =>
      'Δεν ήταν δυνατή η εμφάνιση αυτού του αρχείου.';
  @override
  String get attachmentMissing => 'Αυτό το αρχείο δεν βρίσκεται στον δίσκο.';
  @override
  String get attachmentOpenFailed =>
      'Δεν ήταν δυνατό το άνοιγμα αυτού του αρχείου εκτός του Niman.';
  @override
  String get pictureEditAction => 'Περιστροφή και περικοπή';
  @override
  String get pictureRotateLeft => 'Περιστροφή αριστερά';
  @override
  String get pictureRotateRight => 'Περιστροφή δεξιά';
  @override
  String get pictureSaveCopy => 'Αποθήκευση ως αντίγραφο';
  @override
  String get pictureReplace => 'Αντικατάσταση του πρωτοτύπου';
  @override
  String pictureSaved(String name) => 'Αποθηκεύτηκε ως $name';
  @override
  String get pictureReplaced =>
      'Αντικαταστάθηκε. Η παλιά εικόνα είναι στον κάδο.';
  @override
  String get pictureEditFailed => 'Δεν ήταν δυνατή η αποθήκευση της εικόνας.';
  @override
  String get copyPlaceLink => 'Αντιγραφή συνδέσμου σε αυτό το σημείο';
  @override
  String get placeLinkCopied => 'Ο σύνδεσμος αντιγράφηκε';
  @override
  String pdfPageLabel(String name, int page) => '$name, σ. $page';
  @override
  String get annotationsFolderTitle => 'Φάκελος σχολιασμών';
  @override
  String get annotationsFolderSubtitle =>
      'Σημειώσεις που σχολιάζουν ένα PDF ή ένα βιβλίο';
  @override
  String get captureFolderTitle => 'Φάκελος αποθηκεύσεων ιστού';
  @override
  String get captureFolderSubtitle =>
      'Ιστοσελίδες και αποσπάσματα ως νέες σημειώσεις';

  // Settings: export folder (#1286).
  @override
  String get exportOpensInTitle => 'Φάκελος εξαγωγής';
  @override
  String get exportOpensInSubtitle =>
      'Πού ανοίγει το παράθυρο αποθήκευσης μιας εξαγωγής';
  @override
  String get exportOpensInSystem => 'Όπου το ανοίγει το σύστημα';
  @override
  String get exportOpensInLibrary => 'Ο φάκελος αυτής της βιβλιοθήκης';
  @override
  String get annotationNoteSuffix => 'Σχολιασμός';
  @override
  String get annotateAction => 'Σχολίασε';
  @override
  String get annotationCommentHint => 'Το σχόλιό σας';
  @override
  String get annotationSaved => 'Ο σχολιασμός αποθηκεύτηκε';
  @override
  String get annotationOpenNote => 'Άνοιγμα σημείωσης';
  @override
  String get annotationFailed => 'Δεν ήταν δυνατή η αποθήκευση του σχολιασμού';

  @override
  String get bookmarks => 'Σελιδοδείκτες';

  @override
  String get bookmark => 'Σελιδοδείκτης';

  @override
  String get bookmarkAdd => 'Προσθήκη σελιδοδείκτη εδώ';

  @override
  String get bookmarkRemove => 'Αφαίρεση σελιδοδείκτη';

  @override
  String get bookmarkRemoved => 'Ο σελιδοδείκτης αφαιρέθηκε';

  @override
  String get bookmarkFailed => 'Δεν ήταν δυνατή η αποθήκευση του σελιδοδείκτη';

  @override
  String get bookmarkNeedsLibrary =>
      'Προσθέστε το στη βιβλιοθήκη για να κρατάτε σελιδοδείκτες.';

  // Reading in incognito.
  @override
  String get incognitoRead => 'Ανάγνωση σε ανώνυμη λειτουργία';

  @override
  String get incognitoStop => 'Απενεργοποίηση ανώνυμης λειτουργίας';

  @override
  String get incognitoOn =>
      'Ανώνυμη λειτουργία: το σημείο ανάγνωσης δεν αποθηκεύεται';

  @override
  String get incognitoTurnOff => 'Απενεργοποίηση';

  @override
  String get incognitoAsk =>
      'Επιστροφή στο αποθηκευμένο σημείο ή συνέχεια από εδώ; Με τη συνέχεια, '
      'αυτό γίνεται το αποθηκευμένο σημείο.';

  @override
  String get incognitoGoBack => 'Επιστροφή στο αποθηκευμένο σημείο';

  @override
  String get incognitoGoOn => 'Συνέχεια από εδώ';

  @override
  String get bookmarksFilter => 'Φίλτρο σελιδοδεικτών';

  @override
  String get bookmarksEmpty =>
      'Δεν υπάρχουν ακόμη σελιδοδείκτες. Το κουμπί του σελιδοδείκτη κρατά το '
      'σημείο που διαβάζετε.';

  @override
  String get bookmarkRename => 'Μετονομασία σελιδοδείκτη';

  @override
  String get movedToTrash => 'Μετακινήθηκε στη σκουπιδιέρα';
  @override
  String get movedMessage => 'Μετακινήθηκαν';
  @override
  String treeMarkedCount(int count) => 'Επιλεγμένα: $count';
  @override
  String get holidaysTitle => 'Γιορτές';
  @override
  String get holidaysShownTitle => 'Γιορτινή διακόσμηση';
  @override
  String get holidaysShownSubtitle =>
      'Ένα σχέδιο στην Αρχική τις γιορτές, ποτέ στις σημειώσεις';
  @override
  String get holidaysMotionTitle => 'Κίνηση';
  @override
  String get holidaysMotionSubtitle =>
      'Μία φορά την ημέρα, λιγότερο από τρία δευτερόλεπτα';
  @override
  String get holidaysDaysTitle => 'Ημέρες';
  @override
  String get holidaysDaysSubtitle =>
      'Αρχικά αυτές της γλώσσας σου, για να τις επιλέξεις μία μία';
  @override
  String holidaysDaysValue(int on, int all) => '$on από $all';
  @override
  String get holidaysForEveryone => 'Για όλους';
  @override
  String get holidaysForLanguage => 'Για τη γλώσσα σου';
  @override
  String get holidaysOthers => 'Άλλες';
  @override
  String holidayName(Holiday holiday) => switch (holiday) {
    Holiday.newYear => 'Πρωτοχρονιά',
    Holiday.valentine => 'Άγιος Βαλεντίνος',
    Holiday.easter => 'Πάσχα',
    Holiday.bookDay => 'Ημέρα Βιβλίου',
    Holiday.halloween => 'Χάλογουιν',
    Holiday.christmas => 'Χριστούγεννα',
    Holiday.epiphany => 'Θεοφάνια',
    Holiday.lunarNewYear => 'Σεληνιακή Πρωτοχρονιά',
    Holiday.carnival => 'Απόκριες',
    Holiday.firstMarch => 'Πρώτη Μαρτίου (Μάρτης)',
    Holiday.midsummer => 'Μεσοκαλόκαιρο',
    Holiday.diwali => 'Ντιβάλι',
    Holiday.saintNicholas => 'Άγιος Νικόλαος',
  };
  @override
  String get treeBoxesTitle => 'Πλαίσια επιλογής πάντα ορατά';
  @override
  String get treeBoxesSubtitle =>
      'Ένα πλαίσιο επιλογής στο τέλος κάθε γραμμής της λίστας αρχείων την '
      'επιλέγει με κλικ· το άνοιγμα σημείωσης διατηρεί τις επιλογές. Μόνο σε '
      'υπολογιστή.';
  @override
  String get selectRowAction => 'Επιλογή';
  @override
  String get selectAllInFolderAction => 'Επιλογή όλων των αρχείων στον φάκελο';
  @override
  String get deselectInFolderAction => 'Αποεπιλογή των αρχείων στον φάκελο';
  @override
  String get selectionCloseTooltip => 'Αποεπιλογή όλων';
  @override
  String get deletedMessage => 'Διαγράφηκε';
  @override
  String deleteForeverConfirm(String name) => 'Το $name θα διαγραφεί μόνιμα';

  @override
  String deleteNotesToo(int count) =>
      'Διαγραφή και των σχετικών σημειώσεων ($count)';

  @override
  String get deleteFileOnly => 'Διαγραφή μόνο του αρχείου';
  @override
  String get chooseDestination => 'Επιλογή προορισμού';
  @override
  String get libraryRoot => 'Ρίζα βιβλιοθήκης';
  @override
  String moveTitle(String name) => 'Μετακίνηση $name';
  @override
  String headingLevelLabel(int level) => 'Επίπεδο τίτλου $level';

  // Quick note tab and picker.
  @override
  String get quickNoteEmpty =>
      'Δεν υπάρχει ακόμα γρήγορη σημείωση. Επιλέξτε μια μόνιμη '
      'σημείωση ή δημιουργήστε νέα — η γρήγορη σημείωση ανοίγει εδώ.';
  @override
  String get quickNoteChooseAction => 'Επιλογή σημείωσης…';
  @override
  String get quickNoteCreateAction => 'Δημιουργία νέας σημείωσης…';
  @override
  String get quickNoteNewTitle => 'Νέα γρήγορη σημείωση';
  @override
  String get quickNotePickerTitle => 'Επιλογή γρήγορης σημείωσης';

  // Folder picker (T-TK-07).
  @override
  String get folderPickerNewFolder => 'Νέος φάκελος';
  @override
  String get folderPickerEmpty => 'Δεν υπάρχουν ακόμα φάκελοι';
  @override
  String get folderPickerFilter => 'Φίλτρο φακέλων';
  @override
  String get listFolderTitle => 'Φάκελος λίστας';
  @override
  String get attachmentsFolderTitle => 'Φάκελος συνημμένων';

  // Trash (M1).
  @override
  String get trashEmpty => 'Η σκουπιδιέρα είναι άδεια';
  @override
  String get trashFilterHint => 'Φίλτρο ονόματος';
  @override
  String get trashNoMatches => 'Καμία αντιστοιχία';
  @override
  String get trashEmptyAction => 'Εκκένωση σκουπιδιέρας';
  @override
  String get trashEmptyConfirm =>
      'Αυτό διαγράφει μόνιμα όλα όσα βρίσκονται στον φάκελο της '
      'σκουπιδιέρας, συμπεριλαμβανομένων αντικειμένων που η Niman δεν '
      'τα τοποθέτησε εκεί.';
  @override
  String trashDeleteConfirm(String name) =>
      'Το $name θα διαγραφεί μόνιμα (χωρίς επιστροφή)';
  @override
  String get trashDeletePermanently => 'Μόνιμη διαγραφή';
  @override
  String get trashActionFailed =>
      'Δεν ήταν δυνατή η επαναφορά ή η διαγραφή της σημείωσης';
  @override
  String get trashEmptyFailed => 'Δεν ήταν δυνατό το άδειασμα της σκουπιδιέρας';

  // The open/create library screen.
  @override
  String get openLibraryIntro =>
      'Ανοίξτε έναν φάκελο με σημειώσεις Markdown ως τη βιβλιοθήκη '
      'σας';
  @override
  String get openLibraryExisting => 'Άνοιγμα υπάρχουσας';
  @override
  String get openLibraryCreate => 'Δημιουργία νέας';
  @override
  String get openLibraryCreateTitle => 'Δημιουργία νέας βιβλιοθήκης';
  @override
  String get openLibraryFolderName => 'Όνομα φακέλου';
  @override
  String get openLibraryChooseFolder => 'Επιλογή φακέλου βιβλιοθήκης';
  @override
  String get openLibraryNoneInDocuments =>
      'Δεν υπάρχει ακόμη βιβλιοθήκη εδώ: δημιουργήστε μία.';
  @override
  String get openLibraryChooseParent =>
      'Επιλογή φακέλου όπου θα δημιουργηθεί η βιβλιοθήκη';
  @override
  String get openLibraryUnsupported =>
      'Αυτός ο φάκελος δεν υποστηρίζεται. Επιλέξτε έναν φάκελο '
      'αποθήκευσης του επεξεργαστή.';
  @override
  String get indexingTitle => 'Ευρετηρίαση…';
  @override
  String get indexingPartial =>
      'Η ευρετηρίαση συνεχίζεται: τα αποτελέσματα μπορεί να είναι ελλιπή.';
  @override
  String indexingCount(int done, int total) => '$done από $total σημειώσεις';

  // The known-library list on the home screen (T-ML-05, T-ML-07).
  @override
  String get knownLibrariesTitle => 'Οι βιβλιοθήκες σας';
  @override
  String get libraryUnreachable => 'Ανεπίτυπτη';
  @override
  String get libraryOpenedToday => 'Ανοίχτηκε σήμερα';
  @override
  String get libraryOpenedYesterday => 'Ανοίχτηκε χθες';
  @override
  String libraryOpenedDaysAgo(int days) => 'Ανοίχτηκε $days ημέρες πριν';
  @override
  String libraryOpenedOn(DateTime when) {
    final d = when.day.toString().padLeft(2, '0');
    final m = when.month.toString().padLeft(2, '0');
    return 'Ανοίχτηκε ${when.year}-$m-$d';
  }

  @override
  String get libraryOpenNow => 'Άνοιγμα τώρα';
  @override
  String get switchLibraryTitle => 'Αλλαγή βιβλιοθήκης';
  @override
  String get libraryForget => 'Λήθη';
  @override
  String libraryForgetTitle(String name) => 'Λήθη «$name»?';
  @override
  String get libraryForgetExplained =>
      'Αφανίζεται από αυτή τη λίστα. Ο φάκελος, οι σημειώσεις και οι '
      'ρυθμίσεις της βιβλιοθήκης μέσα του παραμένουν αναλλοίωτες, και '
      'η επανάνοιξή της το επιστρέφει στη θέση του.';

  @override
  String get libraryForgetOpenExplained =>
      'Αυτή η βιβλιοθήκη είναι ανοιχτή τώρα: κλείνει πρώτα και μετά φεύγει '
      'από τη λίστα. Ο φάκελος, οι σημειώσεις και οι ρυθμίσεις της '
      'βιβλιοθήκης μέσα της μένουν ανέπαφα, και το άνοιγμά της ξανά τη '
      'φέρνει πίσω.';

  // Android storage access.
  @override
  String get storageAccessAction => 'Επιτρέψτε πρόσβαση στα αρχεία';
  @override
  String get storageAccessNeeded =>
      'Η Niman δεν μπορεί να διαβάσει τις σημειώσεις σας χωρίς «Πρόσβαση '
      'σε όλα τα αρχεία». Επιτρέψτε το για να ανοίξετε μια βιβλιοθήκη.';
  @override
  String get storageAccessExplained =>
      'Η Niman διαβάζει τις σημειώσεις σας ως απλά αρχεία, οπότε το '
      'Android πρέπει να επιτρέψει πρόσβαση σε όλα τα αρχεία. Τίποτα '
      'δεν ανεβάστηκε, και διαβάζεται μόνο ο φάκελος της βιβλιοθήκης '
      'που επιλέξατε.';
  @override
  String folderAccessDenied(Object error) =>
      'Το σύστημα δεν έδωσε πρόσβαση στον φάκελο: $error';
  @override
  String folderPickFailed(Object error) => 'Η επιλογή φακέλου απέτυχε: $error';

  // Settings screen rows and messages.
  @override
  String get libraryPathTitle => 'Διαδρομή βιβλιοθήκης';
  @override
  String get reindexTitle => 'Επαναδημιουργία δείκτη τώρα';
  @override
  String get reindexDone => 'Ο δείκτης επαναδημιουργήθηκε';
  @override
  String get reindexFailed =>
      'Δεν ήταν δυνατή η εκ νέου ανάγνωση της βιβλιοθήκης';
  @override
  String get closeLibraryTitle => 'Κλείσιμο βιβλιοθήκης';
  @override
  String get exportLogTitle => 'Εξαγωγή καταγραφών αποσφαλμάτωσης';
  @override
  String get exportLogSubtitle =>
      'Αποθήκευση των καταγεγραμένων συμβάντων σε αρχείο που θα '
      'επιλέξετε';
  @override
  String get exportLogEmpty =>
      'Ο απομνημονευτήρας καταγραφών αποσφαλμάτωσης είναι άδειος';
  @override
  String get quickNoteUnset => 'Δεν έχει οριστεί ακόμα';
  @override
  String exportLogDone(Object target) => 'Οι καταγραφές εξήχθησαν στο $target';
  @override
  String exportLogFailed(Object error) => 'Η εξαγωγή απέτυχε: $error';

  // Replace results (T-M3-10).
  @override
  String replaceNoMatch(String term) =>
      'Δεν βρέθηκε ακριβές ταύτιμα όλης της λέξης «$term»';
  @override
  String replaceDone(int occurrences, String term, int notes) =>
      'Αντικαταστάθηκαν $occurrences εμφανίσεις του «$term» σε $notes '
      'σημειώσεις';
  @override
  String replaceSkipped(int skipped) =>
      ' ($skipped ανοιχτές σημειώσεις παραλείφθηκαν)';
  @override
  String replacePreviewEmpty(String term, String? only) =>
      'Δεν υπάρχει ακριβές ταύτιμα όλης της λέξης «$term»'
      '${only == null ? 'δεν βρέθηκε' : 'βρέθηκε στο $only'}';
  @override
  String get replaceScopeWholeLibrary => 'ολόκληρη η βιβλιοθήκη';
  @override
  String replaceScopeNote(String note) => 'σε $note';
  @override
  String replaceScopeNotes(int count) =>
      count == 1 ? 'σε 1 σημείωση' : 'σε $count σημειώσεις';
  @override
  String replaceWriteFailed(int count) => count == 1
      ? ' (1 σημείωση δεν γράφτηκε)'
      : ' ($count σημειώσεις δεν γράφτηκαν)';

  // About (issue #80).
  @override
  String get versionTitle => 'Έκδοση';
  @override
  String get changelogTitle => 'Χangelog';
  @override
  String get changelogEmpty => 'Δεν υπάρχουν διαθέσιμες καταχωρίσεις';
  @override
  String get changelogProjectsNotice =>
      'Τα έργα βρίσκονται σε εντατική ανάπτυξη: ο τρόπος λειτουργίας τους '
      'μπορεί ακόμα να αλλάξει σε επόμενες ενημερώσεις.';

  @override
  String changelogWhatsNew(String version) => 'Νέα στην έκδοση $version';

  // Note history (issues #13, #55, #67).
  @override
  String get noteHistoryTitle => 'Ιστορικό';
  @override
  String get noteMenuTooltip => 'Ενέργειες σημείωσης';
  @override
  String get historyCurrentVersion => 'Τρέχουσα έκδοση';
  @override
  String get historyCurrentSubtitle => 'Η σημείωση όπως είναι τώρα';
  @override
  String get historyToday => 'Σήμερα';
  @override
  String get historyYesterday => 'Χθες';
  @override
  String get historyReasonSession => 'πριν την επεξεργασία';
  @override
  String get historyReasonInterval => 'κατά την επεξεργασία';
  @override
  String get historyReasonRestore => 'πριν την επαναφορά';
  @override
  String get historyReasonSync => 'πριν τον συγχρονισμό';
  @override
  String get historyReasonReplace => 'πριν την αντικατάσταση';
  @override
  String get historyReasonExternal => 'άλλαξε εκτός Niman';
  @override
  String get historyReasonUnknown => 'ανακτημένη';
  @override
  String get historySyncBase => 'βάση συγχρονισμού';
  @override
  String get historyEmpty =>
      'Δεν υπάρχουν ακόμα εκδόσεις. Το Niman κρατά μία όταν αρχίζετε να '
      'επεξεργάζεστε τη σημείωση και μετά το πολύ μία κάθε λίγα λεπτά όσο '
      'γράφετε.';
  @override
  String historyKept(int kept, int limit) =>
      'Εκδόσεις που διατηρούνται: $kept από $limit';
  @override
  String get historyBaseKept =>
      'Η βάση συγχρονισμού διατηρείται και πέρα από το όριο.';
  @override
  String get historyOff =>
      'Το ιστορικό είναι απενεργοποιημένο για αυτή τη βιβλιοθήκη '
      '(Ρυθμίσεις, Σκουπιδιέρα και χρονολόγιο).';
  @override
  String get historyKeepAction => 'Διατήρηση αυτής της έκδοσης…';
  @override
  String get historyKeepTitle => 'Διατήρηση της έκδοσης ως';
  @override
  String historyKeptDone(String name) => 'Διατηρήθηκε ως "$name"';
  @override
  String get historyReasonKept => 'διατηρήθηκε χειροκίνητα';
  @override
  String get historyKeptRelease => 'Διακοπή διατήρησης';
  @override
  String get historyCompareTooltip => 'Σύγκριση δύο εκδόσεων';
  @override
  String get historyCompareAction => 'Σύγκριση';
  @override
  String get historyComparePick => 'Επιλέξτε δύο εκδόσεις για σύγκριση';
  @override
  String get historyCompareVersionsSubtitle =>
      'Τι άλλαξε από την παλαιότερη στη νεότερη έκδοση';
  @override
  String get historyLoadFailed => 'Δεν ήταν δυνατή η ανάγνωση του ιστορικού';
  @override
  String get historyCompareSubtitle => 'Σε σύγκριση με την τρέχουσα έκδοση';
  @override
  String get historyTabChanges => 'Αλλαγές';
  @override
  String get historyTabVersion => 'Έκδοση';
  @override
  String get historyNoChanges => 'Ίδιο κείμενο με την τρέχουσα έκδοση.';
  @override
  String get historyRestoreAction => 'Επαναφορά αυτής της έκδοσης';
  @override
  String historyRestoreConfirmTitle(String when) =>
      'Επαναφορά της έκδοσης ($when);';
  @override
  String get historyRestoreConfirmBody =>
      'Το τρέχον κείμενο αποθηκεύεται πρώτα στο ιστορικό, οπότε μπορείτε '
      'πάντα να επιστρέψετε.';
  @override
  String get historyRestoreConfirm => 'Επαναφορά';
  @override
  String historyRestored(String when) => 'Έγινε επαναφορά της έκδοσης ($when)';
  @override
  String get historyRestoreFailed => 'Δεν ήταν δυνατή η επαναφορά της έκδοσης';
  @override
  String get actionUndo => 'Αναίρεση';
  @override
  String diffLineRange(int start, int end) => 'Γραμμές $start–$end';
  @override
  String diffLineSingle(int line) => 'Γραμμή $line';
  @override
  String diffUnchanged(int count) =>
      count == 1 ? '1 αμετάβλητη γραμμή' : '$count αμετάβλητες γραμμές';
  @override
  String get historyTakeHunk => 'Επαναφορά εδώ';
  @override
  String historyRestoreSelectedAction(int count) =>
      count == 1 ? 'Επαναφορά 1 αλλαγής' : 'Επαναφορά $count αλλαγών';
  @override
  String get historyRestoreSelectedConfirmBody =>
      'Οι επιλεγμένες αλλαγές επιστρέφουν στο κείμενο αυτής της έκδοσης. Η '
      'σημείωση όπως είναι τώρα διατηρείται πρώτα ως έκδοση, ώστε να μπορείς '
      'να το αναιρέσεις.';
  @override
  String get historyNoteChangedReloaded =>
      'Η σημείωση άλλαξε όσο ήσουν εδώ — η σύγκριση ενημερώθηκε.';
  @override
  String get historyVersionsTitle => 'Εκδόσεις προς διατήρηση';
  @override
  String get historyVersionsSubtitle => 'Για κάθε σημείωση';
  @override
  String historyVersionsValue(int count) => count == 0 ? 'Καμία' : '$count';
  @override
  String get historyIntervalTitle => 'Νέα έκδοση το πολύ κάθε';
  @override
  String get historyIntervalSubtitle =>
      'Όσο γράφετε· η έναρξη επεξεργασίας μιας σημείωσης κρατά πάντα μία';
  @override
  String get historyIntervalOff => 'Δεν διατηρείται καμία έκδοση';
  @override
  String historyIntervalValue(int minutes) => '$minutes λεπ.';
  @override
  String get settingsSectionTranscription => 'Μεταγραφή';
  @override
  String get transcriptionModelTitle => 'Μοντέλο';
  @override
  String get transcriptionModelNone => 'Κανένα';
  @override
  String get transcriptionLanguageTitle => 'Γλώσσα';
  @override
  String get transcriptionLanguageSubtitle =>
      'Η γλώσσα που μιλιέται στις ηχογραφήσεις σας. Αν την ορίσετε, η '
      'μεταγραφή είναι ακριβέστερη από την αυτόματη ανίχνευση.';
  @override
  String transcriptionLanguageApp(String language) =>
      'Όπως η εφαρμογή ($language)';
  @override
  String get transcriptionLanguageDetect => 'Αυτόματη ανίχνευση';
  @override
  String get transcriptionModelsTitle => 'Μοντέλα μεταγραφής';
  @override
  String transcriptionModelsUsed(String size) => 'Σε χρήση $size';
  @override
  String get transcriptionModelsInstalled => 'Ληφθέντα';
  @override
  String get transcriptionModelsDownloading => 'Λήψη σε εξέλιξη';
  @override
  String get transcriptionModelsAvailable => 'Διαθέσιμα';
  @override
  String get transcriptionModelsFooter =>
      'Τα μοντέλα μένουν στον χώρο αποθήκευσης της εφαρμογής σε αυτή τη '
      'συσκευή. Δεν αντιγράφονται στη βιβλιοθήκη ούτε συγχρονίζονται.';
  @override
  String get transcriptionModelDefault => 'Προεπιλογή';
  @override
  String get transcriptionModelSlow => 'Αργό';
  @override
  String get transcriptionModelHintTiny => 'Το ταχύτερο, το λιγότερο ακριβές';
  @override
  String get transcriptionModelHintBase =>
      'Καλή ισορροπία ταχύτητας και ακρίβειας';
  @override
  String get transcriptionModelHintSmall => 'Πιο ακριβές, περίπου 3× πιο αργό';
  @override
  String get transcriptionModelHintMedium => 'Πολύ ακριβές, αργό σε τηλέφωνο';
  @override
  String get transcriptionModelHintLarge =>
      'Το πιο ακριβές, χρειάζεται πολλή μνήμη';
  @override
  String transcriptionModelDeleteTitle(String model) =>
      'Διαγραφή του μοντέλου $model;';
  @override
  String transcriptionModelDeleteBody(String size) =>
      'Θα ελευθερωθούν $size. Μπορείτε να κατεβάσετε ξανά το μοντέλο '
      'αργότερα.';
  @override
  String get downloadFailed =>
      'Η λήψη απέτυχε. Ελέγξτε τη σύνδεση και δοκιμάστε ξανά.';
  @override
  String get actionRetry => 'Δοκιμή ξανά';
  @override
  String get decimalSeparator => ',';
  @override
  String get downloadRetrying => 'Η σύνδεση χάθηκε, νέα προσπάθεια…';
  @override
  String downloadPaused(String progress) => 'Σε παύση στο $progress';
  @override
  String get actionResume => 'Συνέχιση';
  @override
  String get audioTranscribe => 'Μεταγραφή';
  @override
  String get audioTrim => 'Περικοπή';
  @override
  String get audioTrimWavOnly => 'Μόνο τα κλιπ WAV μπορούν να περικοπούν';
  @override
  String get audioTrimFailed => 'Δεν ήταν δυνατή η περικοπή του κλιπ.';
  @override
  String get audioTrimReplaced =>
      'Αντικαταστάθηκε. Το παλιό κλιπ είναι στον κάδο.';
  @override
  String get audioTranscriptNote =>
      'Αποθήκευση της απομαγνητοφώνησης ως σημείωση';
  @override
  String audioTranscriptNoteExists(String name) =>
      'Το $name υπάρχει ήδη. Να αντικατασταθεί;';
  @override
  String get audioTranscriptNoteFailed =>
      'Δεν ήταν δυνατή η αποθήκευση της σημείωσης.';
  @override
  String get audioTranscribeUnsupported =>
      'Μόνο ηχογραφήσεις WAV σε αυτή τη συσκευή';
  @override
  String get transcriptionQueued => 'Σε αναμονή';
  @override
  String get transcriptionPreparing => 'Προετοιμασία ήχου…';
  @override
  String transcriptionRunning(int percent) => 'Μεταγραφή… $percent%';
  @override
  String transcriptionWaitingForModel(String model, int percent) =>
      'Λήψη $model · $percent%';
  @override
  String get transcriptionSaved => 'Η μεταγραφή προστέθηκε στην περιγραφή';
  @override
  String get transcriptionNoSpeech =>
      'Δεν αναγνωρίστηκε ομιλία σε αυτή την ηχογράφηση';
  @override
  String get transcriptionFailed => 'Η μεταγραφή απέτυχε';
  @override
  String get transcriptionPickModelTitle => 'Επιλέξτε μοντέλο';
  @override
  String get transcriptionPickModelBody =>
      'Η μεταγραφή γίνεται σε αυτή τη συσκευή και η ηχογράφηση δεν '
      'αποστέλλεται ποτέ. Το μοντέλο λαμβάνεται μία φορά.';
  @override
  String get transcriptionPickModelAction => 'Λήψη και μεταγραφή';
  @override
  String get transcriptionModelRecommended => 'Προτεινόμενο';
  @override
  String get transcriptionExistingTitle =>
      'Αυτή η ηχογράφηση έχει ήδη περιγραφή';
  @override
  String get transcriptionExistingBody =>
      'Να αντικατασταθεί με τη μεταγραφή ή να προστεθεί η μεταγραφή από κάτω;';
  @override
  String get transcriptionAppend => 'Προσθήκη από κάτω';
  @override
  String get transcriptionReplace => 'Αντικατάσταση';
  @override
  String get settingsSectionSync => 'Συγχρονισμός';
  @override
  String get syncNotConfigured => 'Δεν έχει ρυθμιστεί για αυτή τη βιβλιοθήκη';
  @override
  String get syncNeverSynced => 'Δεν έχει συγχρονιστεί ποτέ';
  @override
  String syncLastSynced(String when) => 'Συγχρονίστηκε $when';
  @override
  String get syncRunning => 'Συγχρονισμός…';
  @override
  String syncScreenSubtitle(String library) => 'Βιβλιοθήκη $library';
  @override
  String get syncUrlLabel => 'Διεύθυνση φακέλου';
  @override
  String get syncUrlRequired => 'Εισαγάγετε τη διεύθυνση διακομιστή';
  @override
  String get syncUrlHint =>
      'Ο φάκελος πρέπει να υπάρχει. Αντιγράψτε τη διεύθυνση όπως '
      'τη δείχνει ο διακομιστής.';
  @override
  String get syncBackendWebdav => 'Διακομιστής WebDAV';
  @override
  String get syncBackendFolder => 'Τοπικός φάκελος';
  @override
  String get syncFolderLabel => 'Φάκελος';
  @override
  String get syncFolderChoose => 'Επιλογή φακέλου…';
  @override
  String get syncFolderHint =>
      'Ένας φάκελος σε αυτή τη συσκευή που τον συγχρονίζει άλλο εργαλείο — '
      'Syncthing, Dropbox, OneDrive, Google Drive. Η βιβλιοθήκη συγχρονίζεται '
      'μαζί του όπως με έναν διακομιστή.';
  @override
  String get syncFolderRequired => 'Επιλέξτε πρώτα έναν φάκελο';
  @override
  String get syncHttpWarning =>
      'Μη κρυπτογραφημένη σύνδεση: εντάξει μέσω VPN ή στο τοπικό '
      'σας δίκτυο.';
  @override
  String get syncUserLabel => 'Χρήστης';
  @override
  String get syncUserHint =>
      'Αφήστε το κενό αν ο διακομιστής δεν ζητά διαπιστευτήρια.';
  @override
  String get syncPasswordLabel => 'Κωδικός πρόσβασης';
  @override
  String get syncPasswordHint =>
      'Φυλάσσεται στην κλειδοθήκη αυτής της συσκευής, ποτέ στα '
      'αρχεία της βιβλιοθήκης.';
  @override
  String get syncPasswordKeepHint =>
      'Αφήστε το κενό για να κρατήσετε τον αποθηκευμένο κωδικό.';
  @override
  String get syncShowPassword => 'Εμφάνιση κωδικού';
  @override
  String get syncHidePassword => 'Απόκρυψη κωδικού';
  @override
  String get syncTestAction => 'Δοκιμή σύνδεσης';
  @override
  String get syncTesting => 'Δοκιμή…';
  @override
  String get syncRetargetWarning =>
      'Με νέα διεύθυνση ή νέο χρήστη, ο επόμενος συγχρονισμός '
      'ξεκινά από την αρχή ως πρώτος.';
  @override
  String get syncTestOk => 'Η σύνδεση λειτουργεί';
  @override
  String get syncModeFull => 'Πλήρης λειτουργία';
  @override
  String get syncModeCompatible => 'Συμβατή λειτουργία';
  @override
  String syncTestOkSubtitle(String mode, int ms) => '$mode · $ms ms';
  @override
  String get syncCapBasic => 'Ανάγνωση, εγγραφή και διαγραφή';
  @override
  String get syncCapEtags => 'Αποτυπώματα αρχείων (ETag)';
  @override
  String get syncCapNoEtags => 'Χωρίς αποτυπώματα αρχείων (ETag)';
  @override
  String get syncCapNoEtagsDetail =>
      'Συγκρίνει μέγεθος και ημερομηνία· αν υπάρχει αμφιβολία, '
      'κατεβάζει ξανά';
  @override
  String get syncCapGuarded => 'Προστατευμένες εγγραφές';
  @override
  String get syncCapUnguarded => 'Μη προστατευμένες εγγραφές';
  @override
  String get syncCapUnguardedDetail =>
      'Ελέγχει το αρχείο στον διακομιστή ακριβώς πριν την εγγραφή';
  @override
  String get syncCapMove => 'Μετονομασία χωρίς νέα αποστολή';
  @override
  String get syncCapNoMove => 'Χωρίς μετονομασίες στον διακομιστή';
  @override
  String get syncCapNoMoveDetail =>
      'Η μετονομασία γίνεται διαγραφή και νέα αποστολή';
  @override
  String get syncCompatibleNote =>
      'Στη συμβατή λειτουργία ο συγχρονισμός δουλεύει το ίδιο, '
      'με λίγα περισσότερα αιτήματα.';
  @override
  String get syncTestInvalidUrl => 'Μη έγκυρη διεύθυνση';
  @override
  String get syncTestInvalidUrlHint =>
      'Γράψτε μια διεύθυνση http:// ή https://, χωρίς χρήστη ή '
      'κωδικό μέσα της.';
  @override
  String get syncTestOffline => 'Ο διακομιστής δεν είναι προσβάσιμος';
  @override
  String get syncTestOfflineHint =>
      'Είναι ενεργό το VPN; Μια διεύθυνση 10.x ή 192.168.x '
      'λειτουργεί μόνο από το ίδιο δίκτυο.';
  @override
  String get syncTestAuth => 'Ο χρήστης ή ο κωδικός απορρίφθηκε';
  @override
  String get syncTestAuthHint => 'Ελέγξτε τα και δοκιμάστε ξανά.';
  @override
  String get syncTestNotFound => 'Ο φάκελος δεν υπάρχει';
  @override
  String get syncTestNotFoundHint =>
      'Δημιουργήστε τον στον διακομιστή ή διορθώστε τη διεύθυνση.';
  @override
  String get syncTestUnsupported => 'Δεν είναι φάκελος WebDAV';
  @override
  String get syncTestUnsupportedHint =>
      'Ο διακομιστής απαντά, αλλά όχι ως WebDAV.';
  @override
  String get syncTestFailed => 'Η δοκιμή δεν πέτυχε';
  @override
  String get syncSaveFailed =>
      'Οι ρυθμίσεις δεν αποθηκεύτηκαν: ο κωδικός πρόσβασης δεν μπόρεσε να '
      'αποθηκευτεί εδώ.';
  @override
  String get syncTestCertificate => 'Το πιστοποιητικό δεν είναι αξιόπιστο';
  @override
  String get syncTestCertificateHint =>
      'Το πιστοποιητικό δεν μπορεί να επαληθευτεί. Εμπιστευτείτε το μόνο αν το '
      'αποτύπωμά του ταιριάζει με αυτό που δείχνει ο διακομιστής.';
  @override
  String get syncCertTrustTitle => 'Να εμπιστευτείτε αυτό το πιστοποιητικό;';
  @override
  String syncCertTrustBody(String host, String fingerprint) =>
      'Το πιστοποιητικό για $host δεν μπορεί να '
      'επαληθευτεί.\n\nΑποτύπωμα SHA-256:\n$fingerprint\n\nΕμπιστευτείτε '
      'το μόνο αν είναι το πιστοποιητικό που περιμένετε. Το Niman '
      'δέχεται μόνο αυτό το πιστοποιητικό για αυτόν τον προορισμό και '
      'κανένα άλλο.';
  @override
  String get syncCertTrustAction => 'Εμπιστευτείτε αυτό το πιστοποιητικό';
  @override
  String get syncCertTrustedTitle => 'Το πιστοποιητικό είναι αξιόπιστο';
  @override
  String syncCertTrustedSubtitle(String fingerprint) => 'SHA-256 $fingerprint';
  @override
  String get syncCertForgetTitle => 'Να ξεχαστεί αυτό το πιστοποιητικό;';
  @override
  String get syncCertForgetBody =>
      'Ο προορισμός ελέγχεται ξανά με το χώρο πιστοποιητικών της συσκευής και '
      'ένα αυτοϋπογεγραμμένο πιστοποιητικό θα χρειαστεί άλλη μία επιβεβαίωση. '
      'Τίποτα άλλο δεν αλλάζει.';
  @override
  String get syncCertForgetAction => 'Ξέχνα το';
  @override
  String get syncNowAction => 'Συγχρονισμός τώρα';
  @override
  String get syncSectionServer => 'Διακομιστής';
  @override
  String get syncServerRow => 'Διεύθυνση, χρήστης και κωδικός';
  @override
  String get syncRetestTitle => 'Νέα δοκιμή του διακομιστή';
  @override
  String syncProbedAgo(String when) => 'Τελευταία δοκιμή: $when';
  @override
  String get syncDisconnectTitle => 'Αποσύνδεση αυτής της βιβλιοθήκης';
  @override
  String get syncDisconnectSubtitle =>
      'Τα αρχεία μένουν εδώ και στον διακομιστή';
  @override
  String get syncDisconnectConfirmTitle => 'Αποσύνδεση του συγχρονισμού;';
  @override
  String get syncDisconnectConfirmBody =>
      'Αυτή η βιβλιοθήκη σταματά να συγχρονίζεται σε αυτή τη '
      'συσκευή. Κανένα αρχείο δεν διαγράφεται, ούτε εδώ ούτε '
      'στον διακομιστή. Αν τη συνδέσετε ξανά, ο πρώτος '
      'συγχρονισμός ξεκινά από την αρχή.';
  @override
  String get syncDisconnectConfirm => 'Αποσύνδεση';
  @override
  String get syncFirstTitle => 'Πρώτος συγχρονισμός';
  @override
  String get syncFirstIntro =>
      'Σύγκρινα τη βιβλιοθήκη με τον φάκελο στον διακομιστή:';
  @override
  String get syncFirstUpload => 'Για αποστολή';
  @override
  String get syncFirstDownload => 'Για λήψη';
  @override
  String get syncFirstBoth => 'Και στις δύο πλευρές';
  @override
  String get syncFirstBothHint =>
      'Ίδια: καμία μεταφορά. Διαφορετικά: προς επίλυση';
  @override
  String get syncFirstNoDelete =>
      'Ο πρώτος συγχρονισμός δεν διαγράφει τίποτα, ούτε εδώ ούτε '
      'στον διακομιστή.';
  @override
  String get syncStartAction => 'Έναρξη';
  @override
  String syncMassTrashTitle(int count) => count == 1
      ? 'Μετακίνηση 1 αρχείου στη σκουπιδιέρα;'
      : 'Μετακίνηση $count αρχείων στη σκουπιδιέρα;';
  @override
  String syncMassTrashBody(int count, int total) =>
      'Από τον διακομιστή λείπουν $count από τα $total '
      'συγχρονισμένα αρχεία. Συνήθως αυτό σημαίνει λάθος '
      'διεύθυνση, μη προσαρτημένο δίσκο NAS ή φάκελο που '
      'αδειάστηκε κατά λάθος.';
  @override
  String get syncMassTrashHint =>
      'Αν τα διαγράψατε πράγματι σε άλλη συσκευή, επιβεβαιώστε: '
      'εδώ πηγαίνουν στη σκουπιδιέρα.';
  @override
  String get syncMassTrashConfirm => 'Μετακίνηση στη σκουπιδιέρα';
  @override
  String syncMassDeleteTitle(int count) => count == 1
      ? 'Διαγραφή 1 αρχείου από τον διακομιστή;'
      : 'Διαγραφή $count αρχείων από τον διακομιστή;';
  @override
  String syncMassDeleteBody(int count, int total) =>
      'Εδώ λείπουν $count από τα $total συγχρονισμένα αρχεία. Αν '
      'δεν τα διαγράψατε εσείς, ακυρώστε και ελέγξτε τον φάκελο '
      'της βιβλιοθήκης.';
  @override
  String get syncMassDeleteConfirm => 'Διαγραφή από τον διακομιστή';
  @override
  String get syncStageConnecting => 'Σύνδεση με τον διακομιστή…';
  @override
  String get syncStageComparing => 'Σύγκριση με τον διακομιστή…';
  @override
  String syncStageApplying(int done, int total) =>
      'Συγχρονισμός · $done από $total';
  @override
  String get syncStatusWarnings => 'Συγχρονίστηκε με προειδοποιήσεις';
  @override
  String syncConflictsHeader(int count) =>
      'Άλλαξαν εδώ και στον διακομιστή · $count';
  @override
  String get syncConflictHint => 'Καμία από τις δύο εκδόσεις δεν αγγίχτηκε';
  @override
  String get syncResolveAction => 'Επίλυση';
  @override
  String syncFailuresHeader(int count) => 'Δεν συγχρονίστηκαν · $count';
  @override
  String get syncFailuresHint => 'Νέα προσπάθεια στον επόμενο συγχρονισμό';
  @override
  String get syncAbortAuth => 'Ο διακομιστής απέρριψε τον κωδικό';
  @override
  String get syncAbortMissingPassword => 'Δεν υπάρχει αποθηκευμένος κωδικός';
  @override
  String get syncAbortOffline => 'Ο διακομιστής δεν είναι προσβάσιμος';
  @override
  String get syncAbortRemoteMissing =>
      'Ο φάκελος στον διακομιστή δεν υπάρχει πια';
  @override
  String get syncAbortUnsupported =>
      'Ο διακομιστής δεν λειτουργεί πια ως WebDAV';
  @override
  String get syncAbortFailed => 'Ο συγχρονισμός δεν πέτυχε';
  @override
  String get syncAbortNotConfirmed => 'Ο συγχρονισμός ακυρώθηκε';
  @override
  String get syncAbortNothingTouched =>
      'Κανένα αρχείο δεν αγγίχτηκε. Οι αλλαγές σας μένουν εδώ ως '
      'τον επόμενο επιτυχημένο συγχρονισμό.';
  @override
  String syncLastSuccess(String when) =>
      'Τελευταίος επιτυχημένος συγχρονισμός: $when';
  @override
  String get syncNoSuccessYet => 'Κανένας επιτυχημένος συγχρονισμός ακόμα';
  @override
  String get syncUpdatePasswordAction => 'Ενημέρωση κωδικού';
  @override
  String get syncRetryAction => 'Νέα προσπάθεια';
  @override
  String get syncOpenSettingsAction => 'Ρυθμίσεις';
  @override
  String syncTrashedSnack(int count) => count == 1
      ? 'Συγχρονίστηκε · 1 αρχείο που διαγράφηκε αλλού είναι στη '
            'σκουπιδιέρα'
      : 'Συγχρονίστηκε · $count αρχεία που διαγράφηκαν αλλού είναι '
            'στη σκουπιδιέρα';
  @override
  String syncConflictsSnack(int count) => count == 1
      ? 'Συγχρονίστηκε · 1 διένεξη προς επίλυση'
      : 'Συγχρονίστηκε · $count διενέξεις προς επίλυση';
  @override
  String get syncShowAction => 'Εμφάνιση';
  @override
  String get syncConflictTitle => 'Επίλυση διένεξης';
  @override
  String get syncConflictBinary =>
      'Δεν είναι αρχείο κειμένου: επιλέξτε ποιο αντίγραφο θα '
      'κρατήσετε.';
  @override
  String get syncConflictKeepNote =>
      'Το αντίγραφο που δεν κρατάτε μένει στο ιστορικό της '
      'σημείωσης.';
  @override
  String get syncKeepLocal => 'Διατήρηση έκδοσης συσκευής';
  @override
  String get syncKeepRemote => 'Διατήρηση έκδοσης διακομιστή';
  @override
  String get syncConflictLoadFailed =>
      'Δεν ήταν δυνατή η ανάγνωση των δύο εκδόσεων';
  @override
  String get syncResolveFailed => 'Δεν ήταν δυνατή η επίλυση της διένεξης';
  @override
  String get syncResolved => 'Η διένεξη επιλύθηκε';
  @override
  String get syncConflictMoved =>
      'Μία από τις εκδόσεις άλλαξε στο μεταξύ: η σύγκρουση διαβάστηκε ξανά, '
      'επιλέξτε πάλι.';
  @override
  String get syncSectionWhen => 'Πότε γίνεται συγχρονισμός';
  @override
  String get syncAutoTitle => 'Αυτόματα';
  @override
  String get syncAutoSubtitle =>
      'Μετά από αλλαγές, στο άνοιγμα και ανά διαστήματα';
  @override
  String get syncIntervalTitle => 'Έλεγχος του διακομιστή κάθε';
  @override
  String get syncIntervalSubtitle => 'Μόνο όσο η εφαρμογή είναι ανοιχτή';
  @override
  String get syncIntervalDialogBody =>
      'Για να βλέπετε αλλαγές από άλλες συσκευές όσο η εφαρμογή είναι '
      'ανοιχτή. Με «Ποτέ», μόνο μετά από αλλαγές και στο άνοιγμα.';
  @override
  String syncIntervalMinutes(int count) =>
      count == 1 ? '1 λεπτό' : '$count λεπτά';
  @override
  String get syncIntervalNever => 'Ποτέ';
  @override
  String get syncWifiOnlyTitle => 'Μόνο με Wi-Fi';
  @override
  String get syncWifiOnlySubtitle =>
      'Με δεδομένα κινητής, συγχρονισμός μόνο χειροκίνητα';
  @override
  String syncPendingChanges(int count) =>
      count == 1 ? '1 αλλαγή σε αναμονή' : '$count αλλαγές σε αναμονή';
  @override
  String syncRetryIn(String wait) => 'νέα προσπάθεια σε $wait';
  @override
  String syncWaitSeconds(int seconds) => '$seconds δευτ.';
  @override
  String syncWaitMinutes(int minutes) => '$minutes λεπ.';
  @override
  String get syncWaitingForWifi => 'Αναμονή για Wi-Fi';
  @override
  String get syncWaitingForNetwork => 'Αναμονή για σύνδεση';
  @override
  String get syncMobileDataHint =>
      'Το «Συγχρονισμός τώρα» λειτουργεί και με δεδομένα κινητής.';
  @override
  String get syncQueueKeptHint =>
      'Οι αλλαγές μένουν εδώ, ακόμα κι αν κλείσετε την εφαρμογή, και '
      'αποστέλλονται μόνες τους όταν απαντήσει ο διακομιστής.';
  @override
  String get syncAutoPaused => 'Ο αυτόματος συγχρονισμός είναι σε παύση';
  @override
  String get syncPausedAuthHint =>
      'Συνεχίζεται όταν ενημερώσετε τον κωδικό ή συγχρονίσετε '
      'χειροκίνητα.';
  @override
  String get syncPausedServerHint =>
      'Συνεχίζεται όταν διορθώσετε τη διεύθυνση ή συγχρονίσετε '
      'χειροκίνητα.';
  @override
  String get syncPausedConfirmHint =>
      'Το «Συγχρονισμός τώρα» δείχνει τι θα αφαιρεθεί και ρωτά πρώτα.';
  @override
  String get syncNeedsConfirmation => 'Αναμονή για την επιβεβαίωσή σας';
  @override
  String get syncMergeIntro =>
      'Οι αλλαγές που δεν επικαλύπτονται είναι ήδη ενωμένες· '
      'επιλέξτε τι θα κρατήσετε εκεί που επικαλύπτονται.';
  @override
  String get syncMergeClean =>
      'Οι δύο εκδόσεις ενώνονται μόνες τους: τίποτα δεν επικαλύπτεται.';
  @override
  String get syncMergeNoBase =>
      'Δεν υπάρχει κοινή έκδοση για συγχώνευση: όπου διαφέρουν τα δύο '
      'αντίγραφα, επιλέγετε εσείς.';
  @override
  String syncMergeOverlap(int index, int total) =>
      'Επικάλυψη $index από $total';
  @override
  String get syncMergeFromLocal => 'Από αυτή τη συσκευή';
  @override
  String get syncMergeFromRemote => 'Από τον διακομιστή';
  @override
  String get syncMergeRemovedLines => 'Γραμμές που αφαιρέθηκαν';
  @override
  String get syncMergeAbsentLines => 'Δεν υπάρχει σε αυτό το αντίγραφο';
  @override
  String get syncMergeKeepLocal => 'Δικές μου';
  @override
  String get syncMergeKeepRemote => 'Του διακομιστή';
  @override
  String get syncMergeKeepBoth => 'Και τα δύο';
  @override
  String get syncMergeSave => 'Αποθήκευση της ένωσης';
  @override
  String get syncMergeKeepWhole => 'Ή κρατήστε ένα ολόκληρο αντίγραφο';

  // The welcome deck and the guided tour (#308).

  @override
  String get welcomeSkip => 'Παράλειψη';
  @override
  String get welcomeNext => 'Επόμενο';
  @override
  String get welcomeBack => 'Πίσω';
  @override
  String get welcomeStart => 'Ξεκίνα να γράφεις';
  @override
  String get welcomeClose => 'Κλείσιμο';
  @override
  String get welcomeNotesTitle => 'Οι σημειώσεις σου είναι αρχεία';
  @override
  String get welcomeNotesBody =>
      'Μία σημείωση είναι ένα αρχείο .md, σε φακέλους που διαλέγεις. '
      'Χωρίς λογαριασμό και χωρίς δικό μας φορμά: μένουν δικές σου και '
      'χωρίς το Niman, και συγχρονίζονται με τον δικό σου διακομιστή.';
  @override
  String get welcomeModesTitle => 'Γράψε όπως προτιμάς';
  @override
  String get welcomeModesBody =>
      'Δες τη σημείωση μορφοποιημένη καθώς τη γράφεις, ή γράψε το '
      'Markdown της. Με [[ συνδέεις μια άλλη σημείωση· οι τύποι και τα '
      'διαγράμματα σχεδιάζονται μόνα τους.';
  @override
  String get welcomeKindsTitle => 'Μια σημείωση μπορεί να είναι κι άλλα';
  @override
  String get welcomeKindsBody =>
      'Μια λίστα για ψώνια, ένας πίνακας, μια τράπουλα κάρτες, μια '
      'παρουσίαση. Αλλάζει μόνο ο τρόπος που τη βλέπεις: το αρχείο μένει '
      'σημείωση.';
  @override
  String get welcomeWorkTitle => 'Πιάσε κάτι μεγάλο';
  @override
  String get welcomeWorkBody =>
      'Ένα έργο κρατά μαζί ένα μυθιστόρημα, ένα μάθημα, μια διατριβή ή '
      'ένα λογισμικό. Σε έναν πίνακα απλώνεις σημειώσεις και εικόνες και '
      'τις ενώνεις με βέλη.';
  @override
  String get welcomeReadTitle => 'Διάβασε και μελέτησε';
  @override
  String get welcomeReadBody =>
      'Τα PDF, τα βιβλία και τα κόμικς ανοίγουν εκεί που τα άφησες. Ό,τι '
      'επισημαίνεις πάει σε μια σημείωση και μπορεί να γίνει κάρτες για '
      'επανάληψη.';
  @override
  String get welcomeDaysTitle => 'Κράτα τον ρυθμό των ημερών';
  @override
  String get welcomeDaysBody =>
      'Εργασίες με προθεσμίες και υπενθυμίσεις, μία σημείωση τη μέρα στο '
      'ημερολόγιο, γεγονότα με την ώρα τους. Η Αρχική μαζεύει ό,τι '
      'χρειάζεσαι σήμερα.';
  @override
  String get welcomeQuestionTitle => 'Έχεις ξαναγράψει Markdown;';
  @override
  String get welcomeQuestionNote =>
      'Αυτό ορίζει μόνο πώς ξεκινά η εφαρμογή. Μπορείς να '
      'ενεργοποιήσεις ή να απενεργοποιήσεις οποιονδήποτε '
      'επεξεργαστή στις Ρυθμίσεις → Επεξεργαστής οποτεδήποτε.';
  @override
  String get welcomeAnswerNone => 'Ποτέ';
  @override
  String get welcomeAnswerNoneHint =>
      'Ο ζωντανός επεξεργαστής, και το Markdown δεν προσφέρεται '
      'μέχρι να το ενεργοποιήσεις.';
  @override
  String get welcomeAnswerSome => 'Λίγο';
  @override
  String get welcomeAnswerSomeHint =>
      'Ο ζωντανός επεξεργαστής ανοίγει σημειώσεις; το Markdown '
      'είναι ένας διακόπτης μακριά.';
  @override
  String get welcomeAnswerFluent => 'Συνέχεια';
  @override
  String get welcomeAnswerFluentHint => 'Το Markdown, όπως έρχεται η εφαρμογή.';
  @override
  String get welcomeTourOffer => 'Δείξε μου την εφαρμογή';
  @override
  String get welcomeTourOfferNote =>
      'Η περιήγηση ξεκινά όταν ανοίξει η πρώτη σου βιβλιοθήκη, και '
      'δείχνει στα αληθινά χειριστήρια.';
  @override
  String get welcomeDeckCommand => 'Τι ξέρει το Niman';
  @override
  String get welcomeTourCommand => 'Κάνε την περιήγηση';
  @override
  String get tourDone => 'Έτοιμο';
  @override
  String get tourOfferTitle => 'Να σε ξεναγήσω;';
  @override
  String get tourOfferBody =>
      'Λίγα βήματα στην εφαρμογή, δείχνοντας στα αληθινά '
      'χειριστήρια. Μπορείς να σταματήσεις σε όποιο βήμα θέλεις και '
      'να συνεχίσεις αργότερα από την παλέτα εντολών.';
  @override
  String get tourOfferYes => 'Δείξε μου';
  @override
  String get tourOfferNo => 'Όχι τώρα';
  @override
  String get tourTreeTitle => 'Η βιβλιοθήκη σου';
  @override
  String get tourTreeBody =>
      'Αυτός είναι ο φάκελος που διάλεξες, φάκελος προς φάκελο. '
      'Ό,τι κάνεις σε ένα αρχείο έξω από το Niman εμφανίζεται εδώ '
      'τη στιγμή που φτάνει.';
  @override
  String get tourCreateTitle => 'Φτιάξε μια σημείωση';
  @override
  String get tourCreateBody =>
      'Σημειώσεις, λίστες, φωνητικές σημειώσεις, πρότυπα, φάκελοι και η '
      'γρήγορη σημείωση ξεκινούν όλα εδώ.';
  @override
  String get tourNoteTitle => 'Μία σημείωση τη φορά';
  @override
  String get tourNoteBody =>
      'Η σημείωση στην οθόνη; όσες άνοιξες μένουν σε καρτέλες από '
      'πάνω, και ένα δεύτερο πλαίσιο μπορεί να ανοίξει δίπλα σε ένα '
      'φαρδύ παράθυρο.';
  @override
  String get tourModesTitle => 'Τρεις τρόποι να γράψεις';
  @override
  String get tourModesBody =>
      'Γράψε το Markdown, γράψε το όπως διαβάζεται, ή διάβασέ το — '
      'αυτός ο διακόπτης είναι ανά σημείωση, και η ρύθμιση της '
      'βιβλιοθήκης αποφασίζει τι ανοίγει.';
  @override
  String get tourToolbarTitle => 'Η γραμμή εργαλείων';
  @override
  String get tourToolbarBody =>
      'Μορφοποίηση στη γραμμή που βρίσκεσαι, και οι ίδιες ενέργειες '
      'με δεξί κλικ. Κάθε κατασκευή που διαβάζει το Niman είναι στο '
      'σκονάκι.';
  @override
  String get tourCheatsheetTitle => 'Κάθε κατασκευή, γραμμένη δίπλα';
  @override
  String get tourCheatsheetBody =>
      'Αυτό είναι το σκονάκι. Κάθε παράδειγμα μπορεί να αντιγραφεί, '
      'και το Εισαγωγή το βάζει στη σημείωση που έχεις ανοιχτή.';
  @override
  String get tourCheatsheetOpen => 'Άνοιξέ το';
  @override
  String get tourDockTitle => 'Διάρθρωση, ετικέτες, ιστορικό';
  @override
  String get tourDockBody =>
      'Η διάρθρωση της σημείωσης, οι ετικέτες και οι περασμένες '
      'εκδόσεις της, δίπλα. Στο τηλέφωνο το μενού της σημείωσης '
      'ανοίγει τα ίδια τρία.';
  @override
  String get tourLibraryTitle => 'Το μενού της βιβλιοθήκης';
  @override
  String get tourLibraryBody =>
      'Η βιβλιοθήκη σου αναγράφεται στην κορυφή της γραμμής. Το μενού της '
      'ανοίγει άλλη βιβλιοθήκη, δείχνει τον συγχρονισμό, εισάγει έναν '
      'φάκελο και κλείνει αυτή.';
  @override
  String get tourPlacesBody =>
      'Αρχική, Σημειώσεις, Καθήκοντα, Ημερολόγιο, Βιβλία, Μελέτη, Έργα '
      'και Στατιστικά, το καθένα με το όνομά του. Δεξί κλικ σε ένα '
      'ανοίγει το μενού του: άνοιξέ το δίπλα στις σημειώσεις σου ή '
      'απόκρυψέ το από τη γραμμή.';
  @override
  String get tourBarBody =>
      'Τα τέσσερα μέρη που χρησιμοποιείς περισσότερο· τα επιλέγουν οι '
      'Ρυθμίσεις → Πλοήγηση. Τα υπόλοιπα είναι στο Περισσότερα.';
  @override
  String get tourColumnTitle => 'Μια στήλη για κάθε μέρος';
  @override
  String get tourColumnBody =>
      'Δίπλα στις σημειώσεις, κάθε μέρος έχει τη δική του στήλη: το '
      'δέντρο των Σημειώσεων, τις προβολές των Καθηκόντων, τον μήνα του '
      'Ημερολογίου, τα ράφια των Βιβλίων, τις τράπουλες της Μελέτης. Αν '
      'πατήσεις το μέρος όπου βρίσκεσαι, εμφανίζεται ή κρύβεται.';
  @override
  String get tourSearchBody =>
      'Σημειώσεις, καθήκοντα, εντολές και ρυθμίσεις σε μία αναζήτηση: '
      'πληκτρολόγησε για να πας σε ένα ή να το εκτελέσεις.';
  @override
  String get tourCreatePhoneBody =>
      'Το + ανοίγει το φύλλο Νέο: μια σημείωση, ένα καθήκον, ένα συμβάν, '
      'τη σημερινή καταχώριση ημερολογίου και τα υπόλοιπα. Με '
      'παρατεταμένο πάτημα κάνει αυτό για το οποίο είναι το μέρος.';
  @override
  String get tourMoreBody =>
      'Τα μέρη που αφήνει η γραμμή, μετά η βιβλιοθήκη — αλλαγή, '
      'συγχρονισμός, εισαγωγή, σκουπιδιέρα — και οι Ρυθμίσεις.';
  @override
  String get tourNotePhoneBody =>
      'Η σημείωση στην οθόνη. Οι σημειώσεις που άνοιξες μένουν ανοιχτές: '
      'ο αριθμός στη γραμμή της ανοίγει τη λίστα τους.';
  @override
  String welcomePageOf(int page, int of) => '$page από $of';

  // Cascading a checklist tick (#326).

  @override
  String get cascadeChecklistTitle => 'Σήμανση των ένθετων πλαισίων';
  @override
  String get cascadeChecklistSubtitle =>
      'Η σήμανση ενός πλαισίου σημαίνει και όσα είναι ένθετα από '
      'κάτω. Η αφαίρεση τα αφήνει ως έχουν.';
  @override
  String get linkPreviewTitle => 'Προεπισκόπηση συνδέσμων';
  @override
  String get linkPreviewSubtitle =>
      'Περάστε το ποντίκι πάνω από έναν σύνδεσμο στην ανάγνωση ή κρατήστε '
      'πατημένο το Ctrl (⌘ σε Mac) πάνω από έναν στον επεξεργαστή για να '
      'δείτε τη σημείωση στην οποία δείχνει σε μια μικρή κάρτα. Σε οθόνη '
      'αφής, πατήστε παρατεταμένα έναν σύνδεσμο στην ανάγνωση.';
  @override
  String get linkPreviewOpen => 'Άνοιγμα';

  // Rebuilding the index file (#368).

  @override
  String get rebuildIndexTitle => 'Αναδόμηση ευρετηρίου';

  // What the template checker says in the editor (T-TPL-09).

  @override
  String templateHintDidYouMean(String fix) => 'Μήπως εννοούσατε $fix;';
  @override
  String get templateHintNoFix =>
      'Δεν προτείνεται διόρθωση — το κείμενο μένει όπως γράφτηκε.';
  @override
  String get templateHintFixAction => 'Διόρθωση';
  @override
  String get templateHintDismissAction => 'Απόρριψη';
  @override
  String templateProblems(int count) => count == 1
      ? '1 πρόβλημα σε αυτό το πρότυπο'
      : '$count προβλήματα σε αυτό το πρότυπο';
  // The wikilink panel (#475) and the two book forms it offers after `#`.

  @override
  String wikilinkHeadingsIn(String named) => 'Τίτλοι σε $named';
  @override
  String wikilinkBlocksIn(String named) => 'Μπλοκ σε $named';
  @override
  String get wikilinkHeadingsEverywhere => 'Τίτλοι σε όλη τη βιβλιοθήκη';
  @override
  String get wikilinkBlocksEverywhere => 'Μπλοκ σε όλη τη βιβλιοθήκη';
  @override
  String wikilinkPlacesIn(String named) => 'Θέσεις σε $named';
  @override
  String get wikilinkThisNote => 'αυτή η σημείωση';
  @override
  String wikilinkNoMatchHeading(String query) =>
      'Κανένας τίτλος δεν ταιριάζει με «$query».';
  @override
  String wikilinkNoMatchBlock(String query) =>
      'Κανένα μπλοκ δεν ταιριάζει με «$query».';
  @override
  String wikilinkNoMatchNote(String query) =>
      'Καμία σημείωση δεν ταιριάζει με «$query».';
  @override
  String wikilinkNoMatchFile(String query) =>
      'Κανένα αρχείο δεν ταιριάζει με «$query».';
  @override
  String get wikilinkNoHeading =>
      'αυτή η σημείωση δεν έχει τίτλο με αυτό το όνομα';
  @override
  String get wikilinkNoBlock =>
      'αυτή η σημείωση δεν έχει μπλοκ με αυτό το αναγνωριστικό';
  @override
  String get wikilinkNoHeadingAnywhere =>
      'καμία σημείωση της βιβλιοθήκης δεν έχει τέτοιον τίτλο';
  @override
  String get wikilinkNoBlockAnywhere =>
      'καμία σημείωση της βιβλιοθήκης δεν έχει μπλοκ με αυτό το αναγνωριστικό';
  @override
  String get wikilinkNoNote =>
      'τίποτα στη βιβλιοθήκη δεν έχει αυτό το όνομα ή ψευδώνυμο';
  @override
  String wikilinkAlias(String alias) => 'ψευδώνυμο $alias';
  @override
  String get wikilinkBookNote =>
      'Η σελίδα επιλέγεται, δεν ονομάζεται από λίστα: γράψτε τον αριθμό της.';
  @override
  String get wikilinkFooterMove => 'μετακίνηση';
  @override
  String get wikilinkFooterOr => 'ή';
  @override
  String get wikilinkFooterInsert => 'εισαγωγή';
  @override
  String get wikilinkFooterClose => 'κλείσιμο';
  @override
  String get suggesterPageHint => 'γράψτε έναν αριθμό';
  @override
  String get suggesterChapterHint => 'ονομάστε ένα αρχείο στο βιβλίο';

  // What the template checker found, as the hint writes it (T-TPL-09).

  @override
  String get templateProblemUnclosedBraces =>
      'ανοιχτές αγκύλες χωρίς κλείσιμο: τίποτα δεν κλείνει αυτό το στοιχείο '
      'αντικατάστασης';
  @override
  String get templateProblemEmptyPlaceholder =>
      'κενό στοιχείο αντικατάστασης: δεν υπάρχει όνομα μέσα στις αγκύλες';
  @override
  String templateProblemUnknownPlaceholder(String name) =>
      'άγνωστο στοιχείο αντικατάστασης «$name»';
  @override
  String templateProblemAskNoLabel(String name) =>
      '«$name» χωρίς ετικέτα: δεν ρωτά τίποτα και το στοιχείο αντικατάστασης '
      'μένει στη θέση του';
  @override
  String templateProblemCounterNoName(String name) =>
      '«$name» χωρίς όνομα: δεν μετρά τίποτα και το στοιχείο αντικατάστασης '
      'μένει στη θέση του';
  @override
  String templateProblemCursorFilters(String name) =>
      '«$name» δεν δέχεται φίλτρα: ο δείκτης δεν τοποθετείται και το στοιχείο '
      'αντικατάστασης μένει στη θέση του';
  @override
  String get templateProblemUnclosedQuote =>
      'ανοιχτά εισαγωγικά στη μορφή ημερομηνίας: ό,τι ακολουθεί διαβάζεται ως '
      'απλό κείμενο';
  @override
  String templateProblemUnknownDateToken(String token) =>
      'άγνωστο σύμβολο ημερομηνίας «$token»';
  @override
  String get templateProblemEmptyFilter =>
      'κενό φίλτρο: δεν υπάρχει όνομα μετά το «|»';
  @override
  String templateProblemDateMove(String filter, String formats) =>
      '«$filter» μετακινεί μια ημερομηνία: μετακίνηση δέχονται μόνο τα '
      '$formats, και μόνο πριν από κάθε άλλο φίλτρο';
  @override
  String templateProblemNotADateMove(String filter) =>
      '«$filter» δεν είναι μετακίνηση ημερομηνίας: μετακίνηση είναι ένας '
      'αριθμός και μια μονάδα, όπως «+7d» ή «-1w»';
  @override
  String templateProblemSnapUnit(String filter, String units, String unit) =>
      '«$filter» προσαρμόζεται στο $units, όχι στο «$unit»';
  @override
  String templateProblemPadWidth(String filter, String argument) =>
      '«$filter» θέλει αριθμό για το πλάτος του και το «$argument» δεν είναι '
      'αριθμός';
  @override
  String templateProblemUnknownFilter(String name) => 'άγνωστο φίλτρο «$name»';
  @override
  String get diagramTitle => 'Διάγραμμα';

  @override
  String get fullScreen => 'Πλήρης οθόνη';
  @override
  String get commandInsertDiagram => 'Εισαγωγή διαγράμματος…';

  @override
  String get toolbarDiagram => 'Διάγραμμα';

  @override
  String diagramAllKinds(int count) => 'Όλοι οι $count τύποι';

  @override
  String get diagramCommonKinds => 'Συχνοί τύποι';

  @override
  String diagramOpensBuilder(String kind) => '$kind, ανοίγει τον δημιουργό';

  @override
  String diagramInsertsStarter(String kind) => '$kind, εισάγει πρότυπο';

  @override
  String get diagramKindFlowchart => 'Διάγραμμα ροής';

  @override
  String get diagramHintFlowchart => 'Βήματα και επιλογές';

  @override
  String get diagramKindSequence => 'Ακολουθία';

  @override
  String get diagramHintSequence => 'Μηνύματα με τη σειρά';

  @override
  String get diagramKindPie => 'Πίτα';

  @override
  String get diagramHintPie => 'Μερίδια ενός συνόλου';

  @override
  String get diagramKindGantt => 'Gantt';

  @override
  String get diagramHintGantt => 'Εργασίες σε ημερομηνίες';

  @override
  String get diagramKindMindMap => 'Νοητικός χάρτης';

  @override
  String get diagramHintMindMap => 'Ιδέες γύρω από μια ρίζα';

  @override
  String get diagramKindTimeline => 'Χρονολόγιο';

  @override
  String get diagramHintTimeline => 'Γεγονότα με σειρά';

  @override
  String get diagramKindClass => 'Κλάσεις';

  @override
  String get diagramHintClass => 'Τύποι και σχέσεις';

  @override
  String get diagramKindState => 'Καταστάσεις';

  @override
  String get diagramHintState => 'Καταστάσεις και μεταβάσεις';

  @override
  String get diagramKindEr => 'Οντότητες-σχέσεις';

  @override
  String get diagramHintEr => 'Οντότητες και σχέσεις';

  @override
  String get diagramKindC4 => 'C4';

  @override
  String get diagramHintC4 => 'Άνθρωποι και συστήματα';

  @override
  String get diagramKindRequirement => 'Απαιτήσεις';

  @override
  String get diagramHintRequirement => 'Ανάγκες και κάλυψή τους';

  @override
  String get diagramKindJourney => 'Διαδρομή χρήστη';

  @override
  String get diagramHintJourney => 'Πώς πήγε μια εργασία';

  @override
  String get diagramKindGitGraph => 'Γράφος Git';

  @override
  String get diagramHintGitGraph => 'Κλάδοι και commits';

  @override
  String get diagramKindKanban => 'Kanban';

  @override
  String get diagramHintKanban => 'Κάρτες σε στήλες';

  @override
  String get diagramKindQuadrant => 'Τεταρτημόριο';

  @override
  String get diagramHintQuadrant => 'Σημεία σε δύο άξονες';

  @override
  String get diagramKindXyChart => 'Διάγραμμα XY';

  @override
  String get diagramHintXyChart => 'Ράβδοι και γραμμές';

  @override
  String get diagramKindSankey => 'Sankey';

  @override
  String get diagramHintSankey => 'Ροές μεταξύ κόμβων';

  @override
  String get diagramKindBlock => 'Μπλοκ';

  @override
  String get diagramHintBlock => 'Μπλοκ σε πλέγμα';

  @override
  String get diagramKindPacket => 'Πακέτο';

  @override
  String get diagramHintPacket => 'Πεδία ανά bit';

  @override
  String get diagramKindRadar => 'Ραντάρ';

  @override
  String get diagramHintRadar => 'Καμπύλες σε άξονες';

  @override
  String get diagramKindTreemap => 'Treemap';

  @override
  String get diagramHintTreemap => 'Δέντρο ως εμβαδά';

  @override
  String get diagramKindArchitecture => 'Αρχιτεκτονική';

  @override
  String get diagramHintArchitecture => 'Υπηρεσίες και συνδέσεις';

  @override
  String get commandExpandSelection => 'Επέκταση επιλογής';

  @override
  String get commandShrinkSelection => 'Συρρίκνωση επιλογής';

  @override
  String get commandGoToHeading => 'Μετάβαση σε τίτλο';

  @override
  String get commandGoToLine => 'Μετάβαση σε γραμμή';

  @override
  String get commandNextHeading => 'Επόμενος τίτλος';

  @override
  String get commandPreviousHeading => 'Προηγούμενος τίτλος';

  @override
  String get commandToggleFold => 'Αναδίπλωση/Ξεδίπλωση';

  @override
  String get commandFoldAll => 'Αναδίπλωση όλων';

  @override
  String get commandUnfoldAll => 'Ξεδίπλωση όλων';

  @override
  String goToLineHint(int line, int lines) =>
      'Γραμμή $line από $lines. Πληκτρολογήστε αριθμό γραμμής ή γραμμή:στήλη.';

  @override
  String get commandInsertTemplate => 'Εισαγωγή προτύπου';
  @override
  String get commandInsertColumns => 'Εισαγωγή στηλών';

  @override
  String get commandInsertEisenhower => 'Εισαγωγή πίνακα Eisenhower';

  @override
  String get eisenhowerMatrix => 'Πίνακας Eisenhower';

  @override
  String get commandInsertMindMap => 'Εισαγωγή νοητικού χάρτη';

  @override
  String get commandConvertListToMindMap => 'Μετατροπή λίστας σε νοητικό χάρτη';
  @override
  String get commandMoveLineUp => 'Μετακίνηση γραμμής προς τα πάνω';
  @override
  String get commandMoveLineDown => 'Μετακίνηση γραμμής προς τα κάτω';
  @override
  String get commandDuplicateLineUp => 'Αντιγραφή γραμμής προς τα πάνω';
  @override
  String get commandDuplicateLineDown => 'Αντιγραφή γραμμής προς τα κάτω';
  @override
  String get commandDeleteLine => 'Διαγραφή γραμμής';
  @override
  String get commandInsertLineBelow => 'Εισαγωγή γραμμής από κάτω';
  @override
  String get commandInsertLineAbove => 'Εισαγωγή γραμμής από πάνω';
  @override
  String get commandSelectLine => 'Επιλογή γραμμής';

  @override
  String get commandFormatTable => 'Μορφοποίηση πίνακα';
  @override
  String get commandGoToMatchingBracket => 'Μετάβαση στην αντίστοιχη παρένθεση';
  @override
  String get commandToggleComment => 'Εναλλαγή σχολίου';
  @override
  String get commandJoinLines => 'Συγχώνευση γραμμών';
  @override
  String get commandUpperCase => 'Μετατροπή σε κεφαλαία';
  @override
  String get commandLowerCase => 'Μετατροπή σε πεζά';
  @override
  String get commandTitleCase => 'Μετατροπή σε κεφαλαίο αρχικό γράμμα';
  @override
  String get commandSortLinesAscending => 'Ταξινόμηση γραμμών σε αύξουσα σειρά';
  @override
  String get commandSortLinesDescending =>
      'Ταξινόμηση γραμμών σε φθίνουσα σειρά';
  @override
  String get toolMindMapSubtitle =>
      'Αντικαθιστά τη λίστα στον δείκτη με νοητικό χάρτη';

  @override
  String get toolMindMapNeedsList => 'Ο δείκτης δεν βρίσκεται σε λίστα';

  @override
  String get toolEisenhowerSubtitle =>
      'Πλέγμα από επείγουσες και σημαντικές εργασίες';

  @override
  String get eisenhowerUrgent => 'Επείγον';

  @override
  String get eisenhowerNotUrgent => 'Μη επείγον';

  @override
  String get eisenhowerImportant => 'Σημαντικό';

  @override
  String get eisenhowerNotImportant => 'Μη σημαντικό';

  @override
  String get toolNeedsEditor => 'Η σημείωση δεν είναι ανοιχτή στον επεξεργαστή';

  @override
  String ocrEngineName(String version) => 'Tesseract $version';

  @override
  String get settingsSectionTextRecognition => 'Αναγνώριση κειμένου';

  @override
  String get ocrIntro =>
      'Διαβάζει το κείμενο σαρωμένων PDF και εικόνων σε μια '
      'σημείωση δίπλα τους. Όλα εκτελούνται σε αυτή τη συσκευή: η '
      'μηχανή και κάθε γλώσσα κατεβαίνουν μία φορά, όταν χρειαστούν '
      'για πρώτη φορά.';

  @override
  String get ocrEngineTitle => 'Μηχανή';

  @override
  String get ocrEngineSystem => 'Βιβλιοθήκη συστήματος';

  @override
  String get ocrEngineBundled => 'Περιλαμβάνεται στην εφαρμογή';

  @override
  String get ocrEngineUnavailable => 'Δεν υπάρχει μηχανή για αυτή τη συσκευή';

  @override
  String get ocrEngineDeleteTitle => 'Διαγραφή της μηχανής;';

  @override
  String get ocrQualityTitle => 'Ποιότητα';

  @override
  String get ocrQualityFast => 'Γρήγορη';

  @override
  String get ocrQualityBest => 'Βέλτιστη';

  @override
  String get ocrQualityHint =>
      'Γρήγορη: 1–4 MB ανά γλώσσα, γρήγορη σε κάθε συσκευή. '
      'Βέλτιστη: 10–15 MB ανά γλώσσα, καλύτερη σε δύσκολες '
      'σαρώσεις, δύο έως τρεις φορές πιο αργή. Κάθε ποιότητα έχει '
      'τις δικές της γλώσσες.';

  @override
  String get ocrLanguageTitle => 'Προεπιλεγμένη γλώσσα';

  @override
  String get ocrAlsoTitle => 'Δεύτερη γλώσσα';

  @override
  String get ocrAlsoSubtitle => 'Για σελίδες που αναμειγνύουν δύο γλώσσες';

  @override
  String get ocrAlsoNone => 'Καμία';

  @override
  String ocrOnDevice(String size) => 'Σε αυτή τη συσκευή · $size';

  @override
  String get ocrOtherLanguages => 'Άλλες γλώσσες';

  @override
  String ocrSearchLanguages(int count) => 'Αναζήτηση σε $count γλώσσες';

  @override
  String get ocrLanguageDefault => 'Προεπιλογή';

  @override
  String ocrLanguageDeleteTitle(String language) =>
      'Διαγραφή της γλώσσας $language;';

  @override
  String ocrDeleteBody(String size) =>
      'Θα ελευθερωθούν $size. Θα κατέβει ξανά όταν το χρειαστεί η '
      'αναγνώριση κειμένου.';

  @override
  String get ocrRecognizeAction => 'Αναγνώριση κειμένου';

  @override
  String get ocrPagesTitle => 'Σελίδες';

  @override
  String ocrPagesAll(int count) => 'Όλες ($count)';

  @override
  String ocrPagesThis(int page) => 'Αυτή η σελίδα ($page)';

  @override
  String get ocrPagesFrom => 'Από';

  @override
  String get ocrPagesTo => 'έως';

  @override
  String get ocrSavedAs => 'Αποθηκεύεται ως';

  @override
  String get ocrSavedAsHint =>
      'Μια σημείωση δίπλα στο αρχείο, μία ενότητα ανά σελίδα. Η '
      'αναζήτηση τη βρίσκει όπως κάθε σημείωση.';

  @override
  String get ocrPdfHasText =>
      'Αυτό το PDF περιέχει ήδη κείμενο: ίσως δεν χρειάζεται αναγνώριση.';

  @override
  String ocrNeedsDownload(String size) => 'Πρώτα μια λήψη $size';

  @override
  String get ocrNeedsDownloadHint =>
      'Μόνο μία φορά: μετά λειτουργεί εκτός σύνδεσης.';

  @override
  String get ocrDownloadAndRecognize => 'Λήψη και αναγνώριση';

  @override
  String ocrRecognizing(int page, int total) =>
      'Αναγνώριση σελ. $page από $total';

  @override
  String get ocrPreparing => 'Λήψη όσων χρειάζεται η αναγνώριση…';

  @override
  String ocrRecognized(int words) => 'Το κείμενο αναγνωρίστηκε · $words λέξεις';

  @override
  String get ocrOpenText => 'Άνοιγμα κειμένου';

  @override
  String get ocrFailed => 'Η αναγνώριση κειμένου απέτυχε';

  @override
  String get commandNeedOcrFile => 'Χρειάζεται PDF ή εικόνα στην οθόνη';

  @override
  String get ocrTextTitle => 'Κείμενο';

  @override
  String get ocrScanTitle => 'Σάρωση';

  @override
  String get ocrOpenAsNote => 'Άνοιγμα ως σημείωση';

  @override
  String get ocrShowText => 'Εμφάνιση κειμένου';

  @override
  String get ocrHideText => 'Απόκρυψη κειμένου';

  @override
  String get ocrCopyText => 'Αντιγραφή';
  @override
  String get ocrAreaTitle => 'Αναγνωρισμένο κείμενο';
  @override
  String get ocrAreaAction => 'Κείμενο περιοχής';
  @override
  String get ocrAreaNothing => 'Δεν βρέθηκε κείμενο.';

  @override
  String ocrLostPlaces(int page, int lines) =>
      'σελ. $page: γραμμές χωρίς θέση στη σάρωση: $lines. Οι '
      'σημειώσεις εκεί αφορούν όλη τη σελίδα.';

  @override
  String ocrRecognizeAgain(int page) => 'Νέα αναγνώριση σελ. $page';

  @override
  String get captureWebPage => 'Αποθήκευση ιστοσελίδας';

  @override
  String get capturePageField => 'Σελίδα';

  @override
  String get captureFromClipboard => 'Από το πρόχειρο.';

  @override
  String get captureInvalidUrl =>
      'Μια διεύθυνση ιστού ξεκινά με http:// ή https://.';

  @override
  String get captureRead => 'Ανάγνωση';

  @override
  String get captureDownloading => 'Λήψη…';

  @override
  String captureDownloaded(String size) => 'Λήφθηκε · $size';

  @override
  String captureFewWords(int words) => 'Βρέθηκαν μόνο $words λέξεις';

  @override
  String get captureRunningBrowser =>
      'Η σελίδα εκτελείται σε πρόγραμμα περιήγησης…';

  @override
  String get captureBrowserPrivacy =>
      'Το πρόγραμμα περιήγησης εκτελείται κρυφά, με δικό του προφίλ που '
      'διαγράφεται μετά: ο δικός σας περιηγητής και οι συνδέσεις του δεν '
      'αγγίζονται.';

  @override
  String get captureReadInBrowser =>
      'Διαβάστηκε αφού εκτελέστηκε η σελίδα σε πρόγραμμα περιήγησης';

  @override
  String get captureNoArticle =>
      'Δεν βρέθηκε άρθρο: η σημείωση κρατά τον τίτλο, την περιγραφή και τον '
      'σύνδεσμο.';

  @override
  String get captureTitleField => 'Τίτλος';

  @override
  String get captureFolderField => 'Φάκελος';

  @override
  String get captureAddTag => 'Προσθήκη ετικέτας';

  @override
  String get capturePreview => 'Προεπισκόπηση';

  @override
  String captureWordsMinutes(int words, int minutes) =>
      '$words λέξεις · $minutes λεπ.';

  @override
  String captureDownloadPictures(int count, String folder) =>
      'Λήψη των $count εικόνων στο $folder/';

  @override
  String get captureRemoved => 'Αφαιρέθηκαν';

  @override
  String captureRemovedCode(int scripts, int styles) =>
      '$scripts σενάρια και $styles στυλ';

  @override
  String get captureRemovedMenu => 'Το μενού πλοήγησης';

  @override
  String get captureRemovedBanner => 'Ένα πλαίσιο για cookies';

  @override
  String captureRemovedAround(int words) => 'Η υπόλοιπη σελίδα · $words λέξεις';

  @override
  String get captureSaveNote => 'Αποθήκευση σημείωσης';

  @override
  String get captureSaving => 'Αποθήκευση…';

  @override
  String captureUnreadableNotice(String url) =>
      'Το Niman δεν μπόρεσε να διαβάσει αυτή τη σελίδα: δείχνει το κείμενό '
      'της μόνο μετά από σύνδεση ή ένα σενάριο που δεν μπόρεσε να '
      'εκτελεστεί. [Ανοίξτε τον σύνδεσμο](<$url>) για να τη διαβάσετε.';

  @override
  String get captureFailScheme =>
      'Μόνο σελίδες http και https μπορούν να αποθηκευτούν.';

  @override
  String get captureFailRedirects =>
      'Η σελίδα ανακατευθύνει πάρα πολλές φορές.';

  @override
  String get captureFailTimeout => 'Η σελίδα δεν απάντησε εγκαίρως.';

  @override
  String get captureFailTooLarge => 'Η σελίδα είναι μεγαλύτερη από 10 MB.';

  @override
  String get captureFailNotHtml =>
      'Αυτή δεν είναι ιστοσελίδα: αρχείο, PDF ή εικόνα.';

  @override
  String captureFailStatus(String code) =>
      'Ο ιστότοπος απάντησε με σφάλμα ($code).';

  @override
  String get captureFailNetwork =>
      'Η σελίδα δεν ήταν προσβάσιμη: ελέγξτε τη σύνδεση.';

  @override
  String get captureDropHint => 'Αφήστε για να αποθηκευτεί αυτή η σελίδα';

  @override
  String get captureDropDetail => 'Το παράθυρο αποθήκευσης ανοίγει με αυτήν.';

  @override
  String get captureSaveToNiman => 'Αποθήκευση στο Niman';

  @override
  String get captureBackgroundHint =>
      'Επιστρέφετε στο πρόγραμμα περιήγησης· μια ειδοποίηση θα σας πει πότε '
      'η σημείωση είναι έτοιμη.';

  @override
  String get captureAppendToNote => 'Προσθήκη σε σημείωση';

  @override
  String get captureAppend => 'Προσθήκη';

  @override
  String captureReadingHost(String host) => 'Ανάγνωση του $host…';

  @override
  String captureSavedTitle(String title) => 'Αποθηκεύτηκε: $title';

  @override
  String captureSavedBody(String folder, int words, int images) =>
      '$folder · $words λέξεις · $images εικόνες';

  @override
  String get captureSavedUnreadable => 'Αποθηκεύτηκε χωρίς το άρθρο';

  @override
  String captureUnreadableBody(String host) =>
      'Το $host δεν διαβάστηκε: κρατήθηκαν ο τίτλος, η περιγραφή και ο '
      'σύνδεσμος';

  @override
  String captureQuoteAdded(String note) => 'Το απόσπασμα προστέθηκε στο $note';

  @override
  String captureQuoteFrom(String title) => 'από «$title»';

  @override
  String captureFailedTitle(String host) =>
      'Δεν ήταν δυνατή η αποθήκευση του $host';

  @override
  String get captureShowFolder => 'Εμφάνιση φακέλου';

  @override
  String get captureOpen => 'Άνοιγμα';

  @override
  String get captureQuote => 'Απόσπασμα';

  @override
  String captureNewNoteIn(String folder) => 'Νέα σημείωση στο $folder';

  @override
  String captureDownloadPicturesTo(String folder) =>
      'Λήψη των εικόνων στο $folder/';

  @override
  String get highlightAction => 'Επισήμανε';

  @override
  String get highlightMark => 'Επισήμανση';
  @override
  String get gatherHighlightsAction => 'Συγκέντρωση επισημάνσεων';
  @override
  String get gatherHighlightsEmpty =>
      'Δεν υπάρχει ακόμη τίποτα επισημασμένο ή σχολιασμένο.';
  @override
  String get gatherHighlightsKeep => 'Διατήρηση στη σημείωση σχολίων';
  @override
  String get gatherHighlightsKept => 'Αποθηκεύτηκε στη σημείωση σχολίων.';
  @override
  String get gatherHighlightsHeading => 'Επισημάνσεις';

  @override
  String get highlightRemove => 'Αφαίρεση επισήμανσης';

  @override
  String get highlightFailed => 'Δεν ήταν δυνατή η αποθήκευση της επισήμανσης';

  @override
  String get highlightYellow => 'Κίτρινο';

  @override
  String get highlightGreen => 'Πράσινο';

  @override
  String get highlightBlue => 'Μπλε';

  @override
  String get highlightPink => 'Ροζ';

  @override
  String get selectionListen => 'Ακρόαση';

  @override
  String get highlightInYellow => 'Επισήμανση με κίτρινο';

  @override
  String get highlightInGreen => 'Επισήμανση με πράσινο';

  @override
  String get highlightInBlue => 'Επισήμανση με μπλε';

  @override
  String get highlightInPink => 'Επισήμανση με ροζ';

  @override
  String get otherApps => 'Άλλες εφαρμογές';

  @override
  String otherAppsCount(int count) => count == 1
      ? 'Μεταφραστές, βοηθοί, αναζήτηση: 1 εφαρμογή'
      : 'Μεταφραστές, βοηθοί, αναζήτηση: $count εφαρμογές';

  @override
  String get otherAppsPinned => 'Καρφιτσωμένες';

  @override
  String get otherAppsAll => 'Όλες';

  @override
  String get otherAppsPinHint =>
      'Η πινέζα βάζει μια εφαρμογή στο πρώτο φύλλο, πάνω από τις «Άλλες '
      'εφαρμογές».';

  @override
  String otherAppsFailed(String app) =>
      'Η εφαρμογή $app δεν μπόρεσε να λάβει το κείμενο';

  @override
  String get otherAppsBack => 'Πίσω στα Περισσότερα';

  @override
  String get highlightCopy => 'Αντιγραφή';

  @override
  String get pasteAsMarkdown => 'Επικόλληση ως Markdown';

  @override
  String get pastedAsTable => 'Επικολλήθηκε ως πίνακας';

  @override
  String get pastedAsLink => 'Επικολλήθηκε ως σύνδεσμος';

  @override
  String get pasteAsText => 'Επικόλληση ως κείμενο';

  @override
  String attachFailed(String name) => 'Δεν ήταν δυνατή η επισύναψη του $name';

  @override
  String get pastedAsMarkdown => 'Επικολλήθηκε ως Markdown';

  @override
  String pastedAsMarkdownWithLink(String host) =>
      'Επικολλήθηκε ως Markdown · με τον σύνδεσμο προς $host';

  @override
  String get settingsAreaNavigation => 'Πλοήγηση';

  @override
  String get navigationIntro =>
      'Σύρετε ένα μέρος εκεί που το θέλετε· ένα κρυφό μένει στην παλέτα '
      'εντολών. Σε υπολογιστή η στήλη αριστερά τα δείχνει όλα εκτός από τα '
      'κρυφά, με αυτή τη σειρά.';

  @override
  String get navigationScopeLibrary => 'Αυτή η βιβλιοθήκη';

  @override
  String get navigationScopeDevice => 'Μόνο σε αυτή τη συσκευή';

  @override
  String get tabMore => 'Περισσότερα';
  @override
  String get navigationPhoneBar => 'Γραμμή τηλεφώνου';
  @override
  String get navigationSectionBar => 'Στη γραμμή';
  @override
  String get navigationSectionMore => 'Στο «Περισσότερα»';
  @override
  String get navigationSectionHidden => 'Κρυφά';
  @override
  String get navigationNothingHidden => 'Τίποτα δεν είναι κρυφό';
  @override
  String get navigationMoveToBar => 'Μετακίνηση στη γραμμή';
  @override
  String get navigationMoveUnderMore => 'Μετακίνηση στο «Περισσότερα»';
  @override
  String get navigationBarFull =>
      'Η γραμμή χωράει τέσσερα μέρη: βγάλτε πρώτα ένα';
  @override
  String get navigationLastInBar => 'Ένα μέρος μένει πάντα στη γραμμή';
  @override
  String navigationNotInBar(String place) => 'Δεν μπαίνει στη γραμμή: $place';
  @override
  String backToPlace(String place) => 'πίσω στο $place';
  @override
  String get morePlaces => 'Μέρη';
  @override
  String get moreImportConvert => 'Εισαγωγή και μετατροπή';
  @override
  String moreSyncConflicts(int count) =>
      count == 1 ? '1 σύγκρουση' : '$count συγκρούσεις';
  @override
  String get navigationAlwaysShown => 'Πάντα ορατό';
  @override
  String get featuresTitle => 'Λειτουργίες';
  @override
  String get featureOffInFeatures => 'Απενεργοποιημένο στις Λειτουργίες';
  @override
  String get featureOffInLibrary => 'Απενεργοποιημένο σε αυτή τη βιβλιοθήκη';
  @override
  String featureOffInLibraryNamed(String feature) =>
      'Απενεργοποιημένο σε αυτή τη βιβλιοθήκη: $feature';
  @override
  String get featureNameSearch => 'Αναζήτηση';
  @override
  String get featureNameQuickNote => 'Γρήγορη σημείωση';
  @override
  String get featureNameTemplates => 'Πρότυπα';
  @override
  String get featureNameCapture => 'Αποθήκευση ιστοσελίδων';
  @override
  String get featureNameTodo => 'Καθήκοντα και υπενθυμίσεις';
  @override
  String get featureNameJournal => 'Ημερολόγιο';
  @override
  String get featureNameCalendar => 'Ημερολόγιο συμβάντων';
  @override
  String get featureNameLists => 'Λίστες';
  @override
  String get featureNameShopping => 'Λίστες αγορών';
  @override
  String get featureNameAudio => 'Φωνητικές σημειώσεις';
  @override
  String get featureNameTranscription => 'Μεταγραφή';
  @override
  String get featureNameSlides => 'Παρουσιάσεις';
  @override
  String get featureNameFlashcards => 'Κάρτες και μελέτη';
  @override
  String get featureNameReaders => 'Αναγνώστες PDF, EPUB και κόμικ';
  @override
  String get featureNameAnnotations => 'Σχολιασμοί';
  @override
  String get featureNameOcr => 'Αναγνώριση κειμένου';
  @override
  String get featureNameHome => 'Αρχική';
  @override
  String get featureNameWidgets => 'Widget αρχικής οθόνης';
  @override
  String get featuresDescription =>
      'Τι χρησιμοποιεί αυτή η βιβλιοθήκη. Η απενεργοποίηση δεν διαγράφει '
      'τίποτα από τα αρχεία σας.';
  @override
  String get featuresPresetLabel => 'Προεπιλογή';
  @override
  String get featurePresetEverything => 'Όλα';
  @override
  String get featurePresetWriting => 'Γραφή';
  @override
  String get featurePresetNotesOnly => 'Μόνο σημειώσεις';
  @override
  String get featurePresetTasks => 'Καθήκοντα και ημερολόγιο';
  @override
  String get featurePresetCustom => 'Προσαρμοσμένη';
  @override
  String get featurePresetEverythingHint => 'όλη η εφαρμογή';
  @override
  String get featurePresetWritingHint =>
      'σημειώσεις, αναζήτηση, πρότυπα, αναγνώστες';
  @override
  String get featurePresetNotesOnlyHint => 'σημειώσεις, αναζήτηση, σύνδεσμοι';
  @override
  String get featurePresetTasksHint =>
      'καθήκοντα, ημερολόγιο, ημερολόγιο συμβάντων, Αρχική';
  @override
  String get featuresSectionFinding => 'Εύρεση και γραφή';
  @override
  String get featuresSectionPlanning => 'Προγραμματισμός';
  @override
  String get featuresSectionKinds => 'Είδη σημειώσεων';
  @override
  String get featuresSectionReading => 'Ανάγνωση';
  @override
  String get featuresSectionAround => 'Γύρω από την εφαρμογή';
  @override
  String featureNeeds(String feature) => 'Απαιτεί: $feature';
  @override
  String get featureAboutSearch => 'Βρίσκει λέξεις σε όλες τις σημειώσεις';
  @override
  String get featureAboutQuickNote => 'Μια σημείωση πάντα πρόχειρη';
  @override
  String get featureAboutTemplates =>
      'Νέες σημειώσεις που ξεκινούν ήδη συμπληρωμένες';
  @override
  String get featureAboutCapture =>
      'Αποθηκεύει ιστοσελίδες και αποσπάσματα ως σημειώσεις';
  @override
  String get featureAboutTodo =>
      'Πράγματα προς εκτέλεση στο todo.txt, με υπενθυμίσεις';
  @override
  String get featureAboutJournal => 'Μία σημείωση την ημέρα';
  @override
  String get featureAboutCalendar =>
      'Συμβάντα στο calendar.txt, με υπενθυμίσεις';
  @override
  String get featureAboutLists => 'Σημειώσεις με στοιχεία που τσεκάρετε';
  @override
  String get featureAboutShopping => 'Τι να αγοράσετε και πόσο';
  @override
  String get featureAboutAudio => 'Ηχογραφήσεις φωνής μέσα σε σημείωση';
  @override
  String get featureAboutTranscription =>
      'Μετατρέπει τις ηχογραφήσεις φωνής σε κείμενο';
  @override
  String get featureAboutSlides => 'Σημειώσεις που προβάλλονται ως παρουσίαση';
  @override
  String get featureAboutFlashcards =>
      'Κάρτες με ερώτηση και απάντηση, για αποστήθιση';
  @override
  String get featureAboutKanban =>
      'Κάρτες που περνούν από στήλη σε στήλη όσο προχωρά η δουλειά';
  @override
  String get featureAboutReaders =>
      'Ανοίγει PDF, βιβλία και κόμικ μέσα στο Niman';
  @override
  String get featureAboutAnnotations =>
      'Επισημάνσεις και σχόλια σε ό,τι διαβάζετε';
  @override
  String get featureAboutCatalogs =>
      'Βρίσκει και κατεβάζει βιβλία από διαδικτυακούς καταλόγους';
  @override
  String get featureAboutOcr => 'Διαβάζει το κείμενο σε εικόνες και σαρώσεις';
  @override
  String get featureAboutHome =>
      'Μια αρχική σελίδα με τα πλακίδια που επιλέγετε';
  @override
  String get featureAboutWidgets =>
      'Τα καθήκοντα και οι σημειώσεις σας στην αρχική οθόνη του τηλεφώνου';
  @override
  String get featureOffSearch => 'Ανενεργό: χωρίς οθόνη και εντολές αναζήτησης';
  @override
  String get featureOffQuickNote =>
      'Ανενεργό: το κοινοποιημένο κείμενο πηγαίνει στο Εισαγωγή';
  @override
  String get featureOffTemplates =>
      'Ανενεργό: οι νέες σημειώσεις και οι εγγραφές ημερολογίου ξεκινούν με '
      'την προεπιλογή τους';
  @override
  String get featureOffCapture =>
      'Ανενεργό: χωρίς αποθήκευση σελίδων· οι σύνδεσμοι μένουν απλοί σύνδεσμοι';
  @override
  String get featureOffTodo =>
      'Ανενεργό: το todo.txt μένει απλό αρχείο· χωρίς υπενθυμίσεις';
  @override
  String get featureOffJournal =>
      'Ανενεργό: οι εγγραφές μένουν συνηθισμένες σημειώσεις';
  @override
  String get featureOffCalendar =>
      'Ανενεργό: το calendar.txt μένει απλό αρχείο· χωρίς υπενθυμίσεις '
      'γεγονότων';
  @override
  String get featureOffKind => 'Ανενεργό: ανοίγουν ως απλές σημειώσεις';
  @override
  String get featureOffTranscription =>
      'Ανενεργό: χωρίς ενέργεια μεταγραφής· οι φωνητικές σημειώσεις '
      'εξακολουθούν να ηχογραφούνται και να αναπαράγονται';
  @override
  String get featureOffReaders =>
      'Ανενεργό: ανοίγουν στην εφαρμογή του συστήματος';
  @override
  String get featureOffAnnotations =>
      'Ανενεργό: χωρίς επισημάνσεις ή σημάδια· οι σημειώσεις που έχουν ήδη '
      'γίνει μένουν';
  @override
  String get featureOffOcr =>
      'Ανενεργό: χωρίς σάρωση· το κείμενο που έχει ήδη διαβαστεί μένει';
  @override
  String get featureOffHome => 'Ανενεργό: χωρίς οθόνη και πλακίδια Αρχική';
  @override
  String get featureOffWidgets =>
      'Ανενεργό: τα γραφικά στοιχεία δείχνουν ότι αυτό είναι απενεργοποιημένο';
  @override
  String get featuresIntroTitle => 'Επιλέξτε τι χρησιμοποιεί αυτή η βιβλιοθήκη';
  @override
  String get featuresIntroBody =>
      'Το Niman σας αφήνει τώρα να επιλέξετε τι χρησιμοποιεί αυτή η '
      'βιβλιοθήκη. Όλα είναι ενεργά· απενεργοποιήστε ό,τι δεν χρειάζεστε. '
      'Μπορείτε να το αλλάξετε αργότερα στις Ρυθμίσεις → Λειτουργίες.';
  @override
  String get featuresIntroDone => 'Τέλος';
  @override
  String get featuresCreatedTitle => 'Σε τι χρησιμεύει αυτή η βιβλιοθήκη;';
  @override
  String get featuresCreatedBody =>
      'Διαλέξτε μια αρχή. Ρυθμίζει μόνο τους διακόπτες παρακάτω· μπορείτε να '
      'αλλάξετε οποιονδήποτε, τώρα ή αργότερα στις Ρυθμίσεις → Λειτουργίες.';
  @override
  String get featuresShowIntroTitle => 'Εμφάνιση ξανά αυτής της εισαγωγής';
  @override
  String get featuresShowIntroBody =>
      'Η κάρτα που εξηγεί αυτή την οθόνη. Δεν αλλάζει κανέναν διακόπτη.';
  @override
  String get featuresShowIntroAction => 'Εμφάνιση';
  @override
  String featuresRemindersCancelled(int count) =>
      count == 1 ? 'Ακυρώθηκε 1 υπενθύμιση' : 'Ακυρώθηκαν $count υπενθυμίσεις';
  @override
  String get navigationStart => 'Ανοίγει σε';
  @override
  String navigationStartHidden(String hidden, String start) =>
      'Το $hidden είναι κρυφό: η εφαρμογή ανοίγει σε $start.';

  @override
  String get newSlidesTitle => 'Νέα παρουσίαση';

  @override
  String get newSlidesDefault => 'Η παρουσίασή μου';

  @override
  String get showSlidesTooltip => 'Εμφάνιση διαφανειών';

  @override
  String get slidesPresent => 'Παρουσίαση';

  @override
  String get slidesPresenterView => 'Προβολή παρουσιαστή';

  @override
  String get slidesMarkdownPreview => 'Προεπισκόπηση Markdown';

  @override
  String get slidesExportPdf => 'Εξαγωγή διαφανειών σε PDF';

  @override
  String get slidesSpeakerNotes => 'Σημειώσεις ομιλητή';

  @override
  String get slidesOverview => 'Επισκόπηση';

  @override
  String get slidesNotes => 'Σημειώσεις';

  @override
  String get slidesExit => 'Έξοδος';

  @override
  String get slidesPrevious => 'Προηγούμενη';

  @override
  String get slidesNext => 'Επόμενη';

  @override
  String get slidesNow => 'Τώρα';

  @override
  String get slidesElapsed => 'Πέρασε';

  @override
  String get slidesSlideOnly => 'Μόνο η διαφάνεια';

  @override
  String get slidesPause => 'Παύση';

  @override
  String get slidesRestart => 'Επανεκκίνηση';

  @override
  String get slidesSwipeToExit => 'Σύρετε προς τα κάτω για έξοδο';

  @override
  String get slidesMarkdown => 'Markdown';

  @override
  String get commandNeedSlidesNote => 'Χρειάζεται ανοιχτή παρουσίαση';

  @override
  String get slidesTemplateSecond => 'Δεύτερη διαφάνεια';

  @override
  String get slidesTemplatePoint => 'Ένα σημείο';

  @override
  String get slidesTemplateNote => 'τι να πείτε εδώ — το βλέπετε μόνο εσείς.';

  @override
  String get tabHome => 'Αρχική';

  @override
  String get homeTileActions => 'Ενέργειες';

  @override
  String get homeTileJournalToday => 'Σημερινό ημερολόγιο';

  @override
  String get homeTileTasksDue => 'Εργασίες προς λήξη';

  @override
  String get homeTileRecent => 'Πρόσφατες αλλαγές';
  @override
  String get homeTileContinueReading => 'Συνέχεια ανάγνωσης';

  @override
  String get homeTilePinned => 'Καρφιτσωμένες';

  @override
  String get homeTileJournalCalendar => 'Ημερολόγιο εγγραφών';

  @override
  String get homeTileTopTags => 'Κορυφαίες ετικέτες';

  @override
  String get homeTileRandomNote => 'Τυχαία σημείωση';

  @override
  String get homeTileSearch => 'Αποθηκευμένη αναζήτηση';

  @override
  String get homeJournalEmpty => 'Τίποτα γραμμένο σήμερα ακόμη.';

  @override
  String get homeJournalWrite => 'Γράψε τη σημερινή εγγραφή';

  @override
  String get homeTasksEmpty => 'Καμία ανοιχτή εργασία.';
  @override
  String get homeTileEventsToday => 'Σημερινά συμβάντα';
  @override
  String get homeEventsEmpty => 'Κανένα συμβάν σήμερα';

  @override
  String get homeNotesEmpty => 'Δεν υπάρχουν σημειώσεις ακόμη.';
  @override
  String get homeReadingEmpty =>
      'Δεν έχει ξεκινήσει ακόμη κανένα βιβλίο, κόμικ ή PDF.';

  @override
  String get homePinnedEmpty =>
      'Καρφίτσωσε μια σημείωση και θα εμφανιστεί εδώ.';

  @override
  String get homeTagsEmpty => 'Δεν υπάρχουν ετικέτες ακόμη.';

  @override
  String get homeSearchEmpty => 'Καμία αντιστοιχία.';

  @override
  String get homeSearchNoQuery => 'Δεν υπάρχει ερώτημα ακόμη.';

  @override
  String get homeRandomAnother => 'Άλλη μία';

  @override
  String get homeEdit => 'Επεξεργασία αρχικής';

  @override
  String get homeEditDone => 'Τέλος';

  @override
  String get homeReset => 'Επαναφορά';

  @override
  String get homeResetTitle => 'Επαναφορά της αρχικής;';

  @override
  String get homeResetBody =>
      'Όλα τα πλακίδια επιστρέφουν στην προεπιλεγμένη αρχική.';

  @override
  String get homeUseLibraryTitle => 'Χρήση της αρχικής της βιβλιοθήκης;';

  @override
  String get homeUseLibraryBody =>
      'Η δική της αρχική αυτής της συσκευής απορρίπτεται και εμφανίζεται '
      'ξανά αυτή της βιβλιοθήκης.';

  @override
  String get homeUseLibraryConfirm => 'Απόρριψη';

  @override
  String get homeAddTiles => 'Προσθήκη πλακιδίων';

  @override
  String get homeHiddenTiles => 'Κρυφά';

  @override
  String get homeTileOnHome => 'Στην αρχική';

  @override
  String get homeTileHide => 'Απόκρυψη';

  @override
  String get homeTileShow => 'Εμφάνιση';

  @override
  String get homeTileMove => 'Μετακίνηση και μέγεθος';

  @override
  String get homeMoveLeft => 'Μετακίνηση αριστερά';

  @override
  String get homeMoveRight => 'Μετακίνηση δεξιά';

  @override
  String get homeMoveUp => 'Μετακίνηση πάνω';

  @override
  String get homeMoveDown => 'Μετακίνηση κάτω';

  @override
  String get homeWider => 'Φαρδύτερο';

  @override
  String get homeNarrower => 'Στενότερο';

  @override
  String get homeTaller => 'Ψηλότερο';

  @override
  String get homeShorter => 'Κοντύτερο';

  @override
  String get homeTileSettings => 'Ρυθμίσεις πλακιδίου';

  @override
  String get homeSearchName => 'Όνομα';

  @override
  String get homeSearchQuery => 'Ερώτημα';

  @override
  String get homeSearchQueryHint => 'Λέξεις, ή κλειδί = τιμή';

  @override
  String get homeGridHint =>
      'Σύρε ένα πλακίδιο για να το μετακινήσεις και τη γωνία του για να '
      'αλλάξεις μέγεθος.';

  @override
  String get homeColumnHint =>
      'Κράτησε πατημένο ένα πλακίδιο και σύρε το για να το μετακινήσεις. '
      'Σύρε τη γωνία του για να αλλάξεις μέγεθος.';

  @override
  String get homeActionAdd => 'Προσθήκη ενέργειας';

  @override
  String get homeActionAsk => 'Ερώτηση';

  @override
  String get homeActionAskHint => 'Ερωτάται όταν πατηθεί το κουμπί';

  @override
  String get homeActionCaptureFolder => 'Ο φάκελος των λήψεων';

  @override
  String get homeActionDefaultFolder => 'Όπου πηγαίνουν οι νέες σημειώσεις';

  @override
  String get homeActionContext => 'Πλαίσιο';

  @override
  String get homeActionEdit => 'Επεξεργασία ενέργειας';

  @override
  String get homeActionFieldAdd => 'Προσθήκη πεδίου';

  @override
  String get homeActionFieldKey => 'Κλειδί frontmatter';

  @override
  String get homeActionFields => 'Πεδία';

  @override
  String get homeActionFixed => 'Σταθερό';

  @override
  String get homeActionFixedHint => 'Κείμενο ή {{date}}';

  @override
  String get homeActionFolder => 'Φάκελος';

  @override
  String get homeActionIcon => 'Εικονίδιο';

  @override
  String get homeActionKind => 'Κάνει';

  @override
  String get homeActionKindOpenNote => 'Άνοιγμα σημείωσης';

  @override
  String get homeActionLabel => 'Ετικέτα';

  @override
  String get homeActionNoNote => 'Δεν επιλέχθηκε σημείωση';

  @override
  String get homeActionNote => 'Σημείωση';

  @override
  String get homeActionNoTemplate => 'Καμία: κενή σημείωση';

  @override
  String get homeActionNoteName => 'Όνομα';

  @override
  String get homeActionOpenAfter => 'Άνοιγμα μετά τη δημιουργία';

  @override
  String get homeActionProject => 'Έργο';

  @override
  String get homeActionTemplate => 'Πρότυπο';

  @override
  String homeActionMissing(String path) =>
      'Το $path δεν υπάρχει πια στη βιβλιοθήκη';

  @override
  String get flashcardsName => 'Κάρτες';
  @override
  String get newFlashcardsTitle => 'Νέες κάρτες';
  @override
  String get newFlashcardsDefault => 'Οι κάρτες μου';
  @override
  String get showFlashcardsTooltip => 'Εμφάνιση καρτών';
  @override
  String get flashcardsNoCategory => 'Χωρίς κατηγορία';
  @override
  String flashcardsDueCount(int count) => '$count προς επανάληψη';
  @override
  String flashcardsNewCount(int count) => '$count νέες';
  @override
  String flashcardsCardCount(int count) =>
      count == 1 ? '1 κάρτα' : '$count κάρτες';
  @override
  String flashcardsStudyCount(int count) => 'Μελέτη $count';
  @override
  String flashcardsStudyCards(int count) =>
      count == 1 ? 'Μελέτη 1 κάρτας' : 'Μελέτη $count καρτών';
  @override
  String get flashcardsStudyDeck => 'Μελέτη αυτής της τράπουλας';
  @override
  String get flashcardsAddCard => 'Προσθήκη κάρτας';
  @override
  String get flashcardsQuestion => 'Ερώτηση';
  @override
  String get flashcardsAnswer => 'Απάντηση';
  @override
  String get flashcardsNextColumn => 'Επόμενη';
  @override
  String get flashcardsDue => 'Προς επανάληψη';
  @override
  String get flashcardsNew => 'Νέα';
  @override
  String flashcardsInDays(int count) =>
      count == 1 ? 'σε 1 ημέρα' : 'σε $count ημέρες';
  @override
  String flashcardsInMonths(int count) =>
      count == 1 ? 'σε 1 μήνα' : 'σε $count μήνες';
  @override
  String flashcardsInYears(int count) =>
      count == 1 ? 'σε 1 έτος' : 'σε $count έτη';
  @override
  String get flashcardsRepeated => 'Επαναλαμβανόμενη';
  @override
  String get flashcardsRepeatedTip =>
      'Αυτή η ερώτηση υπάρχει περισσότερες από μία φορές στην τράπουλα';
  @override
  String get flashcardsEmpty => 'Δεν υπάρχουν κάρτες ακόμη';
  @override
  String get flashcardsEditCard => 'Επεξεργασία κάρτας';
  @override
  String get highlightCardsAction => 'Δημιουργία κάρτας';
  @override
  String get highlightCardsCommand =>
      'Δημιουργία καρτών από τις επισημάνσεις αυτού του βιβλίου…';
  @override
  String get highlightCardsTitle => 'Κάρτες από επισημάνσεις';
  @override
  String get highlightCardsCategory => 'Κατηγορία τράπουλας';
  @override
  String get highlightCardsExisting => 'Υπάρχουσα τράπουλα…';
  @override
  String highlightCardsDone(int made, int already, String deck) =>
      'Κάρτες που δημιουργήθηκαν: $made · υπήρχαν ήδη: $already · $deck';
  @override
  String get highlightCardsNotDeck =>
      'Αυτή η σημείωση δεν είναι τράπουλα καρτών';
  @override
  String get highlightCardsNone => 'Καμία επισήμανση για κάρτες';
  @override
  String get flashcardsSuspend => 'Αναστολή κάρτας';
  @override
  String get flashcardsResume => 'Συνέχιση κάρτας';
  @override
  String get flashcardsBury => 'Αναβολή έως αύριο';
  @override
  String get flashcardsSuspended => 'Σε αναστολή';
  @override
  String get flashcardsBuried => 'Αναβλήθηκε';
  @override
  String get flashcardsLeech => 'Δύσκολη';
  @override
  String get flashcardsSentence => 'Πρόταση';
  @override
  String get flashcardsEditNote =>
      'Η πρόοδος διατηρείται όσο η ερώτηση μένει ίδια. Το Niman '
      'ξαναγράφει αυτή την κάρτα στη σημείωση.';
  @override
  String flashcardsKindRows(int count) =>
      count == 1 ? '1 γραμμή πίνακα' : '$count γραμμές πίνακα';
  @override
  String flashcardsKindLines(int count) =>
      count == 1 ? '1 γραμμή ::' : '$count γραμμές ::';
  @override
  String flashcardsKindClozes(int count) =>
      count == 1 ? '1 κενό' : '$count κενά';
  @override
  String get flashcardsEditMarkdown => 'Επεξεργασία ως Markdown';
  @override
  String get flashcardsColumnsTitle => 'Στήλες ερώτησης και απάντησης';
  @override
  String get flashcardsQuestionColumn => 'Στήλη ερώτησης';
  @override
  String get flashcardsAnswerColumn => 'Στήλη απάντησης';
  @override
  String get flashcardsColumnsNone =>
      'Κανένας πίνακας σε αυτή τη σημείωση δεν έχει πάνω από δύο '
      'στήλες.';
  @override
  String get flashcardsResetAction =>
      'Επαναφορά της επανάληψης αυτής της τράπουλας';
  @override
  String get flashcardsResetTitle => 'Επαναφορά της επανάληψης;';
  @override
  String get flashcardsResetBody =>
      'Κάθε κάρτα της τράπουλας γίνεται ξανά νέα. Η σημείωση δεν '
      'αλλάζει.';
  @override
  String get flashcardsResetConfirm => 'Επαναφορά';
  @override
  String get commandNeedFlashcardNote => 'Απαιτεί ανοιχτή σημείωση καρτών';

  @override
  String get flashcardsCardsLabel => 'Κάρτες';
  @override
  String get flashcardsShowAnswer => 'Εμφάνιση απάντησης';
  @override
  String get flashcardsGradeAgain => 'Ξανά';
  @override
  String get flashcardsGradeHard => 'Δύσκολο';
  @override
  String get flashcardsGradeGood => 'Καλό';
  @override
  String get flashcardsGradeEasy => 'Εύκολο';
  @override
  String get flashcardsToday => 'σήμερα';
  @override
  String get flashcardsTomorrow => 'αύριο';
  @override
  String flashcardsReviewTitle(String deck) => 'Μελέτη · $deck';
  @override
  String flashcardsAgainCount(int count) => '$count ξανά';
  @override
  String get flashcardsDoneToday => 'Τέλος για σήμερα';
  @override
  String flashcardsReviewedCount(int count) => '$count επαναλήφθηκαν';
  @override
  String flashcardsMinutes(int count) => '$count λεπ.';
  @override
  String flashcardsNextOn(String when) => 'Επόμενες: $when';
  @override
  String get flashcardsNothingScheduled => 'Καμία προγραμματισμένη κάρτα';
  @override
  String get flashcardsNextDeck => 'Επόμενη τράπουλα';
  @override
  String get flashcardsBackToDeck => 'Πίσω στην τράπουλα';
  @override
  String get flashcardsEndReview => 'Τέλος επανάληψης';
  @override
  String get tabStudy => 'Μελέτη';
  @override
  String get studyEmpty => 'Δεν υπάρχουν ακόμη τράπουλες';
  @override
  String get studyEmptyHint =>
      'Μια σημείωση με type: flashcard είναι μια τράπουλα καρτών.';
  @override
  String get studyStatsTitle => 'Στατιστικά';
  @override
  String get studyStatsForecast => 'Προς επανάληψη τις επόμενες 14 ημέρες';
  @override
  String get studyStatsReviewed =>
      'Κάρτες που επαναλήφθηκαν τελευταία φορά τις τελευταίες 14 ημέρες';
  @override
  String studyStatsRetention(int percent) => 'Θυμάμαι: $percent%';
  @override
  String studyStatsStreak(int days) => 'Σερί σε ημέρες: $days';
  @override
  String get studyStatsToday => 'Σήμερα';
  @override
  String get statisticsWeek => 'Εβδομάδα';
  @override
  String get statisticsMonth => 'Μήνας';
  @override
  String get statisticsYear => 'Έτος';
  @override
  String get statisticsTasks => 'Ολοκληρωμένα καθήκοντα';
  @override
  String get statisticsJournal => 'Ημέρες ημερολογίου';
  @override
  String get statisticsBooks => 'Ολοκληρωμένα βιβλία';
  @override
  String get statisticsReading => 'Χρόνος ανάγνωσης';
  @override
  String get statisticsStudy => 'Χρόνος μελέτης';
  @override
  String get statisticsCards => 'Κάρτες σε επανάληψη';
  @override
  String get statisticsWords => 'Λέξεις που γράφτηκαν';
  @override
  String get statisticsNotes => 'Σημειώσεις που δημιουργήθηκαν';
  @override
  String statisticsSince(String date) => 'από $date';
  @override
  String statisticsHours(int hours) => '$hours ώρες';
  @override
  String get statisticsFromFiles =>
      'Τα καθήκοντα, οι ημέρες ημερολογίου και τα ολοκληρωμένα βιβλία '
      'μετρώνται από τα αρχεία σας, όσο πίσω φτάνουν.';
  @override
  String get statisticsFromRecord =>
      'Οι άλλοι αριθμοί μετρώνται από την ημέρα που ενεργοποιήθηκε η '
      'καταγραφή.';
  @override
  String get statisticsNothing => 'Τίποτα αυτήν την ημέρα';
  @override
  String statisticsActiveDays(int days) => 'Ενεργές ημέρες: $days';
  @override
  String get statisticsLess => 'Λιγότερο';
  @override
  String get statisticsMore => 'Περισσότερο';
  @override
  String get statisticsRecorded => 'Τι καταγράφεται';
  @override
  String get statisticsAskTitle =>
      'Να καταγράφεται η δραστηριότητά σας σε αυτήν τη βιβλιοθήκη;';
  @override
  String get statisticsAskBody =>
      'Το Niman μετρά ήδη τα καθήκοντα, τις ημέρες ημερολογίου και τα '
      'ολοκληρωμένα βιβλία από τα αρχεία σας. Αυτά μπορεί να τα μετρά '
      'μόνο από τώρα και στο εξής:';
  @override
  String get statisticsReadingHint =>
      'Λεπτά την ημέρα, σε βιβλία, PDF και κόμικς';
  @override
  String get statisticsStudyHint => 'Λεπτά και κάρτες την ημέρα';
  @override
  String get statisticsWordsHint =>
      'Λέξεις που γράφτηκαν και σημειώσεις που δημιουργήθηκαν την '
      'ημέρα, σε όλες τις σημειώσεις';
  @override
  String get statisticsAskPrivacy =>
      'Διατηρούνται μόνο ημερήσια σύνολα, στον φάκελο της βιβλιοθήκης: '
      'ούτε τίτλοι ούτε κείμενο. Συγχρονίζονται με τη βιβλιοθήκη. Σε '
      'κοινόχρηστη βιβλιοθήκη είναι όλων μαζί, χωρίς ονόματα.';
  @override
  String get statisticsRecord => 'Καταγραφή';
  @override
  String get statisticsPrevious => 'Προηγούμενη περίοδος';
  @override
  String get statisticsNext => 'Επόμενη περίοδος';
  @override
  String get homeTileActivity => 'Δραστηριότητα';
  @override
  String get statisticsThisWeek => 'Αυτή την εβδομάδα';
  @override
  String get studyStatsRecorded =>
      'Κάρτες που επαναλήφθηκαν τις τελευταίες 14 ημέρες';
  @override
  String get statisticsGoals => 'Στόχοι';
  @override
  String get statisticsGoalsHint =>
      'Εμφανίζονται στη σελίδα Στατιστικά και στο πλακίδιο Δραστηριότητα. '
      'Χωρίς ειδοποιήσεις';
  @override
  String get statisticsGoalBooks => 'Βιβλία τον χρόνο';
  @override
  String get statisticsGoalMinutes => 'Λεπτά ανάγνωσης την ημέρα';
  @override
  String statisticsBooksIn(String year) => 'Βιβλία το $year';
  @override
  String get statisticsReadToday => 'Ανάγνωση σήμερα';
  @override
  String statisticsOf(String done, String goal) => '$done από $goal';
  @override
  String get statisticsGoalNeedsReading =>
      'Χρειάζεται καταγραφή του χρόνου ανάγνωσης';
  @override
  String get featureAboutStatistics =>
      'Ολοκληρωμένα καθήκοντα, ημέρες ημερολογίου, ολοκληρωμένα '
      'βιβλία, και ο χρόνος και οι λέξεις που επιτρέπετε να μετρά';
  @override
  String get featureOffStatistics =>
      'Ανενεργό: χωρίς σελίδα και δεν καταγράφεται τίποτα. Ό,τι '
      'καταγράφηκε παραμένει';
  @override
  String get settingsWordsStatistics =>
      'δραστηριότητα, παρακολούθηση, χρόνος ανάγνωσης, λέξεις, απόρρητο';
  @override
  String get settingsNewCardsPerDay => 'Νέες κάρτες ανά ημέρα';
  @override
  String get settingsNewCardsPerDayHint =>
      'Ανά τράπουλα. Το 0 δεν δείχνει νέες κάρτες.';
  @override
  String get settingsSuspendLeeches => 'Αναστολή δύσκολων καρτών';
  @override
  String settingsSuspendLeechesHint(int lapses) =>
      'Μια κάρτα που ξεχάσατε $lapses φορές παύει να εμφανίζεται.';
  @override
  String get settingsStudyStartOver => 'Από την αρχή';
  @override
  String get settingsResetAllReviews => 'Επαναφορά όλων των επαναλήψεων';
  @override
  String get resetAllReviewsTitle => 'Επαναφορά όλων των επαναλήψεων;';
  @override
  String get resetAllReviewsBody =>
      'Κάθε κάρτα κάθε τράπουλας γίνεται ξανά νέα. Καμία σημείωση δεν αλλάζει.';
  @override
  String get makeFlashcardsTitle => 'Δημιουργία καρτών';
  @override
  String get makeFlashcardsDeck => 'Τράπουλα';
  @override
  String get makeFlashcardsDeckHint =>
      'Κατηγορίες χωρισμένες με /. Κενό: Χωρίς κατηγορία.';
  @override
  String get makeFlashcardsWrites => 'Γράφεται στο frontmatter';
  @override
  String makeFlashcardsAction(int count) =>
      count == 1 ? 'Δημιουργία 1 κάρτας' : 'Δημιουργία $count καρτών';
  @override
  String get makeFlashcardsNone =>
      'Αυτή η σημείωση δεν έχει πίνακα, γραμμή :: ή επισήμανση για κάρτες.';
  @override
  String get commandNeedPlainNote => 'Απαιτεί ανοιχτή σημείωση χωρίς τύπο';
  @override
  String get commandNeedEditorOpen =>
      'Απαιτεί σημείωση ανοιχτή στον επεξεργαστή';
  @override
  String get studyNothingToday => 'Τίποτα για μελέτη σήμερα';
  @override
  String get featureNameKanban => 'Πίνακες Kanban';
  @override
  String get newKanbanHere => 'Νέος πίνακας Kanban εδώ';
  @override
  String get newKanbanTitle => 'Νέος πίνακας Kanban';
  @override
  String get newKanbanDefault => 'Ο πίνακάς μου';
  @override
  String get featureNameWhiteboards => 'Πίνακες';
  @override
  String get featureAboutWhiteboards =>
      'Μια ελεύθερη επιφάνεια με κάρτες και βέλη';
  @override
  String get featureNameProjects => 'Έργα';
  @override
  String get featureAboutProjects =>
      'Μυθιστορήματα και άλλες δουλειές, με δικά τους είδη σημειώσεων';
  @override
  String get novelType => 'Μυθιστόρημα';
  @override
  String get novelManuscript => 'Χειρόγραφο';
  @override
  String get novelScenes => 'Σκηνές';
  @override
  String get novelCharacters => 'Χαρακτήρες';
  @override
  String get novelWorld => 'Κόσμος';
  @override
  String get novelScene => 'Σκηνή';
  @override
  String get novelCharacter => 'Χαρακτήρας';
  @override
  String get novelPlace => 'Τόπος';
  @override
  String get novelEvent => 'Γεγονός';
  @override
  String get newProjectTitle => 'Νέο έργο';
  @override
  String get projectMakeFolder => 'Μετατροπή αυτού του φακέλου σε έργο';
  @override
  String get projectFolderTaken => 'Υπάρχει ήδη κάτι με αυτό το όνομα εδώ';
  @override
  String get projectTypeEmpty => 'Κενό';
  @override
  String get projectTypeEmptyAbout => 'Μια σημείωση έργου και τίποτα άλλο';
  @override
  String get projectTypeNovelAbout =>
      'Σκηνές, χαρακτήρες, τόποι, γεγονότα και ένα χειρόγραφο';
  @override
  String get courseType => 'Μάθημα';
  @override
  String get projectTypeCourseAbout => 'Διαλέξεις, εργασίες, θέματα και υλικό';
  @override
  String get researchType => 'Έρευνα';
  @override
  String get projectTypeResearchAbout =>
      'Ερωτήματα, πηγές, πειράματα και προσχέδια';
  @override
  String get thesisType => 'Διατριβή';
  @override
  String get projectTypeThesisAbout =>
      'Ερωτήματα, πηγές, πειράματα και ένα χειρόγραφο';
  @override
  String get softwareType => 'Λογισμικό';
  @override
  String get projectTypeSoftwareAbout =>
      'Αποφάσεις, εκδόσεις, εργασίες και προβλήματα';
  @override
  String get softwareBody => 'Τι κάνει το πρόγραμμα, και για ποιον.';
  @override
  String get softwareDecision => 'Απόφαση';
  @override
  String get softwareDecisions => 'Αποφάσεις';
  @override
  String get softwareVersions => 'Εκδόσεις';
  @override
  String get softwareWork => 'Εργασία';
  @override
  String get softwareWorks => 'Εργασίες';
  @override
  String get softwareProblem => 'Πρόβλημα';
  @override
  String get softwareProblems => 'Προβλήματα';
  @override
  String get softwareTaken => 'Λήφθηκε στις';
  @override
  String get softwareWhy => 'Γιατί';
  @override
  String get softwareProposed => 'Προτεινόμενη';
  @override
  String get softwareInForce => 'Σε ισχύ';
  @override
  String get softwareSuperseded => 'Ξεπερασμένη';
  @override
  String get softwareReplaces => 'Αντικαθιστά';
  @override
  String get softwareReleaseDay => 'Ημέρα κυκλοφορίας';
  @override
  String get softwarePlanned => 'Προγραμματισμένη';
  @override
  String get softwareReleased => 'Κυκλοφόρησε';
  @override
  String get softwareSeverity => 'Σοβαρότητα';
  @override
  String get softwareSevere => 'Σοβαρό';
  @override
  String get softwareMedium => 'Μέτριο';
  @override
  String get softwareMinor => 'Ελαφρύ';
  @override
  String get softwareOpen => 'Ανοιχτό';
  @override
  String get softwareSolved => 'Λυμένο';
  @override
  String get softwareRejected => 'Εναλλακτικές που απορρίφθηκαν';
  @override
  String get softwareNews => 'Τι νέο υπάρχει';
  @override
  String get softwareRepeat => 'Πώς επαναλαμβάνεται';
  @override
  String get softwareCause => 'Αιτία';
  @override
  String get softwareOpenProblems => 'Ανοιχτά προβλήματα';
  @override
  String get softwareDecided => 'Αποφάσεις σε ισχύ';
  @override
  String get softwareUnexplained => 'Αποφάσεις χωρίς αιτιολογία';
  @override
  String get researchBody => 'Τι θέλετε να μάθετε, και γιατί.';
  @override
  String get researchQuestions => 'Ερωτήματα';
  @override
  String get researchSource => 'Πηγή';
  @override
  String get researchSources => 'Πηγές';
  @override
  String get researchExperiment => 'Πείραμα';
  @override
  String get researchExperiments => 'Πειράματα';
  @override
  String get researchDraft => 'Προσχέδιο';
  @override
  String get researchDrafts => 'Προσχέδια';
  @override
  String get researchOpen => 'Ανοιχτό';
  @override
  String get researchPartly => 'Εν μέρει';
  @override
  String get researchSettled => 'Απαντημένο';
  @override
  String get researchAnswer => 'Απάντηση ως τώρα';
  @override
  String get researchAgainst => 'Αντικρούει';
  @override
  String get researchToRead => 'Για ανάγνωση';
  @override
  String get researchRead => 'Διαβασμένη';
  @override
  String get researchStart => 'Αρχή';
  @override
  String get researchEnd => 'Τέλος';
  @override
  String get researchToPrepare => 'Για προετοιμασία';
  @override
  String get researchConcluded => 'Ολοκληρωμένο';
  @override
  String get researchResult => 'Αποτέλεσμα';
  @override
  String get researchCited => 'Πηγές που παρατίθενται';
  @override
  String get researchToWrite => 'Για συγγραφή';
  @override
  String get researchWriting => 'Γράφεται';
  @override
  String get researchRevising => 'Σε αναθεώρηση';
  @override
  String get researchFinished => 'Έτοιμο';
  @override
  String get researchMethod => 'Μέθοδος';
  @override
  String get researchObservations => 'Παρατηρήσεις';
  @override
  String get researchUnderWay => 'Πειράματα σε εξέλιξη';
  @override
  String get researchOpposing => 'Αντίθετες πηγές';
  @override
  String get researchUnasked => 'Πειράματα χωρίς ερώτημα';
  @override
  String get courseBody => 'Τι αφορά το μάθημα.';
  @override
  String get courseProgress => 'Πρόοδος';
  @override
  String get courseNext => 'Επόμενες εργασίες';
  @override
  String get courseReview => 'Για επανάληψη';
  @override
  String get courseLesson => 'Διάλεξη';
  @override
  String get courseLessons => 'Διαλέξεις';
  @override
  String get courseAssignment => 'Εργασία';
  @override
  String get courseAssignments => 'Εργασίες';
  @override
  String get courseTopic => 'Θέμα';
  @override
  String get courseTopics => 'Θέματα';
  @override
  String get courseMaterial => 'Υλικό';
  @override
  String get courseMaterials => 'Υλικά';
  @override
  String get courseDue => 'Προθεσμία';
  @override
  String get courseToAttend => 'Εκκρεμεί';
  @override
  String get courseAttended => 'Ολοκληρώθηκε';
  @override
  String get courseReviewed => 'Επαναλήφθηκε';
  @override
  String get courseDoing => 'Σε εξέλιξη';
  @override
  String get courseHandedIn => 'Παραδόθηκε';
  @override
  String get courseGrade => 'Βαθμός';
  @override
  String get courseUnderstood => 'Κατανοητό';
  @override
  String get courseNo => 'Όχι';
  @override
  String get coursePartly => 'Εν μέρει';
  @override
  String get courseYes => 'Ναι';
  @override
  String get courseNeeds => 'Χρειάζεται πρώτα';
  @override
  String get projectTypeOwnAbout => 'Από τα δικά σας πρότυπα';
  @override
  String get projectWillCreate => 'Θα δημιουργηθούν';
  @override
  String projectWordsOf(int words, int goal) => '$words από $goal λέξεις';
  @override
  String get projectsEmpty => 'Δεν υπάρχουν έργα ακόμα';
  @override
  String get projectsEmptyHint =>
      'Ένα έργο κρατά μαζί τις σημειώσεις μιας δουλειάς: ένα μυθιστόρημα με '
      'τις σκηνές, τους χαρακτήρες και τους τόπους του';
  @override
  String get projectsFolderTitle => 'Φάκελος έργων';
  @override
  String get projectsFolderSubtitle => 'Τα νέα έργα';
  @override
  String sheetNoTemplate(String kind) =>
      'Ο τύπος του έργου δεν έχει πρότυπο για «$kind»';
  @override
  String get sheetBrokenTemplate =>
      'Τα πεδία αυτού του είδους σημείωσης δεν διαβάζονται από το πρότυπό της';
  @override
  String get sheetOpenTemplate => 'Άνοιγμα προτύπου';
  @override
  String get manuscriptColumns => 'Στήλες';
  @override
  String get manuscriptList => 'Λίστα';
  @override
  String get manuscriptOrder => 'Ταξινόμηση κατά';
  @override
  String get manuscriptGroup => 'Ομαδοποίηση κατά';
  @override
  String get manuscriptNoGroup => 'Χωρίς ομάδες';
  @override
  String get manuscriptChapter => 'Κεφάλαιο';
  @override
  String get manuscriptWords => 'Λέξεις';
  @override
  String get manuscriptAddChapter => 'Προσθήκη κεφαλαίου';
  @override
  String get manuscriptChapterHint => 'Τίτλος κεφαλαίου';
  @override
  String get manuscriptDeleteChapter => 'Διαγραφή κεφαλαίου';
  @override
  String get manuscriptTakeOut => 'Αφαίρεση από το βιβλίο';
  @override
  String get manuscriptNotPlaced => 'Χωρίς θέση';
  @override
  String get manuscriptNotPlacedAbout =>
      'Σημειώσεις του έργου που δεν αναφέρει κανένα κεφάλαιο';
  @override
  String get showManuscriptTooltip => 'Εμφάνιση χειρογράφου';
  @override
  String get whiteboardFromProject => 'Από το έργο';
  @override
  String get whiteboardOnlyAbsent => 'Μόνο ό,τι δεν είναι εδώ';
  @override
  String get whiteboardTurnInto => 'Μετατροπή σε';
  @override
  String get whiteboardPlainNote => 'Απλή σημείωση';
  @override
  String get whiteboardLayOutScenes => 'Διάταξη ανά κεφάλαιο';
  @override
  String get overviewLast => 'Συνέχεια από εδώ';
  @override
  String get overviewChecks => 'Προς τακτοποίηση';
  @override
  String get overviewCustomise => 'Προσαρμογή';
  @override
  String get overviewAddPanel => 'Προσθήκη πλαισίου';
  @override
  String get overviewFromNotes => 'Από τις σημειώσεις του έργου';
  @override
  String get overviewFromScratch => 'Από την αρχή';
  @override
  String get overviewOwnView => 'Δική σας προβολή';
  @override
  String get overviewOwnText => 'Ένα κείμενο';
  @override
  String get overviewPresent => 'Υπάρχει ήδη';
  @override
  String get overviewStandard => 'Επιστροφή στην τυπική';
  @override
  String get overviewHalf => 'Μισό πλάτος';
  @override
  String get overviewFull => 'Όλο το πλάτος';
  @override
  String get viewEdit => 'Επεξεργασία προβολής';
  @override
  String get viewInsert => 'Προβολή των σημειώσεων';
  @override
  String get viewHow => 'Πώς να εμφανίζονται';
  @override
  String get viewParts => 'Έτοιμα μέρη';
  @override
  String get viewCounts => 'Μετρήσεις';
  @override
  String get viewHintTable =>
      'Μια γραμμή για κάθε σημείωση, μια στήλη για κάθε ιδιότητα';
  @override
  String get viewHintCards =>
      'Μια κάρτα για κάθε σημείωση, με την εικόνα της αν έχει';
  @override
  String get viewHintColumns =>
      'Ένας πίνακας: μια κάρτα που μετακινείται σε άλλη στήλη αλλάζει τη '
      'σημείωσή της';
  @override
  String get viewHintCounts => 'Πόσες σημειώσεις έχουν κάθε τιμή';
  @override
  String get viewHintProgress =>
      'Οι λέξεις που γράφτηκαν, σε σχέση με τον στόχο';
  @override
  String get viewHintProjects => 'Τα έργα που αποτελούν μέρος του';
  @override
  String get viewHintChapters => 'Τα κεφάλαια, με τις λέξεις τους';
  @override
  String get viewHintTimeline => 'Τι συμβαίνει, με τη σειρά που συμβαίνει';
  @override
  String get viewHintChecks => 'Τι μένει να τακτοποιηθεί';
  @override
  String get viewWhich => 'Ποιες σημειώσεις';
  @override
  String get viewWhichHint =>
      'Ένα είδος ή περισσότερα· με κανένα, σημειώσεις κάθε είδους';
  @override
  String get viewAddCondition => 'Προσθήκη συνθήκης';
  @override
  String get viewIs => 'είναι';
  @override
  String get viewIsNot => 'δεν είναι';
  @override
  String get viewHas => 'υπάρχει';
  @override
  String get viewLacks => 'λείπει';
  @override
  String get viewRest => 'Άλλες λέξεις για αναζήτηση';
  @override
  String get viewRestHint =>
      'Όπως στο πλαίσιο αναζήτησης: #tag, modified:2026-11, rating:>=4';
  @override
  String get viewWhere => 'Πού να γίνει η αναζήτηση';
  @override
  String get viewHere => 'Αυτό το έργο';
  @override
  String get viewEverywhere => 'Όλη η βιβλιοθήκη';
  @override
  String get viewSees => 'Τι να εμφανίζεται από κάθε σημείωση';
  @override
  String get viewSeesHint => 'Με αυτή τη σειρά· σύρετε για μετακίνηση';
  @override
  String get viewOrder => 'Ομαδοποίηση και σειρά';
  @override
  String get viewNoGroup => 'Χωρίς ομάδες';
  @override
  String get viewNoSort => 'Όπως τις βρίσκει η αναζήτηση';
  @override
  String get viewMost => 'Το πολύ';
  @override
  String get viewGroupHint =>
      'Ένας τίτλος, μια στήλη ή μια μέτρηση για κάθε τιμή';
  @override
  String get viewShowText => 'Εμφάνιση του κειμένου στη σημείωση';
  @override
  String get viewFix => 'Διόρθωση με τον επεξεργαστή';
  @override
  String get formatPanelNoView =>
      'Εκτός βιβλιοθήκης δεν υπάρχουν σημειώσεις για εμφάνιση';
  @override
  String get viewNoProject => 'Αυτή η σημείωση δεν ανήκει σε κανένα έργο.';
  @override
  String get projectTypesTitle => 'Τύποι έργων';
  @override
  String get projectTypesAbout =>
      'Οι σημειώσεις που έχουν ήδη γραφτεί δεν ξαναγράφονται: μια ιδιότητα που '
      'αφαιρείται εδώ μένει σε αυτές.';
  @override
  String get projectOverview => 'Επισκόπηση';
  @override
  String get typeOverviewAbout =>
      'Κάθε νέο έργο αυτού του τύπου ξεκινά με αυτά τα πλαίσια. Τα υπάρχοντα '
      'έργα μένουν όπως είναι.';
  @override
  String get typeOverviewNotesOf => 'Με τις σημειώσεις του';
  @override
  String get kindNewAbout =>
      'Ένα είδος σημείωσης έχει δικές του ιδιότητες, όπως μια σκηνή έχει '
      'κατάσταση. Τις προσθέτετε μετά.';
  @override
  String get kindOne => 'Μία λέγεται';
  @override
  String get kindOneHint => 'Το όνομα του κουμπιού που δημιουργεί μία.';
  @override
  String get kindMany => 'Πολλές λέγονται';
  @override
  String get kindManyHint => 'Το όνομα του φακέλου και του πλαισίου τους.';
  @override
  String get kindInOverview => 'Εμφάνιση στην επισκόπηση';
  @override
  String get kindInOverviewHint => 'Ένα πλαίσιο στα νέα έργα αυτού του τύπου.';
  @override
  String get kindInProjects => 'Και στα έργα που έχετε ήδη';
  @override
  String get kindInProjectsHint =>
      'Το πλαίσιο μπαίνει στο τέλος της επισκόπησής τους.';
  @override
  String get fieldNameHint => 'Αυτό που διαβάζετε στην καρτέλα της σημείωσης.';
  @override
  String get fieldTextHint => 'Λίγες λέξεις, όπως τις γράφετε.';
  @override
  String get fieldNumberHint => 'Ένας αριθμός, για σύγκριση και ταξινόμηση.';
  @override
  String get fieldDateHint => 'Μια ημέρα του ημερολογίου.';
  @override
  String get fieldStoryDateHint =>
      'Μια ημέρα της ιστορίας, στο δικό της ημερολόγιο.';
  @override
  String get fieldBooleanHint => 'Ναι ή όχι, με ένα πλαίσιο επιλογής.';
  @override
  String get fieldPictureHint =>
      'Μια εικόνα της βιβλιοθήκης, που φαίνεται στην καρτέλα.';
  @override
  String get fieldFileHint =>
      'Ένα αρχείο της βιβλιοθήκης, που ανοίγει από την καρτέλα.';
  @override
  String get fieldChoiceHint =>
      'Για κατάσταση, ρόλο, προτεραιότητα: τιμές πάντα ίδιες, για μέτρημα και '
      'στήλες.';
  @override
  String get fieldLinkHint => 'Μια άλλη σημείωση, με ένα πάτημα.';
  @override
  String get fieldLinksHint => 'Πολλές σημειώσεις, καθεμία με ένα πάτημα.';
  @override
  String get fieldChoicesHint =>
      'Οι στήλες και οι μετρήσεις ακολουθούν αυτή τη σειρά.';
  @override
  String get fieldChoiceAdd => 'Προσθήκη τιμής';
  @override
  String get fieldListHint => 'Δίπλα στον τίτλο, στη λίστα των σημειώσεων.';
  @override
  String get fieldTimelineHint =>
      'Στην κάρτα της ημέρας της: χρειάζεται ημερομηνία.';
  @override
  String get fieldWhiteboardHint =>
      'Κάτω από τον τίτλο, όταν η σημείωση είναι σε πίνακα.';
  @override
  String get fieldSheetHint => 'Στην καρτέλα της σημείωσης φαίνεται πάντα.';
  @override
  String get fieldExample => 'Πώς φαίνεται στη σημείωση';
  @override
  String get fieldWritten => 'Πώς γράφεται στη σημείωση';
  @override
  String get typeIntro => 'Τι είναι ένας τύπος έργου;';
  @override
  String get typeIntroOverview =>
      'Τα πλαίσια με τα οποία ανοίγει ένα νέο έργο.';
  @override
  String get typeIntroKinds => 'Είδη σημειώσεων';
  @override
  String get typeIntroKindsHint => 'Σκηνές, χαρακτήρες, τόποι: όσα χρειάζεστε.';
  @override
  String get typeIntroFieldsHint =>
      'Τι σημειώνετε για το καθένα και πού φαίνεται.';
  @override
  String get guideOpen => 'Άνοιγμα του οδηγού';
  @override
  String get projectKindAdd => 'Προσθήκη είδους σημείωσης';
  @override
  String get projectTypeNews => 'Νέα στον τύπο της εφαρμογής';
  @override
  String get projectTypeNewsAbout =>
      'Αυτός ο τύπος είναι αντίγραφο. Προστίθεται ό,τι είναι επιλεγμένο και '
      'τίποτε άλλο δεν αλλάζει.';
  @override
  String get fieldStoryDate => 'ημερομηνία της ιστορίας';
  @override
  String get fieldPicture => 'εικόνα';
  @override
  String get fieldFile => 'αρχείο';
  @override
  String get fileFromDevice => 'Από αυτή τη συσκευή…';
  @override
  String get fieldChoice => 'επιλογή';
  @override
  String get fieldLink => 'σύνδεσμος σε σημείωση';
  @override
  String get fieldLinks => 'σύνδεσμοι σε σημειώσεις';
  @override
  String get fieldChoices => 'Τιμές, μία ανά γραμμή';
  @override
  String get fieldLinkAny => 'Οποιαδήποτε σημείωση';
  @override
  String get fieldShownIn => 'Εμφανίζεται και σε';
  @override
  String get fieldRenameNotes => 'Μετονομασία και στις σημειώσεις;';
  @override
  String get projectPartOf => 'Μέρος του';
  @override
  String get overviewMisplaced =>
      'Μέρος του εαυτού του ή έργου που δεν υπάρχει';
  @override
  String get overviewLoose => 'Σημειώσεις εκτός κεφαλαίων';
  @override
  String get overviewAlone => 'Χαρακτήρες χωρίς σκηνή';
  @override
  String get manuscriptSceneTitles => 'Τίτλοι σημειώσεων';
  @override
  String get manuscriptGone => 'Σημειώσεις που δεν υπάρχουν πια';
  @override
  String get storyRealCalendar => 'Πραγματικό ημερολόγιο';
  @override
  String get storyNewCalendar => 'Νέο ημερολόγιο';
  @override
  String get storyMainCalendar => 'Κύριο ημερολόγιο';
  @override
  String get storyMakeMain => 'Ορισμός ως κύριου ημερολογίου';
  @override
  String get storyOtherCalendar =>
      'Ένας τρόπος ανάγνωσης και εισαγωγής μιας ημερομηνίας: οι σημειώσεις '
      'κρατούν αυτήν του κύριου ημερολογίου.';
  @override
  String get storyMonths => 'Μήνες';
  @override
  String get storyAddMonth => 'Προσθήκη μήνα';
  @override
  String get storyMonthBroken => 'Λείπει ο αριθμός ημερών';
  @override
  String get storyDays => 'Ημέρες';
  @override
  String get storyLeapDays => 'Δίσεκτες ημέρες';
  @override
  String get storyLeapEvery => 'Κάθε πόσα χρόνια';
  @override
  String get storyWeek => 'Ημέρες της εβδομάδας';
  @override
  String get storyEra => 'Μετά το έτος';
  @override
  String get storyEraBefore => 'Πριν από το πρώτο έτος';
  @override
  String get storyFirstDay => 'Η πρώτη του ημέρα πέφτει στις';
  @override
  String get storySharedDay => 'Ορισμός κοινής ημέρας';
  @override
  String get storySameDays => 'Οι ίδιες ημέρες και στα δύο';
  @override
  String get storyTime => 'Ώρα';
  @override
  String get storyOutside => 'Ημερομηνίες που δεν έχει το ημερολόγιο';
  @override
  String get storyDatesMoved => 'Αυτές οι ημερομηνίες θα σήμαιναν άλλη ημέρα';
  @override
  String get storyDatesLeave => 'Να μείνουν οι ημερομηνίες';
  @override
  String get storyDatesMove => 'Μετακίνηση ημερομηνιών';
  @override
  String get timelineTitle => 'Χρονολόγιο';
  @override
  String get timelineChronology => 'Χρονολογική σειρά';
  @override
  String get timelinePlot => 'Πλοκή';
  @override
  String get timelineCompact => 'Συμπαγές';
  @override
  String get timelineToScale => 'Σε κλίμακα';
  @override
  String get timelineOutOfOrder => 'Ειπωμένη εκτός σειράς';
  @override
  String get timelineNoDate => 'Χωρίς ημερομηνία';
  @override
  String get timelineAbout =>
      'Δώστε ημερομηνία σε μια σημείωση και θα είναι εδώ, με τη σειρά που '
      'συμβαίνουν τα πράγματα.';
  @override
  String get timelineChanged => 'Δεν έγινε: η σημείωση άλλαξε. Δοκιμάστε ξανά.';
  @override
  String get timelineBoth => 'Χρονολογία και πλοκή';
  @override
  String get timelinePresent => 'Παρών';
  @override
  String get timelineTwice => 'Σε δύο σκηνές ταυτόχρονα';
  @override
  String get timelineSetTime => 'Ορισμός ώρας';
  @override
  String get timelineRows => 'Γραμμές…';
  @override
  String get timelineAllRows => 'Όλες';
  @override
  String get novelUntil => 'Έως';
  @override
  String get novelWhen => 'Πότε';
  @override
  String get novelPov => 'Οπτική γωνία';
  @override
  String get novelStatus => 'Κατάσταση';
  @override
  String get novelPortrait => 'Πορτρέτο';
  @override
  String get novelRole => 'Ρόλος';
  @override
  String get novelAge => 'Ηλικία';
  @override
  String get novelBorn => 'Γέννηση';
  @override
  String get novelHome => 'Ζει σε';
  @override
  String get novelWants => 'Θέλει';
  @override
  String get novelFears => 'Φοβάται';
  @override
  String get novelTies => 'Δεσμοί';
  @override
  String get novelPicture => 'Εικόνα';
  @override
  String get novelIdea => 'Ιδέα';
  @override
  String get novelDraft => 'Προσχέδιο';
  @override
  String get novelRevision => 'Αναθεώρηση';
  @override
  String get novelDone => 'Έτοιμη';
  @override
  String get novelProtagonist => 'Πρωταγωνιστής';
  @override
  String get novelAlly => 'Σύμμαχος';
  @override
  String get novelAntagonist => 'Ανταγωνιστής';
  @override
  String get novelSpeaks => 'Πώς μιλά';
  @override
  String get novelChanges => 'Τι αλλάζει';
  @override
  String templateProblemFieldEmpty(String name) =>
      '«$name» χρειάζεται από κάτω τις ρυθμίσεις του, για παράδειγμα label: '
      'Όνομα';
  @override
  String templateProblemFieldKind(String name, String kinds) =>
      'άγνωστο είδος πεδίου «$name»· τα είδη είναι: $kinds';
  @override
  String templateProblemFieldSetting(String name, String settings) =>
      'άγνωστη ρύθμιση «$name»· ένα πεδίο έχει: $settings';
  @override
  String get templateProblemFieldChoice =>
      'choice: χρειάζεται μια λίστα, για παράδειγμα [a, b]';
  @override
  String get newWhiteboardHere => 'Νέος πίνακας εδώ';
  @override
  String get newWhiteboardTitle => 'Νέος πίνακας';
  @override
  String get newWhiteboardDefault => 'Ο πίνακας μου';
  @override
  String get whiteboardChangedSize => 'Άλλαξε το μέγεθος';
  @override
  String get whiteboardChangedText => 'Άλλαξε το κείμενο';
  @override
  String get whiteboardChangedColor => 'Άλλαξε το χρώμα';
  @override
  String get whiteboardChangedName => 'Μετονομάστηκε';
  @override
  String get whiteboardChangedFile => 'Άλλο αρχείο';
  @override
  String get whiteboardChangedPart => 'Άλλο μέρος του αρχείου';
  @override
  String get whiteboardChangedAddress => 'Άλλη διεύθυνση';
  @override
  String get whiteboardChangedBackground => 'Άλλαξε το φόντο';
  @override
  String get whiteboardChangedKind => 'Άλλο είδος κάρτας';
  @override
  String get whiteboardChangedOther => 'Άλλαξαν άλλα στοιχεία';
  @override
  String get whiteboardChangedLabel => 'Άλλαξε η ετικέτα';
  @override
  String get whiteboardChangedCards => 'Ανάμεσα σε άλλες κάρτες';
  @override
  String get whiteboardChangedEnds => 'Άλλαξαν οι πλευρές ή τα άκρα';
  @override
  String get whiteboardEmpty => 'Αυτός ο πίνακας είναι άδειος.';
  @override
  String get whiteboardUnreadable =>
      'Αυτός ο πίνακας δεν μπόρεσε να διαβαστεί.';
  @override
  String whiteboardKeptTwice(String name) =>
      '«$name»: ένα κείμενο άλλαξε σε δύο σημεία. Διατηρούνται και τα δύο, το '
      'ένα δίπλα στο άλλο.';
  @override
  String get whiteboardChangedOnDisk =>
      'Άλλο πρόγραμμα άλλαξε αυτόν τον πίνακα. Εκείνη η έκδοση διατηρείται στο '
      'ιστορικό.';
  @override
  String get whiteboardSaveFailed =>
      'Δεν ήταν δυνατή η αποθήκευση του πίνακα. Το Niman θα προσπαθήσει ξανά.';
  @override
  String get whiteboardGone =>
      'Αυτός ο πίνακας δεν υπάρχει πια στον δίσκο. Το περιεχόμενό του '
      'διατηρείται εδώ.';
  @override
  String get whiteboardSaveAgain => 'Αποθήκευση ξανά';
  @override
  String get whiteboardAddText => 'Προσθήκη κάρτας κειμένου';
  @override
  String get whiteboardFit => 'Προσαρμογή στην οθόνη';
  @override
  String get whiteboardCards => 'Κάρτες';
  @override
  String get whiteboardArrows => 'Βέλη';
  @override
  String get whiteboardTurnUndoNotice =>
      'Η κάρτα είναι ξανά κείμενο· η σημείωση μένει στη βιβλιοθήκη.';
  @override
  String get whiteboardIdTwice =>
      'Δεν άλλαξε: άλλη κάρτα ή άλλο βέλος στο αρχείο έχει το ίδιο id.';
  @override
  String get whiteboardOutsideGroups => 'Εκτός ομάδων';
  @override
  String get whiteboardNoteMissing => 'Η σημείωση δεν βρέθηκε';
  @override
  String get whiteboardLookFor => 'Αναζήτησέ την';
  @override
  String whiteboardInGroup(String group) => 'Στην ομάδα: $group';
  @override
  String whiteboardArrowTo(String names) => 'Βέλος προς: $names';
  @override
  String whiteboardArrowFrom(String names) => 'Βέλος από: $names';
  @override
  String whiteboardArrowBoth(String names) =>
      'Βέλος και προς τις δύο κατευθύνσεις: $names';
  @override
  String whiteboardArrowLine(String names) => 'Γραμμή προς: $names';
  @override
  String get whiteboardConnectCard => 'Σύνδεση με άλλη κάρτα';
  @override
  String get whiteboardMoveToGroup => 'Μετακίνηση σε άλλη ομάδα';
  @override
  String get whiteboardAddToGroup => 'Προσθήκη κάρτας εδώ';
  @override
  String get whiteboardAddHere => 'Προσθήκη στο κέντρο της οθόνης';
  @override
  String get whiteboardAddLibraryNote => 'Σημείωση ή αρχείο της βιβλιοθήκης';
  @override
  String get whiteboardAddSystemFile => 'Εικόνα ή αρχείο';
  @override
  String get whiteboardAddFromLibrary => 'Προσθήκη σημείωσης ή αρχείου';
  @override
  String get whiteboardFindFile => 'Αναζήτηση σημειώσεων και αρχείων';
  @override
  String get whiteboardAlreadyHere => 'Υπάρχει ήδη σε αυτόν τον πίνακα';
  @override
  String get whiteboardEditText => 'Επεξεργασία του κειμένου';
  @override
  String get whiteboardFileMissing => 'Το αρχείο δεν βρέθηκε';
  @override
  String get whiteboardKindText => 'Κείμενο';
  @override
  String get whiteboardKindNote => 'Σημείωση';
  @override
  String get whiteboardKindPicture => 'Εικόνα';
  @override
  String get whiteboardKindBook => 'Βιβλίο';
  @override
  String get whiteboardKindPdf => 'PDF';
  @override
  String get whiteboardKindComic => 'Κόμικ';
  @override
  String get whiteboardKindAudio => 'Ήχος';
  @override
  String get whiteboardKindVideo => 'Βίντεο';
  @override
  String get whiteboardKindWhiteboard => 'Πίνακας';
  @override
  String get whiteboardKindFile => 'Αρχείο';
  @override
  String get whiteboardKindPage => 'Ιστοσελίδα';
  @override
  String get whiteboardKindGroup => 'Ομάδα';
  @override
  String get whiteboardKindOther => 'Κάρτα';
  @override
  String get whiteboardEmptyText => 'Κενό κείμενο';
  @override
  String get whiteboardUnnamedGroup => 'Ομάδα χωρίς όνομα';
  @override
  String get whiteboardOpenAddressTitle => 'Άνοιγμα με άλλη εφαρμογή;';
  @override
  String get whiteboardOpenAddressBody =>
      'Αυτή η διεύθυνση δεν είναι ιστοσελίδα. Θα την ανοίξει άλλη εφαρμογή:';
  @override
  String get whiteboardConnectPrompt => 'Πάτησε την κάρτα στην οποία οδηγεί';
  @override
  String get whiteboardAddCard => 'Προσθήκη';
  @override
  String get whiteboardGroupName => 'Όνομα της ομάδας';
  @override
  String get whiteboardArrowLabel => 'Ετικέτα του βέλους';
  @override
  String whiteboardArrowFromTo(String from, String to) =>
      'Βέλος: «$from» → «$to»';
  @override
  String get whiteboardArrowHeadStart => 'Αιχμή στην αρχή';
  @override
  String get whiteboardArrowHeadEnd => 'Αιχμή στο τέλος';
  @override
  String get whiteboardConnect => 'Σύνδεση';
  @override
  String whiteboardConnectFrom(String name) => 'Από: «$name»';
  @override
  String get whiteboardBringToFront => 'Μεταφορά μπροστά';
  @override
  String get whiteboardSendToBack => 'Μεταφορά πίσω';
  @override
  String get whiteboardTurnIntoNote => 'Μετατροπή σε σημείωση';
  @override
  String get whiteboardCopyCards => 'Αντιγραφή των καρτών';
  @override
  String get whiteboardPaste => 'Επικόλληση';
  @override
  String get whiteboardColorCyan => 'Κυανό';
  @override
  String get whiteboardChooseText => 'Επιλογή κειμένου';
  @override
  String whiteboardTextsTwice(int count) =>
      'Κείμενα που κρατήθηκαν δύο φορές: $count';
  @override
  String whiteboardChosen(int count) => 'Επιλεγμένες: $count';
  @override
  String get whiteboardFirstText => 'Πρώτο κείμενο';
  @override
  String get whiteboardSecondText => 'Δεύτερο κείμενο';
  @override
  String get whiteboardMergedAlready => 'Ήδη συγχωνευμένα';
  @override
  String get whiteboardFromElsewhere => 'Από αλλού';
  @override
  String get whiteboardExportPdf => 'Εξαγωγή σε PDF';
  @override
  String get whiteboardZoomTo100 => 'Ζουμ στο 100%';
  @override
  String get whiteboardNameNewNote => 'Όνομα της σημείωσης';
  @override
  String get whiteboardWebAddress => 'Διεύθυνση της σελίδας';
  @override
  String get whiteboardSelectionLabel => 'Τι είναι επιλεγμένο';
  @override
  String get kanbanColumnTodo => 'Προς εκτέλεση';
  @override
  String get kanbanColumnDoing => 'Σε εξέλιξη';
  @override
  String get kanbanColumnDone => 'Ολοκληρώθηκε';
  @override
  String get showKanbanTooltip => 'Εμφάνιση πίνακα';
  @override
  String get kanbanAddCard => 'Προσθήκη κάρτας';
  @override
  String get kanbanAddColumn => 'Προσθήκη στήλης';
  @override
  String get kanbanCardHint => 'Τίτλος κάρτας';
  @override
  String get kanbanColumnHint => 'Όνομα στήλης';
  @override
  String get kanbanCardActions => 'Ενέργειες κάρτας';
  @override
  String get kanbanColumnActions => 'Ενέργειες στήλης';
  @override
  String get kanbanDeleteColumn => 'Διαγραφή στήλης';
  @override
  String get kanbanMoveLeft => 'Μετακίνηση αριστερά';
  @override
  String get kanbanMoveRight => 'Μετακίνηση δεξιά';
  @override
  String get kanbanMoveUp => 'Μετακίνηση πάνω';
  @override
  String get kanbanMoveDown => 'Μετακίνηση κάτω';
  @override
  String kanbanCardLabel(int position, int total, String column) =>
      'Κάρτα $position από $total, στήλη $column';
  @override
  String kanbanMovedTo(String column, int position, int total) =>
      'Μετακινήθηκε στη στήλη $column, θέση $position από $total';
  @override
  String get kanbanMoveTo => 'Μετακίνηση σε…';
  @override
  String get kanbanLongPressHint =>
      'Πατήστε παρατεταμένα μια κάρτα για να τη μετακινήσετε';
  @override
  String get kanbanEmptyColumn => 'Δεν υπάρχουν κάρτες σε αυτή τη στήλη';
  @override
  String get kanbanEditCard => 'Επεξεργασία κάρτας';
  @override
  String get kanbanSetLimit => 'Ορισμός ορίου καρτών…';
  @override
  String get kanbanClearLimit => 'Αφαίρεση ορίου';
  @override
  String get kanbanLimitHint => 'Μέγιστος αριθμός καρτών στη στήλη';
  @override
  String get kanbanCollapseColumn => 'Σύμπτυξη στήλης';
  @override
  String get kanbanExpandColumn => 'Ανάπτυξη στήλης';
  @override
  String get kanbanUnsorted => 'Χωρίς στήλη';
  @override
  String get kanbanQueryNoColumns =>
      'Προσθέστε μια λίστα columns: στο frontmatter για να ορίσετε τις '
      'στήλες του πίνακα.';
  @override
  String kanbanQueryEmpty(String tag) =>
      'Καμία σημείωση δεν έχει ακόμη την ετικέτα #$tag';
  @override
  String taskLinkOpenTooltip(String path) => 'Άνοιγμα $path';
  @override
  String get tasksForNoteTitle => 'Καθήκοντα για αυτή τη σημείωση';
  @override
  String get tasksForNoteEmpty =>
      'Κανένα καθήκον δεν παραπέμπει σε αυτή τη σημείωση';
  @override
  String get tasksForNoteNew => 'Νέο καθήκον';
  @override
  String get tasksForNoteNewHere => 'Νέο καθήκον για αυτή τη σημείωση';
  @override
  String get moveToTasks => 'Μετακίνηση σε καθήκοντα';
  @override
  String get moveToTasksConfirm => 'Μετακίνηση';
  @override
  String get movedToTasksOne => 'Μετακινήθηκε σε καθήκοντα';
  @override
  String movedToTasks(int n) => 'Μετακινήθηκαν $n σε καθήκοντα';
  @override
  String get moveToTasksHasSubItems =>
      'Έχει υποστοιχεία — μετακινήστε τα πρώτα';
  @override
  String get moveToTasksNeedsItem =>
      'Τοποθετήστε τον δρομέα σε στοιχείο με πλαίσιο ελέγχου';
  @override
  String get moveToTasksSubtitle =>
      'Μετατρέπει τα στοιχεία με πλαίσιο ελέγχου '
      'σε καθήκοντα και τα αφαιρεί από τη σημείωση';
  @override
  String get todoBlockTitle => 'Εργασίες';
  @override
  String get todoBlockLinkedHere => 'συνδεδεμένες εδώ';
  @override
  String todoBlockLinkedTo(String note) => 'συνδεδεμένες με $note';
  @override
  String todoBlockProject(String name) => 'έργο $name';
  @override
  String todoBlockContext(String name) => 'συμφραζόμενο $name';
  @override
  String todoBlockTag(String name) => 'ετικέτα $name';
  @override
  String viewNot(String what) => 'όχι $what';
  @override
  String viewWith(String what) => 'με «$what»';
  @override
  String viewWithout(String what) => 'χωρίς «$what»';
  @override
  String get todoBlockDueOverdue => 'εκπρόθεσμες';
  @override
  String get todoBlockDueToday => 'προθεσμία σήμερα';
  @override
  String todoBlockDueWithin(int days) => 'προθεσμία εντός $days ημερών';
  @override
  String todoBlockDueOn(String date) => 'προθεσμία $date';
  @override
  String todoBlockDueBetween(String from, String to) =>
      'προθεσμία από $from έως $to';
  @override
  String todoBlockPriority(String range) => 'προτεραιότητα $range';
  @override
  String get todoBlockDoneOnly => 'ολοκληρωμένες';
  @override
  String get todoBlockOpenAndDone => 'ανοιχτές και ολοκληρωμένες';
  @override
  String get todoBlockSortPriority => 'κατά προτεραιότητα';
  @override
  String get todoBlockSortFile => 'με τη σειρά του αρχείου';
  @override
  String todoBlockUnknownKey(String key) => 'Άγνωστο κλειδί $key';
  @override
  String todoBlockUnknownKeySuggest(String key, String suggestion) =>
      'Άγνωστο κλειδί $key — εννοούσατε $suggestion;';
  @override
  String todoBlockBadValue(String key, String value, String expected) =>
      'Δεν διαβάζεται το “$value” για το $key. Αναμένεται: $expected';
  @override
  String todoBlockMissingValue(String key) => 'Το $key χρειάζεται τιμή';
  @override
  String get todoBlockNoColon => 'Αναμένεται “κλειδί: τιμή”';
  @override
  String todoBlockRepeatedKey(String key) => 'Το $key δίνεται δύο φορές';
  @override
  String todoBlockLine(int n) => 'Γραμμή $n του μπλοκ';
  @override
  String todoBlockNoNote(String name) =>
      'Καμία σημείωση δεν ταιριάζει με $name';
  @override
  String todoBlockSeveralNotes(String name) =>
      'Πολλές σημειώσεις ταιριάζουν με $name';

  // Recurring tasks (#1189): a rule in words, and the Repeat row.
  @override
  String recurDays(int n) => n == 1 ? 'κάθε μέρα' : 'κάθε $n ημέρες';
  @override
  String recurWeeks(int n) => n == 1 ? 'κάθε εβδομάδα' : 'κάθε $n εβδομάδες';
  @override
  String recurMonths(int n) => n == 1 ? 'κάθε μήνα' : 'κάθε $n μήνες';
  @override
  String recurYears(int n) => n == 1 ? 'κάθε χρόνο' : 'κάθε $n χρόνια';
  @override
  String recurBusinessDays(int n) =>
      n == 1 ? 'κάθε εργάσιμη' : 'κάθε $n εργάσιμες';
  @override
  String recurOnWeekdays(String rule, String days) => '$rule: $days';
  @override
  String recurNthWeekday(String rule, int nth, int weekday) {
    final i = nth == -1 ? 4 : nth - 1;
    final ord = (const <int>{1, 2, 3, 4, 5, 7}.contains(weekday)
        ? const ['1η', '2η', '3η', '4η', 'τελευταία']
        : const ['1ο', '2ο', '3ο', '4ο', 'τελευταίο'])[i];
    return '$rule, $ord ${weekdayNames[weekday - 1]}';
  }

  @override
  String recurFromDue(String rule) => '$rule, από την προθεσμία';
  @override
  String get todoRepeat => 'Επανάληψη';
  @override
  String get todoRepeatNever => 'Ποτέ';
  @override
  String get todoRepeatCustom => 'Προσαρμογή…';
  @override
  String get recurEvery => 'Κάθε';
  @override
  String get recurUnitDays => 'Ημέρες';
  @override
  String get recurUnitWeeks => 'Εβδομάδες';
  @override
  String get recurUnitMonths => 'Μήνες';
  @override
  String get recurUnitYears => 'Χρόνια';
  @override
  String get recurFromDueDate => 'Από την προθεσμία';
  @override
  String get recurFromCompletion => 'Από την ολοκλήρωση';

  @override
  String get settingsSectionDictionaries => 'Λεξικά';

  @override
  String get dictionariesIntro =>
      'Οι σημασίες αναζητούνται σε λεξικά που φυλάσσονται σε αυτή τη '
      'συσκευή, ένα ανά γλώσσα. Μια αναζήτηση δεν γίνεται ποτέ μέσω δικτύου.';

  @override
  String get dictionariesInstalled => 'Εγκατεστημένα';

  @override
  String get dictionariesDownload => 'Λήψη λεξικού';

  @override
  String get dictionariesSearchHint => 'Αναζήτηση γλώσσας';

  @override
  String get dictionariesNoneInstalled =>
      'Δεν έχει εγκατασταθεί ακόμη κανένα λεξικό.';

  @override
  String get dictionariesUnavailable =>
      'Δεν υπάρχουν ακόμη λεξικά διαθέσιμα για λήψη.';

  @override
  String get dictionariesNoMatch =>
      'Καμία γλώσσα δεν ταιριάζει με την αναζήτηση.';

  @override
  String get dictionariesAllInstalled =>
      'Όλα τα διαθέσιμα λεξικά είναι εγκατεστημένα.';

  @override
  String dictionaryDefinitions(String language) => 'Ορισμοί: $language';

  @override
  String dictionaryServes(String languages) => 'Για: $languages';

  @override
  String dictionaryDeleteTitle(String language) =>
      'Διαγραφή του λεξικού $language;';

  @override
  String dictionaryDeleteBody(String size) =>
      'Ελευθερώνει $size. Μπορείτε να το κατεβάσετε ξανά.';

  @override
  String get dictionaryUnpacking => 'Αποσυμπίεση…';

  @override
  String dictionaryIndexing(int percent) => 'Δημιουργία ευρετηρίου… $percent%';

  @override
  String dictionaryUnusable(String reason) =>
      'Δεν μπορεί να χρησιμοποιηθεί: $reason';

  @override
  String dictionaryRemoveFailed(String language, String reason) =>
      'Δεν ήταν δυνατή η διαγραφή του λεξικού $language: $reason';

  @override
  String get dictionaryPdfLanguageTitle => 'Γλώσσα ενός PDF';

  @override
  String get dictionaryPdfLanguageNote =>
      'Ένα PDF δεν λέει σε ποια γλώσσα είναι: χρησιμοποιείται η πρώτη γλώσσα '
      'ορθογραφίας της βιβλιοθήκης, μέχρι να την αλλάξετε στον πίνακα της '
      'σημασίας. Η επιλογή διατηρείται για το αρχείο αυτό.';

  @override
  String get dictionaryNotice =>
      'Τα λεξικά βρίσκονται στον φάκελο δεδομένων της εφαρμογής, όχι στη '
      'βιβλιοθήκη: δεν συγχρονίζονται και δεν είναι σημειώσεις. Το ευρετήριο '
      'ενός λεξικού ξαναχτίζεται από μόνο του αν διαγραφεί.';

  @override
  String get dictionaryLicense =>
      'Κείμενα από το Wiktionary, CC BY-SA 4.0 και GFDL, που εξήχθησαν με το '
      'wiktextract.';

  @override
  String dictionaryIndexFailed(String reason) =>
      'Δεν ήταν δυνατή η δημιουργία του ευρετηρίου: $reason';

  // Look up (#1383).
  @override
  String get lookUpAction => 'Σημασία';

  @override
  String get lookUpSelectWord =>
      'Επιλέξτε μια λέξη για να δείτε τη σημασία της';

  @override
  String get lookUpCopy => 'Αντιγραφή του ορισμού';

  @override
  String get lookUpAnnotate => 'Σχολιασμός με τον ορισμό';

  @override
  String get lookUpLanguageTitle => 'Αναζήτηση σε';

  @override
  String get lookUpBack => 'Πίσω στην προηγούμενη αναζήτηση';

  @override
  String lookUpFromForm(String form) => 'Από «$form»';

  @override
  String lookUpFromFormTags(String form, String tags) => 'Από «$form», $tags';

  @override
  String lookUpFormOf(String tags, String lemma) => '$tags του «$lemma»';

  @override
  String lookUpFormOfPlain(String lemma) => 'Τύπος του «$lemma»';

  @override
  String get lookUpForms => 'Τύποι';

  @override
  String lookUpAlsoSpelled(String spelling) => 'Γράφεται και «$spelling»';

  @override
  String get lookUpDefinitionEnglish => 'Ορισμός στα αγγλικά';

  @override
  String get lookUpDidYouMean => 'Εννοούσατε';

  @override
  String get lookUpNearby => 'Κοντινά λήμματα';

  @override
  String lookUpNoDefinition(String language) => '$language · χωρίς ορισμό';

  @override
  String lookUpNotFound(String language) =>
      "Λεξικό: $language — δεν υπάρχει λήμμα γι' αυτό, ούτε τύπος από τον "
      'οποίο να προκύπτει.';

  @override
  String lookUpNoPack(String language) =>
      'Δεν υπάρχει λεξικό σε αυτήν τη συσκευή: $language.';

  @override
  String lookUpDownloadPack(String language, String size) =>
      'Λήψη: $language · $size';

  @override
  String get lookUpOrChangeLanguage => 'ή αλλαγή γλώσσας';

  @override
  String lookUpNoPackOffered(String language) =>
      'Λεξικό: $language — δεν είναι ακόμη διαθέσιμο για λήψη.';

  @override
  String lookUpUnavailable(String language) =>
      'Λεξικό: $language — δεν μπορεί να χρησιμοποιηθεί.';

  @override
  String get lookUpOpenSettings => 'Άνοιγμα των λεξικών στις Ρυθμίσεις';

  @override
  Map<String, String> get lookUpGrammar => const {
    'noun': 'ουσιαστικό',
    'name': 'κύριο όνομα',
    'verb': 'ρήμα',
    'adj': 'επίθετο',
    'adv': 'επίρρημα',
    'pron': 'αντωνυμία',
    'det': 'προσδιοριστικό',
    'prep': 'πρόθεση',
    'postp': 'μεταθετική πρόθεση',
    'conj': 'σύνδεσμος',
    'intj': 'επιφώνημα',
    'num': 'αριθμητικό',
    'article': 'άρθρο',
    'particle': 'μόριο',
    'prefix': 'πρόθημα',
    'suffix': 'επίθημα',
    'phrase': 'φράση',
    'proverb': 'παροιμία',
    'abbrev': 'συντομογραφία',
    'contraction': 'συναίρεση',
    'masculine': 'αρσενικό',
    'feminine': 'θηλυκό',
    'neuter': 'ουδέτερο',
    'common': 'κοινό γένος',
    'singular': 'ενικός',
    'plural': 'πληθυντικός',
    'dual': 'δυϊκός',
    'first-person': 'πρώτο πρόσωπο',
    'second-person': 'δεύτερο πρόσωπο',
    'third-person': 'τρίτο πρόσωπο',
    'present': 'ενεστώτας',
    'past': 'παρελθόν',
    'future': 'μέλλοντας',
    'imperfect': 'παρατατικός',
    'preterite': 'αόριστος',
    'participle': 'μετοχή',
    'infinitive': 'απαρέμφατο',
    'gerund': 'γερούνδιο',
    'indicative': 'οριστική',
    'subjunctive': 'υποτακτική',
    'conditional': 'υποθετική',
    'imperative': 'προστακτική',
    'comparative': 'συγκριτικός',
    'superlative': 'υπερθετικός',
    'diminutive': 'υποκοριστικό',
    'nominative': 'ονομαστική',
    'accusative': 'αιτιατική',
    'genitive': 'γενική',
    'dative': 'δοτική',
    'definite': 'ορισμένος',
    'indefinite': 'αόριστος',
    'active': 'ενεργητική',
    'passive': 'παθητική',
    'alternative': 'εναλλακτικός τύπος',
  };

  @override
  String get shortcutReaderSection => 'Ανάγνωση βιβλίων και PDF';

  @override
  String get diagramBuilderTitleFlowchart => 'Νέο διάγραμμα ροής';
  @override
  String get diagramBuilderTitleSequence => 'Νέο διάγραμμα ακολουθίας';
  @override
  String get diagramBuilderTitlePie => 'Νέο διάγραμμα πίτας';
  @override
  String get diagramBuilderTitleMindMap => 'Νέος νοητικός χάρτης';
  @override
  String get diagramBuilderEditTitleMindMap => 'Επεξεργασία νοητικού χάρτη';
  @override
  String diagramBuilderSummaryMindMap(int topics) =>
      'Νοητικός χάρτης. Θέματα: $topics.';
  @override
  String get diagramBuilderAddTopicUnder => 'Προσθήκη θέματος κάτω από αυτό';
  @override
  String get diagramBuilderAddTopicBeside => 'Προσθήκη θέματος δίπλα σε αυτό';
  @override
  String get diagramBuilderDeleteTopicTitle => 'Διαγραφή αυτού του θέματος;';
  @override
  String diagramBuilderDeleteTopicBody(int count) =>
      'Με τη διαγραφή του διαγράφονται και τα θέματα κάτω από αυτό: $count.';
  @override
  String get diagramBuilderShapePlain => 'Χωρίς περίγραμμα';
  @override
  String get diagramBuilderShapeCloud => 'Σύννεφο';
  @override
  String get diagramBuilderShapeBang => 'Έκρηξη';
  @override
  String get diagramBuilderTitleGantt => 'Νέο διάγραμμα Gantt';
  @override
  String get diagramBuilderEditTitleGantt => 'Επεξεργασία διαγράμματος Gantt';
  @override
  String diagramBuilderSummaryGantt(int tasks) =>
      'Διάγραμμα Gantt. Εργασίες: $tasks.';
  @override
  String get diagramBuilderEmptyGantt =>
      'Προσθέστε μια εργασία για να δείτε το διάγραμμα.';
  @override
  String get diagramBuilderAddTask => 'Εργασία';
  @override
  String get diagramBuilderAddTaskAfter => 'Προσθήκη εργασίας μετά από αυτήν';
  @override
  String get diagramBuilderTaskStarts => 'Αρχίζει';
  @override
  String get diagramBuilderTaskEnds => 'Τελειώνει';
  @override
  String get diagramBuilderTaskPrevious => 'Όταν τελειώσει η προηγούμενη';
  @override
  String get diagramBuilderTaskOnDate => 'Σε ημερομηνία';
  @override
  String diagramBuilderTaskUntil(String name) => 'Μέχρι να αρχίσει: $name';
  @override
  String get diagramBuilderTaskLasts => 'Διαρκεί';
  @override
  String get diagramBuilderTaskHours => 'Ώρες';
  @override
  String get diagramBuilderTaskMinutes => 'Λεπτά';
  @override
  String diagramBuilderTaskDateInvalid(String format) =>
      'Γράψτε την ως $format';
  @override
  String get diagramBuilderTaskProgress => 'Πρόοδος';
  @override
  String get diagramBuilderTaskPlanned => 'Προγραμματισμένη';
  @override
  String get diagramBuilderTaskActive => 'Σε εξέλιξη';
  @override
  String get diagramBuilderTaskDone => 'Ολοκληρωμένη';
  @override
  String get diagramBuilderTaskCritical => 'Κρίσιμη';
  @override
  String get diagramBuilderTaskMilestone => 'Ορόσημο';
  @override
  String get diagramBuilderDaysOff => 'Ημέρες αργίας';
  @override
  String get diagramBuilderDayOff => 'Ημερομηνία';
  @override
  String get diagramBuilderAxisFormat => 'Ημερομηνίες στον άξονα';
  @override
  String get diagramBuilderTitleTimeline => 'Νέο χρονολόγιο';
  @override
  String get diagramBuilderEditTitleTimeline => 'Επεξεργασία χρονολογίου';
  @override
  String diagramBuilderSummaryTimeline(int periods, int events) =>
      'Χρονολόγιο. Περίοδοι: $periods. Συμβάντα: $events.';
  @override
  String get diagramBuilderEmptyTimeline =>
      'Προσθέστε μια περίοδο για να δείτε το χρονολόγιο.';
  @override
  String get diagramBuilderAddPeriod => 'Περίοδος';
  @override
  String get diagramBuilderDeletePeriodTitle => 'Διαγραφή αυτής της περιόδου;';
  @override
  String diagramBuilderDeletePeriodBody(int count) =>
      'Με τη διαγραφή της διαγράφονται και τα συμβάντα της: $count.';
  @override
  String get diagramBuilderTitleState => 'Νέο διάγραμμα καταστάσεων';
  @override
  String get diagramBuilderEditTitleState =>
      'Επεξεργασία διαγράμματος καταστάσεων';
  @override
  String diagramBuilderSummaryState(int states, int arrows) =>
      'Διάγραμμα καταστάσεων. Καταστάσεις: $states. Βέλη: $arrows.';
  @override
  String get diagramBuilderEmptyState =>
      'Προσθέστε μια κατάσταση για να δείτε το διάγραμμα.';
  @override
  String diagramBuilderStatesTab(int count) => 'Καταστάσεις $count';
  @override
  String get diagramBuilderAddState => 'Κατάσταση';
  @override
  String get diagramBuilderAddStateAfter =>
      'Προσθήκη κατάστασης μετά από αυτήν';
  @override
  String get diagramBuilderAddStateBeside =>
      'Προσθήκη κατάστασης δίπλα σε αυτήν';
  @override
  String get diagramBuilderShapeStart => 'Αρχή';
  @override
  String get diagramBuilderShapeEnd => 'Τέλος';
  @override
  String get diagramBuilderShapeFork => 'Διακλάδωση ή συνένωση';
  @override
  String get diagramBuilderNoStates =>
      'Δεν υπάρχουν ακόμη καταστάσεις. Προσθέστε μία παρακάτω.';
  @override
  String get diagramBuilderNoStateArrows =>
      'Δεν υπάρχουν ακόμη βέλη. Συνδέστε δύο καταστάσεις με το Βέλος.';
  @override
  String get diagramBuilderDeleteStateTitle => 'Διαγραφή αυτής της κατάστασης;';
  @override
  String diagramBuilderGroupStates(int count) => 'Καταστάσεις μέσα της: $count';
  @override
  String get diagramBuilderNoStateGroups =>
      'Δεν υπάρχουν ακόμη ομάδες. Μια ομάδα είναι μια κατάσταση που περιέχει '
      'άλλες.';
  @override
  String diagramBuilderNoteOn(String name) => 'Σημείωση για: $name';
  @override
  String get diagramBuilderClose => 'Κλείσιμο';
  @override
  String get diagramBuilderInsert => 'Εισαγωγή';
  @override
  String get diagramBuilderDiscardTitle => 'Απόρριψη αυτού του διαγράμματος;';
  @override
  String get diagramBuilderDiscardBody =>
      'Ό,τι φτιάξατε εδώ δεν είναι ακόμη στη σημείωση.';
  @override
  String get diagramBuilderDiscard => 'Απόρριψη';
  @override
  String get diagramBuilderKeepEditing => 'Συνέχεια επεξεργασίας';
  @override
  String get diagramBuilderPreviewCaption =>
      'Σχεδιασμένο από το Niman, όπως θα εμφανιστεί στη σημείωση';
  @override
  String get diagramBuilderMermaidText => 'Κείμενο Mermaid';
  @override
  String get diagramBuilderFit => 'Προσαρμογή στην προβολή';
  @override
  String diagramBuilderSummaryFlowchart(int steps, int arrows) =>
      'Διάγραμμα ροής. Βήματα: $steps. Βέλη: $arrows.';
  @override
  String diagramBuilderSummarySequence(int participants, int items) =>
      'Διάγραμμα ακολουθίας. Συμμετέχοντες: $participants. Μηνύματα και '
      'σημειώσεις: $items.';
  @override
  String diagramBuilderSummaryPie(int slices) =>
      'Διάγραμμα πίτας. Φέτες: $slices.';
  @override
  String get diagramBuilderEmptyFlowchart =>
      'Προσθέστε ένα βήμα για να δείτε το διάγραμμα ροής.';
  @override
  String get diagramBuilderEmptySequence =>
      'Προσθέστε έναν συμμετέχοντα για να δείτε το διάγραμμα.';
  @override
  String get diagramBuilderEmptyPie =>
      'Προσθέστε μια φέτα με τιμή πάνω από το μηδέν για να δείτε την πίτα.';
  @override
  String get diagramBuilderCannotDraw => 'Αυτό δεν μπορεί να σχεδιαστεί ακόμη.';
  @override
  String get diagramBuilderMore => 'Περισσότερες ενέργειες';
  @override
  String get diagramBuilderDragHandle => 'Σύρετε για αναδιάταξη';
  @override
  String get diagramBuilderLabel => 'Ετικέτα';
  @override
  String get diagramBuilderText => 'Κείμενο';
  @override
  String get diagramBuilderFrom => 'Από';
  @override
  String get diagramBuilderTo => 'Προς';
  @override
  String get diagramBuilderTitle => 'Τίτλος';
  @override
  String get diagramBuilderShowValues => 'Εμφάνιση τιμών';
  @override
  String get diagramBuilderSlices => 'Φέτες';
  @override
  String diagramBuilderTotal(String total) => '$total συνολικά';
  @override
  String get diagramBuilderAddSlice => 'Φέτα';
  @override
  String get diagramBuilderValue => 'Τιμή';
  @override
  String get diagramBuilderValueDown => 'Μείωση τιμής';
  @override
  String get diagramBuilderValueUp => 'Αύξηση τιμής';
  @override
  String get diagramBuilderValueInvalid =>
      'Εισαγάγετε έναν αριθμό πάνω από το μηδέν';
  @override
  String get diagramBuilderDirection => 'Κατεύθυνση';
  @override
  String get diagramBuilderDirectionDown => 'Κάτω';
  @override
  String get diagramBuilderDirectionRight => 'Δεξιά';
  @override
  String get diagramBuilderDirectionUp => 'Πάνω';
  @override
  String get diagramBuilderDirectionLeft => 'Αριστερά';
  @override
  String diagramBuilderStepsTab(int count) => 'Βήματα $count';
  @override
  String diagramBuilderArrowsTab(int count) => 'Βέλη $count';
  @override
  String get diagramBuilderAddStep => 'Βήμα';
  @override
  String get diagramBuilderAddChoice => 'Επιλογή';
  @override
  String get diagramBuilderAddArrow => 'Βέλος';
  @override
  String get diagramBuilderShape => 'Σχήμα';
  @override
  String get diagramBuilderShapeBox => 'Πλαίσιο';
  @override
  String get diagramBuilderShapeRounded => 'Στρογγυλεμένο πλαίσιο';
  @override
  String get diagramBuilderShapePill => 'Κάψουλα';
  @override
  String get diagramBuilderShapeChoice => 'Επιλογή';
  @override
  String get diagramBuilderShapeCircle => 'Κύκλος';
  @override
  String get diagramBuilderNoSteps =>
      'Δεν υπάρχουν ακόμη βήματα. Προσθέστε ένα παρακάτω.';
  @override
  String get diagramBuilderNoArrows =>
      'Δεν υπάρχουν ακόμη βέλη. Συνδέστε δύο βήματα με το Βέλος.';
  @override
  String get diagramBuilderDeleteStepTitle => 'Διαγραφή αυτού του βήματος;';
  @override
  String diagramBuilderDeleteStepBody(int arrows) =>
      'Με τη διαγραφή του διαγράφονται και τα βέλη που το αγγίζουν: $arrows.';
  @override
  String get diagramBuilderEdit => 'Επεξεργασία';
  @override
  String get diagramBuilderNewArrow => 'Νέο βέλος';
  @override
  String get diagramBuilderEditArrow => 'Επεξεργασία βέλους';
  @override
  String get diagramBuilderSwap => 'Εναλλαγή αφετηρίας και προορισμού';
  @override
  String get diagramBuilderLine => 'Γραμμή';
  @override
  String get diagramBuilderLineSolid => 'Συνεχής';
  @override
  String get diagramBuilderLineDotted => 'Στικτή';
  @override
  String get diagramBuilderLineThick => 'Χοντρή';
  @override
  String get diagramBuilderLineHidden => 'Κρυφή';
  @override
  String get diagramBuilderEnds => 'Άκρα';
  @override
  String get diagramBuilderEndsArrow => 'Βέλος';
  @override
  String get diagramBuilderEndsBoth => 'Και προς τις δύο κατευθύνσεις';
  @override
  String get diagramBuilderEndsNone => 'Κανένα';
  @override
  String get diagramBuilderEndsCircle => 'Κύκλος';
  @override
  String get diagramBuilderEndsCross => 'Σταυρός';
  @override
  String get diagramBuilderArrowAdd => 'Προσθήκη βέλους';
  @override
  String get diagramBuilderArrowSave => 'Αποθήκευση';
  @override
  String get diagramBuilderAddAfter => 'Προσθήκη βήματος μετά από αυτό';
  @override
  String get diagramBuilderAddBeside => 'Προσθήκη βήματος δίπλα σε αυτό';

  @override
  String get diagramBuilderDrawingTab => 'Σχέδιο';

  @override
  String get diagramBuilderListTab => 'Λίστα';

  @override
  String get diagramBuilderDragToConnect => 'Σύρετε για σύνδεση';

  @override
  String get diagramBuilderAddParticipantAfter =>
      'Προσθήκη συμμετέχοντα μετά από αυτόν';
  @override
  String get diagramBuilderShapeDoubleCircle => 'Διπλός κύκλος';
  @override
  String get diagramBuilderShapeSubroutine => 'Υποδιεργασία';
  @override
  String get diagramBuilderShapeDatabase => 'Βάση δεδομένων';
  @override
  String get diagramBuilderShapeHexagon => 'Εξάγωνο';
  @override
  String get diagramBuilderShapeFlag => 'Σημαία';
  @override
  String get diagramBuilderShapeParallelogram =>
      'Παραλληλόγραμμο με κλίση δεξιά';
  @override
  String get diagramBuilderShapeParallelogramAlt =>
      'Παραλληλόγραμμο με κλίση αριστερά';
  @override
  String get diagramBuilderShapeTrapezoid => 'Τραπέζιο';
  @override
  String get diagramBuilderShapeTrapezoidAlt => 'Ανεστραμμένο τραπέζιο';
  @override
  String get diagramBuilderColour => 'Χρώμα';
  @override
  String get diagramBuilderColourNone => 'Κανένα';
  @override
  String get diagramBuilderColourGrey => 'Γκρι';
  @override
  String get diagramBuilderColourRed => 'Κόκκινο';
  @override
  String get diagramBuilderColourOrange => 'Πορτοκαλί';
  @override
  String get diagramBuilderColourYellow => 'Κίτρινο';
  @override
  String get diagramBuilderColourGreen => 'Πράσινο';
  @override
  String get diagramBuilderColourTeal => 'Γαλαζοπράσινο';
  @override
  String get diagramBuilderColourBlue => 'Μπλε';
  @override
  String get diagramBuilderColourPurple => 'Μοβ';
  @override
  String get diagramBuilderColourOther => 'Άλλο…';
  @override
  String get diagramBuilderColourCustom => 'Προσαρμοσμένο';
  @override
  String diagramBuilderColourClass(String name) => 'Κλάση: $name';
  @override
  String diagramBuilderGroupsTab(int count) => 'Ομάδες $count';
  @override
  String get diagramBuilderGroup => 'Ομάδα';
  @override
  String get diagramBuilderGroupNone => 'Καμία ομάδα';
  @override
  String get diagramBuilderGroupNew => 'Νέα ομάδα';
  @override
  String diagramBuilderGroupSteps(int count) => 'Βήματα μέσα της: $count';
  @override
  String get diagramBuilderNoGroups =>
      'Δεν υπάρχουν ακόμη ομάδες. Μια ομάδα είναι ένα πλαίσιο με τίτλο γύρω '
      'από μερικά βήματα.';
  @override
  String get diagramBuilderDirectionAsChart => 'Όπως το διάγραμμα';
  @override
  String get diagramBuilderRemoveGroupTitle => 'Αφαίρεση αυτής της ομάδας;';
  @override
  String diagramBuilderRemoveGroupBody(int arrows) =>
      'Το περιεχόμενό της μένει. Αφαιρούνται και τα βέλη που αγγίζουν την '
      'ομάδα: $arrows.';
  @override
  String get diagramBuilderEmptyGroupTitle => 'Διαγραφή ορισμένων βελών;';
  @override
  String diagramBuilderEmptyGroupBody(int arrows) =>
      'Ένα βέλος δεν μπορεί να αγγίζει κενή ομάδα ούτε να ενώνει μια ομάδα με '
      'κάτι που βρίσκεται μέσα της. Βέλη προς διαγραφή: $arrows.';
  @override
  String get diagramBuilderKept => 'Διατηρείται όπως γράφτηκε';
  @override
  String diagramBuilderKeptAfter(String name) => 'Μετά από: $name';
  @override
  String get diagramBuilderKeptAtStart => 'Στην αρχή';
  @override
  String get diagramBuilderBlock => 'Μπλοκ';
  @override
  String get diagramBuilderBlockAlt => 'Εναλλακτικές';
  @override
  String get diagramBuilderBlockOpt => 'Προαιρετικό';
  @override
  String get diagramBuilderBlockLoop => 'Βρόχος';
  @override
  String get diagramBuilderBlockPar => 'Παράλληλα';
  @override
  String get diagramBuilderBlockCritical => 'Κρίσιμο';
  @override
  String get diagramBuilderBlockBreak => 'Διακοπή';
  @override
  String get diagramBuilderBlockRect => 'Χρωματιστό φόντο';
  @override
  String get diagramBuilderBlockSection => 'Ενότητα';
  @override
  String get diagramBuilderBlockAddSection => 'Προσθήκη ενότητας';
  @override
  String diagramBuilderBlockEnd(String block) => 'Τέλος μπλοκ: $block';
  @override
  String get diagramBuilderBlockWrap => 'Τοποθέτηση σε μπλοκ';
  @override
  String get diagramBuilderActivationStart => 'Γίνεται ενεργός';
  @override
  String get diagramBuilderActivationEnd => 'Δεν είναι πλέον ενεργός';
  @override
  String get diagramBuilderActivity => 'Δραστηριότητα';
  @override
  String get diagramBuilderActivityNone => 'Καμία αλλαγή';
  @override
  String get diagramBuilderActivityReceiver => 'Ο παραλήπτης γίνεται ενεργός';
  @override
  String get diagramBuilderActivitySender =>
      'Ο αποστολέας δεν είναι πλέον ενεργός';
  @override
  String get diagramBuilderActivityStray =>
      'Δεν ήταν ενεργός εδώ, οπότε άλλες εφαρμογές Mermaid απορρίπτουν αυτό '
      'το διάγραμμα.';
  @override
  String get diagramBuilderNumbering => 'Αριθμοί μηνυμάτων';
  @override
  String get diagramBuilderNumberingOn => 'Εμφάνιση από εδώ';
  @override
  String get diagramBuilderNumberingOff => 'Απόκρυψη από εδώ';
  @override
  String get diagramBuilderNumberingStart => 'Πρώτος αριθμός';
  @override
  String get diagramBuilderNumberingStep => 'Αύξηση κατά';
  @override
  String get diagramBuilderBox => 'Πλαίσιο';
  @override
  String get diagramBuilderBoxNone => 'Κανένα πλαίσιο';
  @override
  String get diagramBuilderBoxNew => 'Νέο πλαίσιο';
  @override
  String get diagramBuilderParticipants => 'Ποιοι συμμετέχουν';
  @override
  String get diagramBuilderParticipant => 'Συμμετέχων';
  @override
  String get diagramBuilderActor => 'Ηθοποιός';
  @override
  String get diagramBuilderName => 'Όνομα';
  @override
  String get diagramBuilderMoveLeft => 'Μετακίνηση αριστερά';
  @override
  String get diagramBuilderMoveRight => 'Μετακίνηση δεξιά';
  @override
  String get diagramBuilderRemoveParticipantTitle =>
      'Αφαίρεση αυτού του συμμετέχοντα;';
  @override
  String diagramBuilderRemoveParticipantBody(int count) =>
      'Με την αφαίρεσή του αφαιρούνται και τα μηνύματα και οι σημειώσεις που '
      'τον αναφέρουν: $count.';
  @override
  String get diagramBuilderRemove => 'Αφαίρεση';
  @override
  String get diagramBuilderMessages => 'Μηνύματα, με τη σειρά';
  @override
  String get diagramBuilderNoMessages => 'Δεν υπάρχουν ακόμη μηνύματα.';
  @override
  String get diagramBuilderAddMessage => 'Μήνυμα';
  @override
  String get diagramBuilderAddNote => 'Σημείωση';
  @override
  String get diagramBuilderReply => 'Απάντηση';
  @override
  String get diagramBuilderMessageKind => 'Στυλ βέλους';
  @override
  String get diagramBuilderMsgRequest => 'Αίτημα';
  @override
  String get diagramBuilderMsgLine => 'Γραμμή';
  @override
  String get diagramBuilderMsgDashedLine => 'Διακεκομμένη γραμμή';
  @override
  String get diagramBuilderMsgCross => 'Σταυρός';
  @override
  String get diagramBuilderMsgDashedCross => 'Διακεκομμένος σταυρός';
  @override
  String get diagramBuilderMsgAsync => 'Ασύγχρονο';
  @override
  String get diagramBuilderMsgDashedAsync => 'Διακεκομμένο ασύγχρονο';
  @override
  String get diagramBuilderNotePlacement => 'Πού';
  @override
  String get diagramBuilderNoteLeft => 'Αριστερά από';
  @override
  String get diagramBuilderNoteRight => 'Δεξιά από';
  @override
  String get diagramBuilderNoteOver => 'Πάνω από';
  @override
  String get diagramBuilderNoteAcross => 'Μέχρι';
  @override
  String get diagramBuilderNoteAcrossNone => 'Μόνο ένας';

  @override
  String get diagramBuilderEditTitleFlowchart =>
      'Επεξεργασία διαγράμματος ροής';
  @override
  String get diagramBuilderEditTitleSequence =>
      'Επεξεργασία διαγράμματος ακολουθίας';
  @override
  String get diagramBuilderEditTitlePie => 'Επεξεργασία διαγράμματος πίτας';
  @override
  String get diagramBuilderSave => 'Αποθήκευση';
  @override
  String get diagramEdit => 'Επεξεργασία διαγράμματος';
  @override
  String get diagramEditAsText => 'Επεξεργασία ως κείμενο';
  @override
  String get diagramSaveImage => 'Αποθήκευση ως εικόνα';
  @override
  String get diagramRefusedTitle =>
      'Αυτό το διάγραμμα δεν μπορεί να επεξεργαστεί εδώ';
  @override
  String diagramRefusedLine(int line, String reason) => 'Γραμμή $line: $reason';
  @override
  String get diagramRefusedTooLarge =>
      'Αυτό το διάγραμμα έχει πάρα πολλές γραμμές για να επεξεργαστεί άνετα '
      'εδώ. Επεξεργαστείτε το ως κείμενο.';
  @override
  String get diagramRefusedNested =>
      'Αυτό το διάγραμμα βρίσκεται μέσα σε παράθεση ή λίστα, όπου ο '
      'επεξεργαστής δεν φτάνει. Επεξεργαστείτε το ως κείμενο.';
  @override
  String get diagramChangedTitle => 'Το διάγραμμα άλλαξε';
  @override
  String get diagramChangedBody =>
      'Το διάγραμμα στη σημείωση δεν είναι αυτό που ανοίξατε: άλλαξε στο '
      'μεταξύ. Η αποθήκευση θα αντικαθιστούσε αυτή την αλλαγή.';
  @override
  String get diagramChangedAddBelow => 'Προσθήκη από κάτω ως νέο διάγραμμα';
  @override
  String get diagramIssueComment =>
      'Περιέχει σχόλιο (μια γραμμή που ξεκινά με %%).';
  @override
  String get diagramIssueDirective => 'Περιέχει οδηγία %%{ }%%.';
  @override
  String get diagramIssueFrontMatter => 'Περιέχει μπλοκ front matter (---).';
  @override
  String get diagramIssueStyling =>
      'Περιέχει γραμμή στυλ που ο επεξεργαστής δεν μπορεί να αντιστοιχίσει με '
      'αυτό που μορφοποιεί (class ή linkStyle).';
  @override
  String get diagramIssueSubgraph =>
      'Περιέχει subgraph που ο επεξεργαστής δεν μπορεί να διατηρήσει: με '
      'όνομα που χρησιμοποιείται ήδη, κενό με βέλος προς αυτό ή κατεύθυνση '
      'έξω από κάθε subgraph.';
  @override
  String get diagramIssueBlock =>
      'Περιέχει else, and, option ή end που δεν ταιριάζει με το μπλοκ του.';
  @override
  String get diagramIssueGroup =>
      'Περιέχει box που είναι κενό ή που έχει και άλλα εκτός από '
      'συμμετέχοντες δίπλα δίπλα.';
  @override
  String get diagramIssueLifeline =>
      'Ένας συμμετέχων δημιουργείται ή καταστρέφεται στην πορεία (create ή '
      'destroy).';
  @override
  String get diagramIssueMetadata =>
      'Περιέχει κείμενο προσβασιμότητας που ο επεξεργαστής δεν διατηρεί.';
  @override
  String get diagramIssueEdge =>
      'Ένα βέλος είναι γραμμένο σε στυλ που ο επεξεργαστής δεν προσφέρει.';
  @override
  String get diagramIssueRepeatedDefinition =>
      'Κάτι ορίζεται δύο φορές, με δύο διαφορετικούς τρόπους.';
  @override
  String get diagramIssueMessageArrow =>
      'Ένα μήνυμα χρησιμοποιεί βέλος που ο επεξεργαστής δεν προσφέρει.';
  @override
  String get diagramIssueNotePlacement =>
      'Μια σημείωση βρίσκεται πάνω σε συμμετέχοντες με τρόπο που ο '
      'επεξεργαστής δεν προσφέρει.';
  @override
  String get diagramIssueIdentifier =>
      'Ένα αναγνωριστικό δεν μπορεί να διατηρηθεί όπως είναι.';
  @override
  String get diagramIssueValue =>
      'Μια φέτα έχει τιμή που δεν είναι μεγαλύτερη από το μηδέν.';
  @override
  String get diagramIssueUnknownStatement =>
      'Ο επεξεργαστής δεν γνωρίζει αυτή την εντολή.';
  @override
  String get diagramIssueSyntaxError =>
      'Το Mermaid δεν μπορεί να διαβάσει αυτή τη γραμμή.';
  @override
  String get diagramIssueWrongKind =>
      'Δεν υπάρχει φόρμα για αυτό το είδος διαγράμματος.';
  @override
  String get diagramIssueNotEquivalent =>
      'Ο επεξεργαστής δεν μπόρεσε να γράψει ξανά αυτό το διάγραμμα ακριβώς '
      'όπως είναι σχεδιασμένο.';
  @override
  String get commandNeedDiagramAtCaret =>
      'Απαιτεί τον κέρσορα σε διάγραμμα πίτας, διάγραμμα ροής ή διάγραμμα '
      'ακολουθίας';
  @override
  String get commandNeedReadsAloud =>
      'Απαιτεί συσκευή που μπορεί να διαβάζει φωναχτά';

  // Comics (#1420).
  @override
  String comicPageOf(int page, int pages, int percent) =>
      'Σελίδα $page από $pages · $percent%';
  @override
  String comicPagesOf(int first, int last, int pages, int percent) =>
      'Σελίδες $first–$last από $pages · $percent%';
  @override
  String get comicLookTitle => 'Εμφάνιση κόμικς';
  @override
  String get comicMoreTooltip => 'Περισσότερα για αυτό το κόμικ';
  @override
  String get comicProgressHint =>
      'Πατήστε ή σύρετε για να μεταβείτε σε μια σελίδα';
  @override
  String get comicAppliesTo => 'Ισχύει για';
  @override
  String get comicScopeThis => 'Αυτό το κόμικ';
  @override
  String get comicScopeLibrary => 'Όλα τα κόμικς αυτής της βιβλιοθήκης';
  @override
  String get comicScopeDevice => 'Όλα τα κόμικς που ανοίγονται εξωτερικά';
  @override
  String comicScopeThisHint(String name) =>
      '$name: αυτές οι επιλογές ισχύουν μόνο εδώ.';
  @override
  String get comicScopeLibraryHint =>
      'Το σημείο εκκίνησης κάθε κόμικ αυτής της βιβλιοθήκης.';
  @override
  String get comicScopeDeviceHint =>
      'Το σημείο εκκίνησης κάθε κόμικ που ανοίγεται εκτός βιβλιοθήκης, σε αυτή '
      'τη συσκευή.';
  @override
  String get comicModeTitle => 'Ανάγνωση';
  @override
  String get comicModePages => 'Μία σελίδα τη φορά';
  @override
  String get comicModeStream => 'Συνεχής ροή';
  @override
  String get comicWidthTitle => 'Πλάτος σελίδων';
  @override
  String get comicWidthAutomatic => 'Αυτόματο';
  @override
  String get comicWidthCustom => 'Προσαρμοσμένο';
  @override
  String get comicWidthWindow => 'Όλο το παράθυρο';
  @override
  String get comicWidthHint => 'Σε στενότερη οθόνη οι σελίδες τη γεμίζουν.';
  @override
  String get comicAxisTitle => 'Οι σελίδες γυρίζουν';
  @override
  String get comicAxisHorizontal => 'Οριζόντια';
  @override
  String get comicAxisVertical => 'Κατακόρυφα';
  @override
  String get comicDirectionTitle => 'Κατεύθυνση';
  @override
  String get comicDirectionLtr => 'Από αριστερά προς τα δεξιά';
  @override
  String get comicDirectionRtl => 'Από δεξιά προς τα αριστερά';
  @override
  String get comicSpreadsTitle => 'Διπλές σελίδες';
  @override
  String get comicSpreadsNever => 'Ποτέ';
  @override
  String get comicSpreadsWide => 'Σε ευρεία οθόνη';
  @override
  String get comicSpreadsAlways => 'Πάντα';
  @override
  String get comicCoverAloneTitle => 'Το εξώφυλλο μόνο του';
  @override
  String get comicCoverAloneHint =>
      'Μετατοπίζει τα ζεύγη κατά μία σελίδα, αν οι διπλές σελίδες δεν '
      'ταιριάζουν.';
  @override
  String get comicRecognisedManga => 'Αναγνωρίστηκε ως manga από το ComicInfo';
  @override
  String get comicRecognisedWebtoon => 'Αναγνωρίστηκε ως webtoon';
  @override
  String get comicRecognisedStrips => 'Οι σελίδες του είναι μακριές λωρίδες';
  @override
  String get comicUseLibraryLook => 'Χρήση της εμφάνισης της βιβλιοθήκης';
  @override
  String get comicUseDeviceLook =>
      'Χρήση της εμφάνισης των κόμικς που ανοίγονται εξωτερικά';
  @override
  String get comicLookSubtitle => 'Σελίδες ή ροή, κατεύθυνση, θέμα';
  @override
  String comicPageLabel(int page) => 'Σελίδα $page';
  @override
  String get comicCopyAreaLink => 'Αντιγραφή συνδέσμου σε αυτήν την περιοχή';
  @override
  String get annotationPictureHint =>
      'Η εικόνα μπαίνει στη σημείωση, αποθηκευμένη στον φάκελο '
      'συνημμένων, με τον σύνδεσμο επιστροφής εδώ.';
  @override
  String get annotationPictureFailed =>
      'Δεν ήταν δυνατή η δημιουργία εικόνας για αυτό το σχόλιο.';

  // Shelf and catalogs (#1523).
  @override
  String get shelfCatalogs => 'Κατάλογοι';
  @override
  String get shelfYourLibrary => 'η βιβλιοθήκη σας';
  @override
  String get featureOffCatalogs =>
      'Ανενεργό: μόνο τα βιβλία της ίδιας της βιβλιοθήκης';
  @override
  String get shelfAddCatalog => 'Προσθήκη καταλόγου';
  @override
  String get shelfNoCatalogs =>
      'Δεν υπάρχουν ακόμη κατάλογοι. Προσθέστε έναν για να περιηγηθείτε στα '
      'βιβλία του.';
  @override
  String get catalogEdit => 'Επεξεργασία';
  @override
  String get catalogEditTitle => 'Επεξεργασία καταλόγου';
  @override
  String get catalogRemove => 'Αφαίρεση';
  @override
  String catalogRemoveTitle(String name) => 'Αφαίρεση του «$name»;';
  @override
  String get catalogRemoveBody =>
      'Ο κατάλογος αφαιρείται από τη βιβλιοθήκη σε όλες τις συσκευές και ο '
      'κωδικός του από αυτήν. Τα βιβλία που έχουν ήδη ληφθεί παραμένουν.';
  @override
  String get catalogAddressLabel => 'Διεύθυνση καταλόγου';
  @override
  String get catalogName => 'Όνομα';
  @override
  String get catalogPasswordNote =>
      'Ο κωδικός μένει σε αυτή τη συσκευή, στον ασφαλή χώρο αποθήκευσης του '
      'συστήματος. Το όνομα, η διεύθυνση και ο χρήστης του καταλόγου '
      'ταξιδεύουν με τη βιβλιοθήκη: οι άλλες συσκευές ζητούν μόνο τον κωδικό.';
  @override
  String get catalogTry => 'Δοκιμή';
  @override
  String get catalogAdd => 'Προσθήκη';
  @override
  String get catalogPlainWarning =>
      'Η διεύθυνση είναι http://: ο κωδικός και τα βιβλία ταξιδεύουν χωρίς '
      'κρυπτογράφηση. Αυτό είναι εντάξει σε οικιακό δίκτυο ή μέσω VPN.';
  @override
  String catalogFound(String title) => 'Κατάλογος OPDS «$title».';
  @override
  String catalogFoundAccount(String title) =>
      'Κατάλογος OPDS «$title». Ζητά χρήστη και κωδικό.';
  @override
  String get catalogNeedsCredentials => 'Ο κατάλογος ζητά χρήστη και κωδικό.';
  @override
  String get catalogCredentialsRefused =>
      'Ο κατάλογος δεν δέχτηκε αυτόν τον χρήστη και κωδικό.';
  @override
  String get catalogNotOpds => 'Η διεύθυνση απαντά, αλλά όχι με κατάλογο OPDS.';
  @override
  String get catalogNotFound => 'Δεν υπάρχει τίποτα σε αυτή τη διεύθυνση.';
  @override
  String get catalogUnreachable => 'Δεν ήταν δυνατή η πρόσβαση στον κατάλογο.';
  @override
  String get catalogAddressEmpty =>
      'Πληκτρολογήστε τη διεύθυνση του καταλόγου.';
  @override
  String get catalogAddressScheme =>
      'Η διεύθυνση πρέπει να αρχίζει με http:// ή https://.';
  @override
  String get catalogAddressCredentials =>
      'Μην βάζετε χρήστη και κωδικό στη διεύθυνση: έχουν δικά τους πεδία.';
  @override
  String get catalogAddressInvalid => 'Αυτή δεν είναι διεύθυνση ιστού.';
  @override
  String catalogPasswordTitle(String name) => 'Κωδικός για το «$name»';
  @override
  String catalogPasswordPrompt(String user) =>
      'Αυτή η συσκευή δεν έχει ακόμη κωδικό για τον $user. Θα μείνει εδώ, '
      'στον ασφαλή χώρο αποθήκευσης του συστήματος.';
  @override
  String get catalogEnterPassword => 'Εισαγωγή κωδικού';
  @override
  String get catalogBack => 'Πίσω';
  @override
  String get catalogSearchHint => 'Αναζήτηση στον κατάλογο';
  @override
  String get catalogEmpty => 'Δεν υπάρχει τίποτα εδώ.';
  @override
  String get catalogMoreFailed => 'Η επόμενη σελίδα δεν φορτώθηκε.';
  @override
  String get catalogStateDrm =>
      'Προστατεύεται με DRM: το Niman δεν μπορεί να το ανοίξει';
  @override
  String get catalogStateNoFormat =>
      'Κανένας μορφότυπος που να ανοίγει το Niman';
  @override
  String catalogDownloading(String percent) => 'Λήψη $percent%';
  @override
  String get catalogDownloadingUnknown => 'Λήψη…';
  @override
  String get catalogFormats => 'Μορφότυπος';
  @override
  String get catalogFormatNoOpen => 'δεν ανοίγει στο Niman';
  @override
  String catalogFromCatalog(String name) => 'Από τον κατάλογο $name';
  @override
  String get catalogDownloadIntoLibrary => 'Λήψη στη βιβλιοθήκη';
  @override
  String get tabShelf => 'Βιβλία';
  @override
  String get shelfInLibrary => 'Στη βιβλιοθήκη';
  @override
  String shelfFromCatalog(String name) => 'από $name';
  @override
  String get shelfFromACatalog => 'από κατάλογο';
  @override
  String get shelfReading => 'Διαβάζω';
  @override
  String get shelfAll => 'Όλα';
  @override
  String get shelfFound => 'Βρέθηκαν';
  @override
  String get shelfUnread => 'Μη αναγνωσμένα';
  @override
  String get shelfRead => 'Αναγνωσμένα';
  @override
  String get shelfComics => 'Κόμικς';
  @override
  String get shelfKind => 'Μορφή';
  @override
  String get shelfState => 'Κατάσταση ανάγνωσης';
  @override
  String get shelfRating => 'Βαθμολογία';
  @override
  String get shelfRatingAny => 'Οποιαδήποτε βαθμολογία';
  @override
  String get shelfRated => 'Βαθμολογημένα';
  @override
  String get shelfUnrated => 'Χωρίς βαθμολογία';
  @override
  String shelfStarsAtLeast(int stars) => '$stars αστέρια ή περισσότερα';
  @override
  String shelfStars(int stars) => '$stars στα 5 αστέρια';

  @override
  String shelfChapters(int count) => '$count κεφ.';
  @override
  String get shelfWithReview => 'Με κριτική';
  @override
  String get shelfWithHighlights => 'Με επισημάνσεις';
  @override
  String get shelfOrigin => 'Προέλευση';
  @override
  String get shelfOriginAny => 'Οποιαδήποτε προέλευση';
  @override
  String get shelfInFolderOnly => 'Μόνο στον φάκελο';
  @override
  String get shelfAuthor => 'Συγγραφέας';
  @override
  String get shelfAuthorAny => 'Οποιοσδήποτε συγγραφέας';
  @override
  String get shelfSeries => 'Σειρά';
  @override
  String get shelfSeriesAny => 'Οποιαδήποτε σειρά';
  @override
  String get shelfFindName => 'Αναζήτηση ονόματος';
  @override
  String get shelfYourRating => 'Η βαθμολογία σας';
  @override
  String get shelfRatingHint =>
      'Πατήστε ξανά το επιλεγμένο αστέρι για να την αφαιρέσετε';
  @override
  String get shelfReview => 'Κριτική';
  @override
  String get shelfReviewHint => 'Πώς σας φάνηκε;';
  @override
  String get shelfReviewWhere =>
      'Φυλάσσεται στην αρχή της σημείωσης σχολίων του βιβλίου';
  @override
  String shelfReadOn(String date) => 'Διαβάστηκε στις $date';
  @override
  String get shelfMarkRead => 'Σήμανση ως διαβασμένο';
  @override
  String get shelfMarkUnread => 'Σήμανση ως αδιάβαστο';
  @override
  String get shelfReadAgain => 'Ανάγνωση ξανά από την αρχή';
  @override
  String get shelfBookDetails => 'Σχετικά με το βιβλίο';
  @override
  String get shelfVerdictFailed =>
      'Δεν ήταν δυνατή η εγγραφή της σημείωσης του βιβλίου';
  @override
  String get shelfSaveCopy => 'Αποθήκευση αντιγράφου…';
  @override
  String shelfBatchFailed(int failed, int total) =>
      'Απέτυχε για $failed από $total βιβλία';
  @override
  String get shelfTrashOff =>
      'Η σκουπιδιέρα είναι απενεργοποιημένη: ένα βιβλίο που διαγράφεται εδώ '
      'δεν θα μπορούσε να ανακτηθεί';
  @override
  String get shelfOpenPlace => 'Άνοιγμα του σημείου';
  @override
  String get shelfSearch => 'Αναζήτηση στα βιβλία';
  @override
  String get shelfSearchHint => 'Τίτλος ή συγγραφέας';
  @override
  String get shelfSort => 'Ταξινόμηση κατά';
  @override
  String get shelfSortLastRead => 'Τελευταία ανάγνωση';
  @override
  String get shelfSortUnread => 'Πρώτα τα μη αναγνωσμένα';
  @override
  String get shelfSortTitle => 'Τίτλος';
  @override
  String get shelfSortAdded => 'Ημερομηνία προσθήκης';
  @override
  String get shelfSortChapters => 'Κεφάλαια';
  @override
  String get shelfFilters => 'Φίλτρα';
  @override
  String get shelfClearFilters => 'Εκκαθάριση φίλτρων';
  @override
  String get shelfNoBooks =>
      'Δεν υπάρχουν ακόμη βιβλία. Τα EPUB, τα PDF και τα κόμικς της '
      'βιβλιοθήκης εμφανίζονται εδώ.';
  @override
  String get shelfNoMatch => 'Κανένα βιβλίο δεν ταιριάζει με αυτά τα φίλτρα.';
  @override
  String get shelfLoadFailed => 'Δεν ήταν δυνατή η ανάγνωση των βιβλίων.';
  @override
  String get catalogStorageFull => 'Δεν έχει μείνει χώρος στη συσκευή.';
  @override
  String get catalogStorageFailed =>
      'Δεν είναι δυνατή η εγγραφή στον φάκελο της βιβλιοθήκης.';
  @override
  String get catalogDownloadNotBook => 'Ο κατάλογος δεν έστειλε βιβλίο.';
  @override
  String catalogDownloadFailed(String title, String reason) =>
      'Το «$title» δεν λήφθηκε. $reason';
  @override
  String get booksFolderDefault => 'Βιβλία';
  @override
  String get unknownAuthorFolder => 'Άγνωστος συγγραφέας';
  @override
  String get catalogDownloadFolderTitle =>
      'Φάκελος για τα βιβλία που λαμβάνονται';
  @override
  String get catalogDownloadFolderHint =>
      'Τα βιβλία πηγαίνουν εδώ, ένας φάκελος ανά συγγραφέα.';
  @override
  String get catalogReadOnline => 'Ανάγνωση online';
  @override
  String get catalogPageNotPicture => 'Ο κατάλογος δεν έστειλε εικόνα.';
  @override
  String get catalogPagesNotListed =>
      'Ο κατάλογος δεν έστειλε τη λίστα των σελίδων αυτού του κόμικ.';
  @override
  String get catalogPublicTitle => 'Δημόσιοι κατάλογοι';
  @override
  String get catalogPublicAdded => 'Προστέθηκε';
  @override
  String get catalogPublicGutenberg =>
      'Δωρεάν βιβλία κοινού κτήματος, σε πολλές γλώσσες';
  @override
  String get catalogPublicTextos =>
      'Δωρεάν κλασικά της λογοτεχνίας στα ισπανικά';
  @override
  String get catalogPublicWolneLektury =>
      'Δωρεάν πολωνική λογοτεχνία και σχολικά αναγνώσματα';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertFormat => 'Μορφή';
  @override
  String get convertHow => 'Πώς';
  @override
  String get convertWhere => 'Πού';
  @override
  String get convertHowBooks => 'Πώς, για τα βιβλία';
  @override
  String get convertHowFile => 'Ένα αρχείο ανά σημείωση';
  @override
  String get convertHowFileDetail => 'Οι υποφάκελοι μένουν όπως είναι';
  @override
  String get convertHowBook => 'Ένα βιβλίο';
  @override
  String get convertHowBookDetail => 'Κάθε σημείωση είναι κεφάλαιο';
  @override
  String get convertHowZip => 'Όλα σε ένα zip';
  @override
  String get convertHowZipDetail => 'Ένα αρχείο για αποστολή';
  @override
  String get convertHowOnePdf => 'Ένα PDF';
  @override
  String get convertHowOnePdfDetail =>
      'Κάθε σημείωση σε νέα σελίδα, πρώτα τα περιεχόμενα';
  @override
  String get convertReasonPdfTooLarge =>
      'Οι σημειώσεις είναι πολύ μεγάλες για ένα PDF. Φτιάξτε ένα zip.';
  @override
  String get convertPerChapterBooks => 'Ένας φάκελος για κάθε βιβλίο';
  @override
  String get convertWhereOutsideFiles =>
      'Σε νέο φάκελο, σε θέση της επιλογής σας';
  @override
  String get convertWhereOutsideMixed =>
      'Μόνο τα αρχεία των σημειώσεων· τα βιβλία και οι σελίδες γίνονται '
      'σημειώσεις της βιβλιοθήκης';
  @override
  String convertWhereLibraryAt(String folder) =>
      'Σε $folder · πατήστε για αλλαγή';
  @override
  String get convertWhereBeside => 'Δίπλα στα πρωτότυπα';
  @override
  String get convertWhereBesideDetail => 'Κάθε αποτέλεσμα δίπλα στο αρχείο του';
  @override
  String convertLeftOut(String names) =>
      'Δεν υπάρχει τίποτα για μετατροπή, παραλείφθηκαν: $names';
  @override
  String convertKindNotes(int n) => 'Σημειώσεις: $n';
  @override
  String convertKindBooks(int n) => 'Βιβλία: $n';
  @override
  String convertKindPages(int n) => 'Ιστοσελίδες: $n';
  @override
  String get convertOriginalsStay => 'Τα πρωτότυπα μένουν εκεί που είναι.';
  @override
  String get convertCounting => 'Καταμέτρηση σημειώσεων…';
  @override
  String get convertNoNotes => 'Δεν υπάρχει σημείωση για μετατροπή εδώ.';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertReasonUnreadable =>
      'Δεν ήταν δυνατή η ανάγνωση του αρχείου.';
  @override
  String get convertReasonPrint => 'Δεν ήταν δυνατή η εκτύπωση της σελίδας.';
  @override
  String get convertReasonOther => 'Κάτι πήγε στραβά με αυτό το αρχείο.';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertStop => 'Διακοπή';
  @override
  String get convertStopping => 'Γίνεται διακοπή…';
  @override
  String get convertPaused => 'Σε παύση όσο η εφαρμογή είναι στο παρασκήνιο';
  @override
  String get convertPreparing => 'Προετοιμασία…';
  @override
  String get convertBusy => 'Μια άλλη μετατροπή βρίσκεται ήδη σε εξέλιξη.';
  @override
  String get convertReportDone => 'Η μετατροπή ολοκληρώθηκε';
  @override
  String get convertReportProblems => 'Ορισμένα αρχεία δεν μετατράπηκαν';
  @override
  String get convertReportStopped => 'Η μετατροπή διακόπηκε';
  @override
  String get convertReportNone => 'Δεν μετατράπηκε τίποτα';
  @override
  String convertReportConverted(int n) => 'Μετατράπηκαν: $n';
  @override
  String convertReportIn(String place) => 'Σε $place';
  @override
  String convertReportFailed(int n) => 'Δεν μετατράπηκαν: $n';
  @override
  String convertReportNotReached(int n) => 'Δεν επεξεργάστηκαν: $n';
  @override
  String get convertReportDiskFull =>
      'Ο δίσκος είναι γεμάτος, επομένως τα υπόλοιπα δεν μετατράπηκαν.';
  @override
  String get convertReportNoEngine =>
      'Ο εκτυπωτής PDF δεν υπάρχει πια, επομένως τα υπόλοιπα δεν μετατράπηκαν.';
  @override
  String get convertClose => 'Κλείσιμο';
  @override
  String get convertNeedsLibrary =>
      'Ανοίξτε μια βιβλιοθήκη για να μετατρέψετε αρχεία.';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String convertFailed(Object error) => 'Η μετατροπή απέτυχε: $error';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertCommand => 'Μετατροπή…';
  @override
  String get convertLibraryCommand => 'Μετατροπή βιβλιοθήκης…';
  @override
  String get convertBookCommand => 'Μετατροπή βιβλίου…';
  @override
  String get convertPageCommand => 'Μετατροπή ιστοσελίδας…';

  // The attachment manager (#1580).
  @override
  String get attachmentsTitle => 'Συνημμένα';
  @override
  String get attachmentsManage => 'Διαχείριση συνημμένων';
  @override
  String get attachmentsManageSubtitle =>
      'Όλα τα αρχεία της βιβλιοθήκης, με το μέγεθος και τις σημειώσεις που '
      'τα χρησιμοποιούν';
  @override
  String attachmentsSummary(int count, String size) =>
      count == 1 ? '$count αρχείο, $size' : '$count αρχεία, $size';
  @override
  String get attachmentsNone => 'Δεν υπάρχουν ακόμη συνημμένα';
  @override
  String get attachmentsImages => 'Εικόνες';
  @override
  String get attachmentsAudio => 'Ήχος';
  @override
  String get attachmentsDocuments => 'Έγγραφα';
  @override
  String get attachmentsOther => 'Άλλα';
  @override
  String get attachmentsUnused => 'Αχρησιμοποίητα';
  @override
  String get attachmentsDuplicates => 'Διπλότυπα';
  @override
  String attachmentUsedIn(int notes) => notes == 1
      ? 'Χρησιμοποιείται σε $notes σημείωση'
      : 'Χρησιμοποιείται σε $notes σημειώσεις';
  @override
  String attachmentNotes(int notes) =>
      notes == 1 ? '$notes σημείωση' : '$notes σημειώσεις';
  @override
  String get attachmentNotUsed => 'Δεν χρησιμοποιείται';
  @override
  String attachmentsUnusedSummary(int count, String size) => count == 1
      ? '$count αχρησιμοποίητο αρχείο, $size'
      : '$count αχρησιμοποίητα αρχεία, $size';
  @override
  String get attachmentsUnusedNone => 'Όλα τα αρχεία χρησιμοποιούνται';
  @override
  String get attachmentsUnusedWait =>
      'Η βιβλιοθήκη διαβάζεται ακόμη. Τα αχρησιμοποίητα αρχεία θα '
      'εμφανιστούν όταν ολοκληρωθεί.';
  @override
  String get attachmentsUnusedBooks =>
      'Τα βιβλία, τα PDF και τα κόμικς δεν εμφανίζονται ποτέ εδώ.';
  @override
  String get attachmentNoUse => 'Δεν βρέθηκε χρήση';
  @override
  String get attachmentsCheckFirst => 'Για έλεγχο';
  @override
  String get attachmentsCheckFirstHint =>
      'Κανένας σύνδεσμος δεν οδηγεί εδώ, αλλά μια σημείωση έχει το όνομα στο '
      'κείμενό της.';
  @override
  String attachmentNamedIn(String note) => 'Αναφέρεται σε: $note';
  @override
  String get attachmentNamedInTrash => 'Αναφέρεται σε σημείωση στη σκουπιδιέρα';
  @override
  String attachmentsTrashed(int count) =>
      'Μετακινήθηκαν στη σκουπιδιέρα: $count';
  @override
  String attachmentsDeleteTitle(int count, String size) => count == 1
      ? 'Μόνιμη διαγραφή $count αρχείου ($size);'
      : 'Μόνιμη διαγραφή $count αρχείων ($size);';
  @override
  String get attachmentsDeleteBody =>
      'Η σκουπιδιέρα είναι απενεργοποιημένη σε αυτή τη βιβλιοθήκη, οπότε δεν '
      'θα μπορούν να ανακτηθούν. Οι παλιότερες εκδόσεις των σημειώσεων δεν '
      'ελέγχονται: κάποια μπορεί να τα αναφέρει ακόμη.';
  @override
  String attachmentsKept(int count) =>
      'Διατηρήθηκαν, επειδή χρησιμοποιούνται: $count';
  @override
  String get attachmentsNotSaved =>
      'Δεν ήταν δυνατή η αποθήκευση μιας ανοιχτής σημείωσης, οπότε δεν '
      'μετακινήθηκε τίποτα.';
  @override
  String attachmentsDuplicatesSummary(int groups, String size) => groups == 1
      ? '$groups ομάδα, εξοικονόμηση $size'
      : '$groups ομάδες, εξοικονόμηση $size';
  @override
  String get attachmentsDuplicatesHint =>
      'Τα αρχεία ίδιου μεγέθους διαβάζονται και συγκρίνονται.';
  @override
  String get attachmentsDuplicatesFind => 'Εύρεση διπλοτύπων';
  @override
  String attachmentsDuplicatesReading(int done, int total) =>
      'Ανάγνωση αρχείων: $done από $total';
  @override
  String get attachmentsDuplicatesNone => 'Κανένα αρχείο δεν υπάρχει δύο φορές';
  @override
  String attachmentIdentical(int count, String size) =>
      '$count πανομοιότυπα αρχεία, $size το καθένα';
  @override
  String get attachmentKeepOne => 'Διατήρηση ενός';
  @override
  String get attachmentsKeepOneHint =>
      'Οι σημειώσεις που χρησιμοποιούν τα άλλα αντίγραφα θα οδηγούν σε αυτό '
      'που κρατάτε, και τα αντίγραφα πηγαίνουν στη σκουπιδιέρα.';
  @override
  String get attachmentsStayTitle => 'Ορισμένα αντίγραφα μένουν';
  @override
  String get attachmentUsedElsewhere => 'Χρησιμοποιείται εκτός σημειώσεων';
  @override
  String get attachmentNameUnsure =>
      'Δεν είναι δυνατή η αναζήτηση του ονόματος';
  @override
  String get attachmentsUnusedUnread =>
      'Δεν ήταν δυνατή η ανάγνωση όλων των αρχείων, οπότε δεν είναι γνωστό '
      'ποια είναι αχρησιμοποίητα. Δεν μετακινήθηκε τίποτα.';
  @override
  String attachmentFrees(String size) => 'Ελευθερώνει $size';
  @override
  String get attachmentStayLink =>
      'Δεν ήταν δυνατή η αλλαγή ενός συνδέσμου προς το αρχείο';
  @override
  String get attachmentStayNamed => 'Ένα κείμενο περιέχει ακόμη το όνομά του';
  @override
  String get attachmentStayChanged => 'Δεν είναι πλέον το ίδιο αρχείο';
  @override
  String get attachmentStayFile => 'Δεν ήταν δυνατή η μετακίνηση του αρχείου';
  @override
  String attachmentsUndoLeft(int count) =>
      'Δεν ήταν δυνατή η επαναφορά: $count';
  @override
  String attachmentsUnread(int count) => 'Δεν ήταν δυνατή η ανάγνωση: $count';

  @override
  String get renameRulesTitle => 'Μετονομασία με κανόνες';

  @override
  String get renameRulesHint =>
      'Οι κανόνες εφαρμόζονται από πάνω προς τα κάτω.';

  @override
  String get renameRulesRecipe => 'Συνταγή';

  @override
  String get renameRulesRecipeDateFirst => 'Ημερομηνία στην αρχή';

  @override
  String get renameRulesRecipeNumbered => 'Αρίθμηση με τη σειρά';

  @override
  String get renameRulesRecipeAuthorFirst => 'Συγγραφέας στην αρχή';

  @override
  String get renameRulesRecipeNone => 'Χωρίς κανόνες';

  @override
  String get renameRulesRecipeSave => 'Αποθήκευση ως συνταγή';

  @override
  String get renameRulesRecipeDelete => 'Διαγραφή της συνταγής';

  @override
  String get renameRulesRuleClean => 'Καθαρισμός';

  @override
  String get renameRulesRuleDate => 'Ημερομηνία';

  @override
  String get renameRulesRuleCase => 'Κεφαλαία';

  @override
  String get renameRulesRuleNumber => 'Αρίθμηση';

  @override
  String get renameRulesCleanUnderscores => 'Κάτω παύλες σε κενά';

  @override
  String get renameRulesCleanSpaces => 'Περιττά κενά';

  @override
  String get renameRulesCleanCopies => 'Το «(1)» των αντιγράφων';

  @override
  String get renameRulesCleanAccents => 'Τόνοι';

  @override
  String get renameRulesDateFormat => 'Γραφή έτσι';

  @override
  String get renameRulesDateNone => 'Αφαίρεση';

  @override
  String get renameRulesPlace => 'Πού';

  @override
  String get renameRulesPlaceStart => 'Στην αρχή';

  @override
  String get renameRulesPlaceEnd => 'Στο τέλος';

  @override
  String get renameRulesPlaceStay => 'Εκεί που είναι';

  @override
  String get renameRulesCaseSentence => 'Πρώτο γράμμα κεφαλαίο';

  @override
  String get renameRulesCaseTitle => 'Κάθε Λέξη Με Κεφαλαίο';

  @override
  String get renameRulesCaseLower => 'όλα πεζά';

  @override
  String get renameRulesCaseUpper => 'ΟΛΑ ΚΕΦΑΛΑΙΑ';

  @override
  String get renameRulesFindBroken =>
      'Η έκφραση δεν είναι πλήρης: ο κανόνας περιμένει.';

  @override
  String get renameRulesTooSlow => 'Η έκφραση αργεί πολύ: αλλάξτε την.';

  @override
  String get renameRulesNumberFrom => 'Έναρξη από';

  @override
  String get renameRulesNumberDigits => 'Ψηφία';

  @override
  String get renameRulesTwins => 'Αν δύο αρχεία θα είχαν το ίδιο όνομα';

  @override
  String get renameRulesTwinsNumber => 'Προσθήκη 2, 3…';

  @override
  String get renameRulesTwinsLeave => 'Να μείνει το παλιό όνομα';

  @override
  String get renameRulesTwinNumbered => 'Το όνομα υπάρχει: με αριθμό';

  @override
  String get renameRulesTwinLeft => 'Το όνομα υπάρχει: μένει ως έχει';

  @override
  String renameRulesLinksFollow(int count) =>
      'Σύνδεσμοι που θα ακολουθήσουν: $count';

  @override
  String get renameRulesNothing => 'Κανένα όνομα δεν αλλάζει';

  @override
  String renameRulesDone(int count) => 'Μετονομάστηκαν: $count';

  @override
  String get renameRulesUndoAll => 'Αναίρεση όλων';

  @override
  String get renameRulesUndone => 'Τα ονόματα είναι πάλι όπως πριν.';

  @override
  String get renameRulesRules => 'Κανόνες';

  @override
  String get renameRulesExample => 'Από ένα παράδειγμα';

  @override
  String get renameRulesExampleHint =>
      'Γράψτε ένα όνομα όπως το θέλετε: το Niman βρίσκει τους κανόνες '
      'που το δίνουν.';

  @override
  String get renameRulesExampleAnother => 'Άλλο ένα παράδειγμα';

  @override
  String get renameRulesExampleFound => 'Κανόνες που βρέθηκαν';

  @override
  String get renameRulesExampleNone =>
      'Κανένας κανόνας δεν δίνει αυτό το όνομα: ισχύει μόνο για αυτό το '
      'αρχείο.';

  @override
  String get renameRulesExampleEdit => 'Επεξεργασία των κανόνων';

  @override
  String get renameRulesEmpty =>
      'Κανένας κανόνας: επιλέξτε συνταγή ή προσθέστε έναν.';

  // The sync server and the encryption on the device.
  @override
  String get srvBackend => 'Διακομιστής Niman';
  @override
  String get srvPreview =>
      'Ο διακομιστής Niman είναι νέος: λειτουργεί, αλλά δοκιμάζεται ακόμη. Τα '
      'αρχεία σας μένουν όπως πάντα σε κάθε συσκευή· κρατήστε ένα αντίγραφο '
      'ασφαλείας.';
  @override
  String get srvAddress => 'Διεύθυνση ή σύνδεσμος';
  @override
  String get srvAddressAbout =>
      'Η διεύθυνση του δικού σας διακομιστή ή ένας σύνδεσμος που σας έδωσαν: '
      'μια πρόσκληση ή ένας που φτιάξατε σε άλλη συσκευή σας.';
  @override
  String get srvContinue => 'Συνέχεια';
  @override
  String get srvSetupAbout =>
      'Αυτός ο διακομιστής είναι νέος. Όταν ξεκίνησε, εμφάνισε έναν κωδικό '
      'ρύθμισης: όποιος τον εισαγάγει γίνεται ιδιοκτήτης του διακομιστή.';
  @override
  String get srvSetupCode => 'Κωδικός ρύθμισης';
  @override
  String get srvYourName => 'Το όνομά σας, όπως το βλέπουν οι άλλοι';
  @override
  String get srvRecoverAbout =>
      'Αυτός ο διακομιστής χρησιμοποιείται ήδη. Για να μπείτε με αυτή τη '
      'συσκευή, φτιάξτε έναν σύνδεσμο σε άλλη συσκευή σας (Συγχρονισμός, «Οι '
      'συσκευές σας», «Προσθήκη συσκευής») ή εισαγάγετε εδώ τον κωδικό '
      'ανάκτησης.';
  @override
  String srvInvited(String from, String title) =>
      '$from: κοινή χρήση του «$title» μαζί σας';
  @override
  String get srvJoinMerges =>
      'Ό,τι υπάρχει σε αυτή τη βιβλιοθήκη και ό,τι υπάρχει στον διακομιστή '
      'γίνονται ένα. Δεν διαγράφεται τίποτα: όπου ένα αρχείο διαφέρει, '
      'επιλέγετε εσείς.';
  @override
  String get srvChooseLibrary => 'Ποια βιβλιοθήκη';
  @override
  String get srvNewLibrary => 'Αυτή η βιβλιοθήκη, νέα στον διακομιστή';
  @override
  String srvCopiedLibrary(String path) =>
      'Ένα αντίγραφο της βιβλιοθήκης όπως ήταν: $path';
  @override
  String get srvRecoveryTitle => 'Κωδικός ανάκτησης';
  @override
  String get srvRecoveryBody =>
      'Οι σημειώσεις σας είναι κρυπτογραφημένες και ο διακομιστής δεν μπορεί '
      'να τις ανοίξει. Αν χάσετε όλες τις συσκευές σας, αυτός ο κωδικός είναι '
      'ο μόνος τρόπος επιστροφής. Γράψτε τον σε χαρτί· όποιος τον έχει μπορεί '
      'να διαβάσει τα πάντα.';
  @override
  String get srvRecoveryKept => 'Τον έγραψα';
  @override
  String get srvRecoveryAbout =>
      'Ο μόνος τρόπος επιστροφής αν χάσετε όλες τις συσκευές σας';
  @override
  String get srvRecoveryMissing =>
      'Δεν έχει γραφτεί ακόμη: χωρίς αυτόν, αν χάσετε τις συσκευές σας χάνετε '
      'και ό,τι υπάρχει στον διακομιστή';
  @override
  String get srvLinkQr => 'Ο σύνδεσμος ως κωδικός QR';
  @override
  String get srvRoleOwner => 'Ιδιοκτήτης';
  @override
  String get srvRoleOwnerAbout =>
      'Διαβάζει, γράφει και αποφασίζει ποιος άλλος συμμετέχει';
  @override
  String get srvRoleEditor => 'Μπορεί να γράφει';
  @override
  String get srvRoleEditorAbout => 'Διαβάζει και αλλάζει τα πάντα';
  @override
  String get srvRoleReader => 'Μπορεί να διαβάζει';
  @override
  String get srvRoleReaderAbout => 'Διαβάζει και δεν μπορεί να αλλάξει τίποτα';
  @override
  String get srvPeople => 'Άτομα';
  @override
  String srvYou(String name) => '$name (εσείς)';
  @override
  String get srvThroughLibrary => 'από τη βιβλιοθήκη';
  @override
  String get srvInvite => 'Πρόσκληση ατόμου';
  @override
  String get srvInviteAbout =>
      'Ένας σύνδεσμος για ένα άτομο, ισχύει τρεις ημέρες';
  @override
  String get srvInviteRole => 'Τι μπορεί να κάνει;';
  @override
  String srvInviteTitle(String title) => 'Πρόσκληση στο «$title»';
  @override
  String get srvInviteBody =>
      'Στείλτε αυτόν τον σύνδεσμο σε ένα άτομο: λειτουργεί μία φορά, μέσα σε '
      'τρεις ημέρες. Επικολλάται στο Niman, στο Συγχρονισμός, Διακομιστής '
      'Niman.';
  @override
  String get srvChangeRole => 'Αλλαγή του τι μπορεί να κάνει';
  @override
  String srvRemovePersonTitle(String name) => 'Αφαίρεση: $name;';
  @override
  String get srvRemovePersonBody =>
      'Από τώρα δεν λαμβάνει τίποτα νέο. Ό,τι έχει ήδη στις συσκευές του '
      'μένει εκεί.';
  @override
  String get srvLeave => 'Αποχώρηση από αυτή τη βιβλιοθήκη';
  @override
  String get srvLeaveAbout =>
      'Σταματά να συγχρονίζεται με αυτή τη συσκευή. Τα αρχεία σας εδώ μένουν.';
  @override
  String get srvDevices => 'Οι συσκευές σας';
  @override
  String get srvDevicesAbout => 'Προσθέστε άλλη ή αφαιρέστε μία που χάσατε';
  @override
  String get srvThisDevice => 'Αυτή η συσκευή';
  @override
  String get srvUnnamedDevice => 'Μια συσκευή χωρίς όνομα';
  @override
  String srvSeen(String when) => 'Τελευταία φορά εδώ: $when';
  @override
  String get srvAddDevice => 'Προσθήκη συσκευής';
  @override
  String get srvAddDeviceAbout =>
      'Ένας σύνδεσμος για άλλη συσκευή σας, ισχύει μισή ώρα';
  @override
  String get srvAddDeviceBody =>
      'Ανοίξτε το Niman στην άλλη συσκευή, στο Συγχρονισμός, Διακομιστής '
      'Niman, και επικολλήστε αυτόν τον σύνδεσμο ή στρέψτε την κάμερα προς '
      'αυτόν. Δίνει πρόσβαση σε ό,τι έχετε στον διακομιστή: μην τον στείλετε '
      'σε κανέναν.';
  @override
  String get srvRemoveDevice => 'Αφαίρεση αυτής της συσκευής';
  @override
  String get srvRemoveDeviceBody =>
      'Δεν μπορεί πια να συγχρονιστεί και τα κλειδιά σας αλλάζουν. Παίρνετε '
      'νέο κωδικό ανάκτησης: ο παλιός παύει να ισχύει.';
  @override
  String get srvConnected => 'Συνδεδεμένο';
  @override
  String get srvNotConnected => 'Χωρίς σύνδεση';
  @override
  String get srvSharedFolder => 'Κοινόχρηστος φάκελος';
  @override
  String get srvSharedNote => 'Κοινόχρηστη σημείωση';
  @override
  String get srvShareAction => 'Κοινή χρήση…';
  @override
  String get srvShare => 'Κοινή χρήση';
  @override
  String srvShareTitle(String name) => 'Κοινή χρήση του «$name»;';
  @override
  String get srvShareFolderBody =>
      'Μένει εκεί που είναι στη βιβλιοθήκη σας, με όλα όσα περιέχει. Έπειτα '
      'προσκαλείτε άτομα, το καθένα για ανάγνωση ή για εγγραφή.';
  @override
  String get srvShareNoteBody =>
      'Μένει εκεί που είναι στη βιβλιοθήκη σας, και οι εικόνες που δείχνει '
      'πηγαίνουν μαζί της. Έπειτα προσκαλείτε άτομα, το καθένα για ανάγνωση ή '
      'για εγγραφή.';
  @override
  String get srvUnshare => 'Διακοπή κοινής χρήσης';
  @override
  String get srvUnshareAbout =>
      'Όλοι οι άλλοι χάνουν την πρόσβαση· ό,τι έχουν ήδη στις συσκευές τους '
      'μένει εκεί. Στη βιβλιοθήκη σας δεν αλλάζει τίποτα.';
  @override
  String get srvPage => 'Η σελίδα του διακομιστή';
  @override
  String get srvPageAbout =>
      'Κατάσταση, στατιστικά και ρυθμίσεις του διακομιστή, στο πρόγραμμα '
      'περιήγησης';
  @override
  String get srvLiveTitle => 'Γράψιμο μαζί ζωντανά';
  @override
  String get srvLiveAbout =>
      'Όταν μια σημείωση είναι ανοιχτή σε δύο μέρη, ο καθένας βλέπει τα '
      'γράμματα και τον δρομέα του άλλου';
  @override
  String srvLiveWith(String names) => 'Εδώ τώρα: $names';
  @override
  String get srvReadOnly =>
      'Μπορείτε να διαβάσετε αυτή τη σημείωση, όχι να την αλλάξετε';
  @override
  String get srvPlainTitle => 'Αναγνώσιμο αντίγραφο στον διακομιστή';
  @override
  String get srvPlainAbout =>
      'Ο διακομιστής γράφει τα αρχεία και σε έναν φάκελο, για άνοιγμα και '
      'αντίγραφα ασφαλείας. Όποιος διαχειρίζεται τον διακομιστή μπορεί να τα '
      'διαβάσει.';
  @override
  String get srvPlainOff =>
      'Ο φάκελος διαγράφεται από τον διακομιστή και η βιβλιοθήκη παίρνει νέο '
      'κλειδί.';
  @override
  String get srvVersions => 'Στον διακομιστή';
  @override
  String get srvVersionsAbout => 'Εκδόσεις από κάθε συσκευή';
  @override
  String get srvDeleted => 'Διαγραμμένα στον διακομιστή';
  @override
  String get srvDeletedAbout =>
      'Αρχεία που διαγράφηκαν από οποιαδήποτε συσκευή, για να τα πάρετε πίσω';
  @override
  String srvRestored(String path) => 'Επαναφέρθηκε: $path';
  @override
  String get srvEraseBody =>
      'Το αρχείο και όλες οι εκδόσεις του διαγράφονται από τον διακομιστή και '
      'κανείς δεν μπορεί να τα πάρει πίσω.';
  @override
  String get srvNothing => 'Τίποτα εδώ';
  @override
  String get srvErrorOffline => 'Ο διακομιστής δεν απαντά.';
  @override
  String get srvErrorNoAccount =>
      'Ο διακομιστής δεν γνωρίζει αυτή τη συσκευή ή δεν τη γνωρίζει πια.';
  @override
  String get srvErrorLinkGone =>
      'Αυτός ο σύνδεσμος έχει ήδη χρησιμοποιηθεί ή είναι πολύ παλιός. Ζητήστε '
      'άλλον.';
  @override
  String get srvErrorWrongCode =>
      'Αυτός ο κωδικός δεν ισχύει ή δεν ισχύει πια.';
  @override
  String get srvErrorWrongRecovery =>
      'Αυτός δεν είναι κωδικός ανάκτησης αυτού του διακομιστή.';
  @override
  String get srvErrorAlreadySetUp => 'Αυτός ο διακομιστής έχει ήδη ιδιοκτήτη.';
  @override
  String get srvErrorAlreadyIn => 'Είστε ήδη μέσα.';
  @override
  String get srvErrorLastOwner =>
      'Πρέπει να υπάρχει τουλάχιστον ένας ιδιοκτήτης. Κάντε πρώτα ιδιοκτήτη '
      'κάποιον άλλον.';
  @override
  String get srvErrorCreating =>
      'Σε αυτόν τον διακομιστή μόνο ο ιδιοκτήτης μπορεί να προσθέτει '
      'βιβλιοθήκες. Ζητήστε πρόσκληση.';
  @override
  String get srvErrorFull => 'Η βιβλιοθήκη δεν έχει άλλο χώρο στον διακομιστή.';
  @override
  String get srvErrorSharedAlready =>
      'Κάτι μέσα της είναι ήδη κοινόχρηστο. Σταματήστε πρώτα την κοινή χρήση '
      'του.';
  @override
  String get srvErrorRights => 'Δεν μπορείτε να το κάνετε αυτό εδώ.';
  @override
  String get srvErrorVersion =>
      'Οι εκδόσεις της εφαρμογής και του διακομιστή απέχουν πολύ. Ενημερώστε '
      'την παλαιότερη.';
  @override
  String get srvErrorNotAServer =>
      'Δεν υπάρχει διακομιστής Niman σε αυτή τη διεύθυνση.';
  @override
  String srvErrorOther(String why) => 'Δεν πέτυχε: $why';
  @override
  String get sealTitle => 'Κρυπτογράφηση σε αυτή τη συσκευή';
  @override
  String get sealAbout =>
      'Τα αρχεία αυτής της βιβλιοθήκης είναι κρυπτογραφημένα σε αυτή τη '
      'συσκευή και μόνο το Niman τα ανοίγει, με κωδικό πρόσβασης.';
  @override
  String get sealAboutOthers =>
      'Άλλα προγράμματα δεν μπορούν πια να τα ανοίξουν εδώ, ενώ τα ονόματα '
      'αρχείων και φακέλων εξακολουθούν να διαβάζονται. Οι άλλες συσκευές σας '
      'και ο διακομιστής δεν αλλάζουν.';
  @override
  String get sealAboutForget =>
      'Χωρίς τον κωδικό πρόσβασης κανείς δεν μπορεί να ανοίξει ξανά αυτά τα '
      'αρχεία. Γράψτε τον.';
  @override
  String get sealAboutLess =>
      'Τα γραφικά στοιχεία δεν δείχνουν τίποτα από αυτή τη βιβλιοθήκη και οι '
      'υπενθυμίσεις δεν λένε τι αφορούν.';
  @override
  String get sealAgain => 'Ο κωδικός πρόσβασης ξανά';
  @override
  String get sealDiffer => 'Οι δύο κωδικοί πρόσβασης δεν είναι ίδιοι.';
  @override
  String get sealShort => 'Χρησιμοποιήστε τουλάχιστον 8 χαρακτήρες.';
  @override
  String get sealWrong => 'Αυτός δεν είναι ο κωδικός πρόσβασης.';
  @override
  String get sealKeep => 'Άνοιγμα χωρίς ερώτηση σε αυτή τη συσκευή';
  @override
  String get sealKeepAbout =>
      'Το κλειδί το φυλάει το σύστημα. Όποιος μπορεί να χρησιμοποιήσει αυτή '
      'τη συσκευή μπορεί να ανοίξει τη βιβλιοθήκη.';
  @override
  String get sealStart => 'Κρυπτογράφηση της βιβλιοθήκης';
  @override
  String get sealWorking => 'Κρυπτογράφηση των αρχείων';
  @override
  String get sealOpening => 'Αφαίρεση της κρυπτογράφησης';
  @override
  String get sealWait =>
      'Αφήστε το Niman ανοιχτό. Αν διακοπεί, δεν χάνεται τίποτα: συνεχίζει '
      'την επόμενη φορά που θα ανοίξει η βιβλιοθήκη.';
  @override
  String sealProgress(String done, String all) => '$done από $all αρχεία';
  @override
  String get sealDone => 'Η βιβλιοθήκη είναι κρυπτογραφημένη.';
  @override
  String get sealUndone => 'Η βιβλιοθήκη δεν είναι πια κρυπτογραφημένη.';
  @override
  String sealLeft(String files) =>
      'Αυτά τα αρχεία δεν μπόρεσαν να αλλάξουν και είναι όπως ήταν: $files';
  @override
  String sealAsk(String name) => '«$name»: κρυπτογραφημένη';
  @override
  String get sealOthers => 'Άλλες βιβλιοθήκες';
  @override
  String get sealLock => 'Κλείδωμα τώρα';
  @override
  String get sealLockAbout =>
      'Κλείνει τη βιβλιοθήκη και ζητά τον κωδικό πρόσβασης την επόμενη φορά';
  @override
  String get sealChange => 'Αλλαγή κωδικού πρόσβασης';
  @override
  String get sealNew => 'Νέος κωδικός πρόσβασης';
  @override
  String get sealChanged => 'Ο κωδικός πρόσβασης άλλαξε.';
  @override
  String get sealStop => 'Αφαίρεση της κρυπτογράφησης';
  @override
  String get sealStopAbout =>
      'Όποιος μπορεί να χρησιμοποιήσει αυτή τη συσκευή θα μπορεί ξανά να '
      'διαβάσει τα αρχεία.';
  @override
  String get sealReminder => 'Μια υπενθύμιση';
  @override
  String get sealReminderAbout => 'Ανοίξτε το Niman για να τη διαβάσετε.';
  @override
  String get sealCopied =>
      'Αυτό είναι ένα αναγνώσιμο αντίγραφο: ό,τι αλλάξετε σε αυτό δεν '
      'επιστρέφει στη βιβλιοθήκη.';
  @override
  String srvOutside(String files) =>
      'Οι σημειώσεις του δείχνουν αρχεία που δεν είναι μέσα του: $files. Όσοι '
      'τον μοιράζονται δεν θα τα έβλεπαν.';
  @override
  String get srvBringIn => 'Μετακίνησή τους μέσα του και κοινή χρήση';
  @override
  String get srvShareWithout => 'Κοινή χρήση χωρίς αυτά';
  @override
  String srvMoveIn(String folder) =>
      'Το «$folder» είναι κοινόχρηστο: όλοι όσοι είναι μέσα θα δουν ό,τι '
      'μετακινήσετε εκεί.';
  @override
  String srvMoveOut(String folder) =>
      'Το «$folder» είναι κοινόχρηστο: ό,τι βγάλετε από αυτό εξαφανίζεται για '
      'όσους το μοιράζεστε.';
  // End of the sync server.
}
