/// What the rules of a rename are called, and say, in the app's language.
library;

import 'package:niman/src/rename/rename_date.dart';
import 'package:niman/src/rename/rename_recipe.dart';
import 'package:niman/src/rename/rename_rule.dart';
import 'package:niman/src/ui/strings.dart';

/// A rule of each kind, as it is when it is added.
const List<RenameRule> newRenameRules = [
  CleanRule(),
  DateRule(),
  CaseRule(RenameCase.sentence),
  FindRule(),
  NumberRule(),
  TemplateRule('{date} {name}'),
];

/// What [rule] is called.
String renameRuleName(RenameRule rule) => switch (rule) {
  CleanRule() => AppStrings.renameRulesRuleClean,
  DateRule() => AppStrings.renameRulesRuleDate,
  CaseRule() => AppStrings.renameRulesRuleCase,
  FindRule() => AppStrings.shortcutReplace,
  NumberRule() => AppStrings.renameRulesRuleNumber,
  TemplateRule() => AppStrings.homeActionTemplate,
};

/// What [rule] does, in a line.
String renameRuleSays(RenameRule rule) => switch (rule) {
  CleanRule(:final underscores, :final spaces, :final copies, :final accents) =>
    [
      if (underscores) AppStrings.renameRulesCleanUnderscores,
      if (spaces) AppStrings.renameRulesCleanSpaces,
      if (copies) AppStrings.renameRulesCleanCopies,
      if (accents) AppStrings.renameRulesCleanAccents,
    ].join(', '),
  DateRule(format: RenameDateFormat.none) => AppStrings.renameRulesDateNone,
  DateRule(:final format, :final place) =>
    '${renameDateFormatName(format)} · ${renamePlaceName(place)}',
  CaseRule(:final letters) => renameCaseName(letters),
  FindRule(:final find, :final replace) =>
    find.isEmpty ? '' : '“$find” → “$replace”',
  NumberRule(:final from, :final digits, :final place) =>
    '${'$from'.padLeft(digits, '0')} · ${renamePlaceName(place)}',
  TemplateRule(:final template) => template,
};

/// A date written as [format].
String renameDateFormatName(RenameDateFormat format) =>
    format == RenameDateFormat.none
    ? AppStrings.renameRulesDateNone
    : format.write(DateTime.utc(2024, 3, 12));

/// Where [place] is.
String renamePlaceName(RenamePlace place) => switch (place) {
  RenamePlace.start => AppStrings.renameRulesPlaceStart,
  RenamePlace.end => AppStrings.renameRulesPlaceEnd,
  RenamePlace.stay => AppStrings.renameRulesPlaceStay,
};

/// What [letters] look like.
String renameCaseName(RenameCase letters) => switch (letters) {
  RenameCase.sentence => AppStrings.renameRulesCaseSentence,
  RenameCase.title => AppStrings.renameRulesCaseTitle,
  RenameCase.lower => AppStrings.renameRulesCaseLower,
  RenameCase.upper => AppStrings.renameRulesCaseUpper,
};

/// What [recipe] is called.
String builtInRecipeName(BuiltInRecipe recipe) => switch (recipe) {
  BuiltInRecipe.dateFirst => AppStrings.renameRulesRecipeDateFirst,
  BuiltInRecipe.numbered => AppStrings.renameRulesRecipeNumbered,
  BuiltInRecipe.authorFirst => AppStrings.renameRulesRecipeAuthorFirst,
  BuiltInRecipe.empty => AppStrings.renameRulesRecipeNone,
};

/// What [token] stands for.
String renameTokenName(RenameToken token) => switch (token) {
  RenameToken.name => AppStrings.diagramBuilderName,
  RenameToken.date => AppStrings.renameRulesRuleDate,
  RenameToken.author => AppStrings.shelfAuthor,
  RenameToken.folder => AppStrings.searchFilterFolder,
  RenameToken.number => AppStrings.epubDetailsNumber,
};
