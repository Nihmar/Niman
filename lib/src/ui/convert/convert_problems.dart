/// A file that was not converted, said in plain words (#1548).
library;

import 'package:niman/src/convert/convert_report.dart';
import 'package:niman/src/ui/strings.dart';

/// What to tell a person about [failure].
String convertReasonText(ConvertFailure failure) => switch (failure.reason) {
  ConvertReason.file => AppStrings.convertReasonUnreadable,
  ConvertReason.print => AppStrings.convertReasonPrint,
  ConvertReason.protectedBook => AppStrings.epubConvertProtected,
  ConvertReason.bookTooLarge => AppStrings.epubConvertTooLarge,
  ConvertReason.notABook => AppStrings.epubConvertNotABook(failure.name),
  ConvertReason.pageTooLarge => AppStrings.htmlConvertTooLarge,
  ConvertReason.pdfTooLarge => AppStrings.convertReasonPdfTooLarge,
  ConvertReason.charset => AppStrings.htmlConvertCharset,
  ConvertReason.notAPage => AppStrings.htmlConvertUnreadable(failure.name),
  ConvertReason.other => AppStrings.convertReasonOther,
};
