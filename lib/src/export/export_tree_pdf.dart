/// A folder as one PDF (#1457): its notes one after another in a single
/// page, printed once.
///
/// The page is written to disk a note at a time, so the export holds one note
/// whatever the folder's size; the engine that prints it holds them all, and
/// that is what [onePdfMaxNotes] and [onePdfMaxBytes] are for.
library;

import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:niman/src/core/process_run.dart';
import 'package:niman/src/export/export_tree_book.dart';
import 'package:niman/src/export/export_tree_pages.dart';
import 'package:niman/src/export/export_tree_printer.dart';
import 'package:niman/src/export/export_tree_whiteboards.dart';
import 'package:niman/src/export/files/convert_hold.dart';
import 'package:niman/src/export/files/convert_stop.dart';
import 'package:niman/src/export/files/export_failure.dart';
import 'package:niman/src/export/html_page.dart';
import 'package:niman/src/export/html_spans.dart';
import 'package:niman/src/export/html_text.dart';
import 'package:niman/src/export/kanban_sheet.dart';
import 'package:niman/src/export/note_html.dart';
import 'package:niman/src/export/note_html_source.dart';
import 'package:niman/src/export/paper_size.dart';
import 'package:niman/src/export/pdf_printer.dart';
import 'package:niman/src/links/link_path.dart';
import 'package:niman/src/links/parser.dart';
import 'package:path/path.dart' as p;

/// The most notes one PDF is offered for.
const int onePdfMaxNotes = 500;

/// The most the page of one PDF may weigh, its pictures not counted: a
/// browser on a computer lays out thousands of sheets, and a system WebView
/// ([systemWebView]) has a phone's memory and four minutes.
int onePdfMaxBytes({required bool systemWebView}) =>
    (systemWebView ? 6 : 24) * 1024 * 1024;

/// The notes together are more than one PDF holds.
final class TreeExportTooLarge implements Exception {
  /// Creates the failure.
  const new();

  /// What a log line reads.
  @override
  String toString() => 'The notes are too large for one PDF';
}

/// How far a combined PDF has got: [done] of [total] notes, and the note, or
/// the file, in hand.
typedef OnePdfProgress = void Function(int done, int total, String current);

/// The notes of a folder, one document.
final class ExportTreePdf {
  /// The document of [tree], called [title], printed as `TreeExport` prints
  /// a zip's pages.
  new({
    required this.tree,
    required this.title,
    required this.language,
    required this.engine,
    required this.runner,
    required this.kanban,
    required this.paper,
    required this.events,
    required this.stop,
    int? maxBytes,
  }) : maxBytes = maxBytes ?? onePdfMaxBytes(systemWebView: engine == null);

  /// The folder.
  final ExportTreeWalk tree;

  /// What the document is called: the folder's name.
  final String title;

  /// The language it says it is in.
  final String language;

  /// The browser that prints, or null for the system WebView.
  final String? engine;

  /// Runs the browser.
  final ProcessRunner? runner;

  /// Whether the Kanban feature is on.
  final bool kanban;

  /// The sheet.
  final PaperSize paper;

  /// Where what is left out, and a print, are sent.
  final SendPort events;

  /// The export's stop and its pause.
  final ConvertStop stop;

  /// The most the page may weigh.
  final int maxBytes;

  /// The place of each note in the document, from one, by its path.
  late final Map<String, int> _places = {
    for (final (i, entry) in _notes.indexed) entry.rel: i + 1,
  };
  late final List<ExportTreeEntry> _notes = ExportTreeBook.chapters(tree);

  String? _fonts;
  bool _hasBoard = false;

