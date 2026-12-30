/// Reading one file of the shelf into the parts of the books' index (#1510).
///
/// A PDF is read page by page through pdfium, an EPUB on an isolate of its
/// own, and the text of both is made into the index's columns off the UI
/// isolate: the page texts of a PDF go in chunks. What the reading says of the
/// file is one of three things: its parts, [BookBusy] (it cannot be read now:
/// it changed, it is held, the queue was stopped — nothing is recorded and it
/// is tried again) and [BookUnreadable] (it cannot be read at all: recorded,
/// and not tried again until the file changes).
library;

import 'dart:async';
import 'dart:io';
import 'dart:isolate';

import 'package:niman/src/core/run_apart.dart';
import 'package:niman/src/search/books/book_columns.dart';
import 'package:niman/src/search/books/book_store.dart';
import 'package:niman/src/search/books/epub_parts.dart';
import 'package:niman/src/search/books/pdf_parts.dart';
import 'package:niman/src/search/tokens/stem_language.dart';
import 'package:path/path.dart' as p;
import 'package:pdfrx/pdfrx.dart' show PdfException, PdfPasswordException;

/// A file that cannot be read now but may be later: nothing is recorded.
final class BookBusy implements Exception {
  /// Busy for [why].
  const new(this.why);

  /// What kept the file from being read.
  final String why;

  @override
  String toString() => 'BookBusy($why)';
}

/// A file that cannot be read at all: damaged, protected, not what its name
/// says.
final class BookUnreadable implements Exception {
  /// Unreadable for [why].
  const new(this.why);

  /// What is wrong with the file.
  final String why;

  @override
  String toString() => 'BookUnreadable($why)';
}

/// pdfium's error codes (`FPDF_ERR_*`) for a file that cannot be read at all:
/// a format it does not know, a password, a security handler it lacks.
const Set<int> _pdfUnreadableCodes = {3, 4, 5};

/// What a failure of pdfium or of the read of a PDF says of the file.
///
/// pdfium reports every open error as a [PdfException]; only its code says
/// which. A damaged, protected or not-a-PDF file is unreadable, and stays
/// recorded as such until it changes. The file error (a file another program
/// holds, one a cloud has not brought here yet), an error the code does not
/// name and any other failure — pdfium that cannot start, an isolate that
/// cannot be spawned — say nothing of the file: it is busy, and is tried
/// again.
Exception pdfFault(Object error) => switch (error) {
  final BookBusy busy => busy,
  final BookUnreadable bad => bad,
  PdfPasswordException() => BookUnreadable('$error'),
  PdfException(:final errorCode?)
      when _pdfUnreadableCodes.contains(errorCode) =>
    BookUnreadable('$error'),
  _ => BookBusy('$error'),
};

/// What a failure of the read of an EPUB says of the book.
///
/// A file that cannot be opened, an isolate that cannot be started and one
/// that ran out of memory say nothing of the book: it is busy. What the
/// parse of the zip and its XML refuses — not a book, protected, a broken
/// archive — is the book's own, and is unreadable.
Exception epubFault(Object error) => switch (error) {
  final BookBusy busy => busy,
  final BookUnreadable bad => bad,
  FileSystemException() ||
  IsolateSpawnException() ||
  RemoteError() ||
  OutOfMemoryError() => BookBusy('$error'),
  _ => BookUnreadable('$error'),
};

/// How many pages of a PDF are made into columns at a time, on an isolate.
const int pdfChunkPages = 24;

/// Reads the files of the shelf.
final class BookReader {
  /// A reader of the library at [root]; an EPUB the reader has opened is taken
  /// from [cacheDir]'s cache, and pdfium is started with [startPdfium].
  new({
    required this.root,
    required this.cacheDir,
    required this.startPdfium,
    this.chunkPages = pdfChunkPages,
  });

  /// The library's root, absolute.
  final String root;

  /// Where the converted EPUBs are kept (`epubCacheDir`).
  final Future<String> Function() cacheDir;

