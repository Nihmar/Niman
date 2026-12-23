import 'package:niman/src/epub/edit/epub_edit_refusal.dart';
import 'package:niman/src/epub/rewrite/epub_rewrite_result.dart';
import 'package:niman/src/ui/epub_edit/epub_edit_words.dart';
import 'package:niman/src/ui/strings.dart';

/// Why a book did not take a change, in words.
String bookRewriteFailureWords(EpubNotRewritten failed) =>
    switch (failed.problem) {
      EpubRewriteProblem.unsavedChanges => AppStrings.epubRewriteUnsaved,
      EpubRewriteProblem.refused => epubRefusalWords(
        failed.refusal ?? EpubEditRefusal.unsupportedZip,
      ),
      EpubRewriteProblem.changedOnDisk => AppStrings.epubRewriteChangedOnDisk,
      EpubRewriteProblem.contentsDamaged => AppStrings.epubContentsDamaged,
      EpubRewriteProblem.unverified => AppStrings.epubSaveUnverified,
      EpubRewriteProblem.unwritable => AppStrings.epubSaveUnwritable,
      EpubRewriteProblem.unexpected => AppStrings.epubSaveUnexpected,
    };