  /// Writes the document to [pdfPath], and answers how many notes are in it;
  /// null when it was stopped. A note that cannot be read or built is left
  /// out and reported, as a zip leaves it out.
  ///
  /// Throws a [TreeExportTooLarge] past [maxBytes].
  Future<int?> write(String pdfPath, OnePdfProgress progress) async {
    final scratch = await Directory.systemTemp.createTemp('niman-one-pdf-');
    try {
      final notes = File(p.join(scratch.path, 'notes.html'));
      final written = await _writeNotes(notes, progress);
      if (written == null || written.isEmpty) return written?.length;
      await _writePage(File(ExportTreePrinter.pageIn(scratch)), notes, written);
      progress(written.length, _notes.length, p.basename(pdfPath));
      final printed = await _print(scratch);
      if (printed == null) return null;
      await File(printed).copy(pdfPath);
      return written.length;
    } finally {
      try {
        await scratch.delete(recursive: true);
      } on FileSystemException {
        // A temp directory left behind is not the export's failure.
      }
    }
  }

  /// The notes written to [file], with their titles; null when stopped.
  Future<List<({ExportTreeEntry entry, String title})>?> _writeNotes(
    File file,
    OnePdfProgress progress,
  ) async {
    final written = <({ExportTreeEntry entry, String title})>[];
    final out = await file.open(mode: FileMode.write);
    try {
      for (final (i, entry) in _notes.indexed) {
        await holdWhilePaused(stop, events);
        if (stop.requested) return null;
        try {
          final (:title, :html) = await _section(entry);
          await out.writeFrom(utf8.encode(html));
          written.add((entry: entry, title: title));
        } on Object catch (error) {
          events.send(ExportFailure.of(entry.rel, error));
        }
        if (await out.length() > maxBytes) throw const TreeExportTooLarge();
        if (i % 8 == 0) progress(i, _notes.length, entry.rel);
      }
    } finally {
      await out.close();
    }
    return written;
  }

  /// One note as a section of the document, its ids its own.
  Future<({String title, String html})> _section(ExportTreeEntry entry) async {
    final text = ExportTreePages.readNote(entry.abs);
    final noteDir = p.dirname(entry.rel);
    final title = ExportTreePages.pageTitle(text, entry.rel);
    final drawn = await drawnWhiteboards(text, noteDir, tree, events);
    final html = NoteHtml(
      NoteHtmlSource(
        text: text,
        title: title,
        images: {
          ...ExportTreePages.imageFileUrls(text, noteDir, tree),
          for (final MapEntry(key: target, value: picture) in drawn.entries)
            target: Uri.file(picture).toString(),
        },
        links: _links(text, noteDir),
        anchors: ExportTreePages.linkAnchors(text, noteDir, tree),
        kanban: kanban,
      ),
    );
    final body = html.body();
    _fonts ??= html.fontFaces;
    _hasBoard = _hasBoard || html.boardSheet != null;
    final place = _places[entry.rel]!;
    // A note that opens with a title of its own is not given another.
    final heading = body.trimLeft().startsWith('<h1')
        ? ''
        : '<h1>${escapeHtml(title)}</h1>\n';
    return (
      title: title,
      html:
          '<section class="chapter" id="n$place">\n$heading'
          '${ownIds(body, place)}</section>\n',
    );
  }

  /// The note links of [text], to their places in this document. What is not
  /// a note of it stays as the note wrote it: one PDF has no file beside it.
  Map<String, String> _links(String text, String noteDir) {
    final out = <String, String>{};
    void add(String written, String target, [String? fragment]) {
      final note = ExportTreePages.noteIn(target, noteDir, tree);
      if (note == null) return;
      final heading = fragment == null ? '' : '#${headingAnchor(fragment)}';
      out[written] = '$_noteMark${_places[note]}$heading';
    }

    for (final link in parseLinks(text)) {
      switch (link) {
        case WikiLink(:final ref):
          add(ref.target, ref.target);
        case MarkdownLink(:final href):
          final read = LinkPaths.markdownTarget(href.trim());
          if (read == null || !ExportTreePages.isNote(read.path)) continue;
          add(href, read.path, read.fragment);
      }
    }
    return out;
  }

  /// What a link to another note is written as until [ownIds] reads it: no
  /// heading's id holds a colon.
  static const String _noteMark = '#note:';

  static final RegExp _tag = RegExp('<[a-zA-Z][^>]*>');
  static final RegExp _attribute = RegExp(
    r'''(\s(?:id|href|xlink:href)=")(#?)([^"]*)"|url\(#([^)]*)\)''',
  );
  static final RegExp _noteLink = RegExp(r'^note:(\d+)(?:#(.*))?$');