  /// Starts pdfium.
  final PdfiumStarter startPdfium;

  /// How many pages of a PDF go to an isolate at a time.
  final int chunkPages;

  /// Reads [job] with the stemmers of the [library]'s languages; [stopped]
  /// ends the read between two pages, as [BookBusy].
  Future<BookExtract> read(
    BookJob job,
    Set<StemLanguage> library, {
    bool Function()? stopped,
  }) async {
    final abs = p.join(root, job.path);
    await _unchanged(abs, job);
    final extract = switch (p.extension(job.path).toLowerCase()) {
      '.pdf' => await _pdf(abs, library, stopped ?? () => false),
      '.epub' => await _epub(abs, library),
      _ => throw const BookUnreadable('not a PDF or an EPUB'),
    };
    // The file may have changed while it was read: what was read is then
    // part of one and part of the other.
    await _unchanged(abs, job);
    return extract;
  }

  Future<void> _unchanged(String abs, BookJob job) async {
    final FileStat stat;
    try {
      stat = await File(abs).stat();
    } on FileSystemException catch (e) {
      throw BookBusy(e.message);
    }
    if (stat.type != FileSystemEntityType.file) {
      throw const BookBusy('the file is gone');
    }
    if (stat.size != job.size ||
        stat.modified.millisecondsSinceEpoch ~/ 1000 != job.modified) {
      throw const BookBusy('the file changed');
    }
  }

  Future<BookExtract> _epub(String abs, Set<StemLanguage> library) async {
    // Where the reader keeps its conversions, which is only read from here;
    // without one the book is converted.
    var cache = '';
    try {
      cache = await cacheDir();
    } on Object {
      // No cache folder on this platform now: nothing to reuse.
    }
    try {
      final read = await runApart(() {
        final book = readEpubPartsHere(abs, cache);
        final stemmers = bookStemmers(book.language, library);
        return (
          title: book.title,
          language: book.language,
          rows: [
            for (final part in book.parts)
              bookPartRow(
                place: part.place,
                label: part.label,
                text: part.text,
                stemmers: stemmers,
              ),
          ],
        );
      });
      return BookExtract(
        parts: read.rows,
        title: read.title,
        language: read.language,
        signature: BookStore.expectedStems(read.language, library),
      );
    } on Object catch (e) {
      throw epubFault(e);
    }
  }

  Future<BookExtract> _pdf(
    String abs,
    Set<StemLanguage> library,
    bool Function() stopped,
  ) async {
    final PdfTexts texts;
    try {
      texts = await PdfTexts.open(abs, start: startPdfium);
    } on Object catch (e) {
      throw pdfFault(e);
    }
    final rows = <BookPartRow>[];
    try {
      final pending = <BookPartText>[];
      Future<void> flush() async {
        if (pending.isEmpty) return;
        final chunk = List.of(pending);
        pending.clear();
        rows.addAll(await _rows(chunk, library));
      }

      for (var page = 1; page <= texts.pageCount; page++) {
        if (stopped()) throw const BookBusy('stopped');
        final text = await texts.pageText(page);
        if (text.trim().isEmpty) continue;
        pending.add((place: pdfPagePlace(page), label: '$page', text: text));
        if (pending.length >= chunkPages) await flush();
      }
      await flush();
    } on BookBusy {
      rethrow;
    } on Object catch (e) {
      throw pdfFault(e);
    } finally {
      await texts.close();
    }
    return BookExtract(
      parts: rows,
      signature: BookStore.expectedStems(null, library),
    );
  }

  static Future<List<BookPartRow>> _rows(
    List<BookPartText> parts,
    Set<StemLanguage> library,
  ) => runApart(() {
    final stemmers = bookStemmers(null, library);
    return [
      for (final part in parts)
        bookPartRow(
          place: part.place,
          label: part.label,
          text: part.text,
          stemmers: stemmers,
        ),
    ];
  });
}
