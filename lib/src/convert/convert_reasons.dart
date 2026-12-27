/// Why a file was not converted, put in kinds (#1548): the engines say it in
/// their own words, and the report in plain ones.
library;

import 'package:niman/src/convert/convert_report.dart';
import 'package:niman/src/epub/epub_archive.dart';
import 'package:niman/src/export/export_tree_pdf.dart' show TreeExportTooLarge;
import 'package:niman/src/export/files/export_failure.dart';
import 'package:niman/src/import/html/html_convert_failures.dart';

/// The kind of [error], a book's or a page's conversion that failed.
ConvertReason reasonOfError(Object error) => switch (error) {
  EpubRefused(reason: EpubRefusal.protected) => ConvertReason.protectedBook,
  EpubRefused(reason: EpubRefusal.tooLarge) => ConvertReason.bookTooLarge,
  EpubRefused() => ConvertReason.notABook,
  HtmlRefused(reason: HtmlRefusal.tooLarge) => ConvertReason.pageTooLarge,
  HtmlRefused(reason: HtmlRefusal.unsupportedCharset) => ConvertReason.charset,
  HtmlRefused() => ConvertReason.notAPage,
  TreeExportTooLarge() => ConvertReason.pdfTooLarge,
  _ => switch (failureKind(error)) {
    ExportFailureKind.file => ConvertReason.file,
    ExportFailureKind.print => ConvertReason.print,
    ExportFailureKind.other => ConvertReason.other,
  },
};

/// The failure of the note or file the isolate of a loose conversion or a zip
/// reported.
ConvertFailure failureOf(ExportFailure failure) =>
    ConvertFailure(failure.path, switch (failure.kind) {
      ExportFailureKind.file => ConvertReason.file,
      ExportFailureKind.print => ConvertReason.print,
      ExportFailureKind.other => ConvertReason.other,
    }, detail: failure.reason);
