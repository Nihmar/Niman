import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:niman/src/markdown/render/read_selection.dart';
import 'package:niman/src/markdown/render/read_selection_parts.dart';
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
  ReadSelectionParts? held;
  ReadSelectionParts? selected() => scope.parts ?? held;
  Future<String> text() async => await selected()?.gather() ?? '';

  void done() {
    if (!region.mounted) return;
    region
      ..hideToolbar()
      ..clearSelection();
  }

  VoidCallback onSelection(void Function(ReadSelection selection) act) => () {
    final parts = selected();
    done();
    if (parts == null) return;
    unawaited(
      parts.gather().then((_) {
        if (parts.selection case final selection?) act(selection);
      }),
    );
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
      for (final item in readRegionButtons(region, scope))
        if (_kindOf(item.type) case final kind?)
          SelectionCommand(
            kind: kind,
            label: selectionButtonLabel(context, item.type),
            run: item.onPressed ?? () {},
          ),
      ...systemSelectionCommands(
        context,
        text: text,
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
    text: text,
    done: done,
    hold: () => held = scope.parts,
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

/// The buttons [region] has for the selection of [scope], whose text is read
/// when one of them is pressed: a long passage a little at a time, the page
/// going on meanwhile.
List<ContextMenuButtonItem> readRegionButtons(
  SelectableRegionState region,
  ReadSelectionScope scope,
) => [
  for (final item in scope.unread(() => region.contextMenuButtonItems))
    if (item.type == ContextMenuButtonType.selectAll)
      item
    else if (item.type == ContextMenuButtonType.copy)
      item.copyWith(
        onPressed: () {
          unawaited(scope.copy());
          // What the region's own does once it has copied.
          switch (defaultTargetPlatform) {
            case TargetPlatform.android:
            case TargetPlatform.fuchsia:
              region.clearSelection();
            case TargetPlatform.iOS:
              region.hideToolbar(false);
            case TargetPlatform.linux:
            case TargetPlatform.macOS:
            case TargetPlatform.windows:
              region.hideToolbar();
          }
        },
      )
    else
      item.copyWith(onPressed: () => unawaited(_press(item, region, scope))),
];

/// Presses [item] of [region] again, now that its text is read.
Future<void> _press(
  ContextMenuButtonItem item,
  SelectableRegionState region,
  ReadSelectionScope scope,
) async {
  await scope.parts?.gather();
  if (!region.mounted) return;
  for (final read in region.contextMenuButtonItems) {
    if (read.type == item.type && read.label == item.label) {
      return read.onPressed?.call();
    }
  }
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
