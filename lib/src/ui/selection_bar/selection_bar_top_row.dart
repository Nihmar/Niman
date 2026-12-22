import 'package:flutter/material.dart';
import 'package:niman/src/ui/selection_bar/selection_colour_dots.dart';
import 'package:niman/src/ui/selection_bar/selection_command.dart';
import 'package:niman/src/ui/selection_bar/selection_label_fit.dart';
import 'package:niman/src/ui/selection_bar/selection_offer.dart';

/// The bar's first row: the four colours, a divider, then *Annotate* by its
/// name — on a line of its own where the name does not fit beside them.
final class SelectionBarTopRow extends StatelessWidget {
  /// The row of [highlight] and [annotate], either of which may be missing,
  /// [width] wide.
  const new({
    required this.highlight,
    required this.annotate,
    required this.width,
    super.key,
  });

  /// The colours; null where the passage cannot be highlighted.
  final SelectionHighlight? highlight;

  /// The annotating; null where it cannot be annotated.
  final SelectionCommand? annotate;

  /// The bar's width.
  final double width;

  static const double _sides = 8;
  static const double _divider = 13;
  static const double _icon = 22;
  static const double _gap = 8;

  static TextStyle? _style(BuildContext context) =>
      Theme.of(context).textTheme.labelLarge
          ?.copyWith(fontWeight: FontWeight.w400);

  @override
  Widget build(BuildContext context) {
    final highlight = this.highlight;
    final annotate = this.annotate;
    final dots = highlight == null
        ? null
        : SelectionColourDots(highlight: highlight);
    final Widget row;
    if (annotate == null) {
      row = Center(child: dots);
    } else if (dots == null) {
      row = _annotate(context, annotate);
    } else if (labelsFit(
      context,
      [annotate.label],
      width:
          width -
          2 * _sides -
          SelectionColourDots.width -
          _divider -
          _icon -
          _gap,
      style: _style(context),
    )) {
      row = Row(
        children: [
          dots,
          SizedBox(
            height: 26,
            child: VerticalDivider(
              width: _divider,
              thickness: 1,
              color: Theme.of(context).colorScheme.outlineVariant,
            ),
          ),
          Expanded(child: _annotate(context, annotate)),
        ],
      );
    } else {
      row = Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(child: dots),
          _annotate(context, annotate),
        ],
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: _sides, vertical: 4),
      child: row,
    );
  }

  Widget _annotate(BuildContext context, SelectionCommand command) => InkWell(
    key: Key('selection-bar-${command.kind.name}'),
    borderRadius: BorderRadius.circular(12),
    onTap: command.run,
    child: Semantics(
      button: true,
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minHeight: SelectionColourDots.target,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(command.kind.icon, size: _icon),
            const SizedBox(width: _gap),
            Flexible(
              child: Text(
                command.label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: _style(context),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
