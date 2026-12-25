/// One note made one file (#1548): built here, on the UI isolate, as a single
/// note's export is, and written where it is told.
library;

import 'dart:convert';

import 'package:niman/src/convert/convert_env.dart';
import 'package:niman/src/convert/convert_reasons.dart';
import 'package:niman/src/convert/convert_report.dart';
import 'package:niman/src/convert/convert_spec.dart';
import 'package:niman/src/convert/convert_step.dart';
import 'package:niman/src/convert/note_file_builder.dart';
import 'package:niman/src/convert/steps/build_cut_by_pause.dart';
import 'package:niman/src/convert/steps/file_delivery.dart';
import 'package:niman/src/export/files/export_failure.dart';
import 'package:path/path.dart' as p;

/// The conversion of a [OneNoteSpec].
final class OneNoteStep implements ConvertStep {
  /// Converts [spec] in [env].
  new(this.spec, this.env);

  /// What is converted.
  final OneNoteSpec spec;

  /// The run's library.
  final ConvertEnv env;

  bool _stopped = false;

  @override
  List<String> get names => [p.posix.basename(spec.path)];

  @override
  int get units => 1;

  @override
  Future<ConvertStepResult> run(ConvertStepHost host) async {
    host.progress(0, 1, spec.path);
    final ConvertBuilt? built;
    final book = switch (env.book) {
      final book? when book.note == spec.path => book,
      _ => null,
    };
    try {
      // Only the build is tried again when a pause cut it short: the system's
      // save dialog may itself send the app away, and asking to save again
      // for that would never end.
      built = await buildCutByPause(
        host,
        () => env.builder.build(
          format: spec.format.export,
          path: book?.at ?? spec.path,
          root: env.root,
          readText: () async => book?.text ?? await env.readNote(spec.path),
          readBytes: () async => book == null
              ? await env.readNoteBytes(spec.path)
              : utf8.encode(book.text),
          isCancelled: () => _stopped,
          onPdfProgress: (report) =>
              host.progress(0, 1, spec.path, part: pdfPart(report)),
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
      );
      // A dismissed save dialog is an answer, not a failure.
      if (landing == null) return const ConvertStepResult();
      return ConvertStepResult(
        converted: 1,
        landings: [landing],
        drawn: !built.selectable,
        engineFailure: built.engineFailure,
      );
    } on Object catch (error) {
      if (_stopped) return ConvertStepResult.notRun(names, units);
      return ConvertStepResult(
        failures: [
          ConvertFailure(
            spec.path,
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

  @override
  void pause() {}

  @override
  void resume() {}

  @override
  Future<void> stop() async => _stopped = true;

  @override
  ConvertStep? retry(ConvertStepResult result) => OneNoteStep(spec, env);
}
