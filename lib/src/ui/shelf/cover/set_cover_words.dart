/// Why a cover could not be had or set, in words.
library;

import 'package:niman/src/capture/fetch/page_fetch.dart';
import 'package:niman/src/epub/cover/epub_cover_prepare.dart';
import 'package:niman/src/epub/cover/epub_cover_result.dart';
import 'package:niman/src/epub/edit/epub_edit_refusal.dart';
import 'package:niman/src/ui/epub_edit/epub_edit_words.dart';
import 'package:niman/src/ui/shelf/cover/cover_picture_source.dart';
import 'package:niman/src/ui/strings.dart';

/// Why the book did not take its cover.
String epubCoverFailureWords(EpubCoverFailed failed) =>
    switch (failed.problem) {
      EpubCoverProblem.unsavedChanges => AppStrings.epubCoverUnsaved,
      EpubCoverProblem.refused => epubRefusalWords(
        failed.refusal ?? EpubEditRefusal.unsupportedZip,
      ),
      EpubCoverProblem.changedOnDisk => AppStrings.epubCoverChangedOnDisk,
      EpubCoverProblem.unverified => AppStrings.epubSaveUnverified,
      EpubCoverProblem.unwritable => AppStrings.epubSaveUnwritable,
      EpubCoverProblem.unexpected => AppStrings.epubSaveUnexpected,
    };

/// Why there is no picture, for what a source threw.
String coverPictureErrorWords(Object error) => switch (error) {
  CoverSourceFailure(:final words) => words,
  EpubCoverPictureRefused(problem: EpubCoverPictureProblem.tooLarge) ||
  PageFetchException(
    failure: PageFetchFailure.tooLarge,
  ) => AppStrings.epubCoverTooLarge,
  PageFetchException(failure: PageFetchFailure.status, :final detail) =>
    AppStrings.captureFailStatus(detail),
  PageFetchException() => AppStrings.downloadFailed,
  _ => AppStrings.epubCoverNotAPicture,
};
