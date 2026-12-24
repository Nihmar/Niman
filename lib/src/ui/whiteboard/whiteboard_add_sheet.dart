/// What can be added to a whiteboard (#1610): the sheet of the phone's *Add*
/// and the desktop's menu.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/ui/action_sheet.dart';
import 'package:niman/src/ui/strings.dart';

/// A kind of card to add.
enum WhiteboardAddKind {
  /// A text written on the whiteboard.
  text(Icons.notes_outlined),

  /// A note, or another file, the library already has.
  libraryFile(Icons.description_outlined),

  /// A note made for this whiteboard.
  newNote(Icons.note_add_outlined),

  /// A picture or a file from outside the library.
  systemFile(Icons.image_outlined),

  /// The address of a web page.
  webPage(Icons.public_outlined),

  /// A group.
  group(Icons.select_all_outlined);

  new(this.icon);

  /// The icon it is offered with.
  final IconData icon;

  /// The words it is offered with.
  String get label => switch (this) {
    text => AppStrings.whiteboardKindText,
    libraryFile => AppStrings.whiteboardAddLibraryNote,
    newNote => AppStrings.newNoteTitle,
    systemFile => AppStrings.whiteboardAddSystemFile,
    webPage => AppStrings.whiteboardKindPage,
    group => AppStrings.whiteboardKindGroup,
  };
}

/// Asks what to add in the middle of the screen: null when closed without an
/// answer. A sheet from the bottom on a phone, a menu at [context]'s own
/// widget, the button pressed, on a [desktop].
Future<WhiteboardAddKind?> showWhiteboardAddSheet(
  BuildContext context, {
  required bool desktop,
}) => showActionSheet<WhiteboardAddKind>(
  context,
  sheetKey: const Key('whiteboard-add-sheet'),
  title: AppStrings.whiteboardAddHere,
  anchored: desktop,
  anchor: desktop ? menuAnchorOf(context) : null,
  items: (context) => [
    for (final kind in WhiteboardAddKind.values)
      ListTile(
        key: Key('whiteboard-add-${kind.name}'),
        leading: Icon(kind.icon),
        title: Text(kind.label),
        onTap: () => Navigator.pop(context, kind),
      ),
  ],
);
