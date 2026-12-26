/// One piece of a conversion, run by one engine (#1548).
library;

import 'package:niman/src/convert/convert_report.dart';

/// What a step may ask of the run that holds it.
abstract interface class ConvertStepHost {
  /// Says how far the step is: [done] of [total] files, and the one in hand;
  /// [part] is how much of that file is done, 0..1, where its engine says.
  void progress(int done, int total, String current, {double? part});

  /// Whether a stop was asked for.
  bool get stopRequested;

  /// How many times the run was paused. A file whose attempt saw it change
  /// was cut short by a pause, and is tried again, not counted failed.
  int get pauses;

  /// Returns when the run is not held, or when it is stopped.
  Future<void> whileHeld();
}

/// A piece of a conversion: it runs, it can be paused between two files,
/// stopped, and — where something failed — run again for that alone.
abstract interface class ConvertStep {
  /// What it converts, for a person: a name, or the folder's.
  List<String> get names;

  /// How many files it makes, as far as it knows before it starts.
  int get units;

  /// Does the work. It never throws: what went wrong is in the result.
  Future<ConvertStepResult> run(ConvertStepHost host);

  /// Holds the work before its next file; the one in hand is finished.
  void pause();

  /// Lets held work go on.
  void resume();

  /// Stops the work at once, keeping the files finished and leaving no
  /// half of one; [run] then answers.
  Future<void> stop();

  /// This step again for what [result] says failed or was not reached; null
  /// when there is nothing it can run again.
  ConvertStep? retry(ConvertStepResult result);
}

/// A step that may be at work beside others of its kind: it makes its file on
/// an isolate of its own and shares nothing with them but the folder it goes
/// to. Any other step runs alone.
abstract interface class ConvertStepApart implements ConvertStep {
  /// Whether this one, as it is set, may.
  bool get apart;
}
