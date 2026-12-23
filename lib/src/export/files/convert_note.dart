/// One note made into one file, on the conversion's isolate (#1547).
///
/// The note is read, what only the UI isolate knows is asked for in a single
/// message — where its pictures are, what its `todo` lists say — and the file
/// is built and written whole. One note's memory, whatever the run's size.
library;

import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:niman/src/core/process_run.dart';
import 'package:niman/src/export/epub_note_writer.dart';
import 'package:niman/src/export/epub_package.dart';
import 'package:niman/src/export/export_note.dart';
import 'package:niman/src/export/export_sources.dart';
import 'package:niman/src/export/export_tree_pages.dart';
import 'package:niman/src/export/export_tree_printer.dart';
import 'package:niman/src/export/files/convert_links.dart';
import 'package:niman/src/export/files/convert_messages.dart';
import 'package:niman/src/export/files/convert_plan.dart';
import 'package:niman/src/export/files/convert_stop.dart';
import 'package:niman/src/export/files/convert_writer.dart';
import 'package:niman/src/export/note_html_source.dart';
import 'package:niman/src/export/paper_size.dart';
import 'package:niman/src/export/picture_mime.dart';
import 'package:path/path.dart' as p;

/// The settings of a run that every note is converted with.
typedef ConvertNoteSettings = ({
  String root,
  ExportFormat format,
  String language,
  String? engine,
  ProcessRunner? runner,
  bool kanban,
  PaperSize paper,
});

/// Converts the notes of a plan, one at a time.
final class ConvertNote {
  /// A converter that writes through [_writer], asks and reports on
  /// [_events], and stops when [_stop] says so.
  new(this._settings, this._links, this._writer, this._events, this._stop);

  final ConvertNoteSettings _settings;
  final ConvertLinks _links;
  final ConvertWriter _writer;
  final SendPort _events;
  final ConvertStop _stop;

  /// The folder a PDF run prints its pages in: made with the first page.
  Directory? _scratch;

  /// Removes what the run held aside: the PDF scratch folder.
  Future<void> close() async {
    final scratch = _scratch;
    if (scratch == null) return;
    try {
      await scratch.delete(recursive: true);
    } on FileSystemException {
      // A temp folder left behind is not the run's failure.
    }
  }

  /// Converts [entry], and answers the path of the file it became.
  Future<String> convert(ConvertPlanEntry entry) async {
    final source = p.joinAll([_settings.root, ...entry.note.split('/')]);
    final format = _settings.format;
    if (format == ExportFormat.markdown) {
      // The file's bytes as they are: re-encoding the note read would not be
      // what the user has (a BOM, a byte that is not UTF-8).
      return await _writer.write(
        entry.target,
        (temp) => copyBytes(source, temp),
      );
    }
    final text = ExportTreePages.readNote(source);
    final title = ExportTreePages.pageTitle(text, entry.rel);
    final answer = await _ask(entry, text, format);
    switch (format) {
      case ExportFormat.markdown:
        throw StateError('a Markdown note is copied');
      case ExportFormat.html:
        final page = ExportTreePages.pageOf(
          _source(text, entry, title, answer, await _dataUris(answer)),
          _settings.language,
          _settings.paper,
        ).html;
        return await _writer.write(
          entry.target,
          (temp) => File(temp).writeAsString(page),
        );
      case ExportFormat.pdf:
        final built = ExportTreePages.pageOf(
          _source(text, entry, title, answer, _fileUrls(answer)),
          _settings.language,
          _settings.paper,
        );
        final scratch = _scratch ??= await _makeScratch();
        final pdf = await ExportTreePrinter.printTo(
          scratch,
          _settings.engine,
          _settings.runner,
          built.html,
          entry.note,
          parent: _events,
          // Each note on the sheet of its own (#1170).
          paper: built.paper,
        );
        return await _writer.write(
          entry.target,
          (temp) => copyBytes(pdf, temp),
        );
      case ExportFormat.epub:
        return await _writer.write(
          entry.target,
          (temp) => writeNoteEpubFile(
            (
              text: text,
              title: title,
              libraryPath: entry.note,
              language: _settings.language,
              cover: answer.cover,
              pictures: answer.pictures,
              held: null,
              todoBlocks: answer.todo,
              kanban: _settings.kanban,
            ),
            temp,
            () => _stop.requested,
          ),
        );
    }
  }

  /// The page's source: its pictures as [images], its links to the notes of
  /// the set as the files they became.
  NoteHtmlSource _source(
    String text,
    ConvertPlanEntry entry,
    String title,
    ConvertAnswer answer,
    Map<String, String> images,
  ) => NoteHtmlSource(
    text: text,
    title: title,
    images: images,
    links: _links.urls(text, entry.rel, _settings.format.extension),
    anchors: _links.anchors(text, entry.rel),
    todoBlocks: answer.todo,
    kanban: _settings.kanban,
  );

  /// What the UI isolate knows of the note, asked once, and not at all when
  /// the note needs nothing of it.
  Future<ConvertAnswer> _ask(
    ConvertPlanEntry entry,
    String text,
    ExportFormat format,
  ) async {
    final pictures = ExportSources.pictureTargets(text);
    final cover = format == ExportFormat.epub
        ? epubMetadataOf(text).cover
        : null;
    final todo = ExportSources.todoBlockSources(text);
    if (pictures.isEmpty && cover == null && todo.isEmpty) {
      return const ConvertAnswer();
    }
    final reply = ReceivePort();
    try {
      _events.send(
        ConvertAsk(
          note: entry.note,
          pictures: pictures,
          cover: cover,
          todo: todo,
          reply: reply.sendPort,
        ),
      );
      // A stop is not waited on for an answer.
      final answer = await _stop.unlessStopped(reply.first) as ConvertAnswer?;
      if (answer == null) throw const EpubExportCancelled();
      final error = answer.error;
      if (error != null) throw StateError(error);
      return answer;
    } finally {
      reply.close();
    }
  }

  /// The pictures as `data:` URIs, so a page carries them inside it as a
  /// single note's export does; one that cannot be read stays as written.
  Future<Map<String, String>> _dataUris(ConvertAnswer answer) async {
    final images = <String, String>{};
    for (final entry in answer.pictures.entries) {
      final mime = pictureMime(p.extension(entry.value).toLowerCase());
      if (mime == null) continue;
      try {
        final bytes = await File(entry.value).readAsBytes();
        images[entry.key] = 'data:$mime;base64,${base64Encode(bytes)}';
      } on FileSystemException {
        continue;
      }
    }
    return images;
  }

  /// The pictures as `file:` URLs, which the engine that prints the page
  /// fetches itself.
  Map<String, String> _fileUrls(ConvertAnswer answer) => {
    for (final entry in answer.pictures.entries)
      entry.key: Uri.file(entry.value).toString(),
  };

  Future<Directory> _makeScratch() async {
    final scratch = await Directory.systemTemp.createTemp('niman-convert-');
    _events.send(ConvertScratch(scratch.path));
    return scratch;
  }
}
