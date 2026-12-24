/// What can be added to a whiteboard, asked in a sheet (#1611).
library;

import 'package:flutter/material.dart';
import 'package:niman/src/ui/strings.dart';

/// A thing to add to a whiteboard.
enum WhiteboardAddKind {
  /// A text card.
  text,

  /// A note or a file of the library.
  libraryFile,

  /// A note made for the whiteboard.
  newNote,

  /// A file of the system, copied into the library.
  systemFile,

  /// A web page.
  webPage,

  /// A group.
  group,
}

/// Asks what to add; null when it is closed.
Future<WhiteboardAddKind?> showWhiteboardAddSheet(
  BuildContext context, {
  required bool desktop,
}) {
  Widget list(BuildContext context) => ListView(
    shrinkWrap: true,
    children: [
      for (final kind in WhiteboardAddKind.values)
        ListTile(
          key: Key('whiteboard-add-sheet-${kind.name}'),
          leading: Icon(whiteboardAddIcon(kind)),
          title: Text(whiteboardAddLabel(kind)),
          onTap: () => Navigator.pop(context, kind),
        ),
    ],
  );
  return desktop
      ? showDialog<WhiteboardAddKind>(
          context: context,
          builder: (context) =>
              Dialog(child: SizedBox(width: 320, child: list(context))),
        )
      : showModalBottomSheet<WhiteboardAddKind>(
          context: context,
          builder: (context) => SafeArea(child: list(context)),
        );
}

/// The icon of [kind].
IconData whiteboardAddIcon(WhiteboardAddKind kind) => switch (kind) {
  WhiteboardAddKind.text => Icons.title,
  WhiteboardAddKind.libraryFile => Icons.description_outlined,
  WhiteboardAddKind.newNote => Icons.note_add_outlined,
  WhiteboardAddKind.systemFile => Icons.image_outlined,
  WhiteboardAddKind.webPage => Icons.language,
  WhiteboardAddKind.group => Icons.select_all_outlined,
};

/// The name of [kind].
String whiteboardAddLabel(WhiteboardAddKind kind) => switch (kind) {
  WhiteboardAddKind.text => AppStrings.whiteboardAddText,
  WhiteboardAddKind.libraryFile => AppStrings.whiteboardAddFromLibrary,
  WhiteboardAddKind.newNote => AppStrings.newNoteTitle,
  WhiteboardAddKind.systemFile => AppStrings.whiteboardAddPictureOrFile,
  WhiteboardAddKind.webPage => AppStrings.whiteboardAddWebPage,
  WhiteboardAddKind.group => AppStrings.whiteboardAddGroup,
};
