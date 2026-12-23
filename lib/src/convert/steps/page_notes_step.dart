/// A web page made into notes (#1548): `HtmlConversion` on its own isolate,
/// which stops between two of its steps and leaves the library as it was.
library;

import 'dart:async';

import 'package:niman/src/convert/convert_env.dart';
import 'package:niman/src/convert/convert_options.dart';
import 'package:niman/src/convert/convert_reasons.dart';
import 'package:niman/src/convert/convert_report.dart';
import 'package:niman/src/convert/convert_spec.dart';
import 'package:niman/src/convert/convert_step.dart';
import 'package:niman/src/export/files/export_failure.dart';
import 'package:niman/src/import/html/html_conversion.dart';
import 'package:path/path.dart' as p;

/// The conversion of a [PageNotesSpec].
final class PageNotesStep implements ConvertStep {
  /// Converts [spec] in [env].
  new(this.spec, this.env);

  /// What is converted.
  final PageNotesSpec spec;

  /// The run's library.
  final ConvertEnv env;

  HtmlConversion<HtmlConverted>? _conversion;
  bool _stopped = false;

  @override
  List<String> get names => [spec.source.label];

  @override
  int get units => 1;

  @override
  Future<ConvertStepResult> run(ConvertStepHost host) async {
    final conversion = await HtmlConversion.start(
      source: spec.source.path,
      name: spec.source.name,
      libraryRoot: env.root,
      parent: spec.parent,
      attachments: env.attachments,
      linkType: env.linkType,
      book: switch (spec.split) {
        ConvertSplit.chapters => HtmlBookSplit.chapters,
        ConvertSplit.oneNote => HtmlBookSplit.oneNote,
        null => null,
      },
      words: env.words,
    );
    _conversion = conversion;
    if (_stopped) unawaited(conversion.cancel());
    void report() {
      final value = conversion.progress.value;
      if (value != null && value.total > 0) {
        host.progress(0, 1, value.what, part: value.done / value.total);
      }
    }

    host.progress(0, 1, spec.source.label);
    conversion.progress.addListener(report);
    try {
      final converted = await conversion.done;
      await env.indexMade(
        made: converted.made,
        note: converted.open == converted.made,
        attachments: converted.inAttachments ? env.attachments : null,
      );
      final isNote = converted.open == converted.made;
      return ConvertStepResult(
        converted: 1,
        landings: [
          ConvertLanding(
            p.joinAll([env.root, ...converted.made.split('/')]),
            isFolder: !isNote,
            open: converted.open,
            made: converted.made,
          ),
        ],
        notes: converted.notes,
        pictures: converted.pictures,
      );
    } on HtmlConvertCancelled {
      return ConvertStepResult.notRun(names, units);
    } on Object catch (error) {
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
      conversion.progress.removeListener(report);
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
  ConvertStep? retry(ConvertStepResult result) => PageNotesStep(spec, env);
}
