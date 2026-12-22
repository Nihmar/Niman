/// The PDF viewer's selection menu for a thumb: the bar a book has.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/annotations/annotation.dart';
import 'package:niman/src/markdown/render/mark_highlight.dart';
import 'package:niman/src/ui/pdf_look_up.dart';
import 'package:niman/src/ui/selection_bar/selection_bar.dart';
import 'package:niman/src/ui/selection_bar/selection_command.dart';
import 'package:niman/src/ui/selection_bar/selection_offer.dart';
import 'package:niman/src/ui/selection_bar/selection_system.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:pdfrx/pdfrx.dart';

/// What the PDF view does with a passage of its file; null for what it
/// cannot: a PDF outside a library is neither annotated nor linked to.
typedef PdfPassageActions = ({
  Future<Annotation?> Function(PdfTextSelection selection) passage,
  void Function(Annotation passage)? annotate,
  void Function(Annotation passage)? copyLink,
  void Function(Annotation passage, HighlightColour colour)? highlight,
  Future<HighlightColour> Function()? lastColour,
});

/// The thumb's bar for a selection in the PDF viewer, beside its handles.
///
/// With nothing selected — a long press on a blank page — what is left to
/// offer is *Select all*, and the system's toolbar holds it.
Widget? pdfSelectionBar(
  BuildContext context,
  PdfViewerContextMenuBuilderParams params, {
  required PdfPassageActions actions,
  required PdfLookUp lookUp,
}) {
  final selection = params.textSelectionDelegate;
  if (!params.isTextSelectionEnabled) return null;
  if (!selection.hasSelectedText) {
    return Align(
      alignment: Alignment.topLeft,
      child: AdaptiveTextSelectionToolbar.buttonItems(
        anchors: TextSelectionToolbarAnchors(
          primaryAnchor: params.anchorA,
          secondaryAnchor: params.anchorB,
        ),
        buttonItems: [
          ContextMenuButtonItem(
            type: ContextMenuButtonType.selectAll,
            onPressed: selection.selectAllText,
          ),
        ],
      ),
    );
  }

  void done() {
    params.dismissContextMenu();
    unawaited(selection.clearTextSelection());
  }

  // The passage is read before the selection is let go.
  Future<void> onPassage(void Function(Annotation passage) act) async {
    final passage = await actions.passage(selection);
    done();
    if (passage != null) act(passage);
  }

  SelectionCommand? command(
    SelectionCommandKind kind,
    String label,
    void Function(Annotation passage)? act,
  ) => act == null
      ? null
      : SelectionCommand(
          kind: kind,
          label: label,
          run: () => unawaited(onPassage(act)),
        );

  final highlight = actions.highlight;
  final last = actions.lastColour;
  return Positioned.fill(
    key: const Key('pdf-selection-bar'),
    child: SelectionBar(
      offer: SelectionOffer(
        commands: [
          ?command(
            SelectionCommandKind.annotate,
            AppStrings.annotateAction,
            actions.annotate,
          ),
          SelectionCommand(
            kind: SelectionCommandKind.lookUp,
            label: AppStrings.lookUpAction,
            run: () => unawaited(lookUp.lookUp(params, onRead: done)),
          ),
          if (selection.isCopyAllowed)
            SelectionCommand(
              kind: SelectionCommandKind.copy,
              label: selectionButtonLabel(context, ContextMenuButtonType.copy),
              // It lets the selection go itself.
              run: () => unawaited(selection.copyTextSelection()),
            ),
          ?command(
            SelectionCommandKind.copyLink,
            AppStrings.copyPlaceLink,
            actions.copyLink,
          ),
          if (!selection.isSelectingAllText)
            SelectionCommand(
              kind: SelectionCommandKind.selectAll,
              label: selectionButtonLabel(
                context,
                ContextMenuButtonType.selectAll,
              ),
              run: () => unawaited(selection.selectAllText()),
            ),
          if (selection.isCopyAllowed)
            ...systemSelectionCommands(
              context,
              text: selection.getSelectedText,
              anchor: () => lookUp.anchorOf(params),
              done: done,
            ),
        ],
        highlight: highlight == null || last == null
            ? null
            : (
                last: last,
                run: (colour) => unawaited(
                  onPassage((passage) => highlight(passage, colour)),
                ),
              ),
        text: selection.getSelectedText,
        done: done,
        leaves: selection.isCopyAllowed,
      ),
      above: params.anchorA,
      below: params.anchorB ?? params.anchorA,
      // The anchors are the handles' own edges.
      gapAbove: _gap,
      gapBelow: _gap,
    ),
  );
}

/// Free between the handles and the bar.
const double _gap = 8;
