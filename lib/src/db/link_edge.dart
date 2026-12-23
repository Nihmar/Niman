/// Which row an edge of `note_links` points at.
library;

import 'package:niman/src/core/files.dart' show isMarkdownNote;
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/links/link_kind.dart';
import 'package:niman/src/links/resolver.dart';

/// The note or file that a link of [kind] in the note [fromNote], resolved
/// as [outcome], makes an edge to; null when it makes none: it named nothing,
/// the note itself, or — for a use of a file (#1579) — a note.
Note? edgeTarget(
  ResolveResult? outcome,
  LinkKind kind, {
  required int fromNote,
}) {
  if (outcome is! ResolvedNote || outcome.note.id == fromNote) return null;
  final target = outcome.note;
  return kind.filesOnly && isMarkdownNote(target.name) ? null : target;
}
