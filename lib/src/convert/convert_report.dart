/// What a conversion did, in the words the report needs (#1548): what was
/// made and where, what failed and why, what a stop did not reach.
library;

import 'package:meta/meta.dart';
import 'package:niman/src/convert/convert_step.dart';

/// Why a file was not converted, in kinds a person is told in plain words.
enum ConvertReason {
  /// The file could not be opened or read.
  file,

  /// The page could not be printed to PDF.
  print,

  /// A book with copy protection.
  protectedBook,

  /// A book too large to convert.
  bookTooLarge,

  /// A file that is no book.
  notABook,

  /// A page too large to convert.
  pageTooLarge,

  /// More notes than one PDF holds (#1457).
  pdfTooLarge,

  /// A page in a character set the app cannot read.
  charset,

  /// A file that is no page it can read.
  notAPage,

  /// Anything else: [ConvertFailure.detail] says what.
  other,
}

/// How a step, or a whole run, ended.
enum ConvertRunEnd {
  /// Every file was tried.
  finished,

  /// The user stopped it.
  stopped,

  /// The disk filled up.
  diskFull,

  /// The print engine went away.
  noEngine,
}

/// Where something was made: a file, or a folder.
@immutable
final class ConvertLanding {
  /// Something made at [path], a folder when [isFolder].
  const new(this.path, {this.isFolder = false, this.open, this.made});

  /// Where, absolute where the system gave a path.
  final String path;

  /// The note to open once it is made, library-relative: a converted book's
  /// first note.
  final String? open;

  /// What a book's or page's conversion made, library-relative: its folder,
  /// or its note.
  final String? made;

  /// Whether it is a folder holding the results.
  final bool isFolder;
}

/// A file that was not converted.
@immutable
final class ConvertFailure {
  /// [name] was not converted, for [reason]; [detail] is the engine's own
  /// words, for when the reason is [ConvertReason.other].
  const new(this.name, this.reason, {this.detail = ''});

  /// What was being converted: a note's path, or a book's or page's name.
  final String name;

  /// Why.
  final ConvertReason reason;

  /// The engine's words.
  final String detail;
}

/// What one step did.
@immutable
final class ConvertStepResult {
  /// A step that made [converted] files where [landings] say, and left
  /// [failures] and [notReachedCount] files not converted.
  const new({
    this.converted = 0,
    this.landings = const <ConvertLanding>[],
    this.failures = const <ConvertFailure>[],
    this.notReached = const <String>[],
    this.notReachedCount = 0,
    this.end = ConvertRunEnd.finished,
    this.drawn = false,
    this.engineFailure,
    this.notes = 0,
    this.pictures = 0,
  });

  /// A step that never started: [names] of what it would have made, [count]
  /// files.
  const new notRun(List<String> names, int count, {ConvertRunEnd? end})
    : this(
        notReached: names,
        notReachedCount: count,
        end: end ?? ConvertRunEnd.stopped,
      );

  /// How many files it made.
  final int converted;

  /// Where they are.
  final List<ConvertLanding> landings;

  /// The files that failed, each with its reason.
  final List<ConvertFailure> failures;

  /// The names of what a stop did not reach, as far as they are known.
  final List<String> notReached;

  /// How many files a stop did not reach.
  final int notReachedCount;

  /// How it ended.
  final ConvertRunEnd end;

  /// How many notes, and how many pictures, a book's or page's conversion
  /// made.
  final int notes;

  /// See [notes].
  final int pictures;

  /// Whether a PDF it made is a picture of the pages, with no text to select:
  /// the machine had no print engine.
  final bool drawn;

  /// Why a print engine that was there could not print, when it could not.
  final String? engineFailure;

  /// Whether it did less than it was asked: failed, or was cut short.
  bool get incomplete =>
      failures.isNotEmpty ||
      notReachedCount > 0 ||
      end != ConvertRunEnd.finished;
}

/// A step and what it did.
typedef ConvertOutcome = ({ConvertStep step, ConvertStepResult result});

/// The whole run.
@immutable
final class ConvertReport {
  /// The outcome of each step, in order.
  const new(this.outcomes);

  /// Each step with its result.
  final List<ConvertOutcome> outcomes;

  /// How many files were made.
  int get converted =>
      outcomes.fold(0, (sum, outcome) => sum + outcome.result.converted);

  /// Where they are, each place once.
  List<ConvertLanding> get landings {
    final seen = <String>{};
    return [
      for (final outcome in outcomes)
        for (final landing in outcome.result.landings)
          if (seen.add(landing.path)) landing,
    ];
  }

  /// Every file that failed.
  List<ConvertFailure> get failures => [
    for (final outcome in outcomes) ...outcome.result.failures,
  ];

  /// The names of what was not reached, as far as they are known.
  List<String> get notReached => [
    for (final outcome in outcomes) ...outcome.result.notReached,
  ];

  /// How many files were not reached.
  int get notReachedCount =>
      outcomes.fold(0, (sum, outcome) => sum + outcome.result.notReachedCount);

  /// How the run ended: the first thing that cut it short, else finished.
  ConvertRunEnd get end {
    for (final outcome in outcomes) {
      if (outcome.result.end != ConvertRunEnd.finished) {
        return outcome.result.end;
      }
    }
    return ConvertRunEnd.finished;
  }

  /// Whether a PDF of the run is a picture of the pages.
  bool get drawn => outcomes.any((outcome) => outcome.result.drawn);

  /// Why a print engine could not print, when it could not.
  String? get engineFailure => outcomes
      .map((outcome) => outcome.result.engineFailure)
      .whereType<String>()
      .firstOrNull;

  /// Whether one file was made and nothing else happened: said with a short
  /// message, not a report.
  bool get isPlainSuccess =>
      converted == 1 &&
      failures.isEmpty &&
      notReachedCount == 0 &&
      end == ConvertRunEnd.finished &&
      landings.length == 1 &&
      outcomes.length == 1;

  /// Whether there is nothing to say: nothing was made and nothing failed —
  /// a save dialog that was dismissed, or a stop the user knows of, pressed
  /// before anything was done.
  bool get isSilent =>
      converted == 0 &&
      failures.isEmpty &&
      (end == ConvertRunEnd.finished || end == ConvertRunEnd.stopped);

  /// The steps that run again for what failed or was not reached: each
  /// step's own retry, where it has one.
  List<ConvertStep> get retries => [
    for (final outcome in outcomes)
      if (outcome.result.incomplete) ?outcome.step.retry(outcome.result),
  ];
}
