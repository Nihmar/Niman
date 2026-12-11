/// A PDF's contents, as a sheet from its row (#1472): the entries indented
/// by depth, the one being read marked, a tap jumping.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/ui/action_sheet.dart';
import 'package:niman/src/ui/pdf_contents.dart';
import 'package:niman/src/ui/strings.dart';

/// Shows [entries], the one [page] (from 1) is under marked; the page of
/// the entry picked, or null. A pointer's menu grows from [anchor], the
/// control that opened it.
Future<int?> showPdfContents(
  BuildContext context,
  List<PdfContentsEntry> entries,
  int page, {
  Rect? anchor,
}) {
  final current = pdfContentsEntryAt(entries, page);
  return showActionSheet<int>(
    context,
    sheetKey: const Key('pdf-contents'),
    anchor: anchor,
    title: AppStrings.outlineTooltip,
    items: (context) => [
      for (final (index, entry) in entries.indexed)
        ListTile(
          key: Key('pdf-contents-$index'),
          dense: true,
          selected: index == current,
          enabled: entry.page != null,
          contentPadding: EdgeInsetsDirectional.only(
            start: 16 + 16.0 * entry.depth,
            end: 16,
          ),
          title: Text(
            entry.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          onTap: () => Navigator.of(context).pop(entry.page),
        ),
    ],
  );
}
