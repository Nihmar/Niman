/// Reading files that somebody else may want let go of (#1582, #833).
library;

import 'dart:async';

import 'package:niman/src/attachments/duplicates/duplicate_stop.dart';
import 'package:niman/src/core/file_holds.dart';

/// Runs [read] with the files at [paths] (absolute) held in [holds]: an
/// operation on one of them stops the read, waits for its files to be closed,
/// and has it begun again once it is over. Windows neither renames nor deletes
/// a file somebody reads.
///
/// [read] answers null when it was stopped. Null when [stop] was asked for.
Future<T?> readHeld<T extends Object>(
  Iterable<String> paths, {
  required FileHolds holds,
  required DuplicateStop stop,
  required Future<T?> Function(DuplicateStop attempt) read,
}) async {
  var released = 0;
  var attempt = DuplicateStop();
  Future<T?>? reading;
  Completer<void>? givenBack;
  final held = [
    for (final path in paths)
      holds.hold(
        path,
        release: () async {
          released++;
          attempt.ask();
          try {
            await reading;
          } on Object {
            // The read's own caller has it.
          }
        },
        resume: () {
          if (--released == 0) givenBack?.complete();
        },
      ),
  ];
  unawaited(stop.whenAsked.then((_) => attempt.ask()));
  try {
    while (!stop.isAsked) {
      if (released > 0) {
        await (givenBack = Completer<void>()).future;
        givenBack = null;
        continue;
      }
      attempt = DuplicateStop();
      final result = await (reading = read(attempt));
      if (result != null) return result;
    }
    return null;
  } finally {
    for (final hold in held) {
      hold.drop();
    }
  }
}
