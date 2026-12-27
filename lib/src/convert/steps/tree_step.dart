/// Several notes made one zip, one book (#1548) or one PDF (#1457):
/// `TreeExport`, on its own isolate, written under a hidden name and given its
/// own when it is done.
library;

import 'dart:async';
import 'dart:io';

import 'package:niman/src/convert/convert_delivery.dart';
import 'package:niman/src/convert/convert_env.dart';
import 'package:niman/src/convert/convert_options.dart';
import 'package:niman/src/convert/convert_reasons.dart';
import 'package:niman/src/convert/convert_report.dart';
import 'package:niman/src/convert/convert_spec.dart';
import 'package:niman/src/convert/convert_step.dart';
import 'package:niman/src/export/export_tree.dart';
import 'package:niman/src/export/files/export_failure.dart';
import 'package:path/path.dart' as p;

/// The conversion of a [TreeSpec].
final class TreeStep implements ConvertStep {
  /// Converts [spec] in [env].
  new(this.spec, this.env);

  /// What is converted.
  final TreeSpec spec;

  /// The run's library.
  final ConvertEnv env;

  TreeExport? _export;
  bool _stopped = false;
  bool _paused = false;

  bool get _isPdf => spec.book && spec.format == ConvertNoteFormat.pdf;

  String get _extension => _isPdf
      ? 'pdf'
      : spec.book
      ? 'epub'
      : 'zip';

  @override
  List<String> get names => [spec.name];

  @override
  int get units => spec.notes;

  ExportTreeFormat get _format => _isPdf
      ? ExportTreeFormat.onePdf
      : ExportTreeFormat.values.byName(spec.format.name);

  @override
  Future<ConvertStepResult> run(ConvertStepHost host) async {
    final delivery = ConvertDelivery(env);
    final directory = spec.where == ConvertWhere.outside
        ? env.outsideFolder!
        : spec.folder.isEmpty
        ? env.root
        : p.joinAll([env.root, ...spec.folder.split('/')]);
    final target = spec.where == ConvertWhere.outside
        ? await delivery.freeOutside(directory, spec.name, _extension)
        : delivery.staging(directory, spec.name, _extension);
    final TreeExport export;
    try {
      export = await TreeExport.start(
        dir: spec.dir.isEmpty
            ? env.root
            : p.joinAll([env.root, ...spec.dir.split('/')]),
        zipPath: target,
        format: _format,
        language: env.language,
        engine: env.engine,
        kanban: env.builder.kanban,
        paper: env.builder.paper,
        libraryPath: spec.dir.isEmpty ? spec.name : spec.dir,
        paths: spec.paths,
        whiteboards: env.builder.whiteboards,
      );
    } on TreeExportNoEngine {
      return ConvertStepResult.notRun(
        names,
        units,
        end: ConvertRunEnd.noEngine,
      );
    }
    _export = export;
    if (_stopped) unawaited(export.cancel());
    if (_paused) export.pause();
    void report() {
      final value = export.progress.value;
      if (value != null) host.progress(value.done, value.total, value.current);
    }

    export.progress.addListener(report);
    try {
      final result = await export.done;
      final landing = spec.where == ConvertWhere.outside
          ? await _told(delivery, target)
          : await delivery.publishStaged(
              target,
              directory,
              spec.name,
              _extension,
            );
      return ConvertStepResult(
        converted: 1,
        landings: [landing],
        failures: [for (final failure in result.failures) failureOf(failure)],
      );
    } on ExportCancelled {
      return ConvertStepResult.notRun(names, units);
    } on TreeExportNothingWritten catch (nothing) {
      return ConvertStepResult(
        failures: [for (final failure in nothing.failures) failureOf(failure)],
      );
    } on TreeExportNoEngine {
      return ConvertStepResult.notRun(
        names,
        units,
        end: ConvertRunEnd.noEngine,
      );
    } on Object catch (error) {
      await _discard(target);
      return ConvertStepResult(
        failures: [
          ConvertFailure(spec.name, reasonOfError(error), detail: '$error'),
        ],
        end: isDiskFull(error)
            ? ConvertRunEnd.diskFull
            : ConvertRunEnd.finished,
      );
    } finally {
      export.progress.removeListener(report);
    }
  }

  Future<ConvertLanding> _told(ConvertDelivery delivery, String path) async {
    await delivery.tell(path);
    return ConvertLanding(path);
  }

  Future<void> _discard(String path) async {
    try {
      await File(path).delete();
    } on FileSystemException {
      // Never written, or held: nothing more to do here.
    }
  }

  @override
  void pause() {
    _paused = true;
    _export?.pause();
  }

  @override
  void resume() {
    _paused = false;
    _export?.resume();
  }

  @override
  Future<void> stop() async {
    _stopped = true;
    await _export?.cancel();
  }

  @override
  ConvertStep? retry(ConvertStepResult result) =>
      // An archive that was made but left notes out cannot be added to.
      result.converted == 0 ? TreeStep(spec, env) : null;
}
