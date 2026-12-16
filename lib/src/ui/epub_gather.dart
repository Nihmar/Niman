/// A book's highlights and annotations gathered (#1474), from its reader.
library;

import 'package:flutter/widgets.dart';
import 'package:niman/src/epub/epub_document.dart';
import 'package:niman/src/ui/epub_pane.dart';
import 'package:niman/src/ui/gather_groups.dart';
import 'package:niman/src/ui/gather_highlights.dart';

/// Gathers the highlights and annotations of the book [pane] shows, under
/// the contents of [document]. Nothing outside a library.
Future<void> gatherEpubMarks(
  BuildContext context,
  EpubPane pane,
  EpubDocument document,
) async {
  final source = pane.marks;
  final key = pane.positions?.keyOf(pane.path);
  if (source == null || key == null) return;
  await showGatheredMarks(
    context,
    source: source,
    path: key,
    linkType: pane.linkType,
    groupOf: (place) => epubGatherGroup(document, place),
  );
}
