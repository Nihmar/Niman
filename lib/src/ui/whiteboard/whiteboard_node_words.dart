/// A whiteboard's cards and arrows in words, for the List (#1611) and for a
/// screen reader.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/ui/file_family.dart';
import 'package:niman/src/ui/file_icon.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/whiteboard/whiteboard_document.dart';
import 'package:niman/src/whiteboard/whiteboard_list_rows.dart';
import 'package:niman/src/whiteboard/whiteboard_outline.dart';

/// What [node] is called, in words where it has no name of its own.
String whiteboardNodeTitle(WhiteboardNode node) {
  final name = whiteboardNodeName(node);
  if (name.isNotEmpty) return name;
  if (node.isText) return AppStrings.whiteboardEmptyText;
  if (node.isGroup) return AppStrings.whiteboardUnnamedGroup;
  return whiteboardNodeKind(node);
}

/// What kind of card [node] is.
String whiteboardNodeKind(WhiteboardNode node) => switch (node.type) {
  'text' => AppStrings.whiteboardKindText,
  'link' => AppStrings.whiteboardKindPage,
  'group' => AppStrings.whiteboardKindGroup,
  'file' => switch (fileFamilyOf(node.file ?? '')) {
    FileFamily.note => AppStrings.whiteboardKindNote,
    FileFamily.image => AppStrings.whiteboardKindPicture,
    FileFamily.book => AppStrings.whiteboardKindBook,
    FileFamily.pdf => AppStrings.whiteboardKindPdf,
    FileFamily.comic => AppStrings.whiteboardKindComic,
    FileFamily.audio => AppStrings.whiteboardKindAudio,
    FileFamily.video => AppStrings.whiteboardKindVideo,
    FileFamily.whiteboard => AppStrings.whiteboardKindWhiteboard,
    _ => AppStrings.whiteboardKindFile,
  },
  _ => AppStrings.whiteboardKindOther,
};

/// The icon of [node]'s kind.
IconData whiteboardNodeIcon(WhiteboardNode node) => switch (node.type) {
  'text' => Icons.notes_outlined,
  'file' => fileIconFor(node.file ?? ''),
  'link' => Icons.public_outlined,
  'group' => Icons.select_all_outlined,
  _ => Icons.crop_square_outlined,
};

/// [arrows] as they are written beside their icon: `label: name, name`.
String whiteboardArrowsText(WhiteboardListArrows arrows) {
  final names = arrows.others.map(whiteboardNodeTitle).join(', ');
  return arrows.label.isEmpty ? names : '${arrows.label}: $names';
}

/// [arrows] as a screen reader says them, which way they go included.
String whiteboardArrowsWords(WhiteboardListArrows arrows) {
  final names = arrows.others.map(whiteboardNodeTitle).join(', ');
  final words = switch (arrows.way) {
    WhiteboardArrowWay.to => AppStrings.whiteboardArrowTo(names),
    WhiteboardArrowWay.from => AppStrings.whiteboardArrowFrom(names),
    WhiteboardArrowWay.both => AppStrings.whiteboardArrowBoth(names),
    WhiteboardArrowWay.line => AppStrings.whiteboardArrowLine(names),
  };
  return arrows.label.isEmpty ? words : '$words, ${arrows.label}';
}

/// The icon of arrows that go [way].
IconData whiteboardArrowIcon(WhiteboardArrowWay way) => switch (way) {
  WhiteboardArrowWay.to => Icons.arrow_forward,
  WhiteboardArrowWay.from => Icons.arrow_back,
  WhiteboardArrowWay.both => Icons.swap_horiz,
  WhiteboardArrowWay.line => Icons.remove,
};
