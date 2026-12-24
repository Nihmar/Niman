/// What a note's export file goes through (#24): the printer, the EPUB
/// builder and the two system dialogs — handed to each flow that makes one,
/// so a test answers for them and the shell wires them once.
library;

import 'package:niman/src/convert/page_epub_export.dart';
import 'package:niman/src/export/export_files.dart';
import 'package:niman/src/export/pdf_printer.dart';

/// The seams an export of one note goes through.
final class ExportSeams {
  /// Exports through these; [wide] says whether the window is wide.
  const new({
    required this.pdfPrinter,
    required this.epubExport,
    required this.saveExportFile,
    required this.pickExportFolder,
    required this.wide,
    this.pageEpub,
  });

  /// Prints a page to PDF with a browser engine, when there is one.
  final PdfPrinter pdfPrinter;

  /// Builds a note's EPUB.
  final EpubNoteExport epubExport;

  /// Saves one exported file where the user picks.
  final SaveExportFile saveExportFile;

  /// Picks the folder a folder's export is written into.
  final PickExportFolder pickExportFolder;

  /// Whether the window is wide: a dialog asks there, a sheet on a phone.
  final bool Function() wide;

  /// Builds a web page directly into its EPUB in one worker; null keeps the
  /// generic note-then-EPUB path, for a test's fake EPUB seam.
  final PageEpubExport? pageEpub;
}
