/// A web page made an EPUB or a PDF (#1548): the page is converted into a note
/// in memory, the note is made the file as a note's own export makes it, and
/// the file goes where it is told. That file is the only one written; a print
/// engine alone, which reads and writes files, has a scratch folder of its own
/// (`export_pdf.dart`).
library;

import 'dart:async';
import 'dart:convert';

import 'package:niman/src/convert/convert_env.dart';
import 'package:niman/src/convert/convert_options.dart';
import 'package:niman/src/convert/convert_reasons.dart';
import 'package:niman/src/convert/convert_report.dart';
import 'package:niman/src/convert/convert_spec.dart';
import 'package:niman/src/convert/convert_step.dart';
import 'package:niman/src/convert/note_file_builder.dart' show ConvertBuilt;
import 'package:niman/src/convert/page_epub_export.dart';
import 'package:niman/src/convert/steps/build_cut_by_pause.dart';
import 'package:niman/src/convert/steps/file_delivery.dart';
import 'package:niman/src/export/epub_note_writer.dart'
    show EpubExportCancelled;
import 'package:niman/src/export/export_note.dart';
import 'package:niman/src/export/files/export_failure.dart';
import 'package:niman/src/import/html/html_conversion.dart';

/// The conversion of a [PageFileSpec].
final class PageFileStep implements ConvertStepApart {
  /// Converts [spec] in [env].
  new(this.spec, this.env);

  /// What is converted.
  final PageFileSpec spec;

  /// The run's library.
  final ConvertEnv env;

  HtmlConversion<HtmlNoteInMemory>? _conversion;
  bool _stopped = false;

  @override
  List<String> get names => [spec.source.label];

  @override
  int get units => 1;

  /// An EPUB built on its own isolate. Not a PDF, whose print engine is one,
  /// nor a file whose place the system's dialog asks.
  @override
  bool get apart =>
      spec.format == ConvertNoteFormat.epub &&
      env.builder.pageEpub != null &&
      (spec.where != ConvertWhere.outside || spec.oneOfSeveral);

  @override
  Future<ConvertStepResult> run(ConvertStepHost host) async {
    host.progress(0, 1, spec.source.label);
    try {
      return await _convert(host);
    } on HtmlConvertCancelled {
      return ConvertStepResult.notRun(names, units);
    } on Object catch (error) {
      if (_stopped) return ConvertStepResult.notRun(names, units);
      return ConvertStepResult(
        failures: [
          ConvertFailure(
            spec.source.label,
            reasonOfError(error),
            detail: failureReason(error),
          ),
        ],
        end: isDiskFull(error)
            ? ConvertRunEnd.diskFull
            : ConvertRunEnd.finished,
      );
    }
  }

  Future<ConvertStepResult> _convert(ConvertStepHost host) async {
    final ConvertBuilt? built;
    final pageEpub = env.builder.pageEpub;
    if (spec.format == ConvertNoteFormat.epub && pageEpub != null) {
      built = await buildCutByPause(
        host,
        () => _buildPageEpub(host, pageEpub),
        stopped: () => _stopped,
      );
    } else {
      HtmlNoteInMemory? ready = await _note(host);
      built = await buildCutByPause(host, () async {
        // A build spends the note's pictures: one cut short by a pause is
        // made again from the page.
        final note = ready ?? await _note(host);
        ready = null;
        return await env.builder.build(
          format: spec.format.export,
          path: note.path,
          root: env.root,
          readText: () async => note.text,
          readBytes: () async => utf8.encode(note.text),
          held: note.pictures,
          isCancelled: () => _stopped,
          onPdfProgress: (report) => host.progress(
            0,
            1,
            spec.source.label,
            part: secondHalfOf(report),
          ),
        );
      }, stopped: () => _stopped);
    }
    if (built == null || _stopped) {
      return ConvertStepResult.notRun(names, units);
    }
    final landing = await deliverFile(
      env,
      built.payload,
      where: spec.where,
      folder: spec.folder,
      oneOfSeveral: spec.oneOfSeveral,
    );
    if (landing == null) return const ConvertStepResult();
    return ConvertStepResult(
      converted: 1,
      landings: [landing],
      drawn: !built.selectable,
      engineFailure: built.engineFailure,
    );
  }

  Future<ConvertBuilt?> _buildPageEpub(
    ConvertStepHost host,
    PageEpubExport pageEpub,
  ) async {
    final ExportPayload? payload;
    try {
      payload = await pageEpub(
        page: (
          source: spec.source.path,
          name: spec.source.name,
          parent: '',
          attachments: env.attachments,
          linkType: env.linkType,
          extent: HtmlExtent.article,
          importedOn: null,
          book: spec.asBook ? HtmlBookSplit.oneNote : null,
          words: env.words,
        ),
        language: env.language,
        kanban: env.builder.kanban,
        isCancelled: () => _stopped,
        fences: env.builder.fences,
        onProgress: (what, part) => host.progress(0, 1, what, part: part),
      );
    } on EpubExportCancelled {
      return null;
    }
    if (payload == null) return null;
    return (payload: payload, selectable: true, engineFailure: null);
  }

  /// The page as a note in memory; throws [HtmlConvertCancelled] when the
  /// step is stopped first.
  Future<HtmlNoteInMemory> _note(ConvertStepHost host) async {
    final conversion = await HtmlConversion.inMemory(
      source: spec.source.path,
      name: spec.source.name,
      attachments: env.attachments,
      linkType: env.linkType,
      asBook: spec.asBook,
      words: env.words,
    );
    _conversion = conversion;
    if (_stopped) unawaited(conversion.cancel());
    void report() {
      final value = conversion.progress.value;
      if (value != null && value.total > 0) {
        host.progress(0, 1, value.what, part: value.done / value.total / 2);
      }
    }

    conversion.progress.addListener(report);
    try {
      return await conversion.done;
    } finally {
      conversion.progress.removeListener(report);
      // It holds what it answered, and the run holds its steps to the end.
      _conversion = null;
    }
  }

  @override
  void pause() {}

  @override
  void resume() {}

  @override
  Future<void> stop() async {
    _stopped = true;
    await _conversion?.cancel();
  }

  @override
  ConvertStep? retry(ConvertStepResult result) => PageFileStep(spec, env);
}
