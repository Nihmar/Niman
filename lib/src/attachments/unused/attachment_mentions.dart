import 'package:niman/src/attachments/attachment.dart';
import 'package:niman/src/attachments/unused/attachment_mention.dart';
import 'package:niman/src/attachments/unused/library_texts.dart';
import 'package:niman/src/attachments/unused/name_needle.dart';
import 'package:niman/src/attachments/unused/notes_naming.dart';
import 'package:niman/src/attachments/unused/text_names.dart';
import 'package:niman/src/attachments/unused/texts_listed.dart';
import 'package:niman/src/attachments/unused/written_forms.dart';

/// The files whose name a text has, by path, and whether every text was
/// looked in: when it was not, a file that is not here may be named too.
typedef MentionsFound = ({
  Map<String, AttachmentMention> byPath,
  bool complete,
});

/// Finds the texts that have the name of a file no note uses (#1581): in the
/// word index for the notes, in the texts read for what it does not hold.
///
/// One too many is a file to check first; one too few would be a file thrown
/// away that something names.
final class AttachmentMentions {
  /// Mentions in the notes of [_notes] and in the texts of
  /// [_listed], which [_texts] reads.
  const new({
    required this._notes,
    required this._listed,
    required this._texts,
  });

  final LibraryTexts _texts;
  final TextsListed _listed;
  final NotesNaming _notes;

  /// The mentions of [files]. With [fresh] the disk is asked what changed,
  /// not the index. With a [needle], the one of the only file of [files],
  /// the texts without it are not read (`name_needle.dart`).
  Future<MentionsFound> of(
    List<Attachment> files, {
    bool fresh = false,
    NameNeedle? needle,
  }) async {
    if (files.isEmpty) {
      return (byPath: const <String, AttachmentMention>{}, complete: true);
    }
    final listed = await _listed.list();
    final texts = await _texts.read(listed.texts, fresh: fresh, needle: needle);
    final trash = await _texts.trashed(needle: needle);
    final stems = await _notes.ofStems(files);
    var complete = listed.complete && texts.complete && trash.complete;
    final found = <String, AttachmentMention>{};
    final matches = await NotesNaming.matchesOf([
      for (final file in files) file.path,
    ]);
    for (final (at, file) in files.indexed) {
      final sought = SoughtName(file.path);
      var note = await _notes.first(matches[at]) ?? stems[file.path];
      var unsure = false;
      if (note == null && !canBeFound(file.name)) {
        final candidates = await _notes.withExtension(file);
        unsure = candidates == null;
        final read = await _texts.read(candidates ?? const [], fresh: fresh);
        complete = complete && read.complete;
        note = _textWith(sought, read, file.path);
      }
      note ??= _textWith(sought, texts, file.path);
      if (note != null) {
        found[file.path] = AttachmentMention.inText(note);
      } else if (trash.texts.values.any((it) => it.names.mayName(sought))) {
        found[file.path] = const AttachmentMention.inTrash();
      } else if (unsure) {
        found[file.path] = const AttachmentMention.unsure();
      }
    }
    return (byPath: found, complete: complete);
  }

  /// The text of [read] that names [sought], but the file itself, at [path].
  static String? _textWith(SoughtName sought, TextsRead read, String path) {
    for (final MapEntry(key: from, value: text) in read.texts.entries) {
      if (from != path && text.names.mayName(sought)) return from;
    }
    return null;
  }
}
