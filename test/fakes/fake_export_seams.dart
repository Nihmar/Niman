import 'dart:io';
import 'dart:typed_data';

import 'package:niman/src/export/export_files.dart';
import 'package:niman/src/export/export_note.dart' show ExportPayload;
import 'package:niman/src/export/pdf_printer.dart';
import 'package:niman/src/export/printed_todo_block.dart';
import 'package:niman/src/export/whiteboard_pictures.dart';
import 'package:niman/src/links/held_pictures.dart';
import 'package:niman/src/links/resolver.dart';
import 'package:niman/src/ui/export_seams.dart';

/// A printer that writes four bytes where it is told, and keeps the page it
/// was handed.
final class FakePdfPrinter implements PdfPrinter {
  new();

  /// The last page handed over; null when none was.
  String? page;

  @override
  Future<bool> get canPrint async => true;

  @override
  Future<PdfOutcome> print(
    String htmlPath,
    String pdfPath, {
    PdfPaper paper = PdfPaper.a4,
  }) async {
    page = await File(htmlPath).readAsString();
    await File(pdfPath).writeAsBytes(<int>[1, 2, 3, 4]);
    return const PdfPrinted();
  }
}

/// A book builder that answers a small book without the isolate the real
/// one typesets in, and keeps what it was asked for.
final class FakeEpubExport {
  new();

  /// The title and the library-relative path of the last note it was asked
  /// to make a book of, and the root it was asked under.
  String? title;
  String? path;
  String? root;

  /// The text of the last note.
  String? text;

  /// The seam to hand to the flow under test.
  Future<ExportPayload> call({
    required String text,
    required String title,
    required String path,
    required String root,
    required String language,
    LinkSource? linkSource,
    WhiteboardPictures? whiteboards,
    bool Function()? isCancelled,
    PrintedTodoBlocks todoBlocks = const {},
    bool kanban = false,
    HeldPictures? held,
  }) async {
    this.text = text;
    this.title = title;
    this.path = path;
    this.root = root;
    return (
      name: '$title.epub',
      bytes: Uint8List.fromList(<int>[9, 9]),
      mimeType: 'application/epub+zip',
    );
  }
}

/// Seams for a flow under test: none of them reaches a system dialog or an
/// engine unless the test hands in its own.
ExportSeams fakeExportSeams({
  PdfPrinter? printer,
  EpubNoteExport? epub,
  SaveExportFile? save,
  PickExportFolder? pick,
}) => ExportSeams(
  pdfPrinter: printer ?? FakePdfPrinter(),
  epubExport: epub ?? FakeEpubExport().call,
  saveExportFile:
      save ??
      ({
        required name,
        required bytes,
        required mimeType,
        required dialogTitle,
        initialDirectory,
      }) async => null,
  pickExportFolder:
      pick ?? ({required dialogTitle, initialDirectory}) async => null,
  wide: () => true,
);