  /// [body], the note at [place], with every id it gives and every link to
  /// one made its own: two notes may have a heading, a footnote or a
  /// drawing's part of one name. Text is not touched, since a `<` in it is
  /// written `&lt;`.
  static String ownIds(String body, int place) => body.replaceAllMapped(
    _tag,
    (tag) => tag[0]!.replaceAllMapped(_attribute, (match) {
      final before = match[1];
      if (before == null) return 'url(#n$place-${match[4]})';
      final isId = before.trimLeft().startsWith('id=');
      final value = match[3]!;
      if (isId) return '${before}n$place-$value"';
      if (match[2]!.isEmpty) return match[0]!;
      final note = _noteLink.firstMatch(value);
      if (note == null) return '$before#n$place-$value"';
      final heading = note[2] ?? '';
      return '$before#n${note[1]}${heading.isEmpty ? '' : '-$heading'}"';
    }),
  );

  /// The whole page in [file]: the contents, then what [notes] holds.
  Future<void> _writePage(
    File file,
    File notes,
    List<({ExportTreeEntry entry, String title})> written,
  ) async {
    const mark = '<!--notes-->';
    final page = htmlPage(
      title: title,
      body: '${_contents(written)}$mark',
      fontFaces: _fonts,
      language: language,
      style: _style,
      // One document lies one way: a board stands up in a grid, as one with
      // too many columns for a sheet on its side always has.
      board: _hasBoard ? KanbanSheet.portrait : null,
      paper: paper,
    );
    final at = page.indexOf(mark);
    final out = file.openWrite()..write(page.substring(0, at));
    await out.addStream(notes.openRead());
    out.write(page.substring(at + mark.length));
    await out.close();
  }

  /// The first page: the document's title, and each note under the folders it
  /// is in. A printed page cannot say on which page another starts, so it
  /// links, and gives no numbers.
  String _contents(List<({ExportTreeEntry entry, String title})> written) {
    final out = StringBuffer(
      '<nav class="contents">\n<h1>${escapeHtml(title)}</h1>\n<ul>\n',
    );
    var open = const <String>[];
    for (final (:entry, :title) in written) {
      final folder = p.posix.dirname(entry.rel);
      final folders = folder == '.' ? const <String>[] : folder.split('/');
      var shared = 0;
      while (shared < open.length &&
          shared < folders.length &&
          open[shared] == folders[shared]) {
        shared++;
      }
      out.write('</ul></li>\n' * (open.length - shared));
      for (final name in folders.skip(shared)) {
        out.write('<li>${escapeHtml(name)}\n<ul>\n');
      }
      open = folders;
      out.write(
        '<li><a href="#n${_places[entry.rel]}">${escapeHtml(title)}</a></li>\n',
      );
    }
    out.write('${'</ul></li>\n' * open.length}</ul>\n</nav>\n');
    return out.toString();
  }

  static const String _style = '''
.contents ul { list-style: none; padding-left: 1.4em; margin: 0; }
.contents > ul { padding-left: 0; }
.contents > h1 { margin-top: 0; }
.contents li { margin: 0.3em 0; }
.contents a { text-decoration: none; }
.chapter { break-before: page; }
.chapter > h1:first-child { margin-top: 0; }
''';

  /// Prints the page in [scratch]; null when stopped meanwhile. A print a
  /// pause cut short is made again.
  Future<String?> _print(Directory scratch) async {
    while (true) {
      await holdWhilePaused(stop, events);
      if (stop.requested) return null;
      final pauses = stop.pauses;
      try {
        return await ExportTreePrinter.printPage(
          scratch,
          engine,
          runner,
          title,
          parent: events,
          paper: PdfPaper(paper),
          // As long as a long book takes a slow computer.
          timeout: const Duration(minutes: 10),
        );
      } on TreeExportNoEngine {
        rethrow;
      } on Object {
        if (stop.requested) return null;
        if (stop.pauses == pauses) rethrow;
      }
    }
  }
}
