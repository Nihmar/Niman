/// What a selection of a book offers (#1383, #1276, #626, #284, #1535):
/// looking it up — first, where a phone keeps it in sight — reading aloud
/// from it, highlighting it, annotating it and a link to it, in a library;
/// editing from it, where the book can be edited, last; copying it,
/// anywhere.
library;

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:niman/src/annotations/annotation.dart';
import 'package:niman/src/epub/epub_document.dart';
import 'package:niman/src/markdown/render/read_selection.dart';
import 'package:niman/src/ui/dictionary_look_up_action.dart';
import 'package:niman/src/ui/dictionary_lookup_flow.dart';
import 'package:niman/src/ui/epub_pane.dart';
import 'package:niman/src/ui/epub_places.dart';
import 'package:niman/src/ui/file_marks.dart';
import 'package:niman/src/ui/highlight_menu.dart';
import 'package:niman/src/ui/place_link_button.dart';
import 'package:niman/src/ui/strings.dart';

/// The actions of the selection of [pane]'s book [document].
///
/// [readAloud] reads aloud from a line; null where nothing reads aloud.
/// [annotate] hands an annotation over to the library's companion note.
List<ReadSelectionAction> epubSelectionActions({
  required BuildContext context,
  required EpubPane pane,
  required EpubDocument? document,
  required EpubPlaces places,
  required FileMarks? marks,
  required void Function(int line)? readAloud,
  required ReadSelectionAction? edit,
  required void Function(Annotation? annotation) annotate,
}) => [
  lookUpReadAction(
    context,
    surface: DictionarySurface.book,
    language: document?.language,
    annotate: (selection) {
      if (pane.positions == null || pane.onAnnotate == null) return null;
      final annotation = places.selectionAnnotation(selection);
      if (annotation == null) return null;
      return (definition) async => annotate(annotation.withComment(definition));
    },
  ),
  if (readAloud != null)
    ReadSelectionAction(
      label: AppStrings.readAloudFromHere,
      onPressed: (selection) => readAloud(selection.line),
    ),
  if (pane.positions != null && pane.marks != null)
    ReadSelectionAction(
      label: AppStrings.highlightAction,
      onPressed: (selection) {
        final source = pane.marks;
        final annotation = places.selectionAnnotation(selection);
        if (source == null || annotation == null) return;
        unawaited(
          highlightPassage(
            context,
            source,
            annotation,
          ).then((_) => marks?.refresh()),
        );
      },
    ),
  if (pane.positions != null && pane.onAnnotate != null)
    ReadSelectionAction(
      label: AppStrings.annotateAction,
      onPressed: (selection) => annotate(places.selectionAnnotation(selection)),
    ),
  if (pane.positions != null)
    ReadSelectionAction(
      label: AppStrings.copyPlaceLink,
      onPressed: (selection) {
        final at = places.selected(selection);
        if (at != null) {
          unawaited(copyPlaceLink(context, at, pane.linkType));
        }
      },
    ),
  ?edit,
];
