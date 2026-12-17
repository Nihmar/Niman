/// A web page made an EPUB or a PDF (#1548): the page is converted into a note
/// in a scratch folder outside the library, the note is made the file as a
/// note's own export makes it, and the file goes where it is told. The scratch
/// folder is removed whatever happens.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:niman/src/convert/convert_delivery.dart';
import 'package:niman/src/convert/convert_env.dart';
import 'package:niman/src/convert/convert_reasons.dart';
import 'package:niman/src/convert/convert_report.dart';
import 'package:niman/src/convert/convert_spec.dart';
import 'package:niman/src/convert/convert_step.dart';
import 'package:niman/src/convert/steps/build_cut_by_pause.dart';
import 'package:niman/src/convert/steps/file_delivery.dart';
import 'package:niman/src/export/files/export_failure.dart';
import 'package:niman/src/import/html/html_conversion.dart';
import 'package:path/path.dart' as p;

/// The conversion of a [PageFileSpec].
final class PageFileStep implements ConvertStep {
  /// Converts [spec] in [env]; [shared] is the folder the run's several files
  /// go in.
  new(this.spec, this.env, {this.shared});

  /// What is converted.
  final PageFileSpec spec;

  /// The run's library.
  final ConvertEnv env;

  /// The folder of the run's several files, made when the first is written.
  final ConvertSharedFolder? shared;

  HtmlConversion? _conversion;
  bool _stopped = false;

  @override
  List<String> get names => [spec.source.label];

  @override
  int get units => 1;

  @override
  Future<ConvertStepResult> run(ConvertStepHost host) async {
    host.progress(0, 1, spec.source.label);
    final scratch = await Directory.systemTemp.createTemp('niman-html-');
    try {
      return await _convert(host, scratch.path);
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
    } finally {
      try {
        await scratch.delete(recursive: true);
      } on FileSystemException {
        // A scratch folder that outlives us costs disk, not the conversion.
      }
    }
  }

  Future<ConvertStepResult> _convert(
    ConvertStepHost host,
    String scratch,
  ) async {
    final conversion = await HtmlConversion.start(
      source: spec.source.path,
      name: spec.source.name,
      libraryRoot: scratch,
      parent: '',
      attachments: env.attachments,
      linkType: env.linkType,
      book: spec.asBook ? HtmlBookSplit.oneNote : null,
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
    final HtmlConverted converted;
    try {
      converted = await conversion.done;
    } on HtmlConvertCancelled {
      return ConvertStepResult.notRun(names, units);
    } finally {
      conversion.progress.removeListener(report);
    }
    final note = File(p.joinAll([scratch, ...converted.open.split('/')]));
    final built = await buildCutByPause(
      host,
      () => env.builder.build(
        format: spec.format.export,
        path: converted.open,
        root: scratch,
        readText: () async =>
            utf8.decode(await note.readAsBytes(), allowMalformed: true),
        readBytes: note.readAsBytes,
        isCancelled: () => _stopped,
        onPdfProgress: (report) =>
            host.progress(0, 1, spec.source.label, part: secondHalfOf(report)),
      ),
      stopped: () => _stopped,
    );
    if (built == null || _stopped) {
      return ConvertStepResult.notRun(names, units);
    }
    final landing = await deliverFile(
      env,
      built.payload,
      where: spec.where,
      folder: spec.folder,
      inFolder: spec.inFolder,
      shared: shared,
    );
    if (landing == null) return const ConvertStepResult();
    return ConvertStepResult(
      converted: 1,
      landings: [landing],
      drawn: !built.selectable,
      engineFailure: built.engineFailure,
    );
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
  ConvertStep? retry(ConvertStepResult result) =>
      PageFileStep(spec, env, shared: shared);
}
