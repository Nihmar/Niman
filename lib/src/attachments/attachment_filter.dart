import 'package:niman/src/attachments/attachment_kind.dart';

/// What the attachment manager lists (#1580).
enum AttachmentFilter {
  /// Every file that is not a note.
  all,

  /// The pictures.
  images(kind: AttachmentKind.image),

  /// The sounds.
  audio(kind: AttachmentKind.audio),

  /// The documents, the books among them.
  documents(kind: AttachmentKind.document),

  /// The rest.
  other(kind: AttachmentKind.other),

  /// What nothing uses, the books left out (#1581).
  unused,

  /// The files that are the same file twice (#1582).
  duplicates;

  new({this.kind});

  /// The one kind it lists; null for one that is not of a kind.
  final AttachmentKind? kind;
}
