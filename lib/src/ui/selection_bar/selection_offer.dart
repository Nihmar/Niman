import 'package:flutter/foundation.dart';
import 'package:niman/src/markdown/render/mark_highlight.dart';
import 'package:niman/src/ui/selection_bar/selection_command.dart';

/// The four colours a selection is highlighted in: `last` answers the one
/// last chosen, which the bar rings, and `run` highlights in the one tapped.
typedef SelectionHighlight = ({
  Future<HighlightColour> Function() last,
  void Function(HighlightColour colour) run,
});

/// What a surface — a book, a PDF, a scan's text — offers for what is
/// selected on it, for the thumb's bar and its sheets to draw.
@immutable
final class SelectionOffer {
  /// The [commands], in any order: their kinds place them.
  const new({
    required this.commands,
    required this.text,
    required this.done,
    this.highlight,
    this.hold,
    this.leaves = true,
  });

  /// The commands, but the highlighting.
  final List<SelectionCommand> commands;

  /// The highlighting; null where the passage cannot be.
  final SelectionHighlight? highlight;

  /// The text selected.
  final Future<String> Function() text;

  /// Puts the bar away and lets the selection go.
  final VoidCallback done;

  /// Called as the *More* sheet opens over the page: the commands chosen in
  /// it are of the selection as it is now.
  final VoidCallback? hold;

  /// Whether the text may leave the page: a PDF can forbid copying its text,
  /// and then no other app is offered it.
  final bool leaves;

  /// The commands of [place], in their kinds' order.
  List<SelectionCommand> at(SelectionPlace place) => [
    for (final command in commands)
      if (command.kind.place == place) command,
  ]..sort((a, b) => a.kind.index.compareTo(b.kind.index));
}
