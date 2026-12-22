/// What a selection of a book offers (#1383, #1276, #626, #284, #1535):
/// looking it up — first, in a pointer's menu — reading aloud
/// from it, highlighting it, annotating it and a link to it, in a library;
/// editing from it, where the book can be edited, last; copying it,
/// anywhere.
library;

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:niman/src/annotations/annotation.dart';
import 'package:niman/src/annotations/annotation_mark_source.dart';
import 'package:niman/src/epub/epub_document.dart';
import 'package:niman/src/markdown/render/mark_highlight.dart';
import 'package:niman/src/markdown/render/read_selection.dart';
import 'package:niman/src/ui/dictionary_look_up_action.dart';
import 'package:niman/src/ui/dictionary_lookup_flow.dart';
import 'package:niman/src/ui/epub_pane.dart';
import 'package:niman/src/ui/epub_places.dart';
import 'package:niman/src/ui/file_marks.dart';
import 'package:niman/src/ui/highlight_menu.dart';
import 'package:niman/src/ui/place_link_button.dart';
import 'package:niman/src/ui/selection_bar/selection_command.dart';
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
}) {
  void highlight(
    AnnotationMarkSource source,
    ReadSelection selection, [
    HighlightColour? colour,
  ]) {
    final annotation = places.selectionAnnotation(selection);
    if (annotation == null) return;
    unawaited(
      highlightPassage(
        context,
        source,
        annotation,
        colour: colour,
      ).then((_) => marks?.refresh()),
    );
  }

  return [
    lookUpReadAction(
      context,
      surface: DictionarySurface.book,
      language: document?.language,
      annotate: (selection) {
        if (pane.positions == null || pane.onAnnotate == null) return null;
        final annotation = places.selectionAnnotation(selection);
        if (annotation == null) return null;
        return (definition) async =>
            annotate(annotation.withComment(definition));
      },
    ),
    if (readAloud != null)
      ReadSelectionAction(
        kind: SelectionCommandKind.listen,
        label: AppStrings.readAloudFromHere,
        onPressed: (selection) => readAloud(selection.line),
      ),
    if (pane.marks case final source? when pane.positions != null)
      ReadHighlightAction(
        label: AppStrings.highlightAction,
        onPressed: (selection) => highlight(source, selection),
        highlightIn: (selection, colour) =>
            highlight(source, selection, colour),
        last: () => source.colour,
      ),
    if (pane.positions != null && pane.onAnnotate != null)
      ReadSelectionAction(
        kind: SelectionCommandKind.annotate,
        label: AppStrings.annotateAction,
        onPressed: (selection) =>
            annotate(places.selectionAnnotation(selection)),
      ),
    if (pane.positions != null)
      ReadSelectionAction(
        kind: SelectionCommandKind.copyLink,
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
}
