/// A reader's contents in a sheet, for a thumb with no room for the panel.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:niman/src/ui/panel_sheet.dart';
import 'package:niman/src/ui/reader_contents/reader_contents.dart';
import 'package:niman/src/ui/reader_contents/reader_contents_view.dart';

/// Shows [entries], opened at the one being read, [current]; resolves to the
/// index of the one picked, or null when the sheet was dismissed. Their
/// editing, [edit], takes the sheet's place.
Future<int?> showReaderContentsSheet(
  BuildContext context,
  List<ReaderContentsEntry> entries,
  ValueListenable<int> current, {
  ReaderContentsEdit? edit,
}) => showPanelSheet<int>(
  context,
  sheetKey: 'reader-contents-sheet',
  panel: Builder(
    builder: (context) => Padding(
      // The filter's keyboard comes up over the sheet's end.
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: ReaderContentsView(
        entries: entries,
        current: current,
        edit: switch (edit) {
          (run: final run?, :final reason) => (
            run: () {
              Navigator.of(context).pop();
              run();
            },
            reason: reason,
          ),
          _ => edit,
        },
        onPick: (index, {required byKey}) => Navigator.of(context).pop(index),
        onLeave: () => Navigator.of(context).pop(),
      ),
    ),
  ),
);
