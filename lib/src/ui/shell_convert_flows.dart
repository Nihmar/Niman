/// What the shell converts and exports with (#1548): the one Convert, which
/// replaced the exports of a note, a folder and the library and the
/// conversions of a book and a web page, and the slides' own PDF export. The
/// shell only wires them in.
library;

import 'package:niman/src/convert/convert_fence_sources.dart';
import 'package:niman/src/core/background_work.dart';
import 'package:niman/src/export/export_files.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/links/resolver.dart';
import 'package:niman/src/ui/convert/convert_flow.dart';
import 'package:niman/src/ui/export_seams.dart';
import 'package:niman/src/ui/settings_convert.dart';
import 'package:niman/src/ui/slides_pdf_flow.dart';

/// The shell's Convert and Export slides as PDF.
final class ShellConvertFlows {
  /// Flows over [controller]'s library, through the printer, the book builder
  /// and the dialogs of [seams].
  new({
    required this.controller,
    required this.seams,
    required Future<void> Function(Future<void> Function() action) guard,
    required Future<void> Function() saveOpen,
    required Future<String?> Function() pdfEngineLookup,
    required EpubMetadataLookup epubMetadataProblem,
    required LinkSource? Function() linkSource,
    required ConvertFenceSources fences,
    required void Function(String folder) reveal,
    required void Function(String note) open,
  }) : convert = ConvertFlow(
         session: controller,
         seams: seams,
         guard: guard,
         saveOpen: saveOpen,
         pdfEngineLookup: pdfEngineLookup,
         epubMetadataProblem: epubMetadataProblem,
         linkSource: linkSource,
         fences: fences,
         reveal: reveal,
         open: open,
         background: BackgroundWork.ofPlatform,
       ),
       slides = SlidesPdfFlow(
         session: controller,
         seams: seams,
         guard: guard,
         saveOpen: saveOpen,
         linkSource: linkSource,
         fences: fences,
         reveal: reveal,
       );

  /// The open library.
  final LibrarySession controller;

  /// What a file goes through: the printer, the book builder, the dialogs.
  final ExportSeams seams;

  /// What Settings starts: converting the note on screen, [shownNote], and
  /// the library, and picking a book or a web page to convert.
  SettingsConvert settings(String? Function() shownNote) => SettingsConvert(
    shownNote: shownNote,
    convertNote: (context) async {
      final path = shownNote();
      if (path != null) {
        await convert.convertPicks(context, [(path: path, isDir: false)]);
      }
    },
    convertLibrary: (context) =>
        convert.convertPicks(context, [(path: '', isDir: true)]),
    pickAndConvert: convert.pickAndConvert,
  );

  /// Convert…, for every source.
  final ConvertFlow convert;

  /// Export slides as PDF.
  final SlidesPdfFlow slides;
}
