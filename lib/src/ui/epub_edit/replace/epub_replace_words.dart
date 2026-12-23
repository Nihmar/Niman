/// What the app says of a replace in the whole book (#1537).
library;

import 'package:niman/src/epub/replace/replace_refusal.dart';
import 'package:niman/src/epub/replace/replace_run.dart';
import 'package:niman/src/ui/strings.dart';

/// Why a hit was not replaced, in words.
String epubReplaceWhy(ReplaceRefusal refusal) => switch (refusal) {
  ReplaceRefusal.locked => AppStrings.epubReplaceWhyLocked,
  ReplaceRefusal.changed => AppStrings.epubReplaceWhyChanged,
  ReplaceRefusal.empties => AppStrings.epubReplaceWhyEmpties,
  ReplaceRefusal.link => AppStrings.epubReplaceWhyLink,
  ReplaceRefusal.unwritable => AppStrings.epubReplaceWhyUnwritable,
  ReplaceRefusal.unopened => AppStrings.epubReplaceWhyUnopened,
};

/// How many hits were replaced, and how many were not and why.
String epubReplaceOutcomeWords(ReplaceOutcome outcome) {
  final done = AppStrings.epubReplaceDone(outcome.replaced);
  if (outcome.left == 0) return done;
  final refused = outcome.refused.entries;
  // The count of each only where there is more than one why.
  final why = refused.length == 1
      ? epubReplaceWhy(refused.single.key)
      : [
          for (final entry in refused)
            '${epubReplaceWhy(entry.key)}: ${entry.value}',
        ].join('; ');
  final left = '${AppStrings.epubReplaceLeft(outcome.left)} ($why)';
  return outcome.replaced == 0 ? left : '$done $left';
}
