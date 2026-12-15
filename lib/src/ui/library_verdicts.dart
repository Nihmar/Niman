/// What the open library says of its files (#1524), where its reader's marks
/// on them are written: the annotation flow's and the Shelf's.
library;

import 'package:niman/src/annotations/companion_notes.dart';
import 'package:niman/src/annotations/verdict_notes.dart';
import 'package:niman/src/core/settings/library_features.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/ui/strings.dart';

/// Whether [session]'s library annotates its files (#1109).
bool libraryAnnotates(LibrarySession session) =>
    session.librarySettings.features.value.isOn(LibraryFeature.annotations);

/// The verdicts of [session]'s library, or null while it is closed or does not
/// annotate.
Future<VerdictNotes?> libraryVerdicts(LibrarySession session) async {
  final ops = session.ops;
  final fields = await session.fieldSource;
  final links = await session.linkSource;
  if (!libraryAnnotates(session) ||
      ops == null ||
      fields == null ||
      links == null) {
    return null;
  }
  return VerdictNotes(
    companions: CompanionNotes(fields: fields, links: links, ops: ops),
    folder: await ops.annotationsFolder,
    suffix: AppStrings.annotationNoteSuffix,
  );
}
