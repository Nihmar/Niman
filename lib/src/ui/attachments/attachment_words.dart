/// What the attachment manager says of a file (#1580).
library;

import 'package:niman/src/attachments/attachment.dart';
import 'package:niman/src/attachments/attachment_filter.dart';
import 'package:niman/src/attachments/duplicates/merge_report.dart';
import 'package:niman/src/attachments/unused/attachment_mention.dart';
import 'package:niman/src/ui/attachments/attachments_controller.dart';
import 'package:niman/src/ui/shelf/catalog_format_text.dart';
import 'package:niman/src/ui/strings.dart';

/// [bytes] as the manager writes it: `980 KB`, `4.1 MB`, `1.8 GB`.
String attachmentSize(int bytes) => catalogSizeText(bytes);

/// How [file] of [list] is used, in the words of a row ([short] is a tile's):
/// in how many notes, outside them, or by nothing. Nothing is said of a book
/// no note names: it is read, not used.
String attachmentUse(
  AttachmentsController list,
  Attachment file, {
  bool short = false,
}) {
  if (file.uses > 0) {
    return short
        ? AppStrings.attachmentNotes(file.uses)
        : AppStrings.attachmentUsedIn(file.uses);
  }
  if (file.isBook) return '';
  if (list.unused.outside.contains(file.id)) {
    return AppStrings.attachmentUsedElsewhere;
  }
  return switch (list.mentionOf(file.path)) {
    AttachmentMention(:final path?) => AppStrings.attachmentNamedIn(
      attachmentNoteName(path),
    ),
    AttachmentMention(kind: AttachmentMentionKind.trash) =>
      AppStrings.attachmentNamedInTrash,
    AttachmentMention() => AppStrings.attachmentNameUnsure,
    null when list.filter == AttachmentFilter.unused =>
      AppStrings.attachmentNoUse,
    null => AppStrings.attachmentNotUsed,
  };
}

/// Why a copy of a file kept stays in its place (#1582).
String attachmentStay(MergeStay why) => switch (why) {
  MergeStay.linkNotRewritten => AppStrings.attachmentStayLink,
  MergeStay.stillNamed => AppStrings.attachmentStayNamed,
  MergeStay.changed => AppStrings.attachmentStayChanged,
  MergeStay.unsaved => AppStrings.epubRewriteUnsaved,
  MergeStay.notTrashed || MergeStay.trashOff => AppStrings.attachmentStayFile,
};

/// The note at [path] as the manager names it: its folder too, and no
/// extension.
String attachmentNoteName(String path) =>
    path.toLowerCase().endsWith('.md') && !path.toLowerCase().endsWith('/.md')
    ? path.substring(0, path.length - 3)
    : path;

/// [file] of [list] in one sentence, for a screen reader.
String attachmentLabel(AttachmentsController list, Attachment file) => [
  file.name,
  if (file.folder.isNotEmpty) file.folder,
  if (attachmentUse(list, file) case final use when use.isNotEmpty) use,
  attachmentSize(file.size),
].join(', ');
