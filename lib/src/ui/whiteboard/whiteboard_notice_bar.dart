/// The snack bar that says what happened to a whiteboard's file (#1608,
/// #1613).
library;

import 'package:flutter/material.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_notice.dart';
import 'package:path/path.dart' as p;

/// Says [notice] of the whiteboard at [path]; one that is gone can be saved
/// again with [retry], and a text kept twice settled with [choose].
SnackBar whiteboardNoticeBar(
  WhiteboardNotice notice, {
  required String path,
  required VoidCallback retry,
  required VoidCallback choose,
}) => SnackBar(
  // An action would keep it up until it is dismissed by hand (#508).
  persist: false,
  content: Text(switch (notice) {
    .textKeptTwice => AppStrings.whiteboardKeptTwice(
      p.basenameWithoutExtension(path),
    ),
    .otherVersionKept => AppStrings.whiteboardChangedOnDisk,
    .saveFailed => AppStrings.whiteboardSaveFailed,
    .fileGone => AppStrings.whiteboardGone,
    .idTwice => AppStrings.whiteboardIdTwice,
  }),
  action: switch (notice) {
    .fileGone => SnackBarAction(
      label: AppStrings.whiteboardSaveAgain,
      onPressed: retry,
    ),
    .textKeptTwice => SnackBarAction(
      label: AppStrings.whiteboardChooseText,
      onPressed: choose,
    ),
    .otherVersionKept || .saveFailed || .idTwice => null,
  },
);
