import 'package:drift/drift.dart';
import 'package:niman/src/attachments/attachment.dart';
import 'package:niman/src/attachments/attachment_queries.dart';
import 'package:niman/src/attachments/unused/attachment_mentions.dart';
import 'package:niman/src/attachments/unused/copy_names.dart';
import 'package:niman/src/attachments/unused/library_texts.dart';
import 'package:niman/src/attachments/unused/notes_naming.dart';
import 'package:niman/src/attachments/unused/outside_uses.dart';
import 'package:niman/src/attachments/unused/texts_listed.dart';
import 'package:niman/src/attachments/unused/unused_check.dart';
import 'package:niman/src/attachments/unused/unused_files.dart';
import 'package:niman/src/attachments/unused/unused_verdict.dart';
import 'package:niman/src/core/settings/library_config_repo.dart';

/// Which attachments of one library are really unused (#1581): what the
/// edges of the index do not say.
///
/// Made with the library's session and gone with it. Nothing is read until
/// something is asked, and then only what changed.
final class UnusedAttachments implements UnusedFiles {
  /// The unused files of the library at [root], its absolute path, indexed in
  /// [db], which must have the attachments (`ensureAttachments`). [config]
  /// has the Home of this device, [settled] waits for the index.
  factory({
    required String root,
    required DatabaseConnectionUser db,
    required LibraryConfigRepo config,
    required IndexSettled settled,
  }) {
    final texts = LibraryTexts(root);
    final outside = OutsideUses(
      root: root,
      db: db,
      config: config,
      texts: texts,
    );
    final notes = NotesNaming(db);
    final listed = TextsListed(db);
    final mentions = AttachmentMentions(
      notes: notes,
      listed: listed,
      texts: texts,
    );
    final check = UnusedCheck(
      db: db,
      outside: outside,
      mentions: mentions,
      settled: settled,
    );
    return UnusedAttachments._(
      texts,
      outside,
      mentions,
      check,
      CopyNames(
        root: root,
        queries: AttachmentQueries(db),
        notes: notes,
        listed: listed,
        texts: texts,
        mentions: mentions,
        isUpToDate: check.isUpToDate,
      ),
    );
  }

  new _(this._texts, this._outside, this._mentions, this._check, this._copies);

  final LibraryTexts _texts;
  final OutsideUses _outside;
  final AttachmentMentions _mentions;
  final UnusedCheck _check;
  final CopyNames _copies;

  /// How many texts were read off the disk so far.
  int get textsRead => _texts.reads;

  /// The files something outside the notes uses: never to be listed as
  /// unused. When it is not complete, nothing may be offered for removal.
  @override
  Future<OutsideFiles> outside() => _outside.files();

  /// Those of [files] whose name a text has: to be listed under *Check
  /// first*.
  @override
  Future<MentionsFound> mentions(List<Attachment> files) => _mentions.of(files);

  /// What the files at [paths] are right before they are removed. The open
  /// notes have to be saved before.
  @override
  Future<UnusedVerdict> check(List<String> paths) => _check.check(paths);

  /// Whether a text still names the file at [path], a copy of the one at
  /// [instead] whose links were rewritten to name that; also when it cannot be
  /// told. Where they have one name, the path written with it says which.
  @override
  Future<bool> stillNamed(String path, {required String instead}) =>
      _copies.stillNamed(path, instead: instead);

  /// Forgets what was read, and reads no more: what is asked from here on is
  /// answered as not complete.
  @override
  void dispose() => _texts.dispose();
}
