import 'package:flutter/foundation.dart';

/// Where a text has the name of a file no note uses (#1581): why it is under
/// *Check first*.
@immutable
final class AttachmentMention {
  /// The text of the note, or of the other file, at library-relative [path]
  /// has the name.
  const new inText(String this.path) : kind = AttachmentMentionKind.text;

  /// The text of a note in the trash has it.
  const new inTrash() : path = null, kind = AttachmentMentionKind.trash;

  /// Whether a text has it cannot be told: nothing is found by it.
  const new unsure() : path = null, kind = AttachmentMentionKind.unsure;

  /// Which of them it is.
  final AttachmentMentionKind kind;

  /// The file whose text has the name; null for the others.
  final String? path;

  @override
  bool operator ==(Object other) =>
      other is AttachmentMention && other.kind == kind && other.path == path;

  @override
  int get hashCode => Object.hash(kind, path);

  @override
  String toString() => 'AttachmentMention(${kind.name}, $path)';
}

/// What an [AttachmentMention] is.
enum AttachmentMentionKind {
  /// A text of the library has the name.
  text,

  /// A note in the trash has it.
  trash,

  /// It cannot be told.
  unsure,
}
