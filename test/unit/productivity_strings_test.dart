// The strings of the flashcards, journal, calendar and sync round (#1483,
// #1484, #1485, #1486, #1491, #1493): every language answers each of them,
// and none answers the English text.
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/core/language.dart';
import 'package:niman/src/ui/strings.dart';

void main() {
  setUp(AppLanguages.reset);
  tearDown(AppLanguages.reset);

  final probes = <String, String Function()>{
    'studyStatsTitle': () => AppStrings.studyStatsTitle,
    'studyStatsForecast': () => AppStrings.studyStatsForecast,
    'studyStatsReviewed': () => AppStrings.studyStatsReviewed,
    'studyStatsRetention': () => AppStrings.studyStatsRetention(87),
    'studyStatsStreak': () => AppStrings.studyStatsStreak(5),
    'studyStatsToday': () => AppStrings.studyStatsToday,
    'flashcardsSuspend': () => AppStrings.flashcardsSuspend,
    'flashcardsResume': () => AppStrings.flashcardsResume,
    'flashcardsBury': () => AppStrings.flashcardsBury,
    'flashcardsSuspended': () => AppStrings.flashcardsSuspended,
    'flashcardsBuried': () => AppStrings.flashcardsBuried,
    'flashcardsLeech': () => AppStrings.flashcardsLeech,
    'settingsSuspendLeeches': () => AppStrings.settingsSuspendLeeches,
    'settingsSuspendLeechesHint': () =>
        AppStrings.settingsSuspendLeechesHint(8),
    'journalStreak': () => AppStrings.journalStreak(3),
    'journalOnThisDay': () => AppStrings.journalOnThisDay,
    'journalWeeklyReview': () => AppStrings.journalWeeklyReview,
    'journalTasksDone': () => AppStrings.journalTasksDone,
    'journalWeekEmpty': () => AppStrings.journalWeekEmpty,
    'icsImportTitle': () => AppStrings.icsImportTitle,
    'icsExportTitle': () => AppStrings.icsExportTitle,
    'icsImported': () => AppStrings.icsImported(4),
    'icsDuplicates': () => AppStrings.icsDuplicates(2),
    'icsExpanded': () => AppStrings.icsExpanded(1, 30),
    'icsUnsupported': () => AppStrings.icsUnsupported(1),
    'icsSkipped': () => AppStrings.icsSkipped(1),
    'icsImportFailed': () => AppStrings.icsImportFailed,
    'icsExported': () => AppStrings.icsExported(6),
    'icsExportAll': () => AppStrings.icsExportAll,
    'icsExportRange': () => AppStrings.icsExportRange,
    'icsExportQuestion': () => AppStrings.icsExportQuestion,
    'syncBackendFolder': () => AppStrings.syncBackendFolder,
    'highlightCardsAction': () => AppStrings.highlightCardsAction,
    'highlightCardsCommand': () => AppStrings.highlightCardsCommand,
    'highlightCardsTitle': () => AppStrings.highlightCardsTitle,
    'highlightCardsCategory': () => AppStrings.highlightCardsCategory,
    'highlightCardsExisting': () => AppStrings.highlightCardsExisting,
    'highlightCardsDone': () => AppStrings.highlightCardsDone(2, 1, 'Dune'),
    'highlightCardsNotDeck': () => AppStrings.highlightCardsNotDeck,
    'highlightCardsNone': () => AppStrings.highlightCardsNone,
    'syncFolderChoose': () => AppStrings.syncFolderChoose,
    'syncFolderHint': () => AppStrings.syncFolderHint,
    'syncFolderRequired': () => AppStrings.syncFolderRequired,
  };

  test('no language answers the English text', () {
    AppLanguages.choice = AppLanguage.english;
    final english = {for (final key in probes.keys) key: probes[key]!()};
    for (final language in AppLanguages.supported) {
      if (language == AppLanguage.english) continue;
      AppLanguages.choice = language;
      for (final key in probes.keys) {
        final value = probes[key]!();
        expect(value, isNotEmpty, reason: '${language.name} $key');
        expect(value, isNot(english[key]), reason: '${language.name} $key');
      }
    }
  });

  test('a count reaches the sentence', () {
    for (final language in AppLanguages.supported) {
      AppLanguages.choice = language;
      expect(AppStrings.studyStatsRetention(87), contains('87'));
      expect(AppStrings.journalStreak(31), contains('31'));
      expect(
        AppStrings.icsExpanded(7, 99),
        allOf(contains('7'), contains('99')),
      );
    }
  });
}
