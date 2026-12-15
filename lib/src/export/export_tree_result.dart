/// What a finished zip export answers (#1547).
library;

import 'package:meta/meta.dart';
import 'package:niman/src/export/files/export_failure.dart';

/// A zip, or a book, that was written.
@immutable
final class TreeExportResult {
  /// An export that wrote [written] files and left [failures] out.
  const new({required this.written, this.failures = const <ExportFailure>[]});

  /// The files in the archive; the folders it holds are not counted.
  final int written;

  /// The notes and files that could not be made or opened, and so are not
  /// in it. Empty for a book, which fails whole instead.
  final List<ExportFailure> failures;
}

/// Not one file could be written: the zip was not made.
final class TreeExportNothingWritten implements Exception {
  /// Every file of the export failed, as [failures] say.
  const new(this.failures);

  /// What was left out, and why.
  final List<ExportFailure> failures;

  /// What a log line or a message reads.
  @override
  String toString() => 'Nothing could be written: ${failures.join('; ')}';
}
