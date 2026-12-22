import 'package:niman/src/capture/fetch/page_fetch.dart';
import 'package:niman/src/epub/cover/epub_cover_prepare.dart';
import 'package:niman/src/ui/shelf/cover/cover_picture_source.dart';
import 'package:niman/src/ui/strings.dart';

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
