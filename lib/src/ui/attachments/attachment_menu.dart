/// The menu of a file in the attachment manager (#1580).
library;

import 'package:flutter/material.dart';
import 'package:niman/src/attachments/attachment.dart';
import 'package:niman/src/ui/action_sheet.dart';
import 'package:niman/src/ui/attachments/attachment_words.dart';
import 'package:niman/src/ui/file_tree_context.dart';
import 'package:niman/src/ui/pointer_menu.dart';
import 'package:niman/src/ui/strings.dart';

/// What can be done to a file.
enum AttachmentAction {
  /// Shows it in the note's place.
  open,

  /// Lists the notes that use it, or opens the text that has its name.
  uses,

  /// Gives it another name.
  rename,

  /// Moves it to another folder.
  move,

  /// Copies the link to it.
  copyLink,

  /// Shows it in the system's file manager, on the desktops.
  reveal,

  /// Starts a selection with it.
  select,

  /// Moves it to the trash.
  delete,
}

/// Asks what to do to [file], at [anchor]; to the [selected] files when it is
/// one of a selection, of which only what can be done to several is offered.
/// [named] is the text to look at first, that has its name and no link to it.
Future<AttachmentAction?> showAttachmentMenu(
  BuildContext context, {
  required Attachment file,
  required int? selected,
  required String? named,
  required Rect? anchor,
}) => showActionSheet<AttachmentAction>(
  context,
  anchor: anchor,
  sheetKey: const Key('attachment-menu'),
  title: selected == null ? file.name : AppStrings.treeMarkedCount(selected),
  items: (context) => [
    if (selected == null) ...[
      _entry(
        context,
        AttachmentAction.open,
        Icons.open_in_new_outlined,
        AppStrings.actionOpen,
      ),
      if (file.uses > 0)
        _entry(
          context,
          AttachmentAction.uses,
          Icons.link_outlined,
          AppStrings.attachmentUsedIn(file.uses),
        )
      else if (named != null)
        _entry(
          context,
          AttachmentAction.uses,
          Icons.link_outlined,
          AppStrings.attachmentNamedIn(attachmentNoteName(named)),
        ),
      Divider(height: Theme.of(context).menuDividerHeight),
      _entry(
        context,
        AttachmentAction.rename,
        Icons.drive_file_rename_outline,
        AppStrings.actionRename,
      ),
    ],
    _entry(
      context,
      AttachmentAction.move,
      Icons.drive_file_move_outline,
      AppStrings.actionMove,
    ),
    if (selected == null) ...[
      _entry(
        context,
        AttachmentAction.copyLink,
        Icons.data_array_outlined,
        AppStrings.copyAsWikilinkAction,
      ),
      if (supportsTreeContextActions)
        _entry(
          context,
          AttachmentAction.reveal,
          Icons.folder_open_outlined,
          AppStrings.openInFileManager,
        ),
      _entry(
        context,
        AttachmentAction.select,
        Icons.check_box_outlined,
        AppStrings.selectRowAction,
      ),
    ],
    Divider(height: Theme.of(context).menuDividerHeight),
    _entry(
      context,
      AttachmentAction.delete,
      Icons.delete_outline,
      AppStrings.actionDelete,
    ),
  ],
);

Widget _entry(
  BuildContext context,
  AttachmentAction action,
  IconData icon,
  String label,
) {
  final color = action == AttachmentAction.delete
      ? Theme.of(context).colorScheme.error
      : null;
  return ListTile(
    key: Key('attachment-menu-${action.name}'),
    leading: Icon(icon),
    title: Text(label),
    iconColor: color,
    textColor: color,
    onTap: () => Navigator.pop(context, action),
  );
}
