/// What a note's export file goes through (#24): the printer, the EPUB
/// builder and the two system dialogs — handed to each flow that makes one,
/// so a test answers for them and the shell wires them once.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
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
  });

  /// The seams the app's providers hold, read once from [container].
  factory fromContainer(
    ProviderContainer container, {
    required bool Function() wide,
  }) => ExportSeams(
    pdfPrinter: container.read(pdfPrinterProvider),
    epubExport: container.read(epubNoteExportProvider),
    saveExportFile: container.read(saveExportFileProvider),
    pickExportFolder: container.read(pickExportFolderProvider),
    wide: wide,
  );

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
}
