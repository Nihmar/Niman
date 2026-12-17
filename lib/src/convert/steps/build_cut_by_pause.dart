/// A file built again when a pause cut it short (#1548).
library;

import 'package:niman/src/convert/convert_step.dart';
import 'package:niman/src/export/pdf_printer.dart';

/// Runs [build], and runs it again when it failed because a pause began while
/// it was at work — the system takes the app's work away in the background —
/// once the run goes on. Any other failure is thrown; null comes back when a
/// stop frees the wait.
///
/// Only the build is tried again: writing the result is not, since the
/// system's own save dialog can send the app to the background, and a save
/// asked again for that would never end.
Future<T?> buildCutByPause<T>(
  ConvertStepHost host,
  Future<T?> Function() build, {
  required bool Function() stopped,
}) async {
  while (true) {
    final pauses = host.pauses;
    try {
      return await build();
    } on Object {
      if (stopped() || host.pauses == pauses) rethrow;
      await host.whileHeld();
      if (host.stopRequested || stopped()) return null;
    }
  }
}

/// How much of a drawn PDF is done, 0..1; null while the page count is not
/// known, as it is when an engine prints.
double? pdfPart(PdfExportProgress report) =>
    report.total > 0 ? (report.done / report.total).clamp(0.0, 1.0) : null;

/// How far a web page made a PDF is when its PDF is at [report]: the page's
/// conversion into a note was the first half of the work, the PDF is the
/// second, so the bar never goes back when it starts.
double secondHalfOf(PdfExportProgress report) =>
    0.5 + (pdfPart(report) ?? 0) / 2;
