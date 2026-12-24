import 'package:niman/src/attachments/attachment.dart';
import 'package:niman/src/attachments/unused/attachment_mentions.dart';
import 'package:niman/src/attachments/unused/outside_uses.dart';
import 'package:niman/src/attachments/unused/unused_verdict.dart';

/// What tells which files of a library are unused (#1581), beyond the edges of
/// the index.
abstract interface class UnusedFiles {
  /// The files something outside the notes uses: never to be listed as
  /// unused. When it is not complete, nothing may be offered for removal.
  Future<OutsideFiles> outside();

  /// Those of [files] whose name a text has: to be listed under *Check
  /// first*.
  Future<MentionsFound> mentions(List<Attachment> files);

  /// What the files at [paths] are right before they are removed. The open
  /// notes have to be saved before.
  Future<UnusedVerdict> check(List<String> paths);

  /// Whether a text still names the file at [path], a copy of the one at
  /// [instead] whose links were rewritten to name that (#1582).
  Future<bool> stillNamed(String path, {required String instead});

  /// Forgets what was read, and reads no more.
  void dispose();
}
