/// A reader's pages in a sheet, for a thumb with no room for the panel.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:niman/src/ui/panel_sheet.dart';
import 'package:niman/src/ui/reader_contents/reader_pages.dart';
import 'package:niman/src/ui/reader_contents/reader_pages_view.dart';

/// Shows [pages], the page being read, [current], outlined; resolves to the
/// page picked, from 0, or null when the sheet was dismissed.
Future<int?> showReaderPagesSheet(
  BuildContext context,
  ReaderPages pages,
  ValueListenable<int> current,
) => showPanelSheet<int>(
  context,
  sheetKey: pages.sheetKey,
  panel: Builder(
    builder: (context) => ReaderPagesView(
      pages: pages,
      current: current,
      onPick: (page) => Navigator.of(context).pop(page),
      onLeave: () => Navigator.of(context).pop(),
    ),
  ),
);
