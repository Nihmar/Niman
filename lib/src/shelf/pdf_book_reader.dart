/// What a PDF says about itself, read for the Shelf (#1522).
///
/// pdfium is not thread safe, and pdfrx runs it on one worker isolate for the
/// whole app. The read goes to that worker as a task of its own: it loads the
/// document, asks for the title and the author of its information
/// dictionary, and closes it, all there. Nothing runs pdfium on the UI
/// isolate, the worker is never suspended, and as background work the task
/// waits behind a page being rendered.
library;

import 'dart:ffi';
import 'dart:io';

import 'package:ffi/ffi.dart';
import 'package:niman/src/core/run_apart.dart';
import 'package:niman/src/core/sealed/plain_copy.dart';
import 'package:niman/src/shelf/book_details.dart';
import 'package:niman/src/shelf/book_fingerprint.dart';
import 'package:niman/src/shelf/book_read_failure.dart';
import 'package:niman/src/shelf/pdf_metadata.dart';
import 'package:pdfium_dart/pdfium_dart.dart';
import 'package:pdfrx/pdfrx.dart';

/// Starts pdfium, as the app does before it opens a document.
typedef PdfiumStarter = Future<void> Function();

/// The app's way to start pdfium.
Future<void> startPdfium() => pdfrxFlutterInitialize();

/// What the worker answers: pdfium's error when the document did not load
/// (0 when it did), and what the information dictionary says.
typedef PdfInformation = ({int error, String? title, String? author});

/// The details of the PDF at [path] (absolute), read on pdfium's worker once
/// [start] has started it.
///
/// A PDF that wants a password has no details but its fingerprint: that is a
/// file read, with nothing to give. Throws a [BookBusy] when the file or
/// pdfium is not there to read now, and a [BookUnreadable] for a file pdfium
/// says is not a PDF it can open.
Future<BookDetails> readPdfDetails(
  String path, {
  PdfiumStarter start = startPdfium,
}) async {
  final String fingerprint;
  try {
    fingerprint = await runApart(() => bookFingerprint(path));
  } on FileSystemException catch (error) {
    throw BookBusy(error.message);
  }
  final PdfInformation information;
  try {
    await start();
    information = await Pdfrx.runAsBackgroundWork(
      () => withPlainCopy(
        path,
        (path) => PdfrxEntryFunctions.instance.compute(_informationOf, path),
      ),
    );
  } on Object catch (error) {
    // The worker did not start, or died: pdfium says nothing of the file.
    throw BookBusy('pdfium did not read it: $error');
  }
  switch (information.error) {
    case FPDF_ERR_SUCCESS:
      return BookDetails(
        title: cleanPdfTitle(information.title),
        authors: cleanPdfAuthors(information.author),
        fingerprint: fingerprint,
      );
    case FPDF_ERR_PASSWORD:
      return BookDetails(fingerprint: fingerprint);
    case FPDF_ERR_FORMAT || FPDF_ERR_SECURITY:
      throw BookUnreadable('pdfium error ${information.error}');
    default:
      // The file, a page, an unknown fault: nothing about the file itself.
      throw BookBusy('pdfium error ${information.error}');
  }
}

/// How many times a load that failed is asked for its error: pdfium keeps it
/// in thread-local storage, and the call to ask can reset it (as pdfrx's own
/// load does).
const int _loadAttempts = 3;

PDFium? _pdfium;

/// Runs on pdfium's worker.
PdfInformation _informationOf(String path) {
  final pdfium = _pdfium ??= getPdfium(modulePath: Pdfrx.pdfiumModulePath);
  return using((arena) {
    final name = path.toNativeUtf8(allocator: arena).cast<Char>();
    var error = FPDF_ERR_UNKNOWN;
    for (var attempt = 0; attempt < _loadAttempts; attempt++) {
      final document = pdfium.FPDF_LoadDocument(name, nullptr);
      if (document != nullptr) {
        try {
          return (
            error: FPDF_ERR_SUCCESS,
            title: _meta(pdfium, document, 'Title', arena),
            author: _meta(pdfium, document, 'Author', arena),
          );
        } finally {
          pdfium.FPDF_CloseDocument(document);
        }
      }
      final last = pdfium.FPDF_GetLastError();
      if (last != FPDF_ERR_SUCCESS) {
        error = last;
        break;
      }
    }
    return (error: error, title: null, author: null);
  });
}

/// The [tag] of [document]'s information dictionary, or null when it has
/// none. pdfium writes it as UTF-16LE with two zero bytes after it.
String? _meta(PDFium pdfium, FPDF_DOCUMENT document, String tag, Arena arena) {
  final key = tag.toNativeUtf8(allocator: arena).cast<Char>();
  final bytes = pdfium.FPDF_GetMetaText(document, key, nullptr, 0);
  if (bytes <= 2) return null;
  final buffer = arena<Uint8>(bytes);
  pdfium.FPDF_GetMetaText(document, key, buffer.cast(), bytes);
  return String.fromCharCodes(
    buffer.cast<Uint16>().asTypedList(bytes ~/ 2 - 1),
  );
}
