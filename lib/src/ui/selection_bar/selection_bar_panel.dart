import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:niman/src/ui/selection_bar/selection_bar_button.dart';
import 'package:niman/src/ui/selection_bar/selection_bar_top_row.dart';
import 'package:niman/src/ui/selection_bar/selection_command.dart';
import 'package:niman/src/ui/selection_bar/selection_label_fit.dart';
import 'package:niman/src/ui/selection_bar/selection_offer.dart';
import 'package:niman/src/ui/strings.dart';

/// The bar itself: the colours and *Annotate* in one row, and the commands
/// as icons over their names in the other.
///
/// A row with nothing in it is not drawn, and the commands there are share
/// the room. Where the text is large, or a language's words long, a row
/// becomes two before a word is cut.
final class SelectionBarPanel extends StatelessWidget {
  /// The bar of [offer]; [onMore] opens what it has no room for.
  const new({required this.offer, required this.onMore, super.key});

  /// What is offered.
  final SelectionOffer offer;

  /// Opens the *More* sheet.
  final VoidCallback onMore;

  /// The most the bar measures across.
  static const double maxWidth = 342;

  /// What a command takes across when the second row is alone and has few.
  static const double _commandWidth = 86;

  static const double _sides = 6;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final annotate = offer.at(SelectionPlace.top).firstOrNull;
    final tops = offer.highlight != null || annotate != null;
    final buttons = [
      for (final command in offer.at(SelectionPlace.bar))
        SelectionBarButton(
          key: Key('selection-bar-${command.kind.name}'),
          icon: command.kind.icon,
          label: command.label,
          onPressed: command.run,
        ),
      SelectionBarButton(
        key: const Key('selection-bar-more'),
        icon: Icons.more_horiz,
        label: AppStrings.tabMore,
        onPressed: onMore,
      ),
    ];
    return LayoutBuilder(
      builder: (context, box) {
        final most = math.min(maxWidth, box.maxWidth);
        final width = tops
            ? most
            : math.min(most, buttons.length * _commandWidth);
        return SizedBox(
          key: const Key('selection-bar'),
          width: width,
          child: Material(
            color: scheme.surfaceContainerHigh,
            surfaceTintColor: Colors.transparent,
            elevation: 6,
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
              side: BorderSide(color: scheme.outlineVariant),
            ),
            // Only a screen shorter than the bar has it scroll.
            child: SingleChildScrollView(
              child: IconTheme.merge(
                data: IconThemeData(color: scheme.onSurface),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (tops) ...[
                      SelectionBarTopRow(
                        highlight: offer.highlight,
                        annotate: annotate,
                        width: width,
                      ),
                      Divider(height: 1, color: scheme.outlineVariant),
                    ],
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: _sides),
                      child: _rows(context, buttons, width - 2 * _sides),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  /// [buttons] in one row, or in as many as their names need.
  Widget _rows(
    BuildContext context,
    List<SelectionBarButton> buttons,
    double width,
  ) {
    final style = SelectionBarButton.styleOf(context);
    final labels = [for (final button in buttons) button.label];
    var columns = buttons.length;
    while (columns > 1 &&
        !labelsFit(
          context,
          labels,
          width: width / columns - 2 * SelectionBarButton.sides,
          style: style,
        )) {
      columns = (columns / 2).ceil();
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var first = 0; first < buttons.length; first += columns)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final button in buttons.skip(first).take(columns))
                  Expanded(child: button),
              ],
            ),
          ),
      ],
    );
  }
}
