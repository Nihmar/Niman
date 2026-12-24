/// The words for what changed on a card or an arrow between two versions of a
/// whiteboard (#1608): what the fields of the file mean to who drew it.
library;

import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/whiteboard/whiteboard_compare.dart';
import 'package:niman/src/whiteboard/whiteboard_document.dart';

/// What happened to a changed card, each thing once.
List<String> whiteboardCardWords(WhiteboardCardChange change) => _words(
  change.fields,
  (field) => switch (field) {
    'x' || 'y' => AppStrings.epubReviewKindMoved,
    'width' || 'height' => AppStrings.whiteboardChangedSize,
    'text' => AppStrings.whiteboardChangedText,
    'color' => AppStrings.whiteboardChangedColor,
    'label' => AppStrings.whiteboardChangedName,
    'file' => AppStrings.whiteboardChangedFile,
    'subpath' => AppStrings.whiteboardChangedPart,
    'url' => AppStrings.whiteboardChangedAddress,
    'background' || 'backgroundStyle' => AppStrings.whiteboardChangedBackground,
    'type' => AppStrings.whiteboardChangedKind,
    _ => AppStrings.whiteboardChangedOther,
  },
);

/// What happened to a changed arrow, each thing once.
List<String> whiteboardArrowWords(WhiteboardEdgeChange change) => _words(
  change.fields,
  (field) => switch (field) {
    'fromNode' || 'toNode' => AppStrings.whiteboardChangedCards,
    'fromSide' ||
    'toSide' ||
    'fromEnd' ||
    'toEnd' => AppStrings.whiteboardChangedEnds,
    'color' => AppStrings.whiteboardChangedColor,
    'label' => AppStrings.whiteboardChangedLabel,
    _ => AppStrings.whiteboardChangedOther,
  },
);

/// The words written on a changed card before and now, where they differ: its
/// text, the file it shows, its address or its name. Null when none did.
({String before, String after})? whiteboardCardRewording(
  WhiteboardCardChange change,
) {
  final before = change.before;
  if (before == null || change.kind != WhiteboardChangeKind.changed) {
    return null;
  }
  String? wordsOf(WhiteboardNode node) => switch (node.type) {
    'text' => node.text,
    'file' => '${node.file ?? ''}${node.subpath ?? ''}',
    'link' => node.url,
    'group' => node.label,
    _ => null,
  };
  final was = wordsOf(before) ?? '';
  final now = wordsOf(change.node) ?? '';
  return was == now ? null : (before: was, after: now);
}

List<String> _words(List<String> fields, String Function(String field) word) =>
    {for (final field in fields) word(field)}.toList();
