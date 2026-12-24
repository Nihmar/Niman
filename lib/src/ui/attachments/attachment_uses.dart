/// The notes and the whiteboards that use a file of the attachment manager
/// (#1580).
library;

import 'package:flutter/material.dart';
import 'package:niman/src/attachments/attachment.dart';
import 'package:niman/src/attachments/library_attachments.dart';
import 'package:niman/src/ui/action_sheet.dart';
import 'package:niman/src/ui/attachments/attachment_words.dart';
import 'package:niman/src/ui/file_family.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/whiteboard/whiteboard_path.dart';

/// Lists the notes and the whiteboards that use [file], at [anchor], and
/// answers the path of the one chosen.
Future<String?> showAttachmentUses(
  BuildContext context, {
  required Attachment file,
  required LibraryAttachments attachments,
  required Rect? anchor,
}) async {
  final notes = await attachments.queries.usersOf(file.id);
  if (!context.mounted || notes.isEmpty) return null;
  final more = file.uses - notes.length;
  return await showActionSheet<String>(
    context,
    anchor: anchor,
    sheetKey: const Key('attachment-uses'),
    title: AppStrings.attachmentUsedIn(file.uses),
    items: (context) => [
      for (final note in notes)
        ListTile(
          key: Key('attachment-use-$note'),
          leading: Icon(
            isWhiteboardPath(note)
                ? FileFamily.whiteboard.outline
                : Icons.description_outlined,
          ),
          title: Text(
            attachmentNoteName(note),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          onTap: () => Navigator.pop(context, note),
        ),
      if (more > 0) ListTile(enabled: false, title: Text('+ $more')),
    ],
  );
}
