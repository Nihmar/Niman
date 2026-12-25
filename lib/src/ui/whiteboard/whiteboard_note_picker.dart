/// Chooses a file of the library to add to a whiteboard (#1610), or to show
/// in a card whose file is gone.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_file_panel.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_project.dart';

/// Opens the picker over [findNotes], answering a library-relative path or
/// null when closed; null [findNotes] offers no picker.
///
/// [recent] is listed before anything is typed, the files [present] on the
/// whiteboard are marked, and [exclude], the whiteboard itself, is not
/// offered. [title] says what the file is for; by default, to be added.
/// [fromDevice], when there is one, is a button that asks for a file outside
/// the library, and answers the path it was brought in to.
Future<String?> showWhiteboardNotePicker(
  BuildContext context, {
  required Future<List<String>> Function(String query)? findNotes,
  Future<List<String>> Function()? recent,
  Set<String> present = const {},
  String? exclude,
  String? title,
  WhiteboardProject? project,
  Future<String?> Function()? fromDevice,
}) {
  if (findNotes == null) return Future.value();
  return showDialog<String>(
    context: context,
    builder: (context) => AlertDialog(
      key: const Key('whiteboard-note-picker'),
      title: Text(title ?? AppStrings.whiteboardAddFromLibrary),
      content: SizedBox(
        width: 420,
        height: 420,
        child: WhiteboardFilePanel(
          find: findNotes,
          recent: recent,
          present: present,
          exclude: exclude,
          project: project,
          onPicked: (path) => Navigator.pop(context, path),
        ),
      ),
      actions: [
        if (fromDevice != null)
          TextButton(
            key: const Key('whiteboard-note-picker-device'),
            onPressed: () async {
              final path = await fromDevice();
              if (path != null && context.mounted) Navigator.pop(context, path);
            },
            child: Text(AppStrings.fileFromDevice),
          ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(AppStrings.actionCancel),
        ),
      ],
    ),
  );
}
