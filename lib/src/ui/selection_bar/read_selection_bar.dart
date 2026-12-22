import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:niman/src/markdown/render/read_selection.dart';
import 'package:niman/src/ui/selection_bar/selection_bar.dart';
import 'package:niman/src/ui/selection_bar/selection_command.dart';
import 'package:niman/src/ui/selection_bar/selection_offer.dart';
import 'package:niman/src/ui/selection_bar/selection_system.dart';
import 'package:niman/src/ui/strings.dart';

/// The thumb's bar for what is selected in [region], a read view's text:
/// its [actions], and what the region and the system do with any text.
///
/// [scope] says what is selected, asked as a command runs: the blocks report
/// it after the bar is built.
Widget readSelectionBar(
  BuildContext context,
  SelectableRegionState region, {
  required TextSelectionToolbarAnchors anchors,
  required ReadSelectionScope scope,
  required List<ReadSelectionAction> actions,
}) {
  // What was selected as More opened, for a command chosen in its sheet: a
  // change of the page under it may have dropped the selection.
  ReadSelection? held;
  var heldText = '';
  ReadSelection? selected() => scope.selection ?? held;
  String text() => scope.text.isEmpty ? heldText : scope.text;

  void done() {
    if (!region.mounted) return;
    region
      ..hideToolbar()
      ..clearSelection();
  }

  VoidCallback onSelection(void Function(ReadSelection selection) act) => () {
    final selection = selected();
    done();
    if (selection != null) act(selection);
  };

  final highlight = actions.whereType<ReadHighlightAction>().firstOrNull;
  final offer = SelectionOffer(
    commands: [
      for (final action in actions)
        if (action != highlight)
          SelectionCommand(
            kind: action.kind,
            // The bar has room for a word, where a menu has it for a phrase.
            label: action.kind == SelectionCommandKind.listen
                ? AppStrings.selectionListen
                : action.label,
            run: onSelection(action.onPressed),
          ),
      for (final item in region.contextMenuButtonItems)
        if (_kindOf(item.type) case final kind?)
          SelectionCommand(
            kind: kind,
            label: selectionButtonLabel(context, item.type),
            run: item.onPressed ?? () {},
          ),
      ...systemSelectionCommands(
        context,
        text: () async => text(),
        anchor: () => selected()?.anchor,
        done: done,
      ),
    ],
    highlight: highlight == null
        ? null
        : (
            last: highlight.last,
            run: (colour) => onSelection(
              (selection) => highlight.highlightIn(selection, colour),
            )(),
          ),
    text: () async => text(),
    done: done,
    hold: () {
      held = scope.selection;
      heldText = scope.text;
    },
  );
  final above = anchors.primaryAnchor;
  final bar = SelectionBar(
    offer: offer,
    above: above,
    below: anchors.secondaryAnchor ?? above,
    gapAbove: defaultTargetPlatform == TargetPlatform.iOS
        ? _iosGapAbove
        : _gapAbove,
    gapBelow: _gapBelow,
  );
  // Flutter captures the themes of the overlay the bar is drawn in, the
  // app's: a book's are its look's, further down.
  final navigator = Navigator.maybeOf(region.context, rootNavigator: true);
  return InheritedTheme.capture(
    from: region.context,
    to: navigator?.context,
  ).wrap(bar);
}

/// Free over the words, where Android's handles never stand.
const double _gapAbove = 10;

/// Free over them on iOS, whose first handle has its knob there.
const double _iosGapAbove = 20;

/// Free under the words: the handles, 22 high, and what is left over them.
const double _gapBelow = 30;

/// The commands the region's own buttons are: the others — sharing, and the
/// apps of Android, which come with no icon and with whatever name the
/// system resolves — are offered by Niman's own.
SelectionCommandKind? _kindOf(ContextMenuButtonType type) => switch (type) {
  ContextMenuButtonType.copy => SelectionCommandKind.copy,
  ContextMenuButtonType.selectAll => SelectionCommandKind.selectAll,
  _ => null,
};
