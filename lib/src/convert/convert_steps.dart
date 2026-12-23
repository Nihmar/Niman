/// The steps of a run (#1548): each job of the choices as the work of the
/// engine that does it.
library;

import 'package:niman/src/convert/convert_env.dart';
import 'package:niman/src/convert/convert_spec.dart';
import 'package:niman/src/convert/convert_step.dart';
import 'package:niman/src/convert/steps/book_step.dart';
import 'package:niman/src/convert/steps/loose_notes_step.dart';
import 'package:niman/src/convert/steps/one_note_step.dart';
import 'package:niman/src/convert/steps/page_file_step.dart';
import 'package:niman/src/convert/steps/page_notes_step.dart';
import 'package:niman/src/convert/steps/tree_step.dart';

/// Makes the steps of a set of jobs.
abstract final class ConvertSteps {
  /// The steps of [specs] in [env], in the order of the jobs.
  static List<ConvertStep> of(List<ConvertSpec> specs, ConvertEnv env) => [
    for (final spec in specs)
      switch (spec) {
        LooseNotesSpec() => LooseNotesStep(spec, env),
        TreeSpec() => TreeStep(spec, env),
        OneNoteSpec() => OneNoteStep(spec, env),
        BookSpec() => BookStep(spec, env),
        PageNotesSpec() => PageNotesStep(spec, env),
        PageFileSpec() => PageFileStep(spec, env),
      },
  ];
}
