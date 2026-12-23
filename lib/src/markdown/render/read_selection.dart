/// Selecting text in the read view (#283): Flutter's own selection over the
/// blocks — handles and a bar on a phone, a mouse drag and a context
/// menu on desktop, Ctrl+C and Ctrl+A with the keyboard — and where the
/// selection is, in the note's own terms: the block it starts in and its
/// characters there.
///
/// Every block is a `SelectableBlock`, known to a [ReadSelectionScope] by its
/// first line; the scope keeps the selection's two edges by those lines, and
/// answers with a [ReadSelection]: the first block's first line, the
/// selection's start in that block's text, its end when it ends in the same
/// block, and the text selected. The characters are those of the block as
/// drawn — the text a reader sees, which a highlight of them paints back
/// (`RangeHighlight`).
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/editor/selection_buttons_menu.dart';
import 'package:niman/src/markdown/render/mark_highlight.dart';
import 'package:niman/src/markdown/render/read_selected_area.dart';
import 'package:niman/src/markdown/render/read_selection_parts.dart';
import 'package:niman/src/markdown/render/read_selection_scope.dart';
import 'package:niman/src/ui/app_shortcuts.dart';
import 'package:niman/src/ui/pointer_density.dart';
import 'package:niman/src/ui/selection_bar/read_selection_bar.dart';
import 'package:niman/src/ui/selection_bar/selection_command.dart';

export 'package:niman/src/markdown/render/read_selection_parts.dart'
    show ReadSelection;
export 'package:niman/src/markdown/render/read_selection_scope.dart'
    show ReadSelectionRange, ReadSelectionScope;
export 'package:niman/src/markdown/render/selected_block.dart'
    show SelectableBlock;

/// An action the selection's menu offers beside Copy and Select all.
base class ReadSelectionAction {
  /// An action called [label], run on the selection when it is chosen, or
  /// when [shortcut] is pressed while a selection exists; [kind] is what it
  /// does, which places it in a thumb's bar.
  const new({
    required this.kind,
    required this.label,
    required this.onPressed,
    this.shortcut,
  });

  /// What it does.
  final SelectionCommandKind kind;

  /// What the menu says.
  final String label;

  /// Runs on the selection.
  final void Function(ReadSelection selection) onPressed;

  /// The keys that run it without the menu, on a desktop; null for none.
  final SingleActivator? shortcut;
}

/// The highlighting of the selection: in the colour last chosen, as a
/// pointer's menu has it, or in one of the four, as a thumb's bar does.
final class ReadHighlightAction extends ReadSelectionAction {
  /// Highlights in the colour [last] answers by `onPressed`, in any other by
  /// [highlightIn].
  const new({
    required super.label,
    required super.onPressed,
    required this.highlightIn,
    required this.last,
  }) : super(kind: SelectionCommandKind.highlight);

  /// Highlights the selection in a colour, which is the last chosen then.
  final void Function(ReadSelection selection, HighlightColour colour)
  highlightIn;

  /// The colour last chosen.
  final Future<HighlightColour> Function() last;
}

/// The box the menu's [anchors] describe: from the selection's top to its
/// bottom, or one line high at the point a right click gave.
Rect _boxOf(TextSelectionToolbarAnchors anchors) {
  final box = Rect.fromPoints(
    anchors.primaryAnchor,
    anchors.secondaryAnchor ?? anchors.primaryAnchor,
  );
  return box.height >= 4
      ? box
      : Rect.fromCenter(center: box.center, width: 0, height: 20);
}

/// The read view's text, selectable: the blocks under [child] report to
/// [scope], and the selection's menu offers [actions] beside Copy and
/// Select all.
final class ReadSelectionArea extends StatelessWidget {
  /// Makes [child] selectable.
  const new({
    required this.scope,
    required this.actions,
    required this.child,
    super.key,
  });

  /// Where the blocks report their selected parts.
  final ReadSelectionScope scope;

  /// What the menu offers for the selection.
  final List<ReadSelectionAction> actions;

  /// The blocks.
  final Widget child;

  /// The keys of the actions that have some, bound to run them on the
  /// selection that exists.
  Map<ShortcutActivator, VoidCallback> get _bindings => {
    for (final action in actions)
      ?action.shortcut: () {
        if (scope.parts case final parts?) _run(action, parts);
      },
  };

  /// Runs [action] on [parts], once their text is read.
  void _run(ReadSelectionAction action, ReadSelectionParts parts) => unawaited(
    parts.gather().then((_) {
      if (parts.selection case final selection?) action.onPressed(selection);
    }),
  );

  @override
  Widget build(BuildContext context) => _keyed(
    Listener(
      behavior: HitTestBehavior.translucent,
      onPointerHover: (event) => scope.pointer = event.position,
      onPointerUp: (event) => scope.pointer = event.position,
      child: _area(),
    ),
  );

  Widget _keyed(Widget child) => _bindings.isEmpty
      ? child
      : CallbackShortcuts(bindings: _bindings, child: child);

  /// The copy key is the menu's Copy.
  Widget _area() => Actions(
    actions: {
      CopySelectionTextIntent: CallbackAction<CopySelectionTextIntent>(
        onInvoke: (_) => unawaited(scope.copy()),
      ),
    },
    child: _selectionArea(),
  );

  Widget _selectionArea() => SelectionArea(
    // The actions are offered whatever the scope says as the menu is built:
    // the blocks report the selection after it. They read it when pressed.
    // A thumb has the bar, which places them by what they do; in a pointer's
    // menu the first comes first, the rest after Copy and Select all.
    contextMenuBuilder: (context, region) {
      // Asked once: a right click's point is given only to the first ask.
      final anchors = region.contextMenuAnchors;
      scope.menuBox = _boxOf(anchors);
      if (!pointerDense(Theme.of(context))) {
        return readSelectionBar(
          context,
          region,
          anchors: anchors,
          scope: scope,
          actions: actions,
        );
      }
      final items = [
        for (final action in actions)
          ContextMenuButtonItem(
            label: action.label,
            onPressed: () {
              final parts = scope.parts;
              region
                ..hideToolbar()
                ..clearSelection();
              if (parts != null) _run(action, parts);
            },
          ),
      ];
      final buttons = [
        ...items.take(1),
        ...readRegionButtons(region, scope),
        ...items.skip(1),
      ];
      // A pointer's menu is the app's compact one; Flutter's desktop
      // toolbar sets its own button size and cannot be themed.
      final overlay = Overlay.of(context).context.findRenderObject();
      final at = anchors.primaryAnchor;
      return SelectionButtonsMenu(
        anchor: overlay is RenderBox && overlay.hasSize
            ? overlay.globalToLocal(at)
            : at,
        items: buttons,
        shortcuts: {
          for (final action in actions)
            if (action.shortcut case final keys?)
              action.label: describeActivator(keys),
        },
      );
    },
    child: ReadSelectedArea(scope: scope, child: child),
  );
}
