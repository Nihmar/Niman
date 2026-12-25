/// Several notes made one loose file each (#1548): `ConvertExport`, on its own
/// isolate, with its pause, its stop and its retry.
library;

import 'dart:async';

import 'package:niman/src/convert/convert_env.dart';
import 'package:niman/src/convert/convert_options.dart';
import 'package:niman/src/convert/convert_reasons.dart';
import 'package:niman/src/convert/convert_report.dart';
import 'package:niman/src/convert/convert_spec.dart';
import 'package:niman/src/convert/convert_step.dart';
import 'package:niman/src/export/export_tree.dart' show TreeExportNoEngine;
import 'package:niman/src/export/files/convert_export.dart';
import 'package:niman/src/export/files/convert_request.dart';
import 'package:niman/src/export/files/convert_resolver.dart';
import 'package:niman/src/export/files/convert_result.dart';
import 'package:path/path.dart' as p;

/// The conversion of a [LooseNotesSpec].
final class LooseNotesStep implements ConvertStep {
  /// Converts [spec] in [env]; a retry hands the [request] it runs again.
  new(this.spec, this.env, {ConvertRequest? request})
    : _request = request ?? _requestOf(spec, env);

  /// What is converted.
  final LooseNotesSpec spec;

  /// The run's library.
  final ConvertEnv env;

  final ConvertRequest _request;
  ConvertExport? _export;
  bool _stopped = false;
  bool _paused = false;

  static ConvertRequest _requestOf(LooseNotesSpec spec, ConvertEnv env) {
    final folder = switch (spec.where) {
      ConvertWhere.beside => null,
      ConvertWhere.library =>
        spec.folder.isEmpty
            ? env.root
            : p.joinAll([env.root, ...spec.folder.split('/')]),
      ConvertWhere.outside => env.outsideFolder!,
    };
    final destination = folder == null
        ? const ConvertBeside()
        : spec.ownFolder
        ? ConvertNewFolder(parent: folder, name: spec.name)
        : ConvertIntoFolder(folder);
    return ConvertRequest(
      root: env.root,
      dir: spec.dir.isEmpty
          ? env.root
          : p.joinAll([env.root, ...spec.dir.split('/')]),
      paths: spec.paths,
      format: spec.format.export,
      language: env.language,
      destination: destination,
      engine: env.engine,
      kanban: env.builder.kanban,
      paper: env.builder.paper,
    );
  }

  @override
  List<String> get names => [
    for (final path in spec.paths ?? [spec.dir])
      if (path.isEmpty) spec.name else p.posix.basename(path),
  ];

  @override
  int get units => _request.only?.length ?? spec.notes;

  @override
  Future<ConvertStepResult> run(ConvertStepHost host) async {
    final ConvertExport export;
    try {
      export = await ConvertExport.start(
        _request,
        resolve: convertResolver(
          root: env.root,
          linkSource: env.builder.linkSource,
          whiteboards: env.builder.whiteboards,
          todoBlocks: env.builder.todoBlocks == null
              ? null
              : (sources, note) => env.builder.todoBlocks!(sources, note),
        ),
        onWritten: env.wrote,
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
      return _result(await export.done);
    } on ConvertNoNotes {
      return const ConvertStepResult();
    } on ConvertAborted catch (aborted) {
      return _result(
        aborted.partial,
        aborted: aborted.cause is TreeExportNoEngine
            ? ConvertRunEnd.noEngine
            : null,
      );
    } finally {
      export.progress.removeListener(report);
    }
  }

  ConvertStepResult _result(ConvertResult result, {ConvertRunEnd? aborted}) {
    _last = result;
    final folder = result.plan.folder;
    final landings = <ConvertLanding>[
      if (result.written.isNotEmpty)
        ConvertLanding(
          folder ?? p.dirname(result.written.first),
          isFolder: true,
        ),
    ];
    return ConvertStepResult(
      converted: result.written.length,
      landings: landings,
      failures: [for (final failure in result.failures) failureOf(failure)],
      notReached: result.unfinished,
      notReachedCount: result.unfinished.length,
      end:
          aborted ??
          switch (result.end) {
            ConvertEnd.finished => ConvertRunEnd.finished,
            ConvertEnd.cancelled => ConvertRunEnd.stopped,
            ConvertEnd.diskFull => ConvertRunEnd.diskFull,
          },
    );
  }

  ConvertResult? _last;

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
  ConvertStep? retry(ConvertStepResult result) {
    final last = _last;
    // A step that never started runs whole; one that ran, for what is left.
    if (last == null) return LooseNotesStep(spec, env, request: _request);
    return LooseNotesStep(
      spec,
      env,
      request: _request.retrying(last, unfinished: last.stopped),
    );
  }
}
